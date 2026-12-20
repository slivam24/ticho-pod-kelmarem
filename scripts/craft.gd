extends Node
## Výroba (autoload "Craft"): recepty, podmínky, výsledek kroku podle přesnosti minihry (docs: inventar-a-vyroba, Výroba).
## Krok stojí 1 energii a nezačne, když by hrdina klesl na 0. Zkušenosti: zpracování 1, hotový kus 3 + úroveň receptu.

const ENERGY := 1
## Recepty: game = minihra, level = nejnižší úroveň Výroby, in = suroviny, out = zpracovaná surovina (počet) nebo piece = kus vybavení.
const RECIPES := {
	"tan": {"game": "drum", "level": 1, "in": {"rat_pelt": 1}, "out": {"tanned_leather": 1}},
	"tan_boar": {"game": "drum", "level": 2, "in": {"boar_hide": 1}, "out": {"tanned_leather": 2}},  ## kančí kůže dá dvě usně (uživatel 10. 12. 2026: loot z nestvůr)
	"smelt": {"game": "heat", "level": 2, "in": {"ore": 3}, "out": {"copper_brick": 1}},
	"draw": {"game": "tension", "level": 2, "in": {"copper_brick": 1}, "out": {"copper_wire": 2}},
	"steak": {"game": "heat", "level": 2, "in": {"rat_meat": 1}, "out": {"rat_steak_1": 1}, "food": true},
	"mushroom_soup": {"game": "heat", "level": 2, "in": {"cave_bolete": 3}, "out": {"mushroom_soup": 1}},
	"mushroom_brew": {"game": "heat", "level": 2, "in": {"cave_bolete": 2}, "out": {"mushroom_brew": 1}, "alch": true},  ## v kapitole 2 Alchymie u kotlíku
	"glow_tonic": {"game": "heat", "level": 2, "in": {"glowcap": 3}, "out": {"glow_tonic": 1}, "alch": true},
	"mushroom_steak": {"game": "heat", "level": 4, "in": {"rat_steak": 1, "cave_bolete": 1}, "out": {"mushroom_steak": 1}, "food": true, "food_out": "mushroom_steak"},  ## jakýkoli steak + hřib, nikdy Těžký žaludek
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
	"plate": {"game": "tension", "level": 3, "in": {"copper_brick": 2}, "out": {"copper_plate": 1}, "ch2": true},  ## výztuž (kapitola 2)
	"axe": {"game": "tension", "level": 3, "in": {"copper_brick": 3, "wood": 1}, "out": {"copper_axe": 1}, "ch2": true},
	## Truhlařství (kapitola 2): pracovní stůl s truhlářskou sadou, minihra Řezba.
	"planks": {"game": "carve", "level": 1, "in": {"wood": 2}, "out": {"plank": 1}, "station": "bench", "sub": "carpentry", "kit": "carpentry"},
	## Alchymie (kapitola 2): kotlík u bylinkářky, minihra Kapky.
	"healing_potion": {"game": "drops", "level": 1, "in": {"healing_herb": 3}, "out": {"potion_healing": 1}, "station": "cauldron", "sub": "alchemy"},
	"energy_potion": {"game": "drops", "level": 3, "in": {"healing_herb": 4}, "out": {"potion_energy": 1}, "station": "cauldron", "sub": "alchemy"},
	## Kamenictví (kapitola 2): pracovní stůl s kamenickou sadou, minihra Štěpení.
	"cut_stone": {"game": "split", "level": 1, "in": {"rough_stone": 2}, "out": {"cut_stone": 1}, "station": "bench", "sub": "stonework", "kit": "stone"},
	"stone_amulet": {"game": "split", "level": 3, "in": {"rough_stone": 2, "cut_stone": 1}, "piece": "stone_amulet", "station": "bench", "sub": "stonework", "kit": "stone"},
	"opal_figurine": {"game": "split", "level": 3, "in": {"dark_opal": 2}, "piece": "opal_figurine", "station": "bench", "sub": "stonework", "kit": "stone", "ch2": true},
	"holy_figurine": {"game": "split", "level": 3, "in": {"blessed_opal": 1, "cut_stone": 1}, "piece": "holy_figurine", "station": "bench", "sub": "stonework", "kit": "stone", "ch2": true},
	## Stan (K2-M5, docs: dalsi-plany 9.15): rám z Truhlařství, plachta z Šití. Kvalita stanu určí, kolik spánek doplní.
	"tent_frame": {"game": "carve", "level": 2, "in": {"plank": 4}, "out": {"tent_frame": 1}, "station": "bench", "sub": "carpentry", "kit": "carpentry"},
	"tent": {"game": "stitch", "level": 3, "in": {"tent_frame": 1, "tanned_leather": 4, "rag": 4}, "out": {"tent": 1}, "ch2": true, "tent": true},
	"comfy_bed": {"game": "carve", "level": 3, "in": {"plank": 6}, "furniture": "bed", "icon": "plank", "station": "bench", "sub": "carpentry", "kit": "carpentry"},
}
## Kusy s výztuží (druhý slot materiálu, kapitola 2): 1 kus výztuže na kus, účinky v Gear.REIN.
const REIN_PIECES := ["leather_helmet", "leather_vest", "sturdy_vest", "leather_boots", "leather_gloves"]
## Událost stopy V: recept -> [událost, nejmenší kvalita]. Zpracování (cihla) se počítá podle přesnosti stejně.
const EVENTS := {"cloth_cap": "craft_cap", "smelt": "craft_brick", "leather_gloves": "craft_gloves", "ring_endurance": "craft_ring"}
const MIN_QUALITY_EVENT := 3  ## Slabá


