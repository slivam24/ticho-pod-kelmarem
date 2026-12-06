extends SceneTree
## Vzhled hrdiny z postavy Villager (Ninja Adventure, CC0): hnědé vlasy, zelený plášť
## s kožešinovým límcem a kožená helma z krysí kůže. Zapíše čtyři varianty do assets/own/hero/.
## godot --headless --path . -s res://tools/own_hero.gd

const SRC := "res://assets/ninja/actors/Villager/"
const OUT := "res://assets/own/hero/"
const A := Color("141b1b")  # obrys z balíčku
const SKIN := ["f2ad7d", "ef914f", "d14b34"]
const HAIR := Color("5a3424")
const HAIR_D := Color("3a2018")
const CLOAK := Color("5a6a3a")
const CLOAK_D := Color("3e4a28")
const FUR := Color("d8c8a0")
const SHIRT := ["548789", "79b8ce"]
const RAT := {"a": A, "H": Color("965340"), "D": Color("6e3b2c"), "L": Color("b87a52")}  # barvy krysy


## První řádek snímku, který má aspoň 6 neprůhledných pixelů (vršek hlavy, ne předmět nad ní).
func top(img: Image, fx: int, fy: int) -> int:
	for y in 16:
		var n := 0
		for x in 16:
			if img.get_pixel(fx * 16 + x, fy * 16 + y).a > 0.1:
				n += 1
		if n >= 6:
			return y
	return -1


func setp(img: Image, fx: int, fy: int, x: int, y: int, c: Color) -> void:
	if x >= 0 and x < 16 and y >= 0 and y < 16:
		img.set_pixel(fx * 16 + x, fy * 16 + y, c)


func getp(img: Image, fx: int, fy: int, x: int, y: int) -> String:
	if x < 0 or x > 15 or y < 0 or y > 15:
		return ""
	var c := img.get_pixel(fx * 16 + x, fy * 16 + y)
	return "" if c.a < 0.1 else c.to_html(false)


func pattern(img: Image, x0: int, y0: int, rows: Array, cols: Dictionary, only_bg := false) -> void:
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			var p := Vector2i(x0 + x, y0 + y)
			if not cols.has(row[x]) or p.x >= img.get_width() or p.y >= img.get_height():
				continue
			if only_bg and img.get_pixelv(p).to_html(false) != "141b1b":
				continue
			img.set_pixelv(p, cols[row[x]])


## Vlasy: kůže na temeni (a zezadu celá hlava) → vlasy; sloupce: dolů, nahoru, vlevo, vpravo.
func hair(img: Image, tufts: bool) -> void:
	for fy in img.get_height() / 16:
		for fx in 4:
			var t := top(img, fx, fy)
			if t < 0:
				continue
			for r in range(1, 10):
				for x in 16:
					var c := getp(img, fx, fy, x, t + r)
					if c not in SKIN:
						continue
					var side: bool = x <= 2 or x >= 13
					var paint := true
					match fx:
						0:
							paint = r <= 3 or (r == 4 and x % 3 != 0) or (side and r <= 6)
						2:
							paint = r <= 3 or (r <= 7 and x >= 8)
						3:
							paint = r <= 3 or (r <= 7 and x <= 7)
					if paint:
						setp(img, fx, fy, x, t + r, HAIR_D if (side or c == "d14b34") else HAIR)
			for x in ([4, 6, 9, 11] if tufts else []):
				if getp(img, fx, fy, x, t) == "141b1b" and getp(img, fx, fy, x, t - 1) == "":
					setp(img, fx, fy, x, t, HAIR)
					setp(img, fx, fy, x, t - 1, A)


func face_hair(img: Image, tufts: bool) -> void:
	for y in 26:
		for x in 38:
			var c := img.get_pixel(x, y).to_html(false)
			if c == "efa042":
				img.set_pixel(x, y, HAIR)
			elif c == "d14b34" and x >= 29 and y <= 16:
				img.set_pixel(x, y, HAIR_D)
	if tufts:
		pattern(img, 8, 1, [
			"......H..H..........",
			"...H..HH.HH...H.....",
			"..HHH.HHHHHH.HHH.H..",
			".HHHHHHHHHHHHHHHHHH.",
			"HHHHHHHHHHHHHHHHHHHH",
		], {"H": HAIR}, true)
	pattern(img, 4, 8, ["..DD", ".DDD", "DDDD", "DDD.", "DD..", "DD..", "D..."], {"D": HAIR_D}, true)
	pattern(img, 31, 10, ["DD..", "DDD.", "DDD.", ".DD."], {"D": HAIR_D}, true)


