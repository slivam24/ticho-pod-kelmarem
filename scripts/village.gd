extends Node
## Kapitola 2, vesnice Dolní Brod (autoload "Village", docs: roadmapa-kapitola-2, K2-M1 a K2-M2).
## Kapitola, truhla v hájovně, denní platba starostovi s dluhem a hlášení u starosty každé 3 dny.
## Reputaci pěti skupin vesnice drží Reputation (mayor, crafters, merchants, priest, farmers).

signal changed

const TAX := 4  ## nájem: zlaťáků denně starostovi (uživatel 10. 12. 2026, celá platba 8 od 12. 12. 2026), k němu za vybavení fee() (uživatel 11. 12. 2026)
const TAX_FREE_DAYS := 5  ## prvních 5 dní zdarma
const DEBT_REP := -1  ## za každý den s dluhem u starosty
const REPORT_EVERY := 3  ## hlášení jednou za 3 dny
const REPORT_REP := 2  ## hlášení včas
const REPORT_MISSED := -2  ## zameškané hlášení
const CHEST_SLOTS := 40  ## truhla v hájovně (stack do 99 je jedno místo, jako batoh)
const HOME := "res://scenes/maps/hajovna.tscn"
const HOME_CELL := Vector2i(4, 4)  ## vedle postele
const VILLAGE := "res://scenes/maps/vesnice.tscn"
## Civilní důl (docs: dalsi-plany 9.14): povolení od starosty při reputaci 10, při záporné ho hrdina ztratí.
## Při vstupu: zaplatit asi 40 % očekávaného denního výnosu a nechat si vše, nebo odvést polovinu rudy. Sleva 5 % za 10 bodů u starosty, nejvýš 25 %.
const MINE := "res://scenes/maps/dul.tscn"
## Oblasti civilního dolu -> úroveň těžby, od které hrdinu pustí dál (musí sedět s přechody v mapách, hlídá test).
const MINE_LEVELS := {MINE: 1, "res://scenes/maps/dul_2.tscn": 4, "res://scenes/maps/dul_3.tscn": 7}
const PERMIT_REP := 10
const FEE_SHARE := 0.4
const TITHE_SHARE := 0.5
const FINDS := {"rough_stone": 0.3, "garnet": 0.02, "earth_crystal": 0.01}  ## na žílu, bez odvodu (vzácné, rozhodl uživatel)
const ARRIVAL := Vector2i(2, 12)  ## u západní cesty, odkud hrdina přichází od Kamenné brány
## Prvních pět dní hrdina neplatí, pak 5 denně. Hlášení: okno 3 dnů od window_start, v něm jednou.

var chapter := 1
var chest := {}  ## id -> počet (jen předměty, ne kusy vybavení)
var debt := 0
## Nasycení trhu (uživatel 11. 12. 2026): druh kusu -> kolik jich obchodníci nedávno vykoupili, za den o 1 méně.
var glut := {}
var tax_from := 0  ## první den, za který se platí (večer)
var window_start := 0
var reported := false  ## v aktuálním okně už se hlásil
var start_day := 0  ## den příchodu do vesnice
const TRADE_STEP := 20  ## obchodníci: +1 za každých 20 zlaťáků obratu (nákup i prodej, návrh 9.10)
const TRADE_CAP := 2  ## nejvýš +2 za den
var trade_day := 0
var turnover := 0
var trade_rep := 0


func reset() -> void:
	chapter = 1
	glut = {}
	chest = {}
	debt = 0
	tax_from = 0
	window_start = 0
	reported = false
	start_day = 0
	chopped = {}
	kits = []
	furniture = {}
	tent_q = 0
	permit = false
	mine_day = 0
	mine_mode = ""
	tithe_ore = 0
	church = {}
	farm_day = -1
	changed.emit()


## Přechod do kapitoly 2: úkolové věci z vězení zmizí, reputace vesnice od nuly, zakázky z vězení skončí.
func start_chapter2() -> void:
	chapter = 2
	Hero.split_crafts()
	for id in Inventory.items.keys():
		if ItemData.ITEMS[id].kind == "quest":
			Inventory.items.erase(id)
	Inventory.changed.emit()
	for who in Reputation.VILLAGE:
		Reputation.set(who, 0)
	for id in Orders.active.keys():
		Orders.ended[id] = Day.day
	Orders.active.clear()
	start_day = Day.day
	tax_from = Day.day + TAX_FREE_DAYS
	window_start = Day.day
	reported = false
	debt = 0
	Day.chapter_morning()
	changed.emit()


