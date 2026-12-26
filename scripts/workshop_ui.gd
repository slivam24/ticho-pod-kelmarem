extends CanvasLayer
## Dílna mistra Lubora Šika po pracovištích (docs: inventar-a-vyroba, Dílna a pracoviště): u zařízení jen jeho recepty,
## u pracovního stolu opravy na stole a tabule zakázek, u Lubora opravy za zlaťáky a lekce.

signal closed

const Help = preload("res://scripts/help.gd")

const LESSON_PRICE := 10
const LESSON_XP := 5

var station := "lubor"  ## "lubor", "bench" nebo pracoviště receptů (Craft.STATIONS)
var counts := {}  ## recept -> zvolená velikost dávky (←/→ na receptu)

signal crafted(item: String)  ## hotový krok výroby (šipka k dalšímu pracovišti)

@onready var title: Label = $Title
@onready var list: VBoxContainer = $Scroll/List
@onready var detail: Label = $Detail
@onready var item_name: Label = $Name


var result: ColorRect  ## okno výsledku po výrobě, opravě a rozebrání (docs: inventar-a-vyroba, Okno výsledku)
var result_title: Label
var result_text: Label
var _armed := ""  ## rozebrání s upozorněním: druhý Enter na stejném druhu ho provede


func _ready() -> void:
	add_to_group("modal")
	result = ColorRect.new()
	result.color = Color(0.13, 0.12, 0.16, 1)
	result.position = Vector2(20, 16)
	result.size = Vector2(280, 148)
	add_child(result)
	var frame := ReferenceRect.new()
	frame.border_color = Color(1, 0.85, 0.4)
	frame.editor_only = false
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	result.add_child(frame)
	result_title = _result_label(Vector2(6, 3), Vector2(268, 12), Color(1, 0.85, 0.4))
	result_text = _result_label(Vector2(6, 16), Vector2(268, 116), Color(0.85, 0.85, 0.85))
	result_text.add_theme_constant_override("line_spacing", -3)
	var close := _result_label(Vector2(6, 134), Vector2(268, 12), Color(0.6, 0.6, 0.6))
	close.text = "RES_CLOSE"
	result.hide()
	hide()


func _result_label(pos: Vector2, size: Vector2, color: Color) -> Label:
	var l := Label.new()
	l.position = pos
	l.size = size
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", 8)
	l.add_theme_color_override("font_color", color)
	result.add_child(l)
	return l


## Ukáže výsledek: plné okno (čeká na Enter), nebo při zkrácené volbě v Nastavení jen řádek v panelu vpravo.
func show_result(title_: String, lines: PackedStringArray, short: String) -> void:
	if not Sound.result_full:
		_say(short, Color(0.5, 1, 0.5))
		return
	_say(short, Color(0.5, 1, 0.5))
	result_title.text = title_
	result_text.text = "\n".join(lines)
	for n in [$Scroll, $Panel, $Name, $Detail]:  # okno stojí místo seznamu a popisu
		n.hide()
	result.show()
	get_viewport().gui_release_focus()


func close_result() -> void:
	result.hide()
	for n in [$Scroll, $Panel, $Name, $Detail]:
		n.show()
	var all := UiList.buttons(list)
	if not all.is_empty():
		all[clampi(_result_focus, 0, all.size() - 1)].grab_focus()


var _result_focus := 0


## Suroviny jako text: "3× Vyčiněná kůže, 1× Měděný drát" (prázdné = "nic").
static func items_text(items: Dictionary) -> String:
	var parts := PackedStringArray()
	for item in items:
		if items[item] > 0:
			parts.append("%d× %s" % [items[item], TranslationServer.translate(ItemData.ITEMS[item].name)])
	return ", ".join(parts) if parts else TranslationServer.translate("RES_NOTHING")


func open(station_ := "lubor") -> void:
	station = station_
	_armed = ""  # upozornění před rozebráním platí jen v téhle návštěvě
	show()
	_refresh()
	var all := UiList.buttons(list)
	if not all.is_empty():
		all[0].grab_focus()
	item_name.text = _station_name()
	detail.text = tr("STATION_%s_WELCOME" % station.to_upper())


