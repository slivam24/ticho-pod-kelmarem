extends Node2D
## Drží aktuální mapu a hráče, přepíná mapy přes Warp uzly (ukládání a načítání je v save.gd).

const Help = preload("res://scripts/help.gd")
const SaveGame = preload("res://scripts/save.gd")
const Workshops = preload("res://scripts/workshops.gd")
const Mine = preload("res://scripts/mine.gd")
const Inn = preload("res://scripts/inn.gd")
const Talk = preload("res://scripts/talk.gd")
const Shaman = preload("res://scripts/shaman.gd")
const Fight = preload("res://scripts/fight.gd")
const Controls = preload("res://scripts/controls.gd")
const Rest = preload("res://scripts/rest.gd")
const Light = preload("res://scripts/light.gd")
const Church = preload("res://scripts/church.gd")
const Farm = preload("res://scripts/farm.gd")
const Escape = preload("res://scripts/escape.gd")
const Stories = preload("res://scripts/stories.gd")
const Tips = preload("res://scripts/tips.gd")
const TILE := 16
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
var help_book: Node  ## záložka Nápověda, i z pauzy (scripts/help_book.gd)
var stats_ui: Node  ## záložka Staty (scripts/stats_ui.gd)
var tracker: Node2D  ## šipka k cíli sledovaného úkolu (scripts/tracker.gd)
var craft_next := ""  ## pracoviště, kde řetězec výroby pokračuje (šipka po hotovém kroku), "" = žádné
var map_view: CanvasLayer  ## mapa na M (scripts/map_view.gd)
var chest_ui: CanvasLayer  ## truhla v hájovně (scripts/chest_ui.gd)
var touch: CanvasLayer  ## dotykové ovládání (tablet), viditelné jen na dotykovém zařízení bez gamepadu
var autosave := false  ## ranní automatické uložení; v testech vypnuté, ať nepřepíšou hráčovu hru
var field_events := false  ## náhodné události přes den (FieldEvents); testy bez okna je mají vypnuté, robot zapnuté

const OUTDOOR := ["vesnice", "les", "dul", "opal"]  ## venkovní mapy kapitoly 2: chůze stojí čas, přechod mezi nimi hodinu a energii
const ZONES := {"les": 0.0001, "dul": 0.00006}  ## nebezpečné zóny: přírůstek šance přepadení za krok, čtvrtina původní (uživatel 10. 12. 2026)
const REGION_HOURS := 60
var last_outcome := ""  ## výsledek posledního boje (přepadení: po útěku napětí klesne na polovinu)
var dragon_pet: DragonPet  ## vyvolaný drak (shaman.gd), null = v odrazu
var shade := CanvasModulate.new()
var torch := PointLight2D.new()

func _ready() -> void:
	player.moved.connect(_on_player_moved)
	Controls.bind_inputs()
	player.interact.connect(_on_player_interact)
	dialog.finished.connect(_after_dialog)
	intro = preload("res://scripts/intro.gd").new(self)
	add_child(intro)
	Light.setup(self)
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
	help_book = preload("res://scripts/help_book.gd").new()
	add_child(help_book)
	stats_ui = preload("res://scripts/stats_ui.gd").new()
	add_child(stats_ui)
	game_menu = preload("res://scripts/game_menu.gd").new()
	add_child(game_menu)
	chest_ui = preload("res://scripts/chest_ui.gd").new()
	add_child(chest_ui)
	touch = preload("res://scripts/touch_controls.gd").new(self)
	add_child(touch)
	load_map(start_map, start_cell)
	if DisplayServer.get_name() != "headless":  # testy menu i úvod přeskočí, hraje je test_menu a test_intro
		autosave = true
		field_events = true
		Controls.title_screen(self)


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


