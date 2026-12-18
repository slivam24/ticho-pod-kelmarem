## Šamanská cesta: místa stopy v kapitole 1 (Š1, Š2, Š4, Š5), podložka v kapitole 2 (meditace a vize elementálů, zkouška, zjevení Valka, drak) a studna.

## Místo šamanské stopy: Šeptající žíla (Š1), Hřmotný kámen (Š2, Š5), Tichý kámen (Š4).
static func use_spot(main: Node, spot: ShamanSpot) -> void:
	match spot.kind:
		"whisper":  # šamanská místa energii neberou (rozhodl uživatel 6. 12. 2026)
			main.player.busy = true
			await main.intro.say_wait("SPOT_WHISPER", ["S1_VISION_1", "S1_VISION_2", "S1_VISION_3"])
			Inventory.add("whisper_shard")
			Quests.report("find_shard")
			spot.queue_free()
			main.hud.show_message(main.tr("PICKUP_FOUND") % main.tr(ItemData.ITEMS.whisper_shard.name))
			main.player.busy = false
		"thunder":
			if Quests.wants("q_s2"):
				if not Day.norm_done:
					main.hud.show_message(main.tr("SPOT_EVENING"))
				else:
					main.player.busy = true
					await main.intro.say_wait("SPOT_THUNDER", ["S2_LISTEN_1", "S2_LISTEN_2", "S2_LISTEN_3"])
					Quests.report("listen_thunder")
					main.player.busy = false
			elif Quests.wants("q_s5"):
				if not Day.norm_done:
					main.hud.show_message(main.tr("SPOT_EVENING"))
				elif Inventory.count("silent_stone") == 0:
					main.hud.show_message(main.tr("SPOT_NEED_STONE"))
				else:
					main.player.busy = true
					await main.intro.say_wait("SPOT_THUNDER", ["S5_TRIAL_1", "S5_TRIAL_2", "S5_TRIAL_3"])
					Quests.report("storm_trial")
					main.player.busy = false
		"silent":
			Inventory.add("silent_stone")
			Quests.report("find_silent_stone")
			spot.queue_free()
			main.hud.show_message(main.tr("PICKUP_FOUND") % main.tr(ItemData.ITEMS.silent_stone.name))


## Podložka v kapitole 2 (K2-M4): meditace (s předmětem úkolu vize elementálu nebo zkouška), zjevení Valka, drak.
const E_QUESTS := ["q_e_water", "q_e_earth", "q_e_trial"]
const VISIONS := {"water": ["q_e_water", "well_water", "SPIRIT_WATER"], "earth": ["q_e_earth", "cut_stone", "SPIRIT_EARTH"]}


static func mat(main: Node) -> void:
	main.player.busy = true
	var keys := PackedStringArray(["MAT_MEDITATE", "MAT_VALEK"])
	var acts := ["meditate", "valek"]
	if Hero.dragon:
		keys.append("MAT_DRAGON_AWAY" if main.dragon_pet else "MAT_DRAGON")
		acts.append("dragon")
	keys.append("MAT_LEAVE")
	acts.append("leave")
	main.dialog.start("", PackedStringArray(["MAT_ASK"]), keys)
	var i: int = await main.dialog.chosen
	await main._settle()
	main.player.busy = true
	match acts[i] if i >= 0 and i < acts.size() else "leave":
		"meditate":
			await meditate(main)
		"valek":
			await summon_valek(main)
		"dragon":
			await toggle_dragon(main)
	main.player.busy = false


