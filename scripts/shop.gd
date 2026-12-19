class_name Shop
## Obchod vedoucího směny: ceny podle reputace u zaměstnanců a nákup/prodej přes Inventory.

const GOODS: Array[String] = ["potion_healing", "potion_energy", "potion_mana", "mine_helmet", "sturdy_pickaxe", "master_pickaxe", "rag", "bread_cheese", "stew"]  ## co obchodník prodává (zásoby neomezené)
const REP_STEP := 0.05  ## každých 10 bodů reputace ±5 %
const REP_CAP := 0.25
const BLACK_RISK := 0.1  ## šance, že stráže při návštěvě černého trhu něco zahlédnou
const BLACK_ORE := 2  ## Pištík vykupuje rudu vždy za 2, nic to nezvedne (uživatel 9. 12. 2026)
const BLACK_BUY := {"cave_bolete": 2, "glowcap": 3}  ## houby Pištík vykupuje dráž než Grim (docs: Houby)
const BLACK_TAIL := 8  ## ocas velké krysy pod pultem, jen dokud běží Hlášení o škůdcích
const BLACK_TAIL_RISK := 0.2
## Ruda u obchodníka: 1 zl, reputace dvojnásobně (až +50 %) a Charisma +5 % za bod, nejvýš 2 zl za kus (uživatel 9. 12. 2026).
## Počítá se z celé prodávané dávky (po kusu by to zaokrouhlení spolklo).
const CHA_ORE := 0.05
const ORE_REP := 2.0
const ORE_MAX := 2.0
## Hodnota hotových kusů (základ prodeje i zakázek, docs: Prodej vyrobených kusů) = 2 × hodnota surovin z receptu (uživatel 9. 12. 2026).
## Hodnota suroviny: hadr 1, vyčiněná kůže 4, drát 1,5 (cihla = 3 rudy po 1 zl, z cihly 2 dráty). Shodu s recepty hlídá test_orders.
const MATERIAL_VALUE := {"rag": 1.0, "tanned_leather": 4.0, "copper_wire": 1.5}
const PIECE_VALUE := {"cloth_cap": 8, "rag_gloves": 6, "leather_boots": 24, "leather_gloves": 16, "leather_helmet": 24, "leather_vest": 40, "sturdy_vest": 54,
		"ring_sil": 12, "ring_obr": 12, "ring_odl": 12, "ring_int": 12, "ring_mdr": 12, "ring_cha": 12, "ring_endurance": 12,
		"ring_miner": 12, "ring_guard": 12, "ring_mana": 12}
const QUALITY_COEF := [0.25, 0.5, 0.75, 1.0, 1.25]  ## Zmetek, Špatná, Slabá, Normální, Dobrá a výš


## Sleva (kladná) nebo přirážka (záporná) podle reputace u zaměstnanců.
static func rep_factor(rep: int) -> float:
	return clampf(REP_STEP * int(rep / 10.0), -REP_CAP, REP_CAP)


static func buy_price(id: String, rep := 0) -> int:
	return maxi(1, ceili(ItemData.ITEMS[id].buy * (1.0 - rep_factor(rep))))


static func sell_price(id: String, rep := 0) -> int:
	return maxi(1, floori(ItemData.ITEMS[id].sell * (1.0 + rep_factor(rep))))


static func can_sell(id: String) -> bool:
	return ItemData.ITEMS.has(id) and ItemData.ITEMS[id].has("sell")


## Kapitola 2: obchod Elišky Strnadové (zatím, rozhodl Claude): k jídlu a lektvarům i suroviny pro úkoly radnice.
const GOODS_VILLAGE: Array[String] = ["potion_healing", "potion_energy", "potion_mana", "rag", "tanned_leather", "copper_wire", "copper_brick", "copper_axe", "wood", "bread_cheese", "stew"]


## Učitelé kapitoly 2 prodávají suroviny svého řemesla.
const GOODS_HERBALIST: Array[String] = ["healing_herb"]
const GOODS_STONEMASON: Array[String] = ["rough_stone"]
const GOODS_FARMER: Array[String] = ["rag", "boar_hide", "bread_cheese"]  ## statek (K2-M6): hadry, kůže z divočáka, jídlo


