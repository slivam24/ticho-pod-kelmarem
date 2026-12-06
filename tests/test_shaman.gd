extends SceneTree
## Test šamanské stopy Š1 až Š5 (bez okna): godot --headless --path . -s res://tests/test_shaman.gd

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
	for n in ["Hero", "Reputation", "Inventory", "Day"]:
		root.get_node(n).reset()
	q.state = {}
	q.gates = true
	check(hero.known() == ["strike"], "na začátku jen Úder")

	# Š1: sen přijde ráno 3. dne sám
	day.day = 2
	check(q.morning_starts().is_empty(), "den 2: žádný sen")
	day.day = 3
	var out: PackedStringArray = q.morning_starts()
	check(out == PackedStringArray(["S1_DREAM"]) and q.status("q_s1") == "active", "den 3: sen spustí Š1")
	q.report("find_shard")
	inv.add("whisper_shard", 1)
	var lines: PackedStringArray = q.talk("q_s1", "NPC_VALEK")
	check(q.status("q_s1") == "done" and inv.count("whisper_shard") == 0, "Š1 odevzdán, střep spotřebován")
	check(hero.known() == ["strike", "cure", "meditate"], "Š1 naučí Léčení a Meditaci")
	check(lines.size() > 5 and Array(lines).any(func(l): return tr(l).contains("moudrost")), "Valek vysvětlí atributy")

	# Š2: den 5, úroveň 2, večer (norma)
	day.day = 5
	hero.add_xp(5)
	check(q.gate_missing("q_s2") == PackedStringArray(["evening"]), "Š2: jen večer chybí")
	day.norm_done = true
	check(q.available("q_s2", "NPC_VALEK"), "Š2 po normě k dispozici")
	q.talk("q_s2", "NPC_VALEK")
	q.report("listen_thunder")
	q.talk("q_s2", "NPC_VALEK")
	check(q.status("q_s2") == "done" and "lightning_bolt" in hero.known(), "Š2 naučí Blesk")

	# Š3: den 10, úroveň 3
	check(not q.available("q_s3", "NPC_VALEK"), "Š3 před dnem 10 ne")
	day.day = 10
	hero.add_xp(10)
	check(q.available("q_s3", "NPC_VALEK"), "Š3 den 10, úroveň 3")
	q.talk("q_s3", "NPC_VALEK")
	q.report("story_told")
	var mana_before: int = root.get_node("Hero").c.max_mana
	q.talk("q_s3", "NPC_VALEK")
	check(q.status("q_s3") == "done", "Š3 dokončen")
	check(root.get_node("Gear").piece(root.get_node("Gear").equipped.get("cloak", -1)).get("id", "") == "shaman_cloak", "Š3: šamanský plášť rovnou na sobě")
	check(root.get_node("Hero").c.max_mana == mana_before + 4, "plášť: maximum many +3 a Moudrost +1 (mana celkem +4)")

	# Š4: těžba 4
	day.day = 11
	check(q.gate_missing("q_s4") == PackedStringArray(["mining"]), "Š4: chybí těžba 4")
	hero.mining_xp = 100
	check(q.available("q_s4", "NPC_VALEK"), "Š4 s těžbou 4")
	q.talk("q_s4", "NPC_VALEK")
	q.report("find_silent_stone")
	q.talk("q_s4", "NPC_VALEK")
	check(q.status("q_s4") == "done", "Š4 dokončen")

	# Š5: úroveň 5, 10 Blesků (od dne 15 stačí 5)
	day.day = 13
	hero.add_xp(100)
	check(q.gate_missing("q_s5") == PackedStringArray(["casts"]), "Š5: chybí 10 Blesků")
	day.day = 15
	hero.c.casts["lightning_bolt"] = 5
	check(q.available("q_s5", "NPC_VALEK"), "Š5 od dne 15 stačí 5 Blesků")
	q.talk("q_s5", "NPC_VALEK")
	q.report("storm_trial")
	q.talk("q_s5", "NPC_VALEK")
	check(q.status("q_s5") == "active", "bez Tichého kamene nejde odevzdat")
	inv.add("silent_stone", 1)
	q.talk("q_s5", "NPC_VALEK")
	check(q.status("q_s5") == "done" and "thunderstorm" in hero.known(), "Š5 naučí Bouři")

	# Tunel čeká na Š5
	check("q_s5" in q.QUESTS.q_dungeon.gate.after, "tunel vyžaduje Š5")
	check(q.RELEASE_QUESTS.has("q_s1") and q.RELEASE_QUESTS.has("q_s5"), "Š1 až Š5 jsou podmínkou propuštění")
	quit(1 if failed else 0)
