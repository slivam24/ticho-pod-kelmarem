class_name CombatData
## Data boje. Pět schopností hrdiny podle docs/design-dokument.md (rozhodnuto 5. 12. 2026), nepřátelé podle SRD 5.2.1 (CC-BY-4.0).
## Cena schopnosti: energy (výchozí 1), mana (výchozí 0), cd = cooldown v tazích (výchozí 0).

const ENERGY_COST := 1  ## cena jednoho úderu při těžbě (platí jen pro těžbu)

## kind: attack (d20 + stat + bonus dovednosti + hit proti Obraně), save (cíl hází d20 + save proti 8 + stat + bonus dovednosti,
## při úspěchu polovina), heal, bless, cleanse (zruší stavy jako otrava), meditate (mana + první použití za den energie).
## target: enemy, all_enemies, self. dice: [počet, stěny]. add_mod: kolikrát se přičte modifikátor stat k zásahu kostek.
const ABILITIES := {
	"strike": {"name": "AB_STRIKE", "energy": 2, "kind": "attack", "stat": "sil", "acc": "int", "hit": -3, "dice": [2, 8], "add_mod": 2, "target": "enemy"},
	"cure": {"name": "AB_CURE", "mana": 2, "cd": 1, "kind": "heal", "stat": "mdr", "dice": [2, 8], "add_mod": 1, "cleanse_from": 3, "target": "self"},
	"lightning_bolt": {"name": "AB_LIGHTNING_BOLT", "mana": 2, "kind": "attack", "stat": "mdr", "acc": "int", "dice": [1, 8], "add_mod": 1, "target": "enemy", "elem": "air"},
	"meditate": {"name": "AB_MEDITATE", "energy": 0, "cd": 4, "kind": "meditate", "mana_gain": 4, "energy_gain": 2, "target": "self"},
	"thunderstorm": {"name": "AB_THUNDERSTORM", "mana": 5, "cd": 3, "kind": "save", "stat": "mdr", "save": "obr", "dice": [3, 8], "add_mod": 1, "target": "all_enemies", "elem": "air"},
	## Elementálové (kapitola 2, docs: dalsi-plany 4): stupeň větve nahradí schopnost silnější, "resist" platí, dokud je nasazená.
	"water_jet_1": {"name": "AB_WATER_JET_1", "mana": 2, "kind": "attack", "stat": "mdr", "acc": "int", "dice": [1, 6], "add_mod": 1, "target": "enemy", "elem": "water", "resist": 0.1},
	"water_jet_2": {"name": "AB_WATER_JET_2", "mana": 2, "kind": "attack", "stat": "mdr", "acc": "int", "dice": [2, 6], "add_mod": 1, "target": "enemy", "elem": "water", "resist": 0.2},
	"water_jet_3": {"name": "AB_WATER_JET_3", "mana": 3, "kind": "attack", "stat": "mdr", "acc": "int", "dice": [3, 6], "add_mod": 1, "target": "enemy", "elem": "water", "resist": 0.3},
	"stone_shot_1": {"name": "AB_STONE_SHOT_1", "mana": 3, "kind": "attack", "stat": "mdr", "acc": "int", "dice": [1, 8], "add_mod": 1, "target": "enemy", "elem": "earth", "resist": 0.1},
	"stone_shot_2": {"name": "AB_STONE_SHOT_2", "mana": 3, "kind": "attack", "stat": "mdr", "acc": "int", "dice": [2, 8], "add_mod": 1, "target": "enemy", "elem": "earth", "resist": 0.2},
	"stone_shot_3": {"name": "AB_STONE_SHOT_3", "mana": 4, "kind": "attack", "stat": "mdr", "acc": "int", "dice": [3, 8], "add_mod": 1, "target": "enemy", "elem": "earth", "resist": 0.3},
	## Role ve větvích (docs: dalsi-plany 4.2): stupeň 2 obrana, stupeň 3 hromadný útok, Bahno je kombinace vody a země.
	"water_ward": {"name": "AB_WATER_WARD", "mana": 2, "cd": 3, "kind": "ward", "turns": 3, "target": "self", "elem": "water"},
	"stone_skin": {"name": "AB_STONE_SKIN", "mana": 2, "cd": 3, "kind": "guard", "def": 3, "turns": 3, "target": "self", "elem": "earth"},
	"tidal_wave": {"name": "AB_TIDAL_WAVE", "mana": 4, "cd": 2, "kind": "save", "stat": "mdr", "save": "obr", "dice": [2, 6], "add_mod": 1, "target": "all_enemies", "elem": "water"},
	"quake": {"name": "AB_QUAKE", "mana": 5, "cd": 3, "kind": "save", "stat": "mdr", "save": "obr", "dice": [2, 8], "add_mod": 1, "target": "all_enemies", "elem": "earth", "slow": 1},
	"mud": {"name": "AB_MUD", "mana": 4, "cd": 4, "kind": "slow", "stat": "mdr", "save": "obr", "turns": 1, "target": "all_enemies", "needs": ["water", "earth"]},
	"shadow_fist": {"name": "AB_SHADOW_FIST", "kind": "attack", "stat": "sil", "dice": [1, 8], "add_mod": 1, "target": "enemy", "elem": "earth"},
	"tusk": {"name": "AB_TUSK", "kind": "attack", "stat": "sil", "dice": [1, 8], "add_mod": 1, "target": "enemy"},
	"spit": {"name": "AB_SPIT", "kind": "attack", "stat": "obr", "dice": [1, 6], "add_mod": 1, "target": "enemy", "elem": "water"},
	"mole_claw": {"name": "AB_CLAW", "kind": "attack", "stat": "sil", "dice": [1, 6], "add_mod": 1, "target": "enemy", "elem": "earth"},
	"bite": {"name": "AB_BITE", "kind": "attack", "stat": "obr", "dice": [1, 3], "target": "enemy"},
	"big_bite": {"name": "AB_BITE", "kind": "attack", "stat": "obr", "dice": [1, 4], "add_mod": 1, "target": "enemy"},
	"guardian_bite": {"name": "AB_BITE", "kind": "attack", "stat": "obr", "dice": [1, 6], "add_mod": 1, "target": "enemy"},
	"goblin_blade": {"name": "AB_GOBLIN_BLADE", "kind": "attack", "stat": "obr", "dice": [1, 6], "add_mod": 1, "target": "enemy"},
	"hunter_maw": {"name": "AB_HUNTER_MAW", "kind": "attack", "stat": "sil", "dice": [6, 10], "add_mod": 1, "target": "enemy"},
	"guard_halberd": {"name": "AB_GUARD_HALBERD", "kind": "attack", "stat": "sil", "dice": [1, 10], "add_mod": 1, "target": "enemy"},
	"claw": {"name": "AB_CLAW", "kind": "attack", "stat": "sil", "dice": [1, 6], "add_mod": 1, "target": "enemy"},
	"crushing_bite": {"name": "AB_CRUSHING_BITE", "mana": 2, "cd": 1, "kind": "attack", "stat": "sil", "dice": [2, 6], "add_mod": 1, "target": "enemy"},
}

