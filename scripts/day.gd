extends Node
## Den, jeho části a denní norma rudy (autoload "Day"). Rozhodnuto 4. 12. 2026 (docs: Ekonomika a norma).
## Den nemá hodiny: ráno od probuzení, těžba od vstupu do dolů, večer od odevzdání normy, spánek začne nový den.
## Norma se určí ráno podle úrovně těžby a odevzdává se celá najednou u vedoucího směny.

signal changed
signal time_note(key: String)  ## upozornění na čas (stmívá se, začíná noc)

const NORM_PER_LEVEL := 2  ## norma = 2 × úroveň těžby (docs, 5. 12. 2026)
const MEAL := {"energy": 2, "hp": 2}  ## snídaně v jídelně: jen ráno, zdarma, energie i nad maximum (do spánku)

var day := 1
## Čas kapitoly 2 v minutách od půlnoci (docs: dalsi-plany 9.15). Kapitola 1 hodiny nemá, pass_time tam nic nedělá.
const DAY_START := 420  ## 7:00
const DUSK := 1140  ## 19:00 stmívá se
const NIGHT := 1200  ## 20:00 začíná noc
const DAY_END := 1380  ## 23:00 hrdina odpadne
const STEP_MIN := 0.4  ## 150 kroků venku = 1 hodina (dřív 100, uživatel 21. 12. 2026: čas utíkal moc rychle)
const WORK_MIN := 15  ## 1 energie práce (těžba, výroba, boj); dřív 20, zpomaleno 21. 12. 2026
const EAT_MIN := 10
const MEDITATE_MIN := 30
var clock := float(DAY_START)
## Venku mimo vesnici (docs: dalsi-plany 9.15): energie za kroky a napětí (šance přepadení roste s kroky od posledního boje).
const OUT_STEPS := 100  ## každých 100 kroků mimo vesnici ubere 1 energii
const LOW_ENERGY := 3  ## varování
const GRACE := 10  ## ochranná lhůta po boji
var out_steps := 0
var danger := 0  ## kroky od posledního boje v nebezpečné zóně (ukládá se, jinak by načtení šanci vynulovalo)
var camping := false  ## poslední spánek byl ve stanu (postel z prken nepřidá energii)
var zone_rate := 0.0  ## přírůstek šance za krok na aktuální mapě, nastaví main při načtení mapy
var norm := 2  ## první den: 2 × úroveň těžby 1
var norm_done := false
var ate := false
var hungry := false  ## Hladový: dnes nejedl, ráno spánek doplnil energii jen na polovinu; drží do prvního jídla
var snacked := false  ## dnes už snědl druhé jídlo z inventáře (nejvýš jedno za den)
var stomach := 0  ## Těžký žaludek ze špatného steaku: o kolik méně energie ráno po probuzení
var lesson_done := false  ## dnes už měl lekci u Lubora
var meditated := false
var entered_mine := false
var mined: Array[String] = []  ## žíly vytěžené dnes ("cesta_mapy:jméno_uzlu")
var picked: Array[String] = []  ## houby sebrané dnes ("cesta_mapy:jméno_uzlu"), znovu vyrostou zítra
const INTRO_DONE := 6  ## hotový úvod
var intro := 0  ## průběh úvodu prvního dne (viz Intro)
var pickaxe_hidden := false  ## rival schoval krumpáč: první žíla dne stojí +1 energii
var field_event := false  ## dnes už byla náhodná událost (FieldEvents)
var glow := false  ## svítivka zvětšila světlo v tmavé oblasti, do odchodu z oblasti (neukládá se)


func reset() -> void:
	day = 1
	danger = 0
	out_steps = 0
	camping = false
	hungry = false
	stomach = 0
	Orders.reset()
	intro = 0
	_morning()


## "morning", "mining" nebo "evening" (klíč textu DAY_<část>).
## Úvodní prohlídka dne 1 (Jirka provází, dílna otevřená i ráno).
func tour() -> bool:
	return intro >= 1 and intro < INTRO_DONE


func phase() -> String:
	if Village.chapter == 2:
		return "village"  # ve vesnici norma ani části dne nejsou
	if norm_done:
		return "evening"
	return "mining" if entered_mine else "morning"


## Ruda, kterou nejde prodat, dokud není norma odevzdaná.
func reserved() -> int:
	return 0 if norm_done else norm


func can_deliver() -> bool:
	return not norm_done and Inventory.count("ore") >= norm


func deliver() -> bool:
	if not can_deliver():
		return false
	Inventory.remove("ore", norm)
	norm_done = true
	Reputation.act("norm_done")
	changed.emit()
	return true


func enter_mine() -> void:
	if not entered_mine:
		entered_mine = true
		changed.emit()


func can_eat() -> bool:
	return not ate and phase() in ["morning", "village"]  # ve vesnici jídlo v hostinci kdykoli, jednou denně


