extends SceneTree
## Vejdou se texty tam, kam patří? godot --headless --path . -s res://tests/test_text_fit.gd
## Měří v pixelech, ne podle počtu znaků: otevře obrazovky, projde všechna tlačítka (každé vyplní popis)
## a u každého viditelného textu kontroluje, že se vejde do svého místa, do rámečku a na obrazovku.
## Každý text ze souboru texts.csv navíc projde dialogovým oknem.

const VIEW := Rect2(0, 0, 320, 180)

var failed := false
var seen := {}
var main


func fail(where: String, c: Control, why: String, text: String) -> void:
	var k := "%s|%s|%s" % [where, c.name, text.left(40)]
	if seen.has(k):
		return
	seen[k] = true
	failed = true
	print("FAIL %s: %s (%s) „%s“" % [where, c.name, why, text.replace("\n", " / ").left(90)])


## Nejbližší rámeček, ve kterém má text zůstat (panel). Text ve ScrollContainer se může posouvat, ten se nehlídá.
func frame_of(c: Control) -> Control:
	var p := c.get_parent()
	while p:
		if p is ScrollContainer:
			return null
		if p is Panel or p is PanelContainer:
			return p
		p = p.get_parent()
	return null


func in_scroll(c: Control) -> bool:
	var p := c.get_parent()
	while p:
		if p is ScrollContainer:
			return true
		p = p.get_parent()
	return false


func check_fit(node: Node, where: String) -> void:
	var placed := []  # [control, kde text opravdu je]: dva texty se nesmí překrývat (zalomený nadpis přes popis)
	for c in node.find_children("*", "Control", true, false):
		if not (c is Label or c is Button) or not c.is_visible_in_tree():
			continue
		var text: String = c.text
		if text.strip_edges() == "":
			continue
		var r: Rect2 = c.get_global_rect()
		var font: Font = c.get_theme_font("font")
		var fsize: int = c.get_theme_font_size("font_size")
		var missing := Array(text.split("")).filter(func(ch): return ch.unicode_at(0) >= 32 and not font.has_char(ch.unicode_at(0)))
		if not missing.is_empty():  # písmo znak nemá: místo něj vyšší rámeček s kódem, který odsune řádky
			fail(where, c, "znak, který písmo nemá: %s" % "".join(missing), text)
			continue
		if in_scroll(c):  # v posuvném okně jen znaky, místo tam je
			continue
		if c is Label and c.autowrap_mode != TextServer.AUTOWRAP_OFF:
			if c.get_line_count() > c.get_visible_line_count():
				fail(where, c, "%d řádků, vejde se %d" % [c.get_line_count(), c.get_visible_line_count()], text)
				continue
		elif c is Label or c.clip_text:
			var w := 0.0
			for line in text.split("\n"):
				w = maxf(w, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x)
			if w > r.size.x + 1.0:
				fail(where, c, "široký %d px, místo %d px" % [w, r.size.x], text)
				continue
			if c is Label:  # dál se hlídá jen to, kde text opravdu je (štítek bývá širší než text)
				var align: float = [0.0, 0.5, 1.0, 0.0][c.horizontal_alignment]
				r = Rect2(r.position.x + (r.size.x - w) * align, r.position.y, w, minf(r.size.y, c.get_line_count() * c.get_line_height()))
		if c is Label:  # svisle jen řádky, které text opravdu zabírá
			r.size.y = minf(r.size.y, mini(c.get_line_count(), c.get_visible_line_count()) * c.get_line_height())
		if not VIEW.grow(0.5).encloses(r):
			fail(where, c, "mimo obrazovku %s" % r, text)
			continue
		for other in placed:
			if r.grow(-1.0).intersects(other[1].grow(-1.0)) and not other[0].is_ancestor_of(c):
				fail(where, c, "přes text %s" % other[0].name, text)
		placed.append([c, r])
		var f := frame_of(c)
		if f and not f.get_global_rect().grow(0.5).encloses(r):
			fail(where, c, "mimo rámeček %s" % f.name, text)


