extends CanvasLayer
## Obrazovka minihry výroby: hraje CraftGames v reálném čase. play() vrátí přesnost 0 až 1, při Esc −1.

signal finished(accuracy: float)

var game: CraftGames
var kind := ""
var result_time := -1.0
var canvas: Control
var hint: Label
var _arrow := -1
var inputs := {}  ## suroviny receptu (id: počet), pro řádek s ikonami a scénku
var output := ""  ## výrobek (id předmětu)
var out_count := 1
var row: HBoxContainer  ## ikony suroviny → výrobek
var _since_press := 1.0  ## čas od posledního stisku Enter (úder paličkou)
var _stitches: Array = []  ## stehy za jehlou: {t, y, ok}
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


func play(kind_: String, level: int, narrow := 1.0, inputs_ := {}, output_ := "", out_count_ := 1) -> float:
	kind = kind_
	inputs = inputs_
	output = output_
	out_count = out_count_
	_since_press = 1.0
	_stitches.clear()
	_build_row()
	game = CraftGames.make(kind, level, null, narrow)
	result_time = -1.0
	hint.text = tr("CRAFT_GAME_heat_steak" if output.begins_with("rat_steak") else "CRAFT_GAME_" + kind)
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
	_since_press = 0.0 if input.pressed else _since_press + delta
	if kind == "stitch" and (_stitches.is_empty() or game.time - _stitches.back().t >= 0.12):
		_stitches.append({"t": game.time, "y": game.y, "ok": game.on_target()})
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


## Obrázek: co se vyrábí (suroviny → výrobek) a scénka, na které je vidět, co hráč právě dělá
## (rozhodl uživatel 6. 12. 2026: abstraktní minihra nesouvisela s výrobou). Kreslí se v kódu, bez cizích assetů.
func _paint() -> void:
	if game == null:
		return
	var c := canvas
	var font := ThemeDB.fallback_font
	# průběžně: ubíhající čas (pruh) a dosavadní úspěšnost
	var left := clampf(1.0 - game.time / game.total_time(), 0.0, 1.0)
	c.draw_rect(Rect2(20, 158, 280, 4), Color(0.25, 0.23, 0.3))
	c.draw_rect(Rect2(20, 158, 280 * left, 4), Color(0.4, 0.7, 1.0))
	var acc := game.so_far()
	var col := Color(0.5, 1, 0.5) if acc >= 0.7 else (Color(1, 0.85, 0.4) if acc >= 0.4 else Color(1, 0.45, 0.4))
	c.draw_string(font, Vector2(20, 174), (tr("CRAFT_GAME_TIME") % maxf(0.0, game.total_time() - game.time)).replace(".", ","), HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.75, 0.75, 0.8))
	c.draw_string(font, Vector2(170, 174), tr("CRAFT_GAME_SO_FAR") % roundi(acc * 100.0), HORIZONTAL_ALIGNMENT_RIGHT, 130, 8, col)
	match kind:
		"drum": _paint_drum(c, font)
		"heat": _paint_heat(c)
		"tension": _paint_tension(c)
		"ring": _paint_ring(c, font)
		_: _paint_stitch(c)


