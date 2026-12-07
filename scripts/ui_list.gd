class_name UiList
## Kompaktní seznam pro obchod a dílnu: nadpisy skupin a malá tlačítka s ikonou (písmo 8).
## Seznam obsahuje i nadpisy (Label), tlačítka vrátí buttons().

const GOLD := Color(1, 0.85, 0.4)


static func header(list: Container, text: String) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 8)
	l.add_theme_color_override("font_color", GOLD)
	list.add_child(l)


static func button(list: Container, text: String, icon: Texture2D, on_press: Callable, on_focus: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.icon = icon
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.clip_text = true
	b.expand_icon = false
	b.add_theme_font_size_override("font_size", 8)
	b.add_theme_constant_override("icon_max_width", 12)
	for state in ["normal", "hover", "pressed", "focus"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.3, 0.26, 0.12) if state == "focus" else Color(0.13, 0.12, 0.16)
		style.draw_center = state != "normal"
		style.border_color = GOLD
		style.set_border_width_all(1 if state == "focus" else 0)
		style.set_content_margin_all(1)
		style.content_margin_left = 3
		b.add_theme_stylebox_override(state, style)
	b.pressed.connect(on_press)
	b.focus_entered.connect(on_focus)
	list.add_child(b)
	return b


static func buttons(list: Container) -> Array:
	return list.get_children().filter(func(c): return c is Button)


static func clear(list: Container) -> void:
	for child in list.get_children():
		list.remove_child(child)
		child.queue_free()


## Po přestavění seznamu vrátí fokus na stejné místo a obraz nechá, kde byl (seznam se srovná až na konci snímku).
static func keep(scroll: ScrollContainer, list: Container, index: int, scroll_value: int) -> bool:
	var all := buttons(list)
	if all.is_empty():
		return false
	var b: Button = all[clampi(index, 0, all.size() - 1)]
	b.grab_focus()
	(func():
		scroll.scroll_vertical = scroll_value
		if is_instance_valid(b) and scroll.is_ancestor_of(b):  # seznam se mezitím mohl přestavět znovu
			scroll.ensure_control_visible(b)).call_deferred()
	return true
