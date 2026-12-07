extends CanvasLayer
## Inventář (akce "inventory": I / Select): mřížka 24 míst batohu s ikonami a počty, vpravo detail vybrané věci.
## První záložka menu (MenuTabs). Nasazené vybavení je na záložce Postava. Enter: použít jídlo a lektvary, nasadit vybavení.

signal closed

var switch := 0  ## po zavření: 0 = menu zavřít, ±1 = přepnout záložku

const QUALITY_COLORS := [Color(0.55, 0.55, 0.55), Color(0.65, 0.65, 0.65), Color(0.8, 0.8, 0.8), Color(1, 1, 1), Color(0.5, 1, 0.5),
		Color(0.4, 0.7, 1), Color(0.8, 0.5, 1), Color(1, 0.6, 0.2), Color(1, 0.8, 0.2), Color(1, 0.4, 0.4)]
const CELL := 21  ## velikost políčka mřížky v pixelech

const Help = preload("res://scripts/help.gd")

@onready var list: GridContainer = $Grid  ## nejdřív tlačítka věcí, za nimi prázdná políčka (Panel)
@onready var detail: Label = $Detail
@onready var item_name: Label = $Name
@onready var title: Label = $Title


func _ready() -> void:
	add_to_group("modal")
	MenuTabs.make(self, 0)
	hide()


func open() -> void:
	switch = 0
	show()
	_refresh()
	if not _buttons().is_empty():
		_buttons()[0].grab_focus()
	else:
		item_name.text = ""
		detail.text = tr("INV_EMPTY")


func use(id: String) -> void:
	var out := Inventory.use(id, Hero.c)
	if ItemData.ITEMS[id].has("light") and get_parent().has_method("apply_light"):
		get_parent().apply_light()
	if out.is_empty():
		_show_item(id)
		detail.text += "\n\n" + tr("INV_CANT_USE")
		return
	_refresh_keep()
	detail.text = "\n".join(out)


## Nasadí kus z batohu (nasazený sundá: volá i obrazovka postavy).
func toggle_gear(uid: int) -> bool:
	var slot := Gear.slot_of(uid)
	var name := tr(ItemData.ITEMS[Gear.piece(uid).id].name)
	var ok := Gear.unequip(slot) if slot != "" else Gear.equip(uid)
	if visible:
		_refresh_keep()
		item_name.text = name
		detail.text = (tr("INV_EQUIPPED") if ok else tr("GEAR_CANT")) + "
" + tr("GEAR_SUMMARY") % [Hero.c.defense, Gear.zone_bonus(), Hero.c.max_energy]
	return ok


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	var dir := MenuTabs.direction(event)
	if dir != 0 or event.is_action_pressed("inventory") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		switch = dir
		hide()
		closed.emit()


## Překreslí mřížku a vrátí fokus na stejné místo (nebo poslední věc).
func _refresh_keep() -> void:
	var index := _buttons().find(get_viewport().gui_get_focus_owner())
	_refresh()
	var buttons := _buttons()
	if not buttons.is_empty():
		buttons[clampi(index, 0, buttons.size() - 1)].grab_focus()
	else:
		item_name.text = ""
		detail.text = tr("INV_EMPTY")


func _refresh() -> void:
	title.text = tr("INV_HEADER") % [Inventory.gold, Inventory.used_slots(), Inventory.slots()]
	for child in list.get_children():
		list.remove_child(child)
		child.queue_free()
	for p in Gear.bag():
		var b := _cell(ItemData.icon(p.id), "", QUALITY_COLORS[clampi(p.q - 1, 0, 9)])
		b.pressed.connect(toggle_gear.bind(p.uid))
		b.focus_entered.connect(_show_gear.bind(p))
	for id in Inventory.items:
		var b := _cell(ItemData.icon(id), str(Inventory.count(id)) if Inventory.count(id) > 1 else "", Color(0.45, 0.42, 0.5))
		b.pressed.connect(use.bind(id))
		b.focus_entered.connect(_show_item.bind(id))
	for i in maxi(0, Inventory.slots() - list.get_child_count()):
		var e := Panel.new()
		e.custom_minimum_size = Vector2(CELL, CELL)
		e.add_theme_stylebox_override("panel", _box(Color(0.22, 0.2, 0.26)))
		list.add_child(e)


func _buttons() -> Array:
	return list.get_children().filter(func(c): return c is Button)


func _cell(icon: Texture2D, count: String, border: Color) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(CELL, CELL)
	b.icon = icon
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.expand_icon = false
	b.add_theme_stylebox_override("normal", _box(border))
	b.add_theme_stylebox_override("hover", _box(border.lightened(0.3)))
	b.add_theme_stylebox_override("pressed", _box(border.lightened(0.3)))
	var focus := _box(Color(1, 0.85, 0.3))
	focus.draw_center = false
	focus.set_border_width_all(2)
	b.add_theme_stylebox_override("focus", focus)
	if count != "":
		var l := Label.new()
		l.text = count
		l.add_theme_font_size_override("font_size", 6)
		l.add_theme_color_override("font_outline_color", Color.BLACK)
		l.add_theme_constant_override("outline_size", 2)
		l.position = Vector2(CELL - 3 - 4 * count.length(), CELL - 10)
		b.add_child(l)
	list.add_child(b)
	return b


func _box(border: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.13, 0.12, 0.16)
	s.border_color = border
	s.set_border_width_all(1)
	s.set_corner_radius_all(2)
	return s


func _show_item(id: String) -> void:
	var it: Dictionary = ItemData.ITEMS[id]
	item_name.text = tr(it.name)
	item_name.add_theme_color_override("font_color", Color(1, 0.85, 0.4))
	var lines := PackedStringArray([Help.item_text(id), tr("INV_COUNT") % Inventory.count(id)])
	if it.kind in ["food", "consumable"]:
		lines.append(tr("INV_ENTER_USE"))
	detail.text = "\n".join(lines)


func _show_gear(p: Dictionary) -> void:
	item_name.text = tr(ItemData.ITEMS[p.id].name)
	item_name.add_theme_color_override("font_color", QUALITY_COLORS[clampi(p.q - 1, 0, 9)])
	var where := ""
	if Craft.can_salvage(p.id):  # kde se dá rozebrat (docs: Rozebírání)
		where = "\n" + tr("INV_SALVAGE") % ", ".join(Craft.salvage_stations(p.id).map(func(st): return tr("STATION_" + st.to_upper())))
	detail.text = Help.item_text(p.id, p) + where + "\n" + tr("INV_ENTER_EQUIP")


func _gear_button(text: String, p: Dictionary, callback: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.icon = ItemData.icon(p.id)
	b.add_theme_font_size_override("font_size", 10)
	b.add_theme_color_override("font_color", QUALITY_COLORS[clampi(p.q - 1, 0, 9)])
