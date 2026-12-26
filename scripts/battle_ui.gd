extends CanvasLayer
## Obrazovka boje (rozvržení B, schválil uživatel 20. 12. 2026): nahoře záznam posledních tahů, uprostřed aréna se sprity
## (hrdina vlevo, nepřátelé vpravo, pruhy života pod nimi), dole tři okna: nepřátelé | hrdina | menu.
## Tahy nepřátel se hrají samy. Každá akce má animaci a nad cílem vyskočí, co se stalo (poškození, minutí, léčení, odolnost).
## S delay 0 (testy a roboti) se nic neanimuje.

signal ended(outcome: String)

const ARENA_TOP := 31.0
const PANEL_Y := 124.0
const CREAM := Color("e8d8b0")
const GOLD := Color("ffe070")
const FOE_TEXT := Color("ffb8a8")
const GREY := Color("6a6470")
const GREEN := Color("7ee08a")
const ELEM_COLOR := {"air": Color("fff3a0"), "water": Color("5a9aff"), "earth": Color("b08a5a")}
const HERO_LOOK := "res://assets/own/hero/zaklad/SpriteSheet.png"
const HERO_SLOTS := [Vector2(70, 110), Vector2(34, 86), Vector2(34, 118)]  ## hrdina, pak spojenci za ním
const FOE_SLOTS := [  ## místa nepřátel (střed chodidel) podle jejich počtu
	[Vector2(240, 104)],
	[Vector2(212, 92), Vector2(276, 112)],
	[Vector2(200, 84), Vector2(268, 76), Vector2(240, 114)],
	[Vector2(190, 80), Vector2(250, 72), Vector2(214, 114), Vector2(282, 110)],
]

var battle: Battle
var delay := 0.6  ## pauza mezi tahy nepřátel (s), testy ji nastaví na 0
var lines := PackedStringArray()  ## záznam boje: jeden tah = jeden řádek
var events: Array = []  ## [cíl, druh, množství] z právě odehrané akce (signál Battle.shown)
var views := {}  ## Combatant -> {sprite, base, foot, top, bar, ring, grid, enemy, phase}
var foe_rows: Array = []  ## [nepřítel, tlačítko, pruh] v levém okně
var targeting := ""  ## schopnost, které se vybírá cíl
var clock := 0.0

var floor_rect: ColorRect
var foe_box: Control  ## řádky nepřátel v levém okně (při výběru cíle tlačítka)
var arena: Node2D
var fx: Node2D
var log_label: RichTextLabel
var menu: VBoxContainer
var scroll: ScrollContainer
var more: Polygon2D
var cost_label: Label
var hero_name: Label
var hero_bars: Array = []  ## [pruh, číslo] pro život, energii, manu
var turn_mark: Polygon2D
var aim_mark: Polygon2D


func _ready() -> void:
	_rect(self, Rect2(0, 0, 320, 180), Color("1d1a22"))
	floor_rect = _rect(self, Rect2(0, 44, 320, 80), Color("2b2530"))
	arena = Node2D.new()
	add_child(arena)
	turn_mark = _triangle(GOLD)
	aim_mark = _triangle(Color("ff7a5a"))
	fx = Node2D.new()
	add_child(fx)
	_rect(self, Rect2(0, 0, 320, ARENA_TOP), Color(0, 0, 0, 0.6))
	log_label = RichTextLabel.new()
	log_label.bbcode_enabled = true
	log_label.scroll_following = true
	log_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	log_label.position = Vector2(4, 0)
	log_label.size = Vector2(312, ARENA_TOP)
	log_label.add_theme_font_size_override("normal_font_size", 8)
	log_label.add_theme_constant_override("line_separation", -2)
	log_label.get_v_scroll_bar().modulate.a = 0.0
	add_child(log_label)
	_window(Rect2(0, PANEL_Y, 106, 56))
	foe_box = Control.new()
	foe_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(foe_box)
	_window(Rect2(106, PANEL_Y, 100, 56))
	hero_name = _label(self, "", Vector2(110, 124), GOLD)
	for i in 3:
		_label(self, tr(["BATTLE_HP", "BATTLE_EN", "BATTLE_MP"][i]), Vector2(110, 134 + i * 13))
		var num := _label(self, "", Vector2(160, 134 + i * 13), Color.WHITE, 8, 42, HORIZONTAL_ALIGNMENT_RIGHT)
		hero_bars.append([_bar(self, Vector2(119, 140 + i * 13), 42, [Color("e05a4a"), Color("f0c040"), Color("5a8cff")][i]), num])
	_window(Rect2(206, PANEL_Y, 114, 56))
	scroll = ScrollContainer.new()
	scroll.position = Vector2(209, 127)
	scroll.size = Vector2(108, 36)
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	add_child(scroll)
	menu = VBoxContainer.new()
	menu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	menu.add_theme_constant_override("separation", 0)
	scroll.add_child(menu)
	more = Polygon2D.new()
	more.polygon = PackedVector2Array([Vector2(308, 161), Vector2(314, 161), Vector2(311, 164)])
	more.color = CREAM
	add_child(more)
	_rect(self, Rect2(210, 165, 106, 1), Color("4a4050"))
	cost_label = _label(self, "", Vector2(211, 164), Color("a8d8ea"), 8, 104)
	hide()


