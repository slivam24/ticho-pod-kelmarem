extends SceneTree
## Test příběhových úkolů vesničanů (stories.gd): godot --headless --path . -s res://tests/test_stories.gd

const MAPS := "res://scenes/maps/"
var failed := false
var main
var q
var day
var hero
var inv
var rep


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


func frames(n := 3) -> void:
	for i in n:
		await process_frame


## Odklikne řádky, vrátí je (volby nechá otevřené).
func read() -> PackedStringArray:
	var out := PackedStringArray([main.dialog.text_label.text])
	while main.dialog.visible and main.dialog.choice_box.get_child_count() == 0:
		main.dialog.advance()
		if main.dialog.visible:
			out.append(main.dialog.text_label.text)
	return out


func choices() -> Array:
	return main.dialog.choice_box.get_children().map(func(b): return b.text)


## Vybere volbu, která začíná textem klíče, a vrátí následující řádky.
func pick(key: String) -> PackedStringArray:
	var i := -1
	var all := choices()
	for j in all.size():
		if all[j].begins_with(tr(key)):
			i = j
	check(i >= 0, "volba %s je v nabídce %s" % [key, all])
	main.dialog.choose(maxi(0, i))
	await frames()
	return read()


## Osloví postavu na mapě a dočte k volbám.
func say(map_file: String, who: String) -> PackedStringArray:
	if main.map.scene_file_path != MAPS + map_file:
		main.load_map(MAPS + map_file, Vector2i(5, 5), false)
		await frames()
	main.Talk.talk_to(main, main.map.get_node(who))
	await frames()
	return read()


