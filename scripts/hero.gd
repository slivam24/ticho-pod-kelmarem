extends Node
## Hrdina mimo boj (autoload "Hero"): vlastnosti, úroveň a zdroje, které přetrvávají mezi boji.
## Čísla rozhodnutá 3. 12. 2026 (issue #14, docs Postava a staty).

## Součet zkušeností pro úroveň 1..10.
const XP_TABLE := [0, 5, 15, 30, 50, 75, 105, 140, 180, 225]
const BASE_MODS := {"sil": 1, "obr": 2, "odl": 2, "int": 0, "mdr": 3, "cha": 0}
## Schopnosti hrdiny v pořadí nabídky. Hrdina začíná jen s Úderem, ostatní se odemykají (docs: Schopnosti hrdiny).
const ABILITY_ORDER := ["strike", "cure", "meditate", "lightning_bolt", "thunderstorm", "water_jet_1", "water_jet_2", "water_jet_3", "water_ward", "tidal_wave", "stone_shot_1", "stone_shot_2", "stone_shot_3", "stone_skin", "quake", "mud"]
const DRAGON_LOADOUT := 6  ## schopností do boje po šamanské zkoušce
const BASE_HP := 8  ## životy: 8 + Odolnost + 7 za každou další úroveň
const HP_PER_LEVEL := 7
const BASE_ENERGY := 10  ## energie: 10 + Odolnost, s úrovní neroste
const BASE_MANA := 2  ## mana: 2 + 2 × úroveň + Moudrost
const MANA_PER_LEVEL := 2
const LOADOUT_SIZE := 4  ## do boje se berou nejvýš 4 schopnosti, po šamanské zkoušce 6 (loadout_size)

## Šamanský strom (kapitola 2, docs: dalsi-plany 4): větev se otevře setkáním s elementálem u Valka, stupně 1 až 3.
## Body: 1 za každou úroveň od 2 a body z úkolů (tree_bonus). První stupeň stojí 2, další 1.
const BRANCH_SKILL := {"water": "water_jet_", "earth": "stone_shot_"}
## Stupeň 2 přidá obranu, stupeň 3 hromadný útok. Obě větve na stupni 2 otevřou kombinaci Bahno.
const TIER_EXTRA := {"water": {2: "water_ward", 3: "tidal_wave"}, "earth": {2: "stone_skin", 3: "quake"}}
var branches := {}  ## živel -> stupeň (0 = otevřená, bez bodu)
var tree_bonus := 0
var dragon := false  ## po šamanské zkoušce: drak a 6 slotů


func loadout_size() -> int:
	return DRAGON_LOADOUT if dragon else LOADOUT_SIZE


func tree_spent() -> int:
	var n := 0
	for e in branches:
		n += 0 if branches[e] == 0 else 1 + branches[e]
	return n


func tree_points() -> int:
	return maxi(0, level() - 1) + tree_bonus - tree_spent()


func raise_cost(e: String) -> int:
	return 2 if branches.get(e, 0) == 0 else 1


func can_raise(e: String) -> bool:
	return branches.has(e) and branches[e] < 3 and tree_points() >= raise_cost(e)


## Posílí větev: nový stupeň nahradí schopnost předchozího v odemčených i v boji.
func raise(e: String) -> bool:
	if not can_raise(e):
		return false
	var old: String = BRANCH_SKILL[e] + str(branches[e])
	branches[e] += 1
	var id: String = BRANCH_SKILL[e] + str(branches[e])
	if old in unlocked:
		unlocked[unlocked.find(old)] = id
		if old in offered:
			offered[offered.find(old)] = id
		if old in c.abilities:
			c.abilities[c.abilities.find(old)] = id
	else:
		unlock(id)
	if TIER_EXTRA[e].has(branches[e]):
		unlock(TIER_EXTRA[e][branches[e]])
	if branches.get("water", 0) >= 2 and branches.get("earth", 0) >= 2:
		unlock("mud")
	return true

