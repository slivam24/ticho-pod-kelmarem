extends SceneTree
## Vlastní zvukové efekty (syntéza, CC0 jako zbytek vlastní práce): godot --headless --path . -s res://tools/own_sfx.gd
## Vytvoří WAV do assets/own/sfx/: door (dřevěné dveře), locked (zamčeno, cvaknutí závory), talk (oslovení postavy), quest_new (nový úkol), goal_done (splněný cíl).

const RATE := 22050


## samples: funkce t -> hodnota -1..1, délka v sekundách
func make(name: String, length: float, f: Callable) -> void:
	var data := PackedByteArray()
	data.resize(int(RATE * length) * 2)
	for i in int(RATE * length):
		var v := clampf(f.call(float(i) / RATE), -1.0, 1.0)
		data.encode_s16(i * 2, int(v * 32000))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.data = data
	wav.save_to_wav("res://assets/own/sfx/%s.wav" % name)


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute("res://assets/own/sfx")
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var noise := PackedFloat32Array()
	for i in RATE:
		noise.append(rng.randf_range(-1, 1))
	# dveře: krátké vrznutí (klesající pila) a dutý úder
	make("door", 0.32, func(t: float) -> float:
		var creak := 0.0
		if t < 0.16:
			var fr := 420.0 - 900.0 * t
			creak = (fmod(t * fr, 1.0) * 2.0 - 1.0) * 0.18 * sin(PI * t / 0.16) * (0.6 + 0.4 * sin(TAU * 31.0 * t))
		var thud := 0.0
		if t > 0.14:
			var u := t - 0.14
			thud = (sin(TAU * 85.0 * u) * 0.7 + noise[int(t * RATE) % RATE] * 0.25) * exp(-u * 22.0)
		return creak + thud)
	# zamčeno: dvě kovová cvaknutí
	make("locked", 0.22, func(t: float) -> float:
		var v := 0.0
		for s in [0.0, 0.1]:
			var u: float = t - s
			if u >= 0.0:
				v += (sin(TAU * 1250.0 * u) * 0.4 + sin(TAU * 1870.0 * u) * 0.25 + noise[int(t * RATE) % RATE] * 0.3) * exp(-u * 60.0)
		return v)
	# oslovení: měkké dvojité pípnutí
	make("talk", 0.11, func(t: float) -> float:
		var fr := 640.0 if t < 0.05 else 820.0
		var u := fmod(t, 0.05)
		return sin(TAU * fr * t) * 0.35 * exp(-u * 45.0) * minf(1.0, u * 400.0))
	# nový úkol: tři stoupající tóny (zvonek)
	make("quest_new", 0.42, func(t: float) -> float:
		var v := 0.0
		for n in 3:
			var u: float = t - n * 0.09
			if u >= 0.0:
				var fr: float = [523.0, 659.0, 784.0][n]
				v += (sin(TAU * fr * u) * 0.3 + sin(TAU * fr * 2.0 * u) * 0.08) * exp(-u * 9.0) * minf(1.0, u * 300.0)
		return v)
	# splněný cíl úkolu: krátké dvojité cinknutí nahoru
	make("goal_done", 0.3, func(t: float) -> float:
		var v := 0.0
		for n in 2:
			var u: float = t - n * 0.07
			if u >= 0.0:
				var fr: float = [880.0, 1175.0][n]
				v += sin(TAU * fr * u) * 0.28 * exp(-u * 14.0) * minf(1.0, u * 300.0)
		return v)
	quit()
