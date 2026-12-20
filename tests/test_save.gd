extends SceneTree
## Test ukládání (bez okna): godot --headless --path . -s res://tests/test_save.gd

const PATH := "user://test_save.json"

var failed := false


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


func write(text: String) -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func _initialize() -> void:
	root.get_node("Quests").gates = false
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var q = root.get_node("Quests")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))

	check(not main.SaveGame.read(main, PATH), "bez uložené hry se nic nenačte")

	q.talk("q_pickaxe")  # přijmout úkol
	main._on_player_moved(Vector2i(19, 0))  # do dolů
	await process_frame
	q.state.q_pickaxe.progress = 0  # uměle, abychom poznali případné dvojí započítání
	main.player.place(Vector2i(5, 6))
	main.player.facing = Vector2i.LEFT
	var hero = root.get_node("Hero")
	hero.c.energy = 5
	hero.xp = 3
	var gear = root.get_node("Gear")
	var boots: Dictionary = gear._make("leather_boots", 4)
	gear.unequip(ItemData.ITEMS.leather_boots.slot)
	check(gear.equip(boots.uid) and hero.c.defense > 0, "kožené boty nasazené")
	var def_before: int = hero.c.defense
	q.tracked = "q_pickaxe"
	check(main.SaveGame.write(main, PATH), "uložení")
	check(main.SaveGame.write(main, PATH), "druhé uložení přepíše soubor")

	main.load_map("res://scenes/maps/prison.tscn", Vector2i(14, 10))
	q.state = {}
	q.tracked = ""
	hero.reset()
	await process_frame
	check(main.SaveGame.read(main, PATH), "načtení")
	await process_frame
	check(main.map.name == "Mine" and main.player.cell == Vector2i(5, 6), "mapa a pozice obnoveny")
	check(main.player.facing == Vector2i.LEFT, "směr pohledu obnoven")
	check(gear.equipped.get(ItemData.ITEMS.leather_boots.slot) == boots.uid and hero.c.defense == def_before, "výbava po načtení zůstane nasazená, Obrana %d" % hero.c.defense)
	check(q.status("q_pickaxe") == "active" and q.state.q_pickaxe.progress == 0, "úkol obnoven, vstup na mapu se nezapočítal znovu")
	check(typeof(q.state.q_pickaxe.progress) == TYPE_INT, "průběh je zase celé číslo")
	check(q.tracked == "q_pickaxe", "sledovaný úkol obnoven")
	check(hero.c.energy == 5 and hero.xp == 3 and hero.c.hp == 10, "hrdina obnoven (energie, zkušenosti, život)")

	for bad in ["nesmysl", "[]", '{"version": 99}',
			'{"version": 1, "map": "res://scenes/maps/../main.tscn", "cell": [1, 1], "facing": [0, 1], "quests": {}}',
			'{"version": 1, "map": "res://scenes/maps/prison.tscn", "cell": "x", "facing": [0, 1], "quests": {}}',
			'{"version": 1, "map": "res://scenes/maps/prison.tscn", "cell": [1, 1], "facing": [0, 1], "quests": 5}',
			'{"version": 1, "map": "res://scenes/maps/prison.tscn", "cell": [1, 1], "facing": [0, 1], "quests": {}, "hero": {"hp": "x"}}']:
		write(bad)
		check(not main.SaveGame.read(main, PATH) and main.map.name == "Mine" and q.status("q_pickaxe") == "active", "vadný soubor odmítnut: " + bad.left(40))

	write('{"version": 1, "map": "res://scenes/maps/prison.tscn", "cell": [3, 3], "facing": [0, 1], "quests": {"neznamy": {}, "q_pickaxe": {"status": "done", "progress": 1}}}')
	check(main.SaveGame.read(main, PATH) and q.status("q_pickaxe") == "done" and not q.state.has("neznamy"), "neznámý úkol se přeskočí")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	quit(1 if failed else 0)
