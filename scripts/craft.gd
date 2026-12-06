extends Node
## Výroba (autoload "Craft"): recepty, podmínky, výsledek kroku podle přesnosti minihry (docs: inventar-a-vyroba, Výroba).
## Krok stojí 1 energii a nezačne, když by hrdina klesl na 0. Zkušenosti: zpracování 1, hotový kus 3 + úroveň receptu.

const ENERGY := 1
## Recepty: game = minihra, level = nejnižší úroveň Výroby, in = suroviny, out = zpracovaná surovina (počet) nebo piece = kus vybavení.
const RECIPES := {
	"tan": {"game": "drum", "level": 1, "in": {"rat_pelt": 1}, "out": {"tanned_leather": 1}},
	"smelt": {"game": "heat", "level": 2, "in": {"ore": 3}, "out": {"copper_brick": 1}},
	"draw": {"game": "tension", "level": 2, "in": {"copper_brick": 1}, "out": {"copper_wire": 2}},
	"steak": {"game": "heat", "level": 2, "in": {"rat_meat": 1}, "out": {"rat_steak_1": 1}, "food": true},
	"cloth_cap": {"game": "stitch", "level": 1, "in": {"rag": 4}, "piece": "cloth_cap"},
	"rag_gloves": {"game": "stitch", "level": 1, "in": {"rag": 3}, "piece": "rag_gloves"},
	"leather_boots": {"game": "stitch", "level": 2, "in": {"tanned_leather": 3}, "piece": "leather_boots"},
	"leather_helmet": {"game": "stitch", "level": 3, "in": {"tanned_leather": 3}, "piece": "leather_helmet"},
	"leather_vest": {"game": "stitch", "level": 4, "in": {"tanned_leather": 5}, "piece": "leather_vest"},
	"leather_gloves": {"game": "stitch", "level": 4, "in": {"tanned_leather": 2}, "piece": "leather_gloves"},
	"sturdy_vest": {"game": "stitch", "level": 7, "in": {"tanned_leather": 6, "copper_wire": 2}, "piece": "sturdy_vest"},
	"ring_odl": {"game": "ring", "level": 3, "in": {"copper_wire": 4}, "piece": "ring_odl"},
	"ring_sil": {"game": "ring", "level": 4, "in": {"copper_wire": 4}, "piece": "ring_sil"},
	"ring_endurance": {"game": "ring", "level": 5, "in": {"copper_wire": 4}, "piece": "ring_endurance"},
	"ring_obr": {"game": "ring", "level": 5, "in": {"copper_wire": 4}, "piece": "ring_obr"},
	"ring_mdr": {"game": "ring", "level": 6, "in": {"copper_wire": 4}, "piece": "ring_mdr"},
	"ring_int": {"game": "ring", "level": 7, "in": {"copper_wire": 4}, "piece": "ring_int"},
	"ring_miner": {"game": "ring", "level": 4, "in": {"copper_wire": 4}, "piece": "ring_miner"},
	"ring_guard": {"game": "ring", "level": 6, "in": {"copper_wire": 4}, "piece": "ring_guard"},
	"ring_mana": {"game": "ring", "level": 7, "in": {"copper_wire": 4}, "piece": "ring_mana"},
	"ring_cha": {"game": "ring", "level": 8, "in": {"copper_wire": 4}, "piece": "ring_cha"},
}
## Materiál a minihra opravy u stolu (kus bez záznamu opravuje jen Lubor za zlaťáky).
const REPAIR := {
	"cloth_cap": ["rag", "stitch"], "rag_gloves": ["rag", "stitch"],
	"leather_boots": ["tanned_leather", "stitch"], "leather_helmet": ["tanned_leather", "stitch"], "leather_vest": ["tanned_leather", "stitch"],
	"leather_gloves": ["tanned_leather", "stitch"], "sturdy_vest": ["tanned_leather", "stitch"],
	"ring_odl": ["copper_wire", "ring"], "ring_sil": ["copper_wire", "ring"], "ring_endurance": ["copper_wire", "ring"],
	"ring_obr": ["copper_wire", "ring"], "ring_mdr": ["copper_wire", "ring"], "ring_int": ["copper_wire", "ring"], "ring_cha": ["copper_wire", "ring"],
	"ring_miner": ["copper_wire", "ring"], "ring_guard": ["copper_wire", "ring"], "ring_mana": ["copper_wire", "ring"],
}
## Událost stopy V: recept -> [událost, nejmenší kvalita]. Zpracování (cihla) se počítá podle přesnosti stejně.
const EVENTS := {"cloth_cap": "craft_cap", "smelt": "craft_brick", "leather_gloves": "craft_gloves", "ring_endurance": "craft_ring"}
const MIN_QUALITY_EVENT := 3  ## Slabá


## Kvalita 1 až 4 z přesnosti 0 až 1 (docs: Kvalita, výsledek minihry).
func quality_of(accuracy: float) -> int:
	var pct := accuracy * 100.0
	if pct < 30.0:
		return 1
	if pct < 55.0:
		return 2
	return 3 if pct < 80.0 else 4


## "" = jde začít, jinak klíč textu s důvodem.
func missing(id: String) -> String:
	var r: Dictionary = RECIPES[id]
	if Hero.craft_level() < r.level:
		return "CRAFT_NEED_LEVEL"
	for item in r["in"]:
		if Inventory.count(item) < r["in"][item]:
			return "CRAFT_NEED_ITEMS"
	if Hero.c.energy < ENERGY + 1:
		return "CRAFT_NEED_ENERGY"
	if r.has("piece") and Inventory.used_slots() >= Inventory.SLOTS:
		return "CRAFT_NEED_SPACE"
	return ""


## Provede krok po minihře: odebere suroviny a energii, dá výsledek a zkušenosti. Vrátí {quality, text}; prázdný slovník, když nejde.
func finish(id: String, accuracy: float) -> Dictionary:
	if missing(id) != "":
		return {}
	var r: Dictionary = RECIPES[id]
	for item in r["in"]:
		Inventory.remove(item, r["in"][item])
	Hero.c.energy -= ENERGY
	var q := quality_of(accuracy)
	var out := {"quality": q}
	if r.has("food"):
		out.item = "rat_steak_%d" % q
		Inventory.add(out.item)
		Hero.add_craft_xp(2)
	elif r.has("piece"):
		Gear.add_piece(r.piece, q)
		Hero.add_craft_xp(3 + r.level)
		out.item = r.piece
	else:
		for item in r.out:
			Inventory.add(item, r.out[item])
		Hero.add_craft_xp(1)
		out.item = r.out.keys()[0]
	if EVENTS.has(id) and q >= MIN_QUALITY_EVENT:
		Quests.report(EVENTS[id])
	return out


func repair_info(piece_id: String) -> Array:
	return REPAIR.get(piece_id, [])


## Oprava u stolu: 1 materiál a 1 energie, obnoví odolnost podle přesnosti. Maximum klesne o 10 % (po V3 o 5 %).
func repair(uid: int, accuracy: float) -> bool:
	var p := Gear.piece(uid)
	if p.is_empty() or not REPAIR.has(p.id) or p.dur >= p.max or Hero.c.energy < ENERGY + 1:
		return false
	var mat: String = REPAIR[p.id][0]
	if not Inventory.remove(mat):
		return false
	Hero.c.energy -= ENERGY
	Gear.repair(uid, Quests.status("q_v3") == "done", accuracy)
	if p.id == "cloth_cap" and accuracy * 100.0 >= 55.0:
		Quests.report("repair_cap")
	return true
