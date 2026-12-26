## Doly: sběrné houby, rozmístění krys, těžba žíly a civilní důl kapitoly 2 (vstup s poplatkem nebo odvodem, odchod, nálezy).

## Sběrné houby podle oblasti (docs: další plány 4.1).
const MUSHROOMS := {1: {"cave_bolete": 4}, 2: {"cave_bolete": 3, "glowcap": 2}, 3: {"glowcap": 4}}
const PICKUP := preload("res://scenes/pickup.tscn")
const RAT_SPACING := 5  ## skupiny krys stojí aspoň tolik dlaždic od sebe
const RAT_FROM_ENTRY := 7  ## a aspoň tolik od hrdiny a od přechodů

## Sběrné houby (docs: další plány 4.1, upřesnil uživatel 7. 12. 2026): dekorativní houby nejsou, sběrné rostou
## na volné podlaze, každý den jinde (los podle dne a mapy). Sebraná houba se objeví až další den. Neblokují cestu.
static func spawn_mushrooms(main: Node, area_map: MineArea) -> void:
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
			taken[Vector2i(node.position / main.TILE)] = true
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
				p.position = Vector2(free[k] * main.TILE)
				area_map.add_child(p)
			k += 1


static func mushroom_key(area_map: Node, node_name: String) -> String:
	return "%s:%s" % [area_map.scene_file_path, node_name]


static func _shuffle(a: Array, rng: RandomNumberGenerator) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = a[i]
		a[i] = a[j]
		a[j] = t


## Skupiny krys stojí při každém vstupu jinde (rozhodl uživatel 6. 12. 2026): na místě dosažitelném od vstupu,
## uprostřed prostoru (všech 8 sousedů volných, dá se obejít), ne u ložiska ani jiné věci, dál od vstupu i od sebe.
## Když vhodné místo není, skupina zůstane na výchozím místě z mapy.
static func scatter_rats(main: Node, entry: Vector2i) -> void:
	var rats: Array = main.map.get_children().filter(func(n): return n is Enemy and not n.quest_id)
	if rats.is_empty():
		return
	var blocked := {}
	var exits: Array[Vector2i] = [entry]
	for n in main.map.get_children():
		if n.is_in_group("blocker") and not n in rats:
			blocked[n.cell()] = true
		if n is Warp:
			exits.append(n.cell())
	var free := func(c: Vector2i) -> bool:
		return not main.player.solid_at(c) and not blocked.has(c)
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
		var c: Vector2i = ok[main.group_rng.randi_range(0, ok.size() - 1)]
		r.position = Vector2(c * main.TILE)
		placed.append(c)


## Vstup do civilního dolu: povolení, pak volba zaplatit nebo odvést (jednou za den, poslední volba je první).
static func entry(main: Node) -> bool:
	if not Village.has_permit():
		main.hud.show_message(main.tr("MINE_NO_PERMIT"))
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
	var opts := [["pay", main.tr("MINE_PAY") % fee], ["tithe", main.tr("MINE_TITHE") % roundi(Village.TITHE_SHARE * Village.mine_discount() * 100)]]
	if Village.mine_mode == "tithe":
		opts.reverse()
	var labels := PackedStringArray(opts.map(func(o): return o[1]))
	labels.append("MINE_LEAVE")
	main.player.busy = true
	main.dialog.portrait = null
	main.dialog.start("NPC_STEWARD", PackedStringArray([main.tr("MINE_ASK") % fee]), labels)
	var i: int = await main.dialog.chosen
	main.player.busy = false  # volba bez dalšího dialogu hráče sama neuvolní
	if i < 0 or i >= opts.size():
		return false
	if opts[i][0] == "pay":
		if Inventory.gold < fee:
			main.hud.show_message(main.tr("INN_NO_GOLD") % fee)
			return false
		Inventory.gold -= fee
		Inventory.changed.emit()
		Sound.sfx("coin")
	Village.mine_mode = opts[i][0]
	Village.mine_day = Day.day
	Village.tithe_ore = 0
	return true


## Odchod z civilního dolu: v režimu odvodu se odevzdá polovina vytěžené rudy.
static func exit(main: Node) -> void:
	var due := take_tithe()
	if due > 0:
		main.hud.show_message(main.tr("MINE_TITHE_TAKEN") % due)


## Odebere dnešní odvod a vrátí, kolik rudy to bylo (odchod z dolu i kolaps v něm).
static func take_tithe() -> int:
	var due := mini(Village.tithe_due(), Inventory.count("ore"))
	Village.tithe_ore = 0
	if due > 0:
		Inventory.remove("ore", due)
	return due


