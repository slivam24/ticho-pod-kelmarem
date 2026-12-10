extends SceneTree
## Test konce kapitoly 1 (bez okna): godot --headless --path . -s res://tests/test_ending.gd

var failed := false
var main


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


## Odklikne dialog a vrátí jeho řádky.
func read_dialog() -> PackedStringArray:
	var out := PackedStringArray([main.dialog.text_label.text])
	while main.dialog.visible:
		if main.dialog.choice_box.get_child_count() > 0:  # volby (alternativy úkolu): první je vždy „Zatím nic“
			main.dialog.choose(0)
			break
		main.dialog.advance()
		if main.dialog.visible:
			out.append(main.dialog.text_label.text)
	return out


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	root.get_node("Quests").gates = false
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var q = root.get_node("Quests")
	var rep = root.get_node("Reputation")
	var valek := Vector2i(5, 1)
	main.load_map("res://scenes/maps/kancelar.tscn", Vector2i(5, 3))
	var done := {"status": "done", "progress": 1}

	# Bez úkolu s tunelem o propuštění nemluví
	rep.staff = 60
	q.state = {"q_dungeon": {"status": "active", "progress": 0}}
	main._on_player_interact(valek)
	check(read_dialog()[0].begins_with("Tunel je na východní zdi"), "s běžícím úkolem Valek připomíná tunel")
	await process_frame

	# Něco chybí
	rep.staff = 49
	q.state = {"q_pickaxe": done, "q_dispute": done, "q_package": done, "q_dungeon": done, "q_s1": done, "q_s2": done, "q_s3": done, "q_s4": done, "q_s5": done}
	main._on_player_interact(valek)
	var lines := read_dialog()
	check(lines.size() == 3 and lines[0].begins_with("Tunel je čistý, to ti nezapomenu"), "propuštění zatím ne: " + str(lines))
	check(lines[1] == "Důvěra stráží: potřeba +50, máš +49." and lines[2] == "Nedokončené: Nemocný spoluvězeň", "vypíše, co chybí")
	await process_frame
	await process_frame
	check(main.dialog.visible and main.dialog.text_label.text.begins_with("V první štole"), "pak nabídne nový vedlejší úkol (Podpěry)")
	for i in 5:  # úkol přijme, oznámení nového úkolu
		if main.dialog.visible:
			read_dialog()
		await process_frame
	await process_frame
	await process_frame
	check(not main.ending.visible and not main.player.busy, "hra běží dál")

	# Propuštění
	rep.staff = 50
	q.state.q_sick = done
	check(q.release_missing().is_empty(), "podmínky splněné")
	main._on_player_interact(valek)
	lines = read_dialog()
	check(lines.size() == 4 and lines[1].contains("zkušební dobu") and lines[2].contains("hlavní bránu"), "Valek propouští na zkušební dobu: " + str(lines))
	await process_frame
	await process_frame
	check(main.map.name == "Prison" and main.player.cell == main.GATE_INSIDE and main.dialog.visible and main.dialog.name_label.text == tr("NPC_DORGAN"), "u hlavní brány se loučí Dorgan")
	check(read_dialog()[0].contains("přejímku"), "Dorgan zmíní přejímku v Brodě")
	await process_frame
	await process_frame
	check(main.ending.visible and main.player.busy, "závěrečná obrazovka")
	check(main.ending.text.text.begins_with("Brána Kamenné brány") and main.ending.text.text.contains("\n\n"), "text na více řádků z CSV")
	for i in 3:
		main.ending.next()
	check(main.ending.text.text.ends_with("KONEC KAPITOLY 1"), "konec kapitoly")
	main.ending.next()
	check(main.ending.text.text.contains("SRD 5.2.1") and main.ending.text.text.contains("creativecommons.org"), "titulky s uvedením SRD")
	check(main.ending.menu.get_child_count() == 3, "volba do kapitoly 2 / hrát dál / ukončit")
	main.ending.keep_playing()
	await process_frame

	# Po „Hrát dál“ Valek znovu nepropouští, mluví normálně
	main.load_map("res://scenes/maps/kancelar.tscn", Vector2i(5, 3))
	main._on_player_interact(valek)
	lines = read_dialog()
	await process_frame
	await process_frame
	check(not lines[0].begins_with("Varn. Tunel je čistý") and not main.ending.visible and main.map.name == "Kancelar", "propuštění jen jednou: " + str(lines))

	# Chybí důvěra stráží, ale Valek má úkol: přednost má úkol
	rep.staff = 20
	q.state = {"q_pickaxe": done, "q_dispute": done, "q_package": done, "q_sick": done, "q_dungeon": {"status": "done", "progress": 1}, "q_s1": done, "q_s2": done, "q_s3": done, "q_s4": done, "q_s5": done,
		"q_supports": {"status": "active", "progress": 0}}
	main._on_player_interact(valek)
	lines = read_dialog()
	await process_frame
	check(not lines[0].begins_with("Tunel je čistý, to ti nezapomenu"), "rozpracovaný úkol má přednost před „ještě něco chybí“: " + str(lines))
	q.state.q_supports = done
	main._on_player_interact(valek)
	lines = read_dialog()
	await process_frame
	check(lines[0].begins_with("Tunel je čistý, to ti nezapomenu"), "bez úkolu Valek vyjmenuje, co chybí")

	# Inteligence a Moudrost přidají Valkovi věty navíc
	rep.staff = 50
	q.state.q_supports = {"status": "done", "progress": 1}
	var hero = root.get_node("Hero")
	hero.points = {"int": main.RELEASE_INT, "mdr": main.RELEASE_MDR - hero.BASE_MODS.mdr}
	main._on_player_interact(valek)
	lines = read_dialog()
	check(" ".join(lines).contains("obkresloval") and " ".join(lines).contains("Duchové"), "Inteligence: podpis, Moudrost: duch " + str(lines))
	await process_frame
	await process_frame
	read_dialog()
	await process_frame
	await process_frame
	check(main.ending.visible, "konec i s větami navíc")
	main.ending.keep_playing()
	await process_frame
	check(not main.ending.visible and not main.player.busy, "hrát dál: zpět do hry")
	quit(1 if failed else 0)
