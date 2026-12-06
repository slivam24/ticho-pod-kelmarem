class_name Npc
extends Node2D
## Postava na mapě: blokuje pohyb a po interakci spustí dialog (klíče z translations/texts.csv).

## Sloupce spritesheetu Ninja Adventure podle směru pohledu.
const FACING_COL := {Vector2i.DOWN: 0, Vector2i.UP: 1, Vector2i.LEFT: 2, Vector2i.RIGHT: 3}

@export var speaker := ""
@export var lines: PackedStringArray
@export var quest_id := ""  ## když je vyplněné, dialog řídí úkol místo lines
@export var shop := false  ## obchodník: místo dialogu otevře obchod
@export var sprite: Texture2D  ## spritesheet 4 sloupce (dolů, nahoru, vlevo, vpravo) × řádky po 16 px
@export var faceset: Texture2D  ## portrét do dialogu
@export var color := Color(0.25, 0.45, 0.9)  ## barva, když postava sprite nemá (tunel, průvan)
@export var report_event := ""  ## rozhovor se počítá do úkolu s touto událostí
@export var event_lines: PackedStringArray  ## co řekne, když se rozhovor do úkolu započítá
@export var black_market_quest := ""  ## po dokončení tohoto úkolu otevře místo dialogu černý trh
@export var next_quest := ""  ## po dokončení quest_id řídí dialog tento úkol (když je dostupný)
@export var quests: PackedStringArray  ## víc úkolů jedné postavy (Valek): rozhovor řídí první rozpracovaný nebo nabídnutelný
@export_file("*.tscn") var door_map := ""  ## dveře (tunel): při běžícím door_quest vede na tuto mapu
@export var door_cell := Vector2i.ZERO
@export var door_quest := ""
@export var releases := false  ## předák: po úkolu s tunelem rozhodne o propuštění (konec kapitoly)
@export var takes_tails := false  ## stráž: vezme krysí ocasy, za každý reputace u stráží (pomoc strážím)
@export var workshop := false  ## dílenský mistr: úkoly stopy V, pak oprava a lekce (večer po normě)
@export var gone_after := ""  ## po dokončení tohoto úkolu na mapě není (Pištík odejde z uličky do kouta)
@export var open_quest := ""  ## sesuv: zmizí, jakmile hráč tento úkol přijme (skrýš v oblasti 3)
@export var only_phase := ""  ## rozvrh: "" vždy, "morning" jen do odevzdání normy, "evening" jen po něm (a při úvodní prohlídce dne 1)
@export var while_quest := ""  ## je tu, jen dokud tento úkol běží (stráž u mříže při úkolu 5)
@export var recap := false  ## předák: když nemá nic jiného, zopakuje odpovědi z úvodu (kdo je přeskočil)
@export var hide_on_tour := false  ## Jirka na svém místě: během úvodní prohlídky ho nahrazuje průvodce (Guide)


func _ready() -> void:
	update_presence()
	_day().changed.connect(update_presence)
	_quests().changed.connect(update_presence)
	$Body.color = color
	if sprite:
		$Sprite.texture = sprite
		$Sprite.hframes = 4 if sprite.get_width() >= 64 else 1  # jeden obrázek bez animace (tunel, průvan)
		$Sprite.vframes = sprite.get_height() / 16
		$Body.hide()


## Je postava teď na svém místě? Podle rozvrhu dne a úkolů (docs: mapa-tabora-a-dolu, Pohyb postav podle části dne).
func present() -> bool:
	var Quests = _quests()
	var Day = _day()
	if hide_on_tour and Day.tour():
		return false
	if gone_after and Quests.status(gone_after) == "done":
		return false
	if open_quest and Quests.status(open_quest) != "new":
		return false
	if while_quest and Quests.status(while_quest) != "active":
		return false
	match only_phase:
		"morning":
			return not Day.norm_done
		"evening":
			return Day.norm_done or Day.tour()
	return true


# Autoloady přes strom: na npc.gd odkazují testy (is Npc) dřív, než jsou autoloady známé.
func _day() -> Node:
	return get_node("/root/Day")


func _quests() -> Node:
	return get_node("/root/Quests")


## Nepřítomná postava není vidět, neblokuje a nedá se s ní mluvit.
func update_presence() -> void:
	if not is_inside_tree():
		return  # stará mapa při přechodu, už mimo strom
	visible = present()
	if visible:
		add_to_group("blocker")
	else:
		remove_from_group("blocker")


func cell() -> Vector2i:
	return Vector2i(position / 16)


## Otočí postavu daným směrem (při rozhovoru k hráči).
func face(dir: Vector2i) -> void:
	if sprite and $Sprite.hframes > 1:
		$Sprite.frame_coords = Vector2i(FACING_COL.get(dir, 0), 0)
