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
const KOSTEL := "res://scenes/maps/kostel.tscn"
const HOSTINEC := "res://scenes/maps/hostinec.tscn"
const KOVARNA := "res://scenes/maps/kovarna.tscn"
const KOZELUZNA := "res://scenes/maps/kozeluzna.tscn"
const LES := "res://scenes/maps/les.tscn"
const VESNICE := "res://scenes/maps/vesnice.tscn"
const STATEK := "res://scenes/maps/vesnice_statek.tscn"
const SYPKA := "res://scenes/maps/sypka.tscn"
const FARM_QUESTS := ["q_k2_granary", "q_k2_fence"]
const RINGS_WANTED := 5  ## výrobní den (uživatel 11. 12. 2026): 5 prstenů Odolnosti, kožená přilba a boty, opravy
const BAD_Q := 2  ## prsten kvality Zmetek (−1) a Špatná (0) vlastnost nezvedne: nenosí ho, nepočítá ho a prodá (seed 8: tři Zmetky stály 3 Odolnost)
const LEATHER := ["leather_helmet", "leather_boots"]
const GOLD_KEEP := 20  ## rezerva na jídlo a denní platbu (10 zl), když robot platí lekci, sadu nebo dřevo
const MAYOR_QUESTS := ["q_k2_roof", "q_k2_well", "q_k2_benches", "q_k2_boars", "q_k2_lanterns", "q_d1", "q_d2", "q_d3"]
const GIVER_NPC := {"Kovar": "NPC_SMITH", "Strnad": "NPC_STRNAD"}
const GIVERS := [["res://scenes/maps/kovarna.tscn", "Kovar"], ["res://scenes/maps/hostinec.tscn", "Strnad"]]  ## zadavatelé zakázek kapitoly 2
const HOME_RESERVE := 4  ## energie na cestu z dolu domů (kroky v lese a rezerva na přepadení; přechod energii nebere)
const MINE_ENERGY := 12  ## s menší energií ráno do dolu nejde (cesta tam a zpět 4 až 6, žíla asi 5), den odpočívá
const LEAVE_AT := 1020  ## v 17:00 robot končí s těžbou a jde domů (cesta lesem večer trvá až 4 hodiny)
const GO_OUT_UNTIL := 900  ## do dolu vyráží nejpozději v 15:00, pozdější cesta končí kolapsem
const ERRANDS_UNTIL := 1290  ## večerní pochůzky (tavení, starosta, obchod, kovář) jen do 21:30, ať stihne domů do 23:00
const FOOD_UNTIL := 1320  ## hostinec jen do 22:00
const VEIN_ENERGY := 4  ## žíla v civilním dole stojí 2 až 4 energie, robot ji nezačne, když by mu pak nezbylo na cestu
const VEIN_MARGIN := 2  ## další žílu začne jen s rezervou navíc: krysa ze žíly a přepadení cestou berou energii (4 už je moc, robot pak málo těží; bez peněz na jídlo ji nedrží, jinak by s ranní energií 8 nevytěžil nic)
const PHASES := ["start", "dul", "oblast2", "oblast3"]

var links := {}  ## mapa -> cílové mapy jejích přechodů
var want_work := false
var phase := "start"
var in_vein := false  ## boj s krysou ze žíly (z něj neutíká, ruda by propadla)
var k2_stats := {"days": 0, "late": 0, "fled": 0, "fee": 0, "tithe": 0, "sold": 0, "made": 0, "repaired": 0, "pieces": 0, "lodged": 0}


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


## Rozhodnutí robota do logu (BOT_LOG=1, log_line v test_playthrough.gd).
func trace(what: String) -> void:
	log_line(what)


func summary() -> String:
	return "zlato %d, starosta %+d, dluh %d, ruda %d, těžba %d, úroveň %d, souboje %d, kolapsy %d" % [inv().gold, rep().mayor, vil().debt, inv().count("ore"), hero().mining_level(), hero().level(), stats.battles, k2_stats.late]