## Vydělávání: kožich napnutý na rámu, Enter = úder paličkou. Kůže se s každým úderem zesvětlí.
func _paint_drum(c: Control, font: Font) -> void:
	var d: CraftGames.Drum = game
	var wood := Color(0.45, 0.3, 0.18)
	c.draw_rect(Rect2(108, 76, 104, 56), wood, false, 3.0)
	for p in [Vector2(108, 76), Vector2(212, 76), Vector2(108, 132), Vector2(212, 132)]:
		c.draw_rect(Rect2(p - Vector2(3, 3), Vector2(6, 6)), wood.darkened(0.3))
	var done_share := float(d.scores.size()) / CraftGames.Drum.PULSES
	var hide := Color(0.42, 0.36, 0.32).lerp(Color(0.8, 0.62, 0.4), done_share)
	c.draw_rect(Rect2(118, 84, 84, 40), hide)
	for i in 5:  # řemínky z kůže k rámu
		c.draw_line(Vector2(122 + i * 19, 84), Vector2(122 + i * 19, 77), Color(0.7, 0.6, 0.45))
		c.draw_line(Vector2(122 + i * 19, 124), Vector2(122 + i * 19, 131), Color(0.7, 0.6, 0.45))
	var t := fmod(game.time, CraftGames.Drum.PULSE_TIME)
	var centre := Vector2(160, 104)
	c.draw_arc(centre, 9, 0, TAU, 24, Color(1, 1, 1, 0.8), 1.0)
	c.draw_arc(centre, 9 + 36 * maxf(0.0, 1.0 - t / CraftGames.Drum.CLOSE_AT), 0, TAU, 32, Color(1, 0.7, 0.3), 2.0)
	var down := _since_press < 0.12
	var head := Vector2(162, 92 if down else 62)
	c.draw_line(head + Vector2(14, 4), head + Vector2(44, -14 if not down else -6), Color(0.6, 0.42, 0.25), 3.0)
	c.draw_rect(Rect2(head, Vector2(16, 10)), Color(0.55, 0.38, 0.22))
	c.draw_rect(Rect2(head, Vector2(16, 3)), Color(0.68, 0.5, 0.3))
	if _since_press < 0.3:  # prach z kůže
		var s := _since_press * 60.0
		for k in 4:
			c.draw_rect(Rect2(centre + Vector2([-1, 1, -1, 1][k] * (4 + s), [-1, -1, 1, 1][k] * (2 + s * 0.5)), Vector2(2, 2)), Color(0.85, 0.8, 0.65, 1.0 - _since_press / 0.3))
	c.draw_string(font, Vector2(130, 148), "%d / %d" % [d.pulse() + 1, CraftGames.Drum.PULSES], HORIZONTAL_ALIGNMENT_CENTER, 60, 10)


## Tavení: výheň s kelímkem mědi a měchem (Enter = foukat). Vaření: ohniště s masem na roštu. Vpravo teploměr s pásmem.
func _paint_heat(c: Control) -> void:
	var h: float = game.heat
	var steak := output.begins_with("rat_steak")
	var held := Input.is_action_pressed("ui_accept")
	if steak:
		for i in 3:  # polena
			c.draw_line(Vector2(122 + i * 10, 140), Vector2(178 - i * 10, 128), Color(0.4, 0.26, 0.15), 4.0)
	else:
		c.draw_rect(Rect2(108, 124, 104, 26), Color(0.38, 0.36, 0.38))
		for i in 4:
			c.draw_line(Vector2(108, 130 + i * 6), Vector2(212, 130 + i * 6), Color(0.3, 0.28, 0.3))
		# měch vlevo: při držení stlačený
		var bh := 8.0 if held else 18.0
		c.draw_colored_polygon(PackedVector2Array([Vector2(62, 124 - bh), Vector2(98, 120), Vector2(98, 124), Vector2(62, 124 + bh)]), Color(0.5, 0.34, 0.2))
		c.draw_line(Vector2(98, 122), Vector2(118, 124), Color(0.3, 0.3, 0.32), 3.0)
	for i in 7:  # plameny podle žáru
		var x := 124.0 + i * 12.0
		var top := 124.0 - (6.0 + 34.0 * h) * (0.75 + 0.25 * sin(game.time * 14.0 + i * 1.7))
		c.draw_colored_polygon(PackedVector2Array([Vector2(x - 6, 126), Vector2(x, top), Vector2(x + 6, 126)]), Color(1, 0.45 + 0.3 * h, 0.1, 0.9))
		c.draw_colored_polygon(PackedVector2Array([Vector2(x - 3, 126), Vector2(x, lerpf(126, top, 0.6)), Vector2(x + 3, 126)]), Color(1, 0.9, 0.4, 0.9))
	if steak:
		c.draw_line(Vector2(112, 100), Vector2(208, 100), Color(0.5, 0.5, 0.55), 1.0)
		c.draw_line(Vector2(112, 104), Vector2(208, 104), Color(0.5, 0.5, 0.55), 1.0)
		var meat := Color(0.85, 0.45, 0.5).lerp(Color(0.55, 0.32, 0.18), clampf(h / 0.55, 0, 1)).lerp(Color(0.12, 0.08, 0.06), clampf((h - 0.7) / 0.3, 0, 1))
		c.draw_rect(Rect2(140, 90, 40, 12), meat)
		c.draw_rect(Rect2(144, 92, 10, 3), meat.lightened(0.25))
	else:
		c.draw_rect(Rect2(140, 92, 40, 26), Color(0.22, 0.2, 0.22))
		c.draw_rect(Rect2(144, 92, 32, 8), _glow(h))
	# teploměr
	c.draw_rect(Rect2(240, 66, 12, 84), Color(0.2, 0.2, 0.25))
	c.draw_rect(Rect2(240, 150 - 84 * (0.55 + game.half_width), 12, 168 * game.half_width), Color(0.3, 0.7, 0.3, 0.7))
	c.draw_rect(Rect2(236, 150 - 84 * h - 2, 20, 4), Color(0.4, 1, 0.4) if game.on_target() else Color(1, 0.5, 0.2))


