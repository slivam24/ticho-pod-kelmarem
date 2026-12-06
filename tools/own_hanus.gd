extends "res://tools/own_hero.gd"
## Hanuš Brt: nemocný (otrávený) vězeň, půlčík. Základ Villager2 (Ninja Adventure, CC0):
## bledá nazelenalá kůže, hnědé vlasy, fialovošedý oděv.
## godot --headless --path . -s res://tools/own_hanus.gd

const VIL := "res://assets/ninja/actors/Villager2/"
const HOUT := "res://assets/own/hanus/"


func swap(img: Image, m: Dictionary) -> void:
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.1 and m.has(c.to_html(false)):
				img.set_pixel(x, y, m[c.to_html(false)])


func _initialize() -> void:
	var s := load_rgba(VIL + "SpriteSheet.png")
	var f := load_rgba(VIL + "Faceset.png")
	var m := {"d14b34": Color("e0c8a8"), "8f3e56": Color("a89078"), "4e484a": Color("8a5a32"), "3b3643": Color("5e3a22"),
		"548789": Color("7a6a8a"), "4a5270": Color("524a62")}
	swap(s, m)
	swap(f, m)
	s.save_png(ProjectSettings.globalize_path(HOUT + "SpriteSheet.png"))
	f.save_png(ProjectSettings.globalize_path(HOUT + "Faceset.png"))
	print("hanus")
	quit()
