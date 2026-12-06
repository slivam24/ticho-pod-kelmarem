extends Node2D
## Hráč: pohyb po mřížce o jednu dlaždici, kolize podle custom data "solid" v TileSetu, NPC a nepřátel (skupina "blocker").

signal moved(cell: Vector2i)
signal interact(cell: Vector2i)

const TILE := 16
const STEP_TIME := 0.15
const LOOK := "res://assets/own/hero/%s/SpriteSheet.png"  ## varianty: zaklad, helma, plast, helma_plast

var cell := Vector2i.ZERO
var facing := Vector2i.DOWN:
	set(v):
		facing = v
		_frame(0)
var step := 0  ## střídá nohy při chůzi
var map: TileMapLayer
var deco: TileMapLayer  ## předměty nad podlahou (MapData), pevné podle "solid"
var moving := false
var busy := false  ## true během dialogu: hráč se nehýbe


func _ready() -> void:
	Gear.changed.connect(_look)
	_look()


## Kožená přilba ve slotu Hlava a šamanský plášť jsou na hrdinovi vidět.
func _look() -> void:
	var helmet: bool = Gear.piece(Gear.equipped.get("head", -1)).get("id", "") == "leather_helmet"
	var cloak: bool = not Gear.piece(Gear.equipped.get("cloak", -1)).is_empty()
	var v := ("helma_plast" if cloak else "helma") if helmet else ("plast" if cloak else "zaklad")
	$Sprite.texture = load(LOOK % v)


func place(c: Vector2i) -> void:
	cell = c
	position = Vector2(c * TILE)


func can_walk(c: Vector2i) -> bool:
	for blocker in get_tree().get_nodes_in_group("blocker"):
		if blocker.cell() == c:
			return false
	return not solid_at(c)


## Pevná dlaždice nebo předmět (bez postav). Mimo mapu je všechno pevné.
func solid_at(c: Vector2i) -> bool:
	var data := map.get_cell_tile_data(c)
	var top := deco.get_cell_tile_data(c) if is_instance_valid(deco) else null
	return data == null or data.get_custom_data("solid") or (top != null and top.get_custom_data("solid"))


## Nehýbe se ani při otevřené obrazovce (skupina "modal"), i kdyby ji některý průběh zapomněl hlídat přes busy.
func blocked() -> bool:
	return busy or (is_inside_tree() and get_tree().get_nodes_in_group("modal").any(func(n): return n.visible))


func _unhandled_input(event: InputEvent) -> void:
	if not blocked() and not moving and event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		interact.emit(cell + facing)


func _process(_delta: float) -> void:
	if moving or blocked():
		return
	var dir := Vector2i.ZERO
	if Input.is_action_pressed("ui_up"):
		dir = Vector2i.UP
	elif Input.is_action_pressed("ui_down"):
		dir = Vector2i.DOWN
	elif Input.is_action_pressed("ui_left"):
		dir = Vector2i.LEFT
	elif Input.is_action_pressed("ui_right"):
		dir = Vector2i.RIGHT
	if dir == Vector2i.ZERO:
		return
	facing = dir
	if not can_walk(cell + dir):
		return
	moving = true
	cell += dir
	step += 1
	_frame(1 if step % 2 else 3)  # řádky 1 a 3 = kroky
	var tween := create_tween()
	tween.tween_property(self, "position", Vector2(cell * TILE), STEP_TIME)
	await tween.finished
	moving = false
	_frame(0)
	moved.emit(cell)


## Snímek spritesheetu: sloupec podle směru pohledu, řádek = fáze chůze (0 stojí).
func _frame(row: int) -> void:
	if has_node("Sprite"):
		$Sprite.frame_coords = Vector2i(Npc.FACING_COL.get(facing, 0), row)
