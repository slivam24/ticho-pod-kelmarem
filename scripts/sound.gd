extends Node
## Hudba a zvukové efekty (balíček Ninja Adventure, CC0). Hudba hraje dokola, stejná skladba se nerestartuje.

const MUSIC_DIR := "res://assets/ninja/audio/music/%s.ogg"
const SFX_DIR := "res://assets/ninja/audio/sfx/%s.wav"
const OWN_SFX_DIR := "res://assets/own/sfx/%s.wav"  ## vlastní efekty (tools/own_sfx.gd)
const SFX_PLAYERS := 4  ## víc efektů naráz (úder + odměna)

var current := ""  ## jméno hrající skladby
var last_sfx := ""  ## pro testy
var _music := AudioStreamPlayer.new()
var _sfx: Array[AudioStreamPlayer] = []
var music_volume := 1.0  ## 0..1, nastavení v pauze (Esc), ukládá se do user://settings.cfg
var sfx_volume := 1.0
var craft_arrow := true  ## šipka k dalšímu pracovišti po kroku výroby (nastavení hry je ve stejném souboru)
var result_full := true  ## okno výsledku po výrobě, opravě a rozebrání: plné (čeká na Enter) nebo zkrácené (řádek v panelu)
const SETTINGS := "user://settings.cfg"
const MUSIC_DB := -8.0  ## hudba je tišší než efekty


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS) == OK:
		music_volume = clampf(float(cfg.get_value("sound", "music", 1.0)), 0.0, 1.0)
		sfx_volume = clampf(float(cfg.get_value("sound", "sfx", 1.0)), 0.0, 1.0)
		craft_arrow = cfg.get_value("game", "craft_arrow", true) == true
		result_full = cfg.get_value("game", "result_full", true) == true
	add_child(_music)
	for i in SFX_PLAYERS:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_sfx.append(p)
	apply_volume()


## Nastaví hlasitost přehrávačů podle music_volume a sfx_volume.
func apply_volume() -> void:
	_music.volume_db = MUSIC_DB + linear_to_db(maxf(music_volume, 0.001))
	_music.stream_paused = music_volume <= 0.0
	for p in _sfx:
		p.volume_db = linear_to_db(maxf(sfx_volume, 0.001))


## Změní hlasitost (o krok, zůstane 0..1), použije ji a uloží.
func set_volume(music_: float, sfx_: float) -> void:
	music_volume = clampf(snappedf(music_, 0.1), 0.0, 1.0)
	sfx_volume = clampf(snappedf(sfx_, 0.1), 0.0, 1.0)
	apply_volume()
	save_settings()


func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("sound", "music", music_volume)
	cfg.set_value("sound", "sfx", sfx_volume)
	cfg.set_value("game", "craft_arrow", craft_arrow)
	cfg.set_value("game", "result_full", result_full)
	cfg.save(SETTINGS)


func music(name: String) -> void:
	if name == current:
		return
	current = name
	var stream: AudioStreamOggVorbis = load(MUSIC_DIR % name)
	stream.loop = true
	_music.stream = stream
	_music.play()


func sfx(name: String) -> void:
	last_sfx = name
	if sfx_volume <= 0.0:
		return
	for p in _sfx:
		if not p.playing:
			p.stream = load(SFX_DIR % name if ResourceLoader.exists(SFX_DIR % name) else OWN_SFX_DIR % name)
			p.play()
			return


func _exit_tree() -> void:
	_music.stop()
	_music.stream = null  # shortcut: když test skončí hned po spuštění hudby, Godot pořád hlásí "resources still in use" (neškodné), řešit jen kdyby vadilo
	for p in _sfx:
		p.stream = null