## Volby kapitoly 2: hlášení, dluh, povolení, práce jen když je co dělat; vstup do dolu a dílny zaplatit, když je na co.
func pick_choice() -> int:
	var texts: Array = main.dialog.choice_box.get_children().map(func(b): return b.text)
	if texts.any(func(t): return t.begins_with(_prefix("LODGE_YES"))):  # brána zavřená: nocleh u kameníka
		return texts.find(tr("LODGE_YES") % main.Rest.LODGE_GOLD)
	if main.dialog.name_label.text == tr("NPC_FARMER"):  # statek: jen úkoly, práce na poli (hodina a 3 energie za 5 zl) se nevyplatí
		return texts.find(tr("FARMER_CHOICE_TALK"))
	if main.dialog.name_label.text == tr("NPC_PRIEST"):  # kostel: dar a léčení, bez modlitby (78 minut cesty a modlitby stálo prsten nebo žílu, seedy 5 a 8 o 200 zl chudší)
		for want in [_prefix("PRIEST_CHOICE_GIVE") if wants_gift() else "-", tr("PRIEST_CHOICE_HEAL") if hero().c.hp < hero().c.max_hp * 0.8 else "-", tr("PRIEST_CHOICE_BYE")]:
			for i in texts.size():
				if texts[i].begins_with(want):
					return i
	var prefs := [tr("MAYOR_CHOICE_REPORT"), _prefix("MAYOR_CHOICE_DEBT") if can_repay() else "-", tr("MAYOR_CHOICE_PERMIT")]
	if want_work:
		prefs.append(tr("MAYOR_CHOICE_WORK"))
	prefs.append(tr("MAYOR_CHOICE_BYE"))
	if main.dialog.name_label.text == tr("NPC_SMITH") and quest_needs().has("plank"):  # truhlařina na Lavice: lekce, pak sada
		if not hero().craft_sub.has("carpentry") and inv().gold >= vil().LESSON_PRICE + GOLD_KEEP:
			prefs.append(_prefix("TEACH_LESSON"))
		elif hero().craft_sub.has("carpentry") and not "carpentry" in vil().kits and inv().gold >= vil().KIT_PRICE + GOLD_KEEP:
			prefs.append(_prefix("TEACH_KIT"))
	prefs.append(tr("TEACH_JUST_TALK"))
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
	var extra: int = Shop.sellable(inv(), "ore", keep) if craft_today() or vil().debt > 0 or inv().gold < vil().tax() else 0  # ruda se prodává až po výrobním dni, při dluhu hned (jinak uvízne v chudobě)
	if extra > 0:
		k2_stats.sold += extra
		ui.sell("ore", extra)
	if ui.speaker != "NPC_STONEMASON" and wood_needed() > 0 and inv().count("copper_axe") == 0 and inv().gold >= Shop.buy_price("copper_axe") + GOLD_KEEP:
		ui.buy("copper_axe")  # sekera: dřevo pak z kácení
	if ui.speaker != "NPC_STONEMASON" and "carpentry" in vil().kits and inv().count("copper_axe") == 0:  # bez sekery dřevo kupuje
		while inv().count("wood") < 2 * quest_needs().get("plank", 0) and inv().gold >= Shop.buy_price("wood") + GOLD_KEEP:
			var g0: int = inv().gold
			ui.buy("wood")
			if inv().gold == g0:
				break
	if ui.speaker != "NPC_STONEMASON":  # usně na úkol (Zástěry): z kožek jich je málo, když robot z bojů utíká
		while quest_needs().get("tanned_leather", 0) > 0 and inv().gold >= Shop.buy_price("tanned_leather") + GOLD_KEEP:
			var g0: int = inv().gold
			ui.buy("tanned_leather")
			if inv().gold == g0:
				break
	if craft_today():
		for uid in spare_pieces():
			var g0: int = inv().gold
			ui.sell_piece(uid)
			k2_stats.pieces += inv().gold - g0
	ui.hide()
	ui.closed.emit()