const NO_FLEE := 30  ## obtížnost útěku, od které se z boje utéct nedá (zkouška, stráže starosty, Temný lovec)


static func energy_cost(id: String) -> int:
	return ABILITIES[id].get("energy", 1)


static func mana_cost(id: String) -> int:
	return ABILITIES[id].get("mana", 0)


static func cooldown(id: String) -> int:
	return ABILITIES[id].get("cd", 0)

## sprite + frames (výchozí 4×4): vzhled na mapě i v boji. Krysa je oproti SRD zesílená (4 životy, 1d3), rozhodnuto 3. 12. 2026.
const ENEMIES := {
	"rat": {"name": "EN_RAT", "hp": 4, "defense": 0, "energy": 10, "mana": 0, "prof": 2,
		"mods": {"obr": 0, "odl": -1}, "abilities": ["bite"], "xp": 1, "sprite": "res://assets/ninja/actors/Mouse/SpriteSheet.png",
		"flee_dc": 5, "drops": {"rat_tail": 0.5, "rat_pelt": 0.5, "rat_meat": 0.4}},
	## Velká krysa podle SRD (7 životů, kousnutí +5 za 1d4 + 3, Obrana 1 = přirozená zbroj od 9. 12. 2026), bez Pack Tactics. Rozhodnuto 4. 12. 2026.
	"big_rat": {"name": "EN_BIG_RAT", "hp": 7, "defense": 1, "energy": 12, "mana": 0, "prof": 2,
		"mods": {"obr": 3, "odl": 0}, "abilities": ["big_bite"], "xp": 3,
		"flee_dc": 10, "sprite": "res://assets/ninja/actors/MouseBlack/SpriteSheet.png",
		"drops": {"big_rat_tail": 1.0, "rat_pelt": 1.0, "rat_meat": 0.8}},
	## Krysa ze sýpky (K2-M6, úkol Krysy v sýpce): velká krysa, vlastní druh, ať se do úkolu nepočítají krysy z dolu.
	"barn_rat": {"name": "EN_BARN_RAT", "hp": 7, "defense": 1, "energy": 12, "mana": 0, "prof": 2,
		"mods": {"obr": 3, "odl": 0}, "abilities": ["big_bite"], "xp": 3,
		"flee_dc": 10, "sprite": "res://assets/ninja/actors/MouseBlack/SpriteSheet.png",
		"drops": {"rat_pelt": 1.0, "rat_meat": 0.8}},
	## Krysí strážce (vlastní, 5. 12. 2026, oblast 3): 20 životů, Obrana 2, kousnutí +5 za 1d6 + 3, 6 zkušeností.
	"rat_guardian": {"name": "EN_RAT_GUARDIAN", "hp": 20, "defense": 2, "energy": 14, "mana": 0, "prof": 2,
		"mods": {"obr": 3, "odl": 2}, "abilities": ["guardian_bite"], "xp": 6, "flee_dc": 12,
		"sprite": "res://assets/ninja/actors/MouseBlack/SpriteSheet.png", "tint": Color(1.0, 0.7, 0.5),
		"drops": {"big_rat_tail": 1.0, "rat_pelt": 1.0, "rat_meat": 0.8}},
	## Boss: Krysí matka, síla podle Goblin Boss ze SRD (CR 1). Drtivé kousnutí stojí manu, pak drápy. Rozhodnuto 4. 12. 2026.
	## Kamenný stín (šamanská zkouška, kapitola 2): stopa cizí vůle ve vizi, zemní, blesk ho skoro nebere.
	## Les u potoka (K2-M5). Čísla rozhodl Claude, zatím, ladí se hraním (hrdina kapitoly 2 má úroveň 10).
	## Goblin ze skrytého dolu (K2-M7): služebník Hlubinné říše, čísla rozhodl Claude (hrdina má úroveň 10). Stráží Temný opál.
	"goblin": {"name": "EN_GOBLIN", "hp": 14, "defense": 1, "energy": 16, "mana": 0, "prof": 3,
		"mods": {"sil": 1, "obr": 3, "odl": 1}, "abilities": ["goblin_blade"], "xp": 5, "flee_dc": 12,
		"sprite": "res://assets/own/pistik/SpriteSheet.png", "frames": Vector2i(4, 7), "tint": Color(0.75, 0.9, 0.7), "drops": {"rough_stone": 0.5}},
	## Mor-Gazh, velitel goblinů (9.14): nepovinný miniboss u tábora, stojí tam jen během úkolu Prokleté kameny, s goblinem po boku.
	"mor_gazh": {"name": "EN_MOR_GAZH", "hp": 34, "defense": 2, "energy": 24, "mana": 6, "prof": 4,
		"mods": {"sil": 3, "obr": 2, "odl": 3}, "abilities": ["goblin_blade", "crushing_bite"], "xp": 14, "flee_dc": 15,
		"sprite": "res://assets/own/pistik/SpriteSheet.png", "frames": Vector2i(4, 7), "tint": Color(0.55, 0.6, 0.5), "drops": {"dark_opal": 1.0}},
	## Temný lovec (K2-M7, 9.13): starostova šelma, neporazitelná (čísla záměrně mimo hru), od soumraku u palisády. Prohra = probuzení u kněžky.
	"dark_hunter": {"name": "EN_DARK_HUNTER", "hp": 999, "defense": 20, "energy": 99, "mana": 0, "prof": 10,
		"mods": {"sil": 10, "obr": 10, "odl": 10}, "abilities": ["hunter_maw"], "xp": 0, "flee_dc": 99, "drops": {},
		"sprite": "res://assets/own/dark_hunter.png", "frames": Vector2i(1, 1),
		"float": true, "pounce": 3, "unknown": true},  # mrak se vznáší, zaútočí sám na 3 políčka, v boji nejde odhadnout (uživatel 21. 12. 2026)
	## Starostova stráž (K2-M7, odhalení): dva strážci a goblin u přístroje, jednou, jen během úkolu. Čísla Claude.
	"mayor_guard": {"name": "EN_MAYOR_GUARD", "hp": 24, "defense": 2, "energy": 20, "mana": 0, "prof": 4,
		"mods": {"sil": 3, "obr": 2, "odl": 2}, "abilities": ["guard_halberd"], "xp": 10, "flee_dc": 99, "drops": {},
		"sprite": "res://assets/ninja/actors/Guard/SpriteSheet.png", "frames": Vector2i(4, 7)},
	"boar": {"name": "EN_BOAR", "hp": 18, "defense": 1, "energy": 20, "mana": 0, "prof": 3,
		"mods": {"sil": 3, "obr": 1, "odl": 2}, "abilities": ["tusk"], "xp": 5, "flee_dc": 12, "drops": {"boar_hide": 1.0, "healing_herb": 0.3},
		"sprite": "res://assets/own/boar.png", "frames": Vector2i(1, 1)},
	"newt": {"name": "EN_NEWT", "hp": 10, "defense": 0, "energy": 16, "mana": 0, "prof": 2,
		"mods": {"obr": 2, "odl": 0}, "abilities": ["spit"], "xp": 3, "flee_dc": 8,
		"elem": "water", "resist": {"water": 0.5}, "drops": {"healing_herb": 0.5, "glowcap": 0.2},
		"sprite": "res://assets/own/newt.png", "frames": Vector2i(1, 1)},
	"mole": {"name": "EN_MOLE", "hp": 14, "defense": 2, "energy": 18, "mana": 0, "prof": 2,
		"mods": {"sil": 2, "obr": 0, "odl": 2}, "abilities": ["mole_claw"], "xp": 4, "flee_dc": 10,
		"elem": "earth", "resist": {"air": 0.5}, "drops": {"rough_stone": 0.6, "ore": 0.5},
		"sprite": "res://assets/own/mole.png", "frames": Vector2i(1, 1)},
	"stone_shadow": {"name": "EN_STONE_SHADOW", "hp": 30, "defense": 2, "energy": 30, "mana": 0, "prof": 3,
		"mods": {"sil": 3, "obr": 0, "odl": 3}, "abilities": ["shadow_fist"], "xp": 12, "flee_dc": 30,
		"elem": "earth", "resist": {"air": 0.5}, "sprite": "res://assets/ninja/actors/Spirit/SpriteSheet.png", "tint": Color(0.55, 0.5, 0.45)},
	## Svázaný duch kamene (úkol Klepání ve skále, 26. 12. 2026): slabší Kamenný stín, jde od něj utéct. Čísla Claude.
	"bound_spirit": {"name": "EN_BOUND_SPIRIT", "hp": 26, "defense": 2, "energy": 24, "mana": 0, "prof": 3,
		"mods": {"sil": 3, "obr": 0, "odl": 2}, "abilities": ["shadow_fist"], "xp": 8, "flee_dc": 12,
		"elem": "earth", "resist": {"air": 0.5}, "sprite": "res://assets/ninja/actors/Spirit/SpriteSheet.png", "tint": Color(0.75, 0.68, 0.55)},
	"rat_mother": {"name": "EN_RAT_MOTHER", "hp": 40, "defense": 2, "energy": 30, "mana": 6, "prof": 3,
		"mods": {"sil": 3, "obr": 2, "odl": 2}, "abilities": ["crushing_bite", "claw"], "xp": 15, "flee_dc": 14,
		"sprite": "res://assets/ninja/actors/GiantRacoon/RatMother.png", "frames": Vector2i(1, 1)},
}


