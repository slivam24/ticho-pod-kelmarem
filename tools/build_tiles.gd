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


## Voda potoka (vlastní): dva odstíny modré, světlé vlnky a odlesky podle varianty, kraje tmavší, ať potok nesplývá v plochu.
func water(v: int) -> Image:
	var img := blank()
	rect(img, 0, 0, 16, 16, Color("3576a8"))
	for y in 16:
		for x in 16:
			if (x * 7 + y * 13 + v * 5) % 11 == 0:
				px(img, x, y, Color("2c6594"))
	var waves := [[2, 3, 5], [9, 7, 4], [4, 12, 6]]
	for i in waves.size():
		var w: Array = waves[(i + v) % waves.size()]
		var x0: int = (w[0] + v * 3) % 12
		rect(img, x0, w[1], w[2], 1, Color("7fb9e0"))
		rect(img, x0 + 1, w[1] - 1, w[2] - 2, 1, Color("5b9cce"))
	px(img, (5 + v * 4) % 16, (10 + v * 3) % 16, Color("d8eef8"))
	return img


## Travnatá zem (vlastní): zelený základ, tmavší skvrny a světlá stébla podle varianty.
func meadow(v: int) -> Image:
	var img := blank()
	rect(img, 0, 0, 16, 16, Color("5a8a3a"))
	for y in 16:
		for x in 16:
			var h := (x * 31 + y * 17 + v * 7) % 23
			if h == 0 or h == 9:
				px(img, x, y, Color("4b7631"))
			elif h == 5 and y > 0:
				px(img, x, y, Color("7aa94c"))
				px(img, x, y - 1, Color("6b9a43"))
	if v == 2:
		px(img, 4, 11, Color("e8d26a"))  # drobný kvítek
		px(img, 11, 4, Color("f2f2f2"))
	elif v == 3:  # kamínky
		for p in [[3, 5], [12, 10], [7, 13]]:
			rect(img, p[0], p[1], 2, 1, Color("9aa08a"))
			px(img, p[0], p[1] + 1, Color("4b5a3a"))
	elif v == 4:  # trs jetele
		for p in [[9, 7], [10, 6], [11, 7], [10, 8], [4, 3], [5, 2]]:
			px(img, p[0], p[1], Color("3f6a2a"))
		px(img, 10, 7, Color("8ab85a"))
	elif v == 5:  # modré a bílé kvítky
		px(img, 3, 9, Color("7ab0e8"))
		px(img, 12, 13, Color("f2f2f2"))
		px(img, 8, 3, Color("7ab0e8"))
	return img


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
		building_style(s, styles[s], Color("e8d3a8") if s != 4 else Color("a6a09a"))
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
	add("creek", water(0), true)  # potok v lese (K2-M5), na konci, aby se starým dlaždicím nezměnila pozice v atlasu
	add("creek", water(1), true)  # varianty vlnek (oko nevidí opakující se dlaždici)
	add("creek", water(2), true)
	for v in 3:
		add("meadow", meadow(v))  # travnatá zem v lese (vlastní), vesnice zůstává udusaná hlína; "grass" je ozdoba trsu
	building_style(5, ["4f9a8a", "356b60", "76c2b0"], Color("f0ebe0"))  # kostel Svitu (K2-M6): bílá omítka, měděná zelenomodrá střecha; na konci kvůli pozicím v atlasu
	add("grave", grave(), true)
	for v in 2:
		add("field", field(v))  # pole na statku (K2-M6), na konci kvůli pozicím v atlasu
	add("palisade", palisade(), true)  # palisáda kolem vesnice (K2-M7), na konci kvůli pozicím v atlasu
	add("device", device(), true)  # přístroj Hlubinné říše v zakázané části lesa (K2-M7)
	# Revize vzhledu 20. 12. 2026 (na konci kvůli pozicím v atlasu): rozeklané okraje mezi podlahami, víc druhů trávy a stromů
	for v in [3, 4, 5]:
		add("meadow", meadow(v))
	for v in 4:
		add("path", path(v))  # vyšlapaná cesta (vlastní) místo pravidelné dlažby
	for v in 4:
		add("yard", over(first("yard"), yard_detail(v)))
	for c in [["e0504a", 1], ["f6c453", 2], ["f2f2f2", 3], ["7ab0e8", 4]]:
		add("flowers", flower_patch(Color(c[0]), c[1]))
	edge_tiles("path", "meadow", "blend", Color("6b8a3a"))
	edge_tiles("path", "yard", "blend", Color("5e6a3a"))
	edge_tiles("creek", "meadow", "blend", Color("b8a478"))
	edge_tiles("creek", "path", "blend", Color("b8a478"))
	edge_tiles("field", "meadow", "blend", Color("4b7631"))
	edge_tiles("yard", "wall", "shade")
	trees()
	save("prison")



## Budova jednoho stylu: střecha 3×3, stěny s oknem a dveře (b<S>.*).
func building_style(s: int, col: Array, plaster: Color) -> void:
	var r := roof(Color(col[0]), Color(col[1]), Color(col[2]))
	var parts := ["r_tl", "r_t", "r_tr", "r_l", "r_c", "r_r", "r_bl", "r_b", "r_br"]
	for i in 9:
		add("b%d.%s" % [s, parts[i]], r.get_region(Rect2i((i % 3) * 16, (i / 3) * 16, 16, 16)), true)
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


## Pole na statku (K2-M6): hnědé brázdy s řádky zelených klíčků; varianta 1 s klasy.
func field(v: int) -> Image:
	var img := blank()
	rect(img, 0, 0, 16, 16, Color("7a5634"))
	for y in [3, 7, 11, 15]:
		rect(img, 0, y, 16, 1, Color("5e3f25"))
	for y in [1, 5, 9, 13]:
		for x in range((y / 4) % 2, 16, 3):
			px(img, x, y, Color("6f9a3a"))
			px(img, x, y - 1, Color("8ab84a") if v == 0 else Color("d8b85a"))
	return img


## Palisáda (K2-M7, docs: dalsi-plany 9.13): tři zašpičatělé kůly s příčným trámem.
func palisade() -> Image:
	var img := blank()
	var wood := Color("8a5a32")
	for x0 in [0, 5, 11]:
		var w := 5 if x0 != 11 else 5
		rect(img, x0, 3, w, 13, wood if x0 != 5 else wood.darkened(0.12))
		rect(img, x0 + 1, 1, w - 2, 2, wood)
		px(img, x0 + 2, 0, wood.lightened(0.1))
		rect(img, x0, 3, 1, 13, wood.darkened(0.35))
		rect(img, x0 + w - 1, 3, 1, 13, wood.lightened(0.15))
	rect(img, 0, 9, 16, 2, Color("5e3f25"))
	rect(img, 0, 15, 16, 1, Color("4a3020"))
	return img


