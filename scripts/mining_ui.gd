extends CanvasLayer
## Obrazovka minihry těžby: ukazatel běhá po liště, Enter = úder. Po 3 úderech vyšle finished.

signal finished

const BAR_W := 200.0

var game: Mining
var time := 0.0
var delay := 0.8  ## pauza po posledním úderu (s), testy ji nastaví na 0

@onready var title: Label = $Title
@onready var near_rect: ColorRect = $Bar/Near
@onready var zone_rect: ColorRect = $Bar/Zone
@onready var pointer_rect: ColorRect = $Bar/Pointer
@onready var result: Label = $Result


func _ready() -> void:
	hide()
	set_process(false)


func start(g: Mining) -> void:
	game = g
	time = 0.0
	result.text = ""
	_refresh()
	show()
	set_process(true)


func _process(dt: float) -> void:
	time += dt
	pointer_rect.position.x = game.pointer(time) * BAR_W - 1


func _unhandled_input(event: InputEvent) -> void:
	if visible and is_processing() and event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		strike_at(game.pointer(time))


func strike_at(pos: float) -> void:
	if game.done():
		return
	var r := game.strike(pos)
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
