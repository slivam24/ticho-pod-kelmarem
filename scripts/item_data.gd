class_name ItemData
## Předměty. kind: material (suroviny), consumable (dá se použít). hp: [počet kostek, stěny, bonus].
## icon: obrázek do inventáře, obchodu a na mapu (Ninja Adventure nebo vlastní assets/own).
## buy: cena u obchodníka, sell: výkup (zlaťáky, rozhodnuto 4. 12. 2026, docs: Ekonomika a norma).
## energy, mana: pevná obnova (rozhodnuto 4. 12. 2026, docs: Energie, den a jídlo).

const ITEMS := {
	"ore": {"name": "IT_ORE", "desc": "IT_ORE_DESC", "kind": "material", "sell": 1, "icon": "res://assets/own/items/ore.png"},
	# Potion of Healing z D&D SRD 5.2.1 (CC-BY-4.0): 2d4 + 2.
	"potion_healing": {"name": "IT_POTION_HEALING", "desc": "IT_POTION_HEALING_DESC", "kind": "consumable", "hp": [2, 4, 2], "buy": 32, "sell": 10, "icon": "res://assets/own/items/potion_healing.png"},
	"potion_energy": {"name": "IT_POTION_ENERGY", "desc": "IT_POTION_ENERGY_DESC", "kind": "consumable", "energy": 4, "buy": 21, "sell": 7, "icon": "res://assets/own/items/potion_energy.png"},
	"potion_mana": {"name": "IT_POTION_MANA", "desc": "IT_POTION_MANA_DESC", "kind": "consumable", "mana": 4, "buy": 21, "sell": 7, "icon": "res://assets/own/items/potion_mana.png"},
	# Kořist z krys (rozhodnuto 4. 12. 2026): ocasy pro stráže za reputaci, kožichy na pozdější výrobu. Nejdou prodat.
	"rat_tail": {"name": "IT_RAT_TAIL", "desc": "IT_RAT_TAIL_DESC", "kind": "material", "icon": "res://assets/own/rat_tail.png"},
	"rat_pelt": {"name": "IT_RAT_PELT", "desc": "IT_RAT_PELT_DESC", "kind": "material", "icon": "res://assets/own/rat_pelt.png"},
	"boar_hide": {"name": "IT_BOAR_HIDE", "desc": "IT_BOAR_HIDE_DESC", "kind": "material", "buy": 10, "sell": 3, "icon": "res://assets/own/items/boar_hide.png"},
	"rat_meat": {"name": "IT_RAT_MEAT", "desc": "IT_RAT_MEAT_DESC", "kind": "material", "icon": "res://assets/own/rat_meat.png"},
	# Druhé jídlo dne (docs: Jídlo a hlad): nasytí a dá energii do spánku (i nad maximum), dušené maso navíc +1 vlastnost. Steak podle kvality: Zmetek −3, Špatná −1 (Těžký žaludek), Slabá 0, Normální +3.
	"rat_steak_1": {"name": "IT_RAT_STEAK_1", "desc": "IT_FOOD_DESC", "kind": "food", "energy": -3, "icon": "res://assets/own/items/rat_steak_1.png"},
	"rat_steak_2": {"name": "IT_RAT_STEAK_2", "desc": "IT_FOOD_DESC", "kind": "food", "energy": -1, "icon": "res://assets/own/items/rat_steak_2.png"},
	"rat_steak_3": {"name": "IT_RAT_STEAK_3", "desc": "IT_FOOD_DESC", "kind": "food", "energy": 0, "icon": "res://assets/own/items/rat_steak_3.png"},
	"rat_steak_4": {"name": "IT_RAT_STEAK_4", "desc": "IT_FOOD_DESC", "kind": "food", "energy": 3, "icon": "res://assets/own/items/rat_steak_4.png"},
	"mushroom_steak": {"name": "IT_MUSHROOM_STEAK", "desc": "IT_FOOD_DESC", "kind": "food", "energy": 3, "icon": "res://assets/own/items/mushroom_steak.png"},  # steak + hřib, Těžký žaludek nikdy (další plány 3)
	"bread_cheese": {"name": "IT_BREAD_CHEESE", "desc": "IT_FOOD_DESC", "kind": "food", "energy": 3, "buy": 3, "icon": "res://assets/own/items/bread_cheese.png"},
	"stew": {"name": "IT_STEW", "desc": "IT_FOOD_DESC", "kind": "food", "energy": 2, "temp": "sil", "buy": 8, "icon": "res://assets/own/items/stew.png"},
	# Houby z dolů (docs: další plány 4): hřib na vaření, svítivka zvětší světlo v tmavé oblasti (light = px navíc, do odchodu z oblasti).
	"cave_bolete": {"name": "IT_CAVE_BOLETE", "desc": "IT_CAVE_BOLETE_DESC", "kind": "material", "sell": 1, "icon": "res://assets/own/items/cave_bolete.png"},
	"glowcap": {"name": "IT_GLOWCAP", "desc": "IT_GLOWCAP_DESC", "kind": "material", "sell": 2, "light": 30, "icon": "res://assets/own/items/glowcap.png"},
	"mushroom_soup": {"name": "IT_MUSHROOM_SOUP", "desc": "IT_FOOD_DESC", "kind": "food", "energy": 2, "heal": 4, "icon": "res://assets/own/items/mushroom_soup.png"},
	"mushroom_brew": {"name": "IT_MUSHROOM_BREW", "desc": "IT_MUSHROOM_BREW_DESC", "kind": "consumable", "hp": [1, 4, 1], "icon": "res://assets/own/items/mushroom_brew.png"},
	"glow_tonic": {"name": "IT_GLOW_TONIC", "desc": "IT_GLOW_TONIC_DESC", "kind": "consumable", "mana": 4, "icon": "res://assets/own/items/glow_tonic.png"},
	# Úkolové předměty: nejdou prodat ani použít.
	"old_pickaxe": {"name": "IT_OLD_PICKAXE", "desc": "IT_OLD_PICKAXE_DESC", "kind": "quest", "icon": "res://assets/own/items/old_pickaxe.png"},
	"whisper_shard": {"name": "IT_WHISPER_SHARD", "desc": "IT_WHISPER_SHARD_DESC", "kind": "quest", "icon": "res://assets/own/whisper_shard.png"},
	"silent_stone": {"name": "IT_SILENT_STONE", "desc": "IT_SILENT_STONE_DESC", "kind": "quest", "icon": "res://assets/own/silent_stone.png"},
	"big_rat_tail": {"name": "IT_BIG_RAT_TAIL", "desc": "IT_BIG_RAT_TAIL_DESC", "kind": "material", "icon": "res://assets/own/items/big_rat_tail.png"},
	"copper_brick": {"name": "IT_COPPER_BRICK", "desc": "IT_COPPER_BRICK_DESC", "kind": "material", "buy": 6, "icon": "res://assets/own/copper_brick.png"},
	"seal_fragment": {"name": "IT_SEAL_FRAGMENT", "desc": "IT_SEAL_FRAGMENT_DESC", "kind": "quest", "icon": "res://assets/own/seal_fragment.png"},
	# Vybavení kapitoly 1 (docs: inventar-a-vyroba). slot, def (Obrana), zone (zelená zóna těžby v % bodech), mining (+ úroveň těžby při těžbě), points (+N k vlastnosti), energy (max energie), dur (základní odolnost, bez dur = nezničitelné; krumpáče nezničitelné, uživatel 10. 12. 2026).
	"prison_shirt": {"name": "IT_PRISON_SHIRT", "desc": "IT_PRISON_SHIRT_DESC", "kind": "gear", "slot": "body", "icon": "res://assets/own/items/prison_shirt.png"},
	"leather_vest": {"name": "IT_LEATHER_VEST", "desc": "IT_LEATHER_VEST_DESC", "kind": "gear", "group": "leather", "slot": "body", "def": 2, "dur": 80, "icon": "res://assets/own/items/leather_vest.png"},
	"sturdy_vest": {"name": "IT_STURDY_VEST", "desc": "IT_STURDY_VEST_DESC", "kind": "gear", "group": "leather", "slot": "body", "def": 3, "points": {"sil": 1}, "dur": 100, "icon": "res://assets/own/items/sturdy_vest.png"},
	"shaman_cloak": {"name": "IT_SHAMAN_CLOAK", "desc": "IT_SHAMAN_CLOAK_DESC", "kind": "gear", "slot": "cloak", "mana": 3, "points": {"mdr": 1}, "icon": "res://assets/own/gear_cloak.png"},
	"wooden_clogs": {"name": "IT_WOODEN_CLOGS", "desc": "IT_WOODEN_CLOGS_DESC", "kind": "gear", "slot": "legs", "icon": "res://assets/own/items/wooden_clogs.png"},
	"leather_boots": {"name": "IT_LEATHER_BOOTS", "desc": "IT_LEATHER_BOOTS_DESC", "kind": "gear", "group": "leather", "slot": "legs", "def": 1, "dur": 60, "icon": "res://assets/own/items/leather_boots.png"},
	"cloth_cap": {"name": "IT_CLOTH_CAP", "desc": "IT_CLOTH_CAP_DESC", "kind": "gear", "group": "rag", "slot": "head", "def": 1, "dur": 40, "icon": "res://assets/own/items/cloth_cap.png"},
	"leather_helmet": {"name": "IT_LEATHER_HELMET", "desc": "IT_LEATHER_HELMET_DESC", "kind": "gear", "group": "leather", "slot": "head", "def": 2, "dur": 60, "icon": "res://assets/own/items/leather_helmet.png"},
	"mine_helmet": {"name": "IT_MINE_HELMET", "desc": "IT_MINE_HELMET_DESC", "kind": "gear", "group": "metal", "slot": "head", "def": 2, "dur": 100, "buy": 60, "icon": "res://assets/own/items/mine_helmet.png"},
	"rag_gloves": {"name": "IT_RAG_GLOVES", "desc": "IT_RAG_GLOVES_DESC", "kind": "gear", "group": "rag", "slot": "hands", "zone": 2, "dur": 40, "icon": "res://assets/own/items/rag_gloves.png"},
	"leather_gloves": {"name": "IT_LEATHER_GLOVES", "desc": "IT_LEATHER_GLOVES_DESC", "kind": "gear", "group": "leather", "slot": "hands", "zone": 3, "def": 1, "dur": 60, "icon": "res://assets/own/items/leather_gloves.png"},
	"prison_pickaxe": {"name": "IT_PRISON_PICKAXE", "desc": "IT_PRISON_PICKAXE_DESC", "kind": "gear", "group": "metal", "slot": "tool", "icon": "res://assets/own/items/prison_pickaxe.png"},
	"sturdy_pickaxe": {"name": "IT_STURDY_PICKAXE", "desc": "IT_STURDY_PICKAXE_DESC", "kind": "gear", "group": "metal", "slot": "tool", "zone": 5, "mining": 1, "strike": 1, "buy": 100, "icon": "res://assets/own/items/sturdy_pickaxe.png"},
	"past_pickaxe": {"name": "IT_PAST_PICKAXE", "desc": "IT_PAST_PICKAXE_DESC", "kind": "gear", "group": "metal", "slot": "tool", "zone": 5, "mining": 1, "strike": 1, "icon": "res://assets/own/items/sturdy_pickaxe.png"},  # odměna úkolu 8, jinak stejný jako Pevný
	"master_pickaxe": {"name": "IT_MASTER_PICKAXE", "desc": "IT_MASTER_PICKAXE_DESC", "kind": "gear", "group": "metal", "slot": "tool", "zone": 8, "mining": 3, "strike": 2, "buy": 300, "icon": "res://assets/own/items/master_pickaxe.png"},
	"stone_amulet": {"name": "IT_STONE_AMULET", "desc": "IT_STONE_AMULET_DESC", "kind": "gear", "slot": "talisman", "points": {"mdr": 1}, "icon": "res://assets/own/gear_amulet.png"},
	"rat_tooth": {"name": "IT_RAT_TOOTH", "desc": "IT_RAT_TOOTH_DESC", "kind": "gear", "slot": "talisman", "def": 1, "icon": "res://assets/own/items/rat_tooth.png"},
	"ring_sil": {"name": "IT_RING_SIL", "desc": "IT_RING_DESC", "kind": "gear", "slot": "ring", "points": {"sil": 1}, "dur": 60, "icon": "res://assets/own/items/ring_sil.png"},
	"ring_obr": {"name": "IT_RING_OBR", "desc": "IT_RING_DESC", "kind": "gear", "slot": "ring", "points": {"obr": 1}, "dur": 60, "icon": "res://assets/own/items/ring_obr.png"},
	"ring_odl": {"name": "IT_RING_ODL", "desc": "IT_RING_DESC", "kind": "gear", "slot": "ring", "points": {"odl": 1}, "dur": 60, "icon": "res://assets/own/items/ring_odl.png"},
	"ring_int": {"name": "IT_RING_INT", "desc": "IT_RING_DESC", "kind": "gear", "slot": "ring", "points": {"int": 1}, "dur": 60, "icon": "res://assets/own/items/ring_int.png"},
	"ring_mdr": {"name": "IT_RING_MDR", "desc": "IT_RING_DESC", "kind": "gear", "slot": "ring", "points": {"mdr": 1}, "dur": 60, "icon": "res://assets/own/items/ring_mdr.png"},
	"ring_cha": {"name": "IT_RING_CHA", "desc": "IT_RING_DESC", "kind": "gear", "slot": "ring", "points": {"cha": 1}, "dur": 60, "icon": "res://assets/own/items/ring_cha.png"},
	"ring_endurance": {"name": "IT_RING_ENDURANCE", "desc": "IT_RING_ENDURANCE_DESC", "kind": "gear", "slot": "ring", "energy": 1, "dur": 60, "icon": "res://assets/own/items/ring_endurance.png"},
	"ring_mana": {"name": "IT_RING_MANA", "desc": "IT_RING_MANA_DESC", "kind": "gear", "slot": "ring", "mana": 2, "dur": 60, "icon": "res://assets/own/items/ring_mana.png"},
	"ring_guard": {"name": "IT_RING_GUARD", "desc": "IT_RING_GUARD_DESC", "kind": "gear", "slot": "ring", "def": 1, "dur": 60, "icon": "res://assets/own/items/ring_guard.png"},
	"ring_miner": {"name": "IT_RING_MINER", "desc": "IT_RING_MINER_DESC", "kind": "gear", "slot": "ring", "zone": 3, "dur": 60, "icon": "res://assets/own/items/ring_miner.png"},
	"rag": {"name": "IT_RAG", "desc": "IT_RAG_DESC", "kind": "material", "buy": 2, "icon": "res://assets/own/rag.png"},
	"tanned_leather": {"name": "IT_TANNED_LEATHER", "desc": "IT_TANNED_LEATHER_DESC", "kind": "material", "buy": 8, "icon": "res://assets/own/tanned_leather.png"},
	"well_water": {"name": "IT_WELL_WATER", "desc": "IT_WELL_WATER_DESC", "kind": "quest", "icon": "res://assets/own/items/well_water.png"},  ## úkol Hlas vody (K2-M4)
	"healing_herb": {"name": "IT_HEALING_HERB", "desc": "IT_HEALING_HERB_DESC", "kind": "material", "sell": 1, "buy": 3, "icon": "res://assets/own/items/healing_herb.png"},  ## Alchymie (kapitola 2), prodává bylinkářka
	"rough_stone": {"name": "IT_ROUGH_STONE", "desc": "IT_ROUGH_STONE_DESC", "kind": "material", "sell": 1, "buy": 3, "icon": "res://assets/own/items/rough_stone.png"},  ## Kamenictví, prodává kameník
	## Temný opál a sošky (K2-M7, docs: dalsi-plany 9.12): prokletá soška má silný bonus a kletbu, posvátná je bez ní.
	"dark_opal": {"name": "IT_DARK_OPAL", "desc": "IT_DARK_OPAL_DESC", "kind": "material", "sell": 1, "icon": "res://assets/own/items/dark_opal.png"},
	"blessed_opal": {"name": "IT_BLESSED_OPAL", "desc": "IT_BLESSED_OPAL_DESC", "kind": "material", "sell": 4, "icon": "res://assets/own/items/blessed_opal.png"},
	"opal_figurine": {"name": "IT_OPAL_FIGURINE", "desc": "IT_OPAL_FIGURINE_DESC", "kind": "gear", "slot": "talisman", "points": {"odl": 2, "sil": 1}, "cursed": true, "icon": "res://assets/own/items/opal_figurine.png"},
	"holy_figurine": {"name": "IT_HOLY_FIGURINE", "desc": "IT_HOLY_FIGURINE_DESC", "kind": "gear", "slot": "talisman", "def": 1, "points": {"mdr": 1}, "icon": "res://assets/own/items/holy_figurine.png"},
	"night_candle": {"name": "IT_NIGHT_CANDLE", "desc": "IT_NIGHT_CANDLE_DESC", "kind": "quest", "icon": "res://assets/own/items/night_candle.png"},  ## úkol Kvete po setmění
	"goblin_order": {"name": "IT_GOBLIN_ORDER", "desc": "IT_GOBLIN_ORDER_DESC", "kind": "quest", "icon": "res://assets/own/items/goblin_order.png"},
	"cut_stone": {"name": "IT_CUT_STONE", "desc": "IT_CUT_STONE_DESC", "kind": "material", "sell": 8, "buy": 16, "icon": "res://assets/own/cut_stone.png"},
	"wood": {"name": "IT_WOOD", "desc": "IT_WOOD_DESC", "kind": "material", "sell": 1, "buy": 4, "icon": "res://assets/own/wood.png"},  ## kácení v lese (kapitola 2)
	"garnet": {"name": "IT_GARNET", "desc": "IT_GARNET_DESC", "kind": "material", "sell": 40, "buy": 120, "icon": "res://assets/own/items/garnet.png"},
	"earth_crystal": {"name": "IT_EARTH_CRYSTAL", "desc": "IT_EARTH_CRYSTAL_DESC", "kind": "material", "sell": 50, "buy": 150, "icon": "res://assets/own/items/earth_crystal.png"},
	"tent_frame": {"name": "IT_TENT_FRAME", "desc": "IT_TENT_FRAME_DESC", "kind": "material", "sell": 10, "buy": 30, "icon": "res://assets/own/tent_frame.png"},
	"tent": {"name": "IT_TENT", "desc": "IT_TENT_DESC", "kind": "material", "sell": 25, "buy": 80, "icon": "res://assets/own/tent.png"},
	"plank": {"name": "IT_PLANK", "desc": "IT_PLANK_DESC", "kind": "material", "sell": 3, "buy": 10, "icon": "res://assets/own/plank.png"},
	"copper_axe": {"name": "IT_COPPER_AXE", "desc": "IT_COPPER_AXE_DESC", "kind": "material", "sell": 8, "buy": 25, "icon": "res://assets/own/copper_axe.png"},  ## nezničitelná, stačí ji mít v batohu
	"copper_plate": {"name": "IT_COPPER_PLATE", "desc": "IT_COPPER_PLATE_DESC", "kind": "material", "sell": 7, "buy": 14, "icon": "res://assets/own/copper_plate.png"},  ## výztuž kožených kusů (kapitola 2)
	"copper_wire": {"name": "IT_COPPER_WIRE", "desc": "IT_COPPER_WIRE_DESC", "kind": "material", "buy": 3, "icon": "res://assets/own/copper_wire.png"},
	"herb": {"name": "IT_HERB", "desc": "IT_HERB_DESC", "kind": "quest", "icon": "res://assets/own/items/herb.png"},
	"package": {"name": "IT_PACKAGE", "desc": "IT_PACKAGE_DESC", "kind": "quest", "icon": "res://assets/own/items/package.png"},
}


