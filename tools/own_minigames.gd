extends SceneTree
## Vlastní pixel art pro scénky miniher (výroba a těžba) v paletě Ninja Adventure. Vytvoří PNG do assets/own/minigames/:
## godot --headless --path . -s res://tools/own_minigames.gd
## Malé kusy jsou kreslené znaky (jeden znak = pixel, "." průhledná), velké pravidelné (rám, výheň, látka) skládá kód.

const OUT := "res://assets/own/minigames/"
const PALETTE := {
	"o": "141b1b",  # obrys
	"b": "965340", "d": "6e3b2c", "p": "c88a58",  # dřevo: hnědá, tmavá, světlá
	"g": "8d977f", "h": "5f7160", "s": "b6beb0",  # kámen
	"m": "7a7f88", "M": "4a4e56", "l": "c8ccd4",  # železo
	"c": "d9823b", "C": "9a5228", "k": "f2b880",  # měď
	"r": "7a6a5a", "R": "5a4a3e", "q": "958470",  # surový kožich
	"t": "d8d0b8",  # řemínek, nit
	"f": "ff9a2a", "F": "ffd25a", "e": "c8401a",  # oheň
	"x": "262a2c",  # tma
}
const TANNED := {"r": "c8935a", "R": "9a6a3a", "q": "e0b07a"}
const RAG := {"b": "8a90a0", "d": "606878", "p": "a8aebb"}

const ART := {
	"mallet": [
		"..oooooo........",
		".obbbbbbo.......",
		".obppppbo.......",
		".obbbbbbo.......",
		".odddddddo......",
		"..ooooodbo......",
		"......odbo......",
		"......odbo......",
		"......odbo......",
		"......odbo......",
		"......odbo......",
		"......odbo......",
		"......odbo......",
		"......obbo......",
		"......oddo......",
		".......oo.......",
	],
	"flame_1": [
		"....o...",
		"...ofo..",
		"...ofo..",
		"..offo..",
		"..ofefo.",
		".offefo.",
		".ofFFfo.",
		".ofFFfo.",
		"ofFFFefo",
		"ofFFFffo",
		"ofFFFFfo",
		"ofFFFFfo",
		".ofFFfo.",
		"..oooo..",
	],
	"flame_2": [
		"...o....",
		"..ofo...",
		"..ofo...",
		"..offo..",
		".ofefo..",
		".ofeffo.",
		".ofFFfo.",
		"ofFFFfo.",
		"ofFFFefo",
		"ofFFFffo",
		"ofFFFFfo",
		"ofFFFFfo",
		".ofFFfo.",
		"..oooo..",
	],
	"crucible": [
		"oooooooooooooooo",
		"oMxxxxxxxxxxxxMo",
		"omMxxxxxxxxxxMmo",
		".omllmmmmmmmMmo.",
		".ommmmmmmmmmMmo.",
		".ommmmmmmmmmMmo.",
		".ommmmmmmmmmMmo.",
		"..ommmmmmmmMmo..",
		"..oMMMMMMMMMMo..",
		"...oooooooooo...",
	],
	"bellows_open": [
		"oooo....................",
		"obbbooo.................",
		"obpppbbooo..............",
		"obbbbbbbbbooo...........",
		"odttttttttttdoooo.......",
		"odttttttttttttdmmmmmmmo.",
		"odttttttttttttdMMMMMMMo.",
		"odttttttttttdoooo.......",
		"obbbbbbbbbooo...........",
		"obpppbbooo..............",
		"obbbooo.................",
		"oooo....................",
	],
	"bellows_closed": [
		"........................",
		"........................",
		"oooooooooo..............",
		"obpppbbbbbooo...........",
		"odttttttttttdoooo.......",
		"odttttttttttttdmmmmmmmo.",
		"odttttttttttttdMMMMMMMo.",
		"odttttttttttdoooo.......",
		"obbbbbbbbbooo...........",
		"oooooooooo..............",
		"........................",
		"........................",
	],
	"tongs": [
		"oo..........oo..",
		"oMo........oMo..",
		".oMo......oMo...",
		"..oMo....oMo....",
		"...oMo..oMo.....",
		"....oMooMo......",
		".....oMMo.......",
		"....oMooMo......",
		"...omo..omo.....",
		"..omo....omo....",
		"..omo....omo....",
		".omo......omo...",
		".omo......omo...",
		"omo........omo..",
		"ooo........ooo..",
	],
	"needle": [
		"...........oo",
		"..........olo",
		".........olo.",
		"........olo..",
		".......olo...",
		"......olo....",
		".....olo.....",
		"....olo......",
		"...olo.......",
		"..olo........",
		".oxlo........",
		"oxxo.........",
		"ooo..........",
	],
	"plate": [
		"oooooooooooo",
		"ommmmmmmmmMo",
		"olmmmmmmmmMo",
		"ommmmmmmmmMo",
		"ommmmmmmmmMo",
		"ommmmmmmmmMo",
		"ommmmmmmmmMo",
		"ommmmmmmmmMo",
		"ommmmmmmmmMo",
		"ommmmmmmmmMo",
		"ommmmmmmmmMo",
		"ommmmmmmmmMo",
		"ommmmmmmmmMo",
		"oMMMMoooMMMo",
		"oMMMMoxoMMMo",
		"oMMMMoooMMMo",
		"ommmmmmmmmMo",
		"ommmmmmmmmMo",
		"ommmmmmmmmMo",
		"ommmmmmmmmMo",
		"ommmmmmmmmMo",
		"ommmmmmmmmMo",
		"ommmmmmmmmMo",
		"ommmmmmmmmMo",
		"ommmmmmmmmMo",
		"ommmmmmmmmMo",
		"oMMMMMMMMMMo",
		"oooooooooooo",
	],
	"logs": [
		"..........oooooooooooo..........",
		"....ooooooobbbbbbbbbbbbooooo....",
		"..oobbbbbbbbbbbbbbbbbbbbbbbbboo.",
		".obbbpppbbbbbbbbbbbbbbbpppbbbbo.",
		".obbdddbbbbdddbbbbbdddbbbbdddbo.",
		"opppbbbbbbbbbbbbbbbbbbbbbbbbppdo",
		"opdpbbbbdddbbbbbbbbdddbbbbbbpdpo",
		"opppbbbbbbbbbbbbbbbbbbbbbbbbpppo",
		".oooooooooooooooooooooooooooooo.",
	],
}


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var failed := false
	for name in ART:
		failed = not _save(_from_rows(ART[name], {}), name) or failed
	_save(_frame_hide({}), "hide_raw")
	_save(_frame_hide(TANNED), "hide_tanned")
	_save(_forge(), "forge")
	_save(_cloth({}), "cloth_leather")
	_save(_cloth(RAG), "cloth_rag")
	_save(_mandrel(), "mandrel")
	quit(1 if failed else 0)


