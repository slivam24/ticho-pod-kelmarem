class_name Pickup
extends Node2D
## Věc k nalezení pro úkol: leží na mapě, jen dokud je úkol aktivní a věc nenalezená. Obrázek podle ItemData.

@export var item := ""
@export var quest_id := ""
@export var event := ""  ## událost pro Quests.report
@export var blocks := true  ## sběrné houby se dají obejít i přejít


func _ready() -> void:
	if blocks:
		add_to_group("blocker")
	$Sprite.texture = ItemData.icon(item)


func cell() -> Vector2i:
	return Vector2i(position / 16)
