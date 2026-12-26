extends CanvasLayer
## Záložka menu Úkoly: rozpracované úkoly a zakázky, vpravo co a kde udělat a za kým se vrátit, dole splněné.
## Popis bere z řádků "progress" úkolu (stejné řekne i zadavatel). Otevírá Controls.open_menu (controls.gd).

signal closed

## Za kým se s úkolem vrátit (zadavatel nebo ten, kdo úkol převezme).
const GIVERS := {"q_pickaxe": "NPC_DORGAN", "q_dispute": "NPC_JIRKA", "q_sick": "NPC_HANUS", "q_package": "NPC_PISTIK",
	"q_dungeon": "NPC_VALEK", "q_supports": "NPC_VALEK", "q_pests": "NPC_VALEK", "q_trace": "NPC_DORGAN", "q_soup": "NPC_JIRKA",
	"q_s1": "NPC_VALEK", "q_s2": "NPC_VALEK", "q_s3": "NPC_VALEK", "q_s4": "NPC_VALEK", "q_s5": "NPC_VALEK",
	"q_v1": "NPC_LUBOR", "q_v2": "NPC_LUBOR", "q_v3": "NPC_LUBOR", "q_v4": "NPC_LUBOR", "q_v5": "NPC_LUBOR",
	"q_k2_roof": "NPC_MAYOR", "q_k2_well": "NPC_MAYOR",
	"q_k2_benches": "NPC_MAYOR", "q_k2_boars": "NPC_MAYOR", "q_k2_lanterns": "NPC_MAYOR",
	"q_k2_nails": "NPC_SMITH", "q_k2_whetstone": "NPC_SMITH", "q_k2_kitchen": "NPC_STRNAD", "q_k2_aprons": "NPC_STRNAD",
	"q_k2_lamps": "NPC_STEWARD", "q_k2_ledger": "NPC_ELISKA", "q_k2_candle": "NPC_HERBALIST", "q_k2_knock": "NPC_STONEMASON",
	"q_k2_granary": "NPC_FARMER", "q_k2_fence": "NPC_FARMER",
	"q_d1": "NPC_MAYOR", "q_d2": "NPC_MAYOR", "q_d3": "NPC_MAYOR", "q_k2_opal": "NPC_MAYOR", "q_k2_talismans": "NPC_PRIEST", "q_k2_expose": "NPC_PRIEST", "q_k2_evacuate": "NPC_PRIEST",
	"q_e_water": "NPC_VALEK", "q_e_earth": "NPC_VALEK", "q_e_trial": "NPC_VALEK"}
## Kde zadavatel kapitoly 2 čeká.
const PLACES := {"NPC_MAYOR": "PLACE_HALL", "NPC_SMITH": "PLACE_SMITHY", "NPC_STRNAD": "PLACE_INN", "NPC_FARMER": "PLACE_FARM",
	"NPC_PRIEST": "PLACE_CHURCH", "NPC_VALEK": "PLACE_MAT",
	"NPC_STEWARD": "PLACE_CIVIL_MINE", "NPC_ELISKA": "PLACE_SHOP", "NPC_HERBALIST": "PLACE_HERBALIST", "NPC_STONEMASON": "PLACE_FOREST"}
## Portrét postavy, za kterou se s úkolem vrátit.
const FACES := {"NPC_DORGAN": "res://assets/own/dorgan/Faceset.png", "NPC_HANUS": "res://assets/own/hanus/Faceset.png",
	"NPC_JIRKA": "res://assets/ninja/actors/Boy/Faceset.png", "NPC_LUBOR": "res://assets/own/lubor/Faceset.png",
	"NPC_PISTIK": "res://assets/own/pistik/Faceset.png", "NPC_VALEK": "res://assets/own/valek/Faceset.png",
	"NPC_MAYOR": "res://assets/ninja/actors/Noble/Faceset.png"}

var switch := 0  ## po zavření: 0 = menu zavřít, ±1 = přepnout záložku
var list: VBoxContainer
var item_name: Label
var detail: Label
var face: TextureRect


func _ready() -> void:
	add_to_group("modal")
	layer = 6
	var bg := ColorRect.new()
	bg.color = Color(0.08, 0.07, 0.1, 1)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	MenuTabs.make(self, 4)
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
	face = TextureRect.new()
	face.position = Vector2(158, 19)
	face.size = Vector2(28, 28)
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	add_child(face)
	item_name = _label(Vector2(190, 19), Vector2(122, 28), Color(1, 0.85, 0.4))
	detail = _label(Vector2(158, 50), Vector2(154, 114), Color(0.85, 0.85, 0.85))
	var hint := _label(Vector2(6, 168), Vector2(308, 10), Color(0.6, 0.6, 0.6))
	hint.text = tr("QL_HINT")
	hide()


