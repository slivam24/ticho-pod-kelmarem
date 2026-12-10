extends CanvasLayer
## Truhla v hájovně (kapitola 2, docs: roadmapa-kapitola-2, K2-M1): vlevo batoh, vpravo truhla, Enter přesune celý stoh,
## šipky vlevo a vpravo přepínají sloupec, Esc zavře. Kusy vybavení a úkolové věci zůstávají v batohu (zatím).

signal closed

var title: Label
var bag_list: VBoxContainer
var chest_list: VBoxContainer
var note: Label


func _ready() -> void:
	add_to_group("modal")
	layer = 80
	var bg := ColorRect.new()
	bg.color = Color(0.06, 0.05, 0.08, 0.96)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	title = _label(Vector2(0, 4), Vector2(320, 14), 10, Color(1, 0.85, 0.4))
	_label(Vector2(8, 20), Vector2(148, 10), 8, Color(0.7, 0.7, 0.75)).text = tr("CHEST_BAG")
	_label(Vector2(164, 20), Vector2(148, 10), 8, Color(0.7, 0.7, 0.75)).text = tr("CHEST_CHEST")
	bag_list = _column(Vector2(8, 32))
	chest_list = _column(Vector2(164, 32))
	note = _label(Vector2(0, 166), Vector2(320, 10), 8, Color(0.6, 0.6, 0.65))
	hide()


func open() -> void:
	show()
	_refresh(0, 0)


## Předměty, které jde do truhly uložit: suroviny, jídlo, lektvary (ne kusy vybavení ani úkolové věci).
static func storable() -> Array:
	return Inventory.items.keys().filter(func(id): return ItemData.ITEMS[id].kind != "quest")


func _refresh(side: int, index: int) -> void:
	title.text = tr("CHEST_TITLE") % [Village.chest_used(), Village.CHEST_SLOTS]
	note.text = tr("CHEST_HINT")
	for l in [bag_list, chest_list]:
		for c in l.get_children():
			l.remove_child(c)
			c.queue_free()
	for id in ItemData.by_group(storable()):
		_button(bag_list, id, Inventory.count(id), _move.bind(id, true))
	for id in ItemData.by_group(Village.chest.keys()):
		_button(chest_list, id, Village.chest[id], _move.bind(id, false))
	var lists := [bag_list, chest_list]
	if lists[side].get_child_count() == 0:
		side = 1 - side
	var l: VBoxContainer = lists[side]
	if l.get_child_count() > 0:
		l.get_child(mini(index, l.get_child_count() - 1)).grab_focus()


func _move(id: String, to_chest: bool) -> void:
	var list: VBoxContainer = bag_list if to_chest else chest_list
	var index := list.get_children().find(get_viewport().gui_get_focus_owner())
	var ok := Village.store(id, Inventory.count(id)) if to_chest else Village.fetch(id, Village.chest.get(id, 0))
	if ok:
		Sound.sfx("pickup")
		_refresh(0 if to_chest else 1, index)
	else:
		note.text = tr("CHEST_FULL" if to_chest else "CHEST_BAG_FULL")


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("inventory"):
		get_viewport().set_input_as_handled()
		hide()
		closed.emit()
		return
	if event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
		get_viewport().set_input_as_handled()
		var to := chest_list if event.is_action_pressed("ui_right") else bag_list
		if to.get_child_count() > 0:
			to.get_child(0).grab_focus()


func _column(pos: Vector2) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.position = pos
	scroll.size = Vector2(148, 130)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var l := VBoxContainer.new()
	l.custom_minimum_size = Vector2(140, 0)
	l.add_theme_constant_override("separation", 1)
	scroll.add_child(l)
	return l


func _button(list: VBoxContainer, id: String, n: int, on_press: Callable) -> Button:
	var b := Button.new()
	b.text = "%s ×%d" % [tr(ItemData.ITEMS[id].name), n]
	b.clip_text = true
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_size_override("font_size", 8)
	for state in ["normal", "hover", "pressed", "focus"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.3, 0.26, 0.12) if state == "focus" else Color(0.13, 0.12, 0.16)
		style.border_color = Color(1, 0.85, 0.4) if state == "focus" else Color(0.3, 0.28, 0.35)
		style.set_border_width_all(1)
		style.set_content_margin_all(2)
		b.add_theme_stylebox_override(state, style)
	b.pressed.connect(on_press)
	list.add_child(b)
	return b


func _label(pos: Vector2, size: Vector2, font_size: int, color: Color) -> Label:
	var l := Label.new()
	l.position = pos
	l.size = size
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	add_child(l)
	return l
