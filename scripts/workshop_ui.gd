extends CanvasLayer
## Dílna mistra Lubora Šika po pracovištích (docs: inventar-a-vyroba, Dílna a pracoviště): u zařízení jen jeho recepty,
## u pracovního stolu opravy na stole a tabule zakázek, u Lubora opravy za zlaťáky a lekce.

signal closed

const LESSON_PRICE := 10
const LESSON_XP := 5

var station := "lubor"  ## "lubor", "bench" nebo pracoviště receptů (Craft.STATIONS)
var counts := {}  ## recept -> zvolená velikost dávky (←/→ na receptu)

signal crafted(item: String)  ## hotový krok výroby (šipka k dalšímu pracovišti)

@onready var title: Label = $Title
@onready var list: VBoxContainer = $Scroll/List
@onready var detail: Label = $Detail
@onready var item_name: Label = $Name


func _ready() -> void:
	add_to_group("modal")
	hide()


func open(station_ := "lubor") -> void:
	station = station_
	show()
	_refresh()
	var all := UiList.buttons(list)
	if not all.is_empty():
		all[0].grab_focus()
	item_name.text = _station_name()
	detail.text = tr("STATION_%s_WELCOME" % station.to_upper())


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
	Gear.repair(uid)  # oprava u Lubora vždy sníží maximum o 10 %
	Sound.sfx("coin")
	_refresh()
	_say(tr("WORKSHOP_REPAIRED") % [tr(ItemData.ITEMS[p.id].name), cost], Color(0.5, 1, 0.5))
	return true


## Nejvyšší úroveň Výroby, ke které Lubor učí (podle stopy V). 0 = lekce ještě nejsou.
func lesson_cap() -> int:
	if Quests.status("q_v1") != "done":
		return 0
	if Quests.status("q_v4") == "done":
		return 7
	return 5 if Quests.status("q_v2") == "done" else 3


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
	var up := Hero.add_craft_xp(LESSON_XP)
	_refresh()
	detail.text = tr("WORKSHOP_LESSON_DONE") % LESSON_XP + ("\n" + tr("WORKSHOP_LEVEL") % Hero.craft_level() if up > 0 else "")
	return true


## ←/→ na receptu mění velikost dávky (docs: další plány 2.3). Přes _input, ať šipky nepřesunou fokus.
func _input(event: InputEvent) -> void:
	if not visible or get_node("../CraftGame").visible:
		return
	var step := -1 if event.is_action_pressed("ui_left") else (1 if event.is_action_pressed("ui_right") else 0)
	var b := get_viewport().gui_get_focus_owner()
	if step == 0 or b == null or not b.has_meta("recipe"):
		return
	get_viewport().set_input_as_handled()
	var id: String = b.get_meta("recipe")
	counts[id] = clampi(batch(id) + step, 1, Craft.batch_max(id))
	_refresh()


## Zvolená dávka receptu: zpracování výchozí plná, hotové kusy po jednom.
func batch(id: String) -> int:
	return clampi(counts.get(id, Craft.batch_max(id) if Craft.is_process(id) else 1), 1, Craft.batch_max(id))


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		hide()
		closed.emit()


func _refresh() -> void:
	var index := UiList.buttons(list).find(get_viewport().gui_get_focus_owner())
	var scroll_value: int = $Scroll.scroll_vertical
	title.text = tr("WORKSHOP_TITLE") % [_station_name(), Inventory.gold, Hero.craft_level(), Hero.craft_xp]
	UiList.clear(list)
	match station:
		"lubor":
			_gold_repairs()
			_lesson()
		"bench":
			_table_repairs()
			_orders()
		_:
			_recipes()
	if not UiList.keep($Scroll, list, index, scroll_value):
		detail.text = tr("STATION_%s_NOTHING" % station.to_upper())


## Lubor: oprava za zlaťáky.
func _gold_repairs() -> void:
	var repairs := Gear.owned.filter(func(p): return repair_cost(p) > 0)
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


