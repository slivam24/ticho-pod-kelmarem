extends SceneTree
## Test rozebírání, okna výsledku, houbového steaku, Pištíka, prosby u Š5 a nových účinků vlastností (bez okna):
## godot --headless --path . -s res://tests/test_salvage.gd

var failed := false


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	var craft = root.get_node("Craft")
	var hero = root.get_node("Hero")
	var inv = root.get_node("Inventory")
	var gear = root.get_node("Gear")
	var q = root.get_node("Quests")
	var day = root.get_node("Day")
	var rep = root.get_node("Reputation")
	for n in ["Hero", "Reputation", "Inventory", "Day", "Gear"]:
		root.get_node(n).reset()
	q.state = {}
	q.gates = false
	craft.rng.seed = 1
	var c: Combatant = hero.c

	# Kus si pamatuje vložené suroviny, rozebrání vrací polovinu
	hero.craft_xp = 999
	inv.add("tanned_leather", 6)
	c.energy = 20
	var res: Dictionary = craft.finish("leather_boots", 0.9, 2)
	check(res.pieces.size() == 2 and res.used.values().reduce(func(a, b): return a + b) <= 6 and res.has("xp") and res.energy in [0, 1], "výroba vrátí souhrn: kusy, spotřeba, zkušenosti, energie")
	var boots: Dictionary = gear.piece(res.pieces[1])
	check(boots.src == {"tanned_leather": 3}, "kus si pamatuje vložené suroviny")
	gear.piece(res.pieces[0]).src = {"tanned_leather": 2}  # Bez odpadu: ušetřená kůže = menší výnos
	check(craft.salvage_yield(gear.piece(res.pieces[0])) == {"tanned_leather": 1} and craft.salvage_yield(boots) == {"tanned_leather": 1}, "výnos: polovina vloženého, dolů")
	check(craft.salvage_yield({"id": "rag_gloves", "q": 4, "dur": 20, "max": 20, "src": {"rag": 1}}).is_empty(), "polovina z 1 hadru = nic, bez minima")
	check(craft.salvage_stations("leather_boots") == ["sewing"] and craft.salvage_stations("ring_odl") == ["anvil"] and craft.salvage_stations("sturdy_vest") == ["sewing", "anvil"], "rozebírá se u pracoviště materiálu")
	check(not craft.can_salvage("stone_amulet") and not craft.can_salvage("rat_tooth"), "talismany nejdou rozebrat")
	var leather: int = inv.count("tanned_leather")
	var e: int = c.energy
	var xp: int = hero.craft_xp
	var sal: Dictionary = craft.salvage("leather_boots", 2)
	check(sal.got == {"tanned_leather": 2} and sal.put == {"tanned_leather": 5} and inv.count("tanned_leather") == leather + 2 and gear.bag_count("leather_boots") == 0, "dávka 2 bot: vloženo 5, získáno 2")
	check(c.energy == e - 1 and hero.craft_xp == xp, "rozebrání stojí 1 energii, zkušenosti nedá")

	# Jediný krumpáč ani plášť rozebrat nejde, náhradní ano
	check(craft.salvage_missing("prison_pickaxe") != "", "jediný (nasazený) krumpáč rozebrat nejde")
	gear.add_piece("sturdy_pickaxe")
	check(craft.salvage_missing("sturdy_pickaxe") == "" and craft.salvage_yield(gear.owned[-1]) == {"copper_brick": 2}, "náhradní krumpáč: 2 cihly")
	gear.add_piece("shaman_cloak")
	check(craft.salvage_missing("shaman_cloak") == "SALVAGE_NEED_SPARE", "jediný plášť ne")

	# Pevná síla: místa v batohu
	check(inv.slots() == 24, "Síla +1: 24 míst")
	hero.points["sil"] = 1
	check(inv.slots() == 25, "Síla +2: 25 míst")
	var m := Mining.new(1, hero.mod("sil"))
	check(m.reduction("hit") == 1 + 2 + 1 and m.reduction("miss") == 1 + 1, "Síla +2: úder do ložiska o 1 víc")
	hero.points["sil"] = 2
	check(Mining.new(1, hero.mod("sil")).reduction("hit") == 1 + 2 + 2, "Síla +3: úder do ložiska o 2 víc (každý bod nad +1)")
	hero.points.erase("sil")
	check(Mining.new(1, hero.mod("sil")).reduction("hit") == 3, "Síla +1: bez bonusu")
	check(Mining.STRENGTH_FREE == hero.BASE_MODS.sil, "těžba počítá Sílu nad počáteční hodnotou z hero.gd")

	# Houbový steak: nejhorší steak a hřib, nikdy Těžký žaludek
	inv.add("rat_steak_1")
	inv.add("rat_steak_3")
	inv.add("cave_bolete")
	c.energy = 10
	check(craft.missing("mushroom_steak") == "", "houbový steak jde z jakéhokoli steaku a hřibu")
	var ms: Dictionary = craft.finish("mushroom_steak", 0.2)
	check(ms.item == "mushroom_steak" and inv.count("rat_steak_1") == 0 and inv.count("rat_steak_3") == 1 and inv.count("mushroom_steak") == 1, "spotřebuje nejhorší steak")
	day.eat_food("mushroom_steak")
	check(day.stomach == 0, "Těžký žaludek po něm nenastane")

	# Pištík: houby dráž, ocasy jen do Hlášení o škůdcích, Charisma u rudy z celé dávky
	check(Shop.BLACK_BUY.cave_bolete > ItemData.ITEMS.cave_bolete.sell and Shop.BLACK_BUY.glowcap > ItemData.ITEMS.glowcap.sell, "Pištík vykupuje houby dráž než Grim")
	check(Shop.sell_total("ore", 20) == 20 and Shop.sell_total("ore", 20, 0, 2) == 22 and Shop.sell_total("ore", 20, 0, -3) == 20, "Charisma +2: 20 rud za 22 zl, záporná nesníží pod 1 za kus")
	check(Shop.sell_total("ore", 10, 50) == 15, "reputace +50: 10 rud za 15 zl (reputace u rudy dvojnásobně, z dávky)")
	check(Shop.sell_total("ore", 10, 100, 10) == 20 and Shop.sell_total("ore", 10, 100, 30) == 20, "nejvýš 2 zl za kus")
	check(Shop.sell_total("ore", 10, 100, 10, Shop.BLACK_ORE) == 20, "Pištík vždy 2 zl, reputace ani Charisma nic nezvednou")
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var ui = main.shop_ui
	q.state = {"q_package": {"status": "done", "progress": 1}, "q_pests": {"status": "active", "progress": 1}}
	inv.reset()
	inv.gold = 100
	inv.add("big_rat_tail")
	check(ui.tails_needed() == 2, "Pištík prodá jen chybějící ocasy (4 − 1 odevzdaný − 1 v batohu)")
	rep.staff = 0
	rep.rng.seed = 5
	ui.open("NPC_PISTIK", true)
	ui.buy_tail()
	ui.buy_tail()
	ui.buy_tail()
	check(inv.count("big_rat_tail") == 3 and inv.gold == 100 - 2 * Shop.BLACK_TAIL, "koupí jen 2 ocasy po 8 zl")
	inv.add("glowcap", 2)
	ui._refresh()
	var texts: Array = UiList.buttons(ui.list).map(func(b): return b.text)
	check(texts.any(func(t): return t.contains(tr("IT_GLOWCAP")) and t.contains("3 zl")), "svítivka u Pištíka za 3 zl: " + str(texts))
	ui.hide()

	# Jiná cesta v záložce Úkoly až po prvním rozhovoru
	check(q.other_ways("q_pests").is_empty(), "bez rozhovoru o úkolu poznámka není")
	q.talk("q_pests")
	var ways: PackedStringArray = q.other_ways("q_pests")
	check(ways.size() == 2 and ways[1] == tr("QL_WAY_PISTIK"), "po prvním rozhovoru: Charisma i Pištík")
	check(main.quest_log.describe("q_pests").contains(tr("QL_OTHER_WAY") % ", ".join(ways)), "záložka Úkoly ukáže jinou cestu")

	# Š5: Moudrost 13 u Valka ubere 2 Blesky
	q.gates = true
	q.state = {"q_s4": {"status": "done", "progress": 1}}
	day.day = 13
	day.norm_done = true
	hero.xp = 999
	c.casts = {"lightning_bolt": 8}
	check(q.casts_needed("q_s5") == 10 and q.gate_alt_for(PackedStringArray(["q_s5"])) == "q_s5", "chybí jen Blesky: Valek nabídne kratší přípravu")
	hero.points["mdr"] = 30  # jistý úspěch
	check(q.try_gate_alt("q_s5")[0] == "S5_ALT_OK" and q.casts_needed("q_s5") == 8 and q.gate_missing("q_s5").is_empty(), "úspěch: stačí 8 Blesků, úkol se nabídne")
	check(q.gate_alt_for(PackedStringArray(["q_s5"])) == "", "povedená prosba se už nenabízí")
	q.talk("q_s5", "NPC_VALEK")
	check(q.status("q_s5") == "active" and q.flag("q_s5", "S5_ALT_SHORT"), "přijetí úkolu prosbu nezapomene")
	var saved: Dictionary = q.state.duplicate(true)
	q.state = {"q_s5": {"status": "new", "progress": 0, "flags": {"S5_ALT_SHORT": true}}}
	check(q.load_state(JSON.parse_string(JSON.stringify(q.state))) and q.flag("q_s5", "S5_ALT_SHORT"), "prosba se uloží i u nepřijatého úkolu")
	q.state = saved
	hero.points.erase("mdr")
	q.state = {"q_s4": {"status": "done", "progress": 1}}
	hero.points["mdr"] = -30  # jistý neúspěch
	c.energy = 5
	check(q.try_gate_alt("q_s5")[0] == "S5_ALT_FAIL" and c.energy == 4 and q.gate_alt_for(PackedStringArray(["q_s5"])) == "", "neúspěch: −1 energie, znovu až zítra")
	hero.points.erase("mdr")

	# Inteligence: lekce u Lubora
	check(main.workshop_ui.lesson_xp() == 5, "Inteligence 0: lekce 5 zk.")
	hero.points["int"] = 2
	check(main.workshop_ui.lesson_xp() == 7, "Inteligence +2: lekce 7 zk.")
	hero.points.erase("int")

	# Okno výsledku: plné čeká na Enter, zkrácené jen řádek v panelu
	var ws = main.workshop_ui
	q.state = {}
	inv.reset()
	inv.add("rag", 8)
	c.energy = 10
	root.get_node("Sound").result_full = true
	ws.open("sewing")
	ws.finish_craft("cloth_cap", 0.9)
	check(ws.result.visible and ws.result_text.text.contains(tr("IT_CLOTH_CAP")) and ws.result_text.text.contains(tr("RES_XP") % [tr("SKILL_CRAFT"), 4]), "plné okno po výrobě: " + ws.result_text.text)
	check(not ws.get_node("Scroll").visible, "okno stojí místo seznamu")
	ws.close_result()
	check(not ws.result.visible and ws.get_node("Scroll").visible, "Enter okno zavře")
	root.get_node("Sound").result_full = false
	ws.finish_craft("cloth_cap", 0.9)
	check(not ws.result.visible and ws.detail.text.begins_with("Hotovo: 1× " + tr("IT_CLOTH_CAP")), "zkrácené: jen řádek v panelu")
	root.get_node("Sound").result_full = true
	ws.open("sewing")
	var caps: Array = UiList.buttons(ws.list).filter(func(b): return b.get_meta("salvage", "") == "cloth_cap")
	check(caps.size() == 1, "u šicího stolu je čapka k rozebrání")
	ws.salvage("cloth_cap")
	check(ws.result.visible and ws.result_text.text.contains(tr("RES_LOST") % ws.items_text({"rag": 2})), "okno po rozebrání ukáže ztrátu: " + ws.result_text.text)
	ws.close_result()
	gear.add_piece("cloth_cap", 5)
	ws.counts["salvage:cloth_cap"] = 2  # dávka s dobrým kusem
	ws._refresh()
	ws.salvage("cloth_cap")
	check(gear.bag_count("cloth_cap") == 2 and ws.detail.text.contains(tr("SALVAGE_WARN_GOOD")), "dobrý kus: nejdřív upozornění")
	ws.open("sewing")  # odchod a návrat: upozornění znovu
	ws.counts["salvage:cloth_cap"] = 2
	ws._refresh()
	ws.salvage("cloth_cap")
	check(gear.bag_count("cloth_cap") == 2, "po novém otevření dílny upozorní znovu")
	ws.salvage("cloth_cap")
	check(gear.bag_count("cloth_cap") == 0, "druhý Enter rozebere")
	ws.close_result()
	ws.hide()

	# Texty bonusů v okně výsledku jsou přeložené (Dar ducha a Mistrovské dílo dřív ukázaly klíč)
	hero.points["mdr"] = 30
	hero.points["int"] = 30
	var seen := []
	for i in 30:
		inv.add("copper_brick")
		inv.add("tanned_leather", 2)
		c.energy = 20
		seen.append_array(craft.finish("draw", 0.95).get("bonus", []))
		seen.append_array(craft.finish("leather_boots", 0.95).get("bonus", []))  # plný batoh: prázdný výsledek
	check(seen.has(tr("CRAFT_BONUS_SPIRIT_DONE")) and seen.has(tr("CRAFT_BONUS_MASTER_DONE")) and not seen.any(func(t): return t.begins_with("CRAFT_")), "bonusy ve výsledku přeložené")
	hero.points.erase("mdr")
	hero.points.erase("int")

	# Plný batoh: kořist a odměny se vejdou (přeplní), nákup ocasu nic nestrhne
	inv.reset()
	gear.reset()
	inv.gold = 50
	for i in inv.slots():
		inv.add("ore", 99)
	check(inv.used_slots() == inv.slots() and not inv.add("rag"), "batoh plný")
	inv.add("rat_tail", 1, true)
	q._give_reward({"items": {"potion_healing": 1, "past_pickaxe": 1}})
	check(inv.count("rat_tail") == 1 and inv.count("potion_healing") == 1 and gear.bag_count("past_pickaxe") == 1 and inv.used_slots() == inv.slots() + 3, "kořist a odměna se do plného batohu vejdou")
	q.state = {"q_package": {"status": "done", "progress": 1}, "q_pests": {"status": "active", "progress": 0}}
	ui.open("NPC_PISTIK", true)
	ui.buy_tail()
	check(inv.gold == 50 and inv.count("big_rat_tail") == 0, "plný batoh: ocas nekoupí a zlaťáky zůstanou")
	ui.hide()

	# Moudrost: meditace +1 energie za 2 body
	c.energy = 5
	c.meditated = false
	day.meditated = false
	day.meditate()
	check(c.energy == 5 + 2 + 1, "Moudrost +3: první meditace +3 energie")
	# Večer ticha jde i po ranní meditaci (příběh začne, i když meditace už dnes byla)
	q.gates = false
	q.state = {"q_s3": {"status": "active", "progress": 0}}
	day.norm_done = true
	main.Shaman.meditate_spot(main)
	check(main.dialog.visible, "Večer ticha i po ranní meditaci: Valek vypráví")
	quit(1 if failed else 0)
