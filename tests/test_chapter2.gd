extends SceneTree
## Test kapitoly 2, přechod a jádro vesnice (bez okna): godot --headless --path . -s res://tests/test_chapter2.gd

var failed := false
var main


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


## Odklikne dialog a vrátí jeho řádky (volby nechá otevřené).
func read_dialog() -> PackedStringArray:
	var out := PackedStringArray([main.dialog.text_label.text])
	while main.dialog.visible and main.dialog.choice_box.get_child_count() == 0:
		main.dialog.advance()
		if main.dialog.visible:
			out.append(main.dialog.text_label.text)
	return out


func choices() -> PackedStringArray:
	var out := PackedStringArray()
	for b in main.dialog.choice_box.get_children():
		out.append(b.text)
	return out


func frames(n := 3) -> void:
	for i in n:
		await process_frame


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var village = root.get_node("Village")
	var rep = root.get_node("Reputation")
	var inv = root.get_node("Inventory")
	var hero = root.get_node("Hero")
	var day = root.get_node("Day")
	var q = root.get_node("Quests")

	# Začít kapitolou 2 z menu: připravený hrdina, příchod do vesnice
	main.new_chapter2()
	await frames()
	var lines := read_dialog()
	check(lines[0].begins_with("Cesta od Kamenné brány") and lines.size() >= 3, "příchod do Dolního Brodu: " + str(lines.size()))
	await frames()
	check(main.map.scene_file_path == village.VILLAGE and village.chapter == 2 and not main.player.busy, "hrdina stojí ve vesnici, kapitola 2")
	check(hero.level() == 10 and hero.known().size() == 5 and hero.pending_points() == 0, "připravený hrdina: úroveň 10, všech pět schopností, body rozdělené")
	check(main.hud.day_label.text.contains("Hlášení u starosty do dne %d" % village.report_by()), "HUD: hlášení místo normy: " + main.hud.day_label.text)
	check(day.norm_done and day.phase() == "village", "ve vesnici není norma")
	check(rep.mayor == 0 and rep.merchants == 0 and rep.staff == 60, "reputace vesnice od nuly, vězeňská zůstává")
	check(inv.count("package") == 0 and inv.count("seal_fragment") == 0, "úkolové věci z vězení nejsou")

	# Přechody vesnice: každé dveře vedou na průchozí políčko cílové mapy a odtud zpět dveřmi na jihu
	for m in ["vesnice", "hajovna", "radnice", "hostinec", "obchod", "kovarna"]:
		var scene: Node = load("res://scenes/maps/%s.tscn" % m).instantiate()
		var warps: Array = scene.get_children().filter(func(n): return n is Warp)
		var targets := []
		for w in warps:
			targets.append([w.target_map, w.target_cell])
		scene.free()
		for t in targets:
			main.load_map(t[0], t[1], false)
			check(not main.player.solid_at(t[1]), "%s -> %s %s: průchozí" % [m, t[0].get_file(), t[1]])
		check(m == "vesnice" or warps.size() == 1, m + ": jedny dveře")
	# Truhla v hájovně: uložit hadry, výroba a úkoly je počítají
	main.load_map("res://scenes/maps/hajovna.tscn", Vector2i(2, 3))
	var rag: int = inv.count("rag")
	main._on_player_interact(Vector2i(1, 3))
	check(main.chest_ui.visible and main.player.busy, "truhla se otevře")
	main.chest_ui._move("rag", true)
	check(inv.count("rag") == 0 and village.chest.get("rag", 0) == rag, "hadry v truhle (%d)" % rag)
	check(village.total("rag") == rag and root.get_node("Craft").have("rag") == rag, "výroba počítá i truhlu")
	main.chest_ui._unhandled_input(_key("ui_cancel"))
	await frames()
	check(not main.chest_ui.visible and not main.player.busy, "truhla se zavře")
	village.chest["ore"] = 99 * 40
	check(not village.store("rag", 0) and not village.store("potion_healing", 1), "plná truhla nebere další stoh")
	village.chest.erase("ore")

	# Starosta: hlášení, pak práce pro radnici (Střecha hájovny)
	main.load_map("res://scenes/maps/radnice.tscn", Vector2i(5, 3))
	main._on_player_interact(Vector2i(5, 2))
	await frames(1)
	read_dialog()  # pozdrav může mít víc stránek, volby přijdou na konci
	check(choices()[0] == "Ohlásit se" and choices().size() == 3, "starosta nabízí hlášení " + str(choices()))
	main.dialog.choose(0)
	lines = read_dialog()
	check(rep.mayor == 2 and not village.can_report(), "hlášení +2 u starosty: " + str(lines))
	await frames()
	main._on_player_interact(Vector2i(5, 2))
	await frames(1)
	read_dialog()  # pozdrav může mít víc stránek, volby přijdou na konci
	check(choices()[0] == "Práce pro radnici", "podruhé už hlášení nenabízí " + str(choices()))
	main.dialog.choose(0)
	await frames(1)
	lines = read_dialog()
	check(lines[0].contains("střecha teče") and q.status("q_k2_roof") == "active", "starosta zadá Střechu hájovny")
	await frames(8)
	if main.dialog.visible:  # oznámení nového úkolu
		read_dialog()
		await frames()
	inv.add("tanned_leather", 1, true)
	inv.add("rag", 1, true)
	main._on_player_interact(Vector2i(5, 2))
	await frames(1)
	read_dialog()  # pozdrav může mít víc stránek, volby přijdou na konci
	main.dialog.choose(0)
	await frames(1)
	lines = read_dialog()
	check(q.status("q_k2_roof") == "done" and rep.mayor == 12, "střecha odevzdána, +10 u starosty: " + str(lines))
	check(inv.count("rag") == 0 and village.chest.get("rag", 0) == rag + 1 - 4, "hadry nejdřív z batohu, zbytek z truhly")
	await frames()
	if main.dialog.visible:
		read_dialog()
	await frames()

	# Noci: prvních pět dní zdarma, pak 5 zl denně, bez peněz dluh a −1 denně, zameškané hlášení −2
	var start: int = day.day
	inv.gold = 100
	for i in village.TAX_FREE_DAYS:
		day.sleep(true)
	check(inv.gold == 100 and village.debt == 0, "prvních pět dní zdarma")
	check(rep.mayor == 12, "druhé okno hlášení ještě běží")
	day.sleep(true)  # konec dne 29: platba a konec okna bez hlášení
	check(inv.gold == 95, "pak 5 zlaťáků denně")
	check(rep.mayor == 12 - 2, "zameškané hlášení −2 (%d)" % rep.mayor)
	inv.gold = 2
	var m0: int = rep.mayor
	var news: PackedStringArray = day.sleep(true)
	check(village.debt == 5 and rep.mayor == m0 - 1 and inv.gold == 2, "bez peněz dluh 5 a −1 u starosty: " + str(news))
	inv.gold = 50
	village.reported = false
	lines = village.report()
	check(village.debt == 0 and inv.gold == 45, "při hlášení se dluh splatí")
	check(day.day == start + 7, "sedm nocí")

	# Uložení a načtení: kapitola, truhla, dluh
	village.debt = 3
	var path := "user://test_chapter2.json"
	check(main.save_game(path), "uložení")
	village.reset()
	check(main.load_game(path) and village.chapter == 2 and village.chest.get("rag", 0) == rag - 3 and village.debt == 3, "načtení kapitoly 2 s truhlou a dluhem")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

	# Obchod a zakázky ve vesnici
	var shop = load("res://scripts/shop.gd")
	check("tanned_leather" in shop.goods() and not "master_pickaxe" in shop.goods(), "obchod ve vesnici prodává suroviny")
	var orders = root.get_node("Orders")
	orders.last_end = {}
	check(orders.offered("NPC_SMITH") == "o8" and orders.offered("NPC_MERCHANT_NAME") == "", "kovář nabízí zakázku, vězeňský obchodník ne")
	village.trade_day = 0
	var m1: int = rep.merchants
	village.trade(45)
	village.trade(45)
	check(rep.merchants - m1 == 2, "obrat v obchodě: nejvýš +2 za den (%d)" % (rep.merchants - m1))

	# Konec kapitoly 1 nabízí přechod do kapitoly 2
	main.ending.open()
	for i in main.ending.PAGES.size():
		main.ending.next()
	check(main.ending.menu.get_child_count() == 3 and main.ending.menu.get_child(0).text == "Do kapitoly 2", "konec kapitoly: Do kapitoly 2 / Hrát dál / Ukončit")
	main.ending.hide()

	# Nová hra kapitolu 2 vypne
	main.new_game()
	await frames()
	check(village.chapter == 1 and village.chest.is_empty() and rep.mayor == 0, "nová hra začne ve vězení")
	print("hotovo")
	quit(1 if failed else 0)


func _key(action: String) -> InputEvent:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = true
	return e
