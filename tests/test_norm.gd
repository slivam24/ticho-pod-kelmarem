extends SceneTree
## Test dne, denní normy a reputace (bez okna): godot --headless --path . -s res://tests/test_norm.gd

var failed := false


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	var hero = root.get_node("Hero")
	var inv = root.get_node("Inventory")
	var day = root.get_node("Day")
	var rep = root.get_node("Reputation")
	hero.reset()
	inv.reset()
	rep.reset()
	day.reset()

	# Reputace
	rep.add("staff", 150)
	rep.add("inmates", -3)
	check(rep.staff == 100 and rep.inmates == -3, "reputace se sčítá a má strop 100")
	rep.reset()

	# Norma
	check(day.day == 1 and day.norm == 2 and not day.norm_done, "den 1, norma 2 kusy (úroveň těžby 1)")
	check(not day.can_deliver() and not day.deliver(), "bez rudy nejde odevzdat")
	inv.add("ore", 5)
	check(Shop.sellable(inv, "ore", day.reserved()) == 3, "ruda na normu se nedá prodat")
	check(not Shop.sell(inv, "ore", 5, 0, day.reserved()) and Shop.sell(inv, "ore", 3, 0, day.reserved()) and inv.count("ore") == 2, "prodat jde jen přebytek")
	check(day.deliver() and day.norm_done and inv.count("ore") == 0 and rep.staff == 1, "odevzdání: ruda pryč, reputace u zaměstnanců +1")
	check(not day.deliver() and rep.staff == 1, "podruhé za den nejde")
	inv.add("ore", 3)
	check(Shop.sellable(inv, "ore", day.reserved()) == 3, "po odevzdání jde prodat všechno")

	hero.add_mining_xp(30)
	check(day.norm == 2, "postup v těžbě během dne normu nezmění")
	day.sleep(true)
	check(day.day == 2 and day.norm == 6 and not day.norm_done and rep.staff == 1, "nový den: norma 2 × úroveň těžby 3")
	day.sleep(true)
	check(day.day == 3 and rep.staff == 0, "nesplněná norma: reputace −1")

	# Ceny podle reputace v obchodě
	rep.staff = 20
	check(Shop.buy_price("potion_healing", rep.staff) == 29, "reputace +20 zlevní lektvar na 29")
	rep.reset()

	# Uložení
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var path := "user://test_norm_save.json"
	day.norm_done = true
	rep.add("staff", 7)
	rep.add("inmates", -2)
	check(main.SaveGame.write(main, path), "uložení")
	day.reset()
	rep.reset()
	check(main.SaveGame.read(main, path) and day.day == 3 and day.norm == 6 and day.norm_done and rep.staff == 7 and rep.inmates == -2, "den, norma a reputace obnoveny")
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	data.erase("day")
	data.erase("reputation")
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()
	check(main.SaveGame.read(main, path) and day.day == 1 and day.norm == 2 * hero.mining_level() and rep.staff == 0, "starší uložená hra: den 1, norma z úrovně těžby")
	data.day = {"day": 2, "norm": 1, "norm_done": "ano"}
	f = FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()
	check(not main.SaveGame.read(main, path), "vadný den odmítnut")
	DirAccess.remove_absolute(path)

	# HUD a obchodník
	hero.reset()
	inv.reset()
	day.reset()
	await process_frame
	check(main.hud.day_label.text.begins_with("Den 1, ráno   Norma: 0/2 rudy"), "HUD: " + main.hud.day_label.text)
	inv.add("ore", 3)
	main.load_map("res://scenes/maps/prison.tscn", Vector2i(31, 6))
	await process_frame
	main._on_player_interact(Vector2i(32, 6))
	var ui = main.shop_ui
	var texts: Array = ui.list.get_children().map(func(b): return b.text)
	check(texts[1] == "Odevzdat normu: 2 rudy (máš 3)" and texts[2] == "Lektvary:", "nabídka s normou: %s" % [texts])
	ui.tab = 1
	ui._refresh()
	texts = ui.list.get_children().map(func(b): return b.text)
	check(texts[1] == "Odevzdat normu: 2 rudy (máš 3)" and texts[-1] == "Ruda ×1  (1 zl/ks)" and texts[-2] == "Suroviny:", "záložka Prodej s normou: %s" % [texts])
	ui.tab = 0
	ui.deliver()
	check(day.norm_done and ui.detail.text == "Norma převzata. Dobrá práce, vězni." and ui.list.get_child(0).text == "Lektvary:", "odevzdání z obrazovky obchodu")
	check(main.hud.day_label.text.begins_with("Den 1, večer   Norma odevzdána"), "HUD po odevzdání: " + main.hud.day_label.text)
	quit(1 if failed else 0)
