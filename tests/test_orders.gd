extends SceneTree
## Test prodeje kusů, zakázek, steaku, jídla a Hladového: godot --headless --path . -s res://tests/test_orders.gd

var failed := false


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	var hero = root.get_node("Hero")
	var inv = root.get_node("Inventory")
	var gear = root.get_node("Gear")
	var day = root.get_node("Day")
	var rep = root.get_node("Reputation")
	var orders = root.get_node("Orders")
	var craft = root.get_node("Craft")
	var q = root.get_node("Quests")
	for n in ["Hero", "Reputation", "Inventory", "Day"]:
		root.get_node(n).reset()
	q.state = {}

	# Prodej: 50 % hodnoty × kvalita × stav
	var boots: Dictionary = gear._make("leather_boots", 4)
	for id in Shop.PIECE_VALUE:  # hodnota kusu = 2 × suroviny z receptu
		var sum := 0.0
		for m in craft.RECIPES[id].in:
			sum += Shop.MATERIAL_VALUE[m] * craft.RECIPES[id].in[m]
		check(Shop.PIECE_VALUE[id] == roundi(2 * sum), "hodnota %s podle vzorce (%d, vzorec %d)" % [id, Shop.PIECE_VALUE[id], roundi(2 * sum)])
	check(Shop.piece_price(boots) == 12, "boty Normální: 12 zl")
	boots.dur = boots.max / 2
	check(Shop.piece_price(boots) == 6, "poloviční odolnost: 6 zl")
	var cap: Dictionary = gear._make("cloth_cap", 1)
	check(Shop.piece_price(cap) == 1, "Zmetek: nejméně 1 zl")
	var pr: Dictionary = gear.owned[0]
	check(Shop.piece_price(pr) == 0, "vězeňská košile se nevykoupí")
	var g0: int = inv.gold
	check(Shop.sell_piece(inv, gear, boots.uid) and inv.gold == g0 + 6 and gear.piece(boots.uid).is_empty(), "prodej kusu")
	check(not Shop.sell_piece(inv, gear, gear.equipped.body), "nasazený kus ne")
	gear.owned.erase(cap)

	# Zakázky
	day.day = 3
	check(orders.offered("NPC_JIRKA") == "", "o2 bez Výroby 2 se nenabízí")
	hero.craft_xp = 5
	check(hero.craft_level() >= 1 and orders.offered("NPC_MERCHANT_NAME") == "o1", "o1 od Výroby 1 a dne 3")
	orders.accept("o1")
	check(orders.offered("NPC_MERCHANT_NAME") == "" and orders.deliverable("NPC_MERCHANT_NAME") == "", "aktivní zakázka se nenabízí znovu a nejde bez kusů")
	gear.add_piece("cloth_cap", 2)
	gear.add_piece("cloth_cap", 3)
	check(orders.deliverable("NPC_MERCHANT_NAME") == "", "kvalita pod minimem neprojde")
	gear.add_piece("cloth_cap", 4)
	check(orders.deliverable("NPC_MERCHANT_NAME") == "o1", "Slabá + Normální stačí")
	var st: int = rep.staff
	var gold: int = inv.gold
	var hud_at_signal := ["?"]
	var spy := func(): hud_at_signal[0] = orders.hud_text()
	inv.changed.connect(spy)
	check(orders.deliver("o1") == 8 + 6 and inv.gold == gold + 14 and rep.staff == st + 2, "odměna 8 + 6 zl, +2 reputace (ne všechny Normální)")
	inv.changed.disconnect(spy)
	check(hud_at_signal[0] == "", "HUD se po odevzdání překreslí už bez zakázky: " + hud_at_signal[0])
	check(gear.bag_count("cloth_cap") == 1, "zůstal kus Špatné kvality")
	check(orders.offered("NPC_MERCHANT_NAME") == "", "další zakázka až druhý den")
	day.day = 4
	check(orders.offered("NPC_MERCHANT_NAME") == "o4", "o4 druhý den po o1")

	# Propadnutí
	orders.accept("o4")
	for i in 4:
		check(orders.night().size() == 0, "noc %d: zakázka běží" % (i + 1))
	st = rep.staff
	check(orders.night().size() == 1 and not orders.active.has("o4") and rep.staff == st - 2, "po limitu propadne a stojí −2")
	var saved: Dictionary = orders.to_save()
	orders.reset()
	orders.load_state(JSON.parse_string(JSON.stringify(saved)))
	check(orders.ended.has("o1") and orders.ended.has("o4"), "uložení a načtení")

	# Steak a druhé jídlo dne
	inv.add("rat_meat", 2)
	hero.craft_xp = 30
	hero._recompute()
	var meat_before: int = inv.count("rat_meat")
	hero.c.energy = hero.c.max_energy
	var res = craft.finish("steak", 0.9)
	check(res.item == "rat_steak_4" and inv.count("rat_steak_4") == 1 and inv.count("rat_meat") == meat_before - 1, "steak kvality Normální z masa")
	var max_e: int = hero.c.max_energy
	day.ate = false
	day.snacked = false
	hero.c.energy = max_e
	var lines: PackedStringArray = inv.use("rat_steak_4", hero.c)
	check(lines.size() == 2 and hero.c.energy == max_e + 3 and day.ate and day.snacked, "steak Normální: nasytí, +3 energie i nad maximum")
	inv.add("bread_cheese")
	lines = inv.use("bread_cheese", hero.c)
	check(lines[0].contains("nevejde") and inv.count("bread_cheese") == 1 and hero.c.energy == max_e + 3, "druhé jídlo z inventáře jen jednou za den")
	inv.add("ring_endurance")
	gear.equip(gear.bag().filter(func(p): return p.id == "ring_endurance")[0].uid)
	check(hero.c.max_energy == max_e + 1 and hero.c.energy == max_e + 4, "energie nad maximum zůstane i po změně vybavení")

	# Těžký žaludek ze špatného steaku
	day.snacked = false
	hero.c.energy = 5
	inv.add("rat_steak_1")
	inv.use("rat_steak_1", hero.c)
	check(hero.c.energy == 5 and day.stomach == 3, "Zmetek: energie hned neubude")
	day.sleep(true)
	check(hero.c.energy == hero.c.max_energy - 3, "ráno o 3 energie méně")
	day.snacked = false
	hero.c.energy = 2
	inv.add("rat_steak_2")
	inv.use("rat_steak_2", hero.c)
	check(hero.c.energy == 2 and day.stomach == 1, "Špatná večer: zatím nic")
	day.sleep(true)
	check(hero.c.energy == hero.c.max_energy - 1 and day.stomach == 0 and not day.hungry, "ráno o 1 energii méně")

	# Hladový
	day.ate = false
	day.sleep(true)
	check(day.hungry and hero.c.energy == hero.c.max_energy / 2 and not day.snacked, "bez jídla: Hladový, energie na půl")
	day.ate = true
	day.sleep(true)
	check(not day.hungry and hero.c.energy == hero.c.max_energy, "po jídle plná energie")
	day.ate = false
	day.sleep(true)
	hero.c.energy = 1
	inv.use("bread_cheese", hero.c)
	check(not day.hungry and hero.c.energy == 4, "chléb se sýrem ruší Hladový, +3 energie")
	day.snacked = false
	inv.add("stew")
	inv.use("stew", hero.c)
	check(hero.temp.get("sil", 0) == 1 and hero.c.energy == 6, "dušené maso +1 Síla a +2 energie")

	# Charisma a kvalita Dobrá (docs: další plány 2.4)
	hero.points = {"cha": -hero.BASE_MODS.cha}
	var base: int = orders.reward("o1", [4, 4])
	check(orders.reward("o1", [5, 4]) > base and orders.max_active() == 2, "Dobrá dá víc, bez Charismy 2 zakázky")
	hero.points = {"cha": 3 - hero.BASE_MODS.cha}
	check(orders.reward("o1", [4, 4]) == floori(base * 1.09) and orders.max_active() == 3, "Charisma +3: odměna +9 %, 3 zakázky")
	check(Shop.piece_price({"id": "leather_boots", "q": 4, "dur": 10, "max": 10}, 0, 10) > Shop.piece_price({"id": "leather_boots", "q": 4, "dur": 10, "max": 10}), "Charisma zvedne výkup kusu")
	hero.points = {}

	# Kapitola 2 (uživatel 11. 12. 2026): zakázky jen z kůže a mědi, opakované zakázky, plný výkup s nasycením trhu
	var vil = root.get_node("Village")
	vil.chapter = 2
	for id in orders.ORDERS:
		if orders.ORDERS[id].get("chapter", 1) == 2:
			check(orders.ORDERS[id].items.keys().all(func(it): return not craft.RECIPES[it].in.has("rag")), "zakázka %s kapitoly 2 bez hadrů" % id)
	hero.craft_xp = 315  # Výroba 7
	orders.reset()
	for id in ["o8", "o9", "o10", "o11"]:
		orders.ended[id] = 1
	day.day = 10
	var r: String = orders.offered("NPC_SMITH")
	check(orders.ORDERS.get(r, {}).get("repeat", false), "po příběhových zakázkách kovář nabízí opakovanou: " + r)
	check(orders.reward(r, [4]) == floori(Shop.PIECE_VALUE[orders.ORDERS[r].items.keys()[0]] * orders.PAY), "opakovaná platí dvojnásobek hodnoty")
	orders.accept(r)
	check(orders.offered("NPC_SMITH") == "", "druhou opakovanou kovář nedá, dokud běží první")
	orders._finish(r)
	day.day = 11
	check(orders.offered("NPC_SMITH") == "", "den po vyřízení ještě ne")
	day.day = 12
	check(orders.offered("NPC_SMITH") != "", "za 2 dny další opakovaná")
	var ring := {"id": "ring_odl", "q": 4, "dur": 60, "max": 60}
	var full: int = Shop.piece_price(ring)
	check(full == Shop.PIECE_VALUE.ring_odl, "kapitola 2: kus za celou hodnotu (%d)" % full)
	vil.glut = {"ring_odl": 2}
	check(Shop.piece_price(ring) == floori(full * 0.64), "dva prodané prsteny: cena 64 %")
	inv.gold = 0
	gear.owned.append({"uid": 9901, "id": "ring_odl", "q": 4, "dur": 60, "max": 60})
	check(Shop.sell_piece(inv, gear, 9901) and vil.glut.ring_odl == 3, "prodej zvedne nasycení")
	vil.night(1)
	check(vil.glut.ring_odl == 2, "za noc se trh o krok vzpamatuje")
	check(Shop.buy_price("copper_wire") * 4 >= full and Shop.buy_price("tanned_leather") * 3 >= Shop.PIECE_VALUE.leather_boots, "koupené suroviny stojí aspoň plnou cenu kusu (bez smyčky)")
	vil.chapter = 1
	quit(1 if failed else 0)