## Kvalita 1 až 4 z přesnosti 0 až 1 (docs: Kvalita, výsledek minihry). gap = o kolik je recept nad úrovní (kapitola 2): prahy o 5 % výš za bod.
func quality_of(accuracy: float, gap_ := 0) -> int:
	var pct := accuracy * 100.0 - gap_step() * gap_
	if pct < QUALITY_PCT[0]:
		return 1
	if pct < QUALITY_PCT[1]:
		return 2
	return 3 if pct < QUALITY_PCT[2] else 4


const QUALITY_PCT := [30, 55, 80]  ## přesnost (%) od které je Špatná, Slabá a Normální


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

## Kapitola 2 (docs: inventar-a-vyroba, Výroba v kapitole 2): recept patří podkategorii podle pracoviště a jde zkusit až 6 úrovní nad ní.
const SUB := {"tanning": "tanning", "sewing": "sewing", "forge": "smithing", "anvil": "smithing", "oven": "cooking", "hearth": "cooking", "cauldron": "alchemy"}
const HEARTH_LEVEL := 2  ## krb v hájovně: jen jednoduché Vaření (recepty pece do úrovně 2), bez vstupu (docs: další plány 7.9)
const GAP_STEP := 5.0  ## procent za úroveň nad podkategorií
const GAP_MAX := 6
const GAP_RUIN := 4  ## od tolika nad úrovní výsledek Slabá a horší zničí suroviny
const GOOD_LEVEL := 6  ## Dobrá (Mistrovské dílo) od úrovně podkategorie 6 (docs: další plány 6.6)


func sub_of(id: String) -> String:
	if RECIPES[id].get("alch") and not Hero.craft_sub.is_empty():
		return "alchemy"
	return RECIPES[id].get("sub", SUB.get(station(id), ""))


## Minihra receptu: odvary v kapitole 2 jsou Alchymie (Kapky).
func game_of(id: String) -> String:
	return "drops" if RECIPES[id].get("alch") and not Hero.craft_sub.is_empty() else RECIPES[id].game


## Úroveň, podle které se recept posuzuje: podkategorie v kapitole 2, jinak celková Výroba.
func level_for(id: String) -> int:
	return Hero.craft_level() if Hero.craft_sub.is_empty() else Hero.sub_level(sub_of(id))


## O kolik je recept nad úrovní (0 v kapitole 1, tam je úroveň tvrdá podmínka).
func gap(id: String) -> int:
	return 0 if Hero.craft_sub.is_empty() else maxi(0, RECIPES[id].level - level_for(id))


