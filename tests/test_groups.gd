extends SceneTree
## Test skupin nepřátel, Krysího strážce a kořisti (bez okna): godot --headless --path . -s res://tests/test_groups.gd

var failed := false


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


func shares(area: int, single: bool, runs: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var out := {}
	for i in runs:
		var key := ",".join(CombatData.roll_group(area, single, rng))
		out[key] = out.get(key, 0) + 1
	return out


func near(n: int, runs: int, pct: float) -> bool:
	return absf(100.0 * n / runs - pct) < 4.0


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	var g := Combatant.from_enemy("rat_guardian")
	check(g.max_hp == 20 and g.defense == 13 and g.xp == 6 and g.flee_dc == 12 and g.abilities == ["guardian_bite"], "Krysí strážce: 20 životů, Obrana 13, 6 xp, útěk 12")
	check(g.mod("obr") + g.prof == 5 and CombatData.ABILITIES.guardian_bite.dice == [1, 6] and CombatData.ABILITIES.guardian_bite.add_mod == 1, "kousnutí +5 za 1d6 + 3")

	var s := shares(1, false, 4000)
	check(near(s.get("rat", 0), 4000, 80) and near(s.get("rat,rat", 0), 4000, 20), "oblast 1: 1 krysa 80 %, 2 krysy 20 %")
	s = shares(2, false, 4000)
	check(near(s["big_rat"], 4000, 30) and near(s["rat,rat,rat"], 4000, 25) and near(s["big_rat,rat,rat"], 4000, 25) and near(s["big_rat,big_rat"], 4000, 20), "oblast 2: tabulka skupin")
	s = shares(3, false, 4000)
	check(near(s["big_rat,big_rat,big_rat"], 4000, 30) and near(s["rat_guardian,big_rat,big_rat"], 4000, 30) and near(s["rat_guardian,rat_guardian,big_rat"], 4000, 25) and near(s["rat_guardian,rat_guardian,rat_guardian"], 4000, 15), "oblast 3: tabulka skupin")
	for area in [1, 2, 3]:
		check(shares(area, true, 500).keys().all(func(k): return not "," in k), "oblast %d bez Blesku: vždy jediný nepřítel" % area)

	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var meat := 0
	for i in 500:
		var d := CombatData.roll_drops(["rat_guardian"], rng)
		check_always(d)
		meat += d.get("rat_meat", 0)
	check(meat > 370 and meat < 430 and failed == false, "strážce: ocas a kožich vždy, maso 80 %% (%d/500)" % meat)

	# Na mapě: skupiny se losují při vstupu, útěk skupinu odstraní
	var hero = root.get_node("Hero")
	hero.reset()
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.battle_ui.delay = 0.0
	main.load_map("res://scenes/maps/mine3.tscn", Vector2i(3, 4), false)
	await process_frame
	var enemies: Array = main.map.get_children().filter(func(n): return n is Enemy)
	check(enemies.size() == 6 and enemies.all(func(e): return e.companions.is_empty()), "bez Blesku stojí na mapě jen jednotliví nepřátelé")
	hero.unlock("lightning_bolt")
	var multi := false
	for i in 20:
		main.load_map("res://scenes/maps/mine3.tscn", Vector2i(3, 4), false)
		await process_frame
		multi = multi or main.map.get_children().any(func(n): return n is Enemy and n.companions.size() == 2)
	check(multi, "s Bleskem jsou na mapě skupiny po třech")
	var e: Enemy = main.map.get_children().filter(func(n): return n is Enemy)[0]
	var lead := e.enemy_id
	check(lead in ["big_rat", "rat_guardian"], "vedoucí skupiny v oblasti 3 je velká krysa nebo strážce (%s)" % lead)
	var p = main.player
	hero.c.energy = 100
	hero.c.max_energy = 100
	var tries := 0
	while is_instance_valid(e) and not e.is_queued_for_deletion() and tries < 200:
		tries += 1
		p.place(e.cell() + Vector2i.LEFT)
		main._on_player_moved(e.cell() + Vector2i.LEFT)
		var guard := 0
		while main.battle_ui.visible and guard < 400:
			guard += 1
			var bt: Battle = main.battle_ui.battle
			if bt.outcome == "" and bt.current().side == 0 and main.battle_ui.menu.get_child_count() > 0:
				main.battle_ui.flee()
			await process_frame
		await process_frame
		hero.c.hp = hero.c.max_hp
		main.player.busy = false
	check(not is_instance_valid(e) or e.is_queued_for_deletion(), "po útěku skupina z mapy zmizí")
	quit(1 if failed else 0)


func check_always(d: Dictionary) -> void:
	if d.get("big_rat_tail", 0) != 1 or d.get("rat_pelt", 0) != 1:
		failed = true
		print("FAIL strážce vždy ocas a kožich")
