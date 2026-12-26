## Evakuace a útěk z vesnice (K2-M7, finále část 4, docs: pribeh-kapitola-2): po odhalení se starosta vrací s vojskem.
## Hrdina obejde vesničany: přidá se ten, u jehož skupiny má dost reputace:
## JOIN, když mu hrdina splnil jeho úkoly, jinak JOIN_STRANGER. Útěk vede starou štolou v civilním dole,
## kde hrdina kryje ústup proti Mor-Gazhovi a goblinům. Po vítězství konec kapitoly,
## za každý nevyhraný pokus se jeden vesničan vrátí domů.

const QUEST := "q_k2_evacuate"
const JOIN := 25
const JOIN_STRANGER := 45
## Poslední úkol každého vesničana: hotový = hrdina mu pomohl.
const HELPED := {"NPC_SMITH": "q_k2_whetstone", "NPC_STONEMASON": "q_k2_knock", "NPC_HERBALIST": "q_k2_candle",
		"NPC_ELISKA": "q_k2_ledger", "NPC_STRNAD": "q_k2_aprons", "NPC_FARMER": "q_k2_fence", "NPC_STEWARD": "q_k2_lamps"}
const SHAFT_ENERGY := 3  ## uvolnit zával
## Kdo jde přesvědčit: mluvčí -> skupina reputace (Kubát pracuje pro radnici, starostova důvěra ho přesvědčí).
const VILLAGERS := {"NPC_SMITH": "crafters", "NPC_STONEMASON": "crafters", "NPC_HERBALIST": "crafters",
		"NPC_ELISKA": "merchants", "NPC_STRNAD": "merchants", "NPC_FARMER": "farmers", "NPC_STEWARD": "mayor"}


static func asked(speaker: String) -> bool:
	return Quests._flags(QUEST).has(speaker)


## Vesničané, kteří jdou s hrdinou (mluvčí).
static func saved() -> PackedStringArray:
	var out := PackedStringArray()
	for s in VILLAGERS:
		if Quests._flags(QUEST).get(s, false):
			out.append(s)
	return out


## Kolik reputace u skupiny vesničan chce, aby šel.
static func needs(speaker: String) -> int:
	return JOIN if Quests.status(HELPED[speaker]) == "done" else JOIN_STRANGER


## Nevyhraný boj ve štole: jeden z těch, kdo šli s hrdinou, to vzdá. Vrátí hlášku ("" = nešel nikdo).
static func lose(main: Node) -> String:
	var left := ""
	for s in Quests._flags(QUEST):
		if VILLAGERS.has(s) and Quests._flags(QUEST)[s]:
			left = s
	if left == "":
		return ""
	Quests._flags(QUEST)[left] = false
	return main.tr("SHAFT_LOST") % main.tr(left)


## Rozhovor během evakuace. True, když ho vyřídil (vesničan, Valek, Dorgan, zával).
static func talk(main: Node, npc: Npc) -> bool:
	if Village.chapter != 2:
		return false
	if npc.speaker == "SHAFT_NAME":
		await shaft(main, npc)
		return true
	if not Quests.wants(QUEST):
		return false
	if npc.speaker in ["NPC_VALEK", "NPC_DORGAN"] and npc.while_quest == QUEST:
		main.dialog.start(npc.speaker, npc.lines)
		return true
	if not VILLAGERS.has(npc.speaker) or asked(npc.speaker):
		return false
	main.dialog.start(npc.speaker, PackedStringArray(["EVAC_HELLO"]), PackedStringArray(["EVAC_LATER", "EVAC_NOW"]))  # první nic nestojí, zeptat se jde jen jednou
	var now: bool = await main.dialog.chosen == 1
	await main._settle()
	main.player.busy = true
	if not now:
		return false
	var joins: bool = Reputation.get(VILLAGERS[npc.speaker]) >= needs(npc.speaker)
	Quests._flags(QUEST)[npc.speaker] = joins
	main.dialog.start(npc.speaker, PackedStringArray(["EVAC_ASK", "EVAC_YES" if joins else ("EVAC_NO" if needs(npc.speaker) == JOIN else "EVAC_NO_STRANGER")]))
	return true


## Stará štola: mimo evakuaci jen zával, během ní cesta ven s pronásledováním.
static func shaft(main: Node, npc: Npc) -> void:
	if not Quests.wants(QUEST):
		main.dialog.start(npc.speaker, PackedStringArray(["SHAFT_LINE"]))
		return
	if Hero.c.energy < SHAFT_ENERGY:
		main.dialog.start(npc.speaker, PackedStringArray(["SHAFT_TIRED"]))
		return
	main.dialog.start(npc.speaker, PackedStringArray(["SHAFT_OPEN_1", main.tr("SHAFT_OPEN_2") % saved().size(), "SHAFT_OPEN_3"]))
	await main.dialog.finished
	await main._settle()
	Hero.c.energy -= SHAFT_ENERGY
	Day.work(SHAFT_ENERGY)
	await main.Fight.start_battle(main, "mor_gazh", null, ["goblin", "goblin"])
	if main.last_outcome != "won":
		return
	Quests.report("escape")
	await finish(main)


## Konec kapitoly 2: kdo utekl, Strnad a jeho křivé obvinění, pak závěrečné stránky.
static func finish(main: Node) -> void:
	main.player.busy = true
	var names := PackedStringArray()
	for s in saved():
		names.append(main.tr(s))
	var lines := PackedStringArray(["ESCAPE_1", main.tr("ESCAPE_SAVED") % (", ".join(names) if not names.is_empty() else main.tr("ESCAPE_NOBODY"))])
	var stayed := Array(VILLAGERS.keys()).filter(func(s): return not s in saved()).map(func(s): return main.tr(s))
	if not stayed.is_empty():
		lines.append(main.tr("ESCAPE_STAYED") % ", ".join(stayed))
	if "NPC_STRNAD" in saved():
		lines.append("ESCAPE_STRNAD")
	lines.append_array(Quests.talk(QUEST, "NPC_PRIEST"))  # odměna a odevzdání úkolu
	main.notice(lines)
	await main.dialog.finished
	await main._settle()
	main.player.busy = true
	main.ending.open(main.ending.PAGES_2, false)
	await main.ending.closed
	main.map_music()
	main.player.busy = false