## Do kdy se má hrdina nejpozději ohlásit (poslední den okna).
func report_by() -> int:
	return window_start + REPORT_EVERY - 1


func can_report() -> bool:
	return chapter == 2 and not reported


## Hlášení u starosty: reputace a splacení dluhu, co hrdina unese. Vrátí řádky do dialogu.
func report() -> PackedStringArray:
	if not can_report():
		return PackedStringArray(["MAYOR_REPORTED_ALREADY"])
	reported = true
	var lines := PackedStringArray(["MAYOR_REPORT_OK", tr("REWARD_REP_MAYOR") % Reputation.add("mayor", REPORT_REP)])
	lines.append_array(pay_debt())
	changed.emit()
	return lines


## Splatí dluh ze zlaťáků v batohu, kolik jde. Vrátí řádek o splátce (nebo nic, když dluh není).
func pay_debt() -> PackedStringArray:
	if debt <= 0:
		return PackedStringArray()
	var paid := mini(debt, Inventory.gold)
	debt -= paid
	Inventory.gold -= paid
	Inventory.changed.emit()
	changed.emit()
	return PackedStringArray([tr("MAYOR_DEBT_PAID") % [paid, debt]])


## Noc v kapitole 2 (Day.sleep): platba za uplynulý den, postih za dluh, konec okna hlášení. Vrátí hlášky rána.
## day = den, který právě skončil.
func night(day: int) -> PackedStringArray:
	var out := PackedStringArray()
	if chapter != 2:
		return out
	var mayor_here: bool = Quests.status("q_k2_expose") == "new"  # po Odhalení starosta zmizel: nic se neplatí ani nehlásí
	if mayor_here and day >= tax_from:
		var pay := tax()
		if Inventory.gold >= pay:  # do dluhu jen, když hrdina nemá (i s dluhem z dřívějška)
			Inventory.gold -= pay
			Inventory.changed.emit()
			out.append(tr("VILLAGE_TAX_PAID") % pay)
		else:
			debt += pay
			out.append(tr("VILLAGE_TAX_DEBT") % [pay, debt])
	if mayor_here and debt > 0:
		out.append(tr("VILLAGE_DEBT_REP") % Reputation.add("mayor", DEBT_REP))
	for id in glut.keys():  # trh se za den trochu vzpamatuje
		glut[id] -= 1
		if glut[id] <= 0:
			glut.erase(id)
	if furniture.get("bed") and not Day.camping:  # pohodlná postel z prken (ne ve stanu)
		Hero.c.energy += 1
		out.append(tr("VILLAGE_BED_BONUS"))
	if mayor_here and day >= report_by():
		if not reported:
			out.append(tr("VILLAGE_REPORT_MISSED") % Reputation.add("mayor", REPORT_MISSED))
		window_start = day + 1
		reported = false
	changed.emit()
	return out


## Obrat v obchodě ve vesnici: reputace u obchodníků. Vrátí získanou reputaci.
## shortcut: obrat dne se neukládá (uložení a načtení ho vynuluje), stačí, dokud je strop +2 za den.
func trade(gold: int) -> int:
	if chapter != 2 or gold <= 0:
		return 0
	if trade_day != Day.day:
		trade_day = Day.day
		turnover = 0
		trade_rep = 0
	turnover += gold
	var gained := 0
	while turnover >= TRADE_STEP and trade_rep < TRADE_CAP:
		turnover -= TRADE_STEP
		trade_rep += 1
		gained += Reputation.add("merchants", 1)
	return gained


## Kolik má hrdina předmětu v batohu a v truhle dohromady (výroba, úkoly; truhla platí jen v kapitole 2).
func total(id: String) -> int:
	return Inventory.count(id) + (chest.get(id, 0) if chapter == 2 else 0)


