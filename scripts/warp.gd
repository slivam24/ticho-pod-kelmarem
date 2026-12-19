class_name Warp
extends Node2D
## Přechod na jinou mapu: když hráč vstoupí na dlaždici tohoto uzlu.

@export_file("*.tscn") var target_map: String
@export var target_cell: Vector2i
@export var min_mining_level := 1  ## stráž pustí dál až od této úrovně těžby
@export var needs_quest := ""  ## průchod je volný, až když je tento úkol hotový (kout goblina)
@export var open_quest := ""  ## průchod je volný, až když je tento úkol přijatý (zakázaná část lesa, K2-M7)
@export var evening_only := false  ## dílna: první den zavřená (kromě úvodní prohlídky), od dne 2 otevřená celý den (uživatel 7. 12. 2026)


func cell() -> Vector2i:
	return Vector2i(position / 16)
