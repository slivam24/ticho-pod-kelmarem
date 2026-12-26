## Statek (kapitola 2, K2-M6): hospodář Bohuslav Klas. Pomoc na poli jednou denně, prodej (hadry, kůže, jídlo,
## ceny podle zemědělců), úkoly Krysy v sýpce a Plot. Čísla rozhodl Claude, ladí se hraním.

const WORK_ENERGY := 3  ## pomoc na poli: 3 energie (čas podle Day.WORK_MIN)
const WORK_GOLD := 5
const WORK_REP := 1


static func can_work() -> bool:
	return Village.farm_day != Day.day and Hero.c.energy > WORK_ENERGY


## Pomoc na poli: energie a čas za pár zlaťáků a zemědělce +1. Vrátí řádky.
static func work() -> PackedStringArray:
	Village.farm_day = Day.day
	Hero.c.energy -= WORK_ENERGY
	Day.work(WORK_ENERGY)
	Inventory.gold += WORK_GOLD
	Inventory.changed.emit()
	return PackedStringArray([TranslationServer.translate("FARMER_WORKED") % WORK_GOLD, TranslationServer.translate("REWARD_REP_FARMERS") % Reputation.add("farmers", WORK_REP)])


## Rozhovor s hospodářem: práce, obchod, nebo úkoly (vrátí false, rozhovor pokračuje úkolem v talk_to).
static func talk(main: Node, npc: Npc) -> bool:
	var keys := PackedStringArray()
	var acts := []
	if can_work():
		keys.append(main.tr("FARMER_CHOICE_WORK") % [WORK_ENERGY, WORK_GOLD])
		acts.append("work")
	keys.append("FARMER_CHOICE_SHOP")
	acts.append("shop")
	keys.append("FARMER_CHOICE_TALK")
	acts.append("talk")
	main.dialog.start(npc.speaker, PackedStringArray(["FARMER_HELLO"]), keys)
	var act: String = acts[await main.dialog.chosen]
	match act:
		"work":
			main.dialog.start(npc.speaker, work())
			return true
		"shop":
			await main._settle()
			main.player.busy = true
			main.shop_ui.open(npc.speaker)
			await main.shop_ui.closed
			main.player.busy = false
			return true
	await main._settle()
	main.player.busy = true
	return false