var c: Combatant
var xp := 0
var points := {}  ## body za úrovně podle vlastnosti, např. {"odl": 2} = Odolnost +2
var temp := {}  ## dočasná úprava vlastností do rána (jídlo), např. {"sil": -1}
var blessing := {}  ## požehnání Svitu do rána (kostel, K2-M6): {"kind": vlastnost, "earth" nebo "xp", "n": síla 1 nebo 2}
const BLESS_EARTH := 0.25  ## odolnost proti zemi za stupeň požehnání
const BLESS_XP := 0.1  ## zkušenosti navíc za stupeň požehnání
var _xp_carry := 0.0  ## nevyplacené zlomky zkušeností z požehnání
var unlocked: Array[String] = []  ## odemčené schopnosti
var offered: Array[String] = []  ## schopnosti mimo boj, o kterých už hráč rozhodl (tips.gd se na ně znovu neptá)


func _init() -> void:
	Gear.changed.connect(_recompute)
	reset()


## keep_gear: při načtení hry je výbava už načtená (SaveGame.read načítá Gear před hrdinou), nesmí se smazat.
func reset(keep_gear := false) -> void:
	c = Combatant.new()
	c.name_key = "HERO_NAME"
	c.abilities.assign(["strike"])
	unlocked = ["strike"]
	offered = []
	if not keep_gear:
		Gear.reset()
	xp = 0
	mining_xp = 0
	craft_xp = 0
	craft_sub = {}
	branches = {}
	tree_bonus = 0
	dragon = false
	wood_xp = 0
	craft_perks = {}
	mine_perks = {}
	thrift = [0, 0]
	perk_day = -1
	points = {}
	temp = {}
	blessing = {}
	cursed = false
	_recompute()
	c.hp = c.max_hp
	c.energy = c.max_energy
	c.mana = c.max_mana


func level() -> int:
	var lvl := 0
	for need in XP_TABLE:
		if xp >= need:
			lvl += 1
	return lvl


## Kletba z prokletého předmětu (K2-M7, docs: dalsi-plany 9.12): −2 max. energie, Moudrost −1, ráno −1 energie. Zůstane i po sundání, očistí kněžka.
const CURSE_ENERGY := 2
const CURSE_MDR := 1
var cursed := false


func mod(stat: String) -> int:
	return BASE_MODS[stat] + points.get(stat, 0) + Gear.stat_points(stat) + temp.get(stat, 0) + (int(blessing.n) if blessing.get("kind") == stat else 0) - (CURSE_MDR if cursed and stat == "mdr" else 0)  # bez stropu (rozhodl uživatel 6. 12. 2026)


## Kontrola vlastnosti (docs: další plány, Alternativní řešení): d20 + modifikátor >= obtížnost.
## stat může být i pole vlastností, pak platí ta nejlepší.
func check_stat(stat) -> String:
	if stat is String:
		return stat
	var best: String = stat[0]
	for s in stat:
		if mod(s) > mod(best):
			best = s
	return best


func check_chance(stat, dc: int) -> int:
	return clampi((21 - dc + mod(check_stat(stat))) * 5, 0, 100)


func roll_check(stat, dc: int, rng: RandomNumberGenerator) -> bool:
	return rng.randi_range(1, 20) + mod(check_stat(stat)) >= dc


## Text volby s kontrolou: "Uskočit stranou [Obratnost 11: 60 %]".
func check_label(text: String, stat, dc: int) -> String:
	return "%s [%s %d: %d %%]" % [text, tr("STAT_" + check_stat(stat).to_upper()), dc, check_chance(stat, dc)]


## Kolik bodů za nové úrovně ještě hráč nerozdělil (1 za každou úroveň nad 1).
func pending_points() -> int:
	var used := 0
	for stat in points:
		used += points[stat]
	return level() - 1 - used


## Přidá zkušenosti, vrátí počet nových úrovní.
func add_xp(amount: int) -> int:
	var before := level()
	if blessing.get("kind") == "xp" and amount > 0:
		_xp_carry += amount * BLESS_XP * int(blessing.n)
		amount += floori(_xp_carry + 0.000001)
		_xp_carry -= floori(_xp_carry + 0.000001)
	xp += amount
	_recompute()
	if level() > before:
		Sound.sfx("level_up")
	return level() - before


func add_point(stat: String) -> bool:
	if pending_points() <= 0 or not BASE_MODS.has(stat):
		return false
	points[stat] = points.get(stat, 0) + 1
	_recompute()
	return true


