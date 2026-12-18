extends SceneTree
## Alternativní řešení úkolů a kontroly vlastností (docs: další plány, bod 3): godot --headless --path . -s res://tests/test_alternatives.gd

var failed := false
var main
var q
var hero
var inv
var rep


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


## Zkouší alternativu, dokud nedopadne podle přání (náhoda se tak nemusí řešit semínkem).
func attempt(id: String, index: int, want_ok: bool, ok_line: String) -> PackedStringArray:
	for i in 200:
		var saved: Dictionary = q.state.duplicate(true)
		var e := [hero.c.energy, hero.c.hp]
		var out: PackedStringArray = q.choose(id, index)
		if (out[0] == ok_line) == want_ok:
			return out
		q.state = saved
		hero.c.energy = e[0]
		hero.c.hp = e[1]
	return PackedStringArray()


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.game_menu.hide()
	q = root.get_node("Quests")
	hero = root.get_node("Hero")
	inv = root.get_node("Inventory")
	rep = root.get_node("Reputation")
	var day = root.get_node("Day")
	q.gates = false

	# Šance: d20 + modifikátor >= obtížnost (tabulka v dalších plánech)
	hero.reset()
	hero.points = {}
	var m: int = hero.mod("cha")
	check(hero.check_chance("cha", 11) == (10 + m) * 5, "šance Charisma 11 = %d %%" % hero.check_chance("cha", 11))
	hero.points = {"cha": 5 - m}
	check(hero.check_chance("cha", 11) == 75 and hero.check_chance("cha", 14) == 60, "modifikátor +5: 75 % a 60 %")
	check(hero.check_label("Usmířit", "cha", 12) == "Usmířit [Charisma 12: 70 %]", "text volby: " + hero.check_label("Usmířit", "cha", 12))
	hero.points = {"int": 4}
	check(hero.check_stat(["sil", "int"]) == "int", "u dvou vlastností platí lepší")
	hero.points = {}

	# Úkol 1: vyptat se vězňů (Charisma 11)
	q.state = {"q_pickaxe": {"status": "active", "progress": 0}}
	check(q.choices("q_pickaxe").size() == 2 and q.choices("q_pickaxe")[0] == "Zatím nic", "rozpracovaný úkol: Zatím nic a alternativa")
	check(q.choose("q_pickaxe", 0)[0] == "ALT_LATER_LINE" and q.status("q_pickaxe") == "active", "Zatím nic nic nestojí")
	hero.c.energy = 10
	var out := attempt("q_pickaxe", 1, false, "Q1_ALT_OK")
	check(out[0] == "Q1_ALT_FAIL" and hero.c.energy == 9, "neúspěch stojí 1 energii")
	check(q.choices("q_pickaxe").is_empty(), "znovu až zítra")
	day.day += 1
	check(q.choices("q_pickaxe").size() == 2, "další den znovu")
	out = attempt("q_pickaxe", 1, true, "Q1_ALT_OK")
	check(out[0] == "Q1_ALT_OK" and inv.count("old_pickaxe") >= 1 and q.is_complete("q_pickaxe"), "úspěch: krumpáč od Jirky, cíl splněn %s %d %s" % [out, inv.count("old_pickaxe"), q.state])
	check(q.talk("q_pickaxe", "NPC_DORGAN")[-1].begins_with("Odměna: zkušenosti +3"), "odměna stejná jako u hlavní cesty")

	# Úkol 2: Moudrost odhalí pravdu, pak volba s +1 u vězňů
	q.state = {"q_dispute": {"status": "active", "progress": 1}}
	rep.reset()
	out = attempt("q_dispute", 3, true, "Q2_SENSE_OK")
	check(out[0] == "Q2_SENSE_OK" and q.again and q.status("q_dispute") == "active", "vycítit: úkol pokračuje volbou")
	check(q.choices("q_dispute").size() == 4, "Moudrost už v nabídce není")
	q.choose("q_dispute", 1)
	check(rep.inmates == 3 and rep.staff == -1, "krytí s pravdou: vězni +3 místo +2")
	q.state = {"q_dispute": {"status": "active", "progress": 1}}
	rep.reset()
	inv.gold = 2
	check(q.choose("q_dispute", 4)[0] == "QUEST_CANT_PAY" and q.again, "bez 3 zlaťáků koupit nejde, volby zůstanou")
	inv.gold = 3
	q.choose("q_dispute", 4)
	check(inv.gold == 0 and rep.inmates == 1 and q.status("q_dispute") == "done", "koupit rudy: −3 zl, vězni +1")

	# Úkol 3: houbový odvar (Inteligence 11) místo bylinky a Léčení
	q.state = {"q_sick": {"status": "active", "progress": 1}}
	inv.add("herb")  # bylinku už našel, ale Léčení ještě nemá: alternativa ji nechá ležet
	hero.c.energy = 10
	out = attempt("q_sick", 1, true, "Q3_ALT_OK")
	check(out[0] == "Q3_ALT_OK" and hero.c.energy == 9 and q.can_turn_in("q_sick"), "odvar: 1 energie, bez bylinky a kouzla jde odevzdat")
	var mana: int = hero.c.mana
	var xp: int = hero.xp
	out = q.talk("q_sick", "NPC_HANUS")
	check(out[0] == "Q3_ALT_TURN_IN" and hero.c.mana >= mana and hero.xp == xp + 5, "odevzdání bez many, 5 zkušeností místo 6 %s %d %d" % [out, hero.xp - xp, hero.c.mana - mana])
	check(inv.count("herb") == 0, "nepotřebná bylinka po dokončení zmizí z batohu")
	inv.add("herb")
	q.drop_leftovers()
	check(inv.count("herb") == 0, "i ze starší uložené hry (úkol hotový, bylinka v batohu)")

	# Úkol 4: předat nepozorovaně, nebo strážím
	q.state = {"q_package": {"status": "active", "progress": 1}}
	inv.add("package")
	rep.reset()
	check(q.talk("q_package", "NPC_PISTIK")[0] == "Q4_ASK" and q.choices("q_package").size() == 3, "Pištík se ptá, tři volby")
	inv.gold = 0
	out = q.choose("q_package", 2)
	check(rep.staff == 2 and rep.inmates == -3 and inv.gold == 8 and inv.count("package") == 0, "strážím: stráže +2, vězni −3, 8 zl")
	check(not q.market_open("q_package"), "Pištík po donesení strážím neobchoduje")
	rep.add("inmates", 19)
	check(not q.market_open("q_package"), "o 19 víc ještě ne")
	rep.add("inmates", 1)
	check(q.market_open("q_package"), "o 20 víc zase obchoduje")
	q.state["q_package"].erase("flags")
	check(q.market_open("q_package"), "po předání Pištíkovi obchoduje hned")

	# Úkol 8: přečíst zlomek pečeti (Inteligence 13), +1 zkušenost a jméno pro kapitolu 2
	q.state = {"q_trace": {"status": "active", "progress": 1}}
	check(q.talk("q_trace", "NPC_DORGAN")[0] == "Q8_ASK" and q.choices("q_trace").size() == 2, "Dorgan se ptá na úlomek, dvě volby")
	hero.points = {"int": 20}
	var xp8: int = hero.xp
	out = q.choose("q_trace", 1)
	check(out[0] == "Q8_READ_OK" and hero.xp == xp8 + 9 and q.flag("q_trace", "seal_read") and q.status("q_trace") == "done", "pečeť přečtená: 9 zkušeností, zapamatováno")
	hero.points = {}

	# Charisma zvětšuje kladný zisk reputace (+10 % za bod, zlomky se sčítají), ztráty ne
	rep.reset()
	hero.points = {"cha": 3 - hero.BASE_MODS.get("cha", 0)}
	check(rep.add("staff", 10) == 13 and rep.add("inmates", -5) == -5, "Charisma +3: +10 → +13, ztráta beze změny")
	var sum := 0
	for i in 10:
		sum += rep.add("inmates", 1)
	check(sum == 13, "deset zisků po 1 dá s Charismou +3 celkem 13 (%d)" % sum)
	hero.points = {}
	rep.reset()

	# Úkol 5: past (Matka −15 životů) a plížení kolem strážců
	q.state = {"q_dungeon": {"status": "active", "progress": 0}}
	check(q.choices("q_dungeon").size() == 3 and q.choices("q_dungeon")[1].contains("13:"), "dvě alternativy se šancí")
	attempt("q_dungeon", 1, true, "Q5_TRAP_OK")
	attempt("q_dungeon", 1, true, "Q5_SNEAK_OK")  # past zmizela, plížení je teď druhé
	check(q.flag("q_dungeon", "trap") and q.flag("q_dungeon", "sneak") and q.choices("q_dungeon").is_empty(), "obě povedené, nabídka prázdná")
	main.load_map("res://scenes/maps/dungeon.tscn", Vector2i(2, 12))
	await process_frame
	var guards := 0
	for n in main.map.get_children():
		if n is Enemy and n.enemy_id == "rat_guardian":
			guards += 1
	check(guards == 0, "strážci v průchodech nejsou")
	main.Fight.start_battle(main, "rat_mother")
	await process_frame
	var boss = main.battle_ui.battle.fighters.filter(func(f): return f != hero.c)[0]
	check(boss.hp == boss.max_hp - 15, "Matka začíná s −15 životy (%d/%d)" % [boss.hp, boss.max_hp])
	main.battle_ui.ended.emit("fled")
	await process_frame

	# Úkol 6: 2 cihly místo 3
	q.state = {"q_supports": {"status": "active", "progress": 0}}
	inv.add("copper_brick", 2)
	check(not q.can_turn_in("q_supports") and q.choices("q_supports").size() == 2, "se 2 cihlami jen alternativa")
	attempt("q_supports", 1, true, "Q6_ALT_OK")
	check(q.can_turn_in("q_supports"), "po přepočtu stačí 2 cihly")
	q.talk("q_supports", "NPC_VALEK")
	check(inv.count("copper_brick") == 0 and q.status("q_supports") == "done", "odevzdány 2 cihly")

	# Úkol 7: alternativa až od 3 ocasů
	q.state = {"q_pests": {"status": "active", "progress": 2}}
	check(q.choices("q_pests").is_empty(), "se 2 ocasy nic")
	q.state.q_pests.progress = 3
	attempt("q_pests", 1, true, "Q7_ALT_OK")
	check(q.is_complete("q_pests"), "3 ocasy stačí")

	# Uložení: příznaky alternativ přežijí
	q.state = {"q_dungeon": {"status": "active", "progress": 0, "flags": {"trap": true, "tried_Q5_ALT_SNEAK": 4}}}
	var data = JSON.parse_string(JSON.stringify(q.state))
	q.load_state(data)
	check(q.flag("q_dungeon", "trap"), "příznak se načte z uložené hry")

	# Události: texty voleb ukazují šanci
	var fe := load("res://scripts/field_events.gd")
	check(fe.choices("fe_lost")[1].begins_with("Vycítit cestu ven [Moudrost 11:"), "zbloudilý vězeň: Moudrost 11")
	check(fe.choices("fe_beg")[1].contains("[Charisma 11:"), "hladový vězeň: Charisma 11")
	inv.reset()
	hero.c.energy = 5
	var rng := RandomNumberGenerator.new()
	var seen := {}
	for i in 60:
		rep.reset()
		var r: PackedStringArray = fe.choose("fe_beg", 1, rng)
		seen[r[0]] = true
	check(seen.has("FE_BEG_ASKED") and seen.has("FE_BEG_ASK_FAIL") and not seen.has("FE_BEG_ASK_SHARED"), "bez jídla neúspěch nic nestojí")

	# Houby (docs: další plány 4)
	inv.reset()
	main.load_map("res://scenes/maps/mine.tscn", Vector2i(23, 26))
	await process_frame
	var shrooms: Array = main.map.get_children().filter(func(n): return n is Pickup and n.item == "cave_bolete")
	check(shrooms.size() == 4, "oblast 1: 4 jeskynní hřiby (%d)" % shrooms.size())
	var picked_at: Vector2 = shrooms[0].position
	main.player.cell = shrooms[0].cell() + Vector2i.LEFT  # hrdina stojí vedle a kouká jinam
	main._on_player_interact(main.player.cell + Vector2i.UP)
	check(inv.count("cave_bolete") == 1, "hřib sebraný ze sousedního políčka, bez energie")
	main.load_map("res://scenes/maps/mine2.tscn", Vector2i(51, 30))
	await process_frame
	var kinds := {}
	for n in main.map.get_children():
		if n is Pickup and n.item in ["cave_bolete", "glowcap"]:
			kinds[n.item] = kinds.get(n.item, 0) + 1
	check(kinds == {"cave_bolete": 3, "glowcap": 2}, "oblast 2: 3 hřiby a 2 svítivky " + str(kinds))
	inv.add("glowcap")
	check(inv.use("glowcap", hero.c)[0] == "Svítivka se rozzáří. Vidíš dál, dokud neodejdeš z oblasti." and day.glow, "svítivka svítí")
	main.apply_light()
	check(main.torch.texture_scale > 1.0, "kruh světla je větší")
	main.load_map("res://scenes/maps/mine.tscn", Vector2i(23, 26))
	check(not day.glow, "po odchodu z oblasti zhasne")
	var again: Array = main.map.get_children().filter(func(n): return n is Pickup and n.item == "cave_bolete")
	check(again.size() == 3 and again.all(func(n): return n.position != picked_at), "sebraný hřib dnes znovu nevyroste (%d)" % again.size())
	check(not main.map.get_node("Deco").get_used_cells().any(func(c): return main.map.get_node("Deco").get_cell_tile_data(c).get_custom_data("name") == "mushrooms"), "dekorativní houby nejsou")
	day.sleep(true)
	main.load_map("res://scenes/maps/mine.tscn", Vector2i(23, 26))
	check(main.map.get_children().filter(func(n): return n is Pickup and n.item == "cave_bolete").size() == 4, "další den rostou zase 4")
	# vaření a jídlo
	hero.craft_xp = 15
	hero.c.energy = 10
	inv.add("cave_bolete", 5)
	var craft = root.get_node("Craft")
	check(craft.finish("mushroom_soup", 0.9).item == "mushroom_soup" and inv.count("mushroom_soup") >= 1, "polévka ze 3 hřibů")
	day.snacked = false
	hero.c.hp = 1
	var e: int = hero.c.energy
	inv.use("mushroom_soup", hero.c)
	check(hero.c.energy == e + 2 and hero.c.hp == 5, "polévka: +2 energie, +4 životy")
	# úkol 3 odvarem
	inv.add("mushroom_brew")
	q.state = {"q_sick": {"status": "active", "progress": 0}}
	check(q.choices("q_sick").size() == 3, "s odvarem tři volby u Hanuše")
	q.choose("q_sick", 2)
	check(inv.count("mushroom_brew") == 0 and q.can_turn_in("q_sick"), "odvar odevzdaný, úkol jde dokončit")
	# Lepší polévka
	q.state = {"q_soup": {"status": "active", "progress": 0}}
	inv.reset()
	inv.add("cave_bolete", 6)
	q.talk("q_soup", "NPC_JIRKA")
	check(q.status("q_soup") == "done" and inv.count("cave_bolete") == 0, "Lepší polévka: 6 hřibů odevzdáno")
	day.ate = false
	day.norm_done = false
	day.entered_mine = false
	rep.reset()
	e = hero.c.energy
	day.eat()
	check(hero.c.energy - e == 3, "snídaně po úkolu +3 energie (%d)" % (hero.c.energy - e))

	# Rozhovory pro vysokou Moudrost a Inteligenci: volba je vidět jen od hranice
	hero.points = {}
	q.state = {"q_s4": {"status": "active", "progress": 1}}
	var lines: PackedStringArray = q.talk("q_s4", "NPC_VALEK")
	check(q.status("q_s4") == "done" and q.choices("q_s4").is_empty(), "Moudrost +3: Tichý kámen se odevzdá bez volby")
	hero.points = {"mdr": 2}
	q.state = {"q_s4": {"status": "active", "progress": 1}}
	lines = q.talk("q_s4", "NPC_VALEK")
	var labels: PackedStringArray = q.choices("q_s4")
	check(q.status("q_s4") == "active" and labels.size() == 2 and labels[0].ends_with("[Moudrost +5]"), "Moudrost +5: volba Poslouchat kámen " + str(labels))
	var xp0: int = hero.xp
	lines = q.choose("q_s4", 0)
	check(lines[0] == "S4_HEAR_1" and lines[-1].ends_with("+7") and q.status("q_s4") == "done" and not q.again and hero.xp > xp0, "kámen řekne jméno, úkol se rovnou dokončí, odměna 6 + 1 zkušenost " + str(lines))
	hero.points = {"int": 2}
	q.state = {"q_package": {"status": "active", "progress": 1}}
	inv.add("package")
	q.talk("q_package", "NPC_PISTIK")
	lines = q.choose("q_package", 0)
	check(lines[0] == "Q4_LOOK_1" and q.again and q.choices("q_package").size() == 3, "Inteligence +2: cedulka na balíku, pak zbylé tři volby")
	hero.points = {}
	print("hotovo")
	quit(1 if failed else 0)
