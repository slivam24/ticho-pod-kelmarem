extends SceneTree
## Test kapitoly 2, přechod a jádro vesnice (bez okna): godot --headless --path . -s res://tests/test_chapter2.gd

var failed := false
var main


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


## Odklikne dialog a vrátí jeho řádky (volby nechá otevřené).
func read_dialog() -> PackedStringArray:
	var out := PackedStringArray([main.dialog.text_label.text])
	while main.dialog.visible and main.dialog.choice_box.get_child_count() == 0:
		main.dialog.advance()
		if main.dialog.visible:
			out.append(main.dialog.text_label.text)
	return out


func choices() -> PackedStringArray:
	var out := PackedStringArray()
	for b in main.dialog.choice_box.get_children():
		out.append(b.text)
	return out


var seen := PackedStringArray()  ## volby, které viděla answer_later


## Odpoví na volbu dialogu, který otevře právě volaná korutina (main ji čeká).
func answer_later(i: int) -> void:
	await frames(1)
	read_dialog()
	seen = choices()
	main.dialog.choose(i)


func frames(n := 3) -> void:
	for i in n:
		await process_frame


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var village = root.get_node("Village")
	var rep = root.get_node("Reputation")
	var inv = root.get_node("Inventory")
	var hero = root.get_node("Hero")
	var day = root.get_node("Day")
	var q = root.get_node("Quests")

	# Začít kapitolou 2 z menu: připravený hrdina, příchod do vesnice
	main.new_chapter2()
	await frames()
	var lines := read_dialog()
	check(lines[0].begins_with("Cesta od Kamenné brány") and lines.size() >= 3, "příchod do Dolního Brodu: " + str(lines.size()))
	await frames()
	check(main.map.scene_file_path == village.VILLAGE and village.chapter == 2 and not main.player.busy, "hrdina stojí ve vesnici, kapitola 2")
	check(hero.level() == 10 and hero.known().size() == 5 and hero.pending_points() == 0, "připravený hrdina: úroveň 10, všech pět schopností, body rozdělené")
	# Rozložení úkolů (uživatel 26. 12. 2026): nejvýš 3 nové denně a hrdina ví, kdo ho shání
	var d0: int = day.day
	var state0: Dictionary = q.state.duplicate(true)
	var most := 0
	for i in 12:
		day.day = d0 + i
		var today := 0
		while not q.waiting().is_empty() and today < 10:  # hráč, který všechno hned splní
			var id: String = q.waiting()[0]
			q.state[id] = {"status": "done", "progress": 0, "since": day.day, "flags": {}}
			today += 1
		most = maxi(most, today)
		if i == 0:
			check(today == 2, "den příchodu: jen starosta a Valek, je %d" % today)
	check(most <= q.VILLAGE_NEW and most > 0, "nejvýš 3 nové úkoly denně: %d" % most)
	check(["q_k2_lanterns", "q_k2_whetstone", "q_k2_aprons", "q_k2_fence"].all(func(id): return q.status(id) == "done"), "do 12. dne se nabídnou všechny úkoly skupin")
	q.state = state0
	day.day = d0 + 2
	for i in 3:
		q.state[["q_soup", "q_v1", "q_v2"][i]] = {"status": "active", "progress": 0, "since": day.day, "flags": {}}
	check(q.waiting().is_empty() and not q.available("q_k2_nails", "NPC_SMITH"), "po třech nových úkolech už dnes nikdo další nedá")
	day.day += 1
	check("q_k2_nails" in q.waiting(), "druhý den kovář shání hrdinu")
	main.hud.refresh()
	check(not q.valek_waiting() and not main.hud.list.text.contains(tr("HUD_VALEK_WANTS")), "vzkaz od předáka patří jen do kapitoly 1")
	check(main.hud.list.text.contains("Kovář Bořek tě shání (kovárna)"), "HUD řekne, kdo a kde: " + main.hud.list.text)
	check("\n".join(main.Rest.morning_news(main)).contains("Kovář Bořek (kovárna)"), "ráno zpráva, kdo hrdinu shání")
	q.tracked = "q_k2_nails"
	check(main.tracker.find_target() != Vector2i(-1, -1), "šipka vede k tomu, kdo hrdinu shání")
	q.tracked = ""
	q.state = state0
	day.day = d0
	village.start_day -= 30  # další testy nečekají na dny ve vesnici
	main.hud.refresh()
	check(main.hud.day_label.text.contains("Hlášení do dne %d" % village.report_by()), "HUD: hlášení místo normy: " + main.hud.day_label.text)
	check(day.norm_done and day.phase() == "village", "ve vesnici není norma")
	check(rep.mayor == 0 and rep.merchants == 0 and rep.staff == 60, "reputace vesnice od nuly, vězeňská zůstává")
	check(inv.count("package") == 0 and inv.count("seal_fragment") == 0, "úkolové věci z vězení nejsou")

	# Výroba po podkategoriích (K2-M3): převod z Výroby 5, obtížnost nad úrovní, zkažené suroviny, záporné efekty kvality
	var craft = root.get_node("Craft")
	var gear = root.get_node("Gear")
	check(hero.craft_sub.size() == 4 and hero.sub_level("smithing") == 5 and hero.sub_level("cooking") == 5 and hero.craft_level() == 5, "řemesla převzala Výrobu 5: " + str(hero.craft_sub))
	hero.craft_sub["smithing"] = hero.CRAFT_XP[1]  # Kování 2
	check(craft.gap("ring_cha") == 6 and craft.listed("ring_cha") and craft.missing("ring_cha") != "CRAFT_TOO_HARD", "prsten Charismy 6 nad Kováním 2 jde zkusit")
	hero.craft_sub["smithing"] = 0  # Kování 1
	check(craft.missing("ring_cha") == "CRAFT_TOO_HARD" and not craft.listed("ring_cha"), "7 nad úrovní už ne")
	check(craft.quality_of(0.9, 2) == 4 and craft.quality_of(0.84, 1) == 3 and craft.quality_of(0.84) == 4, "prahy o 5 % výš za úroveň")
	hero.craft_sub["smithing"] = hero.CRAFT_XP[1]
	inv.add("copper_wire", 4, true)
	var wire: int = inv.count("copper_wire")
	var overall: int = hero.craft_xp
	var res: Dictionary = craft.finish("ring_int", 0.7)  # 5 nad úrovní, Slabá
	check(res.get("ruined", false) and inv.count("copper_wire") == wire - 4 and hero.craft_sub.smithing == hero.CRAFT_XP[1] + 1, "od 4 nad úrovní Slabá zničí suroviny, +1 zk.: " + str(res))
	check(hero.craft_xp == overall + 1, "celková Výroba dostane polovinu (nahoru)")
	inv.add("copper_brick", 2, true)
	var sew0: int = hero.craft_sub.sewing
	res = craft.finish("draw", 1.0)
	check(not res.get("ruined", false) and res.xp >= 1 and hero.craft_sub.sewing == sew0, "drát: zkušenosti jen Kování " + str(res.xp))
	var bad: Dictionary = gear._make("leather_vest", 2)
	var scrap: Dictionary = gear._make("ring_sil", 1)
	check(gear.value(bad, 2, true) == 1 and gear.value(scrap, 1) == -1 and gear.value(gear._make("leather_vest", 6), 2, true) == 3, "Špatná −1, Zmetek −2 ke statistikám, Výborná +1")
	check(load("res://scripts/help.gd").effects("ring_sil", scrap)[0].ends_with("-1"), "popis ukáže záporné číslo: " + str(load("res://scripts/help.gd").effects("ring_sil", scrap)))
	check(craft.made_at("steak", "hearth") and not craft.made_at("glow_tonic", "hearth") and not craft.made_at("mushroom_steak", "hearth") and not craft.made_at("smelt", "hearth"), "krb: jen jednoduché Vaření, odvary jsou Alchymie")
	bad.dur = 5
	inv.add("tanned_leather", 1, true)
	var sew1: int = hero.craft_sub.sewing
	check(craft.repair(bad.uid, 0.9) and hero.craft_sub.sewing == sew1 + 1, "oprava kožené vesty: Šití +1")
	gear.owned.erase(bad)
	# Výztuž (druhý slot materiálu): měděný drát do kožené vesty, plát se kove jen v kapitole 2
	check(craft.listed("plate") and craft.reins("leather_vest").size() == 3 and craft.reins("ring_sil").is_empty(), "plát a výztuže v kapitole 2")
	inv.add("tanned_leather", 5, true)
	inv.add("copper_wire", 1, true)
	hero.craft_sub["sewing"] = hero.CRAFT_XP[4]
	res = craft.finish("leather_vest", 0.9, 1, "copper_wire")
	var vest: Dictionary = gear.piece(res.pieces[0])
	check(vest.get("rein") == "copper_wire" and gear.stat(vest, "def") == 3 and gear.points_of(vest).get("obr") == -1 and vest.src.get("copper_wire") == 1, "vesta s drátem: Obrana 3, Obratnost −1: " + str(vest))
	check("výztuž: Měděný drát" in load("res://scripts/help.gd").effects("leather_vest", vest), "popis ukáže výztuž")
	gear.owned.erase(scrap)
	for x in gear.owned.duplicate():  # kus Výborné kvality z kontroly výše
		if x.q == 6:
			gear.owned.erase(x)

	# Dřevo, Truhlařství (lekce u kováře a sada na stole), nábytek, vstup dřevem, kácení
	check(not craft.listed("planks") and not hero.craft_sub.has("carpentry"), "Truhlařství až od učitele")
	hero.craft_sub["carpentry"] = 0
	check(not craft.listed("planks"), "bez sady prkna nejdou")
	village.kits.append("carpentry")
	inv.add("wood", 2, true)
	check(craft.listed("planks") and craft.made_at("planks", "bench") and craft.missing("planks") == "", "prkna u stolu po lekci a se sadou")
	res = craft.finish("planks", 1.0)
	check(inv.count("plank") >= 1 and hero.craft_sub.carpentry > 0, "prkna z dřeva, zkušenost Truhlařství")
	inv.add("plank", 6, true)
	hero.craft_sub["carpentry"] = hero.CRAFT_XP[2]
	check(craft.batch_max("comfy_bed") == 1, "nábytek po jednom")
	res = craft.finish("comfy_bed", 1.0)
	check(village.furniture.get("bed") == true and not craft.listed("comfy_bed"), "postel se postaví jednou: " + str(res))
	inv.remove("wood", inv.count("wood"))  # zbytek dřeva po prknech závisí na minihře
	inv.add("wood", 3, true)
	var tk: String = village.tree_key(Vector2i(13, 8), "res://scenes/maps/vesnice.tscn")
	check(tk == "vesnice:13,8" and village.can_chop(tk), "strom se dá pokácet")
	village.chopped[tk] = day.day
	check(not village.can_chop(tk), "strom padl, do zítřka ne")
	village.chopped = {}

	# Alchymie u bylinkářky a Kamenictví u stolu se sadou od kameníka
	check(craft.station("glow_tonic") == "cauldron" and craft.game_of("glow_tonic") == "drops" and not craft.listed("glow_tonic") and not craft.listed("healing_potion"), "odvary jsou v kapitole 2 Alchymie, bez lekce skryté")
	hero.craft_sub["alchemy"] = 0
	inv.add("healing_herb", 3, true)
	var pots: int = inv.count("potion_healing")
	check(craft.listed("healing_potion") and craft.made_at("healing_potion", "cauldron") and craft.missing("healing_potion") == "", "léčivý lektvar u kotlíku po lekci")
	res = craft.finish("healing_potion", 1.0)
	check(inv.count("potion_healing") >= pots + 1 and hero.craft_sub.alchemy > 0, "lektvar z bylin, zkušenost Alchymii")
	hero.craft_sub["stonework"] = 0
	check(not craft.listed("cut_stone"), "Kamenictví bez sady ne")
	village.kits.append("stone")
	inv.add("rough_stone", 4, true)
	res = craft.finish("cut_stone", 1.0)
	hero.craft_sub["stonework"] = hero.CRAFT_XP[2]
	res = craft.finish("stone_amulet", 1.0)
	check(res.pieces.size() == 1 and gear.piece(res.pieces[0]).id == "stone_amulet", "kámen a amulet: " + str(res))
	check(load("res://scripts/shop.gd").goods("NPC_HERBALIST") == ["healing_herb"] and load("res://scripts/shop.gd").goods("NPC_STONEMASON") == ["rough_stone"], "učitelé prodávají suroviny")

	# Strom voleb Výroby: Výroba 5 nabídne nejdřív úroveň 3, pak 5
	check(hero.pending_perk() == 3 and not hero.pick_perk("regular"), "čeká volba úrovně 3, cizí volba nejde")
	inv.add("copper_brick", 9, true)
	var b0: int = craft.batch_max("draw")
	check(hero.pick_perk("quick_hands") and craft.batch_max("draw") == b0 + 1 and hero.pending_perk() == 5, "Rychlé ruce: dávka +1, čeká úroveň 5")
	check(hero.pick_perk("regular") and village.fee() == 0 and hero.pending_perk() == 0, "Dílenská známost: vstup zdarma")
	hero.craft_perks.erase(5)
	hero.craft_perks[5] = "quick_start"
	var e0: int = hero.c.energy
	inv.add("copper_brick", 1, true)
	res = craft.finish("draw", 1.0)
	check(res.energy == 0 and hero.c.energy == e0, "Rychlá práce: první krok dne bez energie")
	res = craft.finish("draw", 1.0)
	check(res.energy == 1 or res.bonus.size() > 0, "druhý krok už stojí energii (nebo Hladký krok)")
	hero.craft_perks = {}

	# Strom voleb Těžby: volí se u ložiska, platí napořád a ukládá se
	var mxp: int = hero.mining_xp
	hero.mining_xp = hero.MINING_XP[4]
	hero.mine_perks = {}
	check(hero.pending_mine_perk() == 3, "těžba 5: čeká nejdřív volba úrovně 3")
	answer_later.call_deferred(0)
	var second := func():
		await frames(4)
		answer_later(1)
	second.call_deferred()
	await main.Mine.pick_perks(main)
	check(seen.size() == 2 and seen[1].begins_with("Tiché kopání"), "volby úrovně 5: " + str(seen))
	check(hero.mine_perks == {3: "thrifty_strike", 5: "quiet_dig"} and hero.pending_mine_perk() == 0, "obě volby padly: " + str(hero.mine_perks))
	var en: int = hero.c.energy
	check(hero.thrift_refund(["near"]) == 0, "Šetrný úder: bez zásahu v zelené nic")
	var back := 0
	for i in 5:
		back += hero.thrift_refund(["hit"])
	check(back == 3 and hero.c.energy == en + 3, "Šetrný úder: nejvýš 3 energie za den")
	var kept = JSON.parse_string(JSON.stringify(hero.to_save()))
	hero.load_state(kept)
	check(hero.mine_perks == {3: "thrifty_strike", 5: "quiet_dig"} and hero.thrift_refund(["hit"]) == 0, "volby i denní strop přežijí uložení")
	hero.c.energy = en
	var fee0: float = village.mine_discount()
	hero.mine_perks = {9: "steward_trust"}
	check(is_equal_approx(village.mine_discount(), fee0 * 2 / 3), "Důvěra správce: o třetinu míň")
	hero.mine_perks = {3: "ore_nose"}
	var rich := 0
	for i in 20:
		main.load_map(village.MINE, Vector2i(23, 22), false)
		for v in main.map.get_children().filter(func(n): return n is Vein):
			rich += 1 if v.rich else 0
			check(not v.disguised, "Čich na rudu: bohaté žíly jsou vidět")
	check(rich > 60 and rich < 100, "Čich na rudu: asi dvě třetiny bohatých (%d ze 120)" % rich)
	hero.mine_perks = {}
	hero.mining_xp = mxp

	# Kovárna zdarma, vybavení se platí ve denní platbě (uživatel 11. 12. 2026)
	main.load_map("res://scenes/maps/kovarna.tscn", Vector2i(2, 2))
	inv.gold = 10
	main._on_player_interact(Vector2i(1, 1))
	await frames()
	check(inv.gold == 10 and main.workshop_ui.visible and main.workshop_ui.title.text.contains("Kování 2"), "zdarma, výheň otevřená: " + main.workshop_ui.title.text)
	main.workshop_ui.hide()
	main.workshop_ui.closed.emit()
	await frames()
	main._on_player_interact(Vector2i(8, 1))
	await frames()
	check(main.workshop_ui.visible and inv.gold == 10 and not main.dialog.visible, "týž den podruhé bez placení")
	main.workshop_ui.hide()
	main.workshop_ui.closed.emit()
	await frames()
	rep.crafters = 30
	check(village.fee() == 1 and village.tax() == 5, "30 u výrobců: vybavení 1 zl, celkem 5")
	rep.crafters = 40
	check(village.fee() == 0 and village.tax() == 4, "od 40 u výrobců jen nájem")
	rep.crafters = -1
	check(village.fee_state("hostinec") == "closed" and village.fee_state("hajovna") == "", "při záporné reputaci zavřeno, hájovna vždy zdarma")
	rep.crafters = 0
	hero.craft_sub["smithing"] = hero.CRAFT_XP[4]
	# Kovář prodá truhlářskou sadu (lekce už je), pak mluví normálně
	village.kits.erase("carpentry")
	inv.gold = 40
	main.Talk.talk_to(main, main.map.get_node("Kovar"))
	await frames(1)
	read_dialog()
	check(choices().size() == 2 and choices()[0] == "Truhlářská sada (30 zl)", "kovář nabízí sadu " + str(choices()))
	main.dialog.choose(0)
	await frames()
	read_dialog()
	check(inv.gold == 10 and "carpentry" in village.kits, "sada koupena")

	# K2-M4 Šaman: živly v boji, Valek u podložky, vize elementála, strom, drak a 6 slotů
	var shadow := Combatant.from_enemy("stone_shadow")
	check(is_equal_approx(CombatData.elem_mult("air", shadow), 0.625) and CombatData.elem_mult("water", shadow) == 1.0 and CombatData.elem_mult("", shadow) == 1.0, "Kamenný stín: blesk 62,5 %, voda plně")
	main.load_map("res://scenes/maps/hajovna.tscn", Vector2i(6, 3))
	await frames()
	main._on_player_interact(Vector2i(7, 3))
	await frames(1)
	read_dialog()
	check(choices() == PackedStringArray(["Meditovat", "Zavolat Valka", "Nic"]), "podložka v kapitole 2: " + str(choices()))
	main.dialog.choose(1)
	await frames()
	read_dialog()
	check(choices().size() == 3 and choices()[0] == "Hlas vody" and choices()[1] == "Hlas země", "Valek nabízí živly: " + str(choices()))
	main.dialog.choose(0)
	for k in 4:
		await frames()
		read_dialog()
	check(q.status("q_e_water") == "active", "Hlas vody přijat")
	main.Shaman.draw_water(main)
	check(inv.count("well_water") == 1, "voda ze studny")
	main.player.busy = false
	main._on_player_interact(Vector2i(7, 3))
	await frames(1)
	read_dialog()
	main.dialog.choose(0)
	for k in 3:
		await frames()
		read_dialog()
	check(q.is_complete("q_e_water") and inv.count("well_water") == 0, "vize vodního elementála při meditaci")
	main.player.busy = false
	main._on_player_interact(Vector2i(7, 3))
	await frames(1)
	read_dialog()
	main.dialog.choose(1)
	await frames()
	read_dialog()
	main.dialog.choose(0)
	for k in 4:
		await frames()
		read_dialog()
	check(q.status("q_e_water") == "done" and hero.branches.has("water"), "odevzdáno, větev vody otevřená")
	var pts: int = hero.tree_points()
	check(hero.raise("water") and hero.tree_points() == pts - 2 and "water_jet_1" in hero.unlocked, "první stupeň za 2 body")
	check(hero.raise("water") and "water_jet_2" in hero.unlocked and not "water_jet_1" in hero.unlocked and hero.tree_points() == pts - 3, "druhý stupeň za 1 bod nahradí první")
	hero.c.abilities.assign(["strike", "water_jet_2"])
	check(is_equal_approx(hero.c.resist_of("water"), 0.2) and hero.c.resist_of("earth") == 0.0, "nasazený proud: odolnost proti vodě 20 %")
	q.state["q_e_earth"] = {"status": "done", "progress": 1, "since": 0}
	# Role ve větvích a kombinace Bahno
	check("water_ward" in hero.unlocked and not "mud" in hero.unlocked, "voda 2: Vodní štít")
	hero.branches["earth"] = 0
	hero.tree_bonus += 10
	hero.raise("earth")
	hero.raise("earth")
	check("stone_skin" in hero.unlocked and "mud" in hero.unlocked, "země 2: Kamenná kůže a kombinace Bahno")
	hero.raise("earth")
	check("quake" in hero.unlocked and "stone_shot_3" in hero.unlocked, "země 3: Zemětřesení")
	var fb := Battle.new([hero.c], [Combatant.from_enemy("stone_shadow")])
	hero.c.abilities.assign(["strike", "mud"])
	check(not fb.has_needs(hero.c, "mud"), "Bahno bez vody a země nejde")
	hero.c.abilities.assign(["strike", "mud", "water_jet_2", "stone_skin"])
	check(fb.has_needs(hero.c, "mud"), "Bahno s vodou i zemí jde")
	var foe: Combatant = fb.fighters[1]
	foe.statuses["slow"] = 1
	fb.turn = fb.order.find(foe)
	var skip: PackedStringArray = fb.enemy_turn()
	check(skip[0].contains("ztratí tah") and not foe.statuses.has("slow"), "zpomalený nepřítel ztratí tah: " + str(skip))
	hero.c.ward = 2
	hero.c.guard = 2
	hero.c.guard_def = 3
	check(hero.c.resist_of("earth") == 0.5 and hero.c.armor() == hero.c.defense + 3, "štít 50 % proti živlům, kůže +3 Obrana")
	hero.c.ward = 0
	hero.c.guard = 0
	hero.c.abilities.assign(["strike", "water_jet_2"])
	q.state["q_e_trial"] = {"status": "active", "progress": 0, "since": 0}
	check(q.report("shadow_won") and q.is_complete("q_e_trial"), "zkouška: vítězství ve vizi splní úkol")
	q._give_reward(q.QUESTS.q_e_trial.reward)
	check(hero.dragon and hero.loadout_size() == 6, "drak a 6 slotů")
	for id in ["cure", "meditate", "lightning_bolt", "thunderstorm"]:
		hero.toggle_loadout(id)
	check(hero.c.abilities.size() == 6, "do boje 6 schopností")
	var hs: Dictionary = hero.to_save()
	hero.branches = {}
	hero.dragon = false
	hero.load_state(hs)
	check(hero.branches.get("water") == 2 and hero.branches.get("earth") == 3 and hero.dragon and hero.c.abilities.size() == 6, "strom a drak se uloží")
	main.Shaman.toggle_dragon(main)
	await frames(1)
	read_dialog()
	await frames()
	check(main.dragon_pet != null, "drak vyvolán")
	main.Shaman.toggle_dragon(main)
	await frames(1)
	read_dialog()
	await frames()
	main.player.busy = false

	# Přechody vesnice: každé dveře vedou na průchozí políčko cílové mapy a odtud zpět dveřmi na jihu
	for m in ["vesnice", "hajovna", "radnice", "hostinec", "obchod", "kovarna", "kozeluzna", "bylinkarka"]:
		var scene: Node = load("res://scenes/maps/%s.tscn" % m).instantiate()
		var warps: Array = scene.get_children().filter(func(n): return n is Warp)
		var targets := []
		for w in warps:
			targets.append([w.target_map, w.target_cell])
		scene.free()
		for t in targets:
			main.load_map(t[0], t[1], false)
			check(not main.player.solid_at(t[1]), "%s -> %s %s: průchozí" % [m, t[0].get_file(), t[1]])
		check(m == "vesnice" or warps.size() == 1, m + ": jedny dveře")
	# Truhla v hájovně: uložit hadry, výroba a úkoly je počítají
	main.load_map("res://scenes/maps/hajovna.tscn", Vector2i(2, 3))
	var rag: int = inv.count("rag")
	main._on_player_interact(Vector2i(1, 3))
	check(main.chest_ui.visible and main.player.busy, "truhla se otevře")
	main.chest_ui._move("rag", true)
	check(inv.count("rag") == 0 and village.chest.get("rag", 0) == rag, "hadry v truhle (%d)" % rag)
	check(village.total("rag") == rag and root.get_node("Craft").have("rag") == rag, "výroba počítá i truhlu")
	main.chest_ui._unhandled_input(_key("ui_cancel"))
	await frames()
	check(not main.chest_ui.visible and not main.player.busy, "truhla se zavře")
	village.chest["ore"] = 99 * 40
	check(not village.store("rag", 0) and not village.store("potion_healing", 1), "plná truhla nebere další stoh")
	village.chest.erase("ore")

	# Starosta: hlášení, pak práce pro radnici (Střecha hájovny)
	main.load_map("res://scenes/maps/radnice.tscn", Vector2i(5, 3))
	main._on_player_interact(Vector2i(5, 2))
	await frames(1)
	read_dialog()  # pozdrav může mít víc stránek, volby přijdou na konci
	check(choices()[0] == "Ohlásit se" and choices().size() == 3, "starosta nabízí hlášení " + str(choices()))
	main.dialog.choose(0)
	lines = read_dialog()
	check(rep.mayor == 2 and not village.can_report(), "hlášení +2 u starosty: " + str(lines))
	await frames()
	main._on_player_interact(Vector2i(5, 2))
	await frames(1)
	read_dialog()  # pozdrav může mít víc stránek, volby přijdou na konci
	check(choices()[0] == "Práce pro radnici", "podruhé už hlášení nenabízí " + str(choices()))
	main.dialog.choose(0)
	await frames(1)
	lines = read_dialog()
	check(lines[0].contains("střecha teče") and q.status("q_k2_roof") == "active", "starosta zadá Střechu hájovny")
	await frames(8)
	if main.dialog.visible:  # oznámení nového úkolu
		read_dialog()
		await frames()
	inv.add("tanned_leather", 1, true)
	inv.add("rag", 1, true)
	main._on_player_interact(Vector2i(5, 2))
	await frames(1)
	read_dialog()  # pozdrav může mít víc stránek, volby přijdou na konci
	main.dialog.choose(0)
	await frames(1)
	lines = read_dialog()
	check(q.status("q_k2_roof") == "done" and rep.mayor == 12, "střecha odevzdána, +10 u starosty: " + str(lines))
	check(inv.count("rag") == 0 and village.chest.get("rag", 0) == rag + 1 - 4, "hadry nejdřív z batohu, zbytek z truhly")
	# Další úkoly vesnice (uživatel 11. 12. 2026): radnice za sebou, kovář a Strnad vlastní řady
	check(not q.gate_missing("q_k2_benches").is_empty() and not q.gate_missing("q_k2_lanterns").is_empty(), "lavice a lucerny až po Rumpálu")
	check(q.gate_missing("q_k2_nails").is_empty() and not q.gate_missing("q_k2_whetstone").is_empty(), "kovář: hřebíky hned, brus po nich")
	var cr0: int = rep.crafters
	day.day += 1  # nový úkol jen jeden za den
	q.talk("q_k2_nails", "NPC_SMITH")
	var w0: int = inv.count("copper_wire")
	inv.add("copper_wire", 6, true)
	q.talk("q_k2_nails", "NPC_SMITH")
	check(q.status("q_k2_nails") == "done" and rep.crafters >= cr0 + 10 and inv.count("copper_wire") == w0, "hřebíky: 6 drátů, +10 u výrobců")
	q.state.erase("q_k2_nails")
	q.talk("q_k2_kitchen", "NPC_STRNAD")
	check(q.status("q_k2_kitchen") == "active" and q.available("q_k2_nails", "NPC_SMITH"), "bez limitu: další úkol týž den u jiné postavy")
	q.state["q_k2_kitchen"].progress = 0
	check(not q._slot_free("q_k2_aprons"), "Strnad nedá další, dokud nesplníš rozpracovaný")
	q.state.erase("q_k2_kitchen")
	rep.crafters = cr0
	day.day -= 1
	# Dorganův případ (uživatel 11. 12. 2026): od 30 u starosty, podpis u kováře, duch ve štole, výdřeva +25
	var m_rep: int = rep.mayor
	rep.mayor = 29
	check(not q.gate_missing("q_d1").is_empty(), "případ až od 30 u starosty")
	rep.mayor = 30
	check(q.gate_missing("q_d1").is_empty(), "od 30 se starosta otevře")
	q.state["q_d1"] = {"status": "active", "progress": 0, "since": day.day}
	check(q.report("dorgan_signature") and q.is_complete("q_d1"), "kovář porovná podpis")
	var dul: Node = load("res://scenes/maps/dul.tscn").instantiate()
	var ghost: Node = dul.get_node("Duch")
	check(ghost.while_quest == "q_d2" and ghost.report_event == "dorgan_ghost", "duch horníka ve štole jen během úkolu")
	dul.free()
	for id in ["q_d1", "q_d2"]:
		q.state[id] = {"status": "done", "progress": 1, "since": day.day}
	q.state["q_d3"] = {"status": "active", "progress": 0, "since": day.day}
	inv.add("plank", 4, true)
	inv.add("copper_wire", 2, true)
	var r0: int = rep.mayor
	q.talk("q_d3", "NPC_MAYOR")
	check(q.status("q_d3") == "done" and rep.mayor >= r0 + 25, "výdřeva a důkazy: +25 u starosty (%d → %d)" % [r0, rep.mayor])
	for id in ["q_d1", "q_d2", "q_d3"]:
		q.state.erase(id)
	rep.mayor = m_rep
	check(main.Inn.RUMORS == 6 and tr("RUMOR_%d" % main.Inn.RUMORS) != "RUMOR_%d" % main.Inn.RUMORS, "drby v hostinci mají texty")
	await frames()
	if main.dialog.visible:
		read_dialog()
	await frames()

	# Noci: prvních pět dní zdarma, pak 8 zl denně (nájem 4, vybavení 4), bez peněz dluh a −1 denně, zameškané hlášení −2
	var start: int = day.day
	inv.gold = 100
	for i in village.TAX_FREE_DAYS:
		day.sleep(true)
	check(inv.gold == 100 and village.debt == 0, "prvních pět dní zdarma")
	check(rep.mayor == 12, "druhé okno hlášení ještě běží")
	day.sleep(true)  # konec dne 29: platba a konec okna bez hlášení
	check(inv.gold == 92, "pak 8 zlaťáků denně")
	check(rep.mayor == 12 - 2, "zameškané hlášení −2 (%d)" % rep.mayor)
	inv.gold = village.tax()
	day.sleep(true)
	check(inv.gold == 0 and village.debt == 0, "přesná částka na platbu stačí, dluh nevznikne")
	inv.gold = 2
	var m0: int = rep.mayor
	var news: PackedStringArray = day.sleep(true)
	check(village.debt == 8 and rep.mayor == m0 - 1 and inv.gold == 2, "bez peněz dluh 8 a −1 u starosty: " + str(news))
	inv.gold = 60
	day.sleep(true)
	check(village.debt == 8 and inv.gold == 52, "s penězi se platí i při dluhu, dluh neroste")
	village.reported = false
	lines = village.report()
	check(village.debt == 0 and inv.gold == 44, "při hlášení se dluh splatí")
	check(day.day == start + 9, "devět nocí")
	q.state["q_k2_expose"] = {"status": "active", "progress": 0, "since": 0}  # starosta po Odhalení zmizel
	inv.gold = 0
	m0 = rep.mayor
	for i in 4:
		day.sleep(true)
	check(village.debt == 0 and rep.mayor == m0, "bez starosty noc nic nestrhne a hlášení nechybí: dluh %d, starosta %d" % [village.debt, rep.mayor])
	q.state.erase("q_k2_expose")

	# Uložení a načtení: kapitola, truhla, dluh
	village.debt = 3
	var keep := [village.glut, village.mine_mode, village.tithe_ore, village.permit]
	village.glut = {"ring_odl": 2}
	village.mine_mode = "tithe"
	village.tithe_ore = 7
	village.permit = true
	var path := "user://test_chapter2.json"
	check(main.SaveGame.write(main, path), "uložení")
	village.reset()
	hero.craft_sub = {}
	var vest_uid: int = vest.uid
	check(main.SaveGame.read(main, path) and village.chapter == 2 and village.chest.get("rag", 0) == rag - 3 and village.debt == 3 and hero.sub_level("smithing") == 5 and gear.piece(vest_uid).get("rein") == "copper_wire" and hero.craft_sub.has("carpentry") and "carpentry" in village.kits and village.furniture.get("bed") == true, "načtení kapitoly 2 s truhlou, dluhem, řemesly a výztuží")
	check(village.glut == {"ring_odl": 2} and village.mine_mode == "tithe" and village.tithe_ore == 7 and village.permit, "načtení nasycení trhu, placení za důl a povolení")
	village.glut = keep[0]
	village.mine_mode = keep[1]
	village.tithe_ore = keep[2]
	village.permit = keep[3]
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

	# Obchod a zakázky ve vesnici
	var shop = load("res://scripts/shop.gd")
	check("tanned_leather" in shop.goods() and not "master_pickaxe" in shop.goods(), "obchod ve vesnici prodává suroviny")
	var orders = root.get_node("Orders")
	orders.last_end = {}
	check(orders.offered("NPC_SMITH") == "o8" and orders.offered("NPC_MERCHANT_NAME") == "", "kovář nabízí zakázku, vězeňský obchodník ne")
	village.trade_day = 0
	var m1: int = rep.merchants
	village.trade(45)
	village.trade(45)
	check(rep.merchants - m1 == 2, "obrat v obchodě: nejvýš +2 za den (%d)" % (rep.merchants - m1))

	# Konec kapitoly 1 nabízí přechod do kapitoly 2
	main.ending.open()
	for i in main.ending.PAGES.size():
		main.ending.next()
	check(main.ending.menu.get_child_count() == 3 and main.ending.menu.get_child(0).text == "Do kapitoly 2", "konec kapitoly: Do kapitoly 2 / Hrát dál / Ukončit")
	main.ending.hide()

	# Čas podle kroků (K2-M5, dalsi-plany 9.15)
	main.load_map(village.VILLAGE, Vector2i(20, 12), false)
	await frames()
	day.clock = day.DAY_START
	for i in 150:
		main._on_player_moved(main.player.cell)
	check(absf(day.clock - (day.DAY_START + 60)) < 0.01 and main.hud.day_label.text.contains("8:00"), "150 kroků venku = hodina: " + day.time_text())
	var at: float = day.clock
	for i in 30:
		day.pass_time(day.STEP_MIN)
	check(main.hud.day_label.text.contains("8:12"), "HUD ukazuje i minuty za chůze: " + main.hud.day_label.text)
	day.clock = at
	day.work(4)
	check(absf(day.clock - (day.DAY_START + 120)) < 0.01, "4 energie práce = hodina")
	var notes := []
	day.time_note.connect(func(k): notes.append(k))
	day.clock = 1130
	day.pass_time(80)
	check(notes == ["TIME_DUSK", "TIME_NIGHT"], "upozornění v 19:00 a ve 20:00: " + str(notes))
	check(day.to_save().clock == 1210.0, "čas se ukládá")
	var d_before: int = day.day
	day.clock = day.DAY_END - 0.3
	main._on_player_moved(main.player.cell)
	await frames(1)
	var late := read_dialog()
	await frames()
	check(day.day == d_before + 1 and day.clock == day.DAY_START and late[0].contains("jedenáct"), "ve 23:00 hrdina odpadne a probudí se v 7:00: " + str(late.slice(0, 1)))
	main.player.busy = false

	# Les u potoka: přechod, energie za kroky, napětí a přepadení (K2-M5)
	var en0: int = hero.c.energy
	main._region_change("res://scenes/maps/les.tscn")
	check(day.clock == day.DAY_START + 60 and hero.c.energy == en0, "přechod do lesa: hodina, energie ne")
	main.load_map("res://scenes/maps/les.tscn", Vector2i(1, 12), false)
	await frames()
	check(day.zone_rate > 0.0 and main.hud.status.text.contains("Klidno"), "les je nebezpečná zóna, HUD: " + main.hud.status.text)
	var boars := func(): return main.map.get_children().filter(func(n): return n is Enemy and n.enemy_id == "boar" and n.get_node("Sprite").texture != null)
	check(boars.call().size() == 3, "v lese jsou tři kanci se spritem")
	var boar_key: String = village.tree_key(boars.call()[0].cell(), main.map.scene_file_path)
	village.chopped[boar_key] = day.day
	main.load_map("res://scenes/maps/les.tscn", Vector2i(1, 12), false)
	check(boars.call().size() == 2, "kanec poražený dnes se do zítřka nevrátí")
	village.chopped[boar_key] = day.day - 1
	main.load_map("res://scenes/maps/les.tscn", Vector2i(1, 12), false)
	check(boars.call().size() == 3, "další den je kanec zpátky")
	await frames()
	day.danger = 0
	day.out_steps = 99
	main.group_rng.seed = 1
	await main._outdoor_step()
	check(hero.c.energy == en0 - 1 and day.out_steps == 0, "100 kroků mimo vesnici = 1 energie")
	var map_path: String = main.map.scene_file_path
	main.map.scene_file_path = "res://scenes/maps/dul_2.tscn"
	day.zone_rate = 0.0
	day.out_steps = 99
	await main._outdoor_step()
	check(hero.c.energy == en0 - 1 and day.out_steps == 99, "v dole se energie za kroky nebere")
	main.map.scene_file_path = map_path
	day.zone_rate = main.ZONES.les
	day.danger = 400
	check(day.tension() == "threat", "po mnoha krocích hrozba")
	check(day.to_save().danger == 400, "napětí se ukládá")
	day.zone_rate = 1.0  # jisté přepadení
	main._outdoor_step()
	await frames(2)
	check(main.battle_ui.visible and main.battle_ui.battle.fighters.any(func(f): return f.side == 1 and f.name_key in ["EN_BOAR", "EN_NEWT", "EN_MOLE"]), "přepadení v lese: lesní nepřátelé")
	main.battle_ui.battle.outcome = "fled"
	main.battle_ui.ended.emit("fled")
	await frames()
	check(day.danger == 200, "po útěku napětí na polovinu: %d" % day.danger)
	main.player.busy = false
	# Stan a tábořiště (K2-M5)
	inv.add("plank", 4, true)
	check(craft.station("tent_frame") == "bench" and craft.station("tent") == "sewing", "rám u stolu, stan u šicího stolu")
	craft.finish("tent_frame", 1.0)
	inv.add("tanned_leather", 4, true)
	inv.add("rag", 4, true)
	inv.add("tent_frame", 1, true)  # rám z minihry může být zmetek, stan potřebuje jeden
	craft.finish("tent", 1.0)
	check(inv.count("tent") >= 1 and village.tent_q >= 3, "stan ušitý, kvalita %d" % village.tent_q)
	village.tent_q = 4
	check(absf(village.tent_rest() - 0.7) < 0.001, "Normální stan doplní 70 %")
	var d_camp: int = day.day
	hero.c.energy = 0
	hero.c.hp = 1
	var camp_spot = main.map.get_children().filter(func(n): return n is Spot and n.station == "camp")
	check(camp_spot.size() == 1, "v lese je tábořiště")
	main.Rest.camp(main)
	await frames(1)
	read_dialog()
	check(choices()[0] == "Postavit stan a spát", "tábořiště nabízí spánek: " + str(choices()))
	main.dialog.choose(0)
	await frames(2)
	read_dialog()
	await frames()
	check(day.day == d_camp + 1 and hero.c.energy == int(hero.c.max_energy * 0.7) and day.clock == day.DAY_START + 10, "ve stanu: nový den, 70 %% energie, sbaleno v 7:10 (%d/%d, %s)" % [hero.c.energy, hero.c.max_energy, day.time_text()])
	main.player.busy = false
	# Civilní důl s těžebním právem (K2-M5, dalsi-plany 9.14)
	rep.mayor = 0
	village.permit = false
	check(not await main.Mine.entry(main), "bez povolení do dolu nesmí")
	village.permit = true
	rep.mayor = -1
	check(not village.has_permit(), "se zápornou reputací povolení neplatí")
	rep.mayor = 20
	check(is_equal_approx(village.mine_discount(), 0.9), "sleva 10 % při 20 u starosty")
	check(village.mine_fee(6, 3) == roundi(6 * 3 * 1 * 0.4 * 0.9), "poplatek 40 %% výnosu se slevou: %d" % village.mine_fee(6, 3))
	village.mine_day = 0
	inv.gold = 100
	main.player.busy = false
	answer_later.call_deferred(1)
	var entered: bool = await main.Mine.entry(main)
	check(seen.size() == 3 and seen[0].begins_with("Zaplatit"), "volby u vstupu: " + str(seen))
	check(entered and village.mine_mode == "tithe" and village.mine_day == day.day and inv.gold == 100, "odvod: vstup bez peněz")
	check(not main.player.busy, "po volbě se hráč může hýbat")
	village.mine_day = 0
	answer_later.call_deferred(1)
	await main.Mine.entry(main)
	check(seen[0].begins_with("Odvést"), "poslední volba je první: " + str(seen))
	var fee: int = 100 - inv.gold
	check(village.mine_mode == "pay" and fee > 0, "zaplaceno %d zl" % fee)
	# Hlubší oblasti: přechody pustí od úrovně podle MINE_LEVELS, poplatek podle nejhlubší dostupné oblasti
	for p in village.MINE_LEVELS:
		var sc: Node = load(p).instantiate()
		for w in sc.get_children().filter(func(n): return n is Warp and village.in_mine(n.target_map) and village.MINE_LEVELS[n.target_map] > village.MINE_LEVELS[p]):
			check(w.min_mining_level == village.MINE_LEVELS[w.target_map], "%s -> %s: úroveň %d" % [p.get_file(), w.target_map.get_file(), w.min_mining_level])
		check(sc is MineArea, p.get_file() + ": oblast dolu")
		sc.free()
	var xp0: int = hero.mining_xp
	hero.mining_xp = 210
	village.mine_day = 0
	inv.gold = 100
	answer_later.call_deferred(0)
	await main.Mine.entry(main)
	check(100 - inv.gold > fee, "na úrovni 7 je poplatek vyšší: %d > %d" % [100 - inv.gold, fee])
	hero.mining_xp = xp0
	check(main._region("res://scenes/maps/dul_3.tscn") == "dul" and not village.in_mine("res://scenes/maps/les.tscn"), "oblasti dolu jsou jeden kraj")
	village.mine_mode = "tithe"
	village.tithe_ore = 9
	inv.remove("ore", inv.count("ore"))
	inv.add("ore", 9, true)
	main.Mine.exit(main)
	check(inv.count("ore") == 9 - floori(9 * 0.5 * 0.9), "při odchodu odvod: zbylo %d rudy" % inv.count("ore"))
	check(village.tithe_ore == 0 and main.Mine.take_tithe() == 0, "odvod se nevybere dvakrát")
	main.load_map(village.MINE, Vector2i(23, 22), false)
	await frames()
	check(main.map is MineArea and main.map.get_children().filter(func(n): return n is Vein).size() == 6 and day.zone_rate > 0.0, "civilní důl: 6 žil, napětí")
	# Kolaps v dole: ráno se platí znovu (před těžbou se zeptá správce, odchod = netěží)
	village.mine_day = day.day - 1
	answer_later.call_deferred(2)
	await main.Mine.mine_vein(main, main.map.get_children().filter(func(n): return n is Vein)[0])
	check(seen.size() == 3 and not main.mining_ui.visible and not main.player.busy, "po kolapsu v dole se před těžbou platí znovu")
	# Drak v dole: svítí a ukáže bohaté žíly; u vstupu stojí správce
	check(main.map.get_node_or_null("Steward") != null and main.torch.enabled, "v dole je správce a je tma (pochodeň)")
	var veins_d: Array = main.map.get_children().filter(func(n): return n is Vein)
	for v in veins_d:
		v.rich = true
		v.disguised = true
	var scale0: float = main.torch.texture_scale
	main.dragon_pet = DragonPet.new()
	main.add_child(main.dragon_pet)
	main.Shaman.dragon_sees(main)
	main.apply_light()
	check(veins_d.all(func(v): return not v.disguised) and main.torch.texture_scale > scale0, "drak ukáže bohaté žíly a posvítí")
	main.dragon_pet.queue_free()
	main.dragon_pet = null
	var finds := 0
	main.group_rng.seed = 3
	for i in 400:
		inv.remove("garnet", inv.count("garnet"))
		if main.Mine.finds(main).contains("Granát"):
			finds += 1
	check(finds > 0 and finds < 30, "granát je vzácný: %d ze 400" % finds)
	main.load_map("res://scenes/maps/les.tscn", Vector2i(38, 12), false)
	await frames()
	var mole := Combatant.from_enemy("mole")
	check(mole.resist_of("air") == 0.5 and Combatant.from_enemy("newt").elem == "water", "krtek odolá Blesku napůl, mlok je voda")

	# Kostel Svitu (K2-M6): kněžka, modlitba s požehnáním, dar, léčení, přízeň
	main.load_map("res://scenes/maps/kostel.tscn", Vector2i(5, 7))
	await frames()
	var vlasta = main.map.get_node("Vlasta")
	check(vlasta is Npc and vlasta.speaker == "NPC_PRIEST", "v kostele stojí kněžka Vlasta")
	village.church = {}
	rep.favor = 0
	hero.blessing = {}
	inv.gold = 10
	var odl0: int = hero.mod("odl")
	var clock0: float = day.clock
	main.Talk.talk_to(main, vlasta)
	await frames(1)
	read_dialog()
	check(choices() == PackedStringArray(["Pomodlit se u oltáře", "Dar do pokladničky (5 zl)", "Nic. Na shledanou."]), "kněžka nabízí modlitbu a dar: " + str(choices()))
	main.dialog.choose(0)
	await frames(1)
	read_dialog()
	check(choices().size() == 3, "tři požehnání: " + str(choices()))
	main.dialog.choose(0)
	await frames(1)
	read_dialog()
	check(choices().size() == 6 and choices()[2] == "Odolnost", "vlastnost k požehnání: " + str(choices()))
	main.dialog.choose(2)
	await frames(1)
	read_dialog()
	await frames()
	check(hero.mod("odl") == odl0 + 1 and rep.favor == 1 and is_equal_approx(day.clock, clock0 + 30), "modlitba: Odolnost +1 do rána, přízeň +1, 30 minut")
	check(not main.player.busy, "po modlitbě se dá chodit")
	main.Talk.talk_to(main, vlasta)
	await frames(1)
	read_dialog()
	check(choices() == PackedStringArray(["Dar do pokladničky (5 zl)", "Nic. Na shledanou."]), "modlitba jen jednou denně")
	main.dialog.choose(0)
	await frames(1)
	read_dialog()
	await frames()
	check(inv.gold == 5 and rep.favor == 2 and rep.priest == 1 and main.Church.done_today("give"), "dar 5 zl: přízeň +1, kněžka +1")
	check(not main.Church.can_heal(), "léčení až od přízně 20")
	rep.favor = 20
	hero.c.hp = 5
	check(main.Church.can_heal(), "od přízně 20 léčí")
	main.Church.heal()
	check(hero.c.hp == hero.c.max_hp and not main.Church.can_heal(), "doléčí jednou denně")
	village.church.erase("pray")
	main.Church.pray("earth")
	check(is_equal_approx(hero.c.resist_of("earth"), 0.25) and hero.mod("odl") == odl0, "požehnání země: odolnost 25 %, předchozí požehnání nahradí")
	rep.favor = 50
	village.church.erase("pray")
	main.Church.pray("xp")
	var bless_xp0: int = hero.xp
	hero.add_xp(10)
	check(hero.xp == bless_xp0 + 12 and hero.blessing.n == 2, "od přízně 50 dvojnásobné: zkušenosti +20 %")
	var cpath := "user://test_church.json"
	check(main.SaveGame.write(main, cpath), "uložení s požehnáním")
	rep.favor = 0
	hero.blessing = {}
	village.church = {}
	check(main.SaveGame.read(main, cpath) and rep.favor == 51 and hero.blessing == {"kind": "xp", "n": 2} and main.Church.done_today("pray") and main.Church.done_today("heal"), "načtení přízně, požehnání a dnešních návštěv kostela")
	hero.clear_temp()
	check(hero.blessing.is_empty() and is_equal_approx(hero.c.resist_of("earth"), 0.0), "požehnání platí do rána")
	rep.favor = 0
	village.church = {}

	# Statek (K2-M6): Klas, pomoc na poli, obchod podle zemědělců, krysy v sýpce, plot
	check("farmers" in rep.VILLAGE_ACTIVE, "skupina zemědělci zapnutá")
	main.load_map("res://scenes/maps/vesnice.tscn", Vector2i(10, 23))
	await frames()
	var farm_warp = main.map.get_children().filter(func(n): return n is Warp and n.cell() == Vector2i(10, 24))
	check(farm_warp.size() == 1 and farm_warp[0].target_map.ends_with("vesnice_statek.tscn"), "z vesnice vede cestička na statek")
	var clock_f: float = day.clock
	main.load_map("res://scenes/maps/vesnice_statek.tscn", Vector2i(10, 1))
	await frames()
	var klas = main.map.get_node("Klas")
	check(klas is Npc and klas.speaker == "NPC_FARMER" and is_equal_approx(day.clock, clock_f), "na statku stojí Klas, přechod bez hodiny")
	village.farm_day = -1
	rep.farmers = 0
	inv.gold = 0
	hero.c.energy = 10
	clock_f = day.clock
	main.Talk.talk_to(main, klas)
	await frames(1)
	read_dialog()
	check(choices().size() == 3, "Klas nabízí práci, obchod a rozhovor: " + str(choices()))
	main.dialog.choose(0)
	await frames(1)
	read_dialog()
	await frames()
	check(inv.gold == 5 and rep.farmers == 1 and hero.c.energy == 7 and is_equal_approx(day.clock, clock_f + 45) and not main.Farm.can_work(), "pole: 3 energie, 45 minut, 5 zl, zemědělci +1, jednou denně")
	check(not main.player.busy, "po práci se dá chodit")
	rep.farmers = 40
	check(Shop.goods("NPC_FARMER").has("boar_hide") and Shop.buy_price("boar_hide", rep.shop_rep("NPC_FARMER")) == 8 and rep.shop_rep() == rep.merchants, "Klas prodává kůže, ceny podle zemědělců")
	rep.farmers = 0
	q.state.erase("q_k2_granary")
	q.state.erase("q_k2_fence")
	q.talk("q_k2_granary", "NPC_FARMER")
	check(q.status("q_k2_granary") == "active" and not q.available("q_k2_fence", "NPC_FARMER"), "Klas zadá krysy, plot až po nich")
	main.load_map("res://scenes/maps/sypka.tscn", Vector2i(4, 6))
	await frames()
	var barn_rats = main.map.get_children().filter(func(n): return n is Enemy and n.enemy_id == "barn_rat")
	check(barn_rats.size() == 3, "v sýpce jsou tři hnízda krys")
	q.report("defeat_rat")
	check(q.state.q_k2_granary.progress == 0, "krysy z dolu se nepočítají")
	for i in 3:
		q.report("defeat_barn_rat")
	check(q.is_complete("q_k2_granary"), "tři krysy ze sýpky splní úkol")
	q.talk("q_k2_granary", "NPC_FARMER")
	check(q.status("q_k2_granary") == "done" and rep.farmers == 10, "odevzdání: zemědělci +10")
	main.load_map("res://scenes/maps/sypka.tscn", Vector2i(4, 6))
	await frames()
	check(main.map.get_children().filter(func(n): return n is Enemy).is_empty(), "po úkolu jsou krysy pryč")
	q.talk("q_k2_fence", "NPC_FARMER")
	var planks0: int = inv.count("plank")
	inv.add("plank", 4)
	q.talk("q_k2_fence", "NPC_FARMER")
	check(q.status("q_k2_fence") == "done" and rep.farmers == 20 and inv.count("plank") == planks0, "plot za 4 prkna: zemědělci +10")
	var fpath := "user://test_farm.json"
	check(main.SaveGame.write(main, fpath), "uložení statku")
	village.farm_day = -1
	check(main.SaveGame.read(main, fpath) and village.farm_day == day.day, "načtení dne práce na poli")
	rep.farmers = 0
	q.state.erase("q_k2_granary")
	q.state.erase("q_k2_fence")

	# Prokleté kameny (K2-M7): zakázka starosty, skrytý důl, soška, kletba a kněžka
	q.state["q_d3"] = {"status": "done", "progress": 0, "since": 0}
	check(q.available("q_k2_opal", "NPC_MAYOR"), "po Dorganovi starosta nabídne zakázku na opál")
	q.talk("q_k2_opal", "NPC_MAYOR")
	main.load_map("res://scenes/maps/les.tscn", Vector2i(22, 2))
	await frames()
	main.load_map("res://scenes/maps/opal.tscn", Vector2i(15, 18))
	await frames()
	var kids: Array = main.map.get_children()
	check(kids.filter(func(n): return n is Pickup and n.item == "dark_opal").size() == 4 and kids.filter(func(n): return n is Enemy and n.enemy_id == "goblin").size() == 3 and kids.any(func(n): return n is Pickup and n.item == "goblin_order") and kids.any(func(n): return n is Enemy and n.enemy_id == "mor_gazh"), "skrytý důl: 4 opály, 3 goblini, rozkaz, Mor-Gazh")
	var opal: Node = kids.filter(func(n): return n is Pickup and n.item == "dark_opal")[0]
	var fav0: int = rep.favor
	main._interact_at(opal.cell())
	check(inv.count("dark_opal") == 1 and rep.favor == fav0 - 2, "sebrání opálu: přízeň −2")
	main.load_map("res://scenes/maps/opal.tscn", Vector2i(15, 18))
	await frames()
	check(main.map.get_children().filter(func(n): return n is Pickup and n.item == "dark_opal").size() == 3, "sebraný opál do zítřka nedoroste")
	inv.add("dark_opal", 1, true)
	fav0 = rep.favor
	res = craft.finish("opal_figurine", 1.0)
	var fig: Dictionary = gear.piece(res.pieces[0])
	check(fig.id == "opal_figurine" and rep.favor == fav0 - 2 and inv.count("dark_opal") == 0, "soška z opálu: přízeň −2")
	var mdr0: int = hero.mod("mdr")
	var ce0: int = hero.c.max_energy
	gear.equip(fig.uid)
	check(hero.cursed and hero.c.max_energy == ce0 - 2 + 2 and hero.mod("mdr") == mdr0 - 1 and rep.favor == fav0 - 5 and q.is_complete("q_k2_opal"), "nasazení: kletba (energie −2 vyrovná Odolnost +2 ze sošky, Moudrost −1), přízeň −3, úkol splněn")
	gear.unequip("talisman")
	check(hero.cursed and hero.c.max_energy == ce0 - 2, "kletba zůstane i po sundání")
	gear.equip(fig.uid)
	gear.unequip("talisman")
	check(rep.favor == fav0 - 5, "druhé nasazení přízeň znovu nebere")
	q.talk("q_k2_opal", "NPC_MAYOR")
	check(q.status("q_k2_opal") == "done", "starosta zakázku převezme")
	main.load_map("res://scenes/maps/opal.tscn", Vector2i(15, 18))
	await frames()
	check(not main.map.get_children().any(func(n): return n is Enemy and n.enemy_id == "mor_gazh") and not main.map.get_children().any(func(n): return n is Pickup and n.item == "goblin_order"), "po zakázce Mor-Gazh ani rozkaz nejsou")
	var g0: int = inv.gold
	var cl: PackedStringArray = main.Church.cleanse()
	check(not hero.cursed and hero.c.max_energy == ce0 and inv.gold == g0 and cl.size() == 4, "první očištění zdarma, s vysvětlením")
	gear.equip(fig.uid)
	check(not hero.cursed, "očištěná soška už neproklíná")
	gear.unequip("talisman")
	inv.add("dark_opal", 5, true)
	fav0 = rep.favor
	check(main.Church.can_handin(), "po očištění jde odevzdat")
	main.Church.handin()
	check(inv.count("dark_opal") == 2 and rep.favor == fav0 + 9 and not main.Church.can_handin(), "odevzdání: nejvýš 3 kusy, +3 za kus, jednou denně")
	main.Church.bless_stone()
	check(inv.count("dark_opal") == 0 and inv.count("blessed_opal") == 2 and not main.Church.can_bless_stone(), "požehnání kamene: opál na posvěcený")
	inv.add("cut_stone", 1, true)
	res = craft.finish("holy_figurine", 1.0)
	gear.equip(res.pieces[0])
	check(gear.piece(res.pieces[0]).id == "holy_figurine" and not hero.cursed, "posvátná soška bez kletby")
	gear.unequip("talisman")
	hero.cursed = true
	var opath := "user://test_opal.json"
	check(main.SaveGame.write(main, opath), "uložení s kletbou")
	hero.cursed = false
	check(main.SaveGame.read(main, opath) and hero.cursed and gear.piece(fig.uid).get("clean") == true and village.church.get("cleansed") == 1, "načtení kletby, očištěné sošky a počtu očištění")
	check(main.Church.cleanse_price() == main.Church.CLEANSE_GOLD, "další očištění se platí")
	hero.cursed = false
	hero._recompute()
	q.state.erase("q_k2_opal")
	q.state.erase("q_d3")

	# Palisáda a Temný lovec (K2-M7, 9.13)
	day.clock = day.DUSK - 60
	main.load_map("res://scenes/maps/les.tscn", Vector2i(1, 12))
	await frames()
	check(main.map.get_node_or_null("Lovec") == null, "přes den Temný lovec v lese není")
	day.clock = day.DUSK
	main.load_map("res://scenes/maps/les.tscn", Vector2i(1, 12))
	await frames()
	check(main.map.get_node_or_null("Lovec") != null and main.map.get_node("Lovec").cell() == Vector2i(3, 10), "od soumraku stojí u palisády")
	main.player.cell = Vector2i(2, 12)
	main._on_player_moved(Vector2i(2, 12))  # 3 políčka od lovce
	await frames(3)
	var hb = main.battle_ui
	check(hb.visible and hb.battle.fighters[1].id == "dark_hunter", "lovec zaútočí sám už ze tří políček")
	check(hb.views[hb.battle.fighters[1]].bar.is_empty() and hb.foe_rows[0][2].is_empty() and hb.log_label.get_parsed_text().contains("neodhadneš"), "lovcův život není vidět, hláška o síle: " + hb.log_label.get_parsed_text())
	hb.battle.outcome = "fled"
	hb.ended.emit("fled")
	await frames(5)
	read_dialog()
	await frames(3)
	check(not main.gate_closed("res://scenes/maps/vesnice.tscn"), "v 19:00 je brána otevřená")
	day.clock = day.NIGHT
	check(main.gate_closed("res://scenes/maps/vesnice.tscn") and not main.gate_closed("res://scenes/maps/opal.tscn"), "v noci je brána do vesnice zavřená, jinam se jde")
	main.load_map("res://scenes/maps/les.tscn", Vector2i(1, 12))
	await frames()
	main.player.cell = Vector2i(1, 12)
	main._on_player_moved(Vector2i(0, 12))
	await frames(5)
	check(main.map.scene_file_path.ends_with("les.tscn"), "přes zavřenou bránu hrdina neprojde")
	main.load_map(village.VILLAGE, Vector2i(38, 12))
	await frames()
	check(main.gate_closed("res://scenes/maps/les.tscn") and not main.gate_closed("res://scenes/maps/vesnice_statek.tscn"), "z vesnice do lesa ne, na statek ano")
	var hunter: Dictionary = load("res://scripts/combat_data.gd").ENEMIES.dark_hunter
	check(hunter.hp >= 999 and hunter.flee_dc > 30, "Temný lovec je neporazitelný a neuteče se mu")
	main.load_map("res://scenes/maps/les.tscn", Vector2i(4, 12))
	await frames()
	var hd0: int = day.day
	main.Fight.collapse(main, true, false, true)
	await frames(3)
	read_dialog()
	await frames(5)
	check(main.map.scene_file_path.ends_with("kostel.tscn") and day.day == hd0 + 1, "po Temném lovci se hrdina probudí v kostele")
	day.clock = day.DAY_START
	# Talismany do palisády (úkol kněžky)
	q.state["q_k2_opal"] = {"status": "done", "progress": 1, "since": 0}
	check(q.available("q_k2_talismans", "NPC_PRIEST"), "po soše kněžka nabídne talismany")
	q.talk("q_k2_talismans", "NPC_PRIEST")
	while gear.remove_piece("holy_figurine"):
		pass  # sošky z předchozích částí testu
	for id in inv.items.keys():  # místo na 4 sošky (batoh se podle náhody předchozích částí plní různě)
		if inv.slots() - inv.used_slots() >= 4:
			break
		inv.items.erase(id)
	for i in 4:
		gear.add_piece("holy_figurine")
	main.Church.place_talismans()
	check(q.state.q_k2_talismans.progress == 4 and gear.bag_count("holy_figurine") == 0 and main.Church.talismans_left() == 2, "čtyři sošky zasazené, dvě zbývají: %d, v batohu %d, volno %d" % [q.state.q_k2_talismans.progress, gear.bag_count("holy_figurine"), inv.slots() - inv.used_slots()])
	for i in 3:
		gear.add_piece("holy_figurine")
	main.Church.place_talismans()
	check(q.is_complete("q_k2_talismans") and gear.bag_count("holy_figurine") == 1, "šestá dokončí úkol, sedmá zůstane hrdinovi")
	var pr0: int = rep.priest
	var fv0: int = rep.favor
	var talis_lines: PackedStringArray = q.talk("q_k2_talismans", "NPC_PRIEST")
	check(q.status("q_k2_talismans") == "done" and rep.priest == pr0 + 15 and rep.favor == fv0 + 10 and "\n".join(talis_lines).contains(tr("FAVOR_GAIN") % 10), "odevzdání: kněžka +15, přízeň +10")
	gear.remove_piece("holy_figurine")
	q.state.erase("q_k2_talismans")
	q.state.erase("q_k2_opal")

	# Odhalení starosty (K2-M7, část 3)
	main.load_map("res://scenes/maps/les.tscn", Vector2i(38, 2))
	await frames()
	main.player.cell = Vector2i(38, 1)
	main._on_player_moved(Vector2i(38, 0))
	await frames(5)
	check(main.map.scene_file_path.ends_with("les.tscn"), "bez úkolu houštím k přístroji neprojde")
	q.state["q_k2_opal"] = {"status": "done", "progress": 1, "since": 0}
	q.state["q_k2_talismans"] = {"status": "done", "progress": 6, "since": 0}
	var mayor0: int = rep.mayor
	rep.mayor = 0  # 100 u starosty už podmínkou není (19. 12. 2026)
	var vision: PackedStringArray = q.morning_starts()
	check(vision.size() == 3 and q.status("q_k2_expose") == "active", "po talismanech ráno vize draka, úkol Odhalení")
	main.load_map("res://scenes/maps/radnice.tscn", Vector2i(5, 6))
	await frames()
	check(not main.map.get_node("Starosta").visible or not main.map.get_node("Starosta").present(), "radnice je prázdná")
	main.load_map("res://scenes/maps/pristroj.tscn", Vector2i(15, 18))
	await frames()
	check(main.map.get_node_or_null("Starosta") != null and main.map.get_node_or_null("Straze") != null and main.dialog.visible, "u přístroje starosta se strážemi a promluví")
	read_dialog()
	await frames()
	q.report("defeat_mayor_guard")
	check(q.is_complete("q_k2_expose"), "porážka stráží splní Odhalení")
	main.load_map("res://scenes/maps/pristroj.tscn", Vector2i(15, 18))
	await frames()
	check(main.map.get_node_or_null("Starosta") == null and main.map.get_node_or_null("Straze") == null and not main.dialog.visible, "starosta utekl, stráže pryč, podruhé nemluví")
	var fv1: int = rep.favor
	q.talk("q_k2_expose", "NPC_PRIEST")
	check(q.status("q_k2_expose") == "done" and rep.favor == fv1 + 10, "Odhalení se odevzdá kněžce, přízeň +10")
	rep.mayor = mayor0
	for id in ["q_k2_expose", "q_k2_talismans", "q_k2_opal"]:
		q.state.erase(id)

	# Po talismanech a před Odhalením kněžka nemá úkol: volba rozhovoru o úkolu chybí (dřív prázdný dialog a zaseknutí)
	q.state.q_k2_opal = {"status": "done", "progress": 1, "since": 0}
	q.state.q_k2_talismans = {"status": "done", "progress": 6, "since": 0}
	main.load_map("res://scenes/maps/kostel.tscn", Vector2i(5, 6))
	await frames()
	main.Talk.talk_to(main, main.map.get_node("Vlasta"))
	await frames()
	read_dialog()
	check(not choices().has(tr("PRIEST_CHOICE_TALK")), "kněžka bez úkolu nenabízí rozhovor o úkolu: " + str(choices()))
	main.dialog.choose(choices().size() - 1)
	await frames(5)
	read_dialog()
	await frames()

	# Evakuace a útěk (K2-M7, část 4)
	for id in ["q_k2_opal", "q_k2_talismans", "q_k2_expose"]:
		q.state[id] = {"status": "done", "progress": 1, "since": 0}
	check(q.available("q_k2_evacuate", "NPC_PRIEST"), "po Odhalení kněžka nabídne útěk")
	q.talk("q_k2_evacuate", "NPC_PRIEST")
	main.load_map("res://scenes/maps/kostel.tscn", Vector2i(5, 6))
	await frames()
	check(main.map.get_node("Valek").present() and main.map.get_node("Dorgan").present(), "v kostele čekají Valek a Dorgan")
	var rc: Array = [rep.crafters, rep.merchants]
	rep.crafters = 25  # komu hrdina pomohl, jde od 25, ostatní od 45
	rep.merchants = 44
	var old_stone = q.state.get("q_k2_whetstone")
	var old_aprons = q.state.get("q_k2_aprons")
	q.state["q_k2_whetstone"] = {"status": "done", "progress": 1, "since": 0}
	q.state["q_k2_aprons"] = {"status": "active", "progress": 0, "since": 0}
	main.load_map("res://scenes/maps/kovarna.tscn", Vector2i(5, 6))
	await frames()
	var smith: Npc = main.map.get_children().filter(func(n): return n is Npc and n.speaker == "NPC_SMITH")[0]
	main.Talk.talk_to(main, smith)
	await frames()
	read_dialog()
	main.dialog.choose(0)
	await frames(5)
	check(not main.Escape.asked("NPC_SMITH"), "Teď ne: kovář se dá zeptat později")
	for i in 5:  # běžný rozhovor s kovářem, který po „Teď ne“ pokračuje
		read_dialog()
		if main.dialog.visible:
			main.dialog.choose(choices().size() - 1)
		await frames(5)
	main.workshop_ui.hide()
	main.shop_ui.hide()
	main.player.busy = false
	main.Talk.talk_to(main, smith)
	await frames()
	read_dialog()
	main.dialog.choose(1)
	await frames(5)
	var said := read_dialog()
	await frames()
	check(said.size() == 2 and main.Escape.saved() == PackedStringArray(["NPC_SMITH"]), "kovář s hotovými úkoly a 25 u výrobců jde: " + str(said))
	main.load_map("res://scenes/maps/hostinec.tscn", Vector2i(6, 6))
	await frames()
	var strnad: Npc = main.map.get_children().filter(func(n): return n is Npc and n.speaker == "NPC_STRNAD")[0]
	main.Talk.talk_to(main, strnad)
	await frames()
	read_dialog()
	main.dialog.choose(1)
	await frames(5)
	var refused := read_dialog()
	await frames()
	check(main.Escape.asked("NPC_STRNAD") and not "NPC_STRNAD" in main.Escape.saved() and refused[-1] == tr("EVAC_NO_STRANGER"), "Strnad bez hotových úkolů při 44 zůstane: " + str(refused))
	q._flags("q_k2_evacuate")["NPC_FARMER"] = true
	check(main.Escape.lose(main).contains(tr("NPC_FARMER")) and main.Escape.saved() == PackedStringArray(["NPC_SMITH"]) and main.Escape.asked("NPC_FARMER"), "nevyhraný boj: jeden se vrátí a znovu ho přemluvit nejde")
	for old in [["q_k2_whetstone", old_stone], ["q_k2_aprons", old_aprons]]:
		if old[1] == null:
			q.state.erase(old[0])
		else:
			q.state[old[0]] = old[1]
	main.load_map("res://scenes/maps/dul.tscn", Vector2i(5, 10))
	await frames()
	check(main.map.get_node_or_null("Zaval") != null and main.map.get_node("Zaval").cell() == Vector2i(5, 9), "zával staré štoly v civilním dole")
	var shaft_en0: int = hero.c.energy
	hero.c.energy = 2
	main.Talk.talk_to(main, main.map.get_node("Zaval"))
	await frames()
	var tired := read_dialog()
	await frames()
	check(tired == PackedStringArray([tr("SHAFT_TIRED")]) and hero.c.energy == 2 and q.status("q_k2_evacuate") == "active", "zával se 2 energiemi nepovolí (stojí 3): " + str(tired))
	hero.c.energy = shaft_en0
	q.report("escape")
	main.Escape.finish(main)
	await frames()
	var end_lines := read_dialog()
	await frames(5)
	check(q.status("q_k2_evacuate") == "done" and main.ending.visible and main.ending.pages == main.ending.PAGES_2 and " ".join(end_lines).contains("Kovář Bořek") and " ".join(end_lines).contains("zůstali: "), "útěk: úkol hotový, závěrečné stránky kapitoly 2, zachránění jmenovaní")
	for i in main.ending.PAGES_2.size():
		main.ending.next()
	check(main.ending.menu.get_child_count() == 2, "konec kapitoly 2: jen Hrát dál a Ukončit")
	main.ending.keep_playing()
	await frames()
	rep.crafters = rc[0]
	rep.merchants = rc[1]
	for id in ["q_k2_evacuate", "q_k2_expose", "q_k2_talismans", "q_k2_opal"]:
		q.state.erase(id)

	# Kolaps v civilním dole: správce si odvod vezme i tak (uživatel 26. 12. 2026)
	main.load_map(village.MINE, Vector2i(23, 22), false)
	inv.remove("ore", inv.count("ore"))
	inv.add("ore", 10, true)
	village.mine_mode = "tithe"
	village.mine_day = day.day
	village.tithe_ore = 10
	var due: int = village.tithe_due()
	main.Fight.collapse(main)
	check(due > 0 and inv.count("ore") == 10 - due, "kolaps v dole: odvod %d, zbylo %d rudy" % [due, inv.count("ore")])
	check(Array(main.dialog.lines).any(func(l): return l.contains("odvod")), "okno po kolapsu odvod řekne")
	while main.dialog.visible:
		main.dialog.advance()
	await frames()

	# Nová hra kapitolu 2 vypne (a vynuluje napětí z minulé hry)
	day.danger = 300
	day.out_steps = 50
	main.new_game()
	await frames()
	check(village.chapter == 1 and village.chest.is_empty() and rep.mayor == 0, "nová hra začne ve vězení")
	check(day.danger == 0 and day.out_steps == 0, "nová hra bez napětí z minulé hry")
	print("hotovo")
	quit(1 if failed else 0)


func _key(action: String) -> InputEvent:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = true
	return e