func start(b: Battle) -> void:
	battle = b
	b.shown.connect(_on_shown)
	lines = PackedStringArray()
	events = []
	targeting = ""
	_build_arena()
	show()
	var names := PackedStringArray()
	for f in b.foes(hero()):
		names.append(tr(f.name_key))
	var out := [tr("LOG_START") % ", ".join(names)]
	for f in b.foes(hero()):
		if CombatData.ENEMIES.get(f.id, {}).get("unknown", false):
			out.append(tr("LOG_TOO_STRONG") % tr(f.name_key))
	_log(PackedStringArray(out))
	_advance()


## Nepřítel o mnoho silnější (Temný lovec): bez pruhu života.
func _unknown(f: Combatant) -> bool:
	return CombatData.ENEMIES.get(f.id, {}).get("unknown", false)


func hero() -> Combatant:
	return battle.fighters[0]


func choose_ability(id: String) -> void:
	var targets := battle.foes(hero())
	if CombatData.ABILITIES[id].target == "enemy" and targets.size() > 1:
		_clear_menu()
		targeting = id
		_add_button(tr("MENU_BACK"), _ability_menu)
		cost_label.text = tr("BATTLE_TARGET")
		for row in foe_rows:
			row[1].focus_mode = Control.FOCUS_ALL if row[0].alive() else Control.FOCUS_NONE
		for row in foe_rows:
			if row[0].alive():
				row[1].grab_focus()
				break
	else:
		_act(battle.use(id), "heal" if CombatData.ABILITIES[id].kind == "heal" else "magic")


func flee() -> void:
	_act(battle.flee())


func choose_item(id: String) -> void:
	_act(battle.use_item(id, Inventory), "heal")


## Hrdinova akce (už spočítaná v Battle): odehraje ji a pustí tahy nepřátel. Menu zmizí hned, ať akci nikdo nezopakuje.
func _act(out: PackedStringArray, sound := "") -> void:
	_clear_menu()
	_end_targeting()
	if sound:
		Sound.sfx(sound)
	await _play(out)
	_advance()


## Odehraje tahy nepřátel, dokud není na tahu hrdina nebo boj neskončí.
func _advance() -> void:
	_clear_menu()
	_refresh()
	while battle.outcome == "" and battle.current().side == 1:
		await get_tree().create_timer(delay).timeout
		Sound.sfx("hit")
		await _play(battle.enemy_turn())
	if battle.outcome != "":
		await get_tree().create_timer(delay * 2).timeout
		hide()
		ended.emit(battle.outcome)
		return
	_main_menu()


func _main_menu() -> void:
	_clear_menu()
	_end_targeting()
	_add_button(tr("MENU_ABILITY"), _ability_menu)
	_add_button(tr("MENU_ITEM"), _item_menu)
	_add_button(tr("MENU_FLEE"), flee)
	_focus()


func _ability_menu() -> void:
	_clear_menu()
	_end_targeting()
	for id in hero().abilities:
		var b := _add_button(tr(CombatData.ABILITIES[id].name), choose_ability.bind(id), _ability_cost(id))
		b.disabled = not battle.can_use(hero(), id)
	_add_button(tr("MENU_BACK"), _main_menu)
	_focus()


func _ability_cost(id: String) -> String:
	if hero().cooldowns.get(id, 0) > 0:
		return tr("BATTLE_COOLDOWN") % hero().cooldowns[id]
	if not battle.has_needs(hero(), id):
		return tr("BATTLE_NEEDS")
	return tr("BATTLE_COST") % [CombatData.energy_cost(id), CombatData.mana_cost(id)]


