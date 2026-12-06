class_name Spot
extends Node2D
## Místo na mapě, které po Enteru něco udělá: "bed" (spánek, nový den), "food" (jídlo v jídelně), "meditate" (podložka).
## Postel a podložku kreslí mapa (dlaždice bed_a a mat), místo samo je neviditelné; jídlo má vlastní obrázek.

const LOOKS := {
	"food": ["res://assets/ninja/objects/Noodle.png", Rect2(0, 0, 16, 16)],
}
## Postel i podložka jsou na mapě dvě dlaždice: místo stojí na levé, platí i pravá.
const WIDTH := {"bed": 2, "meditate": 2, "food": 1}

@export_enum("bed", "food", "meditate") var action := "bed"


func _ready() -> void:
	add_to_group("blocker")
	if LOOKS.has(action):
		var tex := AtlasTexture.new()
		tex.atlas = load(LOOKS[action][0])
		tex.region = LOOKS[action][1]
		$Sprite.texture = tex


func cell() -> Vector2i:
	return Vector2i(position / 16)


func covers(c: Vector2i) -> bool:
	return c.y == cell().y and c.x >= cell().x and c.x < cell().x + WIDTH[action]
