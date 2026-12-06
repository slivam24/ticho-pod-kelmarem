extends CanvasLayer
## Obrazovka minihry výroby: hraje CraftGames v reálném čase. play() vrátí přesnost 0 až 1, při Esc −1.

signal finished(accuracy: float)

var game: CraftGames
var kind := ""
var result_time := -1.0
var canvas: Control
var hint: Label
var _arrow := -1
var _focus: Control  ## tlačítko, které mělo fokus před minihrou: Enter v minihře by ho jinak znovu stiskl a hru restartoval


func _ready() -> void:
	add_to_group("modal")
	layer = 7
	var bg := ColorRect.new()
	bg.color = Color(0.08, 0.07, 0.1, 1.0)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	canvas = Control.new()
	canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	canvas.draw.connect(_paint)
	add_child(canvas)
	hint = Label.new()
	hint.position = Vector2(8, 4)
	hint.size = Vector2(304, 30)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 10)
	add_child(hint)
	hide()
	set_process(false)


func play(kind_: String, level: int, narrow := 1.0) -> float:
	kind = kind_
	game = CraftGames.make(kind, level, null, narrow)
	result_time = -1.0
	hint.text = tr("CRAFT_GAME_" + kind)
	_focus = get_viewport().gui_get_focus_owner()
	get_viewport().gui_release_focus()
	show()
	set_process(true)
	return await finished


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	get_viewport().set_input_as_handled()
	if event.is_action_pressed("ui_cancel"):
		_end(-1.0)
		return
	for i in 4:
		if event.is_action_pressed(["ui_up", "ui_right", "ui_down", "ui_left"][i]):
			_arrow = i


func _process(delta: float) -> void:
	if result_time >= 0.0:
		result_time += delta
		if result_time > 1.0:
			_end(game.accuracy())
		canvas.queue_redraw()
		return
	var input := {"held": Input.is_action_pressed("ui_accept"), "pressed": Input.is_action_just_pressed("ui_accept"),
			"arrow": _arrow, "dy": Input.get_axis("ui_up", "ui_down")}
	_arrow = -1
	game.step(delta, input)
	if game.done:
		result_time = 0.0
		hint.text = tr("CRAFT_GAME_RESULT") % roundi(game.accuracy() * 100.0)
	canvas.queue_redraw()


func _end(acc: float) -> void:
	set_process(false)
	hide()
	if is_instance_valid(_focus) and _focus.is_inside_tree():
		_focus.grab_focus()
	_focus = null
	finished.emit(acc)


func _paint() -> void:
	if game == null:
		return
	var c := canvas
	# průběžně: ubíhající čas (pruh) a dosavadní úspěšnost
	var left := clampf(1.0 - game.time / game.total_time(), 0.0, 1.0)
	c.draw_rect(Rect2(20, 158, 280, 4), Color(0.25, 0.23, 0.3))
	c.draw_rect(Rect2(20, 158, 280 * left, 4), Color(0.4, 0.7, 1.0))
	var acc := game.so_far()
	var col := Color(0.5, 1, 0.5) if acc >= 0.7 else (Color(1, 0.85, 0.4) if acc >= 0.4 else Color(1, 0.45, 0.4))
	c.draw_string(ThemeDB.fallback_font, Vector2(20, 174), (tr("CRAFT_GAME_TIME") % maxf(0.0, game.total_time() - game.time)).replace(".", ","), HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.75, 0.75, 0.8))
	c.draw_string(ThemeDB.fallback_font, Vector2(170, 174), tr("CRAFT_GAME_SO_FAR") % roundi(acc * 100.0), HORIZONTAL_ALIGNMENT_RIGHT, 130, 8, col)
	match kind:
		"drum":
			var d: CraftGames.Drum = game
			var t := fmod(game.time, CraftGames.Drum.PULSE_TIME)
			c.draw_arc(Vector2(160, 90), 14, 0, TAU, 32, Color.WHITE, 1.0)
			c.draw_arc(Vector2(160, 90), 14 + 40 * maxf(0.0, 1.0 - t / CraftGames.Drum.CLOSE_AT), 0, TAU, 32, Color(1, 0.7, 0.3), 2.0)
			c.draw_string(ThemeDB.fallback_font, Vector2(130, 150), "%d / 6" % (d.pulse() + 1), HORIZONTAL_ALIGNMENT_CENTER, -1, 10)
		"heat", "tension":
			var v: float = game.heat if kind == "heat" else game.tension
			c.draw_rect(Rect2(140, 30, 40, 120), Color(0.2, 0.2, 0.25))
			if kind == "heat":
				c.draw_rect(Rect2(140, 150 - 120 * (0.55 + game.half_width), 40, 240 * game.half_width), Color(0.3, 0.7, 0.3, 0.7))
			else:
				var cz: float = CraftGames.Tension.CENTERS[mini(game.pull(), 2)]
				c.draw_rect(Rect2(140, 150 - 120 * (cz + game.zone()), 40, 240 * game.zone()), Color(0.3, 0.7, 0.3, 0.7))
			var hit: bool = game.on_target() if kind == "heat" else game.pulling and absf(v - CraftGames.Tension.CENTERS[mini(game.pull(), 2)]) <= game.zone()
			c.draw_rect(Rect2(136, 150 - 120 * v - 2, 48, 4), Color(0.4, 1, 0.4) if hit else Color(1, 0.5, 0.2))
		"ring":
			var shown: bool = game.showing()
			for i in 4:
				var a: int = game.sequence[i] if shown else (game.entered[i] if i < game.entered.size() else -1)
				c.draw_string(ThemeDB.fallback_font, Vector2(90 + i * 40, 100), ["^", ">", "v", "<"][a] if a >= 0 else "_", HORIZONTAL_ALIGNMENT_CENTER, -1, 24)
		_:
			c.draw_polyline(PackedVector2Array(range(0, 300, 6).map(func(x): return Vector2(10 + x, 90 + 30 * sin((game.time + (x - 140) / 50.0) * 1.5 + game.phase)))), Color(0.6, 0.6, 0.7), 1.0)
			c.draw_circle(Vector2(150, 90 + 50 * game.target()), 3.0, Color(0.7, 0.9, 0.6))
			c.draw_circle(Vector2(150, 90 + 50 * game.y), 3.0, Color(0.4, 1, 0.4) if game.on_target() else Color(1, 0.5, 0.2))