## Barva mědi podle žáru: tmavá, rudá, oranžová, žlutobílá.
static func _glow(h: float) -> Color:
	if h < 0.5:
		return Color(0.35, 0.16, 0.1).lerp(Color(0.85, 0.35, 0.1), h / 0.5)
	return Color(0.85, 0.35, 0.1).lerp(Color(1, 0.95, 0.75), (h - 0.5) / 0.5)


## Tažení: cihla vlevo, drát průvlakem, kleště ho táhnou doprava (Enter držet). Vlevo ukazatel napětí.
func _paint_tension(c: Control) -> void:
	var g: CraftGames.Tension = game
	var copper := Color(0.85, 0.5, 0.25)
	var pull := mini(g.pull(), 2)
	c.draw_rect(Rect2(70, 96 + 3 * pull, 34, 18 - 6 * pull), copper)  # cihla ubývá
	c.draw_rect(Rect2(70, 96 + 3 * pull, 34, 3), copper.lightened(0.3))
	c.draw_line(Vector2(104, 105), Vector2(150, 105), copper, 3.0)
	c.draw_rect(Rect2(150, 78, 10, 52), Color(0.32, 0.32, 0.36))  # průvlak
	c.draw_rect(Rect2(150, 103, 10, 4), Color(0.12, 0.12, 0.14))
	var stretch := g.tension if g.pulling else 0.0
	var end := 172.0 + 24.0 * g.scores.size() + 40.0 * stretch
	var wobble := sin(game.time * 70.0) * 1.5 * stretch * stretch
	var wire := copper.lerp(Color(1, 0.3, 0.2), clampf((stretch - 0.85) / 0.15, 0, 1))
	c.draw_line(Vector2(160, 105), Vector2(minf(end, 296), 105 + wobble), wire, 1.0)
	var tong := Vector2(minf(end, 296), 105 + wobble)
	c.draw_line(tong, tong + Vector2(10, -8), Color(0.55, 0.55, 0.6), 2.0)
	c.draw_line(tong, tong + Vector2(10, 8), Color(0.55, 0.55, 0.6), 2.0)
	for i in g.scores.size():  # hotové tahy
		c.draw_arc(Vector2(190 + i * 16, 138), 5, 0, TAU, 12, copper if g.scores[i] > 0.0 else Color(0.5, 0.3, 0.25), 1.0)
	# napětí
	c.draw_rect(Rect2(30, 66, 12, 84), Color(0.2, 0.2, 0.25))
	var cz: float = CraftGames.Tension.CENTERS[pull]
	c.draw_rect(Rect2(30, 150 - 84 * (cz + g.zone()), 12, 168 * g.zone()), Color(0.3, 0.7, 0.3, 0.7))
	var hit := g.pulling and absf(g.tension - cz) <= g.zone()
	c.draw_rect(Rect2(26, 150 - 84 * g.tension - 2, 20, 4), Color(0.4, 1, 0.4) if hit else Color(1, 0.5, 0.2))