func _col(ch: String, extra: Dictionary) -> Color:
	return Color(extra.get(ch, PALETTE.get(ch, "000000")))


func _from_rows(rows: Array, extra: Dictionary) -> Image:
	var w := 0
	for r in rows:
		w = maxi(w, r.length())
	var img := Image.create(w, rows.size(), false, Image.FORMAT_RGBA8)
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			if row[x] != ".":
				img.set_pixel(x, y, _col(row[x], extra))
	return img


func _rect(img: Image, x: int, y: int, w: int, h: int, ch: String, extra := {}) -> void:
	img.fill_rect(Rect2i(x, y, w, h), _col(ch, extra))


## Dřevěný rám 56 × 36 s napnutým kožichem a řemínky. extra přebarví kožich (vyčiněná kůže).
func _frame_hide(extra: Dictionary) -> Image:
	var img := Image.create(56, 36, false, Image.FORMAT_RGBA8)
	_rect(img, 0, 0, 56, 36, "o")
	_rect(img, 1, 1, 54, 34, "b")
	_rect(img, 1, 1, 54, 1, "p")
	_rect(img, 4, 4, 48, 28, "o")
	_rect(img, 5, 5, 46, 26, "x")
	# kožich: nepravidelný okraj, tmavší skvrny
	var hide := [[10, 8, 36, 20], [8, 11, 40, 14], [13, 7, 30, 1], [12, 28, 32, 1]]
	for r in hide:
		_rect(img, r[0], r[1], r[2], r[3], "r", extra)
	for p in [[14, 10], [30, 12], [20, 22], [38, 20], [24, 15], [34, 25]]:
		_rect(img, p[0], p[1], 3, 2, "R", extra)
	for p in [[18, 12], [36, 16], [27, 24]]:
		_rect(img, p[0], p[1], 2, 1, "q", extra)
	for i in 5:  # řemínky ke kolíkům rámu
		var x := 12 + i * 8
		_rect(img, x, 4, 1, 4, "t")
		_rect(img, x, 28, 1, 4, "t")
	for y in [12, 22]:
		_rect(img, 4, y, 5, 1, "t")
		_rect(img, 47, y, 5, 1, "t")
	for p in [[0, 0], [52, 0], [0, 32], [52, 32]]:  # kolíky v rozích
		_rect(img, p[0], p[1], 4, 4, "d")
	return img


## Kamenná výheň 64 × 28 s otvorem na oheň nahoře.
func _forge() -> Image:
	var img := Image.create(64, 28, false, Image.FORMAT_RGBA8)
	_rect(img, 0, 0, 64, 28, "o")
	_rect(img, 1, 1, 62, 26, "g")
	for row in 4:  # kvádry
		var y := 1 + row * 7
		_rect(img, 1, y + 6, 62, 1, "h")
		for x in range(1 + (row % 2) * 6, 63, 12):
			_rect(img, x, y, 1, 6, "h")
			_rect(img, x + 1, y, 10, 1, "s")
	_rect(img, 10, 0, 44, 6, "o")
	_rect(img, 11, 0, 42, 5, "x")
	_rect(img, 11, 3, 42, 2, "e")
	return img


## Kus kůže (nebo hadru) 16 × 16 na dlaždice: struktura a občasný šev.
func _cloth(extra: Dictionary) -> Image:
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	_rect(img, 0, 0, 16, 16, "b", extra)
	for p in [[2, 3], [9, 1], [13, 7], [5, 10], [11, 13], [1, 14]]:
		_rect(img, p[0], p[1], 2, 1, "d", extra)
	for p in [[6, 5], [12, 11], [3, 8]]:
		_rect(img, p[0], p[1], 1, 1, "p", extra)
	return img


## Trn s rukojetí 64 × 12.
func _mandrel() -> Image:
	var img := Image.create(64, 12, false, Image.FORMAT_RGBA8)
	_rect(img, 0, 0, 16, 12, "o")
	_rect(img, 1, 1, 14, 10, "b")
	_rect(img, 1, 1, 14, 2, "p")
	_rect(img, 1, 9, 14, 2, "d")
	_rect(img, 16, 3, 48, 6, "o")
	_rect(img, 16, 4, 47, 4, "m")
	_rect(img, 16, 4, 47, 1, "l")
	_rect(img, 16, 7, 47, 1, "M")
	return img


func _save(img: Image, name: String) -> bool:
	return img.save_png(OUT + name + ".png") == OK
