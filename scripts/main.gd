extends Node2D
## Drží aktuální mapu a hráče, přepíná mapy přes Warp uzly, ukládá a načítá hru.

const Help = preload("res://scripts/help.gd")
const TILE := 16
const SAVE_PATH := "user://save.json"
const SAVE_VERSION := 1
const QUARTERS := "res://scenes/maps/ubikace.tscn"
const YARD := "res://scenes/maps/prison.tscn"
const GATE_INSIDE := Vector2i(1, 11)  ## u hlavní brány na nádvoří, odtud hrdina na konci kapitoly odchází
const RELEASE_INT := 2  ## od Inteligence +2 si hrdina ve složce všimne obkresleného podpisu (rozhodl Claude 9. 12. 2026)
const RELEASE_MDR := 5  ## od Moudrosti +5 slyší za Valkem ducha (začíná na +3)
const QUARTERS_CELL := Vector2i(2, 3)  ## vedle hrdinovy postele

@export_file("*.tscn") var start_map := "res://scenes/maps/prison.tscn"  ## hra bez úvodu (testy); úvod začíná v kanceláři (Intro.start)
@export var start_cell := Vector2i(14, 10)

var map: Node2D

@onready var player := $Player
@onready var camera: Camera2D = $Player/Camera2D
@onready var dialog := $Dialog
@onready var hud := $Hud
@onready var battle_ui := $Battle
@onready var level_up := $LevelUp
@onready var character := $Character
@onready var inventory_ui := $Inventory
@onready var quest_log := $QuestLog
@onready var mining_ui := $Mining
@onready var shop_ui := $Shop
@onready var workshop_ui := $Workshop
@onready var ending := $Ending


var group_rng := RandomNumberGenerator.new()
var fixed_rng: RandomNumberGenerator  ## pevná náhoda boje a těžby (robot), ve hře null
var hunger_warned := 0  ## den, kdy Jirka naposledy upozornil na jídlo
var intro: Node  ## Intro (scripts/intro.gd)
var game_menu: Node  ## úvodní menu a pauza (scripts/game_menu.gd)
var dialog_log: Node  ## záložka Deník (scripts/dialog_log.gd)
var stats_ui: Node  ## záložka Staty (scripts/stats_ui.gd)
var tracker: Node2D  ## šipka k cíli sledovaného úkolu (scripts/tracker.gd)
var craft_next := ""  ## pracoviště, kde řetězec výroby pokračuje (šipka po hotovém kroku), "" = žádné
var map_view: CanvasLayer  ## mapa na M (scripts/map_view.gd)
var chest_ui: CanvasLayer  ## truhla v hájovně (scripts/chest_ui.gd)
var autosave := false  ## ranní automatické uložení; v testech vypnuté, ať nepřepíšou hráčovu hru
var field_events := false  ## náhodné události přes den (FieldEvents); testy bez okna je mají vypnuté, robot zapnuté

## Osvětlení (docs: mapa-tabora-a-dolu, Pravidla všech map): barva mapy podle scény, nádvoří večer modré, v tmavých oblastech světlo kolem hrdiny.
const LIGHTS := {"dul.tscn": Color(0.42, 0.4, 0.5), "dul_2.tscn": Color(0.36, 0.34, 0.44), "dul_3.tscn": Color(0.3, 0.28, 0.38), "mine2.tscn": Color(0.72, 0.7, 0.8), "mine3.tscn": Color(0.3, 0.28, 0.38), "dungeon.tscn": Color(0.26, 0.24, 0.32)}
const EVENING := Color(0.62, 0.7, 1.0)  ## nádvoří po odevzdání normy
const NIGHT_SHADE := Color(0.35, 0.38, 0.6)  ## venku ve 22:00 a později (kapitola 2)
const OUTDOOR := ["vesnice", "les", "dul"]  ## venkovní mapy kapitoly 2: chůze stojí čas, přechod mezi nimi hodinu a energii
const ZONES := {"les": 0.0001, "dul": 0.00006}  ## nebezpečné zóny: přírůstek šance přepadení za krok, čtvrtina původní (uživatel 10. 12. 2026)
const REGION_HOURS := 60
var last_outcome := ""  ## výsledek posledního boje (přepadení: po útěku napětí klesne na polovinu)
const TORCH_RADIUS := 72  ## kruh světla kolem hrdiny v tmavé oblasti (px)
## Sběrné houby podle oblasti (docs: další plány 4.1).
const MUSHROOMS := {1: {"cave_bolete": 4}, 2: {"cave_bolete": 3, "glowcap": 2}, 3: {"glowcap": 4}}
const PICKUP := preload("res://scenes/pickup.tscn")
const DRAGON_LIGHT := 30  ## drak v dole zvětší kruh světla jako svítivka (K2-M4/M5, rozhodl uživatel: drak svítí v dole)
const GLOW_LIGHT := 30  ## o kolik px svítivka zvětší kruh světla (docs: další plány 4.3)
const TRAP_DAMAGE := 15  ## o kolik životů méně má Krysí matka po pasti (alternativa úkolu 5)
var shade := CanvasModulate.new()
var torch := PointLight2D.new()

func _ready() -> void:
	player.moved.connect(_on_player_moved)
	bind_inputs()
	player.interact.connect(_on_player_interact)
	dialog.finished.connect(_after_dialog)
	intro = preload("res://scripts/intro.gd").new(self)
	add_child(intro)
	add_child(shade)
	var glow := GradientTexture2D.new()
	glow.fill = GradientTexture2D.FILL_RADIAL
	glow.fill_from = Vector2(0.5, 0.5)
	glow.fill_to = Vector2(1.0, 0.5)
	glow.width = TORCH_RADIUS * 2
	glow.height = TORCH_RADIUS * 2
	glow.gradient = Gradient.new()
	glow.gradient.set_color(0, Color(1, 0.9, 0.7))
	glow.gradient.set_color(1, Color(1, 0.9, 0.7, 0))
	torch.texture = glow
	torch.position = Vector2(8, 8)
	torch.energy = 0.9
	player.add_child(torch)
	Day.changed.connect(apply_light)
	Quests.goal_done.connect(_on_goal_done)
	tracker = preload("res://scripts/tracker.gd").new(self)
	add_child(tracker)
	workshop_ui.crafted.connect(func(item: String):
		var nxt := Craft.next_station(item)
		craft_next = nxt if nxt != workshop_ui.station else "")
	map_view = preload("res://scripts/map_view.gd").new(self)
	add_child(map_view)
	dialog_log = preload("res://scripts/dialog_log.gd").new()
	add_child(dialog_log)
	stats_ui = preload("res://scripts/stats_ui.gd").new()
	add_child(stats_ui)
	game_menu = preload("res://scripts/game_menu.gd").new()
	add_child(game_menu)
	chest_ui = preload("res://scripts/chest_ui.gd").new()
	add_child(chest_ui)
	load_map(start_map, start_cell)
	if DisplayServer.get_name() != "headless":  # testy menu i úvod přeskočí, hraje je test_menu a test_intro
		autosave = true
		field_events = true
		title_screen()


## Úvodní menu. Načíst jde i rozbitou pozici zkusit, při chybě se menu vrátí.
func title_screen() -> void:
	player.busy = true
	while true:
		var r: Array = await game_menu.run("title")
		match r[0]:
			"new":
				new_game()
				return
			"chapter2":
				new_chapter2()
				return
			"continue", "load":
				if load_game(game_menu.slot_path(r[1])):
					player.busy = false
					return
				hud.show_message(tr("MSG_NO_SAVE"))
			"quit":
				get_tree().quit()
				return


## Nová hra: vše od začátku a úvod v kanceláři.
func new_game() -> void:
	Quests.load_state({})
	for n in [Gear, Hero, Inventory, Reputation, Village, Day, Orders]:  # Gear před Hero: maxima z vybavení; Village před Day (norma)
		n.reset()
	load_map(start_map, start_cell, false)
	player.busy = false
	if Day.intro == 0:
		intro.start()


## Nová hra rovnou od kapitoly 2 s připraveným hrdinou (testeři, robot; uživatel 10. 12. 2026).
## Hrdina odpovídá tomu, s čím robot kapitolu 1 obvykle dohraje (rozhodl Claude, zatím, lze změnit).
const PREPARED := {"day": 24, "level": 10, "points": {"mdr": 3, "odl": 2, "obr": 2, "sil": 1, "int": 1}, "mining": 6, "craft": 5, "gold": 60, "staff": 60, "inmates": 40,
	"items": {"potion_healing": 3, "potion_energy": 2, "rag": 6, "tanned_leather": 2, "copper_wire": 2},
	"gear": ["leather_vest", "leather_boots", "leather_gloves", "sturdy_pickaxe"]}


func new_chapter2() -> void:
	Quests.load_state({})
	for n in [Gear, Hero, Inventory, Reputation, Village, Day, Orders]:
		n.reset()
	Day.intro = Day.INTRO_DONE
	Day.day = PREPARED.day
	for id in Quests.RELEASE_QUESTS:  # kapitola 1 dohraná (bez odměn, ty dává hrdina níž)
		Quests.state[id] = {"status": "done", "progress": Quests.QUESTS[id].count, "since": 0, "flags": {}}
	Quests._flags("q_dungeon").released = true
	for id in Hero.ABILITY_ORDER.slice(0, 5):  # schopnosti kapitoly 1, elementálové až u Valka
		Hero.unlock(id)
	Hero.xp = Hero.XP_TABLE[PREPARED.level - 1]
	Hero.points = PREPARED.points.duplicate()
	Hero.mining_xp = Hero.MINING_XP[PREPARED.mining - 1]
	Hero.craft_xp = Hero.CRAFT_XP[PREPARED.craft - 1]
	for id in PREPARED.gear:
		Gear.add_piece(id, Gear.NORMAL, {}, true)
		Gear.equip(Gear.owned[-1].uid)
	Hero._recompute()
	Hero.c.hp = Hero.c.max_hp
	Hero.c.energy = Hero.c.max_energy
	Hero.c.mana = Hero.c.max_mana
	for id in PREPARED.items:
		Inventory.add(id, PREPARED.items[id], true)
	Inventory.gold = PREPARED.gold
	Reputation.staff = PREPARED.staff
	Reputation.inmates = PREPARED.inmates
	player.busy = false
	await to_village()


