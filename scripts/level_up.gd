extends CanvasLayer
## Nová úroveň: hráč rozdělí dílčí body do vlastností (4 body = +1, nejvýš +5).

signal done

const STATS := ["sil", "obr", "odl", "int", "mdr", "cha"]

@onready var title: Label = $Panel/Title
@onready var menu: GridContainer = $Panel/Menu
@onready var detail: Label = $Panel/Detail
@onready var stat_name: Label = $Panel/Name

const Help = preload("res://scripts/help.gd")


func _ready() -> void:
	add_to_group("modal")
	hide()


## Zavolat jen když Hero.pending_points() > 0, pak počkat na signál done.
func open() -> void:
	show()
	_build()


func choose(stat: String) -> void:
	Hero.add_point(stat)
	if Hero.pending_points() > 0:
		_build()
	else:
		hide()
		done.emit()


func _build() -> void:
	title.text = tr("LEVEL_UP") % [Hero.level(), Hero.pending_points()]
	for child in menu.get_children():
		menu.remove_child(child)
		child.queue_free()
	for stat in STATS:
		var b := Button.new()
		b.text = "%s %+d  (%d/%d)" % [tr("STAT_" + stat.to_upper()), Hero.mod(stat),
				Hero.points.get(stat, 0) % Hero.POINTS_PER_MOD, Hero.POINTS_PER_MOD]
		b.add_theme_font_size_override("font_size", 8)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.disabled = Hero.mod(stat) >= Hero.MAX_MOD
		b.pressed.connect(choose.bind(stat))
		b.focus_entered.connect(func(): stat_name.text = tr("STAT_" + stat.to_upper()); detail.text = tr("HELP_AFFECTS") + " " + tr("HELP_STAT_" + stat.to_upper()) + "\n" + Help.stat_preview(stat))
		menu.add_child(b)
	for child in menu.get_children():
		if not child.disabled:
			child.grab_focus()
			break
