## Spánek a tábořiště: noc v posteli (ranní zprávy, události ze spoluvězni), přespání ve stanu, ranní sen a náznaky úkolů.

## Ranní sen (úkol, který začne sám) a náznaky zítřejších úkolů.
static func morning_news(main: Node) -> PackedStringArray:
	var out := PackedStringArray()
	for key in Quests.morning_starts():
		out.append(main.tr(key))
	for key in Quests.hints_for_tomorrow():
		out.append(main.tr(key))
	var who := Array(Quests.waiting()).map(func(id): return "%s (%s)" % [main.tr(main.quest_log.GIVERS[id]), main.tr(main.quest_log.PLACES[main.quest_log.GIVERS[id]])])
	if not who.is_empty():
		out.append(main.tr("MORNING_WANTS") % ", ".join(who))
	return out


static func sleep_in_bed(main: Node) -> void:
	if Village.chapter == 1:
		await main.Talk.offer_steak(main)
	var before: Array = main._active_quests()
	var events := Day.sleep(true)
	main.load_map(main.map.scene_file_path, main.player.cell, false)
	var news := events + morning_news(main)
	main.autosave_now()
	if news.is_empty():
		main.hud.show_message(main.tr("DAY_WAKE") % Day.day)
	else:  # co se v noci stalo, je okno k odkliknutí (rozhodl uživatel 6. 12. 2026)
		main.notice(PackedStringArray([main.tr("DAY_WAKE") % Day.day]) + news)
		await main.dialog.finished
		await main._settle()
	await main.announce_quests(before)
	var ev := Reputation.roll_event() if Village.chapter == 1 else ""  # ranní události ze spoluvězni
	if ev:
		main.player.busy = true  # uvolní _after_dialog
		main.dialog.portrait = null
		main.dialog.start("EV_INMATE", PackedStringArray(Reputation.EVENTS[ev].lines), Reputation.event_choices(ev))
		var i: int = await main.dialog.chosen
		main.dialog.start("EV_INMATE", Reputation.event_choose(ev, i))


## Nocleh mimo palisádu (K2-M7, 9.13): po zavření brány přespí hrdina u kameníka nebo bylinkářky za LODGE_GOLD jako v posteli.
## Vrátí true, když přespal (rozhovor končí).
const LODGE_GOLD := 3
const LODGE_HOSTS := ["NPC_STONEMASON", "NPC_HERBALIST"]


static func lodge(main: Node, npc: Npc) -> bool:
	if Village.chapter != 2 or not npc.speaker in LODGE_HOSTS or Day.clock < Day.NIGHT or Inventory.gold < LODGE_GOLD:
		return false
	main.dialog.start(npc.speaker, PackedStringArray(["LODGE_ASK"]), PackedStringArray([main.tr("LODGE_YES") % LODGE_GOLD, "LODGE_NO"]))
	if await main.dialog.chosen != 0:
		await main._settle()
		main.player.busy = true
		return false
	Inventory.gold -= LODGE_GOLD
	Inventory.changed.emit()
	await main._settle()
	await sleep_in_bed(main)
	return true


const CAMP_BUILD := 20  ## postavit stan: 20 minut a 1 energie, sbalit 10 minut (docs: dalsi-plany 9.15)
const CAMP_PACK := 10


## Tábořiště: se stanem se tu dá přespat, bez přepadení. Ráno se stan sbalí.
static func camp(main: Node) -> void:
	if Inventory.count("tent") == 0:
		main.hud.show_message(main.tr("CAMP_NO_TENT"))
		return
	main.player.busy = true
	var pct := roundi(Village.tent_rest() * 100)
	main.dialog.portrait = null
	main.dialog.start("", PackedStringArray([main.tr("CAMP_ASK") % pct]), PackedStringArray(["CAMP_SLEEP", "CAMP_LEAVE"]))
	if await main.dialog.chosen != 0:
		main.player.busy = false  # volba bez dalšího dialogu hráče sama neuvolní
		return
	var before: Array = main._active_quests()
	Hero.c.energy = maxi(0, Hero.c.energy - 1)
	Day.pass_time(CAMP_BUILD)
	var events := Day.sleep(false, Village.tent_rest())
	Day.pass_time(CAMP_PACK)
	main.load_map(main.map.scene_file_path, main.player.cell, false)
	main.autosave_now()
	main.notice(PackedStringArray([main.tr("CAMP_WOKE") % [Day.day, pct]]) + events + morning_news(main))
	await main.dialog.finished
	await main._settle()
	await main.announce_quests(before)
