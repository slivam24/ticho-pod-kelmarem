extends SceneTree
## Generátor tilesetů: godot --headless --path . -s res://tools/build_tiles.gd
## Složí assets/ninja/tiles/{prison,mine}.png a .tres z výřezů Ninja Adventure (tools/ninja_src, CC0) a z vlastních
## kreseb (kreslí je tenhle skript). Každá dlaždice má jméno (custom data "name") a pevnost ("solid").
## Řada 0 jsou původní dlaždice 0 až 5 (staré mapy a testy). MapData podle jmen skládá mapy: varianty podlah
## (víc dlaždic se stejným jménem), čela zdí ("<jméno>_face"), střechy budov ("b<styl>.<díl>"), dekorace na vrstvě Deco
## (díly "jméno.x.y", natažené "jméno.l/m/r", koleje "rail.<maska>"). Vysoké dlaždice (1×2) stojí na spodní buňce.

const SRC := "res://tools/ninja_src/"
const OUT := "res://assets/ninja/tiles/"
const COLS := 16

const O := Color("141b1b")  # obrys
var sheets := {}
var tiles := []  # [jméno, Image (16×16 nebo 16×32), pevná]
var rng := RandomNumberGenerator.new()


func sheet(n: String) -> Image:
	if not sheets.has(n):
		var img := Image.load_from_file(SRC + n + ".png")
		img.convert(Image.FORMAT_RGBA8)
		sheets[n] = img
	return sheets[n]


func cut(n: String, c: int, r: int, w := 1, h := 1) -> Image:
	return sheet(n).get_region(Rect2i(c * 16, r * 16, w * 16, h * 16))


func blank(w := 16, h := 16) -> Image:
	return Image.create(w, h, false, Image.FORMAT_RGBA8)


func over(base: Image, top: Image) -> Image:
	var out := base.duplicate()
	out.blend_rect(top, Rect2i(Vector2i.ZERO, top.get_size()), Vector2i.ZERO)
	return out


func add(name: String, img: Image, solid := false) -> void:
	tiles.append([name, img, solid])


## Víc dílů jednoho předmětu: jméno.x.y
func add_parts(name: String, img: Image, solid := true) -> void:
	for y in img.get_height() / 16:
		for x in img.get_width() / 16:
			add("%s.%d.%d" % [name, x, y], img.get_region(Rect2i(x * 16, y * 16, 16, 16)), solid)