## Dílna: ve výhni cihla pro Rumpál; ve výrobní den opravy a výroba na tomto pracovišti, dokud je energie (průměrná přesnost).
func workshop(ui) -> void:
	var cr = root.get_node("Craft")
	if ui.station == "forge" and needs_brick() and cr.missing("smelt") == "":
		ui.finish_craft("smelt", rng.randf_range(0.5, 0.95), 1)
		stats.crafted += 1
	if craft_today():
		shed_bad_rings()
		for i in 30:
			var uid := to_repair(ui.station)
			if uid != -1 and cr.repair(uid, rng.randf_range(0.5, 0.95)):
				k2_stats.repaired += 1
				root.get_node("Gear").equip(uid)  # rozbitý kus mohl spadnout do batohu
				continue
			var id := craft_next(ui.station)
			if id == "":
				break
			var res: Dictionary = cr.finish(id, rng.randf_range(0.5, 0.95), cr.batch_max(id) if cr.is_process(id) else 1)
			if res.is_empty():
				break
			k2_stats.made += 1
			var orders = root.get_node("Orders")
			var for_order: bool = root.get_node("Gear").bag_count(id) <= orders.active.keys().reduce(func(n, o): return n + orders.ORDERS[o].items.get(id, 0), 0)  # na zakázku se nenasazuje, kusy navíc ano (jinak je pak prodá)
			for p in res.get("pieces", []):
				if not for_order and not (id == "ring_odl" and owns("ring_odl") > RINGS_WANTED) and not bad_ring(p):
					root.get_node("Gear").equip(p)
			trace("vyrobeno %s" % id)
	ui.hide()
	ui.closed.emit()


## Každý třetí den je výrobní (uživatel 11. 12. 2026, dřív každý druhý), ostatní dny se těží.
func craft_today() -> bool:
	return day().day % 3 == 0


func owns(id: String) -> int:
	return root.get_node("Gear").owned.filter(func(p): return p.id == id and p.dur != 0 and not bad_ring(p)).size()


func bad_ring(p) -> bool:
	var pc: Dictionary = root.get_node("Gear").piece(p) if p is int else p
	return not pc.is_empty() and ItemData.ITEMS[pc.id].slot == "ring" and pc.q <= BAD_Q


## Prsteny špatné kvality sundá (do batohu, pak je obchod vykoupí).
func shed_bad_rings() -> void:
	var gear = root.get_node("Gear")
	for slot in gear.equipped.keys():
		if bad_ring(gear.equipped[slot]) and gear.unequip(slot):
			trace("sundán špatný prsten")


## Kolik drátu ještě chybí na prsteny Odolnosti (4 na prsten).
func wire_needed() -> int:
	var rings: int = maxi(0, RINGS_WANTED - owns("ring_odl")) + order_needs().keys().filter(func(k): return k.begins_with("ring")).map(func(k): return order_needs()[k]).reduce(func(a, b): return a + b, 0)
	return maxi(0, rings * 4 + quest_needs().get("copper_wire", 0) - inv().count("copper_wire"))


## Kolik kusů suroviny chtějí rozpracované úkoly (ty robot do výroby nedá).
func reserved(item: String) -> int:
	var n := 0
	for id in q().state:
		if q().status(id) == "active":
			n += q().QUESTS[id].get("consume", {}).get(item, 0)
	return n


## Suroviny, které chybí na rozpracované úkoly (i v truhle): {surovina: počet}.
func quest_needs() -> Dictionary:
	var out := {}
	for id in q().state:
		if q().status(id) == "active":
			var c: Dictionary = q().QUESTS[id].get("consume", {})
			for item in c:
				if c[item] > vil().total(item):
					out[item] = out.get(item, 0) + c[item] - vil().total(item)
	return out


## Kusy, které chybí na aktivní zakázky (v batohu nové, plná odolnost): {kus: počet}.
func order_needs() -> Dictionary:
	var orders = root.get_node("Orders")
	var out := {}
	for id in orders.active:
		for piece in orders.ORDERS[id].items:
			out[piece] = out.get(piece, 0) + orders.ORDERS[id].items[piece]
	for p in root.get_node("Gear").bag():
		if out.get(p.id, 0) > 0 and p.dur == p.max:
			out[p.id] -= 1
	for k in out.keys():
		if out[k] <= 0:
			out.erase(k)
	return out


## Kus z batohu, který robot nepotřebuje na zakázku, se prodá.
func spare_pieces() -> Array:
	var keep := {}
	var orders = root.get_node("Orders")
	for id in orders.active:
		for piece in orders.ORDERS[id].items:
			keep[piece] = keep.get(piece, 0) + orders.ORDERS[id].items[piece]
	var out := []
	for p in root.get_node("Gear").bag():
		if keep.get(p.id, 0) > 0:
			keep[p.id] -= 1
		elif Shop.PIECE_VALUE.has(p.id):
			out.append(p.uid)
	return out


