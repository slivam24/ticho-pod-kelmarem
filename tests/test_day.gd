extends SceneTree
## Test denního cyklu (bez okna): godot --headless --path . -s res://tests/test_day.gd

var failed := false


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	var hero = root.get_node("Hero")
	var inv = root.get_node("Inventory")
	var day = root.get_node("Day")
	var rep = root.get_node("Reputation")
	hero.reset()
	inv.reset()
	rep.reset()
	day.reset()
	var c: Combatant = hero.c

	# Části dne
	check(day.phase() == "morning", "den začíná ránem")
	check(day.can_eat(), "ráno se dá najíst")
	c.energy = 3
	c.hp = 9
	check(day.eat() and c.energy == 5 and c.hp == 10, "snídaně: energie +2, život +2 (nejvýš do maxima)")
	check(not day.eat() and c.energy == 5, "podruhé za den ne")
	c.energy = c.max_energy
	day.ate = false
	day.eat()
	check(c.energy == c.max_energy + 2, "snídaně dá energii i nad maximum")
	day.meditated = false
	c.meditated = false
	day.meditate()
	check(c.energy == c.max_energy + 5, "meditace po snídani přidá +3 (Moudrost +3) i nad maximum, nic nevezme")
	c.energy = 5
	day.enter_mine()
	check(day.phase() == "mining", "vstup do dolů = těžba")
	inv.add("ore", 2)
	day.deliver()
	check(day.phase() == "evening", "odevzdaná norma = večer")

	# Spánek v posteli
	c.hp = 1
	c.energy = 0
	c.mana = 0
	day.mined.append("x:Vein1")
	day.sleep(true)
	check(day.day == 2 and day.phase() == "morning" and day.can_eat() and day.mined.is_empty(), "spánek: den 2, ráno, jídlo i žíly znovu")
	check(c.hp == c.max_hp and c.energy == c.max_energy and c.mana == c.max_mana, "postel doplní vše")
	check(rep.staff == 1, "odevzdaná norma: bez postihu")

	# Kolaps
	c.hp = 2
	c.energy = 0
	c.mana = 7
	day.sleep(false)
	check(c.hp == c.max_hp / 2 and c.energy == c.max_energy / 2 and c.mana == 7, "kolaps: život a energie jen do poloviny, víc many zůstane")
	check(day.day == 3 and rep.staff == 0, "neodevzdaná norma: reputace −1")

	# Ve hře
	hero.reset()
	inv.reset()
	day.reset()
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.mining_ui.delay = 0.0
	main.battle_ui.delay = 0.0
	main.load_map("res://scenes/maps/mine.tscn", Vector2i(18, 4))
	await process_frame
	check(day.phase() == "mining", "vstup do dolů ve hře přepne na těžbu")
	c = hero.c
	c.energy = 1
	main._on_player_interact(Vector2i(18, 3))
	for i in 3:
		main.mining_ui.strike_at(main.mining_ui.game.center)
	var guard := 0
	while main.player.busy and not main.dialog.visible and guard < 300:
		guard += 1
		var bt: Battle = main.battle_ui.battle
		if main.battle_ui.visible and bt.outcome == "" and bt.current().side == 0 and main.battle_ui.menu.get_child_count() > 0:
			main.battle_ui.flee()
		await process_frame
	await process_frame
	check(day.day == 2 and c.energy == c.max_energy / 2, "poslední energie na žílu: kolaps, další den s polovinou")
	check(main.map.name == "Ubikace" and main.player.cell == main.QUARTERS_CELL and day.can_eat(), "kolaps v dolech: stráže ho odnesou do ubikace a snídaně se stihne")
	check(main.dialog.visible and main.dialog.lines[0].begins_with("Došla ti energie") and "
".join(main.dialog.lines).contains("odnesly do ubikace"), "kolaps vysvětlí dialog")
	while main.dialog.visible:
		main.dialog.advance()
	await process_frame
	main.load_map("res://scenes/maps/mine.tscn", Vector2i(18, 4))
	await process_frame
	var veins := func(): return main.map.get_children().filter(func(n): return n is Vein and not n.is_queued_for_deletion()).size()
	check(veins.call() == 6, "nový den: žíly obnovené")

	# Ložiska se obnovují při každém vstupu do oblasti
	c.energy = 5
	main._on_player_interact(Vector2i(18, 3))
	while main.mining_ui.is_processing():
		main.mining_ui.strike_at(main.mining_ui.game.center)
	guard = 0
	while main.player.busy and guard < 300:
		guard += 1
		var bt: Battle = main.battle_ui.battle
		if main.battle_ui.visible and bt.outcome == "" and bt.current().side == 0 and main.battle_ui.menu.get_child_count() > 0:
			main.battle_ui.flee()
		await process_frame
	await process_frame
	check(veins.call() == 5, "vytěžené ložisko zmizelo")
	main.load_map("res://scenes/maps/prison.tscn", Vector2i(19, 1))
	main.load_map("res://scenes/maps/mine.tscn", Vector2i(18, 4))
	await process_frame
	check(veins.call() == 6, "po novém vstupu do oblasti jsou ložiska zase všechna")

	# Boj s nulovou energií: ať skončí jakkoli (útěk, usnutí), hrdina zkolabuje
	var d1: int = day.day
	hero.c.energy = 0
	main.Fight.start_battle(main, "rat")
	guard = 0
	while main.player.busy and guard < 300:
		guard += 1
		var bt: Battle = main.battle_ui.battle
		if main.battle_ui.visible and bt.outcome == "" and bt.current().side == 0 and main.battle_ui.menu.get_child_count() > 0:
			main.battle_ui.flee()
		await process_frame
	check(day.day == d1 + 1 and hero.c.energy > 0, "boj při nulové energii skončí kolapsem (%s)" % main.battle_ui.battle.outcome)

	# Prohra: krysa ukradne polovinu rudy
	inv.reset()
	inv.add("ore", 7)
	var d0: int = day.day
	main.Fight.collapse(main, true)
	check(inv.count("ore") == 4 and day.day == d0 + 1, "prohra: krysa vzala 3 ze 7 rudy, nový den")
	inv.reset()
	main.Fight.collapse(main, true)
	check(inv.count("ore") == 0, "bez rudy krysa nic nevezme")

	# Uložení nových údajů
	while main.dialog.visible:
		main.dialog.advance()
	main.load_map("res://scenes/maps/mine.tscn", Vector2i(18, 4))
	var path := "user://test_day_save.json"
	day.ate = true
	day.entered_mine = true
	day.mined.assign(["res://scenes/maps/mine.tscn:Vein2"])
	var hc = root.get_node("Hero").c
	hc.energy = hc.max_energy + 5  # snídaně, jídlo a meditace
	check(main.SaveGame.write(main, path), "uložení")
	day.reset()
	check(main.SaveGame.read(main, path) and day.ate and day.entered_mine and day.mined == ["res://scenes/maps/mine.tscn:Vein2"], "jídlo, doly a vytěžené žíly obnoveny")
	hc = root.get_node("Hero").c
	check(hc.energy == hc.max_energy + 5, "energie nad maximem přežije uložení a načtení")
	check(main.map.has_node("Vein2") and main.map.has_node("Vein1"), "ložiska se po načtení obnovují")
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	data.day.erase("ate")
	data.day.erase("mined")
	data.day.erase("entered_mine")
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()
	check(main.SaveGame.read(main, path) and not day.ate and day.mined.is_empty(), "uložená hra z #38 jde načíst")
	data.day.mined = [3]
	f = FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()
	check(not main.SaveGame.read(main, path), "vadný seznam žil odmítnut")
	DirAccess.remove_absolute(path)

	# Postel v ubikaci a výdejní okénko v jídelně
	hero.reset()
	day.reset()
	main.load_map("res://scenes/maps/jidelna.tscn", Vector2i(5, 2))
	await process_frame
	check(main.map.get_node("Food").cell() == Vector2i(5, 1), "výdejní okénko stojí v jídelně")
	hero.c.energy = 2
	main._on_player_interact(Vector2i(5, 1))
	check(hero.c.energy == 4 and day.ate, "Enter u jídelny: najíst se")
	main.load_map("res://scenes/maps/ubikace.tscn", Vector2i(2, 3))
	await process_frame
	check(main.map.get_node("Bed").covers(Vector2i(1, 2)) and main.map.get_node("Bed").covers(Vector2i(2, 2)), "postel kryje obě dlaždice hrdinovy postele")
	main._on_player_interact(Vector2i(2, 2))
	check(day.day == 2 and hero.c.energy == hero.c.max_energy and main.hud.message.text == "Den 2, ráno. Vyspal ses do sytosti.", "Enter u postele: spánek, nový den")
	quit(1 if failed else 0)