## Vrátí hlášky (prázdné = najíst se nejde). Reputace přidá bonus, otravu nebo dočasnou vlastnost.
func eat() -> PackedStringArray:
	if not can_eat():
		return PackedStringArray()
	ate = true
	pass_time(EAT_MIN)
	hungry = false
	var ev: Array = Reputation.meal() if Village.chapter == 1 else [0, 0, PackedStringArray()]  # události u jídla jsou z vězení
	var c := Hero.c
	var lines := PackedStringArray()
	if ev[1] < 0:  # otrava: jídlo nic nedá a stojí 3 životy
		c.hp = maxi(1, c.hp - 3)
	else:
		var breakfast: int = MEAL.energy + (1 if Quests.status("q_soup") == "done" else 0)  # Lepší polévka
		c.energy += breakfast + ev[0]
		c.hp = mini(c.max_hp, c.hp + MEAL.hp)
		lines.append(tr("DAY_ATE") % [breakfast + ev[0], MEAL.hp])
	lines.append_array(ev[2])
	changed.emit()
	return lines


## Meditace na podložce: jednou denně +4 many; první meditace dne (i v boji) dá navíc +2 energie. Vrátí false, když už dnes byla.
const WIS_MEDITATE := 2  ## první meditace dne dá +1 energii navíc za každé 2 body Moudrosti (docs: Vlastnosti, Moudrost)


## Uplyne čas (jen v kapitole 2). Při překročení 19:00 a 20:00 pošle upozornění, ve 23:00 se zastaví (late()).
func pass_time(minutes: float) -> void:
	if Village.chapter != 2:
		return
	var before := clock
	clock = minf(snappedf(clock + minutes, 0.01), DAY_END)  # 0,4 minuty za krok se v binárním čísle sčítá nepřesně (150 kroků by dalo 59,999)
	for mark in [[DUSK, "TIME_DUSK"], [NIGHT, "TIME_NIGHT"]]:
		if before < mark[0] and clock >= mark[0]:
			time_note.emit(mark[1])
	if int(before) / 60 != int(clock) / 60 or minutes >= 1:
		changed.emit()


## Práce za energii stojí čas.
func work(energy: int) -> void:
	pass_time(energy * WORK_MIN)


## Šance přepadení na dalším kroku: přírůstek zóny × kroky po ochranné lhůtě, v noci dvojnásobek.
func ambush_chance() -> float:
	return zone_rate * maxi(0, danger - GRACE) * (2.0 if clock >= NIGHT else 1.0)


## Indikátor napětí na HUD (číslo ne, rozhodl uživatel): calm, tense, threat; "" mimo nebezpečnou zónu.
func tension() -> String:
	if zone_rate <= 0.0:
		return ""
	var c := ambush_chance()
	return "calm" if c < 0.01 else ("tense" if c < 0.03 else "threat")


## Krok v nebezpečné zóně. Vrátí true, když dojde k přepadení.
func danger_step(rng: RandomNumberGenerator) -> bool:
	var before := tension()
	danger += 1
	if tension() != before:
		changed.emit()
	return rng.randf() < ambush_chance()


func late() -> bool:
	return Village.chapter == 2 and clock >= DAY_END


func time_text() -> String:
	return "%d:%02d" % [int(clock) / 60, int(clock) % 60]


func meditate() -> bool:
	if meditated:
		return false
	meditated = true
	pass_time(MEDITATE_MIN)
	var c := Hero.c
	c.mana = mini(c.max_mana, c.mana + 4)
	if not c.meditated:
		c.meditated = true
		c.energy += 2 + maxi(0, Hero.mod("mdr")) / WIS_MEDITATE  # i nad maximum do spánku, jako snídaně a jídlo
	changed.emit()
	return true


## Spánek: v posteli doplní vše, jinde (kolaps, prohra) nejvýš do poloviny. Začne nový den.
## Vrátí hlášky ranních událostí podle reputace.
## rest > 0: spánek ve stanu doplní tento podíl (místo poloviny).
func sleep(in_bed: bool, rest := 0.0) -> PackedStringArray:
	camping = rest > 0.0
	danger = 0  # napětí se spánkem vynuluje (postel, stan i kolaps)
	Hero.clear_temp()  # dočasné vlastnosti z jídla platí do rána
	Gear.wear_night()
	var c := Hero.c
	c.meditated = false
	if in_bed:
		c.hp = c.max_hp
		c.energy = c.max_energy
		c.mana = c.max_mana
		if not ate:
			c.energy = c.max_energy / 2
	else:
		var part := rest if rest > 0.0 else 0.5
		c.hp = maxi(c.hp, int(c.max_hp * part))
		c.energy = maxi(c.energy, int(c.max_energy * part))
		c.mana = maxi(c.mana, int(c.max_mana * part))
	if in_bed and stomach > 0:
		c.energy = maxi(1, c.energy - stomach)
	if Hero.cursed:
		c.energy = maxi(1, c.energy - 1)  # kletba: ráno −1 energie
	stomach = 0
	hungry = in_bed and not ate
	if not norm_done:
		Reputation.act("norm_missed")
	var orders := Orders.night() if in_bed else PackedStringArray()
	day += 1
	_morning()
	var events := orders + (Reputation.morning() if Village.chapter == 1 else Village.night(day - 1))
	changed.emit()
	return events


