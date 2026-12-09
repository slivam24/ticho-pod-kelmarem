extends SceneTree
## Vypíše složku s uloženými stavy robota (pro tests/bot_parallel.sh).


func _initialize() -> void:
	print(ProjectSettings.globalize_path("user://bot"))
	quit()
