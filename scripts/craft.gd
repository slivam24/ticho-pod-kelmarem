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
	"mushroom_soup": {"game": "heat", "level": 2, "in": {"cave_bolete": 3}, "out": {"mushroom_soup": 1}},
	"mushroom_brew": {"game": "heat", "level": 2, "in": {"cave_bolete": 2}, "out": {"mushroom_brew": 1}},
	"glow_tonic": {"game": "heat", "level": 2, "in": {"glowcap": 3}, "out": {"glow_tonic": 1}},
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


## Dávky (docs: další plány 2.3, schválil uživatel 7. 12. 2026): kolik kusů jedna minihra a 1 energie zpracuje podle úrovně Výroby.
const BATCH_PROCESS := [[7, 5], [4, 3], [2, 2], [1, 1]]  ## [od úrovně, dávka] zpracování (cihla, drát, kůže)
const BATCH_PIECE := [[7, 3], [4, 2], [1, 1]]  ## hotové kusy (jen stejný recept)
const BATCH_NARROW := 0.1  ## o tolik se zúží okno minihry za každý další hotový kus
const FULL_BATCH := 0.8  ## od této přesnosti se povede celá dávka zpracování, pod ní poměrná část (aspoň 1)
## Bonusy po kroku (docs: další plány 2.2): 5 % za bod modifikátoru, strop 30 %, záporný = 0.
const BONUS_PER_POINT := 0.05
const BONUS_CAP := 0.30
const MASTER_BASE := 0.10  ## Mistrovské dílo: 10 % + 5 % za bod Inteligence, jen od přesnosti 95 %
const MASTER_ACC := 0.95

var rng := RandomNumberGenerator.new()


## Pracoviště v dílně (docs: inventar-a-vyroba, Dílna a pracoviště): káď a rám, šicí stůl, výheň, kovadlina, pec.
## Pracovní stůl (bench) drží opravy na stole a tabuli zakázek, Lubor (lubor) opravy za zlaťáky a lekce.
const STATIONS := ["tanning", "sewing", "forge", "anvil", "oven", "bench"]
const GAME_STATION := {"drum": "tanning", "stitch": "sewing", "tension": "anvil", "ring": "anvil"}


## Vaří se v peci (steak, houby), ne taví ve výhni.
func is_cooking(id: String) -> bool:
	return RECIPES[id].game == "heat" and not RECIPES[id]["in"].has("ore")


func station(id: String) -> String:
	if RECIPES[id].game == "heat":
		return "oven" if is_cooking(id) else "forge"
	return GAME_STATION[RECIPES[id].game]


## Kde řetězec pokračuje po výrobě předmětu (vydělaná kůže → šicí stůl, cihla → kovadlina), "" když nikde.
func next_station(item: String) -> String:
	for id in RECIPES:
		if RECIPES[id]["in"].has(item) and Hero.craft_level() >= RECIPES[id].level:
			return station(id)
	return ""


## Zpracování suroviny (ne jídlo, ne hotový kus).
func is_process(id: String) -> bool:
	return RECIPES[id].has("out") and not RECIPES[id].has("food")


## Největší dávka receptu podle úrovně Výroby a toho, kolik má hráč surovin (a místa u hotových kusů).
func batch_max(id: String) -> int:
	var r: Dictionary = RECIPES[id]
	if r.has("food"):
		return 1
	var n := 1
	for row in (BATCH_PROCESS if is_process(id) else BATCH_PIECE):
		if Hero.craft_level() >= row[0]:
			n = row[1]
			break
	for item in r["in"]:
		n = mini(n, Inventory.count(item) / r["in"][item])
	if r.has("piece"):
		n = mini(n, Inventory.SLOTS - Inventory.used_slots())
	return maxi(1, n)


## Zúžení okna minihry pro dávku hotových kusů.
func narrow_for(id: String, count: int) -> float:
	return 1.0 if is_process(id) else maxf(0.5, 1.0 - BATCH_NARROW * (count - 1))


func bonus_chance(stat: String) -> float:
	return clampf(BONUS_PER_POINT * Hero.mod(stat), 0.0, BONUS_CAP)


func master_chance() -> float:
	return clampf(MASTER_BASE + BONUS_PER_POINT * maxi(0, Hero.mod("int")), 0.0, BONUS_CAP)


## Šance bonusů, které u receptu platí: [klíč textu, šance 0 až 1].
func bonuses(id: String) -> Array:
	var r: Dictionary = RECIPES[id]
	var out := [["CRAFT_BONUS_SMOOTH", bonus_chance("int")]]
	if is_process(id) or r.get("game") == "stitch":
		out.append(["CRAFT_BONUS_NO_WASTE", bonus_chance("obr")])
	if is_process(id):
		out.append(["CRAFT_BONUS_SPIRIT", bonus_chance("mdr")])
	if r.has("piece"):
		out.append(["CRAFT_BONUS_MASTER", master_chance()])
	return out


