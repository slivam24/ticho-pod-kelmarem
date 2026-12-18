extends SceneTree
## Test úkolu 5 a dungeonu s Krysí matkou (bez okna): godot --headless --path . -s res://tests/test_dungeon.gd

const OFFICE := "res://scenes/maps/kancelar.tscn"
const YARD := "res://scenes/maps/prison.tscn"

var failed := false
var main
var q
var hero
var rep


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


func talk(cell: Vector2i) -> PackedStringArray:
	main.player.interact.emit(cell)
	var out := PackedStringArray([main.dialog.text_label.text])
	while main.dialog.visible:
		if main.dialog.choice_box.get_child_count() > 0:  # Valek nabídne zopakovat úvod: „Nic, díky.“
			main.dialog.choose(main.dialog.choice_box.get_child_count() - 1)
		else:
			main.dialog.advance()
		if main.dialog.visible:
			out.append(main.dialog.text_label.text)
	main.player.busy = false
	main.level_up.hide()
	return out


## Odklikne okna, která přijdou až po rozhovoru (Nový úkol).
func drain() -> void:
	for i in 10:
		await process_frame
		while main.dialog.visible:
			main.dialog.advance()
	main.player.busy = false


## Políčka dosažitelná z pozice hráče (prohledávání do šířky).
func reach() -> Dictionary:
	var p = main.player
	var r := {p.cell: true}
	var todo: Array[Vector2i] = [p.cell]
	while not todo.is_empty():
		var c: Vector2i = todo.pop_front()
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			if not r.has(c + d) and p.can_walk(c + d):
				r[c + d] = true
				todo.append(c + d)
	return r


func near(r: Dictionary, cell: Vector2i) -> bool:
	return [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT].any(func(d): return r.has(cell + d))


## Jednoduchý hráč: léčí se pod 40 %, na víc nepřátel plošné schopnosti, jinak Úder nebo Blesk.
func hero_move(b: Battle) -> void:
	var h: Combatant = b.current()
	var foes := b.foes(h)
	if h.hp < h.max_hp * 0.4 and b.can_use(h, "cure"):
		b.use("cure")
	elif foes.size() > 1 and b.can_use(h, "thunderstorm"):
		b.use("thunderstorm")
	elif b.can_use(h, "lightning_bolt"):
		b.use("lightning_bolt", foes[foes.size() - 1])
	else:
		b.use("strike", foes[foes.size() - 1])  # matka je první, nejdřív krysy


