extends SceneTree
## Test textových map a generátoru: godot --headless --path . -s res://tests/test_maps.gd

var failed := false


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


func _initialize() -> void:
	# Rozměry a závazné počty z docs/mapa-tabora-a-dolu.md
	var sizes := {"nadvori": Vector2i(40, 25), "kancelar": Vector2i(12, 9), "ubikace": Vector2i(22, 12), "jidelna": Vector2i(18, 10),
			"dilna": Vector2i(16, 10), "kout_goblina": Vector2i(10, 8), "doly_1": Vector2i(48, 28), "doly_2": Vector2i(56, 32),
			"doly_3": Vector2i(60, 34), "dungeon": Vector2i(72, 28),
			"vesnice": Vector2i(40, 25), "hajovna": Vector2i(10, 8), "radnice": Vector2i(12, 9), "hostinec": Vector2i(14, 9), "obchod": Vector2i(10, 8), "kovarna": Vector2i(12, 9), "kozeluzna": Vector2i(12, 9), "bylinkarka": Vector2i(10, 8), "les": Vector2i(40, 25), "dul": Vector2i(40, 25), "dul_2": Vector2i(30, 20), "dul_3": Vector2i(30, 20)}  # vesnice: docs/mapa-vesnice.md
	var groups := {"doly_1": 3, "doly_2": 5, "doly_3": 6}  # o 50 % víc než docs (uživatel 6. 12. 2026)
	for nm in sizes:
		var d := MapData.load_file("res://data/maps/%s.txt" % nm)
		check(d.errors.is_empty() and d.size == sizes[nm], "%s: %dx%d bez chyb %s" % [nm, d.size.x, d.size.y, d.errors])
		if groups.has(nm):
			check(MapData.cells(d, "v").size() == 6 and MapData.cells(d, "R").size() == groups[nm], "%s: 6 ložisek a %d skupiny" % [nm, groups[nm]])
	var d1 := MapData.load_file("res://data/maps/doly_1.txt")
	check(MapData.cells(d1, "Y") == [Vector2i(5, 2)] and MapData.cells(d1, "H") == [Vector2i(45, 12)], "doly_1: Šeptající žíla (5, 2), Hřmotný kámen (45, 12)")

	# Každé místo akce stojí na předmětu (jinak svítí prázdný plácek) a přechod v dole je vidět (schody), uživatel 10. 12. 2026
	for f in DirAccess.get_files_at("res://scenes/maps"):
		if not f.ends_with(".tscn"):
			continue
		var sc: Node = load("res://scenes/maps/" + f).instantiate()
		var deco: TileMapLayer = sc.get_node_or_null("Deco")
		for n in sc.get_children():
			if n is Spot:
				var size := Vector2i(n.width if n.width > 0 else Spot.WIDTH.get(n.action, 1), n.height)
				var c0 := Vector2i(n.position / 16)
				var any: bool = Spot.LOOKS.has(n.action)  # vlastní obrázek (miska v hostinci)
				for dx in size.x:
					for dy in size.y:
						any = any or (deco != null and deco.get_cell_source_id(c0 + Vector2i(dx, dy)) != -1)
				check(any, "%s: %s na %s stojí na předmětu" % [f, n.name, c0])
			if n is Warp and sc is MineArea:
				check(deco != null and deco.get_cell_source_id(n.cell()) != -1, "%s: přechod %s je vidět" % [f, n.cell()])
		sc.free()

	# Chybné mapy
	var bad := MapData.parse("scene: x\nlegend:\n# tile 4\n. tile 3\nmap:\n###\n#.X\n##")
	check(bad.errors.size() == 2, "nerovné řádky a neznámý znak: %s" % [bad.errors])

	# Stavba do paměti: dlaždice, ložiska, skupiny, přesun pojmenovaného uzlu a kopie na více dlaždicích
	var root := Node2D.new()
	var stone := Node2D.new()
	stone.name = "ThunderStone"
	stone.set_meta("kind", "thunder")
	root.add_child(stone)
	MapData.build(d1, root)
	var ground: TileMapLayer = root.get_node("Ground")
	check(ground.get_used_rect().size == Vector2i(48, 28), "Ground 48x28")
	check(ground.get_cell_tile_data(Vector2i(0, 0)).get_custom_data("solid") and not ground.get_cell_tile_data(Vector2i(23, 27)).get_custom_data("solid"), "skála je pevná, vstup volný")
	check(root.get_node("Vein1").position == Vector2(18, 3) * 16 and root.has_node("Vein6") and not root.has_node("Vein7"), "6 ložisek, první na (18, 3)")
	check(root.has_node("Rat3") and not root.has_node("Rat4"), "3 strážní body")
	check(stone.position == Vector2(45, 12) * 16 and stone.get_meta("kind") == "thunder", "Hřmotný kámen: uzel přesunut, vlastnosti zůstaly")
	check(root.get_node("Warp").target_map.ends_with("mine2.tscn") and root.get_node("Warp").min_mining_level == 4 and root.get_node("Warp").cell() == Vector2i(42, 5), "hlídaná štola do oblasti 2 od těžby 4")
	check(root.get_node("Support").position == Vector2(22, 10) * 16 and root.get_node("Support2").position == Vector2(25, 10) * 16, "dvě podpěry jako značky")
	check(root.get_node("WhisperVein") is Marker2D, "chybějící uzel: značka na místě")
	MapData.build(d1, root)
	check(not root.has_node("Vein7") and root.get_node("Vein1").position == Vector2(18, 3) * 16 and not root.has_node("Warp5") and not root.has_node("Support3"), "druhá stavba nic nezdvojí")
	root.free()

	# Kopie pojmenovaného uzlu na víc dlaždicích (zával v dungeonu)
	var droot := Node2D.new()
	var collapse := Node2D.new()
	collapse.name = "Collapse"
	collapse.set_meta("speaker", "COLLAPSE_NAME")
	droot.add_child(collapse)
	MapData.build(MapData.load_file("res://data/maps/dungeon.txt"), droot)
	check(collapse.position == Vector2(71, 12) * 16 and droot.get_node("Collapse2").position == Vector2(71, 13) * 16 and droot.get_node("Collapse2").get_meta("speaker") == "COLLAPSE_NAME", "zával: uzel přesunut, druhá dlaždice je kopie s vlastnostmi")
	droot.free()

	# Vzhled (E): čela zdí, budovy se střechou a dveřmi, předměty na vrstvě Deco (díly, natažené, koleje)
	var proot := Node2D.new()
	MapData.build(MapData.load_file("res://data/maps/nadvori.txt"), proot)
	var pg: TileMapLayer = proot.get_node("Ground")
	var pd: TileMapLayer = proot.get_node("Deco")
	var tn := func(layer: TileMapLayer, c: Vector2i) -> String:
		var td := layer.get_cell_tile_data(c)
		return td.get_custom_data("name") if td else ""
	var solid := func(layer: TileMapLayer, c: Vector2i) -> bool:
		return layer.get_cell_tile_data(c).get_custom_data("solid")
	check(tn.call(pg, Vector2i(5, 0)) == "wall_face" and tn.call(pg, Vector2i(0, 5)) == "wall" and tn.call(pg, Vector2i(14, 9)) == "yard", "zeď nad nádvořím má čelo, boční zeď temeno, podlaha dvůr")
	check(tn.call(pg, Vector2i(2, 1)) == "b1.r_tl" and tn.call(pg, Vector2i(3, 4)) == "b1.w_win" and tn.call(pg, Vector2i(6, 5)) == "b1.door" and not solid.call(pg, Vector2i(6, 5)) and solid.call(pg, Vector2i(5, 5)), "kancelář: střecha, okno, průchozí dveře dole")
	check(tn.call(pg, Vector2i(6, 18)) == "b3.door" and tn.call(pg, Vector2i(2, 23)) == "b3.r_bl", "ubikace: dveře nahoře, střecha pod nimi")
	check(tn.call(pd, Vector2i(19, 11)) == "well.0.0" and tn.call(pd, Vector2i(20, 12)) == "well.1.1" and solid.call(pd, Vector2i(20, 12)), "studna 2×2 z dílů, pevná")
	check([22, 23, 24].map(func(x): return tn.call(pd, Vector2i(x, 14))) == ["bench.l", "bench.m", "bench.r"], "lavička natažená na tři dlaždice")
	check(tn.call(pd, Vector2i(3, 10)) == "grass" and not solid.call(pd, Vector2i(3, 10)) and tn.call(pd, Vector2i(17, 0)) == "torch", "tráva je průchozí, pochodeň na zdi")
	proot.free()
	var mroot := Node2D.new()
	MapData.build(d1, mroot)
	check(mroot.get_node("Deco").get_cell_tile_data(Vector2i(25, 18)).get_custom_data("name") == "rail.14", "koleje se napojí (odbočka dolů)")
	mroot.free()

	# Přechody (warp): cíl, úroveň, úkol; vadný zápis je chyba
	var w := MapData.parse("legend:\n# tile 4\n. tile 3\n+ warp res://a.tscn 2,3 level=4\nat:\n1,1 warp res://b.tscn 5,6 quest=q_x\nmap:\n###\n#.+\n###")
	var wroot := Node2D.new()
	MapData.build(w, wroot)
	var w1: Warp = wroot.get_node("Warp")
	var w2: Warp = wroot.get_node("Warp2")
	check(w.errors.is_empty() and w1.cell() == Vector2i(2, 1) and w1.target_map == "res://a.tscn" and w1.target_cell == Vector2i(2, 3) and w1.min_mining_level == 4, "warp z legendy: cíl a úroveň")
	check(w2.cell() == Vector2i(1, 1) and w2.needs_quest == "q_x" and w2.has_meta("generated"), "warp z at: úkol, generovaný")
	wroot.free()
	check(MapData.parse("legend:\n. tile 3\n+ warp res://a.tscn\nmap:\n.").errors.size() == 1, "warp bez cílové buňky je chyba")
	quit(1 if failed else 0)
