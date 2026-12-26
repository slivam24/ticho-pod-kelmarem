extends CanvasLayer
## Stálý HUD (docs: UI mimo boj): vlevo nahoře pruhy život, energie, mana s čísly, pod nimi stavy, zakázky a úkoly,
## vpravo nahoře zlaťáky, vlevo dole den, část dne a norma. V dialogu se HUD schová (hlášky dole zůstanou).

const BAR_W := 44
const BAR_H := 5
const COLORS := [Color(0.85, 0.2, 0.2), Color(0.95, 0.75, 0.2), Color(0.3, 0.5, 1.0)]
const DAY_BAR_W := 60.0
const LOW_ENERGY := 3  ## pod touto hodnotou pruh energie bliká (při 0 hrdina usne)

@onready var label: Label = $Quests
@onready var message: Label = $Message
@onready var bars: Control = $Bars
@onready var gold: Label = $Gold
@onready var day_label: Label = $Day
@onready var status: Label = $Status
@onready var list_bg: ColorRect = $ListBg
@onready var list: Label = $ListBg/List
var _font: Font
var day_bar: Control  ## lišta dne pod zlaťáky (kapitola 2): 7:00 až 23:00, slunce nebo měsíc ukazuje čas
var _blink := 0.0


func _ready() -> void:
	_font = ThemeDB.fallback_font
	bars.draw.connect(_draw_bars)
	day_bar = Control.new()
	day_bar.position = Vector2(256, 15)
	day_bar.size = Vector2(DAY_BAR_W, 7)
	day_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	day_bar.draw.connect(_draw_day_bar)
	add_child(day_bar)
	Quests.changed.connect(refresh)
	Day.changed.connect(refresh)
	Inventory.changed.connect(refresh)
	Village.changed.connect(refresh)
	Day.time_note.connect(func(key): show_message(tr(key)))
	Reputation.tier_changed.connect(func(_w, _t): _flush_notes.call_deferred())
	refresh()


func _process(delta: float) -> void:
	_blink += delta
	var dialog := get_node_or_null("../Dialog")
	var shown: bool = not (dialog and dialog.visible)
	for n in [bars, gold, label, day_label, status]:
		n.visible = shown
	day_bar.visible = shown and Village.chapter == 2
	label.visible = shown and not list_bg.visible  # otevřený seznam nahradí jednořádkový cíl
	if not shown:
		list_bg.hide()
	gold.text = tr("HUD_GOLD") % Inventory.gold
	bars.queue_redraw()


func _draw_bars() -> void:
	var c := Hero.c
	var rows := [[c.hp, c.max_hp], [c.energy, c.max_energy], [c.mana, c.max_mana]]
	for i in rows.size():
		var y := i * (BAR_H + 3)
		var cur: int = rows[i][0]
		var mx: int = maxi(1, rows[i][1])
		var col: Color = COLORS[i]
		if i == 1 and cur < LOW_ENERGY and fmod(_blink, 0.8) < 0.4:
			col = Color.WHITE
		bars.draw_rect(Rect2(0, y, BAR_W, BAR_H), Color(0, 0, 0, 0.7))
		bars.draw_rect(Rect2(1, y + 1, (BAR_W - 2) * clampf(float(cur) / mx, 0.0, 1.0), BAR_H - 2), col)
		bars.draw_string_outline(_font, Vector2(BAR_W + 3, y + BAR_H + 1), "%d/%d" % [cur, rows[i][1]], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, 2, Color.BLACK)
		bars.draw_string(_font, Vector2(BAR_W + 3, y + BAR_H + 1), "%d/%d" % [cur, rows[i][1]], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, col.lightened(0.3))


