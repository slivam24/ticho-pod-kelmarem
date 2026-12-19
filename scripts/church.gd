## Kostel Svitu (kapitola 2, K2-M6, docs: další plány 10.5): kněžka Vlasta Svítková, přízeň Svitu, modlitba
## s požehnáním do rána, dar do pokladničky a léčení. Přízeň je vlastní osa (Reputation.favor), reputace u kněžky skupina vesnice.

const PRAY_MIN := 30  ## modlitba stojí 30 minut, energii ne
const GIFT := 5  ## dar do pokladničky (zlaťáky), jednou denně
const STRONG := 50  ## od této přízně je požehnání dvojnásobné
const HEAL_FAVOR := 20  ## od této přízně kněžka jednou denně zdarma doléčí
const KINDS := ["stat", "earth", "xp"]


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


## Rozhovor s kněžkou: nabídka podle toho, co dnes ještě jde.
static func talk(main: Node, npc: Npc) -> void:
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
		"bye":
			main.dialog.start(npc.speaker, PackedStringArray(["PRIEST_BYE"]))


static func bless_choices(main: Node) -> PackedStringArray:
	var n := strength()
	return PackedStringArray([main.tr("BLESS_STAT") % n, main.tr("BLESS_EARTH") % roundi(Hero.BLESS_EARTH * n * 100), main.tr("BLESS_XP") % roundi(Hero.BLESS_XP * n * 100)])


static func stat_choices(main: Node) -> PackedStringArray:
	var out := PackedStringArray()
	for stat in Hero.BASE_MODS:
		out.append(main.tr("STAT_" + stat.to_upper()))
	return out
