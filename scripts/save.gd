## Uložení a načtení hry do JSON souboru (pozice v menu, game_menu.slot_path).

const VERSION := 1


static func write(main: Node, path: String) -> bool:
	var data := {
		"version": VERSION,
		"map": main.map.scene_file_path,
		"cell": [main.player.cell.x, main.player.cell.y],
		"facing": [main.player.facing.x, main.player.facing.y],
		"quests": Quests.state,
		"hero": Hero.to_save(),
		"inventory": Inventory.items,
		"gold": Inventory.gold,
		"day": Day.to_save(),
		"reputation": Reputation.to_save(),
		"gear": Gear.to_save(),
		"orders": Orders.to_save(),
		"village": Village.to_save(),
		"tracked": Quests.tracked,
		"meta": {"day": Day.day, "level": Hero.level(),"place": main.map.scene_file_path.get_file().get_basename(),
			"time": Time.get_datetime_string_from_system(false, true).left(16), "unix": Time.get_unix_time_from_system()},  # jen pro seznam pozic
	}
	# Zápis přes dočasný soubor: výpadek uprostřed zápisu nepoškodí poslední uloženou hru.
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(data, "\t"))
	f.flush()
	var ok := f.get_error() == OK
	f.close()
	if not ok:  # třeba plný disk: neúplný soubor nesmí přepsat dobrou pozici
		DirAccess.remove_absolute(tmp)
		return false
	return DirAccess.rename_absolute(tmp, path) == OK


## Vrátí false a nic nezmění, když soubor chybí nebo je poškozený.
static func read(main: Node, path: String) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not data is Dictionary or data.get("version") != VERSION:
		return false
	var map_path = data.get("map")
	if not (map_path is String and map_path.begins_with("res://scenes/maps/") and not ".." in map_path and ResourceLoader.exists(map_path)):
		return false
	var cell = _to_vec(data.get("cell"))
	var facing = _to_vec(data.get("facing"))
	if cell == null or facing == null or not data.get("quests") is Dictionary or not Hero.can_load(data.get("hero")) \
			or not Inventory.can_load(data.get("inventory")) or not (data.get("gold", 0) is int or data.get("gold", 0) is float) \
			or not Day.can_load(data.get("day")) or not Reputation.can_load(data.get("reputation")) or not Gear.can_load(data.get("gear")) or not Orders.can_load(data.get("orders")) or not Village.can_load(data.get("village")):
		return false
	Quests.load_state(data.quests)
	Gear.load_state(data.get("gear"))  # před hrdinou: maxima many a energie z vybavení platí už při jeho načtení
	Hero.load_state(data.get("hero"))
	Inventory.load_state(data.get("inventory"))
	Quests.drop_leftovers()  # starší hra: úkolový předmět, který po alternativě zůstal v batohu
	Inventory.gold = maxi(int(data.get("gold", 0)), 0)  # chybí ve starších uložených hrách
	Reputation.load_state(data.get("reputation"))
	Village.load_state(data.get("village"))  # před dnem: v kapitole 2 se nepočítá norma
	Day.load_state(data.get("day"))  # po hrdinovi: bez uloženého dne se norma spočítá z jeho úrovně těžby
	Orders.load_state(data.get("orders"))
	var tr_id = data.get("tracked", "")
	Quests.tracked = tr_id if tr_id is String and Quests.status(tr_id) == "active" else ""
	main.load_map(map_path, cell, false)
	main.player.facing = facing
	return true


static func _to_vec(v) -> Variant:
	if v is Array and v.size() == 2 and v.all(func(n): return n is float or n is int):
		return Vector2i(int(v[0]), int(v[1]))
	return null
