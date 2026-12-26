## Rozhovory s postavami: úkoly a jejich volby, zakázky, obchod a černý trh, ocasy, propuštění, starosta, předák a Jirkův steak.

## Jirka (vězni od +20): hrdina nejedl a nemá jídlo, nabídne steak z krysy. Od +40 zdarma. Vrátí true, když ho hrdina snědl.
static func offer_steak(main: Node) -> void:
	if Reputation.inmates < Reputation.FRIEND_STEAK or Day.ate or Inventory.items.keys().any(func(id): return ItemData.ITEMS[id].kind == "food"):
		return
	var free := Reputation.inmates >= Reputation.FRIEND_FREE
	if not free and Inventory.gold < Reputation.STEAK_PRICE:
		return
	main.player.busy = true
	main.dialog.portrait = null
	main.dialog.start("NPC_JIRKA", PackedStringArray(["JIRKA_STEAK_FREE" if free else "JIRKA_STEAK"]), PackedStringArray(["JIRKA_STEAK_YES", "JIRKA_STEAK_NO"]))
	var i: int = await main.dialog.chosen
	if i == 0:
		if not free:
			Inventory.gold -= Reputation.STEAK_PRICE
			Inventory.changed.emit()
		var eaten := Day.eat_food("rat_steak_4" if free else "rat_steak_3")
		main.dialog.start("NPC_JIRKA", PackedStringArray(["JIRKA_STEAK_ATE"]) + eaten)
		await main.dialog.finished
		await main.get_tree().process_frame
	else:
		main.dialog.start("NPC_JIRKA", PackedStringArray(["JIRKA_STEAK_REFUSED"]))
		await main.dialog.finished
		await main.get_tree().process_frame
	main.player.busy = false


## Zakázky u postavy: odevzdání hotového kusu, nebo nabídka nové zakázky. Po dialogu rozhovor pokračuje dál (obchod, úkol).
static func _orders(main: Node, npc: Npc) -> void:
	var done := Orders.deliverable(npc.speaker)
	var offer := Orders.offered(npc.speaker) if done == "" else ""
	if done == "" and offer == "":
		return
	if done != "":
		var text := Orders.order_text(done)
		var gold := Orders.deliver(done)
		main.dialog.start(npc.speaker, PackedStringArray([main.tr("ORDER_DELIVERED") % [text, gold]]))
		await main.dialog.finished
		main.hud.show_message("")  # změna reputace
	else:
		var o: Dictionary = Orders.ORDERS[offer]
		var best := Orders.reward(offer, [])  # bez kvalit = vše Normální
		main.dialog.start(npc.speaker, PackedStringArray([main.tr("ORDER_OFFER") % [Orders.order_text(offer), main.tr(Gear.QUALITY[o.min - 1].name), o.days, best]]), PackedStringArray(["ORDER_YES", "ORDER_NO"]))
		var i: int = await main.dialog.chosen
		if i == 0:
			Orders.accept(offer)
			Day.changed.emit()
			main.dialog.start(npc.speaker, PackedStringArray(["ORDER_ACCEPTED"]))
		else:
			main.dialog.start(npc.speaker, PackedStringArray(["ORDER_DECLINED"]))
		await main.dialog.finished
	await main._settle()  # _after_dialog nejdřív uvolní hráče, pak rozhovor pokračuje
	main.player.busy = true


