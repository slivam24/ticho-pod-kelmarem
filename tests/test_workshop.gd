extends SceneTree
## Test dílny: Lubor, opravy, lekce a stopa V (bez okna): godot --headless --path . -s res://tests/test_workshop.gd

var failed := false


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	var q = root.get_node("Quests")
	var day = root.get_node("Day")
	var hero = root.get_node("Hero")
	var inv = root.get_node("Inventory")
	var rep = root.get_node("Reputation")
	var gear = root.get_node("Gear")
	for n in ["Hero", "Reputation", "Inventory", "Day"]:
		root.get_node(n).reset()
	q.state = {}
	q.gates = true
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var ui = main.workshop_ui

	# Výroba: úrovně
	check(hero.craft_level() == 1 and hero.add_craft_xp(15) == 1 and hero.craft_level() == 2, "Výroba 2 od 15 bodů")
	hero.craft_xp = 0

	# Stopa V1: večer po normě, 4 hadry
	day.day = 2
	check(not q.available("q_v1", "NPC_LUBOR"), "V1 jen večer po normě")
	day.norm_done = true
	check(q.available("q_v1", "NPC_LUBOR"), "V1 večer dne 2")
	q.talk("q_v1", "NPC_LUBOR")
	check(inv.count("rag") == 4 and q.status("q_v1") == "active", "Lubor dá 4 hadry")
	var xp: int = hero.craft_xp
	q.report("craft_cap")
	q.talk("q_v1", "NPC_LUBOR")
	check(q.status("q_v1") == "done" and hero.craft_xp == xp + 5, "V1: +5 zkušeností Výroby")

	# Lekce: strop 3 po V1, jednou za den, 10 zlaťáků
	inv.gold = 100
	check(ui.lesson_cap() == 3 and ui.lesson_missing() == "", "po V1 strop lekcí 3")
	check(ui.lesson() and hero.craft_xp == xp + 10 and inv.gold == 90, "lekce: +5 zk. za 10 zl")
	check(not ui.lesson() and ui.lesson_missing() == "WORKSHOP_LESSON_TODAY", "druhá lekce týž den ne")
	day.lesson_done = false
	hero.craft_xp = 40
	ui.lesson()
	check(hero.craft_level() == 3, "Výroba 3 z lekce")
	day.lesson_done = false
	check(ui.lesson_missing() == "WORKSHOP_LESSON_CAP", "strop 3 drží")

	# Strop dál po V2 a V4
	q.state.q_v2 = {"status": "done", "progress": 1}
	check(ui.lesson_cap() == 5, "po V2 strop 5")
	q.state.q_v4 = {"status": "done", "progress": 1}
	check(ui.lesson_cap() == 7, "po V4 strop 7")

	# V3: rozbitá čapka a pečlivá oprava jako odměna
	day.day = 7
	hero.craft_xp = 45
	q.state.q_v2 = {"status": "done", "progress": 1}
	q.state.erase("q_v4")
	check(q.available("q_v3", "NPC_LUBOR"), "V3 po V2, Výroba 3, den 7")
	q.talk("q_v3", "NPC_LUBOR")
	check(gear.bag_count("cloth_cap") == 1 and gear.bag()[0].dur == 0 and inv.count("rag") == 5, "V3: rozbitá čapka a hadr")

	# Opravy: cena 1 zl za bod, sleva po V5, reputace
	var cap: Dictionary = gear.bag()[0]
	cap.max = 20
	cap.dur = 0
	check(ui.repair_cost(cap) == 20, "oprava 20 bodů = 20 zl")
	rep.staff = 20
	check(ui.repair_cost(cap) == 18, "stráže +20: sleva 10 %")
	rep.staff = 0
	q.state.q_v5 = {"status": "done", "progress": 1}
	check(ui.repair_cost(cap) == 10, "po V5 za 2 body 1 zl")
	q.state.erase("q_v5")
	inv.gold = 5
	check(not ui.repair(cap.uid) and cap.dur == 0, "bez zlaťáků se neopraví")
	inv.gold = 50
	check(ui.repair(cap.uid) and cap.dur == 18 and cap.max == 18 and inv.gold == 30, "oprava: odolnost 18/18, maximum −10 %, 20 zl")
	check(ui.repair_cost(cap) == 0 and not ui.repair(cap.uid), "plná odolnost se neopravuje")
	check(gear.piece(gear.equipped.tool).dur == -1 and ui.repair_cost(gear.piece(gear.equipped.tool)) == 0, "Věznický krumpáč se neopravuje")
	cap.dur = 5
	gear.repair(cap.uid, true)
	check(cap.max == 17, "pečlivá oprava −5 %")

	# Lubor ve hře
	main.load_map("res://scenes/maps/dilna.tscn", Vector2i(7, 2))
	await process_frame
	day.norm_done = false
	main._on_player_interact(Vector2i(7, 3))
	await process_frame
	check(main.dialog.visible and main.dialog.text_label.text.begins_with("Dílna je otevřená až po"), "před normou Lubor posílá na večer")
	while main.dialog.visible:
		main.dialog.advance()
		await process_frame
	day.norm_done = true
	q.state.q_v1 = {"status": "done", "progress": 1}
	for id in ["q_v2", "q_v3", "q_v4", "q_v5"]:
		q.state[id] = {"status": "done", "progress": 1}
	main._on_player_interact(Vector2i(7, 3))
	await process_frame
	await process_frame
	check(ui.visible and main.player.busy, "po normě se otevře dílna")
	ui.hide()
	ui.closed.emit()
	await process_frame
	check(not main.player.busy, "po zavření hra běží dál")
	# Minihra: Enter během minihry nesmí znovu stisknout tlačítko receptu (restartovalo by tavení donekonečna)
	hero.add_craft_xp(30)
	inv.add("ore", 3)
	ui.open()
	var smelt: Button = null
	for b in ui.list.get_children():
		if smelt == null and b.text.contains(tr("SMELT_NAME")):
			smelt = b
	check(smelt != null, "dílna nabízí tavení cihly")
	smelt.grab_focus()
	smelt.pressed.emit()
	await process_frame
	var cg = main.get_node("CraftGame")
	var first = cg.game
	var enter := InputEventAction.new()
	enter.action = "ui_accept"
	enter.pressed = true
	Input.parse_input_event(enter)
	await process_frame
	var up := InputEventAction.new()
	up.action = "ui_accept"
	up.pressed = false
	Input.parse_input_event(up)  # tlačítko se spouští až puštěním klávesy
	await process_frame
	await process_frame
	check(cg.visible and cg.game == first, "Enter v minihře ji nespustí znovu")
	cg._end(-1.0)
	check(root.get_viewport().gui_get_focus_owner() == smelt, "po minihře se fokus vrátí na recept")
	ui.hide()
	ui.closed.emit()
	quit(1 if failed else 0)
