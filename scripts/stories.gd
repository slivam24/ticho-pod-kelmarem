## Příběhové úkoly vesničanů (kapitola 2, uživatel 26. 12. 2026, docs: pribeh-kapitola-2, Vyptávání a čtyři úkoly):
## vyptávání (Kdo bere lampy, Čísla, která nesedí), noční svíce v lese a klepání ve skále. Čísla rozhodl Claude.

const ASK_MIN := 10  ## první otázka
const FAIL_MIN := 20  ## nepovedená zkouška, u stejného člověka znovu až další den
const ENOUGH := 2  ## stop k vyslovení závěru, každá další +1 zkušenost
## Úkol -> koho se jde ptát a jak z něj dostat víc: [vlastnost, obtížnost]. Texty: PRE_KDO (zadarmo), PRE_KDO_VLASTNOST, zápis do záložky Úkoly navíc s _C.
const INQUIRIES := {
	"q_k2_lamps": {"pre": "K2L", "people": {"NPC_STONEMASON": [["mdr", 13]], "NPC_SMITH": [["int", 13]], "NPC_STRNAD": [["cha", 13]], "NPC_HERBALIST": [["mdr", 13]]}},
	"q_k2_ledger": {"pre": "K2N", "people": {"NPC_STRNAD": [["cha", 13], ["mdr", 13]], "LEDGER_NAME": [["int", 13]], "NPC_PRIEST": []}},
}
const CANDLE_OPEN := 1080  ## noční svíce se otevírají v 18:00
const CANDLE_MDR := 2  ## od této Moudrosti hrdina pozná, že poslední květ má nechat
const KNOCK_DC := 13


static func _key(id: String, who: String) -> String:
	return "%s_%s" % [INQUIRIES[id].pre, who.trim_prefix("NPC_").trim_suffix("_NAME")]


## Kdo ještě v úkolu nepromluvil (šipka sledovaného úkolu).
static func unasked(id: String) -> Array:
	return INQUIRIES[id].people.keys().filter(func(who): return not Quests.flag(id, "free_" + who)) if INQUIRIES.has(id) else []


## Má se hrdina téhle postavy ještě na něco zeptat? (vykřičník nad hlavou)
static func unasked_by(who: String) -> bool:
	return INQUIRIES.keys().any(func(id): return Quests.status(id) == "active" and who in unasked(id))


## Stopy do záložky Úkoly: od každého člověka ta podrobnější.
static func clues(id: String) -> PackedStringArray:
	var out := PackedStringArray()
	var f: Dictionary = Quests._flags(id)
	for who in INQUIRIES.get(id, {}).get("people", {}):
		if f.has("deep_" + who):
			out.append("%s_%s_C" % [_key(id, who), f["deep_" + who].to_upper()])
		elif f.has("free_" + who):
			out.append(_key(id, who) + "_C")
	return out


## Zkoušky, které jde dnes u člověka ještě udělat.
static func ways(id: String, who: String) -> Array:
	var f: Dictionary = Quests._flags(id)
	return [] if f.has("deep_" + who) or int(f.get("tried_" + who, -1)) == Day.day else INQUIRIES[id].people[who]


## Úkoly, na které se teď jde postavy zeptat.
static func topics(who: String) -> Array:
	return INQUIRIES.keys().filter(func(id): return Quests.status(id) == "active" and INQUIRIES[id].people.has(who) \
			and (not Quests.flag(id, "free_" + who) or not ways(id, who).is_empty()))


static func _found(id: String, flag: String, value) -> void:
	var f: Dictionary = Quests._flags(id)
	f[flag] = value
	f.xp_bonus = maxi(0, f.keys().filter(func(k): return k.begins_with("free_") or k.begins_with("deep_")).size() - ENOUGH)
	Quests.report("clue_" + id)
	Quests.changed.emit()


## Rozcestník rozhovoru: otázky k vyptávání a u obchodníků nabídka nebo odevzdání úkolu (jinak by se rovnou otevřel obchod).
## "" = pokračuje běžný rozhovor, "quest" = hráč chce mluvit o úkolu, "done" = vyřízeno.
static func talk(main: Node, npc: Npc) -> String:
	if Village.chapter != 2:
		return ""
	if npc.speaker == "KNOCK_NAME":
		await knock(main)
		return "done"
	var asks := topics(npc.speaker)
	var acts := []
	var labels := PackedStringArray()
	var own: String = Quests.pick(npc.quests, npc.speaker) if npc.shop else ""
	if own != "" and (Quests.status(own) == "new" or Quests.can_turn_in(own)):
		acts.append("quest")
		labels.append("ASK_QUEST")
	for id in asks:
		acts.append(id)
		labels.append(INQUIRIES[id].pre + "_TOPIC")
	if acts.is_empty():
		return ""
	labels.append("ASK_OTHER")
	main.dialog.start(npc.speaker, npc.lines if npc.speaker == "LEDGER_NAME" else PackedStringArray(["ASK_HELLO"]), labels)
	var i: int = await main.dialog.chosen
	if i < acts.size() and acts[i] != "quest":
		await _ask(main, npc.speaker, acts[i])
		return "done"
	await main._settle()
	main.player.busy = true
	return "quest" if i < acts.size() else ""


