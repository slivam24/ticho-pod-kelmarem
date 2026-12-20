extends SceneTree
## Test dotykového ovládání: godot --headless --path . -s res://tests/test_touch.gd

var failed := false


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


func touch(index: int, pos: Vector2, pressed: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = index
	e.position = pos
	e.pressed = pressed
	root.push_input(e)


func drag(index: int, pos: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = index
	e.position = pos
	root.push_input(e)


func frames(n := 2) -> void:
	for i in n:
		await process_frame


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await frames()
	var t = main.touch
	check(not t.visible, "bez dotykové obrazovky (headless) je ovládání schované")
	t.visible = true
	check(main.dialog.get_node("Panel").position.y == 4, "s dotykovým ovládáním je dialog nahoře")
	var S: Script = t.get_script()
	check(S.dir_for(Vector2(2, 1)) == "" and S.dir_for(Vector2(10, 3)) == "ui_right" and S.dir_for(Vector2(-3, -10)) == "ui_up", "páčka: mrtvá zóna a 4 směry")

	main.load_map("res://scenes/maps/prison.tscn", Vector2i(14, 10))
	await frames()
	check(t.map_mode, "na mapě páčka")
	var cell0: Vector2i = main.player.cell
	touch(0, t.STICK, true)
	drag(0, t.STICK + Vector2(15, 0))
	check(Input.is_action_pressed("ui_right"), "páčka doprava drží akci ui_right")
	await frames(30)
	touch(0, t.STICK + Vector2(15, 0), false)
	check(not Input.is_action_pressed("ui_right") and main.player.cell.x > cell0.x, "hrdina došel doprava a po puštění stojí: %s -> %s" % [cell0, main.player.cell])
	while main.player.moving:  # dojde rozpracovaný krok
		await frames()

	touch(1, t.BACK, true)
	touch(1, t.BACK, false)
	await frames()
	check(main.inventory_ui.visible and not t.map_mode, "Batoh otevře batoh, ovládání přejde na šipky")
	touch(2, t.TAB_R, true)
	touch(2, t.TAB_R, false)
	await frames()
	check(not main.inventory_ui.visible and main.character.visible, "◀ ▶ přepne záložku")
	touch(3, t.BACK, true)
	touch(3, t.BACK, false)
	await frames(3)
	check(not main.character.visible and not main.player.blocked() and t.map_mode, "Zpět menu zavře, zase páčka")

	touch(4, t.PAUSE, true)
	touch(4, t.PAUSE, false)
	await frames()
	check(main.game_menu.visible, "Pauza otevře pauzu")
	touch(5, t.BACK, true)
	touch(5, t.BACK, false)
	await frames(3)
	check(not main.game_menu.visible, "Zpět pauzu zavře")

	quit(1 if failed else 0)
