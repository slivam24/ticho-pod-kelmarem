extends Node
## Reputace (autoload "Reputation"): u zaměstnanců věznice (staff) a u spoluvězňů (inmates), škála −100..100.
## Žebříček po 10 bodech a události podle stupně (docs: Reputace, rozhodnuto 3. a 4. 12. 2026).

signal changed
signal tier_changed(who: String, tier: int)

const MIN := -100
const MAX := 100
const CHANCE := 0.5  ## "občas" = 50 %
## Akce z tabulky žebříčku. Použije je obsah (úkoly, postavy), norma už teď.
const ACTIONS := {
	"norm_done": {"staff": 1}, "norm_missed": {"staff": -1}, "help_guards": {"staff": 1},
	"inform": {"staff": 2, "inmates": -3}, "bribe": {"staff": -1}, "black_market_caught": {"staff": -5},
	"help_inmate": {"inmates": 2}, "fight": {"inmates": -20}, "steal": {"inmates": -5},
}
const RELEASE_STAFF := 50  ## propuštění (spolu s úkoly 1 až 5, Quests.RELEASE_QUESTS)
const FRIEND_HUNGER := 10  ## Jirka upozorní, že hrdina nejedl
const FRIEND_STEAK := 20  ## večer nabídne steak z krysy za STEAK_PRICE
const FRIEND_FREE := 40  ## steak zdarma
const STEAK_PRICE := 4
const DUNGEON_STAFF := 50  ## předák nabídne dungeon
const DUNGEON_INMATES := 40  ## starý trpaslík mluví o dungeonu
const CHA_GAIN := 0.1  ## kladné zisky reputace +10 % za bod Charismy (rozhodl uživatel 7. 12. 2026), zbytky se sčítají

var staff := 0
var inmates := 0
## Kapitola 2: pět skupin vesnice (docs: roadmapa-kapitola-2, K2-M2), prostý průměr. Zapnuté čtyři (kněžka od K2-M6, uživatel 19. 12. 2026).
const VILLAGE := ["mayor", "crafters", "merchants", "priest", "farmers"]
const VILLAGE_ACTIVE := ["mayor", "crafters", "merchants", "priest", "farmers"]  ## kněžka a zemědělci od K2-M6 (kostel Svitu, statek)
var mayor := 0
var crafters := 0
var merchants := 0
var priest := 0
var farmers := 0
var favor := 0  ## přízeň Svitu (kostel, K2-M6): vlastní osa, ne skupina vesnice (docs: další plány 10.5), −100..100
var notes := PackedStringArray()  ## hlášky o změně stupně, které ještě nikdo neukázal
var rng := RandomNumberGenerator.new()
var _carry := {}  ## nevyplacené zlomky bonusu z Charismy


## Změní reputaci a vrátí skutečnou změnu (kladný zisk zvětší Charisma).
func add(who: String, amount: int) -> int:
	if amount > 0 and Hero.mod("cha") > 0:
		var extra: float = amount * CHA_GAIN * Hero.mod("cha") + _carry.get(who, 0.0)
		var whole := floori(extra + 0.000001)  # 0,1 × 10 nesmí vyjít 0,999…
		_carry[who] = maxf(0.0, extra - whole)
		amount += whole
	var before := tier(who)
	set(who, clampi(get(who) + amount, MIN, MAX))
	var after := tier(who)
	if after != before:
		notes.append(tier_text(who, after))
		tier_changed.emit(who, after)
	changed.emit()
	return amount


func act(action: String) -> void:
	for who in ACTIONS[action]:
		add(who, ACTIONS[action][who])


## Stupeň žebříčku: reputace / 10 zaokrouhlená k nule.
func tier(who: String) -> int:
	return int(get(who) / 10.0)


func tier_text(who: String, t: int) -> String:
	if who in VILLAGE:
		return tr("REP_" + who.to_upper()) % [t * 10] + ": " + tr("REP_VILLAGE_%d" % (clampi(t, -1, 10) * 10))
	var top := 5 if who == "staff" else 4
	var key := "REP_%s_%d" % [who.to_upper(), clampi(t, -4, top) * 10]
	return tr("REP_" + who.to_upper()) % [t * 10] + ": " + tr(key)


## Vrátí nevyzvednuté hlášky a smaže je.
func take_notes() -> PackedStringArray:
	var out := notes
	notes = PackedStringArray()
	return out


## Úprava normy podle kontroly zaměstnanců.
func norm_adjust() -> int:
	if tier("staff") <= -3:
		return 1
	return -1 if tier("staff") >= 3 else 0


