extends CanvasLayer
## Záložka menu Deník: co kdo naposledy řekl (rozhodl uživatel 6. 12. 2026). Řádky sbírá Dialog.history.

signal closed

var switch := 0  ## po zavření: 0 = menu zavřít, ±1 = přepnout záložku
var scroll: ScrollContainer
var list: VBoxContainer


func _ready() -> void:
	add_to_group("modal")
	layer = 6
	var bg := ColorRect.new()
	bg.color = Color(0.08, 0.07, 0.1, 1)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	MenuTabs.make(self, 5)
	scroll = ScrollContainer.new()
	scroll.position = Vector2(6, 16)
	scroll.size = Vector2(308, 150)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	list = VBoxContainer.new()
	list.custom_minimum_size.x = 296
	list.add_theme_constant_override("separation", 1)
	scroll.add_child(list)
	var hint := Label.new()
	hint.position = Vector2(6, 168)
	hint.text = tr("TALK_HINT")
	hint.add_theme_font_size_override("font_size", 8)
	hint.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
	add_child(hint)
	hide()


func open() -> void:
	switch = 0
	show()
	for child in list.get_children():
		list.remove_child(child)
		child.queue_free()
	var history: Array = get_parent().dialog.history
	if history.is_empty():
		_line(tr("TALK_EMPTY"), Color(0.6, 0.6, 0.6))
	var last := ""
	for row in history:
		if row[0] != last and row[0] != "":
			_line(row[0] + ":", Color(1, 0.85, 0.4))
		last = row[0]
		_line(row[1], Color(0.88, 0.88, 0.88))
	(func(): scroll.scroll_vertical = int(scroll.get_v_scroll_bar().max_value)).call_deferred()  # nejnovější dole


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_up") or event.is_action_pressed("ui_down"):
		get_viewport().set_input_as_handled()
		scroll.scroll_vertical += 24 if event.is_action_pressed("ui_down") else -24
		return
	var dir := MenuTabs.direction(event)
	if dir != 0 or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		switch = dir
		hide()
		closed.emit()


func _line(text: String, color: Color) -> void:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 296
	l.add_theme_font_size_override("font_size", 8)
	l.add_theme_constant_override("line_spacing", -3)
	l.add_theme_color_override("font_color", color)
	list.add_child(l)
