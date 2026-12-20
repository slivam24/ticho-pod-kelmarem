## Ovládání a menu: přiřazení kláves a tlačítek gamepadu, vstup na mapě, úvodní menu, pauza, menu se záložkami a rychlé lektvary.

## Ovládání klávesnicí i gamepadem na jednom místě (rozhodl Claude, lze změnit):
## A potvrdit, B zpět, X batoh, Y postava, LB / RB záložky, Start pauza, Back mapa, L3 / R3 lektvar života / energie.
const BINDINGS := {
	"ui_up": [[KEY_W], []], "ui_left": [[KEY_A], []], "ui_down": [[KEY_S], []], "ui_right": [[KEY_D], []],
	"menu": [[], [JOY_BUTTON_Y]], "inventory": [[], [JOY_BUTTON_X]], "quests": [[], [JOY_BUTTON_RIGHT_SHOULDER]],
	"tab_prev": [[KEY_Q], [JOY_BUTTON_LEFT_SHOULDER]], "tab_next": [[KEY_E], [JOY_BUTTON_RIGHT_SHOULDER]],
	"pause": [[KEY_ESCAPE], [JOY_BUTTON_START]], "map": [[KEY_M], [JOY_BUTTON_BACK]],
	"potion_heal": [[KEY_1], [JOY_BUTTON_LEFT_STICK]], "potion_energy": [[KEY_2], [JOY_BUTTON_RIGHT_STICK]], "potion_mana": [[KEY_3], []],
}


static func bind_inputs() -> void:
	for action in BINDINGS:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		var events: Array[InputEvent] = []
		for k in BINDINGS[action][0]:
			var e := InputEventKey.new()
			e.physical_keycode = k
			events.append(e)
		for b in BINDINGS[action][1]:
			var e := InputEventJoypadButton.new()
			e.button_index = b
			events.append(e)
		for e in events:
			if not InputMap.action_has_event(action, e):
				InputMap.action_add_event(action, e)


## Klávesy a tlačítka mimo obrazovky: menu, úkoly, pauza, mapa, rychlé lektvary, F11 celá obrazovka.
static func handle_input(main: Node, event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F11:
		var full := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)
		return
	if main.player.busy or main.player.moving:
		return
	if event.is_action_pressed("menu"):
		main.get_viewport().set_input_as_handled()
		open_menu(main, 1)
		return
	if event.is_action_pressed("quests"):
		main.get_viewport().set_input_as_handled()
		main.hud.toggle_quests()
		return
	if event.is_action_pressed("inventory"):
		main.get_viewport().set_input_as_handled()
		open_menu(main, 0)
		return
	if (event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause")) and not main.player.blocked():
		main.get_viewport().set_input_as_handled()
		pause_menu(main)
		return
	if event.is_action_pressed("map") and not main.player.blocked():
		main.get_viewport().set_input_as_handled()
		main.player.busy = true
		main.map_view.open()
		await main.map_view.closed
		main.player.busy = false
		return
	for pair in [["potion_heal", "potion_healing"], ["potion_energy", "potion_energy"], ["potion_mana", "potion_mana"]]:
		if event.is_action_pressed(pair[0]) and not main.player.blocked():
			main.get_viewport().set_input_as_handled()
			quick_potion(main, pair[1])
			return


## Úvodní menu. Načíst jde i rozbitou pozici zkusit, při chybě se menu vrátí.
static func title_screen(main: Node) -> void:
	main.player.busy = true
	while true:
		var r: Array = await main.game_menu.run("title")
		match r[0]:
			"new":
				main.new_game()
				return
			"chapter2":
				main.new_chapter2()
				return
			"continue", "load":
				if main.SaveGame.read(main, main.game_menu.slot_path(r[1])):
					main.player.busy = false
					return
				main.hud.show_message(main.tr("MSG_NO_SAVE"))
			"quit":
				main.get_tree().quit()
				return


## Pauza na Esc: uložit jde jen v ubikaci (docs: design-dokument, Ovládání, menu a ukládání).
static func pause_menu(main: Node) -> void:
	main.player.busy = true
	var r: Array = await main.game_menu.run("pause", main.map.scene_file_path in [main.QUARTERS, Village.HOME])
	main.player.busy = false
	match r[0]:
		"save":
			main.hud.show_message(main.tr("MSG_SAVED" if main.SaveGame.write(main, main.game_menu.slot_path(r[1])) else "MSG_SAVE_FAILED"))
		"load":
			main.hud.show_message(main.tr("MSG_LOADED" if main.SaveGame.read(main, main.game_menu.slot_path(r[1])) else "MSG_NO_SAVE"))
		"title":
			title_screen(main)


## Jedno menu se záložkami Batoh (I), Postava (Tab), Schopnosti a Úkoly; Q / E přepíná (MenuTabs).
## Tlačítko "Rozdělit body" na Postavě přejde na výběr vlastností a pak se vrátí.
static func open_menu(main: Node, tab: int) -> void:
	main.player.busy = true
	while true:
		var screen: CanvasLayer = [main.inventory_ui, main.character, main.stats_ui, main.character, main.quest_log, main.dialog_log, main.help_book][tab]
		if screen == main.character:
			main.character.open("abilities" if tab == 3 else "stats")
		else:
			screen.open()
		var want_points = await screen.closed
		if want_points == true and Hero.pending_points() > 0:
			main.level_up.open()
			await main.level_up.done
			continue
		if screen.switch == 0:
			break
		tab = wrapi(tab + screen.switch, 0, MenuTabs.NAMES.size())
	main.player.busy = false


## Rychlý lektvar mimo boj (1, 2, 3 nebo L3 / R3). V boji ho řeší obrazovka boje.
static func quick_potion(main: Node, id: String) -> void:
	var name := main.tr(ItemData.ITEMS[id].name)
	if Inventory.count(id) == 0:
		main.hud.show_message(main.tr("QUICK_NONE") % name)
		return
	var before := Inventory.count(id)
	var out := Inventory.use(id, Hero.c)
	if Inventory.count(id) == before:  # plno: lektvar zůstal v batohu
		main.hud.show_message(" ".join(out))
		return
	Sound.sfx("heal")
	main.hud.show_message(main.tr("QUICK_USED") % [name, Inventory.count(id)] + "  " + " ".join(out))
