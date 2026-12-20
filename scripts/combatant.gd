class_name Combatant
extends RefCounted
## Bojovník (hrdina, spojenec i nepřítel): vlastnosti a zdroje.

var id := ""  ## druh nepřítele (CombatData.ENEMIES), u hrdiny prázdné
var name_key := ""
var side := 0  ## 0 = hrdinova strana, 1 = nepřátelé
var mods := {}  ## modifikátory vlastností: sil, obr, odl, int, mdr, cha
var prof := 2  ## bonus dovednosti
var defense := 10
var max_hp := 1
var hp := 1
var max_energy := 0
var energy := 0
var max_mana := 0
var mana := 0
var abilities: Array[String] = []  ## schopnosti do boje, nejvýš 4
var xp := 0  ## zkušenosti za poražení
var level := 1
var cooldowns := {}
var bless := 0  ## zbývající tahy Posily
var statuses := {}  ## stavy jako otrava, omráčení, krvácení (zatím je nic nezpůsobuje)
var initiative := 0
var flee_dc := 10  ## obtížnost útěku před tímto nepřítelem (d20 + Obratnost)
var meditated := false  ## dnes už použil Meditaci (první použití za den dá energii)
var casts := {}  ## kolikrát použil schopnost (odemykání Bouře)
var hits_taken := 0  ## zásahy, které dostal od posledního opotřebení vybavení
var strike_sil := 0
var elem := ""  ## živel nepřítele (slabina proti protilehlému)
var resist := {}  ## odolnost nepřítele: živel -> podíl (0.5 = polovina)
var ward := 0  ## zbývající tahy Vodního štítu (odolnost WARD proti všem živlům)
var guard := 0  ## zbývající tahy Kamenné kůže
var guard_def := 0  ## Obrana navíc z Kamenné kůže
const WARD := 0.5


## Obrana i s Kamennou kůží.
func armor() -> int:
	return defense + (guard_def if guard > 0 else 0)  ## Síla navíc při Úderu z krumpáče (zásah i poškození)


func mod(stat: String) -> int:
	return mods.get(stat, 0)


## Odolnost proti živlu: vlastní (nepřítel) nebo nasazená schopnost toho živlu, platí nejvyšší.
func resist_of(e: String) -> float:
	var r: float = maxf(resist.get(e, 0.0), WARD if ward > 0 else 0.0)
	for id in abilities:
		var ab: Dictionary = CombatData.ABILITIES.get(id, {})
		if ab.get("elem", "") == e:
			r = maxf(r, ab.get("resist", 0.0))
	return r


func alive() -> bool:
	return hp > 0


static func from_enemy(id: String) -> Combatant:
	var d: Dictionary = CombatData.ENEMIES[id]
	var c := Combatant.new()
	c.id = id
	c.name_key = d.name
	c.side = 1
	c.mods = d.mods.duplicate()
	c.prof = d.prof
	c.defense = d.defense
	c.max_hp = d.hp
	c.hp = d.hp
	c.max_energy = d.energy
	c.energy = d.energy
	c.max_mana = d.mana
	c.mana = d.mana
	c.abilities.assign(d.abilities)
	c.xp = d.xp
	c.flee_dc = d.get("flee_dc", 10)
	c.elem = d.get("elem", "")
	c.resist = d.get("resist", {})
	return c
