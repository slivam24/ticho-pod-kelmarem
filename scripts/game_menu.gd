extends CanvasLayer
## Úvodní menu po spuštění (Pokračovat, Nová hra, Načíst, Konec) a pauza na Esc (Pokračovat, Uložit, Načíst, Hlavní menu).
## Pozice: 0 = automatické uložení (každé ráno), 1 až 3 ruční. Ukládat jde jen v ubikaci (docs: design-dokument, Ovládání, menu a ukládání).
## run() vrátí [akce, pozice]; ukládání a načítání samo dělá main.

signal picked(result: Array)

const SLOTS := 3
const PLACES := {"kancelar": "PLACE_OFFICE", "prison": "PLACE_YARD", "ubikace": "PLACE_QUARTERS", "jidelna": "PLACE_CANTEEN",
	"dilna": "PLACE_WORKSHOP", "kout_goblina": "PLACE_CORNER", "mine": "PLACE_MINE1", "mine2": "PLACE_MINE2", "mine3": "PLACE_MINE3", "dungeon": "PLACE_TUNNEL",
	"vesnice": "PLACE_VILLAGE", "hajovna": "PLACE_HOME", "radnice": "PLACE_HALL", "hostinec": "PLACE_INN", "obchod": "PLACE_SHOP", "kovarna": "PLACE_SMITHY", "kozeluzna": "PLACE_TANNERY", "bylinkarka": "PLACE_HERBALIST", "les": "PLACE_FOREST", "dul": "PLACE_CIVIL_MINE", "dul_2": "PLACE_CIVIL_MINE2", "dul_3": "PLACE_CIVIL_MINE3"}

var dir := "user://"  ## testy si dají vlastní předponu, aby nepřepsaly hráčovy pozice
var mode := "title"  ## "title" nebo "pause"
var can_save := false
var title: Label
var subtitle: Label
var list: VBoxContainer
var note: Label
var _confirm := -1  ## pozice, kterou hráč chce přepsat (druhý Enter potvrdí)
var _on_slots := false


func _ready() -> void:
	add_to_group("modal")
	layer = 90
	process_mode = Node.PROCESS_MODE_ALWAYS
	var bg := ColorRect.new()
	bg.color = Color(0.06, 0.05, 0.08, 1)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	title = _label(Vector2(0, 24), 16, Color(1, 0.85, 0.4))
	subtitle = _label(Vector2(0, 46), 8, Color(0.7, 0.7, 0.75))
	list = VBoxContainer.new()
	list.position = Vector2(50, 58)
	list.size = Vector2(220, 90)
	list.add_theme_constant_override("separation", 2)
	add_child(list)
	note = _label(Vector2(0, 166), 8, Color(0.6, 0.6, 0.65))
	hide()


## Otevře menu a počká na volbu. Vrátí [akce, pozice]: continue, new, load, save, resume, title, quit.
func run(mode_: String, can_save_ := false) -> Array:
	mode = mode_
	can_save = can_save_
	show()
	_main_page()
	var r: Array = await picked
	hide()
	return r


func slot_path(i: int) -> String:
	return dir + ("autosave.json" if i == 0 else "save_%d.json" % i)


## Údaje o uložené hře (den, úroveň, místo, čas uložení) nebo {} když pozice je prázdná či vadná.
func slot_info(i: int) -> Dictionary:
	if not FileAccess.file_exists(slot_path(i)):
		return {}
	var data = JSON.parse_string(FileAccess.get_file_as_string(slot_path(i)))
	return data.get("meta", {}) if data is Dictionary and data.get("meta") is Dictionary else {}


## Nejnověji uložená pozice, -1 když žádná není.
func latest_slot() -> int:
	var best := -1
	for i in SLOTS + 1:
		var info := slot_info(i)
		if not info.is_empty() and (best < 0 or info.get("unix", 0) > slot_info(best).get("unix", 0)):
			best = i
	return best


func slot_text(i: int) -> String:
	var info := slot_info(i)
	var label := tr("SLOT_AUTO") if i == 0 else tr("SLOT_N") % i
	if info.is_empty():
		return label + ": " + tr("SLOT_EMPTY")
	return label + ": " + tr("SLOT_INFO") % [info.get("day", 1), info.get("level", 1), tr(PLACES.get(info.get("place", ""), "PLACE_YARD")), _short_time(str(info.get("time", "")))]


## "2026-12-06 17:29" → "6. 12. 17:29"
func _short_time(t: String) -> String:
	if t.length() < 16:
		return t
	return "%d. %d. %s" % [t.substr(8, 2).to_int(), t.substr(5, 2).to_int(), t.substr(11, 5)]


func _main_page() -> void:
	_confirm = -1
	_on_slots = false
	title.text = tr("GAME_TITLE") if mode == "title" else tr("PAUSE_TITLE")
	subtitle.text = tr("GAME_SUBTITLE") if mode == "title" else ""
	note.text = tr("PAUSE_SAVE_WHERE_K2" if Village.chapter == 2 else "PAUSE_SAVE_WHERE") if mode == "pause" and not can_save else ""
	_clear()
	if mode == "title":
		if latest_slot() >= 0:
			var info := slot_info(latest_slot())
			_button(tr("MENU_CONTINUE_INFO") % [info.get("day", 1), tr(PLACES.get(info.get("place", ""), "PLACE_YARD"))], func(): picked.emit(["continue", latest_slot()]))
		_button(tr("MENU_NEW"), _new_page)
		_button(tr("MENU_LOAD"), _slots_page.bind("load"))
		_button(tr("MENU_HELP"), _help)
		_button(tr("MENU_VOLUME"), _volume_page)
		if not OS.has_feature("web"):
			_button(tr("MENU_QUIT"), func(): picked.emit(["quit", -1]))
	else:
		_button(tr("MENU_RESUME"), func(): picked.emit(["resume", -1]))
		var save := _button(tr("MENU_SAVE"), _slots_page.bind("save"))
		save.disabled = not can_save
		_button(tr("MENU_LOAD"), _slots_page.bind("load"))
		_button(tr("MENU_HELP"), _help)
		_button(tr("MENU_VOLUME"), _volume_page)
		_button(tr("MENU_TO_TITLE"), func(): picked.emit(["title", -1]))
	_focus_first()


