extends CanvasLayer
## Dílna mistra Lubora Šika: záložky Výroba (recepty, lekce) a Opravy (u Lubora za zlaťáky, na stole), přepíná Q / E (docs: inventar-a-vyroba, Dílna a mistr Lubor Šik).

signal closed

const LESSON_PRICE := 10
const LESSON_XP := 5

var tab := 0  ## 0 = Výroba, 1 = Opravy
var counts := {}  ## recept -> zvolená velikost dávky (←/→ na receptu)
var _bar: Control

@onready var title: Label = $Title
@onready var list: VBoxContainer = $Scroll/List
@onready var detail: Label = $Detail
@onready var item_name: Label = $Name


func _ready() -> void:
	add_to_group("modal")
	hide()


func open() -> void:
	tab = 0
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	show()
	_refresh()
	item_name.text = tr("NPC_LUBOR")
	detail.text = tr("WORKSHOP_WELCOME")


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
	if not visible or tab != 0 or get_node("../CraftGame").visible:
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
	if MenuTabs.direction(event) != 0:
		get_viewport().set_input_as_handled()
		tab = 1 - tab
		_refresh()
		var all := UiList.buttons(list)
		if not all.is_empty():
			all[0].grab_focus()
	elif event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		hide()
		closed.emit()


func _refresh() -> void:
	var index := UiList.buttons(list).find(get_viewport().gui_get_focus_owner())
	var scroll_value: int = $Scroll.scroll_vertical
	title.text = tr("WORKSHOP_TITLE") % [tr("NPC_LUBOR"), Inventory.gold, Hero.craft_level(), Hero.craft_xp]
	UiList.clear(list)
	if _bar:
		_bar.queue_free()
	_bar = MenuTabs.make(self, tab, ["WORKSHOP_TAB_MAKE", "WORKSHOP_TAB_REPAIR"])
	if tab == 1:
		_repairs()
	else:
		_recipes()
	if not UiList.keep($Scroll, list, index, scroll_value):
		detail.text = tr("WORKSHOP_NOTHING_REPAIR" if tab == 1 else "WORKSHOP_NOTHING")


## Záložka Opravy: u Lubora za zlaťáky a na stole se surovinou.
func _repairs() -> void:
	var repairs := Gear.owned.filter(func(p): return repair_cost(p) > 0)
	if not repairs.is_empty():
		UiList.header(list, tr("WORKSHOP_H_REPAIR"))
	for p in repairs:
		_add(tr("WORKSHOP_REPAIR") % [tr(ItemData.ITEMS[p.id].name), p.dur, p.max, repair_cost(p)], repair.bind(p.uid), tr("WORKSHOP_REPAIR_DESC"), p.id)
	var table := Gear.owned.filter(func(p): return not Craft.repair_info(p.id).is_empty() and p.max > 0 and p.dur < p.max and Inventory.count(Craft.repair_info(p.id)[0]) > 0)
	if not table.is_empty():
		UiList.header(list, tr("WORKSHOP_H_TABLE"))
	for p in table:
		_add(tr("CRAFT_REPAIR") % [tr(ItemData.ITEMS[p.id].name), p.dur, p.max], table_repair.bind(p.uid), tr("CRAFT_REPAIR_DESC") % tr(ItemData.ITEMS[Craft.repair_info(p.id)[0]].name), p.id)


## Záložka Výroba: recepty a lekce.
func _recipes() -> void:
	# recepty seskupené podle toho, co vyrobí (suroviny, jídlo, hadrové a kožené vybavení, prsteny)
	var recipes := Craft.RECIPES.keys().filter(func(id): return Hero.craft_level() >= Craft.RECIPES[id].level)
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
func _add(text: String, callback: Callable, info: String, id: String, lacking := false) -> Button:
	var b := UiList.button(list, text, ItemData.icon(id) if id else null, callback, func():
		item_name.text = text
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
