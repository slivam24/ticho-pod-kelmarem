extends "res://tests/test_playthrough2.gd"
## Robot kapitoly 2 s úkoly (uživatel 11. 12. 2026): hraje jako test_playthrough2.gd (důl, výroba, starosta),
## navíc plní šamanskou cestu u Valka: Hlas vody (voda ze studny), Hlas země (opracovaný kámen od kameníka), zkoušku se Stínem
## a body stromu dává do větví. Pak hraje příběh finále: opál a soška, očištění, talismany, odhalení a útěk (K2-M7). Spuštění a proměnné stejné jako u test_playthrough2.gd:
## godot --headless --path . -s res://tests/test_playthrough2q.gd   (BOT_MINE=tithe, BOT_K2_DAYS, BOT_LOG=1, BOT_SEED)

const STONES := 2  ## surový kámen na jeden opracovaný
const TRIAL_HP := 0.8  ## do zkoušky se Stínem jen skoro zdravý
const GOLD_RESERVE := 15  ## na jídlo a vstupy do dílen, než robot utratí za kamenictví
var mat_mode := "valek"  ## co robot u podložky zvolí: "valek" nebo "meditate"
const OPAL := "res://scenes/maps/opal.tscn"
const PRISTROJ := "res://scenes/maps/pristroj.tscn"
const DUL := "res://scenes/maps/dul.tscn"
const PRIEST_QUESTS := ["q_k2_talismans", "q_k2_expose", "q_k2_evacuate"]
## Vesničané k evakuaci: uzel -> [mapa, mluvčí]
const EVAC := {"Kovar": [KOVARNA, "NPC_SMITH"], "Kamenik": [LES, "NPC_STONEMASON"], "Liduse": ["res://scenes/maps/bylinkarka.tscn", "NPC_HERBALIST"], "Eliska": [OBCHOD, "NPC_ELISKA"], "Strnad": [HOSTINEC, "NPC_STRNAD"], "Klas": [STATEK, "NPC_FARMER"], "Steward": [DUL, "NPC_STEWARD"]}
var evac_from := 0  ## den přijetí útěku (po dvou dnech obcházení jde ke štole i bez všech)
var cursed_days := 0


## Volby navíc: podložka, Valek (úkoly a strom), kameník (lekce a sada); jinak jako ekonomický robot.
const STORY_CHOICES := ["EVAC_NOW", "K2L_TOWN", "K2N_TRUTH", "KNOCK_EARTH", "KNOCK_CALM", "ASK_CHA", "ASK_INT", "ASK_MDR", "ASK_QUEST", "K2L_TOPIC", "K2N_TOPIC", "ASK_OTHER"]
const STORY_QUESTS := {"q_k2_lamps": "NPC_STEWARD", "q_k2_ledger": "NPC_ELISKA", "q_k2_candle": "NPC_HERBALIST", "q_k2_knock": "NPC_STONEMASON"}
const STORY_NPC := {"NPC_STEWARD": [DUL, "Steward"], "NPC_ELISKA": [OBCHOD, "Eliska"], "NPC_HERBALIST": ["res://scenes/maps/bylinkarka.tscn", "Liduse"],
	"NPC_STONEMASON": [LES, "Kamenik"], "NPC_SMITH": [KOVARNA, "Kovar"], "NPC_STRNAD": [HOSTINEC, "Strnad"], "NPC_PRIEST": [KOSTEL, "Vlasta"], "LEDGER_NAME": [OBCHOD, "Kniha"]}


## Příběhové úkoly ve výrobní den: vzít, obejít lidi, skála, odevzdat; na noční svíce počká v lese do 18:00.
func stories() -> void:
	var today: int = day().day
	for id in STORY_QUESTS:
		var giver: Array = STORY_NPC[STORY_QUESTS[id]]
		if day().day == today and q().status(id) == "new" and q().available(id, STORY_QUESTS[id]):
			await visit_npc(giver[0], giver[1])
		for who in (main.Stories.unasked(id) if q().status(id) == "active" else []):
			if day().day == today:
				await visit_npc(STORY_NPC[who][0], STORY_NPC[who][1])
		if day().day == today and id == "q_k2_knock" and q().wants(id):
			await visit_npc(LES, "Skala")
		if day().day == today and id == "q_k2_candle" and q().wants(id) and day().clock >= 840 and hero().c.energy >= HOME_RESERVE + 2 and await goto(LES):
			day().pass_time(maxf(0, main.Stories.CANDLE_OPEN - day().clock))
			for n in main.map.get_children().filter(func(n): return n is Pickup):
				if day().day == today and q().wants(id):
					await interact(n)
		if day().day == today and day().clock < day().NIGHT and q().status(id) == "active" and q().can_turn_in(id):
			await visit_npc(giver[0], giver[1])


