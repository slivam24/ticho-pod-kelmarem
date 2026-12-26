extends SceneTree
## Štola při útěku z Dolního Brodu: prohra i útěk z boje stojí jednoho vesničana, výhra nikoho.
## Spuštění: godot --headless --path . -s res://tests/test_escape.gd

var failed := false


func check(ok: bool, what: String) -> void:
	print(("OK   " if ok else "FAIL ") + what)
	failed = failed or not ok


func frames(n := 5) -> void:
	for i in n:
		await process_frame


func _initialize() -> void:
	await process_frame
	var q = root.get_node("Quests")
	root.get_node("Village").start_chapter2()
	var main = load("res://scenes/main.tscn").instantiate()
	main.autosave = false
	main.field_events = false
	root.add_child(main)
	await frames()
	main.load_map("res://scenes/maps/dul.tscn", Vector2i(5, 10), false)
	q.state["q_k2_evacuate"] = {"status": "active", "progress": 0, "since": 0, "flags": {"NPC_SMITH": true, "NPC_ELISKA": true, "NPC_FARMER": false}}
	var left := 2
	for outcome in ["won", "fled", "lost", "lost"]:
		main.Fight.start_battle(main, "mor_gazh", null, ["goblin", "goblin"])
		await frames()
		main.battle_ui.hide()
		main.battle_ui.ended.emit(outcome)
		await frames()
		var said := ""
		while main.level_up.visible:
			main.level_up.hide()
			main.level_up.done.emit()
			await frames()
		for i in 40:
			if not main.dialog.visible:
				break
			said += main.dialog.text_label.text + " "
			main.dialog.advance()
			await frames(1)
		await frames()
		var somebody := left > 0
		if outcome != "won":
			left = maxi(0, left - 1)
		check(main.Escape.saved().size() == left, "%s: zbývá %d vesničanů" % [outcome, main.Escape.saved().size()])
		if outcome == "lost":
			check(said.contains("Ústup se nepodařilo udržet") == somebody, "po kolapsu hra řekne, kdo se vrátil, když někdo šel: " + said)
	check(q.wants("q_k2_evacuate"), "útěk jde zkusit znovu, i když nikdo nezbyl")
	quit(1 if failed else 0)
