extends SceneTree
## Rady postav (tips.gd): každá zazní jednou, jen kde mluvčí je, a přežije uložení. Nová schopnost se nabídne k výměně.
## Spuštění: godot --headless --path . -s res://tests/test_tips.gd

var failed := false
var main


func check(ok: bool, what: String) -> void:
	print(("OK   " if ok else "FAIL ") + what)
	failed = failed or not ok


func frames(n := 3) -> void:
	for i in n:
		await process_frame


## Krok hrdiny a přečtení okna, které případně vyskočí. Vrátí mluvčího a první větu.
func step() -> Array:
	main._on_player_moved(main.player.cell)
	await frames()
	if not main.dialog.visible:
		return []
	var out := [main.dialog.name_label.text, main.dialog.lines[0]]
	for i in main.dialog.lines.size():
		main.dialog.advance()
	await frames()
	return out


func _initialize() -> void:
	await process_frame
	var hero = root.get_node("Hero")
	var day = root.get_node("Day")
	var village = root.get_node("Village")
	hero.reset()
	day.reset()
	village.reset()
	main = load("res://scenes/main.tscn").instantiate()
	main.autosave = false
	main.field_events = false
	root.add_child(main)
	await frames()
	main.load_map("res://scenes/maps/jidelna.tscn", Vector2i(5, 5), false)  # Jirka je ráno v jídelně, večer na nádvoří
	day.day = 3
	check(await step() == [], "bez dohraného úvodu žádné rady")
	day.intro = day.INTRO_DONE
	var first: Array = await step()
	check(first.size() == 2 and first[0] == "Jirka Smola" and "Batoh" in first[1], "Jirka řekne klávesy: " + str(first))
	check(not main.player.busy, "po radě se dá chodit")
	var second: Array = await step()
	check(second.size() == 2 and "dvakrát za den" in second[1], "potom rada o jídle: " + str(second))
	check(await step() == [], "každá rada zazní jednou")
	var saved = JSON.parse_string(JSON.stringify(day.to_save()))
	day.load_state(saved)
	check(await step() == [], "řečené rady přežijí uložení")
	var told := false
	for h in main.dialog.history:
		told = told or "dvakrát za den" in h[1]
	check(told, "rada zůstane v Deníku")

	# Bouře se do čtyř míst nevejde: hra se zeptá, první volba nic nemění
	for id in ["cure", "meditate", "lightning_bolt", "thunderstorm"]:
		hero.unlock(id)
	check(hero.unplaced() == "thunderstorm", "Bouře čeká na rozhodnutí")
	var ask: Array = await step()
	check(ask.size() == 2 and "Bouře" in ask[1] and main.dialog.choice_box.get_child_count() == 5, "nabídka výměny: " + str(ask))
	main.dialog.choose(3)  # místo Meditace
	await frames()
	check(hero.c.abilities == ["strike", "cure", "thunderstorm", "lightning_bolt"], "Bouře místo Meditace: " + str(hero.c.abilities))
	check(await step() == [] and not main.player.busy, "vyměněná schopnost se znovu nenabízí")
	hero.toggle_loadout("thunderstorm")
	hero.toggle_loadout("meditate")
	check(hero.unplaced() == "", "schopnost, kterou odebral sám hráč, se nenabízí")
	saved = JSON.parse_string(JSON.stringify(hero.to_save()))
	hero.load_state(saved)
	check(hero.unplaced() == "", "rozhodnutí přežije uložení")
	saved.erase("offered")
	hero.load_state(saved)
	check(hero.unplaced() == "thunderstorm", "starší uložená hra se na přehlédnutou Bouři zeptá")
	await step()
	main.dialog.choose(0)
	await frames()
	check(not "thunderstorm" in hero.c.abilities and hero.unplaced() == "", "první volba nechá výběr být")

	# Posílený živel: nový stupeň odložené schopnosti se znovu nenabízí
	hero.xp = hero.XP_TABLE[9]
	hero.points = {"mdr": 9}  # ať nevyskočí rozdělení bodů
	hero.branches = {"water": 0}
	hero.raise("water")
	check(hero.unplaced() == "water_jet_1", "nový elementál čeká na rozhodnutí")
	hero.offered.append("water_jet_1")
	hero.raise("water")
	check(hero.unplaced() == "water_ward", "Vodní proud 2 se neptá znovu, Vodní štít ano: " + hero.unplaced())
	hero.offered.append("water_ward")

	# Kapitola 2: rady podle místa
	village.start_chapter2()
	for m in [["hajovna", "Šaman"], ["obchod", ""], ["kovarna", ""], ["les", ""]]:
		main.load_map("res://scenes/maps/%s.tscn" % m[0], Vector2i(3, 3), false)
		await frames()
		var got: Array = await step()
		check(got.size() == 2 and (m[1] == "" or got[0] == m[1]), "%s: %s" % [m[0], str(got)])
	check(day.tips.size() == main.Tips.TIPS.size(), "zazněly všechny rady: " + str(day.tips))
	quit(1 if failed else 0)
