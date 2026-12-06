extends "res://tools/own_hero.gd"
## Dorgan Kremen: starý trpaslík. Základ OldMan2 (Ninja Adventure, CC0): hnědé triko místo pruhů
## a domalovaný vlnitý plnovous v barvách jeho vlasů, po stranách napojený na vlasy.
## godot --headless --path . -s res://tools/own_dorgan.gd

const OLD := "res://assets/ninja/actors/OldMan2/"
const DOUT := "res://assets/own/dorgan/"
const SHIRT_B := Color("7a5638")
const SHIRT_BD := Color("54392a")
# postava: vlasy f2eaf1 (světlé) a d3a2c0 (stín)
# vlasy i vousy šedé místo fialkových
const GREY_H := Color("c4c4c8")
const GREY_HD := Color("8a8a92")
const BEARD := {"a": Color("141b1b"), "E": Color("f2eaf1"), "S": GREY_H}

# od řádku t + 7 (oči) dolů: kotlety u vlasů, pak vous přes hruď
const FRONT := [
	"..S..........S..",
	"..SE........ES..",
	".aSEESEESEESEESa",
	".aSEEESEESEEESa.",
	"..aSEESEESEESa..",
	"...aSESEESESa...",
	"....aSSSSSSa....",
]
const SIDE := [
	"................",
	"................",
	"..aEEEEEEa......",
	"..aEESEEEa......",
	"...aESEEEa......",
	"...aSESEa.......",
	"....aSSa........",
]


func grey_hair(img: Image, m: Dictionary) -> void:
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.1 and m.has(c.to_html(false)):
				img.set_pixel(x, y, m[c.to_html(false)])


## Pruhované triko → hnědé (od řádku t + 11, čepice nad tím zůstane).
func plain_shirt(img: Image) -> void:
	var m := {"e0394c": SHIRT_B, "f2eaf1": SHIRT_B, "8f3e56": SHIRT_BD}
	for fy in img.get_height() / 16:
		for fx in 4:
			var t := top(img, fx, fy)
			if t < 0:
				continue
			for y in range(t + 11, 16):
				for x in 16:
					var c := getp(img, fx, fy, x, y)
					if m.has(c):
						setp(img, fx, fy, x, y, m[c])


func beard(img: Image) -> void:
	for fy in img.get_height() / 16:
		for fx in [0, 2, 3]:
			var t := top(img, fx, fy)
			if t < 0:
				continue
			var rows: Array = FRONT if fx == 0 else SIDE
			for r in rows.size():
				var row: String = rows[r]
				for x in 16:
					var ch := row[x if fx != 3 else 15 - x]
					if BEARD.has(ch):
						setp(img, fx, fy, x, t + 7 + r, BEARD[ch])


## Portrét: uši pryč, kulaté oči, vous v barvách vlasů od kotlet rovně dolů, mírně vlnité prameny.
func face_beard(img: Image) -> void:
	var dark := GREY_HD
	var base := GREY_H
	var wave := [0, 0, 0, 1, 1, 1]
	for y in range(30, 38):
		for x in 38:
			var c := img.get_pixel(x, y).to_html(false)
			if c in ["e0394c", "f2eaf1"]:
				img.set_pixel(x, y, SHIRT_B)
			elif c == "8f3e56":
				img.set_pixel(x, y, SHIRT_BD)
	# uši (kůže vně vlasů) → pozadí
	for y in range(18, 27):
		for x in 38:
			if (x <= 6 or x >= 31) and img.get_pixel(x, y).to_html(false) in ["d14b34", "ef914f", "8f3e56"]:
				img.set_pixel(x, y, A)
	# kulaté oči místo zamračených
	for y in range(20, 24):
		for x in [9, 10, 11, 12, 13, 14, 20, 21, 22, 23, 24, 25]:
			if img.get_pixel(x, y).to_html(false) == "141b1b":
				img.set_pixel(x, y, Color("ef914f"))
	pattern(img, 12, 21, ["Wa........Wa", "aa........aa", "aa........aa"], {"a": A, "W": Color("f2eaf1")})
	# původní bílý knír pod nosem → kůže (ve výkroji)
	for y in range(24, 29):
		for x in range(12, 21):
			if img.get_pixel(x, y).to_html(false) in ["f2eaf1", "d3a2c0", "c4c4c8"]:
				img.set_pixel(x, y, Color("ef914f"))
	var inside := func(x: int, y: int) -> bool:
		if y < 20:
			return false
		var e: int = roundi(1.4 * sin((y - 22) * TAU * 1.5 / 16.0)) if y >= 22 else 0  # 1,5 vlny na výšku vousu
		if x < 7 - e or x > 30 + e:
			return false
		# pod nosem vykrojený vlnitý knír, nos zůstane vidět
		var top := (27 if absi(x - 16) <= 1 else (26 if absi(x - 16) <= 3 else 25)) + (1 if posmod(x, 4) == 0 else 0)
		if y >= top:
			return true
		var k := y - 20  # kotlety od vlasů dolů, rozšiřují se k ústům
		return x <= 9 + k / 2 or x >= 26 - k / 2
	for y in range(20, 38):
		for x in range(2, 36):
			if not inside.call(x, y):
				if y >= 27 and (inside.call(x - 1, y) or inside.call(x + 1, y)):
					img.set_pixel(x, y, A)
				continue
			var u := posmod(x + wave[y % 6], 6)
			var edge: bool = not inside.call(x - 1, y) or not inside.call(x + 1, y)
			img.set_pixel(x, y, dark if (edge or (u == 0 and y >= 28)) else base)


## Světlejší kůže; postava zepředu má kulaté oči (dva pixely nad sebou).
func lighter_skin(img: Image) -> void:
	grey_hair(img, {"d14b34": Color("e0805a"), "ef914f": Color("f4b48a")})


func round_eyes(img: Image) -> void:
	for fy in img.get_height() / 16:
		var t := top(img, 0, fy)
		if t < 0:
			continue
		for x in [6, 9]:
			if getp(img, 0, fy, x, t + 8) == "141b1b":
				setp(img, 0, fy, x, t + 8, Color("ef914f"))
		for x in [5, 10]:
			setp(img, 0, fy, x, t + 7, A)
			setp(img, 0, fy, x, t + 8, A)


func _initialize() -> void:
	var s := load_rgba(OLD + "SpriteSheet.png")
	var f := load_rgba(OLD + "Faceset.png")
	plain_shirt(s)
	round_eyes(s)
	grey_hair(s, {"d3a2c0": GREY_H})
	grey_hair(f, {"d3a2c0": GREY_H, "a5608b": GREY_HD})
	beard(s)
	face_beard(f)
	lighter_skin(s)
	lighter_skin(f)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DOUT))
	s.save_png(ProjectSettings.globalize_path(DOUT + "SpriteSheet.png"))
	f.save_png(ProjectSettings.globalize_path(DOUT + "Faceset.png"))
	print("dorgan")
	quit()
