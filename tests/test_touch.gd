extends SceneTree
## Test dotykového ovládání: godot --headless --path . -s res://tests/test_touch.gd

var failed := false
var tc: CanvasLayer  ## dotykové ovládání: dotyky jdou v souřadnicích okna (vrstva je posunutá o shift)


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


func touch(index: int, pos: Vector2, pressed: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = index
	e.position = pos + tc.shift
	e.pressed = pressed
	root.push_input(e, true)


func drag(index: int, pos: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = index
	e.position = pos + tc.shift
	root.push_input(e, true)


func frames(n := 2) -> void:
	for i in n:
		await process_frame


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await frames()
	var t = main.touch
	tc = t
	check(not t.visible, "bez dotykové obrazovky (headless) je ovládání schované")
	root.size = Vector2i(1280, 720)  # 16:9, bez pruhů: ovládání přes hru
	await frames()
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

	# Klepnutí kamkoli = OK, v nabídce ne (tam se klepne přímo na položku)
	main.dialog.start("NPC_JIRKA", PackedStringArray(["INTRO_J_FOOD", "INTRO_J_BED_1"]), PackedStringArray(["MENU_BACK", "MENU_NEW"]))
	await frames()
	var row: int = main.dialog.index
	touch(12, Vector2(160, 90), true)
	await frames()
	check(main.dialog.index == row + 1 and Input.is_action_pressed("ui_accept"), "klepnutí kamkoli posune rozhovor a drží OK")
	touch(12, Vector2(160, 90), false)
	await frames()
	check(not Input.is_action_pressed("ui_accept"), "zvednutý prst OK pustí")
	while main.dialog.choice_box.get_child_count() == 0:
		main.dialog.advance()
	await frames()
	touch(12, Vector2(160, 170), true)
	touch(12, Vector2(160, 170), false)
	await frames()
	check(main.dialog.visible and main.dialog.choice_box.get_child_count() == 2, "klepnutí mimo volby nic nevybere")
	touch(12, t.OK, true)
	touch(12, t.OK, false)
	await frames(3)
	check(not main.dialog.visible, "tlačítko OK potvrdí označenou volbu")
	main.player.busy = false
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

	# Displej jiného poměru: ovládání do pruhů kolem hry
	root.size = Vector2i(2400, 1080)  # telefon 20:9, hra 6× (1920 × 1080), pruhy po 40 bodech
	await frames()
	check(t.shift == Vector2(40, 0) and root.content_scale_aspect == Window.CONTENT_SCALE_ASPECT_EXPAND and main.dialog.offset == t.shift, "telefon: okno roztažené, rozhraní posunuté o pruh: %s" % t.shift)
	check(t.outside and t.STICK.x < 0 and t.OK.x > 320 and main.dialog.get_node("Panel").position.y == 124, "telefon: páčka vlevo a tlačítka vpravo mimo hru, dialog zase dole: %s %s" % [t.STICK, t.OK])
	touch(6, t.BACK, true)
	touch(6, t.BACK, false)
	await frames()
	check(main.inventory_ui.visible, "Batoh v pruhu mimo hru funguje")
	touch(7, t.BACK, true)
	touch(7, t.BACK, false)
	await frames(3)
	main.battle_ui._shake(2, 3.0)
	await create_timer(0.3).timeout
	check(main.battle_ui.offset == t.shift, "třesení boje se vrátí na posunuté místo: %s" % main.battle_ui.offset)
	root.size = Vector2i(2048, 1536)  # tablet 4:3, hra 6×, pruhy nahoře a dole po 38 bodech
	await frames()
	check(t.outside and t.STICK.y - t.STICK_R > 180 and t.OK.y - t.BTN_R > 180 and t.shift == Vector2.ZERO, "tablet 4:3: hra nahoře, ovládání celé pod ní: %s" % t.STICK)
	await frames(5)
	var top: float = (main.map.get_canvas_transform().affine_inverse() * Vector2.ZERO).y
	var low: float = (main.map.get_canvas_transform().affine_inverse() * Vector2(0, 180)).y
	var r: Rect2i = main.player.map.get_used_rect()
	check(top >= r.position.y * 16 - 0.5 and low <= r.end.y * 16 + 0.5, "tablet 4:3: v obraze je jen mapa: %s až %s" % [top, low])
	root.size = Vector2i(1280, 800)  # 16:10, pruh jen 10 bodů: přes hru
	await frames()
	check(t.shift == Vector2.ZERO and root.content_scale_aspect == Window.CONTENT_SCALE_ASPECT_KEEP and main.dialog.offset == Vector2.ZERO, "úzký pruh: hra zase bez posunu")
	check(not t.outside and t.STICK == Vector2(36, 146) and main.dialog.get_node("Panel").position.y == 4, "úzký pruh: ovládání přes hru, dialog nahoře")

	# Boj přes hru: OK a Zpět nezakryjí nabídku příkazů
	main.Fight.start_battle(main, "newt")
	await create_timer(1.5).timeout
	check(main.battle_ui.visible and not t.map_mode, "v boji šipky místo páčky")
	var menu_btn = root.gui_get_focus_owner()
	check(menu_btn is Button, "nabídka příkazů čeká na volbu")
	if menu_btn is Button:
		var box: Rect2 = menu_btn.get_parent().get_global_rect()
		check(t.OK.y + t.BTN_R < box.position.y and t.BACK.y + t.BTN_R < box.position.y, "OK a Zpět jsou nad nabídkou příkazů: %s, nabídka %s" % [t.OK, box])
	main.battle_ui.hide()
	await frames()
	check(t.OK == Vector2(297, 138), "po boji je OK zase dole")

	# Schování při držené páčce (připojený gamepad), klávesa ovládání schová a dotyk ukáže
	main.player.busy = true  # ať hrdina nechodí
	touch(8, t.STICK + Vector2(15, 0), true)
	check(Input.is_action_pressed("ui_right"), "páčka drží směr")
	t.visible = false
	await frames()
	check(not Input.is_action_pressed("ui_right"), "schované ovládání směr pustí")
	touch(8, t.STICK, false)
	touch(9, t.STICK, true)
	check(t.visible and t.stick_dir == "", "dotyk ovládání ukáže a nic nestiskne")
	touch(9, t.STICK, false)
	var key := InputEventKey.new()
	key.keycode = KEY_VOLUMEUP
	key.pressed = true
	root.push_input(key)
	check(t.visible, "tlačítko hlasitosti ovládání neschová")
	key = key.duplicate()
	key.keycode = KEY_F5
	root.push_input(key)
	check(not t.visible, "klávesa ovládání schová")

	# Gamepad schová ovládání, až když ho hráč použije (chvění páčky nestačí), dotyk ho vrátí
	touch(10, Vector2(160, 90), true)
	touch(10, Vector2(160, 90), false)
	var axis := InputEventJoypadMotion.new()
	axis.axis_value = 0.2
	root.push_input(axis)
	check(t.visible, "dotyk po klávese ovládání vrátí a chvění páčky ho neschová")
	axis = axis.duplicate()
	axis.axis_value = 1.0
	root.push_input(axis)
	check(not t.visible, "páčka gamepadu ovládání schová")
	touch(11, Vector2(160, 90), true)
	touch(11, Vector2(160, 90), false)
	check(t.visible, "dotyk ho vrátí i s gamepadem")
	var joy := InputEventJoypadButton.new()
	joy.button_index = JOY_BUTTON_LEFT_STICK
	joy.pressed = true
	root.push_input(joy)
	check(not t.visible, "tlačítko gamepadu ovládání schová")

	# Systémové Zpět na Androidu: pauza, ne konec hry
	main.player.busy = false
	await frames()
	check(not ProjectSettings.get_setting("application/config/quit_on_go_back"), "Zpět hru neukončí")
	root.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await frames(3)
	check(main.game_menu.visible, "Zpět na mapě otevře pauzu")
	root.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await frames(3)
	check(not main.game_menu.visible, "Zpět pauzu zavře")

	# Otevřené okno blokuje menu, i když je hráč už uvolněný (kolaps po boji)
	main.notice(PackedStringArray(["DAY_COLLAPSE"]))
	main.player.busy = false
	var inv := InputEventAction.new()
	inv.action = "inventory"
	inv.pressed = true
	root.push_input(inv)
	await frames()
	check(main.dialog.visible and not main.inventory_ui.visible, "přes dialog batoh nejde otevřít")

	quit(1 if failed else 0)