## Recept se dělá u tohoto pracoviště: krb umí jednoduché recepty pece.
func made_at(id: String, st: String) -> bool:
	return station(id) == st or (st == "hearth" and station(id) == "oven" and RECIPES[id].level <= HEARTH_LEVEL)


## Recept je v seznamu: v kapitole 1 od své úrovně, v kapitole 2 nejvýš 6 nad podkategorií.
func listed(id: String) -> bool:
	var r: Dictionary = RECIPES[id]
	if (r.get("ch2") or r.has("sub")) and Hero.craft_sub.is_empty():
		return false
	if not Hero.craft_sub.is_empty() and not Hero.craft_sub.has(sub_of(id)) or r.has("kit") and not r.kit in Village.kits:
		return false  # řemeslo od učitele a nářadí na stole
	if r.has("furniture") and Village.furniture.get(r.furniture):
		return false  # nábytek se staví jednou
	return Hero.craft_level() >= RECIPES[id].level if Hero.craft_sub.is_empty() else gap(id) <= GAP_MAX


## Pracoviště v dílně (docs: inventar-a-vyroba, Dílna a pracoviště): káď a rám, šicí stůl, výheň, kovadlina, pec.
## Pracovní stůl (bench) drží opravy na stole a tabuli zakázek, Lubor (lubor) opravy za zlaťáky a lekce.
const STATIONS := ["tanning", "sewing", "forge", "anvil", "oven", "bench"]
const GAME_STATION := {"drum": "tanning", "stitch": "sewing", "tension": "anvil", "ring": "anvil"}


## Vaří se v peci (steak, houby), ne taví ve výhni.
func is_cooking(id: String) -> bool:
	return RECIPES[id].game == "heat" and not RECIPES[id]["in"].has("ore")


func station(id: String) -> String:
	if RECIPES[id].get("alch") and not Hero.craft_sub.is_empty():
		return "cauldron"
	if RECIPES[id].has("station"):
		return RECIPES[id].station
	if RECIPES[id].game == "heat":
		return "oven" if is_cooking(id) else "forge"
	return GAME_STATION[RECIPES[id].game]


## Kde řetězec pokračuje po výrobě předmětu (vydělaná kůže → šicí stůl, cihla → kovadlina), "" když nikde.
func next_station(item: String) -> String:
	for id in RECIPES:
		if RECIPES[id]["in"].has(item) and level_for(id) >= RECIPES[id].level:
			return station(id)
	return ""


## Zpracování suroviny (ne jídlo, ne hotový kus, ne nábytek).
func is_process(id: String) -> bool:
	return RECIPES[id].has("out") and not RECIPES[id].has("food")


## Největší dávka receptu podle úrovně Výroby a toho, kolik má hráč surovin (a místa u hotových kusů).
func batch_max(id: String) -> int:
	var r: Dictionary = RECIPES[id]
	if r.has("food") or r.has("furniture"):
		return 1
	var n := 1
	for row in (BATCH_PROCESS if is_process(id) else BATCH_PIECE):
		if Hero.craft_level() >= row[0]:
			n = row[1]
			break
	if Hero.has_perk("quick_hands"):  # Rychlé ruce: dávka o 1 větší
		n += 1
	for item in r["in"]:
		n = mini(n, have(item) / r["in"][item])
	if r.has("piece"):
		n = mini(n, Inventory.slots() - Inventory.used_slots())
	return maxi(1, n)


## Zúžení okna minihry pro dávku hotových kusů.
func narrow_for(id: String, count: int) -> float:
	var n := 1.0 if is_process(id) else maxf(0.5, 1.0 - BATCH_NARROW * (count - 1))
	return n * (1.1 if Hero.has_perk("steady_hand") else 1.0)  # Pevná ruka: okno o 10 % širší


func bonus_chance(stat: String) -> float:
	return clampf(BONUS_PER_POINT * Hero.mod(stat), 0.0, BONUS_CAP)


func master_chance() -> float:
	return clampf(MASTER_BASE + BONUS_PER_POINT * maxi(0, Hero.mod("int")), 0.0, BONUS_CAP) + (0.1 if Hero.has_perk("master_touch") else 0.0)