func pick_choice() -> int:
	var texts: Array = main.dialog.choice_box.get_children().map(func(b): return b.text)
	for key in STORY_CHOICES:  # příběhové úkoly vesničanů (stories.gd)
		for i in texts.size():
			if texts[i].begins_with(tr(key)):
				return i
	if main.dialog.name_label.text == tr("NPC_PRIEST"):  # příběh: sošky, očištění (text bez ceny je začátek obou voleb), požehnání kamenům, úkoly kněžky
		for want in [_prefix("PRIEST_CHOICE_TALISMANS"), tr("PRIEST_CHOICE_CLEANSE_FREE"), _prefix("PRIEST_CHOICE_STONE") if holy_needed() > inv().count("blessed_opal") else "-", tr("PRIEST_CHOICE_TALK") if priest_quest() else "-"]:
			for i in texts.size():
				if texts[i].begins_with(want):
					return i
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
		while needs_stone() and inv().count("rough_stone") < STONES * maxi(1, cut_needed()) and inv().gold >= Shop.buy_price("rough_stone") + 3:
			ui.buy("rough_stone")
		ui.hide()
		ui.closed.emit()
		return
	super(ui)


## Ponk v kovárně: opracovaný kámen pro Hlas země, jinak jako ekonomický robot.
func workshop(ui) -> void:
	var cr = root.get_node("Craft")
	while ui.station == "bench" and needs_stone() and cr.missing("cut_stone") == "":
		cr.finish("cut_stone", rng.randf_range(0.5, 0.95))
		k2_stats.made += 1
		trace("vyrobeno cut_stone")
	if ui.station == "bench" and q().wants("q_k2_opal") and not has_figurine() and cr.missing("opal_figurine") == "":
		for p in cr.finish("opal_figurine", rng.randf_range(0.5, 0.95)).get("pieces", []):
			root.get_node("Gear").equip(p)  # nasazení = kletba a splněný úkol starosty
		story("soška nasazena")
	while ui.station == "bench" and holy_needed() > 0 and cr.missing("holy_figurine") == "":
		cr.finish("holy_figurine", rng.randf_range(0.5, 0.95))
		trace("vyrobena posvátná soška")
	if ui.station == "bench" and holy_needed() > 0 and inv().count("blessed_opal") > 0:
		trace("posvátná soška nejde: " + cr.missing("holy_figurine"))
	super(ui)


func needs_stone() -> bool:
	return cut_needed() > 0 or q().wants("q_e_earth") and inv().count("cut_stone") == 0 or quest_needs().has("cut_stone")  # i brus pro kováře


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
	if hero().cursed:
		cursed_days += 1
	await finale()
	if craft_today():  # úkoly jen ve výrobní den, ostatní dny těží (uživatel 11. 12. 2026)
		await shaman()
		await stories()
	await super()


## Vlastní uložené fáze, ať nepřepíše stav ekonomického robota.
func phase_path(name: String) -> String:
	return "%s/k2q_seed%d_%s.json" % [SNAP_DIR, bot_seed, name]


func report_extra() -> void:
	for id in ["q_k2_opal"] + PRIEST_QUESTS:
		print("INFO úkol %s: %s" % [id, q().status(id)])
	print("INFO příběh: dní s kletbou %d, přízeň %d, výrobci %d, obchodníci %d, zemědělci %d, zachránění %s, konec %s" % [cursed_days, rep().favor, rep().crafters, rep().merchants, rep().farmers, main.Escape.saved() if q().status("q_k2_evacuate") != "new" else "-", ended])
	for id in main.Shaman.E_QUESTS:
		print("INFO úkol %s: %s" % [id, q().status(id)])
	print("INFO strom: body %d, větve %s, drak %s" % [hero().tree_points(), hero().branches, hero().dragon])



## Starosta zadá a převezme i zakázku na sošku z opálu.
func has_work() -> bool:
	var st: String = q().status("q_k2_opal")
	return super() or st == "new" and q().available("q_k2_opal", "NPC_MAYOR") or st == "active" and q().is_complete("q_k2_opal")


func story(what: String) -> void:
	milestones["příběh " + what] = "den %d, zlato %d, přízeň %d, energie %d" % [day().day, inv().gold, rep().favor, hero().c.energy]
	trace("příběh: " + what)


func has_figurine() -> bool:
	return root.get_node("Gear").owned.any(func(p): return p.id == "opal_figurine")


