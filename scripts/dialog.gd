extends CanvasLayer
## Dialogové okno: zobrazuje řádky (klíče překladů) jeden po druhém, potvrzení posouvá dál.
## S volbami: po posledním řádku nabídne tlačítka a místo finished vyšle chosen(index).

signal finished
signal chosen(index: int)

var lines: PackedStringArray
var choice_keys: PackedStringArray
var index := 0
var portrait: Texture2D  ## portrét mluvčího (nastaví main před start), null = bez portrétu

@onready var name_label: Label = $Panel/Name
@onready var text_label: Label = $Panel/Text
@onready var choice_box: VBoxContainer = $Choices


func _ready() -> void:
	add_to_group("modal")
	hide()


func start(speaker: String, keys: PackedStringArray, choices := PackedStringArray()) -> void:
	lines = _pages(keys)
	choice_keys = choices
	index = 0
	name_label.text = tr(speaker)
	$Portrait.texture = portrait
	$Portrait.visible = portrait != null
	text_label.text = lines[0]
	show()
	get_node("/root/Sound").sfx("talk")


func advance() -> void:
	if choice_box.get_child_count() > 0:
		return  # čeká na volbu
	index += 1
	if index < lines.size():
		text_label.text = lines[index]
	elif not choice_keys.is_empty():
		for i in choice_keys.size():
			var b := Button.new()
			b.text = tr(choice_keys[i])
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.add_theme_font_size_override("font_size", 10)
			b.pressed.connect(choose.bind(i))
			choice_box.add_child(b)
		choice_box.get_child(0).grab_focus()
	else:
		hide()
		finished.emit()


func choose(i: int) -> void:
	for child in choice_box.get_children():
		choice_box.remove_child(child)
		child.queue_free()
	hide()
	chosen.emit(i)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		advance()


## Dlouhé věty rozdělí na stránky po větách, ať se vejdou do okna (asi 110 znaků).
func _pages(keys: PackedStringArray) -> PackedStringArray:
	var out := PackedStringArray()
	for key in keys:
		var text := tr(key)
		if text.length() <= 110:
			out.append(text)
			continue
		var cur := ""
		for sentence in text.split(". "):
			var s: String = sentence if sentence.ends_with(".") or sentence.ends_with("?") or sentence.ends_with("!") or sentence.ends_with("\"") or sentence.ends_with("…") else sentence + "."
			if cur != "" and cur.length() + s.length() > 110:
				out.append(cur)
				cur = ""
			cur += (" " if cur != "" else "") + s
		out.append(cur)
	return out
