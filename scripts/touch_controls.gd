extends CanvasLayer
## Dotykové ovládání (tablet, telefon): dotyky převádí na stejné akce jako klávesnice a gamepad, hra jinak nic neví.
## Na mapě páčka, OK, Batoh a Pauza. Jinde (menu, dialog, boj, minihry) místo páčky šipky, Batoh je Zpět a po stranách ◀ ▶ záložky.
## Ukáže se jen na dotykovém zařízení a schová se, když je připojený gamepad (rozhodl Claude, uživatel 20. 12. 2026).

const STICK := Vector2(34, 142)  ## střed páčky / šipek (souřadnice obrazovky 320 × 180)
const STICK_R := 22.0
const STICK_ZONE := 38.0  ## dotyk do této vzdálenosti od středu ovládá páčku
const DEAD := 5.0
const OK := Vector2(292, 140)
const BACK := Vector2(262, 160)
const PAUSE := Vector2(306, 30)  ## pod zlaťáky v HUD
const TAB_L := Vector2(10, 90)
const TAB_R := Vector2(310, 90)
const BTN_R := 13.0
const SMALL_R := 9.0
const ALPHA := 0.45

var main: Node
var map_mode := true  ## páčka a Batoh, jinak šipky a Zpět
var tabs := false  ## je otevřené menu se záložkami (◀ ▶)
var stick_touch := -1
var stick_dir := ""  ## právě držený směr (ui_up / ui_down / ui_left / ui_right)
var knob := Vector2.ZERO
var held := {}  ## index dotyku -> akce tlačítka
var _draw_node: Control


func _init(main_node: Node) -> void:
	main = main_node
	layer = 99
	_draw_node = Control.new()
	_draw_node.set_anchors_preset(Control.PRESET_FULL_RECT)
	_draw_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_draw_node.draw.connect(_draw_controls)
	add_child(_draw_node)
	for c in [[STICK, STICK_ZONE], [OK, BTN_R], [BACK, BTN_R], [PAUSE, SMALL_R], [TAB_L, SMALL_R], [TAB_R, SMALL_R]]:
		var block := Control.new()  # pohltí myš, kterou prohlížeč z dotyku napodobí, ať neklikne na menu pod tlačítkem
		block.position = c[0] - Vector2(c[1], c[1])
		block.size = Vector2(c[1], c[1]) * 2
		block.mouse_filter = Control.MOUSE_FILTER_STOP
		add_child(block)
	visibility_changed.connect(func(): main.dialog.set_top(visible))
	visible = DisplayServer.is_touchscreen_available() and Input.get_connected_joypads().is_empty()
	main.dialog.set_top(visible)
	Input.joy_connection_changed.connect(func(_d, _c): visible = DisplayServer.is_touchscreen_available() and Input.get_connected_joypads().is_empty())


func _process(_delta: float) -> void:
	var m: bool = not main.player.blocked()
	var tb: bool = [main.inventory_ui, main.character, main.stats_ui, main.quest_log, main.dialog_log, main.help_book].any(func(s): return s.visible)
	if m != map_mode or tb != tabs:
		map_mode = m
		tabs = tb
		_draw_node.queue_redraw()
	get_child(4).mouse_filter = Control.MOUSE_FILTER_STOP if map_mode else Control.MOUSE_FILTER_IGNORE  # pauza jen na mapě
	for i in [5, 6]:  # záložky jen v menu se záložkami
		get_child(i).mouse_filter = Control.MOUSE_FILTER_STOP if tabs else Control.MOUSE_FILTER_IGNORE


## Akce tlačítka pod bodem, nebo "" (podle režimu).
func button_at(p: Vector2) -> String:
	if p.distance_to(OK) <= BTN_R:
		return "ui_accept"
	if p.distance_to(BACK) <= BTN_R:
		return "inventory" if map_mode else "ui_cancel"
	if map_mode and p.distance_to(PAUSE) <= SMALL_R + 2:
		return "pause"
	if tabs and p.distance_to(TAB_L) <= SMALL_R + 2:
		return "tab_prev"
	if tabs and p.distance_to(TAB_R) <= SMALL_R + 2:
		return "tab_next"
	return ""


