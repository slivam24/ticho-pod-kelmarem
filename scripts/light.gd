## Osvětlení (docs: mapa-tabora-a-dolu, Pravidla všech map): barva mapy podle scény, nádvoří večer modré, v tmavých oblastech světlo kolem hrdiny.

const LIGHTS := {"dul.tscn": Color(0.42, 0.4, 0.5), "dul_2.tscn": Color(0.36, 0.34, 0.44), "dul_3.tscn": Color(0.3, 0.28, 0.38), "mine2.tscn": Color(0.72, 0.7, 0.8), "mine3.tscn": Color(0.3, 0.28, 0.38), "dungeon.tscn": Color(0.26, 0.24, 0.32)}
const EVENING := Color(0.62, 0.7, 1.0)  ## nádvoří po odevzdání normy
const NIGHT_SHADE := Color(0.35, 0.38, 0.6)  ## venku ve 22:00 a později (kapitola 2)
const TORCH_RADIUS := 72  ## kruh světla kolem hrdiny v tmavé oblasti (px)
const DRAGON_LIGHT := 30  ## drak v dole zvětší kruh světla jako svítivka (K2-M4/M5, rozhodl uživatel: drak svítí v dole)
const GLOW_LIGHT := 30  ## o kolik px svítivka zvětší kruh světla (docs: další plány 4.3)


## Tma přes mapu (shade) a kruh světla kolem hrdiny (torch).
static func setup(main: Node) -> void:
	main.add_child(main.shade)
	var glow := GradientTexture2D.new()
	glow.fill = GradientTexture2D.FILL_RADIAL
	glow.fill_from = Vector2(0.5, 0.5)
	glow.fill_to = Vector2(1.0, 0.5)
	glow.width = TORCH_RADIUS * 2
	glow.height = TORCH_RADIUS * 2
	glow.gradient = Gradient.new()
	glow.gradient.set_color(0, Color(1, 0.9, 0.7))
	glow.gradient.set_color(1, Color(1, 0.9, 0.7, 0))
	main.torch.texture = glow
	main.torch.position = Vector2(8, 8)
	main.torch.energy = 0.9
	main.player.add_child(main.torch)


static func apply(main: Node) -> void:
	if main.map == null:
		return
	var file: String = main.map.scene_file_path.get_file()
	var c: Color = LIGHTS.get(file, Color.WHITE)
	if file == "prison.tscn" and Day.norm_done:
		c = EVENING
	if Village.chapter == 2 and main._region(file) in main.OUTDOOR and not main.map is MineArea:  # stmívání od 18:00, plná tma ve 22:00
		c = Color.WHITE.lerp(NIGHT_SHADE, clampf((Day.clock - 1080.0) / 240.0, 0.0, 1.0))
	main.shade.color = c
	main.torch.enabled = c.get_luminance() < 0.5
	main.torch.texture_scale = (TORCH_RADIUS + (GLOW_LIGHT if Day.glow else 0) + (DRAGON_LIGHT if main.dragon_pet else 0)) / float(TORCH_RADIUS)  # svítivka