## Další recept na pracovišti ve výrobní den ("" = nic): kůže → usně → přilba a boty, ruda → cihly → drát → prsteny.
func craft_next(st: String) -> String:
	var cr = root.get_node("Craft")
	var ok := func(id): return cr.missing(id) == "" and cr.RECIPES[id].in.keys().all(func(i): return inv().count(i) - cr.RECIPES[id].in[i] >= reserved(i))  # suroviny na úkoly nespotřebuje
	match st:
		"tanning":
			for id in ["tan_boar", "tan"]:
				if ok.call(id) and (LEATHER.any(func(l): return owns(l) == 0) or inv().count("tanned_leather") < 2 + quest_needs().get("tanned_leather", 0) or order_needs().keys().any(func(k): return k.begins_with("leather"))):  # 2 usně v záloze na opravy
					return id
		"sewing":
			for id in order_needs():
				if id.begins_with("leather") and ok.call(id):
					return id
			for id in LEATHER:
				if owns(id) == 0 and ok.call(id):
					return id
		"forge":
			if ok.call("smelt") and (inv().count("copper_brick") * 2 < wire_needed() or inv().count("copper_brick") < 2 * quest_needs().get("copper_plate", 0)):
				return "smelt"
		"bench":
			if quest_needs().has("plank") and ok.call("planks"):
				return "planks"
		"anvil":
			if quest_needs().has("copper_plate") and ok.call("plate"):
				return "plate"
			for id in order_needs():
				if id.begins_with("ring") and ok.call(id):
					return id
			if owns("ring_odl") < RINGS_WANTED and ok.call("ring_odl"):
				return "ring_odl"
			if wire_needed() > 0 and ok.call("draw"):
				return "draw"
	return ""


## Kus pod 70 % odolnosti (i rozbitý v batohu), který jde opravit na tomto pracovišti a je na něj materiál (-1 = žádný).
func to_repair(st: String) -> int:
	var gear = root.get_node("Gear")
	for p in gear.owned:
		var info: Array = root.get_node("Craft").repair_info(p.get("id", ""))
		if p.get("max", 0) > 0 and not bad_ring(p) and p.dur < p.max * 0.7 and not info.is_empty() and root.get_node("Craft").GAME_STATION.get(info[1], "") == st and inv().count(info[0]) > 0:
			return p.uid
	return -1


## Výrobní den: koželužna (činění, šití), kovárna (výheň, kovadlina), v každé dílně všechna pracoviště.
func craft_day() -> void:
	var today: int = day().day
	await givers()
	for place in [[KOZELUZNA, ["tanning", "sewing"]], [KOVARNA, ["bench", "forge", "anvil"]]]:
		if day().day != today or not await goto(place[0]):
			return
		for st in place[1]:
			var spot: Array = main.map.get_children().filter(func(n): return n is Spot and n.station == st)
			if spot.size() > 0 and day().day == today:
				await interact(spot[0])
	if day().day == today:
		await givers()


## Kovář a hostinský: odevzdat hotové zakázky a vzít nové.
func givers() -> void:
	var today: int = day().day
	for g in GIVERS:
		if day().day == today:
			await visit_npc(g[0], g[1])


func needs_brick() -> bool:
	return q().status("q_k2_well") != "done" and inv().count("copper_brick") < 1


## Je co dělat pro radnici: nový úkol, nebo odevzdat ten rozdělaný.
func has_work() -> bool:
	for id in MAYOR_QUESTS:
		var s: String = q().status(id)
		if s == "new" and q().available(id, "NPC_MAYOR"):
			return true
		if s == "active" and (q().QUESTS[id].count == 0 or q().is_complete(id)) and q().QUESTS[id].get("consume", {}).keys().all(func(i): return vil().total(i) >= q().QUESTS[id].consume[i]):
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
## Dluh splácí dobrovolně, jen když mu zbude na jídlo (hlášení splácí samo, kolik jde).
func can_repay() -> bool:
	return vil().debt > 0 and inv().gold >= vil().debt + GOLD_KEEP


## Ráno kostel: dar (jen v den bez dolu) a léčení, každé jednou denně.
func church() -> void:
	var ch = main.Church
	for i in 3:
		if (ch.done_today("give") or not wants_gift() or pit_day()) and not (ch.can_heal() and hero().c.hp < hero().c.max_hp * 0.8):
			return
		await visit_npc(KOSTEL, "Vlasta")
		trace("kostel: přízeň %d" % rep().favor)


