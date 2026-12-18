extends SceneTree
## Test lektvarů energie a many a meditace (bez okna): godot --headless --path . -s res://tests/test_energy.gd

var failed := false


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	var hero = root.get_node("Hero")
	var inv = root.get_node("Inventory")
	var day = root.get_node("Day")
	hero.reset()
	inv.reset()
	day.reset()
	var c: Combatant = hero.c

	# Lektvary mimo boj
	inv.add("potion_energy", 2)
	inv.add("potion_mana", 1)
	c.energy = 3
	var out: PackedStringArray = inv.use("potion_energy", c)
	check(c.energy == 7 and out[0] == "Šaman získá 4 energie." and inv.count("potion_energy") == 1, "lektvar energie: +4")
	c.energy = c.max_energy - 1
	out = inv.use("potion_energy", c)
	check(c.energy == c.max_energy and out[0] == "Šaman získá 1 energie.", "nepřeteče, hláška ukáže skutečný zisk")
	c.mana = 1
	inv.use("potion_mana", c)
	check(c.mana == 5 and inv.items.is_empty(), "lektvar many: +4")

	# V boji
	inv.add("potion_mana", 1)
	var rat := Combatant.from_enemy("rat")
	rat.hp = 100
	var b := Battle.new([c], [rat])
	b.turn = b.order.find(c)
	c.mana = 0
	var e: int = c.energy
	b.use_item("potion_mana", inv)
	check(c.mana == 4 and c.energy == e, "lektvar many v boji: nestojí energii")

	# Obchod
	check(Shop.buy_price("potion_energy") == 21 and Shop.sell_price("potion_mana") == 7, "ceny: 21 zl, výkup 7")
	inv.gold = 42
	check(Shop.buy(inv, "potion_energy") and Shop.buy(inv, "potion_mana") and inv.gold == 0, "obchodník oba prodává")

	# Meditace
	hero.reset()
	day.reset()
	c = hero.c
	c.mana = 0
	c.energy = 5
	check(day.meditate() and c.mana == 4 and c.energy == 8, "meditace: mana +4, první za den energie +2 a +1 za Moudrost +3")
	check(not day.meditate() and c.mana == 4, "jen jednou denně")
	day.norm_done = true
	day.sleep(true)
	check(not day.meditated, "ráno jde meditovat znovu")
	c.mana = c.max_mana - 1
	day.meditate()
	check(c.mana == c.max_mana, "mana nepřeteče")

	# Uložení
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var path := "user://test_energy_save.json"
	check(main.SaveGame.write(main, path), "uložení")
	day.meditated = false
	check(main.SaveGame.read(main, path) and day.meditated, "meditace dne se ukládá")
	DirAccess.remove_absolute(path)

	# Podložka v ubikaci
	hero.reset()
	day.reset()
	main.load_map("res://scenes/maps/ubikace.tscn", Vector2i(18, 8))
	await process_frame
	check(main.map.get_node("Mat").cell() == Vector2i(18, 9), "podložka stojí v ubikaci")
	hero.c.mana = 1
	main._on_player_interact(Vector2i(18, 9))
	check(hero.c.mana == 5 and main.hud.message.text == "Meditace: mana +4  energie +3", "Enter u podložky: " + main.hud.message.text)
	main._on_player_interact(Vector2i(18, 9))
	check(main.hud.message.text == "Dnes už jsi meditoval.", "podruhé ne")
	quit(1 if failed else 0)
