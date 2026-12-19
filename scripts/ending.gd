extends CanvasLayer
## Konec kapitoly: několik stránek textu, titulky a volba hrát dál nebo ukončit hru (po kapitole 1 i přechod do kapitoly 2).

signal closed

const PAGES := ["END_1", "END_2", "END_3", "END_4", "END_CREDITS"]
const PAGES_2 := ["END2_1", "END2_2", "END2_3", "END2_4", "END2_CREDITS"]  ## konec kapitoly 2 (útěk z vesnice)

var pages: Array = PAGES
var next_chapter := true  ## nabídnout přechod do další kapitoly

var page := 0
var choice := ""  ## "chapter2" = pokračovat do kapitoly 2, "" = hrát dál ve vězení

@onready var text: Label = $Text
@onready var menu: HBoxContainer = $Menu


func _ready() -> void:
	hide()


func open(p: Array = PAGES, chapter_button := true) -> void:
	pages = p
	next_chapter = chapter_button
	choice = ""
	Sound.music("ending")
	page = 0
	show()
	_show_page()


func next() -> void:
	page = mini(page + 1, pages.size() - 1)
	_show_page()


func keep_playing() -> void:
	choice = ""
	hide()
	closed.emit()


func _show_page() -> void:
	text.text = tr(pages[page])
	text.add_theme_font_size_override("font_size", 8 if pages[page].ends_with("CREDITS") else 10)  # titulky jsou dlouhé
	for child in menu.get_children():
		menu.remove_child(child)
		child.queue_free()
	if page < pages.size() - 1:
		_add(tr("END_NEXT"), next)
	else:
		if next_chapter:
			_add(tr("END_CHAPTER2"), func():
				choice = "chapter2"
				hide()
				closed.emit())
		_add(tr("END_CONTINUE"), keep_playing)
		_add(tr("END_QUIT"), func(): get_tree().quit())
	menu.get_child(0).grab_focus()


func _add(label: String, callback: Callable) -> void:
	var b := Button.new()
	b.text = label
	b.add_theme_font_size_override("font_size", 10)
	b.pressed.connect(callback)
	menu.add_child(b)