## Ranní události, losují se po probuzení. Vrátí hlášky.
func morning() -> PackedStringArray:
	var out := PackedStringArray()
	var ore: int = Inventory.count("ore")
	if tier("staff") <= -4 and ore > 0 and rng.randf() < CHANCE:
		var taken := maxi(1, ore / 4)
		Inventory.remove("ore", taken)
		out.append(tr("REP_EV_RAID") % taken)
	ore = Inventory.count("ore")
	if tier("inmates") <= -2 and ore > 0 and rng.randf() < CHANCE:
		var taken := mini(2, ore)
		Inventory.remove("ore", taken)
		out.append(tr("REP_EV_THEFT") % taken)
	if tier("inmates") <= -3 and rng.randf() < CHANCE:
		Day.pickaxe_hidden = true
		out.append(tr("REP_EV_PICKAXE"))
	return out


## Události u jídla. Vrátí [energie navíc, ztráta životů nebo -1 = jídlo nic nedá, hlášky].
func meal() -> Array:
	var bonus := 0
	var lines := PackedStringArray()
	if tier("staff") >= 2:
		bonus = 2
		lines.append(tr("REP_EV_GOOD_FOOD"))
	elif tier("staff") >= 1 and rng.randf() < CHANCE:
		bonus = 1
		lines.append(tr("REP_EV_FOOD_BONUS"))
	if tier("inmates") <= -4 and rng.randf() < CHANCE:
		lines.append(tr("REP_EV_POISON"))
		return [0, -1, lines]
	if tier("inmates") <= -2 and rng.randf() < CHANCE:
		var stat: String = Hero.BASE_MODS.keys()[rng.randi() % Hero.BASE_MODS.size()]
		Hero.add_temp(stat, -1)
		lines.append(tr("REP_EV_SPOILED") % tr("STAT_" + stat.to_upper()))
	elif tier("inmates") >= 4 and rng.randf() < CHANCE:
		var stat: String = Hero.BASE_MODS.keys()[rng.randi() % Hero.BASE_MODS.size()]
		Hero.add_temp(stat, 1)
		lines.append(tr("REP_EV_FRIEND") % tr("STAT_" + stat.to_upper()))
	return [bonus, 0, lines]


func reset() -> void:
	staff = 0
	inmates = 0
	for who in VILLAGE:
		set(who, 0)
	favor = 0
	_carry = {}
	notes = PackedStringArray()
	changed.emit()


func to_save() -> Dictionary:
	var d := {"staff": staff, "inmates": inmates}
	for who in VILLAGE:
		d[who] = get(who)
	d.favor = favor
	return d


## null = starší uložená hra bez reputace.
func can_load(d) -> bool:
	return d == null or (d is Dictionary and ["staff", "inmates"].all(func(k): return d.get(k) is int or d.get(k) is float))


func load_state(d) -> void:
	reset()
	if d != null:
		staff = clampi(int(d.staff), MIN, MAX)
		inmates = clampi(int(d.inmates), MIN, MAX)
		for who in VILLAGE:
			set(who, clampi(int(d.get(who, 0)), MIN, MAX))
		favor = clampi(int(d.get("favor", 0)), MIN, MAX) if (d.get("favor", 0) is int or d.get("favor", 0) is float) else 0


## Reputace vesnice jako celek: prostý průměr pěti skupin (uživatel 10. 12. 2026).
func average() -> int:
	var sum := 0
	for who in VILLAGE:
		sum += get(who)
	return roundi(sum / float(VILLAGE.size()))


## Reputace, podle které obchod počítá ceny: ve vězení stráže, ve vesnici obchodníci.
## Ceny podle reputace: ve vesnici u obchodníků, u hospodáře na statku u zemědělců, ve vězení u stráží.
func shop_rep(speaker := "") -> int:
	if Village.chapter != 2:
		return staff
	return farmers if speaker == "NPC_FARMER" else merchants


