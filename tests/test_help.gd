extends SceneTree
## Test nápovědy v menu a HUD: godot --headless --path . -s res://tests/test_help.gd

var failed := false


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	var hero = root.get_node("Hero")
	for n in ["Hero", "Reputation", "Inventory", "Day"]:
		root.get_node(n).reset()
	var help = load("res://scripts/help.gd")
	check(help.hit_chance(0, 10) == 55 and help.hit_chance(30, 10) == 95 and help.hit_chance(-30, 10) == 5, "šance zásahu: 55 %, nejvýš 95 %, nejméně 5 %")
	# Úder na krysu: d20 + Síla 1 + dovednost 2 − 5 proti 10 → potřeba 12 → 45 %
	check(help.stat_text("int").contains("Úder na krysu: 43 %") and not help.stat_text("sil").contains("Úder na krysu"), "Inteligence: zásah Úderu, Síla už ne: " + help.stat_text("int"))
	check(help.stat_text("odl").contains("Energie max: %d" % hero.c.max_energy), "Odolnost: energie max")
	hero.points["mdr"] = 1
	hero._recompute()
	var hp: int = hero.c.hp
	var p: String = help.stat_preview("mdr")
	check(p.contains("Mana max %d » %d" % [hero.c.max_mana, hero.c.max_mana + 1]) and hero.points.mdr == 1 and hero.c.hp == hp, "náhled Moudrosti bez změny hrdiny: " + p)
	check(help.stat_preview("sil").begins_with("Síla +1 » +2"), "bod je hned +1: " + help.stat_preview("sil"))
	var t: String = help.ability_text("lightning_bolt")
	check(t.contains("Zásah: Krysa") and t.contains("průměr") and t.contains("Naučíš se úkolem"), "Blesk zamčený: " + t)
	check(not help.ability_text("strike").contains("Zamčeno"), "Úder odemčený")
	var gear = root.get_node("Gear")
	gear.add_piece("leather_vest", 4)
	var vest: Dictionary = gear.bag()[0]
	check(help.item_text(vest.id, vest).begins_with("Zbroj na tělo") and help.item_text(vest.id, vest).contains("\n• Obrana +2\n• Kvalita Normální\n• Výdrž") and help.item_text(vest.id, vest).contains("zásahu v boji"), "vesta: " + help.item_text(vest.id, vest))
	var before: int = hero.mod("odl")
	gear.add_piece("ring_odl", 4)
	gear.equip(gear.bag().filter(func(p): return p.id == "ring_odl")[0].uid)
	check(hero.mod("odl") == before + 1, "prsten Odolnosti je hned +1")
	gear.add_piece("master_pickaxe", 4)
	var pick: Dictionary = gear.bag().filter(func(p): return p.id == "master_pickaxe")[0]
	var zone_before: float = help.mining_zone()
	check(help.item_text(pick.id, pick).contains("Těžba +3"), "krumpáč: " + help.item_text(pick.id, pick))
	gear.equip(pick.uid)
	check(gear.mining_bonus() == 3 and help.mining_zone() > zone_before, "Mistrovský krumpáč: těžba +3, širší zóna")

	var main = load("res://scenes/main.tscn").instantiate()
	root.get_node("Day").intro = 6
	root.add_child(main)
	await process_frame
	await process_frame
	check(main.hud.gold.text == "%d zl" % root.get_node("Inventory").gold and main.hud.day_label.text.begins_with("Den 1"), "HUD: zlaťáky a den")
	# Jednotná forma popisků (20. 12. 2026): k čemu to je, body z dat, výroba vysvětluje kvalitu a šance
	check(help.used_for("copper_wire").has("Prsteny") and help.item_text("ore").contains("• Na výrobu: Měděná cihla"), "surovina řekne, co se z ní vyrobí: " + help.item_text("ore"))
	check(help.ability_text("cure").contains("• Stojí: 1 energie, 2 many, pauza 1 tah") and help.avg_text([2, 8], 2) == "11" and help.avg_text([1, 4], 0) == "2,5", "schopnost: cena v bodech, průměr bez ,0: " + help.ability_text("cure"))
	var how: String = main.workshop_ui._how_text("ring_odl")
	check(how.contains("• od 80 %: Normální, výdrž 60") and how.contains("• méně: Zmetek, výdrž 24") and how.contains("Mistrovské dílo 10 %: kvalita Dobrá, jen při přesnosti od 95\u00a0%"), "recept prstenu: prahy kvality a šance: " + how)
	check(main.workshop_ui._how_text("steak").contains("• od 80 %: Normální, +3 energie") and main.workshop_ui._how_text("smelt").contains("Přesnost od 80 %: celá dávka"), "steak a zpracování: co dělá přesnost")
	root.get_node("Orders").accept("o1")
	root.get_node("Quests").state["q_pickaxe"] = {"status": "active", "progress": 0, "since": 1, "alt": false}
	root.get_node("Quests").changed.emit()
	check(main.hud.label.text.ends_with("  +1") and not main.hud.label.text.contains("
"), "HUD: jeden řádek cíle a počet dalších: " + main.hud.label.text)
	main.hud.toggle_quests()
	await process_frame
	check(main.hud.list_bg.visible and main.hud.list.text.contains("Zakázka") and not main.hud.label.visible, "J: celý seznam úkolů a zakázek")
	main.hud.toggle_quests()
	main.Controls.open_menu(main, 1)
	await process_frame
	var ch = main.character
	check(ch.stats.get_child_count() == 6 and ch.abilities.get_child_count() == hero.known().size(), "6 vlastností, jen naučené schopnosti")
	ch.stats.get_child(0).grab_focus()
	await process_frame
	check(ch.detail.text.contains("Ovlivňuje"), "fokus na Sílu ukáže Ovlivňuje")
	ch.hide()
	ch.closed.emit(false)
	await process_frame

	# Záložka Úkoly: co a kde udělat, za kým se vrátit
	var quests = root.get_node("Quests")
	quests.state["q_s1"] = {"status": "active", "progress": 0, "since": 1}
	main.Controls.open_menu(main, 4)
	await process_frame
	var ql = main.quest_log
	ql._show_quest("q_s1")
	check(ql.visible and ql.item_name.text == "Šeptající střep" and ql.detail.text.contains("severozápadním") and ql.detail.text.contains("Valek"), "Úkoly: popis Š1 a komu odevzdat")
	quests.state["q_s1"].progress = 1
	check(ql.describe("q_s1") == "Splněno. Vrať se za: Valek Horn.", "splněný úkol: vrať se za zadavatelem")
	# Nápověda (help_book): každé téma má tolik čísel, kolik jich šablona chce, a v textu nezbyde %d ani %s
	var book = load("res://scripts/help_book.gd")
	for g in book.GROUPS:
		for id in g[1]:
			var tpl: String = TranslationServer.translate("HB_" + id.to_upper()).replace("%%", "")
			var need := tpl.count("%d") + tpl.count("%s")
			var text: String = book.topic_text(id)
			check(need == book.args(id).size() and not text.contains("%d") and not text.contains("%s") and not text.contains("\\n") and text.contains("\n"), "nápověda %s: %d čísel" % [id, need])
			if OS.get_environment("HB_PRINT") != "":
				print(text)
	check(book.topic_text("energy").contains("Maximum %d + Odolnost" % hero.BASE_ENERGY), "nápověda: energie z konstanty")
	quit(1 if failed else 0)
