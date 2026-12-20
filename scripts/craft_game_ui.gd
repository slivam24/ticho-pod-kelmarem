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
	for s in SPRITES:
		_sprites[s] = load("res://assets/own/minigames/%s.png" % s)
	for id in ["rat_meat", "copper_brick", "copper_wire"]:
		_icons[id] = ItemData.icon(id)
	layer = 7
	var bg := ColorRect.new()
	bg.color = Color(0.08, 0.07, 0.1, 1.0)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	canvas = Control.new()
	canvas.size = Vector2(320, 180)  # velikost hry, ne okna (s dotykovým ovládáním v pruzích je okno širší)
	canvas.draw.connect(_paint)
	add_child(canvas)
	hint = Label.new()
	hint.position = Vector2(8, 4)
	hint.size = Vector2(304, 30)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 8)
	add_child(hint)
	hide()
	set_process(false)


func play(kind_: String, level: int, narrow := 1.0, inputs_ := {}, output_ := "", out_count_ := 1) -> float:
	kind = CraftGames.BASE.get(kind_, kind_)
	inputs = inputs_
	output = output_
	out_count = out_count_
	_since_press = 1.0
	_stitches.clear()
	_build_row()
	game = CraftGames.make(kind, level, null, narrow, Hero.mod(CraftGames.STAT.get(kind, "obr")))  # vlastnost minihry zvětší okno
	result_time = -1.0
	hint.text = tr("CRAFT_GAME_heat_steak" if output.begins_with("rat_steak") else ("CRAFT_GAME_heat_cook" if _cooking() else "CRAFT_GAME_" + kind_))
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
## (rozhodl uživatel 6. 12. 2026: abstraktní minihra nesouvisela s výrobou). Sprity kreslí tools/own_minigames.gd.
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


## Textury se načítají předem: textura načtená poprvé uprostřed kreslení se vykreslí bílá.
const SPRITES := ["hide_raw", "hide_tanned", "mallet", "flame_1", "flame_2", "crucible", "bellows_open", "bellows_closed",
		"forge", "logs", "plate", "tongs", "cloth_leather", "cloth_rag", "needle", "mandrel"]
var _sprites := {}
var _icons := {}


func _tex(name: String) -> Texture2D:
	return _sprites[name]


func _icon(id: String) -> Texture2D:
	if not _icons.has(id):
		_icons[id] = ItemData.icon(id)
	return _icons[id]


## Vydělávání: kožich napnutý na rámu, Enter = úder paličkou. Kůže se s každým úderem mění ve vyčiněnou.
func _paint_drum(c: Control, font: Font) -> void:
	var d: CraftGames.Drum = game
	var frame := Rect2(132, 84, 56, 36)
	c.draw_texture(_tex("hide_raw"), frame.position)
	c.draw_texture(_tex("hide_tanned"), frame.position, Color(1, 1, 1, float(d.scores.size()) / CraftGames.Drum.PULSES))
	var t := fmod(game.time, CraftGames.Drum.PULSE_TIME)
	var centre := Vector2(160, 102)
	c.draw_arc(centre, 6, 0, TAU, 20, Color(1, 1, 1, 0.8), 1.0)
	c.draw_arc(centre, 6 + 30 * maxf(0.0, 1.0 - t / CraftGames.Drum.CLOSE_AT), 0, TAU, 32, Color(1, 0.7, 0.3), 1.0)
	var down := _since_press < 0.12
	c.draw_set_transform(centre + Vector2(4, -8) if down else centre + Vector2(14, -34), 0.0 if down else -0.5)
	c.draw_texture(_tex("mallet"), Vector2(-4, -2))
	c.draw_set_transform_matrix(Transform2D.IDENTITY)
	if _since_press < 0.3:  # prach z kůže
		var s := _since_press * 50.0
		for k in 4:
			c.draw_rect(Rect2(centre + Vector2([-1, 1, -1, 1][k] * (3 + s), [-1, -1, 1, 1][k] * (2 + s * 0.4)), Vector2(1, 1)), Color(0.9, 0.85, 0.7, 1.0 - _since_press / 0.3))
	c.draw_string(font, Vector2(130, 140), "%d / %d" % [d.pulse() + 1, CraftGames.Drum.PULSES], HORIZONTAL_ALIGNMENT_CENTER, 60, 10)