## Jméno dovednosti pracoviště: Výroba v kapitole 1, podkategorie (Kování, Šití…) v kapitole 2.
func skill_name(id := "") -> String:
	var st: String = Craft.station(id) if id else station
	return tr("CRAFT_SUB_" + Craft.SUB[st].to_upper()) if not Hero.craft_sub.is_empty() and Craft.SUB.has(st) else tr("SKILL_CRAFT")


func _station_name() -> String:
	return tr("NPC_LUBOR") if station == "lubor" else tr("STATION_" + station.to_upper())


## Cena opravy: 1 zlaťák za chybějící bod, po V5 za 2 body, reputace u zaměstnanců mění cenu jako v obchodu.
func repair_cost(p: Dictionary) -> int:
	var missing: int = p.max - p.dur
	if p.max < 0 or missing <= 0:
		return 0
	var base := ceili(missing / 2.0) if Quests.status("q_v5") == "done" else missing
	return maxi(1, ceili(base * (1.0 - Shop.rep_factor(Reputation.staff))))


func repair(uid: int) -> bool:
	var p := Gear.piece(uid)
	var cost := repair_cost(p) if not p.is_empty() else 0
	if cost == 0 or Inventory.gold < cost:
		return false
	Inventory.gold -= cost
	Inventory.changed.emit()
	var before := [p.dur, p.max]
	Gear.repair(uid)  # oprava u Lubora vždy sníží maximum o 10 %
	Sound.sfx("coin")
	_keep_focus()
	_refresh()
	_repair_result(p, before, tr("RES_GOLD") % cost, tr("WORKSHOP_REPAIRED") % [tr(ItemData.ITEMS[p.id].name), cost])
	return true


## Okno po opravě: kus, odolnost před a po, nové maximum a co to stálo.
func _repair_result(p: Dictionary, before: Array, cost: String, short: String) -> void:
	show_result(tr("RES_TITLE_REPAIR"), PackedStringArray([
		"%s (%s)" % [tr(ItemData.ITEMS[p.id].name), tr(Gear.QUALITY[p.q - 1].name)],
		tr("RES_DUR") % [before[0], p.dur, p.max, before[1], p.max],
		tr("RES_USED") % cost]), short)


func _keep_focus() -> void:
	_result_focus = maxi(0, UiList.buttons(list).find(get_viewport().gui_get_focus_owner()))


## Nejvyšší úroveň Výroby, ke které Lubor učí (podle stopy V). 0 = lekce ještě nejsou.
func lesson_cap() -> int:
	if Quests.status("q_v1") != "done":
		return 0
	if Quests.status("q_v4") == "done":
		return 7
	return 5 if Quests.status("q_v2") == "done" else 3


## Zkušenosti z lekce: základ a +1 za každý bod Inteligence (docs: Vlastnosti, Inteligence).
func lesson_xp() -> int:
	return LESSON_XP + maxi(0, Hero.mod("int"))


func lesson_missing() -> String:
	if lesson_cap() == 0:
		return "WORKSHOP_NO_LESSONS"
	if Day.lesson_done:
		return "WORKSHOP_LESSON_TODAY"
	if Hero.craft_level() >= lesson_cap():
		return "WORKSHOP_LESSON_CAP"
	if Inventory.gold < LESSON_PRICE:
		return "WORKSHOP_NO_GOLD"
	return ""


func lesson() -> bool:
	if lesson_missing() != "":
		return false
	Inventory.gold -= LESSON_PRICE
	Inventory.changed.emit()
	Day.lesson_done = true
	var up := Hero.add_craft_xp(lesson_xp())
	_refresh()
	detail.text = tr("WORKSHOP_LESSON_DONE") % lesson_xp() + ("\n" + tr("WORKSHOP_LEVEL") % Hero.craft_level() if up > 0 else "")
	return true


## ←/→ na receptu mění velikost dávky (docs: další plány 2.3). Přes _input, ať šipky nepřesunou fokus.
func _input(event: InputEvent) -> void:
	if not visible or get_node("../CraftGame").visible or result.visible:
		return
	var step := -1 if event.is_action_pressed("ui_left") else (1 if event.is_action_pressed("ui_right") else 0)
	var b := get_viewport().gui_get_focus_owner()
	if step == 0 or b == null or not (b.has_meta("recipe") or b.has_meta("salvage")):
		return
	get_viewport().set_input_as_handled()
	if b.has_meta("salvage"):
		var sid: String = b.get_meta("salvage")
		counts["salvage:" + sid] = clampi(salvage_batch(sid) + step, 1, maxi(1, Craft.salvage_max(sid)))
		_armed = ""
		_refresh()
		return
	var id: String = b.get_meta("recipe")
	counts[id] = clampi(batch(id) + step, 1, Craft.batch_max(id))
	_refresh()


