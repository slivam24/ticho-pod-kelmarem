extends "res://tools/own_valek.gd"
## Hruboš Rank: hrubý vězeň, rival. Základ Caveman (Ninja Adventure, CC0) předělaný na skřeta:
## žlutozelená kůže, špičaté uši.
## godot --headless --path . -s res://tools/own_hrubos.gd

const CAVE := "res://assets/ninja/actors/Caveman/"
const HOUT := "res://assets/own/hrubos/"
const SKIN_G := Color("a8b84a")
const SKIN_GD := Color("748a30")


func swap(img: Image, m: Dictionary) -> void:
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.1 and m.has(c.to_html(false)):
				img.set_pixel(x, y, m[c.to_html(false)])


func _initialize() -> void:
	var s := load_rgba(CAVE + "SpriteSheet.png")
	var f := load_rgba(CAVE + "Faceset.png")
	orc_features(s)  # uši kreslí barvou GREEN, přebarví se níž
	var ear := {"S": SKIN_GD, "E": SKIN_G}
	pattern(f, 1, 13, ["S....", "SS...", ".SS..", ".SEE.", "..SEE", "..SE.", "...S."], ear, true)
	pattern(f, 32, 13, ["....S", "...SS", "..SS.", ".EES.", "EES..", ".ES..", ".S..."], ear, true)
	var m := {"ef914f": SKIN_G, "d14b34": SKIN_GD, GREEN.to_html(false): SKIN_G}
	swap(s, m)
	swap(f, m)
	s.save_png(ProjectSettings.globalize_path(HOUT + "SpriteSheet.png"))
	f.save_png(ProjectSettings.globalize_path(HOUT + "Faceset.png"))
	print("hrubos")
	quit()