## Přechod do kapitoly 2: hrdina přijde po cestě od Kamenné brány do Dolního Brodu.
func to_village() -> void:
	Village.start_chapter2()
	load_map(Village.VILLAGE, Village.ARRIVAL, false)
	player.facing = Vector2i.RIGHT
	autosave_now()
	notice(PackedStringArray(["K2_ARRIVE_1", "K2_ARRIVE_2", "K2_ARRIVE_3"]))
	await dialog.finished
	await _settle()


## Pauza na Esc: uložit jde jen v ubikaci (docs: design-dokument, Ovládání, menu a ukládání).
func pause_menu() -> void:
	player.busy = true
	var r: Array = await game_menu.run("pause", map.scene_file_path in [QUARTERS, Village.HOME])
	player.busy = false
	match r[0]:
		"save":
			hud.show_message(tr("MSG_SAVED" if save_game(game_menu.slot_path(r[1])) else "MSG_SAVE_FAILED"))
		"load":
			hud.show_message(tr("MSG_LOADED" if load_game(game_menu.slot_path(r[1])) else "MSG_NO_SAVE"))
		"title":
			title_screen()


## Každé ráno (po spánku i kolapsu) se hra uloží do automatické pozice.
func autosave_now() -> void:
	if autosave:
		save_game(game_menu.slot_path(0))


## Ovládání klávesnicí i gamepadem na jednom místě (rozhodl Claude, lze změnit):
## A potvrdit, B zpět, X batoh, Y postava, LB / RB záložky, Start pauza, Back mapa, L3 / R3 lektvar života / energie.
const BINDINGS := {
	"ui_up": [[KEY_W], []], "ui_left": [[KEY_A], []], "ui_down": [[KEY_S], []], "ui_right": [[KEY_D], []],
	"menu": [[], [JOY_BUTTON_Y]], "inventory": [[], [JOY_BUTTON_X]], "quests": [[], [JOY_BUTTON_RIGHT_SHOULDER]],
	"tab_prev": [[KEY_Q], [JOY_BUTTON_LEFT_SHOULDER]], "tab_next": [[KEY_E], [JOY_BUTTON_RIGHT_SHOULDER]],
	"pause": [[KEY_ESCAPE], [JOY_BUTTON_START]], "map": [[KEY_M], [JOY_BUTTON_BACK]],
	"potion_heal": [[KEY_1], [JOY_BUTTON_LEFT_STICK]], "potion_energy": [[KEY_2], [JOY_BUTTON_RIGHT_STICK]], "potion_mana": [[KEY_3], []],
}


static func bind_inputs() -> void:
	for action in BINDINGS:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		var events: Array[InputEvent] = []
		for k in BINDINGS[action][0]:
			var e := InputEventKey.new()
			e.physical_keycode = k
			events.append(e)
		for b in BINDINGS[action][1]:
			var e := InputEventJoypadButton.new()
			e.button_index = b
			events.append(e)
		for e in events:
			if not InputMap.action_has_event(action, e):
				InputMap.action_add_event(action, e)


## Po dialogu: když odměna za úkol přinesla novou úroveň, rovnou nabídne rozdělení bodu.
func _after_dialog() -> void:
	if Hero.pending_points() > 0:
		level_up.open()
		await level_up.done
	player.busy = false


## Po dialogu počká, až _after_dialog uvolní hráče a případně se rozdělí body z nové úrovně (jinak by se přes výběr otevřel obchod nebo dílna).
func _settle() -> void:
	await get_tree().process_frame
	while level_up.visible:
		await level_up.done
		await get_tree().process_frame


## report=false při načítání hry, aby se vstup na mapu nezapočítal do úkolů podruhé.
func load_map(path: String, cell: Vector2i, report := true) -> void:
	if map == null or map.scene_file_path != path:
		Day.glow = false  # svítivka svítí do odchodu z oblasti
	if not path.ends_with("dilna.tscn"):
		craft_next = ""  # šipka k dalšímu pracovišti jen v dílně
	if map:
		remove_child(map)  # hned pryč ze stromu, jinak by se nová kopie stejné mapy přejmenovala
		map.queue_free()
	map = load(path).instantiate()
	if map is MineArea:
		spawn_mushrooms(map)
		for node in map.get_children():
			if node is Enemy and not node.quest_id:
				if Day.day == 1 and Day.intro != 0:  # intro 0 = testy a hra bez úvodu
					node.free()  # první krysa přijde až druhý den
					continue
				node.set_group(_roll_group(map))
			if node is Vein:
				node.rich = group_rng.randf() < Vein.RICH_CHANCE
				node.disguised = Hero.mod("int") < Vein.SEE_RICH_INT  # bohatou žílu pozná zdálky až Inteligence +1
	for node in map.get_children():
		if node is ShamanSpot and not Array(node.quests).any(func(q): return Quests.wants(q)):
			node.free()  # stopa Š tu je, jen dokud běží její úkol
			continue
		if node is Enemy and node.enemy_id == "rat_guardian" and Quests.flag("q_dungeon", "sneak") and Quests.wants("q_dungeon"):
			node.free()  # hrdina se kolem strážců proplíží (alternativa úkolu 5)
			continue
		if (node is Pickup or node is Enemy) and node.quest_id and not Quests.wants(node.quest_id):
			node.free()  # úkol neběží nebo už je splněný (věc nalezená, boss poražen)
	add_child(map)
	move_child(map, 0)
	for node in map.get_children():
		if node is Spot:
			Glow.around(node, Vector2i(node.width if node.width > 0 else Spot.WIDTH.get(node.action, 1), node.height), map.get_node_or_null("Deco"))
		elif node is Vein or node is Pickup or node is ShamanSpot:
			Glow.around(node)
	var ground: TileMapLayer = map.get_node("Ground")
	player.map = ground
	player.deco = map.get_node_or_null("Deco")
	player.place(cell)
	if map is MineArea:
		scatter_rats(cell)
	_dragon_sees()
	var r := ground.get_used_rect()
	# Mapa menší než obrazovka (interiér) je vystředěná: meze kamery se rozšíří na velikost obrazovky.
	var view := get_viewport().get_visible_rect().size
	var pad := (view - Vector2(r.size * TILE)).max(Vector2.ZERO) / 2
	camera.limit_left = int(r.position.x * TILE - pad.x)
	camera.limit_top = int(r.position.y * TILE - pad.y)
	camera.limit_right = int(r.end.x * TILE + pad.x)
	camera.limit_bottom = int(r.end.y * TILE + pad.y)
	camera.reset_smoothing()
	Day.zone_rate = ZONES.get(_region(map.scene_file_path), 0.0) if Village.chapter == 2 else 0.0
	Day.changed.emit()  # HUD: napětí podle zóny
	apply_light()
	map_music()
	intro.on_map_loaded()
	if report:
		Quests.report("enter_" + map.name.to_lower())
		if map is MineArea:
			Day.enter_mine()
			intro.on_mine_entered()
		if map.scene_file_path.get_file() == "prison.tscn" and Day.intro >= Day.INTRO_DONE:
			field_event.call_deferred("yard")


const RAT_SPACING := 5  ## skupiny krys stojí aspoň tolik dlaždic od sebe
const RAT_FROM_ENTRY := 7  ## a aspoň tolik od hrdiny a od přechodů

## Sběrné houby (docs: další plány 4.1, upřesnil uživatel 7. 12. 2026): dekorativní houby nejsou, sběrné rostou
## na volné podlaze, každý den jinde (los podle dne a mapy). Sebraná houba se objeví až další den. Neblokují cestu.
func spawn_mushrooms(area_map: MineArea) -> void:
	var ground: TileMapLayer = area_map.get_node_or_null("Ground")
	var deco: TileMapLayer = area_map.get_node_or_null("Deco")
	if ground == null or deco == null:
		return
	for c in deco.get_used_cells():
		var d := deco.get_cell_tile_data(c)
		if d != null and d.get_custom_data("name") == "mushrooms":
			deco.erase_cell(c)
	var want: Dictionary = MUSHROOMS.get(area_map.area, {})
	var taken := {}
	for node in area_map.get_children():
		if node is Node2D and not node is TileMapLayer:
			taken[Vector2i(node.position / TILE)] = true
	var free := []
	for c in ground.get_used_cells():
		var g := ground.get_cell_tile_data(c)
		if not taken.has(c) and g != null and not g.get_custom_data("solid") and deco.get_cell_tile_data(c) == null:
			free.append(c)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%s:%d" % [area_map.scene_file_path, Day.day])
	_shuffle(free, rng)
	var k := 0
	for item in want:
		for n in want[item]:
			if k >= free.size():
				return
			var key := mushroom_key(area_map, "Mushroom%d" % k)
			if not key in Day.picked:
				var p: Pickup = PICKUP.instantiate()
				p.item = item
				p.blocks = false
				p.name = "Mushroom%d" % k
				p.position = Vector2(free[k] * TILE)
				area_map.add_child(p)
			k += 1


func mushroom_key(area_map: Node, node_name: String) -> String:
	return "%s:%s" % [area_map.scene_file_path, node_name]


