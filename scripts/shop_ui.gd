extends CanvasLayer

const Help = preload("res://scripts/help.gd")
## Obrazovka obchodu se záložkami Nákup a Prodej (Q / E), prodej po kusu nebo všech najednou. Odevzdání normy je nahoře v obou.
## Černý trh (black): jen výkup rudy za vyšší cenu, bez zboží a odevzdání normy.

signal closed

const GOOD := Color(0.5, 1, 0.5)
const BAD := Color(1, 0.45, 0.4)

var speaker := ""
var black := false
var tab := 0  ## 0 = Nákup, 1 = Prodej (černý trh jen prodej)
var _bar: Control

@onready var title: Label = $Title
@onready var list: VBoxContainer = $Scroll/List
@onready var detail: Label = $Detail
@onready var item_name: Label = $Name


func _ready() -> void:
	add_to_group("modal")
	hide()


func open(speaker_key: String, black_market := false) -> void:
	speaker = speaker_key
	black = black_market
	tab = 1 if black else 0
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	show()
	_refresh()
	item_name.text = tr(speaker)  # uvítání mluví obchodník, popis zboží přijde s pohybem po seznamu
	detail.text = tr("BLACK_WELCOME" if black else "SHOP_WELCOME")


func deliver() -> void:
	var ok := Day.deliver()
	_refresh()
	var lines := PackedStringArray([tr("NORM_DELIVERED") if ok else tr("NORM_MISSING") % (Day.norm - Inventory.count("ore"))])
	if ok and Day.day == 1 and Day.intro != 0:
		lines.append(tr("INTRO_G_DORGAN"))
	lines.append_array(Reputation.take_notes())
	detail.text = "\n".join(lines)


func buy(id: String) -> void:
	var price := Shop.buy_price(id, Reputation.shop_rep(speaker))
	var name := tr(ItemData.ITEMS[id].name)
	if Shop.buy(Inventory, id, Reputation.shop_rep(speaker), speaker):
		Sound.sfx("coin")
		Village.trade(price)
		_refresh()  # před hláškou: fokus tlačítka přepisuje popis
		_say(tr("SHOP_BOUGHT") % [name, Inventory.count(id), Inventory.gold], GOOD)
	elif Inventory.gold < price:
		_say(tr("SHOP_NO_GOLD") % [name, price, Inventory.gold], BAD)
	else:
		_say(tr("SHOP_BAG_FULL") % name, BAD)


func sell(id: String, amount: int) -> void:
	var price := _total(id, amount)
	var ok := Shop.sell(Inventory, id, amount, Reputation.shop_rep(speaker), Day.reserved(), _price(id) if black else 0, Hero.mod("cha"))
	_refresh()
	if ok:
		Sound.sfx("coin")
		Village.trade(price)
		_say(tr("SHOP_SOLD") % [tr(ItemData.ITEMS[id].name), amount, price], GOOD)


func _price(id: String) -> int:
	if black:
		return Shop.BLACK_ORE if id == "ore" else Shop.BLACK_BUY[id]
	return Shop.sell_price(id, Reputation.shop_rep(speaker))


func _total(id: String, amount: int) -> int:
	return Shop.sell_total(id, amount, Reputation.shop_rep(speaker), Hero.mod("cha"), _price(id) if black else 0)


## Kolik ocasů velkých krys ještě chybí do Hlášení o škůdcích (Pištík prodá jen tolik, docs: alternativa úkolu 7).
func tails_needed() -> int:
	if not Quests.wants("q_pests"):
		return 0
	return maxi(0, Quests.QUESTS.q_pests.count - Quests.state.q_pests.progress - Inventory.count("big_rat_tail"))


