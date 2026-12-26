extends CanvasLayer
## Nápověda: všechny mechaniky obou kapitol po tématech (rozhodl uživatel 20. 12. 2026: záložka menu i položka pauzy,
## dva sloupce, všechna témata hned). Vlevo témata po skupinách, vpravo text. Čísla se skládají z konstant v kódu,
## aby text nezastaral: šablona HB_<TÉMA> v texts.csv a k ní args().

signal closed

const Church = preload("res://scripts/church.gd")
const Inn = preload("res://scripts/inn.gd")
const Farm = preload("res://scripts/farm.gd")
const Rest = preload("res://scripts/rest.gd")
const Escape = preload("res://scripts/escape.gd")
const Stories = preload("res://scripts/stories.gd")
const Shaman = preload("res://scripts/shaman.gd")

const GROUPS := [
	["HB_G_BASICS", ["controls", "energy", "day", "food"]],
	["HB_G_WORK", ["mining", "craft", "quality", "gear"]],
	["HB_G_HERO", ["stats", "levels"]],
	["HB_G_FIGHT", ["attack", "abilities", "elements", "flee"]],
	["HB_G_WORLD", ["shaman", "reputation", "shop", "quests"]],
	["HB_G_CH2", ["probation", "home", "civil_mine", "forest", "church", "curse", "palisade"]],
]
const GOLD := Color(1, 0.85, 0.4)
const TEXT := Color(0.88, 0.88, 0.88)
const DIM := Color(0.55, 0.55, 0.6)

var switch := 0  ## po zavření: 0 = menu zavřít, ±1 = přepnout záložku
var in_menu := true  ## záložka menu hrdiny (Q / E přepíná), jinak z pauzy nebo úvodního menu
var topics: Array[String] = []
var sel := 0
var reading := false  ## šipky posouvají text místo výběru tématu
var list_scroll: ScrollContainer
var list: VBoxContainer
var text_scroll: ScrollContainer
var head: Label
var body: Label
var hint: Label
var bar: Node
var title: Label
var _rows := {}  ## téma -> řádek v seznamu


func _ready() -> void:
	add_to_group("modal")
	layer = 95  # nad pauzou (90), z menu hrdiny se otevírá stejně jako ostatní záložky
	process_mode = Node.PROCESS_MODE_ALWAYS
	var bg := ColorRect.new()
	bg.color = Color(0.08, 0.07, 0.1, 1)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	bar = MenuTabs.make(self, 6)
	title = _label(tr("TAB_HELP"), 8, GOLD)
	title.position = Vector2(6, 2)
	add_child(title)
	list_scroll = ScrollContainer.new()
	list_scroll.position = Vector2(6, 16)
	list_scroll.size = Vector2(92, 150)
	list_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	list_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	add_child(list_scroll)
	list = VBoxContainer.new()
	list.custom_minimum_size.x = 92
	list.add_theme_constant_override("separation", 0)
	list_scroll.add_child(list)
	for g in GROUPS:
		list.add_child(_label(tr(g[0]), 8, GOLD))
		for id in g[1]:
			topics.append(id)
			_rows[id] = _label("", 8, DIM)
			list.add_child(_rows[id])
	var line := ColorRect.new()
	line.color = Color(0.3, 0.28, 0.35)
	line.position = Vector2(101, 16)
	line.size = Vector2(1, 150)
	add_child(line)
	text_scroll = ScrollContainer.new()
	text_scroll.position = Vector2(106, 16)
	text_scroll.size = Vector2(208, 150)
	text_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(text_scroll)
	var box := VBoxContainer.new()
	box.custom_minimum_size.x = 200
	box.add_theme_constant_override("separation", 2)
	text_scroll.add_child(box)
	head = _label("", 8, GOLD)
	box.add_child(head)
	body = _label("", 7, TEXT)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size.x = 200
	box.add_child(body)
	hint = _label("", 8, Color(0.6, 0.6, 0.6))
	hint.position = Vector2(6, 168)
	add_child(hint)
	hide()


## Otevře nápovědu: menu = záložka menu hrdiny, jinak z pauzy nebo úvodního menu (bez záložek).
func open(menu := true) -> void:
	in_menu = menu
	switch = 0
	bar.visible = menu
	title.visible = not menu
	reading = false
	show()
	_select(sel)