static func goods(speaker := "") -> Array[String]:
	if speaker == "NPC_HERBALIST":
		return GOODS_HERBALIST
	if speaker == "NPC_STONEMASON":
		return GOODS_STONEMASON
	if speaker == "NPC_FARMER":
		return GOODS_FARMER
	var v := _village()
	return GOODS_VILLAGE if v and v.chapter == 2 else GOODS


static func _village() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node_or_null("Village")  # Shop se načítá i bez autoloadů (testy)


static func buy(inv: Node, id: String, rep := 0, speaker := "") -> bool:
	if not id in goods(speaker):
		return false
	var price := buy_price(id, rep)
	if inv.gold < price:
		return false
	if not inv.add(id):  # plný batoh: peníze zůstanou
		return false
	inv.gold -= price
	return true


## Kolik kusů jde prodat. reserved = ruda na neodevzdanou normu (Day.reserved()), ta zůstává hrdinovi.
static func sellable(inv: Node, id: String, reserved := 0) -> int:
	if not can_sell(id):
		return 0
	return maxi(0, inv.count(id) - (reserved if id == "ore" else 0))


## Kolik dostane hráč za dávku. unit = cena za kus, když ji neurčuje obchodník (černý trh).
## Ruda: reputace a Charisma se počítají z celé dávky, aspoň 1 zlaťák za kus. Černý trh (unit) nic nezvedne.
static func sell_total(id: String, amount: int, rep := 0, cha := 0, unit := 0) -> int:
	if id != "ore" or unit > 0:
		return (unit if unit > 0 else sell_price(id, rep)) * amount
	var each := minf(ORE_MAX, ItemData.ITEMS.ore.sell * (1.0 + ORE_REP * rep_factor(rep) + CHA_ORE * cha))
	return maxi(amount, floori(each * amount + 0.001))


static func sell(inv: Node, id: String, amount := 1, rep := 0, reserved := 0, unit := 0, cha := 0) -> bool:
	if amount > sellable(inv, id, reserved) or not inv.remove(id, amount):
		return false
	inv.gold += sell_total(id, amount, rep, cha, unit)
	inv.changed.emit()
	return true


## Výkup kusu: 50 % hodnoty × koeficient kvality × stav (odolnost), reputace u zaměstnanců jako u rudy. 0 = kus se nevykupuje.
## Kapitola 2 (uživatel 11. 12. 2026): celá hodnota, ale každý vykoupený kus stejného druhu srazí cenu o 20 % (Village.glut), za den se vrátí o krok.
## Smyčku nákup surovin → výroba → prodej hlídá nákupní cena surovin (2 × jejich hodnota = celá hodnota kusu), test_orders.
const CHA_SELL := 0.03  ## Charisma: vyrobené kusy +3 % za bod (docs: další plány 2.4)
const GLUT := 0.8


static func piece_price(p: Dictionary, rep := 0, cha := 0) -> int:
	if not PIECE_VALUE.has(p.id) or p.max <= 0:
		return 0
	var coef: float = QUALITY_COEF[mini(p.q, QUALITY_COEF.size()) - 1]
	var v := _village()
	var share: float = pow(GLUT, v.glut.get(p.id, 0)) if v and v.chapter == 2 else 0.5
	return maxi(1, floori(PIECE_VALUE[p.id] * share * coef * (float(p.dur) / p.max) * (1.0 + rep_factor(rep)) * (1.0 + CHA_SELL * maxi(0, cha))))


## Prodá nenasazený kus podle uid. False, když nejde.
static func sell_piece(inv: Node, gear: Node, uid: int, rep := 0, cha := 0) -> bool:
	var p: Dictionary = gear.piece(uid)
	if p.is_empty() or uid in gear.equipped.values() or piece_price(p, rep, cha) == 0:
		return false
	inv.gold += piece_price(p, rep, cha)
	var v := _village()
	if v and v.chapter == 2:
		v.glut[p.id] = v.glut.get(p.id, 0) + 1
	gear.owned.erase(p)
	gear.changed.emit()
	inv.changed.emit()
	return true