func _item_menu() -> void:
	var usable := Inventory.consumables()
	if usable.is_empty():
		_log([tr("MENU_NO_ITEMS")])
		return
	_clear_menu()
	for id in usable:
		_add_button("%s ×%d" % [tr(ItemData.ITEMS[id].name), Inventory.count(id)], choose_item.bind(id), tr("BATTLE_ITEM_COST"))
	_add_button(tr("MENU_BACK"), _main_menu)
	_focus()


func _unhandled_input(event: InputEvent) -> void:
	if not visible or menu.get_child_count() == 0:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if targeting:
			_ability_menu()
		else:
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


func _process(delta: float) -> void:
	if not visible or battle == null:
		return
	clock += delta
	for f in views:  # v klidu se postavy pohupují, každá v jiném rytmu
		var v: Dictionary = views[f]
		v.sprite.offset.y = -1.0 if f.alive() and sin(clock * 2.6 + v.phase) > 0.0 else 0.0
	var bob := 1.0 if sin(clock * 6.0) > 0.0 else 0.0
	turn_mark.offset.y = bob
	aim_mark.offset.y = bob
	more.visible = menu.size.y > scroll.size.y + 1 and scroll.scroll_vertical < menu.size.y - scroll.size.y - 1


# --- Aréna ---

func _build_arena() -> void:
	for c in arena.get_children() + fx.get_children():
		c.get_parent().remove_child(c)
		c.queue_free()
	for c in foe_box.get_children():
		c.queue_free()
	foe_rows.clear()
	views.clear()
	var outdoor: bool = get_parent() != null and get_parent().get("map") != null and get_parent().map.scene_file_path.contains("les")
	floor_rect.color = Color("27301f") if outdoor else Color("2b2530")
	var friends := battle.fighters.filter(func(f): return f.side == 0)
	var foes := battle.fighters.filter(func(f): return f.side == 1)
	var big := 3 if foes.size() <= 2 else 2
	for i in friends.size():
		_add_view(friends[i], HERO_SLOTS[mini(i, HERO_SLOTS.size() - 1)], big)
	var slots: Array = FOE_SLOTS[clampi(foes.size(), 1, FOE_SLOTS.size()) - 1]
	for i in foes.size():
		_add_view(foes[i], slots[mini(i, slots.size() - 1)], big)
		if i < 4:  # do okna se vejdou čtyři
			var b := Button.new()
			b.text = tr(foes[i].name_key)
			b.clip_text = true
			b.position = Vector2(3, 126 + i * 12)
			_style_button(b)
			b.add_theme_color_override("font_color", FOE_TEXT)
			b.focus_mode = Control.FOCUS_NONE
			b.pressed.connect(_pick_target.bind(foes[i]))
			b.focus_entered.connect(_aim.bind(foes[i]))
			foe_box.add_child(b)
			b.size = Vector2(78, 12)  # až ve stromu, jinak zůstane výška podle výchozího písma
			foe_rows.append([foes[i], b, [] if _unknown(foes[i]) else _bar(foe_box, Vector2(82, 131 + i * 12), 21, Color("e05a4a"))])  # příliš silný: život neodhadneš
	_end_targeting()


