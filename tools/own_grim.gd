extends "res://tools/own_hero.gd"
## Grim Taler: trpaslík, vedoucí směny a strážný. Základ OldMan3 (Ninja Adventure, CC0):
## slaměný klobouk → kulatá železná přilba, dlouhé hnědé vousy, světlejší kůže, modrá tunika stráží.
## godot --headless --path . -s res://tools/own_grim.gd

const OLD := "res://assets/ninja/actors/OldMan3/"
const GOUT := "res://assets/own/grim/"
const IRON := Color("8a8f96")
const IRON_D := Color("5a5e66")
const IRON_L := Color("c8ccd2")
const TUNIC := Color("3e5a7a")
const TUNIC_D := Color("2a3e56")
const BEARD_C := Color("6a442a")
const BEARD_D := Color("44281a")
const SKIN_L := Color("f4b48a")
const SKIN_D := Color("e0805a")
const HAT := ["f1c471", "d78b4a", "e3f1f5"]
const IRONS := {"a": A, "H": IRON, "D": IRON_D, "L": IRON_L}

# kulatá přilba na postavě, řádky t - 2 až t + 6 (t je vršek původního klobouku)
const DOME := [
	"................",
	".....aaaaaa.....",
	"....aLLHHHHa....",
	"...aLHHHHHHHa...",
	"..aLHHHHHHHHDa..",
	"..aHHHHHHHHHDa..",
	".aHHHHHHHHHHHDa.",
	".aDLDDLDDLDDLDa.",
	"..aaaaaaaaaaaa..",
]


func sprite(s: Image) -> void:
	var rest := {"e3f1f5": BEARD_C, "9ba7aa": BEARD_D, "3b3643": TUNIC_D, "4e484a": TUNIC, "d14b34": SKIN_D, "ef914f": SKIN_L}
	for fy in s.get_height() / 16:
		for fx in 4:
			var t := top(s, fx, fy)
			if t < 0:
				continue
			# zbytek klobouku pod přilbou (při chůzi se hlava pohne): zepředu kůže, zezadu vlasy
			var left := {"f1c471": BEARD_C, "d78b4a": BEARD_D} if fx == 1 else {"f1c471": SKIN_L, "d78b4a": SKIN_D}
			for y in 16:
				for x in 16:
					var c := getp(s, fx, fy, x, y)
					if y >= t + 7 and left.has(c):
						setp(s, fx, fy, x, y, left[c])
					elif y < t + 7:
						setp(s, fx, fy, x, y, Color(0, 0, 0, 0))
					elif rest.has(c):
						setp(s, fx, fy, x, y, rest[c])
			for r in DOME.size():
				for x in 16:
					var ch: String = DOME[r][x if fx != 3 else 15 - x]
					if IRONS.has(ch):
						setp(s, fx, fy, x, t - 2 + r, IRONS[ch])


## Portrét: klobouk pryč, místo něj kulatá přilba (půlelipsa) s lemem a nýty.
func face(f: Image) -> void:
	for y in 38:
		for x in 38:
			var c := f.get_pixel(x, y).to_html(false)
			if y <= 18 and c in HAT:
				f.set_pixel(x, y, A)
			elif c == "d78b4a":  # stín krempy na čele → kůže ve stínu
				f.set_pixel(x, y, SKIN_D)
			else:
				var m := {"e3f1f5": BEARD_C, "9ba7aa": BEARD_D, "3b3643": TUNIC_D, "4e484a": TUNIC, "d14b34": SKIN_D, "ef914f": SKIN_L}
				if m.has(c):
					f.set_pixel(x, y, m[c])
	var cx := 18.5
	for y in range(2, 19):
		var hw := roundi(15.0 * sqrt(maxf(0.0, 1.0 - pow((18.0 - y) / 16.5, 2.0))))
		for x in range(roundi(cx - hw), roundi(cx + hw) + 1):
			var dx := x - cx
			var outline: bool = absf(dx) >= hw - 0.5 or y == 18 or (y == 2)
			var k := "H"
			if outline:
				k = "a"
			elif y >= 15:
				k = "L" if y == 16 and posmod(x, 5) == 0 else "D"
			elif dx > hw * 0.55:
				k = "D"
			elif dx < -hw * 0.25 and y < 11:
				k = "L"
			f.set_pixel(x, y, IRONS[k])


func _initialize() -> void:
	var s := load_rgba(OLD + "SpriteSheet.png")
	var f := load_rgba(OLD + "Faceset.png")
	sprite(s)
	face(f)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(GOUT))
	s.save_png(ProjectSettings.globalize_path(GOUT + "SpriteSheet.png"))
	f.save_png(ProjectSettings.globalize_path(GOUT + "Faceset.png"))
	print("grim")
	quit()
