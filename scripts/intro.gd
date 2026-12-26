extends Node
## Úvod prvního dne (docs: pribeh-kapitola-1, Úvod): černá obrazovka, Valek a tři otázky, Jirka provede věznici.
## Stav je Day.intro: 0 = nezačal, 1 nádvoří, 2 ubikace, 3 jídelna, 4 Grim, 5 vchod do dolů, Day.INTRO_DONE = hotovo.

const OFFICE := "res://scenes/maps/kancelar.tscn"
const BENCH := Vector2i(1, 6)  ## lavice v kanceláři, kde se hrdina probudí
const LIGHT := ["INTRO_LIGHT_1", "INTRO_LIGHT_2", "INTRO_LIGHT_3", "INTRO_LIGHT_4", "INTRO_LIGHT_5"]


signal card_next  ## další věta na černé obrazovce (Enter)

var main: Node
var card: CanvasLayer
var card_label: Label


func _init(m: Node) -> void:
	main = m


func _input(event: InputEvent) -> void:
	if card and card.visible and event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		card_next.emit()


## Dlouhé věty rozdělí na stránky, ať se vejdou do okna dialogu (kolem 100 znaků).
func pages(keys: Array) -> PackedStringArray:
	var out := PackedStringArray()
	for key in keys:
		var cur := ""
		for sentence in main.tr(key).split(". ", true):
			var s: String = sentence if sentence.ends_with(".") or sentence.ends_with("?") or sentence.ends_with("!") or sentence.ends_with("\"") else sentence + "."
			if cur != "" and cur.length() + s.length() > 100:
				out.append(cur)
				cur = ""
			cur += (" " if cur != "" else "") + s
		out.append(cur)
	return out

## Dialog, který nepustí hráče, dokud ho nedočte (finished uvolní hráče, tady ho hned zase zastavíme).
func say(speaker: String, keys: Array, choices := PackedStringArray()) -> void:
	main.player.busy = true
	main.dialog.portrait = null
	main.dialog.start(speaker, pages(keys), choices)


func say_wait(speaker: String, keys: Array) -> void:
	say(speaker, keys)
	await main.dialog.finished
	await main.get_tree().process_frame
	main.player.busy = true


## Hra začíná: černá obrazovka, kancelář předáka.
func start() -> void:
	main.player.busy = true
	card = CanvasLayer.new()
	card.layer = 80
	var bg := ColorRect.new()
	bg.color = Color.BLACK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	card.add_child(bg)
	card_label = Label.new()
	card_label.size = Vector2(320, 180)  # velikost hry, ne okna (s dotykovým ovládáním v pruzích je okno širší)
	card_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	card_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card_label.add_theme_font_size_override("font_size", 10)
	card.add_child(card_label)
	main.add_child(card)
	# Úvodní scéna (docs: pribeh-kapitola-1, Úvod): malé světlo hrdiny a velká zlatá koule, pak probuzení
	var orbs := Control.new()
	orbs.size = Vector2(320, 180)  # velikost hry, ne okna (s dotykovým ovládáním v pruzích je okno širší)
	orbs.draw.connect(func():
		var x := orbs.size.x / 2
		orbs.draw_circle(Vector2(x, 40), 18, Color(1, 0.8, 0.3, 0.25))
		orbs.draw_circle(Vector2(x, 40), 13, Color(1, 0.82, 0.35))
		orbs.draw_circle(Vector2(x, 72), 3, Color(0.85, 0.93, 1)))
	card.add_child(orbs)
	card_label.offset_top = 70  # text pod světly
	for key in LIGHT:
		card_label.text = main.tr(key)
		await card_next
	orbs.queue_free()
	card_label.offset_top = 0
	for key in ["INTRO_CARD_1", "INTRO_CARD_2"]:
		card_label.text = main.tr(key)
		await card_next
	main.load_map(OFFICE, BENCH)
	card.queue_free()
	card = null
	# Valek: tři otázky, hráč musí položit všechny
	var valek: Node = main.map.get_node_or_null("Valek")
	if valek:  # hrdina stojí naproti předákovi, před stolem (ne vedle něj za stolem)
		var c: Vector2i = valek.cell() + Vector2i.DOWN
		while not main.player.can_walk(c) and c.y < valek.cell().y + 4:
			c += Vector2i.DOWN
		main.player.place(c)
		main.player.facing = Vector2i.UP
		valek.face(Vector2i.DOWN)
		main.camera.reset_smoothing()
	var left := [0, 1, 2]
	say("NPC_VALEK", ["INTRO_V_0"], PackedStringArray(left.map(func(i): return "INTRO_Q%d" % (i + 1))))
	while not left.is_empty():
		var pick: int = await main.dialog.chosen
		var q: int = left[pick]
		left.remove_at(pick)
		var reply := ["INTRO_A%d_1" % (q + 1), "INTRO_A%d_2" % (q + 1)]
		if q == 0:
			reply.append("INTRO_A1_3")
		if q == 1:
			reply.append("INTRO_A2_3")
		if left.is_empty():
			reply.append("INTRO_V_END")
			await say_wait("NPC_VALEK", reply)
		else:
			main.dialog.start("NPC_VALEK", pages(reply + ["INTRO_V_MORE"]), PackedStringArray(left.map(func(i): return "INTRO_Q%d" % (i + 1))))
	set_step(1)
	main.player.busy = false
	main.autosave_now()  # jinak by Pokračovat až do prvního spánku načetlo starší hru


