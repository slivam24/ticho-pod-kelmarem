extends RefCounted
## Nápověda v menu (docs: inventar-a-vyroba, HUD a nápověda): co ovlivňují vlastnosti, co zlepšuje kus vybavení
## a velký popis schopnosti, vše s čísly pro aktuální postavu. Bez class_name: používá autoloady (Hero, Gear, Quests).

const FOES := ["rat", "big_rat", "rat_mother"]
const ABILITY_STAT := {"strike": "sil", "cure": "mdr", "lightning_bolt": "mdr", "thunderstorm": "mdr"}


## Šance v procentech, že útok d20 + mod + dovednost + hit trefí Obranu (1 vždy mine, 20 vždy trefí).
static func hit_chance(bonus: int, defense: int) -> int:
	var need := clampi(defense - bonus, 2, 20)
	return (20 - need + 1) * 5 if need < 20 else 5


## Průměr pro text: celé číslo bez desetinné části, jinak s čárkou (11, 5,5).
static func avg_text(dice: Array, add: int) -> String:
	var a := avg(dice, add)
	return str(int(a)) if a == floorf(a) else str(a).replace(".", ",")


static func avg(dice: Array, add: int) -> float:
	return dice[0] * (dice[1] + 1) / 2.0 + add


## Šance, že útok hrdiny nepřítele zraní: trefí (proti 12 + jeho Obratnost) a on neuhne (kritický zásah uhnout nejde).
## Těžba podle hrdiny a výbavy (hra i nápověda počítají stejně; v mining.gd by testy bez autoloadů nešly zkompilovat).
static func mining_for_hero(rng: RandomNumberGenerator = null, resist_range := Vector2i(3, 8)) -> Mining:
	var m := Mining.new(Hero.mining_level() + Gear.mining_bonus(), Hero.mod("sil"), rng, resist_range, Gear.zone_bonus() / 100.0, Hero.mod("int"))
	m.perks = Hero.mine_perks.values()
	return m


static func attack_chance(id: String, foe: String) -> int:
	var obr: int = CombatData.ENEMIES[foe].mods.get("obr", 0)
	var hit := hit_chance(_attack_bonus(id), CombatData.HIT_BASE + obr) / 100.0
	var dodge := (21 - CombatData.dodge_need(Hero.c.mod("obr"), obr)) / 20.0
	return roundi(100 * (0.05 + (hit - 0.05) * (1.0 - dodge)))


## Šance, že hrdina uhne útoku nepřítele.
static func dodge_chance(foe: String) -> int:
	return (21 - CombatData.dodge_need(CombatData.ENEMIES[foe].mods.get("obr", 0), Hero.c.mod("obr"))) * 5


static func _attack_bonus(id: String) -> int:
	var ab: Dictionary = CombatData.ABILITIES[id]
	return Hero.c.mod(ab.get("acc", ab.stat)) + Hero.c.prof + ab.get("hit", 0)


## Čísla, která vlastnost ovlivňuje: [[popis, hodnota], ...]. Čísla vlastností viz design-dokument, Postava a staty.
static func stat_numbers(stat: String) -> Array:
	var c := Hero.c
	match stat:
		"sil":
			return [[_t("HELP_STRIKE_DMG"), "2d8 %+d" % (2 * (c.mod("sil") + c.strike_sil))],
					[_t("HELP_VEIN_STRIKE"), "+%d" % Mining.strength_strike(c.mod("sil"))],
					[_t("HELP_BAG"), str(Inventory.slots())]]
		"obr":
			return [[_t("HELP_DODGE"), "%d %%" % dodge_chance("rat")], [_t("HELP_FLEE"), "%d %%" % hit_chance(c.mod("obr"), CombatData.ENEMIES.rat.flee_dc)]]
		"odl":
			return [[_t("HELP_MAX_HP"), str(c.max_hp)], [_t("HELP_MAX_ENERGY"), str(c.max_energy)]]
		"mdr":
			return [[_t("HELP_MAX_MANA"), str(c.max_mana)],
					[_t("HELP_CURE"), "2d8 %+d" % c.mod("mdr")],
					[_t("HELP_MEDITATE"), "+%d" % (2 + maxi(0, c.mod("mdr")) / Day.WIS_MEDITATE)]]
		"int":
			return [[_t("HELP_STRIKE_HIT"), "%d %%" % attack_chance("strike", "rat")],
					[_t("HELP_BOLT_HIT"), "%d %%" % attack_chance("lightning_bolt", "rat")],
					[_t("HELP_ZONE"), "%d %%" % roundi(mining_zone() * 100)],
					[_t("HELP_LESSON"), "+%d" % (5 + maxi(0, c.mod("int")))],
					[_t("HELP_RICH"), _t("HELP_YES" if c.mod("int") >= Vein.SEE_RICH_INT else "HELP_NO")]]
		"cha":
			return [[_t("HELP_ORE_PRICE"), "%+d %%" % roundi(Shop.CHA_ORE * 100 * c.mod("cha"))]]
	return []