func _shuffle(a: Array, rng: RandomNumberGenerator) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = a[i]
		a[i] = a[j]
		a[j] = t


## Skupiny krys stojí při každém vstupu jinde (rozhodl uživatel 6. 12. 2026): na místě dosažitelném od vstupu,
## uprostřed prostoru (všech 8 sousedů volných, dá se obejít), ne u ložiska ani jiné věci, dál od vstupu i od sebe.
## Když vhodné místo není, skupina zůstane na výchozím místě z mapy.
func scatter_rats(entry: Vector2i) -> void:
	var rats: Array = map.get_children().filter(func(n): return n is Enemy and not n.quest_id)
	if rats.is_empty():
		return
	var blocked := {}
	var exits: Array[Vector2i] = [entry]
	for n in map.get_children():
		if n.is_in_group("blocker") and not n in rats:
			blocked[n.cell()] = true
		if n is Warp:
			exits.append(n.cell())
	var free := func(c: Vector2i) -> bool:
		return not player.solid_at(c) and not blocked.has(c)
	var reach := {entry: true}
	var todo: Array[Vector2i] = [entry]
	while not todo.is_empty():
		var c: Vector2i = todo.pop_front()
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			if not reach.has(c + d) and free.call(c + d):
				reach[c + d] = true
				todo.append(c + d)
	var dist := func(a: Vector2i, b: Vector2i) -> int: return absi(a.x - b.x) + absi(a.y - b.y)
	var spots: Array[Vector2i] = []
	for c in reach:
		var open := true
		for dx in [-1, 0, 1]:
			for dy in [-1, 0, 1]:
				open = open and free.call(c + Vector2i(dx, dy))
		if open and exits.all(func(e): return dist.call(e, c) >= RAT_FROM_ENTRY):
			spots.append(c)
	var placed: Array[Vector2i] = []
	for r in rats:
		var ok := spots.filter(func(s): return placed.all(func(p): return dist.call(p, s) >= RAT_SPACING))
		if ok.is_empty():
			continue
		var c: Vector2i = ok[group_rng.randi_range(0, ok.size() - 1)]
		r.position = Vector2(c * TILE)
		placed.append(c)


func apply_light() -> void:
	if map == null:
		return
	var file := map.scene_file_path.get_file()
	var c: Color = LIGHTS.get(file, Color.WHITE)
	if file == "prison.tscn" and Day.norm_done:
		c = EVENING
	if Village.chapter == 2 and _region(file) in OUTDOOR and not map is MineArea:  # stmívání od 18:00, plná tma ve 22:00
		c = Color.WHITE.lerp(NIGHT_SHADE, clampf((Day.clock - 1080.0) / 240.0, 0.0, 1.0))
	shade.color = c
	torch.enabled = c.get_luminance() < 0.5
	torch.texture_scale = (TORCH_RADIUS + (GLOW_LIGHT if Day.glow else 0) + (DRAGON_LIGHT if dragon_pet else 0)) / float(TORCH_RADIUS)  # svítivka


func map_music() -> void:
	Sound.music(map.get_meta("music", "mine" if map is MineArea else "prison"))


func vein_key(vein: Vein) -> String:
	return map.scene_file_path + ":" + vein.name


func save_game(path := SAVE_PATH) -> bool:
	var data := {
		"version": SAVE_VERSION,
		"map": map.scene_file_path,
		"cell": [player.cell.x, player.cell.y],
		"facing": [player.facing.x, player.facing.y],
		"quests": Quests.state,
		"hero": Hero.to_save(),
		"inventory": Inventory.items,
		"gold": Inventory.gold,
		"day": Day.to_save(),
		"reputation": Reputation.to_save(),
		"gear": Gear.to_save(),
		"orders": Orders.to_save(),
		"village": Village.to_save(),
		"tracked": Quests.tracked,
		"meta": {"day": Day.day, "level": Hero.level(),"place": map.scene_file_path.get_file().get_basename(),
			"time": Time.get_datetime_string_from_system(false, true).left(16), "unix": Time.get_unix_time_from_system()},  # jen pro seznam pozic
	}
	# Zápis přes dočasný soubor: výpadek uprostřed zápisu nepoškodí poslední uloženou hru.
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(data, "\t"))
	f.close()
	return DirAccess.rename_absolute(tmp, path) == OK


## Vrátí false a nic nezmění, když soubor chybí nebo je poškozený.
func load_game(path := SAVE_PATH) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not data is Dictionary or data.get("version") != SAVE_VERSION:
		return false
	var map_path = data.get("map")
	if not (map_path is String and map_path.begins_with("res://scenes/maps/") and not ".." in map_path and ResourceLoader.exists(map_path)):
		return false
	var cell = _to_vec(data.get("cell"))
	var facing = _to_vec(data.get("facing"))
	if cell == null or facing == null or not data.get("quests") is Dictionary or not Hero.can_load(data.get("hero")) \
			or not Inventory.can_load(data.get("inventory")) or not (data.get("gold", 0) is int or data.get("gold", 0) is float) \
			or not Day.can_load(data.get("day")) or not Reputation.can_load(data.get("reputation")) or not Gear.can_load(data.get("gear")) or not Orders.can_load(data.get("orders")) or not Village.can_load(data.get("village")):
		return false
	Quests.load_state(data.quests)
	Gear.load_state(data.get("gear"))  # před hrdinou: maxima many a energie z vybavení platí už při jeho načtení
	Hero.load_state(data.get("hero"))
	Inventory.load_state(data.get("inventory"))
	Quests.drop_leftovers()  # starší hra: úkolový předmět, který po alternativě zůstal v batohu
	Inventory.gold = maxi(int(data.get("gold", 0)), 0)  # chybí ve starších uložených hrách
	Reputation.load_state(data.get("reputation"))
	Village.load_state(data.get("village"))  # před dnem: v kapitole 2 se nepočítá norma
	Day.load_state(data.get("day"))  # po hrdinovi: bez uloženého dne se norma spočítá z jeho úrovně těžby
	Orders.load_state(data.get("orders"))
	var tr_id = data.get("tracked", "")
	Quests.tracked = tr_id if tr_id is String and Quests.status(tr_id) == "active" else ""
	load_map(map_path, cell, false)
	player.facing = facing
	return true


