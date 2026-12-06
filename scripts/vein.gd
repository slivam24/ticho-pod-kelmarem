class_name Vein
extends Node2D
## Rudná žíla: blokuje pohyb, Enter u ní spustí minihru těžby. Po vytěžení zmizí (obnova po novém načtení mapy).
## Bohaté ložisko (víc oranžové a bílé) dá o 1 rudu víc než chudé (rozhodl Claude 6. 12. 2026, lze změnit).

const RICH_CHANCE := 1.0 / 3.0  ## šance, že žíla je při vstupu do oblasti bohatá (main.load_map)
const RICH_TEX := preload("res://assets/ninja/objects/OreRich.png")
const POOR_TEX := preload("res://assets/ninja/objects/OrePoor.png")

@export var rich := false:
	set(v):
		rich = v
		if is_node_ready():
			$Rock.texture = RICH_TEX if rich else POOR_TEX


func _ready() -> void:
	add_to_group("blocker")
	$Rock.texture = RICH_TEX if rich else POOR_TEX


func cell() -> Vector2i:
	return Vector2i(position / 16)
