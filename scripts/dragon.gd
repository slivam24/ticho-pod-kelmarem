class_name DragonPet
extends Node2D
## Drak, spirituální odraz hrdiny (kapitola 2, K2-M4): po vyvolání u podložky chodí za hrdinou a mluví s ním.
## Nic neblokuje a mapu přežije (je dítětem hlavní scény, ne mapy). Užitek v dole (svítí, ukáže bohatou žílu) přijde v K2-M5.

const SPEED := 70.0
const FACING_COL := {Vector2i.DOWN: 0, Vector2i.UP: 1, Vector2i.LEFT: 2, Vector2i.RIGHT: 3}
var target: Node2D
var _sprite := Sprite2D.new()
var _time := 0.0


func _ready() -> void:
	_sprite.texture = load("res://assets/ninja/actors/Dragon/SpriteSheet.png")
	_sprite.hframes = 4
	_sprite.vframes = 4
	_sprite.centered = false
	add_child(_sprite)


func _process(delta: float) -> void:
	if target == null:
		return
	var goal: Vector2 = target.position - Vector2(target.facing) * 14.0
	var d := goal - position
	if d.length() < 2.0:
		return
	position += d.normalized() * minf(d.length(), SPEED * delta)
	_time += delta
	var dir := Vector2i(signi(roundi(d.x)), 0) if absf(d.x) > absf(d.y) else Vector2i(0, signi(roundi(d.y)))
	_sprite.frame_coords = Vector2i(FACING_COL.get(dir, 0), int(_time * 6.0) % 4)