func open() -> void:
	switch = 0
	show()
	for child in list.get_children():
		list.remove_child(child)
		child.queue_free()
	var active := Quests.state.keys().filter(func(id): return Quests.status(id) == "active")
	_header(tr("QL_ACTIVE"))
	for id in active:
		var mark := "[x] " if Quests.is_complete(id) else "[  ] "
		var star := "» " if id == Quests.tracked else ""
		_button(star + mark + tr(Quests.QUESTS[id].title), _show_quest.bind(id), Color(1, 0.85, 0.4) if star else Color(1, 1, 1), track.bind(id))
	if active.is_empty():
		_header(tr("HUD_LIST_EMPTY"), Color(0.6, 0.6, 0.6))
	var waiting := Quests.waiting()
	if not waiting.is_empty():
		_header(tr("QL_WAITING"))
		for id in waiting:  # Enter: šipka k zadavateli
			_button(("» " if id == Quests.tracked else "") + tr(GIVERS[id]), _show_waiting.bind(id), Color(1, 0.85, 0.4) if id == Quests.tracked else Color(1, 1, 1), track.bind(id))
	var orders := Orders.hud_text()
	if orders:
		_header(tr("QL_ORDERS"))
		for line in orders.split("\n"):
			_button(line, func(): face.texture = null; item_name.text = tr("QL_ORDERS"); detail.text = line, Color(1, 1, 1))
	var done := Quests.state.keys().filter(func(id): return Quests.status(id) == "done")
	if not done.is_empty():
		_header(tr("QL_DONE"))
		for id in done:
			_button(tr(Quests.QUESTS[id].title), _show_quest.bind(id), Color(0.55, 0.55, 0.6))
	var first := list.get_children().filter(func(c): return c is Button)
	if first.is_empty():
		item_name.text = ""
		face.texture = null
		detail.text = tr("QL_NOTHING")
	else:
		first[0].grab_focus()


## Enter na úkolu: sledovat ho (šipka k cíli), znovu Enter sledování zruší.
func track(id: String) -> void:
	Quests.tracked = "" if Quests.tracked == id else id
	Quests.changed.emit()  # HUD dá sledovaný úkol nahoru
	var i := list.get_children().filter(func(c): return c is Button).find(get_viewport().gui_get_focus_owner())
	open()
	var all := list.get_children().filter(func(c): return c is Button)
	if i >= 0 and i < all.size():
		all[i].grab_focus()


## Co úkol chce, kde to najít a za kým se vrátit.
func describe(id: String) -> String:
	var q: Dictionary = Quests.QUESTS[id]
	var giver := tr(GIVERS.get(id, ""))
	if Quests.status(id) == "done":
		return tr("QL_FINISHED")
	var known := PackedStringArray()  # vyptávání: co už hrdina ví
	for key in load("res://scripts/stories.gd").clues(id):  # load: preload by uzavřel kruh skriptů
		known.append("• " + tr(key))
	if not known.is_empty():
		known.insert(0, tr("QL_CLUES"))
	if Quests.is_complete(id):
		return "\n".join(PackedStringArray([tr("QL_RETURN") % giver] if known.is_empty() else [tr("QL_ASK_MORE") % giver]) + known)
	var lines := PackedStringArray()
	for key in q.get("goal", q.get("progress", [])):  # "goal" = jen pro záložku Úkoly, "progress" řekne i zadavatel
		lines.append(tr(key))
	if q.count > 1:
		lines.append(tr("QL_PROGRESS") % [Quests.state[id].progress, q.count])
	lines.append(tr("QL_GIVER") % giver)
	var ways := Quests.other_ways(id)
	if not ways.is_empty():
		lines.append(tr("QL_OTHER_WAY") % ", ".join(ways))
	return "\n".join(lines + known)


## „Kovář Bořek tě shání (kovárna)“
static func wants_line(id: String) -> String:
	return TranslationServer.translate("HUD_WANTS") % [TranslationServer.translate(GIVERS[id]), TranslationServer.translate(PLACES[GIVERS[id]])]


func _show_waiting(id: String) -> void:
	var who: String = FACES.get(GIVERS[id], "")
	face.texture = load(who) if who else null
	item_name.text = tr(GIVERS[id])
	detail.text = wants_line(id) + "\n" + tr("QL_WAITING_HINT")


func _show_quest(id: String) -> void:
	var who: String = FACES.get(GIVERS.get(id, ""), "")
	face.texture = load(who) if who else null
	item_name.text = tr(Quests.QUESTS[id].title)
	detail.text = describe(id)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	var dir := MenuTabs.direction(event)
	if dir != 0 or event.is_action_pressed("ui_cancel") or event.is_action_pressed("quests"):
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


func _header(text: String, color := Color(1, 0.85, 0.4)) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 8)
	l.add_theme_color_override("font_color", color)
	list.add_child(l)


func _button(text: String, on_focus: Callable, color: Color, on_press := Callable()) -> void:
	var b := Button.new()
	b.text = text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.clip_text = true
	b.add_theme_font_size_override("font_size", 8)
	b.add_theme_color_override("font_color", color)
	for state in ["normal", "hover", "pressed", "focus"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.3, 0.26, 0.12) if state == "focus" else Color(0.13, 0.12, 0.16)
		style.draw_center = state != "normal"
		style.border_color = Color(1, 0.85, 0.3)
		style.set_border_width_all(1 if state == "focus" else 0)
		style.set_content_margin_all(2)
		b.add_theme_stylebox_override(state, style)
	if on_press.is_valid():
		b.pressed.connect(on_press)
	b.focus_entered.connect(on_focus)
	list.add_child(b)