## Živly (docs: dalsi-plany 4.3): odolnost cíle ubere poškození, protilehlý živel cíle přidá 25 %.
const OPPOSITE := {"water": "fire", "fire": "water", "earth": "air", "air": "earth"}
const WEAK := 1.25


static func elem_mult(elem: String, t: Combatant) -> float:
	if elem == "":
		return 1.0
	return (1.0 - t.resist_of(elem)) * (WEAK if t.elem != "" and OPPOSITE.get(elem) == t.elem else 1.0)


## Útok (uživatel 9. 12. 2026): zásah d20 + vlastnost zásahu + dovednost + "hit" >= HIT_BASE + Obratnost cíle (1 vždy mine, 20 vždy trefí),
## pak úhyb cíle d20 + Obratnost >= 20 + Obratnost útočníka (5 až 25 %, kritický zásah nejde), pak Obrana ubere 1 poškození
## za bod, nejvýš polovinu, i u kouzel (uživatel 9. 12. 2026). Hrdina míří Inteligencí ("acc"), nepřátelé vlastností útoku.
const HIT_BASE := 11
const DODGE_MIN_ROLL := 16  ## úhyb nejvýš 25 %


## Hod d20, od kterého cíl uhne (16 až 20).
static func dodge_need(attacker_obr: int, target_obr: int) -> int:
	return clampi(20 + attacker_obr - target_obr, DODGE_MIN_ROLL, 20)


