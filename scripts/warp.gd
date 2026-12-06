class_name Warp
extends Node2D
## Přechod na jinou mapu: když hráč vstoupí na dlaždici tohoto uzlu.

@export_file("*.tscn") var target_map: String
@export var target_cell: Vector2i
@export var min_mining_level := 1  ## stráž pustí dál až od této úrovně těžby
@export var needs_quest := ""  ## průchod je volný, až když je tento úkol hotový (kout goblina)
@export var evening_only := false  ## dílna: otevřeno jen večer po odevzdání normy (a při úvodní prohlídce dne 1)


func cell() -> Vector2i:
	return Vector2i(position / 16)
