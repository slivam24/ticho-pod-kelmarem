class_name Vein
extends Node2D
## Rudná žíla: blokuje pohyb, Enter u ní spustí minihru těžby. Po vytěžení zmizí (obnova po novém načtení mapy).
## Bohaté ložisko (víc oranžové a bílé) dá o 1 rudu víc než chudé (rozhodl Claude 6. 12. 2026, lze změnit).

const RICH_CHANCE := 1.0 / 3.0  ## šance, že žíla je při vstupu do oblasti bohatá (main.load_map)
const NOSE_CHANCE := 2.0 / 3.0  ## se schopností Čich na rudu
const RICH_TEX := preload("res://assets/ninja/objects/OreRich.png")
const POOR_TEX := preload("res://assets/ninja/objects/OrePoor.png")

const SEE_RICH_INT := 1  ## od této Inteligence je bohatá žíla vidět zdálky, jinak až při těžbě (docs: Vlastnosti, Inteligence)

@export var rich := false:
	set(v):
		rich = v
		_paint()
var disguised := false:  ## bohatá žíla vypadá jako chudá, dokud ji hrdina nezačne těžit
	set(v):
		disguised = v
		_paint()


func _ready() -> void:
	add_to_group("blocker")
	_paint()


func _paint() -> void:
	if is_node_ready():
		$Rock.texture = RICH_TEX if rich and not disguised else POOR_TEX


func cell() -> Vector2i:
	return Vector2i(position / 16)