## Přístroj Hlubinné říše (K2-M7, 9.11): tmavý kamenný obelisk s tyrkysovými žilkami jako Temný opál, kolem tmavá mlha.
func device() -> Image:
	var img := blank()
	var st := Color("2a2438")
	ellipse(img, 8, 14, 7, 2, 0.5, Color("4a4560"), Color("3a3550"))
	rect(img, 5, 3, 6, 11, st)
	rect(img, 6, 1, 4, 2, st)
	px(img, 7, 0, st)
	px(img, 8, 0, st)
	rect(img, 5, 3, 1, 11, st.lightened(0.15))
	rect(img, 10, 3, 1, 11, Color("141020"))
	for p in [[7, 4], [8, 5], [8, 6], [7, 7], [7, 8], [8, 9], [9, 10], [7, 11]]:
		px(img, p[0], p[1], Color("5ad0c8"))
	px(img, 8, 2, Color("dfe6ee"))
	return img


## Hřbitov (K2-M6): kamenný náhrobek se znamením Svitu (kruh světla) v trávě.
func grave() -> Image:
	var img := blank()
	var st := Color("8f8a86")
	rect(img, 4, 3, 8, 11, st)
	rect(img, 5, 2, 6, 1, st)
	rect(img, 4, 3, 1, 11, st.lightened(0.15))
	rect(img, 11, 3, 1, 11, st.darkened(0.3))
	ellipse(img, 8, 7.5, 2.6, 2.6, 0.35, st.darkened(0.35), st)
	rect(img, 3, 14, 10, 1, Color("4f6b34"))
	px(img, 2, 13, Color("6f8f45"))
	px(img, 13, 13, Color("6f8f45"))
	return img


func mine() -> void:
	tiles.clear()
	base_row("base_mine")
	var b := sheet("base_mine")
	var floor := cave_floor(b.get_region(Rect2i(48, 0, 16, 16)), 0)  # vlastní zrnitá hlína místo vzorku, který se opakoval v mřížce
	variants("floor", floor, [cave_detail(0)])  # dřív velký šedý kámen, který v mřížce působil jako překážka
	var wall := rock_top(b.get_region(Rect2i(64, 0, 16, 16)), 1)  # vlastní nepravidelné kameny místo pravidelné dlažby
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
	# Revize vzhledu 20. 12. 2026: skála nepravidelně zasahuje do štoly, pod čelem stín; dungeon jen stín
	for v in 4:
		add("floor", over(cave_floor(b.get_region(Rect2i(48, 0, 16, 16)), v + 1), cave_detail(v)))
	for v in 3:
		add("wall", rock_top(b.get_region(Rect2i(64, 0, 16, 16)), v + 2), true)
	edge_tiles("floor", "wall", "cave", Color("3a3032"))
	edge_tiles("dfloor", "dwall", "shade")
	save("mine")


## První dlaždice daného jména (obrázek), pro okraje.
func first(name: String) -> Image:
	for t in tiles:
		if t[0] == name:
			return t[1]
	push_error("chybí dlaždice " + name)
	return blank()


## Okraje podlahy "top" u sousední podlahy "under" (MapData je kreslí místo top): "top~under.<maska>" (N=1, E=2, S=4, W=8)
## a vnitřní rohy "top~under.c<roh>" (0 SV, 1 JV, 2 JZ, 3 SZ). Režim blend: sousední podlaha zasahuje nepravidelně dovnitř
## s lemem "rim"; shade: jen stín u zdi; cave: skála zasahuje z boků a zdola, pod čelem (sever) stín. Dvě varianty každého.
## Hloubka okraje se vlní sinusovkami s nulou na krajích dlaždice, takže okraje sousedních dlaždic na sebe navazují.
func edge_tiles(top: String, under: String, mode: String, rim := Color(0, 0, 0, 0)) -> void:
	var t_img := first(top)
	var u_img := first(under)
	for v in 2:
		for mask in range(1, 16):
			add("%s~%s.%d" % [top, under, mask], edge_img(t_img, u_img, mask, -1, v, mode, rim), tiles.any(func(t): return t[0] == top and t[2]))
		if mode != "shade":
			for c in 4:
				add("%s~%s.c%d" % [top, under, c], edge_img(t_img, u_img, 0, c, v, mode, rim), tiles.any(func(t): return t[0] == top and t[2]))


func edge_img(top: Image, under: Image, mask: int, corner: int, v: int, mode: String, rim: Color) -> Image:
	var out := top.duplicate()
	for y in 16:
		for x in 16:
			var inside := 99.0  # záporné: pixel patří sousední podlaze
			var shade := 0.0
			for s in 4:
				if mask & (1 << s) == 0:
					continue
				var dist: float = [y, 15 - x, 15 - y, x][s] + 0.5
				var t: float = [x, y, x, y][s] + 0.5
				var depth := 1.3 + 0.7 * sin(PI * t * (1 + (v + s) % 3) / 16.0) + 0.5 * sin(PI * t * (2 + (v * 3 + s) % 3) / 16.0)
				if mode == "shade" or (mode == "cave" and s == 0):
					var sd: float = [6.0, 2.5, 1.5, 2.5][s] + depth * 0.4
					if dist < sd:
						shade = maxf(shade, (1.0 - dist / sd) * [0.55, 0.3, 0.2, 0.3][s])
				else:
					var a := dist - depth
					var k := 3.0  # hladké sjednocení: kulaté rohy tam, kde se potkají dva okraje
					var hh := maxf(k - absf(a - inside), 0.0) / k
					inside = minf(inside, a) - hh * hh * k / 4.0
			if corner >= 0:
				var cp: Vector2 = [Vector2(16, 0), Vector2(16, 16), Vector2(0, 16), Vector2(0, 0)][corner]
				inside = minf(inside, Vector2(x + 0.5, y + 0.5).distance_to(cp) - 2.6 - 0.8 * v)
			if inside < 0.0:
				out.set_pixel(x, y, under.get_pixel(x, y))
			elif inside < 1.0:
				out.set_pixel(x, y, rim if rim.a > 0 else top.get_pixel(x, y).darkened(0.18))
			if shade > 0.0:
				out.set_pixel(x, y, out.get_pixel(x, y).darkened(shade))
	return out


## Stromy (díly tree.x.y): původní, zrcadlený, tmavší a zrcadlený tmavší, vlastní smrk. tree.fill je keř na místo, kam se
## celý strom nevejde (MapData posouvá liché řady stromů v lese, ať nestojí v mřížce).
func trees() -> void:
	var base := cut("TilesetNature", 6, 8, 2, 2)
	var dark := hue(base, 0.05, 0.82)
	for img in [flipped(base), dark, flipped(dark), pine()]:
		add_parts("tree", img)
	add("tree.fill", cut("TilesetNature", 0, 10), true)
	add("tree.fill", cut("TilesetNature", 1, 10), true)


func flipped(img: Image) -> Image:
	var out: Image = img.duplicate()
	out.flip_x()
	return out


## Zelené pixely posune v odstínu a ztmaví (jiný druh listnáče).
func hue(img: Image, shift: float, val: float) -> Image:
	var out: Image = img.duplicate()
	for y in out.get_height():
		for x in out.get_width():
			var c := out.get_pixel(x, y)
			if c.a > 0.5 and c.h > 0.15 and c.h < 0.45 and c.s > 0.2:
				c.h += shift
				c.v *= val
				out.set_pixel(x, y, c)
	return out