## Rozhovor s postavou: dveře, obchod, černý trh, úkol (i s volbou), nebo obyčejný main.dialog.
static func talk_to(main: Node, npc: Npc) -> void:
	main.player.busy = true
	npc.face(-main.player.facing)
	main.dialog.portrait = npc.faceset
	main.dialog.portrait_speaker = npc.speaker
	if npc.door_map and Quests.status(npc.door_quest) != "new":
		main.player.busy = false
		main.load_map.call_deferred(npc.door_map, npc.door_cell)
		return
	if npc.workshop:
		await main.Workshops.lubor(main, npc)
		return
	if await main.Escape.talk(main, npc):
		return
	var topic: String = await main.Stories.talk(main, npc)
	if topic == "done":
		return
	if await main.Rest.lodge(main, npc):
		return
	if Village.chapter == 2 and topic != "quest" and Village.TEACH.has(npc.speaker) and await main.Workshops.teacher(main, npc.speaker):
		return
	if Village.chapter == 2 and npc.speaker == "NPC_FARMER" and await main.Farm.talk(main, npc):
		return
	if Village.chapter == 2 and npc.speaker == "NPC_PRIEST" and await main.Church.talk(main, npc):
		return
	if Village.chapter == 2 and npc.speaker == "NPC_VALEK" and not await main.Shaman.valek(main, npc):
		return
	if npc.takes_tails and (Inventory.count("rat_tail") > 0 or Inventory.count("big_rat_tail") > 0):
		var big := Inventory.count("big_rat_tail")
		var tails := Inventory.count("rat_tail") + big
		Inventory.remove("rat_tail", Inventory.count("rat_tail"))
		Inventory.remove("big_rat_tail", big)
		var gained := 0
		for i in tails:
			gained += Reputation.add("staff", Reputation.ACTIONS.help_guards.staff)
		if big > 0:
			Quests.report("big_tails", big)
		main.dialog.start(npc.speaker, PackedStringArray(["TAILS_GIVEN", main.tr("TAILS_REP") % gained]))
		await main.dialog.finished
		await main._settle()  # _after_dialog nejdřív uvolní hráče, pak rozhovor pokračuje (obchod, úkol, propuštění)
		if not is_instance_valid(npc):
			return
		main.player.busy = true
	await _orders(main, npc)
	if not is_instance_valid(npc):
		return
	if npc.black_market_quest and Quests.status(npc.black_market_quest) == "done" and not Quests.market_open(npc.black_market_quest):
		main.dialog.start(npc.speaker, PackedStringArray(["BLACK_SHUT"]))  # donesl balík strážím
		return
	if (npc.shop and topic != "quest") or (npc.black_market_quest and Quests.market_open(npc.black_market_quest)):
		if npc.shop:
			await main.intro.on_merchant()
		var black := not npc.shop
		var caught := black and Reputation.rng.randf() < Shop.BLACK_RISK
		main.shop_ui.open(npc.speaker, black)
		await main.shop_ui.closed
		if caught:
			Sound.sfx("alert")
			Reputation.act("black_market_caught")
			main.hud.show_message(main.tr("BLACK_CAUGHT"))
		main.player.busy = false
		return
	# Propuštění jen jednou: po „Hrát dál“ Valek mluví normálně (vedlejší úkoly, odpovědi z úvodu).
	# Když k propuštění něco chybí: rozpracovaný úkol má přednost, nový Valek nabídne až po výčtu, co chybí
	# (vedlejší úkoly zvednou třeba důvěru stráží, dřív je výčet blokoval).
	var releasing := npc.releases and Quests.status("q_dungeon") == "done" and not Quests.flag("q_dungeon", "released")
	if releasing and not Quests.release_missing().is_empty():
		releasing = false
		var next := Quests.status(Quests.pick(npc.quests, npc.speaker))
		if next != "active":
			main.dialog.start(npc.speaker, PackedStringArray(["RELEASE_NOT_YET"]) + Quests.release_missing())
			if next != "new":
				return
			await main.dialog.finished
			await main._settle()
			if not is_instance_valid(npc):
				return
			main.player.busy = true
	if releasing:
		Quests._flags("q_dungeon").released = true
		var lines := PackedStringArray(["RELEASE_1", "RELEASE_2", "RELEASE_3", "RELEASE_4"])
		if Hero.mod("int") >= main.RELEASE_INT:
			lines.append("RELEASE_INT")  # Inteligence: falešný podpis ve složce
		if Hero.mod("mdr") >= main.RELEASE_MDR:
			lines.append("RELEASE_MDR")  # Moudrost: duchové za Valkovými slovy
		main.dialog.start(npc.speaker, lines)
		await main.dialog.finished
		await main._settle()  # _after_dialog nejdřív uvolní hráče
		if not is_instance_valid(npc):
			return
		# odchod hlavní branou: na nádvoří se rozloučí Dorgan (docs: pribeh-kapitola-1, Konec)
		main.player.busy = true
		main.load_map(main.YARD, main.GATE_INSIDE, false)
		main.player.facing = Vector2i.LEFT
		var dorgan = main.map.get_node_or_null("Dorgan")
		main.dialog.portrait = dorgan.faceset if dorgan else null
		main.dialog.portrait_speaker = "NPC_DORGAN"
		main.dialog.start("NPC_DORGAN", PackedStringArray(["RELEASE_DORGAN"]))
		await main.dialog.finished
		await main._settle()
		main.player.busy = true
		main.ending.open()
		await main.ending.closed
		if main.ending.choice == "chapter2":
			await main.to_village()
			return
		main.map_music()
		main.player.busy = false
		return
	if npc.mayor and await _mayor(main, npc) != "work":
		return
	if npc.report_event and Quests.report(npc.report_event):
		main.dialog.start(npc.speaker, npc.event_lines)
		return
	var id := Quests.pick(npc.quests, npc.speaker) if not npc.quests.is_empty() else ""
	var short := Quests.gate_alt_for(npc.quests) if id == "" else ""
	if short != "":  # prosba o zkrácení spouštěče (Š5: méně Blesků, Moudrost 13)
		var alt := Quests.gate_alt(short)
		main.dialog.start(npc.speaker, PackedStringArray([alt.ask]), PackedStringArray([main.tr("ALT_LATER"), Hero.check_label(main.tr(alt.key), alt.check.stat, alt.check.dc)]))
		var pick: int = await main.dialog.chosen
		main.dialog.start(npc.speaker, Quests.try_gate_alt(short) if pick == 1 else PackedStringArray(["ALT_LATER_LINE"]))
		return
	if id == "":
		id = npc.quest_id  # nic nového: řádky prvního úkolu (u hotového jeho "done")
	if npc.next_quest and Quests.status(id) == "done" \
			and (Quests.status(npc.next_quest) != "new" or Quests.available(npc.next_quest, npc.speaker)):
		id = npc.next_quest
	var before: Array = main._active_quests()
	var was_active := Quests.status(id) == "active" if id else false
	var lines := Quests.talk(id, npc.speaker) if id else PackedStringArray()
	if lines.is_empty():
		if npc.recap:
			await _recap(main, npc)
			return
		if npc.speaker == "NPC_STRNAD":  # drby v hostinci: každý den jiný (uživatel 11. 12. 2026)
			main.dialog.start(npc.speaker, PackedStringArray(["STRNAD_1", "RUMOR_%d" % (Day.day % main.Inn.RUMORS + 1)]))
			return
		main.dialog.start(npc.speaker, npc.lines if npc.staff_lines.is_empty() else PackedStringArray([npc.staff_lines[0 if Reputation.staff < 0 else (1 if Reputation.staff < 30 else 2)]]))
		return
	var choices := Quests.choices(id) if was_active else PackedStringArray()  # při přijetí úkolu ještě alternativy ne
	main.dialog.start(npc.speaker, lines, choices)
	while not choices.is_empty():  # volby při odevzdání nebo alternativy (docs: další plány, Alternativní řešení)
		var i: int = await main.dialog.chosen
		var was_ready := Quests.can_turn_in(id)
		lines = Quests.choose(id, i)
		choices = Quests.choices(id) if Quests.again else PackedStringArray()
		if not was_ready and Quests.can_turn_in(id):  # alternativa splnila cíl: rovnou odevzdat
			lines += Quests.talk(id, npc.speaker)
			choices = Quests.choices(id)
		main.dialog.start(npc.speaker, lines, choices)
	if main._active_quests().any(func(q): return not q in before):
		await main.dialog.finished
		await main._settle()
		await main.announce_quests(before)