## Mistr řemesla: Mistrovské dílo už od přesnosti 90 %.
func master_acc() -> float:
	return 0.9 if Hero.has_perk("master_touch") else MASTER_ACC


## Zkušený učeň: recepty nad úrovní jen +3 % za úroveň a suroviny se zničí až od 5 nad.
func gap_step() -> float:
	return 3.0 if Hero.has_perk("apprentice") else GAP_STEP


func gap_ruin() -> int:
	return GAP_RUIN + (1 if Hero.has_perk("apprentice") else 0)


## Mistr dílny: Dobrá od úrovně řemesla 4.
func good_level() -> int:
	return 4 if Hero.has_perk("workshop_master") else GOOD_LEVEL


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
## Výztuže, které recept bere (jen kapitola 2).
func reins(id: String) -> Array:
	return Gear.REIN.keys() if not Hero.craft_sub.is_empty() and RECIPES[id].get("piece", "") in REIN_PIECES else []


func missing(id: String, count := 1, rein := "") -> String:
	var r: Dictionary = RECIPES[id]
	if Day.late():
		return "CRAFT_TOO_LATE"  # ve 23:00 se čas zastaví, práce by nic nestála
	if not listed(id):
		return "CRAFT_NEED_LEVEL" if Hero.craft_sub.is_empty() else "CRAFT_TOO_HARD"
	if rein != "" and not rein in reins(id):
		return "CRAFT_NEED_ITEMS"
	var need := inputs(id, rein)
	for item in need:
		if have("rat_steak" if item.begins_with("rat_steak") and r["in"].has("rat_steak") else item) < need[item] * count:
			return "CRAFT_NEED_ITEMS"
	if Hero.c.energy < ENERGY + 1:
		return "CRAFT_NEED_ENERGY"
	if r.has("furniture"):
		return ""
	if r.has("piece") and Inventory.used_slots() + count > Inventory.slots():
		return "CRAFT_NEED_SPACE"
	# Výrobek bez svého stohu v batohu potřebuje volné místo, jinak by se suroviny spotřebovaly a výrobek ztratil.
	var outs: Array = ([r.food_out] if r.has("food_out") else ["rat_steak_1", "rat_steak_2", "rat_steak_3", "rat_steak_4"]) if r.has("food") else r.get("out", {}).keys()
	if outs.any(func(o): return Inventory.count(o) == 0) and Inventory.used_slots() >= Inventory.slots():
		return "CRAFT_NEED_SPACE"
	return ""


## Provede krok po minihře: odebere suroviny a energii, dá výsledek, zkušenosti a bonusy.
## Vrátí souhrn pro okno výsledku (docs: inventar-a-vyroba, Okno výsledku): {quality, item, count, wanted, accuracy, bonus: [texty],
## used: {surovina: počet} skutečně spotřebované, energy, xp, level (nová úroveň Výroby, 0 = beze změny), pieces: [uid]}; prázdný, když nejde.
const DARK_CRAFT := 2  ## výroba z Temného opálu: přízeň −2