## Den od 7:00 do 23:00: světlý den, od 18:00 stmívání, od 20:00 noc; značka slunce (v noci měsíc) se posouvá s časem.
func _draw_day_bar() -> void:
	var x := func(m: float) -> float: return (m - Day.DAY_START) / float(Day.DAY_END - Day.DAY_START) * DAY_BAR_W
	day_bar.draw_rect(Rect2(-1, 1, DAY_BAR_W + 2, 5), Color(0, 0, 0, 0.7))
	for seg in [[Day.DAY_START, Day.DUSK - 60, Color("e0c060")], [Day.DUSK - 60, Day.NIGHT, Color("d07a40")], [Day.NIGHT, Day.DAY_END, Color("40407a")]]:
		day_bar.draw_rect(Rect2(x.call(seg[0]), 2, x.call(seg[1]) - x.call(seg[0]), 3), seg[2])
	var p: float = x.call(clampf(Day.clock, Day.DAY_START, Day.DAY_END))
	day_bar.draw_circle(Vector2(p, 3.5), 3.5, Color.BLACK)
	day_bar.draw_circle(Vector2(p, 3.5), 2.5, Color("fff3a0") if Day.clock < Day.NIGHT else Color("dfe6ee"))


func refresh() -> void:
	day_bar.queue_redraw()
	var part := tr("DAY_" + Day.phase().to_upper())
	if Village.chapter == 2:  # ve vesnici místo normy hlášení u starosty a dluh
		day_label.text = tr("VILLAGE_HUD") % [Day.day, Day.time_text(), Village.report_by()] + (tr("VILLAGE_HUD_DEBT") % Village.debt if Village.debt > 0 else "")
	else:
		day_label.text = tr("NORM_HUD_DONE") % [Day.day, part] if Day.norm_done \
				else tr("NORM_HUD") % [Day.day, part, Inventory.count("ore"), Day.norm]
	var tags := PackedStringArray()
	if Day.hungry:
		tags.append(tr("HUD_HUNGRY"))
	if Village.chapter == 2 and Day.tension() != "":
		tags.append(tr("TENSION_" + Day.tension().to_upper()))
	status.text = "\n".join(tags)
	# Cíl úvodu, pak úkoly, pak zakázky. V HUD jen první řádek a počet dalších, celý seznam na J.
	var lines := PackedStringArray()
	if Day.intro >= 1 and Day.intro < Day.INTRO_DONE:
		lines.append(tr("INTRO_GOAL_%d" % Day.intro))
	if Quests.valek_waiting():
		lines.append(tr("HUD_VALEK_WANTS"))
	for id in Quests.waiting():
		lines.append(preload("res://scripts/quest_log.gd").wants_line(id))
	for text in [Quests.active_text(), Orders.hud_text()]:
		if text:
			lines.append_array(text.split("\n"))
	label.text = (lines[0] + (tr("HUD_MORE") % (lines.size() - 1) if lines.size() > 1 else "")) if not lines.is_empty() else ""
	list.text = tr("HUD_LIST_TITLE") + "\n" + ("\n".join(lines) if not lines.is_empty() else tr("HUD_LIST_EMPTY"))
	list_bg.size.y = 6 + 9 * (list.text.count("\n") + 1)  # box jen tak velký, jak je seznam (uživatel 7. 12. 2026: úkoly překáží)
	var w := 0.0
	for line in list.text.split("\n"):
		w = maxf(w, list.get_theme_font("font").get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, list.get_theme_font_size("font_size")).x)
	list_bg.size.x = minf(w + 10, 312)
	list.size.x = list_bg.size.x - 8


## Celý seznam úkolů a zakázek (klávesa J), místo jednoho řádku.
func toggle_quests() -> void:
	list_bg.visible = not list_bg.visible


## Krátká hláška dole uprostřed (např. "Uloženo"). Přidá nevyzvednuté hlášky o změně reputace.
func show_message(text: String) -> void:
	var lines := PackedStringArray([text] if text else [])
	lines.append_array(Reputation.take_notes())
	text = "\n".join(lines)
	message.text = text
	message.show()
	await get_tree().create_timer(1.5 + lines.size() - 1).timeout  # +1 s za každý další řádek
	if message.text == text:
		message.hide()


## Změna stupně reputace, kterou neukázala žádná jiná hláška ve stejném snímku.
func _flush_notes() -> void:
	if not Reputation.notes.is_empty():
		show_message("")
