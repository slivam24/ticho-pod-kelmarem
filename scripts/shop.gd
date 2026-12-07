class_name Shop
## Obchod vedoucího směny: ceny podle reputace u zaměstnanců a nákup/prodej přes Inventory.

const GOODS: Array[String] = ["potion_healing", "potion_energy", "potion_mana", "mine_helmet", "sturdy_pickaxe", "master_pickaxe", "rag", "bread_cheese", "stew"]  ## co obchodník prodává (zásoby neomezené)
const REP_STEP := 0.05  ## každých 10 bodů reputace ±5 %
const REP_CAP := 0.25
const BLACK_RISK := 0.1  ## šance, že stráže při návštěvě černého trhu něco zahlédnou
const BLACK_ORE := 2  ## rudu Pištík vykupuje dráž než obchodník
const BLACK_ORE_FRIEND := 3  ## při reputaci u vězňů 30+
const BLACK_BUY := {"cave_bolete": 2, "glowcap": 3}  ## houby Pištík vykupuje dráž než Grim (docs: Houby)
const BLACK_TAIL := 8  ## ocas velké krysy pod pultem, jen dokud běží Hlášení o škůdcích
const BLACK_TAIL_RISK := 0.2
const CHA_ORE := 0.03  ## Charisma: cena rudy +3 % za bod, počítá se z celé prodávané dávky (po kusu by ji zaokrouhlení spolklo)
## Hodnota hotových kusů (základ prodeje i zakázek, docs: Prodej vyrobených kusů).
const PIECE_VALUE := {"cloth_cap": 6, "rag_gloves": 6, "leather_boots": 15, "leather_gloves": 18, "leather_helmet": 24, "leather_vest": 36, "sturdy_vest": 54,
		"ring_sil": 12, "ring_obr": 12, "ring_odl": 12, "ring_int": 12, "ring_mdr": 12, "ring_cha": 12, "ring_endurance": 12,
		"ring_miner": 12, "ring_guard": 15, "ring_mana": 15}  ## prsten a drát v Pevné vestě = 2 × výkup rudy v nich (ruda 1 zl)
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


static func buy(inv: Node, id: String, rep := 0) -> bool:
	if not id in GOODS:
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
## Ruda: reputace a Charisma se počítají z celé dávky, aspoň 1 zlaťák za kus.
static func sell_total(id: String, amount: int, rep := 0, cha := 0, unit := 0) -> int:
	if id != "ore":
		return (unit if unit > 0 else sell_price(id, rep)) * amount
	var each: float = unit if unit > 0 else ItemData.ITEMS.ore.sell * (1.0 + rep_factor(rep))
	return maxi(amount, floori(each * (1.0 + CHA_ORE * cha) * amount + 0.001))


static func sell(inv: Node, id: String, amount := 1, rep := 0, reserved := 0, unit := 0, cha := 0) -> bool:
	if amount > sellable(inv, id, reserved) or not inv.remove(id, amount):
		return false
	inv.gold += sell_total(id, amount, rep, cha, unit)
	inv.changed.emit()
	return true


## Výkupní cena rudy na černém trhu podle reputace u vězňů.
static func black_price(inmates := 0) -> int:
	return BLACK_ORE_FRIEND if inmates >= 30 else BLACK_ORE


## Výkup kusu: 50 % hodnoty × koeficient kvality × stav (odolnost), reputace u zaměstnanců jako u rudy. 0 = kus se nevykupuje.
const CHA_SELL := 0.03  ## Charisma: vyrobené kusy +3 % za bod (docs: další plány 2.4)


static func piece_price(p: Dictionary, rep := 0, cha := 0) -> int:
	if not PIECE_VALUE.has(p.id) or p.max <= 0:
		return 0
	var coef: float = QUALITY_COEF[mini(p.q, QUALITY_COEF.size()) - 1]
	return maxi(1, floori(PIECE_VALUE[p.id] * 0.5 * coef * (float(p.dur) / p.max) * (1.0 + rep_factor(rep)) * (1.0 + CHA_SELL * maxi(0, cha))))


## Prodá nenasazený kus podle uid. False, když nejde.
static func sell_piece(inv: Node, gear: Node, uid: int, rep := 0, cha := 0) -> bool:
	var p: Dictionary = gear.piece(uid)
	if p.is_empty() or uid in gear.equipped.values() or piece_price(p, rep, cha) == 0:
		return false
	inv.gold += piece_price(p, rep, cha)
	gear.owned.erase(p)
	gear.changed.emit()
	inv.changed.emit()
	return true