func win_rate(xp: int, runs: int, pts := []) -> float:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var wins := 0
	for i in runs:
		hero.reset()
		hero.add_xp(xp)
		for s in pts:
			hero.add_point(s)
		hero.c.abilities.assign(["strike", "cure", "lightning_bolt", "thunderstorm"])
		var b := Battle.new([hero.c], [Combatant.from_enemy("rat_mother"), Combatant.from_enemy("big_rat"), Combatant.from_enemy("big_rat")], rng)
		var guard := 0
		while b.outcome == "" and guard < 200:
			guard += 1
			if b.current().side == 0:
				hero_move(b)
			else:
				b.enemy_turn()
		if b.outcome == "won":
			wins += 1
	return float(wins) / runs


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	root.get_node("Quests").gates = false
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.battle_ui.delay = 0.0
	q = root.get_node("Quests")
	hero = root.get_node("Hero")
	rep = root.get_node("Reputation")
	var valek := Vector2i(5, 1)  # kancelář
	var dorgan := Vector2i(4, 12)  # nádvoří
	var tunnel := Vector2i(39, 11)
	main.load_map(OFFICE, Vector2i(5, 3))

	for i in range(1, 6):
		q.state["q_s%d" % i] = {"status": "done", "progress": 1}
	for id in ["q_trace", "q_supports", "q_pests"]:
		q.state[id] = {"status": "done", "progress": 1}
	# Kdo úkol nabídne
	check(talk(valek)[0].begins_with("Varn. Jsi tu nový") and q.status("q_dungeon") == "new", "Valek bez reputace mluví obyčejně")
	q.state = {"q_pickaxe": {"status": "done", "progress": 1}}
	for id in ["q_trace", "q_supports", "q_pests"]:
		q.state[id] = {"status": "done", "progress": 1}
	main.load_map(YARD, Vector2i(14, 10))
	rep.inmates = 39
	check(talk(dorgan)[0].begins_with("Rudu poznáš") and q.status("q_dungeon") == "new", "Dorgan pod +40 u vězňů o tunelu mlčí")
	rep.staff = 100
	check(talk(dorgan)[0].begins_with("Rudu poznáš"), "Dorganovi reputace u stráží nestačí")
	rep.staff = 0
	rep.inmates = 40
	check(talk(dorgan)[0].begins_with("Poslouchej, chlapče") and q.status("q_dungeon") == "active", "Dorgan při +40 u vězňů prozradí tunel")
	check(talk(dorgan)[0].begins_with("Tunel je na východní zdi"), "pak připomíná cíl")
	check(main.get_node("Hud/Quests").text.ends_with("Krysí hnízdo v tunelu (0/1)"), "úkol na ukazateli")
	q.state = {}
	for i in range(1, 6):
		q.state["q_s%d" % i] = {"status": "done", "progress": 1}
	for id in ["q_trace", "q_supports", "q_pests"]:
		q.state[id] = {"status": "done", "progress": 1}
	rep.inmates = 100
	rep.staff = 49
	main.load_map(OFFICE, Vector2i(5, 3))
	check(talk(valek)[0].begins_with("Varn. Jsi tu nový"), "Valek pod +50 u stráží nic nenabídne (ani při vězních +100)")
	rep.staff = 50
	var valek_npc: Npc = main.map.get_children().filter(func(n): return n is Npc and n.cell() == valek)[0]
	check(valek_npc.has_news(), "nad Valkem svítí vykřičník (nový úkol)")
	check(talk(valek)[0].begins_with("Varn. Tvoje záznamy") and q.status("q_dungeon") == "active", "Valek při +50 u stráží nabídne tunel")

	var shown := false
	for i in 10:
		await process_frame
		shown = shown or (main.dialog.visible and main.dialog.text_label.text.begins_with("Nový úkol"))
	check(shown, "po přijetí úkolu vyskočí okno Nový úkol")
	await drain()  # okno „Nový úkol“ přijde až po dialogu
	# Tunel
	main.load_map(YARD, Vector2i(14, 10))
	q.state = {}
	check(talk(tunnel)[0].begins_with("Starý tunel je zavřený") and main.map.name == "Prison", "bez úkolu je tunel zavřený")
	q.state = {"q_dungeon": {"status": "active", "progress": 0}}
	main._on_player_interact(tunnel)
	await process_frame
	check(main.map.name == "Dungeon" and main.player.cell == Vector2i(2, 13) and not main.player.busy, "s úkolem tunel vede do dungeonu")

	# Mapa dungeonu
	var r := reach()
	for n in ["BigRat1", "BigRat2", "BigRat3", "RatMother"]:
		check(near(r, main.map.get_node(n).cell()), "%s: jde k ní dojít" % n)
	var collapse: Vector2i = main.map.get_node("Collapse").cell()
	check(main.map.get_node("Warp").cell() == Vector2i(1, 13), "východ zpět do věznice")

	# Souboj s Krysí matkou a dvěma velkými krysami
	hero.reset()
	hero.add_xp(50)
	for i in hero.pending_points():
		hero.add_point("odl")  # jinak by po výhře čekala obrazovka rozdělení bodů
	var nest: Vector2i = main.map.get_node("RatMother").cell()
	main.player.place(nest + Vector2i(0, -2))
	main._on_player_moved(nest + Vector2i(0, -1))
	var b: Battle = main.battle_ui.battle
	check(main.battle_ui.visible and b.fighters.size() == 4, "boss bojuje s dvěma velkými krysami")
	check(b.fighters[1].name_key == "EN_RAT_MOTHER" and b.fighters[1].max_hp == 40, "Krysí matka 40 životů")
	b.fighters[0].hp = 999
	b.fighters[0].max_hp = 999  # Úder často mine, se 100 životy hrdina občas prohrál
	b.fighters[0].max_energy = 100  # Úder od 9. 12. 2026 často mine, bez energie by hrdina usnul
	b.fighters[0].energy = 100
	for f in b.foes(b.fighters[0]):
		f.hp = 1
		f.defense = 0
	var guard := 0
	while main.player.busy and guard < 300:
		guard += 1
		if main.battle_ui.visible and b.outcome == "" and b.current().side == 0 and main.battle_ui.menu.get_child_count() > 0:
			var foes := b.foes(b.fighters[0])
			main.battle_ui._act(b.use("strike", foes[0]))
		await process_frame
	check(b.outcome == "won" and q.is_complete("q_dungeon"), "výhra splní úkol (%s, %d)" % [b.outcome, guard])
	main.load_map("res://scenes/maps/dungeon.tscn", Vector2i(2, 13))
	await process_frame
	check(main.map.get_node_or_null("RatMother") == null, "poražená Krysí matka se už neobjeví")
	check(near(reach(), collapse), "cesta k závalu za hnízdem je volná")
	check(main.map.get_node_or_null("BigRat1") != null, "velké krysy se obnovují jako v dolech")

	# Kolaps v dungeonu: stráže hrdinu odnesou do ubikace
	main.Fight.collapse(main)
	check(main.map.name == "Ubikace" and main.player.cell == Vector2i(2, 3) and main.player.can_walk(Vector2i(2, 3)), "po kolapsu se probudí v ubikaci")
	check(main.dialog.visible and "
".join(main.dialog.lines).contains("vynesly z tunelu"), "dialog o vynesení")
	while main.dialog.visible:
		main.dialog.advance()
	q.state.erase("q_s1")  # kolaps ráno spustil sen Š1 (brány jsou vypnuté), sem nepatří
	main.load_map(YARD, Vector2i(14, 10))
	check(main.player.can_walk(Vector2i(38, 11)), "návrat z tunelu je na volné políčko")

	# Odevzdání u Valka (i když úkol dal Dorgan)
	var inv = root.get_node("Inventory")
	inv.remove("rat_tail", inv.count("rat_tail"))  # ocasy z boje: jejich odevzdání testuje test_events
	rep.reset()
	main.load_map(OFFICE, Vector2i(5, 3))
	var lines := talk(valek)
	check(lines[0].begins_with("Krysí matka je mrtvá?") and q.status("q_dungeon") == "done" and rep.staff == 5, "odevzdání u Valka: stráže +5 %s %s %d" % [lines, q.status("q_dungeon"), rep.staff])
	check(lines[-1] == "Odměna: zkušenosti +10, reputace u stráží +5", lines[-1])
	q.state.q_pickaxe = {"status": "done", "progress": 1}
	for id in ["q_trace", "q_supports", "q_pests"]:
		q.state[id] = {"status": "done", "progress": 1}
	main.load_map(YARD, Vector2i(14, 10))
	root.get_node("Orders").last_end["NPC_DORGAN"] = 999  # po hotovém úkolu 1 by Dorgan mohl nejdřív nabídnout zakázku
	check(talk(dorgan)[0].begins_with("Tunel je čistý. Jestli"), "Dorgan po dokončení")
	main._on_player_interact(tunnel)
	await process_frame
	check(main.map.name == "Dungeon", "tunel zůstává otevřený")

	# Vyvážení (6. 12. 2026): k Matce se chodí kolem úrovně 7 a ta bez lektvarů skoro vždy vyhraje,
	# úroveň 5 bez rozdělených bodů je risk, úroveň 3 spíš prohraje. Strážci cestou ubírají energii a manu.
	var w7 := win_rate(105, 300, ["mdr", "odl", "mdr", "odl", "mdr", "odl"])
	var w5 := win_rate(50, 300)
	var w3 := win_rate(15, 300)
	check(w7 >= 0.7, "úroveň 7: výhra v %d %% soubojů" % int(w7 * 100))  # pásma posunutá 9. 12. 2026: Obrana snižuje i kouzla
	check(w5 >= 0.15 and w5 <= 0.8, "úroveň 5 bez bodů: výhra v %d %% soubojů" % int(w5 * 100))
	check(w3 < w5 and w3 <= 0.5, "úroveň 3: výhra v %d %% soubojů" % int(w3 * 100))
	quit(1 if failed else 0)