## Meditace: s vodou ze studny nebo opracovaným kamenem při úkolu přijde elementál, při zkoušce boj ve vizi.
static func meditate(main: Node) -> void:
	var c := Hero.c
	var before := [c.mana, c.energy]
	var rested := Day.meditate()
	for e in VISIONS:
		var v: Array = VISIONS[e]
		if Quests.wants(v[0]) and Inventory.count(v[1]) > 0:
			Inventory.remove(v[1], 1)
			main.dialog.start(v[2], PackedStringArray(["VISION_%s_1" % e.to_upper(), "VISION_%s_2" % e.to_upper(), "VISION_%s_3" % e.to_upper()]))
			await main.dialog.finished
			Quests.report("vision_" + e)
			main.hud.show_message(main.tr("VISION_DONE"))
			return
	if Quests.wants("q_e_trial"):
		await shadow_trial(main)
		return
	main.hud.show_message(main.tr("DAY_MEDITATED") % [c.mana - before[0], c.energy - before[1]] if rested else main.tr("DAY_NO_MEDITATION"))


## Šamanská zkouška: boj s Kamenným stínem ve vizi. Je to vize, takže prohra nebere rudu a hrdina se probudí na podložce.
const TRIAL_COST := 2  ## energie za nepovedenou zkoušku


static func shadow_trial(main: Node) -> void:
	main.dialog.start("NPC_VALEK", PackedStringArray(["TRIAL_1", "TRIAL_2", "TRIAL_3"]))
	await main.dialog.finished
	var hp_before: int = Hero.c.hp
	var battle := Battle.new([Hero.c], [Combatant.from_enemy("stone_shadow")], main.fixed_rng)
	Sound.music("boss")
	main.battle_ui.start(battle)
	var outcome: String = await main.battle_ui.ended
	main.map_music()
	Hero.c.hp = maxi(Hero.c.hp, mini(hp_before, Hero.c.max_hp)) if outcome != "won" else Hero.c.hp
	if outcome == "won":
		Quests.report("shadow_won")
		Hero.add_xp(battle.xp_gain)
		main.dialog.start("", PackedStringArray(["TRIAL_WON_1", "TRIAL_WON_2", "TRIAL_WON_3"]))
		await main.dialog.finished
		if Hero.pending_points() > 0:
			main.level_up.open()
			await main.level_up.done
		return
	Hero.c.hp = maxi(1, hp_before)
	Hero.c.energy = maxi(1, Hero.c.energy - TRIAL_COST)
	main.dialog.start("", PackedStringArray(["TRIAL_LOST"]))
	await main.dialog.finished


## Valek se zjeví nad podložkou: nabídne úkoly šamanské cesty a posílení stromu.
static func summon_valek(main: Node) -> void:
	var v: Npc = load("res://scenes/npc.tscn").instantiate()
	v.speaker = "NPC_VALEK"
	v.sprite = load("res://assets/own/valek/SpriteSheet.png")
	v.faceset = load("res://assets/own/valek/Faceset.png")
	v.position = Vector2(main.player.cell + main.player.facing) * main.TILE
	v.modulate = Color(0.75, 0.9, 1.0, 0.7)  # zjevení
	main.map.add_child(v)
	await main.Talk.talk_to(main, v)
	if main.dialog.visible:
		await main.dialog.finished
	await main._settle()
	if is_instance_valid(v):
		v.queue_free()