const GIFT_FROM := 100  ## dar do pokladničky jen nad 100 zl (denní dar z menšího jmění bral peníze na lekce a dřevo, úkoly se zasekly)


## Den v dole: ranní kostel (48 minut cesty) by stál žílu, jen léčení. Odhad podle play_day: nevyrábí a má povolení.
func pit_day() -> bool:
	return vil().has_permit() and not craft_today() and not quest_needs().has("boar_hide")


func wants_gift() -> bool:
	return inv().gold >= GIFT_FROM


## Statek: Klas zadá nebo převezme úkol, nebo v sýpce běží Krysy v sýpce.
func farm_work() -> bool:
	for id in FARM_QUESTS:
		var st: String = q().status(id)
		if st == "new" and q().available(id, "NPC_FARMER"):
			return true
		if st == "active" and (q().wants(id) and q().QUESTS[id].count > 0 or q().is_complete(id) and q().QUESTS[id].get("consume", {}).keys().all(func(i): return vil().total(i) >= q().QUESTS[id].consume[i])):
			return true
	return false


## Ráno v den bez dolu: úkoly statku (krysy v sýpce, plot z prken).
func farm() -> void:
	var today: int = day().day
	for i in 4:
		if not farm_work() or day().day != today:
			return
		if q().wants("q_k2_granary"):
			if not await goto(SYPKA):
				return
			for n in main.map.get_children().filter(func(n): return n is Enemy):
				if day().day != today or main.map.scene_file_path != SYPKA:
					return
				if is_instance_valid(n):
					await go(n.cell())
					trace("sýpka, krysy %d/3" % q().state.q_k2_granary.progress)
			if q().wants("q_k2_granary"):
				return  # krysy jsou zpátky až zítra
		else:
			await visit_npc(STATEK, "Klas")


func mayor() -> void:
	if not await goto(RADNICE):
		return
	for i in 4:
		want_work = has_work()
		var busy: bool = vil().can_report() or can_repay() or (not vil().has_permit() and rep().mayor >= vil().PERMIT_REP) or want_work
		if not busy:
			break
		await interact(node("Starosta"))
	want_work = false


## Den v civilním dole: nejhlubší povolená oblast, žíly, dokud zbývá energie na cestu domů a není 18:00.
func civil_mine() -> void:
	var today: int = day().day
	if day().clock >= GO_OUT_UNTIL:
		trace("do dolu pozdě")
		return
	var deepest: String = vil().MINE
	for p in vil().MINE_LEVELS:
		if hero().mining_level() >= vil().MINE_LEVELS[p]:
			deepest = p
	if q().wants("q_d2") and await goto(vil().MINE):  # Dorganův případ: duch horníka ve staré štole
		await interact(node("Duch"))
		trace("duch horníka")
	if quest_needs().has("cave_bolete") and await goto(vil().MINE):  # hřiby rostou jen v první oblasti a ve druhé
		for m in main.map.get_children().filter(func(n): return n is Pickup and quest_needs().has(n.item)):
			if day().day != today:
				return
			await interact(m)
			trace("houba %s" % m.item if is_instance_valid(m) else "houba")
	if not await goto(deepest):
		return
	for i in 30:
		if day().day != today:
			stats.collapses += 1
			return
		if hero().c.energy < HOME_RESERVE + VEIN_ENERGY + (VEIN_MARGIN if inv().gold >= 3 else -2) or day().clock >= LEAVE_AT or hero().c.hp < hero().c.max_hp * 0.4:
			break
		var veins: Array = main.map.get_children().filter(func(n): return n is Vein and not n.is_queued_for_deletion())
		if veins.is_empty():
			break
		in_vein = true
		await interact(veins[0])
		in_vein = false
		trace("žíla")


## Les: chodí mezi stromy a kameníkem, dokud přepadení (divočáci) nedají kůže na úkol, nebo nedojde energie či den.
func forest() -> void:
	var today: int = day().day
	if not await goto(LES):
		return
	await chop_trees(LES)
	var spots: Array = main.map.get_children().filter(func(n): return n is Enemy).map(func(n): return n.cell())  # nejdřív kanci na mapě
	spots += main.map.get_children().filter(func(n): return (n is Spot and n.station in ["tree", "camp"]) or n is Npc).map(func(n): return n.cell())
	for i in 40:
		if day().day != today or main.map.scene_file_path != LES:
			return
		if not quest_needs().has("boar_hide") or hero().c.energy < HOME_RESERVE + 2 or day().clock >= LEAVE_AT or hero().c.hp < hero().c.max_hp * 0.5:
			break
		await go(spots[i % spots.size()])
		trace("les, kůže %d" % inv().count("boar_hide"))


