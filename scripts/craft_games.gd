class_name CraftGames
extends RefCounted
## Minihry výroby bez UI (docs: inventar-a-vyroba, Výroba). Každá se krokuje step(dt, input) a vrátí přesnost 0 až 1.
## input: {"held": bool (tlačítko drženo), "pressed": bool (stisk v tomto kroku), "arrow": int (0 až 3 nebo -1), "dy": float (-1 až 1)}.
## Úroveň Výroby zvětší okna minihry o 4 % za úroveň, vlastnost minihry o 2 % za bod modifikátoru (docs: další plány 2.1).
## narrow zúží okno (Žár u vaření, hotové kusy v dávce).

var level := 1
var rng: RandomNumberGenerator
var time := 0.0
var duration := 1.0
var done := false
var bonus := 0.0  ## z vlastnosti minihry
var narrow := 1.0

## Vlastnost, která zvětšuje okno minihry (docs: další plány 2.1).
const STAT := {"drum": "mdr", "heat": "odl", "tension": "sil", "ring": "int", "stitch": "obr"}
## Minihry kapitoly 2 zatím převezmou mechaniku a obrázky stávajících, mají vlastní nápovědu (shortcut: vlastní obrázky a pravidla až po hraní).
const BASE := {"carve": "stitch", "chop": "tension", "drops": "ring", "split": "drum"}
const STAT_BONUS := 0.02


func _init(level_ := 1, rng_: RandomNumberGenerator = null) -> void:
	level = clampi(level_, 1, 10)
	rng = rng_ if rng_ else RandomNumberGenerator.new()


func grow() -> float:
	return maxf(0.5, 1.0 + 0.04 * level + bonus) * narrow


func step(_dt: float, _input: Dictionary) -> void:
	pass


func accuracy() -> float:
	return 0.0


## Úspěšnost dosud (pro průběžný ukazatel), 0 až 1.
func so_far() -> float:
	return accuracy()


func total_time() -> float:
	return duration


static func _avg(scores: Array[float]) -> float:
	var total := 0.0
	for x in scores:
		total += x
	return total / maxf(1.0, scores.size())


static func make(kind: String, level_ := 1, rng_: RandomNumberGenerator = null, narrow_ := 1.0, stat_mod := 0) -> CraftGames:
	var g: CraftGames
	match kind:
		"drum": g = Drum.new(level_, rng_)
		"heat": g = Heat.new(level_, rng_)
		"tension": g = Tension.new(level_, rng_)
		"ring": g = Ring.new(level_, rng_)
		_: g = Stitch.new(level_, rng_)
	g.bonus = STAT_BONUS * stat_mod
	g.narrow = narrow_
	if g is Heat:
		g.half_width = 0.12 * g.grow()
	return g


## Buben (vydělávání kůže): šest pulzů, stisk v okamžiku, kdy se kruh zavře. Přesnost = průměr zásahů.
class Drum extends CraftGames:
	const PULSES := 6
	const PULSE_TIME := 1.2
	const CLOSE_AT := 1.0
	var scores: Array[float] = []
	var pressed_in := -1

	func _init(level_ := 1, rng_: RandomNumberGenerator = null) -> void:
		super(level_, rng_)
		duration = PULSES * PULSE_TIME

	func pulse() -> int:
		return mini(int(time / PULSE_TIME), PULSES - 1)

	func window() -> float:
		return 0.35 * grow()

	func step(dt: float, input: Dictionary) -> void:
		if done:
			return
		if input.get("pressed", false) and pressed_in != pulse():
			pressed_in = pulse()
			var d := absf(fmod(time, PULSE_TIME) - CLOSE_AT)
			while scores.size() < pulse():
				scores.append(0.0)
			scores.append(maxf(0.0, 1.0 - d / window()))
		time += dt
		if time >= duration:
			done = true

	func accuracy() -> float:
		var total := 0.0
		for s in scores:
			total += s
		return total / PULSES

	func so_far() -> float:
		return CraftGames._avg(scores)


