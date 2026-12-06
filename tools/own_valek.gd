extends "res://tools/own_hero.gd"
## Valek Horn: ork, starý šaman v přestrojení předáka. Základ Master (Ninja Adventure, CC0):
## zelená kůže, šedé vlasy, tmavší vousy, špičaté uši, hnědý kabát, obyčejná dřevěná hůl.
## godot --headless --path . -s res://tools/own_valek.gd

const MASTER := "res://assets/ninja/actors/Master/"
const VOUT := "res://assets/own/valek/"
const GREEN := Color("5e9a48")
const GREEN_D := Color("3e6e36")
const GREEN_L := Color("7ab85c")
const GREY := Color("b4b4ac")
const GREY_D := Color("7c7c74")
const MOUSTACHE := Color("5e5e58")
const COAT := Color("7a5a3a")
const COAT_D := Color("4e3a28")
const COAT_M := Color("664a30")
const SHIRT_V := Color("c8b898")
const SHIRT_VD := Color("98886c")
const WOOD := Color("9a7448")
const WOOD_D := Color("6a4c2e")


## Řádek, kde ve snímku začíná roucho (první červený pixel), jinak 16.
func body_row(img: Image, fx: int, fy: int) -> int:
	for y in 16:
		for x in 16:
			if getp(img, fx, fy, x, y) == "e0394c":
				return y
	return 16


func recolor_sheet(img: Image) -> void:
	var head := {"f2eaf1": GREY, "ef914f": GREEN, "d14b34": GREEN_D}
	var body := {"e0394c": COAT, "8f3e56": COAT_D, "d14b34": COAT_M, "f2eaf1": SHIRT_V, "ef914f": GREEN}
	for fy in img.get_height() / 16:
		for fx in 4:
			var t := top(img, fx, fy)
			var b := body_row(img, fx, fy)
			for y in 16:
				for x in 16:
					var m: Dictionary = body if y >= b else head
					var c := getp(img, fx, fy, x, y)
					if c == "f2eaf1" and fx != 1 and y < b and y >= t + 8:
						setp(img, fx, fy, x, y, MOUSTACHE)  # knír a vousy tmavší než vlasy
						continue
					if m.has(c):
						setp(img, fx, fy, x, y, m[c])


func recolor_face(img: Image) -> void:
	var head := {"f2eaf1": GREY, "8d977f": GREY_D, "f2ad7d": GREEN_L, "d1513b": GREEN}
	var body := {"f2eaf1": SHIRT_V, "8d977f": SHIRT_VD, "e0394c": COAT, "8f3e56": COAT_D, "f2ad7d": GREEN_L, "d1513b": GREEN}
	for y in 38:
		for x in 38:
			var m: Dictionary = body if y >= 29 else head
			var c := img.get_pixel(x, y).to_html(false)
			if m.has(c):
				img.set_pixel(x, y, m[c])


## Špičaté uši v úrovni obličeje, z profilu jen vzadu.
func orc_features(img: Image) -> void:
	for fy in img.get_height() / 16:
		for fx in 4:
			var t := top(img, fx, fy)
			if t < 0:
				continue
			var b := body_row(img, fx, fy)
			var left := Vector2i(99, -1)
			var right := Vector2i(-1, -1)
			for y in range(5, mini(10, b - 2)):
				for x in 16:
					if getp(img, fx, fy, x, y) != "":
						if x <= left.x:
							left = Vector2i(x, y)
						if x >= right.x:
							right = Vector2i(x, y)
			var sides := [-1, 1] if fx <= 1 else ([1] if fx == 2 else [-1])
			for s in sides:
				var e: int = left.x if s < 0 else right.x
				var y: int = left.y if s < 0 else right.y
				if y < 0:
					continue
				setp(img, fx, fy, e, y, GREEN)
				setp(img, fx, fy, e, y - 1, GREEN)
				setp(img, fx, fy, e - s, y - 1, A)
				for p in [Vector2i(e + s, y), Vector2i(e + s, y - 1), Vector2i(e, y - 2), Vector2i(e + s, y - 2)]:
					if getp(img, fx, fy, p.x, p.y) == "":
						setp(img, fx, fy, p.x, p.y, A)


## Hůl: od země nad hlavu na kraji snímku, ruka v úrovni pasu.
func staff(img: Image) -> void:
	for fy in img.get_height() / 16:
		for fx in 4:
			var t := top(img, fx, fy)
			if t < 0:
				continue
			var b := body_row(img, fx, fy)
			var sx: int = 15 if fx == 0 or fx == 3 else 0
			var inner: int = -1 if sx == 15 else 1
			var y0 := maxi(t - 1, 0)
			setp(img, fx, fy, sx, y0, A)
			for y in range(y0 + 1, 16):
				setp(img, fx, fy, sx, y, WOOD_D if y % 4 == 0 else WOOD)
				if getp(img, fx, fy, sx + inner, y) == "":
					setp(img, fx, fy, sx + inner, y, A)
			var hand := mini(b + 1, 14)
			setp(img, fx, fy, sx, hand, GREEN)
			setp(img, fx, fy, sx + inner, hand, GREEN_D)


func face_valek(img: Image) -> void:
	var ear := {"S": GREEN_D, "E": GREEN}
	pattern(img, 3, 10, ["S...", "SS..", ".SS.", ".SEE", "..SE", "..SE", "...S"], ear, true)
	pattern(img, 30, 10, ["...S", "..SS", ".SS.", "EES.", "ES..", "ES..", "S..."], ear, true)
	# knír a vousy tmavší než vlasy
	for y in range(17, 29):
		for x in range(6, 24):
			if img.get_pixel(x, y).to_html(false) == GREY.to_html(false):
				img.set_pixel(x, y, MOUSTACHE)
	# hůl vpravo za ramenem (kreslí se jen do pozadí)
	var stick := ["..aaa..", ".aWWWa.", "aWWWWWa", "aDWWWDa", ".aDDDa."]
	for i in 28:
		stick.append(".aWWDa." if i % 5 == 4 else ".aWWWa.")
	pattern(img, 30, 4, stick, {"a": A, "W": WOOD, "D": WOOD_D}, true)


func _initialize() -> void:
	var s := load_rgba(MASTER + "SpriteSheet.png")
	var f := load_rgba(MASTER + "Faceset.png")
	orc_features(s)
	staff(s)
	recolor_sheet(s)
	recolor_face(f)
	face_valek(f)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(VOUT))
	s.save_png(ProjectSettings.globalize_path(VOUT + "SpriteSheet.png"))
	f.save_png(ProjectSettings.globalize_path(VOUT + "Faceset.png"))
	print("valek")
	quit()