## S málem energie (konec těžby, cesta domů přes les) z přepadení uteče: útěk energii nebere, boj by ji dobral a skončil kolapsem.
## V dole utíká z přepadení vždy (boj by vzal energii na žíly), z krysy ze žíly ne.
## Neutíká ze zkoušek a úkolových bojů ani od kořisti, která chybí na úkol (kančí kůže). Útěk jen v lese dopadl hůř (víc kolapsů).
func battle_move(ui) -> void:
	var h: Combatant = ui.battle.current()
	var common := {}  # nestvůry z přepadení (jméno -> id); ze zkoušek a úkolových bojů neutíká
	for area in CombatData.GROUPS:
		for row in CombatData.GROUPS[area]:
			for id in row[1]:
				common[CombatData.ENEMIES[id].name] = id
	var foes: Array = ui.battle.foes(h)
	var plain: bool = foes.all(func(e): return common.has(e.name_key))
	var needed: bool = plain and foes.any(func(e): return CombatData.ENEMIES[common[e.name_key]].get("drops", {}).keys().any(func(i): return quest_needs().has(i)))  # kořist na úkol
	var tired: bool = h.energy < HOME_RESERVE + VEIN_ENERGY + VEIN_MARGIN
	var at_veins: bool = main.map is MineArea and not in_vein  # přepadení v dole: boj (asi 8 energie) by vzal energii na žíly
	if plain and not needed and h.side == 0 and ui.battle.outcome == "" and (tired or at_veins):
		k2_stats.fled += 1
		log_line("útěk (%s)" % ("málo energie" if tired else "přepadení v dole"))
		ui.flee()
		return
	super(ui)


## Kolik dřeva ještě chybí na prkna pro úkoly.
func wood_needed() -> int:
	return maxi(0, 2 * quest_needs().get("plank", 0) - inv().count("wood")) if "carpentry" in vil().kits else 0


## Pokácí stromy na mapě (se sekyrou, jednou za den každý), dokud chybí dřevo. Sekeru koupí u Elišky.
func chop_trees(path: String) -> void:
	var today: int = day().day
	if inv().count("copper_axe") == 0 or not await goto(path):
		return
	for t in main.map.get_children().filter(func(n): return n is Spot and n.station == "tree"):
		if day().day != today or wood_needed() == 0 or hero().c.energy < HOME_RESERVE + 1:
			return
		if vil().can_chop(vil().tree_key(t.cell(), path)):
			await interact(t)
			trace("kácení, dřevo %d" % inv().count("wood"))


func smelt_brick() -> void:
	if needs_brick() and inv().count("ore") >= 3 and inv().gold >= 8 and await goto(KOVARNA):
		var forge: Array = main.map.get_children().filter(func(n): return n is Spot and n.station == "forge")
		if forge.size() > 0:
			await interact(forge[0])


