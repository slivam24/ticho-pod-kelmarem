extends CanvasLayer
## Obrazovka minihry těžby: ukazatel běhá po liště, Enter = úder. Po 3 úderech vyšle finished.

signal finished

const BAR_W := 200.0
const ORE := preload("res://assets/ninja/objects/OreRich.png")
const PICK := preload("res://assets/ninja/objects/Pickaxe.png")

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
	art.size = Vector2(320, 180)  # velikost hry, ne okna (s dotykovým ovládáním v pruzích je okno širší)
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


## Ložisko z balíčku (dvojnásobná velikost) praská podle ubrané odolnosti. Krumpáč při úderu švihne, zásah odrazí kamínky.
func _paint() -> void:
	if game == null:
		return
	var c := art
	var ore := Rect2(144, 28, 32, 32)
	c.draw_texture_rect(ORE, ore, false)
	var broken := 1.0 - clampf(float(game.resistance) / start_resistance, 0.0, 1.0)
	var cracks := [[Vector2i(8, 2), Vector2i(7, 5), Vector2i(9, 8), Vector2i(8, 12)], [Vector2i(2, 8), Vector2i(5, 9), Vector2i(6, 12)],
			[Vector2i(14, 7), Vector2i(11, 8), Vector2i(11, 12)], [Vector2i(5, 3), Vector2i(4, 6)], [Vector2i(12, 3), Vector2i(10, 5)]]
	for i in roundi(broken * cracks.size()):  # praskliny po pixelech ložiska (2 × 2)
		var pts: Array = cracks[i]
		for k in pts.size() - 1:
			var a: Vector2i = pts[k]
			var b: Vector2i = pts[k + 1]
			for s in maxi(absi(b.x - a.x), absi(b.y - a.y)) + 1:
				var p := Vector2(a).lerp(Vector2(b), s / maxf(1.0, maxi(absi(b.x - a.x), absi(b.y - a.y)))).round()
				c.draw_rect(Rect2(ore.position + p * 2.0, Vector2(2, 2)), Color(0.08, 0.1, 0.1))
	var swing := clampf(since_strike / 0.15, 0.0, 1.0)  # 0 = v kameni, 1 = nahoře
	c.draw_set_transform(Vector2(186, 52), -0.4 - 1.0 * (1.0 - swing) + 0.3, Vector2(2, 2))
	c.draw_texture(PICK, Vector2(-6, -12))
	c.draw_set_transform_matrix(Transform2D.IDENTITY)
	if since_strike < 0.35 and last != "":
		var n: int = {"hit": 5, "near": 3, "miss": 1}[last]
		for k in n:
			var dir := Vector2(1, 0).rotated(-PI * (0.15 + 0.7 * k / maxf(1.0, n - 1)))
			c.draw_rect(Rect2(Vector2(172, 40) + dir * (4 + since_strike * 60.0), Vector2(2, 2)), Color(0.85, 0.55, 0.3, 1.0 - since_strike / 0.35))
