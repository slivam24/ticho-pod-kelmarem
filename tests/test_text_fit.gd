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
	for c in node.find_children("*", "Control", true, false):
		if not (c is Label or c is Button) or not c.is_visible_in_tree() or in_scroll(c):
			continue
		var text: String = c.text
		if text.strip_edges() == "":
			continue
		var r: Rect2 = c.get_global_rect()
		var font: Font = c.get_theme_font("font")
		var fsize: int = c.get_theme_font_size("font_size")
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
func quests_choices(quests, id: String) -> PackedStringArray:
	quests.state[id] = {"status": "active", "progress": 0 if id == "q_dungeon" else quests.QUESTS[id].count}
	for it in ["rag", "ore", "rat_tail"]:  # místo v plném batohu
		root.get_node("Inventory").remove(it, root.get_node("Inventory").count(it))
	root.get_node("Inventory").add("package")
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
		if key.begins_with("END_"):  # závěr má vlastní obrazovku
			continue
		d.start("NPC_DORGAN", PackedStringArray([key]))
		for page in d.lines:
			d.text_label.text = page
			if d.text_label.get_line_count() > d.text_label.get_visible_line_count():
				fail("dialog", d.text_label, "%s: %d řádků" % [key, d.text_label.get_line_count()], page)
	# Volby v dialogu: nejdelší s kontrolou vlastnosti a šancí
	hero.points = {"cha": 10}  # šance 100 %
	for set in [quests_choices(quests, "q_dispute"), quests_choices(quests, "q_package"), quests_choices(quests, "q_dungeon"), quests_choices(quests, "q_trace"),
			load("res://scripts/field_events.gd").choices("fe_beg"), load("res://scripts/field_events.gd").choices("fe_lost"), root.get_node("Reputation").event_choices("ev_injured")]:
		if set.is_empty():
			failed = true
			print("FAIL volby: prázdná nabídka")
			continue
		d.start("NPC_DORGAN", PackedStringArray(["Q1_TITLE"]), set)
		d.advance()
		await process_frame
		check_fit(d, "volby " + set[0])
		d.choose(0)
	hero.points = {}
	d.hide()
	d.history.clear()

	# Inventář: popis každé věci a každého kusu vybavení
	main.inventory_ui.open()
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
	for screen in [[main.quest_log, "úkoly"], [main.dialog_log, "deník"]]:
		screen[0].open()
		await sweep(screen[0], screen[1])
		screen[0].hide()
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
	for st in ["lubor"] + root.get_node("Craft").STATIONS:  # každé pracoviště dílny
		main.workshop_ui.open(st)
		await sweep(main.workshop_ui, "dílna " + st)
		main.workshop_ui.hide()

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

	print("hotovo, %s" % ("texty se nevejdou" if failed else "vše se vejde"))
	quit(1 if failed else 0)