func play_day() -> void:
	var today: int = day().day
	var e0: int = hero().c.energy
	await mayor()
	if day().day == today:
		await church()
	for g in GIVERS:  # kdo hrdinu shání (HUD), k tomu dojde i v den dolu (26. 12. 2026)
		if day().day == today and Array(q().waiting()).any(func(id): return main.quest_log.GIVERS[id] == GIVER_NPC[g[1]]):
			await visit_npc(g[0], g[1])
	if day().day == today and not pit_day() and farm_work():
		await farm()
	if wood_needed() > 0 and day().day == today:
		await chop_trees(VESNICE)
	var made0: int = k2_stats.made + k2_stats.repaired
	if craft_today() and day().day == today:
		await craft_day()
	if craft_today() and k2_stats.made + k2_stats.repaired > made0:
		pass  # vyráběl nebo opravoval: do dolu už nejde (pozdě, kolaps); den bez práce v dílně nepropadne
	elif quest_needs().has("boar_hide") and day().day == today and hero().c.energy >= MINE_ENERGY:
		await forest()
	elif vil().has_permit() and day().day == today and hero().c.energy >= (MINE_ENERGY if inv().gold >= 3 else HOME_RESERVE + VEIN_ENERGY - 2):  # bez peněz (hladový má ráno jen polovinu energie) na jídlo jde i s méně energie, jinak by nikdy nevydělal
		await civil_mine()
	elif vil().has_permit():
		trace("odpočinek, do dolu nejde")
	if day().day == today and day().clock < ERRANDS_UNTIL:
		await smelt_brick()
	if day().day == today and day().clock < ERRANDS_UNTIL and has_work():
		await mayor()
	if day().day == today and day().clock < ERRANDS_UNTIL:
		await visit_npc(OBCHOD, "Eliska")
	if day().day == today and day().clock < ERRANDS_UNTIL and quest_needs().has("plank") and (not hero().craft_sub.has("carpentry") and inv().gold >= vil().LESSON_PRICE + GOLD_KEEP or hero().craft_sub.has("carpentry") and not "carpentry" in vil().kits and inv().gold >= vil().KIT_PRICE + GOLD_KEEP):
		await visit_npc(KOVARNA, "Kovar")  # truhlařina až po prodeji, ráno na ni nemá
	if day().day == today and day().clock < FOOD_UNTIL and day().can_eat() and inv().gold >= 3:
		await visit_npc(HOSTINEC, "Food")
	var end: String = day().time_text()
	var e1: int = hero().c.energy
	if day().day == today and main.gate_closed(VESNICE) and main.map.scene_file_path == LES:  # vrátil se po zavření brány (K2-M7)
		trace("brána zavřená, nocleh u kameníka")
		k2_stats.lodged += 1
		end = "nocleh"
		await visit_npc(LES, "Kamenik")
	if day().day == today:
		await visit_npc(vil().HOME, "Bed")
	if day().day == today:
		check(false, "den %d neskončil spánkem (%s %s)" % [today, main.map.name, main.player.cell])
	elif main.map.scene_file_path != vil().HOME and end != "nocleh":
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
	for a in ["Quests", "Reputation", "Day", "Craft", "Gear", "Inventory"]:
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
	log_open()
	var stop: int = day().day + days
	var last := 0
	while day().day < stop and not failed and not ended:  # konec kapitoly (útěk) ukončí běh
		if day().day == last:
			check(false, "den %d se nepohnul (%s %s)" % [day().day, main.map.name, main.player.cell])
			break
		last = day().day
		await play_day()
		update_phase()
	for k in milestones:
		print("INFO %s: %s" % [k, milestones[k]])
	print("INFO kapitola 2 seed %d, %d dní od fáze %s: kolapsy z únavy %d, noclehy u kameníka %d, útěky %d, poplatky za důl %d zl, odvedeno rudy %d, prodáno rudy %d, vyrobeno %d, opraveno %d, zakázky %d, za kusy %d zl, prsteny Odolnosti %d, přilba %d, boty %d, %s" % [bot_seed, k2_stats.days, start_phase if start_phase != "" else "start", k2_stats.late, k2_stats.lodged, k2_stats.fled, k2_stats.fee, k2_stats.tithe, k2_stats.sold, k2_stats.made, k2_stats.repaired, root.get_node("Orders").ended.size(), k2_stats.pieces, owns("ring_odl"), owns("leather_helmet"), owns("leather_boots"), summary()])
	print("INFO výbava: %s" % [root.get_node("Gear").owned.map(func(p): return "%s %d/%d" % [p.id, p.dur, p.max])])
	for id in MAYOR_QUESTS + ["q_k2_nails", "q_k2_whetstone", "q_k2_kitchen", "q_k2_aprons"] + FARM_QUESTS:
		print("INFO úkol %s: %s" % [id, q().status(id)])
	report_extra()
	report_unfinished()
	check(start_phase != "" or vil().has_permit(), "těžební povolení získané")
	quit(1 if failed else 0)


## Úkoly kapitoly 2 (radnice, Dorgan, šamanská cesta).
func my_quests() -> Array:
	return q().QUESTS.keys().filter(func(id): return id.begins_with("q_k2_") or id.begins_with("q_e_") or id.begins_with("q_d") and id != "q_dispute" and id != "q_dungeon")


## Souhrn navíc pro odvozené roboty (robot s úkoly).
func report_extra() -> void:
	pass