func _morning() -> void:
	norm = maxi(1, Hero.mining_level() * NORM_PER_LEVEL + Reputation.norm_adjust())
	norm_done = false
	clock = DAY_START
	if Village.chapter == 2:
		chapter_morning()
	snacked = false
	ate = false
	lesson_done = false
	meditated = false
	entered_mine = false
	mined = []
	picked = []
	pickaxe_hidden = false
	field_event = false
	changed.emit()


## Kapitola 2: žádná norma (zkušební doba se odpracuje jinak, docs: roadmapa-kapitola-2).
func chapter_morning() -> void:
	norm = 0
	norm_done = true
	changed.emit()


func to_save() -> Dictionary:
	return {"day": day, "norm": norm, "norm_done": norm_done, "ate": ate, "hungry": hungry, "snacked": snacked, "stomach": stomach, "lesson_done": lesson_done, "meditated": meditated, "entered_mine": entered_mine, "mined": mined, "picked": picked, "pickaxe_hidden": pickaxe_hidden, "field_event": field_event, "intro": intro, "clock": clock, "out_steps": out_steps, "danger": danger}


## null = starší uložená hra bez dne. ate, entered_mine a mined chybí v uložených hrách před #37.
func can_load(d) -> bool:
	return d == null or (d is Dictionary and (d.get("day") is int or d.get("day") is float) \
			and (d.get("norm") is int or d.get("norm") is float) and d.get("norm_done") is bool \
			and d.get("ate", false) is bool and d.get("meditated", false) is bool and d.get("entered_mine", false) is bool and d.get("pickaxe_hidden", false) is bool \
			and d.get("mined", []) is Array and d.get("mined", []).all(func(k): return k is String))


func load_state(d) -> void:
	reset()
	if d == null:
		intro = Day.INTRO_DONE
	else:
		day = maxi(int(d.day), 1)
		norm = maxi(int(d.norm), 0)
		norm_done = d.norm_done
		ate = d.get("ate", false)
		hungry = d.get("hungry", false) == true
		snacked = d.get("snacked", false) == true
		stomach = clampi(int(d.get("stomach", 0)), 0, 3)
		lesson_done = d.get("lesson_done", false)
		meditated = d.get("meditated", false)
		entered_mine = d.get("entered_mine", false)
		pickaxe_hidden = d.get("pickaxe_hidden", false)
		field_event = d.get("field_event", false) == true
		intro = int(d.get("intro", Day.INTRO_DONE))  # starší uložená hra úvod nehraje
		mined.assign(d.get("mined", []))
		var t = d.get("clock", DAY_START)
		clock = clampf(float(t), DAY_START, DAY_END) if (t is float or t is int) else float(DAY_START)
		out_steps = clampi(int(d.get("out_steps", 0)) if d.get("out_steps", 0) is float or d.get("out_steps", 0) is int else 0, 0, OUT_STEPS)
		danger = maxi(0, int(d.get("danger", 0)) if d.get("danger", 0) is float or d.get("danger", 0) is int else 0)
		if d.get("picked") is Array:
			picked.assign(d.picked.filter(func(k): return k is String))
		changed.emit()


## Druhé jídlo dne z inventáře (steak, chléb, dušené maso), kdykoli mimo boj: nasytí (ruší Hladový) a dá bonus do spánku.
## Energie z jídla jde i nad maximum (jako snídaně a meditace), spánek ji srovná.
func can_snack() -> bool:
	return not snacked


func eat_food(id: String) -> PackedStringArray:
	var it: Dictionary = ItemData.ITEMS[id]
	var c := Hero.c
	var lines := PackedStringArray([tr("FOOD_ATE") % tr(it.name)])
	pass_time(EAT_MIN)
	ate = true
	hungry = false
	snacked = true
	if it.get("energy", 0) > 0:
		c.energy += it.energy
		lines.append(tr("FOOD_ENERGY") % it.energy)
	elif it.get("energy", 0) < 0:  # Těžký žaludek: projeví se až ráno po probuzení
		stomach = -it.energy
		lines.append(tr("FOOD_HEAVY_MORNING") % stomach)
	if it.has("heal"):
		c.hp = mini(c.max_hp, c.hp + it.heal)
		lines.append(tr("FOOD_HEAL") % it.heal)
	if it.has("temp"):
		Hero.add_temp(it.temp, 1)
		lines.append(tr("FOOD_TEMP") % tr("STAT_" + it.temp.to_upper()))
	changed.emit()
	return lines