## Odvozené hodnoty z úrovně a vlastností. Zvýšení maxima zvýší i aktuální hodnotu (jako v D&D).
func _recompute() -> void:
	var old := [c.max_hp, c.max_energy, c.max_mana]
	var lvl := level()
	for stat in BASE_MODS:
		c.mods[stat] = mod(stat)
	c.level = lvl
	c.prof = 2 + (lvl - 1) / 4  # +2 na úrovních 1-4, +3 na 5-8, +4 od 9
	c.resist = {"earth": BLESS_EARTH * int(blessing.n)} if blessing.get("kind") == "earth" else {}
	c.defense = Gear.defense()  # Obrana jen z výbavy, snižuje poškození (Obratnost dává úhyb)
	c.strike_sil = Gear.strike_bonus()
	c.max_hp = BASE_HP + c.mod("odl") + (lvl - 1) * HP_PER_LEVEL  # Odolnost jen jednou (rozhodl uživatel 6. 12. 2026), 7 za úroveň jako dřív s Odolností +2
	c.max_energy = maxi(1, BASE_ENERGY + c.mod("odl") + Gear.energy_bonus() - (CURSE_ENERGY if cursed else 0))
	c.max_mana = BASE_MANA + MANA_PER_LEVEL * lvl + c.mod("mdr") + Gear.mana_bonus()
	c.hp = clampi(c.hp + maxi(0, c.max_hp - old[0]), 0, c.max_hp)
	var over := maxi(0, c.energy - old[1])  # energie nad maximum (snídaně, jídlo, meditace) zůstane do spánku
	c.energy = clampi(c.energy - over + maxi(0, c.max_energy - old[1]), 0, c.max_energy) + over
	c.mana = clampi(c.mana + maxi(0, c.max_mana - old[2]), 0, c.max_mana)


func to_save() -> Dictionary:
	return {"hp": c.hp, "energy": c.energy, "mana": c.mana, "xp": xp, "points": points, "loadout": c.abilities, "mining_xp": mining_xp, "craft_xp": craft_xp, "craft_sub": craft_sub, "branches": branches, "tree_bonus": tree_bonus, "dragon": dragon, "wood_xp": wood_xp, "craft_perks": craft_perks, "mine_perks": mine_perks, "thrift": thrift, "perk_day": perk_day, "temp": temp, "blessing": blessing, "cursed": cursed, "unlocked": unlocked, "offered": offered, "meditated": c.meditated, "casts": c.casts}


## null = starší uložená hra bez hrdiny (platí, hrdina začne s plnými zdroji).
func can_load(d) -> bool:
	if d == null:
		return true
	if not (d is Dictionary and ["hp", "energy", "mana", "xp"].all(func(k): return d.get(k) is int or d.get(k) is float)):
		return false
	var p = d.get("points", {})
	var l = d.get("loadout", [])
	var m = d.get("mining_xp", 0)
	if not (m is int or m is float):
		return false
	var t = d.get("temp", {})
	var stats_ok := func(x): return x is Dictionary and x.keys().all(func(k): return BASE_MODS.has(k) and (x[k] is int or x[k] is float))
	return stats_ok.call(p) and stats_ok.call(t) and l is Array and l.all(func(id): return id is String)