func _to_vec(v) -> Variant:
	if v is Array and v.size() == 2 and v.all(func(n): return n is float or n is int):
		return Vector2i(int(v[0]), int(v[1]))
	return null


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F11:
		var full := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)
		return
	if player.busy or player.moving:
		return
	if event.is_action_pressed("menu"):
		get_viewport().set_input_as_handled()
		open_menu(1)
		return
	if event.is_action_pressed("quests"):
		get_viewport().set_input_as_handled()
		hud.toggle_quests()
		return
	if event.is_action_pressed("inventory"):
		get_viewport().set_input_as_handled()
		open_menu(0)
		return
	if (event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause")) and not player.blocked():
		get_viewport().set_input_as_handled()
		pause_menu()
		return
	if event.is_action_pressed("map") and not player.blocked():
		get_viewport().set_input_as_handled()
		player.busy = true
		map_view.open()
		await map_view.closed
		player.busy = false
		return
	for pair in [["potion_heal", "potion_healing"], ["potion_energy", "potion_energy"], ["potion_mana", "potion_mana"]]:
		if event.is_action_pressed(pair[0]) and not player.blocked():
			get_viewport().set_input_as_handled()
			quick_potion(pair[1])
			return


func _on_player_moved(cell: Vector2i) -> void:
	intro.on_moved(cell)
	for node in map.get_children():
		if node is Warp and node.cell() == cell and Hero.mining_level() < node.min_mining_level:
			hud.show_message(tr("MINE_LOCKED") % node.min_mining_level)
			Sound.sfx("locked")
			return
		if node is Warp and node.cell() == cell and node.needs_quest and Quests.status(node.needs_quest) != "done":
			hud.show_message(tr("KOUT_LOCKED"))
			Sound.sfx("locked")
			return
		if node is Warp and node.cell() == cell and node.evening_only and Day.day == 1 and not Day.tour():
			hud.show_message(tr("WORKSHOP_CLOSED"))
			Sound.sfx("locked")
			return
		if node is Warp and node.cell() == cell:
			if Village.chapter == 2 and Village.in_mine(node.target_map) and not Village.in_mine(map.scene_file_path) and not await _mine_entry():
				return
			if Village.chapter == 2 and Village.in_mine(map.scene_file_path) and not Village.in_mine(node.target_map):
				_mine_exit()
			_region_change(node.target_map)
			if Reputation.inmates >= Reputation.FRIEND_HUNGER and Day.can_eat() and not map is MineArea and node.target_map.ends_with("mine.tscn") and hunger_warned != Day.day:
				hunger_warned = Day.day  # Jirka upozorní jednou za den, hráč se může vrátit do jídelny
				hud.show_message(tr("JIRKA_HUNGRY"))
				return
			Sound.sfx("door")
			load_map.call_deferred(node.target_map, node.target_cell)
			return
	if Village.chapter == 2 and await _outdoor_step():
		return
	for node in map.get_children():
		if node is Enemy:
			node.notice(cell, Hero.mod("obr"))
	for node in map.get_children():
		if node is Enemy and absi(node.cell().x - cell.x) + absi(node.cell().y - cell.y) == 1:
			start_battle(node.enemy_id, node)
			return


## node = nepřítel na mapě, po výhře zmizí; null = nepřítel bez uzlu (krysa ze žíly).
## Krok venku v kapitole 2: čas, energie za kroky mimo vesnici, odpadnutí ve 23:00 a přepadení. Vrátí true, když krok skončil jinak než chůzí.
func _outdoor_step() -> bool:
	var place := _region(map.scene_file_path)
	if not place in OUTDOOR:
		return false  # interiéry čas nestojí (docs: dalsi-plany 9.15)
	Day.pass_time(Day.STEP_MIN)
	apply_light()
	if place == "les":  # v dole se energie za kroky nebere (uživatel 10. 12. 2026)
		Day.out_steps += 1
		if Day.out_steps >= Day.OUT_STEPS:
			Day.out_steps = 0
			Hero.c.energy -= 1
			if Hero.c.energy == Day.LOW_ENERGY:
				hud.show_message(tr("LOW_ENERGY"))
			Day.changed.emit()
	if Day.late():
		collapse(false, true)
		return true
	if Hero.c.energy <= 0:
		collapse()
		return true
	if ZONES.has(place) and Day.danger_step(group_rng):
		await ambush(place)
		return true
	return false


## Přepadení v nebezpečné zóně. V noci je skupina o jednoho silnější.
func ambush(place: String) -> void:
	hud.show_message(tr("AMBUSH"))
	var group := CombatData.roll_group(map.area if map is MineArea else place, false, group_rng)
	if Day.clock >= Day.NIGHT:
		group.append(group[0])
	var before := Day.danger
	await start_battle(group[0], null, group.slice(1))
	Day.danger = before / 2 if last_outcome == "fled" else 0
	Day.changed.emit()


## Přechod mezi částmi mapy (vesnice, les) stojí hodinu a mimo vesnici i energii (rozhodl uživatel 10. 12. 2026).
## Vstup do civilního dolu: povolení, pak volba zaplatit nebo odvést (jednou za den, poslední volba je první).
func _mine_entry() -> bool:
	if not Village.has_permit():
		hud.show_message(tr("MINE_NO_PERMIT"))
		Sound.sfx("locked")
		return false
	if Village.mine_day == Day.day:
		return true
	var best := Village.MINE  # poplatek podle nejhlubší oblasti, kam hrdinu pustí
	for p in Village.MINE_LEVELS:
		if Hero.mining_level() >= Village.MINE_LEVELS[p]:
			best = p
	var scene: Node = load(best).instantiate()
	var veins := scene.get_children().filter(func(n): return n is Vein).size()
	var fee := Village.mine_fee(veins, scene.ore_yield)
	scene.free()
	var opts := [["pay", tr("MINE_PAY") % fee], ["tithe", tr("MINE_TITHE") % roundi(Village.TITHE_SHARE * Village.mine_discount() * 100)]]
	if Village.mine_mode == "tithe":
		opts.reverse()
	var labels := PackedStringArray(opts.map(func(o): return o[1]))
	labels.append("MINE_LEAVE")
	player.busy = true
	dialog.portrait = null
	dialog.start("NPC_STEWARD", PackedStringArray([tr("MINE_ASK") % fee]), labels)
	var i: int = await dialog.chosen
	player.busy = false  # volba bez dalšího dialogu hráče sama neuvolní
	if i < 0 or i >= opts.size():
		return false
	if opts[i][0] == "pay":
		if Inventory.gold < fee:
			hud.show_message(tr("INN_NO_GOLD") % fee)
			return false
		Inventory.gold -= fee
		Inventory.changed.emit()
		Sound.sfx("coin")
	Village.mine_mode = opts[i][0]
	Village.mine_day = Day.day
	Village.tithe_ore = 0
	return true


## Odchod z civilního dolu: v režimu odvodu se odevzdá polovina vytěžené rudy.
func _mine_exit() -> void:
	var due := mini(Village.tithe_due(), Inventory.count("ore"))
	Village.tithe_ore = 0
	if due > 0:
		Inventory.remove("ore", due)
		hud.show_message(tr("MINE_TITHE_TAKEN") % due)


## Vzácné nálezy v civilním dole (bez odvodu): úlomky kamene, drahý kámen, krystal.
func _mine_finds() -> String:
	var out := ""
	for id in Village.FINDS:
		if group_rng.randf() < Village.FINDS[id]:
			Inventory.add(id, 1, true)
			out += "  " + tr("PICKUP_FOUND") % tr(ItemData.ITEMS[id].name)
	return out


## Kraj mapy: oblasti dolu (dul_2, dul_3) patří k dolu.
func _region(path: String) -> String:
	return path.get_file().get_basename().get_slice("_", 0)


func _region_change(target: String) -> void:
	var from := _region(map.scene_file_path)
	var to := _region(target)
	if Village.chapter == 2 and from != to and from in OUTDOOR and to in OUTDOOR:
		Day.pass_time(REGION_HOURS)
		Hero.c.energy -= 1  # jedna strana přechodu je vždy mimo vesnici


func start_battle(enemy_id: String, node: Enemy = null, extra: Array = []) -> void:
	player.busy = true
	var companions: Array = Array(node.companions) if node else extra
	var enemies := [Combatant.from_enemy(enemy_id)]
	if enemy_id == "rat_mother" and Quests.flag("q_dungeon", "trap"):
		enemies[0].hp = maxi(1, enemies[0].hp - TRAP_DAMAGE)  # podříznuté trámy (alternativa úkolu 5)
	for id in companions:
		enemies.append(Combatant.from_enemy(id))
	var battle := Battle.new([Hero.c], enemies, fixed_rng)
	Sound.music("boss" if enemy_id == "rat_mother" else "battle")
	battle_ui.start(battle)
	var outcome: String = await battle_ui.ended
	last_outcome = outcome
	Day.work(battle.spent)
	Gear.wear_battle(Hero.c)
	match outcome:
		"won":
			Quests.report("defeat_" + enemy_id)
			if node:
				node.queue_free()  # po await už na node nesahat
			var loot := CombatData.roll_drops([enemy_id] + companions, Reputation.rng)
			var found := PackedStringArray()
			for item in loot:
				Inventory.add(item, loot[item], true)
				found.append("%s ×%d" % [tr(ItemData.ITEMS[item].name), loot[item]])
			if not found.is_empty():
				hud.show_message(tr("LOOT") % ", ".join(found))
			var known_before := Hero.known()
			Hero.add_xp(battle.xp_gain)
			if Hero.pending_points() > 0:
				level_up.open()
				await level_up.done
			var learned := PackedStringArray()
			for id in Hero.known():
				if not id in known_before:
					learned.append(tr(CombatData.ABILITIES[id].name))
			if not learned.is_empty():
				hud.show_message(tr("CHAR_LEARNED") % ", ".join(learned))
		"fled":
			if node:
				node.queue_free()  # skupina zmizí do dalšího vstupu do oblasti
		"lost", "asleep":
			collapse(true)
	map_music()  # po kolapsu ji load_map už nastavil, stejná skladba se nerestartuje
	if outcome in ["won", "fled"] and Hero.c.energy <= 0:
		collapse()
	player.busy = false


## Kolaps (energie 0) nebo prohra: hrdina usne, ráno má vše nejvýš do poloviny (docs: Energie, den a jídlo).
## robbed = prohra v boji, krysa ukradne polovinu nesené rudy. Z dolů a tunelu ho stráže odnesou do ubikace,
## takže stihne snídani (rozhodl uživatel 6. 12. 2026). Co se stalo, řekne dialog, ne jen krátká hláška.
func collapse(robbed := false, late := false) -> void:
	var before := _active_quests()
	Sound.sfx("collapse")
	var lines := PackedStringArray([tr("DAY_LATE" if late else "DAY_COLLAPSE")])
	var stolen := Inventory.count("ore") / 2
	if robbed and stolen > 0:
		Inventory.remove("ore", stolen)
		lines.append(tr("DAY_ROBBED") % stolen)
	var carried := map.has_meta("return_map") or (map is MineArea and Village.chapter == 1)  # z civilního dolu nikdo nenese
	if carried:
		lines.append(tr("DUNGEON_CARRIED" if map.has_meta("return_map") else "MINE_CARRIED"))
	var events := Day.sleep(false)
	if carried:
		load_map(map.get_meta("return_map", QUARTERS), map.get_meta("return_cell", QUARTERS_CELL), false)
	else:
		load_map(map.scene_file_path, player.cell, false)  # nový den: obnoví žíly a nepřátele
	lines.append(tr("DAY_COLLAPSE_WAKE") % Day.day)
	lines += events + _morning_news()
	autosave_now()
	notice(lines)
	await dialog.finished
	await _settle()
	await announce_quests(before)


## Rozpracované úkoly (pro announce_quests).
func _active_quests() -> Array:
	return Quests.state.keys().filter(func(id): return Quests.status(id) == "active")


## Každý nově přijatý úkol jako okno k odkliknutí: název, co udělat a za kým se vrátit (rozhodl uživatel 6. 12. 2026).
func announce_quests(before: Array) -> void:
	for id in _active_quests():
		if not id in before:
			Sound.sfx("quest_new")
			if Quests.status(Quests.tracked) != "active":
				Quests.tracked = id  # nic se nesleduje: nový úkol dostane šipku
			notice(PackedStringArray([tr("QUEST_NEW") % tr(Quests.QUESTS[id].title), quest_log.describe(id)]))
			await dialog.finished
			await _settle()


## Oznámení bez mluvčího, které hráč odklikne (důležité věci by v krátké hlášce HUD zapadly).
func notice(lines: PackedStringArray) -> void:
	player.busy = true  # uvolní _after_dialog
	dialog.portrait = null
	dialog.start("", lines)


## Ranní sen (úkol, který začne sám) a náznaky zítřejších úkolů.
func _morning_news() -> PackedStringArray:
	var out := PackedStringArray()
	for key in Quests.morning_starts():
		out.append(tr(key))
	for key in Quests.hints_for_tomorrow():
		out.append(tr(key))
	return out


## Jirka (vězni od +20): hrdina nejedl a nemá jídlo, nabídne steak z krysy. Od +40 zdarma. Vrátí true, když ho hrdina snědl.
func offer_steak() -> void:
	if Reputation.inmates < Reputation.FRIEND_STEAK or Day.ate or Inventory.items.keys().any(func(id): return ItemData.ITEMS[id].kind == "food"):
		return
	var free := Reputation.inmates >= Reputation.FRIEND_FREE
	if not free and Inventory.gold < Reputation.STEAK_PRICE:
		return
	player.busy = true
	dialog.portrait = null
	dialog.start("NPC_JIRKA", PackedStringArray(["JIRKA_STEAK_FREE" if free else "JIRKA_STEAK"]), PackedStringArray(["JIRKA_STEAK_YES", "JIRKA_STEAK_NO"]))
	var i: int = await dialog.chosen
	if i == 0:
		if not free:
			Inventory.gold -= Reputation.STEAK_PRICE
			Inventory.changed.emit()
		var eaten := Day.eat_food("rat_steak_4" if free else "rat_steak_3")
		dialog.start("NPC_JIRKA", PackedStringArray(["JIRKA_STEAK_ATE"]) + eaten)
		await dialog.finished
		await get_tree().process_frame
	else:
		dialog.start("NPC_JIRKA", PackedStringArray(["JIRKA_STEAK_REFUSED"]))
		await dialog.finished
		await get_tree().process_frame
	player.busy = false


func sleep_in_bed() -> void:
	if Village.chapter == 1:
		await offer_steak()
	var before := _active_quests()
	var events := Day.sleep(true)
	load_map(map.scene_file_path, player.cell, false)
	var news := events + _morning_news()
	autosave_now()
	if news.is_empty():
		hud.show_message(tr("DAY_WAKE") % Day.day)
	else:  # co se v noci stalo, je okno k odkliknutí (rozhodl uživatel 6. 12. 2026)
		notice(PackedStringArray([tr("DAY_WAKE") % Day.day]) + news)
		await dialog.finished
		await _settle()
	await announce_quests(before)
	var ev := Reputation.roll_event() if Village.chapter == 1 else ""  # ranní události ze spoluvězni
	if ev:
		player.busy = true  # uvolní _after_dialog
		dialog.portrait = null
		dialog.start("EV_INMATE", PackedStringArray(Reputation.EVENTS[ev].lines), Reputation.event_choices(ev))
		var i: int = await dialog.chosen
		dialog.start("EV_INMATE", Reputation.event_choose(ev, i))


const CAMP_BUILD := 20  ## postavit stan: 20 minut a 1 energie, sbalit 10 minut (docs: dalsi-plany 9.15)
const CAMP_PACK := 10


## Tábořiště: se stanem se tu dá přespat, bez přepadení. Ráno se stan sbalí.
func camp() -> void:
	if Inventory.count("tent") == 0:
		hud.show_message(tr("CAMP_NO_TENT"))
		return
	player.busy = true
	var pct := roundi(Village.tent_rest() * 100)
	dialog.portrait = null
	dialog.start("", PackedStringArray([tr("CAMP_ASK") % pct]), PackedStringArray(["CAMP_SLEEP", "CAMP_LEAVE"]))
	if await dialog.chosen != 0:
		player.busy = false  # volba bez dalšího dialogu hráče sama neuvolní
		return
	var before := _active_quests()
	Hero.c.energy = maxi(0, Hero.c.energy - 1)
	Day.pass_time(CAMP_BUILD)
	var events := Day.sleep(false, Village.tent_rest())
	Day.pass_time(CAMP_PACK)
	load_map(map.scene_file_path, player.cell, false)
	autosave_now()
	notice(PackedStringArray([tr("CAMP_WOKE") % [Day.day, pct]]) + events + _morning_news())
	await dialog.finished
	await _settle()
	await announce_quests(before)


func meditate() -> void:
	if Village.chapter == 2:
		await _mat()
		return
	var c := Hero.c
	var before := [c.mana, c.energy]
	if Day.meditate():
		hud.show_message(tr("DAY_MEDITATED") % [c.mana - before[0], c.energy - before[1]])
	elif not (Quests.wants("q_s3") and Day.norm_done):
		hud.show_message(tr("DAY_NO_MEDITATION"))
	if Quests.wants("q_s3") and Day.norm_done:  # Večer ticha jde i po ranní meditaci (uživatel)
		await intro.say_wait("NPC_VALEK", ["S3_STORY_1", "S3_STORY_2", "S3_STORY_3", "S3_STORY_4", "S3_STORY_5"])
		Quests.report("story_told")
		player.busy = false


const MEAL_PRICE := 3  ## jídlo v hostinci (rozhodl Claude, zatím)


func eat() -> void:
	if Village.chapter == 2 and Day.can_eat():  # jídlo v hostinci se platí
		if Inventory.gold < MEAL_PRICE:
			hud.show_message(tr("INN_NO_GOLD") % MEAL_PRICE)
			return
		Inventory.gold -= MEAL_PRICE
		Inventory.changed.emit()
	var lines := Day.eat()
	hud.show_message("\n".join(lines) if lines else tr("DAY_NO_FOOD"))
	if lines:
		intro.on_ate()


## Jedno menu se záložkami Batoh (I), Postava (Tab), Schopnosti a Úkoly; Q / E přepíná (MenuTabs).
## Tlačítko "Rozdělit body" na Postavě přejde na výběr vlastností a pak se vrátí.
func open_menu(tab: int) -> void:
	player.busy = true
	while true:
		var screen: CanvasLayer = [inventory_ui, character, stats_ui, character, quest_log, dialog_log][tab]
		if screen == character:
			character.open("abilities" if tab == 3 else "stats")
		else:
			screen.open()
		var want_points = await screen.closed
		if want_points == true and Hero.pending_points() > 0:
			level_up.open()
			await level_up.done
			continue
		if screen.switch == 0:
			break
		tab = wrapi(tab + screen.switch, 0, 6)
	player.busy = false


func _on_player_interact(cell: Vector2i) -> void:
	if not _interact_at(cell):
		# Věc na zemi jde sebrat i z políčka, kde hrdina stojí, nebo ze sousedního (uživatel 7. 12. 2026)
		for c in [player.cell, player.cell + Vector2i.UP, player.cell + Vector2i.DOWN, player.cell + Vector2i.LEFT, player.cell + Vector2i.RIGHT]:
			if map.get_children().any(func(n): return n is Pickup and not n.is_queued_for_deletion() and n.cell() == c):
				_interact_at(c)
				return


## Interakce s tím, co je na políčku. Vrátí false, když tam nic není.
func _interact_at(cell: Vector2i) -> bool:
	for node in map.get_children():
		if node is Npc and node.cell() == cell and node.visible:
			talk_to(node)
			return true
		if node is Pickup and node.cell() == cell:
			Sound.sfx("pickup")
			Inventory.add(node.item, 1, true)
			Quests.report(node.event)
			if node.name.begins_with("Mushroom"):
				Day.picked.append(mushroom_key(map, node.name))
			node.queue_free()
			hud.show_message(tr("PICKUP_FOUND") % tr(ItemData.ITEMS[node.item].name))
			return true
		if node is Vein and node.cell() == cell:
			start_mining(node)
			return true
		if node is ShamanSpot and node.cell() == cell:
			use_spot(node)
			return true
		if node is Spot and node.covers(cell):
			match node.action:
				"bed": sleep_in_bed()
				"food": eat()
				"meditate": meditate()
				"station": open_station(node)
				"chest": open_chest()
			return true
	return false


## Zakázky u postavy: odevzdání hotového kusu, nebo nabídka nové zakázky. Po dialogu rozhovor pokračuje dál (obchod, úkol).
func _orders(npc: Npc) -> void:
	var done := Orders.deliverable(npc.speaker)
	var offer := Orders.offered(npc.speaker) if done == "" else ""
	if done == "" and offer == "":
		return
	if done != "":
		var text := Orders.order_text(done)
		var gold := Orders.deliver(done)
		dialog.start(npc.speaker, PackedStringArray([tr("ORDER_DELIVERED") % [text, gold]]))
		await dialog.finished
		hud.show_message("")  # změna reputace
	else:
		var o: Dictionary = Orders.ORDERS[offer]
		var best := Orders.reward(offer, [])  # bez kvalit = vše Normální
		dialog.start(npc.speaker, PackedStringArray([tr("ORDER_OFFER") % [Orders.order_text(offer), tr(Gear.QUALITY[o.min - 1].name), o.days, best]]), PackedStringArray(["ORDER_YES", "ORDER_NO"]))
		var i: int = await dialog.chosen
		if i == 0:
			Orders.accept(offer)
			Day.changed.emit()
			dialog.start(npc.speaker, PackedStringArray(["ORDER_ACCEPTED"]))
		else:
			dialog.start(npc.speaker, PackedStringArray(["ORDER_DECLINED"]))
		await dialog.finished
	await _settle()  # _after_dialog nejdřív uvolní hráče, pak rozhovor pokračuje
	player.busy = true


## Rozhovor s postavou: dveře, obchod, černý trh, úkol (i s volbou), nebo obyčejný dialog.
func talk_to(npc: Npc) -> void:
	player.busy = true
	npc.face(-player.facing)
	dialog.portrait = npc.faceset
	dialog.portrait_speaker = npc.speaker
	if npc.door_map and Quests.status(npc.door_quest) != "new":
		player.busy = false
		load_map.call_deferred(npc.door_map, npc.door_cell)
		return
	if npc.workshop:
		await _workshop(npc)
		return
	if Village.chapter == 2 and Village.TEACH.has(npc.speaker) and await _teacher(npc.speaker):
		return
	if Village.chapter == 2 and npc.speaker == "NPC_VALEK" and not await _valek2(npc):
		return
	if npc.takes_tails and (Inventory.count("rat_tail") > 0 or Inventory.count("big_rat_tail") > 0):
		var big := Inventory.count("big_rat_tail")
		var tails := Inventory.count("rat_tail") + big
		Inventory.remove("rat_tail", Inventory.count("rat_tail"))
		Inventory.remove("big_rat_tail", big)
		var gained := 0
		for i in tails:
			gained += Reputation.add("staff", Reputation.ACTIONS.help_guards.staff)
		if big > 0:
			Quests.report("big_tails", big)
		dialog.start(npc.speaker, PackedStringArray(["TAILS_GIVEN", tr("TAILS_REP") % gained]))
		await dialog.finished
		await _settle()  # _after_dialog nejdřív uvolní hráče, pak rozhovor pokračuje (obchod, úkol, propuštění)
		if not is_instance_valid(npc):
			return
		player.busy = true
	await _orders(npc)
	if not is_instance_valid(npc):
		return
	if npc.black_market_quest and Quests.status(npc.black_market_quest) == "done" and not Quests.market_open(npc.black_market_quest):
		dialog.start(npc.speaker, PackedStringArray(["BLACK_SHUT"]))  # donesl balík strážím
		return
	if npc.shop or (npc.black_market_quest and Quests.market_open(npc.black_market_quest)):
		if npc.shop:
			await intro.on_merchant()
		var black := not npc.shop
		var caught := black and Reputation.rng.randf() < Shop.BLACK_RISK
		shop_ui.open(npc.speaker, black)
		await shop_ui.closed
		if caught:
			Sound.sfx("alert")
			Reputation.act("black_market_caught")
			hud.show_message(tr("BLACK_CAUGHT"))
		player.busy = false
		return
	# Propuštění jen jednou: po „Hrát dál“ Valek mluví normálně (vedlejší úkoly, odpovědi z úvodu).
	# Když k propuštění něco chybí: rozpracovaný úkol má přednost, nový Valek nabídne až po výčtu, co chybí
	# (vedlejší úkoly zvednou třeba důvěru stráží, dřív je výčet blokoval).
	var releasing := npc.releases and Quests.status("q_dungeon") == "done" and not Quests.flag("q_dungeon", "released")
	if releasing and not Quests.release_missing().is_empty():
		releasing = false
		var next := Quests.status(Quests.pick(npc.quests, npc.speaker))
		if next != "active":
			dialog.start(npc.speaker, PackedStringArray(["RELEASE_NOT_YET"]) + Quests.release_missing())
			if next != "new":
				return
			await dialog.finished
			await _settle()
			if not is_instance_valid(npc):
				return
			player.busy = true
	if releasing:
		Quests._flags("q_dungeon").released = true
		var lines := PackedStringArray(["RELEASE_1", "RELEASE_2", "RELEASE_3", "RELEASE_4"])
		if Hero.mod("int") >= RELEASE_INT:
			lines.append("RELEASE_INT")  # Inteligence: falešný podpis ve složce
		if Hero.mod("mdr") >= RELEASE_MDR:
			lines.append("RELEASE_MDR")  # Moudrost: duchové za Valkovými slovy
		dialog.start(npc.speaker, lines)
		await dialog.finished
		await _settle()  # _after_dialog nejdřív uvolní hráče
		if not is_instance_valid(npc):
			return
		# odchod hlavní branou: na nádvoří se rozloučí Dorgan (docs: pribeh-kapitola-1, Konec)
		player.busy = true
		load_map(YARD, GATE_INSIDE, false)
		player.facing = Vector2i.LEFT
		var dorgan = map.get_node_or_null("Dorgan")
		dialog.portrait = dorgan.faceset if dorgan else null
		dialog.portrait_speaker = "NPC_DORGAN"
		dialog.start("NPC_DORGAN", PackedStringArray(["RELEASE_DORGAN"]))
		await dialog.finished
		await _settle()
		player.busy = true
		ending.open()
		await ending.closed
		if ending.choice == "chapter2":
			await to_village()
			return
		map_music()
		player.busy = false
		return
	if npc.mayor and await _mayor(npc) != "work":
		return
	if npc.report_event and Quests.report(npc.report_event):
		dialog.start(npc.speaker, npc.event_lines)
		return
	var id := Quests.pick(npc.quests, npc.speaker) if not npc.quests.is_empty() else ""
	var short := Quests.gate_alt_for(npc.quests) if id == "" else ""
	if short != "":  # prosba o zkrácení spouštěče (Š5: méně Blesků, Moudrost 13)
		var alt := Quests.gate_alt(short)
		dialog.start(npc.speaker, PackedStringArray([alt.ask]), PackedStringArray([tr("ALT_LATER"), Hero.check_label(tr(alt.key), alt.check.stat, alt.check.dc)]))
		var pick: int = await dialog.chosen
		dialog.start(npc.speaker, Quests.try_gate_alt(short) if pick == 1 else PackedStringArray(["ALT_LATER_LINE"]))
		return
	if id == "":
		id = npc.quest_id  # nic nového: řádky prvního úkolu (u hotového jeho "done")
	if npc.next_quest and Quests.status(id) == "done" \
			and (Quests.status(npc.next_quest) != "new" or Quests.available(npc.next_quest, npc.speaker)):
		id = npc.next_quest
	var before := _active_quests()
	var was_active := Quests.status(id) == "active" if id else false
	var lines := Quests.talk(id, npc.speaker) if id else PackedStringArray()
	if lines.is_empty():
		if npc.recap:
			await _recap(npc)
			return
		dialog.start(npc.speaker, npc.lines if npc.staff_lines.is_empty() else PackedStringArray([npc.staff_lines[0 if Reputation.staff < 0 else (1 if Reputation.staff < 30 else 2)]]))
		return
	var choices := Quests.choices(id) if was_active else PackedStringArray()  # při přijetí úkolu ještě alternativy ne
	dialog.start(npc.speaker, lines, choices)
	while not choices.is_empty():  # volby při odevzdání nebo alternativy (docs: další plány, Alternativní řešení)
		var i: int = await dialog.chosen
		var was_ready := Quests.can_turn_in(id)
		lines = Quests.choose(id, i)
		choices = Quests.choices(id) if Quests.again else PackedStringArray()
		if not was_ready and Quests.can_turn_in(id):  # alternativa splnila cíl: rovnou odevzdat
			lines += Quests.talk(id, npc.speaker)
			choices = Quests.choices(id)
		dialog.start(npc.speaker, lines, choices)
	if _active_quests().any(func(q): return not q in before):
		await dialog.finished
		await _settle()
		await announce_quests(before)


## Starosta (kapitola 2): hlášení, splacení dluhu, práce pro radnici (úkoly). Vrátí "work", když má rozhovor pokračovat úkolem.
func _mayor(npc: Npc) -> String:
	var keys := PackedStringArray()
	var acts := []
	if Village.can_report():
		keys.append("MAYOR_CHOICE_REPORT")
		acts.append("report")
	if Village.debt > 0 and Inventory.gold > 0:
		keys.append(tr("MAYOR_CHOICE_DEBT") % Village.debt)
		acts.append("debt")
	keys.append("MAYOR_CHOICE_WORK")
	acts.append("work")
	if not Village.has_permit() and Reputation.mayor >= Village.PERMIT_REP:  # nabídne se až při reputaci 10
		keys.append("MAYOR_CHOICE_PERMIT")
		acts.append("permit")
	keys.append("MAYOR_CHOICE_BYE")
	acts.append("bye")
	dialog.start(npc.speaker, PackedStringArray([tr("MAYOR_HELLO" if Quests.status("q_k2_roof") == "new" else "MAYOR_HELLO_AGAIN") % [Village.report_by(), Village.debt]]), keys)  # uvítání nového obyvatele jen poprvé
	var i: int = await dialog.chosen
	match acts[i]:
		"report":
			dialog.start(npc.speaker, Village.report())
		"debt":
			dialog.start(npc.speaker, Village.pay_debt())
		"permit":
			Village.permit = true
			dialog.start(npc.speaker, PackedStringArray(["MAYOR_PERMIT_GIVEN"]))
			return "bye"
		"bye":
			dialog.start(npc.speaker, PackedStringArray(["MAYOR_BYE"]))
		"work":
			return "work"
	return acts[i]


## Truhla v hájovně (kapitola 2): přesun předmětů mezi batohem a truhlou.
func open_chest() -> void:
	player.busy = true
	chest_ui.open()
	await chest_ui.closed
	player.busy = false


## Předák zopakuje odpovědi z úvodu (třetí odpověď jiná: Jirka už hrdinu provedl).
func _recap(npc: Npc) -> void:
	dialog.start(npc.speaker, npc.lines + PackedStringArray(["RECAP_ASK"]), PackedStringArray(["INTRO_Q1", "INTRO_Q2", "INTRO_Q3", "RECAP_NO"]))
	var i: int = await dialog.chosen
	var answers := [["INTRO_A1_1", "INTRO_A1_2", "INTRO_A1_3"], ["INTRO_A2_1", "INTRO_A2_2", "INTRO_A2_3"], ["RECAP_A3"], ["RECAP_BYE"]]
	dialog.start(npc.speaker, intro.pages(answers[i]))


## Těžba žíly: 1 energie, minihra, ruda do inventáře, případně krysa (docs: Těžba).
func start_mining(vein: Vein) -> void:
	if Village.chapter == 2 and Village.in_mine(map.scene_file_path) and Village.mine_day != Day.day and not await _mine_entry():
		return  # po kolapsu v dole se ráno platí znovu
	var extra := 1 if Day.pickaxe_hidden else 0  # rival schoval krumpáč: první úder navíc stojí energii
	if Hero.c.energy < 1 + extra:
		hud.show_message(tr("MINE_NO_ENERGY"))
		return
	player.busy = true
	Hero.c.energy -= extra
	Day.pickaxe_hidden = false
	var game: Mining
	if map is MineArea:
		game = Help.mining_for_hero(fixed_rng, Vector2i(map.resist_min, map.resist_max))
		game.ore_yield = map.ore_yield + (maxi(1, map.ore_yield / 3) if vein.rich else 0)  # bohatá žíla: třetina navíc, aspoň 1
		game.rat_base = map.rat_base
	else:
		game = Help.mining_for_hero(fixed_rng)
	game.cross_time *= 1.0 + Mining.DEX_SLOW * maxi(0, Hero.mod("obr"))
	game.hero = Hero.c
	vein.disguised = false  # při těžbě se pozná, jestli je bohatá
	mining_ui.start(game)
	await mining_ui.finished
	if game.broken():
		Gear.wear_mine()
		vein.queue_free()  # ložiska se obnoví při dalším vstupu do oblasti
	Day.work(game.results.size())  # každý úder 1 energie (mining.gd na Day sahat nesmí, testy ho kompilují bez autoloadů)
	var ore := game.ore()
	var msg := tr("MINE_ORE") % ore
	if ore > 0:
		Inventory.add("ore", ore, true)
		Quests.report("mine_ore", ore)
		if Village.in_mine(map.scene_file_path) and Village.mine_mode == "tithe":
			Village.tithe_ore += ore
		if Hero.add_mining_xp(ore) > 0:
			msg += "  " + tr("MINE_LEVEL") % Hero.mining_level()
	if game.broken() and Village.in_mine(map.scene_file_path):
		msg += _mine_finds()
	if (Day.day > 1 or Day.intro == 0) and game.rat_appears():
		hud.show_message(tr("MINE_RAT"))
		var group := _roll_group()
		await start_battle(group[0], null, group.slice(1))
	elif Hero.c.energy <= 0:
		collapse()
	else:
		hud.show_message(msg)
		if map is MineArea and Village.chapter == 1:  # události z dolů jsou z vězení
			await field_event("mine")
	player.busy = false


## Skupina nepřátel z tabulky aktuální oblasti. Do Blesku (Š2) nejvýš 1 nepřítel.
func _roll_group(area_map: Node = map) -> Array:
	return CombatData.roll_group(area_map.area if area_map is MineArea else 1, not "lightning_bolt" in Hero.known(), group_rng)


## Místo šamanské stopy: Šeptající žíla (Š1), Hřmotný kámen (Š2, Š5), Tichý kámen (Š4).
func use_spot(spot: ShamanSpot) -> void:
	match spot.kind:
		"whisper":  # šamanská místa energii neberou (rozhodl uživatel 6. 12. 2026)
			player.busy = true
			await intro.say_wait("SPOT_WHISPER", ["S1_VISION_1", "S1_VISION_2", "S1_VISION_3"])
			Inventory.add("whisper_shard")
			Quests.report("find_shard")
			spot.queue_free()
			hud.show_message(tr("PICKUP_FOUND") % tr(ItemData.ITEMS.whisper_shard.name))
			player.busy = false
		"thunder":
			if Quests.wants("q_s2"):
				if not Day.norm_done:
					hud.show_message(tr("SPOT_EVENING"))
				else:
					player.busy = true
					await intro.say_wait("SPOT_THUNDER", ["S2_LISTEN_1", "S2_LISTEN_2", "S2_LISTEN_3"])
					Quests.report("listen_thunder")
					player.busy = false
			elif Quests.wants("q_s5"):
				if not Day.norm_done:
					hud.show_message(tr("SPOT_EVENING"))
				elif Inventory.count("silent_stone") == 0:
					hud.show_message(tr("SPOT_NEED_STONE"))
				else:
					player.busy = true
					await intro.say_wait("SPOT_THUNDER", ["S5_TRIAL_1", "S5_TRIAL_2", "S5_TRIAL_3"])
					Quests.report("storm_trial")
					player.busy = false
		"silent":
			Inventory.add("silent_stone")
			Quests.report("find_silent_stone")
			spot.queue_free()
			hud.show_message(tr("PICKUP_FOUND") % tr(ItemData.ITEMS.silent_stone.name))


## Lubor: nová nabídka nebo odevzdání úkolu stopy V, potom (po normě) dílna s opravou a lekcí.
func _workshop(npc: Npc) -> void:
	var id := Quests.pick(npc.quests, npc.speaker)
	if id != "" and Quests.status(id) != "done":
		var before := _active_quests()
		dialog.start(npc.speaker, Quests.talk(id, npc.speaker))
		await dialog.finished
		await _settle()  # _after_dialog nejdřív uvolní hráče
		await announce_quests(before)
		if not is_instance_valid(npc):
			return
		player.busy = true
	workshop_ui.open()
	await workshop_ui.closed
	player.busy = false


## Pracoviště v dílně: jeho recepty, u pracovního stolu opravy a zakázky (docs: inventar-a-vyroba, Dílna a pracoviště).
func open_station(spot: Spot) -> void:
	if craft_next == spot.station:
		craft_next = ""
	if spot.station == "tree":
		await chop_tree(spot)
		return
	if spot.station == "well":
		draw_water()
		return
	if spot.station == "camp":
		await camp()
		return
	player.busy = true
	if not await _station_fee():
		player.busy = false
		return
	workshop_ui.open(spot.station)
	await workshop_ui.closed
	player.busy = false


## Kácení (kapitola 2): sekyra v batohu, 1 energie za strom, strom se obnoví další den, minihra na Sílu.
func chop_tree(spot: Spot) -> void:
	var key := Village.tree_key(spot.cell(), map.scene_file_path)
	var why := "CHOP_NO_AXE" if Inventory.count("copper_axe") == 0 else ("CHOP_DONE_TODAY" if not Village.can_chop(key) else ("MINE_NO_ENERGY" if Hero.c.energy < 1 else ""))
	if why != "":
		hud.show_message(tr(why))
		return
	player.busy = true
	var acc: float = await $CraftGame.play("chop", Hero.wood_level(), 1.0, {}, "wood")
	player.busy = false
	if acc < 0.0:
		return
	Hero.c.energy -= 1
	Day.work(1)
	Village.chopped[key] = Day.day
	var wood := 1 + roundi(acc * 2.0)
	Inventory.add("wood", wood, true)
	var before := Hero.wood_level()
	Hero.wood_xp += wood
	hud.show_message(tr("CHOP_WOOD") % wood + ("  " + tr("CHOP_LEVEL") % Hero.wood_level() if Hero.wood_level() > before else ""))


## Podložka v kapitole 2 (K2-M4): meditace (s předmětem úkolu vize elementálu nebo zkouška), zjevení Valka, drak.
const E_QUESTS := ["q_e_water", "q_e_earth", "q_e_trial"]
const VISIONS := {"water": ["q_e_water", "well_water", "SPIRIT_WATER"], "earth": ["q_e_earth", "cut_stone", "SPIRIT_EARTH"]}
var dragon_pet: DragonPet


func _mat() -> void:
	player.busy = true
	var keys := PackedStringArray(["MAT_MEDITATE", "MAT_VALEK"])
	var acts := ["meditate", "valek"]
	if Hero.dragon:
		keys.append("MAT_DRAGON_AWAY" if dragon_pet else "MAT_DRAGON")
		acts.append("dragon")
	keys.append("MAT_LEAVE")
	acts.append("leave")
	dialog.start("", PackedStringArray(["MAT_ASK"]), keys)
	var i: int = await dialog.chosen
	await _settle()
	player.busy = true
	match acts[i] if i >= 0 and i < acts.size() else "leave":
		"meditate":
			await _meditate2()
		"valek":
			await summon_valek()
		"dragon":
			await toggle_dragon()
	player.busy = false


## Meditace: s vodou ze studny nebo opracovaným kamenem při úkolu přijde elementál, při zkoušce boj ve vizi.
func _meditate2() -> void:
	var c := Hero.c
	var before := [c.mana, c.energy]
	var rested := Day.meditate()
	for e in VISIONS:
		var v: Array = VISIONS[e]
		if Quests.wants(v[0]) and Inventory.count(v[1]) > 0:
			Inventory.remove(v[1], 1)
			dialog.start(v[2], PackedStringArray(["VISION_%s_1" % e.to_upper(), "VISION_%s_2" % e.to_upper(), "VISION_%s_3" % e.to_upper()]))
			await dialog.finished
			Quests.report("vision_" + e)
			hud.show_message(tr("VISION_DONE"))
			return
	if Quests.wants("q_e_trial"):
		await shadow_trial()
		return
	hud.show_message(tr("DAY_MEDITATED") % [c.mana - before[0], c.energy - before[1]] if rested else tr("DAY_NO_MEDITATION"))


## Šamanská zkouška: boj s Kamenným stínem ve vizi. Je to vize, takže prohra nebere rudu a hrdina se probudí na podložce.
const TRIAL_COST := 2  ## energie za nepovedenou zkoušku


func shadow_trial() -> void:
	dialog.start("NPC_VALEK", PackedStringArray(["TRIAL_1", "TRIAL_2", "TRIAL_3"]))
	await dialog.finished
	var hp_before: int = Hero.c.hp
	var battle := Battle.new([Hero.c], [Combatant.from_enemy("stone_shadow")], fixed_rng)
	Sound.music("boss")
	battle_ui.start(battle)
	var outcome: String = await battle_ui.ended
	map_music()
	Hero.c.hp = maxi(Hero.c.hp, mini(hp_before, Hero.c.max_hp)) if outcome != "won" else Hero.c.hp
	if outcome == "won":
		Quests.report("shadow_won")
		Hero.add_xp(battle.xp_gain)
		dialog.start("", PackedStringArray(["TRIAL_WON_1", "TRIAL_WON_2", "TRIAL_WON_3"]))
		await dialog.finished
		if Hero.pending_points() > 0:
			level_up.open()
			await level_up.done
		return
	Hero.c.hp = maxi(1, hp_before)
	Hero.c.energy = maxi(1, Hero.c.energy - TRIAL_COST)
	dialog.start("", PackedStringArray(["TRIAL_LOST"]))
	await dialog.finished


## Valek se zjeví nad podložkou: nabídne úkoly šamanské cesty a posílení stromu.
func summon_valek() -> void:
	var v: Npc = load("res://scenes/npc.tscn").instantiate()
	v.speaker = "NPC_VALEK"
	v.sprite = load("res://assets/own/valek/SpriteSheet.png")
	v.faceset = load("res://assets/own/valek/Faceset.png")
	v.position = Vector2(player.cell + player.facing) * TILE
	v.modulate = Color(0.75, 0.9, 1.0, 0.7)  # zjevení
	map.add_child(v)
	await talk_to(v)
	if dialog.visible:
		await dialog.finished
	await _settle()
	if is_instance_valid(v):
		v.queue_free()


## Valkova nabídka u podložky. True = rozhovor pokračuje vybraným úkolem.
func _valek2(npc: Npc) -> bool:
	var keys := PackedStringArray()
	var acts := []
	for id in E_QUESTS:
		if Quests.is_complete(id) or Quests.status(id) == "active" or (Quests.status(id) == "new" and Quests.available(id, npc.speaker)):
			keys.append(tr(Quests.QUESTS[id].title))
			acts.append(id)
	if Hero.branches.values().any(func(t): return t < 3):
		keys.append("VALEK_TREE")
		acts.append("tree")
	keys.append("VALEK_BYE")
	acts.append("bye")
	dialog.start(npc.speaker, PackedStringArray([tr("VALEK_HELLO") % Hero.tree_points()]), keys)
	var i: int = await dialog.chosen
	var a: String = acts[i] if i >= 0 and i < acts.size() else "bye"
	if a.begins_with("q_"):
		npc.quests = PackedStringArray([a])
		npc.quest_id = a
		await _settle()
		player.busy = true
		return true
	if a == "tree":  # posílení větve: podnabídka, aby se volby vešly
		var raise := PackedStringArray()
		var els := []
		for e in Hero.branches:
			if Hero.branches[e] < 3:
				raise.append(tr("VALEK_RAISE") % [tr("ELEM_" + e.to_upper()), Hero.branches[e] + 1, Hero.raise_cost(e)])
				els.append(e)
		raise.append("VALEK_BYE")
		dialog.start(npc.speaker, PackedStringArray([tr("VALEK_HELLO") % Hero.tree_points()]), raise)
		var j: int = await dialog.chosen
		if j >= 0 and j < els.size():
			var e: String = els[j]
			dialog.start(npc.speaker, PackedStringArray([tr("VALEK_RAISED") % [tr("ELEM_" + e.to_upper()), Hero.branches[e] + 1] if Hero.raise(e) else "VALEK_NO_POINTS"]))
		else:
			dialog.start(npc.speaker, PackedStringArray(["VALEK_BYE_LINE"]))
		return false
	dialog.start(npc.speaker, PackedStringArray(["VALEK_BYE_LINE"]))
	return false


## Drak: vyvolání (chodí za hrdinou a promluví) nebo návrat do odrazu.
func toggle_dragon() -> void:
	if dragon_pet:
		dragon_pet.queue_free()
		dragon_pet = null
		dialog.start("", PackedStringArray(["DRAGON_AWAY"]))
	else:
		dragon_pet = DragonPet.new()
		dragon_pet.target = player
		dragon_pet.position = player.position
		add_child(dragon_pet)
		dialog.start("DRAGON_NAME", PackedStringArray(["DRAGON_HELLO", "DRAGON_TALK_%d" % (1 + Day.day % 3)]))
	apply_light()
	_dragon_sees()
	await dialog.finished


## Drak v dole ukáže bohaté žíly (jinak je pozná zdálky až Inteligence +1).
func _dragon_sees() -> void:
	if not dragon_pet or not map is MineArea:
		return
	var seen := 0
	for node in map.get_children():
		if node is Vein and node.rich and node.disguised:
			node.disguised = false
			seen += 1
	if seen > 0:
		hud.show_message(tr("DRAGON_RICH") % seen)


## Studna na návsi: voda pro úkol Hlas vody.
func draw_water() -> void:
	if Quests.wants("q_e_water") and Inventory.count("well_water") == 0:
		Inventory.add("well_water", 1, true)
		hud.show_message(tr("WELL_DRAWN"))
	else:
		hud.show_message(tr("WELL_NOTHING"))


## Učitel řemesla (kapitola 2, Village.TEACH): lekce a sada na stůl. True = rozhovor skončil nákupem.
func _teacher(speaker: String) -> bool:
	var t: Array = Village.TEACH[speaker]
	var opts: Array[String] = []
	if not Hero.craft_sub.has(t[0]):
		opts.append("lesson")
	if t[1] != "" and not t[1] in Village.kits:
		opts.append("kit")
	if opts.is_empty():
		return false
	var labels := PackedStringArray()
	for o in opts:
		labels.append(tr("TEACH_LESSON") % [tr("CRAFT_SUB_" + t[0].to_upper()), Village.LESSON_PRICE] if o == "lesson" else tr("TEACH_KIT") % [tr("KIT_" + t[1].to_upper()), Village.KIT_PRICE])
	labels.append("TEACH_JUST_TALK")
	var who := speaker.trim_prefix("NPC_")
	dialog.start(speaker, PackedStringArray([who + "_OFFER"]), labels)
	var i: int = await dialog.chosen
	if i < 0 or i >= opts.size():
		await _settle()
		player.busy = true
		return false
	var price: int = Village.LESSON_PRICE if opts[i] == "lesson" else Village.KIT_PRICE
	if Inventory.gold < price:
		dialog.start(speaker, PackedStringArray(["TEACH_NO_GOLD"]))
		return true
	Inventory.gold -= price
	Inventory.changed.emit()
	Sound.sfx("coin")
	if opts[i] == "lesson":
		Hero.craft_sub[t[0]] = 0
		dialog.start(speaker, PackedStringArray([tr("TEACH_LESSON_DONE") % tr("CRAFT_SUB_" + t[0].to_upper())]))
	else:
		Village.kits.append(t[1])
		Reputation.add("crafters", 1)
		dialog.start(speaker, PackedStringArray([who + "_KIT_DONE"]))
	return true


## Denní vstup do cizí dílny v kapitole 2. True = smí pracovat.
func _station_fee() -> bool:
	var place := map.scene_file_path.get_file().get_basename()
	match Village.fee_state(place):
		"closed":
			dialog.start("", PackedStringArray(["FEE_CLOSED"]))
			await dialog.finished
			return false
		"pay":
			var wood := Inventory.count("wood") >= Village.FEE_WOOD
			var labels := PackedStringArray([tr("FEE_PAY") % Village.fee()])
			if wood:
				labels.append(tr("FEE_PAY_WOOD") % Village.FEE_WOOD)
			labels.append("FEE_LEAVE")
			dialog.start("", PackedStringArray([tr("FEE_ASK") % Village.fee()]), labels)
			var i: int = await dialog.chosen
			if i < 0 or i >= labels.size() - 1:
				return false
			if not Village.pay_fee(place, i == 1):
				dialog.start("", PackedStringArray(["FEE_NO_GOLD"]))
				await dialog.finished
				return false
			Sound.sfx("coin")
	return true


## Rychlý lektvar mimo boj (1, 2, 3 nebo L3 / R3). V boji ho řeší obrazovka boje.
func quick_potion(id: String) -> void:
	var name := tr(ItemData.ITEMS[id].name)
	if Inventory.count(id) == 0:
		hud.show_message(tr("QUICK_NONE") % name)
		return
	var before := Inventory.count(id)
	var out := Inventory.use(id, Hero.c)
	if Inventory.count(id) == before:  # plno: lektvar zůstal v batohu
		hud.show_message(" ".join(out))
		return
	Sound.sfx("heal")
	hud.show_message(tr("QUICK_USED") % [name, Inventory.count(id)] + "  " + " ".join(out))


## Cíl úkolu splněný: zvuk a hláška, za kým se vrátit.
func _on_goal_done(id: String) -> void:
	Sound.sfx("goal_done")
	var giver: String = quest_log.GIVERS.get(id, "")
	hud.show_message(tr("GOAL_DONE") % [tr(Quests.QUESTS[id].title), tr(giver)] if giver else tr("GOAL_DONE_SHORT") % tr(Quests.QUESTS[id].title))


## Náhodná událost v dolech nebo na nádvoří: dialog s volbou, nejvýš jedna za den.
func field_event(where: String) -> void:
	if not field_events or (where == "yard" and player.blocked()):  # po těžbě je hrdina ještě zaneprázdněný
		return
	var id := FieldEvents.roll(where, group_rng)
	if id == "":
		return
	player.busy = true
	dialog.portrait = null
	dialog.start("", PackedStringArray(FieldEvents.EVENTS[id].lines), FieldEvents.choices(id))
	var i: int = await dialog.chosen
	dialog.start("", FieldEvents.choose(id, i, group_rng))
	await dialog.finished
	await _settle()
