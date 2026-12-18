## Jídlo: jídelna v kapitole 1, hostinec v kapitole 2 (placené jídlo, drby u Strnada).

const RUMORS := 6  ## drby v hostinci RUMOR_1 až RUMOR_6
const MEAL_PRICE := 3  ## jídlo v hostinci (rozhodl Claude, zatím)


static func eat(main: Node) -> void:
	if Village.chapter == 2 and Day.can_eat():  # jídlo v hostinci se platí
		if Inventory.gold < MEAL_PRICE:
			main.hud.show_message(main.tr("INN_NO_GOLD") % MEAL_PRICE)
			return
		Inventory.gold -= MEAL_PRICE
		Inventory.changed.emit()
	var lines := Day.eat()
	main.hud.show_message("\n".join(lines) if lines else main.tr("DAY_NO_FOOD"))
	if lines:
		main.intro.on_ate()