func load_state(d) -> void:
	reset(true)
	if d == null:
		return
	xp = maxi(int(d.xp), 0)
	mining_xp = maxi(int(d.get("mining_xp", 0)), 0)
	craft_xp = maxi(int(d.get("craft_xp", 0)), 0)
	for key in ["craft_perks", "mine_perks"]:
		var perks = d.get(key, {})
		if perks is Dictionary:
			for lvl in perks:
				get(key)[int(lvl)] = str(perks[lvl])
	var used = d.get("thrift")
	if used is Array and used.size() == 2:
		thrift = [int(used[0]), int(used[1])]
	perk_day = int(d.get("perk_day", -1))
	wood_xp = maxi(int(d.get("wood_xp", 0)), 0)
	if d.get("branches") is Dictionary:
		for e in d.branches:
			if BRANCH_SKILL.has(e):
				branches[e] = clampi(int(d.branches[e]), 0, 3)
	tree_bonus = maxi(int(d.get("tree_bonus", 0)), 0)
	dragon = d.get("dragon", false) == true
	var sub = d.get("craft_sub", {})
	if sub is Dictionary:
		for k in CRAFTS:
			if sub.has(k):
				craft_sub[k] = maxi(int(sub[k]), 0)
	var p: Dictionary = d.get("points", {})
	for stat in p:
		points[stat] = maxi(int(p[stat]), 0)
	var t: Dictionary = d.get("temp", {})
	for stat in t:
		temp[stat] = clampi(int(t[stat]), -1, 1)  # jídlo dává jen ±1 do rána
	var b = d.get("blessing", {})
	if b is Dictionary and (BASE_MODS.has(b.get("kind")) or b.get("kind") in ["earth", "xp"]):
		blessing = {"kind": b.kind, "n": clampi(int(b.get("n", 1)), 1, 2)}
	cursed = d.get("cursed", false) == true
	_recompute()
	c.hp = clampi(int(d.hp), 0, c.max_hp)
	c.energy = maxi(int(d.energy), 0)  # energie nad maximem (snídaně, jídlo, meditace) platí do spánku
	c.meditated = d.get("meditated", false) == true
	for id in d.get("casts", {}):
		c.casts[id] = int(d.casts[id])
	for id in d.get("unlocked", []):
		if ABILITY_ORDER.has(id) and not id in unlocked:
			unlocked.append(id)
	c.mana = clampi(int(d.mana), 0, c.max_mana)
	# Výběr do boje: jen známé schopnosti, nejvýš 4. Prázdný (nebo starší uložená hra) = výchozí.
	var loadout: Array[String] = []
	for id in d.get("loadout", []):
		if id in known() and not id in loadout and loadout.size() < loadout_size():
			loadout.append(id)
	if not loadout.is_empty():
		c.abilities = loadout
	# Starší uložená hra: zeptá se jen na Bouři (tu hráči přehlíželi), ne na všechno, co má mimo boj.
	offered.assign(d.get("offered", known().filter(func(id): return id != "thunderstorm")))


## Odemčené schopnosti v pořadí nabídky.
func known() -> Array[String]:
	var out: Array[String] = []
	for id in ABILITY_ORDER:
		if id in unlocked:
			out.append(id)
	return out


## Odemkne schopnost (volají ji úkoly Š1 až Š5) a vezme ji do boje, když je v něm místo.
func unlock(id: String) -> bool:
	if not ABILITY_ORDER.has(id) or id in unlocked:
		return false
	unlocked.append(id)
	if c.abilities.size() < loadout_size():
		c.abilities.append(id)
	return true



## První schopnost, která se nevešla do boje a hráč o ní ještě nerozhodl ("" = žádná).
func unplaced() -> String:
	if c.abilities.size() < loadout_size():
		return ""  # volné místo: unlock ji zařadí sám
	for id in known():
		if not id in c.abilities and not id in offered:
			return id
	return ""


## Přidá nebo odebere schopnost z výběru do boje. Výběr má 1 až 4 známé schopnosti.
func toggle_loadout(id: String) -> bool:
	if id in c.abilities:
		if c.abilities.size() <= 1:
			return false
		c.abilities.erase(id)
		offered.append(id)
		return true
	if not id in known() or c.abilities.size() >= loadout_size():
		return false
	c.abilities.append(id)
	return true


## Úroveň těžby (docs: Těžba): 1 bod za vytěžený kus, součet bodů pro úroveň 1..10.
const MINING_XP := [0, 10, 30, 60, 100, 150, 210, 280, 360, 450]
var mining_xp := 0


func mining_level() -> int:
	var lvl := 0
	for need in MINING_XP:
		if mining_xp >= need:
			lvl += 1
	return lvl


## Vrátí počet nových úrovní těžby.
func add_mining_xp(amount: int) -> int:
	var before := mining_level()
	mining_xp += maxi(amount, 0)
	return mining_level() - before


func add_temp(stat: String, amount: int) -> void:
	temp[stat] = temp.get(stat, 0) + amount
	_recompute()


func clear_temp() -> void:
	temp = {}
	blessing = {}  # požehnání Svitu platí do rána jako jídlo
	_recompute()


## Výroba: úroveň 1 až 10 podle bodů (docs: inventar-a-vyroba, Výroba).
const CRAFT_XP := [0, 15, 45, 90, 150, 225, 315, 420, 540, 675]
var craft_xp := 0


func craft_level() -> int:
	return level_of(craft_xp)


