extends SceneTree
## Test schopností a obrazovky postavy (bez okna): godot --headless --path . -s res://tests/test_abilities.gd

var failed := false


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	var hero = root.get_node("Hero")
	hero.reset()
	check(hero.known() == ["strike"] and hero.c.abilities == ["strike"], "na začátku jen Úder")
	hero.add_xp(50)
	check(hero.known() == ["strike"], "úrovně schopnosti neodemknou, jen úkoly")
	hero.unlock("cure")
	hero.unlock("meditate")
	hero.unlock("lightning_bolt")
	check(hero.known() == ["strike", "cure", "meditate", "lightning_bolt"] and hero.c.abilities.size() == 4, "Léčení, Meditace a Blesk z úkolů, vše v boji (4)")
	hero.unlock("thunderstorm")
	check(hero.known().size() == 5 and "thunderstorm" in hero.known() and hero.c.abilities.size() == 4, "Bouře z úkolu, do boje jen 4")

	# Výběr 4 do boje
	var c: Combatant = hero.c
	check(not hero.toggle_loadout("thunderstorm"), "plný výběr: pátá schopnost nejde přidat")
	check(hero.toggle_loadout("meditate") and c.abilities.size() == 3, "odebrání Meditace")
	check(hero.toggle_loadout("thunderstorm") and "thunderstorm" in c.abilities, "přidání Bouře")
	for id in ["strike", "cure", "lightning_bolt"]:
		hero.toggle_loadout(id)
	check(c.abilities == ["thunderstorm"] and not hero.toggle_loadout("thunderstorm"), "poslední schopnost nejde odebrat")
	hero.reset()
	check(not hero.toggle_loadout("lightning_bolt") and not hero.unlock("hack"), "neodemčenou ani neexistující schopnost nejde přidat")
	check(hero.unlock("cure") and not hero.unlock("cure") and hero.c.abilities == ["strike", "cure"], "unlock odemkne a vezme do boje, podruhé nic")

	# Schopnosti v boji
	hero.reset()
	hero.add_xp(50)
	hero.c.abilities.assign(["thunderstorm", "cure", "meditate", "lightning_bolt"])
	hero.unlock("thunderstorm")
	var rats := [Combatant.from_enemy("rat"), Combatant.from_enemy("rat")]
	for r in rats:
		r.hp = 100
		r.max_hp = 100
	var b := Battle.new([hero.c], rats)
	b.turn = b.order.find(hero.c)
	b.use("thunderstorm")
	check(rats.all(func(r): return r.hp < 100 and r.hp >= 100 - 24 - 5), "Bouře zasáhne všechny nepřátele (3d8 + Moudrost, polovina při úspěchu)")
	check(hero.c.mana == hero.c.max_mana - 5 and hero.c.energy == hero.c.max_energy - 1 and hero.c.cooldowns.thunderstorm == 3, "Bouře: 1 energie, 5 many, cooldown 3")
	b.turn = b.order.find(hero.c)
	hero.c.hp = 1
	hero.c.statuses = {"poison": 2}
	b.use("cure")
	check(hero.c.hp >= 1 + 2 + 3 and hero.c.hp <= 1 + 16 + 3, "Léčení léčí 2d8 + Moudrost")
	check(hero.c.statuses.is_empty(), "Léčení od úrovně 3 zruší otravu")
	check(hero.c.mana == hero.c.max_mana - 7 and hero.c.cooldowns.cure == 1, "Léčení: 2 many, cooldown 1")
	b.turn = b.order.find(hero.c)
	var mana0: int = hero.c.mana
	var en0: int = hero.c.energy
	hero.c.mana = 0
	b.use("meditate")
	check(hero.c.mana == 4 and hero.c.energy == en0 + 2 and hero.c.meditated, "Meditace: +4 many, první za den +2 energie (nad maximum)")
	check(hero.c.cooldowns.meditate == 4, "Meditace: cooldown 4")
	hero.c.cooldowns.meditate = 0
	hero.c.energy = hero.c.max_energy
	hero.c.meditated = false
	b.turn = b.order.find(hero.c)
	b.use("meditate")
	check(hero.c.energy == hero.c.max_energy + 2, "Meditace dá energii i nad maximum")
	hero.c.cooldowns.meditate = 0
	b.turn = b.order.find(hero.c)
	en0 = hero.c.energy
	b.use("meditate")
	check(hero.c.energy == en0, "druhá Meditace dne dá jen energii nic")
	hero.c.abilities.assign(["strike"])
	b.turn = b.order.find(hero.c)
	var en1: int = hero.c.energy
	var mana1: int = hero.c.mana
	b.use("strike", rats[0])
	check(hero.c.energy == en1 - 2 and hero.c.mana == mana1, "Úder stojí 2 energie a žádnou manu")
	b.turn = b.order.find(hero.c)
	check(b.use("cure").is_empty(), "schopnost mimo výběr do boje nejde použít")

	# Úder: zásah d20 + Inteligence + bonus - 3 proti 11 + Obratnost cíle, poškození 2d8 + 2x Síla
	hero.reset()
	var tough := Combatant.from_enemy("rat")
	tough.hp = 1000
	tough.max_hp = 1000
	tough.mods.obr = 3  # obratná krysa
	var hits := 0
	var lo := 999
	var hi := 0
	for i in 300:
		hero.c.energy = 20
		var bb := Battle.new([hero.c], [tough])
		bb.turn = bb.order.find(hero.c)
		tough.hp = 1000
		var before: int = tough.hp
		bb.use("strike", tough)
		if tough.hp < before:
			hits += 1
			lo = mini(lo, before - tough.hp)
			hi = maxi(hi, before - tough.hp)
	check(hits > 30 and hits < 150, "Úder proti obratné kryse zasáhne málokdy (%d ze 300)" % hits)
	check(lo >= 2 + 2 and hi <= 32 + 2, "poškození Úderu 2d8 + 2x Síla, při kritu 4d8 (%d až %d)" % [lo, hi])

	# Útěk podle nepřítele
	tough.hp = 10
	var easy := 0
	var hard := 0
	var strong := Combatant.from_enemy("rat_mother")
	for i in 400:
		var fb := Battle.new([hero.c], [Combatant.from_enemy("rat")])
		fb.turn = fb.order.find(hero.c)
		if not fb.flee().is_empty() and fb.outcome == "fled":
			easy += 1
		var fb2 := Battle.new([hero.c], [Combatant.from_enemy("rat"), strong])
		fb2.turn = fb2.order.find(hero.c)
		if not fb2.flee().is_empty() and fb2.outcome == "fled":
			hard += 1
	check(Battle.new([hero.c], [Combatant.from_enemy("rat"), strong]).flee_dc(hero.c) == 14, "obtížnost útěku = nejsilnější nepřítel (matka 14)")
	check(easy > 300 and hard < 230 and hard > 130, "útěk před krysou (5) téměř vždy, před matkou (14) asi z 45 % (%d, %d ze 400)" % [easy, hard])

	# Uložení výběru
	hero.reset()
	hero.add_xp(15)
	hero.unlock("cure")
	hero.unlock("meditate")
	hero.unlock("lightning_bolt")
	hero.toggle_loadout("lightning_bolt")
	hero.c.casts["lightning_bolt"] = 3
	hero.c.meditated = true
	var saved: Dictionary = JSON.parse_string(JSON.stringify(hero.to_save()))
	hero.reset()
	hero.load_state(saved)
	check(hero.c.abilities == ["strike", "cure", "meditate"] and hero.known().size() == 4, "výběr do boje a odemčené se uloží a načte")
	check(hero.c.casts.get("lightning_bolt") == 3 and hero.c.meditated, "počet seslání a Meditace dne se uloží")
	saved.loadout = ["thunderstorm", "hack", "strike"]
	hero.load_state(saved)
	check(hero.c.abilities == ["strike"], "neznámé a nenaučené schopnosti se při načtení zahodí")
	saved.loadout = 5
	check(not hero.can_load(saved), "vadný výběr v uložené hře odmítnut")

	# Obrazovka postavy
	check(InputMap.has_action("menu"), "akce menu (Tab / Start) existuje")
	hero.reset()
	hero.add_xp(5)
	hero.unlock("cure")
	hero.unlock("meditate")
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var ev := InputEventAction.new()
	ev.action = "menu"
	ev.pressed = true
	Input.parse_input_event(ev)
	await process_frame
	await process_frame
	var ch = main.character
	check(ch.visible and main.player.busy, "Tab otevře obrazovku postavy a zastaví hráče")
	check(ch.info.text.begins_with("Úroveň 2\nZkušenosti 5/15"), "staty na obrazovce")
	check(ch.abilities.get_child_count() == 3 and ch.points_button.visible, "3 známé schopnosti a tlačítko pro body")
	ch.toggle("meditate")
	check(not "meditate" in hero.c.abilities and ch.abilities.get_child(2).text.begins_with("[  ]"), "odebrání schopnosti na obrazovce")
	ch.toggle("strike")
	ch.toggle("cure")
	check(ch.detail.text.begins_with("Aspoň jedna"), "hláška u posledního výběru")
	ch.points_button.pressed.emit()
	await process_frame
	check(main.level_up.visible and not ch.visible, "Rozdělit body otevře výběr vlastnosti")
	main.level_up.choose("odl")
	await process_frame
	check(ch.visible and not ch.points_button.visible, "po rozdělení se vrátí obrazovka postavy")
	Input.parse_input_event(ev)
	await process_frame
	await process_frame
	check(main.stats_ui.visible and not ch.visible, "E přepne na záložku Staty")
	Input.parse_input_event(ev)
	await process_frame
	await process_frame
	check(ch.visible and ch.page == "abilities" and ch.abilities.visible and not ch.equipment.visible, "další E přepne na záložku Schopnosti")
	var q := InputEventKey.new()
	q.physical_keycode = KEY_Q
	q.pressed = true
	for i in 2:
		Input.parse_input_event(q)
		await process_frame
		await process_frame
	check(ch.visible and ch.page == "stats", "dvakrát Q vrátí přes Staty na záložku Postava")
	var esc := InputEventAction.new()
	esc.action = "ui_cancel"
	esc.pressed = true
	Input.parse_input_event(esc)
	await process_frame
	await process_frame
	check(not ch.visible and not main.player.busy, "Esc menu zavře")
	quit(1 if failed else 0)
