extends CanvasLayer
## Záložky menu Postava (hrdina s vybavením, Enter sundá kus, staty a vlastnosti) a Schopnosti (výběr 4 schopností do boje).
## Ukazuje jen naučené schopnosti (rozhodl uživatel 6. 12. 2026). Otevírá Controls.open_menu (controls.gd).

signal closed(want_points: bool)  ## want_points: hráč chce rozdělit body z nových úrovní

const Help = preload("res://scripts/help.gd")
const InventoryUi = preload("res://scripts/inventory_ui.gd")
const CELL := 19
## Panák: sloty vlevo a vpravo od hrdiny, prsteny pod ním (pozice v px).
const SLOT_POS := {"head": Vector2(4, 16), "body": Vector2(4, 36), "cloak": Vector2(4, 56), "legs": Vector2(4, 76),
		"hands": Vector2(85, 16), "tool": Vector2(85, 36), "talisman": Vector2(85, 56),
		"ring1": Vector2(4, 98), "ring2": Vector2(24, 98), "ring3": Vector2(44, 98), "ring4": Vector2(64, 98), "ring5": Vector2(84, 98)}

@onready var info: Label = $Info
@onready var stats: VBoxContainer = $Scroll/Column/Stats
@onready var points_button: Button = $Points
@onready var header: Label = $Scroll/Column/Header
@onready var abilities: VBoxContainer = $Scroll/Column/Abilities
@onready var detail: Label = $Detail
@onready var equipment: Control = $Equipment

var page := "stats"  ## "stats" = záložka Postava, "abilities" = záložka Schopnosti
var switch := 0  ## po zavření: 0 = menu zavřít, ±1 = přepnout záložku
var _bars: Array[HBoxContainer] = []


func _ready() -> void:
	add_to_group("modal")
	_bars = [MenuTabs.make(self, 1), MenuTabs.make(self, 3)]
	hide()
	points_button.pressed.connect(func(): _close(true))


func open(page_ := page) -> void:
	page = page_
	switch = 0
	var stats_page := page == "stats"
	_bars[0].visible = stats_page
	_bars[1].visible = not stats_page
	for n in [equipment, info, $Rep, $Scroll/Column/StatsHeader, stats]:
		n.visible = stats_page
	for n in [header, abilities]:
		n.visible = not stats_page
	$Hint.text = tr("CHAR_HINT") if stats_page else tr("ABIL_HINT") % Hero.loadout_size()
	$Scroll.position = Vector2(112, 100) if stats_page else Vector2(6, 16)
	$Scroll.size = Vector2(94, 64) if stats_page else Vector2(200, 148)
	show()
	_refresh()
	if not stats_page:
		if abilities.get_child_count() > 0:
			abilities.get_child(0).grab_focus()
	elif points_button.visible:
		points_button.grab_focus()
	else:
		equipment.get_child(2).grab_focus()  # první slot (Hlava), před ním je nadpis a hrdina


func toggle(id: String) -> void:
	if not Hero.toggle_loadout(id):
		detail.text = tr("CHAR_FULL") % Hero.loadout_size() if not id in Hero.c.abilities else tr("CHAR_LAST")
		return
	var focused := abilities.get_children().find(get_viewport().gui_get_focus_owner())
	_refresh()
	if focused >= 0:
		abilities.get_child(focused).grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	var dir := MenuTabs.direction(event)
	if dir != 0 or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		switch = dir
		_close(false)


func _close(want_points: bool) -> void:
	hide()
	closed.emit(want_points)