## Recepty tohoto pracoviště, seskupené podle toho, co vyrobí.
func _recipes() -> void:
	var recipes := Craft.RECIPES.keys().filter(func(id): return Hero.craft_level() >= Craft.RECIPES[id].level and Craft.station(id) == station)
	var last := ""
	for g in ItemData.GROUPS:
		for id in recipes.filter(func(r): return ItemData.group(_output(r)) == g):
			if g != last:
				last = g
				UiList.header(list, tr("WORKSHOP_H_MAKE") % tr("GROUP_" + g.to_upper()))
			var r: Dictionary = Craft.RECIPES[id]
			var n := batch(id)
			var ins := []
			for item in r["in"]:  # suroviny na celou dávku
				ins.append("%d× %s (%d)" % [r["in"][item] * n, tr(ItemData.ITEMS[item].name), Inventory.count(item)])
			var nm: String = tr(ItemData.ITEMS[r.piece].name) if r.has("piece") else tr(id.to_upper() + "_NAME")
			var info: String = tr("CRAFT_NEEDS") % ", ".join(ins) + "
" + (tr(Craft.missing(id)) if Craft.missing(id) != "" else _batch_text(id, n))
			var b := _add(nm + (" ×%d" % n if n > 1 else ""), craft.bind(id), info, _output(id), Craft.missing(id) != "")
			b.set_meta("recipe", id)


func _lesson() -> void:
	if lesson_cap() > 0:
		UiList.header(list, tr("WORKSHOP_H_LESSON"))
		_add(tr("WORKSHOP_LESSON") % [LESSON_PRICE, LESSON_XP], lesson, tr(lesson_missing()) if lesson_missing() != "" else tr("WORKSHOP_LESSON_DESC") % lesson_cap(), "")


## Náhled dávky a šance bonusů: "Dávka 2 z 3 (←/→): 2× Kůže, 1 energie".
func _batch_text(id: String, n: int) -> String:
	var r: Dictionary = Craft.RECIPES[id]
	var out: String = _output(id)
	var made: int = n * (r.out[out] if r.has("out") else 1)
	var lines := PackedStringArray([tr("CRAFT_BATCH") % [n, Craft.batch_max(id), made, tr(ItemData.ITEMS[out].name)]])
	var parts := PackedStringArray()
	for b in Craft.bonuses(id):
		if b[1] > 0.0:
			parts.append("%s %d %%" % [tr(b[0]), roundi(b[1] * 100)])
	if not parts.is_empty():
		lines.append(", ".join(parts))
	return "
".join(lines)


## Předmět, který recept vyrobí (kus vybavení nebo první výstup).
func _output(id: String) -> String:
	var r: Dictionary = Craft.RECIPES[id]
	return r.piece if r.has("piece") else r.out.keys()[0]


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
func craft(id: String) -> void:
	var n := batch(id)
	var why := Craft.missing(id, n)
	if why != "":
		_say(tr(why), Color(1, 0.45, 0.4))
		return
	var r: Dictionary = Craft.RECIPES[id]
	var out: String = _output(id)
	var ins := {}
	for item in r.in:
		ins[item] = r.in[item] * n
	var acc: float = await get_node("../CraftGame").play(r.game, Hero.craft_level(), Craft.narrow_for(id, n), ins, out, r.get("out", {}).get(out, 1) * n)
	if acc < 0.0:
		return
	finish_craft(id, acc, n)


func finish_craft(id: String, acc: float, n := 1) -> void:
	var xp_before := Hero.craft_xp
	var res := Craft.finish(id, acc, n)
	counts.erase(id)  # další dávka zase podle surovin
	_refresh()
	if res.is_empty():
		return
	var lines := PackedStringArray([tr("CRAFT_DONE") % [res.count * Craft.RECIPES[id].get("out", {}).get(res.item, 1), tr(ItemData.ITEMS[res.item].name), tr(Gear.QUALITY[res.quality - 1].name), Hero.craft_xp - xp_before]])
	if res.count < n:
		lines.append(tr("CRAFT_BATCH_PART") % [res.count, n])
	for b in res.bonus:
		lines.append(tr(b))
	crafted.emit(res.item)
	_say("
".join(lines), Color(0.5, 1, 0.5))


func table_repair(uid: int) -> void:
	var p := Gear.piece(uid)
	if p.is_empty() or not Craft.repair_info(p.id).size() == 2:
		return
	var acc: float = await get_node("../CraftGame").play(Craft.repair_info(p.id)[1], Hero.craft_level(), 1.0, {Craft.repair_info(p.id)[0]: 1}, p.id)
	if acc < 0.0:
		return
	if Craft.repair(uid, acc):
		_refresh()
		_say(tr("CRAFT_REPAIRED") % [tr(ItemData.ITEMS[p.id].name), p.dur, p.max], Color(0.5, 1, 0.5))
