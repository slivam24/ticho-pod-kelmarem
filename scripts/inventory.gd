extends Node
## Inventář hrdiny (autoload "Inventory"): id předmětu -> počet.

signal changed

var items := {}
var rng := RandomNumberGenerator.new()  ## účinek lektvarů (robot si nastaví seed)
var gold := 0  ## zlaťáky
const SLOTS := 24  ## základ míst v inventáři (stack surovin do 99 je jedno místo, vybavení po kusech)
const STRENGTH_SLOT := 2  ## +1 místo za každé 2 body Síly (docs: Vlastnosti, Síla)


## Míst v batohu: základ a Síla (záporná nic nebere).
func slots() -> int:
	return SLOTS + maxi(0, Hero.mod("sil")) / STRENGTH_SLOT
const STACK := 99


func count(id: String) -> int:
	if ItemData.is_gear(id):
		return Gear.bag_count(id)
	return items.get(id, 0)


## Přidá předmět, vrátí false, když není místo (vybavení po kusech, suroviny vždy zaplní stávající stack).
## overfill: věc, kterou hra dává sama (kořist, nález, ruda, odměna), se vejde i do plného batohu, jinak by se ztratila.
## Přeplněný batoh hra zná (Síla z jídla do rána): nic se nekoupí ani nevyrobí, dokud hráč neuvolní místo.
func add(id: String, amount := 1, overfill := false) -> bool:
	if not ItemData.ITEMS.has(id) or amount <= 0:
		return false
	if ItemData.is_gear(id):
		for i in amount:
			if not Gear.add_piece(id, Gear.NORMAL, {}, overfill):
				return false
		changed.emit()
		return true
	var before := used_slots()
	items[id] = count(id) + amount
	if not overfill and used_slots() > slots() and used_slots() > before:
		items[id] -= amount
		if items[id] <= 0:
			items.erase(id)
		return false
	changed.emit()
	return true


func remove(id: String, amount := 1) -> bool:
	if ItemData.is_gear(id):
		if amount != 1 or not Gear.remove_piece(id):
			return false
		changed.emit()
		return true
	if amount <= 0 or count(id) < amount:
		return false
	items[id] -= amount
	if items[id] == 0:
		items.erase(id)
	changed.emit()
	return true


## Obsazená místa: stacky surovin a nenasazené vybavení. Úkolové věci místo nezabírají:
## jinak by se při plném batohu ztratily a úkol by nešel odevzdat.
func used_slots() -> int:
	var n: int = Gear.bag().size()
	for id in items:
		if ItemData.ITEMS.get(id, {}).get("kind", "") != "quest":
			n += ceili(items[id] / float(STACK))
	return n


## Použitelné předměty, které hrdina má (pro menu Předmět v boji).
func consumables() -> Array[String]:
	var out: Array[String] = []
	for id in items:
		if ItemData.usable(id):
			out.append(id)
	return out


## Použití mimo boj. Vrátí řádky s výsledkem, nebo prázdné, když nejde použít.
func use(id: String, target: Combatant) -> PackedStringArray:
	if ItemData.ITEMS.has(id) and ItemData.ITEMS[id].has("light") and count(id) > 0:  # svítivka
		if Day.glow:
			return PackedStringArray([tr("ITEM_LIGHT_ON")])
		remove(id)
		Day.glow = true
		return PackedStringArray([tr("ITEM_LIGHT_USED")])
	if ItemData.ITEMS.has(id) and ItemData.ITEMS[id].kind == "food" and count(id) > 0:
		if not Day.can_snack():
			return PackedStringArray([tr("FOOD_FULL")])
		remove(id)
		return Day.eat_food(id)
	if ItemData.usable(id) and count(id) > 0 and ItemData.is_full(id, target):
		return PackedStringArray([tr("ITEM_FULL")])
	if not ItemData.usable(id) or not remove(id):
		return PackedStringArray()
	return ItemData.apply(id, target, rng)


func reset() -> void:
	items = {}
	gold = 0
	changed.emit()


func can_load(d) -> bool:
	return d == null or (d is Dictionary and d.values().all(func(v): return v is int or v is float))


## Neznámé předměty se přeskočí (např. ze starší verze hry).
func load_state(d) -> void:
	items = {}
	if d != null:
		for id in d:
			if ItemData.ITEMS.has(id) and int(d[id]) > 0:
				items[id] = int(d[id])
	changed.emit()