func finish(id: String, accuracy: float, count := 1, rein := "") -> Dictionary:
	if missing(id, count, rein) != "":
		return {}
	var r: Dictionary = RECIPES[id]
	var made := batch_success(count, accuracy) if is_process(id) else count  # nepovedené vstupy zůstanou hráči
	var ins := inputs(id, rein)
	var used := {}
	for item in ins:
		used[item] = ins[item] * made
		Village.take(_any(item) if item == "rat_steak" else item, used[item])
	if used.has("dark_opal"):  # práce s temným kamenem stojí přízeň (docs: dalsi-plany 9.12)
		preload("res://scripts/church.gd").gain_favor(-DARK_CRAFT)
	Hero.c.energy -= ENERGY
	Day.work(ENERGY)
	var free := Hero.has_perk("quick_start") and Hero.perk_day != Day.day  # Rychlá práce: první krok dne bez energie
	if free:
		Hero.c.energy += ENERGY
		Hero.perk_day = Day.day
	var q := quality_of(accuracy, gap(id))
	var xp0: int = Hero.craft_sub.get(sub_of(id), Hero.craft_xp) if not Hero.craft_sub.is_empty() else Hero.craft_xp
	var lvl0 := level_for(id)
	var out := {"quality": q, "count": made, "wanted": count, "accuracy": accuracy, "bonus": [], "used": used, "energy": 0 if free else ENERGY, "pieces": []}
	if free:
		out.bonus.append(tr("PERK_QUICK_START_DONE"))
	if gap(id) >= gap_ruin() and q <= 3:  # příliš náročný recept: suroviny přijdou vniveč (rozhodl uživatel 10. 12. 2026)
		_xp(id, 1)
		out.ruined = true
		out.item = r.piece if r.has("piece") else r.get("food_out", r.get("out", {"rat_steak_1": 1}).keys()[0])
		out.count = 0
		out.xp = 1
		out.level = level_for(id) if level_for(id) > lvl0 else 0
		return out
	if not free and rng.randf() < bonus_chance("int"):  # Hladký krok
		Hero.c.energy += ENERGY
		out.energy = 0
		out.bonus.append(tr("CRAFT_BONUS_SMOOTH_DONE"))
	var back := ""
	if (is_process(id) or r.game == "stitch") and rng.randf() < bonus_chance("obr"):  # Bez odpadu
		back = ins.keys()[0]
		Inventory.add(back)
		used[back] -= 1
		out.bonus.append(tr("CRAFT_BONUS_NO_WASTE_DONE") % tr(ItemData.ITEMS[back].name))
	if r.has("food"):
		out.item = r.get("food_out", "rat_steak_%d" % q)
		Inventory.add(out.item)
		_xp(id, 2)
	elif r.has("furniture"):  # nábytek hájovny: postaví se a hned platí
		Village.furniture[r.furniture] = true
		_xp(id, 3 + r.level)
		out.item = "plank"
		out.bonus.append(tr("FURNITURE_" + r.furniture.to_upper() + "_DONE"))
	elif r.has("piece"):
		if q == Gear.NORMAL and accuracy >= master_acc() and (Hero.craft_sub.is_empty() or level_for(id) >= good_level()) and rng.randf() < master_chance():  # Mistrovské dílo
			q += 1
			out.quality = q
			out.bonus.append(tr("CRAFT_BONUS_MASTER_DONE"))
		for i in made:  # kus si pamatuje, co do něj šlo (rozebírání vrací polovinu)
			var src: Dictionary = ins.duplicate()
			if i == 0 and back != "":
				src[back] -= 1
			if Gear.add_piece(r.piece, q, src):
				if rein != "":
					Gear.owned[-1].rein = rein
				out.pieces.append(Gear.owned[-1].uid)
		_xp(id, 1 if q <= 2 and not Hero.craft_sub.is_empty() else (3 + r.level + (1 if q > Gear.NORMAL else 0)) * made)  # Dobrá: +1 zk. navíc (stopa V), od kapitoly 2 Zmetek a Špatná 1
		out.item = r.piece
	else:
		var extra := 1 if rng.randf() < bonus_chance("mdr") else 0  # Dar ducha
		for item in r.out:
			Inventory.add(item, r.out[item] * made + extra)
		if extra:
			out.bonus.append(tr("CRAFT_BONUS_SPIRIT_DONE"))
		if r.has("tent"):  # stan si pamatuje nejlepší kvalitu
			Village.tent_q = maxi(Village.tent_q, q)
		_xp(id, made)
		out.item = r.out.keys()[0]
	if EVENTS.has(id) and q >= MIN_QUALITY_EVENT:
		Quests.report(EVENTS[id])
	out.xp = (Hero.craft_sub.get(sub_of(id), 0) if not Hero.craft_sub.is_empty() else Hero.craft_xp) - xp0
	out.level = level_for(id) if level_for(id) > lvl0 else 0
	return out


## Zkušenosti za krok: kapitola 1 celé Výrobě, kapitola 2 podkategorii (a polovinu celkové).
func _xp(id: String, n: int) -> void:
	if Hero.craft_sub.is_empty():
		Hero.add_craft_xp(n)
	else:
		Hero.add_sub_xp(sub_of(id), n)


