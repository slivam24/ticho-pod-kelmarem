extends CanvasLayer
## Dotykové ovládání (tablet, telefon): dotyky převádí na stejné akce jako klávesnice a gamepad, hra jinak nic neví.
## Na mapě páčka, OK, Batoh a Pauza. Jinde (menu, dialog, boj, minihry) místo páčky šipky, Batoh je Zpět a po stranách ◀ ▶ záložky.
## Klepnutí kamkoli jinam je OK (rozhovor, minihra, věc před hrdinou). V nabídce se klepne přímo na položku, prázdné místo
## nic nepotvrdí, ať rychlé odklepávání rozhovoru nevybere volbu nebo nekoupí zboží (uživatel a Claude 26. 12. 2026).
## Ukáže se jen na dotykovém zařízení. Schová se, když hráč použije gamepad nebo klávesnici, dotyk ho vždy vrátí.
## Připojený gamepad sám nestačí: Android jako gamepad hlásí i vestavěná zařízení (čtečka otisků), uživatel 26. 12. 2026.

const DEAD := 5.0
const MARGIN_MIN := 30.0  ## od takového volného pruhu kolem hry jde ovládání mimo hru
const STICK_MAX := 28.0
const BTN_MAX := 19.0
const SMALL_MAX := 13.0
const ALPHA := 0.45
const DEVICE_KEYS := [KEY_BACK, KEY_VOLUMEUP, KEY_VOLUMEDOWN, KEY_VOLUMEMUTE, KEY_NONE, KEY_UNKNOWN]  ## tlačítka tabletu a telefonu, ne klávesnice

## Rozložení (souřadnice hry 320 × 180, pruhy kolem hry jsou záporné nebo za okrajem); nastaví layout().
var STICK := Vector2(36, 146)  ## střed páčky / šipek
var STICK_R := STICK_MAX
var STICK_ZONE := STICK_MAX + 10  ## dotyk do této vzdálenosti od středu ovládá páčku
var BTN_R := BTN_MAX
var SMALL_R := SMALL_MAX
var OK := Vector2(297, 138)
var BACK := Vector2(257, 158)
var PAUSE := Vector2(304, 36)  ## pod zlaťáky v HUD
var TAB_L := Vector2(14, 90)
var TAB_R := Vector2(306, 90)
var outside := false  ## ovládání je v pruzích mimo hru
var bars := Vector2.ZERO  ## půlka volného místa kolem hry (o tolik kamera vidí na každou stranu víc)
var shift := Vector2.ZERO  ## posun hry v okně, když jsou pruhy (všechny CanvasLayer mají tento offset): na šířku doprostřed, na výšku nahoru
var _size := Vector2i.ZERO  ## velikost okna při posledním layout() (signál size_changed nechodí vždy)

var main: Node
var map_mode := true  ## páčka a Batoh, jinak šipky a Zpět
var battle := false  ## boj: přes hru jdou OK a Zpět nahoru, dole vpravo je nabídka příkazů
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
	for i in 6:
		var block := Control.new()  # pohltí myš, kterou prohlížeč z dotyku napodobí, ať neklikne na menu pod tlačítkem
		block.mouse_filter = Control.MOUSE_FILTER_STOP
		add_child(block)
	visibility_changed.connect(_release_all)
	visibility_changed.connect(layout)
	visible = DisplayServer.is_touchscreen_available()


## Na displeji jiného poměru než 16:9 zbydou kolem hry pruhy. Když jsou dost široké,
## ovládání jde do nich (telefon: páčka vlevo, tlačítka vpravo; tablet 4:3: vše pod hrou), jinak přes hru.
## Godot do pruhů nekreslí, proto se okno roztáhne (aspect expand), vrstvy rozhraní se posunou o shift
## a pruhy začerní _draw_controls. Kameru posune a její meze rozšíří main.fit_camera.
func layout() -> void:
	if not is_inside_tree():
		return
	var root := get_tree().root
	_size = root.size
	var asp := float(root.size.x) / maxi(root.size.y, 1)
	var m := Vector2(maxf(0, 180 * asp - 320), maxf(0, 320 / asp - 180)) / 2  # o kolik se hra roztáhne na poměr displeje (zbytek do celého násobku dorovná Godot černě)
	outside = visible and (m.x >= MARGIN_MIN or m.y >= MARGIN_MIN)
	m = m.floor()  # celé body, ať pixely sedí
	bars = m if outside else Vector2.ZERO
	shift = Vector2(bars.x, 0)  # tablet 4:3: hra nahoře, celé volné místo pod ní je pro ovládání
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND if outside else Window.CONTENT_SCALE_ASPECT_KEEP
	for l in root.find_children("*", "CanvasLayer", true, false):
		l.offset = shift
	main.fit_camera()
	_place()
	main.dialog.set_top(visible and not outside)


