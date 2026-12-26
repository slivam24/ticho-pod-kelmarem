extends SceneTree
## Test úvodního menu, pauzy a pozic: godot --headless --path . -s res://tests/test_menu.gd

const DIR := "user://test_menu_"

var failed := false


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


func clean(menu) -> void:
	for i in 4:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(menu.slot_path(i)))


## Proklikne dialogy, u voleb bere první.
func settle(main) -> void:
	for i in 200:
		if not main.dialog.visible:
			break
		if main.dialog.choice_box.get_child_count() > 0:
			main.dialog.choose(0)
		else:
			main.dialog.advance()
		await process_frame
	await process_frame


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var menu = main.game_menu
	menu.dir = DIR
	clean(menu)
	var day = root.get_node("Day")

	check(menu.latest_slot() == -1 and menu.slot_text(1) == "Pozice 1: prázdná", "bez uložených her")
	menu.run("title")
	var labels: Array = menu.list.get_children().map(func(b): return b.text)
	check(labels == ["Nová hra", "Načíst hru", "Nápověda", "Nastavení", "Konec"], "úvod bez uložené hry: " + str(labels))
	check(main.player.blocked(), "hrdina se za menu nehýbe")
	menu.list.get_child(0).pressed.emit()
	labels = menu.list.get_children().filter(func(n): return not n.is_queued_for_deletion()).map(func(n): return n.text)
	check(labels == ["Kapitola 1: Kamenná brána", "Kapitola 2: Dolní Brod", "Zpět"], "nová hra: volba kapitoly " + str(labels))

	# Ranní automatické uložení a pozice v seznamu
	main.autosave = true
	main.load_map(main.QUARTERS, main.QUARTERS_CELL)
	main.Rest.sleep_in_bed(main)
	await process_frame
	await process_frame
	var info: Dictionary = menu.slot_info(0)
	check(info.get("day") == day.day and info.get("place") == "ubikace", "ráno uloženo: " + str(info))
	check(menu.slot_text(0).begins_with("Ranní: den %d, úr. 1, ubikace" % day.day), menu.slot_text(0))
	check(menu.latest_slot() == 0, "Pokračovat = ranní pozice")
	check(main.SaveGame.write(main, menu.slot_path(2)) and menu.latest_slot() in [0, 2], "ruční pozice 2")

	# Pauza: uložit jen v ubikaci
	menu.run("pause", false)
	check(menu.list.get_child(1).disabled and menu.note.text.contains("ubikaci"), "mimo ubikaci uložit nejde")
	# Nápověda z pauzy: bez záložek, Esc vrátí do pauzy na položku Nápověda
	menu.list.get_child(3).pressed.emit()
	var book = main.help_book
	check(book.visible and not menu.visible and not book.bar.visible and book.body.text.contains("WASD"), "pauza otevře nápovědu (Ovládání)")
	var key := InputEventAction.new()
	key.action = "ui_down"
	key.pressed = true
	book._unhandled_input(key)
	check(book.head.text == "Energie" and book.body.text.contains("Maximum 10 + Odolnost"), "šipka dolů: další téma " + book.head.text)
	key.action = "ui_cancel"
	book._unhandled_input(key)
	await process_frame
	check(not book.visible and menu.visible and menu.get_viewport().gui_get_focus_owner().text == "Nápověda", "Esc zpět do pauzy")
	menu.picked.emit(["resume", -1])
	# Nápověda jako záložka menu hrdiny: Q z ní přepne na Deník
	book.open(true)
	key.action = "tab_prev"
	book._unhandled_input(key)
	check(not book.visible and book.switch == -1 and book.bar.visible, "záložka Nápověda: Q přepne zpět")
	await process_frame

	# Kapitola 2, pak nová hra od začátku a hned konec: Pokračovat načte novou hru, ne den 24 (uživatel 26. 12. 2026)
	main.new_chapter2()
	await process_frame
	check(menu.slot_info(0).get("day") == 24, "kapitola 2 se uloží při příchodu")
	await settle(main)
	main.new_game()
	for i in main.intro.LIGHT.size() + 2:
		main.intro.card_next.emit()
		await process_frame
	await process_frame
	await settle(main)
	menu.run("title")
	check(menu.list.get_children().any(func(b): return b.text == "Pokračovat (den 1, kancelář)"), "Pokračovat ukáže, co načte")
	check(main.SaveGame.read(main, menu.slot_path(menu.latest_slot())) and day.day == 1 and day.intro == 1 and main.map.name == "Kancelar", "Pokračovat po úvodu = nová hra, den 1")

	# Nová hra vše vynuluje
	root.get_node("Inventory").gold = 50
	root.get_node("Quests").state["q_pickaxe"] = {"status": "done", "progress": 1, "since": 1}
	main.new_game()
	await process_frame
	check(root.get_node("Inventory").gold == 0 and root.get_node("Quests").state.is_empty() and day.day == 1, "nová hra od začátku")

	# Načtení pozice 2 vrátí den
	check(main.SaveGame.read(main, menu.slot_path(2)) and main.map.name == "Ubikace", "načtení pozice 2")
	clean(menu)
	quit(1 if failed else 0)