## Kolik kusů dávky zpracování se povede při dané přesnosti.
static func batch_success(count: int, accuracy: float) -> int:
	return count if accuracy >= FULL_BATCH else clampi(roundi(count * accuracy / FULL_BATCH), 1, count)


## "" = jde začít, jinak klíč textu s důvodem.
func missing(id: String, count := 1) -> String:
	var r: Dictionary = RECIPES[id]
	if Hero.craft_level() < r.level:
		return "CRAFT_NEED_LEVEL"
	for item in r["in"]:
		if Inventory.count(item) < r["in"][item] * count:
			return "CRAFT_NEED_ITEMS"
	if Hero.c.energy < ENERGY + 1:
		return "CRAFT_NEED_ENERGY"
	if r.has("piece") and Inventory.used_slots() + count > Inventory.SLOTS:
		return "CRAFT_NEED_SPACE"
	# Výrobek bez svého stohu v batohu potřebuje volné místo, jinak by se suroviny spotřebovaly a výrobek ztratil.
	var outs: Array = ["rat_steak_1", "rat_steak_2", "rat_steak_3", "rat_steak_4"] if r.has("food") else r.get("out", {}).keys()
	if outs.any(func(o): return Inventory.count(o) == 0) and Inventory.used_slots() >= Inventory.SLOTS:
		return "CRAFT_NEED_SPACE"
	return ""


## Provede krok po minihře: odebere suroviny a energii, dá výsledek, zkušenosti a bonusy.
## Vrátí {quality, item, count, bonus: [klíče textů]}; prázdný slovník, když nejde.
func finish(id: String, accuracy: float, count := 1) -> Dictionary:
	if missing(id, count) != "":
		return {}
	var r: Dictionary = RECIPES[id]
	var made := batch_success(count, accuracy) if is_process(id) else count  # nepovedené vstupy zůstanou hráči
	for item in r["in"]:
		Inventory.remove(item, r["in"][item] * made)
	Hero.c.energy -= ENERGY
	var q := quality_of(accuracy)
	var out := {"quality": q, "count": made, "bonus": []}
	if rng.randf() < bonus_chance("int"):  # Hladký krok
		Hero.c.energy += ENERGY
		out.bonus.append("CRAFT_BONUS_SMOOTH_DONE")
	if (is_process(id) or r.game == "stitch") and rng.randf() < bonus_chance("obr"):  # Bez odpadu
		var back: String = r["in"].keys()[0]
		Inventory.add(back)
		out.bonus.append(tr("CRAFT_BONUS_NO_WASTE_DONE") % tr(ItemData.ITEMS[back].name))
	if r.has("food"):
		out.item = "rat_steak_%d" % q
		Inventory.add(out.item)
		Hero.add_craft_xp(2)
	elif r.has("piece"):
		if q == Gear.NORMAL and accuracy >= MASTER_ACC and rng.randf() < master_chance():  # Mistrovské dílo
			q += 1
			out.quality = q
			out.bonus.append("CRAFT_BONUS_MASTER_DONE")
		for i in made:
			Gear.add_piece(r.piece, q)
		Hero.add_craft_xp((3 + r.level + (1 if q > Gear.NORMAL else 0)) * made)  # Dobrá: +1 zk. navíc (stopa V)
		out.item = r.piece
	else:
		var extra := 1 if rng.randf() < bonus_chance("mdr") else 0  # Dar ducha
		for item in r.out:
			Inventory.add(item, r.out[item] * made + extra)
		if extra:
			out.bonus.append("CRAFT_BONUS_SPIRIT_DONE")
		Hero.add_craft_xp(made)
		out.item = r.out.keys()[0]
	if EVENTS.has(id) and q >= MIN_QUALITY_EVENT:
		Quests.report(EVENTS[id])
	return out


## Materiál a minihra opravy u stolu: první surovina a minihra receptu kusu. Kus bez receptu opravuje jen Lubor za zlaťáky.
func repair_info(piece_id: String) -> Array:
	var r: Dictionary = RECIPES.get(piece_id, {})
	return [r.in.keys()[0], r.game] if r.get("piece") == piece_id else []


## Oprava u stolu: 1 materiál a 1 energie, obnoví odolnost podle přesnosti. Maximum klesne o 10 % (po V3 o 5 %).
func repair(uid: int, accuracy: float) -> bool:
	var p := Gear.piece(uid)
	if p.is_empty() or repair_info(p.id).is_empty() or p.dur >= p.max or Hero.c.energy < ENERGY + 1:
		return false
	var mat: String = repair_info(p.id)[0]
	if not Inventory.remove(mat):
		return false
	Hero.c.energy -= ENERGY
	Gear.repair(uid, Quests.status("q_v3") == "done", accuracy)
	if p.id == "cloth_cap" and accuracy * 100.0 >= 55.0:
		Quests.report("repair_cap")
	return true
