extends SceneTree
## Test dialogů (bez okna): godot --headless --path . -s res://tests/test_m2.gd

var failed := false


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	root.get_node("Quests").gates = false
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var p = main.player
	var d = main.dialog
	check(not p.can_walk(Vector2i(4, 12)), "NPC blokuje pohyb")
	check(not d.visible, "dialog je na začátku skrytý")

	p.place(Vector2i(3, 12))
	p.facing = Vector2i.RIGHT
	p.interact.emit(p.cell + p.facing)
	check(d.visible and p.busy, "interakce s NPC otevře dialog a zastaví hráče")
	check(d.name_label.text == "Dorgan Kremen", "jméno z překladové tabulky")
	check(d.text_label.text == "Hm, nová tvář. Já jsem Dorgan. Kopu tu déle, než si stráže pamatují.", "první řádek z překladové tabulky")
	d.advance()
	check(d.text_label.text.begins_with("Včera jsem v dolech"), "druhý řádek")
	d.advance()
	d.advance()
	check(not d.visible and not p.busy, "po posledním řádku se dialog zavře a hráč může chodit")

	p.facing = Vector2i.LEFT
	p.interact.emit(p.cell + p.facing)
	check(not d.visible, "interakce do prázdna nic neotevře")
	quit(1 if failed else 0)