## Odebere předmět nejdřív z batohu, pak z truhly. Vrátí false a nic nezmění, když ho tolik není.
func take(id: String, amount: int) -> bool:
	if amount <= 0 or total(id) < amount:
		return false
	var from_bag := mini(amount, Inventory.count(id))
	if from_bag > 0:
		Inventory.remove(id, from_bag)
	if amount > from_bag:
		chest[id] -= amount - from_bag
		if chest[id] <= 0:
			chest.erase(id)
		changed.emit()
	return true


func chest_used() -> int:
	var n := 0
	for id in chest:
		n += ceili(chest[id] / float(Inventory.STACK))
	return n


## Uloží předmět z batohu do truhly (kusy vybavení zatím ne). Vrátí false, když není místo.
func store(id: String, amount: int) -> bool:
	if ItemData.is_gear(id) or amount <= 0 or Inventory.count(id) < amount:
		return false
	var before := chest_used()
	chest[id] = chest.get(id, 0) + amount
	if chest_used() > CHEST_SLOTS and chest_used() > before:
		chest[id] -= amount
		if chest[id] <= 0:
			chest.erase(id)
		return false
	Inventory.remove(id, amount)
	changed.emit()
	return true


## Vezme předmět z truhly do batohu. Vrátí false, když se do batohu nevejde.
func fetch(id: String, amount: int) -> bool:
	if amount <= 0 or chest.get(id, 0) < amount or not Inventory.add(id, amount):
		return false
	chest[id] -= amount
	if chest[id] <= 0:
		chest.erase(id)
	changed.emit()
	return true


## Dílny vesnice jsou zdarma, vybavení se platí v denní platbě starostovi (uživatel 11. 12. 2026): 5 zl, o 1 zl míň za každých
## 10 u výrobců, zdarma od 50. Při záporné reputaci u výrobců jsou dílny zavřené. Hájovna je vždy zdarma.
const FEE := 4
const FEE_PLACES := ["kovarna", "kozeluzna", "hostinec", "bylinkarka"]


## Denní platba: nájem a vybavení.
func tax() -> int:
	return TAX + fee()


func fee() -> int:
	return 0 if Hero.has_perk("regular") else maxi(0, FEE - Reputation.crafters / 10)  # Dílenská známost: vybavení zdarma


## "" = smí k pracovišti, "closed" = zavřeno.
func fee_state(place: String) -> String:
	if chapter != 2 or not place in FEE_PLACES:
		return ""
	if Reputation.crafters < 0:
		return "closed"
	return ""


## Pokácené stromy: "mapa:x,y" -> den. Strom se obnoví další den (docs: inventar-a-vyroba, Dřevo a Kácení).
var chopped := {}  ## také poražení kanci na mapě lesa (stejný klíč mapa:x,y)
## Stolní nářadí v hájovně (koupené jednou, nezabírá místo): "carpentry", "stone".
var kits := []
## Nábytek hájovny: "bed" = pohodlná postel (+1 energie ráno).
var furniture := {}
var permit := false
var mine_day := 0  ## den, kdy hrdina naposledy vstoupil do dolu (platí celý den)
var mine_mode := ""  ## "pay" nebo "tithe" v den mine_day, zároveň poslední volba (nabídne se první)
var tithe_ore := 0  ## ruda vytěžená dnes v režimu odvodu, polovina se odvede při odchodu
var tent_q := 0  ## nejlepší vyrobený stan (kvalita), 0 = žádný
var farm_day := -1  ## statek (K2-M6): den poslední pomoci na poli
var church := {}  ## kostel Svitu (K2-M6): den poslední modlitby, daru a léčení {"pray": den, "give": den, "heal": den, "handin": den, "stone": den, "cleansed": počet očištění}


## Kolik spánek ve stanu doplní: Normální 70 %, každá kvalita ±10 %, nejvýš 90 % (rozhodl uživatel 10. 12. 2026, plných 100 % jen postel).
func has_permit() -> bool:
	return permit and Reputation.mayor >= 0


func in_mine(path: String) -> bool:
	return MINE_LEVELS.has(path)


func mine_discount() -> float:
	return (1.0 - 0.05 * clampi(Reputation.mayor / 10, 0, 5)) * (2.0 / 3.0 if Hero.has_perk("steward_trust") else 1.0)  # Důvěra správce: o třetinu míň