## Místa a velikosti prvků podle pruhů a režimu. V úzkém pruhu telefonu páčka na mapě přesahuje do hry, ať je dost velká;
## šipky v menu a tlačítka se drží v pruhu, ať nezakryjí text.
func _place() -> void:
	STICK_R = STICK_MAX
	BTN_R = BTN_MAX
	SMALL_R = SMALL_MAX
	if bars.x > 0:
		var lx := -bars.x / 2
		var rx := 320 + bars.x / 2
		if not map_mode:
			STICK_R = minf(STICK_MAX, bars.x / 2 - 1)
		BTN_R = minf(BTN_MAX, bars.x / 2 - 1)
		SMALL_R = minf(SMALL_MAX, bars.x / 2 - 1)
		STICK = Vector2(maxf(lx, STICK_R + 1 - bars.x), 140)
		TAB_L = Vector2(lx, 62)
		PAUSE = Vector2(rx, 20)
		TAB_R = Vector2(rx, 62)
		OK = Vector2(rx, 112)
		BACK = Vector2(rx, 156)
	elif bars.y > 0:
		var y := 180 + bars.y
		STICK = Vector2(36, y)
		TAB_L = Vector2(120, y)
		PAUSE = Vector2(160, y)
		TAB_R = Vector2(200, y)
		OK = Vector2(296, y)
		BACK = Vector2(252, y)
	else:
		STICK = Vector2(36, 146)
		OK = Vector2(297, 138)
		BACK = Vector2(257, 158)
		PAUSE = Vector2(304, 36)
		TAB_L = Vector2(14, 90)
		TAB_R = Vector2(306, 90)
		if battle:
			OK = Vector2(297, 49)
			BACK = Vector2(257, 49)
	STICK_ZONE = STICK_R + 10
	var spots := [[STICK, STICK_ZONE], [OK, BTN_R], [BACK, BTN_R], [PAUSE, SMALL_R], [TAB_L, SMALL_R], [TAB_R, SMALL_R]]
	for i in 6:
		get_child(i + 1).position = spots[i][0] - Vector2(spots[i][1], spots[i][1])
		get_child(i + 1).size = Vector2(spots[i][1], spots[i][1]) * 2
	_draw_node.queue_redraw()


func _ready() -> void:
	get_tree().node_added.connect(func(n): if n is CanvasLayer: n.offset = shift)  # vrstvy vzniklé později (boj, minihry)


func _process(_delta: float) -> void:
	if get_tree().root.size != _size:  # start, otočení displeje, změna okna
		layout()
	var m: bool = not main.player.blocked()
	var tb: bool = [main.inventory_ui, main.character, main.stats_ui, main.quest_log, main.dialog_log, main.help_book].any(func(s): return s.visible)
	if m != map_mode or tb != tabs or main.battle_ui.visible != battle:
		map_mode = m
		battle = main.battle_ui.visible
		tabs = tb
		_place()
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


## Schované ovládání už puštění prstu nedostane, proto se vše držené pustí hned.
func _release_all() -> void:
	stick_touch = -1
	knob = Vector2.ZERO
	_set_dir("")
	for act in held.values():
		_send(act, false)
	held.clear()


## Systémové Zpět Androidu (tlačítko nebo gesto): jako Esc, na mapě otevře pauzu. Hru neukončí (quit_on_go_back).
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_send("ui_cancel", true)
		_send("ui_cancel", false)


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.keycode in DEVICE_KEYS \
			or event is InputEventJoypadButton and event.pressed or event is InputEventJoypadMotion and absf(event.axis_value) > 0.5:
		visible = false
	if not visible:
		if event is InputEventScreenTouch and event.pressed:
			visible = true  # tenhle dotyk ovládání jen ukáže
		return
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		event = event.duplicate()
		event.position -= shift  # z okna do souřadnic vrstvy
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.distance_to(STICK) <= STICK_ZONE and stick_touch == -1:
				stick_touch = event.index
				_move_stick(event.position)
				get_viewport().set_input_as_handled()
				return
			var act := button_at(event.position)
			if act == "" and not get_viewport().gui_get_focus_owner() is BaseButton:
				act = "ui_accept"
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
	if outside:  # pruhy kolem hry: kamera tam ukazuje kus mapy navíc a pozadí menu přesahuje
		if bars.x > 0:
			c.draw_rect(Rect2(-bars.x - 1, -1, bars.x + 1, 182 + bars.y * 2), Color.BLACK)
			c.draw_rect(Rect2(320, -1, bars.x + 1, 182 + bars.y * 2), Color.BLACK)
		if bars.y > 0:
			c.draw_rect(Rect2(-1, 180, 322, bars.y * 2 + 1), Color.BLACK)
	c.draw_circle(STICK, STICK_R, fill)
	c.draw_arc(STICK, STICK_R, 0, TAU, 32, line, 1.0)
	if map_mode:
		c.draw_circle(STICK + knob, STICK_R * 0.36, line)
	else:
		for d in [[Vector2.UP, "ui_up"], [Vector2.DOWN, "ui_down"], [Vector2.LEFT, "ui_left"], [Vector2.RIGHT, "ui_right"]]:
			var tip: Vector2 = STICK + d[0] * STICK_R * 0.72
			var side: Vector2 = Vector2(-d[0].y, d[0].x) * 5
			var base: Vector2 = STICK + d[0] * STICK_R * 0.4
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