## Valkova nabídka u podložky. True = rozhovor pokračuje vybraným úkolem.
static func valek(main: Node, npc: Npc) -> bool:
	var keys := PackedStringArray()
	var acts := []
	for id in E_QUESTS:
		if Quests.is_complete(id) or Quests.status(id) == "active" or (Quests.status(id) == "new" and Quests.available(id, npc.speaker)):
			keys.append(main.tr(Quests.QUESTS[id].title))
			acts.append(id)
	if Hero.branches.values().any(func(t): return t < 3):
		keys.append("VALEK_TREE")
		acts.append("tree")
	keys.append("VALEK_BYE")
	acts.append("bye")
	main.dialog.start(npc.speaker, PackedStringArray([main.tr("VALEK_HELLO") % Hero.tree_points()]), keys)
	var i: int = await main.dialog.chosen
	var a: String = acts[i] if i >= 0 and i < acts.size() else "bye"
	if a.begins_with("q_"):
		npc.quests = PackedStringArray([a])
		npc.quest_id = a
		await main._settle()
		main.player.busy = true
		return true
	if a == "tree":  # posílení větve: podnabídka, aby se volby vešly
		var raise := PackedStringArray()
		var els := []
		for e in Hero.branches:
			if Hero.branches[e] < 3:
				raise.append(main.tr("VALEK_RAISE") % [main.tr("ELEM_" + e.to_upper()), Hero.branches[e] + 1, Hero.raise_cost(e)])
				els.append(e)
		raise.append("VALEK_BYE")
		main.dialog.start(npc.speaker, PackedStringArray([main.tr("VALEK_HELLO") % Hero.tree_points()]), raise)
		var j: int = await main.dialog.chosen
		if j >= 0 and j < els.size():
			var e: String = els[j]
			main.dialog.start(npc.speaker, PackedStringArray([main.tr("VALEK_RAISED") % [main.tr("ELEM_" + e.to_upper()), Hero.branches[e] + 1] if Hero.raise(e) else "VALEK_NO_POINTS"]))
		else:
			main.dialog.start(npc.speaker, PackedStringArray(["VALEK_BYE_LINE"]))
		return false
	main.dialog.start(npc.speaker, PackedStringArray(["VALEK_BYE_LINE"]))
	return false


## Drak: vyvolání (chodí za hrdinou a promluví) nebo návrat do odrazu.
static func toggle_dragon(main: Node) -> void:
	if main.dragon_pet:
		main.dragon_pet.queue_free()
		main.dragon_pet = null
		main.dialog.start("", PackedStringArray(["DRAGON_AWAY"]))
	else:
		main.dragon_pet = DragonPet.new()
		main.dragon_pet.target = main.player
		main.dragon_pet.position = main.player.position
		main.add_child(main.dragon_pet)
		main.dialog.start("DRAGON_NAME", PackedStringArray(["DRAGON_HELLO", "DRAGON_TALK_%d" % (1 + Day.day % 3)]))
	main.apply_light()
	dragon_sees(main)
	await main.dialog.finished


## Drak v dole ukáže bohaté žíly (jinak je pozná zdálky až Inteligence +1).
static func dragon_sees(main: Node) -> void:
	if not main.dragon_pet or not main.map is MineArea:
		return
	var seen := 0
	for node in main.map.get_children():
		if node is Vein and node.rich and node.disguised:
			node.disguised = false
			seen += 1
	if seen > 0:
		main.hud.show_message(main.tr("DRAGON_RICH") % seen)


## Studna na návsi: voda pro úkol Hlas vody.
static func draw_water(main: Node) -> void:
	if Quests.wants("q_e_water") and Inventory.count("well_water") == 0:
		Inventory.add("well_water", 1, true)
		main.hud.show_message(main.tr("WELL_DRAWN"))
	else:
		main.hud.show_message(main.tr("WELL_NOTHING"))


## Meditace: v kapitole 1 mana a energie, večer příběh Š3, v kapitole 2 nabídka podložky.
static func meditate_spot(main: Node) -> void:
	if Village.chapter == 2:
		await mat(main)
		return
	var c := Hero.c
	var before := [c.mana, c.energy]
	if Day.meditate():
		main.hud.show_message(main.tr("DAY_MEDITATED") % [c.mana - before[0], c.energy - before[1]])
	elif not (Quests.wants("q_s3") and Day.norm_done):
		main.hud.show_message(main.tr("DAY_NO_MEDITATION"))
	if Quests.wants("q_s3") and Day.norm_done:  # Večer ticha jde i po ranní meditaci (uživatel)
		await main.intro.say_wait("NPC_VALEK", ["S3_STORY_1", "S3_STORY_2", "S3_STORY_3", "S3_STORY_4", "S3_STORY_5"])
		Quests.report("story_told")
		main.player.busy = false
