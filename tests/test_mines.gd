extends SceneTree
## Test tří těžebních oblastí (bez okna): godot --headless --path . -s res://tests/test_mines.gd

const AREAS := {
	"res://scenes/maps/mine.tscn": {"min": 3, "max": 8, "yield": 2, "rat": 0.05, "rats": 3},
	"res://scenes/maps/mine2.tscn": {"min": 7, "max": 13, "yield": 3, "rat": 0.10, "rats": 5},
	"res://scenes/maps/mine3.tscn": {"min": 12, "max": 20, "yield": 4, "rat": 0.15, "rats": 6},
}

var failed := false


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	var hero = root.get_node("Hero")
	var day = root.get_node("Day")
	hero.reset()
	day.reset()
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.mining_ui.delay = 0.0
	main.battle_ui.delay = 0.0
	var p = main.player

	# Každá oblast: hodnoty, počty, dosažitelnost (krysy se nepočítají, dají se porazit)
	for path in AREAS:
		var a: Dictionary = AREAS[path]
		var name: String = path.get_file().get_basename()
		main.load_map(path, Vector2i(1, 1), false)
		await process_frame
		var m = main.map
		check(m is MineArea and m.resist_min == a.min and m.resist_max == a.max and m.ore_yield == a.yield and is_equal_approx(m.rat_base, a.rat), "%s: odolnost %d až %d, výnos %d, krysa %d %%" % [name, a.min, a.max, a.yield, a.rat * 100])
		var veins: Array = m.get_children().filter(func(n): return n is Vein)
		var rats: Array = m.get_children().filter(func(n): return n is Enemy)
		var warps: Array = m.get_children().filter(func(n): return n is Warp)
		check(veins.size() == 6 and rats.size() == a.rats, "%s: 6 žil, %d krysy" % [name, a.rats])
		for r in rats:
			r.remove_from_group("blocker")
		var start: Vector2i = warps[0].cell()
		var reach := {start: true}
		var todo: Array[Vector2i] = [start]
		while not todo.is_empty():
			var c: Vector2i = todo.pop_front()
			for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
				var n: Vector2i = c + d
				if not reach.has(n) and p.can_walk(n):
					reach[n] = true
					todo.append(n)
		var near := func(cell: Vector2i) -> bool:
			return [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT].any(func(d): return reach.has(cell + d))
		check(veins.all(func(v): return near.call(v.cell())), "%s: ke všem žilám jde dojít" % name)
		check(warps.all(func(w): return reach.has(w.cell())) and rats.all(func(r): return near.call(r.cell())), "%s: ke všem východům i krysám jde dojít" % name)
		for w in warps:
			var target = load(w.target_map).instantiate()
			var tg: TileMapLayer = target.get_node("Ground")
			var td := tg.get_cell_tile_data(w.target_cell)
			check(td != null and not td.get_custom_data("solid"), "%s → %s: cíl přechodu je průchozí" % [name, w.target_map.get_file()])
			target.free()

	# Vstup do dalších oblastí podle úrovně těžby
	main.load_map("res://scenes/maps/mine.tscn", Vector2i(42, 6))
	await process_frame
	p.place(Vector2i(42, 5))
	main._on_player_moved(Vector2i(42, 5))
	await process_frame
	check(main.map.name == "Mine" and main.hud.message.text == "Stráž tě nepustí: tahle štola je od úrovně těžby 4.", "úroveň 1: do střední štoly ne")
	hero.add_mining_xp(60)
	main._on_player_moved(Vector2i(42, 5))
	await process_frame
	check(main.map.name == "Mine2" and p.cell == Vector2i(51, 30), "úroveň 4: střední štola")
	main._on_player_moved(Vector2i(55, 4))
	await process_frame
	check(main.map.name == "Mine2", "úroveň 4: do nejlepší ne")
	hero.add_mining_xp(150)
	main._on_player_moved(Vector2i(55, 4))
	await process_frame
	check(main.map.name == "Mine3" and hero.mining_level() == 7, "úroveň 7: nejlepší oblast")
	main._on_player_moved(Vector2i(2, 4))
	await process_frame
	main._on_player_moved(Vector2i(51, 31))
	await process_frame
	check(main.map.name == "Mine" and p.cell == Vector2i(42, 6), "zpátky do začátečnické oblasti")

	# Těžba v nejlepší oblasti
	day.reset()
	main.load_map("res://scenes/maps/mine3.tscn", Vector2i(12, 4))
	await process_frame
	check(day.phase() == "mining", "vstup do jakékoli oblasti = těžba")
	var inv = root.get_node("Inventory")
	inv.reset()
	var veins3: Array = main.map.get_children().filter(func(n): return n is Vein)
	check(veins3.all(func(v): return v.disguised and v.get_node("Rock").texture == Vein.POOR_TEX), "Inteligence 0: bohatá žíla vypadá zdálky jako chudá")
	for v in veins3:
		v.disguised = false
	check(veins3.all(func(v): return v.get_node("Rock").texture == (Vein.RICH_TEX if v.rich else Vein.POOR_TEX)), "odhalená bohatá a chudá ložiska mají vlastní obrázek")
	root.get_node("Hero").points["int"] = 1
	main.load_map("res://scenes/maps/mine3.tscn", Vector2i(12, 4))
	await process_frame
	check(main.map.get_children().filter(func(n): return n is Vein).all(func(v): return not v.disguised), "Inteligence +1: bohaté žíly vidět zdálky")
	root.get_node("Hero").points.erase("int")
	veins3 = main.map.get_children().filter(func(n): return n is Vein)
	for v in veins3:
		v.rich = false
	main._on_player_interact(Vector2i(12, 3))
	check(main.mining_ui.game.rat_base == 0.15, "šance na krysu z oblasti")
	while main.mining_ui.is_processing():
		main.mining_ui.strike_at(main.mining_ui.game.center)
	var guard := 0
	while main.player.busy and guard < 300:
		guard += 1
		var bt: Battle = main.battle_ui.battle
		if main.battle_ui.visible and bt.outcome == "" and bt.current().side == 0 and main.battle_ui.menu.get_child_count() > 0:
			main.battle_ui.flee()
		await process_frame
	check(inv.count("ore") == 4 or day.day > 1, "ložisko v nejlepší oblasti = 4 rudy (%d)" % inv.count("ore"))

	# Skupiny krys stojí při každém vstupu jinde: v otevřeném prostoru, dál od vstupu a od sebe
	var seen := {}
	var rules := true
	var rich := 0
	for i in 6:
		main.load_map("res://scenes/maps/mine2.tscn", Vector2i(51, 30), false)
		await process_frame
		var cells: Array = main.map.get_children().filter(func(n): return n is Enemy).map(func(n): return n.cell())
		seen[str(cells)] = true
		for v in main.map.get_children().filter(func(n): return n is Vein):
			rich += 1 if v.rich else 0
		for c in cells:
			rules = rules and absi(c.x - 51) + absi(c.y - 30) >= 7
			for o in cells:
				rules = rules and (o == c or absi(c.x - o.x) + absi(c.y - o.y) >= 5)
			for d in [Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1)]:
				rules = rules and p.can_walk(c + d)
	check(seen.size() >= 5, "krysy stojí po každém vstupu jinde (%d různých rozmístění z 6)" % seen.size())
	check(rich > 0 and rich < 36, "část ložisek je bohatá (%d z 36)" % rich)
	check(rules, "každá skupina v otevřeném prostoru, 7+ od vstupu a 5+ od ostatních")
	quit(1 if failed else 0)
