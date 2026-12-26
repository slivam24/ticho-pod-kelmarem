extends SceneTree
## Test boje (bez okna): godot --headless --path . -s res://tests/test_battle.gd

var failed := false


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


func hero() -> Combatant:
	var h = root.get_node("Hero")
	h.reset()
	return h.c


func rat() -> Combatant:
	return Combatant.from_enemy("rat")


## Boj, kde je hrdina na tahu první (iniciativa se hází, zkusíme semínka).
func battle_hero_first(h: Combatant, enemies: Array) -> Battle:
	for s in 100:
		var rng := RandomNumberGenerator.new()
		rng.seed = s
		h.energy = h.max_energy
		var b := Battle.new([h], enemies, rng)
		if b.current() == h:
			return b
	return null


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	var h := hero()
	check(h.max_hp == 10 and h.max_energy == 12 and h.max_mana == 7 and h.defense == 0, "hrdina: život 10, energie 12, mana 7, Obrana 0 (jen z výbavy)")
	var r := rat()
	check(r.hp == 4 and r.defense == 0 and r.abilities == ["bite"], "krysa: 4 životy, Obrana 0, kousnutí")
	check(CombatData.armored(10, 3) == 7 and CombatData.armored(10, 9) == 5 and CombatData.armored(3, 5) == 2 and CombatData.armored(1, 5) == 1, "Obrana ubere 1 za bod, nejvýš polovinu")
	# Kouzla Obrana snižuje (uživatel 9. 12. 2026): Blesk 1d8 + Moudrost 3, s kritickým zásahem až 19, proti Obraně 100 nejvýš polovina
	var worst := 0
	for i in 200:
		h = hero()
		h.abilities.assign(["lightning_bolt"])
		h.mana = 2
		var wall := rat()
		wall.hp = 1000
		wall.max_hp = 1000
		wall.defense = 100
		var bb := battle_hero_first(h, [wall])
		bb.rng.seed = i
		bb.use("lightning_bolt", wall)
		worst = maxi(worst, 1000 - wall.hp)
	check(worst > 0 and worst <= 10, "Blesk proti Obraně 100: nejvýš polovina poškození (%d)" % worst)
	check(CombatData.dodge_need(2, 2) == 20 and CombatData.dodge_need(2, 4) == 18 and CombatData.dodge_need(0, 9) == 16 and CombatData.dodge_need(5, 0) == 20, "úhyb 5 % za bod rozdílu Obratnosti, 5 až 25 %")

	# Pořadí podle iniciativy
	var b := Battle.new([h, ], [rat(), rat()])
	var sorted := true
	for i in b.order.size() - 1:
		sorted = sorted and b.order[i].initiative >= b.order[i + 1].initiative
	check(sorted and b.order.size() == 3, "pořadí tahů podle iniciativy")

	# Ceny: Úder 2 energie, Léčení 1 energie + 2 many + cooldown 1, Bouře 1 energie + 5 many + cooldown 3
	h = hero()
	b = battle_hero_first(h, [rat()])
	b.use("strike")
	check(h.energy == 10 and h.mana == 7 and h.cooldowns.strike == 0, "Úder: -2 energie, mana beze změny, bez cooldownu")
	h = hero()
	h.abilities.assign(["strike", "cure", "thunderstorm"])
	var big := rat()
	big.hp = 100
	big.max_hp = 100
	b = battle_hero_first(h, [big])
	h.hp = 1
	b.use("cure")
	check(h.energy == 11 and h.mana == 5 and h.cooldowns.cure == 1, "Léčení: -1 energie, -2 many, cooldown 1")
	b.enemy_turn()
	check(not b.can_use(h, "cure"), "další tah je Léčení na cooldownu")
	b.use("strike")
	b.enemy_turn()
	check(b.can_use(h, "cure"), "o tah později je zase k dispozici")
	h.mana = 1
	check(not b.can_use(h, "cure") and b.use("cure").is_empty(), "bez many nejde kouzlit")
	h = hero()
	h.abilities.assign(["thunderstorm"])
	b = battle_hero_first(h, [big])
	big.hp = 100
	b.use("thunderstorm")
	check(h.energy == 11 and h.mana == 2 and h.cooldowns.thunderstorm == 3, "Bouře: -1 energie, -5 many, cooldown 3")
	check(big.hp < 100 and big.hp >= 100 - 27, "Bouře zraní (3d8 + Moudrost, nejvýš 27)")

	# Léčení nepřeléčí
	h = hero()
	h.abilities.assign(["cure"])
	b = battle_hero_first(h, [big])
	h.hp = 9
	b.use("cure")
	check(h.hp == 10, "Léčení nepřeléčí nad maximum")

	# Celý boj: Úder proti krysám, dokud boj neskončí
	var wins := 0
	for s in 200:
		h = hero()
		var rng := RandomNumberGenerator.new()
		rng.seed = s
		var rats := [rat()]
		b = Battle.new([h], rats, rng)
		var guard := 0
		while b.outcome == "" and guard < 100:
			guard += 1
			if b.current().side == 0:
				b.use("strike")
			else:
				b.enemy_turn()
		if b.outcome == "won":
			wins += 1
			if wins == 1:
				check(b.xp_gain == 1 and not rats[0].alive(), "výhra: krysa mrtvá, zkušenost +1")
	check(wins >= 175, "hrdina porazí krysu skoro vždy (%d/200)" % wins)

	# Útěk před krysou: d20 + 2 >= 5 = 90 %
	var fled := 0
	for s in 2000:
		var rng := RandomNumberGenerator.new()
		rng.seed = s
		b = Battle.new([hero()], [rat()], rng)
		b.turn = b.order.find(b.fighters[0])
		b.flee()
		fled += 1 if b.outcome == "fled" else 0
	check(fled > 1700 and fled < 1900, "útěk před krysou se daří asi v 90 %% (%d/2000)" % fled)

	# Prohra: 0 energie -> usne, 0 života -> lost
	h = hero()
	big = rat()
	big.hp = 100
	b = battle_hero_first(h, [big])
	h.energy = 2
	b.use("strike")
	check(b.outcome == "asleep", "poslední energie -> hrdina usne a boj končí")
	h = hero()
	h.defense = -100
	h.hp = 1
	h.energy = 999  # jinak hrdina při sérii minutí usne dřív, než prohraje
	big = rat()
	big.hp = 100
	b = Battle.new([h], [big])
	var guard := 0
	while b.outcome == "" and guard < 100:
		guard += 1
		if b.current().side == 0:
			b.use("strike")
		else:
			b.enemy_turn()
	check(b.outcome == "lost" and h.hp == 0, "0 životů -> prohra: %s %d tahů, hp %d, energie %d" % [b.outcome, guard, h.hp, h.energy])

	# Celý boj přes obrazovku na mapě
	h = hero()
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.battle_ui.delay = 0.0
	main._on_player_moved(Vector2i(19, 0))
	await process_frame
	var rat_cell: Vector2i = main.map.get_node("Rat1").cell()
	check(not main.player.can_walk(rat_cell), "krysa blokuje pohyb")
	main.player.place(rat_cell + Vector2i.DOWN)
	main._on_player_moved(rat_cell + Vector2i.DOWN)
	check(main.battle_ui.visible and main.player.busy, "dojití ke kryse spustí boj")
	main.battle_ui.battle.rng.seed = 1  # boj z mapy hází bez seedu, test pak občas padal
	# Rychlý lektvar při plném zdraví: nevypije se a tah zůstane hrdinovi
	guard = 0
	while main.battle_ui.menu.get_child_count() == 0 and guard < 50:
		guard += 1
		await process_frame
	var inv = root.get_node("Inventory")
	inv.add("potion_healing")
	h.hp = h.max_hp
	var key := InputEventAction.new()
	key.action = "potion_heal"
	key.pressed = true
	main.battle_ui._unhandled_input(key)
	check(inv.count("potion_healing") == 1 and main.battle_ui.battle.current().side == 0, "plné zdraví: klávesa 1 lektvar ani tah nespálí")
	inv.remove("potion_healing")
	guard = 0
	while main.battle_ui.visible and guard < 200:
		guard += 1
		var bt: Battle = main.battle_ui.battle
		if bt.outcome == "" and bt.current().side == 0 and main.battle_ui.menu.get_child_count() > 0:
			main.battle_ui.choose_ability("strike")
		await process_frame
	await process_frame
	check(not main.battle_ui.visible and not main.player.busy, "po boji se hra vrátí na mapu")
	check(root.get_node("Hero").xp == 1 and not main.map.has_node("Rat1"), "krysa zmizela, zkušenost uložena u hrdiny")
	check(h.energy < 12, "energie spotřebovaná v boji zůstává i po boji")
	# Boj bez útěku musí skončit, i když oběma dojde energie (robot v něm 26. 12. 2026 uvízl): hrdina s 1 energií na Úder nemá
	var stuck := Combatant.new()
	stuck.name_key = "HERO_NAME"
	stuck.defense = 0
	stuck.max_hp = 40
	stuck.hp = 40
	stuck.max_energy = 10
	stuck.energy = 1
	stuck.abilities.assign(["strike"])
	var tired := Combatant.from_enemy("mayor_guard")
	tired.energy = 0
	var fight := Battle.new([stuck], [tired])
	var turns := 0
	while fight.outcome == "" and turns < 500:
		turns += 1
		if fight.current().side == 0:
			fight.flee()
		else:
			fight.enemy_turn()
	check(fight.outcome == "lost", "boj bez útěku a bez energie skončí prohrou, ne zaseknutím (%d tahů)" % turns)
	quit(1 if failed else 0)
