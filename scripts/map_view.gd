extends CanvasLayer
## Mapa aktuálního místa na klávesu M (gamepad Back), rozhodl uživatel 6. 12. 2026.
## Ukazuje průchozí a pevná místa, hrdinu, postavy, přechody s názvem, kam vedou, a cíl sledovaného úkolu.

signal closed

var main: Node
var title: Label
var canvas: Control
var tex: ImageTexture
var rect := Rect2i()  ## použité buňky mapy
var scale_px := 4  ## pixelů na buňku


func _init(main_: Node) -> void:
	main = main_


func _ready() -> void:
	add_to_group("modal")
	layer = 7
	var bg := ColorRect.new()
	bg.color = Color(0.05, 0.05, 0.08, 0.96)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	title = Label.new()
	title.position = Vector2(0, 2)
	title.size = Vector2(320, 12)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 8)
	title.add_theme_color_override("font_color", Color(1, 0.85, 0.4))
	add_child(title)
	canvas = Control.new()
	canvas.size = Vector2(320, 180)  # velikost hry, ne okna (s dotykovým ovládáním v pruzích je okno širší)
	canvas.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	canvas.draw.connect(_draw_map)
	add_child(canvas)
	var hint := Label.new()
	hint.position = Vector2(6, 168)
	hint.text = tr("MAP_HINT")
	hint.add_theme_font_size_override("font_size", 8)
	hint.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
	add_child(hint)
	hide()


func open() -> void:
	var ground: TileMapLayer = main.map.get_node("Ground")
	rect = ground.get_used_rect()
	scale_px = maxi(1, mini(300 / maxi(rect.size.x, 1), 148 / maxi(rect.size.y, 1)))
	var img := Image.create(rect.size.x, rect.size.y, false, Image.FORMAT_RGBA8)
	for y in rect.size.y:
		for x in rect.size.x:
			var c := rect.position + Vector2i(x, y)
			var empty := ground.get_cell_tile_data(c) == null
			img.set_pixel(x, y, Color(0, 0, 0, 0) if empty else (Color(0.25, 0.24, 0.3) if main.player.solid_at(c) else Color(0.55, 0.52, 0.45)))
	tex = ImageTexture.create_from_image(img)
	title.text = tr(main.game_menu.PLACES.get(main.map.scene_file_path.get_file().get_basename(), "PLACE_YARD")).capitalize()
	show()
	canvas.queue_redraw()


func _origin() -> Vector2:
	return (Vector2(320, 166) - Vector2(rect.size * scale_px)) / 2 + Vector2(0, 6)


func _at(c: Vector2i) -> Vector2:
	return _origin() + Vector2((c - rect.position) * scale_px) + Vector2.ONE * scale_px / 2.0


func _draw_map() -> void:
	if tex == null:
		return
	canvas.draw_texture_rect(tex, Rect2(_origin(), Vector2(rect.size * scale_px)), false)
	var font := ThemeDB.fallback_font
	var r := maxf(scale_px * 0.6, 1.5)
	var label_at := {}  # cílová mapa -> nejpravější políčko přechodu: široký vchod má jeden popisek, ne jeden přes druhý
	for n in main.map.get_children():
		if n is Warp:
			canvas.draw_rect(Rect2(_at(n.cell()) - Vector2.ONE * r, Vector2.ONE * r * 2), Color(0.35, 0.6, 1))
			if not label_at.has(n.target_map) or n.cell().x > label_at[n.target_map].x:
				label_at[n.target_map] = n.cell()
		elif n is Npc and n.visible:
			canvas.draw_circle(_at(n.cell()), r, Color(1, 0.85, 0.3) if n.has_news() else Color(0.85, 0.85, 0.85))
	for m in label_at:
		var name := tr(main.game_menu.PLACES.get(m.get_file().get_basename(), ""))
		if name:
			var p := _at(label_at[m])
			canvas.draw_string_outline(font, p + Vector2(r + 1, 3), name, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, 2, Color.BLACK)
			canvas.draw_string(font, p + Vector2(r + 1, 3), name, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.6, 0.8, 1))
	var target: Vector2i = main.tracker.find_target()
	if target.x >= 0:
		var t := _at(target)
		canvas.draw_colored_polygon(PackedVector2Array([t + Vector2(0, -r * 2.5), t + Vector2(r * 1.6, 0), t + Vector2(0, r * 2.5), t + Vector2(-r * 1.6, 0)]), Color(1, 0.85, 0.2))
	canvas.draw_circle(_at(main.player.cell), r * 1.2, Color(1, 0.3, 0.3))


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("map") or event.is_action_pressed("ui_cancel")):
		get_viewport().set_input_as_handled()
		hide()
		closed.emit()
