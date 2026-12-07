class_name Glow
extends Node2D
## Žlutá záře kolem věci, se kterou jde něco udělat (zadal uživatel 7. 12. 2026): pulzující rámeček přes její dlaždice.
## Přidává ji main.load_map k pracovištím, posteli, jídlu, podložce, ložiskům, nálezům a stopám šamana.

const COLOR := Color("ffd84a")
const SPEED := 2.6  ## rychlost pulzu

var size := Vector2(16, 16)
var t := 0.0


static func around(node: Node2D, cells := Vector2i.ONE) -> Glow:
	var g := Glow.new()
	g.size = Vector2(cells * 16)
	g.name = "Glow"
	node.add_child(g)
	return g


func _process(delta: float) -> void:
	t += delta
	queue_redraw()


func _draw() -> void:
	var a := 0.7 + 0.3 * sin(t * SPEED)
	var r := Rect2(Vector2.ZERO, size)
	for i in 3:  # vnější vrstvy slabší: měkký okraj
		var c := COLOR
		c.a = a * [1.0, 0.55, 0.25][i]
		draw_rect(r.grow(0.5 + i), c, false, 1.0)
