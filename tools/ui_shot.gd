extends SceneTree
## Snímky obrazovek s textem pro kontrolu Claudem: godot --path . -s res://tools/ui_shot.gd   (bez --headless)
## Inventář (prsten, jídlo, lektvar, krumpáč), recept prstenu ve výhni, schopnost Úder. PNG do user://shots/ui_*.png.

var main
var tag := ""


func shot(name: String) -> void:
	for i in 3:
		await process_frame
	var img := root.get_texture().get_image()
	var path := "user://shots/ui_%s%s.png" % [name, tag]
	img.save_png(path)
	print(ProjectSettings.globalize_path(path))


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	DirAccess.make_dir_recursive_absolute("user://shots")
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.game_menu.hide()
	var fs := OS.get_cmdline_user_args()  # volitelně velikost písma popisů: -- 7
	if not fs.is_empty():
		tag = "_" + fs[0]
		for ui in [main.inventory_ui, main.workshop_ui, main.character]:
			ui.get_node("Detail").add_theme_font_size_override("font_size", int(fs[0]))
	var inv = root.get_node("Inventory")
	var gear = root.get_node("Gear")
	root.get_node("Hero").add_xp(400)
	root.get_node("Hero").craft_xp = root.get_node("Hero").CRAFT_XP[4]
	for id in ["copper_wire", "potion_healing", "stew", "rat_steak_2"]:
		inv.add(id, 8)
	var ring: Dictionary = gear._make("ring_odl", 4)
	var pick: Dictionary = gear._make("sturdy_pickaxe", 4)
	main.inventory_ui.open()
	await process_frame
	for s in [["ring", ring], ["pickaxe", pick], ["stew", "stew"], ["steak", "rat_steak_2"], ["potion", "potion_healing"]]:
		if s[1] is Dictionary:
			main.inventory_ui._show_gear(s[1])
		else:
			main.inventory_ui._show_item(s[1])
		await shot("inv_" + s[0])
	main.inventory_ui.hide()
	main.workshop_ui.open("anvil")
	await process_frame
	for b in main.workshop_ui.find_children("*", "Button", true, false):
		if b.get_meta("recipe", "") == "ring_odl":
			b.grab_focus()
			await process_frame
			b.focus_entered.emit()
	await shot("craft_ring")
	main.workshop_ui.hide()
	main.character.open("abilities")
	await shot("ability")
	main.character.hide()
	quit()
