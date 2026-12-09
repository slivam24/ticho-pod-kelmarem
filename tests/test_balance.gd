extends SceneTree
## Test vyvážení (bez okna): godot --headless --path . -s res://tests/test_balance.gd
## Ceny bez smyčky zlaťáků, souboje v pásmech výher (stovky bojů s pevnou náhodou), norma proti denní energii.
## Pásma jsou odhad, upravují se podle toho, jak rychle má hra ubíhat (deník 9. 12. 2026).

var failed := false
var hero
var inv
var craft
var day

const MAX_REP := 100
const MAX_CHA := 10  ## 9 bodů za úrovně a prsten Charismy
const FIGHTS := 400


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	hero = root.get_node("Hero")
	inv = root.get_node("Inventory")
	craft = root.get_node("Craft")
	day = root.get_node("Day")
	economy()
	combat()
	norm()
	quit(1 if failed else 0)


# --- 1 a 2: ceny a smyčky zlaťáků ---

func economy() -> void:
	for id in Shop.GOODS:
		if not Shop.can_sell(id):
			continue
		var loop := false
		for rep in range(-100, 101, 10):
			loop = loop or Shop.buy_price(id, rep) <= Shop.sell_price(id, rep)
		check(not loop, "%s: koupit a prodat zpět je vždy ztráta" % id)
		var buy := Shop.buy_price(id, MAX_REP)
		var sell := Shop.sell_price(id, MAX_REP)
		check(buy >= 2 * sell, "%s: marže aspoň 2× i po slevách (%d proti %d)" % [id, buy, sell])
	for id in craft.RECIPES:
		var r: Dictionary = craft.RECIPES[id]
		if not r.has("piece"):
			continue
		if r["in"].keys().all(func(i): return i in Shop.GOODS):
			var cost := 0
			for i in r["in"]:
				cost += Shop.buy_price(i, MAX_REP) * r["in"][i]
			var best := Shop.piece_price({"id": id, "q": 10, "dur": 1, "max": 1}, MAX_REP, MAX_CHA)
			check(best <= cost, "%s: koupit suroviny, vyrobit a prodat nevydělá (%d za suroviny, prodej nejvýš %d)" % [id, cost, best])
		var y: Dictionary = craft.salvage_yield({"id": id})
		check(y.keys().all(func(i): return y[i] < r["in"].get(i, 0)), "%s: rozebrání vrátí méně, než se vložilo" % id)


# --- 3: souboje v pásmech výher ---

const ALL := ["strike", "cure", "lightning_bolt", "thunderstorm"]
const NO_STORM := ["strike", "cure", "meditate", "lightning_bolt"]
const DUNGEON := [["rat_guardian", "rat_guardian"], ["rat_guardian", "rat_guardian"], ["rat_mother"]]


func combat() -> void:
	band("krysa, úroveň 1, jen Úder", 1, ["strike"], [["rat"]], 0, 0.9, 1.0)
	band("2 krysy, úroveň 1, jen Úder", 1, ["strike"], [["rat", "rat"]], 0, 0.6, 1.0)
	band("velká krysa a 2 krysy, úroveň 3, bez Bouře", 3, NO_STORM, [["big_rat", "rat", "rat"]], 0, 0.8, 1.0)
	band("3 strážci, úroveň 5, s Bouří", 5, ALL, [["rat_guardian", "rat_guardian", "rat_guardian"]], 2, 0.6, 1.0)
	band("3 strážci, úroveň 5, bez Bouře", 5, NO_STORM, [["rat_guardian", "rat_guardian", "rat_guardian"]], 2, 0.0, 0.5)
	# Dungeon: dvě dvojice strážců a Krysí matka bez odpočinku. Hrdina bez prstenů Moudrosti a krumpáče je slabší než skutečný hráč.
	# Pásma podle robota (uživatel 9. 12. 2026): Obrana snižuje i kouzla, robot vyhraje na úrovni 10 za 1 až 3 pokusy.
	band("dungeon, úroveň 7, s Bouří, 2 lektvary", 7, ALL, DUNGEON, 2, 0.05, 0.6)
	band("dungeon, úroveň 7, bez Bouře, 2 lektvary", 7, NO_STORM, DUNGEON, 2, 0.0, 0.1)
	band("dungeon, úroveň 10, s Bouří, 2 lektvary", 10, ALL, DUNGEON, 2, 0.5, 1.0)
	band("(přehled) Krysí matka sama, úroveň 7, bez Bouře", 7, NO_STORM, [["rat_mother"]], 0, 0.0, 1.0)


## Běžná zbroj podle úrovně (Obrana 0, 1, 5, 6, 8): co si hráč do té doby vyrobí nebo koupí.
## Zbroj a prsteny jako robot, který dává 20 % energie do výroby (9. 12. 2026: Obrana kolem 6 a 2 až 4 prsteny od úrovně 7).
const KIT := {1: [], 3: ["cloth_cap"], 5: ["leather_helmet", "leather_vest", "leather_boots", "ring_odl"],
		7: ["leather_helmet", "leather_vest", "leather_boots", "leather_gloves", "ring_odl", "ring_odl", "ring_endurance"],
		10: ["mine_helmet", "sturdy_vest", "leather_boots", "leather_gloves", "ring_odl", "ring_odl", "ring_odl", "ring_endurance"]}


