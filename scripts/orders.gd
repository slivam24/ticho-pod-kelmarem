extends Node
## Zakázky (autoload "Orders"): stráže a spoluvězni zadávají výrobu kusů s limitem ve dnech (docs: inventar-a-vyroba, Prodej a zakázky).
## Nejvýš 2 aktivní (od Charisma +3 tři), limit ubývá při spánku v posteli, splnění +2 (+1 za kvalitu Normální), nesplnění −2 u skupiny zadavatele.

const MAX_ACTIVE := 2
## Charisma (docs: další plány 2.4): odměna +3 % za bod, od +3 tři aktivní zakázky. Kvalita Dobrá: +25 % za kus a +1 reputace.
const CHA_REWARD := 0.03
const CHA_THIRD := 3
const GOOD_BONUS := 1.25


func max_active() -> int:
	return MAX_ACTIVE + (1 if Hero.mod("cha") >= CHA_THIRD else 0)
## giver = klíč jména postavy, group = reputace, items = {kus: počet}, min = nejnižší kvalita (3 Slabá, 4 Normální),
## craft = nejnižší úroveň Výroby, after = zakázka, která musí být hotová, rep = nejmenší reputace u zaměstnanců, day = nejdřív den.
const ORDERS := {
	"o1": {"giver": "NPC_MERCHANT_NAME", "group": "staff", "items": {"cloth_cap": 2}, "min": 3, "days": 4, "craft": 1, "day": 3},
	"o2": {"giver": "NPC_JIRKA", "group": "inmates", "items": {"leather_boots": 1}, "min": 3, "days": 6, "craft": 2},
	"o3": {"giver": "NPC_DORGAN", "group": "inmates", "items": {"ring_odl": 1}, "min": 4, "days": 6, "craft": 3, "quest": "q_pickaxe"},
	"o4": {"giver": "NPC_MERCHANT_NAME", "group": "staff", "items": {"rag_gloves": 2}, "min": 3, "days": 5, "craft": 1, "after": "o1"},
	"o5": {"giver": "NPC_DORGAN", "group": "inmates", "items": {"leather_gloves": 1}, "min": 3, "days": 6, "craft": 4, "after": "o3"},
	"o6": {"giver": "NPC_VALEK", "group": "staff", "items": {"leather_vest": 1}, "min": 3, "days": 8, "craft": 4, "rep": 10},
	"o7": {"giver": "NPC_VALEK", "group": "staff", "items": {"sturdy_vest": 1}, "min": 4, "days": 9, "craft": 7, "after": "o6"},
	# kapitola 2 (zatím, rozhodl Claude): kovář za výrobce, hostinský za obchodníky; jen kůže a měď, hadry ne (uživatel 11. 12. 2026)
	"o8": {"giver": "NPC_SMITH", "group": "crafters", "items": {"ring_odl": 1}, "min": 3, "days": 4, "craft": 3, "chapter": 2},
	"o9": {"giver": "NPC_SMITH", "group": "crafters", "items": {"ring_sil": 1}, "min": 4, "days": 5, "craft": 3, "chapter": 2, "after": "o8"},
	"o10": {"giver": "NPC_STRNAD", "group": "merchants", "items": {"leather_boots": 1}, "min": 3, "days": 6, "craft": 2, "chapter": 2},
	"o11": {"giver": "NPC_STRNAD", "group": "merchants", "items": {"leather_gloves": 1}, "min": 4, "days": 5, "craft": 4, "chapter": 2, "after": "o10"},
	# opakované zakázky kapitoly 2 (uživatel 11. 12. 2026, čísla rozhodl Claude): hlavní výdělek z výroby. Zadavatel po vyřízení
	# počká REPEAT_GAP dní, pak nabídne další (střídají se podle dne); platí PAY × hodnota kusu, víc než výkup v obchodě.
	"r1": {"giver": "NPC_SMITH", "group": "crafters", "items": {"ring_odl": 1}, "min": 4, "days": 3, "craft": 3, "chapter": 2, "repeat": true, "after": "o9"},
	"r2": {"giver": "NPC_SMITH", "group": "crafters", "items": {"ring_sil": 1}, "min": 4, "days": 3, "craft": 4, "chapter": 2, "repeat": true, "after": "o9"},
	"r3": {"giver": "NPC_SMITH", "group": "crafters", "items": {"ring_miner": 1}, "min": 4, "days": 3, "craft": 4, "chapter": 2, "repeat": true, "after": "o9"},
	"r4": {"giver": "NPC_STRNAD", "group": "merchants", "items": {"leather_boots": 1}, "min": 4, "days": 4, "craft": 2, "chapter": 2, "repeat": true, "after": "o11"},
	"r5": {"giver": "NPC_STRNAD", "group": "merchants", "items": {"leather_helmet": 1}, "min": 4, "days": 4, "craft": 3, "chapter": 2, "repeat": true, "after": "o11"},
	"r6": {"giver": "NPC_STRNAD", "group": "merchants", "items": {"leather_gloves": 1}, "min": 4, "days": 4, "craft": 4, "chapter": 2, "repeat": true, "after": "o11"},
}
const REPEAT_GAP := 2  ## dní mezi opakovanými zakázkami jednoho zadavatele
const PAY := 2.0  ## opakovaná zakázka platí dvojnásobek hodnoty kusu

var active := {}  ## id -> zbývající dny
var ended := {}  ## id -> den, kdy skončila (splněná i propadlá)
var last_end := {}  ## zadavatel -> den posledního vyřízení


func reset() -> void:
	active = {}
	ended = {}
	last_end = {}


func _init() -> void:
	reset()


