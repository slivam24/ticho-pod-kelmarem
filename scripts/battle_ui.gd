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
	_add_button(tr("MENU_BACK"), _main_menu)
	_focus()


func _unhandled_input(event: InputEvent) -> void:
	if visible and menu.get_child_count() > 0 and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_main_menu()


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