## Nová hra: od začátku, nebo rovnou kapitolou 2 s připraveným hrdinou (uživatel 10. 12. 2026).
func _new_page() -> void:
	_on_slots = true  # Esc vrátí na hlavní stránku
	title.text = tr("MENU_NEW")
	subtitle.text = ""
	note.text = tr("MENU_CHAPTER2_NOTE")
	_clear()
	_button(tr("MENU_CHAPTER1"), func(): picked.emit(["new", -1]))
	_button(tr("MENU_CHAPTER2"), func(): picked.emit(["chapter2", -1]))
	_button(tr("MENU_BACK"), _main_page)
	_focus_first()


func _slots_page(action: String) -> void:
	_confirm = -1
	_on_slots = true
	title.text = tr("MENU_SAVE" if action == "save" else "MENU_LOAD")
	subtitle.text = ""
	note.text = tr("SLOTS_HINT")
	_clear()
	for i in range(0 if action == "load" else 1, SLOTS + 1):
		var b := _button(slot_text(i), _slot_pressed.bind(action, i))
		b.disabled = action == "load" and slot_info(i).is_empty()
	_button(tr("MENU_BACK"), _main_page)
	_focus_first()


## Hlasitost hudby a zvuků: Enter přidá 10 % (po 100 % zpět na 0), šipky vlevo a vpravo ubírají a přidávají.
func _volume_page(focus := 0) -> void:
	_on_slots = true  # Esc vrátí na hlavní stránku
	title.text = tr("MENU_VOLUME")
	subtitle.text = ""
	note.text = tr("VOLUME_HINT")
	_clear()
	_button(tr("VOLUME_MUSIC") % roundi(Sound.music_volume * 100), _step_volume.bind(0, 0.1, true))
	_button(tr("VOLUME_SFX") % roundi(Sound.sfx_volume * 100), _step_volume.bind(1, 0.1, true))
	_button(tr("ARROW_CRAFT") % tr("ARROW_ON" if Sound.craft_arrow else "ARROW_OFF"), func():
		Sound.craft_arrow = not Sound.craft_arrow
		Sound.save_settings()
		_volume_page(2))
	_button(tr("RESULT_WINDOW") % tr("RESULT_FULL" if Sound.result_full else "RESULT_SHORT"), func():
		Sound.result_full = not Sound.result_full
		Sound.save_settings()
		_volume_page(3))
	_button(tr("MENU_BACK"), _main_page)
	list.get_child(focus).grab_focus()


func _step_volume(which: int, step: float, wrap := false) -> void:
	var v: Array = [Sound.music_volume, Sound.sfx_volume]
	v[which] += step
	if wrap and v[which] > 1.05:
		v[which] = 0.0
	Sound.set_volume(v[0], v[1])
	if which == 1:
		Sound.sfx("coin")  # ukázka hlasitosti zvuků
	_volume_page(which)


func _slot_pressed(action: String, i: int) -> void:
	if action == "save" and not slot_info(i).is_empty() and _confirm != i:
		_confirm = i  # obsazená pozice: druhý Enter ji přepíše
		note.text = tr("SLOT_OVERWRITE") % i
		return
	picked.emit([action, i])


func _unhandled_input(event: InputEvent) -> void:
	if visible and title.text == tr("MENU_VOLUME") and (event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right")):
		var i := list.get_children().find(get_viewport().gui_get_focus_owner())
		if i in [0, 1]:
			get_viewport().set_input_as_handled()
			_step_volume(i, 0.1 if event.is_action_pressed("ui_right") else -0.1)
			return
	if not visible or not event.is_action_pressed("ui_cancel"):
		return
	get_viewport().set_input_as_handled()
	if _on_slots:
		_main_page()  # ze seznamu pozic zpět
	elif mode == "pause":
		picked.emit(["resume", -1])


func _clear() -> void:
	for child in list.get_children():
		list.remove_child(child)
		child.queue_free()


func _focus_first() -> void:
	for b in list.get_children():
		if not b.disabled:
			b.grab_focus()
			return


func _button(text: String, on_press: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.clip_text = true
	b.add_theme_font_size_override("font_size", 8)
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.3, 0.26, 0.12) if state == "focus" else Color(0.13, 0.12, 0.16)
		style.border_color = Color(1, 0.85, 0.4) if state == "focus" else Color(0.3, 0.28, 0.35)
		style.set_border_width_all(1)
		style.set_content_margin_all(3)
		style.content_margin_top = 2  # šest položek pauzy (s Nápovědou) se musí vejít nad poznámku
		style.content_margin_bottom = 2
		b.add_theme_stylebox_override(state, style)
	b.pressed.connect(on_press)
	list.add_child(b)
	return b


func _label(pos: Vector2, font_size: int, color: Color) -> Label:
	var l := Label.new()
	l.position = pos
	l.size = Vector2(320, font_size + 6)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	add_child(l)
	return l


## Nápověda z úvodního menu i z pauzy (bez záložek menu hrdiny), po zavření zpět na hlavní stránku.
func _help() -> void:
	var book: Node = get_parent().help_book
	hide()
	book.open(false)
	await book.closed
	show()
	_main_page()
	list.get_child(list.get_children().find_custom(func(b): return b.text == tr("MENU_HELP"))).grab_focus()
