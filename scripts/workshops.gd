## Dílny a učitelé řemesel: Luborova dílna (kapitola 1), pracoviště, kácení a učitelé ve vesnici (kapitola 2).

## Lubor: nová nabídka nebo odevzdání úkolu stopy V, potom (po normě) dílna s opravou a lekcí.
static func lubor(main: Node, npc: Npc) -> void:
	var id := Quests.pick(npc.quests, npc.speaker)
	if id != "" and Quests.status(id) != "done":
		var before: Array = main._active_quests()
		main.dialog.start(npc.speaker, Quests.talk(id, npc.speaker))
		await main.dialog.finished
		await main._settle()  # _after_dialog nejdřív uvolní hráče
		await main.announce_quests(before)
		if not is_instance_valid(npc):
			return
		main.player.busy = true
	main.workshop_ui.open()
	await main.workshop_ui.closed
	main.player.busy = false


## Pracoviště v dílně: jeho recepty, u pracovního stolu opravy a zakázky (docs: inventar-a-vyroba, Dílna a pracoviště).
static func open_station(main: Node, spot: Spot) -> void:
	if main.craft_next == spot.station:
		main.craft_next = ""
	if spot.station == "tree":
		await chop_tree(main, spot)
		return
	if spot.station == "well":
		main.Shaman.draw_water(main)
		return
	if spot.station == "camp":
		await main.Rest.camp(main)
		return
	main.player.busy = true
	if not await _open_for_work(main):
		main.player.busy = false
		return
	main.workshop_ui.open(spot.station)
	await main.workshop_ui.closed
	main.player.busy = false


## Kácení (kapitola 2): sekyra v batohu, 1 energie za strom, strom se obnoví další den, minihra na Sílu.
static func chop_tree(main: Node, spot: Spot) -> void:
	var key := Village.tree_key(spot.cell(), main.map.scene_file_path)
	var why := "CHOP_NO_AXE" if Inventory.count("copper_axe") == 0 else ("CHOP_DONE_TODAY" if not Village.can_chop(key) else ("MINE_NO_ENERGY" if Hero.c.energy < 1 else ""))
	if why != "":
		main.hud.show_message(main.tr(why))
		return
	main.player.busy = true
	var acc: float = await main.get_node("CraftGame").play("chop", Hero.wood_level(), 1.0, {}, "wood")
	main.player.busy = false
	if acc < 0.0:
		return
	Hero.c.energy -= 1
	Day.work(1)
	Village.chopped[key] = Day.day
	var wood := 1 + roundi(acc * 2.0)
	Inventory.add("wood", wood, true)
	var before := Hero.wood_level()
	Hero.wood_xp += wood
	main.hud.show_message(main.tr("CHOP_WOOD") % wood + ("  " + main.tr("CHOP_LEVEL") % Hero.wood_level() if Hero.wood_level() > before else ""))


## Učitel řemesla (kapitola 2, Village.TEACH): lekce a sada na stůl. True = rozhovor skončil nákupem.
static func teacher(main: Node, speaker: String) -> bool:
	var t: Array = Village.TEACH[speaker]
	var opts: Array[String] = []
	if not Hero.craft_sub.has(t[0]):
		opts.append("lesson")
	if t[1] != "" and not t[1] in Village.kits:
		opts.append("kit")
	if opts.is_empty():
		return false
	var labels := PackedStringArray()
	for o in opts:
		labels.append(main.tr("TEACH_LESSON") % [main.tr("CRAFT_SUB_" + t[0].to_upper()), Village.LESSON_PRICE] if o == "lesson" else main.tr("TEACH_KIT") % [main.tr("KIT_" + t[1].to_upper()), Village.KIT_PRICE])
	labels.append("TEACH_JUST_TALK")
	var who := speaker.trim_prefix("NPC_")
	main.dialog.start(speaker, PackedStringArray([who + "_OFFER"]), labels)
	var i: int = await main.dialog.chosen
	if i < 0 or i >= opts.size():
		await main._settle()
		main.player.busy = true
		return false
	var price: int = Village.LESSON_PRICE if opts[i] == "lesson" else Village.KIT_PRICE
	if Inventory.gold < price:
		main.dialog.start(speaker, PackedStringArray(["TEACH_NO_GOLD"]))
		return true
	Inventory.gold -= price
	Inventory.changed.emit()
	Sound.sfx("coin")
	if opts[i] == "lesson":
		Hero.craft_sub[t[0]] = 0
		main.dialog.start(speaker, PackedStringArray([main.tr("TEACH_LESSON_DONE") % main.tr("CRAFT_SUB_" + t[0].to_upper())]))
	else:
		Village.kits.append(t[1])
		Reputation.add("crafters", 1)
		main.dialog.start(speaker, PackedStringArray([who + "_KIT_DONE"]))
	return true


## Dílna v kapitole 2: zavřeno při záporné reputaci u výrobců. True = smí pracovat.
static func _open_for_work(main: Node) -> bool:
	if Village.fee_state(main.map.scene_file_path.get_file().get_basename()) == "closed":
		main.dialog.start("", PackedStringArray(["FEE_CLOSED"]))
		await main.dialog.finished
		return false
	return true