static func _ask(main: Node, who: String, id: String) -> void:
	var line := "ASK_AGAIN"
	if not Quests.flag(id, "free_" + who):
		line = _key(id, who)
		Day.pass_time(ASK_MIN)
		_found(id, "free_" + who, true)
	var tries := ways(id, who)
	var labels := PackedStringArray(["ASK_LEAVE"] if not tries.is_empty() else [])  # první, ať omylem stisknutý Enter nic nestojí
	for w in tries:
		labels.append(Hero.check_label(main.tr("ASK_" + w[0].to_upper()), w[0], w[1]))
	main.dialog.start(who, PackedStringArray([line]), labels)
	if tries.is_empty():
		return
	var i: int = await main.dialog.chosen
	if i <= 0:
		return
	var way: Array = tries[i - 1]
	if Hero.roll_check(way[0], way[1], Quests.rng):
		_found(id, "deep_" + who, way[0])
		main.dialog.start(who, PackedStringArray(["%s_%s" % [_key(id, who), way[0].to_upper()]]))
	else:
		Quests._flags(id)["tried_" + who] = Day.day
		Day.pass_time(FAIL_MIN)
		main.dialog.start(who, PackedStringArray(["ASK_FAIL_LEDGER" if who == "LEDGER_NAME" else "ASK_FAIL_" + way[0].to_upper()]))


## Noční svíce: smí se teď utrhnout? Jinak řekne proč.
static func candle_ready(main: Node) -> bool:
	var why := "CANDLE_ENOUGH" if not Quests.wants("q_k2_candle") else ("CANDLE_CLOSED" if Day.clock < CANDLE_OPEN else "")
	if why != "":
		main.hud.show_message(main.tr(why))
	return why == ""


## Po utržení: u vzdáleného květu hrdina uvidí usychající stromy, po třetím Moudrost poradí poslední nechat.
static func candle_picked(main: Node, far: bool) -> void:
	var lines := PackedStringArray(["CANDLE_DRY"] if far else [])
	if Quests.is_complete("q_k2_candle") and Hero.mod("mdr") >= CANDLE_MDR:
		Quests._flags("q_k2_candle").merge({"xp_bonus": 2, "turn_in": ["K2C_TURN_IN_1", "K2C_TURN_IN_LEFT", "K2C_TURN_IN_2"]}, true)
		lines.append("CANDLE_LEFT")
	if not lines.is_empty():
		main.notice(lines)


## Skála za Hynkovou chatou: ducha jde uklidnit (Moudrost, nebo větev země bez hodu), jinak se brání.
static func knock(main: Node) -> void:
	if not Quests.wants("q_k2_knock"):
		main.dialog.start("KNOCK_NAME", PackedStringArray(["KNOCK_QUIET"]))
		return
	var acts := ["leave", "calm", "fight"]
	var labels := PackedStringArray(["KNOCK_LEAVE", Hero.check_label(main.tr("KNOCK_CALM"), "mdr", KNOCK_DC), "KNOCK_FIGHT"])
	if Hero.branches.has("earth"):
		acts[1] = "earth"
		labels[1] = "KNOCK_EARTH"
	main.dialog.start("KNOCK_NAME", PackedStringArray(["KNOCK_1", "KNOCK_2"]), labels)
	var act: String = acts[maxi(0, await main.dialog.chosen)]
	if act == "leave":
		return
	if act == "earth" or act == "calm" and Hero.roll_check("mdr", KNOCK_DC, Quests.rng):
		Quests.report("defeat_bound_spirit")
		Inventory.add("cut_stone", 2, true)
		main.dialog.start("KNOCK_NAME", PackedStringArray(["KNOCK_FREE_1", "KNOCK_FREE_2"]))
		return
	main.dialog.start("KNOCK_NAME", PackedStringArray(["KNOCK_ANGRY" if act == "calm" else "KNOCK_CUT"]))
	await main.dialog.finished
	await main._settle()
	await main.Fight.start_battle(main, "bound_spirit")
	if main.last_outcome == "won" and Quests.is_complete("q_k2_knock"):
		main.notice(PackedStringArray(["KNOCK_WON"]))