## Suroviny receptu se skutečnými předměty: „jakýkoli steak“ je ten nejhorší, který hráč má.
func inputs(id: String, rein := "") -> Dictionary:
	var out := {}
	for item in RECIPES[id]["in"]:
		out[_any(item)] = RECIPES[id]["in"][item]
	if rein != "":
		out[rein] = out.get(rein, 0) + 1
	return out


## Kolik má hráč suroviny („rat_steak“ = steaky všech kvalit).
func have(item: String) -> int:
	if item != "rat_steak":
		return Village.total(item)  # v kapitole 2 i z truhly (docs: další plány 9.16)
	var n := 0
	for q in range(1, 5):
		n += Inventory.count("rat_steak_%d" % q)
	return n


func _any(item: String) -> String:
	if item != "rat_steak":
		return item
	for q in range(1, 5):
		if Inventory.count("rat_steak_%d" % q) > 0:
			return "rat_steak_%d" % q
	return "rat_steak_4"


## Rozebírání (docs: inventar-a-vyroba, Rozebírání): kus bez receptu dá pevný výnos, talismany nejdou.
## Dřevo ve hře zatím není, proto cokle nedají nic a krumpáče jen cihly.
const SALVAGE := {"mine_helmet": {"copper_brick": 1}, "prison_pickaxe": {"copper_brick": 1}, "sturdy_pickaxe": {"copper_brick": 2},
		"past_pickaxe": {"copper_brick": 2}, "master_pickaxe": {"copper_brick": 4}, "prison_shirt": {"rag": 1}, "wooden_clogs": {},
		"shaman_cloak": {"rag": 2, "tanned_leather": 1}}
const SALVAGE_ONLY_SPARE := ["tool", "cloak"]  ## jediný krumpáč a plášť rozebrat nejde


## Pracoviště, kde se kus rozebírá: kov a prsteny u kovadliny, látka a kůže u šicího stolu, Pevná vesta u obou.
func salvage_stations(id: String) -> Array:
	if id == "sturdy_vest":
		return ["sewing", "anvil"]
	return ["anvil"] if ItemData.group(id) in ["metal", "rings"] else ["sewing"]


func can_salvage(id: String) -> bool:
	if ItemData.ITEMS.get(id, {}).get("slot") == "talisman":
		return false  # kamenný amulet z Kamenictví: rozebírání kamene zatím není
	return SALVAGE.has(id) or RECIPES.get(id, {}).get("piece", "") == id


## Výnos jednoho kusu: polovina skutečně vložených surovin (dolů, bez minima), bez záznamu polovina receptu.
func salvage_yield(p: Dictionary) -> Dictionary:
	if SALVAGE.has(p.id) and not p.has("src"):
		return SALVAGE[p.id].duplicate()
	var src: Dictionary = p.get("src", RECIPES.get(p.id, {}).get("in", {}))
	var out := {}
	for item in src:
		if int(src[item]) / 2 > 0:
			out[item] = int(src[item]) / 2
	return out


## Nenasazené kusy druhu k rozebrání, nejhorší první (dobré kusy zůstanou).
func salvage_pieces(id: String) -> Array:
	var ps := Gear.bag().filter(func(p): return p.id == id)
	ps.sort_custom(func(a, b): return a.q < b.q or (a.q == b.q and a.dur < b.dur))
	return ps


## Kolik kusů jde rozebrat najednou: dávka jako u hotových kusů, u krumpáče a pláště jen náhradní kusy.
func salvage_max(id: String) -> int:
	var n := 1
	for row in BATCH_PIECE:
		if Hero.craft_level() >= row[0]:
			n = row[1]
			break
	var have := salvage_pieces(id).size()
	var slot: String = ItemData.ITEMS[id].slot
	if slot in SALVAGE_ONLY_SPARE:  # jiný kus stejného slotu musí zůstat (nasazený nebo v batohu)
		have = mini(have, Gear.owned.filter(func(p): return ItemData.ITEMS[p.id].slot == slot).size() - 1)
	return mini(n, have)