func _refresh() -> void:
	var c := Hero.c
	var lvl := Hero.level()
	var xp_text := tr("CHAR_XP") % [Hero.xp, Hero.XP_TABLE[lvl]] if lvl < Hero.XP_TABLE.size() else tr("CHAR_XP_MAX") % Hero.xp
	info.text = "\n".join([tr("CHAR_LEVEL") % lvl, xp_text, tr("CHAR_HP") % [c.hp, c.max_hp],
			tr("CHAR_ENERGY") % [c.energy, c.max_energy], tr("CHAR_MANA") % [c.mana, c.max_mana],
			tr("CHAR_DEFENSE") % c.defense, tr("CHAR_PROF") % c.prof])
	$Rep.text = tr("CHAR_REP_VILLAGE") % [Reputation.average(), Reputation.mayor] if Village.chapter == 2 else tr("CHAR_REP") % [Reputation.staff, Reputation.inmates]
	points_button.visible = Hero.pending_points() > 0 and page == "stats"
	points_button.text = tr("CHAR_POINTS") % Hero.pending_points()
	header.text = tr("CHAR_ABILITIES") % [c.abilities.size(), Hero.loadout_size()]
	for box in [stats, abilities]:
		for child in box.get_children():
			box.remove_child(child)
			child.queue_free()
	for stat in Hero.BASE_MODS:
		var text := "%s %+d" % [tr("STAT_" + stat.to_upper()), Hero.mod(stat)]
		_button(stats, text, func(): pass, func(): detail.text = Help.stat_text(stat))
	_equipment()
	for id in Hero.known():
		_button(abilities, ("[x] " if id in c.abilities else "[  ] ") + tr(CombatData.ABILITIES[id].name), toggle.bind(id), _show_detail.bind(id))
	detail.text = tr("CHAR_INTRO")


func _button(box: Container, text: String, on_press: Callable, on_focus: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_size_override("font_size", 8)
	for state in ["normal", "hover", "pressed", "focus"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.3, 0.26, 0.12) if state == "focus" else Color(0.13, 0.12, 0.16)
		style.draw_center = state != "normal"
		style.border_color = Color(1, 0.85, 0.3)
		style.set_border_width_all(1 if state == "focus" else 0)
		style.set_content_margin_all(2)
		b.add_theme_stylebox_override(state, style)
	b.pressed.connect(on_press)
	b.focus_entered.connect(on_focus)
	box.add_child(b)


func _show_detail(id: String) -> void:
	detail.text = Help.ability_text(id)


func _equipment() -> void:
	for child in equipment.get_children():
		if child is Button:
			equipment.remove_child(child)
			child.queue_free()
	var hero := get_parent().get_node_or_null("Player/Sprite") as Sprite2D
	if hero:
		var tex := AtlasTexture.new()
		tex.atlas = hero.texture
		tex.region = Rect2(0, 0, hero.texture.get_width() / hero.hframes, hero.texture.get_height() / hero.vframes)
		$Equipment/Hero.texture = tex
	for slot in Gear.SLOTS:
		var p := Gear.piece(Gear.equipped.get(slot, -1))
		var b := Button.new()
		b.position = SLOT_POS[slot]
		b.custom_minimum_size = Vector2(CELL, CELL)
		b.size = b.custom_minimum_size
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var border := Color(0.25, 0.23, 0.3)
		if not p.is_empty():
			b.icon = ItemData.icon(p.id)
			border = InventoryUi.QUALITY_COLORS[clampi(p.q - 1, 0, 9)]
		for state in ["normal", "hover", "pressed"]:
			var box := StyleBoxFlat.new()
			box.bg_color = Color(0.13, 0.12, 0.16)
			box.border_color = border
			box.set_border_width_all(1)
			b.add_theme_stylebox_override(state, box)
		var focus := StyleBoxFlat.new()
		focus.draw_center = false
		focus.border_color = Color(1, 0.85, 0.3)
		focus.set_border_width_all(2)
		b.add_theme_stylebox_override("focus", focus)
		b.pressed.connect(_unequip.bind(slot))
		b.focus_entered.connect(_show_slot.bind(slot))
		equipment.add_child(b)


func _slot_name(slot: String) -> String:
	return tr("SLOT_" + slot.to_upper().rstrip("12345"))


func _show_slot(slot: String) -> void:
	var p := Gear.piece(Gear.equipped.get(slot, -1))
	if p.is_empty():
		detail.text = tr("CHAR_SLOT_EMPTY") % _slot_name(slot)
	else:
		detail.text = "%s: %s
%s
%s" % [_slot_name(slot), tr(ItemData.ITEMS[p.id].name), Help.item_text(p.id, p), tr("CHAR_UNEQUIP")]


func _unequip(slot: String) -> void:
	if not Gear.equipped.has(slot):
		return
	var ok := Gear.unequip(slot)
	_refresh()
	for b in equipment.get_children():
		if b is Button and b.position == SLOT_POS[slot]:
			b.grab_focus()
	detail.text = tr("CHAR_UNEQUIPPED") if ok else tr("GEAR_CANT")
