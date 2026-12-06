class_name Pickup
extends Node2D
## Věc k nalezení pro úkol: leží na mapě, jen dokud je úkol aktivní a věc nenalezená. Obrázek podle ItemData.

@export var item := ""
@export var quest_id := ""
@export var event := ""  ## událost pro Quests.report


func _ready() -> void:
	add_to_group("blocker")
	$Sprite.texture = ItemData.icon(item)


func cell() -> Vector2i:
	return Vector2i(position / 16)