static func mining_zone() -> float:
	return mining_for_hero().zone


## Řádek vlastnosti a "Ovlivňuje" s aktuálními čísly.
static func stat_text(stat: String) -> String:
	var lines := PackedStringArray([_t("HELP_STAT_HEAD") % [_t("STAT_" + stat.to_upper()), Hero.mod(stat)],
			_t("HELP_AFFECTS") + " " + _t("HELP_STAT_" + stat.to_upper())])
	for n in stat_numbers(stat):
		lines.append("%s: %s" % n)
	return "\n".join(lines)


## Náhled při růstu úrovně: co se změní, když bod zvýší vlastnost o +1.
static func stat_preview(stat: String) -> String:
	var before := stat_numbers(stat)
	var c := Hero.c
	var keep := [c.hp, c.energy, c.mana]
	var m := Hero.mod(stat)
	Hero.points[stat] = Hero.points.get(stat, 0) + 1
	Hero._recompute()
	var after := stat_numbers(stat)
	Hero.points[stat] -= 1
	if Hero.points[stat] == 0:
		Hero.points.erase(stat)  # náhled nesmí nechat prázdný záznam
	Hero._recompute()
	c.hp = keep[0]
	c.energy = keep[1]
	c.mana = keep[2]
	var parts := PackedStringArray()
	for i in before.size():
		if before[i][1] != after[i][1]:
			parts.append("%s %s » %s" % [before[i][0], before[i][1], after[i][1]])
	var head := _t("HELP_PREVIEW") % [_t("STAT_" + stat.to_upper()), m, m + 1]
	return head + ("\n" + "\n".join(parts) if not parts.is_empty() else "")


const BULLET := "• "


## Šablona popisu předmětu (uživatel 20. 12. 2026, dřív 6. 12.): 1. řádek k čemu to je (texts.csv, bez čísel),
## pak body s účinky z item_data (čísla jen odsud), u kusu kvalita a výdrž, nakonec co se změní po nasazení.
static func item_text(id: String, p := {}) -> String:
	var it: Dictionary = ItemData.ITEMS[id]
	var lines := PackedStringArray([_t(it.desc)])
	for f in effects(id, p):
		lines.append(BULLET + f)
	if not p.is_empty():
		lines.append(BULLET + _t("GEAR_QUALITY") % _t(Gear.QUALITY[p.q - 1].name))
		lines.append(BULLET + (_t("GEAR_DURABILITY_INF") if p.max < 0 else (_t("GEAR_BROKEN") if p.dur == 0 else
				_t("GEAR_DURABILITY") % [p.dur, p.max] + ", " + _t("HELP_WEAR_" + it.slot.to_upper().rstrip("12345")))))
		if Gear.slot_of(p.uid) == "":
			lines.append(gear_compare(p))
	return "\n".join(lines)


## Účinky předmětu jako krátké položky („Obrana +2“, „Životy +2d4 + 2“). Kvalita kusu přidává k obraně a zóně.
static func effects(id: String, p := {}) -> PackedStringArray:
	var it: Dictionary = ItemData.ITEMS[id]
	var fx := PackedStringArray()
	if it.kind == "gear":
		var piece := p if not p.is_empty() else {"id": id, "q": Gear.NORMAL}
		for key in ["def", "zone", "mining", "strike", "energy", "mana"]:  # číslo s výztuží a po kvalitě, záporné jen od kapitoly 2
			if Gear.stat(piece, key) != 0:
				fx.append(_t("GEAR_" + key.to_upper()) % Gear.value(p, Gear.stat(piece, key), key in ["def", "zone"]))
		var pts := Gear.points_of(piece)
		for stat in pts:
			if pts[stat] != 0:
				fx.append(_t("GEAR_POINT") % [_t("STAT_" + stat.to_upper()), Gear.value(p, pts[stat])])
		if piece.has("rein"):
			fx.append(_t("GEAR_REIN") % _t(ItemData.ITEMS[piece.rein].name))
		if fx.is_empty():
			fx.append(_t("ITEM_NO_EFFECT"))
	elif it.kind == "consumable":
		if it.has("hp"):
			fx.append(_t("ITEM_HP") % it.hp)
		if it.has("energy"):
			fx.append(_t("ITEM_ENERGY") % it.energy)
		if it.has("mana"):
			fx.append(_t("ITEM_MANA") % it.mana)
	elif it.kind == "food":
		var e: int = it.get("energy", 0)
		fx.append(_t("FOOD_ENERGY") % e if e > 0 else (_t("FOOD_HEAVY_MORNING") % -e if e < 0 else _t("ITEM_JUST_FOOD")))
		if it.has("heal"):
			fx.append(_t("FOOD_HEAL") % it.heal)
		if it.has("temp"):
			fx.append(_t("FOOD_TEMP") % _t("STAT_" + it.temp.to_upper()))
	if it.has("light"):
		fx.append(_t("ITEM_LIGHT") % it.light)
	var uses := used_for(id)
	if not uses.is_empty():
		fx.append(_t("ITEM_USED_FOR") % ", ".join(uses))
	if it.kind == "quest":
		fx.append(_t("ITEM_QUEST"))
	return fx


