class_name MenuTabs
## Záložky jednoho menu nahoře na obrazovkách Batoh, Postava, Schopnosti, Úkoly a Deník (rozhodl uživatel 6. 12. 2026).
## Q / E přepíná na předchozí a další záložku, Tab na další. Menu otevírá a přepíná Controls.open_menu.

const NAMES := ["TAB_BAG", "TAB_CHARACTER", "TAB_STATS", "TAB_ABILITIES", "TAB_QUESTS", "TAB_TALK", "TAB_HELP"]
const ACTIVE := Color(1, 0.85, 0.4)
const IDLE := Color(0.5, 0.5, 0.55)


## Lišta záložek v levém horním rohu obrazovky, active = index záložky. names = vlastní záložky (obchod, dílna).
static func make(parent: Node, active: int, names: Array = NAMES) -> HBoxContainer:
	var bar := HBoxContainer.new()
	bar.position = Vector2(6, 2)
	bar.add_theme_constant_override("separation", 10)
	for i in names.size():
		var l := Label.new()
		l.text = ("[%s]" if i == active else "%s") % TranslationServer.translate(names[i])
		l.add_theme_font_size_override("font_size", 8)
		l.add_theme_color_override("font_color", ACTIVE if i == active else IDLE)
		bar.add_child(l)
	var hint := Label.new()
	hint.text = TranslationServer.translate("TAB_HINT")
	hint.add_theme_font_size_override("font_size", 8)
	hint.add_theme_color_override("font_color", IDLE)
	bar.add_child(hint)
	parent.add_child(bar)
	return bar


## Směr přepnutí: -1 (Q, LB), +1 (E, RB, Tab, Y), 0 jiná klávesa. Akce zakládá Controls.bind_inputs.
static func direction(event: InputEvent) -> int:
	if event.is_action_pressed("menu"):
		return 1
	if event.is_action_pressed("tab_prev"):
		return -1
	if event.is_action_pressed("tab_next"):
		return 1
	return 0
