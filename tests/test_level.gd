extends SceneTree
## Test zkušeností a úrovní (bez okna): godot --headless --path . -s res://tests/test_level.gd

var failed := false


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	var hero = root.get_node("Hero")
	var levels := []
	for x in [0, 4, 5, 14, 15, 30, 224, 225, 1000]:
		hero.reset()
		hero.add_xp(x)
		levels.append(hero.level())
	check(levels == [1, 1, 2, 2, 3, 4, 9, 10, 10], "tabulka zkušeností 5/15/30/…/225, maximum 10 (%s)" % [levels])

	hero.reset()
	var c: Combatant = hero.c
	c.hp = 6
	c.mana = 3
	check(hero.add_xp(5) == 1 and hero.level() == 2, "5 zkušeností = úroveň 2")
	check(c.max_hp == 17 and c.hp == 13, "životy +7 za úroveň (max 17, aktuální 6 + 7)")
	check(c.max_mana == 9 and c.mana == 5, "mana 2 + 2 × úroveň + Moudrost (max 9, aktuální 3 + 2)")
	check(c.max_energy == 12 and c.level == 2 and c.prof == 2, "energie beze změny, bonus dovednosti +2")
	check(hero.pending_points() == 1, "1 bod k rozdělení")
	check(hero.add_point("odl") and not hero.add_point("odl"), "bod jde přidat jen jednou za úroveň")
	check(hero.mod("odl") == 3 and c.max_energy == 13, "bod do Odolnosti je hned +1 (energie 13)")

	hero.add_xp(45)  # celkem 50 = úroveň 5
	check(hero.level() == 5 and c.prof == 3 and hero.pending_points() == 3, "úroveň 5: bonus dovednosti +3, 3 body k rozdělení")
	for i in 3:
		hero.add_point("sil")
	check(hero.mod("odl") == 3 and hero.mod("sil") == 4 and c.max_hp == 11 + 4 * 7 and c.max_energy == 13, "Síla +3 bodů = +4, životy 8 + Odolnost + 7 za úroveň (39)")

	hero.add_xp(1000)  # úroveň 10, 5 nových bodů
	for i in 5:
		hero.add_point("mdr")
	hero.reset()
	hero.add_xp(225)
	for i in 8:
		hero.add_point("mdr")
	check(hero.mod("mdr") == 11 and hero.pending_points() == 1, "Moudrost bez stropu: 3 + 8 bodů = +11")
	check(hero.add_point("sil") and hero.pending_points() == 0, "zbylý bod jde jinam")

	# Úder 2d8 + 2x Síla, krit 4d8
	var max_dmg := [0, 0]
	for i in 2:
		hero.reset()
		hero.add_xp([0, 50][i])
		for s in 300:
			var rat := Combatant.from_enemy("rat")
			rat.hp = 100
			rat.max_hp = 100
			rat.defense = 0
			var rng := RandomNumberGenerator.new()
			rng.seed = hash(s)
			hero.c.energy = hero.c.max_energy
			var b := Battle.new([hero.c], [rat], rng)
			b.turn = b.order.find(hero.c)
			b.use("strike")
			max_dmg[i] = maxi(max_dmg[i], 100 - rat.hp)
	check(max_dmg.all(func(m): return m <= 34 and m > 18), "Úder: 2d8 + 2 (krit 4d8 + 2) na úrovni 1 i 5 (%s)" % [max_dmg])

	# Uložení bodů
	hero.reset()
	hero.add_xp(30)
	hero.add_point("obr")
	var saved: Dictionary = JSON.parse_string(JSON.stringify(hero.to_save()))
	hero.reset()
	check(hero.can_load(saved), "uložený hrdina jde načíst")
	hero.load_state(saved)
	check(hero.level() == 4 and hero.points == {"obr": 1} and hero.pending_points() == 2, "úroveň a body obnoveny")
	check(not hero.can_load({"hp": 1, "energy": 1, "mana": 1, "xp": 1, "points": {"hack": 1}}), "neznámá vlastnost v uložené hře odmítnuta")
	check(hero.can_load({"hp": 1, "energy": 1, "mana": 1, "xp": 1}), "starší uložená hra bez bodů jde načíst")

	# Po vítězném boji s novou úrovní se ukáže výběr vlastnosti
	hero.reset()
	hero.add_xp(4)
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.battle_ui.delay = 0.0
	main._on_player_moved(Vector2i(19, 0))
	await process_frame
	var rat_cell: Vector2i = main.map.get_node("Rat1").cell()
	main.player.place(rat_cell + Vector2i.DOWN)
	main._on_player_moved(rat_cell + Vector2i.DOWN)
	var hb: Battle = main.battle_ui.battle  # Úder často mine: hrdina nesmí prohrát ani usnout, krysy padnou na jeden zásah
	hb.fighters[0].hp = 100
	hb.fighters[0].max_hp = 100
	hb.fighters[0].max_energy = 100
	hb.fighters[0].energy = 100
	for f in hb.foes(hb.fighters[0]):
		f.hp = 1
	var guard := 0
	while not main.level_up.visible and guard < 300:
		guard += 1
		var bt: Battle = main.battle_ui.battle
		if main.battle_ui.visible and bt.outcome == "" and bt.current().side == 0 and main.battle_ui.menu.get_child_count() > 0:
			main.battle_ui.choose_ability("strike")
		await process_frame
	check(main.level_up.visible and main.player.busy, "po výhře s novou úrovní se ukáže výběr vlastnosti")
	check(main.level_up.title.text.begins_with("Úroveň 2!"), "nadpis: " + main.level_up.title.text)
	main.level_up.choose("mdr")
	await process_frame
	check(not main.level_up.visible and not main.player.busy and hero.points == {"mdr": 1}, "po výběru se hra vrátí na mapu")
	quit(1 if failed else 0)
