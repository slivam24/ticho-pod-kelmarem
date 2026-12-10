extends Node
## Den, jeho části a denní norma rudy (autoload "Day"). Rozhodnuto 4. 12. 2026 (docs: Ekonomika a norma).
## Den nemá hodiny: ráno od probuzení, těžba od vstupu do dolů, večer od odevzdání normy, spánek začne nový den.
## Norma se určí ráno podle úrovně těžby a odevzdává se celá najednou u vedoucího směny.

signal changed

const NORM_PER_LEVEL := 2  ## norma = 2 × úroveň těžby (docs, 5. 12. 2026)
const MEAL := {"energy": 2, "hp": 2}  ## snídaně v jídelně: jen ráno, zdarma, energie i nad maximum (do spánku)

var day := 1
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


func meditate() -> bool:
	if meditated:
		return false
	meditated = true
	var c := Hero.c
	c.mana = mini(c.max_mana, c.mana + 4)
	if not c.meditated:
		c.meditated = true
		c.energy += 2 + maxi(0, Hero.mod("mdr")) / WIS_MEDITATE  # i nad maximum do spánku, jako snídaně a jídlo
	changed.emit()
	return true


## Spánek: v posteli doplní vše, jinde (kolaps, prohra) nejvýš do poloviny. Začne nový den.
## Vrátí hlášky ranních událostí podle reputace.
func sleep(in_bed: bool) -> PackedStringArray:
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
		c.hp = maxi(c.hp, c.max_hp / 2)
		c.energy = maxi(c.energy, c.max_energy / 2)
		c.mana = maxi(c.mana, c.max_mana / 2)
	if in_bed and stomach > 0:
		c.energy = maxi(1, c.energy - stomach)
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
	return {"day": day, "norm": norm, "norm_done": norm_done, "ate": ate, "hungry": hungry, "snacked": snacked, "stomach": stomach, "lesson_done": lesson_done, "meditated": meditated, "entered_mine": entered_mine, "mined": mined, "picked": picked, "pickaxe_hidden": pickaxe_hidden, "field_event": field_event, "intro": intro}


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