## Každé ráno (po spánku i kolapsu) se hra uloží do automatické pozice.
func autosave_now() -> void:
	if autosave and not SaveGame.write(self, game_menu.slot_path(0)):
		hud.show_message.call_deferred(tr("MSG_SAVE_FAILED"))  # až po ranních hláškách, ať ji nepřepíšou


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
		Mine.spawn_mushrooms(self, map)
		for node in map.get_children():
			if node is Enemy and not node.quest_id:
				if Day.day == 1 and Day.intro != 0:  # intro 0 = testy a hra bez úvodu
					node.free()  # první krysa přijde až druhý den
					continue
				node.set_group(_roll_group(map))
			if node is Vein:
				var nose := Hero.has_perk("ore_nose")
				node.rich = group_rng.randf() < (Vein.NOSE_CHANCE if nose else Vein.RICH_CHANCE)
				node.disguised = Hero.mod("int") < Vein.SEE_RICH_INT and not nose  # bohatou žílu pozná zdálky až Inteligence +1 nebo Čich na rudu
	for node in map.get_children():
		if node is ShamanSpot and not Array(node.quests).any(func(q): return Quests.wants(q)):
			node.free()  # stopa Š tu je, jen dokud běží její úkol
			continue
		if node is Enemy and node.enemy_id == "rat_guardian" and Quests.flag("q_dungeon", "sneak") and Quests.wants("q_dungeon"):
			node.free()  # hrdina se kolem strážců proplíží (alternativa úkolu 5)
			continue
		if node is Npc and node.while_quest == "q_k2_expose" and Quests.is_complete("q_k2_expose"):
			node.free()  # starosta po boji se strážemi utekl
			continue
		if node is Enemy and node.enemy_id == "dark_hunter" and (Village.chapter != 2 or Day.clock < Day.DUSK):
			node.free()  # shortcut: šelma se objeví jen při vstupu do lesa po soumraku, ne uprostřed pobytu; stačí, dokud nechodí
			continue
		if node is Enemy and Village.chapter == 2 and not map is MineArea and not Village.can_chop(Village.tree_key(node.cell(), path)):
			node.free()  # kanec v lese poražený dnes, zítra je tu znovu
			continue
		if node is Pickup and ((node.item in ["dark_opal", "night_candle"] and Mine.mushroom_key(map, node.name) in Day.picked) or (node.item == "goblin_order" and Inventory.count("goblin_order") > 0)):
			node.free()  # opál sebraný dnes, rozkaz už v batohu (důkaz pro finále)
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
		Mine.scatter_rats(self, cell)
	Shaman.dragon_sees(self)
	if map.get_node_or_null("Lovec"):
		hud.show_message(tr("HUNTER_SEEN"))
	var mayor := map.get_node_or_null("Starosta")
	if mayor is Npc and mayor.while_quest == "q_k2_expose" and not Quests.flag("q_k2_expose", "seen"):
		Quests._flags("q_k2_expose").seen = true  # odhalení u přístroje (K2-M7): starosta promluví jednou, pak boj se strážemi
		player.busy = true
		dialog.portrait = mayor.faceset
		dialog.start("NPC_MAYOR", PackedStringArray(["EXPOSE_1" if Hero.dragon else "EXPOSE_1_PLAIN", "EXPOSE_2", "EXPOSE_3", "EXPOSE_4", "EXPOSE_5"]))
	fit_camera()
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


## Meze kamery. Mapa menší než hra (interiér) je vystředěná: meze se rozšíří na velikost hry 320 × 180.
## Pruhy dotykového ovládání kolem hry (touch.bars) kamera ukáže za okraj mapy, jsou zakryté.
func fit_camera() -> void:
	if player.map == null:
		return
	var r: Rect2i = player.map.get_used_rect()
	var bars: Vector2 = touch.bars if touch else Vector2.ZERO
	var pad: Vector2 = (Vector2(320, 180) - Vector2(r.size * TILE)).max(Vector2.ZERO) / 2 + bars
	camera.offset.y = bars.y  # hra je nahoře a pruh celý pod ní
	camera.limit_left = int(r.position.x * TILE - pad.x)
	camera.limit_top = int(r.position.y * TILE - pad.y)
	camera.limit_right = int(r.end.x * TILE + pad.x)
	camera.limit_bottom = int(r.end.y * TILE + pad.y)
	camera.reset_smoothing()



func apply_light() -> void:  # cíl signálu Day.changed a volání odjinud
	Light.apply(self)


func map_music() -> void:
	Sound.music(map.get_meta("music", "mine" if map is MineArea else "prison"))