## Co se z předmětu vyrobí (z receptů, ať to není v textu dvakrát). Recepty kapitoly 2 až v kapitole 2.
static func used_for(id: String) -> PackedStringArray:
	var out := PackedStringArray()
	for rid in Craft.RECIPES:
		var r: Dictionary = Craft.RECIPES[rid]
		if not (r["in"].has(id) or id.begins_with("rat_steak") and r["in"].has("rat_steak")):
			continue
		if (r.get("ch2") or r.has("sub")) and Hero.craft_sub.is_empty():
			continue
		var made: String = r.get("piece", r.get("food_out", r.out.keys()[0] if r.has("out") else ""))
		var name: String
		if made == "":
			name = _t(rid.to_upper() + "_NAME")
		elif made.begins_with("rat_steak"):
			name = _t("ITEM_STEAK")
		else:
			name = _t("GROUP_RINGS") if ItemData.group(made) == "rings" else _t(ItemData.ITEMS[made].name)
		if not name in out:
			out.append(name)
	return out


## Velký popis schopnosti: zdroj a vlastnost, cena, účinek, čísla pro hrdinu, u zamčené jak se ji naučit.
static func ability_text(id: String) -> String:
	var ab: Dictionary = CombatData.ABILITIES[id]
	var c := Hero.c
	var cost := PackedStringArray()
	for part in [["HELP_COST_ENERGY", CombatData.energy_cost(id)], ["HELP_COST_MANA", CombatData.mana_cost(id)], ["HELP_COST_CD", CombatData.cooldown(id)]]:
		if part[1] > 0:
			cost.append(_t("HELP_COST_CD1") if part[0] == "HELP_COST_CD" and part[1] == 1 else _t(part[0]) % part[1])  # 1 tah, 2 až 4 tahy (cooldown víc než 4 není)
	var lines := PackedStringArray([_t(ab.name) + " (" + _t("HELP_SRC_" + id.to_upper()) + ")", _t("HELP_AB_" + id.to_upper()),
			BULLET + _t("HELP_COST") % (", ".join(cost) if not cost.is_empty() else _t("HELP_COST_FREE"))])
	var add := 0
	if ab.has("stat") and ab.has("dice"):
		add = c.mod(ab.stat) * int(ab.get("add_mod", 1 if ab.kind == "heal" else 0))
	match ab.kind:
		"attack":
			var ch := PackedStringArray()
			for f in FOES:
				ch.append("%s %d %%" % [_t(CombatData.ENEMIES[f].name), attack_chance(id, f)])
			lines.append(BULLET + _t("HELP_HIT") + " " + ", ".join(ch))
			lines.append(BULLET + _t("HELP_DMG") % [ab.dice[0], ab.dice[1], add, avg_text(ab.dice, add)])
		"save", "slow":
			var ch := PackedStringArray()
			for f in FOES:  # cíl se ubrání (polovina), když d20 + jeho mod >= 8 + mod + dovednost
				var e: Dictionary = CombatData.ENEMIES[f]
				ch.append("%s %d %%" % [_t(e.name), 100 - hit_chance(e.mods.get(ab.save, 0), 8 + c.mod(ab.stat) + c.prof)])
			lines.append(BULLET + _t("HELP_SAVE") + " " + ", ".join(ch))
			if ab.has("dice"):
				lines.append(BULLET + _t("HELP_DMG") % [ab.dice[0], ab.dice[1], add, avg_text(ab.dice, add)])
		"heal":
			lines.append(BULLET + _t("HELP_HEAL") % [ab.dice[0], ab.dice[1], add, avg_text(ab.dice, add)])
		"ward":
			lines.append(BULLET + _t("HELP_WARD") % [roundi(Combatant.WARD * 100), ab.turns])
		"guard":
			lines.append(BULLET + _t("HELP_GUARD") % [ab.def, ab.turns])
		"meditate":
			lines.append(BULLET + _t("HELP_MEDITATE_FX") % [ab.mana_gain, ab.energy_gain])
	if ab.has("slow") or ab.kind == "slow":
		lines.append(BULLET + _t("HELP_SLOW") % ab.get("slow", ab.get("turns", 1)))
	if ab.has("cleanse_from"):
		lines.append(BULLET + _t("HELP_CLEANSE") % ab.cleanse_from)
	if ab.has("resist"):  # elementál: odolnost, dokud je nasazený
		lines.append(BULLET + _t("HELP_RESIST") % [_t("ELEM_" + ab.elem.to_upper()), roundi(ab.resist * 100)])
	if ABILITY_STAT.has(id):
		lines.append(BULLET + _t("HELP_GROWS") % _t("STAT_" + ABILITY_STAT[id].to_upper()))
	if not id in Hero.unlocked:
		lines.append(learn_text(id))
	return "\n".join(lines)