## Směr páčky pro posun od středu (4 směry, hrdina chodí po políčkách), "" v mrtvé zóně.
static func dir_for(v: Vector2) -> String:
	if v.length() < DEAD:
		return ""
	if absf(v.x) > absf(v.y):
		return "ui_right" if v.x > 0 else "ui_left"
	return "ui_down" if v.y > 0 else "ui_up"


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.distance_to(STICK) <= STICK_ZONE and stick_touch == -1:
				stick_touch = event.index
				_move_stick(event.position)
				get_viewport().set_input_as_handled()
				return
			var act := button_at(event.position)
			if act != "":
				held[event.index] = act
				_send(act, true)
				get_viewport().set_input_as_handled()
				_draw_node.queue_redraw()
		else:
			if event.index == stick_touch:
				stick_touch = -1
				knob = Vector2.ZERO
				_set_dir("")
				get_viewport().set_input_as_handled()
			elif held.has(event.index):
				_send(held[event.index], false)
				held.erase(event.index)
				get_viewport().set_input_as_handled()
				_draw_node.queue_redraw()
	elif event is InputEventScreenDrag and event.index == stick_touch:
		_move_stick(event.position)
		get_viewport().set_input_as_handled()


func _move_stick(p: Vector2) -> void:
	var v := p - STICK
	knob = v.limit_length(STICK_R - 6)
	_set_dir(dir_for(v))
	_draw_node.queue_redraw()


func _set_dir(d: String) -> void:
	if d == stick_dir:
		return
	if stick_dir != "":
		_send(stick_dir, false)
	stick_dir = d
	if d != "":
		_send(d, true)


## Stav akce (pohyb hrdiny se ptá Input.is_action_pressed) i událost (menu, dialog, boj, minihry).
func _send(action: String, pressed: bool) -> void:
	if pressed:
		Input.action_press(action)
	else:
		Input.action_release(action)
	var e := InputEventAction.new()
	e.action = action
	e.pressed = pressed
	Input.parse_input_event(e)


func _draw_controls() -> void:
	var c := _draw_node
	var font := ThemeDB.fallback_font
	var fill := Color(0, 0, 0, ALPHA)
	var line := Color(1, 1, 1, ALPHA + 0.15)
	var on := Color(1, 0.85, 0.4, 0.6)
	c.draw_circle(STICK, STICK_R, fill)
	c.draw_arc(STICK, STICK_R, 0, TAU, 32, line, 1.0)
	if map_mode:
		c.draw_circle(STICK + knob, 8, line)
	else:
		for d in [[Vector2.UP, "ui_up"], [Vector2.DOWN, "ui_down"], [Vector2.LEFT, "ui_left"], [Vector2.RIGHT, "ui_right"]]:
			var tip: Vector2 = STICK + d[0] * 16
			var side: Vector2 = Vector2(-d[0].y, d[0].x) * 5
			var base: Vector2 = STICK + d[0] * 9
			c.draw_colored_polygon(PackedVector2Array([tip, base + side, base - side]), on if stick_dir == d[1] else line)
	for b in [[OK, "ui_accept", tr("TOUCH_OK")], [BACK, "inventory" if map_mode else "ui_cancel", tr("TOUCH_BAG" if map_mode else "TOUCH_BACK")]]:
		c.draw_circle(b[0], BTN_R, on if b[1] in held.values() else fill)
		c.draw_arc(b[0], BTN_R, 0, TAU, 24, line, 1.0)
		var w := font.get_string_size(b[2], HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
		c.draw_string(font, b[0] + Vector2(-w / 2, 3), b[2], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(1, 1, 1, 0.9))
	if map_mode:
		c.draw_circle(PAUSE, SMALL_R, fill)
		c.draw_rect(Rect2(PAUSE + Vector2(-3, -4), Vector2(2, 8)), line)
		c.draw_rect(Rect2(PAUSE + Vector2(1, -4), Vector2(2, 8)), line)
	elif tabs:
		for t in [[TAB_L, -1.0], [TAB_R, 1.0]]:
			c.draw_circle(t[0], SMALL_R, fill)
			var x: float = t[1]
			c.draw_colored_polygon(PackedVector2Array([t[0] + Vector2(4 * x, 0), t[0] + Vector2(-3 * x, -4), t[0] + Vector2(-3 * x, 4)]), line)
