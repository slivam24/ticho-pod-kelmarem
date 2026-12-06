extends SceneTree
## Test M1 (bez okna): godot --headless --path . -s res://tests/test_m1.gd

var failed := false


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


func _initialize() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var p = main.player
	check(main.map.name == "Prison" and p.cell == Vector2i(14, 10), "start ve věznici na (14,10)")
	check(not p.can_walk(Vector2i(5, 5)), "zeď je pevná")
	check(not p.can_walk(Vector2i(0, 3)), "okraj mapy je pevný")
	check(p.can_walk(Vector2i(14, 5)), "cesta je průchozí")
	check(not p.can_walk(Vector2i(-1, -1)), "mimo mapu se nedá jít")

	main._on_player_moved(Vector2i(19, 0))
	await process_frame
	check(main.map.name == "Mine" and p.cell == Vector2i(23, 26), "vchod do dolů -> doly (23,26)")
	check(not p.can_walk(Vector2i(26, 26)) and p.can_walk(Vector2i(25, 26)), "stěna v dolech je pevná")

	main._on_player_moved(Vector2i(23, 27))
	await process_frame
	check(main.map.name == "Prison" and p.cell == Vector2i(19, 1), "východ z dolů -> nádvoří (19,1)")
	quit(1 if failed else 0)