## Šití: kus kůže nebo hadru, křídou čára švu, jehla jde po ní a za sebou nechává stehy.
func _paint_stitch(c: Control) -> void:
	var cloth := Color(0.45, 0.47, 0.55) if inputs.has("rag") else Color(0.55, 0.36, 0.22)
	c.draw_rect(Rect2(16, 62, 288, 88), cloth)
	c.draw_rect(Rect2(16, 62, 288, 88), cloth.darkened(0.3), false, 2.0)
	var guide := PackedVector2Array()
	for x in range(0, 280, 3):
		guide.append(Vector2(20 + x, 106 + 30 * sin((game.time + (20 + x - 150) / 50.0) * 1.5 + game.phase)))
	for i in range(0, guide.size() - 1, 2):  # čárkovaná křída
		c.draw_line(guide[i], guide[i + 1], Color(1, 1, 1, 0.35), 1.0)
	var needle := Vector2(150, 106 + 50 * game.y)
	var prev := Vector2.ZERO
	for s in _stitches:
		var p := Vector2(150 - (game.time - s.t) * 50.0, 106 + 50 * s.y)
		if p.x < 18:
			continue
		c.draw_line(p + Vector2(-2, -2), p + Vector2(2, 2), Color(0.95, 0.9, 0.75) if s.ok else Color(0.9, 0.35, 0.3), 1.0)
		prev = p
	if prev != Vector2.ZERO:
		c.draw_line(prev, needle, Color(0.95, 0.9, 0.75, 0.6), 1.0)
	c.draw_line(needle + Vector2(-6, 6), needle + Vector2(6, -6), Color(0.85, 0.85, 0.9), 2.0)
	c.draw_circle(needle + Vector2(5, -5), 1.0, cloth)
	c.draw_circle(Vector2(150, 106 + 50 * game.target()), 2.0, Color(0.7, 0.9, 0.6, 0.8))


## Navíjení: drát se vine na trn, každá správná šipka je jeden závit, špatná ho zkřiví.
func _paint_ring(c: Control, font: Font) -> void:
	var g: CraftGames.Ring = game
	var shown: bool = g.showing()
	c.draw_rect(Rect2(84, 112, 20, 12), Color(0.45, 0.3, 0.18))  # rukojeť
	c.draw_rect(Rect2(104, 115, 120, 6), Color(0.55, 0.55, 0.6))  # trn
	for i in g.entered.size():
		var ok: bool = g.entered[i] == g.sequence[i]
		var x := 130.0 + i * 18.0
		var col := Color(0.85, 0.5, 0.25) if ok else Color(0.45, 0.4, 0.35)
		c.draw_line(Vector2(x, 110), Vector2(x + (0 if ok else 5), 126), col, 3.0)
	for i in 4:
		var a: int = g.sequence[i] if shown else (g.entered[i] if i < g.entered.size() else -1)
		c.draw_string(font, Vector2(98 + i * 32, 96), ["^", ">", "v", "<"][a] if a >= 0 else "_", HORIZONTAL_ALIGNMENT_CENTER, 24, 20)


## Řádek s ikonami nahoře: suroviny × počet → výrobek.
func _build_row() -> void:
	if row == null:
		row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 4)
		add_child(row)
	UiList.clear(row)
	if output == "":
		return
	var parts: Array = []
	for id in inputs:
		parts.append([id, inputs[id]])
	parts.append(["", 0])
	parts.append([output, out_count])
	for p in parts:
		if p[0] == "":
			row.add_child(_small_label("→", 12, Color(1, 0.85, 0.4)))
			continue
		var icon := TextureRect.new()
		icon.texture = ItemData.icon(p[0])
		icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		icon.custom_minimum_size = Vector2(16, 16)
		row.add_child(icon)
		if p[1] > 1:
			row.add_child(_small_label("×%d" % p[1], 8, Color.WHITE))
	row.size = row.get_combined_minimum_size()
	row.position = Vector2(160 - row.size.x / 2, 36)


func _small_label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l