func reward(id: String, qualities: Array) -> int:
	var total := 0
	var i := 0
	for piece in ORDERS[id]["items"]:
		for n in ORDERS[id]["items"][piece]:
			var q: int = qualities[i] if i < qualities.size() else Gear.NORMAL
			total += floori(Shop.PIECE_VALUE[piece] * (PAY if ORDERS[id].get("repeat") else 1.0) * (GOOD_BONUS if q > Gear.NORMAL else (1.0 if q == Gear.NORMAL else 0.75)))
			i += 1
	return floori(total * (1.0 + CHA_REWARD * maxi(0, Hero.mod("cha"))))


## Zakázka, kterou postava právě nabízí (nová, odemčená), nebo "".
func offered(giver: String) -> String:
	if active.size() >= max_active() or last_end.get(giver, 0) >= Day.day:
		return ""
	var repeats := []
	for id in ORDERS:
		var o: Dictionary = ORDERS[id]
		if o.giver != giver or active.has(id) or (ended.has(id) and not o.get("repeat")) or o.get("chapter", 1) != Village.chapter:
			continue
		if o.get("repeat") and (active.keys().any(func(a): return ORDERS[a].giver == giver) or last_end.get(giver, -REPEAT_GAP) > Day.day - REPEAT_GAP):
			continue
		if Hero.craft_level() < o.craft or Day.day < o.get("day", 0) or Reputation.staff < o.get("rep", -100):
			continue
		if o.has("after") and not ended.has(o.after):
			continue
		if o.has("quest") and Quests.status(o.quest) != "done":
			continue
		if o.get("repeat"):
			repeats.append(id)
			continue
		return id
	return repeats[Day.day % repeats.size()] if not repeats.is_empty() else ""  # opakované se střídají podle dne


func accept(id: String) -> void:
	active[id] = ORDERS[id].days


## Aktivní zakázka tohoto zadavatele, která jde odevzdat (v batohu jsou nové nenošené kusy dost dobré kvality), nebo "".
func deliverable(giver: String) -> String:
	for id in active:
		if ORDERS[id].giver == giver and not _pick(id).is_empty():
			return id
	return ""


## Aktivní zakázka tohoto zadavatele, na kterou zatím nic nesedí (pro připomenutí).
func pending(giver: String) -> String:
	for id in active:
		if ORDERS[id].giver == giver:
			return id
	return ""


## Kusy k odevzdání (nejhorší vyhovující první) jako pole uid, prázdné když nestačí.
func _pick(id: String) -> Array:
	var uids := []
	for piece in ORDERS[id]["items"]:
		var fit := Gear.bag().filter(func(p): return p.id == piece and p.q >= ORDERS[id].min and p.dur == p.max and not p.uid in uids)
		fit.sort_custom(func(a, b): return a.q < b.q)
		if fit.size() < ORDERS[id]["items"][piece]:
			return []
		for i in ORDERS[id]["items"][piece]:
			uids.append(fit[i].uid)
	return uids


## Odevzdá zakázku. Vrátí zlaťáky odměny, nebo −1, když nejde.
func deliver(id: String) -> int:
	var uids := _pick(id)
	if uids.is_empty() or not active.has(id):
		return -1
	var qs := []
	for uid in uids:
		qs.append(Gear.piece(uid).q)
		Gear.owned.erase(Gear.piece(uid))
	var gold := reward(id, qs)
	_finish(id)  # před signály: HUD se podle nich překreslí a zakázka v něm už nesmí být
	Gear.changed.emit()
	Inventory.gold += gold
	Inventory.changed.emit()
	Reputation.add(ORDERS[id].group, 2 + (1 if qs.all(func(q): return q >= 4) else 0) + (1 if qs.any(func(q): return q > Gear.NORMAL) else 0))
	return gold


func _finish(id: String) -> void:
	active.erase(id)
	ended[id] = Day.day
	last_end[ORDERS[id].giver] = Day.day


## Spánek v posteli: ubývá den, propadlé zakázky stojí reputaci. Vrátí hlášky.
func night() -> PackedStringArray:
	var lines := PackedStringArray()
	for id in active.keys():
		active[id] -= 1
		if active[id] <= 0:
			Reputation.add(ORDERS[id].group, -2)
			_finish(id)
			lines.append(tr("ORDER_FAILED") % order_text(id))
	return lines


func order_text(id: String) -> String:
	var parts := PackedStringArray()
	for piece in ORDERS[id]["items"]:
		parts.append("%d× %s" % [ORDERS[id]["items"][piece], tr(ItemData.ITEMS[piece].name)])
	return ", ".join(parts)


## Řádky pro HUD: kus, kvalita, zadavatel, zbývající dny.
func hud_text() -> String:
	var lines := PackedStringArray()
	for id in active:
		lines.append(tr("ORDER_HUD") % [order_text(id), tr(Gear.QUALITY[ORDERS[id].min - 1].name), tr(ORDERS[id].giver), active[id]])
	return "\n".join(lines)


func to_save() -> Dictionary:
	return {"active": active, "ended": ended, "last_end": last_end}


func can_load(d) -> bool:
	if d == null:
		return true
	return d is Dictionary and d.get("active", {}) is Dictionary and d.get("ended", {}) is Dictionary and d.get("last_end", {}) is Dictionary


func load_state(d) -> void:
	reset()
	if d == null:
		return
	for id in d.get("active", {}):
		if ORDERS.has(id):
			active[id] = int(d.active[id])
	for id in d.get("ended", {}):
		if ORDERS.has(id):
			ended[id] = int(d.ended[id])
	for g in d.get("last_end", {}):
		last_end[g] = int(d.last_end[g])