func set_step(step: int) -> void:
	Day.intro = step
	Day.changed.emit()


## Zastavení na cestě za Jirkou. Volá se z main po každém kroku hráče.
func on_moved(cell: Vector2i) -> void:
	if Day.intro == 1 and _near(cell, "Dorgan", 3):
		set_step(2)
		await say_wait("NPC_JIRKA", ["INTRO_J_YARD_1", "INTRO_J_YARD_GATE", "INTRO_J_YARD_2"])
		main.player.busy = false
	elif Day.intro == 2 and _near(cell, "Bed", 2):
		set_step(3)
		await say_wait("NPC_JIRKA", ["INTRO_J_BED_1", "INTRO_J_BED_2"])
		main.player.busy = false


func on_ate() -> void:
	if Day.intro == 3:
		set_step(4)
		await say_wait("NPC_JIRKA", ["INTRO_J_FOOD"])
		main.player.busy = false


## Grim při prvním rozhovoru: krumpáč, norma, ocasy; Jirka dodá dílnu.
func on_merchant() -> bool:
	if Day.intro != 4:
		return false
	set_step(5)
	await say_wait("NPC_MERCHANT_NAME", ["INTRO_G_1", "INTRO_G_2", "INTRO_G_3"])
	await say_wait("NPC_JIRKA", ["INTRO_J_WORKSHOP"])
	return true


## Vstup do první oblasti dolů: tutoriál těžby a Úderu.
func on_mine_entered() -> void:
	if Day.intro >= 1 and Day.intro < Day.INTRO_DONE:
		set_step(Day.INTRO_DONE)
		await say_wait("NPC_JIRKA", ["INTRO_J_MINE_1", "INTRO_J_MINE_2", "INTRO_J_MINE_3", "INTRO_J_MINE_4"])
		main.player.busy = false


func _near(cell: Vector2i, node_name: String, dist: int) -> bool:
	var n = main.map.get_node_or_null(node_name)
	return n != null and absi(n.cell().x - cell.x) + absi(n.cell().y - cell.y) <= dist


## Prohlídka s průvodcem: kam Jirka vede v každém kroku úvodu [mapa, uzel]. "mine" = přechod do dolů.
const TOUR := {1: ["prison", "Dorgan"], 2: ["ubikace", "Bed"], 3: ["jidelna", "Food"], 4: ["prison", "Merchant"], 5: ["prison", "mine"]}

var guide: Guide


## Po načtení mapy: během prohlídky se Jirka objeví vedle hráče (ne v kanceláři, tam čeká venku, a ne v dolech).
func on_map_loaded() -> void:
	guide = null
	if not Day.tour() or main.map is MineArea or main.map.name == "Kancelar":
		return
	guide = Guide.new()
	guide.player = main.player
	guide.goal_fn = guide_goal
	var start: Vector2i = main.player.cell
	for d in [Vector2i.DOWN, Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP]:
		if main.player.can_walk(main.player.cell + d):
			start = main.player.cell + d
			break
	guide.place(start)
	main.map.add_child(guide)


## Cíl průvodce na téhle mapě: [dlaždice, je to přechod]. Cílová postava: šikmo vedle ní, ať hráči neblokuje přístup.
func guide_goal() -> Array:
	if not TOUR.has(Day.intro):
		return []
	var want: Array = TOUR[Day.intro]
	var here: String = main.map.scene_file_path.get_file().get_basename()
	if here == want[0]:
		if want[1] == "mine":
			return _warp_to("mine")
		var n = main.map.get_node_or_null(want[1])
		if n == null:
			return []
		var best := Vector2i(-1, -1)
		for d in [Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1), Vector2i(2, 0), Vector2i(-2, 0), Vector2i(0, 2)]:
			var c: Vector2i = n.cell() + d
			if not main.player.solid_at(c) and (best.x < 0 or _len(c, guide.cell()) < _len(best, guide.cell())):
				best = c
		return [best, false] if best.x >= 0 else []
	return _warp_to(want[0] if here == "prison" else "prison")


func _warp_to(map_name: String) -> Array:
	for w in main.map.get_children():
		if w is Warp and w.target_map.ends_with("/" + map_name + ".tscn"):
			return [w.cell(), true]
	return []


func _len(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)
