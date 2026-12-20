## Kostel Svitu (kapitola 2, K2-M6, docs: další plány 10.5): kněžka Vlasta Svítková, přízeň Svitu, modlitba
## s požehnáním do rána, dar do pokladničky a léčení. Přízeň je vlastní osa (Reputation.favor), reputace u kněžky skupina vesnice.

const PRAY_MIN := 30  ## modlitba stojí 30 minut, energii ne
const GIFT := 5  ## dar do pokladničky (zlaťáky), jednou denně
const STRONG := 50  ## od této přízně je požehnání dvojnásobné
const HEAL_FAVOR := 20  ## od této přízně kněžka jednou denně zdarma doléčí
const KINDS := ["stat", "earth", "xp"]
## Temné předměty (K2-M7, docs: dalsi-plany 9.12): první očištění zdarma (příběh), další za CLEANSE_GOLD.
## Odevzdání Temného opálu +3 přízně za kus, nejvýš HANDIN_MAX denně. Požehnání kamene (naučí po očištění):
## 1 energie, až STONE_MAX opálů denně se změní na posvěcené.
const CLEANSE_GOLD := 10
const DARK_PICK := 2  ## sebrání Temného opálu: přízeň −2
const HANDIN_FAVOR := 3
const HANDIN_MAX := 3
const STONE_MAX := 3
const STONE_ENERGY := 1


static func cleanse_price() -> int:
	return 0 if Village.church.get("cleansed", 0) == 0 else CLEANSE_GOLD


## Očištění: zruší stav Kletba, prokleté kusy hrdiny už znovu neprokletí. První navíc vysvětlí přízeň a naučí Požehnání kamene.
static func cleanse() -> PackedStringArray:
	var first: bool = Village.church.get("cleansed", 0) == 0
	Inventory.gold -= cleanse_price()
	Inventory.changed.emit()
	Village.church.cleansed = Village.church.get("cleansed", 0) + 1
	Hero.cursed = false
	for p in Gear.owned:
		if ItemData.ITEMS[p.id].get("cursed", false):
			p.clean = true
	Hero._recompute()
	Gear.changed.emit()
	return PackedStringArray(["PRIEST_CLEANSE_1", "PRIEST_CLEANSE_2", "PRIEST_CLEANSE_3", "PRIEST_CLEANSE_4"] if first else ["PRIEST_CLEANSED"])


static func can_handin() -> bool:
	return Village.church.has("cleansed") and not done_today("handin") and Inventory.count("dark_opal") > 0


static func handin() -> PackedStringArray:
	var n := mini(HANDIN_MAX, Inventory.count("dark_opal"))
	Village.take("dark_opal", n)
	Village.church.handin = Day.day
	return PackedStringArray(["PRIEST_HANDIN", TranslationServer.translate("FAVOR_GAIN") % gain_favor(HANDIN_FAVOR * n)])


static func can_bless_stone() -> bool:
	return Village.church.has("cleansed") and not done_today("stone") and Inventory.count("dark_opal") > 0 and Hero.c.energy >= STONE_ENERGY


static func bless_stone() -> PackedStringArray:
	var n := mini(STONE_MAX, Inventory.count("dark_opal"))
	Village.take("dark_opal", n)
	Inventory.add("blessed_opal", n)
	Hero.c.energy -= STONE_ENERGY
	Day.work(STONE_ENERGY)
	Village.church.stone = Day.day
	return PackedStringArray([TranslationServer.translate("PRIEST_STONE") % n])


static func done_today(what: String) -> bool:
	return Village.church.get(what, -1) == Day.day


static func gain_favor(amount: int) -> int:
	var before := Reputation.favor
	Reputation.favor = clampi(Reputation.favor + amount, Reputation.MIN, Reputation.MAX)
	Reputation.changed.emit()
	return Reputation.favor - before


## Síla požehnání: 1, od přízně STRONG 2.
static func strength() -> int:
	return 2 if Reputation.favor >= STRONG else 1


static func can_heal() -> bool:
	return Reputation.favor >= HEAL_FAVOR and not done_today("heal") and Hero.c.hp < Hero.c.max_hp


## Modlitba: požehnání do rána ("earth", "xp" nebo vlastnost) a přízeň +1. Vrátí řádky.
static func pray(kind: String) -> PackedStringArray:
	var n := strength()
	Village.church.pray = Day.day
	Day.pass_time(PRAY_MIN)
	Hero.blessing = {"kind": kind, "n": n}
	Hero._recompute()
	var what: String
	match kind:
		"earth":
			what = TranslationServer.translate("BLESS_EARTH_DONE") % roundi(Hero.BLESS_EARTH * n * 100)
		"xp":
			what = TranslationServer.translate("BLESS_XP_DONE") % roundi(Hero.BLESS_XP * n * 100)
		_:
			what = TranslationServer.translate("BLESS_STAT_DONE") % [TranslationServer.translate("STAT_" + kind.to_upper()), n]
	return PackedStringArray(["PRIEST_BLESS", what, TranslationServer.translate("FAVOR_GAIN") % gain_favor(1)])


