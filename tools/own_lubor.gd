extends "res://tools/own_hero.gd"
## Lubor Šik: trpaslík kovář, dílenský mistr. Základ Monk (Ninja Adventure, CC0):
## tmavé vlasy a vousy, zelená čepice a roucho → kožená čepice a kovářská zástěra, šedá košile, světlejší kůže.
## godot --headless --path . -s res://tools/own_lubor.gd

const MONK := "res://assets/ninja/actors/Monk/"
const LOUT := "res://assets/own/lubor/"
const LEATHER := Color("8a6440")
const LEATHER_D := Color("5e4028")
const SHIRT_G := Color("9a9aa2")
const SHIRT_GD := Color("6e6e78")
const SKIN_L := Color("f4b48a")
const SKIN_D := Color("e0805a")
const BEARD := Color("4e484a")
const BEARD_D := Color("3b3643")
const SKINS := ["e0805a", "f4b48a"]


func swap(img: Image, m: Dictionary) -> void:
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.1 and m.has(c.to_html(false)):
				img.set_pixel(x, y, m[c.to_html(false)])


## Plnovous na postavě: kotlety, celá spodní půlka obličeje a dva řádky přes hruď.
func sprite_beard(s: Image) -> void:
	for fy in s.get_height() / 16:
		for fx in [0, 2, 3]:
			var t := top(s, fx, fy)
			if t < 0:
				continue
			# rozsah vousu na řádek (od t + 6, řádek pod očima): zepředu přes celý obličej, z profilu jen přední půlka
			var spans: Array = [[3, 12], [5, 10], [3, 12], [3, 12], [3, 12], [4, 11], [5, 10]] if fx == 0 else [[7, 8], [1, 4], [1, 8], [1, 8], [1, 8], [2, 7], [3, 6]]
			for r in spans.size():
				var y := t + 6 + r
				if y > 15:
					break
				for x0 in range(spans[r][0], spans[r][1] + 1):
					var x: int = x0 if fx != 3 else 15 - x0
					var c := getp(s, fx, fy, x, y)
					var edge: bool = x0 == spans[r][0] or x0 == spans[r][1]
					if r == 0 and not edge:
						continue  # řádek pod očima: jen kotlety
					if r >= 5 or c in SKINS or c == BEARD.to_html(false):
						setp(s, fx, fy, x, y, BEARD_D if edge or r == 6 else BEARD)
				if r >= 5:
					for x0 in [spans[r][0] - 1, spans[r][1] + 1]:
						setp(s, fx, fy, x0 if fx != 3 else 15 - x0, y, A)


## Portrét: plnovous od kotlet přes bradu na hruď, knír hned pod nosem, mírně vlnité prameny.
func face_beard(f: Image) -> void:
	var wave := [0, 0, 0, 1, 1, 1]
	var inside := func(x: int, y: int) -> bool:
		if y < 17 or y > 36:
			return false
		var e: int = roundi(1.2 * sin((y - 22) * TAU / 12.0)) if y >= 22 else 0
		if x < 5 - e or x > 32 + e:
			return false
		if y > 30 and absf(x - 18.5) > 14 - (y - 30) * 2:
			return false  # vous se dole zužuje do špičky
		if y >= 23:  # vous hned pod nosem
			return true
		var k := y - 17  # kotlety
		return x <= 6 + k / 2 or x >= 30 - k / 2
	for y in range(17, 38):
		for x in range(2, 36):
			if not inside.call(x, y):
				if y >= 26 and (inside.call(x - 1, y) or inside.call(x + 1, y) or inside.call(x, y - 1)):
					f.set_pixel(x, y, A)
				continue
			var u := posmod(x + wave[y % 6], 6)
			var edge: bool = not inside.call(x - 1, y) or not inside.call(x + 1, y)
			f.set_pixel(x, y, BEARD_D if (edge or (u == 0 and y >= 26)) else BEARD)
	# knír: převislé konce, tmavá linka pod ním a náznak rtu
	pattern(f, 6, 24, ["DBBBBBBBBBBBD", "DD.DDDDDDD.DD", "....DLLLD...."], {"B": BEARD, "D": BEARD_D, "L": SKIN_D})
	eyes(f)


## Kulaté oči místo čárek (portrét: 2 × 3 s odleskem).
func eyes(f: Image) -> void:
	for x in [13, 14, 15, 21, 22, 23]:
		if f.get_pixel(x, 16).to_html(false) == "141b1b":
			f.set_pixel(x, 16, SKIN_L)
	pattern(f, 13, 15, ["Wa......Wa", "aa......aa", "aa......aa"], {"a": A, "W": Color("f2eaf1")})


## Postava zepředu: kulaté oči (dva pixely nad sebou) místo čárek.
func sprite_eyes(s: Image) -> void:
	for fy in s.get_height() / 16:
		var t := top(s, 0, fy)
		if t < 0:
			continue
		var ey := t + 5
		for x in [5, 6, 9, 10, 11]:
			if getp(s, 0, fy, x, ey) == "141b1b":
				setp(s, 0, fy, x, ey, SKIN_L)
		for x in [6, 9]:
			setp(s, 0, fy, x, ey, A)
			setp(s, 0, fy, x, ey + 1, A)


func _initialize() -> void:
	var s := load_rgba(MONK + "SpriteSheet.png")
	var f := load_rgba(MONK + "Faceset.png")
	swap(s, {"56864c": LEATHER, "345a52": LEATHER_D, "e3f1f5": SHIRT_G, "d3a2c0": SHIRT_GD, "d14b34": SKIN_D, "ef914f": SKIN_L})
	swap(f, {"56864c": LEATHER, "345a52": LEATHER_D, "f2eaf1": SHIRT_G, "d3a2c0": SHIRT_GD, "d14b34": SKIN_D, "ef914f": SKIN_L})
	sprite_beard(s)
	sprite_eyes(s)
	face_beard(f)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(LOUT))
	s.save_png(ProjectSettings.globalize_path(LOUT + "SpriteSheet.png"))
	f.save_png(ProjectSettings.globalize_path(LOUT + "Faceset.png"))
	print("lubor")
	quit()
