extends "res://tests/test_playthrough.gd"
## Robot kapitoly 2: začne jako „Začít kapitolou 2“ (připravený hrdina) a hraje dny ve vesnici a v civilním dole.
## godot --headless --path . -s res://tests/test_playthrough2.gd   (BOT_SEED=číslo jiný průběh, BOT_K2_DAYS=počet dní, výchozí 30)
## Každý den vypíše řádek DEN (konec dne, energie ráno a večer, zlato, reputace, ruda, těžba, souboje): podklad pro délku dne a energii.
## Fáze (start, dul, oblast2, oblast3): při dosažení uloží stav do user://bot/k2_seedN_FÁZE.json.
## BOT_MINE=tithe: v civilním dole odvádí polovinu rudy místo poplatku.
## BOT_PHASE=dul načte stav fáze a odehraje jen BOT_DAYS dní (výchozí 5), bez celé kapitoly (uživatel 10. 12. 2026).
## Zatím nehraje šamanskou cestu, les (kácení, tábořiště) ani výrobu mimo cihlu pro úkol.

const RADNICE := "res://scenes/maps/radnice.tscn"
const OBCHOD := "res://scenes/maps/obchod.tscn"
const HOSTINEC := "res://scenes/maps/hostinec.tscn"
const KOVARNA := "res://scenes/maps/kovarna.tscn"
const HOME_RESERVE := 4  ## energie na cestu z dolu domů (kroky v lese a rezerva na přepadení; přechod energii nebere)
const MINE_ENERGY := 12  ## s menší energií ráno do dolu nejde (cesta tam a zpět 4 až 6, žíla asi 5), den odpočívá
const LEAVE_AT := 1080  ## v 18:00 robot končí s těžbou a jde domů
const VEIN_ENERGY := 4  ## žíla v civilním dole stojí 2 až 4 energie, robot ji nezačne, když by mu pak nezbylo na cestu
const PHASES := ["start", "dul", "oblast2", "oblast3"]

var links := {}  ## mapa -> cílové mapy jejích přechodů
var want_work := false
var phase := "start"
var k2_stats := {"days": 0, "late": 0, "fee": 0, "tithe": 0, "sold": 0}


func vil():
	return root.get_node("Village")


func phase_path(name: String) -> String:
	return "%s/k2_seed%d_%s.json" % [SNAP_DIR, bot_seed, name]


func save_phase(name: String) -> void:
	save_state(phase_path(name), {"k2": k2_stats})


func load_phase(name: String) -> bool:
	var bot = load_state(phase_path(name))
	if bot == null:
		return false
	for k in bot.get("k2", {}):
		k2_stats[k] = int(bot.k2[k])
	return true


## Fáze podle stavu hrdiny; při posunu vypíše FÁZE a uloží stav.
func update_phase() -> void:
	var now := "start"
	if vil().has_permit():
		now = "dul"
	if vil().has_permit() and hero().mining_level() >= 4:
		now = "oblast2"
	if vil().has_permit() and hero().mining_level() >= 7:
		now = "oblast3"
	if PHASES.find(now) > PHASES.find(phase):
		phase = now
		note("fáze " + now)
		print("FÁZE %s: den %d, %s" % [now, day().day, summary()])
		save_phase(now)


## Podrobný průběh dne (BOT_LOG=1): kde, kolik je hodin, energie a zdraví.
func trace(what: String) -> void:
	if OS.has_environment("BOT_LOG"):
		print("  %s %s: %s, energie %d, zdraví %d/%d, ruda %d, zlato %d, souboje %d" % [day().time_text(), main.map.name, what, hero().c.energy, hero().c.hp, hero().c.max_hp, inv().count("ore"), inv().gold, stats.battles])


func summary() -> String:
	return "zlato %d, starosta %+d, dluh %d, ruda %d, těžba %d, úroveň %d, souboje %d, kolapsy %d" % [inv().gold, rep().mayor, vil().debt, inv().count("ore"), hero().mining_level(), hero().level(), stats.battles, k2_stats.late]