## Skupiny v obchodě a dílně v tomto pořadí (rozhodl uživatel 6. 12. 2026: jídlo, hadrové a kožené vybavení, suroviny).
const GROUPS := ["potions", "food", "rag", "leather", "metal", "rings", "gear", "material", "quest"]


## Skupina předmětu: podle druhu, u vybavení podle materiálu ("group"), prsteny zvlášť.
static func group(id: String) -> String:
	var it: Dictionary = ITEMS[id]
	match it.kind:
		"consumable":
			return "potions"
		"gear":
			return it.get("group", "rings" if it.slot == "ring" else "gear")
	return it.kind


## Seřadí id předmětů podle skupin (stabilně, uvnitř skupiny zůstane původní pořadí).
static func by_group(ids: Array) -> Array:
	var out := []
	for g in GROUPS:
		out.append_array(ids.filter(func(id): return group(id) == g))
	return out


static func is_gear(id: String) -> bool:
	return ITEMS.has(id) and ITEMS[id].kind == "gear"


static func usable(id: String) -> bool:
	return ITEMS.has(id) and ITEMS[id].kind == "consumable"


## Lektvar by nic nepřidal: vše, co doplňuje, je už plné (nevypije se zbytečně).
static func is_full(id: String, c: Combatant) -> bool:
	var it: Dictionary = ITEMS[id]
	return not ((it.has("hp") and c.hp < c.max_hp) or (it.has("energy") and c.energy < c.max_energy) or (it.has("mana") and c.mana < c.max_mana))


