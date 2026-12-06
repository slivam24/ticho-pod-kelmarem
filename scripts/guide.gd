class_name Guide
extends Node2D
## Průvodce úvodní prohlídky (Jirka): jde napřed k cíli, na hráče počká a nad hlavou má šipku.
## Cíl dodává goal_fn (Intro.guide_goal): [dlaždice, přechod]. Na přechodu zmizí, na další mapě se objeví u hráče.

const SHEET := "res://assets/ninja/actors/Boy/SpriteSheet.png"
const STEP_TIME := 0.18
const LEAD := 3  ## dál než tolik dlaždic od hráče nejde, čeká

var player: Node
var goal_fn: Callable
var moving := false
var step := 0
var t := 0.0
var sprite := Sprite2D.new()
var arrow := Polygon2D.new()


func _ready() -> void:
	add_to_group("blocker")
	sprite.texture = load(SHEET)
	sprite.hframes = 4
	sprite.vframes = 7
	sprite.centered = false
	add_child(sprite)
	arrow.polygon = PackedVector2Array([Vector2(3, -9), Vector2(13, -9), Vector2(8, -3)])
	arrow.color = Color(1.0, 0.85, 0.2)
	add_child(arrow)


func cell() -> Vector2i:
	return Vector2i(position / 16)


func place(c: Vector2i) -> void:
	position = Vector2(c * 16)


func _process(delta: float) -> void:
	t += delta
	arrow.position.y = -3.0 * absf(sin(t * 4.0))
	if not get_node("/root/Day").tour():
		queue_free()
		return
	if moving or player.busy or not visible:
		return
	var g: Array = goal_fn.call()
	if g.is_empty():
		return
	var goal: Vector2i = g[0]
	if cell() == goal:
		if g[1]:  # přechod: odejde na další mapu
			hide()
			remove_from_group("blocker")
		else:
			_face(player.cell - cell())
		return
	if _dist(cell(), player.cell) > LEAD:
		_face(player.cell - cell())
		return
	var path := _path(goal)
	if path.size() >= 2 and path[1] != player.cell:
		_walk(path[1])


func _walk(next: Vector2i) -> void:
	moving = true
	_face(next - cell())
	step += 1
	sprite.frame_coords.y = 1 if step % 2 else 3
	var tw := create_tween()
	tw.tween_property(self, "position", Vector2(next * 16), STEP_TIME)
	await tw.finished
	sprite.frame_coords.y = 0
	moving = false


func _face(d: Vector2i) -> void:
	var dir := Vector2i(signi(d.x), 0) if absi(d.x) >= absi(d.y) else Vector2i(0, signi(d.y))
	sprite.frame_coords.x = Npc.FACING_COL.get(dir, 0)


func _dist(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)


## Cesta po mapě bez pevných dlaždic a postav (hráč a průvodce se nepočítají).
func _path(goal: Vector2i) -> Array[Vector2i]:
	var grid := AStarGrid2D.new()
	grid.region = player.map.get_used_rect()
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	grid.update()
	for y in range(grid.region.position.y, grid.region.end.y):
		for x in range(grid.region.position.x, grid.region.end.x):
			if player.solid_at(Vector2i(x, y)):
				grid.set_point_solid(Vector2i(x, y))
	for b in get_tree().get_nodes_in_group("blocker"):
		if b != self and grid.is_in_boundsv(b.cell()) and b.cell() != goal:
			grid.set_point_solid(b.cell())
	if not grid.is_in_boundsv(cell()) or not grid.is_in_boundsv(goal):
		return []
	return grid.get_id_path(cell(), goal)
