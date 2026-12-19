extends "res://tests/test_playthrough2.gd"
## Robot kapitoly 2 s úkoly (uživatel 11. 12. 2026): hraje jako test_playthrough2.gd (důl, výroba, starosta),
## navíc plní šamanskou cestu u Valka: Hlas vody (voda ze studny), Hlas země (opracovaný kámen od kameníka), zkoušku se Stínem
## a body stromu dává do větví. Spuštění a proměnné stejné jako u test_playthrough2.gd:
## godot --headless --path . -s res://tests/test_playthrough2q.gd   (BOT_MINE=tithe, BOT_K2_DAYS, BOT_LOG=1, BOT_SEED)

const STONES := 2  ## surový kámen na jeden opracovaný
const TRIAL_HP := 0.8  ## do zkoušky se Stínem jen skoro zdravý
const GOLD_RESERVE := 15  ## na jídlo a vstupy do dílen, než robot utratí za kamenictví
var mat_mode := "valek"  ## co robot u podložky zvolí: "valek" nebo "meditate"


## Volby navíc: podložka, Valek (úkoly a strom), kameník (lekce a sada); jinak jako ekonomický robot.
func pick_choice() -> int:
	var texts: Array = main.dialog.choice_box.get_children().map(func(b): return b.text)
	if texts.has(tr("MAT_VALEK")):
		return texts.find(tr("MAT_VALEK") if mat_mode == "valek" else tr("MAT_MEDITATE"))
	if texts.has(tr("VALEK_BYE")):
		for id in main.Shaman.E_QUESTS:
			var title: String = tr(q().QUESTS[id].title)
			if texts.has(title) and (q().status(id) == "new" or q().is_complete(id)):
				return texts.find(title)
		var raise := _prefix("VALEK_RAISE")
		for i in texts.size():
			if texts[i].begins_with(raise) and hero().tree_points() > 0:
				return i
		if texts.has(tr("VALEK_TREE")) and hero().tree_points() > 0:
			return texts.find(tr("VALEK_TREE"))
		return texts.find(tr("VALEK_BYE"))
	if texts.has(tr("TEACH_JUST_TALK")) and main.dialog.name_label.text == tr("NPC_STONEMASON"):
		var buy := _prefix("TEACH_LESSON") if not hero().craft_sub.has("stonework") else ""
		for i in texts.size():
			if buy != "" and texts[i].begins_with(buy):
				return i
		if hero().craft_sub.has("stonework") and not "stone" in vil().kits and texts.size() > 1 and not texts[0].begins_with(_prefix("TEACH_LESSON")):
			return 0  # sada kamenické práce
		return texts.find(tr("TEACH_JUST_TALK"))
	return super()


## Kameník: dokoupí surový kámen na opracovaný kámen, jinde jako ekonomický robot.
func shop(ui) -> void:
	if ui.speaker == "NPC_STONEMASON":
		while needs_stone() and inv().count("rough_stone") < STONES and inv().gold >= Shop.buy_price("rough_stone") + 3:
			ui.buy("rough_stone")
		ui.hide()
		ui.closed.emit()
		return
	super(ui)


## Ponk v kovárně: opracovaný kámen pro Hlas země, jinak jako ekonomický robot.
func workshop(ui) -> void:
	var cr = root.get_node("Craft")
	if ui.station == "bench" and needs_stone() and cr.missing("cut_stone") == "":
		cr.finish("cut_stone", rng.randf_range(0.5, 0.95))
		k2_stats.made += 1
		trace("vyrobeno cut_stone")
	super(ui)


func needs_stone() -> bool:
	return q().wants("q_e_earth") and inv().count("cut_stone") == 0 or quest_needs().has("cut_stone")  # i brus pro kováře


## Podložka v hájovně (bez návštěvy domů nic).
func use_mat(mode: String) -> void:
	if not await goto(vil().HOME):
		return
	var mat: Array = main.map.get_children().filter(func(n): return n is Spot and n.action == "meditate")
	if mat.size() > 0:
		mat_mode = mode
		await interact(mat[0])
		mat_mode = "valek"


## Šamanská cesta ráno před prací: Valek (úkoly, strom), suroviny pro vize, meditace s vizí nebo zkouška, odevzdání.
func shaman() -> void:
	var today: int = day().day
	await use_mat("valek")
	if day().day == today and q().wants("q_e_water") and inv().count("well_water") == 0 and await goto(VESNICE):
		var well: Array = main.map.get_children().filter(func(n): return n is Spot and n.station == "well")
		if well.size() > 0:
			await interact(well[0])
	if day().day == today and needs_stone():
		var learned: bool = hero().craft_sub.has("stonework") and "stone" in vil().kits
		# za kameníkem jen s penězi na lekci, sadu a kámen a s rezervou na jídlo a dílny; jinak nejdřív vydělat
		var cost: int = (0 if hero().craft_sub.has("stonework") else vil().LESSON_PRICE) + (0 if "stone" in vil().kits else vil().KIT_PRICE) \
				+ maxi(0, STONES - inv().count("rough_stone")) * Shop.buy_price("rough_stone") + GOLD_RESERVE
		var ore_value: int = Shop.sellable(inv(), "ore", 3 if needs_brick() else 0) * Shop.sell_price("ore")
		if (not learned or inv().count("rough_stone") < STONES) and inv().gold < cost and inv().gold + ore_value >= cost:
			await visit_npc(OBCHOD, "Eliska")  # na kamenictví až s penězi za rudu (ráno by je nikdy neměl)
		if day().day == today and (not learned or inv().count("rough_stone") < STONES) and inv().gold >= cost:
			await visit_npc(LES, "Kamenik")
			if not hero().craft_sub.has("stonework") or not "stone" in vil().kits:
				await visit_npc(LES, "Kamenik")  # lekce a sada jsou dva rozhovory
		if day().day == today and hero().craft_sub.has("stonework") and "stone" in vil().kits and inv().count("rough_stone") >= STONES and await goto(KOVARNA):
			var bench: Array = main.map.get_children().filter(func(n): return n is Spot and n.station == "bench")
			if bench.size() > 0:
				await interact(bench[0])
	var vision: bool = (q().wants("q_e_water") and inv().count("well_water") > 0) or (q().wants("q_e_earth") and inv().count("cut_stone") > 0)
	var trial: bool = q().wants("q_e_trial") and hero().c.hp >= hero().c.max_hp * TRIAL_HP and hero().c.energy >= MINE_ENERGY
	if day().day == today and (vision or trial):
		await use_mat("meditate")
		trace("meditace (%s)" % ("vize" if vision else "zkouška"))
		if day().day == today:
			await use_mat("valek")


func play_day() -> void:
	if craft_today():  # úkoly jen ve výrobní den, ostatní dny těží (uživatel 11. 12. 2026)
		await shaman()
	await super()


## Vlastní uložené fáze, ať nepřepíše stav ekonomického robota.
func phase_path(name: String) -> String:
	return "%s/k2q_seed%d_%s.json" % [SNAP_DIR, bot_seed, name]


func report_extra() -> void:
	for id in main.Shaman.E_QUESTS:
		print("INFO úkol %s: %s" % [id, q().status(id)])
	print("INFO strom: body %d, větve %s, drak %s" % [hero().tree_points(), hero().branches, hero().dragon])
