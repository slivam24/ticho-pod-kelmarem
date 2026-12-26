extends CanvasLayer
## Záložka menu Staty (rozhodl uživatel 6. 12. 2026): všechny hodnoty hrdiny na jednom místě.
## Po najetí na hodnotu: z čeho se skládá (základ, body z úrovní, vybavení, jídlo) a co dělá.

signal closed

const Help = preload("res://scripts/help.gd")
const GOLD := Color(1, 0.85, 0.4)

var switch := 0  ## po zavření: 0 = menu zavřít, ±1 = přepnout záložku
var list: VBoxContainer
var item_name: Label
var detail: Label


func _ready() -> void:
	add_to_group("modal")
	layer = 6
	var bg := ColorRect.new()
	bg.color = Color(0.08, 0.07, 0.1, 1)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	MenuTabs.make(self, 2)
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(6, 16)
	scroll.size = Vector2(144, 150)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	add_child(scroll)
	list = VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 0)
	scroll.add_child(list)
	var panel := ColorRect.new()
	panel.color = Color(0.13, 0.12, 0.16, 1)
	panel.position = Vector2(154, 16)
	panel.size = Vector2(162, 150)
	add_child(panel)
	item_name = _label(Vector2(158, 19), Vector2(154, 12), GOLD)
	detail = _label(Vector2(158, 33), Vector2(154, 131), Color(0.85, 0.85, 0.85))
	var hint := _label(Vector2(6, 168), Vector2(308, 10), Color(0.6, 0.6, 0.6))
	hint.text = tr("STATS_HINT")
	hide()


func open() -> void:
	switch = 0
	show()
	UiList.clear(list)
	var c := Hero.c
	UiList.header(list, tr("STATS_H_BODY"))
	_row(tr("CHAR_HP") % [c.hp, c.max_hp], "hp")
	_row(tr("CHAR_ENERGY") % [c.energy, c.max_energy], "energy")
	_row(tr("CHAR_MANA") % [c.mana, c.max_mana], "mana")
	_row(tr("CHAR_DEFENSE") % c.defense, "def")
	_row(tr("CHAR_PROF") % c.prof, "prof")
	UiList.header(list, tr("STATS_H_ATTR"))
	for stat in Hero.BASE_MODS:
		_row("%s %+d" % [tr("STAT_" + stat.to_upper()), Hero.mod(stat)], stat)
	UiList.header(list, tr("STATS_H_WORK"))
	_row(tr("STATS_MINING") % (Hero.mining_level() + Gear.mining_bonus()), "mining")
	_row(tr("STATS_ZONE") % roundi(Help.mining_zone() * 100), "zone")
	_row(tr("STATS_CRAFT") % Hero.craft_level(), "craft")
	if not Hero.craft_sub.is_empty():
		_row(tr("STATS_WOOD") % Hero.wood_level(), "wood")
	for k in Hero.craft_sub:  # kapitola 2: řemesla pod celkovou Výrobou
		_row(tr("STATS_SUB") % [tr("CRAFT_SUB_" + k.to_upper()), Hero.sub_level(k)], "sub_" + k)
	for lvl in Hero.craft_perks:  # zvolené schopnosti stromu Výroby
		_row(tr("STATS_SUB") % [tr("PERK_" + Hero.craft_perks[lvl].to_upper()), lvl], "perk_" + Hero.craft_perks[lvl])
	for lvl in Hero.mine_perks:  # a stromu Těžby
		_row(tr("STATS_SUB") % [tr("PERK_" + Hero.mine_perks[lvl].to_upper()), lvl], "perk_" + Hero.mine_perks[lvl])
	UiList.header(list, tr("STATS_H_REP"))
	if Village.chapter == 2:  # vesnice: průměr nahoře, pod ním zapnuté skupiny (docs: další plány 9.2)
		_row(tr("STATS_REP_VILLAGE") % Reputation.average(), "village")
		for who in Reputation.VILLAGE_ACTIVE:
			_row(tr("STATS_REP_" + who.to_upper()) % Reputation.get(who), who)
		_row(tr("STATS_FAVOR") % Reputation.favor, "favor")  # přízeň Svitu: vlastní osa, ne skupina vesnice
	else:
		_row(tr("STATS_REP_STAFF") % Reputation.staff, "staff")
		_row(tr("STATS_REP_INMATES") % Reputation.inmates, "inmates")
	UiList.buttons(list)[0].grab_focus()


func _row(text: String, key: String) -> void:
	UiList.button(list, text, null, func(): pass, func():
		item_name.text = text
		detail.text = describe(key))