func rect(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	img.fill_rect(Rect2i(x, y, w, h).intersection(Rect2i(Vector2i.ZERO, img.get_size())), c)


func px(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, c)


## Obrys kolem neprůhledných pixelů (dovnitř průhledných sousedů).
func outline(img: Image) -> Image:
	var out: Image = img.duplicate()
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.5:
				continue
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var p: Vector2i = Vector2i(x, y) + d
				if p.x >= 0 and p.y >= 0 and p.x < img.get_width() and p.y < img.get_height() and img.get_pixelv(p).a > 0.5 and img.get_pixelv(p) != O:
					out.set_pixel(x, y, O)
					break
	return out


# --- vlastní kresby ---------------------------------------------------------

## Kamenné kvádry (čelo zdi): barvy kamene, spáry, světlo, stín dole.
func bricks(base: Color, mortar: Color, light: Color, seed_: int, bw := 8, bh := 4) -> Image:
	rng.seed = seed_
	var img := blank()
	img.fill(base)
	for row in 16 / bh:
		var off := (bw / 2) * (row % 2)
		var y := row * bh
		rect(img, 0, y + bh - 1, 16, 1, mortar)
		for x in range(-off, 16, bw):
			rect(img, x + bw - 1, y, 1, bh - 1, mortar)
			rect(img, x, y, bw - 1, 1, light)
			if rng.randf() < 0.35:
				rect(img, x + 1, y + 1, bw - 3, bh - 3, base.darkened(0.08))
	rect(img, 0, 14, 16, 2, mortar.darkened(0.35))
	return img


## Skála (čelo štoly): vrstvy, praskliny, světlá hrana nahoře.
func rock_face(base: Color, seed_: int, glint := Color(0, 0, 0, 0)) -> Image:
	rng.seed = seed_
	var img := blank()
	img.fill(base)
	for i in 7:
		var y := rng.randi_range(2, 12)
		var x := rng.randi_range(0, 12)
		rect(img, x, y, rng.randi_range(3, 7), 1, base.darkened(0.25))
		rect(img, x + 1, y - 1, rng.randi_range(2, 4), 1, base.lightened(0.12))
	for i in 3:
		var x := rng.randi_range(1, 14)
		var y := rng.randi_range(4, 12)
		px(img, x, y, base.darkened(0.4))
		px(img, x, y + 1, base.darkened(0.4))
		px(img, x + 1, y + 2, base.darkened(0.4))
	if glint.a > 0:
		var gx := rng.randi_range(3, 11)
		var gy := rng.randi_range(4, 9)
		rect(img, gx, gy, 2, 2, glint)
		px(img, gx, gy, glint.lightened(0.5))
		px(img, gx + 3, gy + 2, glint)
	rect(img, 0, 0, 16, 1, base.lightened(0.2))
	rect(img, 0, 14, 16, 2, base.darkened(0.45))
	return img


## Střecha 3×3 dlaždice: tašky v řadách, obrys po obvodu, stín na spodní hraně (okap).
func roof(base: Color, dark: Color, light: Color) -> Image:
	var img := blank(48, 48)
	img.fill(base)
	for y in range(0, 48, 4):
		var off := 3 * ((y / 4) % 2)
		for x in range(-off, 48, 6):
			# taška: světlý vršek, oblé tmavé dno, mezera mezi taškami
			rect(img, x, y, 6, 1, light)
			rect(img, x, y + 1, 1, 2, base.lightened(0.08))
			rect(img, x + 5, y + 1, 1, 2, dark)
			rect(img, x + 1, y + 3, 4, 1, dark)
			px(img, x + 5, y + 3, dark.darkened(0.3))
			px(img, x, y + 3, dark.darkened(0.3))
	rect(img, 0, 0, 48, 1, O)
	rect(img, 0, 0, 1, 48, O)
	rect(img, 47, 0, 1, 48, O)
	rect(img, 0, 44, 48, 3, dark.darkened(0.3))
	rect(img, 0, 47, 48, 1, O)
	rect(img, 1, 1, 46, 1, light.lightened(0.15))
	return img


## Stěna budovy 3 dlaždice široká: omítka, trámy na krajích, stín od okapu, podezdívka.
func house_wall(plaster: Color, wood: Color) -> Image:
	var img := blank(48, 16)
	img.fill(plaster)
	for x in range(2, 46, 5):
		px(img, x, 6 + (x % 3), plaster.darkened(0.08))
	rect(img, 0, 0, 48, 2, wood.darkened(0.4))
	rect(img, 0, 13, 48, 3, Color("8e7c73"))
	rect(img, 0, 13, 48, 1, Color("6f5f58"))
	rect(img, 0, 0, 3, 16, wood)
	rect(img, 45, 0, 3, 16, wood)
	rect(img, 0, 0, 1, 16, O)
	rect(img, 47, 0, 1, 16, O)
	rect(img, 0, 15, 48, 1, O)
	return img


func window_(img: Image, x: int, y: int) -> void:
	rect(img, x - 1, y - 1, 9, 8, O)
	rect(img, x, y, 7, 6, Color("2d4a63"))
	rect(img, x, y, 3, 2, Color("6d9ab8"))
	rect(img, x + 3, y, 1, 6, Color("8a5a3a"))
	rect(img, x, y + 3, 7, 1, Color("8a5a3a"))
	rect(img, x - 1, y + 7, 9, 1, Color("8a5a3a"))


func door(img: Image, wood: Color) -> void:
	rect(img, 2, 2, 12, 14, O)
	rect(img, 3, 3, 10, 13, Color("1e1414"))
	rect(img, 3, 3, 10, 1, wood)
	rect(img, 2, 2, 1, 14, wood.darkened(0.2))
	rect(img, 13, 2, 1, 14, wood.darkened(0.2))


func well() -> Image:
	var img := blank(32, 32)
	for y in 32:
		for x in 32:
			var d := pow((x - 15.5) / 14.0, 2) + pow((y - 21.0) / 9.5, 2)
			if d <= 1.0:
				img.set_pixel(x, y, Color("8d977f") if d > 0.45 else Color("1f3a4d"))
				if d > 0.45 and (x + y) % 5 == 0:
					img.set_pixel(x, y, Color("5f7160"))
				if d > 0.45 and d < 0.6 and y < 21:
					img.set_pixel(x, y, Color("b6beb0"))
			if d > 0.2 and d < 0.3 and y < 19 and x < 16:
				img.set_pixel(x, y, Color("4f7d99"))
	rect(img, 4, 3, 3, 19, Color("8a5a3a"))
	rect(img, 25, 3, 3, 19, Color("8a5a3a"))
	rect(img, 2, 2, 28, 3, Color("6e3b2c"))
	rect(img, 2, 2, 28, 1, Color("965340"))
	rect(img, 15, 5, 1, 8, Color("c8ad80"))
	rect(img, 13, 12, 5, 4, Color("965340"))
	rect(img, 13, 12, 5, 1, Color("6e3b2c"))
	return outline(img)


## Koleje: maska sousedů N=1, E=2, S=4, W=8.
func rail(mask: int) -> Image:
	var img := blank()
	var wood := Color("6e3b2c")
	var steel := Color("8d977f")
	var hor := mask & 10 != 0
	var ver := mask & 5 != 0
	if mask == 0:
		hor = true
	if hor:
		var x0 := 0 if mask & 8 or not ver else 3
		var x1 := 16 if mask & 2 or not ver else 13
		for x in range(x0 + 1, x1, 5):
			rect(img, x, 2, 3, 12, wood)
	if ver:
		var y0 := 0 if mask & 1 or not hor else 3
		var y1 := 16 if mask & 4 or not hor else 13
		for y in range(y0 + 1, y1, 5):
			rect(img, 2, y, 12, 3, wood)
	if hor:
		var x0 := 0 if mask & 8 or not ver else 4
		var x1 := 16 if mask & 2 or not ver else 12
		for yy in [4, 10]:
			rect(img, x0, yy, x1 - x0, 2, steel)
			rect(img, x0, yy + 1, x1 - x0, 1, Color("5f7160"))
	if ver:
		var y0 := 0 if mask & 1 or not hor else 4
		var y1 := 16 if mask & 4 or not hor else 12
		for xx in [4, 10]:
			rect(img, xx, y0, 2, y1 - y0, steel)
			rect(img, xx + 1, y0, 1, y1 - y0, Color("5f7160"))
	return img


func cart(ore: Color) -> Image:
	var img := blank()
	var top := blank()
	rect(top, 1, 4, 14, 8, Color("5f7160"))
	rect(top, 1, 4, 14, 1, Color("b6beb0"))
	rect(top, 2, 6, 12, 1, Color("8d977f"))
	rect(top, 2, 9, 12, 1, Color("8d977f"))
	for i in 6:
		rect(top, 2 + i * 2, 1 + (i % 2), 3, 3, ore if i % 3 else ore.darkened(0.3))
	rect(top, 2, 12, 3, 3, Color("262a2c"))
	rect(top, 11, 12, 3, 3, Color("262a2c"))
	return over(img, outline(top))


## Podpěra štoly: dva sloupky a trám.
func support() -> Image:
	var img := blank()
	var wood := Color("965340")
	rect(img, 1, 1, 14, 4, wood)
	rect(img, 1, 1, 14, 1, Color("b87a55"))
	rect(img, 2, 5, 3, 11, wood)
	rect(img, 11, 5, 3, 11, wood)
	rect(img, 3, 5, 1, 11, Color("6e3b2c"))
	rect(img, 12, 5, 1, 11, Color("6e3b2c"))
	rect(img, 5, 5, 2, 2, Color("6e3b2c"))
	rect(img, 9, 5, 2, 2, Color("6e3b2c"))
	return outline(img)


## Trám na čele skály (dekorace štoly).
func beam() -> Image:
	var img := blank()
	rect(img, 5, 0, 6, 16, Color("965340"))
	rect(img, 6, 0, 1, 16, Color("b87a55"))
	rect(img, 9, 0, 1, 16, Color("6e3b2c"))
	rect(img, 4, 2, 8, 2, Color("6e3b2c"))
	return outline(img)


## Schody dolů do další oblasti dolu: tmavý otvor s dřevěnými stupni (vchod pozná hráč na první pohled).
func stairs() -> Image:
	var img := blank()
	rect(img, 0, 0, 16, 16, Color("5f7160"))
	rect(img, 1, 1, 14, 14, Color("1a1416"))
	for i in 4:
		var wood := Color("b87a55").darkened(0.22 * i)
		rect(img, 2, 2 + i * 3, 12, 2, wood)
		rect(img, 2, 2 + i * 3, 12, 1, wood.lightened(0.25))
	return outline(img)


func torch() -> Image:
	var img := blank()
	rect(img, 7, 7, 2, 7, Color("6e3b2c"))
	rect(img, 5, 12, 6, 2, Color("5f7160"))
	rect(img, 6, 3, 4, 4, Color("e8742c"))
	rect(img, 7, 2, 2, 3, Color("f6c453"))
	px(img, 7, 1, Color("fbe9a6"))
	return outline(img)


func cobweb() -> Image:
	var img := blank()
	var c := Color(0.9, 0.92, 0.95, 0.75)
	for i in 14:
		px(img, i, 0, c)
		px(img, 0, i, c)
		px(img, i, i, c)
		px(img, i, i / 2, c)
		px(img, i / 2, i, c)
	for r in [4, 8, 12]:
		for t in r + 1:
			px(img, t, r - t, c)
	return img


func mushrooms(cap_: Color) -> Image:
	var img := blank()
	for m in [[3, 8, 4], [9, 6, 5], [11, 11, 3]]:
		rect(img, m[0] + m[2] / 2, m[1] + 2, 1, 4, Color("d9d2c5"))
		rect(img, m[0], m[1], m[2], 2, cap_)
		rect(img, m[0] + 1, m[1] - 1, m[2] - 2, 1, cap_.lightened(0.3))
		px(img, m[0] + 1, m[1], cap_.lightened(0.6))
	return outline(img)


func puddle() -> Image:
	var img := blank()
	for y in 16:
		for x in 16:
			var d := pow((x - 7.5) / 6.5, 2) + pow((y - 9.0) / 3.8, 2)
			if d <= 1.0:
				img.set_pixel(x, y, Color(0.24, 0.42, 0.55, 0.85) if d > 0.5 else Color(0.3, 0.52, 0.66, 0.85))
	rect(img, 4, 8, 3, 1, Color(0.75, 0.88, 0.95, 0.9))
	return img


func ellipse(img: Image, cx: float, cy: float, rx: float, ry: float, inner: float, c_out: Color, c_in: Color) -> void:
	for y in img.get_height():
		for x in img.get_width():
			var d := pow((x + 0.5 - cx) / rx, 2) + pow((y + 0.5 - cy) / ry, 2)
			if d <= 1.0:
				img.set_pixel(x, y, c_out if d > inner else c_in)


## Ohniště 2×1: kamenný kruh, žhavé uhlíky, plameny a kotlík.
func hearth() -> Image:
	var img := blank(32, 16)
	ellipse(img, 16, 9, 15, 6.5, 0.5, Color("8d977f"), Color("4a1f17"))
	for x in range(2, 30, 4):
		for y in [3, 14]:
			px(img, x, y, Color("5f7160"))
	for f in [[9, 6], [14, 4], [19, 5], [23, 7]]:
		rect(img, f[0], f[1] + 2, 3, 4, Color("e8742c"))
		rect(img, f[0] + 1, f[1], 1, 3, Color("f6c453"))
	rect(img, 12, 8, 8, 5, Color("3c4146"))
	rect(img, 12, 8, 8, 1, Color("8d977f"))
	return outline(img)


## Výheň 2×2 (stojí u zdi, horní půlka přes zeď): cihly, digestoř, žhnoucí ústí.
func forge() -> Image:
	var img := blank(32, 32)
	rect(img, 9, 0, 14, 6, Color("5f7160"))
	rect(img, 9, 0, 14, 1, Color("8d977f"))
	rect(img, 1, 6, 30, 26, Color("a0402b"))
	for y in range(6, 32, 4):
		rect(img, 1, y + 3, 30, 1, Color("6e2a1e"))
		for x in range(1 + 4 * ((y / 4) % 2), 31, 8):
			rect(img, x, y, 1, 3, Color("6e2a1e"))
	rect(img, 1, 6, 30, 2, Color("c8603a"))
	rect(img, 9, 16, 14, 14, Color("e8742c"))
	rect(img, 11, 19, 10, 11, Color("f6c453"))
	rect(img, 13, 23, 6, 7, Color("fbe9a6"))
	rect(img, 9, 16, 14, 1, O)
	return outline(img)


func anvil() -> Image:
	var img := blank(32, 16)
	rect(img, 9, 11, 14, 5, Color("8a5a3a"))
	rect(img, 9, 11, 14, 1, Color("b87a55"))
	rect(img, 6, 2, 22, 4, Color("8d977f"))
	rect(img, 6, 2, 22, 1, Color("b6beb0"))
	rect(img, 1, 3, 5, 2, Color("8d977f"))
	rect(img, 12, 6, 10, 5, Color("5f7160"))
	return outline(img)


func hide_frame() -> Image:
	var img := blank(32, 16)
	rect(img, 1, 1, 30, 14, Color("8a5a3a"))
	rect(img, 3, 3, 26, 10, Color("00000000"))
	ellipse(img, 16, 8, 12, 5, 2.0, Color("d2ac6c"), Color("d2ac6c"))
	for s in [[10, 6], [19, 9], [14, 10], [22, 5]]:
		rect(img, s[0], s[1], 2, 1, Color("b08850"))
	for c in [[3, 3], [28, 3], [3, 12], [28, 12]]:
		px(img, c[0], c[1], Color("e8d3a8"))
	rect(img, 1, 1, 30, 1, Color("b87a55"))
	return outline(img)


func stove() -> Image:
	var img := blank()
	rect(img, 6, 0, 4, 5, Color("3c4146"))
	rect(img, 2, 5, 12, 10, Color("3c4146"))
	rect(img, 2, 5, 12, 1, Color("8d977f"))
	rect(img, 5, 9, 6, 4, Color("e8742c"))
	rect(img, 6, 10, 4, 2, Color("f6c453"))
	rect(img, 3, 15, 2, 1, Color("262a2c"))
	rect(img, 11, 15, 2, 1, Color("262a2c"))
	return outline(img)


## Prkenná stěna v interiéru: svislá prkna, horní lišta, tmavý sokl.
func planks(base: Color, seed_: int) -> Image:
	rng.seed = seed_
	var img := blank()
	img.fill(base)
	for x in range(0, 16, 4):
		rect(img, x + 3, 0, 1, 16, base.darkened(0.3))
		rect(img, x, 0, 1, 16, base.lightened(0.12))
		if rng.randf() < 0.5:
			px(img, x + 1, rng.randi_range(4, 10), base.darkened(0.35))
	rect(img, 0, 0, 16, 2, base.darkened(0.45))
	rect(img, 0, 2, 16, 1, base.lightened(0.2))
	rect(img, 0, 13, 16, 3, Color("4a3530"))
	rect(img, 0, 13, 16, 1, Color("6e4a40"))
	return img


## Tmavé temeno zdi v interiéru.
func dark_top(base: Color) -> Image:
	var img := blank()
	img.fill(base)
	return img


# --- sady -------------------------------------------------------------------

func base_row(n: String) -> void:
	var b := sheet(n)
	for t in 6:
		add("_base%d" % t, b.get_region(Rect2i(t * 16, 0, 16, 16)), t in [2, 4])


func variants(name: String, base: Image, details: Array) -> void:
	add(name, base)
	for d in details:
		add(name, over(base, d if d is Image else cut("TilesetFloorDetail", d.x, d.y)))


## Šedá verze (kameny): jas zůstane, barva pryč, lehce do studena.
func gray(img: Image) -> Image:
	var out: Image = img.duplicate()
	for y in out.get_height():
		for x in out.get_width():
			var c := out.get_pixel(x, y)
			var l := c.get_luminance()
			out.set_pixel(x, y, Color(l * 0.96, l, l * 1.06, c.a))
	return out


## Ztlumená verze (tráva, květiny): méně sytá a poloprůhledná.
func fade(img: Image, alpha := 0.5) -> Image:
	var out: Image = img.duplicate()
	for y in out.get_height():
		for x in out.get_width():
			var c := out.get_pixel(x, y)
			var l := c.get_luminance()
			out.set_pixel(x, y, Color(lerpf(c.r, l, 0.4), lerpf(c.g, l, 0.4), lerpf(c.b, l, 0.4), c.a * alpha))
	return out


## Zelenější dvůr (rozhodl uživatel 6. 12. 2026).
func greener(img: Image) -> Image:
	var out: Image = img.duplicate()
	for y in out.get_height():
		for x in out.get_width():
			var c := out.get_pixel(x, y)
			out.set_pixel(x, y, Color(c.r * 0.9, c.g * 1.0, c.b * 0.78, c.a))
	return out


func common_props() -> void:
	for p in [["barrel", "TilesetElement", 0, 0], ["pot", "TilesetElement", 1, 0], ["bucket", "TilesetElement", 5, 0],
			["chest_b", "TilesetElement", 3, 1], ["cauldron", "TilesetElement", 5, 1], ["sign", "TilesetElement", 0, 2],
			["jar", "TilesetElement", 9, 1], ["crate", "TilesetHouse", 19, 15], ["crate_bread", "TilesetHouse", 20, 15],
			["apples", "TilesetHouse", 19, 14], ["sack", "tileset_camp", 7, 7], ["sack", "tileset_camp", 6, 8],
			["barrel_small", "tileset_camp", 3, 6], ["hay", "tileset_camp", 1, 3], ["kettle", "tileset_camp", 6, 3],
			["bucket_wood", "tileset_camp", 6, 7], ["pot_gray", "TilesetHouse", 29, 15]]:
		add(p[0], cut(p[1], p[2], p[3]), true)
	# hromada věcí: při stavbě se míchají všechny varianty (MapData "mix")
	for p in [["TilesetHouse", 19, 15], ["TilesetHouse", 20, 15], ["TilesetHouse", 19, 14], ["tileset_camp", 7, 7],
			["tileset_camp", 6, 8], ["TilesetElement", 0, 0], ["tileset_camp", 3, 6], ["tileset_camp", 1, 3]]:
		add("clutter", cut(p[0], p[1], p[2]), true)
	add_parts("cart", cut("TilesetElement", 0, 3, 2, 2))
	add("logs.l", cut("tileset_camp", 0, 0), true)
	add("logs.r", cut("tileset_camp", 1, 0), true)
	add("bench.l", cut("tileset_camp", 0, 7), true)
	add("bench.m", cut("tileset_camp", 1, 7), true)
	add("bench.r", cut("tileset_camp", 2, 7), true)
	add("chest", cut("tileset_camp", 4, 8), true)
	add("rope", cut("tileset_camp", 10, 8))
	add("lamp", cut("tileset_camp", 6, 5, 1, 2), true)
	for r in [[17, 13], [18, 13], [19, 13]]:
		add("rock", gray(cut("TilesetNature", r[0], r[1])), true)
	add("skull", cut("TilesetFloorDetail", 13, 0))
	add("bones", cut("TilesetFloorDetail", 14, 0))
	add("torch", torch())
	add("cobweb", cobweb())
	add("puddle", puddle())


func prison() -> void:
	tiles.clear()
	base_row("base_prison")
	var b := sheet("base_prison")
	var yard := greener(b.get_region(Rect2i(16, 0, 16, 16)))
	var floor := b.get_region(Rect2i(48, 0, 16, 16))
	variants("yard", yard, [fade(cut("TilesetFloorDetail", 0, 2)), gray(cut("TilesetFloorDetail", 15, 0)), gray(cut("TilesetFloorDetail", 0, 1))])
	add("floor", floor)
	add("wall", b.get_region(Rect2i(64, 0, 16, 16)), true)
	add("wall_face", bricks(Color("a6857c"), Color("6f5651"), Color("c09a8f"), 1), true)
	add("wall_face", bricks(Color("a6857c"), Color("6f5651"), Color("c09a8f"), 2), true)
	add("iwall", dark_top(Color("3b2c2a")), true)
	add("iwall_face", planks(Color("8a5a3a"), 1), true)
	add("iwall_face", planks(Color("8a5a3a"), 2), true)
	# budovy: styly 0 červená, 1 břidlice, 2 mech, 3 došky, 4 tmavá
	var styles := [["d8613c", "a0402b", "ef8a5a"], ["5f6f8f", "434e68", "8494b4"], ["7d8f4a", "586735", "a3b56a"],
			["b08850", "7d5e36", "d2ac6c"], ["6b6566", "4a4546", "8f8889"]]
	for s in styles.size():
		var r := roof(Color(styles[s][0]), Color(styles[s][1]), Color(styles[s][2]))
		var parts := ["r_tl", "r_t", "r_tr", "r_l", "r_c", "r_r", "r_bl", "r_b", "r_br"]
		for i in 9:
			add("b%d.%s" % [s, parts[i]], r.get_region(Rect2i((i % 3) * 16, (i / 3) * 16, 16, 16)), true)
		var plaster := Color("e8d3a8") if s != 4 else Color("a6a09a")
		var w := house_wall(plaster, Color("8a5a3a"))
		add("b%d.w_l" % s, w.get_region(Rect2i(0, 0, 16, 16)), true)
		add("b%d.w_c" % s, w.get_region(Rect2i(16, 0, 16, 16)), true)
		add("b%d.w_r" % s, w.get_region(Rect2i(32, 0, 16, 16)), true)
		var win := w.get_region(Rect2i(16, 0, 16, 16))
		window_(win, 4, 4)
		add("b%d.w_win" % s, win, true)
		var d := w.get_region(Rect2i(16, 0, 16, 16))
		door(d, Color("8a5a3a"))
		add("b%d.door" % s, d)
	add_parts("well", well())
	common_props()
	add("bush", cut("TilesetNature", 0, 10), true)
	add("bush", cut("TilesetNature", 1, 10), true)
	add("grass", fade(cut("TilesetNature", 4, 10)))
	add("flowers", fade(cut("TilesetNature", 0, 11)))
	add("stump", cut("TilesetNature", 4, 8), true)
	add_parts("tree", cut("TilesetNature", 6, 8, 2, 2))
	add("banner", cut("TilesetHouse", 23, 20, 1, 2))  # všechny prapory červené (rozhodl uživatel 6. 12. 2026)
	add("table.l", cut("TilesetElement", 11, 1), true)
	add("table.m", cut("TilesetElement", 12, 1), true)
	add("table.r", cut("TilesetElement", 13, 1), true)
	add("desk.l", cut("TilesetElement", 2, 10), true)
	add("desk.m", cut("TilesetElement", 3, 10), true)
	add("desk.r", cut("TilesetElement", 4, 10), true)
	add("bookshelf", cut("TilesetElement", 3, 7, 1, 2), true)
	add("bookshelf", cut("TilesetElement", 4, 7, 1, 2), true)
	add("drawers", cut("TilesetElement", 1, 7, 1, 2), true)
	add("drawers", cut("TilesetElement", 2, 7, 1, 2), true)
	add("bars.l", cut("TilesetElement", 2, 11), true)
	add("bars.m", cut("TilesetElement", 3, 11), true)
	add("bars.r", cut("TilesetElement", 4, 11), true)
	add("painting", cut("TilesetElement", 8, 10))
	add("candles", cut("TilesetElement", 2, 0), true)
	# ubikace, dílna, kancelář
	add("bed_a.l", cut("tileset_bed", 9, 5), true)  # hrdinova postel: modrá, ať se pozná (zadal uživatel 6. 12. 2026)
	add("bed_a.r", cut("tileset_bed", 10, 5), true)
	add("bed_b.l", cut("tileset_bed", 4, 2), true)
	add("bed_b.r", cut("tileset_bed", 5, 2), true)
	add("bed_c.l", cut("tileset_bed", 2, 5), true)
	add("bed_c.r", cut("tileset_bed", 3, 5), true)
	add("mat.l", cut("tileset_bed", 4, 8))
	add("mat.r", cut("tileset_bed", 5, 8))
	add("seat.l", cut("tileset_camp", 0, 7))  # lavice, na které se hrdina probudí: průchozí
	add("seat.r", cut("tileset_camp", 2, 7))
	var h := hearth()
	add("hearth.l", h.get_region(Rect2i(0, 0, 16, 16)), true)
	add("hearth.r", h.get_region(Rect2i(16, 0, 16, 16)), true)
	var f := forge()
	add("forge.l", f.get_region(Rect2i(0, 0, 16, 32)), true)
	add("forge.r", f.get_region(Rect2i(16, 0, 16, 32)), true)
	var a := anvil()
	add("anvil.l", a.get_region(Rect2i(0, 0, 16, 16)), true)
	add("anvil.r", a.get_region(Rect2i(16, 0, 16, 16)), true)
	var hf := hide_frame()
	add("hide_frame.l", hf.get_region(Rect2i(0, 0, 16, 16)), true)
	add("hide_frame.r", hf.get_region(Rect2i(16, 0, 16, 16)), true)
	add("stove", stove(), true)
	add_parts("rack", cut("TilesetElement", 4, 7, 1, 2))
	var win := blank()
	window_(win, 4, 4)
	add("window", win, true)
	save("prison")


func mine() -> void:
	tiles.clear()
	base_row("base_mine")
	var b := sheet("base_mine")
	var floor := b.get_region(Rect2i(48, 0, 16, 16))
	variants("floor", floor, [gray(cut("TilesetFloorDetail", 15, 0))])
	var wall := b.get_region(Rect2i(64, 0, 16, 16))
	add("wall", wall, true)
	for i in 4:
		add("wall_face", rock_face(Color("6a5d5c"), 10 + i), true)
	add("wall_face", rock_face(Color("6a5d5c"), 20, Color("e8b04a")), true)
	add("wall_face", rock_face(Color("6a5d5c"), 21, Color("7ec8e3")), true)
	# dungeon: tmavé dlažba a zdi z kvádrů
	add("dfloor", cut("TilesetInteriorFloor", 13, 13))
	add("dfloor", cut("TilesetInteriorFloor", 14, 14))
	add("dwall", dark_top(Color("2b2733")), true)
	add("dwall_face", bricks(Color("4e484a"), Color("2b2733"), Color("695953"), 5), true)
	add("dwall_face", bricks(Color("4e484a"), Color("2b2733"), Color("695953"), 6), true)
	for m in 16:
		add("rail.%d" % m, rail(m))
	add("minecart", cart(Color("e8742c")), true)
	add("minecart_empty", cart(Color("5f7160")), true)
	add("support", support())
	add("beam", beam(), true)
	common_props()
	add("ore_rock", cut("TilesetNature", 6, 14), true)  # hlušina bez mědi, jen pro oko
	add("crystal", cut("TilesetNature", 0, 14))
	add("crystal", cut("TilesetNature", 1, 14))
	add("crystal", cut("TilesetNature", 2, 14))
	add("mushrooms", mushrooms(Color("4fb3a9")))
	add("mushrooms", mushrooms(Color("c45a7a")))
	add("pickaxe", cut("Pickaxe", 0, 0))
	add("spikes", cut("TilesetDungeon", 4, 1))
	add("stairs", stairs())  # na konci, ať se neposunou souřadnice ostatních dlaždic v mapách
	save("mine")


## Rozloží dlaždice do atlasu (řada 0 základ, pak běžné, nakonec vysoké po dvou řadách) a uloží PNG a TileSet.
func save(name: String) -> void:
	var cells := []
	var n := COLS
	for t in tiles:
		if t[0].begins_with("_base"):
			cells.append(Vector2i(int(t[0].substr(5)), 0))
		elif t[1].get_height() == 16:
			cells.append(Vector2i(n % COLS, n / COLS))
			n += 1
		else:
			cells.append(null)
	var tall_row := n / COLS + 1
	var k := 0
	for i in tiles.size():
		if cells[i] == null:
			cells[i] = Vector2i(k % COLS, tall_row + (k / COLS) * 2)
			k += 1
	var rows := tall_row + ((k + COLS - 1) / COLS) * 2
	var atlas := blank(COLS * 16, rows * 16)
	for i in tiles.size():
		atlas.blit_rect(tiles[i][1], Rect2i(Vector2i.ZERO, tiles[i][1].get_size()), cells[i] * 16)
	atlas.save_png(OUT + name + ".png")
	# TileSet musí odkazovat na importované PNG: po změně velikosti atlasu je potřeba --import a druhý běh
	var tex: Texture2D = ResourceLoader.load(OUT + name + ".png", "", ResourceLoader.CACHE_MODE_IGNORE)
	if tex == null or tex.get_size() != Vector2(atlas.get_size()):
		printerr("%s: atlas se změnil, spusť godot --headless --import a generátor znovu" % name)
		return
	var ts := TileSet.new()
	ts.add_custom_data_layer()
	ts.set_custom_data_layer_name(0, "solid")
	ts.set_custom_data_layer_type(0, TYPE_BOOL)
	ts.add_custom_data_layer()
	ts.set_custom_data_layer_name(1, "name")
	ts.set_custom_data_layer_type(1, TYPE_STRING)
	var src := TileSetAtlasSource.new()
	src.texture = tex
	ts.add_source(src, 0)
	for i in tiles.size():
		var tall: bool = tiles[i][1].get_height() > 16
		src.create_tile(cells[i], Vector2i(1, 2) if tall else Vector2i.ONE)
		var td := src.get_tile_data(cells[i], 0)
		td.set_custom_data("solid", tiles[i][2])
		td.set_custom_data("name", tiles[i][0])
		if tall:
			td.texture_origin = Vector2i(0, 8)
	ts.tile_size = Vector2i(16, 16)
	ResourceSaver.save(ts, OUT + name + ".tres")
	print("%s: %d dlaždic, atlas %d×%d" % [name, tiles.size(), COLS, rows])


func _initialize() -> void:
	prison()
	mine()
	# ložiska: bohaté (oranžová a bílá) a chudé (jen oranžová), viz scripts/vein.gd
	cut("TilesetNature", 4, 14).save_png("res://assets/ninja/objects/OreRich.png")
	cut("TilesetNature", 5, 14).save_png("res://assets/ninja/objects/OrePoor.png")
	guard_look()
	quit()


## Vzhled stráží: rytíř z balíčku přebarvený do ocelově modré s červenými doplňky (obchodník má původní zelenou zbroj).
func guard_look() -> void:
	DirAccess.make_dir_recursive_absolute("res://assets/ninja/actors/Guard")
	for f in ["SpriteSheet", "Faceset"]:
		var img := Image.load_from_file(SRC + "Knight%s.png" % f)
		img.convert(Image.FORMAT_RGBA8)
		for y in img.get_height():
			for x in img.get_width():
				var c := img.get_pixel(x, y)
				if c.a < 0.5 or c.s < 0.08:
					continue
				if c.h > 0.15 and c.h < 0.5:
					c.h = 0.6
					c.s = minf(c.s * 1.6, 0.45)
				elif c.h < 0.13:
					c.h = 0.99
				img.set_pixel(x, y, c)
		img.save_png("res://assets/ninja/actors/Guard/%s.png" % f)