## Zvolená dávka receptu: zpracování výchozí plná, hotové kusy po jednom.
func batch(id: String) -> int:
	return clampi(counts.get(id, Craft.batch_max(id) if Craft.is_process(id) else 1), 1, Craft.batch_max(id))


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if result.visible:
		if event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			close_result()
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		hide()
		closed.emit()


func _refresh() -> void:
	var index := UiList.buttons(list).find(get_viewport().gui_get_focus_owner())
	var scroll_value: int = $Scroll.scroll_vertical
	var sub: String = Craft.SUB.get(station, "") if not Hero.craft_sub.is_empty() else ""  # kapitola 2: úroveň podkategorie pracoviště
	title.text = tr("WORKSHOP_TITLE") % [_station_name(), Inventory.gold, skill_name(), Hero.sub_level(sub) if sub else Hero.craft_level(), Hero.craft_sub.get(sub, 0) if sub else Hero.craft_xp]
	UiList.clear(list)
	match station:
		"lubor":
			_gold_repairs()
			_lesson()
		"bench":
			_table_repairs()
			_orders()
			_recipes()  # Truhlařství (kapitola 2, s lekcí a sadou)
		_:
			_perk_choice()
			_recipes()
			_salvage_list()
	if not UiList.keep($Scroll, list, index, scroll_value):
		detail.text = tr("STATION_%s_NOTHING" % station.to_upper())


## Lubor: oprava za zlaťáky.
func _gold_repairs() -> void:
	var repairs := Gear.owned.filter(func(p): return repair_cost(p) > 0 and not (p.id == "cloth_cap" and Quests.status("q_v3") == "active"))  # čapku z V3 musí hráč opravit sám u stolu
	if not repairs.is_empty():
		UiList.header(list, tr("WORKSHOP_H_REPAIR"))
	for p in repairs:
		_add(tr("WORKSHOP_REPAIR") % [tr(ItemData.ITEMS[p.id].name), p.dur, p.max, repair_cost(p)], repair.bind(p.uid), tr("WORKSHOP_REPAIR_DESC"), p.id, false, _piece_title(p))


## Pracovní stůl: oprava vlastní rukou se surovinou.
func _table_repairs() -> void:
	var table := Gear.owned.filter(func(p): return not Craft.repair_info(p.id).is_empty() and p.max > 0 and p.dur < p.max and Inventory.count(Craft.repair_info(p.id)[0]) > 0)
	if not table.is_empty():
		UiList.header(list, tr("WORKSHOP_H_TABLE"))
	for p in table:
		_add(tr("CRAFT_REPAIR") % [tr(ItemData.ITEMS[p.id].name), p.dur, p.max], table_repair.bind(p.uid), tr("CRAFT_REPAIR_DESC") % tr(ItemData.ITEMS[Craft.repair_info(p.id)[0]].name), p.id, false, _piece_title(p))


## Nadpis popisu u opravy: jen kus a odolnost (celý text tlačítka se do jednoho řádku nevejde).
func _piece_title(p: Dictionary) -> String:
	return "%s (%d/%d)" % [tr(ItemData.ITEMS[p.id].name), p.dur, p.max]