## "" = jde rozebrat, jinak klíč textu s důvodem.
func salvage_missing(id: String, count := 1) -> String:
	if not can_salvage(id):
		return "SALVAGE_NO"
	if salvage_max(id) < count or count < 1:
		return "SALVAGE_NEED_SPARE" if ItemData.ITEMS[id].slot in SALVAGE_ONLY_SPARE else "SALVAGE_NO"
	if Hero.c.energy < ENERGY + 1:
		return "CRAFT_NEED_ENERGY"
	var got := _sum_yield(salvage_pieces(id).slice(0, count))
	var new_stacks := got.keys().filter(func(i): return Inventory.count(i) == 0).size()
	if Inventory.used_slots() - count + new_stacks > Inventory.slots():
		return "CRAFT_NEED_SPACE"
	return ""


func _sum_yield(ps: Array) -> Dictionary:
	var out := {}
	for p in ps:
		var y := salvage_yield(p)
		for item in y:
			out[item] = out.get(item, 0) + y[item]
	return out


## Rozebere count nejhorších kusů druhu za 1 energii, bez minihry, bonusů a zkušeností.
## Vrátí souhrn {pieces: [kopie kusů], put: vloženo, got: získáno, energy}; prázdný, když nejde.
func salvage(id: String, count := 1) -> Dictionary:
	if salvage_missing(id, count) != "":
		return {}
	var ps := salvage_pieces(id).slice(0, count)
	var put := {}
	for p in ps:
		var src: Dictionary = p.get("src", RECIPES.get(p.id, {}).get("in", SALVAGE.get(p.id, {})))
		for item in src:
			put[item] = put.get(item, 0) + int(src[item])
	var got := _sum_yield(ps)
	for p in ps:
		Gear.owned.erase(p)
	Gear.changed.emit()
	for item in got:
		Inventory.add(item, got[item])
	Hero.c.energy -= ENERGY
	Day.work(ENERGY)
	Inventory.changed.emit()
	return {"pieces": ps.map(func(p): return p.duplicate()), "put": put, "got": got, "energy": ENERGY}


## Materiál a minihra opravy u stolu: první surovina a minihra receptu kusu. Kus bez receptu opravuje jen Lubor za zlaťáky.
func repair_info(piece_id: String) -> Array:
	var r: Dictionary = RECIPES.get(piece_id, {})
	return [r.in.keys()[0], r.game] if r.get("piece") == piece_id else []


## Kolik chybějící odolnosti oprava vrátí: přesnost vůči hranici plné opravy, kterou snižuje úroveň řemesla kusu
## (kapitola 2: Šití, Kování…; kapitola 1: Výroba). Úroveň 1 potřebuje 94 %, každá další o 6 bodů méně, úroveň 10 jen 40 % (uživatel 11. 12. 2026).
func repair_share(piece_id: String, accuracy: float) -> float:
	var lvl: int = Hero.craft_level() if Hero.craft_sub.is_empty() else Hero.sub_level(sub_of(piece_id))
	return minf(1.0, accuracy / (1.0 - 0.06 * clampi(lvl, 1, 10)))


## Oprava u stolu: 1 materiál a 1 energie, obnoví odolnost podle přesnosti. Maximum klesne o 10 % (po V3 o 5 %).
func repair(uid: int, accuracy: float) -> bool:
	var p := Gear.piece(uid)
	if p.is_empty() or repair_info(p.id).is_empty() or p.dur >= p.max or Hero.c.energy < ENERGY + 1:
		return false
	var mat: String = repair_info(p.id)[0]
	if not Inventory.remove(mat):
		return false
	Hero.c.energy -= ENERGY
	Day.work(ENERGY)
	Gear.repair(uid, Quests.status("q_v3") == "done", repair_share(p.id, accuracy), Hero.has_perk("mender"))  # Opravář: maximum neklesne
	if not Hero.craft_sub.is_empty():  # kapitola 2: oprava dá 1 zkušenost řemeslu kusu (kůže a látka Šití, měď Kování)
		Hero.add_sub_xp(sub_of(p.id), 1)
	if p.id == "cloth_cap" and accuracy * 100.0 >= 55.0:
		Quests.report("repair_cap")
	return true