## Kolik posvátných sošek ještě chybí do palisády (6 už od chvíle, kdy je kněžka může zadat).
func holy_needed() -> int:
	var st: String = q().status("q_k2_talismans")
	var left: int = main.Church.talismans_left() if st == "active" else (6 if st == "new" and q().status("q_k2_opal") == "done" else 0)
	return maxi(0, left - root.get_node("Gear").bag_count("holy_figurine"))


func cut_needed() -> int:
	return maxi(0, mini(holy_needed(), inv().count("blessed_opal") + inv().count("dark_opal")) - inv().count("cut_stone"))


func opals_needed() -> int:
	var n: int = 2 if q().wants("q_k2_opal") and not has_figurine() else 0
	return maxi(0, n + holy_needed() - inv().count("blessed_opal") - inv().count("dark_opal"))


func priest_quest() -> bool:
	return PRIEST_QUESTS.any(func(id): return q().status(id) == "new" and q().available(id, "NPC_PRIEST") or q().status(id) == "active" and q().is_complete(id) and id != "q_k2_evacuate")


func priest_work() -> bool:
	var ch = main.Church
	return hero().cursed and inv().gold >= ch.cleanse_price() or priest_quest() 			or ch.can_bless_stone() and holy_needed() > inv().count("blessed_opal") 			or q().wants("q_k2_talismans") and root.get_node("Gear").bag_count("holy_figurine") > 0


func bench_work() -> bool:
	var cr = root.get_node("Craft")
	return q().wants("q_k2_opal") and not has_figurine() and cr.missing("opal_figurine") == "" 			or holy_needed() > 0 and cr.missing("holy_figurine") == "" or cut_needed() > 0 and cr.missing("cut_stone") == ""


## Finále kapitoly ráno před běžnou prací: opál, ponk, kněžka, kamení, odhalení, evakuace a štola.
func finale() -> void:
	var today: int = day().day
	var fit: bool = hero().c.hp >= hero().c.max_hp * TRIAL_HP and hero().c.energy >= MINE_ENERGY
	if opals_needed() > 0 and fit and await goto(OPAL):
		for m in main.map.get_children().filter(func(n): return n is Pickup and n.item == "dark_opal"):
			if day().day != today or main.map.scene_file_path != OPAL or opals_needed() == 0:
				break
			await interact(m)
		story("opál (%d)" % inv().count("dark_opal"))
	if day().day == today and cut_needed() > 0 and inv().count("rough_stone") < STONES * cut_needed() and inv().gold >= Shop.buy_price("rough_stone") + 3:  # bez peněz radši do dolu (seed 2 uvízl)
		await visit_npc(LES, "Kamenik")
	if day().day == today and bench_work() and await goto(KOVARNA):
		var bench: Array = main.map.get_children().filter(func(n): return n is Spot and n.station == "bench")
		if bench.size() > 0:
			await interact(bench[0])
	for i in 5:
		if day().day != today or not priest_work():
			break
		var before := PRIEST_QUESTS.map(func(id): return q().status(id))
		await visit_npc(KOSTEL, "Vlasta")
		for j in PRIEST_QUESTS.size():
			if q().status(PRIEST_QUESTS[j]) != before[j]:
				story("%s %s" % [PRIEST_QUESTS[j], q().status(PRIEST_QUESTS[j])])
	if day().day == today and q().wants("q_k2_expose") and fit and await goto(PRISTROJ):
		story("u přístroje")
		var guard = node("Straze")
		if guard:
			await go(guard.cell())
	if q().wants("q_k2_evacuate"):
		if evac_from == 0:
			evac_from = today
		for n in EVAC:
			if day().day != today or day().clock >= GO_OUT_UNTIL:
				break
			if not main.Escape.asked(EVAC[n][1]) and await goto(EVAC[n][0]) and node(n):
				await interact(node(n))
				story("evakuace %s: %s" % [n, "jde" if EVAC[n][1] in main.Escape.saved() else "zůstane (%d z %d)" % [rep().get(main.Escape.VILLAGERS[EVAC[n][1]]), main.Escape.needs(EVAC[n][1])]])
		var all_asked: bool = EVAC.values().all(func(v): return main.Escape.asked(v[1]))
		if day().day == today and (all_asked or today >= evac_from + 2) and hero().c.energy >= main.Escape.SHAFT_ENERGY + MINE_ENERGY and hero().c.hp >= hero().c.max_hp * TRIAL_HP and await goto(DUL):
			await interact(node("Zaval"))
			story("štola: " + q().status("q_k2_evacuate"))
