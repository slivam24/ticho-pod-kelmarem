extends SceneTree
## Test úvodu prvního dne (bez okna): godot --headless --path . -s res://tests/test_intro.gd

var failed := false
var main


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


## Proklikává dialogy, u voleb bere první. Vrátí, kolik voleb se objevilo.
func settle() -> int:
	var picks := 0
	var guard := 0
	while main.dialog.visible and guard < 200:
		guard += 1
		if main.dialog.choice_box.get_child_count() > 0:
			picks += 1
			main.dialog.choose(0)
		else:
			main.dialog.advance()
		await process_frame
	await process_frame
	return picks


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	root.get_node("Quests").state = {}
	for a in ["Hero", "Inventory", "Reputation", "Day"]:
		root.get_node(a).reset()
	var day = root.get_node("Day")
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	check(day.intro == 0, "nová hra: úvod nezačal (testy ho přeskočí)")
	main.intro.start()
	await process_frame
	check(main.intro.card.visible and main.player.busy, "černá obrazovka, hráč stojí")
	check(main.intro.card_label.text.begins_with("Tma.") and main.intro.card.get_child_count() == 3, "úvodní scéna: světla a první věta")
	for i in main.intro.LIGHT.size():
		main.intro.card_next.emit()
		await process_frame
	check(main.intro.card_label.text.begins_with("Pamatuješ") and main.intro.card_label.offset_top == 0, "po světlech probuzení, text zase uprostřed")
	main.intro.card_next.emit()
	await process_frame
	check(main.intro.card_label.text.begins_with("Něco ti hučí"), "druhá věta")
	main.intro.card_next.emit()
	await process_frame
	await process_frame
	check(main.map.name == "Kancelar" and main.player.cell == main.map.get_node("Valek").cell() + Vector2i.DOWN and main.player.facing == Vector2i.UP, "probuzení v kanceláři, hrdina stojí naproti Valkovi")
	check(main.dialog.visible and main.dialog.name_label.text == "Valek Horn" and main.dialog.choice_box.get_child_count() == 0, "Valek mluví")
	var picks := await settle()
	check(picks == 3, "hráč musí položit všechny tři otázky (%d)" % picks)
	check(day.intro == 1 and not main.player.busy, "po otázkách začíná cesta s Jirkou")
	check(main.hud.label.text.contains("Cíl: jdi za Jirkou"), "cíl v HUD")

	# Průvodce: Jirka se objeví u hráče a jde napřed k Dorganovi, na hráče počká
	main.load_map("res://scenes/maps/prison.tscn", Vector2i(6, 6))
	var g: Guide = main.intro.guide
	check(g != null and g.is_inside_tree() and not main.map.get_node("Jirka").visible, "na nádvoří čeká průvodce Jirka (místo stálého Jirky)")
	var goal: Vector2i = main.intro.guide_goal()[0]
	var before: int = g._dist(g.cell(), goal)
	await create_timer(1.5).timeout
	check(g._dist(g.cell(), goal) < before and g._dist(g.cell(), main.player.cell) <= Guide.LEAD + 1, "Jirka jde k Dorganovi a nevzdálí se (%d → %d)" % [before, g._dist(g.cell(), goal)])

	# Zastavení: nádvoří, ubikace, jídelna, Grim, vchod
	main.load_map("res://scenes/maps/prison.tscn", Vector2i(6, 6))
	main.player.place(main.map.get_node("Dorgan").cell() + Vector2i(-2, 0))
	main._on_player_moved(main.player.cell)
	await process_frame
	check(main.dialog.visible and main.player.busy, "u Dorgana Jirka vysvětluje nádvoří")
	await settle()
	check(day.intro == 2 and not main.player.busy, "další zastávka: ubikace")
	main.load_map("res://scenes/maps/ubikace.tscn", Vector2i(10, 1))
	main.player.place(main.map.get_node("Bed").cell() + Vector2i(0, -1))
	main._on_player_moved(main.player.cell)
	await settle()
	check(day.intro == 3, "u postele: další zastávka jídelna")
	main.Inn.eat(main)
	await settle()
	check(day.intro == 4 and day.ate, "snídaně posune úvod ke Grimovi")
	main.load_map("res://scenes/maps/prison.tscn", Vector2i(31, 6))
	main.Talk.talk_to(main, main.map.get_node("Merchant"))
	await settle()
	check(day.intro == 5 and main.shop_ui.visible, "Grim promluví a pak otevře obchod")
	main.shop_ui.hide()
	main.shop_ui.closed.emit()
	await process_frame
	main.player.busy = false
	main.load_map("res://scenes/maps/mine.tscn", Vector2i(23, 26))
	await process_frame
	await settle()
	check(day.intro == 6 and not main.player.busy, "vstup do dolů: tutoriál a konec úvodu")
	check(main.map.get_children().filter(func(n): return n is Enemy).is_empty(), "první den v dolech nejsou krysy")
	check(not main.hud.label.text.contains("Cíl:"), "cíl z HUD zmizel")

	# Po těžbě první den žádná krysa, norma odevzdána = Grim zmíní Dorgana
	root.get_node("Inventory").add("ore", 2)
	main.shop_ui.open("NPC_MERCHANT_NAME", false)
	main.shop_ui.deliver()
	check(main.shop_ui.detail.text.contains("Dorgan prý někoho hledá"), "Grim zmíní Dorgana")
	main.shop_ui.hide()

	# Uložení: úvod se pamatuje, starší uložená hra ho přeskočí
	var path := "user://test_intro_save.json"
	day.intro = 3
	check(main.SaveGame.write(main, path), "uložení")
	day.intro = 0
	check(main.SaveGame.read(main, path) and day.intro == 3, "krok úvodu se uloží a načte")
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	data.day.erase("intro")
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()
	check(main.SaveGame.read(main, path) and day.intro == 6, "starší uložená hra úvod nehraje")
	DirAccess.remove_absolute(path)
	# Valek zopakuje odpovědi z úvodu
	main.load_map("res://scenes/maps/kancelar.tscn", Vector2i(5, 3))
	await process_frame
	main.Talk.talk_to(main, main.map.get_node("Valek"))
	await process_frame
	check(main.dialog.visible, "Valek mluví")
	main.dialog.chosen.emit(1)
	await process_frame
	check(main.dialog.visible and main.dialog.lines[0].contains("Grimu"), "Valek zopakuje, jak to tu funguje")
	quit(1 if failed else 0)