## Ranní události ve věznici s volbou (rozhodnuto 4. 12. 2026, rozhodl Claude na pokyn uživatele, lze změnit).
## Hlavní zdroj reputace u spoluvězňů. Volba: lines, rep, cost (ore, mana, energy, hp), items (dostane).
## Když hrdina cenu nemá, volba nic nezmění.
const EVENT_CHANCE := 0.7
const EVENTS := {
	"ev_short_norm": {"lines": ["EV_SHORT_NORM"], "choices": [
		{"key": "EV_SHORT_NORM_GIVE", "cost": {"ore": 2}, "rep": {"inmates": 3}, "lines": ["EV_SHORT_NORM_THANKS"]},
		{"key": "EV_SHORT_NORM_REFUSE", "rep": {"inmates": -1}, "lines": ["EV_SHORT_NORM_ANGRY"]}]},
	"ev_bully": {"lines": ["EV_BULLY"], "choices": [
		{"key": "EV_BULLY_HELP", "cost": {"hp": 3}, "rep": {"inmates": 2}, "lines": ["EV_BULLY_HELPED"]},
		{"key": "EV_BULLY_IGNORE", "rep": {"inmates": -1}, "lines": ["EV_BULLY_IGNORED"]}]},
	"ev_injured": {"lines": ["EV_INJURED"], "choices": [
		{"key": "EV_INJURED_HEAL", "needs": "cure", "cost": {"mana": 2}, "rep": {"inmates": 3}, "lines": ["EV_INJURED_HEALED"]},
		{"key": "EV_INJURED_CARRY", "check": {"stat": "odl", "dc": 11,
			"fail": {"cost": {"energy": 1}, "rep": {"inmates": 1}, "lines": ["EV_INJURED_CARRY_FAIL"]}},
			"rep": {"inmates": 2}, "lines": ["EV_INJURED_CARRIED"]},
		{"key": "EV_INJURED_GUARDS", "rep": {"staff": 1, "inmates": -1}, "lines": ["EV_INJURED_SENT"]}]},
	"ev_bread": {"lines": ["EV_BREAD"], "choices": [
		{"key": "EV_BREAD_BLAME", "rep": {"inmates": 3, "staff": -2}, "lines": ["EV_BREAD_BLAMED"]},
		{"key": "EV_BREAD_SILENT", "lines": ["EV_BREAD_QUIET"]},
		{"key": "EV_BREAD_TELL", "rep": {"staff": 2, "inmates": -3}, "lines": ["EV_BREAD_TOLD"]}]},
	"ev_rat": {"lines": ["EV_RAT"], "choices": [
		{"key": "EV_RAT_CATCH", "cost": {"energy": 1}, "rep": {"inmates": 2}, "items": {"rat_tail": 1, "rat_meat": 1}, "lines": ["EV_RAT_CAUGHT"]},
		{"key": "EV_RAT_SLEEP", "lines": ["EV_RAT_SLEPT"]}]},
	"ev_letter": {"lines": ["EV_LETTER"], "choices": [
		{"key": "EV_LETTER_READ", "rep": {"inmates": 2}, "lines": ["EV_LETTER_THANKS"]},
		{"key": "EV_LETTER_NO", "lines": ["EV_LETTER_SAD"]}]},
}


## Losuje ranní událost, "" = klidné ráno.
func roll_event() -> String:
	if rng.randf() >= EVENT_CHANCE:
		return ""
	return EVENTS.keys()[rng.randi() % EVENTS.size()]


## Volby události, které hrdina smí vybrat (kouzlo jen když ho zná).
func _available(id: String) -> Array:
	return EVENTS[id].choices.filter(func(c): return not c.has("needs") or c.needs in Hero.known())


func event_choices(id: String) -> PackedStringArray:
	return PackedStringArray(_available(id).map(func(c): return Hero.check_label(tr(c.key), c.check.stat, c.check.dc) if c.has("check") else c.key))


## Provede volbu, vrátí řádky do dialogu (výsledek a změny reputace). Kontrola vlastnosti: při neúspěchu platí "fail".
func event_choose(id: String, index: int) -> PackedStringArray:
	var c: Dictionary = _available(id)[index]
	if c.has("check") and not Hero.roll_check(c.check.stat, c.check.dc, rng):
		c = c.check.fail
	var cost: Dictionary = c.get("cost", {})
	var hero_c: Combatant = Hero.c
	if Inventory.count("ore") < cost.get("ore", 0) or hero_c.mana < cost.get("mana", 0) or hero_c.energy < cost.get("energy", 0):
		return PackedStringArray(["EV_CANT"])
	if cost.has("ore"):
		Inventory.remove("ore", cost.ore)
	hero_c.mana -= cost.get("mana", 0)
	hero_c.energy -= cost.get("energy", 0)
	hero_c.hp = maxi(1, hero_c.hp - cost.get("hp", 0))
	for item in c.get("items", {}):
		Inventory.add(item, c.items[item], true)
	var out := PackedStringArray(c.lines)
	for who in c.get("rep", {}):
		var s: String = tr("REWARD_REP_" + who.to_upper()) % add(who, c.rep[who])
		out.append(s.left(1).to_upper() + s.substr(1))
	return out