## Žár (tavení, vaření): držení přidává žár, puštění ho snižuje, 8 s udržet ukazatel v pásmu. Přesnost = čas v pásmu.
class Heat extends CraftGames:
	var heat := 0.3
	var in_band := 0.0
	var half_width := 0.12

	func _init(level_ := 1, rng_: RandomNumberGenerator = null) -> void:
		super(level_, rng_)
		duration = 8.0
		half_width = 0.12 * grow()

	func step(dt: float, input: Dictionary) -> void:
		if done:
			return
		heat = clampf(heat + (0.55 if input.get("held", false) else -0.35) * dt, 0.0, 1.0)
		if absf(heat - 0.55) <= half_width:
			in_band += dt
		time += dt
		if time >= duration:
			done = true

	func accuracy() -> float:
		return clampf(in_band / duration, 0.0, 1.0)

	func so_far() -> float:
		return clampf(in_band / time, 0.0, 1.0) if time > 0.0 else 0.0

	func on_target() -> bool:
		return absf(heat - 0.55) <= half_width


## Napětí (tažení drátu): držení táhne drát a roste napětí, pustit v zelené, 3 tahy s užší zónou. Přetržení tahu = 0.
class Tension extends CraftGames:
	const CENTERS := [0.6, 0.7, 0.8]
	var scores: Array[float] = []
	var tension := 0.0
	var pulling := false

	func _init(level_ := 1, rng_: RandomNumberGenerator = null) -> void:
		super(level_, rng_)
		duration = 12.0

	func pull() -> int:
		return scores.size()

	func zone() -> float:
		return (0.16 - 0.03 * pull()) * grow()

	func step(dt: float, input: Dictionary) -> void:
		if done:
			return
		var held: bool = input.get("held", false)
		if held and not pulling:
			pulling = true
			tension = 0.0
		if pulling:
			if held:
				tension += 0.5 * dt
				if tension >= 1.0:  # drát se přetrhl
					scores.append(0.0)
					pulling = false
			else:
				var d := absf(tension - CENTERS[pull()])
				scores.append(maxf(0.0, 1.0 - 0.5 * d / zone()) if d <= zone() else 0.0)
				pulling = false
		time += dt
		if scores.size() >= 3:
			done = true
		elif time >= duration:
			while scores.size() < 3:
				scores.append(0.0)
			done = true

	func accuracy() -> float:
		var total := 0.0
		for s in scores:
			total += s
		return total / 3.0

	func so_far() -> float:
		return CraftGames._avg(scores)


## Kroužek (navíjení prstenu): čtyři šipky se na chvíli ukážou, pak se zadají z paměti. Přesnost = správné šipky.
class Ring extends CraftGames:
	const SHOW_TIME := 2.0
	const ENTER_TIME := 4.0
	var sequence: Array[int] = []
	var entered: Array[int] = []

	func _init(level_ := 1, rng_: RandomNumberGenerator = null) -> void:
		super(level_, rng_)
		duration = SHOW_TIME + ENTER_TIME
		for i in 4:
			sequence.append(rng.randi_range(0, 3))

	func showing() -> bool:
		return time < SHOW_TIME * grow()

	func step(dt: float, input: Dictionary) -> void:
		if done:
			return
		var a: int = input.get("arrow", -1)
		if not showing() and a >= 0 and entered.size() < 4:
			entered.append(a)
		time += dt
		if entered.size() >= 4 or time >= SHOW_TIME * grow() + ENTER_TIME:
			done = true

	func accuracy() -> float:
		var ok := 0
		for i in entered.size():
			if entered[i] == sequence[i]:
				ok += 1
		return ok / 4.0

	func so_far() -> float:
		return accuracy() * 4.0 / maxf(1.0, entered.size())

	func total_time() -> float:
		return SHOW_TIME * grow() + ENTER_TIME


## Steh (šití, oprava): ukazatel jede po křivce stehu a hráč ho šipkami drží na čáře. Přesnost = čas na čáře.
class Stitch extends CraftGames:
	var y := 0.0
	var on_line := 0.0
	var phase := 0.0

	func _init(level_ := 1, rng_: RandomNumberGenerator = null) -> void:
		super(level_, rng_)
		duration = 6.0
		phase = rng.randf_range(0.0, TAU)

	func target() -> float:
		return 0.6 * sin(time * 1.5 + phase)

	func tolerance() -> float:
		return 0.22 * grow()

	func step(dt: float, input: Dictionary) -> void:
		if done:
			return
		y = clampf(y + float(input.get("dy", 0.0)) * 1.8 * dt, -1.0, 1.0)
		if absf(y - target()) <= tolerance():
			on_line += dt
		time += dt
		if time >= duration:
			done = true

	func accuracy() -> float:
		return clampf(on_line / duration, 0.0, 1.0)

	func so_far() -> float:
		return clampf(on_line / time, 0.0, 1.0) if time > 0.0 else 0.0

	func on_target() -> bool:
		return absf(y - target()) <= tolerance()