## Plášť: košile → plášť, horní řádek kožešinový límec, zepředu rozepnutý, zezadu přes nohavice.
func cloak(img: Image) -> void:
	for fy in img.get_height() / 16:
		for fx in 4:
			var t := top(img, fx, fy)
			if t < 0:
				continue
			var collar := -1
			for y in range(t + 8, 16):
				for x in 16:
					if collar < 0 and getp(img, fx, fy, x, y) in SHIRT:
						collar = y
			for y in range(t + 8, 16):
				for x in 16:
					var c := getp(img, fx, fy, x, y)
					var open: bool = fx == 0 and x >= 5 and x <= 10 and y != collar
					if c in SHIRT and not open:
						setp(img, fx, fy, x, y, FUR if y == collar else (CLOAK if c == SHIRT[0] else CLOAK_D))
					elif c == "4e484a" and fx == 1 and getp(img, fx, fy, x, y + 1) != "":
						setp(img, fx, fy, x, y, CLOAK_D)


func face_cloak(img: Image) -> void:
	for y in range(26, 38):
		for x in 38:
			var c := img.get_pixel(x, y).to_html(false)
			if c == SHIRT[0]:
				img.set_pixel(x, y, FUR if y <= 31 else CLOAK)
			elif c == SHIRT[1]:
				img.set_pixel(x, y, CLOAK_D)


## Kožená helma: kopule o řádek vyšší než hlava, šev, černý lem a klapky na uši.
func helmet(img: Image) -> void:
	for fy in img.get_height() / 16:
		for fx in 4:
			var t := top(img, fx, fy)
			if t < 0:
				continue
			for x in range(5, 11):
				if getp(img, fx, fy, x, t - 1) == "":
					setp(img, fx, fy, x, t - 1, A)
				setp(img, fx, fy, x, t, RAT.H)
			for r in range(1, 5):
				for x in 16:
					var p := getp(img, fx, fy, x, t + r)
					if p == "" or p == "141b1b":
						continue
					var k := "H"
					if r == 4:
						k = "a"
					elif fx <= 1 and x == 7:
						k = "D"
					elif r <= 2 and ((fx != 3 and x == 4) or (fx == 3 and x == 11)):
						k = "L"
					setp(img, fx, fy, x, t + r, RAT[k])
			for x in ([2, 13] if fx <= 1 else ([9] if fx == 2 else [6])):
				for r in [5, 6]:
					if getp(img, fx, fy, x, t + r) not in ["", "141b1b"]:
						setp(img, fx, fy, x, t + r, RAT.D)


func face_helmet(img: Image) -> void:
	pattern(img, 5, 0, [
		"..........aaaaaaaaa..........",
		"......aaaaHHHHHHHHHaaaa......",
		"....aaHHHLLHHHHDHHHHHHHaa....",
		"...aHHHLLHHHHHHDHHHHHHHHHa...",
		"..aHHHLHHHHHHHHDHHHHHHHHHHa..",
		"..aHHLHHHHHHHHHDHHHHHHHHHHa..",
		".aHHHLHHHHHHHHHDHHHHHHHHHHHa.",
		".aHHHHHHHHHHHHHDHHHHHHHHHHHa.",
		"aaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
		"aaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
		"aaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
	], RAT)
	pattern(img, 4, 10, ["aDDa", "aDDa", "aDDa", "aDDa", "aDDa", "aDDa", ".aa."], RAT)
	pattern(img, 30, 10, ["aDDa", "aDDa", "aDDa", "aDDa", "aDDa", ".aa."], RAT)


func load_rgba(path: String) -> Image:
	var img := Image.load_from_file(ProjectSettings.globalize_path(path))
	img.convert(Image.FORMAT_RGBA8)
	return img


func _initialize() -> void:
	for v in ["zaklad", "plast", "helma", "helma_plast"]:
		var s := load_rgba(SRC + "SpriteSheet.png")
		var f := load_rgba(SRC + "Faceset.png")
		var hat: bool = v.begins_with("helma")
		hair(s, not hat)
		face_hair(f, not hat)
		if hat:
			helmet(s)
			face_helmet(f)
		if v.ends_with("plast"):
			cloak(s)
			face_cloak(f)
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT + v))
		s.save_png(ProjectSettings.globalize_path(OUT + v + "/SpriteSheet.png"))
		f.save_png(ProjectSettings.globalize_path(OUT + v + "/Faceset.png"))
		print("hero ", v)
	# ikona pláště do inventáře
	var icon := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	pattern(icon, 0, 1, ["....aaaaaaa.....", "...aFFFFFFFa....", "..aFFaaaaaFFa...", "..aCCa...aCCa...", ".aCCCa...aCCCa..", ".aCCCDa.aDCCCa..", "aCCCCDa.aDCCCCa.", "aCCCCDa.aDCCCCa.", "aCCCCDa.aDCCCCa.", "aCCCCDaaaDCCCCa.", "aCCCCDDDDDCCCCa.", "aDCCCCCCCCCCCDa.", ".aDDDDDDDDDDDa..", "..aaaaaaaaaaa..."], {"a": A, "F": FUR, "C": CLOAK, "D": CLOAK_D})
	icon.save_png(ProjectSettings.globalize_path("res://assets/own/gear_cloak.png"))
	quit()