## Projde tlačítka obrazovky: každé dostane fokus (vyplní popis) a zkontroluje se celá obrazovka.
func sweep(screen: Node, where: String) -> void:
	await process_frame
	check_fit(screen, where)
	for b in screen.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and b.focus_mode != Control.FOCUS_NONE and is_instance_valid(b):
			b.grab_focus()
			await process_frame
			check_fit(screen, where + " / " + b.text.left(20))


## Volby úkolu při odevzdání nebo alternativy (úkol se na chvíli nastaví jako splněný, resp. rozpracovaný).
func quests_choices(quests, id: String, done := true) -> PackedStringArray:
	quests.state[id] = {"status": "active", "progress": quests.QUESTS[id].count if done and id != "q_dungeon" else 0}
	for it in ["rag", "ore", "rat_tail"]:  # místo v plném batohu
		root.get_node("Inventory").remove(it, root.get_node("Inventory").count(it))
	root.get_node("Inventory").add("package")
	root.get_node("Inventory").add("whisper_shard")
	root.get_node("Inventory").add("silent_stone")
	root.get_node("Inventory").add("mushroom_brew")  # alternativa s lektvarem u nemocného
	var out: PackedStringArray = quests.choices(id)
	quests.state.erase(id)
	return out


func all_keys() -> PackedStringArray:
	var out := PackedStringArray()
	var f := FileAccess.open("res://translations/texts.csv", FileAccess.READ)
	f.get_csv_line()
	while not f.eof_reached():
		var row := f.get_csv_line()
		if row.size() >= 2 and row[0] != "":
			out.append(row[0])
	return out


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.game_menu.hide()
	var hero = root.get_node("Hero")
	var inv = root.get_node("Inventory")
	var gear = root.get_node("Gear")
	var quests = root.get_node("Quests")
	hero.add_xp(400)  # vysoká úroveň: delší čísla v popisech
	inv.gold = 999
	for id in ItemData.ITEMS:
		if ItemData.ITEMS[id].kind != "gear":
			inv.add(id, 3)

	# Dialogové okno: každý text hry jako řeč postavy
	var d = main.dialog
	for key in all_keys():
		if key.begins_with("END") or key.begins_with("HB_"):  # závěry kapitol a nápověda mají vlastní obrazovku
			continue
		d.start("NPC_DORGAN", PackedStringArray([key]))
		for page in d.lines:
			d.text_label.text = page
			if d.text_label.get_line_count() > d.text_label.get_visible_line_count():
				fail("dialog", d.text_label, "%s: %d řádků" % [key, d.text_label.get_line_count()], page)
	# Skládané řádky (odměny, oznámení úkolu) se musí rozdělit na stránky, které se vejdou
	var long_reward: String = tr("QUEST_REWARD") % ", ".join(PackedStringArray([tr("REWARD_XP") % 10, tr("REWARD_CRAFT_XP") % 12, tr("REWARD_GOLD") % 30,
		tr("REWARD_REP_STAFF") % 5, tr("REWARD_REP_INMATES") % 4, "%s ×%d" % [tr(ItemData.ITEMS.potion_healing.name), 1]]))
	for q in quests.QUESTS:
		quests.state[q] = {"status": "active", "progress": 0}
		for text in [long_reward, main.quest_log.describe(q), tr("QUEST_NEW") % tr(quests.QUESTS[q].title)]:
			d.start("", PackedStringArray([text]))
			for page in d.lines:
				d.text_label.text = page
				if d.text_label.get_line_count() > d.text_label.get_visible_line_count():
					fail("dialog", d.text_label, "%s: %d řádků" % [q, d.text_label.get_line_count()], page)
		quests.state.erase(q)
	# Volby v dialogu: nejdelší s kontrolou vlastnosti a šancí, s portrétem mluvčího (volby ho nesmí překrýt)
	hero.points = {"cha": 10, "int": 10, "mdr": 10}  # šance 100 %, volby pro vysokou Inteligenci a Moudrost vidět
	d.portrait = load("res://assets/own/lubor/Faceset.png")
	d.portrait_speaker = "NPC_DORGAN"
	for set in [quests_choices(quests, "q_sick", false), quests_choices(quests, "q_dispute"), quests_choices(quests, "q_package"), quests_choices(quests, "q_dungeon"), quests_choices(quests, "q_trace"), quests_choices(quests, "q_s1"), quests_choices(quests, "q_s4"), quests_choices(quests, "q_s5"), quests_choices(quests, "q_pests"),
			PackedStringArray([tr("E1_TITLE"), tr("E2_TITLE"), "VALEK_TREE", "VALEK_BYE"]), PackedStringArray([tr("VALEK_RAISE") % [tr("ELEM_WATER"), 3, 1], tr("VALEK_RAISE") % [tr("ELEM_EARTH"), 3, 1], "VALEK_BYE"]), PackedStringArray(["MAT_MEDITATE", "MAT_VALEK", "MAT_DRAGON_AWAY", "MAT_LEAVE"]),
			PackedStringArray([tr("MINE_TITHE") % 45, tr("MINE_PAY") % 99, "MINE_LEAVE"]), PackedStringArray(["MAYOR_CHOICE_REPORT", tr("MAYOR_CHOICE_DEBT") % 99, "MAYOR_CHOICE_WORK", "MAYOR_CHOICE_PERMIT", "MAYOR_CHOICE_BYE"]), PackedStringArray(["CAMP_SLEEP", "CAMP_LEAVE"]), PackedStringArray(["EVAC_LATER", "EVAC_NOW"]), PackedStringArray(["SWAP_KEEP"] + ["water_jet_3", "stone_shot_3", "water_ward", "tidal_wave", "stone_skin", "thunderstorm"].map(func(a): return tr("SWAP_FOR") % tr(CombatData.ABILITIES[a].name))),
			PackedStringArray(["PRIEST_CHOICE_PRAY", tr("PRIEST_CHOICE_GIVE") % 5, "PRIEST_CHOICE_HEAL", "PRIEST_CHOICE_BYE"]), PackedStringArray(["PRIEST_CHOICE_PRAY", tr("PRIEST_CHOICE_GIVE") % 5, "PRIEST_CHOICE_HEAL", tr("PRIEST_CHOICE_CLEANSE") % 10, tr("PRIEST_CHOICE_HANDIN") % 3, tr("PRIEST_CHOICE_STONE") % 3, "PRIEST_CHOICE_BYE"]), PackedStringArray([tr("PRIEST_CHOICE_TALISMANS") % 6, "PRIEST_CHOICE_TALK", "PRIEST_CHOICE_BYE"]), PackedStringArray([tr("BLESS_STAT") % 2, tr("BLESS_EARTH") % 50, tr("BLESS_XP") % 20]), load("res://scripts/church.gd").stat_choices(main),
			quests_choices(quests, "q_k2_lamps"), quests_choices(quests, "q_k2_ledger"), PackedStringArray(["ASK_QUEST", "K2L_TOPIC", "K2N_TOPIC", "ASK_OTHER"]),
			PackedStringArray(["ASK_LEAVE", hero.check_label(tr("ASK_CHA"), "cha", 13), hero.check_label(tr("ASK_MDR"), "mdr", 13)]), PackedStringArray(["KNOCK_LEAVE", hero.check_label(tr("KNOCK_CALM"), "mdr", 13), "KNOCK_FIGHT"]),
			PackedStringArray([tr("FARMER_CHOICE_WORK") % [3, 5], "FARMER_CHOICE_SHOP", "FARMER_CHOICE_TALK"]),
			load("res://scripts/field_events.gd").choices("fe_beg"), load("res://scripts/field_events.gd").choices("fe_lost"), root.get_node("Reputation").event_choices("ev_injured")]:
		if set.is_empty():
			failed = true
			print("FAIL volby: prázdná nabídka")
			continue
		d.start("NPC_DORGAN", PackedStringArray(["Q1_TITLE"]), set)
		d.advance()
		await process_frame
		check_fit(d, "volby " + set[0])
		for b in d.choice_box.get_children():
			if b.get_global_rect().intersects(d.get_node("Portrait").get_global_rect()):
				fail("volby", b, "pod portrétem", b.text)
		d.choose(0)
	d.portrait = null
	hero.points = {}
	d.hide()
	d.history.clear()

	# Inventář: popis každé věci a každého kusu vybavení
	main.inventory_ui.open()
	await process_frame  # mřížka se srovná až na konci snímku
	for id in ItemData.ITEMS:
		if ItemData.ITEMS[id].kind == "gear":
			var p: Dictionary = gear._make(id, 4)
			main.inventory_ui._show_gear(p)
			gear.owned.erase(p)
		else:
			main.inventory_ui._show_item(id)
		check_fit(main.inventory_ui, "inventář " + id)
	main.inventory_ui.hide()

	# Úkoly: všechny rozpracované, polovina splněná
	var i := 0
	for id in quests.QUESTS:
		quests.state[id] = {"status": "active", "progress": quests.QUESTS[id].count if i % 2 else 0, "since": 1}
		i += 1
	for id in main.Stories.INQUIRIES:  # vyptávání: všechny stopy v nejdelší podobě
		for who in main.Stories.INQUIRIES[id].people:
			quests.state[id].flags = quests.state[id].get("flags", {}).merged({"free_" + who: true})
			for w in main.Stories.INQUIRIES[id].people[who]:
				quests.state[id].flags["deep_" + who] = w[0]
	for screen in [[main.quest_log, "úkoly"], [main.dialog_log, "deník"]]:
		screen[0].open()
		await sweep(screen[0], screen[1])
		screen[0].hide()
	# Nápověda: každé téma v obou režimech (záložka, pauza). Seznam a text jsou v posuvném okně, šířky se hlídají zvlášť.
	var book = main.help_book
	for menu in [true, false]:
		book.open(menu)
		for t in book.topics.size():
			book._select(t)
			book.reading = t % 2 == 1
			book._hint()
			await process_frame
			var where: String = "nápověda " + book.topics[t]
			check_fit(book, where)
			for l in [book.head, book._rows[book.topics[t]]]:
				var w: float = l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x
				if w > (book.list_scroll.size.x if l != book.head else book.body.custom_minimum_size.x):
					fail(where, l, "široký %d px" % w, l.text)
		book.hide()
	main.character.open("stats")
	await sweep(main.character, "postava")
	main.character.open("abilities")
	await sweep(main.character, "schopnosti")
	main.character.hide()
	main.stats_ui.open()
	await sweep(main.stats_ui, "staty")
	main.stats_ui.hide()

	main.shop_ui.open("NPC_MERCHANT_NAME", false)
	await sweep(main.shop_ui, "obchod")
	main.shop_ui.hide()
	var worn := []  # opravy: každý kus vybavení poškozený (nejdelší jména, například prsteny)
	for id in ItemData.ITEMS:
		if ItemData.ITEMS[id].kind == "gear":
			var p: Dictionary = gear._make(id, 4)
			p.max = 30
			p.dur = 12
			worn.append(p)
	for st in ["lubor"] + root.get_node("Craft").STATIONS:  # každé pracoviště dílny
		main.workshop_ui.open(st)
		await sweep(main.workshop_ui, "dílna " + st)
		main.workshop_ui.hide()
	for p in worn:
		gear.owned.erase(p)
	# okno výsledku: nejdelší výroba (Pevná vesta se všemi bonusy a novou úrovní), oprava a rozebrání tří prstenů
	var ws = main.workshop_ui
	root.get_node("Sound").result_full = true
	var vest := {"uid": 0, "id": "sturdy_vest", "q": 5, "dur": 63, "max": 63}
	ws.open("sewing")
	ws.show_result(tr("RES_TITLE_CRAFT"), PackedStringArray(["3× " + tr("IT_STURDY_VEST"), tr("RES_QUALITY") % [tr("Q_GOOD"), 100],
			tr("RES_STATS") % [", ".join(ws.Help.effects("sturdy_vest", vest)), 63, 63],
			tr("RES_USED") % (ws.items_text({"tanned_leather": 17, "copper_wire": 6}) + ", " + tr("RES_ENERGY") % 1),
			tr("CRAFT_BONUS_SMOOTH_DONE"), tr("CRAFT_BONUS_NO_WASTE_DONE") % tr("IT_TANNED_LEATHER"), tr("CRAFT_BONUS_MASTER_DONE"),
			tr("RES_XP") % [tr("CRAFT_SUB_SMITHING"), 36] + " " + tr("RES_LEVEL") % 10]), "")
	await process_frame
	check_fit(ws, "okno výsledku: výroba")
	ws.close_result()
	ws.show_result(tr("RES_TITLE_SALVAGE"), PackedStringArray(["3× %s (%s)" % [tr("IT_RING_ENDURANCE"), ", ".join([tr("Q_EXCELLENT") + " 45/45", tr("Q_SCRAP") + " 0/12", tr("Q_NORMAL") + " 30/30"])],
			tr("RES_PUT") % ws.items_text({"copper_wire": 12}), tr("RES_GOT") % ws.items_text({"copper_wire": 6}),
			tr("RES_LOST") % ws.items_text({"copper_wire": 6}), tr("RES_USED") % tr("RES_ENERGY") % 1]), "")
	await process_frame
	check_fit(ws, "okno výsledku: rozebrání")
	ws.close_result()
	ws.show_result(tr("RES_TITLE_REPAIR"), PackedStringArray(["%s (%s)" % [tr("IT_RING_ENDURANCE"), tr("Q_EXCELLENT")],
			tr("RES_DUR") % [12, 41, 41, 45, 41], tr("RES_USED") % "1× %s, %s, %s" % [tr("IT_COPPER_WIRE"), tr("RES_ENERGY") % 1, tr("RES_ACC") % 100]]), "")
	await process_frame
	check_fit(ws, "okno výsledku: oprava")
	ws.close_result()
	ws.hide()

	var cg = main.get_node("CraftGame")  # minihry výroby: nápověda a řádek surovin
	for r in [["drum", "tan"], ["heat", "smelt"], ["heat", "steak"], ["tension", "draw"], ["ring", "ring_mdr"], ["stitch", "sturdy_vest"]]:
		var rec: Dictionary = root.get_node("Craft").RECIPES[r[1]]
		var out: String = rec.get("piece", rec.get("out", {}).keys().front() if rec.has("out") else "")
		cg.play(r[0], 1, 1.0, rec.in, out, rec.get("out", {}).get(out, 1))
		await process_frame
		check_fit(cg, "minihra " + r[1])
		cg._end(-1.0)

	main.level_up.open()
	await sweep(main.level_up, "nová úroveň")
	main.level_up.hide()

	main.game_menu.run("pause")
	await sweep(main.game_menu, "pauza")
	main.game_menu.hide()
	main.game_menu.dir = "user://test_fit_"  # Pokračovat s nejdelším místem, ne hráčovy pozice
	FileAccess.open(main.game_menu.slot_path(0), FileAccess.WRITE).store_string(JSON.stringify({"meta": {"day": 128, "place": "dul_3", "unix": 1}}))
	main.game_menu.run("title")
	await sweep(main.game_menu, "úvodní menu")
	main.game_menu.hide()
	DirAccess.remove_absolute(main.game_menu.slot_path(0))

	# kapitola 2: HUD s dluhem, reputace vesnice, truhla s nejdelšími jmény, konec kapitoly se třemi volbami
	var village = root.get_node("Village")
	village.chapter = 2
	village.debt = 155
	root.get_node("Day").day = 128
	main.hud.refresh()
	await process_frame
	check_fit(main.hud, "HUD kapitoly 2")
	var had: Dictionary = quests.state  # kdo hrdinu shání: všichni zadavatelé najednou
	var g0: bool = quests.gates
	quests.gates = true
	quests.state = {"q_k2_opal": {"status": "done", "progress": 1, "since": 0}}
	if quests.waiting().size() < 6:
		fail("HUD kapitoly 2", main.hud.label, "shání jen %d zadavatelů" % quests.waiting().size(), "")
	main.hud.refresh()
	main.hud.list_bg.show()
	await process_frame
	check_fit(main.hud, "HUD: kdo hrdinu shání")
	main.hud.list_bg.hide()
	main.quest_log.open()
	await sweep(main.quest_log, "úkoly: shánějí tě")
	main.quest_log.hide()
	for text in main.Rest.morning_news(main):
		d.start("", PackedStringArray([text]))
		for page in d.lines:
			d.text_label.text = page
			if d.text_label.get_line_count() > d.text_label.get_visible_line_count():
				fail("dialog", d.text_label, "ráno: kdo hrdinu shání", page)
	d.hide()
	quests.state = had
	quests.gates = g0
	root.get_node("Hero").split_crafts()  # řemesla: Kování 1 a Šití 1 ukážou obtížnost receptů nad úrovní
	root.get_node("Hero").craft_sub["smithing"] = 0
	root.get_node("Hero").craft_sub["sewing"] = 0
	root.get_node("Hero").craft_xp = root.get_node("Hero").CRAFT_XP[8]  # Výroba 9: čeká volba stromu
	for k in ["carpentry", "alchemy", "stonework"]:
		root.get_node("Hero").craft_sub[k] = 0
	village.kits.append_array(["carpentry", "stone"])
	for st in ["anvil", "sewing", "oven", "hearth", "bench", "cauldron"]:
		main.workshop_ui.open(st)
		await sweep(main.workshop_ui, "dílna kapitoly 2 " + st)
		main.workshop_ui.hide()
	var cg2 = main.get_node("CraftGame")  # minihry kapitoly 2 s vlastní nápovědou
	for k in ["chop", "carve", "drops", "split"]:
		cg2.play(k, 1, 1.0, {"wood": 2} if k == "carve" else {}, "wood" if k == "chop" else "plank")
		await process_frame
		check_fit(cg2, "minihra " + k)
		cg2._end(-1.0)
	for lvl in root.get_node("Hero").MINE_PERKS:  # volba u ložiska
		var labels := PackedStringArray()
		for id in root.get_node("Hero").MINE_PERKS[lvl]:
			labels.append("%s: %s" % [tr("PERK_" + id.to_upper()), tr("PERK_" + id.to_upper() + "_DESC")])
		main.dialog.start("HERO_NAME", PackedStringArray([tr("MINE_PERK_ASK") % lvl]), labels)
		for page in main.dialog.lines.size():
			main.dialog.advance()
		await sweep(main.dialog, "volba těžby %d" % lvl)
		main.dialog.choose(0)
	main.hud.show_message(tr("MINE_ORE") % 32 + "  " + tr("MINE_LEVEL") % 10 + "  " + tr("PICKUP_FOUND") % tr("IT_ROUGH_STONE") + "  " + tr("PERK_THRIFTY_STRIKE_DONE"))
	await process_frame
	check_fit(main.hud, "HUD: ruda, úroveň, nález a Šetrný úder")
	root.get_node("Hero").craft_perks = {3: "steady_hand", 5: "regular", 7: "apprentice", 9: "workshop_master"}
	root.get_node("Hero").mine_perks = {3: "thrifty_strike", 5: "strong_arm", 7: "steady_vein", 9: "steward_trust"}
	main.stats_ui.open()
	await sweep(main.stats_ui, "staty kapitoly 2")
	main.stats_ui.hide()
	main.character.open("stats")
	await sweep(main.character, "postava kapitoly 2")
	main.character.hide()
	var hero2 = root.get_node("Hero")  # šaman po zkoušce: 6 schopností v boji i na záložce
	hero2.dragon = true
	hero2.unlocked.append_array(["water_jet_3", "stone_shot_3", "water_ward", "tidal_wave", "stone_skin", "quake", "mud"])
	hero2.c.abilities.assign(["water_jet_3", "stone_shot_3", "water_ward", "tidal_wave", "quake", "mud"])
	main.character.open("abilities")
	await sweep(main.character, "schopnosti šamana")
	main.character.hide()
	main.battle_ui.start(Battle.new([hero2.c], [Combatant.from_enemy("stone_shadow")]))
	await process_frame
	main.battle_ui._ability_menu()
	await process_frame
	check_fit(main.battle_ui, "boj se 6 schopnostmi")
	main.battle_ui.hide()
	main.battle_ui.start(Battle.new([hero2.c], [Combatant.from_enemy("newt"), Combatant.from_enemy("newt"), Combatant.from_enemy("newt")]))
	await process_frame
	check_fit(main.battle_ui, "boj s lesní skupinou")
	main.battle_ui.hide()
	var guards := [Combatant.from_enemy("mayor_guard"), Combatant.from_enemy("mayor_guard"), Combatant.from_enemy("goblin"), Combatant.from_enemy("mor_gazh")]
	main.battle_ui.start(Battle.new([hero2.c], guards))
	await process_frame
	main.battle_ui.choose_ability("water_jet_3")
	await process_frame
	check_fit(main.battle_ui, "boj se 4 nepřáteli, výběr cíle")
	var pops := ["crit", "crit_tag", "weak"]  # vyskakující čísla a štítky nad jedním cílem se nepřekrývají
	for k in pops.size():
		main.battle_ui._popup(guards[1], pops[k], 14, k, pops.size())
	main.battle_ui._popup(hero2.c, "slow_resist", 0, 0, 1)
	await create_timer(0.3).timeout
	check_fit(main.battle_ui, "boj: vyskakující čísla")
	main.battle_ui.hide()
	for key in ["TENSION_THREAT", "LOW_ENERGY", "AMBUSH"]:
		main.hud.show_message(tr(key))
		await process_frame
		check_fit(main.hud, "HUD: " + key)
	for id in ["potion_healing", "potion_energy", "glow_tonic", "mushroom_brew", "tanned_leather", "copper_wire"]:
		village.chest[id] = 99
		root.get_node("Inventory").add(id, 99, true)
	main.chest_ui.open()
	await sweep(main.chest_ui, "truhla")
	main.chest_ui.hide()
	village.reset()
	root.get_node("Hero").craft_sub = {}
	root.get_node("Hero").craft_perks = {}
	root.get_node("Hero").mine_perks = {}
	for pages in [main.ending.PAGES, main.ending.PAGES_2]:  # každá stránka obou závěrů
		main.ending.open(pages, pages == main.ending.PAGES)
		for p in pages.size():
			await sweep(main.ending, "konec kapitoly: " + pages[p])
			main.ending.next()
		main.ending.hide()

	# Dotykové ovládání: popisky kreslí draw_string do kruhu tlačítka
	var tfont := ThemeDB.fallback_font
	for k in ["TOUCH_OK", "TOUCH_BAG", "TOUCH_BACK"]:
		var tw := tfont.get_string_size(tr(k), HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
		if tw > main.touch.BTN_R * 2 - 2:
			failed = true
			print("FAIL dotykové tlačítko %s: široký %d px, místo %d px" % [k, tw, main.touch.BTN_R * 2 - 2])

	print("hotovo, %s" % ("texty se nevejdou" if failed else "vše se vejde"))
	quit(1 if failed else 0)
