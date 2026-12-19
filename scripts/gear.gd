extends Node
## Vybavení hrdiny (autoload "Gear"): kusy s kvalitou a odolností, sloty a jejich účinky.
## Docs: inventar-a-vyroba (Vybavení kapitoly 1, Kvalita, Odolnost). Katalog kusů je v ItemData.ITEMS (kind "gear").

signal changed

const SLOTS := ["head", "body", "cloak", "legs", "hands", "tool", "talisman", "ring1", "ring2", "ring3", "ring4", "ring5"]
const CURSE_FAVOR := 3  ## nasazení prokletého kusu: přízeň −3 (jednou za kus)
const RINGS := ["ring1", "ring2", "ring3", "ring4", "ring5"]
const ENDURANCE_MAX := 2  ## Prstenů vytrvalosti na sobě nejvýš
const NORMAL := 4  ## kvalita Normální, strop kapitoly 1
## Kvalita 1..10: odolnost v % základu, bonus hlavního účinku.
const QUALITY := [
	{"name": "Q_SCRAP", "dur": 40, "bonus": 0}, {"name": "Q_BAD", "dur": 60, "bonus": 0}, {"name": "Q_WEAK", "dur": 80, "bonus": 0},
	{"name": "Q_NORMAL", "dur": 100, "bonus": 0}, {"name": "Q_GOOD", "dur": 125, "bonus": 0}, {"name": "Q_EXCELLENT", "dur": 150, "bonus": 1},
	{"name": "Q_MASTER", "dur": 180, "bonus": 1}, {"name": "Q_SUPERB", "dur": 210, "bonus": 2}, {"name": "Q_LEGEND", "dur": 250, "bonus": 2},
	{"name": "Q_MYTHIC", "dur": 300, "bonus": 3}]

var owned: Array[Dictionary] = []  ## {uid, id, q, dur, max}; dur -1 = nezničitelný
var equipped := {}  ## slot -> uid
var _next := 1
var rng := RandomNumberGenerator.new()  ## který kus zbroje zásah opotřebí


func _init() -> void:
	reset()


func reset() -> void:
	owned = []
	equipped = {}
	_next = 1
	for id in ["prison_shirt", "wooden_clogs", "prison_pickaxe"]:
		equip(_make(id, NORMAL).uid)


func _make(id: String, q: int) -> Dictionary:
	var base: int = ItemData.ITEMS[id].get("dur", -1)
	var m := -1 if base < 0 else maxi(1, roundi(base * QUALITY[q - 1].dur / 100.0))
	var p := {"uid": _next, "id": id, "q": q, "dur": m, "max": m}
	_next += 1
	owned.append(p)
	return p


func piece(uid: int) -> Dictionary:
	for p in owned:
		if p.uid == uid:
			return p
	return {}


## Přidá kus do inventáře. False, když není místo (Inventory.slots()). src = suroviny vložené při výrobě (pro rozebírání).
func add_piece(id: String, q := NORMAL, src := {}, overfill := false) -> bool:
	if not ItemData.ITEMS.has(id) or ItemData.ITEMS[id].kind != "gear" or (not overfill and Inventory.used_slots() >= Inventory.slots()):
		return false
	var p := _make(id, clampi(q, 1, 10))
	if not src.is_empty():
		p.src = src
	changed.emit()
	return true


## Nenasazené kusy v inventáři.
func bag() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for p in owned:
		if not p.uid in equipped.values():
			out.append(p)
	return out


func bag_count(id := "") -> int:
	return bag().filter(func(p): return id == "" or p.id == id).size()


## Odebere nenasazený kus (nejhorší kvalitu jako první).
func remove_piece(id: String) -> bool:
	var best: Dictionary = {}
	for p in bag():
		if p.id == id and (best.is_empty() or p.q < best.q):
			best = p
	if best.is_empty():
		return false
	owned.erase(best)
	changed.emit()
	return true


func slot_of(uid: int) -> String:
	for s in equipped:
		if equipped[s] == uid:
			return s
	return ""