## Tavení: výheň s kelímkem mědi a měchem (Enter = foukat). Vaření: ohniště s masem na roštu. Vpravo teploměr s pásmem.
func _paint_heat(c: Control) -> void:
	var h: float = game.heat
	var steak := _cooking()
	var held := Input.is_action_pressed("ui_accept")
	var flame := _tex("flame_1" if int(game.time * 8.0) % 2 == 0 else "flame_2")
	if steak:
		c.draw_texture(_tex("logs"), Vector2(144, 128))
		for i in 3:
			var fh := (10.0 + 18.0 * h) * (0.85 + 0.15 * sin(game.time * 11.0 + i * 2.0))
			c.draw_texture_rect(flame, Rect2(150 + i * 7, 130 - fh, 8, fh), false)
		c.draw_line(Vector2(136, 113), Vector2(184, 113), Color(0.35, 0.36, 0.4), 1.0)  # rošt
		c.draw_line(Vector2(136, 116), Vector2(184, 116), Color(0.35, 0.36, 0.4), 1.0)
		var meat := Color(1, 1, 1).lerp(Color(0.75, 0.5, 0.35), clampf(h / 0.55, 0, 1)).lerp(Color(0.2, 0.15, 0.12), clampf((h - 0.7) / 0.3, 0, 1))
		c.draw_texture_rect(_icon(inputs.keys()[0] if not inputs.is_empty() else "rat_meat"), Rect2(152, 100, 16, 16), false, meat)
	else:
		c.draw_texture(_tex("bellows_closed" if held else "bellows_open"), Vector2(104, 110))
		for i in 5:
			var fh := (6.0 + 22.0 * h) * (0.8 + 0.2 * sin(game.time * 13.0 + i * 1.7))
			c.draw_texture_rect(flame, Rect2(140 + i * 8, 118 - fh, 8, fh), false)
		c.draw_texture(_tex("crucible"), Vector2(152, 106))
		c.draw_rect(Rect2(153, 107, 14, 2), _glow(h))  # měď v kelímku
		c.draw_texture(_tex("forge"), Vector2(128, 116))
	# teploměr
	c.draw_rect(Rect2(240, 66, 12, 84), Color(0.2, 0.2, 0.25))
	c.draw_rect(Rect2(240, 150 - 84 * (0.55 + game.half_width), 12, 168 * game.half_width), Color(0.3, 0.7, 0.3, 0.7))
	c.draw_rect(Rect2(236, 150 - 84 * h - 2, 20, 4), Color(0.4, 1, 0.4) if game.on_target() else Color(1, 0.5, 0.2))


## Vaří se na ohništi (steak, houby), ne taví ve výhni.
func _cooking() -> bool:
	return kind == "heat" and output != "copper_brick"


## Barva mědi podle žáru: tmavá, rudá, oranžová, žlutobílá.
static func _glow(h: float) -> Color:
	if h < 0.5:
		return Color(0.35, 0.16, 0.1).lerp(Color(0.85, 0.35, 0.1), h / 0.5)
	return Color(0.85, 0.35, 0.1).lerp(Color(1, 0.95, 0.75), (h - 0.5) / 0.5)


