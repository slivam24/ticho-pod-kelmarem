extends CanvasLayer
## Dialogové okno: zobrazuje řádky (klíče překladů) jeden po druhém, potvrzení posouvá dál.
## S volbami: po posledním řádku nabídne tlačítka a místo finished vyšle chosen(index).

signal finished
signal chosen(index: int)

var lines: PackedStringArray
var choice_keys: PackedStringArray
var index := 0
var portrait: Texture2D  ## portrét mluvčího (nastaví main před start), null = bez portrétu
var portrait_speaker := ""  ## komu portrét patří: jiný mluvčí ho neukáže (jinak zůstával z minulého rozhovoru)
var history: Array = []  ## [mluvčí, text] všech řádků, nejnovější na konci (záložka Deník)
const HISTORY_MAX := 80

@onready var name_label: Label = $Panel/Name
@onready var text_label: Label = $Panel/Text
@onready var choice_box: GridContainer = $Choices  ## víc než 5 voleb ve dvou sloupcích (6 vlastností u požehnání), jinak pod sebou


func _ready() -> void:
	add_to_group("modal")
	hide()


## Dotykové ovládání: okno nahoře a volby pod ním, ať páčka a tlačítka dole nezakryjí text.
func set_top(top: bool) -> void:
	$Panel.position.y = 4 if top else 124
	choice_box.grow_vertical = Control.GROW_DIRECTION_END if top else Control.GROW_DIRECTION_BEGIN
	choice_box.position.y = 60
	choice_box.size.y = 0 if top else 62
	if not top:
		choice_box.offset_bottom = 122
	$Portrait.position.y = 60 if top else 84


func start(speaker: String, keys: PackedStringArray, choices := PackedStringArray()) -> void:
	lines = _pages(keys)
	choice_keys = choices
	for page in lines:
		_remember(tr(speaker), page)
	index = 0
	name_label.text = tr(speaker)
	$Portrait.texture = portrait
	$Portrait.visible = portrait != null and speaker == portrait_speaker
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
		choice_box.columns = 2 if choice_keys.size() > 5 else 1
		for i in choice_keys.size():
			var b := Button.new()
			b.text = tr(choice_keys[i])
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART  # dlouhá volba se zalomí, místo aby se rozšířila pod portrét
			b.add_theme_font_size_override("font_size", 8)
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.pressed.connect(choose.bind(i))
			choice_box.add_child(b)
		choice_box.size.y = 0  # vynutí přepočet výšky: podruhé se nabídka sama nezvětšila a čtvrtá volba spadla přes text dialogu
		if choice_box.grow_vertical == Control.GROW_DIRECTION_BEGIN:
			choice_box.position.y = minf(60, 122 - choice_box.size.y)
		choice_box.get_child(0).grab_focus()
	else:
		hide()
		finished.emit()


func choose(i: int) -> void:
	if i < choice_keys.size():
		_remember(tr("LOG_YOU"), "› " + tr(choice_keys[i]))
	for child in choice_box.get_children():
		choice_box.remove_child(child)
		child.queue_free()
	hide()
	chosen.emit(i)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		advance()


func _remember(who: String, text: String) -> void:
	history.append([who, text])
	if history.size() > HISTORY_MAX:
		history.remove_at(0)


## Dlouhý text rozdělí na stránky po větách (a příliš dlouhou větu po slovech), ať se vejde do okna.
## Měří v pixelech přímo v textovém poli, takže sedí i na skládané texty (odměny, jména předmětů).
func _pages(keys: PackedStringArray) -> PackedStringArray:
	var out := PackedStringArray()
	for key in keys:
		var text := tr(key)
		if _fits(text):
			out.append(text)
			continue
		var cur := ""
		for piece in _sentences(text):
			for word in ([piece] if _fits(piece) else piece.split(" ")):
				var next: String = word if cur == "" else cur + " " + word
				if cur != "" and not _fits(next):
					out.append(cur)
					next = word
				cur = next
		out.append(cur)
	return out


func _sentences(text: String) -> PackedStringArray:
	var out := PackedStringArray()
	var parts := text.split(". ")
	for i in parts.size():
		out.append(parts[i] + ("." if i < parts.size() - 1 else ""))
	return out


func _fits(text: String) -> bool:
	text_label.text = text
	return text_label.get_line_count() <= text_label.get_visible_line_count()
