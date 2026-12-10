extends CanvasLayer
## Obrazovka boje: menu Schopnost / Předmět / Útěk, záznam boje, tahy nepřátel automaticky.

signal ended(outcome: String)

var battle: Battle
var delay := 0.6  ## pauza mezi tahy nepřátel (s), testy ji nastaví na 0
var lines := PackedStringArray()

@onready var enemies_label: Label = $Enemies
@onready var log_label: Label = $Log
@onready var stats_label: Label = $Stats
@onready var menu: GridContainer = $Menu


func _ready() -> void:
	hide()


func start(b: Battle) -> void:
	battle = b
	b.damaged.connect(_on_damaged)
	lines = PackedStringArray()
	show()
	var names := PackedStringArray()
	for f in b.foes(hero()):
		names.append(tr(f.name_key))
	_log([tr("LOG_START") % ", ".join(names)])
	_advance()


func hero() -> Combatant:
	return battle.fighters[0]


func choose_ability(id: String) -> void:
	var targets := battle.foes(hero())
	if CombatData.ABILITIES[id].target == "enemy" and targets.size() > 1:
		_clear_menu()
		for f in targets:
			_add_button("%s %d/%d" % [tr(f.name_key), f.hp, f.max_hp], func(): _act(battle.use(id, f), "magic"))
		_add_button(tr("MENU_BACK"), _ability_menu)
		_focus()
	else:
		_act(battle.use(id), "heal" if CombatData.ABILITIES[id].kind == "heal" else "magic")


func flee() -> void:
	_act(battle.flee())


func _act(out: PackedStringArray, sound := "") -> void:
	if sound:
		Sound.sfx(sound)
	_log(out)
	_advance()


## Odehraje tahy nepřátel, dokud není na tahu hrdina nebo boj neskončí.
func _advance() -> void:
	_clear_menu()
	_refresh()
	while battle.outcome == "" and battle.current().side == 1:
		await get_tree().create_timer(delay).timeout
		Sound.sfx("hit")
		_log(battle.enemy_turn())
		_refresh()
	if battle.outcome != "":
		await get_tree().create_timer(delay * 2).timeout
		hide()
		ended.emit(battle.outcome)
		return
	_main_menu()


func _main_menu() -> void:
	_clear_menu()
	_add_button(tr("MENU_ABILITY"), _ability_menu)
	_add_button(tr("MENU_ITEM"), _item_menu)
	_add_button(tr("MENU_FLEE"), flee)
	_focus()


func _ability_menu() -> void:
	_clear_menu()
	for id in hero().abilities:
		var ab: Dictionary = CombatData.ABILITIES[id]
		var text := "%s E%d M%d" % [tr(ab.name), CombatData.energy_cost(id), CombatData.mana_cost(id)]
		if hero().cooldowns.get(id, 0) > 0:
			text += " (%d)" % hero().cooldowns[id]
		_add_button(text, choose_ability.bind(id)).disabled = not battle.can_use(hero(), id)
	if hero().abilities.size() < 6:  # se 6 schopnostmi se tlačítko nevejde, zpět vede klávesa Zpět (Esc)
		_add_button(tr("MENU_BACK"), _main_menu)
	_focus()


func _unhandled_input(event: InputEvent) -> void:
	if not visible or menu.get_child_count() == 0:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_main_menu()
		return
	for pair in [["potion_heal", "potion_healing"], ["potion_energy", "potion_energy"], ["potion_mana", "potion_mana"]]:
		if event.is_action_pressed(pair[0]) and Inventory.count(pair[1]) > 0:  # rychlý lektvar stojí tah jako Předmět
			get_viewport().set_input_as_handled()
			if ItemData.is_full(pair[1], battle.current()):  # plno: lektvar ani tah se neztratí
				_log([tr("ITEM_FULL")])
				return
			_act(battle.use_item(pair[1], Inventory), "heal")
			return


func _add_button(text: String, callback: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", 10)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(callback)
	menu.add_child(b)
	return b


func _clear_menu() -> void:
	for child in menu.get_children():
		menu.remove_child(child)
		child.queue_free()


func _focus() -> void:
	for child in menu.get_children():
		if not child.disabled:
			child.grab_focus()
			return


func _refresh() -> void:
	var rows := PackedStringArray()
	for f in battle.fighters:
		if f.side == 1:
			rows.append("%s  %d/%d" % [tr(f.name_key), f.hp, f.max_hp])
	enemies_label.text = "   ".join(rows)  # jeden řádek, ať nepřekrývá záznam boje
	var h := hero()
	stats_label.text = tr("STATS") % [h.level, h.hp, h.max_hp, h.energy, h.max_energy, h.mana, h.max_mana]


func _log(out: PackedStringArray) -> void:
	lines.append_array(out)
	while lines.size() > 4:
		lines.remove_at(0)
	log_label.text = "\n".join(lines)


func _item_menu() -> void:
	var usable := Inventory.consumables()
	if usable.is_empty():
		_log([tr("MENU_NO_ITEMS")])
		return
	_clear_menu()
	for id in usable:
		_add_button("%s ×%d" % [tr(ItemData.ITEMS[id].name), Inventory.count(id)], choose_item.bind(id))
	_add_button(tr("MENU_BACK"), _main_menu)
	_focus()


func choose_item(id: String) -> void:
	_act(battle.use_item(id, Inventory), "heal")


## Odezva zásahu: číslo nad cílem (nepřítel v horním řádku, hrdina u svých pruhů), u hrdiny červené probliknutí,
## u kritického zásahu třesení obrazovky (rozhodl uživatel 6. 12. 2026).
func _on_damaged(target: Combatant, amount: int, crit: bool) -> void:
	if not is_inside_tree():
		return
	var foes := battle.fighters.filter(func(f): return f.side == 1)
	var pos := Vector2(40, 86)
	if target.side == 1:
		var i := foes.find(target)
		pos = Vector2(30 + 300.0 * (i + 0.5) / maxf(foes.size(), 1) - 20, 8)
	var l := Label.new()
	l.text = ("-%d!" if crit else "-%d") % amount
	l.position = pos
	l.add_theme_font_size_override("font_size", 12 if crit else 10)
	l.add_theme_color_override("font_color", Color(1, 0.35, 0.3) if target.side == 0 else (Color(1, 0.85, 0.2) if crit else Color.WHITE))
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 3)
	add_child(l)
	var tw := create_tween()
	tw.tween_property(l, "position:y", pos.y - 10, 0.6)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.6).set_delay(0.2)
	tw.tween_callback(l.queue_free)
	if target.side == 0:
		var flash := ColorRect.new()
		flash.color = Color(1, 0.1, 0.1, 0.35)
		flash.set_anchors_preset(Control.PRESET_FULL_RECT)
		flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(flash)
		create_tween().tween_property(flash, "modulate:a", 0.0, 0.2).finished.connect(flash.queue_free)
	if crit:
		var shake := create_tween()
		for i in 6:
			shake.tween_property(self, "offset", Vector2(randf_range(-3, 3), randf_range(-2, 2)), 0.04)
		shake.tween_property(self, "offset", Vector2.ZERO, 0.04)