## Z čeho se hodnota skládá a co dělá. Čísla z týchž vzorců jako hra (Hero._recompute, Mining, Gear).
func describe(key: String) -> String:
	var c := Hero.c
	var lvl := Hero.level()
	var from := PackedStringArray()
	var does := ""
	match key:
		"hp":
			from = [tr("SRC_BASE") % 8, tr("SRC_STAT") % [tr("STAT_ODL"), Hero.mod("odl")], tr("SRC_LEVELS") % (7 * (lvl - 1))]
			does = tr("STATS_DO_HP")
		"energy":
			from = PackedStringArray([tr("SRC_BASE") % 10, tr("SRC_STAT") % [tr("STAT_ODL"), Hero.mod("odl")]]) + _gear("energy")
			if Hero.cursed:
				from.append(tr("SRC_CURSE") % -Hero.CURSE_ENERGY)
			does = tr("STATS_DO_ENERGY")
		"mana":
			from = PackedStringArray([tr("SRC_BASE") % 2, tr("SRC_LEVELS") % (2 * lvl), tr("SRC_STAT") % [tr("STAT_MDR"), Hero.mod("mdr")]]) + _gear("mana")
			does = tr("STATS_DO_MANA")
		"def":
			from = _gear("def")
			if from.is_empty():
				from.append(tr("SRC_BASE") % 0)  # bez zbroje by rozpis zůstal prázdný
			does = tr("STATS_DO_DEF")
		"prof":
			from = [tr("SRC_PROF") % lvl]
			does = tr("STATS_DO_PROF")
		"mining":
			var need: int = Hero.MINING_XP[Hero.mining_level()] if Hero.mining_level() < Hero.MINING_XP.size() else -1
			from = PackedStringArray([tr("SRC_MINING") % [Hero.mining_level(), Hero.mining_xp, need] if need > 0 else tr("SRC_MINING_MAX") % Hero.mining_level()]) + _gear("mining")
			does = tr("STATS_DO_MINING")
		"zone":
			from = PackedStringArray([tr("SRC_ZONE_LEVEL"), tr("SRC_STAT") % [tr("STAT_INT"), Hero.mod("int")]]) + _gear("zone", " %")
			does = tr("STATS_DO_ZONE")
		"craft":
			var need: int = Hero.CRAFT_XP[Hero.craft_level()] if Hero.craft_level() < Hero.CRAFT_XP.size() else -1
			from = [tr("SRC_CRAFT") % [Hero.craft_xp, need] if need > 0 else tr("SRC_CRAFT_MAX")]
			does = tr("STATS_DO_CRAFT" if Hero.craft_sub.is_empty() else "STATS_DO_CRAFT_K2")
		"wood":
			var need: int = Hero.CRAFT_XP[Hero.wood_level()] if Hero.wood_level() < Hero.CRAFT_XP.size() else -1
			from = [tr("SRC_CRAFT") % [Hero.wood_xp, need] if need > 0 else tr("SRC_CRAFT_MAX")]
			does = tr("STATS_DO_WOOD")
		_ when key.begins_with("sub_"):
			var k := key.trim_prefix("sub_")
			var need: int = Hero.CRAFT_XP[Hero.sub_level(k)] if Hero.sub_level(k) < Hero.CRAFT_XP.size() else -1
			from = [tr("SRC_CRAFT") % [Hero.craft_sub[k], need] if need > 0 else tr("SRC_CRAFT_MAX")]
			does = tr("STATS_DO_SUB")
		_ when key.begins_with("perk_"):
			from = [tr("SRC_PERK")]
			does = tr("PERK_" + key.trim_prefix("perk_").to_upper() + "_DESC")
		"staff", "inmates", "village", "mayor", "crafters", "merchants", "priest", "farmers", "favor":
			from = [tr("SRC_REP")]
			does = tr("STATS_DO_" + key.to_upper())
		_:  # vlastnost
			from = [tr("SRC_BASE_MOD") % Hero.BASE_MODS[key]]
			if Hero.points.get(key, 0):
				from.append(tr("SRC_POINTS") % Hero.points[key])
			for p in Gear.working():
				var n: int = ItemData.ITEMS[p.id].get("points", {}).get(key, 0)
				if n:
					from.append("%s %+d" % [tr(ItemData.ITEMS[p.id].name), n])
			if Hero.temp.get(key, 0):
				from.append(tr("SRC_TEMP") % Hero.temp[key])
			if Hero.blessing.get("kind") == key:
				from.append(tr("SRC_BLESS") % Hero.blessing.n)
			if Hero.cursed and key == "mdr":
				from.append(tr("SRC_CURSE") % -Hero.CURSE_MDR)
			return "%s\n%s\n\n%s" % [tr("STATS_FROM"), "\n".join(from), "\n".join(Help.stat_text(key).split("\n").slice(1))]  # bez prvního řádku (název je nahoře)
	return "%s\n%s\n\n%s" % [tr("STATS_FROM"), "\n".join(from), does]


## Kusy vybavení, které k hodnotě přidávají (jen funkční, rozbité nic nedávají).
func _gear(key: String, unit := "") -> PackedStringArray:
	var out := PackedStringArray()
	for p in Gear.working():
		var v: int = ItemData.ITEMS[p.id].get(key, 0)
		if v > 0:
			if key in ["def", "zone"]:
				v += Gear.QUALITY[p.q - 1].bonus
			out.append("%s +%d%s" % [tr(ItemData.ITEMS[p.id].name), v, unit])
	return out


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	var dir := MenuTabs.direction(event)
	if dir != 0 or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		switch = dir
		hide()
		closed.emit()


func _label(pos: Vector2, size: Vector2, color: Color) -> Label:
	var l := Label.new()
	l.position = pos
	l.size = size
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", 8)
	l.add_theme_constant_override("line_spacing", -3)
	l.add_theme_color_override("font_color", color)
	add_child(l)
	return l
