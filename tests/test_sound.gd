extends SceneTree
## Test hudby a zvuků (bez okna): godot --headless --path . -s res://tests/test_sound.gd

var failed := false


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


func _initialize() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var sound = root.get_node("Sound")
	for f in DirAccess.get_files_at("res://assets/ninja/audio/sfx"):
		if f.ends_with(".wav"):
			check(load("res://assets/ninja/audio/sfx/" + f) is AudioStream, "zvuk " + f)
	check(sound.current == "prison", "ve věznici hraje " + sound.current)
	for f in DirAccess.get_files_at("res://assets/own/sfx"):
		if f.ends_with(".wav"):
			check(load("res://assets/own/sfx/" + f) is AudioStream, "vlastní zvuk " + f)
	main._on_player_moved(Vector2i(24, 18))
	check(sound.last_sfx == "locked", "ráno zavřená dílna: zvuk zamčeno")
	main._on_player_moved(Vector2i(6, 18))
	check(sound.last_sfx == "door", "dveře do ubikace: zvuk dveří")
	await process_frame
	main.dialog.start("NPC_GUARD", PackedStringArray(["GUARD_1"]))
	check(sound.last_sfx == "talk", "oslovení postavy pípne")
	main.dialog.hide()
	main.load_map("res://scenes/maps/mine.tscn", Vector2i(23, 26))
	check(sound.current == "mine", "v dolech hraje " + sound.current)
	main.load_map("res://scenes/maps/dungeon.tscn", Vector2i(2, 13))
	check(sound.current == "dungeon", "v dungeonu hraje " + sound.current)
	check(sound._music.playing and sound._music.stream.loop, "hudba hraje dokola")
	main.battle_ui.delay = 0.0
	main.Fight.start_battle(main, "rat")
	check(sound.current == "battle", "v boji hraje " + sound.current)
	var guard := 0
	while main.player.busy and guard < 300:
		guard += 1
		if main.battle_ui.visible and main.battle_ui.menu.get_child_count() > 0:
			main.battle_ui.flee()  # útěk se nemusí povést
		await process_frame
	check(sound.current == "dungeon", "po boji zase hudba mapy: " + sound.current)
	root.get_node("Hero").add_xp(1000)
	check(sound.last_sfx == "level_up", "nová úroveň zazní")
	main.ending.open()
	check(sound.current == "ending", "závěr má vlastní hudbu")
	quit(1 if failed else 0)
