class_name Mining
extends RefCounted
## Logika těžby jednoho ložiska bez UI. Čísla rozhodnutá 5. 12. 2026 (docs: Těžba, Těžba, issue #41).
## Pozice na liště jsou 0..1. Zóna je zelená, "těsně vedle" je pásmo široké jako polovina zóny po obou stranách.
## Ložisko má odolnost, každý úder ji sníží, při 0 se vytěží. Každý úder stojí 1 energii.

const ZONE := [0.10, 0.25]  ## šířka zóny na úrovni těžby 1 a 10
const CROSS_TIME := [1.0, 1.6]  ## s na přejetí lišty na úrovni těžby 1 a 10
const INT_ZONE := 0.02  ## + šířka zóny za bod Inteligence (uživatel 9. 12. 2026, dřív Síla)
const STRENGTH_FREE := 1  ## = počáteční Síla v hero.gd (hlídá test_salvage; preload hero.gd by rozbil testy bez autoloadů); úder ubere ložisku o 1 víc za každý bod nad ni (uživatel 9. 12. 2026)
const DEX_SLOW := 0.03  ## o tolik pomaleji jede ukazatel za kladný bod Obratnosti (docs: další plány 2.1)
const MAX_ZONE := 0.4
const RAT_BASE := 0.05  ## výchozí šance (začátečnická oblast)
const RAT_PER_MISS := 0.20
const RAT_MAX := 0.8

var mining_level: int
var zone: float
var cross_time: float
var center: float  ## střed zóny pro aktuální úder
var results: Array[String] = []
var resistance := 5  ## zbývající odolnost ložiska
var ore_yield := 2  ## kusů mědi z vytěženého ložiska
var strike_bonus := 0  ## o kolik víc ubere každý úder (Síla)
var rat_base := RAT_BASE
var perks: Array = []  ## schopnosti stromu Těžby (Hero.mine_perks), které mění minihru
var hero: Combatant  ## když je zadaný, každý úder mu vezme 1 energii a těžba končí s jeho energií
var rng: RandomNumberGenerator


static func strength_strike(sil: int) -> int:
	return maxi(0, sil - STRENGTH_FREE)


func _init(level: int, strength_mod: int, rng_: RandomNumberGenerator = null, resist_range := Vector2i(3, 8), zone_bonus := 0.0, int_mod := 0) -> void:
	rng = rng_ if rng_ else RandomNumberGenerator.new()
	mining_level = maxi(level, 1)  # úroveň s krumpáčem může být nad 10, úder pak ubere víc
	var t := (mini(mining_level, 10) - 1) / 9.0
	zone = clampf(lerpf(ZONE[0], ZONE[1], t) + INT_ZONE * int_mod + zone_bonus, 0.02, MAX_ZONE)
	cross_time = lerpf(CROSS_TIME[0], CROSS_TIME[1], t)
	strike_bonus = strength_strike(strength_mod)
	resistance = rng.randi_range(resist_range.x, resist_range.y)
	_new_zone()


## Pozice ukazatele v čase (běhá tam a zpět).
func pointer(time: float) -> float:
	var p := fmod(time / cross_time, 2.0)
	return p if p <= 1.0 else 2.0 - p


func judge(pos: float) -> String:
	var d := absf(pos - center)
	if d <= zone / 2:
		return "hit"
	if d <= zone:
		return "near"
	return "miss"


## O kolik úder ubere odolnost: mimo těžba / 2 (aspoň 1), vedle těžba, zásah těžba + 2. Volá se až po zapsání úderu do results.
func reduction(result: String) -> int:
	var n: int = {"hit": mining_level + 2, "near": mining_level}.get(result, maxi(1, mining_level / 2)) + strike_bonus
	return n * 3 / 2 if "strong_arm" in perks and results.size() == 1 else n  # Silná ruka: první úder o polovinu víc


func strike(pos: float) -> String:
	if done():
		return ""
	var r := judge(pos)
	results.append(r)
	resistance -= reduction(r)
	if hero:
		hero.energy -= 1
	if not done():
		_new_zone()
	return r


func broken() -> bool:
	return resistance <= 0


## Konec těžby: ložisko povoleno, nebo hrdinovi došla energie.
func done() -> bool:
	return broken() or (hero != null and hero.energy <= 0)


func ore() -> int:
	if not broken():
		return 0
	var n := ore_yield
	if "steady_vein" in perks and misses() == 0:  # Pevná žíla
		n += ore_yield / 4
	if "vein_master" in perks and results.count("hit") == results.size():  # Mistr žíly
		n += ore_yield / 3
	return n


func misses() -> int:
	return results.count("miss")


func rat_chance() -> float:
	if "quiet_dig" in perks:  # Tiché kopání: jen za údery mimo, a to napůl
		return minf(RAT_MAX, RAT_PER_MISS / 2 * misses())
	return minf(RAT_MAX, rat_base + RAT_PER_MISS * misses())


func rat_appears() -> bool:
	return broken() and rng.randf() < rat_chance()


## Nová poloha zóny, celá i s pásmem "těsně vedle" na liště.
func _new_zone() -> void:
	center = rng.randf_range(zone, 1.0 - zone)
