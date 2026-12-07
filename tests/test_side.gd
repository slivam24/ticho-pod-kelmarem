extends SceneTree
## Test úkolů 3, 4, 6, 7, 8: alternativy za zlaťáky a velké ocasy (bez okna): godot --headless --path . -s res://tests/test_side.gd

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
	for n in ["Hero", "Reputation", "Inventory", "Day"]:
		root.get_node(n).reset()
	q.state = {}
	q.gates = true

	# Úkol 3 za 20 zlaťáků: bez těžby 4 a bez bylinky, 4 zkušenosti
	day.day = 6
	hero.add_xp(15)
	hero.unlock("cure")
	check(q.gate_missing("q_sick") == PackedStringArray(["mining"]) and not q.available("q_sick"), "úkol 3: chybí těžba 4 a zlato")
	inv.gold = 20
	check(q.available("q_sick"), "úkol 3: za 20 zlaťáků jde i bez těžby 4")
	q.talk("q_sick")
	check(inv.gold == 0 and q.is_complete("q_sick") and not q.wants("q_sick"), "zaplaceno, bylinka není potřeba")
	var xp: int = hero.xp
	hero.c.mana = hero.c.max_mana
	q.talk("q_sick")
	check(q.status("q_sick") == "done" and hero.xp == xp + 4, "úkol 3 hotov, 4 zkušenosti místo 6")

	# Úkol 4 za záruku: 3 zkušenosti
	q.state.q_pickaxe = {"status": "done", "progress": 1}
	day.day = 7
	inv.gold = 15
	q.talk("q_package")
	q.report("find_package")
	inv.add("package")
	xp = hero.xp
	q.talk("q_package")
	q.choose("q_package", 0)  # předat Pištíkovi
	check(q.status("q_package") == "done" and hero.xp == xp + 3, "úkol 4 za záruku: 3 zkušenosti")

	# Úkol 6: Výroba 2 ještě není, cihly od Lubora za 15 zlaťáků
	day.day = 8
	rep.staff = 10
	inv.gold = 15
	check(q.available("q_supports"), "úkol 6: 15 zlaťáků nahradí Výrobu 2")
	q.talk("q_supports")
	check(inv.count("copper_brick") == 3 and q.is_complete("q_supports"), "cihly dostane při přijetí")
	q.talk("q_supports")
	check(q.status("q_supports") == "done" and inv.gold == 20 and rep.staff == 13, "odevzdání: 20 zlaťáků, stráže +3")

	# Úkol 7: čtyři velké ocasy, stráže +15 nebo hotový úkol 6
	day.day = 9
	hero.mining_xp = 100
	check(q.available("q_pests"), "úkol 7: hotový úkol 6 nahradí stráže +15")
	q.talk("q_pests")
	q.report("big_tails", 3)
	q.talk("q_pests")
	check(q.status("q_pests") == "active", "tři ocasy nestačí")
	q.report("big_tails", 1)
	xp = hero.xp
	q.talk("q_pests")
	check(q.status("q_pests") == "done" and hero.xp == xp + 6, "úkol 7 hotov")

	# Úkol 8: těžba 7, vězni +30 nebo 30 zlaťáků
	day.day = 12
	hero.mining_xp = 1000
	check(hero.mining_level() >= 7, "těžba 7")
	inv.gold = 0
	check(not q.available("q_trace"), "úkol 8: bez vězňů a zlata ne")
	inv.gold = 30
	check(q.available("q_trace"), "úkol 8: 30 zlaťáků nahradí vězně +30")
	var inm: int = rep.inmates
	q.talk("q_trace")
	q.report("find_seal")
	q.talk("q_trace")
	q.choose("q_trace", 0)  # schovat úlomek
	check(q.status("q_trace") == "done" and inv.count("past_pickaxe") == 1 and rep.inmates == inm + 4, "úkol 8: Pevný krumpáč, vězni +4")

	# Uložení příznaku alt
	q.state.q_pests = {"status": "active", "progress": 0, "alt": true}
	var saved: Dictionary = JSON.parse_string(JSON.stringify(q.state))
	q.load_state(saved)
	check(q.state.q_pests.alt, "alt se uloží")
	quit(1 if failed else 0)