func _select(i: int) -> void:
	sel = clampi(i, 0, topics.size() - 1)
	for id in topics:
		var on: bool = id == topics[sel]
		_rows[id].text = ("› " if on else "  ") + tr("HB_T_" + id.to_upper())
		_rows[id].add_theme_color_override("font_color", TEXT if on else DIM)
	head.text = tr("HB_T_" + topics[sel].to_upper())
	body.text = topic_text(topics[sel])
	text_scroll.scroll_vertical = 0
	list_scroll.ensure_control_visible(_rows[topics[sel]])
	_hint()


func _hint() -> void:
	hint.text = tr("HB_HINT_TEXT" if reading else "HB_HINT_LIST")


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	var up := event.is_action_pressed("ui_up", true)
	var down := event.is_action_pressed("ui_down", true)
	if up or down:
		get_viewport().set_input_as_handled()
		if reading:
			text_scroll.scroll_vertical += 24 if down else -24
		else:
			_select(sel + (1 if down else -1))
		return
	if event.is_action_pressed("ui_right") or (event.is_action_pressed("ui_accept") and not reading):
		get_viewport().set_input_as_handled()
		reading = true
		_hint()
		return
	if reading and (event.is_action_pressed("ui_left") or event.is_action_pressed("ui_cancel")):
		get_viewport().set_input_as_handled()
		reading = false
		_hint()
		return
	var dir := MenuTabs.direction(event) if in_menu else 0
	if dir != 0 or event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		switch = dir
		hide()
		closed.emit()


func _label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_constant_override("line_spacing", -3)
	l.add_theme_color_override("font_color", color)
	return l


## Text tématu: šablona z texts.csv a čísla z kódu.
static func topic_text(id: String) -> String:
	return (TranslationServer.translate("HB_" + id.to_upper()) % args(id)).replace("\\n", "\n")


static func _pct(x: float) -> int:
	return roundi(x * 100)


static func _time(minutes: int) -> String:
	return "%d:%02d" % [minutes / 60, minutes % 60]