## Volby kapitoly 2: hlášení, dluh, povolení, práce jen když je co dělat; vstup do dolu a dílny zaplatit, když je na co.
func pick_choice() -> int:
	var texts: Array = main.dialog.choice_box.get_children().map(func(b): return b.text)
	var prefs := [tr("MAYOR_CHOICE_REPORT"), _prefix("MAYOR_CHOICE_DEBT"), tr("MAYOR_CHOICE_PERMIT")]
	if want_work:
		prefs.append(tr("MAYOR_CHOICE_WORK"))
	prefs.append(tr("MAYOR_CHOICE_BYE"))
	var pay := _prefix("MINE_PAY")
	if OS.get_environment("BOT_MINE") == "tithe":  # BOT_MINE=tithe: vždy odvod poloviny místo poplatku
		prefs.append(_prefix("MINE_TITHE"))
	for t in texts:
		if t.begins_with(pay) and _number(t) > inv().gold - 3:  # na jídlo musí zbýt
			prefs.append(_prefix("MINE_TITHE"))
	prefs.append(pay)
	for want in prefs:
		for i in texts.size():
			if texts[i].begins_with(want):
				if want == pay:
					k2_stats.fee += _number(texts[i])
				return i
	return 0


func _prefix(key: String) -> String:
	return tr(key).get_slice("%", 0)


func _number(t: String) -> int:
	var m := RegEx.create_from_string("\\d+").search(t)
	return int(m.get_string()) if m else 0


## Obchod Elišky: prodá rudu, kterou nepotřebuje na cihlu pro úkol.
func shop(ui) -> void:
	var keep := 3 if needs_brick() else 0
	var extra: int = Shop.sellable(inv(), "ore", keep)
	if extra > 0:
		k2_stats.sold += extra
		ui.sell("ore", extra)
	ui.hide()
	ui.closed.emit()


## Dílna: ve výhni roztaví cihlu pro Rumpál (průměrná přesnost), jinde nic.
func workshop(ui) -> void:
	if ui.station == "forge" and needs_brick() and root.get_node("Craft").missing("smelt") == "":
		ui.finish_craft("smelt", rng.randf_range(0.5, 0.95), 1)
		stats.crafted += 1
	ui.hide()
	ui.closed.emit()


func needs_brick() -> bool:
	return q().status("q_k2_well") != "done" and inv().count("copper_brick") < 1


## Je co dělat pro radnici: nový úkol, nebo odevzdat ten rozdělaný.
func has_work() -> bool:
	for id in ["q_k2_roof", "q_k2_well"]:
		var s: String = q().status(id)
		if s == "new" and q().gate_missing(id).is_empty():
			return true
		if s == "active" and q().QUESTS[id].consume.keys().all(func(i): return vil().total(i) >= q().QUESTS[id].consume[i]):
			return true
	return false


## Přechody mezi mapami kapitoly 2 (načte scény jednou).
func warps_of(path: String) -> Array:
	if not links.has(path):
		var sc: Node = load(path).instantiate()
		links[path] = sc.get_children().filter(func(n): return n is Warp).map(func(w): return [w.target_map, w.min_mining_level])
		sc.free()
	return links[path]


## Dojde na mapu přes přechody (nejkratší cesta mezi mapami). False, když cestou přišel kolaps nebo cesta není.
func goto(target: String) -> bool:
	var today: int = day().day
	for hop in 8:
		if day().day != today:
			return false  # cestou kolaps: nový den začne tam, kde se hrdina probudil
		var here: String = main.map.scene_file_path
		if here == target:
			return true
		var prev := {here: ""}
		var todo := [here]
		while not todo.is_empty() and not prev.has(target):
			var m: String = todo.pop_front()
			for w in warps_of(m):
				if not prev.has(w[0]) and hero().mining_level() >= w[1]:
					prev[w[0]] = m
					todo.append(w[0])
		if not prev.has(target):
			check(false, "cesta z %s do %s" % [here.get_file(), target.get_file()])
			return false
		var step := target
		while prev[step] != here:
			step = prev[step]
		trace("přechod do " + step.get_file().get_basename())
		if not vil().in_mine(step):
			k2_stats.tithe += mini(vil().tithe_due(), inv().count("ore"))  # odvod se vybere při odchodu z dolu
		if not await warp_to(step) and (day().day != today or main.map.scene_file_path == here):
			return false
	return main.map.scene_file_path == target


func visit_npc(map_path: String, n: String) -> void:
	if await goto(map_path):
		await interact(node(n))


## Starosta: hlášení, dluh, povolení a práce, dokud je co řešit (každá volba je nový rozhovor).
func mayor() -> void:
	if not await goto(RADNICE):
		return
	for i in 4:
		want_work = has_work()
		var busy: bool = vil().can_report() or (vil().debt > 0 and inv().gold > 0) or (not vil().has_permit() and rep().mayor >= vil().PERMIT_REP) or want_work
		if not busy:
			break
		await interact(node("Starosta"))
	want_work = false