## Kdo schopnost učí a co chybí: úkol, který ji odemkne, a jeho nesplněné podmínky.
static func learn_text(id: String) -> String:
	for qid in Quests.QUESTS:
		if id in Quests.QUESTS[qid].get("reward", {}).get("unlock", []):
			var miss := Quests.gate_missing(qid)
			var text := _t("HELP_LEARN") % _t(Quests.QUESTS[qid].title)
			return text + ("\n" + _t("HELP_LEARN_MISSING") + " " + ", ".join(Array(miss).map(func(k): return _miss_text(qid, k))) if Quests.status(qid) == "new" and not miss.is_empty() else "")
	return ""


static func _miss_text(qid: String, key: String) -> String:
	var g: Dictionary = Quests.QUESTS[qid].get("gate", {})
	match key:
		"day": return _t("HELP_MISS_DAY") % g.day
		"level": return _t("HELP_MISS_LEVEL") % [Hero.level(), g.level]
		"mining": return _t("HELP_MISS_MINING") % [Hero.mining_level(), g.mining]
		"craft": return _t("HELP_MISS_CRAFT") % [Hero.craft_level(), g.craft]
		"staff", "inmates": return _t("HELP_MISS_REP_" + key.to_upper()) % [Reputation.get(key), g[key]]
		"casts":
			var cg: Dictionary = g.casts
			var need: int = Quests.casts_needed(qid)
			return _t("HELP_MISS_CASTS") % [_t(CombatData.ABILITIES[cg.id].name), Hero.c.casts.get(cg.id, 0), need]
		"after":
			var titles := Array(g.after).filter(func(a): return Quests.status(a) != "done").map(func(a): return _t(Quests.QUESTS[a].title))
			return _t("HELP_MISS_AFTER") % ", ".join(titles)
	return _t("HELP_MISS_" + key.to_upper())


static func _t(key: String) -> String:
	return TranslationServer.translate(key)


## Porovnání kusu z batohu s tím, co je teď nasazené: co se změní, když ho hrdina nasadí (rozhodl uživatel 6. 12. 2026).
## Spočítá se nanečisto: kus se na chvíli nasadí místo současného a pak se vše vrátí.
static func gear_compare(p: Dictionary) -> String:
	var slot: String = ItemData.ITEMS[p.id].slot
	if slot == "ring":
		slot = ""
		for r in Gear.RINGS:
			if not Gear.equipped.has(r):
				slot = r
				break
		if slot == "":
			return _t("CMP_RINGS_FULL")
	var c := Hero.c
	var keep := [c.hp, c.energy, c.mana]
	var before := _snapshot()
	var saved: Dictionary = Gear.equipped.duplicate()
	Gear.equipped[slot] = p.uid
	Hero._recompute()
	var after := _snapshot()
	Gear.equipped = saved
	Hero._recompute()
	c.hp = keep[0]
	c.energy = keep[1]
	c.mana = keep[2]
	var parts := PackedStringArray()
	for key in before:
		if before[key] != after[key]:
			parts.append("%s %s » %s" % [key, before[key], after[key]])
	return _t("CMP_HEAD") + " " + (", ".join(parts) if not parts.is_empty() else _t("CMP_SAME"))


static func _snapshot() -> Dictionary:
	var c := Hero.c
	var out := {_t("CMP_DEF"): c.defense, _t("CMP_ZONE"): "%d %%" % roundi(mining_zone() * 100),
		_t("CMP_MINING"): Hero.mining_level() + Gear.mining_bonus(), _t("CMP_STRIKE"): "%+d" % c.strike_sil, _t("CMP_ENERGY"): c.max_energy, _t("CMP_MANA"): c.max_mana}
	for stat in Hero.BASE_MODS:
		out[_t("STAT_" + stat.to_upper())] = "%+d" % Hero.mod(stat)
	return out
