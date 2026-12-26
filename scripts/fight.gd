## Boj a kolaps: přepadení venku, boj s nepřítelem (kořist, zkušenosti, nová úroveň), kolaps z únavy nebo po prohře.

const KOSTEL := "res://scenes/maps/kostel.tscn"
const KOSTEL_CELL := Vector2i(5, 6)
const TRAP_DAMAGE := 15  ## o kolik životů méně má Krysí matka po pasti (alternativa úkolu 5)


## Přepadení v nebezpečné zóně. V noci je skupina o jednoho silnější.
static func ambush(main: Node, place: String) -> void:
	main.hud.show_message(main.tr("AMBUSH"))
	var group := CombatData.roll_group(main.map.area if main.map is MineArea else place, false, main.group_rng)
	if Day.clock >= Day.NIGHT:
		group.append(group[0])
	var before := Day.danger
	await start_battle(main, group[0], null, group.slice(1))
	Day.danger = before / 2 if main.last_outcome == "fled" else 0
	Day.changed.emit()


static func start_battle(main: Node, enemy_id: String, node: Enemy = null, extra: Array = []) -> void:
	main.player.busy = true
	var companions: Array = Array(node.companions) if node else extra
	var enemies := [Combatant.from_enemy(enemy_id)]
	if enemy_id == "rat_mother" and Quests.flag("q_dungeon", "trap"):
		enemies[0].hp = maxi(1, enemies[0].hp - TRAP_DAMAGE)  # podříznuté trámy (alternativa úkolu 5)
	for id in companions:
		enemies.append(Combatant.from_enemy(id))
	var battle := Battle.new([Hero.c], enemies, main.fixed_rng)
	Sound.music("boss" if enemy_id == "rat_mother" else "battle")
	main.battle_ui.start(battle)
	var outcome: String = await main.battle_ui.ended
	main.last_outcome = outcome
	Day.work(battle.spent)
	Gear.wear_battle(Hero.c)
	# Štola při útěku: ztráta člověka ještě před kolapsem, ten hru uloží.
	var deserter: String = main.Escape.lose(main) if enemy_id == "mor_gazh" and outcome != "won" and Quests.wants(main.Escape.QUEST) else ""
	match outcome:
		"won":
			Quests.report("defeat_" + enemy_id)
			if node:
				if Village.chapter == 2 and not main.map is MineArea:
					Village.chopped[Village.tree_key(node.cell(), main.map.scene_file_path)] = Day.day  # jako pokácený strom: do zítřka
				node.queue_free()  # po await už na node nesahat
			var loot := CombatData.roll_drops([enemy_id] + companions, Reputation.rng)
			var found := PackedStringArray()
			for item in loot:
				Inventory.add(item, loot[item], true)
				found.append("%s ×%d" % [main.tr(ItemData.ITEMS[item].name), loot[item]])
			if not found.is_empty():
				main.hud.show_message(main.tr("LOOT") % ", ".join(found))
			var known_before := Hero.known()
			Hero.add_xp(battle.xp_gain)
			if Hero.pending_points() > 0:
				main.level_up.open()
				await main.level_up.done
			var learned := PackedStringArray()
			for id in Hero.known():
				if not id in known_before:
					learned.append(main.tr(CombatData.ABILITIES[id].name))
			if not learned.is_empty():
				main.hud.show_message(main.tr("CHAR_LEARNED") % ", ".join(learned))
		"fled":
			if deserter != "":
				main.hud.show_message(deserter)
			if node:
				node.queue_free()  # skupina zmizí do dalšího vstupu do oblasti
		"lost", "asleep":
			collapse(main, true, false, enemy_id == "dark_hunter", deserter)
	main.map_music()  # po kolapsu ji load_map už nastavil, stejná skladba se nerestartuje
	if outcome == "won" and enemy_id == "mayor_guard":  # odhalení: starosta zmizí v mlze u přístroje (K2-M7)
		var mayor: Node = main.map.get_node_or_null("Starosta")
		if mayor:
			mayor.queue_free()
		main.notice(PackedStringArray(["EXPOSE_FLED_1", "EXPOSE_FLED_2"]))
		await main.dialog.finished
	if outcome in ["won", "fled"] and Hero.c.energy <= 0:
		collapse(main)
	main.player.busy = false


## Kolaps (energie 0) nebo prohra: hrdina usne, ráno má vše nejvýš do poloviny (docs: Energie, den a jídlo).
## robbed = prohra v boji, krysa ukradne polovinu nesené rudy. Z dolů a tunelu ho stráže odnesou do ubikace,
## takže stihne snídani (rozhodl uživatel 6. 12. 2026). Co se stalo, řekne main.dialog, ne jen krátká hláška.
static func collapse(main: Node, robbed := false, late := false, priest := false, extra := "") -> void:
	var before: Array = main._active_quests()
	Sound.sfx("collapse")
	var lines := PackedStringArray([main.tr("DAY_LATE" if late else "DAY_COLLAPSE")])
	var stolen := Inventory.count("ore") / 2
	if robbed and stolen > 0:
		Inventory.remove("ore", stolen)
		lines.append(main.tr("DAY_ROBBED") % stolen)
	var tithe: int = main.Mine.take_tithe()  # před spánkem, odvod platí jen v den těžby
	if tithe > 0:
		lines.append(main.tr("MINE_TITHE_TAKEN") % tithe)
	if extra != "":
		lines.append(extra)
	var carried: bool = main.map.has_meta("return_map") or (main.map is MineArea and Village.chapter == 1)  # z civilního dolu nikdo nenese
	if priest:  # po Temném lovci ho najde kněžka a donese do kostela (9.13)
		main.map.set_meta("return_map", KOSTEL)
		main.map.set_meta("return_cell", KOSTEL_CELL)
		carried = true
		lines.append(main.tr("HUNTER_CARRIED"))
	elif carried:
		lines.append(main.tr("DUNGEON_CARRIED" if main.map.has_meta("return_map") else "MINE_CARRIED"))
	var events := Day.sleep(false)
	if carried:
		main.load_map(main.map.get_meta("return_map", main.QUARTERS), main.map.get_meta("return_cell", main.QUARTERS_CELL), false)
	else:
		main.load_map(main.map.scene_file_path, main.player.cell, false)  # nový den: obnoví žíly a nepřátele
	lines.append(main.tr("DAY_COLLAPSE_WAKE") % Day.day)
	lines += events + main.Rest.morning_news(main)
	main.autosave_now()
	main.notice(lines)
	await main.dialog.finished
	await main._settle()
	await main.announce_quests(before)