## Poškození po Obraně: 1 za bod, nejvýš polovina (zaokrouhleno ve prospěch útočníka).
static func armored(dmg: int, armor: int) -> int:
	return dmg - mini(maxi(armor, 0), dmg / 2)


## Kořist z poražených nepřátel: {předmět: počet}. Každý předmět padá se svou šancí.
static func roll_drops(enemy_ids: Array, rng: RandomNumberGenerator) -> Dictionary:
	var out := {}
	for id in enemy_ids:
		var drops: Dictionary = ENEMIES[id].get("drops", {})
		for item in drops:
			if rng.randf() < drops[item]:
				out[item] = out.get(item, 0) + 1
	return out


## Skupiny nepřátel podle oblasti dolů: [váha, [nepřátelé]] (docs: Oblasti dolů a nepřátelé, 5. 12. 2026).
const GROUPS := {
	1: [[80, ["rat"]], [20, ["rat", "rat"]]],
	2: [[30, ["big_rat"]], [25, ["rat", "rat", "rat"]], [25, ["big_rat", "rat", "rat"]], [20, ["big_rat", "big_rat"]]],
	## Les u potoka (K2-M5, rozhodl Claude, zatím): divočák, mloci z potoka (voda), kamenný krtek (země, Blesk napůl).
	"les": [[35, ["boar"]], [25, ["newt", "newt"]], [20, ["mole"]], [20, ["boar", "mole"]]],
	3: [[30, ["big_rat", "big_rat", "big_rat"]], [30, ["rat_guardian", "big_rat", "big_rat"]],
		[25, ["rat_guardian", "rat_guardian", "big_rat"]], [15, ["rat_guardian", "rat_guardian", "rat_guardian"]]],
}


## Vylosuje skupinu pro oblast. single = hrdina ještě nemá Blesk: z víc nepřátel zbude jen první.
static func roll_group(area, single: bool, rng: RandomNumberGenerator) -> Array:
	var table: Array = GROUPS[area]
	var total := 0
	for row in table:
		total += row[0]
	var pick := rng.randi_range(1, total)
	for row in table:
		pick -= row[0]
		if pick <= 0:
			return row[1].slice(0, 1) if single else row[1].duplicate()
	return table[0][1].duplicate()