## Nasadí kus do jeho slotu (prsten do prvního volného, jinak vymění první). False, když nejde.
func equip(uid: int) -> bool:
	var p := piece(uid)
	if p.is_empty() or slot_of(uid) != "":
		return false
	var slot: String = ItemData.ITEMS[p.id].slot
	if slot == "ring":
		if ItemData.ITEMS[p.id].get("energy", 0) > 0 and _endurance_worn() >= ENDURANCE_MAX:
			return false
		slot = ""
		for r in RINGS:
			if not equipped.has(r):
				slot = r
				break
		if slot == "":
			return false
	equipped[slot] = uid
	if ItemData.ITEMS[p.id].get("cursed", false) and not p.get("clean", false):  # prokletý předmět: kletba do očištění u kněžky, přízeň −3 za kus (docs: dalsi-plany 9.12)
		Hero.cursed = true
		if not p.get("worn", false):
			p.worn = true
			Reputation.favor = clampi(Reputation.favor - CURSE_FAVOR, Reputation.MIN, Reputation.MAX)
		Quests.report("wear_figurine")
	changed.emit()
	return true


func unequip(slot: String) -> bool:
	if not equipped.has(slot) or Inventory.used_slots() >= Inventory.slots():
		return false
	equipped.erase(slot)
	changed.emit()
	return true


func _endurance_worn() -> int:
	var n := 0
	for s in RINGS:
		if equipped.has(s) and ItemData.ITEMS[piece(equipped[s]).id].get("energy", 0) > 0:
			n += 1
	return n


## Nasazené kusy, které fungují (rozbité nedávají nic).
func working() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for s in equipped:
		var p := piece(equipped[s])
		if not p.is_empty() and p.dur != 0:
			out.append(p)
	return out


func _sum(key: String) -> int:
	var n := 0
	for p in working():
		n += value(p, stat(p, key), key in ["def", "zone"])
	return n


## Výztuž kožených kusů (kapitola 2, docs: inventar-a-vyroba): druhý slot materiálu v receptu přidá i ubere statistiky.
const REIN := {"copper_wire": {"def": 1, "points": {"obr": -1}}, "copper_plate": {"def": 2, "points": {"obr": -2}}, "rag": {"mana": 1, "def": -1}}


## Číslo statistiky kusu před kvalitou: katalog + výztuž.
static func stat(p: Dictionary, key: String) -> int:
	return ItemData.ITEMS[p.id].get(key, 0) + REIN.get(p.get("rein", ""), {}).get(key, 0)


## Body vlastností kusu před kvalitou: katalog + výztuž.
static func points_of(p: Dictionary) -> Dictionary:
	var out: Dictionary = ItemData.ITEMS[p.id].get("points", {}).duplicate()
	var r: Dictionary = REIN.get(p.get("rein", ""), {}).get("points", {})
	for s in r:
		out[s] = out.get(s, 0) + r[s]
	return out


## Číslo statistiky kusu po kvalitě: od Výborné +1 až +3 k Obraně a zóně, od kapitoly 2 Špatná −1 a Zmetek −2 ke všem číselným
## statistikám kusu (docs: inventar-a-vyroba, Záporné efekty kvality). Kapitola 1 se nemění.
static func value(p: Dictionary, base: int, main := false) -> int:
	if base == 0 or p.is_empty():
		return base
	var q: int = p.q
	if q <= 2 and not Hero.craft_sub.is_empty():
		return base - (3 - q)
	return base + (QUALITY[q - 1].bonus if base > 0 and main else 0)


func defense() -> int:
	return _sum("def")


func zone_bonus() -> int:  ## procentní body zelené zóny těžby
	return _sum("zone")


func energy_bonus() -> int:
	return _sum("energy")


func mining_bonus() -> int:  ## + úroveň těžby při těžbě (lepší krumpáče: silnější údery, širší zóna)
	return _sum("mining")