func give(id: String) -> void:
	q.state[id] = {"status": "active", "progress": 0, "since": 0, "flags": {}}


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	q = root.get_node("Quests")
	day = root.get_node("Day")
	hero = root.get_node("Hero")
	inv = root.get_node("Inventory")
	rep = root.get_node("Reputation")
	main.new_chapter2()
	await frames()
	read()
	await frames()

	# Nabídka podle dne a jen před Odhalením; obchodnice nejdřív ukáže rozcestník, ne obchod
	var v0: int = root.get_node("Village").start_day
	check(not q.available("q_k2_ledger", "NPC_ELISKA"), "Eliška první den úkol nemá")
	root.get_node("Village").start_day -= 20
	check("q_k2_lamps" in q.waiting() and "q_k2_ledger" in q.waiting() and "q_k2_candle" in q.waiting() and "q_k2_knock" in q.waiting(), "všichni čtyři hrdinu shánějí: " + str(q.waiting()))
	q.state["q_k2_expose"] = {"status": "active", "progress": 0, "since": 0, "flags": {}}
	check(not "q_k2_lamps" in q.waiting(), "po Odhalení už se nenabízí")
	q.state.erase("q_k2_expose")

	# Kdo bere lampy
	give("q_k2_lamps")
	day.clock = 600
	await say("les.tscn", "Kamenik")
	check(choices().has(tr("K2L_TOPIC")) and choices().has(tr("ASK_QUEST")), "Hynek: otázka na lampy i vlastní úkol")
	var got := await pick("K2L_TOPIC")
	check(got[0] == tr("K2L_STONEMASON") and day.clock == 610, "první odpověď zadarmo a za 10 minut")
	check(q.state.q_k2_lamps.progress == 1 and not q.is_complete("q_k2_lamps"), "jedna stopa ještě nestačí")
	hero.points = {"mdr": -20, "int": -20, "cha": -20, "sil": 100}  # Síla vyrovná počet rozdělených bodů
	got = await pick("ASK_MDR")
	check(got[0] == tr("ASK_FAIL_MDR") and day.clock == 630 and not main.Stories.topics("NPC_STONEMASON").has("q_k2_lamps"), "neúspěch: 20 minut a dnes už ne")
	await frames()
	check(not main.player.busy and q.state.q_k2_lamps.progress == 1, "hrdina je volný, stopa nepřibyla")
	day.day += 1
	check(main.Stories.topics("NPC_STONEMASON").has("q_k2_lamps"), "druhý den jde zkusit znovu")
	hero.points = {"mdr": 40, "int": 40, "cha": 40}
	await say("les.tscn", "Kamenik")
	got = await pick("K2L_TOPIC")
	check(got[0] == tr("ASK_AGAIN"), "podruhé už první odpověď neopakuje")
	got = await pick("ASK_MDR")
	check(got[0] == tr("K2L_STONEMASON_MDR") and q.is_complete("q_k2_lamps"), "Moudrost: druhá stopa, závěr jde vyslovit")
	await frames()
	var log_text: String = main.quest_log.describe("q_k2_lamps")
	check(log_text.contains(tr("QL_CLUES")) and log_text.contains(tr("K2L_STONEMASON_MDR_C")) and not log_text.contains(tr("K2L_STONEMASON_C")), "záložka Úkoly ukáže podrobnější stopu")
	q.tracked = "q_k2_lamps"
	check(main.Stories.unasked("q_k2_lamps").size() == 3, "zbývají tři lidé")
	await say("kovarna.tscn", "Kovar")
	await pick("K2L_TOPIC")
	await pick("ASK_INT")
	await frames()
	check(q.state.q_k2_lamps.flags.xp_bonus == 2, "čtyři stopy: +2 zkušenosti")
	await say("dul.tscn", "Steward")
	got = await pick("K2L_WAIT")
	await frames()
	check(got[0] == tr("K2L_WAIT_LINE") and q.status("q_k2_lamps") == "active", "Ještě se poptám: úkol běží dál")
	q.load_state(JSON.parse_string(JSON.stringify(q.state)))
	check(q.state.q_k2_lamps.flags.xp_bonus == 2 and main.Stories.clues("q_k2_lamps").size() == 2, "stopy přežijí uložení")
	var xp0: int = hero.xp
	var c0: int = rep.crafters
	await say("dul.tscn", "Steward")
	got = await pick("K2L_TOWN")
	await frames()
	check(q.status("q_k2_lamps") == "done" and hero.xp == xp0 + 8 and rep.crafters > c0, "správný závěr: 6 + 2 zkušenosti a výrobci: %d" % (hero.xp - xp0))
	if main.level_up.visible:
		main.level_up.hide()
		main.level_up.done.emit()
		await frames()
	# Špatný závěr úkol taky ukončí, jen s menší odměnou
	give("q_k2_lamps")
	q.state.q_k2_lamps.progress = 2
	xp0 = hero.xp
	c0 = rep.crafters
	q.choose("q_k2_lamps", 1)
	check(q.status("q_k2_lamps") == "done" and hero.xp == xp0 + 3 and rep.crafters < c0, "obvinění Hynka: 3 zkušenosti a výrobci dolů")

	# Čísla, která nesedí: kniha na pultu jen během úkolu, volba pravda nebo mlčení
	main.load_map(MAPS + "obchod.tscn", Vector2i(4, 4), false)
	check(not main.map.get_node("Kniha").visible, "bez úkolu kniha na pultu není")
	give("q_k2_ledger")
	q.changed.emit()
	check(main.map.get_node("Kniha").visible, "s úkolem kniha leží na pultu")
	await say("obchod.tscn", "Kniha")
	await pick("K2N_TOPIC")
	got = await pick("ASK_INT")
	check(got[0] == tr("K2N_LEDGER_INT") and q.is_complete("q_k2_ledger"), "kniha: dluh je splacený")
	await frames()
	var m0: int = rep.merchants
	var g0: int = inv.gold
	await say("obchod.tscn", "Eliska")
	await pick("ASK_QUEST")
	check(choices().size() == 4, "Eliška: čtyři možnosti: " + str(choices()))
	await pick("K2N_SECRET")
	await frames()
	check(q.status("q_k2_ledger") == "done" and inv.gold == g0 + 8 and rep.merchants > m0, "mlčení: 8 zlatých a obchodníci")
	check(main.Stories.topics("NPC_PRIEST").is_empty() and not main.Stories.unasked_by("NPC_STRNAD"), "po úkolu se už nikdo neptá")
	main.Talk.talk_to(main, main.map.get_node("Eliska"))
	await frames()
	check(main.shop_ui.visible, "bez úkolu se rovnou otevře obchod")
	main.shop_ui.hide()
	main.shop_ui.closed.emit()
	await frames()

	# Kvete po setmění: před 18:00 zavřené, tři květy, poslední Moudrost nechá, týž den nedorostou
	give("q_k2_candle")
	day.clock = 900
	main.load_map(MAPS + "les.tscn", Vector2i(22, 10), false)
	var flowers: Array = main.map.get_children().filter(func(n): return n is Pickup and n.item == "night_candle" and not n.is_queued_for_deletion())
	check(flowers.size() == 4, "v lese jsou čtyři květy")
	var far: Node = main.map.get_node("SviceDaleko")
	main._interact_at(far.cell())
	check(inv.count("night_candle") == 0, "před šestou je květ zavřený")
	day.clock = main.Stories.CANDLE_OPEN
	main._interact_at(far.cell())
	await frames()
	check(inv.count("night_candle") == 1 and read()[0] == tr("CANDLE_DRY"), "vzdálený květ: usychající stromy")
	await frames()
	main.load_map(main.map.scene_file_path, Vector2i(22, 10), false)
	await frames()
	check(main.map.get_node_or_null("SviceDaleko") == null and main.map.get_node_or_null("Svice2") != null, "utržený květ týž den nedoroste")
	hero.points = {"mdr": 40}
	for n in ["Svice", "Svice2"]:
		main._interact_at(main.map.get_node(n).cell())
	await frames()
	check(read()[0] == tr("CANDLE_LEFT") and q.is_complete("q_k2_candle"), "Moudrost poradí poslední květ nechat")
	await frames()
	main._interact_at(main.map.get_node("Svice3").cell())
	check(inv.count("night_candle") == 3, "čtvrtý květ zůstane v lese")
	var p0: int = inv.count("potion_healing")
	xp0 = hero.xp
	await say("bylinkarka.tscn", "Liduse")
	got = await pick("ASK_QUEST")
	await frames()
	check(got.has(tr("K2C_TURN_IN_LEFT")) and q.status("q_k2_candle") == "done" and inv.count("night_candle") == 0, "Liduše poděkuje za poslední květ")
	check(hero.xp == xp0 + 7 and inv.count("potion_healing") == p0 + 2, "5 + 2 zkušenosti a dva lektvary")

	# Klepání ve skále: větev země ducha uvolní bez boje, bez ní a bez Moudrosti přijde boj
	main.load_map(MAPS + "les.tscn", Vector2i(35, 10), false)
	check(not main.map.get_node("Skala").visible, "bez úkolu skála neklepe")
	give("q_k2_knock")
	q.changed.emit()
	hero.branches = {"earth": 0}
	var s0: int = inv.count("cut_stone")
	await say("les.tscn", "Skala")
	await pick("KNOCK_EARTH")
	await frames()
	check(q.is_complete("q_k2_knock") and inv.count("cut_stone") == s0 + 2, "řeč země: bez boje a 2 opracované kameny")
	got = await say("les.tscn", "Skala")
	await frames()
	check(got[0] == tr("KNOCK_QUIET"), "pak skála mlčí")
	give("q_k2_knock")
	hero.branches = {}
	hero.points = {"mdr": -20, "sil": 100}
	await say("les.tscn", "Skala")
	got = await pick("KNOCK_CALM")
	check(got[0] == tr("KNOCK_ANGRY"), "nepovedené uklidnění ducha rozzuří")
	await frames(6)
	check(main.battle_ui.visible and main.battle_ui.battle.foes(hero.c)[0].name_key == "EN_BOUND_SPIRIT", "začne boj s duchem")
	main.battle_ui.hide()
	main.battle_ui.ended.emit("won")
	await frames(6)
	check(q.is_complete("q_k2_knock"), "vyhraný boj úkol splní")
	while main.dialog.visible:
		main.dialog.advance()
	await frames()

	# Vize před Odhalením: bez draka ho vede Valek
	q.state = {"q_k2_talismans": {"status": "done", "progress": 6, "since": 0, "flags": {}}}
	hero.dragon = false
	var plain: PackedStringArray = q.morning_starts()
	q.state.erase("q_k2_expose")
	hero.dragon = true
	check("K2X_PLAIN_1" in plain and not "K2X_VISION_1" in plain and "K2X_VISION_1" in q.morning_starts(), "vize s drakem a bez draka")
	root.get_node("Village").start_day = v0
	print("hotovo")
	quit(1 if failed else 0)
