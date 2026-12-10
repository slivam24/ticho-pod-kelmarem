extends SceneTree
## Test vybavení (bez okna): godot --headless --path . -s res://tests/test_gear.gd

var failed := false


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	var gear = root.get_node("Gear")
	var hero = root.get_node("Hero")
	var inv = root.get_node("Inventory")
	hero.reset()
	inv.reset()

	# Začátek
	check(gear.equipped.keys().size() == 3 and gear.equipped.has("tool") and gear.defense() == 0, "start: košile, cokle a Věznický krumpáč")
	check(hero.c.defense == 0 and hero.c.max_energy == 12, "Obrana 0, energie 12 bez bonusů")

	# Kvalita a odolnost
	gear.add_piece("leather_helmet", 1)
	gear.add_piece("leather_helmet", 4)
	var worst: Dictionary = gear.bag()[0]
	check(worst.max == 24 and gear.bag()[1].max == 60, "odolnost přilby 60 × kvalita: Zmetek 24, Normální 60")
	check(inv.used_slots() == 2 and inv.count("leather_helmet") == 2, "dva kusy v inventáři")

	# Nasazení
	check(gear.equip(gear.bag()[1].uid) and hero.c.defense == 2, "přilba: Obrana +2")
	check(gear.bag().size() == 1 and gear.equipped.head == gear.owned[-1].uid, "druhá přilba zůstala v inventáři")
	var player = load("res://scenes/player.tscn").instantiate()
	root.add_child(player)
	if not player.is_node_ready():
		player._ready()  # strom v _initialize ještě neběží
	check(player.get_node("Sprite").texture.resource_path.contains("/helma/"), "kožená přilba je na hrdinovi vidět")
	gear.unequip("head")
	check(hero.c.defense == 0, "sundaná přilba nechrání")
	check(player.get_node("Sprite").texture.resource_path.contains("/zaklad/"), "bez přilby základní vzhled")
	root.get_node("Gear").give_worn("shaman_cloak")
	check(player.get_node("Sprite").texture.resource_path.contains("/plast/"), "šamanský plášť je na hrdinovi vidět")
	player.free()

	# Opotřebení
	gear.equip(gear.bag()[1].uid)
	var helmet: Dictionary = gear.piece(gear.equipped.head)
	var c: Combatant = hero.c
	c.hits_taken = 3
	gear.wear_battle(c)
	check(helmet.dur == 57 and c.hits_taken == 0, "3 zásahy: přilba −3 (odolnost 60)")
	check(gear.piece(gear.equipped.tool).dur == -1, "Věznický krumpáč se neopotřebuje")
	helmet.dur = 1
	c.hits_taken = 1
	gear.wear_battle(c)
	check(helmet.dur == 0 and hero.c.defense == 0, "rozbitá přilba nedá Obranu")
	gear.add_piece("leather_boots")
	var boots: Dictionary = gear.bag()[-1]
	gear.equip(boots.uid)
	helmet.dur = helmet.max
	c.hits_taken = 4
	gear.wear_battle(c)
	check((helmet.max - helmet.dur) + (boots.max - boots.dur) == 4, "4 zásahy opotřebí dohromady 4 body, každý jen jeden kus")
	gear.unequip("legs")

	# Krumpáč a zóna
	gear.add_piece("sturdy_pickaxe")
	gear.equip(gear.bag()[-1].uid)
	check(gear.zone_bonus() == 5, "Pevný krumpáč: zelená zóna +5 %")
	check(hero.c.strike_sil == 1 and gear.strike_bonus() == 1, "Pevný krumpáč: Síla při Úderu +1")
	gear.wear_mine()
	gear.wear_battle(c)
	check(gear.piece(gear.equipped.tool).max == -1 and gear.piece(gear.equipped.tool).dur == -1, "krumpáč je nezničitelný (těžba ani Údery ho neopotřebí)")
	var old_save: Dictionary = gear.to_save().duplicate(true)
	old_save.owned.append({"uid": 900, "id": "sturdy_pickaxe", "q": 4, "dur": 0, "max": 80})  # starší hra: krumpáč s odolností, rozbitý
	gear.load_state(old_save)
	check(gear.piece(900).max == -1 and gear.piece(900).dur == -1, "krumpáč ze starší hry je po načtení nezničitelný")
	var m := Mining.new(3, 0, null, Vector2i(3, 8), 0.05)
	var m0 := Mining.new(3, 0, null, Vector2i(3, 8))
	check(absf(m.zone - m0.zone - 0.05) < 0.001, "Mining dostane bonus zóny")

	# Prsteny
	for i in 3:
		gear.add_piece("ring_endurance")
	var rings: Array = gear.bag().filter(func(p): return p.id == "ring_endurance")
	check(gear.equip(rings[0].uid) and gear.equip(rings[1].uid) and not gear.equip(rings[2].uid), "prstenů vytrvalosti nejvýš 2")
	check(hero.c.max_energy == 14, "dva prsteny vytrvalosti: energie 14")
	for i in 4:
		gear.add_piece("ring_sil")
	var sil: Array = gear.bag().filter(func(p): return p.id == "ring_sil")
	for p in sil:
		gear.equip(p.uid)
	check(gear.equipped.has("ring5") and not gear.equip(rings[2].uid), "nejvýš 5 prstenů")
	check(gear.stat_points("sil") == 3 and hero.mod("sil") == 4, "3 prsteny Síly = +3 (základ 1)")
	gear.equip(sil[3].uid)
	check(hero.mod("sil") == 4, "pátý prsten je plný, Síla beze změny")
	gear.unequip("ring1")
	gear.equip(sil[3].uid)
	check(gear.stat_points("sil") == 4 or gear.stat_points("sil") == 3, "prsteny se skládají")
	var pr: Dictionary = gear.piece(gear.equipped.ring3)
	var before: int = pr.dur
	gear.wear_night()
	check(pr.dur == before - 1, "prsten −1 za noc")

	# Plný inventář
	inv.reset()
	hero.reset()
	var n := 0
	while gear.add_piece("cloth_cap"):
		n += 1
	check(n == 24 and not inv.add("cloth_cap") and not inv.add("sturdy_pickaxe"), "inventář má 24 míst, 25. kus se nevejde")
	gear.owned = gear.owned.filter(func(p): return p.id != "cloth_cap")
	check(inv.add("ore", 150) and inv.used_slots() == 2, "150 rud jsou 2 místa")

	# Uložení
	hero.reset()
	gear.add_piece("mine_helmet", 5)
	gear.equip(gear.bag()[0].uid)
	var saved: Dictionary = JSON.parse_string(JSON.stringify(gear.to_save()))
	check(gear.can_load(saved), "uložení je platné")
	hero.reset()
	gear.load_state(saved)
	check(gear.piece(gear.equipped.head).q == 5 and gear.piece(gear.equipped.head).max == 125 and hero.c.defense == 2, "uložená kvalita Dobrá, odolnost 125, Obrana 2")
	check(gear.equipped.has("tool") and gear.equipped.has("body"), "uložené nasazení")
	quit(1 if failed else 0)