## Vzácné nálezy v civilním dole (bez odvodu): úlomky kamene, drahý kámen, krystal.
static func finds(main: Node) -> String:
	var out := ""
	for id in Village.FINDS:
		if main.group_rng.randf() < Village.FINDS[id] * (3 if Hero.has_perk("gem_eye") else 1):  # Oko pro kameny
			Inventory.add(id, 1, true)
			out += "  " + main.tr("PICKUP_FOUND") % main.tr(ItemData.ITEMS[id].name)
	return out


## Strom voleb Těžby: u ložiska nabídne na dosažené úrovni 3, 5, 7 a 9 dvě schopnosti, vybraná platí napořád.
static func pick_perks(main: Node) -> void:
	while Hero.pending_mine_perk() > 0:
		var lvl: int = Hero.pending_mine_perk()
		var labels := PackedStringArray()
		for id in Hero.MINE_PERKS[lvl]:
			var key: String = "PERK_" + id.to_upper()
			labels.append("%s: %s" % [main.tr(key), main.tr(key + "_DESC")])
		main.dialog.portrait = null
		main.dialog.start("HERO_NAME", PackedStringArray([main.tr("MINE_PERK_ASK") % lvl]), labels)
		var i: int = await main.dialog.chosen
		Hero.mine_perks[lvl] = Hero.MINE_PERKS[lvl][i]
		Sound.sfx("level_up")


## Těžba žíly: 1 energie, minihra, ruda do inventáře, případně krysa (docs: Těžba).
static func mine_vein(main: Node, vein: Vein) -> void:
	if Village.chapter == 2 and Village.in_mine(main.map.scene_file_path) and Village.mine_day != Day.day and not await entry(main):
		return  # po kolapsu v dole se ráno platí znovu
	var extra := 1 if Day.pickaxe_hidden else 0  # rival schoval krumpáč: první úder navíc stojí energii
	if Hero.c.energy < 1 + extra:
		main.hud.show_message(main.tr("MINE_NO_ENERGY"))
		return
	main.player.busy = true
	await pick_perks(main)
	Hero.c.energy -= extra
	Day.pickaxe_hidden = false
	var game: Mining
	if main.map is MineArea:
		game = main.Help.mining_for_hero(main.fixed_rng, Vector2i(main.map.resist_min, main.map.resist_max))
		game.ore_yield = main.map.ore_yield + (maxi(1, main.map.ore_yield / 3) if vein.rich else 0)  # bohatá žíla: třetina navíc, aspoň 1
		game.rat_base = main.map.rat_base
	else:
		game = main.Help.mining_for_hero(main.fixed_rng)
	game.cross_time *= 1.0 + Mining.DEX_SLOW * maxi(0, Hero.mod("obr"))
	game.hero = Hero.c
	vein.disguised = false  # při těžbě se pozná, jestli je bohatá
	main.mining_ui.start(game)
	await main.mining_ui.finished
	if game.broken():
		Gear.wear_mine()
		vein.queue_free()  # ložiska se obnoví při dalším vstupu do oblasti
	Day.work(game.results.size())  # každý úder 1 energie (mining.gd na Day sahat nesmí, testy ho kompilují bez autoloadů)
	var ore := game.ore()
	var msg := main.tr("MINE_ORE") % ore
	if ore > 0:
		Inventory.add("ore", ore, true)
		Quests.report("mine_ore", ore)
		if Village.in_mine(main.map.scene_file_path) and Village.mine_mode == "tithe":
			Village.tithe_ore += ore
		if Hero.add_mining_xp(ore) > 0:
			msg += "  " + main.tr("MINE_LEVEL") % Hero.mining_level()
	if game.broken() and Village.in_mine(main.map.scene_file_path):
		msg += finds(main)
	if game.broken() and Hero.thrift_refund(game.results) > 0:
		msg += "  " + main.tr("PERK_THRIFTY_STRIKE_DONE")
	if (Day.day > 1 or Day.intro == 0) and game.rat_appears():
		main.hud.show_message(main.tr("MINE_RAT"))
		var group: Array = main._roll_group()
		await main.Fight.start_battle(main, group[0], null, group.slice(1))
	elif Hero.c.energy <= 0:
		main.Fight.collapse(main)
	else:
		main.hud.show_message(msg)
		if main.map is MineArea and Village.chapter == 1:  # události z dolů jsou z vězení
			await main.field_event("mine")
	main.player.busy = false