## Síla navíc při Úderu (lepší krumpáče, rozhodl uživatel 7. 12. 2026): Pevný +1, Mistrovský +2.
func strike_bonus() -> int:
	return _sum("strike")


func mana_bonus() -> int:  ## maximum many (šamanský plášť)
	return _sum("mana")


## Kus rovnou na sebe (odměna, která se nevejde do plného inventáře).
func give_worn(id: String) -> void:
	equip(_make(id, NORMAL).uid)


## Dílčí body vlastnosti z prstenů, amuletu a vesty.
func stat_points(stat: String) -> int:
	var n := 0
	for p in working():
		n += value(p, points_of(p).get(stat, 0))
	return n


func _wear(slots: Array, amount := 1) -> void:
	for s in slots:
		if equipped.has(s):
			var p := piece(equipped[s])
			if p.dur > 0:
				p.dur = maxi(0, p.dur - amount)
	changed.emit()


## Po boji: každý přijatý zásah ubere 1 jednomu náhodnému kusu oblečení a zbroje, který ještě drží (uživatel 11. 12. 2026; dřív všem čtyřem).
func wear_battle(c: Combatant) -> void:
	for i in c.hits_taken:
		var hit := ["head", "body", "legs", "hands"].filter(func(sl): return equipped.has(sl) and piece(equipped[sl]).dur > 0)
		if not hit.is_empty():
			_wear([hit[rng.randi() % hit.size()]])
	c.hits_taken = 0


func wear_mine() -> void:
	_wear(["hands"])


func wear_night() -> void:
	_wear(RINGS)


func to_save() -> Dictionary:
	return {"owned": owned, "equipped": equipped, "next": _next}


func can_load(d) -> bool:
	return d == null or (d is Dictionary and d.get("owned") is Array and d.get("equipped") is Dictionary)


func load_state(d) -> void:
	reset()
	if d == null:
		return
	owned = []
	equipped = {}
	for p in d.owned:
		if p is Dictionary and ItemData.ITEMS.has(p.get("id", "")) and ItemData.ITEMS[p.id].kind == "gear":
			var q := clampi(int(p.get("q", NORMAL)), 1, 10)
			var m := int(p.get("max", -1)) if ItemData.ITEMS[p.id].has("dur") else -1  # kus bez odolnosti (krumpáč ze starší hry) je nezničitelný
			var piece := {"uid": int(p.uid), "id": p.id, "q": q, "dur": clampi(int(p.get("dur", m)), -1, maxi(m, -1)), "max": m}
			if REIN.has(p.get("rein", "")):
				piece.rein = p.rein
			if p.get("clean") == true:
				piece.clean = true  # očištěný u kněžky
			if p.get("worn") == true:
				piece.worn = true  # prokletý kus už jednou nasazený (přízeň se znovu nebere)
			if p.get("src") is Dictionary:
				piece.src = {}
				for item in p.src:
					if ItemData.ITEMS.has(item):
						piece.src[item] = clampi(int(p.src[item]), 0, 99)
			owned.append(piece)
	for s in d.equipped:
		if s in SLOTS and not piece(int(d.equipped[s])).is_empty():
			equipped[s] = int(d.equipped[s])
	_next = maxi(int(d.get("next", 1)), owned.size() + 1)
	for p in owned:
		_next = maxi(_next, p.uid + 1)
	changed.emit()


## Oprava: obnoví odolnost na (snížené) maximum. Každá oprava sníží maximum o 10 % (Pečlivá oprava o 5 %), zaokrouhleno nahoru.
func repair(uid: int, careful := false, accuracy := 1.0, keep_max := false) -> bool:
	var p := piece(uid)
	if p.is_empty() or p.max < 0 or p.dur >= p.max:
		return false
	if not keep_max:
		p.max = maxi(1, p.max - ceili(p.max * (0.05 if careful else 0.10)))
	p.dur = clampi(p.dur + roundi((p.max - p.dur) * accuracy), 0, p.max)
	changed.emit()
	return true
