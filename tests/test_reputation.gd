extends SceneTree
## Test žebříčku a událostí reputace (bez okna): godot --headless --path . -s res://tests/test_reputation.gd

var failed := false
var rep
var day
var hero
var inv


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


func fresh(staff: int, inmates: int) -> void:
	hero.reset()
	inv.reset()
	rep.reset()
	rep.staff = staff
	rep.inmates = inmates
	day.reset()


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	root.get_node("Quests").gates = false
	rep = root.get_node("Reputation")
	day = root.get_node("Day")
	hero = root.get_node("Hero")
	inv = root.get_node("Inventory")
	rep.rng.seed = 42

	# Stupně
	fresh(0, 0)
	check(rep.tier("staff") == 0, "0 = stupeň 0")
	rep.staff = 19
	check(rep.tier("staff") == 1, "19 = stupeň 1")
	rep.staff = -15
	check(rep.tier("staff") == -1, "−15 = stupeň −1 (k nule)")
	fresh(9, 0)
	rep.add("staff", 1)
	check(rep.take_notes() == PackedStringArray(["Reputace u stráží +10: občas bonus k jídlu."]), "změna stupně = hláška")
	rep.add("staff", 5)
	check(rep.notes.is_empty(), "bez změny stupně žádná hláška")
	rep.add("staff", 500)
	check(rep.staff == 100 and rep.take_notes()[0].ends_with("předák ti důvěřuje."), "strop 100, text nejvyššího stupně")
	fresh(0, 0)
	rep.act("inform")
	check(rep.staff == 2 and rep.inmates == -3, "donášení: stráže +2, vězni −3")
	check(rep.notes.size() == 0, "bez překročení desítky nic")
	rep.act("fight")
	check(rep.inmates == -23 and rep.take_notes()[0] == "Reputace u vězňů -20: rival krade rudu, kazí jídlo.", "boj: vězni −20, hláška stupně −20")

	# Norma podle kontroly
	fresh(-30, 0)
	check(day.norm == 3, "stráže −30: norma +1")
	fresh(30, 0)
	check(day.norm == 1, "stráže +30: norma −1, ale nejméně 1")
	hero.add_mining_xp(30)
	day.norm_done = true  # bez postihu za normu, ať se stupeň nezmění
	day.sleep(true)
	check(day.norm == 5, "úroveň těžby 3, stráže +30: norma 2 × 3 − 1")

	# Ranní události (50 %)
	var raids := 0
	for i in 200:
		fresh(-40, 0)
		inv.add("ore", 8)
		var ev: PackedStringArray = day.sleep(true)
		if inv.count("ore") == 6:
			raids += 1
			if raids == 1:
				check(ev.has("Přepadová kontrola! Zabavili ti 2 rudy."), "hláška kontroly")
	check(raids > 70 and raids < 130, "kontrola zabaví čtvrtinu rudy asi v polovině rán (%d/200)" % raids)
	var thefts := 0
	var pickaxes := 0
	for i in 200:
		fresh(0, -30)
		inv.add("ore", 5)
		day.sleep(true)
		if inv.count("ore") == 3:
			thefts += 1
		if day.pickaxe_hidden:
			pickaxes += 1
	check(thefts > 70 and thefts < 130 and pickaxes > 70 and pickaxes < 130, "vězni −30: krádež 2 rud (%d) a krumpáč (%d) asi v polovině rán" % [thefts, pickaxes])
	fresh(0, -20)
	day.sleep(true)
	check(not day.pickaxe_hidden, "vězni −20: krumpáč ne")
	fresh(-39, -10)
	inv.add("ore", 8)
	for i in 30:
		day.norm_done = true
		day.sleep(true)
	check(inv.count("ore") == 8, "nad prahy se nic neděje")

	# Jídlo
	fresh(20, 0)
	hero.c.energy = 0
	var lines: PackedStringArray = day.eat()
	check(hero.c.energy == 4 and lines[0] == "Najedl ses: energie +4  život +2" and lines[1] == "Kuchař ti nandal lepší porci.", "stráže +20: lepší jídlo, +2 energie")
	var poisons := 0
	var spoiled := 0
	for i in 200:
		fresh(0, -40)
		hero.c.energy = 0
		hero.c.hp = 10
		lines = day.eat()
		if lines.has("Někdo ti otrávil jídlo! Ztrácíš 3 životy."):
			poisons += 1
			if poisons == 1:
				check(hero.c.energy == 0 and hero.c.hp == 7, "otrava: nic nedá, −3 životy")
		elif not hero.temp.is_empty():
			spoiled += 1
	check(poisons > 70 and poisons < 130, "vězni −40: otrava asi v polovině jídel (%d/200)" % poisons)
	check(spoiled > 25 and spoiled < 80, "a když není otrava, občas pokažené jídlo (%d/200)" % spoiled)
	fresh(0, -40)
	hero.c.hp = 2
	for i in 20:
		day.ate = false
		day.eat()
	check(hero.c.hp >= 1, "otrava hrdinu nezabije")

	# Dočasná vlastnost do rána
	fresh(0, 0)
	hero.add_temp("obr", -1)
	check(hero.mod("obr") == 1 and hero.c.defense == 11, "pokažené jídlo: Obratnost −1, obrana dolů")
	var saved = JSON.parse_string(JSON.stringify(hero.to_save()))
	hero.reset()
	check(hero.can_load(saved), "dočasná vlastnost jde uložit")
	hero.load_state(saved)
	check(hero.mod("obr") == 1, "a načíst")
	day.sleep(true)
	check(hero.mod("obr") == 2 and hero.c.defense == 12 and hero.temp.is_empty(), "ráno je pryč")
	saved.temp = {"xxx": 1}
	check(not hero.can_load(saved), "vadná dočasná vlastnost odmítnuta")

	# Ve hře: schovaný krumpáč, hláška stupně v obchodě a na obrazovce postavy
	fresh(9, 0)
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.mining_ui.delay = 0.0
	main.battle_ui.delay = 0.0
	main.load_map("res://scenes/maps/mine.tscn", Vector2i(18, 4))
	await process_frame
	day.pickaxe_hidden = true
	var e: int = hero.c.energy
	main._on_player_interact(Vector2i(18, 3))
	check(hero.c.energy == e - 1 and not day.pickaxe_hidden, "schovaný krumpáč: začátek těžby stojí 1 energii navíc")
	for i in 3:
		main.mining_ui.strike_at(main.mining_ui.game.center)
	var guard := 0
	while main.player.busy and guard < 300:
		guard += 1
		var bt: Battle = main.battle_ui.battle
		if main.battle_ui.visible and bt.outcome == "" and bt.current().side == 0 and main.battle_ui.menu.get_child_count() > 0:
			main.battle_ui.flee()
		await process_frame
	e = hero.c.energy
	main._on_player_interact(Vector2i(9, 2))
	check(hero.c.energy == e, "druhé ložisko bez příplatku")
	for i in 3:
		main.mining_ui.strike_at(main.mining_ui.game.center)
	guard = 0
	while main.player.busy and guard < 300:
		guard += 1
		var bt: Battle = main.battle_ui.battle
		if main.battle_ui.visible and bt.outcome == "" and bt.current().side == 0 and main.battle_ui.menu.get_child_count() > 0:
			main.battle_ui.flee()
		await process_frame

	rep.staff = 9
	inv.add("ore", 1)
	main.load_map("res://scenes/maps/prison.tscn", Vector2i(31, 6))
	await process_frame
	main._on_player_interact(Vector2i(32, 6))
	main.shop_ui.deliver()
	check(main.shop_ui.detail.text == "Norma převzata. Dobrá práce, vězni.\nReputace u stráží +10: občas bonus k jídlu.", "obchod: " + main.shop_ui.detail.text.c_escape())
	main.shop_ui.hide()
	main.player.busy = false
	rep.add("inmates", -10)
	await process_frame
	check(main.hud.message.visible and main.hud.message.text == "Reputace u vězňů -10: posmívají se ti.", "změna stupně bez jiné hlášky se ukáže sama")
	main.character.open()
	check(main.character.get_node("Rep").text == "Reputace: stráže +10   vězni -10", "obrazovka postavy: " + main.character.get_node("Rep").text)
	quit(1 if failed else 0)