## Starosta (kapitola 2): hlášení, splacení dluhu, práce pro radnici (úkoly). Vrátí "work", když má rozhovor pokračovat úkolem.
static func _mayor(main: Node, npc: Npc) -> String:
	var keys := PackedStringArray()
	var acts := []
	if Village.can_report():
		keys.append("MAYOR_CHOICE_REPORT")
		acts.append("report")
	if Village.debt > 0 and Inventory.gold > 0:
		keys.append(main.tr("MAYOR_CHOICE_DEBT") % Village.debt)
		acts.append("debt")
	keys.append("MAYOR_CHOICE_WORK")
	acts.append("work")
	if not Village.has_permit() and Reputation.mayor >= Village.PERMIT_REP:  # nabídne se až při reputaci 10
		keys.append("MAYOR_CHOICE_PERMIT")
		acts.append("permit")
	keys.append("MAYOR_CHOICE_BYE")
	acts.append("bye")
	main.dialog.start(npc.speaker, PackedStringArray([main.tr("MAYOR_HELLO" if Quests.status("q_k2_roof") == "new" else "MAYOR_HELLO_AGAIN") % [Village.report_by(), Village.debt]]), keys)  # uvítání nového obyvatele jen poprvé
	var i: int = await main.dialog.chosen
	match acts[i]:
		"report":
			main.dialog.start(npc.speaker, Village.report())
		"debt":
			main.dialog.start(npc.speaker, Village.pay_debt())
		"permit":
			Village.permit = true
			main.dialog.start(npc.speaker, PackedStringArray(["MAYOR_PERMIT_GIVEN"]))
			return "bye"
		"bye":
			main.dialog.start(npc.speaker, PackedStringArray(["MAYOR_BYE"]))
		"work":
			return "work"
	return acts[i]


## Předák zopakuje odpovědi z úvodu (třetí odpověď jiná: Jirka už hrdinu provedl).
static func _recap(main: Node, npc: Npc) -> void:
	main.dialog.start(npc.speaker, npc.lines + PackedStringArray(["RECAP_ASK"]), PackedStringArray(["INTRO_Q1", "INTRO_Q2", "INTRO_Q3", "RECAP_NO"]))
	var i: int = await main.dialog.chosen
	var answers := [["INTRO_A1_1", "INTRO_A1_2", "INTRO_A1_3"], ["INTRO_A2_1", "INTRO_A2_2", "INTRO_A2_3"], ["RECAP_A3"], ["RECAP_BYE"]]
	main.dialog.start(npc.speaker, main.intro.pages(answers[i]))
