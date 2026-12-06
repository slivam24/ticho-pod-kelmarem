class_name ShamanSpot
extends Node2D
## Místo šamanské stopy (Š1 až Š5): Šeptající žíla (whisper), Hřmotný kámen (thunder), Tichý kámen (silent).
## Na mapě je, jen dokud běží některý z úkolů v quests (ne splněný). Logiku řeší main.

@export_enum("whisper", "thunder", "silent") var kind := "whisper"
@export var quests: PackedStringArray


func _ready() -> void:
	add_to_group("blocker")
	var tex := {"whisper": "res://assets/own/whisper_shard.png", "thunder": "res://assets/own/thunder_crystal.png",
		"silent": "res://assets/own/silent_stone.png"}
	$Sprite.texture = load(tex[kind])
	set_process(kind == "thunder")


## Hřmotný kámen (krystal) pomalu pulzuje, aby byl v dole vidět.
func _process(_delta: float) -> void:
	$Sprite.modulate = Color(1, 1, 1).lerp(Color(1.5, 1.5, 1.8), 0.5 + 0.5 * sin(Time.get_ticks_msec() / 300.0))


func cell() -> Vector2i:
	return Vector2i(position / 16)
