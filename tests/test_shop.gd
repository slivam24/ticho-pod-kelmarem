extends SceneTree
## Test obchodu a zlaťáků (bez okna): godot --headless --path . -s res://tests/test_shop.gd

var failed := false


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	root.get_node("Quests").gates = false
	var inv = root.get_node("Inventory")

	# Ceny a reputace
	check(Shop.buy_price("potion_healing") == 32 and Shop.sell_price("potion_healing") == 10 and Shop.sell_price("ore") == 1, "ceny: lektvar 32/10, ruda 1")
	check(Shop.buy_price("potion_healing", 20) == 29 and Shop.sell_price("ore", 20) == 1, "reputace +20: lektvar o 10 % levnější, ruda zaokrouhlená dolů")
	check(Shop.buy_price("potion_healing", 100) == 24 and Shop.buy_price("potion_healing", -100) == 40, "strop ±25 %")
	check(Shop.buy_price("potion_healing", 9) == 32 and Shop.buy_price("potion_healing", -15) == 34, "počítá se po celých 10 bodech, nahoru zaokrouhlená přirážka")
	check(Shop.sell_price("ore", -100) == 1, "výkup aspoň 1 zlaťák")
	check(not Shop.can_sell("neexistuje") and Shop.can_sell("ore"), "neznámý předmět nejde prodat")

	# Nákup a prodej
	inv.reset()
	check(inv.gold == 0, "začátek s 0 zlaťáky")
	check(not Shop.buy(inv, "potion_healing") and inv.count("potion_healing") == 0, "bez peněz nic nekoupí")
	inv.add("ore", 34)
	check(Shop.sell(inv, "ore", 32) and inv.gold == 32 and inv.count("ore") == 2, "prodej 32 rudy = 32 zlaťáků")
	check(not Shop.sell(inv, "ore", 3) and inv.gold == 32, "nejde prodat víc, než má")
	check(Shop.buy(inv, "potion_healing") and inv.gold == 0 and inv.count("potion_healing") == 1, "koupě lektvaru za 32")
	check(not Shop.buy(inv, "ore"), "rudu obchodník neprodává")
	check(Shop.sell(inv, "potion_healing") and inv.gold == 10, "lektvar vykoupí za 10")

	# Uložení zlaťáků
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var path := "user://test_shop_save.json"
	inv.gold = 37
	check(main.SaveGame.write(main, path), "uložení")
	inv.gold = 0
	check(main.SaveGame.read(main, path) and inv.gold == 37, "zlaťáky obnoveny po načtení")
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	data.erase("gold")
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()
	check(main.SaveGame.read(main, path) and inv.gold == 0, "starší uložená hra bez zlaťáků = 0")
	data.gold = "hodně"
	f = FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()
	inv.gold = 5
	check(not main.SaveGame.read(main, path) and inv.gold == 5, "vadné zlaťáky odmítnuty, nic se nezmění")
	DirAccess.remove_absolute(path)

	# Obchodník ve věznici
	main.load_map("res://scenes/maps/prison.tscn", Vector2i(31, 6))
	await process_frame
	var merchant = main.map.get_node("Merchant")
	check(merchant.shop and merchant.cell() == Vector2i(32, 6) and main.player.can_walk(Vector2i(31, 6)), "obchodník stojí ve věznici a jde k němu dojít")
	inv.reset()
	inv.add("ore", 5)
	root.get_node("Day").norm_done = true  # norma má vlastní test (test_norm.gd)
	main._on_player_interact(Vector2i(32, 6))
	var ui = main.shop_ui
	check(ui.visible and main.player.busy, "Enter u obchodníka otevře obchod")
	check(ui.title.text == "Grim Taler · 0 zl", "nadpis: " + ui.title.text)
	var texts: Array = ui.list.get_children().map(func(b): return b.text)
	check(texts == ["Lektvary:", "Léčivý lektvar  (32 zl)", "Lektvar energie  (21 zl)", "Lektvar many  (21 zl)", "Jídlo:", "Chléb se sýrem  (3 zl)", "Dušené maso  (8 zl)", "Kovové vybavení a nástroje:", "Důlní přilba  (60 zl)", "Pevný krumpáč  (100 zl)", "Mistrovský krumpáč  (300 zl)", "Suroviny:", "Hadry  (2 zl)"], "záložka Nákup seskupená podle druhu: %s" % [texts])
	var e_key := InputEventKey.new()
	e_key.physical_keycode = KEY_E
	e_key.pressed = true
	ui._unhandled_input(e_key)
	texts = ui.list.get_children().map(func(b): return b.text)
	check(ui.tab == 1 and texts == ["Suroviny:", "Ruda ×5  (1 zl/ks)", "Ruda: vše (5 zl)"], "E: záložka Prodej: %s" % [texts])
	ui.sell("ore", 5)
	check(inv.gold == 5 and ui.detail.text == "Prodáno: Ruda ×5 za 5 zl." and UiList.buttons(ui.list).is_empty(), "prodej všeho z obrazovky")
	ui.tab = 0
	ui._refresh()
	ui.buy("potion_healing")
	check(inv.count("potion_healing") == 0 and ui.detail.text == "Na Léčivý lektvar nemáš dost zlaťáků: stojí 32 zl, máš 5 zl." and ui.detail.get_theme_color("font_color") == ui.BAD, "hláška při nedostatku peněz (červeně, s důvodem)")
	var bread: Button = UiList.buttons(ui.list)[3]
	bread.grab_focus()
	ui.buy("bread_cheese")
	check(inv.count("bread_cheese") == 1 and ui.detail.text == "Koupeno: Chléb se sýrem. Máš 1 ks, zbývá 2 zl." and UiList.buttons(ui.list).find(ui.get_viewport().gui_get_focus_owner()) == 3, "koupě: hláška a fokus zůstane na zboží")
	var gold: int = inv.gold
	for i in inv.slots():
		inv.items["fake_%d" % i] = 1
	check(not Shop.buy(inv, "rag") and inv.gold == gold, "plný batoh: nic nekoupí a peníze zůstanou")
	ui.buy("rag")
	check(ui.detail.text.contains("batoh je plný"), "hláška o plném batohu")
	for i in inv.slots():
		inv.items.erase("fake_%d" % i)
	var ev := InputEventAction.new()
	ev.action = "ui_cancel"
	ev.pressed = true
	Input.parse_input_event(ev)
	await process_frame
	await process_frame
	check(not ui.visible and not main.player.busy, "Esc obchod zavře")
	quit(1 if failed else 0)
