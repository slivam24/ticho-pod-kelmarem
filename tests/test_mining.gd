extends SceneTree
## Test těžby (bez okna): godot --headless --path . -s res://tests/test_mining.gd

var failed := false


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	root.get_node("Quests").gates = false
	var rng := RandomNumberGenerator.new()
	rng.seed = 7

	# Parametry podle úrovně a Inteligence
	var g := Mining.new(1, 0, rng)
	check(is_equal_approx(g.zone, 0.10) and is_equal_approx(g.cross_time, 1.0), "úroveň 1: zóna 10 %, přejetí 1 s")
	g = Mining.new(10, 0, rng)
	check(is_equal_approx(g.zone, 0.25) and is_equal_approx(g.cross_time, 1.6), "úroveň 10: zóna 25 %, přejetí 1,6 s")
	check(is_equal_approx(Mining.new(1, 0, rng, Vector2i(3, 8), 0.0, 1).zone, 0.12) and is_equal_approx(Mining.new(1, 5, rng).zone, 0.10), "Inteligence +1 = zóna +2 %, Síla zónu nemění")
	check(is_equal_approx(Mining.new(10, 0, rng, Vector2i(3, 8), 0.0, 5).zone, 0.35) and Mining.new(10, 0, rng, Vector2i(3, 8), 0.0, 20).zone <= Mining.MAX_ZONE, "zóna má strop 40 %")
	g = Mining.new(13, 0, rng)
	check(g.reduction("hit") == 15 and is_equal_approx(g.zone, 0.25), "úroveň s krumpáčem nad 10: úder ubere víc, zóna jako na 10")

	# Ukazatel tam a zpět
	g = Mining.new(1, 0, rng)
	check(is_equal_approx(g.pointer(0.0), 0.0) and is_equal_approx(g.pointer(0.5), 0.5) and is_equal_approx(g.pointer(1.0), 1.0), "ukazatel jede zleva doprava")
	check(is_equal_approx(g.pointer(1.25), 0.75) and is_equal_approx(g.pointer(2.0), 0.0), "a zase zpátky")

	# Hodnocení úderu
	g.center = 0.5
	check(g.judge(0.5) == "hit" and g.judge(0.549) == "hit", "střed i okraj zóny = zásah")
	check(g.judge(0.58) == "near" and g.judge(0.4) == "near", "pásmo vedle zóny = těsně vedle")
	check(g.judge(0.65) == "miss" and g.judge(0.0) == "miss", "dál = vedle")
	var centers_ok := true
	for i in 200:
		g._new_zone()
		centers_ok = centers_ok and g.center - g.zone >= 0.0 and g.center + g.zone <= 1.0
	check(centers_ok, "zóna i s pásmem je vždy celá na liště")

	# Odolnost: mimo těžba/2 (aspoň 1), vedle těžba, zásah těžba + 2
	g = Mining.new(1, 0, rng, Vector2i(5, 5))
	check(g.resistance == 5 and g.reduction("miss") == 1 and g.reduction("near") == 1 and g.reduction("hit") == 3, "úroveň 1: mimo 1, vedle 1, zásah 3")
	g = Mining.new(4, 0, rng, Vector2i(3, 8))
	check(g.resistance >= 3 and g.resistance <= 8 and g.reduction("miss") == 2 and g.reduction("near") == 4 and g.reduction("hit") == 6, "úroveň 4: mimo 2, vedle 4, zásah 6")
	check(Mining.new(7, 0, rng).reduction("miss") == 3 and Mining.new(2, 0, rng).reduction("miss") == 1, "těžba / 2 dolů, aspoň 1")
	var ranges_ok := true
	for i in 100:
		var r := Mining.new(1, 0, rng, Vector2i(8, 13)).resistance
		ranges_ok = ranges_ok and r >= 8 and r <= 13
	check(ranges_ok, "odolnost v rozmezí oblasti")

	# Průběh těžby a krysa
	g = Mining.new(1, 0, rng, Vector2i(5, 5))
	g.hero = Combatant.new()
	g.hero.energy = 10
	g.strike(g.center)
	check(not g.done() and g.resistance == 2 and g.hero.energy == 9 and g.ore() == 0 and not g.rat_appears(), "zásah: odolnost 5 -> 2, energie -1, ještě nic nevytěženo")
	g.strike(g.center)
	check(g.done() and g.broken() and g.ore() == 2 and g.misses() == 0 and is_equal_approx(g.rat_chance(), 0.05), "2 zásahy rozbijí ložisko: 2 kusy, krysa 5 %")
	check(g.strike(g.center) == "" and g.results.size() == 2, "po vytěžení už nic")
	g = Mining.new(1, 0, rng, Vector2i(5, 5))
	g.hero = Combatant.new()
	g.hero.energy = 10
	g.strike(-1.0)
	g.strike(-1.0)
	g.strike(g.center)
	check(g.done() and g.misses() == 2 and g.ore() == 2 and is_equal_approx(g.rat_chance(), 0.45) and g.hero.energy == 7, "2× mimo + zásah, krysa 45 %")
	g.results.append_array(["miss", "miss", "miss"])
	check(is_equal_approx(g.rat_chance(), 0.8), "krysa nejvýš 80 %")
	g.results.resize(3)
	var g2 := Mining.new(1, 0, rng, Vector2i(13, 13))
	g2.hero = Combatant.new()
	g2.hero.energy = 2
	g2.strike(g2.center)
	g2.strike(g2.center)
	check(g2.done() and not g2.broken() and g2.ore() == 0 and not g2.rat_appears(), "došla energie dřív než odolnost: nic se nevytěží")
	var rats := 0
	for i in 2000:
		if g.rat_appears():
			rats += 1
	check(rats > 800 and rats < 1000, "krysa vyleze přibližně podle šance (%d/2000)" % rats)

	# Strom voleb Těžby (kapitola 2) v minihře
	g = Mining.new(7, 0, rng, Vector2i(40, 40))
	g.perks = ["strong_arm", "steady_vein", "vein_master", "quiet_dig"]
	g.ore_yield = 16
	g.strike(g.center)
	check(g.resistance == 40 - 13, "Silná ruka: první úder 9 × 1,5 dolů = 13, zbývá %d" % g.resistance)
	g.strike(g.center)
	check(g.resistance == 40 - 13 - 9, "druhý úder už bez bonusu")
	check(g.ore() == 0, "nepovolené ložisko nic nedá ani s volbami")
	g.resistance = 1
	g.strike(g.center)
	check(g.ore() == 16 + 4 + 5, "vše v zelené: Pevná žíla +4, Mistr žíly +5")
	check(g.rat_chance() == 0.0, "Tiché kopání: bez úderu mimo krysa nepřijde")
	g.results.assign(["hit", "near"])
	check(g.ore() == 16 + 4, "těsně vedle: jen Pevná žíla")
	g.results.assign(["hit", "miss"])
	check(g.ore() == 16 and is_equal_approx(g.rat_chance(), 0.1), "úder mimo: bez bonusu, krysa 10 %")

	# Úroveň těžby
	var hero = root.get_node("Hero")
	hero.reset()
	check(hero.mining_level() == 1, "začátek: úroveň těžby 1")
	check(hero.add_mining_xp(9) == 0 and hero.add_mining_xp(1) == 1 and hero.mining_level() == 2, "10 kusů = úroveň 2")
	check(hero.add_mining_xp(1000) == 8 and hero.mining_level() == 10, "strop úroveň 10")
	hero.reset()
	hero.add_mining_xp(35)
	var saved = JSON.parse_string(JSON.stringify(hero.to_save()))
	hero.reset()
	check(hero.can_load(saved), "uložený hrdina s těžbou jde načíst")
	hero.load_state(saved)
	check(hero.mining_xp == 35 and hero.mining_level() == 3, "zkušenosti těžby obnoveny")
	saved.erase("mining_xp")
	hero.load_state(saved)
	check(hero.mining_xp == 0, "starší uložená hra bez těžby začne na 0")
	saved.mining_xp = "x"
	check(not hero.can_load(saved), "vadné zkušenosti těžby odmítnuty")

	# Úkoly s množstvím
	var q = root.get_node("Quests")
	q.state = {}
	q.talk("q_pickaxe")
	q.report("find_pickaxe", 3)
	check(q.state.q_pickaxe.progress == 1, "úkol počítá množství a nepřeteče počet")
	q.state = {}

	# Ve hře: žíla v dolech
	hero.reset()
	var inv = root.get_node("Inventory")
	inv.reset()
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.mining_ui.delay = 0.0
	main.battle_ui.delay = 0.0
	main.fixed_rng = RandomNumberGenerator.new()  # těžba a boj s krysou bez seedu: test občas padal
	main.fixed_rng.seed = 1
	main.group_rng.seed = 1
	main.load_map("res://scenes/maps/mine.tscn", Vector2i(18, 4))
	await process_frame
	var veins: Array = main.map.get_children().filter(func(n): return n is Vein)
	check(veins.size() == 6, "v dolech je 6 žil")
	for v in veins:
		v.rich = false  # bohatá žíla (náhoda) by dala o rudu víc
	check(not main.player.can_walk(Vector2i(18, 3)), "žíla blokuje cestu")
	var energy: int = hero.c.energy
	main._on_player_interact(Vector2i(18, 3))
	check(main.mining_ui.visible and main.player.busy and hero.c.energy == energy, "Enter u ložiska: minihra, energie se bere za úder")
	check(main.mining_ui.title.text.begins_with("Odolnost ložiska") and main.mining_ui.title.text.ends_with("úder 1"), "nadpis: " + main.mining_ui.title.text)
	var strikes := 0
	while main.mining_ui.is_processing() and strikes < 20:
		strikes += 1
		main.mining_ui.strike_at(main.mining_ui.game.center)
	check(hero.c.energy == energy - strikes and strikes >= 1 and strikes <= 3, "každý úder stál 1 energii (%d úderů)" % strikes)
	var guard := 0
	while main.player.busy and guard < 300:
		guard += 1
		var bt: Battle = main.battle_ui.battle
		if main.battle_ui.visible and bt.outcome == "" and bt.current().side == 0 and main.battle_ui.menu.get_child_count() > 0:
			main.battle_ui.choose_ability("strike")
		await process_frame
	await process_frame
	check(not main.player.busy and not main.mining_ui.visible, "po těžbě zpátky na mapě")
	check(inv.count("ore") == 2 and hero.mining_xp == 2, "ruda +2 a zkušenosti těžby +2")
	check(main.map.get_children().filter(func(n): return n is Vein and not n.is_queued_for_deletion()).size() == 5, "vytěžená žíla zmizí")

	hero.c.energy = 0
	main._on_player_interact(Vector2i(9, 2))
	check(not main.mining_ui.visible and not main.player.busy, "bez energie se netěží")
	quit(1 if failed else 0)