## Pracovní stůl: tabule zakázek. Hotovou zakázku jde odevzdat rovnou tady.
func _orders() -> void:
	if Orders.active.is_empty():
		return
	UiList.header(list, tr("STATION_H_ORDERS"))
	for id in Orders.active:
		var o: Dictionary = Orders.ORDERS[id]
		var fits: bool = not Orders._pick(id).is_empty()
		var info: String = tr("STATION_ORDER_DESC") % [tr(o.giver), tr(Gear.QUALITY[o.min - 1].name), Orders.active[id], Orders.reward(id, [])]
		_add(tr("STATION_ORDER") % Orders.order_text(id), deliver_order.bind(id), info + ("" if fits else "
" + tr("STATION_ORDER_MISSING")), o["items"].keys()[0], not fits)


func deliver_order(id: String) -> bool:
	var text := Orders.order_text(id)
	var gold := Orders.deliver(id)
	if gold < 0:
		_say(tr("STATION_ORDER_MISSING"), Color(1, 0.45, 0.4))
		return false
	Sound.sfx("coin")
	Day.changed.emit()
	_refresh()
	_say(tr("ORDER_DELIVERED") % [text, gold], Color(0.5, 1, 0.5))
	return true


## Strom voleb Výroby (kapitola 2): na dosažené úrovni 3, 5, 7 a 9 nabídne obě schopnosti, volba platí napořád.
func _perk_choice() -> void:
	var lvl := Hero.pending_perk()
	if lvl == 0:
		return
	UiList.header(list, tr("PERK_H") % lvl)
	for id in Hero.PERKS[lvl]:
		_add(tr("PERK_" + id.to_upper()), pick_perk.bind(id), tr("PERK_" + id.to_upper() + "_DESC") + "\n" + tr("PERK_FOREVER"), "")


func pick_perk(id: String) -> void:
	if Hero.pick_perk(id):
		Sound.sfx("level_up")
		_refresh()
		_say(tr("PERK_PICKED") % tr("PERK_" + id.to_upper()), Color(0.5, 1, 0.5))


## Recepty tohoto pracoviště, seskupené podle toho, co vyrobí.
func _recipes() -> void:
	var recipes := Craft.RECIPES.keys().filter(func(id): return Craft.listed(id) and Craft.made_at(id, station))
	var last := ""
	for g in ItemData.GROUPS:
		for id in recipes.filter(func(r): return ItemData.group(_output(r)) == g):
			if g != last:
				last = g
				UiList.header(list, tr("WORKSHOP_H_MAKE") % tr("GROUP_" + g.to_upper()))
			var r: Dictionary = Craft.RECIPES[id]
			var n := batch(id)
			var ins := []
			var real := Craft.inputs(id)
			for item in real:  # suroviny na celou dávku
				ins.append("%d× %s (%d)" % [real[item] * n, tr("ANY_STEAK") if item.begins_with("rat_steak") and r["in"].has("rat_steak") else tr(ItemData.ITEMS[item].name), Craft.have("rat_steak" if item.begins_with("rat_steak") and r["in"].has("rat_steak") else item)])
			var nm: String = tr(ItemData.ITEMS[r.piece].name) if r.has("piece") else tr(id.to_upper() + "_NAME")
			var info: String = _purpose(id) + tr("CRAFT_NEEDS") % ", ".join(ins) + "\n" + (tr(Craft.missing(id)) if Craft.missing(id) != "" else _batch_text(id, n)) + _how_text(id)
			var b := _add(nm + (" ×%d" % n if n > 1 else ""), craft.bind(id), info, _output(id), Craft.missing(id) != "")
			b.set_meta("recipe", id)
			for rein in Craft.reins(id):  # druhý slot materiálu: varianta s výztuží (kapitola 2)
				var fx := PackedStringArray()
				for key in Gear.REIN[rein]:
					if key == "points":
						for s in Gear.REIN[rein].points:
							fx.append(tr("GEAR_POINT") % [tr("STAT_" + s.to_upper()), Gear.REIN[rein].points[s]])
					else:
						fx.append(tr("GEAR_" + key.to_upper()) % Gear.REIN[rein][key])
				var why := Craft.missing(id, 1, rein)
				var rinfo: String = _purpose(id) + tr("CRAFT_NEEDS") % (", ".join(ins) + ", 1× %s (%d)" % [tr(ItemData.ITEMS[rein].name), Craft.have(rein)]) + "\n" + tr("CRAFT_REIN_FX") % ", ".join(fx) + "\n" + (tr(why) if why != "" else _batch_text(id, n)) + _how_text(id)
				var rb := _add(tr("CRAFT_REIN") % [nm, tr(ItemData.ITEMS[rein].name)] + (" ×%d" % n if n > 1 else ""), craft.bind(id, rein), rinfo, _output(id), why != "")
				rb.set_meta("recipe", id)


func _lesson() -> void:
	if lesson_cap() > 0:
		UiList.header(list, tr("WORKSHOP_H_LESSON"))
		_add(tr("WORKSHOP_LESSON") % [LESSON_PRICE, lesson_xp()], lesson, tr(lesson_missing()) if lesson_missing() != "" else tr("WORKSHOP_LESSON_DESC") % lesson_cap(), "")


## K čemu výrobek je a co umí (stejná forma jako v inventáři, kus v kvalitě Normální). Nábytek má vlastní text v názvu.
func _purpose(id: String) -> String:
	var r: Dictionary = Craft.RECIPES[id]
	if r.has("furniture"):
		return ""
	var out: String = "rat_steak_4" if r.has("food") and not r.has("food_out") else _output(id)
	var lines := PackedStringArray([tr(ItemData.ITEMS[out].desc)])
	for f in Help.effects(out):
		lines.append(Help.BULLET + f)
	return "\n".join(lines) + "\n"


## Jak přesnost minihry ovlivní výsledek, šance bonusů a obtížnost nad úrovní (uživatel 20. 12. 2026: hráč musí vědět, co šance znamená).
func _how_text(id: String) -> String:
	var r: Dictionary = Craft.RECIPES[id]
	var g := Craft.gap(id)
	var shift := Craft.gap_step() * g  # recept nad úrovní posune prahy kvality
	var lines := PackedStringArray()
	if r.has("piece") or (r.has("food") and not r.has("food_out")):
		lines.append(tr("CRAFT_TIERS"))
		var base: int = ItemData.ITEMS[r.piece].get("dur", -1) if r.has("piece") else 0
		for t in [[80, 4], [55, 3], [30, 2], [0, 1]]:
			var from: float = t[0] + shift
			if from > 100.0:
				continue
			var what: String = tr(Gear.QUALITY[t[1] - 1].name)
			if r.has("food"):
				var e: int = ItemData.ITEMS["rat_steak_%d" % t[1]].energy
				what += ", " + (tr("CRAFT_TIER_EAT_PLUS") % e if e > 0 else (tr("CRAFT_TIER_EAT_MINUS") % -e if e < 0 else tr("CRAFT_TIER_EAT_ZERO")))
			elif base > 0:
				what += ", " + tr("CRAFT_TIER_DUR") % maxi(1, roundi(base * Gear.QUALITY[t[1] - 1].dur / 100.0))
			lines.append(Help.BULLET + (tr("CRAFT_TIER_FROM") % roundi(from) if t[0] > 0 else tr("CRAFT_TIER_LESS")) + ": " + what)
	elif Craft.is_process(id):
		lines.append(tr("CRAFT_PROCESS_ACC") % roundi(Craft.FULL_BATCH * 100))
	for b in Craft.bonuses(id):
		if b[1] > 0.0:
			lines.append(Help.BULLET + (tr(b[0] + "_FX") % [roundi(b[1] * 100), roundi(Craft.master_acc() * 100)] if b[0] == "CRAFT_BONUS_MASTER" else tr(b[0] + "_FX") % roundi(b[1] * 100)))
	if g > 0:
		lines.append(tr("CRAFT_GAP") % [g, roundi(shift)] + (" " + tr("CRAFT_GAP_RUIN") if g >= Craft.gap_ruin() else ""))
	return "\n" + "\n".join(lines)


## Náhled dávky: "Dávka 2 z 3 (šipky): 2× Kůže, 1 energie".
func _batch_text(id: String, n: int) -> String:
	var r: Dictionary = Craft.RECIPES[id]
	var out: String = _output(id)
	var made: int = n * (r.out[out] if r.has("out") else 1)
	return tr("CRAFT_BATCH") % [n, Craft.batch_max(id), made, tr(ItemData.ITEMS[out].name)]


## Předmět, který recept vyrobí (kus vybavení nebo první výstup).
func _output(id: String) -> String:
	var r: Dictionary = Craft.RECIPES[id]
	return r.piece if r.has("piece") else (r.out.keys()[0] if r.has("out") else r.icon)


## lacking = chybí suroviny nebo úroveň: tlačítko je ztlumené, Enter řekne proč.
func _add(text: String, callback: Callable, info: String, id: String, lacking := false, title := "") -> Button:
	var b := UiList.button(list, text, ItemData.icon(id) if id else null, callback, func():
		item_name.text = title if title else text
		detail.text = info
		detail.remove_theme_color_override("font_color"))
	if lacking:
		b.add_theme_color_override("font_color", Color(0.55, 0.55, 0.6))
		b.add_theme_color_override("font_focus_color", Color(0.75, 0.75, 0.8))
	return b


func _say(text: String, color: Color) -> void:
	detail.text = text
	detail.add_theme_color_override("font_color", color)


## Krok výroby: minihra, pak výsledek. Esc v minihře krok zruší bez ztráty.
func craft(id: String, rein := "") -> void:
	var n := batch(id)
	var why := Craft.missing(id, n, rein)
	if why != "":
		_say(tr(why), Color(1, 0.45, 0.4))
		return
	var r: Dictionary = Craft.RECIPES[id]
	var out: String = _output(id)
	var ins := Craft.inputs(id, rein)
	for item in ins:
		ins[item] *= n
	var acc: float = await get_node("../CraftGame").play(Craft.game_of(id), Hero.craft_level(), Craft.narrow_for(id, n), ins, out, r.get("out", {}).get(out, 1) * n)
	if acc < 0.0:
		return
	finish_craft(id, acc, n, rein)


func finish_craft(id: String, acc: float, n := 1, rein := "") -> void:
	_keep_focus()
	var res := Craft.finish(id, acc, n, rein)
	counts.erase(id)  # další dávka zase podle surovin
	_refresh()
	if res.is_empty():
		return
	if res.get("ruined"):
		var why := tr("CRAFT_RUINED") % skill_name(id)
		show_result(tr("RES_TITLE_RUINED"), PackedStringArray([why, tr("RES_ACC") % roundi(acc * 100.0), tr("RES_USED") % (items_text(res.used) + ", " + tr("RES_ENERGY") % res.energy)]), why)
		return
	var r: Dictionary = Craft.RECIPES[id]
	var amount: int = res.count * r.get("out", {}).get(res.item, 1)
	var name: String = tr(ItemData.ITEMS[res.item].name)
	var pct := roundi(acc * 100.0)
	var short := PackedStringArray([tr("CRAFT_DONE") % [amount, name, tr(Gear.QUALITY[res.quality - 1].name), skill_name(id), res.xp]])
	if res.count < n:
		short.append(tr("CRAFT_BATCH_PART") % [res.count, n])
	short.append_array(res.bonus)
	var lines := PackedStringArray(["%d× %s" % [amount, name]])
	if Craft.is_process(id):
		lines.append(tr("RES_PART") % [res.count, n, pct] if res.count < n else tr("RES_ACC") % pct)
	else:
		lines.append(tr("RES_QUALITY") % [tr(Gear.QUALITY[res.quality - 1].name), pct])
	if not res.pieces.is_empty():
		var p := Gear.piece(res.pieces[0])
		lines.append(tr("RES_STATS") % [", ".join(Help.effects(p.id, p)), p.dur, p.max])
	elif ItemData.ITEMS[res.item].kind in ["food", "consumable"]:
		lines.append(", ".join(Help.effects(res.item)))
	lines.append(tr("RES_USED") % (items_text(res.used) + ", " + tr("RES_ENERGY") % res.energy))
	lines.append_array(res.bonus)
	lines.append(tr("RES_XP") % [skill_name(id), res.xp] + (" " + tr("RES_LEVEL") % res.level if res.level > 0 else ""))
	crafted.emit(res.item)
	show_result(tr("RES_TITLE_CRAFT"), lines, "\n".join(short))


func table_repair(uid: int) -> void:
	var p := Gear.piece(uid)
	if p.is_empty() or not Craft.repair_info(p.id).size() == 2:
		return
	var acc: float = await get_node("../CraftGame").play(Craft.repair_info(p.id)[1], Hero.craft_level(), 1.0, {Craft.repair_info(p.id)[0]: 1}, p.id)
	if acc < 0.0:
		return
	var before := [p.dur, p.max]
	var mat: String = Craft.repair_info(p.id)[0]
	_keep_focus()
	if Craft.repair(uid, acc):
		_refresh()
		_repair_result(p, before, "1× %s, %s, %s" % [tr(ItemData.ITEMS[mat].name), tr("RES_ENERGY") % Craft.ENERGY, tr("RES_ACC") % roundi(acc * 100.0)],
				tr("CRAFT_REPAIRED") % [tr(ItemData.ITEMS[p.id].name), p.dur, p.max])


## Rozebírání u pracoviště (docs: inventar-a-vyroba, Rozebírání): druhy z batohu, ←/→ dávka, nejhorší kusy první.
func _salvage_list() -> void:
	var ids := []
	for p in Gear.bag():
		if not p.id in ids and Craft.can_salvage(p.id) and station in Craft.salvage_stations(p.id):
			ids.append(p.id)
	if ids.is_empty():
		return
	UiList.header(list, tr("SALVAGE_H"))
	for id in ItemData.by_group(ids):
		var n := salvage_batch(id)
		var why := Craft.salvage_missing(id, n)
		var ps := Craft.salvage_pieces(id).slice(0, n)
		var got := {}
		var price := 0
		var pieces := PackedStringArray()
		for p in ps:
			var y := Craft.salvage_yield(p)
			for item in y:
				got[item] = got.get(item, 0) + y[item]
			price += Shop.piece_price(p, Reputation.staff, Hero.mod("cha"))
			pieces.append(_piece_state(p))
		var lines := PackedStringArray([tr("SALVAGE_INFO") % [items_text(got), price] if not got.is_empty() else tr("SALVAGE_ZERO"),
				tr("SALVAGE_PIECES") % ", ".join(pieces), tr(why) if why != "" else tr("SALVAGE_COST") % [n, Craft.salvage_max(id)]])
		var b := _add(tr("SALVAGE_BTN") % (tr(ItemData.ITEMS[id].name) + (" ×%d" % n if n > 1 else "")), salvage.bind(id), "\n".join(lines), id, why != "")
		b.set_meta("salvage", id)


func salvage_batch(id: String) -> int:
	return clampi(counts.get("salvage:" + id, 1), 1, maxi(1, Craft.salvage_max(id)))


func _piece_state(p: Dictionary) -> String:
	return "%s %s" % [tr(Gear.QUALITY[p.q - 1].name), "%d/%d" % [p.dur, p.max] if p.max >= 0 else "∞"]


## Proč se ptát dvakrát: dobrý kus, kus pro zakázku nebo šamanský plášť.
func _salvage_warning(id: String, n: int) -> String:
	var why := PackedStringArray()
	if Craft.salvage_pieces(id).slice(0, n).any(func(p): return p.q > Gear.NORMAL):
		why.append(tr("SALVAGE_WARN_GOOD"))
	if Orders.active.keys().any(func(o): return Orders.ORDERS[o]["items"].has(id)):
		why.append(tr("SALVAGE_WARN_ORDER"))
	if id == "shaman_cloak":
		why.append(tr("SALVAGE_WARN_CLOAK"))
	return ", ".join(why)


func salvage(id: String) -> void:
	var n := salvage_batch(id)
	var why := Craft.salvage_missing(id, n)
	if why != "":
		_say(tr(why), Color(1, 0.45, 0.4))
		return
	var warn := _salvage_warning(id, n)
	if warn != "" and _armed != id:
		_armed = id
		_say(tr("SALVAGE_WARN") % warn, Color(1, 0.45, 0.4))
		return
	_armed = ""
	_keep_focus()
	var res := Craft.salvage(id, n)
	counts.erase("salvage:" + id)
	_refresh()
	if res.is_empty():
		return
	var lost := {}
	for item in res.put:
		lost[item] = res.put[item] - res.got.get(item, 0)
	var name: String = tr(ItemData.ITEMS[id].name)
	show_result(tr("RES_TITLE_SALVAGE"), PackedStringArray([
		"%d× %s (%s)" % [res.pieces.size(), name, ", ".join(res.pieces.map(_piece_state))],
		tr("RES_PUT") % items_text(res.put),
		tr("RES_GOT") % items_text(res.got) + ("" if not res.got.is_empty() else " " + tr("SALVAGE_ZERO")),
		tr("RES_LOST") % items_text(lost),
		tr("RES_USED") % tr("RES_ENERGY") % res.energy]),
		tr("SALVAGE_DONE") % [res.pieces.size(), name, items_text(res.got)])
