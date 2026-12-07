class_name Glow
extends Node2D
## Žlutá záře kolem věci, se kterou jde něco udělat (zadal uživatel 7. 12. 2026): slabý pulzující obrys přímo kolem
## obrázku věci (uživatel 7. 12. 2026: ne čtverec). Obrys se spočítá jednou z obrázku věci, případně z dlaždic Deco pod místem.
## Přidává ji main.load_map k pracovištím, posteli, jídlu, podložce, ložiskům, nálezům a stopám šamana.

const COLOR := Color("ffd84a")
const SPEED := 2.6  ## rychlost pulzu
const PAD := 2  ## obrys je nejvýš 2 px kolem obrázku

var size := Vector2(16, 16)
var t := 0.0
var _outline: Texture2D  ## null = věc nemá obrázek, kreslí se slabý rámeček


## cells = kolik dlaždic věc zabírá, deco = vrstva, ze které se vezme obrázek místa bez vlastního (postel, pracoviště).
static func around(node: Node2D, cells := Vector2i.ONE, deco: TileMapLayer = null) -> Glow:
	var g := Glow.new()
	g.size = Vector2(cells * 16)
	g.name = "Glow"
	g._outline = _make_outline(node, cells, deco)
	node.add_child(g)
	return g


func _process(delta: float) -> void:
	t += delta
	queue_redraw()


func _draw() -> void:
	var a := 0.45 + 0.2 * sin(t * SPEED)
	if _outline:
		draw_texture(_outline, Vector2(-PAD, -PAD), Color(1, 1, 1, a))
		return
	var c := COLOR
	c.a = a * 0.6
	draw_rect(Rect2(Vector2.ZERO, size).grow(0.5), c, false, 1.0)


## Obrázek věci (její sprity a dlaždice Deco na jejích políčkách) složený do jednoho a z něj obrys kolem neprůhledných pixelů.
static func _make_outline(node: Node2D, cells: Vector2i, deco: TileMapLayer) -> Texture2D:
	var w := cells.x * 16 + PAD * 2
	var h := cells.y * 16 + PAD * 2
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var any := false
	for s in node.get_children():
		if s is Sprite2D and s.texture and s.visible:
			var src := _image(s.texture)
			var region := Rect2i(s.region_rect) if s.region_enabled else Rect2i(
				Vector2i(s.frame_coords) * Vector2i(s.texture.get_size() / Vector2(s.hframes, s.vframes)),
				Vector2i(s.texture.get_size() / Vector2(s.hframes, s.vframes)))
			var at := Vector2i(s.position + s.offset - (Vector2(region.size) / 2.0 if s.centered else Vector2.ZERO))
			img.blend_rect(src, region, at + Vector2i(PAD, PAD))
			any = true
	if deco:
		var base := Vector2i(node.position / 16)
		for y in cells.y:
			for x in cells.x:
				var c := base + Vector2i(x, y)
				var src_id := deco.get_cell_source_id(c)
				var source := deco.tile_set.get_source(src_id) as TileSetAtlasSource if src_id >= 0 else null
				if source and source.texture:
					img.blend_rect(_image(source.texture), source.get_tile_texture_region(deco.get_cell_atlas_coords(c)), Vector2i(x, y) * 16 + Vector2i(PAD, PAD))
					any = true
	if not any:
		return null
	var out := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var found := false
	for y in h:
		for x in w:
			if img.get_pixel(x, y).a >= 0.5:
				continue
			var near := 99
			for dy in range(-PAD, PAD + 1):
				for dx in range(-PAD, PAD + 1):
					var px := x + dx
					var py := y + dy
					if px >= 0 and py >= 0 and px < w and py < h and img.get_pixel(px, py).a >= 0.5:
						near = mini(near, maxi(absi(dx), absi(dy)))
			if near <= PAD:
				var c := COLOR
				c.a = 1.0 if near == 1 else 0.35
				out.set_pixel(x, y, c)
				found = true
	return ImageTexture.create_from_image(out) if found else null


static var _cache := {}


static func _image(tex: Texture2D) -> Image:
	if not _cache.has(tex):
		var img := tex.get_image()
		if img.is_compressed():
			img.decompress()
		img.convert(Image.FORMAT_RGBA8)
		_cache[tex] = img
	return _cache[tex]
