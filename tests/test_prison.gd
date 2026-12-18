extends SceneTree
## Test věznice (bez okna): nádvoří, dveře do pěti interiérů a zpět, kdo kde stojí.
## godot --headless --path . -s res://tests/test_prison.gd

var failed := false
var main


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


## Políčka dosažitelná z pozice hráče (prohledávání do šířky).
func reach() -> Dictionary:
	var p = main.player
	var r := {p.cell: true}
	var todo: Array[Vector2i] = [p.cell]
	while not todo.is_empty():
		var c: Vector2i = todo.pop_front()
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			if not r.has(c + d) and p.can_walk(c + d):
				r[c + d] = true
				todo.append(c + d)
	return r


func near(r: Dictionary, cell: Vector2i) -> bool:
	return [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT].any(func(d): return r.has(cell + d))


## Warp z aktuální mapy do mapy, jejíž cesta končí na suffix.
func warp_to(suffix: String) -> Warp:
	for n in main.map.get_children():
		if n is Warp and n.target_map.ends_with(suffix):
			return n
	return null


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	root.get_node("Quests").gates = false
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for r in [main.group_rng, root.get_node("Quests").rng, root.get_node("Reputation").rng]:  # pevné losování: test nepadá náhodou
		r.seed = 7
	await process_frame
	var p = main.player
	var q = root.get_node("Quests")
	check(main.map.name == "Prison" and main.map.get_node("Ground").get_used_rect().size == Vector2i(40, 25), "hra bez úvodu začíná na nádvoří 40×25")

	# Nádvoří: postavy, brána, mříž
	var r := reach()
	for name in ["Merchant", "Dorgan", "Hrubos", "Pistik", "Tunnel", "Jirka", "Guard", "Guard2", "Gate", "GateGuard"]:
		var node = main.map.get_node_or_null(name)
		check(node != null and near(r, node.cell()), "%s stojí na nádvoří a jde k němu dojít" % name)
	var gate := 0
	for n in main.map.get_children():
		if n is Warp and n.target_map.ends_with("mine.tscn") and r.has(n.cell()):
			gate += 1
	check(gate == 4, "brána do dolů má 4 průchozí dlaždice")
	check(not p.can_walk(Vector2i(1, 7)) and not p.can_walk(Vector2i(20, 12)) and p.can_walk(Vector2i(3, 10)), "sud a studna (vrstva Deco) překáží, tráva ne")

	# Vzhled: postavy mají sprite a portrét z Ninja Adventure (kromě tunelu a hlavní brány)
	var no_look := PackedStringArray()
	for node in main.map.get_children():
		if node is Npc and not node.name.begins_with("Tunnel") and (not node.name.begins_with("Gate") or node.name == "GateGuard") and not (node.sprite and node.faceset and node.get_node("Sprite").visible):
			no_look.append(node.name)
	check(no_look.is_empty(), "postavy mají sprite a portrét " + str(no_look))
	p.facing = Vector2i.LEFT
	check(p.get_node("Sprite").frame_coords == Vector2i(2, 0), "hrdina se otočí vlevo")
	main._on_player_interact(Vector2i(4, 12))
	check(main.dialog.get_node("Portrait").visible and main.map.get_node("Dorgan").get_node("Sprite").frame_coords.x == 3, "dialog s portrétem, Dorgan se otočí k hrdinovi")
	while main.dialog.visible:
		main.dialog.advance()
	p.busy = false

	# Dialogy: každý klíč má text
	var missing := PackedStringArray()
	for node in main.map.get_children():
		if node is Npc:
			for key in PackedStringArray([node.speaker]) + node.lines:
				if tr(key) == key:
					missing.append(key)
	check(missing.is_empty(), "všechny texty postav existují %s" % [missing])

	# Rozvrh: den 1 dílna zavřená a Jirka v jídelně, večer (po normě) Jirka u studny a nádvoří modré
	var day = root.get_node("Day")
	var workshop := warp_to("dilna.tscn").cell()
	main._on_player_moved(workshop)
	await process_frame
	check(main.map.name == "Prison" and main.hud.message.text.contains("Dílna je dnes zavřená"), "den 1 je dílna zavřená")
	check(not main.map.get_node("Jirka").visible and not p.can_walk(Vector2i(4, 12)) and p.can_walk(main.map.get_node("Jirka").cell()), "ráno Jirka u studny není (ani neblokuje)")
	check(not main.map.get_node("TunnelGuard").visible, "bez úkolu 5 u mříže stráž nestojí")
	check(main.shade.color == Color.WHITE and not main.torch.enabled, "ráno je nádvoří světlé")
	day.norm_done = true
	day.changed.emit()
	check(main.map.get_node("Jirka").visible and main.shade.color == main.Light.EVENING, "večer: Jirka u studny, nádvoří modré")

	# Dveře: tam a zpět, uvnitř jde dojít ke všem (od dne 2 je dílna otevřená celý den)
	day.day = 2
	var rooms := {
		"kancelar.tscn": ["Kancelar", ["Valek"]],
		"ubikace.tscn": ["Ubikace", ["Bed", "Mat", "Hanus"]],
		"jidelna.tscn": ["Jidelna", ["Food"]],
		"dilna.tscn": ["Dilna", ["Lubor"]],
	}
	for file in rooms:
		var door := warp_to(file)
		var door_cell: Vector2i = door.cell() if door else Vector2i.ZERO
		check(door != null and near(r, door.cell()), "%s: ke dveřím jde dojít" % file)
		main._on_player_moved(door.cell())
		await process_frame
		check(main.map.name == rooms[file][0] and p.can_walk(p.cell), "%s: vstup na volné políčko" % file)
		var inside := reach()
		for name in rooms[file][1]:
			var node = main.map.get_node_or_null(name)
			check(node != null and near(inside, node.cell()), "%s: %s jde dojít" % [file, name])
		var back := warp_to("prison.tscn")
		check(back != null and inside.has(back.cell()), "%s: dveře ven" % file)
		main._on_player_moved(back.cell())
		await process_frame
		check(main.map.name == "Prison" and p.can_walk(p.cell) and absi(p.cell.x - door_cell.x) + absi(p.cell.y - door_cell.y) == 1, "%s: zpět před dveřmi" % file)

	# Kout goblina: zatarasený do úkolu s balíkem, pak tam Pištík místo uličky
	var kout := warp_to("kout_goblina.tscn").cell()
	check(near(r, kout), "k průchodu do kouta jde dojít")
	main._on_player_moved(kout)
	await process_frame
	check(main.map.name == "Prison" and main.hud.message.text.contains("bednami"), "kout je zavřený")
	q.state = {"q_package": {"status": "done", "progress": 1}}
	main.load_map("res://scenes/maps/prison.tscn", Vector2i(14, 10))
	check(not main.map.get_node("Pistik").visible, "po úkolu 4 Pištík z uličky zmizí")
	main._on_player_moved(kout)
	await process_frame
	check(main.map.name == "KoutGoblina" and near(reach(), main.map.get_node("Pistik").cell()), "kout je otevřený, Pištík v něm")
	main._on_player_interact(main.map.get_node("Pistik").cell())
	check(main.shop_ui.visible, "Pištík v koutě otevře černý trh")
	main.shop_ui.hide()
	p.busy = false

	# Nepřátelé si hrdiny všimnou na 3 dlaždice: otočí se a ukážou vykřičník, boj až dotykem
	main.load_map("res://scenes/maps/mine.tscn", Vector2i(23, 26))
	var rat: Enemy = null
	for n in main.map.get_children():
		if n is Enemy:
			rat = n
			break
	main._on_player_moved(rat.cell() + Vector2i(4, 0))
	check(not rat.get_node("Alert").visible, "na 4 dlaždice si nevšimne")
	main._on_player_moved(rat.cell() + Vector2i(0, -3))
	check(rat.get_node("Alert").visible and rat.get_node("Sprite").frame_coords.x == 1 and not main.battle_ui.visible, "na 3 dlaždice: vykřičník, otočí se nahoru, boj ne")
	main._on_player_moved(rat.cell() + Vector2i(-2, -1))
	check(rat.get_node("Sprite").frame_coords.x == 2, "otočí se za hrdinou vlevo")

	# Tma v hlubších oblastech: světlo kolem hrdiny
	main.load_map("res://scenes/maps/mine2.tscn", Vector2i(51, 30))
	check(main.shade.color.get_luminance() < 1.0 and not main.torch.enabled, "oblast 2 je tmavší")
	main.load_map("res://scenes/maps/mine3.tscn", Vector2i(3, 4))
	check(main.shade.color.get_luminance() < 0.5 and main.torch.enabled, "oblast 3: tma a kruh světla")
	main.load_map("res://scenes/maps/dungeon.tscn", Vector2i(2, 13))
	check(main.torch.enabled, "dungeon: kruh světla")
	main.load_map("res://scenes/maps/kancelar.tscn", Vector2i(6, 7))
	check(main.shade.color == Color.WHITE and not main.torch.enabled, "v budově světlo")

	quit(1 if failed else 0)
