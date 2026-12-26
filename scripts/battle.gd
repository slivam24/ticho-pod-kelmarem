class_name Battle
extends RefCounted
## Logika tahového boje bez UI. Strany: 0 = hrdina (později i spojenci), 1 = nepřátelé.
## Hlavní hrdina je první v seznamu heroes: když mu dojde energie, usne a boj je prohraný.

var fighters: Array[Combatant] = []
var order: Array[Combatant] = []  ## pořadí podle iniciativy
var turn := 0
var outcome := ""  ## "" = boj běží, "won", "lost" (0 života), "asleep" (0 energie), "fled"
var xp_gain := 0
var rng: RandomNumberGenerator

## Pro obrazovku boje (vyskakující čísla a štítky nad cílem): kind hit, crit, miss, dodge, resist, weak, down, heal,
## mana, energy, ward, guard, bless, cleanse, slowed, slow_resist, skip.
signal shown(target: Combatant, kind: String, amount: int)
var last_user: Combatant  ## kdo naposledy jednal a čím (schopnost, předmět, "flee", "" = čekal), pro animaci
var last_used := ""


var spent := 0  ## energie, kterou hrdinové v boji utratili (čas kapitoly 2: Day.WORK_MIN za energii)


func _init(heroes: Array, enemies: Array, rng_: RandomNumberGenerator = null) -> void:
	rng = rng_ if rng_ else RandomNumberGenerator.new()
	fighters.assign(heroes + enemies)
	for f in fighters:
		f.cooldowns = {}
		f.bless = 0
		f.ward = 0  # štít a kůže platí jen v boji, kde je hrdina seslal
		f.guard = 0
		f.initiative = roll(20) + f.mod("obr")
	order = fighters.duplicate()
	order.sort_custom(func(a, b): return a.initiative > b.initiative \
			or (a.initiative == b.initiative and a.side < b.side))


func roll(sides: int, count := 1) -> int:
	var total := 0
	for i in count:
		total += rng.randi_range(1, sides)
	return total


func current() -> Combatant:
	return order[turn]


func foes(f: Combatant) -> Array:
	return fighters.filter(func(o): return o.side != f.side and o.alive())


func can_use(f: Combatant, id: String) -> bool:
	return f.energy >= CombatData.energy_cost(id) and f.mana >= CombatData.mana_cost(id) \
			and f.cooldowns.get(id, 0) == 0 and has_needs(f, id)


## Kombinace živlů jde použít, jen když jsou v boji nasazené i schopnosti obou živlů (docs: dalsi-plany 4.2).
func has_needs(f: Combatant, id: String) -> bool:
	for e in CombatData.ABILITIES[id].get("needs", []):
		if not f.abilities.any(func(a): return a != id and CombatData.ABILITIES[a].get("elem", "") == e):
			return false
	return true


