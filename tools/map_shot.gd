extends SceneTree
## Snímky map, jak je vidí hráč (dlaždice, ozdoby, zvýraznění akcí, postavy), bez HUD a bez tmy:
## godot --path . -s res://tools/map_shot.gd -- vesnice les dul   (bez --headless, potřebuje vykreslování)
## Uloží PNG do user://shots/NAZEV.png (cesta se vypíše). Pro kontrolu map Claudem.

func _initialize() -> void:
	var names := Array(OS.get_cmdline_user_args())
	var vp := SubViewport.new()
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var main = load("res://scenes/main.tscn").instantiate()
	vp.add_child(main)
	await process_frame
	root.get_node("Village").chapter = 2 if names.any(func(n): return not n.begins_with("mine") and not n in ["prison", "dungeon"]) else 1
	DirAccess.make_dir_recursive_absolute("user://shots")
	for n in names:
		var path := "res://scenes/maps/%s.tscn" % n
		main.load_map(path, Vector2i(1, 1), false)
		var r: Rect2i = main.map.get_node("Ground").get_used_rect()
		vp.size = r.size * 16
		main.camera.zoom = Vector2.ONE
		main.camera.position_smoothing_enabled = false
		main.camera.global_position = Vector2(r.position * 16) + Vector2(vp.size) / 2
		main.player.visible = false
		main.shade.color = Color.WHITE
		main.torch.enabled = false
		for c in main.get_children():
			if c is CanvasLayer:
				c.visible = false
		for i in 4:
			await process_frame
		var img := vp.get_texture().get_image()
		var out := "user://shots/%s.png" % n
		img.save_png(out)
		print(ProjectSettings.globalize_path(out))
	quit()