static func level_of(points_: int) -> int:
	var lvl := 0
	for need in CRAFT_XP:
		if points_ >= need:
			lvl += 1
	return lvl


## Podkategorie Výroby od kapitoly 2 (docs: inventar-a-vyroba, Výroba v kapitole 2): podkategorie -> zkušenosti.
## Prázdné = kapitola 1, jedna Výroba. Alchymie, Truhlařství a Kamenictví přibudou u učitelů (začnou od 1).
const CRAFTS := ["tanning", "sewing", "smithing", "cooking", "carpentry", "alchemy", "stonework"]  ## poslední tři od učitelů (začnou od 1)
var craft_sub := {}

## Strom voleb Výroby (kapitola 2, docs: inventar-a-vyroba): na celkové Výrobě 3, 5, 7 a 9 jedna ze dvou schopností.
const PERKS := {3: ["steady_hand", "quick_hands"], 5: ["quick_start", "regular"], 7: ["master_touch", "apprentice"], 9: ["workshop_master", "mender"]}
var craft_perks := {}  ## úroveň -> zvolená schopnost

## Strom voleb Těžby (kapitola 2, docs: design-dokument, Těžba): volí se u ložiska.
const MINE_PERKS := {3: ["thrifty_strike", "ore_nose"], 5: ["strong_arm", "quiet_dig"], 7: ["steady_vein", "gem_eye"], 9: ["vein_master", "steward_trust"]}
const THRIFT_MAX := 3  ## Šetrný úder vrátí nejvýš tolik energie za den
var mine_perks := {}  ## úroveň -> zvolená schopnost
var thrift := [0, 0]  ## Šetrný úder: [den, kolikrát už vrátil energii]
var wood_xp := 0  ## Kácení: samostatná úroveň (rozhodl uživatel 10. 12. 2026), tabulka jako Výroba


func wood_level() -> int:
	return level_of(wood_xp)
var perk_day := -1  ## den, kdy už byla použita Rychlá práce


func has_perk(id: String) -> bool:
	return id in craft_perks.values() or id in mine_perks.values()


## Nejnižší dosažená úroveň stromu bez volby, 0 = nic nečeká (kapitola 1 nic).
func pending_perk() -> int:
	if craft_sub.is_empty():
		return 0
	for lvl in PERKS:
		if craft_level() >= lvl and not craft_perks.has(lvl):
			return lvl
	return 0


func pick_perk(id: String) -> bool:
	var lvl := pending_perk()
	if lvl == 0 or not id in PERKS[lvl]:
		return false
	craft_perks[lvl] = id
	return true


func pending_mine_perk() -> int:
	if craft_sub.is_empty():
		return 0
	for lvl in MINE_PERKS:
		if mining_level() >= lvl and not mine_perks.has(lvl):
			return lvl
	return 0


## Šetrný úder: ložisko se zásahem v zelené vrátí 1 energii, nejvýš THRIFT_MAX za den. Vrátí, kolik přidal.
func thrift_refund(results: Array) -> int:
	if not has_perk("thrifty_strike") or not "hit" in results:
		return 0
	if thrift[0] != Day.day:
		thrift = [Day.day, 0]
	if thrift[1] >= THRIFT_MAX:
		return 0
	thrift[1] += 1
	c.energy += 1
	return 1


func sub_level(k: String) -> int:
	return level_of(craft_sub.get(k, 0))


## Plné zkušenosti podkategorii, polovina (nahoru) celkové Výrobě. Vrátí počet nových úrovní podkategorie.
func add_sub_xp(k: String, amount: int) -> int:
	var before := sub_level(k)
	craft_sub[k] = craft_sub.get(k, 0) + maxi(amount, 0)
	add_craft_xp(ceili(maxi(amount, 0) / 2.0))
	return sub_level(k) - before


## Přechod do kapitoly 2: každá podkategorie dostane dosavadní úroveň Výroby (od začátku úrovně), celková si nechá své zkušenosti.
func split_crafts() -> void:
	if craft_sub.is_empty():
		for k in CRAFTS.slice(0, 4):  # nová řemesla se učí u učitelů
			craft_sub[k] = CRAFT_XP[craft_level() - 1]


## Vrátí počet nových úrovní Výroby.
func add_craft_xp(amount: int) -> int:
	var before := craft_level()
	craft_xp += maxi(amount, 0)
	return craft_level() - before