## Bojovník na tahu použije schopnost. Vrátí řádky do záznamu boje.
func use(id: String, target: Combatant = null) -> PackedStringArray:
	var u := current()
	var out := PackedStringArray()
	if outcome != "" or not id in u.abilities or not can_use(u, id):
		return out
	last_user = u
	last_used = id
	var ab: Dictionary = CombatData.ABILITIES[id]
	u.energy -= CombatData.energy_cost(id)
	if u.side == 0:
		spent += CombatData.energy_cost(id)
	u.mana -= CombatData.mana_cost(id)
	u.cooldowns[id] = CombatData.cooldown(id)
	u.casts[id] = u.casts.get(id, 0) + 1
	out.append(tr("LOG_USES") % [tr(u.name_key), tr(ab.name)])
	var targets: Array
	match ab.target:
		"self":
			targets = [u]
		"all_enemies":
			targets = foes(u)
		_:
			targets = [target if target and target.alive() else foes(u)[0]]
	for t in targets:
		match ab.kind:
			"attack":
				var r := roll(20)
				var bonus := roll(4) if u.bless > 0 else 0
				var m := u.mod(ab.stat) + (u.strike_sil if id == "strike" else 0)
				var acc: int = u.mod(ab.get("acc", ab.stat)) + u.prof + ab.get("hit", 0) + bonus
				if r == 1 or (r != 20 and r + acc < CombatData.HIT_BASE + t.mod("obr")):
					out.append(tr("LOG_MISS") % tr(u.name_key))
					shown.emit(t, "miss", 0)
				elif r != 20 and roll(20) >= CombatData.dodge_need(u.mod("obr"), t.mod("obr")):
					out.append(tr("LOG_DODGE") % tr(t.name_key))
					shown.emit(t, "dodge", 0)
				else:
					var dice: Array = ab.upgrade[1] if ab.has("upgrade") and u.level >= ab.upgrade[0] else ab.dice
					var dice_count: int = dice[0] * (2 if r == 20 else 1)
					var dmg: int = maxi(0, roll(dice[1], dice_count) + m * int(ab.get("add_mod", 0)))
					dmg = _elem(ab, t, dmg, out)
					_damage(t, CombatData.armored(dmg, t.armor()), out, r == 20)
			"save":
				var dmg := roll(ab.dice[1], ab.dice[0]) + u.mod(ab.stat) * int(ab.get("add_mod", 0))
				var bonus := roll(4) if t.bless > 0 else 0
				var saved: bool = roll(20) + t.mod(ab.save) + bonus >= 8 + u.mod(ab.stat) + u.prof
				if saved:
					dmg /= 2
				dmg = _elem(ab, t, dmg, out)
				_damage(t, CombatData.armored(dmg, t.armor()), out, false)
				if ab.has("slow") and not saved and t.alive():  # Zemětřesení: kdo se neubrání, ztratí tah
					t.statuses["slow"] = ab.slow
					out.append(tr("LOG_SLOWED") % tr(t.name_key))
					shown.emit(t, "slowed", 0)
			"heal":
				var amount: int = roll(ab.dice[1], ab.dice[0]) + u.mod(ab.stat)
				t.hp = mini(t.max_hp, t.hp + amount)
				out.append(tr("LOG_HEAL") % [tr(t.name_key), amount])
				shown.emit(t, "heal", amount)
				if u.level >= ab.get("cleanse_from", 99):
					t.statuses.clear()
			"meditate":
				t.mana = mini(t.max_mana, t.mana + ab.mana_gain)
				var gain := 0
				if not t.meditated:
					t.meditated = true
					gain = ab.energy_gain
					t.energy += gain  # i nad maximum do spánku, jako snídaně a jídlo
				out.append(tr("LOG_MEDITATE") % [tr(t.name_key), ab.mana_gain, gain])
				shown.emit(t, "mana", ab.mana_gain)
				if gain > 0:
					shown.emit(t, "energy", gain)
			"ward":
				t.ward = ab.turns
				out.append(tr("LOG_WARD") % tr(t.name_key))
				shown.emit(t, "ward", 0)
			"guard":
				t.guard = ab.turns
				t.guard_def = ab.def
				out.append(tr("LOG_GUARD") % [tr(t.name_key), ab.def])
				shown.emit(t, "guard", ab.def)
			"slow":
				if roll(20) + t.mod(ab.save) >= 8 + u.mod(ab.stat) + u.prof:
					out.append(tr("LOG_SLOW_RESIST") % tr(t.name_key))
					shown.emit(t, "slow_resist", 0)
				else:
					t.statuses["slow"] = ab.turns
					out.append(tr("LOG_SLOWED") % tr(t.name_key))
					shown.emit(t, "slowed", 0)
			"cleanse":
				t.statuses.clear()
				out.append(tr("LOG_CLEANSE") % tr(t.name_key))
				shown.emit(t, "cleanse", 0)
			"bless":
				t.bless = ab.turns
				out.append(tr("LOG_BLESS") % tr(t.name_key))
				shown.emit(t, "bless", 0)
	_end_turn(u, id, out)
	return out


## Obtížnost útěku = nejsilnější žijící nepřítel.
func flee_dc(f: Combatant) -> int:
	var dc := 0
	for e in foes(f):
		dc = maxi(dc, e.flee_dc)
	return dc


## Útěk: d20 + Obratnost proti obtížnosti útěku, neúspěch stojí tah.
func flee() -> PackedStringArray:
	var u := current()
	var out := PackedStringArray()
	if outcome != "":
		return out
	last_user = u
	last_used = "flee"
	if roll(20) + u.mod("obr") >= flee_dc(u):
		outcome = "fled"
		out.append(tr("LOG_FLEE_OK"))
	else:
		out.append(tr("LOG_FLEE_FAIL"))
		_end_turn(u, "", out)
	return out


