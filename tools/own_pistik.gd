extends "res://tools/own_valek.gd"
## Pištík: goblin pašerák. Základ NinjaDark (Ninja Adventure, CC0): hnědá kukla s rouškou,
## šedozelená kůže v průzoru, špičaté uši vykukující z kukly.
## godot --headless --path . -s res://tools/own_pistik.gd

const NINJA := "res://assets/ninja/actors/NinjaDark/"
const POUT := "res://assets/own/pistik/"
const SKIN_G := Color("7a9a5a")
const SKIN_GD := Color("52703e")
const HOOD := Color("7a5a3a")
const HOOD_D := Color("54392a")


func swap(img: Image, m: Dictionary) -> void:
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.1 and m.has(c.to_html(false)):
				img.set_pixel(x, y, m[c.to_html(false)])


func _initialize() -> void:
	var s := load_rgba(NINJA + "SpriteSheet.png")
	var f := load_rgba(NINJA + "Faceset.png")
	orc_features(s)  # uši barvou GREEN, přebarví se níž
	var ear := {"S": SKIN_GD, "E": SKIN_G}
	pattern(f, 0, 11, ["S.....", "SS....", ".SSS..", ".SEEE.", "..SEEE", "..SEE.", "...SE.", "....S."], ear, true)
	pattern(f, 32, 14, ["....S.", "...SS.", ".SSS..", "EEES..", "EEES..", "EES...", "ES....", "S....."], ear, true)
	var m := {"ef914f": SKIN_G, "d14b34": SKIN_GD, GREEN.to_html(false): SKIN_G, "5f7160": HOOD, "4e484a": HOOD_D}
	swap(s, m)
	swap(f, m)
	s.save_png(ProjectSettings.globalize_path(POUT + "SpriteSheet.png"))
	f.save_png(ProjectSettings.globalize_path(POUT + "Faceset.png"))
	print("pistik")
	quit()