func buy_tail() -> void:
	if tails_needed() <= 0:
		return
	if Inventory.gold < Shop.BLACK_TAIL:
		_say(tr("SHOP_NO_GOLD") % [tr("IT_BIG_RAT_TAIL"), Shop.BLACK_TAIL, Inventory.gold], BAD)
		return
	if not Inventory.add("big_rat_tail"):  # plný batoh: peníze zůstanou, riziko nehrozí
		_say(tr("SHOP_BAG_FULL") % tr("IT_BIG_RAT_TAIL"), BAD)
		return
	Inventory.gold -= Shop.BLACK_TAIL
	Sound.sfx("coin")
	var caught := Reputation.rng.randf() < Shop.BLACK_TAIL_RISK
	if caught:
		Reputation.act("black_market_caught")
	_refresh()
	_say(tr("BLACK_TAIL_BOUGHT") % Inventory.count("big_rat_tail") + ("
" + tr("BLACK_TAIL_CAUGHT") if caught else ""), BAD if caught else GOOD)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	var dir := MenuTabs.direction(event)
	if dir != 0 and not black:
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


## Hláška o nákupu/prodeji barevně, další pohyb fokusem vrátí běžný popis.
func _say(text: String, color: Color) -> void:
	detail.text = text
	detail.add_theme_color_override("font_color", color)


func _refresh() -> void:
	var index := UiList.buttons(list).find(get_viewport().gui_get_focus_owner())
	var scroll_value: int = $Scroll.scroll_vertical
	title.text = tr("SHOP_TITLE") % [tr(speaker), Inventory.gold]
	UiList.clear(list)
	if _bar:
		_bar.queue_free()
		_bar = null
	if not black:
		_bar = MenuTabs.make(self, tab, ["SHOP_TAB_BUY", "SHOP_TAB_SELL"])
		if not Day.norm_done:
			UiList.header(list, tr("SHOP_H_NORM"))
			_add(tr("NORM_DELIVER") % [Day.norm, Inventory.count("ore")], deliver, "ore")
	if not black and tab == 0:
		var last := ""
		for id in ItemData.by_group(Shop.goods(speaker)):
			if ItemData.group(id) != last:
				last = ItemData.group(id)
				UiList.header(list, tr("SHOP_H_BUY") % tr("GROUP_" + last.to_upper()))
			_add(tr("SHOP_BUY") % [tr(ItemData.ITEMS[id].name), Shop.buy_price(id, Reputation.shop_rep(speaker))], buy.bind(id), id)
	if tab == 0:
		UiList.keep($Scroll, list, index, scroll_value)
		return
	# výkup: předměty a kusy vybavení dohromady, seskupené podle druhu
	if black and tails_needed() > 0:
		UiList.header(list, tr("BLACK_H_TAILS"))
		_add(tr("BLACK_TAIL") % Shop.BLACK_TAIL, buy_tail, "big_rat_tail")
	var offers := []
	for id in (["ore"] + Shop.BLACK_BUY.keys() if black else Inventory.items.keys()):
		var n := Shop.sellable(Inventory, id, Day.reserved())
		if n > 0:
			offers.append({"id": id, "n": n})
	if not black:
		for p in Gear.bag():
			if Shop.piece_price(p, Reputation.shop_rep(speaker), Hero.mod("cha")) > 0:
				offers.append({"id": p.id, "piece": p})
	var last_sell := ""
	for g in ItemData.GROUPS:
		for o in offers.filter(func(x): return ItemData.group(x.id) == g):
			if g != last_sell:
				last_sell = g
				UiList.header(list, tr("SHOP_H_SELL") % tr("GROUP_" + g.to_upper()))
			var nm := tr(ItemData.ITEMS[o.id].name)
			if o.has("piece"):
				var p: Dictionary = o.piece
				_add(tr("SHOP_SELL_PIECE") % [nm, tr(Gear.QUALITY[p.q - 1].name), p.dur, p.max, Shop.piece_price(p, Reputation.shop_rep(speaker), Hero.mod("cha"))], sell_piece.bind(p.uid), p.id)
			else:
				_add(tr("SHOP_SELL") % [nm, o.n, _price(o.id)], sell.bind(o.id, 1), o.id)
				if o.n > 1:
					_add(tr("SHOP_SELL_ALL") % [nm, _total(o.id, o.n)], sell.bind(o.id, o.n), o.id)
	if not UiList.keep($Scroll, list, index, scroll_value):
		detail.text = tr("BLACK_NOTHING" if black else "SHOP_NOTHING_SELL")


func _add(text: String, callback: Callable, id: String) -> void:
	UiList.button(list, text, ItemData.icon(id), callback, func():
		item_name.text = tr(ItemData.ITEMS[id].name)
		detail.text = Help.item_text(id)
		detail.remove_theme_color_override("font_color"))


func sell_piece(uid: int) -> void:
	var p: Dictionary = Gear.piece(uid)
	var price := Shop.piece_price(p, Reputation.shop_rep(speaker), Hero.mod("cha"))
	if Shop.sell_piece(Inventory, Gear, uid, Reputation.shop_rep(speaker), Hero.mod("cha")):
		Sound.sfx("coin")
		Village.trade(price)
		_refresh()
		_say(tr("SHOP_SOLD") % [tr(ItemData.ITEMS[p.id].name), 1, price], GOOD)
