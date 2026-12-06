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


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_music.volume_db = -8.0
	add_child(_music)
	for i in SFX_PLAYERS:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_sfx.append(p)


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