## Použije účinek předmětu na bojovníka, vrátí řádky do záznamu. Odebrání z inventáře řeší volající.
static func apply(id: String, target: Combatant, rng: RandomNumberGenerator) -> PackedStringArray:
	var it: Dictionary = ITEMS[id]
	var out := PackedStringArray()
	if it.has("hp"):
		var amount := it.hp[2] as int
		for i in it.hp[0]:
			amount += rng.randi_range(1, it.hp[1])
		target.hp = mini(target.max_hp, target.hp + amount)
		out.append(TranslationServer.translate("LOG_HEAL") % [TranslationServer.translate(target.name_key), amount])
	if it.has("energy"):
		var before := target.energy
		target.energy = mini(target.max_energy, target.energy + it.energy)
		out.append(TranslationServer.translate("LOG_ENERGY") % [TranslationServer.translate(target.name_key), target.energy - before])
	if it.has("mana"):
		var before := target.mana
		target.mana = mini(target.max_mana, target.mana + it.mana)
		out.append(TranslationServer.translate("LOG_MANA") % [TranslationServer.translate(target.name_key), target.mana - before])
	return out


## Ikona zmenšená na 14 px (bylinka má 24 px), pro mapu i tlačítka.
static func icon(id: String) -> Texture2D:
	var tex: Texture2D = load(ITEMS[id].icon)
	if maxi(tex.get_width(), tex.get_height()) <= 16:
		return tex
	var img := tex.get_image()
	img.resize(14, 14, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(img)
