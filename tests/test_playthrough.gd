extends SceneTree
## Robot projde celou kapitolu 1 od nové hry až po závěrečnou obrazovku (bez okna):
## godot --headless --path . -s res://tests/test_playthrough.gd   (jiný průběh: proměnná BOT_SEED=číslo)
## Hraje jako průměrný hráč: těží s chybou, každé ráno obejde postavy, odevzdá normu, spí v posteli.
## Vypíše, kolik herních dní co trvalo (podklad pro ladění čísel).
## Každý 5. den ráno uloží stav do user://bot/seedN_dayD.json. BOT_FROM=D načte ten stav a odehraje jen BOT_DAYS dní (výchozí 5),
## na konci uloží další stav. Všechny úseky souběžně: bash tests/bot_parallel.sh (uživatel 9. 12. 2026: rychlejší zpětná vazba).
## BOT=hunter: hraje lovce, který krysy vyhledává (ocasy pro reputaci). Bez něj hraje těžaře, který se bojům vyhýbá.

const MAX_DAYS := 150
const PRISON := "res://scenes/maps/prison.tscn"
const DIRS := [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
const TALK_TO := ["Valek", "Dorgan", "Jirka", "Hrubos", "Hanus", "Pistik", "Lubor"]
## Kdo stojí v interiéru (ostatní jsou na nádvoří).
const ROOMS := {"Valek": "kancelar", "Hanus": "ubikace", "Bed": "ubikace", "Mat": "ubikace", "Food": "jidelna", "Lubor": "dilna"}

var failed := false
var main
var rng := RandomNumberGenerator.new()
var ended := false
var stats := {"battles": 0, "lost": 0, "collapses": 0, "boss_tries": 0, "crafted": 0, "soups": 0}
const POINTS := ["mdr", "int", "odl"]  ## body za úrovně střídavě (uživatel 9. 12. 2026), shodně s test_balance
## S Bleskem (uživatel 9. 12. 2026): natěží normu + 60 % (19. 12. 2026, dřív 30 %: rychlejší těžba), pak loví krysy v oblasti 1, dokud nespotřebuje asi 75 % energie, zbytek dá do výroby.
const ORE_EXTRA := 1.6
const HUNT_UNTIL := 0.75
const CRAFT_SHARE := 0.2  ## kolik energie si robot nechá na výrobu (uživatel 9. 12. 2026: 20 %, aby došel k prstenům Moudrosti)
## Zbroj, kterou si robot šije, od nejlepší: první, která je lepší než nasazená a jde vyrobit.
const ARMOR := ["sturdy_vest", "leather_vest", "leather_helmet", "leather_gloves", "leather_boots"]
var milestones := {}
var boss_day := -9  ## den posledního pokusu o bosse; po prohře den pauza (uživatel 9. 12. 2026)
var bot_seed := 0
var pickaxes := ""  ## které krumpáče a kdy koupil
var from := 0  ## úsek: den, odkud robot začíná (BOT_FROM)
const SNAP_DIR := "user://bot"


## Podrobný log (BOT_LOG=1) do logs/<robot>_seed<N>.txt: každá změna stavu hry (mapa, den, věci a zlato, úkoly, výbava, boje)
## s časem, místem, energií a zdravím, k tomu rozhodnutí robota (log_line). Na konci vypíše nesplněné úkoly a co jim chybí.
var log_file: FileAccess
var log_seen := {}


func log_open() -> void:
	if not OS.has_environment("BOT_LOG"):
		return
	var dir := ProjectSettings.globalize_path("res://logs")
	DirAccess.make_dir_recursive_absolute(dir)
	FileAccess.open(dir + "/.gdignore", FileAccess.WRITE)  # editor složku nenačítá
	var name: String = get_script().resource_path.get_file().get_basename().replace("test_", "")
	log_file = FileAccess.open("%s/%s_seed%d%s.txt" % [dir, name, bot_seed, "_od%d" % from if from > 0 else ""], FileAccess.WRITE)
	for a in ["Inventory", "Quests", "Gear", "Day"]:
		root.get_node(a).changed.connect(log_state)
	main.battle_ui.ended.connect(func(outcome): log_line("boj s %s: %s" % [", ".join(main.battle_ui.battle.fighters.filter(func(f): return f.side == 1).map(func(f): return TranslationServer.translate(f.name_key))), outcome]))
	log_state()


func log_line(what: String) -> void:
	if log_file:
		var c: Combatant = hero().c
		log_file.store_line("  %s%s: %s  [energie %d, zdraví %d/%d, zlato %d]" % [day().time_text() + " " if root.get_node("Village").chapter == 2 else "", main.map.name if main.map else "-", what, c.energy, c.hp, c.max_hp, inv().gold])
		log_file.flush()  # když se běh zasekne, je v logu vidět kde


## Zapíše, co se od minula změnilo.
func log_state() -> void:
	if not log_file or not main.map:
		return
	if day().day != log_seen.get("day"):
		log_file.store_line("=== den %d ===" % day().day)
		log_file.flush()
	if main.map.name != log_seen.get("map"):
		log_line("příchod")
	var items: Dictionary = inv().items.duplicate()
	items["zlato"] = inv().gold
	var old: Dictionary = log_seen.get("items", {})
	var diff := PackedStringArray()
	for k in items.merged(old):
		var d: int = int(items.get(k, 0)) - int(old.get(k, 0))
		if d != 0:
			diff.append("%+d %s" % [d, k])
	if not diff.is_empty():
		log_line(("batoh na začátku: " if old.is_empty() else "věci ") + ", ".join(diff))
	var quests := {}
	for id in q().state:
		quests[id] = "%s %d/%d" % [q().status(id), q().state[id].progress, q().QUESTS[id].get("count", 0)]
		if quests[id] != log_seen.get("quests", {}).get(id):
			log_line("úkol %s: %s" % [id, quests[id]])
	var gear := {}
	for p in root.get_node("Gear").owned:
		gear[p.uid] = [p.id, p.dur, p.max]
		var was = log_seen.get("gear", {}).get(p.uid)
		if was == null or p.dur > was[1]:  # nový kus nebo oprava (opotřebení v boji ne)
			log_line("výbava %s %d/%d%s" % [p.id, p.dur, p.max, "" if was == null else " (z %d)" % was[1]])
	for uid in log_seen.get("gear", {}):
		if not gear.has(uid):
			log_line("výbava pryč: %s" % log_seen.gear[uid][0])
	log_seen = {"day": day().day, "map": main.map.name, "items": items, "quests": quests, "gear": gear}


## Úkoly, které tento robot hraje (kapitola 1, bez kapitoly 2 a šamanské cesty v ní).
func my_quests() -> Array:
	return q().QUESTS.keys().filter(func(id): return not (id.begins_with("q_k2_") or id.begins_with("q_e_") or id.begins_with("q_d") and id != "q_dispute" and id != "q_dungeon"))


## Nesplněné úkoly a co jim chybí (vždy na výstup, s BOT_LOG i do logu).
func report_unfinished() -> void:
	for id in my_quests():
		var s: String = q().status(id)
		if s == "done":
			continue
		var why := PackedStringArray()
		if s == "new":
			why.append("nezadán, chybí " + (", ".join(q().gate_missing(id)) if not q().gate_missing(id).is_empty() else "jen rozhovor"))
		else:
			why.append("rozdělaný %d/%d" % [q().state[id].progress, q().QUESTS[id].get("count", 0)])
			var c: Dictionary = q().QUESTS[id].get("consume", {})
			for item in c:
				if inv().count(item) < c[item]:
					why.append("%s %d/%d" % [item, inv().count(item), c[item]])
		var line := "INFO nesplněno %s: %s" % [id, "; ".join(why)]
		print(line)
		if log_file:
			log_file.store_line(line)


## Úseky ukládají do bot/next, aby nepřepsaly stav, který jiný úsek právě čte (bot_parallel.sh je pak přesune).
func snap_path(d: int, write := false) -> String:
	return "%s%s/seed%d_day%d.json" % [SNAP_DIR, "/next" if write and from > 0 else "", bot_seed, d]


## Stav hry (uložení hry) a k němu stav robota (počítadla do hlášení).
func save_snapshot() -> void:
	save_state(snap_path(day().day, true), {"boss_day": boss_day})


## Uloží hru a vedle ní (.bot) počítadla robota; extra = další stav robota (sdílí s robotem kapitoly 2).
func save_state(path: String, extra := {}) -> void:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	if main.SaveGame.write(main, path):
		var f := FileAccess.open(path + ".bot", FileAccess.WRITE)
		f.store_string(JSON.stringify({"stats": stats, "milestones": milestones}.merged(extra)))


## Celý běh smaže stavy svého semínka z minula: jinak by zůstaly dny za koncem kapitoly z delšího staršího běhu.
func clear_snapshots() -> void:
	for f in DirAccess.get_files_at(SNAP_DIR):
		if f.begins_with("seed%d_day" % bot_seed):
			DirAccess.remove_absolute(SNAP_DIR + "/" + f)


func load_snapshot(d: int) -> bool:
	var bot = load_state(snap_path(d))
	if bot == null:
		return false
	boss_day = int(bot.get("boss_day", -9))
	return true


## Načte hru a počítadla robota. Vrátí stav robota (slovník), null když hra nejde načíst.
func load_state(path: String) -> Variant:
	if not main.SaveGame.read(main, path):
		return null
	var bot = JSON.parse_string(FileAccess.get_file_as_string(path + ".bot"))
	if not bot is Dictionary:
		return {}
	for k in bot.stats:
		stats[k] = int(bot.stats[k])
	milestones = bot.milestones
	return bot


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


func q():
	return root.get_node("Quests")


func hero():
	return root.get_node("Hero")


func day():
	return root.get_node("Day")


func rep():
	return root.get_node("Reputation")


func inv():
	return root.get_node("Inventory")


func node(n: String) -> Node:
	var x = main.map.get_node_or_null(n)
	return x if x and x.visible else null  # postava podle rozvrhu jinde


## Obslouží vše, co hra zrovna chce (dialog, volba, těžba, boj, nová úroveň, obchod, závěr).
func settle() -> void:
	var guard := 0
	while guard < 20000:
		guard += 1
		if log_file and main.map and main.map.name != log_seen.get("map"):
			log_state()
		if main.level_up.visible:
			var given: int = hero().points.values().reduce(func(a, b): return a + b, 0)
			main.level_up.choose(POINTS[given % POINTS.size()])
		elif main.dialog.visible:
			if main.dialog.choice_box.get_child_count() > 0:
				main.dialog.choose(pick_choice())
			else:
				main.dialog.advance()
		elif main.mining_ui.visible and main.mining_ui.is_processing():
			var g: Mining = main.mining_ui.game
			main.mining_ui.strike_at(clampf(g.center + rng.randfn(0.0, g.zone * 0.6), 0.0, 1.0))
		elif main.battle_ui.visible and main.battle_ui.menu.get_child_count() > 0:
			battle_move(main.battle_ui)
		elif main.get_node("CraftGame").visible and main.get_node("CraftGame").is_processing():  # kácení (kapitola 2): průměrná přesnost
			main.get_node("CraftGame")._end(rng.randf_range(0.5, 0.95))
		elif main.shop_ui.visible:
			shop(main.shop_ui)
		elif main.workshop_ui.visible:
			workshop(main.workshop_ui)
		elif main.ending.visible:
			ended = true
			main.ending.keep_playing()
		elif not main.player.busy:
			return
		await process_frame
	check(false, "hra se zasekla (den %d, dialog %s, mapa %s, buňka %s, aktivní %s)" % [day().day, main.dialog.visible, main.map.name, main.player.cell, root.get_node("Orders").active])


## Volba v dialogu: první (Rozepře: nahlásit strážím, nejrychlejší cesta k propuštění). Robot kapitoly 2 ji přepíše.
func pick_choice() -> int:
	return 0


func battle_move(ui) -> void:
	var b: Battle = ui.battle
	var h: Combatant = b.current()
	if h.side != 0 or b.outcome != "":
		return
	var foes := b.foes(h)
	if h.hp < h.max_hp * 0.4 and b.can_use(h, "cure") and "cure" in h.abilities:
		ui.choose_ability("cure")
	elif h.hp < h.max_hp * 0.4 and inv().count("potion_healing") > 0:
		ui.choose_item("potion_healing")
	elif foes.size() > 1 and "thunderstorm" in h.abilities and b.can_use(h, "thunderstorm"):
		ui.choose_ability("thunderstorm")
	elif "lightning_bolt" in h.abilities and b.can_use(h, "lightning_bolt"):
		ui._act(b.use("lightning_bolt", foes[foes.size() - 1]), "magic")
	elif "meditate" in h.abilities and h.mana < 2 and b.can_use(h, "meditate") and h.energy > 4:
		ui.choose_ability("meditate")
	elif b.can_use(h, "strike"):
		ui._act(b.use("strike", foes[foes.size() - 1]), "magic")
	elif inv().count("potion_energy") > 0:
		ui.choose_item("potion_energy")
	else:
		ui.flee()


## Obchod: odevzdá normu, přebytek rudy prodá, za zlaťáky lepší krumpáč (lektvary nekupuje).
func shop(ui) -> void:
	if not ui.black:
		ui.deliver()
		var extra: int = Shop.sellable(inv(), "ore", day().reserved() + (6 if hero().craft_level() >= 2 else 0))  # 6 rud = 2 cihly = 4 dráty = 1 prsten, nad normu
		if extra > 0:
			ui.sell("ore", extra)
		var rags: int = 4 if q().wants("q_v1") else (1 if q().wants("q_v3") else 0)  # hadry na Luborovu čapku (V1) a její opravu (V3): nepovedený pokus je spotřebuje
		while inv().count("rag") < rags and inv().gold >= Shop.buy_price("rag", rep().staff):
			ui.buy("rag")
		# lektvary nekupuje, zlaťáky dá na lepší krumpáč (uživatel 9. 12. 2026: bosse porazí i bez lektvarů, lektvary mu braly všechno zlato)
		var gear = root.get_node("Gear")
		var tool: Dictionary = gear.piece(gear.equipped.get("tool", -1))
		var now: int = ItemData.ITEMS[tool.id].get("mining", 0) if not tool.is_empty() and tool.dur != 0 else 0
		for id in ["master_pickaxe", "sturdy_pickaxe"]:
			if ItemData.ITEMS[id].mining > now and inv().gold >= Shop.buy_price(id, rep().staff) + trace_reserve():
				ui.buy(id)
				gear.equip(gear.bag().filter(func(p): return p.id == id).back().uid)
				pickaxes += "%s den %d " % [id, day().day]
				break
	ui.hide()
	ui.closed.emit()


## Šetří na Stopu, když chybí reputace u vězňů: Dorgan ji pak nabídne za zlaťáky (při rozhovoru se zaplatí sama).
func trace_reserve() -> int:
	var alt: Dictionary = q().QUESTS["q_trace"].gate.gold_alt
	var missing: PackedStringArray = q().gate_missing("q_trace")
	return alt.cost if q().status("q_trace") == "new" and "inmates" in missing and Array(missing).all(func(m): return m in alt.waive or m == "mining") else 0  # od dne 12 šetří dopředu: těžba přijde sama, pak by nebylo z čeho (dřív by šetření brzdilo lekce)


## Dílna u Lubora: lekce, dokud robot nemá Výrobu 3 (rychlý start Výroby), pak zavřít.
func workshop(ui) -> void:
	if hero().craft_level() < 3 and ui.lesson_missing() == "" and inv().gold >= trace_reserve() + 1:
		ui.lesson()
	ui.hide()
	ui.closed.emit()


## Dojde na políčko vedle cíle (nebo na cíl, když adjacent = false). Vrátí false, když cesta není.
func go(target: Vector2i, adjacent := true) -> bool:
	var m = main.map
	for i in 5:  # po boji cestou (útěk, krysa stojí dál) naplánuje znovu
		if await _go_once(target, adjacent):
			return true
		if main.map != m:
			return false
	return false


func _go_once(target: Vector2i, adjacent: bool) -> bool:
	# nejdřív cesta mimo dosah krys, až když není, tak přes ně
	return await _walk(target, adjacent, false) or await _walk(target, adjacent, true)


func _walk(target: Vector2i, adjacent: bool, through_enemies: bool) -> bool:
	var p = main.player
	var start: Vector2i = p.cell
	var prev := {start: start}
	var todo: Array[Vector2i] = [start]
	var goal = null
	while not todo.is_empty():
		var c: Vector2i = todo.pop_front()
		if (adjacent and c in DIRS.map(func(d): return target + d)) or (not adjacent and c == target):
			goal = c
			break
		for d in DIRS:
			var n: Vector2i = c + d
			if not prev.has(n) and ((p.can_walk(n) and (through_enemies or not near_enemy(n))) or (through_enemies and enemy_at(n)) or (not adjacent and n == target)):
				prev[n] = c
				todo.append(n)
	if goal == null:
		return false
	var path: Array[Vector2i] = []
	var c: Vector2i = goal
	while c != start:
		path.push_front(c)
		c = prev[c]
	var map_before = main.map
	for step in path:
		if enemy_at(step):
			return false
		p.facing = step - p.cell
		p.place(step)
		main._on_player_moved(step)
		if main.player.busy:
			stats.battles += 1
			await settle()
			return false  # znovu naplánovat
		await process_frame  # přechod mapy je odložený
		if main.map != map_before or p.cell != step:
			return false  # boj skončil kolapsem nebo přechod na jinou mapu
	p.facing = target - p.cell
	return true


func interact(n: Node) -> void:
	if is_instance_valid(n) and await go(n.cell()) and is_instance_valid(n):  # cestou může přijít přepadení nebo kolaps a mapa se načte znovu
		main._on_player_interact(n.cell())
		await settle()


## Dojde na mapu, kde stojí postava nebo místo n (přes nádvoří), a obslouží ho.
func visit(n: String) -> void:
	var target: String = "res://scenes/maps/%s.tscn" % ROOMS[n] if ROOMS.has(n) else PRISON
	if n == "Jirka" and not day().norm_done:
		target = "res://scenes/maps/jidelna.tscn"  # ráno sedí v jídelně
	if main.map.scene_file_path != target:
		await to_yard()
		if target != PRISON and not await warp_to(target):
			check(false, "cesta k %s (den %d, %s %s)" % [n, day().day, main.map.name, main.player.cell])
			return
	await interact(node(n))


## Zpět na nádvoří z interiéru, dungeonu nebo dolů (oblast po oblasti).
func to_yard() -> void:
	for i in 5:
		if main.map.scene_file_path == PRISON:
			return
		var back: String = "res://scenes/maps/mine%s.tscn" % ("" if main.map.name == "Mine2" else "2") if main.map.name in ["Mine2", "Mine3"] else PRISON
		var from = main.map
		if not await warp_to(back):
			if main.map != from:
				continue  # cestou kolaps nebo jiný přesun (k posteli), zkusí to odtud
			check(false, "návrat z %s %s, den %d" % [main.map.name, main.player.cell, day().day])
			return


func warp_to(target_map: String) -> bool:
	for n in main.map.get_children():
		if n is Warp and n.target_map == target_map and hero().mining_level() >= n.min_mining_level:
			await go(n.cell(), false)
			await process_frame
			return main.map.scene_file_path == target_map
	return false


func note(key: String) -> void:
	if not milestones.has(key):
		milestones[key] = "den %d, úroveň %d, stráže %+d, vězni %+d" % [day().day, hero().level(), rep().staff, rep().inmates]


func update_loadout() -> void:
	var h = hero()
	if "thunderstorm" in h.known() and not "thunderstorm" in h.c.abilities:
		h.c.abilities.erase("meditate")
		h.toggle_loadout("thunderstorm")


## Lovec (BOT=hunter): než začne těžit, vyhledá krysy v oblasti a porazí je kvůli ocasům.
func hunt() -> void:
	for i in 12:
		if hero().c.energy < 8 or hero().c.hp < hero().c.max_hp * 0.5:
			return
		var foes: Array = main.map.get_children().filter(func(n): return n is Enemy and not n.is_queued_for_deletion() and not n.quest_id)
		if foes.is_empty():
			return
		var m = main.map
		await go(foes[0].cell())
		if main.map != m:
			return
		await settle()


## Předměty z úkolů a šamanské stopy v oblasti (Hřmotný kámen jen večer, ten řeší evening).
func grab() -> void:
	for n in main.map.get_children():
		if not is_instance_valid(n):
			continue  # kolaps během sběru vyměnil mapu
		if n is Pickup or (n is ShamanSpot and n.kind != "thunder"):
			await interact(n)


func mine_day() -> void:
	var today: int = day().day
	await to_yard()
	if not await warp_to("res://scenes/maps/mine.tscn"):
		check(false, "cesta do dolů (den %d, %s %s)" % [day().day, main.map.name, main.player.cell])
		return
	await grab()
	while (main.map.name != "Mine2" or "thunderstorm" in hero().known()) and await warp_to("res://scenes/maps/mine%d.tscn" % (2 if main.map.name == "Mine" else 3)):  # oblast 3 bez Bouře je pro průměrného hráče příliš těžká
		await grab()
	if q().wants("q_trace") and main.map.name == "Mine2" and await warp_to("res://scenes/maps/mine3.tscn"):  # pečeť (Stopa) leží u vstupu do oblasti 3: jen pro ni a zpátky těžit do oblasti 2
		await grab()
		log_line("oblast 3 pro pečeť, %s" % ("má ji" if not q().wants("q_trace") else "nemá"))
		if day().day == today:
			await warp_to("res://scenes/maps/mine2.tscn")
	var hunter := has_bolt()
	var ore_start: int = inv().count("ore")
	for i in 20:
		if hero().c.energy < 4 + (end_reserve() if hunter else craft_budget()):  # něco nechá na krysy a na výrobu
			break
		if hunter and inv().count("ore") - ore_start >= ceili(day().norm * ORE_EXTRA):
			break
		var veins: Array = main.map.get_children().filter(func(n): return n is Vein and not n.is_queued_for_deletion())
		if veins.is_empty():
			break
		await interact(veins[0])
		if day().day != today:  # kolaps: probudí se na místě, nový den
			stats.collapses += 1
			return
	await to_yard()
	if hunter and hero().c.energy > end_reserve() + 2:
		await hunt_area1()


func has_bolt() -> bool:
	return "lightning_bolt" in hero().known()


## Energie, která po lovu zůstane na výrobu (asi 25 % maxima).
func end_reserve() -> int:
	return ceili(hero().c.max_energy * (1.0 - HUNT_UNTIL))


## Lov v oblasti 1: krysy dávají zkušenosti a kožichy. Po vyčištění oblasti ji robot jednou opustí a vrátí se (krysy se rozmístí znovu).
func hunt_area1() -> void:
	for entry in 2:
		if not await warp_to("res://scenes/maps/mine.tscn"):
			return
		var today: int = day().day
		for i in 12:
			if hero().c.energy <= end_reserve() + 2 or hero().c.hp < hero().c.max_hp * 0.5:
				break
			var foes: Array = main.map.get_children().filter(func(n): return n is Enemy and not n.is_queued_for_deletion() and not n.quest_id)
			if foes.is_empty():
				break
			var m = main.map
			await go(foes[0].cell())
			if main.map != m:
				break
			await settle()
		if day().day != today:
			stats.collapses += 1
			return
		await to_yard()
		if hero().c.energy <= end_reserve() + 2 or hero().c.hp < hero().c.max_hp * 0.5:
			return


## Kolik kroků výroby: bez Blesku 20 % energie, s Bleskem všechno, co zbude po lovu (výroba sama nezačne na posledním bodu).
func craft_budget(all_left := false) -> int:
	return hero().c.energy if all_left and has_bolt() else ceili(hero().c.max_energy * CRAFT_SHARE)


## Kus zbroje je lepší než nasazený ve stejném slotu a v batohu ho robot ještě nemá.
func wants(id: String) -> bool:
	var gear = root.get_node("Gear")
	var slot: String = ItemData.ITEMS[id].slot
	var worn: Dictionary = gear.piece(gear.equipped.get(slot, -1))
	var now: int = ItemData.ITEMS[worn.id].get("def", 0) if not worn.is_empty() and worn.dur != 0 else 0
	return ItemData.ITEMS[id].def > now and not gear.bag().any(func(p): return p.id == id)


## Nasazený kus pod polovinou odolnosti, který jde opravit u stolu a na který je materiál (-1 = žádný).
func worn_out() -> int:
	var gear = root.get_node("Gear")
	for slot in gear.equipped:
		var p: Dictionary = gear.piece(gear.equipped[slot])
		var info: Array = root.get_node("Craft").repair_info(p.id)
		if p.max > 0 and p.dur < p.max / 2 and not info.is_empty() and inv().count(info[0]) > 0:
			return p.uid
	return -1


## Co vyrobit: polévka do zásoby, pak zbroj, kůže, a když kůže nejsou, cihly, drát a prsteny Odolnosti (uživatel 9. 12. 2026).
func next_craft() -> String:
	var cr = root.get_node("Craft")
	# úkoly stopy V u Lubora: čepice z darovaných hadrů, oprava čepice, rukavice, prsten Výdrže (cihla jde přes tavení níž)
	if q().status("q_supports") == "active" and inv().count("copper_brick") < 3 and cr.missing("smelt") == "":
		return "smelt"  # příběh má přednost: Podpěry pro štolu chtějí 3 cihly
	if q().wants("q_v1") and cr.missing("cloth_cap") == "":
		return "cloth_cap"
	if q().wants("q_v3") and inv().count("rag") > 0:
		return "repair_cap"
	if worn_out() != -1:
		return "repair"
	if q().wants("q_v4") and cr.missing("leather_gloves") == "":
		return "leather_gloves"
	if q().wants("q_v5") and cr.missing("ring_endurance") == "":
		return "ring_endurance"
	if inv().count("mushroom_soup") < 2 and cr.missing("mushroom_soup") == "":
		return "mushroom_soup"
	for id in ARMOR:
		if wants(id) and cr.missing(id) == "":
			return id
	if inv().count("rat_pelt") > 0 and cr.missing("tan") == "":
		return "tan"
	var free: bool = root.get_node("Gear").equipped.keys().filter(func(k): return k.begins_with("ring")).size() < 5
	# prsteny Moudrosti na poškození kouzel (uživatel 9. 12. 2026): do volného slotu, nebo místo prstenu Odolnosti či rozbitého
	if cr.missing("ring_mdr") == "" and (free or weaker_ring() != ""):
		return "ring_mdr"
	if free and cr.missing("ring_odl") == "":
		return "ring_odl"
	var keep := 3 if q().status("q_supports") == "active" else 0  # Podpěry pro štolu chtějí 3 cihly
	if inv().count("copper_brick") > keep and cr.missing("draw") == "":
		return "draw"
	if cr.missing("smelt") == "":
		return "smelt"
	return ""


## Slot s prstenem, který robot vymění za prsten Moudrosti: rozbitý, nebo jiný než Moudrosti a Výdrže ("" = žádný).
func weaker_ring() -> String:
	var gear = root.get_node("Gear")
	for r in gear.RINGS:
		var p: Dictionary = gear.piece(gear.equipped.get(r, -1))
		if not p.is_empty() and (p.dur == 0 or not p.id in ["ring_mdr", "ring_endurance"]):
			return r
	return ""


## Večerní výroba za energii, kterou si robot nechal (průměrná přesnost minihry), nový kus hned nasadí.
func craft_evening(all_left := false) -> void:
	var cr = root.get_node("Craft")
	for i in craft_budget(all_left):
		var id := next_craft()
		if id == "":
			return
		var acc := rng.randf_range(0.5, 0.95)
		if id in ["repair_cap", "repair"]:
			var cap: Array = root.get_node("Gear").owned.filter(func(p): return p.id == "cloth_cap" and p.dur < p.max)
			cap.sort_custom(func(a, b): return a.dur < b.dur)  # Luborova čapka je rozbitá (0), vlastní jen ošoupaná
			var uid: int = worn_out() if id == "repair" else (cap[0].uid if cap.size() > 0 else -1)
			var pc: Dictionary = root.get_node("Gear").piece(uid) if uid != -1 else {}
			log_line("dílna: %s %s, přesnost %d %%" % [id, "%s %d/%d" % [pc.id, pc.dur, pc.max] if pc else "-", roundi(acc * 100)])
			if uid == -1 or not cr.repair(uid, acc):
				return
			stats.crafted += 1
			continue
		log_line("dílna: %s, přesnost %d %%" % [id, roundi(acc * 100)])
		var res: Dictionary = cr.finish(id, acc, cr.batch_max(id))
		if res.is_empty():
			return
		stats.crafted += 1
		for uid in res.get("pieces", []):
			var gear = root.get_node("Gear")
			if not gear.equip(uid) and gear.piece(uid).id == "ring_mdr" and weaker_ring() != "":
				gear.unequip(weaker_ring())
				gear.equip(uid)


func dungeon() -> void:
	stats.boss_tries += 1
	boss_day = day().day
	await visit("Tunnel")
	await process_frame
	if main.map.name != "Dungeon":
		check(false, "tunel se neotevřel")
		return
	var mother = node("RatMother")
	if mother:
		var c: Combatant = hero().c
		if log_file:
			log_line("boss den %d: hp %d/%d, mana %d, energie %d, lektvary %d/%d, zlato %d, schopnosti %s" % [day().day, c.hp, c.max_hp, c.mana, c.energy, inv().count("potion_healing"), inv().count("potion_energy"), inv().gold, c.abilities])
		await go(mother.cell())
		await settle()
	if main.map.name == "Dungeon":
		await to_yard()


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	bot_seed = int(OS.get_environment("BOT_SEED")) if OS.has_environment("BOT_SEED") else 0  # jiný průběh: BOT_SEED=5
	from = int(OS.get_environment("BOT_FROM")) if OS.has_environment("BOT_FROM") else 0
	var stop := from + (int(OS.get_environment("BOT_DAYS")) if OS.has_environment("BOT_DAYS") else 5) if from > 0 else MAX_DAYS + 1
	rng.seed = 1 + bot_seed + 1000 * from  # úsek: jiná, ale pevná náhoda
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.field_events = true  # náhodné události v dolech a na nádvoří (volí první možnost)
	await process_frame
	main.battle_ui.delay = 0.0
	main.mining_ui.delay = 0.0
	for a in ["Quests", "Reputation", "Day", "Craft", "Gear", "Inventory"]:
		var n = root.get_node(a)
		if "rng" in n:
			n.rng.seed = 2 + bot_seed
	main.fixed_rng = RandomNumberGenerator.new()  # boje a těžba: stejný běh pokaždé
	main.fixed_rng.seed = 3 + bot_seed
	main.group_rng.seed = 4 + bot_seed
	if from == 0:
		clear_snapshots()
	log_open()
	if from > 0:
		await settle()
		if not load_snapshot(from):
			check(false, "chybí uložený stav %s (nejdřív celý běh)" % snap_path(from))
			quit(1)
			return
		await process_frame
	var last_day := 0
	while day().day <= MAX_DAYS and not ended:
		if day().day == last_day:
			check(false, "den %d se nepohnul (%s %s)" % [day().day, main.map.name, main.player.cell])
			break
		last_day = day().day
		if day().day % 5 == 0:  # průběžné hlášení
			var ch1: Array = my_quests()
			var done: int = ch1.filter(func(id): return q().status(id) == "done").size()
			if day().day != from:
				save_snapshot()
			print("INFO den %d: úroveň %d, těžba %d, výroba %d (kroků %d, polévek %d, Obrana %d, Odolnost %+d, Moudrost %+d), úkoly %d/%d, zlato %d, ruda %d, stráže %+d, vězni %+d, souboje %d, kolapsy %d, bossové %d" % [day().day, hero().level(), hero().mining_level(), hero().craft_level(), stats.crafted, stats.soups, hero().c.defense, hero().mod("odl"), hero().mod("mdr"), done, ch1.size(), inv().gold, inv().count("ore"), rep().staff, rep().inmates, stats.battles, stats.collapses, stats.boss_tries])
		if day().day >= stop:
			break
		update_loadout()
		await visit("Food")
		if not q().wants("q_s3"):  # meditace jen jednou denně, příběh Š3 je až večer
			await visit("Mat")
		if day().can_snack() and inv().count("mushroom_soup") > 0:  # druhé jídlo: vlastní houbová polévka
			inv().use("mushroom_soup", hero().c)
			stats.soups += 1
		for n in TALK_TO:
			if n == "Pistik" and q().status("q_package") == "done":
				continue  # černý trh: každá návštěva je riziko u stráží, robot rudu prodává obchodníkovi
			if n == "Lubor" and day().day < 2:
				continue  # dílna se otevírá až po prvním dni
			await visit(n)
			if ended:
				break
		for id in q().QUESTS:
			if q().status(id) != "new":
				note(id + " zadán")
			if q().status(id) == "done":
				note(id + " hotov")
		if ended:
			break
		if day().can_eat():
			await visit("Food")  # bez jídla by spánek doplnil jen polovinu energie
		var today: int = day().day
		# po prohře s bossem se hráč nejdřív vyspí a zajde k obchodníkovi (den těžby končí u obchodníka a v posteli)
		if q().wants("q_dungeon") and day().day > boss_day + 1 and hero().level() >= 5 and hero().c.hp >= hero().c.max_hp * 0.8:
			craft_evening()  # po dungeonu večer nebývá (prohra = nový den), zbroj se opraví ráno
			await dungeon()
		else:
			await mine_day()
		if day().day == today:  # po kolapsu už je nový den
			await to_yard()
			await visit("Merchant")
			await evening()
			craft_evening(true)
			if log_file:
				log_line("večer: stráže %+d, norma %d %s, ruda %d, energie %d, úroveň %d, těžba %d" % [rep().staff, day().norm, "ok" if day().norm_done else "NE", inv().count("ore"), hero().c.energy, hero().level(), hero().mining_level()])
			await visit("Bed")
	if from > 0:  # úsek: jen hlášení, kapitola se dohraje jinde
		print("INFO úsek seed %d den %d až %d%s" % [bot_seed, from, day().day, ", kapitola dohraná" if ended else ""])
		quit(1 if failed else 0)
		return
	note("propuštění")
	for k in milestones:
		print("INFO %s: %s" % [k, milestones[k]])
	report_unfinished()
	print("INFO souboje %d, kolapsy %d, pokusy o bosse %d, zlato %d, úroveň těžby %d, krumpáč %s" % [stats.battles, stats.collapses, stats.boss_tries, inv().gold, hero().mining_level(), pickaxes])
	check(ended, "kapitola dohraná do %d dní (den %d)" % [MAX_DAYS, day().day])
	for id in q().RELEASE_QUESTS:
		check(q().status(id) == "done", "úkol " + id)
	quit(1 if failed else 0)


## Krysa v cestě: robot jde k ní a porazí ji (jako hráč).
func enemy_at(c: Vector2i) -> bool:
	return main.map.get_children().any(func(n): return n is Enemy and not n.is_queued_for_deletion() and n.cell() == c)


func near_enemy(c: Vector2i) -> bool:
	return DIRS.any(func(d): return enemy_at(c + d))


## Večer po normě: příběh u podložky (Š3), zkouška u Hřmotného kamene (Š2, Š5), pak Valek (nabídky a odevzdání Š).
func evening() -> void:
	await visit("Mat")
	if (q().wants("q_s2") or (q().wants("q_s5") and inv().count("silent_stone") > 0)) and day().norm_done and hero().c.energy >= 3:
		await to_yard()
		if await warp_to("res://scenes/maps/mine.tscn"):
			var stone = node("ThunderStone")
			if stone:
				await interact(stone)
			await to_yard()
	await visit("Valek")