## Trs kvítků (vlastní): čtyři kvítky jedné barvy se žlutým středem a lístky.
func flower_patch(petal: Color, seed_: int) -> Image:
	rng.seed = seed_ * 31
	var img := blank()
	for i in 4:
		var cx := rng.randi_range(3, 12)
		var cy := rng.randi_range(3, 12)
		px(img, cx - 1, cy + 2, Color("4b7631"))
		px(img, cx + 1, cy + 2, Color("6b9a43"))
		px(img, cx, cy + 2, Color("3f6a2a"))
		for d in [Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, 1)]:
			px(img, cx + d.x, cy + d.y, petal)
		px(img, cx, cy, Color("f6c453") if petal != Color("f6c453") else Color("e8742c"))
	return img


## Vyšlapaná cesta (vlastní): písčitá hlína, zrnitost a podle varianty kamínky.
func path(v: int) -> Image:
	var img := blank()
	img.fill(Color("c8a46c"))
	for y in 16:
		for x in 16:
			var h := (x * 37 + y * 61 + v * 53 + x * y * 7) % 29
			if h < 3:
				px(img, x, y, Color("b38e5c"))
			elif h == 7:
				px(img, x, y, Color("d9b981"))
	for p in [[], [[3, 4], [11, 12]], [[8, 7]], [[5, 11], [12, 3], [2, 14]]][v]:
		rect(img, p[0], p[1], 2, 1, Color("ddd4c2"))
		rect(img, p[0], p[1] + 1, 2, 1, Color("9a7a50"))
	return img


## Drobnosti na hlíně vesnice: stébla a kamínek (přes původní dlaždici).
func yard_detail(v: int) -> Image:
	var img := blank()
	for p in [[[4, 6], [10, 12]], [[12, 4]], [[7, 9]], [[3, 13], [13, 3], [9, 6]]][v]:
		px(img, p[0], p[1], Color("7a8a40"))
		px(img, p[0] + 1, p[1] - 1, Color("8a9a48"))
		px(img, p[0] - 1, p[1] - 1, Color("6a7a38"))
	if v % 2 == 1:
		rect(img, 5, 10, 2, 1, Color("a8a898"))
		px(img, 5, 11, Color("4e4a3a"))
	return img


## Podlaha štoly (vlastní): průměrná barva původní dlaždice, zrnitost podle varianty.
func cave_floor(src: Image, v: int) -> Image:
	var sum := Color(0, 0, 0, 0)
	for y in 16:
		for x in 16:
			sum += src.get_pixel(x, y) / 256.0
	var c := Color(sum.r, sum.g, sum.b)
	var img := blank()
	img.fill(c)
	for y in 16:
		for x in 16:
			var h := (x * 41 + y * 67 + v * 29 + x * y * 5) % 31
			if h < 3:
				px(img, x, y, c.darkened(0.12))
			elif h == 9:
				px(img, x, y, c.lightened(0.1))
			elif h == 17:
				px(img, x, y, c.darkened(0.22))
	return img


## Drobnosti na podlaze štoly: kamínky, prasklina, tmavá skvrna.
func cave_detail(v: int) -> Image:
	var img := blank()
	match v:
		0:
			for p in [[3, 4], [11, 9], [6, 13]]:
				rect(img, p[0], p[1], 2, 1, Color("8a7a6a"))
				px(img, p[0], p[1] + 1, Color("4a3e3a"))
		1:
			for p in [[2, 7], [3, 7], [4, 8], [5, 8], [6, 9], [7, 9], [8, 8], [9, 10], [10, 10]]:
				px(img, p[0], p[1], Color("5a4a42"))
		2:
			for y in range(5, 11):
				for x in range(4, 12):
					if (x - 8) * (x - 8) + (y - 8) * (y - 8) * 2 < 14:
						px(img, x, y, Color(0.2, 0.15, 0.12, 0.25))
		3:
			rect(img, 9, 3, 1, 1, Color("8a7a6a"))
			rect(img, 4, 11, 3, 1, Color("7a6a5a"))
			px(img, 5, 12, Color("4a3e3a"))
	return img