func _unhandled_input(event: InputEvent) -> void:
	Controls.handle_input(self, event)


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
		if node is Warp and node.cell() == cell and node.open_quest and Quests.status(node.open_quest) == "new":
			hud.show_message(tr("THICKET"))
			Sound.sfx("locked")
			return
		if node is Warp and node.cell() == cell and gate_closed(node.target_map):
			hud.show_message(tr("GATE_CLOSED"))
			Sound.sfx("locked")
			return
		if node is Warp and node.cell() == cell and node.evening_only and Day.day == 1 and not Day.tour():
			hud.show_message(tr("WORKSHOP_CLOSED"))
			Sound.sfx("locked")
			return
		if node is Warp and node.cell() == cell:
			if Village.chapter == 2 and Village.in_mine(node.target_map) and not Village.in_mine(map.scene_file_path) and not await Mine.entry(self):
				return
			if Village.chapter == 2 and Village.in_mine(map.scene_file_path) and not Village.in_mine(node.target_map):
				Mine.exit(self)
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
		var reach: int = CombatData.ENEMIES.get(node.enemy_id, {}).get("pounce", 1) if node is Enemy else 0  # lovec zaútočí sám už z dálky
		if node is Enemy and absi(node.cell().x - cell.x) + absi(node.cell().y - cell.y) <= reach:
			Fight.start_battle(self, node.enemy_id, node)
			return
	Tips.step(self)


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
		Fight.collapse(self, false, true)
		return true
	if Hero.c.energy <= 0:
		Fight.collapse(self)
		return true
	if ZONES.has(place) and Day.danger_step(group_rng):
		await Fight.ambush(self, place)
		return true
	return false


## Přechod mezi částmi mapy (vesnice, les) stojí hodinu a mimo vesnici i energii (rozhodl uživatel 10. 12. 2026).
## Kraj mapy: oblasti dolu (dul_2, dul_3) patří k dolu.
## Palisáda (K2-M7, 9.13): brána mezi vesnicí a lesem je od noci (20:00) do rána zavřená.
func gate_closed(target: String) -> bool:
	return Village.chapter == 2 and Day.clock >= Day.NIGHT and [_region(map.scene_file_path), _region(target)].has("vesnice") and [_region(map.scene_file_path), _region(target)].has("les")


func _region(path: String) -> String:
	return path.get_file().get_basename().get_slice("_", 0)


func _region_change(target: String) -> void:
	var from := _region(map.scene_file_path)
	var to := _region(target)
	if Village.chapter == 2 and from != to and from in OUTDOOR and to in OUTDOOR:
		Day.pass_time(REGION_HOURS)  # energii přechod nebere (uživatel 11. 12. 2026)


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
			Talk.talk_to(self, node)
			return true
		if node is Pickup and node.cell() == cell:
			if node.item == "night_candle" and not Stories.candle_ready(self):
				return true
			Sound.sfx("pickup")
			Inventory.add(node.item, 1, true)
			Quests.report(node.event)
			if node.name.begins_with("Mushroom") or node.item in ["dark_opal", "night_candle"]:  # houby, opál a noční svíce dorostou zítra
				Day.picked.append(Mine.mushroom_key(map, node.name))
			if node.item == "dark_opal":  # sebrání temného kamene: přízeň −2 (docs: dalsi-plany 9.12)
				Church.gain_favor(-Church.DARK_PICK)
			node.queue_free()
			hud.show_message(tr("PICKUP_FOUND") % tr(ItemData.ITEMS[node.item].name))
			if node.item == "night_candle":
				Stories.candle_picked(self, node.name == "SviceDaleko")
			return true
		if node is Vein and node.cell() == cell:
			Mine.mine_vein(self, node)
			return true
		if node is ShamanSpot and node.cell() == cell:
			Shaman.use_spot(self, node)
			return true
		if node is Spot and node.covers(cell):
			match node.action:
				"bed": Rest.sleep_in_bed(self)
				"food": Inn.eat(self)
				"meditate": Shaman.meditate_spot(self)
				"station": Workshops.open_station(self, node)
				"chest": open_chest()
			return true
	return false


## Truhla v hájovně (kapitola 2): přesun předmětů mezi batohem a truhlou.
func open_chest() -> void:
	player.busy = true
	chest_ui.open()
	await chest_ui.closed
	player.busy = false


## Skupina nepřátel z tabulky aktuální oblasti. Do Blesku (Š2) nejvýš 1 nepřítel.
func _roll_group(area_map: Node = map) -> Array:
	return CombatData.roll_group(area_map.area if area_map is MineArea else 1, not "lightning_bolt" in Hero.known(), group_rng)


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
