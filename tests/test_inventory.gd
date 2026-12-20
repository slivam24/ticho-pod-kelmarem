extends SceneTree
## Test inventáře (bez okna): godot --headless --path . -s res://tests/test_inventory.gd

var failed := false


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	root.get_node("Quests").gates = false
	var inv = root.get_node("Inventory")
	var hero = root.get_node("Hero")
	inv.reset()
	inv.add("ore", 3)
	inv.add("ore", 2)
	inv.add("neexistuje")
	check(inv.count("ore") == 5 and not inv.items.has("neexistuje"), "přidání: ruda 5, neznámý předmět se nepřidá")
	check(not inv.remove("ore", 6) and inv.count("ore") == 5, "nejde odebrat víc, než je")
	check(inv.remove("ore", 5) and not inv.items.has("ore"), "odebrání všeho smaže položku")
	check(inv.consumables().is_empty(), "bez lektvarů nic k použití")

	# Použití mimo boj
	hero.reset()
	inv.add("ore", 2)
	inv.add("potion_healing", 2)
	check(inv.consumables() == ["potion_healing"], "použitelný je jen lektvar")
	hero.c.hp = 1
	var out: PackedStringArray = inv.use("potion_healing", hero.c)
	check(hero.c.hp >= 1 + 4 and hero.c.hp <= 10 and inv.count("potion_healing") == 1, "lektvar vyléčí 2d4 + 2 (%d)" % hero.c.hp)
	check(out.size() == 1 and out[0].begins_with("Šaman se uzdraví o"), "hláška o léčení")
	check(inv.use("ore", hero.c).is_empty() and inv.count("ore") == 2, "rudu nejde použít")
	hero.c.hp = 9
	inv.use("potion_healing", hero.c)
	check(hero.c.hp == 10 and inv.count("potion_healing") == 0, "lektvar nepřeléčí nad maximum")

	# V boji
	hero.reset()
	inv.add("potion_healing", 1)
	var big := Combatant.from_enemy("rat")
	big.hp = 100
	var b := Battle.new([hero.c], [big])
	b.turn = b.order.find(hero.c)
	hero.c.hp = 2
	b.use_item("potion_healing", inv)
	check(hero.c.hp > 2 and hero.c.energy == 12 and inv.count("potion_healing") == 0, "lektvar v boji léčí a nestojí energii")
	check(b.current() != hero.c or b.outcome != "", "použití předmětu stojí tah")
	b.turn = b.order.find(hero.c)
	check(b.use_item("potion_healing", inv).is_empty(), "bez lektvaru nic")

	# Uložení
	inv.reset()
	inv.add("ore", 7)
	inv.add("potion_healing", 1)
	var saved = JSON.parse_string(JSON.stringify(inv.items))
	inv.reset()
	check(inv.can_load(saved), "uložený inventář jde načíst")
	inv.load_state(saved)
	check(inv.count("ore") == 7 and inv.count("potion_healing") == 1 and typeof(inv.items.ore) == TYPE_INT, "inventář obnoven")
	inv.load_state({"ore": 2, "hack": 5, "potion_healing": -3})
	check(inv.items == {"ore": 2}, "neznámé předměty a záporné počty se zahodí")
	check(not inv.can_load([1]) and not inv.can_load({"ore": "x"}) and inv.can_load(null), "vadný inventář odmítnut, chybějící je v pořádku")

	# Odměna za úkol
	hero.reset()
	inv.reset()
	var q = root.get_node("Quests")
	q.state = {}
	var rep = root.get_node("Reputation")
	rep.reset()
	q.talk("q_pickaxe")
	q.report("find_pickaxe")
	check(q.talk("q_pickaxe") == PackedStringArray(["Q1_PROGRESS"]), "bez krumpáče v inventáři úkol nejde odevzdat")
	inv.add("old_pickaxe")
	var lines: PackedStringArray = q.talk("q_pickaxe")
	check(hero.xp == 3 and rep.inmates == 2 and inv.count("old_pickaxe") == 0, "odměna: zkušenosti +3, vězni +2, krumpáč odevzdán")
	check(lines[-1] == "Odměna: zkušenosti +3, reputace u vězňů +2", "řádek s odměnou v dialogu: " + lines[-1])
	check(q.talk("q_pickaxe") == PackedStringArray(["Q1_DONE"]) and hero.xp == 3, "odměna se dá jen jednou")
	check(not Shop.can_sell("old_pickaxe"), "úkolový předmět nejde prodat")

	# Obrazovky
	check(InputMap.has_action("inventory"), "akce inventory (I / Select) existuje")
	hero.reset()
	inv.reset()
	inv.add("potion_healing", 1)
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var ev := InputEventAction.new()
	ev.action = "inventory"
	ev.pressed = true
	Input.parse_input_event(ev)
	await process_frame
	await process_frame
	var ui = main.inventory_ui
	check(ui.visible and main.player.busy and ui._buttons().size() == 1 and ui.detail.text.begins_with("Lektvar na zranění") and ui.detail.text.contains("\n• Životy +2d4 + 2"), "I otevře inventář s lektvarem (nasazené vybavení tu není)")
	hero.c.hp = 3
	ui.use("potion_healing")
	check(hero.c.hp > 3 and ui._buttons().is_empty() and ui.list.get_child_count() == 24, "lektvar použitý z inventáře")
	Input.parse_input_event(ev)
	await process_frame
	await process_frame
	check(not ui.visible and not main.player.busy, "I inventář zavře")

	# Nasazené vybavení je na obrazovce postavy: Enter sundá do batohu, v inventáři se znovu nasadí
	var gear = root.get_node("Gear")
	var slot: String = gear.equipped.keys()[0]
	var uid: int = gear.equipped[slot]
	main.character.open()
	main.character._unequip(slot)
	check(not gear.equipped.has(slot) and gear.bag().size() == 1 and main.character.detail.text == "Sundáno do batohu.", "postava: sundání kusu do batohu")
	main.character.hide()
	ui.open()
	check(ui._buttons().size() == 1, "sundaný kus je v inventáři")
	ui.toggle_gear(uid)
	check(gear.equipped.get(slot) == uid and ui._buttons().is_empty(), "inventář: Enter kus znovu nasadí")
	ui.hide()

	inv.add("potion_healing", 1)
	main.battle_ui.delay = 0.0
	var rat := Combatant.from_enemy("rat")
	rat.hp = 100
	main.battle_ui.start(Battle.new([hero.c], [rat]))
	var guard := 0
	while main.battle_ui.menu.get_child_count() == 0 and guard < 100:
		guard += 1
		await process_frame
	main.battle_ui._item_menu()
	check(main.battle_ui.menu.get_child(0).text == "Léčivý lektvar ×1", "menu Předmět v boji nabízí lektvar")
	quit(1 if failed else 0)