## Čísla do šablony tématu, v pořadí, v jakém je text používá.
static func args(id: String) -> Array:
	var ab := CombatData.ABILITIES
	match id:
		"energy":
			return [Hero.BASE_ENERGY, Gear.ENDURANCE_MAX, CombatData.ENERGY_COST, Craft.ENERGY, Day.LOW_ENERGY, Day.OUT_STEPS]
		"day":
			return [_time(Day.DAY_START), _time(Day.DAY_END), roundi(60 / Day.STEP_MIN), 1,
					Day.WORK_MIN, Day.EAT_MIN, Day.MEDITATE_MIN, _time(Day.DUSK), _time(Day.NIGHT), _time(Day.DAY_END), _time(Day.DAY_START)]
		"food":
			return [Day.MEAL.energy, Day.MEAL.hp, Inn.MEAL_PRICE]
		"mining":
			return [_pct(Mining.ZONE[0]), _pct(Mining.ZONE[1]), _pct(Mining.INT_ZONE), str(Mining.CROSS_TIME[0]).replace(".", ","),
					str(Mining.CROSS_TIME[1]).replace(".", ","), _pct(Mining.DEX_SLOW), Mining.STRENGTH_FREE, CombatData.ENERGY_COST,
					Vein.SEE_RICH_INT, _pct(Mining.RAT_BASE), _pct(Mining.RAT_PER_MISS), _pct(Mining.RAT_MAX), Day.NORM_PER_LEVEL,
					Village.MINE_LEVELS.values()[1], Village.MINE_LEVELS.values()[2],
					", ".join(Hero.MINE_PERKS.keys().map(func(k): return str(k)))]
		"craft":
			return [Craft.ENERGY, _pct(CraftGames.STAT_BONUS), Craft.BATCH_PROCESS[0][1], Craft.BATCH_PIECE[0][1],
					_pct(Craft.BONUS_PER_POINT), _pct(Craft.BONUS_CAP), Craft.GAP_MAX, int(Craft.GAP_STEP), Craft.GAP_RUIN,
					", ".join(Hero.PERKS.keys().map(func(k): return str(k)))]
		"quality":
			var q := Gear.QUALITY
			return [Craft.QUALITY_PCT[2], Craft.QUALITY_PCT[1], Craft.QUALITY_PCT[0], _pct(Craft.MASTER_ACC), Craft.GOOD_LEVEL,
					q[0].dur, q[1].dur, q[2].dur, q[3].dur, q[4].dur, Craft.ENERGY, Craft.ENERGY]
		"gear":
			return [Gear.RINGS.size(), Inventory.SLOTS, Inventory.STRENGTH_SLOT, Inventory.STACK]
		"stats":
			return [_pct(Reputation.CHA_GAIN), _pct(Shop.CHA_SELL), _pct(Shop.CHA_ORE)]
		"levels":
			var xp := Array(Hero.XP_TABLE.slice(1)).map(func(x): return str(x))
			return [", ".join(xp), Hero.BASE_HP, Hero.HP_PER_LEVEL, Hero.BASE_MANA, Hero.MANA_PER_LEVEL]
		"attack":
			return [CombatData.HIT_BASE, (21 - CombatData.DODGE_MIN_ROLL) * 5]
		"abilities":
			return [Hero.LOADOUT_SIZE, Hero.DRAGON_LOADOUT, CombatData.energy_cost("strike")]
		"elements":
			return [_pct(ab.water_jet_1.resist), _pct(ab.water_jet_2.resist), _pct(ab.water_jet_3.resist), _pct(CombatData.WEAK - 1.0),
					_pct(Combatant.WARD), ab.stone_skin.def, ab.stone_skin.turns, _pct(Hero.BLESS_EARTH)]
		"flee":
			var e := CombatData.ENEMIES
			return [e.rat.flee_dc, e.big_rat.flee_dc, e.rat_guardian.flee_dc, e.rat_mother.flee_dc]
		"shaman":
			return [Quests.QUESTS.q_s5.gate.casts.n, Shaman.TRIAL_COST, Hero.DRAGON_LOADOUT]
		"quests":
			return [Quests.VILLAGE_NEW, Stories.ENOUGH]
		"reputation":
			return [-Reputation.MIN, Reputation.MAX, _pct(Shop.REP_STEP), _pct(Shop.REP_CAP), Reputation.RELEASE_STAFF, _pct(Reputation.EVENT_CHANCE),
					Village.TRADE_STEP, Village.TRADE_CAP, Farm.WORK_ENERGY, Farm.WORK_GOLD, Farm.WORK_REP, _pct(Reputation.CHA_GAIN), Escape.JOIN, Escape.JOIN_STRANGER]
		"shop":
			return [int(Shop.ORE_MAX), Shop.BLACK_ORE, _pct(Shop.BLACK_RISK), _pct(1.0 - Shop.GLUT), Orders.MAX_ACTIVE, Orders.CHA_THIRD, int(Orders.PAY)]
		"probation":
			return [Village.TAX, Village.FEE, Village.FEE * 10, Village.TAX_FREE_DAYS, -Village.DEBT_REP, Village.REPORT_EVERY,
					Village.REPORT_REP, -Village.REPORT_MISSED, Village.PERMIT_REP]
		"home":
			return [_time(Day.DAY_START), Village.CHEST_SLOTS]
		"civil_mine":
			var lv: Array = Village.MINE_LEVELS.values()
			var f := Village.FINDS
			return [Village.PERMIT_REP, _pct(Village.FEE_SHARE), _pct(Village.TITHE_SHARE), lv[0], lv[1], lv[2],
					_pct(f.rough_stone), _pct(f.garnet), _pct(f.earth_crystal)]
		"forest":
			return [Day.OUT_STEPS, Day.GRACE, Rest.CAMP_BUILD]
		"church":
			return [-Reputation.MIN, Reputation.MAX, Church.PRAY_MIN, _pct(Hero.BLESS_EARTH), _pct(Hero.BLESS_XP), Church.STRONG,
					Church.GIFT, Church.HEAL_FAVOR]
		"curse":
			return [Church.DARK_PICK, Craft.DARK_CRAFT, Gear.CURSE_FAVOR, Hero.CURSE_ENERGY, Hero.CURSE_MDR, Church.CLEANSE_GOLD,
					Church.HANDIN_FAVOR, Church.HANDIN_MAX, Church.STONE_ENERGY, Church.STONE_MAX]
		"palisade":
			return [_time(Day.NIGHT), _time(Day.DAY_START), Rest.LODGE_GOLD, _time(Day.DAY_END)]
	return []
