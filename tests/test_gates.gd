extends SceneTree
## Test spouštěčů úkolů (bez okna): godot --headless --path . -s res://tests/test_gates.gd

var failed := false


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	var q = root.get_node("Quests")
	var day = root.get_node("Day")
	var hero = root.get_node("Hero")
	var rep = root.get_node("Reputation")
	var inv = root.get_node("Inventory")
	hero.reset()
	rep.reset()
	inv.reset()
	day.reset()
	q.state = {}
	q.gates = true

	# Den je nejdřívější termín
	check(not q.available("q_pickaxe") and q.status("q_pickaxe") == "new", "den 1: ztracený krumpáč se ještě nenabízí")
	check(q.hints_for_tomorrow() == PackedStringArray(["HINT_Q1", "HINT_V1"]), "den 1: nápověda na zítřejší úkol")
	day.day = 2
	check(q.available("q_pickaxe") and not q.talk("q_pickaxe").is_empty() and q.status("q_pickaxe") == "active", "den 2: nabídne se a přijme")
	check(q.state.q_pickaxe.since == 2, "den přijetí se pamatuje")

	# Podmínky: další úkol po předchozím, reputace
	day.day = 4
	check(not q.available("q_dispute"), "úkol 2: chybí hotový úkol 1 a reputace")
	q.state.q_pickaxe.status = "done"
	check(not q.available("q_dispute"), "úkol 2: chybí reputace vězňů +2")
	rep.inmates = 2
	check(q.available("q_dispute"), "úkol 2: všechno splněno")

	# Nejvýš jeden nový hlavní úkol za den a dva rozpracované
	day.day = 7
	rep.inmates = 10
	q.talk("q_dispute")
	check(q.status("q_dispute") == "active" and not q.available("q_package"), "týž den další hlavní úkol ne")
	day.day = 8
	check(q.available("q_package"), "další den ano (2. rozpracovaný)")
	q.talk("q_package")
	day.day = 9
	hero.add_xp(15)
	hero.add_mining_xp(60)
	check(not q.available("q_sick"), "třetí rozpracovaný hlavní úkol ne (limit 2)")
	q.state.q_dispute.status = "done"
	check(q.available("q_sick"), "po dokončení jednoho se uvolní místo")

	# Alternativa za zlaťáky
	q.state = {"q_pickaxe": {"status": "done", "progress": 1, "since": 2}, "q_s5": {"status": "done", "progress": 1, "since": 2}}
	day.day = 7
	rep.reset()
	inv.gold = 14
	check(not q.available("q_package"), "úkol 4: bez reputace a bez 15 zlaťáků ne")
	inv.gold = 20
	check(q.available("q_package"), "úkol 4: za 15 zlaťáků místo reputace ano")
	var lines: PackedStringArray = q.talk("q_package", "NPC_PISTIK")
	check(q.status("q_package") == "active" and inv.gold == 5 and lines[lines.size() - 1] == "Zaplaceno 15 zlaťáků.", "záruka odečte 15 zlaťáků")
	check(not q.gate_missing("q_package").is_empty(), "podmínka reputace pořád neplatí, jen se zaplatilo")

	# Alternativa v reputaci (úkol 5: stráže nebo vězni)
	q.state = {"q_pickaxe": {"status": "done", "progress": 1, "since": 2}, "q_s5": {"status": "done", "progress": 1, "since": 2}}
	day.day = 14
	hero.reset()
	hero.add_xp(50)
	check(q.gate_missing("q_dungeon") == PackedStringArray(["or_rep"]), "úkol 5: chybí reputace")
	rep.inmates = 40
	check(q.gate_missing("q_dungeon").is_empty(), "úkol 5: stačí vězni +40")
	day.day = 13
	check(q.gate_missing("q_dungeon") == PackedStringArray(["day"]), "úkol 5: ne před dnem 14")

	# Uložení
	var saved = JSON.parse_string(JSON.stringify({"q_package": {"status": "active", "progress": 0, "since": 7}}))
	q.load_state(saved)
	check(q.state.q_package.since == 7, "den přijetí se uloží a načte")
	# Odevzdat jde kdykoli během dne, i u mistrovské stopy (střep Valkovi ráno)
	root.get_node("Day").norm_done = false
	q.state = {"q_s1": {"status": "active", "progress": 1, "since": 3}, "q_dungeon": {"status": "active", "progress": 0, "since": 3}}
	check(q.pick(PackedStringArray(["q_dungeon", "q_s1"]), "NPC_VALEK") == "q_s1", "ráno před normou: splněný střep jde odevzdat a má přednost")
	# Připomínka v HUD: předák má nový úkol
	var office: Node = load("res://scenes/maps/kancelar.tscn").instantiate()
	var valek: Node = office.get_children().filter(func(n): return "speaker" in n and n.speaker == "NPC_VALEK")[0]
	check(Array(valek.quests) == q.VALEK_QUESTS, "seznam předákových úkolů sedí se scénou")
	office.free()
	q.state = {"q_s1": {"status": "done", "progress": 1}}
	day.day = 5
	hero.xp = hero.XP_TABLE[1]  # úroveň 2
	day.norm_done = false
	check(not q.valek_waiting(), "Š2 před normou: předák zatím nic nemá")
	day.norm_done = true
	check(q.valek_waiting(), "večer po normě: Předák s tebou chce mluvit")
	q.talk("q_s2", "NPC_VALEK")
	check(not q.valek_waiting(), "po převzetí úkolu připomínka zmizí")
	q.gates = false
	quit(1 if failed else 0)