## Temeno skály (vlastní): kameny různé velikosti v barvě původní dlaždice, světlo nahoře vlevo, stín dole vpravo.
## Kameny nesahají na kraj dlaždice, takže spáry navazují.
func rock_top(src: Image, seed_: int) -> Image:
	var sum := Color(0, 0, 0, 0)
	for y in 16:
		for x in 16:
			sum += src.get_pixel(x, y) / 256.0
	var c := Color(sum.r, sum.g, sum.b)
	rng.seed = seed_ * 7919
	var img := blank()
	img.fill(c.darkened(0.3))
	var used := {}
	for i in 30:
		var cx := rng.randf_range(2.0, 14.0)
		var cy := rng.randf_range(2.0, 14.0)
		var rx := rng.randf_range(1.8, 3.8)
		var ry := rng.randf_range(1.4, 2.8)
		var cells := []
		var free := true
		for y in range(1, 15):
			for x in range(1, 15):
				if pow((x + 0.5 - cx) / rx, 2) + pow((y + 0.5 - cy) / ry, 2) <= 1.0:
					cells.append(Vector2i(x, y))
					for d in [Vector2i.ZERO, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
						free = free and not used.has(Vector2i(x, y) + d)
		if not free or cells.size() < 4:
			continue
		var tone := c.lightened(rng.randf_range(-0.05, 0.1))
		for p in cells:
			used[p] = true
			var nx: float = (p.x + 0.5 - cx) / rx
			var ny: float = (p.y + 0.5 - cy) / ry
			img.set_pixelv(p, tone.lightened(0.18) if nx + ny < -0.9 else (tone.darkened(0.25) if nx + ny > 0.9 else tone))
	return img


## Smrk 2×2 (vlastní): tři patra větví, světlo zleva, kmen.
func pine() -> Image:
	var img := blank(32, 32)
	rect(img, 14, 24, 4, 7, Color("6e3b2c"))
	rect(img, 14, 24, 1, 7, Color("965340"))
	for tier in 3:
		var top := 1 + tier * 7
		var hw := 6 + tier * 3
		for r in 10:
			var w := int(round(hw * (r + 1) / 10.0))
			rect(img, 16 - w, top + r, 2 * w, 1, Color("3f7a45"))
			rect(img, 16 - w, top + r, maxi(1, w / 2), 1, Color("5a9a55"))
			rect(img, 16 + w / 2, top + r, w - w / 2, 1, Color("2f5a35"))
		for x in range(17 - hw, 16 + hw, 3):
			px(img, x, top + 10, Color("2f5a35"))
	return outline(img)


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
	interior()
	# ložiska: bohaté (oranžová a bílá) a chudé (jen oranžová), viz scripts/vein.gd
	cut("TilesetNature", 4, 14).save_png("res://assets/ninja/objects/OreRich.png")
	cut("TilesetNature", 5, 14).save_png("res://assets/ninja/objects/OrePoor.png")
	guard_look()
	priest_look()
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


## Kněžka Vlasta (K2-M6): žena z balíčku v bílém rouchu (modré šaty zesvětlené skoro do bílé).
func priest_look() -> void:
	DirAccess.make_dir_recursive_absolute("res://assets/ninja/actors/Priestess")
	for f in ["SpriteSheet", "Faceset"]:
		var img := Image.load_from_file("res://assets/ninja/actors/Woman/%s.png" % f)
		img.convert(Image.FORMAT_RGBA8)
		for y in img.get_height():
			for x in img.get_width():
				var c := img.get_pixel(x, y)
				if c.a < 0.5 or c.s < 0.15 or c.h < 0.45 or c.h > 0.75:
					continue
				c.s *= 0.12
				c.v = lerpf(c.v, 1.0, 0.55)
				img.set_pixel(x, y, c)
		img.save_png("res://assets/ninja/actors/Priestess/%s.png" % f)


## Oltář Svitu 2×1: kamenný stůl s bílým plátnem, zlatý kruh světla a dvě svíce.
func altar() -> Image:
	var img := blank(32, 16)
	var stone := Color("9c948a")
	rect(img, 1, 6, 30, 9, stone)
	rect(img, 1, 14, 30, 1, stone.darkened(0.35))
	rect(img, 0, 4, 32, 4, Color("f2ede2"))
	rect(img, 0, 7, 32, 1, Color("cfc6b4"))
	rect(img, 12, 8, 8, 6, Color("f2ede2"))
	ellipse(img, 16, 10.5, 2.6, 2.6, 0.35, Color("e8b04a"), Color("f2ede2"))
	for x in [4, 26]:
		rect(img, x, 1, 2, 3, Color("f6f0d8"))
		px(img, x, 0, Color("ffd27a"))
		px(img, x + 1, 0, Color("ffb347"))
	return img


# --- interiéry (vlastní kresby, zadal uživatel 7. 12. 2026: místnosti bohatší a čitelnější) -----------------

const WD := Color("9a6a44")  # dřevo
const WL := Color("c48e5c")  # světlé dřevo
const WK := Color("6a4430")  # tmavé dřevo
const WKK := Color("4a2e22")


## Obdélník se světlou horní a tmavou dolní hranou (prkno, deska).
func slab(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	rect(img, x, y, w, h, c)
	rect(img, x, y, w, 1, c.lightened(0.16))
	rect(img, x, y + h - 1, w, 1, c.darkened(0.25))


## Výřez dílu ze širšího obrázku (stůl, lavice): obrys se kreslí na celku, díly pak navazují bez švu.
func part(img: Image, x: int, y: int) -> Image:
	return img.get_region(Rect2i(x * 16, y * 16, 16, 16))


## Ztmaví pixely v elipse (skvrna, saze): ellipse() barvu nahrazuje, průhledná by udělala díru.
func shade(img: Image, cx: float, cy: float, rx: float, ry: float, amount: float) -> void:
	for y in img.get_height():
		for x in img.get_width():
			if pow((x + 0.5 - cx) / rx, 2) + pow((y + 0.5 - cy) / ry, 2) <= 1.0:
				img.set_pixel(x, y, img.get_pixel(x, y).darkened(amount))


## Prkenná podlaha: vodorovná prkna po 4 px, spáry, konce prken a léta, každá varianta jinak.
func wood_floor(base: Color, seed_: int, extra := "") -> Image:
	rng.seed = seed_
	var img := blank()
	for row in 4:
		var c := base.darkened(rng.randf_range(0.0, 0.08)) if row % 2 else base.lightened(rng.randf_range(0.0, 0.05))
		rect(img, 0, row * 4, 16, 4, c)
		rect(img, 0, row * 4, 16, 1, c.lightened(0.08))
		rect(img, 0, row * 4 + 3, 16, 1, c.darkened(0.3))
		var j := rng.randi_range(1, 14)
		rect(img, j, row * 4, 1, 3, c.darkened(0.3))
		for k in 3:
			rect(img, rng.randi_range(0, 13), row * 4 + rng.randi_range(1, 2), rng.randi_range(2, 4), 1, c.darkened(0.09))
	match extra:
		"knot":
			ellipse(img, 9, 6, 2, 1.2, 0.0, base.darkened(0.35), base.darkened(0.35))
			px(img, 9, 6, base.darkened(0.5))
		"nails":
			for p in [[3, 1], [3, 5], [12, 9], [12, 13]]:
				px(img, p[0], p[1], Color("3a3030"))
		"stain":
			shade(img, 7, 9, 4, 2.5, 0.14)
	return img


## Kamenná dlažba: dvě řady kamenů různé šířky, spáry, světlá hrana a stín.
func flagstones(base: Color, mortar: Color, seed_: int, extra := "") -> Image:
	rng.seed = seed_
	var img := blank()
	img.fill(mortar)
	for row in 2:
		var x := -rng.randi_range(0, 4)
		while x < 16:
			var w := rng.randi_range(5, 9)
			var c := base.darkened(rng.randf_range(-0.06, 0.1))
			rect(img, x + 1, row * 8 + 1, w - 1, 7, c)
			rect(img, x + 1, row * 8 + 1, w - 1, 1, c.lightened(0.12))
			rect(img, x + 1, row * 8 + 7, w - 1, 1, c.darkened(0.14))
			if rng.randf() < 0.3:
				px(img, x + rng.randi_range(2, w - 2), row * 8 + rng.randi_range(3, 5), c.darkened(0.18))
			x += w
	match extra:
		"crack":
			for p in [[4, 3], [5, 4], [5, 5], [6, 6], [7, 6], [8, 7]]:
				px(img, p[0], p[1], mortar.darkened(0.2))
		"soot":
			shade(img, 8, 8, 6, 4, 0.18)
	return img


## Udusaná hlína se slámou (goblinův kout).
func dirt_floor(seed_: int, straw := 3) -> Image:
	rng.seed = seed_
	var img := blank()
	img.fill(Color("7a5a3e"))
	for i in 14:
		px(img, rng.randi_range(0, 15), rng.randi_range(0, 15), Color("6a4c34") if i % 2 else Color("8a6a4a"))
	for i in straw:
		var x := rng.randi_range(0, 12)
		var y := rng.randi_range(1, 14)
		var d := 1 if rng.randf() < 0.5 else -1
		for k in 4:
			px(img, x + k, y + (k * d) / 2, Color("d8b85a") if k % 2 else Color("b8984a"))
	return img


## Čelo zdi: omítka nahoře, trám, dřevěný obklad dole. extra: prasklina, skvrna.
func plaster_wall(seed_: int, extra := "") -> Image:
	rng.seed = seed_
	var plaster := Color("e2d2b2")
	var img := blank()
	img.fill(plaster)
	for i in 10:
		px(img, rng.randi_range(0, 15), rng.randi_range(3, 8), plaster.darkened(rng.randf_range(0.04, 0.1)))
	rect(img, 0, 0, 16, 2, WK)
	rect(img, 0, 2, 16, 1, plaster.darkened(0.22))
	rect(img, 0, 9, 16, 7, WD)
	for x in range(0, 16, 4):
		rect(img, x, 10, 1, 5, WD.darkened(0.25))
		rect(img, x + 1, 10, 1, 5, WD.lightened(0.08))
	rect(img, 0, 9, 16, 1, WL)
	rect(img, 0, 14, 16, 2, WKK)
	match extra:
		"crack":
			for p in [[10, 3], [10, 4], [11, 5], [11, 6], [12, 7]]:
				px(img, p[0], p[1], plaster.darkened(0.35))
		"stain":
			ellipse(img, 5, 6, 3, 2, 0.0, Color("c8b48c"), Color("bba67c"))
	return img


## Čelo zdi z kamene se sazemi (dílna).
func stone_wall(seed_: int) -> Image:
	var img := bricks(Color("8e8378"), Color("4e4640"), Color("aa9e90"), seed_)
	rect(img, 0, 0, 16, 2, WK)
	for y in range(2, 7):
		for x in 16:
			var c := img.get_pixel(x, y)
			img.set_pixel(x, y, c.darkened(0.22 - (y - 2) * 0.04))
	return img


## Čelo zdi ze srubu (kout goblina): vodorovné kmeny se suky.
func log_wall(seed_: int) -> Image:
	rng.seed = seed_
	var img := blank()
	for row in 4:
		var c := Color("7a5236").darkened(rng.randf_range(0.0, 0.1))
		rect(img, 0, row * 4, 16, 4, c)
		rect(img, 0, row * 4, 16, 1, c.lightened(0.15))
		rect(img, 0, row * 4 + 3, 16, 1, c.darkened(0.4))
		if rng.randf() < 0.5:
			px(img, rng.randi_range(2, 13), row * 4 + 2, c.darkened(0.35))
	rect(img, 0, 14, 16, 2, Color("2e1e16"))
	return img


## Temeno zdi v interiéru: tmavé s jemnou kresbou, ať nepůsobí jako díra.
func wall_top(base: Color) -> Image:
	var img := blank()
	img.fill(base)
	rect(img, 0, 0, 16, 1, base.lightened(0.12))
	rect(img, 0, 0, 1, 16, base.lightened(0.06))
	for p in [[4, 5], [11, 10], [7, 13]]:
		px(img, p[0], p[1], base.lightened(0.08))
	return img


## Jídelní stůl 3×2 (horní řada deska, spodní deska s čelem a nohami). Díly .l/.m/.r se natahují.
func long_table() -> Image:
	var img := blank(48, 32)
	rect(img, 1, 4, 46, 20, WL)
	for y in range(6, 24, 3):
		rect(img, 1, y, 46, 1, WL.darkened(0.12))
	rect(img, 1, 4, 46, 1, WL.lightened(0.2))
	rect(img, 1, 24, 46, 3, WD.darkened(0.15))
	rect(img, 2, 27, 3, 4, WK)
	rect(img, 43, 27, 3, 4, WK)
	rect(img, 6, 27, 36, 2, Color(0, 0, 0, 0.18))
	return outline(img)


## Předmět na stůl (miska s kaší, hrnek, chléb, svíčka) přes díl desky.
func on_table(base: Image, what: String) -> Image:
	var img := base.duplicate()
	match what:
		"bowl":
			ellipse(img, 8, 9, 4, 2.6, 0.0, Color("8a8a8a"), Color("8a8a8a"))
			ellipse(img, 8, 8.5, 3, 1.6, 0.0, Color("e8d8a8"), Color("e8d8a8"))
			px(img, 7, 8, Color("fff4d0"))
		"mug":
			rect(img, 6, 6, 4, 5, Color("8a5a3a"))
			rect(img, 6, 6, 4, 1, Color("d8c8a0"))
			rect(img, 10, 7, 1, 3, Color("6a4430"))
		"bread":
			ellipse(img, 8, 9, 5, 2.8, 0.0, Color("b8783a"), Color("d89a50"))
			rect(img, 6, 8, 1, 2, Color("8a5a2a"))
			rect(img, 9, 8, 1, 2, Color("8a5a2a"))
		"candle":
			rect(img, 7, 5, 3, 6, Color("f0e8d0"))
			px(img, 8, 3, Color("f6c453"))
			px(img, 8, 4, Color("e8742c"))
			ellipse(img, 8.5, 11, 3, 1.2, 0.0, Color("8d977f"), Color("8d977f"))
		"papers":
			rect(img, 3, 6, 7, 6, Color("efe6cf"))
			rect(img, 4, 8, 5, 1, Color("9a8a70"))
			rect(img, 4, 10, 4, 1, Color("9a8a70"))
			rect(img, 8, 5, 6, 5, Color("e2d6b8"))
			rect(img, 9, 7, 4, 1, Color("9a8a70"))
	return outline(img)


## Lavice 3×1 (sedák z prken, nohy, stín).
func long_bench() -> Image:
	var img := blank(48, 16)
	slab(img, 1, 5, 46, 5, WD)
	rect(img, 1, 7, 46, 1, WD.darkened(0.12))
	rect(img, 3, 10, 2, 4, WK)
	rect(img, 43, 10, 2, 4, WK)
	rect(img, 6, 11, 36, 1, Color(0, 0, 0, 0.18))
	return outline(img)


## Výdejní pult 3×1: deska a prkenné čelo.
func counter_img() -> Image:
	var img := blank(48, 16)
	rect(img, 0, 6, 48, 10, WD.darkened(0.1))
	for x in range(0, 48, 4):
		rect(img, x, 8, 1, 8, WD.darkened(0.35))
	slab(img, 0, 2, 48, 5, WL)
	rect(img, 0, 15, 48, 1, WKK)
	return outline(img)


func on_counter(base: Image, what: String) -> Image:
	var img := base.duplicate()
	match what:
		"pot":
			ellipse(img, 8, 3, 5, 2.5, 0.0, Color("3c4146"), Color("5a6066"))
			ellipse(img, 8, 2.6, 3.6, 1.4, 0.0, Color("c8a060"), Color("e0c080"))
			px(img, 6, 0, Color("e8e8e8"))
			px(img, 10, 0, Color("e8e8e8"))
		"bowls":
			for i in 3:
				ellipse(img, 4 + i * 4, 3.5, 2.2, 1.4, 0.0, Color("9a9a9a"), Color("c0c0c0"))
		"loaves":
			ellipse(img, 5, 3, 3.5, 2, 0.0, Color("b8783a"), Color("d89a50"))
			ellipse(img, 11, 3.5, 3.5, 2, 0.0, Color("b8783a"), Color("d89a50"))
	return outline(img)


## Velký psací stůl 3×2 (Valek): deska s papíry, kalamářem a svíčkou, šuplíky na čele.
func big_desk() -> Image:
	var img := blank(48, 32)
	rect(img, 1, 3, 46, 20, WK.lightened(0.1))
	for y in range(5, 23, 3):
		rect(img, 1, y, 46, 1, WK)
	rect(img, 1, 3, 46, 1, WD)
	rect(img, 1, 23, 46, 7, WK.darkened(0.15))
	for x in [4, 34]:
		rect(img, x, 24, 10, 5, WK)
		rect(img, x + 4, 26, 2, 1, Color("d8b060"))
	rect(img, 5, 6, 10, 8, Color("efe6cf"))
	rect(img, 6, 8, 7, 1, Color("9a8a70"))
	rect(img, 6, 10, 6, 1, Color("9a8a70"))
	rect(img, 6, 12, 5, 1, Color("9a8a70"))
	rect(img, 9, 9, 9, 9, Color("e6dcc2"))
	rect(img, 11, 11, 5, 1, Color("9a8a70"))
	rect(img, 11, 13, 4, 1, Color("9a8a70"))
	ellipse(img, 15, 15, 2, 1.5, 0.0, Color("b8483a"), Color("d0604a"))  # pečeť
	rect(img, 25, 8, 4, 4, Color("2a2a3a"))
	rect(img, 26, 5, 1, 4, Color("e8e8e8"))
	rect(img, 38, 6, 3, 7, Color("f0e8d0"))
	px(img, 39, 4, Color("f6c453"))
	px(img, 39, 5, Color("e8742c"))
	rect(img, 30, 15, 8, 5, Color("6a4430"))  # kniha
	rect(img, 31, 16, 6, 3, Color("8a5a3a"))
	return outline(img)


func chair() -> Image:
	var img := blank()
	slab(img, 4, 1, 8, 6, WD)
	rect(img, 4, 7, 8, 1, WK)
	slab(img, 3, 8, 10, 4, WL)
	rect(img, 4, 12, 1, 3, WK)
	rect(img, 11, 12, 1, 3, WK)
	return outline(img)


func stool() -> Image:
	var img := blank()
	ellipse(img, 8, 8, 5, 3, 0.0, WD, WL)
	rect(img, 5, 11, 1, 3, WK)
	rect(img, 10, 11, 1, 3, WK)
	return outline(img)


## Koberec 3×2 (neblokuje): okraj se vzorem, střed s ornamentem.
func rug(base: Color, border: Color) -> Image:
	var img := blank(48, 32)
	rect(img, 1, 2, 46, 28, border)
	rect(img, 3, 4, 42, 24, base)
	for x in range(5, 44, 4):
		px(img, x, 3, base.lightened(0.3))
		px(img, x, 28, base.lightened(0.3))
	ellipse(img, 24, 16, 10, 7, 0.6, border, base.darkened(0.15))
	ellipse(img, 24, 16, 4, 3, 0.0, Color("e8c060"), Color("e8c060"))
	for c in [[8, 9], [40, 9], [8, 23], [40, 23]]:
		rect(img, c[0] - 1, c[1] - 1, 3, 3, border)
	return img


## Pec 2×2 (vysoké díly, horní půlka přes zeď): cihlový klenutý ústí s ohněm, komín.
func oven_img() -> Image:
	var img := blank(32, 32)
	rect(img, 11, 0, 10, 8, Color("6e675f"))
	rect(img, 11, 0, 10, 1, Color("9c948a"))
	ellipse(img, 16, 20, 15, 13, 0.0, Color("b0563a"), Color("b0563a"))
	rect(img, 1, 20, 30, 12, Color("b0563a"))
	for y in range(9, 32, 3):
		for x in range(1 + 3 * ((y / 3) % 2), 31, 6):
			rect(img, x, y, 5, 1, Color("8a3e2a"))
	ellipse(img, 16, 24, 7, 6, 0.0, Color("2a1410"), Color("2a1410"))
	rect(img, 9, 24, 14, 7, Color("2a1410"))
	rect(img, 10, 25, 12, 6, Color("e8742c"))
	rect(img, 12, 27, 8, 4, Color("f6c453"))
	ellipse(img, 16, 28, 3, 1.5, 0.0, Color("b8783a"), Color("d89a50"))
	rect(img, 6, 30, 20, 2, Color("6e675f"))
	return outline(img)


## Káď na vydělávání: dřevěné škopky s obručemi a kůží v louhu.
func vat() -> Image:
	var img := blank()
	ellipse(img, 8, 9, 7, 6, 0.0, WD, WD)
	for x in range(2, 15, 3):
		rect(img, x, 6, 1, 8, WD.darkened(0.25))
	rect(img, 1, 8, 14, 1, Color("5a6066"))
	rect(img, 1, 12, 14, 1, Color("5a6066"))
	ellipse(img, 8, 6, 6, 3, 0.0, WK, Color("6e7a4a"))
	rect(img, 5, 5, 5, 2, Color("d2ac6c"))
	return outline(img)


## Šicí stůl 2×1: látka, kůže, cívky, nůžky.
func sewing_table() -> Image:
	var img := blank(32, 16)
	slab(img, 1, 2, 30, 9, WL)
	rect(img, 1, 11, 30, 2, WD.darkened(0.1))
	rect(img, 2, 13, 2, 3, WK)
	rect(img, 28, 13, 2, 3, WK)
	rect(img, 3, 3, 11, 7, Color("b8483a"))
	rect(img, 3, 3, 11, 1, Color("d0604a"))
	for x in range(4, 13, 2):
		px(img, x, 7, Color("f0e0c0"))
	rect(img, 16, 4, 7, 6, Color("d2ac6c"))
	for s in [[25, 4, "5f8a4a"], [28, 5, "4a6a9a"]]:
		rect(img, s[0], s[1], 2, 3, Color(s[2]))
		px(img, s[0], s[1] - 1, Color("d8c8a0"))
	px(img, 20, 8, Color("c0c0c8"))
	px(img, 21, 9, Color("c0c0c8"))
	px(img, 22, 8, Color("c0c0c8"))
	return outline(img)


## Pracovní stůl hrdiny 2×1: svěrák, kladivo, pilka, hobliny.
func workbench() -> Image:
	var img := blank(32, 16)
	slab(img, 1, 2, 30, 9, WD)
	for y in [5, 8]:
		rect(img, 1, y, 30, 1, WD.darkened(0.15))
	rect(img, 1, 11, 30, 2, WK)
	rect(img, 2, 13, 2, 3, WKK)
	rect(img, 28, 13, 2, 3, WKK)
	rect(img, 3, 2, 6, 5, Color("5a6066"))
	rect(img, 4, 3, 4, 1, Color("8d977f"))
	rect(img, 12, 5, 8, 1, WK)
	rect(img, 19, 3, 3, 4, Color("8d977f"))
	rect(img, 23, 7, 7, 2, Color("b6beb0"))
	for x in range(23, 30, 2):
		px(img, x, 9, Color("8d977f"))
	for p in [[14, 8], [16, 9], [11, 9]]:
		px(img, p[0], p[1], Color("e8c890"))
	return outline(img)


## Tabule zakázek 2×1 na zdi: rám, korek, papíry se špendlíky.
func notice_board() -> Image:
	var img := blank(32, 16)
	rect(img, 2, 2, 28, 11, WK)
	rect(img, 3, 3, 26, 9, Color("b88a58"))
	for p in [[5, 4, 6, 6], [13, 3, 7, 7], [22, 5, 5, 6]]:
		rect(img, p[0], p[1], p[2], p[3], Color("efe6cf"))
		rect(img, p[0] + 1, p[1] + 2, p[2] - 2, 1, Color("9a8a70"))
		rect(img, p[0] + 1, p[1] + 4, p[2] - 3, 1, Color("9a8a70"))
		px(img, p[0] + p[2] / 2, p[1], Color("d0403a"))
	return outline(img)


## Nářadí na zdi: prkno s kladivem, kleštěmi a pilou.
func tool_rack() -> Image:
	var img := blank()
	rect(img, 1, 3, 14, 2, WK)
	rect(img, 3, 5, 1, 7, WD)
	rect(img, 2, 5, 3, 2, Color("8d977f"))
	rect(img, 7, 5, 1, 8, Color("8d977f"))
	rect(img, 9, 5, 1, 8, Color("8d977f"))
	px(img, 8, 9, Color("5a6066"))
	rect(img, 11, 5, 3, 7, Color("b6beb0"))
	rect(img, 11, 5, 3, 2, WD)
	return outline(img)


## Police na zdi s hrnky a miskami.
func wall_shelf(seed_: int) -> Image:
	rng.seed = seed_
	var img := blank()
	slab(img, 0, 9, 16, 2, WD)
	var x := 1
	while x < 14:
		var c: Color = [Color("8a5a3a"), Color("9a9a9a"), Color("5f8a4a"), Color("c8a060"), Color("4a6a9a")][rng.randi() % 5]
		var h := rng.randi_range(3, 5)
		rect(img, x, 9 - h, 3, h, c)
		rect(img, x, 9 - h, 3, 1, c.lightened(0.25))
		x += 4
	return outline(img)


## Zavěšené pánve (kuchyně).
func pans() -> Image:
	var img := blank()
	rect(img, 1, 2, 14, 1, WK)
	for p in [[4, 4.0], [11, 3.0]]:
		rect(img, p[0], 3, 1, 3, Color("5a6066"))
		ellipse(img, p[0] + 0.5, 6 + p[1], p[1] + 1, p[1] + 1, 0.4, Color("3c4146"), Color("5a6066"))
	return outline(img)


## Mapa dolů na zdi.
func wall_map() -> Image:
	var img := blank()
	rect(img, 2, 2, 12, 10, Color("e2d0a0"))
	for p in [[4, 4], [5, 5], [6, 5], [7, 6], [8, 6], [9, 7], [10, 8], [5, 9], [6, 9]]:
		px(img, p[0], p[1], Color("8a5a3a"))
	px(img, 10, 9, Color("d0403a"))
	rect(img, 2, 2, 12, 1, Color("c8b07a"))
	return outline(img)


## Klíče na háčcích.
func keys() -> Image:
	var img := blank()
	rect(img, 2, 3, 12, 3, WK)
	for x in [4, 8, 12]:
		px(img, x, 6, Color("8d977f"))
		ellipse(img, x + 0.5, 8.5, 1.5, 1.5, 0.3, Color("d8b060"), Color(0, 0, 0, 0))
		rect(img, x, 10, 1, 3, Color("d8b060"))
	return outline(img)


## Lucerna na zdi (svícen).
func sconce() -> Image:
	var img := blank()
	rect(img, 7, 8, 2, 4, WK)
	rect(img, 5, 3, 6, 6, Color("3c4146"))
	rect(img, 6, 4, 4, 4, Color("f6c453"))
	px(img, 7, 5, Color("fff4c0"))
	return outline(img)


## Hromada polen.
func firewood() -> Image:
	var img := blank()
	for p in [[3, 9], [8, 9], [13, 9], [5.5, 5], [10.5, 5]]:
		ellipse(img, p[0], p[1] + 2, 3, 3, 0.35, Color("7a5236"), Color("c8a070"))
	return outline(img)


## Brus (kámen na kozlíku).
func grindstone() -> Image:
	var img := blank()
	rect(img, 3, 11, 10, 2, WD)
	rect(img, 3, 11, 1, 4, WK)
	rect(img, 12, 11, 1, 4, WK)
	ellipse(img, 8, 7, 5, 5, 0.45, Color("8e8378"), Color("aaa090"))
	rect(img, 8, 6, 5, 1, WK)
	return outline(img)


## Bedna s rudou.
func ore_crate() -> Image:
	var img := blank()
	slab(img, 1, 5, 14, 10, WD)
	rect(img, 1, 9, 14, 1, WK)
	for p in [[4, 3], [7, 2], [10, 3], [6, 4]]:
		rect(img, p[0], p[1], 3, 3, Color("d07a3a"))
		px(img, p[0], p[1], Color("f0a060"))
	return outline(img)


## Umyvadlo: stojan s mísou a džbánem.
func washstand() -> Image:
	var img := blank()
	slab(img, 2, 7, 12, 3, WD)
	rect(img, 3, 10, 1, 5, WK)
	rect(img, 12, 10, 1, 5, WK)
	ellipse(img, 7, 6, 4, 2, 0.4, Color("c0c0c8"), Color("6d9ab8"))
	rect(img, 11, 2, 3, 5, Color("b0563a"))
	return outline(img)


## Truhla u postele.
func locker() -> Image:
	var img := blank()
	slab(img, 2, 5, 12, 9, WD)
	rect(img, 2, 8, 12, 1, WK)
	rect(img, 7, 9, 2, 2, Color("d8b060"))
	return outline(img)


## Sláma s dekou 2×1 (goblinovo lože).
func straw_bed() -> Image:
	var img := blank(32, 16)
	ellipse(img, 16, 9, 15, 6, 0.0, Color("c8a050"), Color("d8b860"))
	for i in 12:
		px(img, 3 + i * 2, 5 + (i * 7) % 8, Color("a8803a"))
	rect(img, 12, 5, 15, 8, Color("5f7a4a"))
	rect(img, 12, 5, 15, 1, Color("7f9a6a"))
	for x in range(13, 27, 3):
		px(img, x, 9, Color("4a5f3a"))
	return outline(img)


## Hromádka lupu: mince, pohár, šperk.
func loot() -> Image:
	var img := blank()
	ellipse(img, 8, 11, 6, 3, 0.0, Color("c89a30"), Color("e8c050"))
	for p in [[5, 9], [9, 8], [11, 10]]:
		px(img, p[0], p[1], Color("fff0a0"))
	rect(img, 3, 3, 4, 4, Color("b0b8c0"))
	rect(img, 4, 7, 2, 2, Color("b0b8c0"))
	rect(img, 10, 5, 3, 3, Color("4a9ad0"))
	return outline(img)


## Rostlina v květináči.
func plant() -> Image:
	var img := blank()
	rect(img, 5, 10, 6, 5, Color("b0563a"))
	rect(img, 5, 10, 6, 1, Color("d07050"))
	for p in [[8, 3], [5, 5], [11, 5], [6, 8], [10, 8], [8, 6]]:
		ellipse(img, p[0], p[1], 2.2, 1.6, 0.0, Color("4a7a3a"), Color("6a9a4a"))
	return outline(img)


## Skříň s šuplíky (vysoká 1×2).
func cabinet() -> Image:
	var img := blank(16, 32)
	rect(img, 1, 6, 14, 25, WK.lightened(0.08))
	rect(img, 1, 6, 14, 1, WD)
	for y in [9, 16, 23]:
		rect(img, 2, y, 12, 6, WD)
		rect(img, 2, y, 12, 1, WL)
		rect(img, 7, y + 3, 2, 1, Color("d8b060"))
	return outline(img)


## Sud s vodou a naběračkou.
func water_barrel() -> Image:
	var img := blank()
	ellipse(img, 8, 9, 6, 6, 0.0, WD, WD)
	rect(img, 2, 7, 12, 1, Color("5a6066"))
	rect(img, 2, 12, 12, 1, Color("5a6066"))
	ellipse(img, 8, 5, 5, 2.5, 0.0, WK, Color("4a7aa8"))
	rect(img, 10, 1, 1, 5, WK)
	return outline(img)


## Hrnec na ohni (kuchyně jídelny).
func kettle_fire() -> Image:
	var img := blank()
	for f in [[3, 11], [7, 12], [11, 11]]:
		rect(img, f[0], f[1], 2, 3, Color("e8742c"))
		px(img, f[0], f[1] - 1, Color("f6c453"))
	ellipse(img, 8, 8, 6, 4, 0.0, Color("3c4146"), Color("5a6066"))
	ellipse(img, 8, 5.5, 5, 1.6, 0.0, Color("3c4146"), Color("c8a060"))
	px(img, 7, 2, Color("e8e8e8"))
	px(img, 9, 1, Color("e8e8e8"))
	return outline(img)


func interior() -> void:
	tiles.clear()
	base_row("base_prison")
	# podlahy: prkna (kancelář, ubikace), světlejší prkna (jídelna), dlažba (dílna), hlína se slámou (kout)
	add("wood", wood_floor(Color("a0703e"), 1))
	for v in [[2, ""], [3, ""], [4, "knot"], [5, "nails"], [6, ""], [7, "stain"]]:
		add("wood", wood_floor(Color("a0703e"), v[0], v[1]))
	add("pine", wood_floor(Color("c09060"), 11))
	for v in [[12, ""], [13, ""], [14, "knot"], [15, "nails"], [16, ""]]:
		add("pine", wood_floor(Color("c09060"), v[0], v[1]))
	add("flag", flagstones(Color("9c948a"), Color("5e5852"), 21))
	for v in [[22, ""], [23, ""], [24, "crack"], [25, "soot"], [26, ""]]:
		add("flag", flagstones(Color("9c948a"), Color("5e5852"), v[0], v[1]))
	add("dirt", dirt_floor(31))
	for s in [32, 33, 34, 35]:
		add("dirt", dirt_floor(s, 2 + s % 3))
	# zdi: omítka s obkladem, kámen (dílna), srub (kout)
	add("pwall", wall_top(Color("3b2c2a")), true)
	add("pwall_face", plaster_wall(1), true)
	add("pwall_face", plaster_wall(2, "crack"), true)
	add("pwall_face", plaster_wall(3, "stain"), true)
	add("swall", wall_top(Color("33302e")), true)
	for s in [4, 5, 6]:
		add("swall_face", stone_wall(s), true)
	add("lwall", wall_top(Color("2e221c")), true)
	for s in [7, 8]:
		add("lwall_face", log_wall(s), true)
	common_props()
	# nábytek
	var t := long_table()
	for i in 3:
		var nm: String = ["l", "m", "r"][i]
		add("dtable." + nm, part(t, i, 0), true)
		add("dtable_f." + nm, part(t, i, 1), true)
	for w in ["bowl", "mug", "bread", "candle"]:
		add("dtable.m", on_table(part(t, 1, 0), w), true)
	var be := long_bench()
	for i in 3:
		add("bench2." + ["l", "m", "r"][i], part(be, i, 0), true)
	var co := counter_img()
	for i in 3:
		add("counter." + ["l", "m", "r"][i], part(co, i, 0), true)
	for w in ["pot", "bowls", "loaves"]:
		add("counter.m", on_counter(part(co, 1, 0), w), true)
	add_parts("bigdesk", big_desk())
	add("chair", chair(), true)
	add("stool", stool(), true)
	add_parts("rug", rug(Color("8a3a32"), Color("c8a050")), false)
	add_parts("rug_g", rug(Color("4a6a4a"), Color("b89a60")), false)
	var ov := oven_img()
	add("oven.l", ov.get_region(Rect2i(0, 0, 16, 32)), true)
	add("oven.r", ov.get_region(Rect2i(16, 0, 16, 32)), true)
	add("vat", vat(), true)
	var st := sewing_table()
	add("sewing.l", part(st, 0, 0), true)
	add("sewing.r", part(st, 1, 0), true)
	var wb := workbench()
	add("workbench.l", part(wb, 0, 0), true)
	add("workbench.r", part(wb, 1, 0), true)
	var nb := notice_board()
	add("board.l", part(nb, 0, 0), true)
	add("board.r", part(nb, 1, 0), true)
	add("tools", tool_rack(), true)
	add("shelf", wall_shelf(1), true)
	add("shelf", wall_shelf(2), true)
	add("shelf", wall_shelf(3), true)
	add("pans", pans(), true)
	add("wallmap", wall_map(), true)
	add("keys", keys(), true)
	add("sconce", sconce(), true)
	add("firewood", firewood(), true)
	add("grindstone", grindstone(), true)
	add("ore_crate", ore_crate(), true)
	add("washstand", washstand(), true)
	add("locker", locker(), true)
	var sb := straw_bed()
	add("strawbed.l", part(sb, 0, 0), true)
	add("strawbed.r", part(sb, 1, 0), true)
	add("loot", loot(), true)
	add("plant", plant(), true)
	add("water", water_barrel(), true)
	add("kettle", kettle_fire(), true)
	# převzato z původní sady věznice
	var fo := forge()
	add("forge.l", fo.get_region(Rect2i(0, 0, 16, 32)), true)
	add("forge.r", fo.get_region(Rect2i(16, 0, 16, 32)), true)
	var a := anvil()
	add("anvil.l", a.get_region(Rect2i(0, 0, 16, 16)), true)
	add("anvil.r", a.get_region(Rect2i(16, 0, 16, 16)), true)
	var hf := hide_frame()
	add("hide_frame.l", hf.get_region(Rect2i(0, 0, 16, 16)), true)
	add("hide_frame.r", hf.get_region(Rect2i(16, 0, 16, 16)), true)
	var h := hearth()
	add("hearth.l", h.get_region(Rect2i(0, 0, 16, 16)), true)
	add("hearth.r", h.get_region(Rect2i(16, 0, 16, 16)), true)
	add("stove", stove(), true)
	add("bed_a.l", cut("tileset_bed", 9, 5), true)
	add("bed_a.r", cut("tileset_bed", 10, 5), true)
	add("bed_b.l", cut("tileset_bed", 4, 2), true)
	add("bed_b.r", cut("tileset_bed", 5, 2), true)
	add("bed_c.l", cut("tileset_bed", 2, 5), true)
	add("bed_c.r", cut("tileset_bed", 3, 5), true)
	add("mat.l", cut("tileset_bed", 4, 8))
	add("mat.r", cut("tileset_bed", 5, 8))
	add("seat.l", cut("tileset_camp", 0, 7))
	add("seat.r", cut("tileset_camp", 2, 7))
	add("painting", cut("TilesetElement", 8, 10))
	add("candles", cut("TilesetElement", 2, 0), true)
	add("bookshelf", cut("TilesetElement", 3, 7, 1, 2), true)
	add("bookshelf", cut("TilesetElement", 4, 7, 1, 2), true)
	add("cabinet", cabinet(), true)
	add("banner", cut("TilesetHouse", 23, 20, 1, 2))
	var win := blank()
	window_(win, 4, 4)
	add("window", win, true)
	add_parts("altar", altar())  # kostel Svitu (K2-M6), na konci kvůli pozicím v atlasu
	# Revize vzhledu 20. 12. 2026: stín podél zdí (pod čelem nejhlubší)
	for pair in [["wood", "pwall"], ["wood", "lwall"], ["pine", "pwall"], ["flag", "swall"], ["dirt", "lwall"]]:
		edge_tiles(pair[0], pair[1], "shade")
	save("interior")