## Dar do pokladničky: přízeň +1 a reputace u kněžky +1.
static func give() -> PackedStringArray:
	Inventory.gold -= GIFT
	Inventory.changed.emit()
	Village.church.give = Day.day
	return PackedStringArray(["PRIEST_THANKS", TranslationServer.translate("FAVOR_GAIN") % gain_favor(1), TranslationServer.translate("REWARD_REP_PRIEST") % Reputation.add("priest", 1)])


static func heal() -> PackedStringArray:
	Village.church.heal = Day.day
	Hero.c.hp = Hero.c.max_hp
	return PackedStringArray(["PRIEST_HEALED"])


## Rozhovor s kněžkou: nabídka podle toho, co dnes ještě jde. False = hráč chce mluvit o úkolu (pokračuje běžný rozhovor).
static func talk(main: Node, npc: Npc) -> bool:
	var keys := PackedStringArray()
	var acts := []
	if not done_today("pray"):
		keys.append("PRIEST_CHOICE_PRAY")
		acts.append("pray")
	if not done_today("give") and Inventory.gold >= GIFT:
		keys.append(main.tr("PRIEST_CHOICE_GIVE") % GIFT)
		acts.append("give")
	if can_heal():
		keys.append("PRIEST_CHOICE_HEAL")
		acts.append("heal")
	if Hero.cursed and Inventory.gold >= cleanse_price():
		keys.append(main.tr("PRIEST_CHOICE_CLEANSE") % cleanse_price() if cleanse_price() else main.tr("PRIEST_CHOICE_CLEANSE_FREE"))
		acts.append("cleanse")
	if can_handin():
		keys.append(main.tr("PRIEST_CHOICE_HANDIN") % mini(HANDIN_MAX, Inventory.count("dark_opal")))
		acts.append("handin")
	if can_bless_stone():
		keys.append(main.tr("PRIEST_CHOICE_STONE") % mini(STONE_MAX, Inventory.count("dark_opal")))
		acts.append("stone")
	if Quests.wants("q_k2_talismans") and Gear.bag_count("holy_figurine") > 0:
		keys.append(main.tr("PRIEST_CHOICE_TALISMANS") % mini(Gear.bag_count("holy_figurine"), talismans_left()))
		acts.append("talismans")
	if Array(npc.quests).any(func(id): return Quests.status(id) == "active" or Quests.status(id) == "new" and Quests.available(id, npc.speaker)):  # available() hotový úkol nevylučuje
		keys.append("PRIEST_CHOICE_TALK")
		acts.append("talk")
	keys.append("PRIEST_CHOICE_BYE")
	acts.append("bye")
	main.dialog.start(npc.speaker, PackedStringArray([main.tr("PRIEST_HELLO") % Reputation.favor]), keys)
	var act: String = acts[await main.dialog.chosen]
	match act:
		"pray":
			main.dialog.start(npc.speaker, PackedStringArray(["PRIEST_PRAY_ASK"]), bless_choices(main))
			var kind: String = KINDS[await main.dialog.chosen]
			if kind == "stat":
				main.dialog.start(npc.speaker, PackedStringArray(["PRIEST_STAT_ASK"]), stat_choices(main))
				kind = Hero.BASE_MODS.keys()[await main.dialog.chosen]
			main.dialog.start(npc.speaker, pray(kind))
		"give":
			main.dialog.start(npc.speaker, give())
		"heal":
			main.dialog.start(npc.speaker, heal())
		"cleanse":
			main.dialog.start(npc.speaker, cleanse())
		"handin":
			main.dialog.start(npc.speaker, handin())
		"stone":
			main.dialog.start(npc.speaker, bless_stone())
		"talismans":
			main.dialog.start(npc.speaker, place_talismans())
		"talk":
			await main._settle()
			main.player.busy = true
			return false
		"bye":
			main.dialog.start(npc.speaker, PackedStringArray(["PRIEST_BYE"]))
	return true


static func talismans_left() -> int:
	return Quests.QUESTS.q_k2_talismans.count - Quests.state.q_k2_talismans.progress


## Posvátné sošky do palisády: kněžka je převezme, každá posílí kruh (událost úkolu).
static func place_talismans() -> PackedStringArray:
	var n := mini(Gear.bag_count("holy_figurine"), talismans_left())
	for i in n:
		Gear.remove_piece("holy_figurine")
		Quests.report("talisman")
	return PackedStringArray([TranslationServer.translate("PRIEST_TALISMANS") % [n, talismans_left()]])


static func bless_choices(main: Node) -> PackedStringArray:
	var n := strength()
	return PackedStringArray([main.tr("BLESS_STAT") % n, main.tr("BLESS_EARTH") % roundi(Hero.BLESS_EARTH * n * 100), main.tr("BLESS_XP") % roundi(Hero.BLESS_XP * n * 100)])


static func stat_choices(main: Node) -> PackedStringArray:
	var out := PackedStringArray()
	for stat in Hero.BASE_MODS:
		out.append(main.tr("STAT_" + stat.to_upper()))
	return out