func _add_view(f: Combatant, foot: Vector2, big: int) -> void:
	var look: Dictionary = CombatData.ENEMIES.get(f.id, {})
	var enemy := f.side == 1
	var s := Sprite2D.new()
	s.centered = false
	var grid := Vector2i(4, 4)
	if f.id == "" and f == battle.fighters[0]:
		s.texture = _hero_texture()
		grid = Vector2i(4, 7)
	elif look.has("sprite"):
		s.texture = load(look.sprite)
		grid = look.get("frames", grid)
	else:  # bez obrázku (zatím spojenci): barevná postava
		var img := Image.create(12, 14, false, Image.FORMAT_RGBA8)
		img.fill(Color("8aa0c8") if not enemy else Color("a08a80"))
		s.texture = ImageTexture.create_from_image(img)
		grid = Vector2i(1, 1)
	s.hframes = grid.x
	s.vframes = grid.y
	if grid.x == 4:
		s.frame_coords = Vector2i(2 if enemy else 3, 0)  # nepřátelé hledí doleva, hrdinové doprava
	var size := Vector2i(s.texture.get_size()) / grid
	var used := s.texture.get_image().get_region(Rect2i(s.frame_coords * size, size)).get_used_rect()  # postava bez průhledného okraje snímku
	var sc := clampi(mini(88 / used.size.y, 100 / used.size.x), 1, big)
	s.scale = Vector2(sc, sc)
	if look.has("tint"):
		s.modulate = look.tint
	var px := Vector2(used.size * sc)
	s.position = (foot - Vector2(used.position.x + used.size.x / 2.0, used.end.y) * sc).round()
	var shadow := Polygon2D.new()
	shadow.polygon = _ellipse(foot, px.x * 0.4, 3)
	shadow.color = Color(0, 0, 0, 0.45)
	arena.add_child(shadow)
	var ring := Line2D.new()  # Vodní štít, dokud trvá
	ring.points = _ellipse(foot - Vector2(0, px.y / 2), px.x * 0.6 + 2, px.y * 0.6 + 2)
	ring.closed = true
	ring.width = 1
	ring.default_color = Color(0.45, 0.7, 1.0, 0.7)
	ring.visible = false
	arena.add_child(s)
	arena.add_child(ring)
	var bar: Array = [] if f == battle.fighters[0] or _unknown(f) else _bar(arena, foot + Vector2(-12, 3), 24, Color("e05a4a") if enemy else Color("5fd06a"))
	views[f] = {"sprite": s, "base": s.position, "foot": foot, "top": foot.y - px.y, "bar": bar, "ring": ring,
			"grid": grid, "enemy": enemy, "phase": randf() * TAU, "shadow": shadow, "pops": []}


func _hero_texture() -> Texture2D:
	var p = get_parent().get("player") if get_parent() else null
	var s: Sprite2D = p.get_node_or_null("Sprite") if p is Node else null
	return s.texture if s and s.texture else load(HERO_LOOK)


func _refresh(animate := false) -> void:
	for f in views:
		var v: Dictionary = views[f]
		if not v.bar.is_empty():
			_set_bar(v.bar, float(f.hp) / f.max_hp, animate)
		v.ring.visible = f.ward > 0 and f.alive()
		v.sprite.self_modulate = Color(0.85, 0.65, 0.45) if f.statuses.has("slow") else (Color(0.8, 0.78, 0.7) if f.guard > 0 else Color.WHITE)
		if not f.alive() and not v.get("dead", false):
			v.dead = true  # padlý zmizí i se stínem a pruhem
			for node in [v.sprite, v.shadow] + ([v.bar[2]] if not v.bar.is_empty() else []):
				if animate:
					var tw := create_tween()
					tw.tween_property(node, "modulate:a", 0.0, 0.4)
					tw.tween_callback(node.hide)
				else:
					node.hide()
	for row in foe_rows:
		if not row[2].is_empty():
			_set_bar(row[2], float(row[0].hp) / row[0].max_hp, animate)
		row[1].add_theme_color_override("font_color", FOE_TEXT if row[0].alive() else GREY)
	var h := hero()
	hero_name.text = tr("BATTLE_HERO") % [tr(h.name_key), h.level]
	var vals := [[h.hp, h.max_hp], [h.energy, h.max_energy], [h.mana, h.max_mana]]
	for i in 3:
		_set_bar(hero_bars[i][0], float(vals[i][0]) / maxi(vals[i][1], 1), animate)
		hero_bars[i][1].text = "%d/%d" % vals[i]
	_mark(turn_mark, battle.current() if battle.outcome == "" else null)


## Trojúhelník nad bojovníkem (kdo je na tahu, na koho se míří).
func _mark(m: Polygon2D, f: Combatant) -> void:
	m.visible = f != null and views.has(f)
	if m.visible:
		m.position = Vector2(views[f].foot.x, maxf(views[f].top - 6, ARENA_TOP + 1)).round()


func _aim(f: Combatant) -> void:
	_mark(aim_mark, f)


func _pick_target(f: Combatant) -> void:
	if targeting == "" or not f.alive():
		return
	var id := targeting
	_act(battle.use(id, f), "magic")


func _end_targeting() -> void:
	targeting = ""
	aim_mark.visible = false
	for row in foe_rows:
		row[1].focus_mode = Control.FOCUS_NONE
		if row[1].has_focus():
			row[1].release_focus()


func _on_shown(target: Combatant, kind: String, amount: int) -> void:
	events.append([target, kind, amount])


