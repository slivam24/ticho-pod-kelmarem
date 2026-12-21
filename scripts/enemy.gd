class_name Enemy
extends Node2D
## Nepřítel na mapě: blokuje pohyb, když k němu hrdina dojde (sousední dlaždice), začne boj.

@export var enemy_id := "rat"
@export var companions: PackedStringArray  ## další nepřátelé ve stejném boji
@export var quest_id := ""  ## je na mapě, jen dokud tento úkol běží a není splněný (boss)
@export var color := Color(0.6, 0.55, 0.5)  ## barva, když nepřítel sprite nemá
@export var sprite: Texture2D  ## spritesheet 4×4 po 16 px, nebo jeden velký obrázek (boss)
@export var frames := Vector2i(4, 4)

const NOTICE := 3  ## na tolik dlaždic si skupina hrdiny všimne (docs: Nepřátelé na mapě), Obratnost to zkracuje


## Dosah, na který si skupina hrdiny všimne: Obratnost +4 a +5 o 1 méně, od +6 jen 1 (docs: další plány, plížení).
static func notice_range(dex: int) -> int:
	return NOTICE if dex < 4 else (2 if dex < 6 else 1)
const FACING_COL := {Vector2i.DOWN: 0, Vector2i.UP: 1, Vector2i.LEFT: 2, Vector2i.RIGHT: 3}


func _ready() -> void:
	add_to_group("blocker")
	var look: Dictionary = CombatData.ENEMIES.get(enemy_id, {})
	if look.has("sprite"):
		sprite = load(look.sprite)  # velká krysa a strážce mají tmavší sprite
		frames = look.get("frames", frames)
	if look.has("tint"):
		$Sprite.modulate = look.tint
	set_process(look.get("float", false))
	$Body.color = color
	if sprite:
		$Sprite.texture = sprite
		$Sprite.hframes = frames.x
		$Sprite.vframes = frames.y
		# větší sprite (boss) stojí spodkem na své dlaždici, vycentrovaný
		var size := sprite.get_size() / Vector2(frames)
		$Sprite.position = Vector2(8 - size.x / 2, 16 - size.y)
		$Body.hide()


## Vznášející se nepřítel (mrak): pomalu stoupá a klesá a mírně pulzuje.
func _process(_delta: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	$Sprite.offset.y = roundf(sin(t * 1.6) * 2.0)
	$Sprite.modulate.a = 0.85 + 0.15 * sin(t * 2.3)


func cell() -> Vector2i:
	return Vector2i(position / 16)


## Hrdina blízko: skupina se k němu otočí a ukáže vykřičník. Nehoní ho, boj začne až dotykem.
func notice(hero: Vector2i, dex := 0) -> void:
	var d := hero - cell()
	var near := absi(d.x) + absi(d.y) <= notice_range(dex)
	$Alert.visible = near
	if near and $Sprite.texture and frames == Vector2i(4, 4):
		var dir := Vector2i(signi(d.x), 0) if absi(d.x) > absi(d.y) else Vector2i(0, signi(d.y))
		$Sprite.frame_coords.x = FACING_COL[dir]


## Skupina z tabulky: první je vedoucí (podle něj vypadá), ostatní jdou do stejného boje.
func set_group(ids: Array) -> void:
	enemy_id = ids[0]
	companions = PackedStringArray(ids.slice(1))