## Denní poplatek: 40 % očekávaného výnosu (žíly × výnos žíly × cena rudy), se slevou, aspoň 1 zl.
func mine_fee(veins: int, ore_yield: int) -> int:
	return maxi(1, roundi(veins * ore_yield * ItemData.ITEMS.ore.sell * FEE_SHARE * mine_discount()))


## Kolik rudy se při odchodu odvede.
func tithe_due() -> int:
	return floori(tithe_ore * TITHE_SHARE * mine_discount()) if mine_mode == "tithe" and mine_day == Day.day else 0


func tent_rest() -> float:
	return clampf(0.7 + 0.1 * (tent_q - Gear.NORMAL), 0.5, 0.9)
const KIT_PRICE := 30
## Učitelé nových řemesel: postava -> [řemeslo, sada na stůl ("" = pracoviště má učitel)].
const TEACH := {"NPC_SMITH": ["carpentry", "carpentry"], "NPC_HERBALIST": ["alchemy", ""], "NPC_STONEMASON": ["stonework", "stone"]}
const LESSON_PRICE := 10  ## lekce nového řemesla u učitele


func tree_key(cell: Vector2i, map_path: String) -> String:
	return "%s:%d,%d" % [map_path.get_file().get_basename(), cell.x, cell.y]


func can_chop(key: String) -> bool:
	return chopped.get(key, -1) != Day.day


func to_save() -> Dictionary:
	return {"chapter": chapter, "chest": chest, "debt": debt, "tax_from": tax_from, "window_start": window_start, "reported": reported, "start_day": start_day, "chopped": chopped, "kits": kits, "furniture": furniture, "tent_q": tent_q, "permit": permit, "mine_day": mine_day, "mine_mode": mine_mode, "tithe_ore": tithe_ore, "glut": glut, "church": church, "farm_day": farm_day}


## null = uložená hra z doby před kapitolou 2.
func can_load(d) -> bool:
	return d == null or (d is Dictionary and (d.get("chapter", 1) is int or d.get("chapter", 1) is float) and d.get("chest", {}) is Dictionary)


func load_state(d) -> void:
	reset()
	if d == null:
		return
	chapter = clampi(int(d.get("chapter", 1)), 1, 2)
	for id in d.get("chest", {}):
		if ItemData.ITEMS.has(id) and not ItemData.is_gear(id) and int(d.chest[id]) > 0:
			chest[id] = int(d.chest[id])
	debt = maxi(0, int(d.get("debt", 0)))
	tax_from = int(d.get("tax_from", 0))
	if d.get("glut") is Dictionary:
		for k in d.glut:
			if ItemData.ITEMS.has(k) and int(d.glut[k]) > 0:
				glut[k] = int(d.glut[k])
	window_start = int(d.get("window_start", 0))
	reported = d.get("reported", false) == true
	start_day = int(d.get("start_day", 0))
	if d.get("chopped") is Dictionary:
		for k in d.chopped:
			chopped[str(k)] = int(d.chopped[k])
	if d.get("kits") is Array:
		for k in d.kits:
			if k in ["carpentry", "stone"] and not k in kits:
				kits.append(k)
	permit = d.get("permit", false) == true
	if d.get("farm_day") is int or d.get("farm_day") is float:
		farm_day = int(d.farm_day)
	if d.get("church") is Dictionary:
		for k in d.church:
			if k in ["pray", "give", "heal", "handin", "stone", "cleansed"] and (d.church[k] is int or d.church[k] is float):
				church[k] = int(d.church[k])
	mine_day = int(d.get("mine_day", 0)) if (d.get("mine_day", 0) is int or d.get("mine_day", 0) is float) else 0
	mine_mode = d.get("mine_mode", "") if d.get("mine_mode", "") in ["", "pay", "tithe"] else ""
	tithe_ore = maxi(0, int(d.get("tithe_ore", 0))) if (d.get("tithe_ore", 0) is int or d.get("tithe_ore", 0) is float) else 0
	if d.get("tent_q") is int or d.get("tent_q") is float:
		tent_q = clampi(int(d.tent_q), 0, 6)
	if d.get("furniture") is Dictionary:
		for k in d.furniture:
			furniture[str(k)] = d.furniture[k] == true
	changed.emit()