func _log(out: PackedStringArray) -> void:
	if out.is_empty():
		return
	var parts := PackedStringArray()
	for line in out:  # „Šaman: Blesk“ a další věty jednoho tahu do jednoho řádku
		parts.append(line if line.right(1) in [".", "!", "?"] else line + ".")
	lines.append(" ".join(parts))
	while lines.size() > 3:
		lines.remove_at(0)
	var colors := ["8a8490", "b8b0c0", "ffffff"].slice(3 - lines.size())
	var text := PackedStringArray()
	for i in lines.size():
		text.append("[color=#%s]%s[/color]" % [colors[i], lines[i]])
	log_label.text = "\n".join(text)


# --- Animace ---

## Odehraje poslední akci: pohyb a efekt útočníka, pak čísla nad cíli, pruhy a záznam.
func _play(out: PackedStringArray) -> void:
	var ev := events
	events = []
	if delay <= 0.0 or not is_inside_tree() or not views.has(battle.last_user):
		_log(out)
		_refresh()
		return
	var u := battle.last_user
	var targets: Array = []
	for e in ev:
		if not e[0] in targets and views.has(e[0]):
			targets.append(e[0])
	_mark(turn_mark, u)
	await _animate(u, battle.last_used, targets)
	var crit := false
	for f in targets:
		var mine: Array = ev.filter(func(e): return e[0] == f and e[1] != "down")
		for e in mine.filter(func(e): return e[1] == "crit"):
			mine.append([f, "crit_tag", 0])
		mine.sort_custom(func(a, b): return a[2] > b[2])  # číslo nahoru, štítky pod něj
		for old in views[f].pops:  # starší čísla nad stejným cílem ustoupí novým
			if is_instance_valid(old):
				old.queue_free()
		views[f].pops.clear()
		for i in mine.size():
			_popup(f, mine[i][1], mine[i][2], i, mine.size())
		if mine.any(func(e): return e[1] in ["hit", "crit"]):
			_flinch(f)
		crit = crit or mine.any(func(e): return e[1] == "crit")
	if battle.last_used == "flee" and battle.outcome != "fled":
		_popup(u, "flee_fail", 0, 0, 1)
	if crit:
		_shake(6, 3.0)
	_log(out)
	_refresh(true)
	await _home(u)


func _animate(u: Combatant, id: String, targets: Array) -> void:
	var v: Dictionary = views[u]
	var ab: Dictionary = CombatData.ABILITIES.get(id, {})
	var kind: String = ab.get("kind", "")
	var elem: String = ab.get("elem", "")
	var col: Color = ELEM_COLOR.get(elem, Color.WHITE)
	var spell: bool = ab.get("stat", "") == "mdr"
	var first: Dictionary = views[targets[0]] if not targets.is_empty() else v
	_pose(v, true)
	if id == "flee":
		var tw := create_tween()
		tw.tween_property(v.sprite, "position:x", v.base.x - 14, 0.2)
		await tw.finished
	elif ItemData.ITEMS.has(id):
		await _rise(v, GREEN)
	elif kind == "attack" and not spell and elem != "water":  # zbraň, zuby, drápy: výpad k cíli a sek
		await _lunge(v, first)
		_slash(first, col)
	elif kind == "attack" and elem == "air":
		await _bolt(first)
	elif kind == "attack":  # vodní proud, plivnutí, kamenná střela
		await _shot(v, first, col, elem == "earth")
	elif kind in ["save", "slow"]:
		match elem:
			"air":
				await _storm(targets)
			"water":
				await _wave(targets, col)
			"earth":
				await _quake(targets, col)
			_:
				await _blobs(targets, Color("7a5a3a"))  # Bahno
	elif kind == "heal":
		await _rise(first, GREEN)
	elif kind == "bless":
		await _rise(first, GOLD)
	elif kind == "cleanse":
		await _rise(first, Color.WHITE)
	elif kind in ["meditate", "ward", "guard"]:
		await _ring(v, {"meditate": Color("b8a8ff"), "ward": ELEM_COLOR.water, "guard": ELEM_COLOR.earth}[kind])
	else:
		await _wait(0.2)


## Útočná póza: postavy se 7 řádky snímků mají v 5. řádku výpad.
func _pose(v: Dictionary, attack: bool) -> void:
	if v.grid == Vector2i(4, 7):
		v.sprite.frame_coords.y = 4 if attack else 0