## Hrdina s běžnou zbrojí, body za úrovně jako robot (střídavě Moudrost, Inteligence, Odolnost).
func make_hero(level: int, abilities: Array) -> void:
	hero.reset()
	var gear = root.get_node("Gear")
	var kit: Array = KIT[KIT.keys().filter(func(k): return k <= level).max()]
	for id in kit:
		gear.add_piece(id)
		gear.equip(gear.bag().back().uid)
	hero.add_xp(hero.XP_TABLE[level - 1])
	for i in level - 1:
		hero.add_point(["mdr", "int", "odl"][i % 3])
	hero.unlocked.assign(abilities)
	hero.c.abilities.assign(abilities)


## fights: boje za sebou bez odpočinku (život, energie, mana a lektvary se přenášejí), výhra = vyhraje všechny.
func band(label: String, level: int, abilities: Array, fights: Array, potions: int, lo: float, hi: float) -> void:
	make_hero(level, abilities)
	var h: Combatant = hero.c
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var wins := 0
	for n in FIGHTS:
		h.hp = h.max_hp
		h.energy = h.max_energy
		h.mana = h.max_mana
		h.statuses.clear()
		inv.remove("potion_healing", inv.count("potion_healing"))
		inv.remove("potion_energy", inv.count("potion_energy"))
		inv.add("potion_healing", potions, true)
		inv.add("potion_energy", potions, true)
		var won := true
		for enemies in fights:
			var b := Battle.new([h], enemies.map(func(e): return Combatant.from_enemy(e)), rng)
			for t in 500:
				if b.outcome != "":
					break
				if b.current().side == 1:
					b.enemy_turn()
				else:
					hero_move(b)
			won = won and b.outcome == "won"
			if not won:
				break
		wins += int(won)
	var rate := float(wins) / FIGHTS
	check(rate >= lo and rate <= hi, "%s: výhry %d %% (pásmo %d až %d %%)" % [label, roundi(rate * 100), roundi(lo * 100), roundi(hi * 100)])


## Stejná volba tahu jako robot v test_playthrough (battle_move).
func hero_move(b: Battle) -> void:
	var h := b.current()
	var foes := b.foes(h)
	if h.hp < h.max_hp * 0.4 and "cure" in h.abilities and b.can_use(h, "cure"):
		b.use("cure")
	elif h.hp < h.max_hp * 0.4 and inv.count("potion_healing") > 0:
		b.use_item("potion_healing", inv)
	elif foes.size() > 1 and "thunderstorm" in h.abilities and b.can_use(h, "thunderstorm"):
		b.use("thunderstorm")
	elif "lightning_bolt" in h.abilities and b.can_use(h, "lightning_bolt"):
		b.use("lightning_bolt", foes[foes.size() - 1])
	elif "meditate" in h.abilities and h.mana < 2 and b.can_use(h, "meditate") and h.energy > 4:
		b.use("meditate")
	elif b.can_use(h, "strike"):
		b.use("strike", foes[foes.size() - 1])
	elif inv.count("potion_energy") > 0:
		b.use_item("potion_energy", inv)
	else:
		b.flee()


# --- 4: norma proti denní energii ---

## [oblast, od úrovně těžby, odolnost ložiska, výnos] (docs: Oblasti dolů)
const AREAS := [[1, 1, Vector2i(3, 8), 2], [2, 4, Vector2i(7, 13), 3], [3, 7, Vector2i(12, 20), 4]]
const AIM_ERROR := 0.15  ## průměrný hráč: úder padne nejvýš 15 % lišty od středu zóny
const VEINS := 300
const NORM_SHARE := 0.6  ## norma smí vzít nejvýš tolik denní energie
const DAY_ENERGY := 18  ## 12 základ + snídaně 2 + meditace 2 + houbová polévka 2 (uživatel: s tím se počítá)


func norm() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for level in range(1, 11):
		var area: Array = AREAS.filter(func(a): return level >= a[1]).back()
		var strikes := 0
		for v in VEINS:
			var m := Mining.new(level, 1, rng, area[2])
			while not m.broken():
				m.strike(clampf(m.center + rng.randf_range(-AIM_ERROR, AIM_ERROR), 0.0, 1.0))
			strikes += m.results.size()
		var veins := ceili(level * day.NORM_PER_LEVEL / float(area[3]))
		var energy := veins * float(strikes) / VEINS
		check(energy <= DAY_ENERGY * NORM_SHARE, "těžba %d, oblast %d: norma %d rudy za %.1f energie z %d" % [level, area[0], level * day.NORM_PER_LEVEL, energy, DAY_ENERGY])
