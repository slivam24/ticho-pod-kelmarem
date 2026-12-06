extends SceneTree
## Test výroby a minihier (bez okna): godot --headless --path . -s res://tests/test_craft.gd

var failed := false


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


func run(g: CraftGames, input_fn: Callable) -> float:
	var guard := 0
	while not g.done and guard < 5000:
		g.step(0.02, input_fn.call(g))
		guard += 1
	return g.accuracy()


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	var craft = root.get_node("Craft")
	var hero = root.get_node("Hero")
	var inv = root.get_node("Inventory")
	var gear = root.get_node("Gear")
	var q = root.get_node("Quests")
	for n in ["Hero", "Reputation", "Inventory", "Day"]:
		root.get_node(n).reset()
	q.state = {}
	var rng := RandomNumberGenerator.new()
	rng.seed = 3

	# Kvalita z přesnosti
	check([craft.quality_of(0.0), craft.quality_of(0.29), craft.quality_of(0.30), craft.quality_of(0.54), craft.quality_of(0.55), craft.quality_of(0.79), craft.quality_of(0.8)] == [1, 1, 2, 2, 3, 3, 4], "přesnost → kvalita 1 až 4")

	# Buben: perfektní stisky vs. nikdy
	var perfect := run(CraftGames.make("drum", 1, rng), func(g): return {"pressed": absf(fmod(g.time + 0.02, 1.2) - 1.0) < 0.011})
	check(perfect > 0.9, "Buben: stisk při zavření kruhu (%.2f)" % perfect)
	check(run(CraftGames.make("drum", 1, rng), func(_g): return {}) == 0.0, "Buben: bez stisku 0")

	# Žár: držení podle potřeby vs. nikdy
	var hold := run(CraftGames.make("heat", 1, rng), func(g): return {"held": g.heat < 0.55})
	check(hold > 0.7, "Žár: pásmo držím (%.2f)" % hold)
	check(run(CraftGames.make("heat", 1, rng), func(_g): return {}) == 0.0, "Žár: bez držení 0")
	var narrow := run(CraftGames.make("heat", 1, rng, 0.5), func(g): return {"held": g.heat < 0.55})
	check(narrow < hold, "užší pásmo při vaření je těžší")

	# Napětí
	var tens := run(CraftGames.make("tension", 1, rng), func(g): return {"held": g.pulling == false or g.tension < CraftGames.Tension.CENTERS[mini(g.pull(), 2)] - 0.01})
	check(tens > 0.6, "Napětí: pustím v zelené (%.2f)" % tens)
	check(run(CraftGames.make("tension", 1, rng), func(_g): return {"held": true}) == 0.0, "Napětí: přetržení = 0")

	# Kroužek
	var ring: CraftGames = CraftGames.make("ring", 1, rng)
	var fed := 0
	while not ring.done:
		var a := -1
		if not ring.showing() and fed < 4:
			a = ring.sequence[fed]
			fed += 1
		ring.step(0.05, {"arrow": a})
	check(ring.accuracy() == 1.0, "Kroužek: správná sekvence = 100 %")
	var bad: CraftGames = CraftGames.make("ring", 1, rng)
	while not bad.done:
		bad.step(0.05, {"arrow": (bad.sequence[0] + 1) % 4 if not bad.showing() and bad.entered.size() < 4 else -1})
	check(bad.accuracy() < 0.5, "Kroužek: špatné šipky")

	# Steh
	var good := run(CraftGames.make("stitch", 1, rng), func(g): return {"dy": clampf((g.target() - g.y) * 10.0, -1.0, 1.0)})
	check(good > 0.8, "Steh: sleduji čáru (%.2f)" % good)
	check(run(CraftGames.make("stitch", 1, rng), func(_g): return {"dy": 1.0}) < 0.5, "Steh: jedu mimo")

	# Úroveň zvětšuje okna
	check(CraftGames.make("heat", 10, rng).half_width > CraftGames.make("heat", 1, rng).half_width, "vyšší Výroba = širší okna")

	# Recepty
	inv.add("rat_pelt", 3)
	hero.c.energy = 12
	check(craft.missing("tan") == "" and craft.missing("smelt") == "CRAFT_NEED_LEVEL", "kůže jde hned, tavení až od Výroby 2")
	var res: Dictionary = craft.finish("tan", 0.9)
	check(inv.count("tanned_leather") == 1 and inv.count("rat_pelt") == 2 and hero.c.energy == 11 and hero.craft_xp == 1, "vyčinění: 1 kůže, 1 energie, 1 zk.")
	hero.c.energy = 1
	check(craft.missing("tan") == "CRAFT_NEED_ENERGY" and craft.finish("tan", 1.0).is_empty(), "nezačne na poslední bod energie")
	hero.c.energy = 12
	hero.craft_xp = 15
	inv.add("ore", 6)
	craft.finish("smelt", 0.9)
	check(inv.count("copper_brick") == 1 and inv.count("ore") == 3, "tavení: 3 rudy → cihla")
	craft.finish("smelt", 0.9)
	craft.finish("draw", 0.9)
	check(inv.count("copper_wire") == 2 and inv.count("copper_brick") == 1, "tažení: cihla → 2 dráty")
	craft.finish("draw", 0.9)

	# Kus s kvalitou a událost stopy V
	hero.craft_xp = 90
	inv.add("rag", 4)
	q.state.q_v1 = {"status": "active", "progress": 0}
	var xp: int = hero.craft_xp
	res = craft.finish("cloth_cap", 0.6)
	check(res.quality == 3 and gear.bag_count("cloth_cap") == 1 and hero.craft_xp == xp + 4, "čapka kvality Slabá, 3 + 1 zk.")
	check(q.state.q_v1.progress == 1, "V1: událost craft_cap (aspoň Slabá)")
	inv.add("rag", 4)
	q.state.q_v1.progress = 0
	craft.finish("cloth_cap", 0.4)
	check(q.state.q_v1.progress == 0 and gear.bag()[-1].q == 2, "Špatná čapka V1 nesplní")

	# Prsten vytrvalosti
	inv.add("copper_wire", 4)
	hero.craft_xp = 150
	q.state.q_v5 = {"status": "active", "progress": 0}
	res = craft.finish("ring_endurance", 0.9)
	check(res.item == "ring_endurance" and q.state.q_v5.progress == 1 and gear.bag_count("ring_endurance") == 1, "prsten vytrvalosti a událost V5")

	# Oprava u stolu
	var cap: Dictionary = gear.bag()[0]
	cap.max = 20
	cap.dur = 0
	inv.add("rag", 2)
	q.state.q_v3 = {"status": "active", "progress": 0}
	check(craft.repair(cap.uid, 0.5) and cap.max == 18 and cap.dur == 9 and q.state.q_v3.progress == 0, "oprava 50 %: maximum 18, odolnost 9, pod 55 % V3 nesplní")
	cap.dur = 0
	craft.repair(cap.uid, 1.0)
	check(cap.dur == cap.max and q.state.q_v3.progress == 1, "oprava 100 %: plná odolnost a V3")
	check(not craft.repair(gear.piece(gear.equipped.tool).uid, 1.0), "Věznický krumpáč u stolu ne")
	quit(1 if failed else 0)