func _lunge(v: Dictionary, target: Dictionary) -> void:
	var to: Vector2 = target.foot - v.foot
	var step := to.normalized() * minf(36.0, to.length() * 0.5) if to.length() > 1 else Vector2.ZERO
	var tw := create_tween()
	tw.tween_property(v.sprite, "position", (v.base + step).round(), 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await tw.finished


## Návrat útočníka na místo a do klidové pózy.
func _home(u: Combatant) -> void:
	var v: Dictionary = views[u]
	_pose(v, false)
	if v.sprite.position != v.base:
		var tw := create_tween()
		tw.tween_property(v.sprite, "position", v.base, 0.15)
		await tw.finished


func _center(v: Dictionary) -> Vector2:
	return Vector2(v.foot.x, (v.foot.y + v.top) / 2)


func _slash(v: Dictionary, col: Color) -> void:
	var c := _center(v)
	for i in 2:
		var l := Line2D.new()
		l.width = 2
		l.default_color = col.lerp(Color.WHITE, 0.4)
		var d := Vector2(10, -10) if i == 0 else Vector2(10, -4)
		l.points = PackedVector2Array([c - d + Vector2(i * 4, 0), c + d + Vector2(i * 4, 0)])
		fx.add_child(l)
		var tw := create_tween()
		tw.tween_interval(0.05 * i)
		tw.tween_property(l, "modulate:a", 0.0, 0.25)
		tw.tween_callback(l.queue_free)


func _bolt(v: Dictionary) -> void:
	var end := Vector2(v.foot.x, v.top + 4)
	var pts := PackedVector2Array([Vector2(end.x + randf_range(-12, 12), ARENA_TOP)])
	var steps := 5
	for i in range(1, steps):
		pts.append(pts[0].lerp(end, float(i) / steps) + Vector2(randf_range(-6, 6), 0))
	pts.append(end)
	var glow := Line2D.new()
	glow.points = pts
	glow.width = 3
	glow.default_color = ELEM_COLOR.air
	var core := Line2D.new()
	core.points = pts
	core.width = 1
	core.default_color = Color.WHITE
	fx.add_child(glow)
	fx.add_child(core)
	_flash(Color(1, 1, 0.8, 0.25))
	await _wait(0.1)
	glow.visible = false
	core.visible = false
	await _wait(0.05)
	glow.visible = true
	core.visible = true
	await _wait(0.1)
	glow.queue_free()
	core.queue_free()
	_burst(end, ELEM_COLOR.air, 6)


func _shot(from: Dictionary, to: Dictionary, col: Color, arc: bool) -> void:
	var p := Polygon2D.new()
	p.polygon = PackedVector2Array([Vector2(-2, -2), Vector2(2, -2), Vector2(2, 2), Vector2(-2, 2)]) if arc else _ellipse(Vector2.ZERO, 3, 2)
	p.color = col
	fx.add_child(p)
	var a := _center(from) + Vector2(10 if not from.enemy else -10, 0)
	var b := _center(to)
	var tw := create_tween()
	tw.tween_method(func(k: float): p.position = (a.lerp(b, k) - Vector2(0, sin(k * PI) * (24.0 if arc else 4.0))).round(), 0.0, 1.0, 0.3)
	await tw.finished
	p.queue_free()
	_burst(b, col, 8)


func _storm(targets: Array) -> void:
	var dark := _flash(Color(0, 0, 0.1, 0.0), false)
	var tw := create_tween()
	tw.tween_property(dark, "color:a", 0.45, 0.15)
	await tw.finished
	for f in targets:
		await _bolt(views[f])
	var out := create_tween()
	out.tween_property(dark, "color:a", 0.0, 0.2)
	out.tween_callback(dark.queue_free)


func _wave(targets: Array, col: Color) -> void:
	var w := _rect(fx, Rect2(110, 60, 30, 64), Color(col, 0.55))
	var tw := create_tween()
	tw.tween_property(w, "position:x", 330.0, 0.45)
	await tw.finished
	w.queue_free()
	for f in targets:
		_burst(_center(views[f]), col, 8)


func _quake(targets: Array, col: Color) -> void:
	_shake(10, 3.0)
	for f in targets:
		_burst(views[f].foot, col, 10)
	await _wait(0.4)


func _blobs(targets: Array, col: Color) -> void:
	var tw := create_tween().set_parallel()
	var blobs := []
	for f in targets:
		var p := Polygon2D.new()
		p.polygon = _ellipse(Vector2.ZERO, 5, 3)
		p.color = col
		p.position = Vector2(views[f].foot.x, ARENA_TOP)
		fx.add_child(p)
		blobs.append(p)
		tw.tween_property(p, "position:y", views[f].foot.y - 4, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw.finished
	for p in blobs:
		_burst(p.position, col, 8)
		p.queue_free()


func _ring(v: Dictionary, col: Color) -> void:
	for i in 2:
		var l := Line2D.new()
		l.points = _ellipse(Vector2.ZERO, 6, 4)
		l.closed = true
		l.width = 1
		l.default_color = col
		l.position = _center(v)
		fx.add_child(l)
		var tw := create_tween().set_parallel()
		tw.tween_property(l, "scale", Vector2(3.5, 3.5), 0.35)
		tw.tween_property(l, "modulate:a", 0.0, 0.35)
		tw.chain().tween_callback(l.queue_free)
		await _wait(0.15)
	await _wait(0.2)


func _rise(v: Dictionary, col: Color) -> void:
	for i in 6:
		var r := _rect(fx, Rect2(v.foot + Vector2(randf_range(-10, 10), -randf_range(2, 10)), Vector2(2, 2)), col)
		var tw := create_tween()
		tw.tween_interval(i * 0.05)
		tw.tween_property(r, "position:y", r.position.y - 16, 0.4)
		tw.parallel().tween_property(r, "modulate:a", 0.0, 0.4)
		tw.tween_callback(r.queue_free)
	await _wait(0.45)


func _burst(at: Vector2, col: Color, n: int) -> void:
	for i in n:
		var r := _rect(fx, Rect2(at, Vector2(2, 2)), col)
		var dir := Vector2.from_angle(TAU * i / n + randf() * 0.5) * randf_range(8, 14)
		var tw := create_tween().set_parallel()
		tw.tween_property(r, "position", (at + dir).round(), 0.3).set_ease(Tween.EASE_OUT)
		tw.tween_property(r, "modulate:a", 0.0, 0.3)
		tw.chain().tween_callback(r.queue_free)


## Zásah: cíl poblikne a cukne sebou, hrdinovi navíc zčervená obrazovka.
func _flinch(f: Combatant) -> void:
	var v: Dictionary = views[f]
	var tw := create_tween()
	for i in 3:
		tw.tween_callback(v.sprite.hide)
		tw.tween_interval(0.05)
		tw.tween_callback(v.sprite.show)
		tw.tween_interval(0.05)
	var push := Vector2(3 if v.enemy else -3, 0)
	var nudge := create_tween()
	nudge.tween_property(v.sprite, "offset:x", push.x / v.sprite.scale.x, 0.05)
	nudge.tween_property(v.sprite, "offset:x", 0.0, 0.1)
	if f.side == 0:
		_flash(Color(1, 0.1, 0.1, 0.35))


func _flash(col: Color, fade := true) -> ColorRect:
	var r := _rect(fx, Rect2(0, 0, 320, PANEL_Y), col)
	if fade:
		var tw := create_tween()
		tw.tween_property(r, "modulate:a", 0.0, 0.2)
		tw.tween_callback(r.queue_free)
	return r


## Třesení obrazovky (kritický zásah, zemětřesení).
func _shake(steps: int, force: float) -> void:
	var touch = get_parent().get("touch") if get_parent() else null
	var home: Vector2 = touch.shift if touch else Vector2.ZERO  # s pruhy dotykového ovládání je vrstva posunutá
	var tw := create_tween()
	for i in steps:
		tw.tween_property(self, "offset", home + Vector2(randf_range(-force, force), randf_range(-force * 0.6, force * 0.6)).round(), 0.04)
	tw.tween_property(self, "offset", home, 0.04)


## Vyskakující text nad bojovníkem: vyjede, zůstane čitelný a pak zmizí.
func _popup(f: Combatant, kind: String, amount: int, i: int, count: int) -> void:
	var v: Dictionary = views[f]
	var texts := {"hit": "-%d" % amount, "crit": "-%d!" % amount, "heal": "+%d" % amount, "miss": tr("POP_MISS"),
		"dodge": tr("POP_DODGE"), "resist": tr("POP_RESIST"), "weak": tr("POP_WEAK"), "mana": tr("POP_MANA") % amount,
		"energy": tr("POP_ENERGY") % amount, "ward": tr("POP_WARD"), "guard": tr("POP_GUARD") % amount, "bless": tr("POP_BLESS"),
		"cleanse": tr("POP_CLEANSE"), "slowed": tr("POP_SLOWED"), "slow_resist": tr("POP_SLOW_RESIST"), "skip": tr("POP_SKIP"),
		"flee_fail": tr("POP_FLEE_FAIL"), "crit_tag": tr("POP_CRIT")}
	var colors := {"hit": Color("ff6a5a") if f.side == 0 else Color.WHITE, "crit": GOLD, "crit_tag": GOLD, "heal": GREEN, "miss": Color("b0b0b8"),
		"dodge": Color("b0b0b8"), "resist": Color("8ab4ff"), "weak": Color("ffa040"), "mana": Color("8ab4ff"), "energy": Color("f0c040")}
	var l := _label(fx, texts.get(kind, kind), Vector2.ZERO, colors.get(kind, Color("e8e0f0")), {"crit": 12, "hit": 10, "heal": 10}.get(kind, 8), 70, HORIZONTAL_ALIGNMENT_CENTER)
	v.pops.append(l)
	var y := maxf(v.top - 21 - (count - 1) * 10, ARENA_TOP - 2) + i * 10 - (6 if kind == "crit" else 0)
	l.position = Vector2(clampf(v.foot.x - 35, 0, 250), y + 4).round()
	var tw := create_tween()
	tw.tween_property(l, "position:y", y, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(1.3)
	tw.tween_property(l, "modulate:a", 0.0, 0.3)
	tw.tween_callback(l.queue_free)


func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout


# --- Pomocníci rozhraní ---

func _rect(p: Node, r: Rect2, c: Color) -> ColorRect:
	var cr := ColorRect.new()
	cr.position = r.position
	cr.size = r.size
	cr.color = c
	cr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(cr)
	return cr


func _label(p: Node, text: String, pos: Vector2, col := Color.WHITE, size := 8, w := 0.0, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.position = pos
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 2)
	if w > 0:
		l.size.x = w
		l.horizontal_alignment = align
	p.add_child(l)
	return l


func _window(r: Rect2) -> void:
	var p := Panel.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color("1c1820")
	st.border_color = CREAM
	st.set_border_width_all(1)
	p.add_theme_stylebox_override("panel", st)
	p.position = r.position
	p.size = r.size
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(p)


## Pruh: [výplň, šířka, celý pruh]. Výplň se při animaci posune plynule.
func _bar(p: Node, pos: Vector2, w: float, col: Color) -> Array:
	var holder := _rect(p, Rect2(pos, Vector2(w, 4)), Color.BLACK)
	_rect(holder, Rect2(1, 1, w - 2, 2), Color("3a3440"))
	var fill := _rect(holder, Rect2(1, 1, w - 2, 2), col)
	return [fill, w - 2, holder]


func _set_bar(bar: Array, frac: float, animate: bool) -> void:
	var w := roundf(clampf(frac, 0.0, 1.0) * bar[1])
	if animate:
		create_tween().tween_property(bar[0], "size:x", w, 0.3)
	else:
		bar[0].size.x = w


func _triangle(col: Color) -> Polygon2D:
	var t := Polygon2D.new()
	t.polygon = PackedVector2Array([Vector2(-3, -4), Vector2(3, -4), Vector2(0, 0)])
	t.color = col
	t.visible = false
	add_child(t)
	return t


func _ellipse(c: Vector2, rx: float, ry: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 12:
		pts.append(c + Vector2(cos(i * TAU / 12) * rx, sin(i * TAU / 12) * ry))
	return pts


func _style_button(b: Button) -> void:
	b.add_theme_font_size_override("font_size", 8)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	var empty := StyleBoxEmpty.new()
	empty.content_margin_left = 3
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.border_color = CREAM
	focus.set_border_width_all(1)
	for st in ["normal", "hover", "pressed", "disabled", "hover_pressed"]:
		b.add_theme_stylebox_override(st, empty)
	b.add_theme_stylebox_override("focus", focus)
	b.add_theme_color_override("font_disabled_color", GREY)
	b.add_theme_color_override("font_focus_color", GOLD)
	b.add_theme_color_override("font_hover_color", GOLD)


func _add_button(text: String, callback: Callable, cost := "") -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size.y = 12
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_button(b)
	b.pressed.connect(callback)
	b.focus_entered.connect(func(): cost_label.text = cost)
	menu.add_child(b)
	return b


func _clear_menu() -> void:
	for child in menu.get_children():
		menu.remove_child(child)
		child.queue_free()
	scroll.scroll_vertical = 0
	cost_label.text = ""


func _focus() -> void:
	for child in menu.get_children():
		if not child.disabled:
			child.grab_focus()
			return
