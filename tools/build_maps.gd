extends SceneTree
## Generátor map: z data/maps/<jméno>.txt postaví nebo aktualizuje scénu (dlaždice, ložiska, strážní body, pojmenované uzly).
## Spuštění: godot --headless --path . -s res://tools/build_maps.gd -- doly_1 nadvori
## Existující scéna se načte a jen se přepíše mřížka a pozice; vlastnosti pojmenovaných uzlů (cíle přechodů, úkoly) zůstanou.
## Formát souboru popisuje scripts/map_data.gd.


func _initialize() -> void:
	var names := OS.get_cmdline_user_args()
	if names.is_empty():
		push_error("Zadej jména map, např. -- doly_1 (generátor nepřepisuje scény bez výslovného jména).")
		quit(1)
		return
	var failed := false
	for nm in names:
		var d := MapData.load_file("res://data/maps/%s.txt" % nm)
		if not d.errors.is_empty():
			printerr("%s: %s" % [nm, "; ".join(d.errors)])
			failed = true
			continue
		var root: Node2D
		if ResourceLoader.exists(d.scene):
			root = load(d.scene).instantiate(PackedScene.GEN_EDIT_STATE_MAIN)
		else:
			root = Node2D.new()
			root.name = nm.to_pascal_case()
			if d.root != "":
				root.set_script(load(d.root))
		MapData.build(d, root)
		var packed := PackedScene.new()
		packed.pack(root)
		var err := ResourceSaver.save(packed, d.scene)
		print("%s -> %s (%dx%d) %s" % [nm, d.scene, d.size.x, d.size.y, "OK" if err == OK else "chyba %d" % err])
		failed = failed or err != OK
		root.free()
	quit(1 if failed else 0)
