extends SceneTree
## Test kořisti z krys, ocasů pro stráže a ranních událostí (bez okna): godot --headless --path . -s res://tests/test_events.gd

var failed := false
var main


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


func read_dialog() -> PackedStringArray:
	var out := PackedStringArray([main.dialog.text_label.text])
	while main.dialog.visible and main.dialog.choice_box.get_child_count() == 0:
		main.dialog.advance()
		if main.dialog.visible:
			out.append(main.dialog.text_label.text)
	return out


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	root.get_node("Quests").gates = false
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var rep = root.get_node("Reputation")
	var inv = root.get_node("Inventory")
	var hero = root.get_node("Hero")

	# Kořist
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var tails := 0
	var pelts := 0
	var meat := 0
	for i in 1000:
		var d := CombatData.roll_drops(["rat"], rng)
		tails += d.get("rat_tail", 0)
		pelts += d.get("rat_pelt", 0)
		meat += d.get("rat_meat", 0)
	check(tails > 450 and tails < 550 and pelts > 450 and pelts < 550 and meat > 350 and meat < 450, "krysa: ocas 50 %%, kožich 50 %%, maso 40 %% (%d, %d, %d)" % [tails, pelts, meat])
	check(CombatData.roll_drops(["big_rat", "big_rat"], rng).big_rat_tail == 2, "velká krysa vždy velký ocas")
	check(CombatData.roll_drops(["rat_mother"], rng).is_empty(), "Krysí matka nic")
	check(CombatData.roll_drops(["boar", "boar"], rng).boar_hide == 2 and ItemData.ITEMS.has("boar_hide"), "divočák vždy kančí kůži")
	check(not Shop.can_sell("rat_tail") and not Shop.can_sell("rat_pelt"), "ocasy a kožichy nejdou prodat")
	for id in ItemData.ITEMS:
		check(ItemData.icon(id) is Texture2D and ItemData.icon(id).get_width() <= 16, "ikona " + id)

	# Ocasy Grimovi (obchodník)
	for i in range(1, 6):
		root.get_node("Quests").state["q_s%d" % i] = {"status": "done", "progress": 1}
	inv.add("rat_tail", 3)
	main._on_player_interact(Vector2i(32, 6))
	var lines := read_dialog()
	check(lines[0].begins_with("Krysí ocasy?") and lines[1] == "Reputace u stráží +3", str(lines))
	check(rep.staff == 3 and inv.count("rat_tail") == 0, "stráže +1 za ocas")
	await process_frame
	await process_frame
	check(main.shop_ui.visible, "po ocasech se otevře obchod")
	main.shop_ui.hide()
	main.shop_ui.closed.emit()
	await process_frame
	check(not main.player.busy, "pak hra běží dál")

	# Ranní události
	rep.reset()
	check(rep.event_choices("ev_injured").size() == 2 and rep.event_choices("ev_injured")[1] == "EV_INJURED_GUARDS" and rep.event_choices("ev_injured")[0].contains("[Odolnost 11:"), "před Š1 odtáhnout (Odolnost) nebo zavolat stráže")
	hero.unlock("cure")
	check(rep.event_choices("ev_injured").size() == 3, "po Š1 i ošetřit kouzlem")
	hero.c.mana = 5
	var out: PackedStringArray = rep.event_choose("ev_injured", 0)
	check(rep.inmates == 3 and hero.c.mana == 3 and out[-1] == "Reputace u vězňů +3", "ošetřit: vězni +3, mana −2")
	hero.c.mana = 1
	check(rep.event_choose("ev_injured", 0)[0] == "EV_CANT" and rep.inmates == 3, "bez many nic")
	check(rep.event_choose("ev_short_norm", 0)[0] == "EV_CANT", "bez rudy nic")
	rep.event_choose("ev_rat", 0)
	check(inv.count("rat_tail") == 1 and inv.count("rat_meat") == 1 and rep.inmates == 5, "chycená krysa: ocas, maso a vězni +2")
	rep.event_choose("ev_bread", 2)
	check(rep.inmates == 2 and rep.staff == 2, "prozradit starce: jako donášení")
	var seen := {}
	rep.rng.seed = 5
	for i in 1000:
		var e: String = rep.roll_event()
		seen[e] = seen.get(e, 0) + 1
	check(seen.size() == rep.EVENTS.size() + 1, "padají všechny události i klidné ráno")

	# Událost po spánku v posteli
	rep.rng.seed = 1
	while true:  # najde seed, kdy událost padne
		var s: int = rep.rng.state
		if rep.roll_event() != "":
			rep.rng.state = s
			break
	main.Rest.sleep_in_bed(main)
	var ev_lines := read_dialog()
	check(main.dialog.visible and main.dialog.choice_box.get_child_count() >= 2 and main.player.busy, "ráno přijde událost s volbou: " + ev_lines[0])
	main.dialog.choose(1)
	await process_frame
	while main.dialog.visible:
		main.dialog.advance()
	await process_frame
	check(not main.player.busy, "po události hra běží dál")

	# Jirka a hlad: steak před spaním (od +20 za 4 zlaťáky, od +40 zdarma)
	var day = root.get_node("Day")
	rep.inmates = 20
	inv.gold = 4
	day.ate = false
	main.Talk.offer_steak(main)
	read_dialog()
	check(main.dialog.visible and main.dialog.choice_box.get_child_count() == 2, "Jirka nabídne steak")
	main.dialog.choose(0)
	await process_frame
	while main.dialog.visible:
		main.dialog.advance()
		await process_frame
	check(inv.gold == 0 and day.ate, "steak koupen za 4 a hrdina se najedl")
	day.ate = false
	rep.inmates = 19
	main.Talk.offer_steak(main)
	check(not main.dialog.visible, "pod +20 nic")
	rep.inmates = 20
	main.Talk.offer_steak(main)
	check(not main.dialog.visible, "bez zlaťáků nic")
	rep.inmates = 40
	main.Talk.offer_steak(main)
	read_dialog()
	check(main.dialog.visible, "od +40 zdarma i bez zlaťáků")
	main.dialog.choose(0)
	await process_frame
	while main.dialog.visible:
		main.dialog.advance()
		await process_frame
	check(day.ate and inv.gold == 0, "steak zdarma")

	# Jirka upozorní na jídlo u vchodu do dolů (vězni od +10, jednou za den)
	main.load_map("res://scenes/maps/prison.tscn", Vector2i(14, 10))
	await process_frame
	var mine_warp := Vector2i.ZERO
	for n in main.map.get_children():
		if n is Warp and n.target_map.ends_with("mine.tscn"):
			mine_warp = n.cell()
	rep.inmates = 9
	day.ate = false
	main.hunger_warned = 0
	day.norm_done = false
	day.entered_mine = false
	main._on_player_moved(mine_warp)
	check(not main.hud.message.text.contains("najíst"), "pod +10 bez upozornění")
	await process_frame
	main.load_map("res://scenes/maps/prison.tscn", Vector2i(14, 10))
	await process_frame
	rep.inmates = 10
	day.entered_mine = false
	main._on_player_moved(mine_warp)
	check(main.hud.message.text.contains("najíst") and main.map.name == "Prison", "[" + main.hud.message.text + "] " + str(main.map.name) + " " + "od +10 Jirka upozorní a do dolů zatím nepustí")
	main._on_player_moved(mine_warp)
	await process_frame
	await process_frame
	check(main.map.name == "Mine", "podruhé týž den projde")
	quit(1 if failed else 0)
