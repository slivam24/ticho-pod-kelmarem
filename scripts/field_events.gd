class_name FieldEvents
## Drobné náhodné události přes den (rozhodl uživatel 6. 12. 2026, náměty a čísla Claude, lze změnit):
## v dolech po vytěžení žíly (10 %), na nádvoří při příchodu (15 %), nejvýš jedna za den.
## Volba: cost (energy, hp, gold, food = jedno jídlo z batohu), gain (gold, items), rep,
## check (stat, dc, fail = jiný výsledek při neúspěchu; jeho cost se zaplatí, když to jde, jinak platí "unpaid" řádky bez reputace).
## Volba s kontrolou ukazuje vlastnost, obtížnost a šanci (docs: další plány, Alternativní řešení).

const MINE_CHANCE := 0.10
const YARD_CHANCE := 0.15

const EVENTS := {
	"fe_cavein": {"where": "mine", "lines": ["FE_CAVEIN"], "choices": [
		{"key": "FE_CAVEIN_DODGE", "check": {"stat": "obr", "dc": 11, "fail": {"cost": {"hp": 3}, "lines": ["FE_CAVEIN_HIT"]}}, "lines": ["FE_CAVEIN_DODGED"]},
		{"key": "FE_CAVEIN_COVER", "cost": {"energy": 1}, "lines": ["FE_CAVEIN_COVERED"]}]},
	"fe_pouch": {"where": "mine", "lines": ["FE_POUCH"], "choices": [
		{"key": "FE_POUCH_KEEP", "gain": {"gold": 6}, "lines": ["FE_POUCH_KEPT"]},
		{"key": "FE_POUCH_HAND", "rep": {"staff": 2}, "lines": ["FE_POUCH_HANDED"]}]},
	"fe_support": {"where": "mine", "lines": ["FE_SUPPORT"], "choices": [
		{"key": "FE_SUPPORT_FIX", "cost": {"energy": 1}, "rep": {"staff": 1, "inmates": 1}, "lines": ["FE_SUPPORT_FIXED"]},
		{"key": "FE_SUPPORT_LEAVE", "lines": ["FE_SUPPORT_LEFT"]}]},
	"fe_lost": {"where": "mine", "lines": ["FE_LOST"], "choices": [
		{"key": "FE_LOST_LEAD", "cost": {"energy": 1}, "rep": {"inmates": 2}, "lines": ["FE_LOST_LED"]},
		{"key": "FE_LOST_SENSE", "check": {"stat": "mdr", "dc": 11,
			"fail": {"cost": {"energy": 1}, "rep": {"inmates": 2}, "lines": ["FE_LOST_SENSE_FAIL"], "unpaid": ["FE_LOST_POINTED"]}},
			"rep": {"inmates": 2}, "lines": ["FE_LOST_SENSED"]},
		{"key": "FE_LOST_POINT", "lines": ["FE_LOST_POINTED"]}]},
	"fe_dice": {"where": "yard", "lines": ["FE_DICE"], "choices": [
		{"key": "FE_DICE_BET", "cost": {"gold": 5}, "check": {"stat": "cha", "dc": 11, "fail": {"lines": ["FE_DICE_LOST"]}}, "gain": {"gold": 10}, "lines": ["FE_DICE_WON"]},
		{"key": "FE_DICE_NO", "lines": ["FE_DICE_PASSED"]}]},
	"fe_beg": {"where": "yard", "lines": ["FE_BEG"], "choices": [
		{"key": "FE_BEG_GIVE", "cost": {"food": 1}, "rep": {"inmates": 3}, "lines": ["FE_BEG_GIVEN"]},
		{"key": "FE_BEG_ASK", "check": {"stat": "cha", "dc": 11,
			"fail": {"cost": {"food": 1}, "rep": {"inmates": 3}, "lines": ["FE_BEG_ASK_SHARED"], "unpaid": ["FE_BEG_ASK_FAIL"]}},
			"rep": {"inmates": 3}, "lines": ["FE_BEG_ASKED"]},
		{"key": "FE_BEG_NO", "lines": ["FE_BEG_REFUSED"]}]},
	"fe_crate": {"where": "yard", "lines": ["FE_CRATE"], "choices": [
		{"key": "FE_CRATE_HELP", "cost": {"energy": 1}, "rep": {"staff": 2}, "lines": ["FE_CRATE_HELPED"]},
		{"key": "FE_CRATE_EXCUSE", "rep": {"staff": -1}, "lines": ["FE_CRATE_EXCUSED"]}]},
}


## Losuje událost pro místo ("mine" / "yard"), "" = nic. Nejvýš jedna za den (Day.field_event).
static func roll(where: String, rng: RandomNumberGenerator) -> String:
	if Day.field_event or rng.randf() >= (MINE_CHANCE if where == "mine" else YARD_CHANCE):
		return ""
	var ids := EVENTS.keys().filter(func(id): return EVENTS[id].where == where)
	Day.field_event = true
	return ids[rng.randi() % ids.size()]


## Texty voleb (u kontroly s vlastností, obtížností a šancí).
static func choices(id: String) -> PackedStringArray:
	return PackedStringArray(EVENTS[id].choices.map(func(c): return Hero.check_label(_t(c.key), c.check.stat, c.check.dc) if c.has("check") else _t(c.key)))


## První jídlo v batohu, "" = žádné.
static func _food() -> String:
	for item in Inventory.items:
		if ItemData.ITEMS.has(item) and ItemData.ITEMS[item].kind == "food":
			return item
	return ""


static func _can_pay(cost: Dictionary) -> bool:
	return Hero.c.energy >= cost.get("energy", 0) and Inventory.gold >= cost.get("gold", 0) and (not cost.has("food") or _food() != "")


static func _pay(cost: Dictionary) -> void:
	Hero.c.energy -= cost.get("energy", 0)
	Hero.c.hp = maxi(1, Hero.c.hp - cost.get("hp", 0))
	Inventory.gold -= cost.get("gold", 0)
	if cost.has("food"):
		Inventory.remove(_food())


## Provede volbu, vrátí řádky do dialogu s výsledkem.
static func choose(id: String, index: int, rng: RandomNumberGenerator) -> PackedStringArray:
	var c: Dictionary = EVENTS[id].choices[index]
	if not _can_pay(c.get("cost", {})):
		return PackedStringArray(["FE_CANT"])
	_pay(c.get("cost", {}))
	if c.has("check") and not Hero.roll_check(c.check.stat, c.check.dc, rng):
		c = c.check.fail  # neúspěch: jiný výsledek, zaplacené zůstává zaplacené
		var fail_cost: Dictionary = c.get("cost", {})
		if not _can_pay(fail_cost):
			return PackedStringArray(c.unpaid)
		_pay(fail_cost)
	var out := PackedStringArray(c.lines)
	var gain: Dictionary = c.get("gain", {})
	if gain.has("gold"):
		Inventory.gold += gain.gold
		out.append(_t("REWARD_GOLD") % gain.gold)
	for item in gain.get("items", {}):
		Inventory.add(item, gain.items[item])
	Inventory.changed.emit()
	for who in c.get("rep", {}):
		Reputation.add(who, c.rep[who])
		var s: String = _t("REWARD_REP_" + who.to_upper()) % c.rep[who]
		out.append(s.left(1).to_upper() + s.substr(1))
	return out


static func _t(key: String) -> String:
	return TranslationServer.translate(key)