## Tah nepřítele: první použitelná schopnost na náhodný cíl.
func enemy_turn() -> PackedStringArray:
	var u := current()
	if u.statuses.get("slow", 0) > 0:  # zpomalený (Bahno, Zemětřesení) ztratí tah
		last_user = u
		last_used = ""
		shown.emit(u, "skip", 0)
		u.statuses.slow -= 1
		if u.statuses.slow <= 0:
			u.statuses.erase("slow")
		var skip := PackedStringArray([tr("LOG_SLOW_SKIP") % tr(u.name_key)])
		_end_turn(u, "", skip)
		return skip
	for id in u.abilities:
		if can_use(u, id):
			var targets := foes(u)
			return use(id, targets[rng.randi() % targets.size()])
	last_user = u
	last_used = ""
	if u.flee_dc >= CombatData.NO_FLEE:  # odkud nejde utéct, tam musí boj skončit: vyčerpaný nepřítel nabere dech
		u.energy += 2
	var out := PackedStringArray([tr("LOG_WAIT") % tr(u.name_key)])
	_end_turn(u, "", out)
	return out


## Živel útoku: odolnost a slabina cíle (log řekne, když se poškození změnilo).
func _elem(ab: Dictionary, t: Combatant, dmg: int, out: PackedStringArray) -> int:
	var mult := CombatData.elem_mult(ab.get("elem", ""), t)
	if mult < 1.0:
		out.append(tr("LOG_RESIST") % tr(t.name_key))
		shown.emit(t, "resist", 0)
	elif mult > 1.0:
		out.append(tr("LOG_WEAK") % tr(t.name_key))
		shown.emit(t, "weak", 0)
	return roundi(dmg * mult)


func _damage(t: Combatant, dmg: int, out: PackedStringArray, crit: bool) -> void:
	t.hits_taken += 1
	t.hp = maxi(0, t.hp - dmg)
	shown.emit(t, "crit" if crit else "hit", dmg)
	out.append(tr("LOG_CRIT" if crit else "LOG_HIT") % [tr(t.name_key), dmg])
	if not t.alive():
		out.append(tr("LOG_DOWN") % tr(t.name_key))
		shown.emit(t, "down", 0)


func _end_turn(u: Combatant, used: String, out: PackedStringArray) -> void:
	for id in u.cooldowns:
		if id != used and u.cooldowns[id] > 0:
			u.cooldowns[id] -= 1
	if u.bless > 0 and used != "bless":
		u.bless -= 1
	var kind: String = CombatData.ABILITIES.get(used, {}).get("kind", "")
	if u.ward > 0 and kind != "ward":
		u.ward -= 1
	if u.guard > 0 and kind != "guard":
		u.guard -= 1
	var heroes := fighters.filter(func(f): return f.side == 0)
	if fighters.all(func(f): return f.side == 0 or not f.alive()):
		outcome = "won"
		for f in fighters:
			if f.side == 1:
				xp_gain += f.xp
		out.append(tr("LOG_WON") % xp_gain)
	elif not heroes.any(func(f): return f.alive()):
		outcome = "lost"
		out.append(tr("LOG_LOST"))
	elif fighters[0].energy <= 0:
		outcome = "asleep"
		out.append(tr("LOG_ASLEEP"))
	else:
		turn = (turn + 1) % order.size()
		while not order[turn].alive():
			turn = (turn + 1) % order.size()


## Hrdina na tahu použije předmět z inventáře (nestojí energii, ale stojí tah).
func use_item(id: String, inventory: Node) -> PackedStringArray:
	var u := current()
	var out := PackedStringArray()
	if outcome != "" or not ItemData.usable(id) or not inventory.remove(id):
		return out
	out.append(tr("LOG_USES") % [tr(u.name_key), tr(ItemData.ITEMS[id].name)])
	last_user = u
	last_used = id
	var before := [u.hp, u.energy, u.mana]
	out.append_array(ItemData.apply(id, u, rng))
	for i in 3:
		if [u.hp, u.energy, u.mana][i] > before[i]:
			shown.emit(u, ["heal", "energy", "mana"][i], [u.hp, u.energy, u.mana][i] - before[i])
	_end_turn(u, "", out)
	return out
