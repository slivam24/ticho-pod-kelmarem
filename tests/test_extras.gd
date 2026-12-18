extends SceneTree
## Test vylepšení z 6. 12. 2026 (šipka k úkolu, mapa, porovnání vybavení, rychlé lektvary, deník rozhovorů,
## hlasitost, události přes den, nové prsteny a ikony): godot --headless --path . -s res://tests/test_extras.gd

const YARD := "res://scenes/maps/prison.tscn"

var failed := false


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.game_menu.hide()
	var quests = root.get_node("Quests")
	var gear = root.get_node("Gear")
	var inv = root.get_node("Inventory")
	var hero = root.get_node("Hero")
	var day = root.get_node("Day")
	var sound = root.get_node("Sound")
	main.load_map(YARD, Vector2i(10, 10))
	await process_frame

	# Šipka jen u sledovaného úkolu; cíl v dolech = přechod z nádvoří
	quests.state["q_pickaxe"] = {"status": "active", "progress": 0, "since": 1}
	quests.tracked = ""
	check(main.tracker.find_target().x < 0, "bez sledovaného úkolu žádná šipka")
	quests.tracked = "q_pickaxe"
	var t: Vector2i = main.tracker.find_target()
	var warp_cells: Array = main.map.get_children().filter(func(n): return n is Warp).map(func(n): return n.cell())
	check(t in warp_cells, "krumpáč v dolech: šipka k přechodu %s" % t)

	# Mapa
	main.map_view.open()
	check(main.map_view.visible and main.map_view.tex != null and main.player.blocked(), "mapa se otevře a blokuje pohyb")
	main.map_view.hide()

	# Nové prsteny, porovnání a ikony
	gear.reset()
	check(gear.add_piece("ring_guard") and gear.add_piece("ring_mana") and gear.add_piece("ring_miner"), "nové prsteny jdou do batohu")
	var guard: Dictionary = gear.bag().filter(func(p): return p.id == "ring_guard")[0]
	var cmp: String = load("res://scripts/help.gd").gear_compare(guard)
	check(cmp.contains("Obrana"), "porovnání ukáže obranu: " + cmp.replace("\n", " | "))
	for p in gear.bag():
		gear.equip(p.uid)
	check(gear.defense() == 1 and gear.mana_bonus() == 2 and gear.zone_bonus() == 3, "prsteny: obrana 1, mana 2, zóna 3")
	for id in ["ring_guard", "ring_mana", "ring_miner"]:
		check(root.get_node("Craft").RECIPES.has(id) and root.get_node("Craft").repair_info(id) == ["copper_wire", "ring"], "recept a oprava " + id)
	var craft = root.get_node("Craft")
	check(craft.repair_info("sturdy_vest") == ["tanned_leather", "stitch"] and craft.repair_info("cloth_cap") == ["rag", "stitch"] and craft.repair_info("past_pickaxe").is_empty(), "oprava podle receptu, krumpáč jen u Lubora")
	var missing := ItemData.ITEMS.keys().filter(func(id): return not ResourceLoader.exists(ItemData.ITEMS[id].icon))
	check(missing.is_empty(), "všechny ikony existují " + str(missing))

	# Rychlý lektvar
	inv.add("potion_healing")
	hero.c.hp = 1
	main.Controls.quick_potion(main, "potion_healing")
	check(hero.c.hp > 1 and inv.count("potion_healing") == 0, "lektvar na klávesu 1")
	inv.add("potion_healing")
	hero.c.hp = hero.c.max_hp
	main.Controls.quick_potion(main, "potion_healing")
	check(inv.count("potion_healing") == 1, "při plném zdraví se lektvar nevypije")

	# Deník rozhovorů
	main.dialog.start("NPC_DORGAN", PackedStringArray(["DORGAN_1"]))
	check(main.dialog.history.back()[1].begins_with("Hm, nová tvář"), "deník zapsal řádek")
	main.dialog.advance()

	# Hlasitost (nastavení se vrátí)
	var old := [sound.music_volume, sound.sfx_volume]
	sound.set_volume(0.3, 0.0)
	check(is_equal_approx(sound.music_volume, 0.3) and sound.sfx_volume == 0.0, "hlasitost nastavena")
	sound.set_volume(old[0], old[1])

	# Události přes den: nejvýš jedna za den, volba měšce dá zlaťáky
	day.field_event = false
	var fe = load("res://scripts/field_events.gd")  # až za běhu: skript sahá na autoloady
	var rng := RandomNumberGenerator.new()
	var id := ""
	for i in 200:
		id = fe.roll("mine", rng)
		if id:
			break
	check(fe.EVENTS.has(id) and fe.roll("mine", rng) == "", "událost padne a víc už ten den ne")
	inv.gold = 0
	fe.choose("fe_pouch", 0, rng)
	check(inv.gold == 6, "nechat si měšec: +6 zlaťáků")

	# Událost při vstupu na nádvoří: ukáže volby a po nich hrdinu pustí
	day.intro = day.INTRO_DONE
	day.field_event = false
	main.field_events = true
	main.group_rng.seed = 3
	for attempt in 60:  # 15 % na vstup, pevný seed: padne vždy ve stejném pokusu
		main.player.busy = false
		main.load_map(YARD, Vector2i(10, 10))
		for i in 3:
			await process_frame
		if main.dialog.visible:
			break
	var shown: bool = main.dialog.visible
	main.dialog.advance()  # volby se ukážou po textu
	var n_choices: int = main.dialog.choice_box.get_child_count()
	check(shown and n_choices == 2 and day.field_event, "na nádvoří vyskočí událost s volbou")
	main.dialog.choose(n_choices - 1)
	await process_frame
	while main.dialog.visible:
		main.dialog.advance()
		await process_frame
	for i in 5:
		await process_frame
	check(not main.player.blocked(), "po události se hrdina může hýbat")
	main.load_map(YARD, Vector2i(10, 10))
	for i in 5:
		await process_frame
	check(not main.dialog.visible, "druhá událost ten den nepřijde")
	quit(1 if failed else 0)