## Den v civilním dole: nejhlubší povolená oblast, žíly, dokud zbývá energie na cestu domů a není 18:00.
func civil_mine() -> void:
	var today: int = day().day
	var deepest: String = vil().MINE
	for p in vil().MINE_LEVELS:
		if hero().mining_level() >= vil().MINE_LEVELS[p]:
			deepest = p
	if not await goto(deepest):
		return
	for i in 30:
		if day().day != today:
			stats.collapses += 1
			return
		if hero().c.energy < HOME_RESERVE + VEIN_ENERGY or day().clock >= LEAVE_AT or hero().c.hp < hero().c.max_hp * 0.4:
			break
		var veins: Array = main.map.get_children().filter(func(n): return n is Vein and not n.is_queued_for_deletion())
		if veins.is_empty():
			break
		await interact(veins[0])
		trace("žíla")


func smelt_brick() -> void:
	if needs_brick() and inv().count("ore") >= 3 and inv().gold >= 8 and await goto(KOVARNA):
		var forge: Array = main.map.get_children().filter(func(n): return n is Spot and n.station == "forge")
		if forge.size() > 0:
			await interact(forge[0])


func play_day() -> void:
	var today: int = day().day
	var e0: int = hero().c.energy
	await mayor()
	if vil().has_permit() and day().day == today and hero().c.energy >= MINE_ENERGY:
		await civil_mine()
	elif vil().has_permit():
		trace("odpočinek, do dolu nejde")
	if day().day == today:
		await smelt_brick()
	if day().day == today and has_work():
		await mayor()
	if day().day == today:
		await visit_npc(OBCHOD, "Eliska")
	if day().day == today and day().can_eat() and inv().gold >= 3:
		await visit_npc(HOSTINEC, "Food")
	var end: String = day().time_text()
	var e1: int = hero().c.energy
	if day().day == today:
		await visit_npc(vil().HOME, "Bed")
	if day().day == today:
		check(false, "den %d neskončil spánkem (%s %s)" % [today, main.map.name, main.player.cell])
	elif main.map.scene_file_path != vil().HOME:
		k2_stats.late += 1
		end = "kolaps"
	k2_stats.days += 1
	print("DEN %d [%s]: konec %s, energie %d → %d, %s" % [today, phase, end, e0, e1, summary()])


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	bot_seed = int(OS.get_environment("BOT_SEED")) if OS.has_environment("BOT_SEED") else 0
	var start_phase: String = OS.get_environment("BOT_PHASE") if OS.has_environment("BOT_PHASE") else ""
	var days := int(OS.get_environment("BOT_DAYS")) if start_phase != "" and OS.has_environment("BOT_DAYS") else (5 if start_phase != "" else (int(OS.get_environment("BOT_K2_DAYS")) if OS.has_environment("BOT_K2_DAYS") else 30))
	rng.seed = 1 + bot_seed + 1000 * PHASES.find(start_phase)
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.battle_ui.delay = 0.0
	main.mining_ui.delay = 0.0
	for a in ["Quests", "Reputation", "Day", "Craft"]:
		var n = root.get_node(a)
		if "rng" in n:
			n.rng.seed = 2 + bot_seed
	main.fixed_rng = RandomNumberGenerator.new()
	main.fixed_rng.seed = 3 + bot_seed
	main.group_rng.seed = 4 + bot_seed
	await settle()
	if start_phase != "":
		if not load_phase(start_phase):
			check(false, "chybí stav fáze %s (nejdřív celý běh)" % phase_path(start_phase))
			quit(1)
			return
		phase = start_phase
		await process_frame
	else:
		settle.call_deferred()
		await main.new_chapter2()
		await settle()
		print("FÁZE start: den %d, %s" % [day().day, summary()])
		save_phase("start")
	var stop: int = day().day + days
	var last := 0
	while day().day < stop and not failed:
		if day().day == last:
			check(false, "den %d se nepohnul (%s %s)" % [day().day, main.map.name, main.player.cell])
			break
		last = day().day
		await play_day()
		update_phase()
	for k in milestones:
		print("INFO %s: %s" % [k, milestones[k]])
	print("INFO kapitola 2 seed %d, %d dní od fáze %s: kolapsy z únavy %d, poplatky v dole %d zl, odvedeno rudy %d, prodáno rudy %d, %s" % [bot_seed, k2_stats.days, start_phase if start_phase != "" else "start", k2_stats.late, k2_stats.fee, k2_stats.tithe, k2_stats.sold, summary()])
	for id in ["q_k2_roof", "q_k2_well"]:
		print("INFO úkol %s: %s" % [id, q().status(id)])
	check(start_phase != "" or vil().has_permit(), "těžební povolení získané")
	quit(1 if failed else 0)