## Tažení: cihla vlevo, drát průvlakem, kleště ho táhnou doprava (Enter držet). Vlevo ukazatel napětí.
func _paint_tension(c: Control) -> void:
	var g: CraftGames.Tension = game
	var copper := Color(0.85, 0.51, 0.23)
	var pull := mini(g.pull(), 2)
	c.draw_texture_rect(_icon("copper_brick"), Rect2(76 + 3 * pull, 88 + 2 * pull, 32 - 6 * pull, 32 - 4 * pull), false)  # cihla ubývá
	c.draw_line(Vector2(100, 104), Vector2(150, 104), copper, 2.0)
	c.draw_texture(_tex("plate"), Vector2(148, 90))
	var stretch := g.tension if g.pulling else 0.0
	var end := 176.0 + 20.0 * g.scores.size() + 36.0 * stretch
	var wobble := roundf(sin(game.time * 70.0) * 1.5 * stretch * stretch)
	var wire := copper.lerp(Color(1, 0.3, 0.2), clampf((stretch - 0.85) / 0.15, 0, 1))
	var tip := Vector2(minf(end, 290), 104 + wobble)
	c.draw_line(Vector2(160, 104), tip, wire, 1.0)
	c.draw_texture(_tex("tongs"), tip - Vector2(6, 7))
	for i in g.scores.size():  # hotové tahy jako svitky drátu
		c.draw_texture(_icon("copper_wire"), Vector2(180 + i * 18, 128), Color(1, 1, 1) if g.scores[i] > 0.0 else Color(0.5, 0.4, 0.4))
	# napětí
	c.draw_rect(Rect2(30, 66, 12, 84), Color(0.2, 0.2, 0.25))
	var cz: float = CraftGames.Tension.CENTERS[pull]
	c.draw_rect(Rect2(30, 150 - 84 * (cz + g.zone()), 12, 168 * g.zone()), Color(0.3, 0.7, 0.3, 0.7))
	var hit := g.pulling and absf(g.tension - cz) <= g.zone()
	c.draw_rect(Rect2(26, 150 - 84 * g.tension - 2, 20, 4), Color(0.4, 1, 0.4) if hit else Color(1, 0.5, 0.2))


## Šití: kus kůže nebo hadru, křídou čára švu, jehla jde po ní a za sebou nechává stehy.
func _paint_stitch(c: Control) -> void:
	var cloth := _tex("cloth_rag" if inputs.has("rag") else "cloth_leather")
	var area := Rect2(16, 58, 288, 96)
	c.draw_texture_rect(cloth, area, true)
	c.draw_rect(area, Color(0.08, 0.1, 0.1), false, 1.0)
	for x in range(0, 284, 4):  # čárkovaná křída
		var gx := 18.0 + x
		c.draw_rect(Rect2(gx, roundf(106 + 30 * sin((game.time + (gx - 150) / 50.0) * 1.5 + game.phase)), 2, 1), Color(1, 1, 1, 0.45))
	var needle := Vector2(150, clampf(106 + 50 * game.y, 60, 152))
	var prev := Vector2.ZERO
	for s in _stitches:
		var p := Vector2(roundf(150 - (game.time - s.t) * 50.0), roundf(clampf(106 + 50 * s.y, 60, 152)))
		if p.x < 18:
			continue
		c.draw_rect(Rect2(p + Vector2(-2, -1), Vector2(4, 1)), Color(0.95, 0.9, 0.75) if s.ok else Color(0.9, 0.35, 0.3))
		prev = p
	if prev != Vector2.ZERO:
		c.draw_line(prev, needle, Color(0.95, 0.9, 0.75, 0.6), 1.0)
	c.draw_rect(Rect2(Vector2(149, roundf(106 + 50 * game.target()) - 1), Vector2(3, 3)), Color(0.7, 0.95, 0.6, 0.8))
	c.draw_texture(_tex("needle"), needle - Vector2(11, 1))  # hrot (pravý horní konec) je bod, kde se šije (uživatel 7. 12. 2026)


## Navíjení: drát se vine na trn, každá správná šipka je jeden závit, špatná ho zkřiví.
func _paint_ring(c: Control, font: Font) -> void:
	var g: CraftGames.Ring = game
	var shown: bool = g.showing()
	c.draw_texture(_tex("mandrel"), Vector2(128, 112))
	for i in g.entered.size():
		var ok: bool = g.entered[i] == g.sequence[i]
		var x := 152.0 + i * 8.0
		c.draw_rect(Rect2(x, 112, 3, 12), Color(0.85, 0.51, 0.23) if ok else Color(0.45, 0.4, 0.35))
		c.draw_rect(Rect2(x, 112, 1, 12), Color(0.95, 0.72, 0.5) if ok else Color(0.55, 0.5, 0.45))
		c.draw_rect(Rect2(x - 1, 111 if ok else 113, 5, 1), Color(0.08, 0.1, 0.1))
	c.draw_texture(_icon("copper_wire"), Vector2(104, 112))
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
			row.add_child(_small_label("»", 12, Color(1, 0.85, 0.4)))
			continue
		var icon := TextureRect.new()
		icon.texture = ItemData.icon("rat_steak_4" if p[0].begins_with("rat_steak") else p[0])  # steak ukázat dobře upečený, ne spálený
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
