extends CanvasLayer
## Obrazovka minihry těžby: ukazatel běhá po liště, Enter = úder. Po 3 úderech vyšle finished.

signal finished

const BAR_W := 200.0

var game: Mining
var time := 0.0
var delay := 0.8  ## pauza po posledním úderu (s), testy ji nastaví na 0
var start_resistance := 1
var since_strike := 1.0  ## čas od posledního úderu (švih krumpáče, odletující kamínky)
var last := ""  ## výsledek posledního úderu: hit, near, miss
var art: Control  ## ložisko s praskáním nad lištou (rozhodl uživatel 6. 12. 2026: minihra má být vidět jako těžba)

@onready var title: Label = $Title
@onready var near_rect: ColorRect = $Bar/Near
@onready var zone_rect: ColorRect = $Bar/Zone
@onready var pointer_rect: ColorRect = $Bar/Pointer
@onready var result: Label = $Result


func _ready() -> void:
	art = Control.new()
	art.set_anchors_preset(Control.PRESET_FULL_RECT)
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.draw.connect(_paint)
	add_child(art)
	hide()
	set_process(false)


func start(g: Mining) -> void:
	game = g
	time = 0.0
	start_resistance = maxi(1, g.resistance)
	since_strike = 1.0
	last = ""
	result.text = ""
	_refresh()
	show()
	set_process(true)


func _process(dt: float) -> void:
	time += dt
	since_strike += dt
	pointer_rect.position.x = game.pointer(time) * BAR_W - 1
	art.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if visible and is_processing() and event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		strike_at(game.pointer(time))


func strike_at(pos: float) -> void:
	if game.done():
		return
	var r := game.strike(pos)
	last = r
	since_strike = 0.0
	art.queue_redraw()
	Sound.sfx("strike")
	result.text = tr("MINE_" + r.to_upper()) % game.reduction(r)
	if not game.done():
		time = 0.0  # další úder začíná zase zleva
		_refresh()
		return
	set_process(false)
	await get_tree().create_timer(delay).timeout
	hide()
	finished.emit()


func _refresh() -> void:
	title.text = tr("MINE_TITLE") % [game.resistance, game.results.size() + 1]
	zone_rect.position.x = (game.center - game.zone / 2) * BAR_W
	zone_rect.size.x = game.zone * BAR_W
	near_rect.position.x = (game.center - game.zone) * BAR_W
	near_rect.size.x = game.zone * 2 * BAR_W
	pointer_rect.position.x = -1


## Ložisko: kámen s měděnými krystaly, praská podle ubrané odolnosti. Krumpáč při úderu švihne, zásah odrazí kamínky.
func _paint() -> void:
	if game == null:
		return
	var c := art
	var centre := Vector2(160, 44)
	var rock := Color(0.42, 0.4, 0.42)
	c.draw_colored_polygon(PackedVector2Array([centre + Vector2(-22, 12), centre + Vector2(-18, -6), centre + Vector2(-6, -14),
			centre + Vector2(10, -12), centre + Vector2(22, -2), centre + Vector2(20, 12)]), rock)
	c.draw_colored_polygon(PackedVector2Array([centre + Vector2(-18, -6), centre + Vector2(-6, -14), centre + Vector2(10, -12), centre + Vector2(0, -6)]), rock.lightened(0.15))
	for p in [Vector2(-10, 0), Vector2(6, -6), Vector2(12, 6), Vector2(-2, 8)]:  # měď
		c.draw_rect(Rect2(centre + p, Vector2(4, 3)), Color(0.9, 0.55, 0.25))
		c.draw_rect(Rect2(centre + p, Vector2(2, 1)), Color(1, 0.8, 0.5))
	var broken := 1.0 - clampf(float(game.resistance) / start_resistance, 0.0, 1.0)
	var cracks := [[Vector2(0, -12), Vector2(-3, -4), Vector2(2, 2), Vector2(-1, 10)], [Vector2(-16, -2), Vector2(-8, 2), Vector2(-4, 8)],
			[Vector2(18, 0), Vector2(10, 2), Vector2(8, 10)], [Vector2(-6, -12), Vector2(-10, -2)], [Vector2(12, -10), Vector2(6, -2)]]
	for i in roundi(broken * cracks.size()):
		var line := PackedVector2Array()
		for p in cracks[i]:
			line.append(centre + p)
		c.draw_polyline(line, Color(0.15, 0.13, 0.15), 1.0)
	var swing := clampf(since_strike / 0.15, 0.0, 1.0)  # 0 = v kameni, 1 = nahoře
	var pivot := centre + Vector2(38, 4)
	var head := pivot + Vector2(-24, -4).rotated(-0.9 * swing)
	c.draw_line(pivot, head, Color(0.55, 0.38, 0.22), 2.0)
	c.draw_line(head + Vector2(-2, -5).rotated(-0.9 * swing), head + Vector2(2, 5).rotated(-0.9 * swing), Color(0.7, 0.7, 0.75), 2.0)
	if since_strike < 0.35 and last != "":
		var n: int = {"hit": 5, "near": 3, "miss": 1}[last]
		for k in n:
			var dir := Vector2(1, 0).rotated(-PI * (0.15 + 0.7 * k / maxf(1.0, n - 1)))
			c.draw_rect(Rect2(centre + Vector2(14, -4) + dir * (4 + since_strike * 60.0), Vector2(2, 2)), Color(0.85, 0.55, 0.3, 1.0 - since_strike / 0.35))
