extends Node

# Prototype audio manager.
# Audio is cached under user://audio_cache on first run, then reused offline.

const CACHE_DIR := "user://audio_cache"
const MUSIC_VOLUME_DB := -14.0
const DEFAULT_SFX_VOLUME_DB := -6.0

const DOWNLOADS := [
	{
		"key": "music_old_tower_inn",
		"url": "https://opengameart.org/sites/default/files/The_Old_Tower_Inn.mp3",
		"file": "The_Old_Tower_Inn.mp3",
		"type": "mp3"
	},
	{
		"key": "blade_01",
		"url": "https://raw.githubusercontent.com/lavenderdotpet/CC0-Public-Domain-Sounds/main/80-CC0-RPG-SFX/blade_01.ogg",
		"file": "blade_01.ogg",
		"type": "ogg"
	},
	{
		"key": "blade_02",
		"url": "https://raw.githubusercontent.com/lavenderdotpet/CC0-Public-Domain-Sounds/main/80-CC0-RPG-SFX/blade_02.ogg",
		"file": "blade_02.ogg",
		"type": "ogg"
	},
	{
		"key": "blade_03",
		"url": "https://raw.githubusercontent.com/lavenderdotpet/CC0-Public-Domain-Sounds/main/80-CC0-RPG-SFX/blade_03.ogg",
		"file": "blade_03.ogg",
		"type": "ogg"
	},
	{
		"key": "creature_hurt_01",
		"url": "https://raw.githubusercontent.com/lavenderdotpet/CC0-Public-Domain-Sounds/main/80-CC0-RPG-SFX/creature_hurt_01.ogg",
		"file": "creature_hurt_01.ogg",
		"type": "ogg"
	},
	{
		"key": "creature_hurt_02",
		"url": "https://raw.githubusercontent.com/lavenderdotpet/CC0-Public-Domain-Sounds/main/80-CC0-RPG-SFX/creature_hurt_02.ogg",
		"file": "creature_hurt_02.ogg",
		"type": "ogg"
	},
	{
		"key": "creature_die_01",
		"url": "https://raw.githubusercontent.com/lavenderdotpet/CC0-Public-Domain-Sounds/main/80-CC0-RPG-SFX/creature_die_01.ogg",
		"file": "creature_die_01.ogg",
		"type": "ogg"
	},
	{
		"key": "item_coins_01",
		"url": "https://raw.githubusercontent.com/lavenderdotpet/CC0-Public-Domain-Sounds/main/80-CC0-RPG-SFX/item_coins_01.ogg",
		"file": "item_coins_01.ogg",
		"type": "ogg"
	},
	{
		"key": "item_coins_02",
		"url": "https://raw.githubusercontent.com/lavenderdotpet/CC0-Public-Domain-Sounds/main/80-CC0-RPG-SFX/item_coins_02.ogg",
		"file": "item_coins_02.ogg",
		"type": "ogg"
	},
	{
		"key": "item_coins_03",
		"url": "https://raw.githubusercontent.com/lavenderdotpet/CC0-Public-Domain-Sounds/main/80-CC0-RPG-SFX/item_coins_03.ogg",
		"file": "item_coins_03.ogg",
		"type": "ogg"
	},
	{
		"key": "item_coins_04",
		"url": "https://raw.githubusercontent.com/lavenderdotpet/CC0-Public-Domain-Sounds/main/80-CC0-RPG-SFX/item_coins_04.ogg",
		"file": "item_coins_04.ogg",
		"type": "ogg"
	}
]

const SFX_GROUPS := {
	"player_attack": ["blade_01", "blade_02", "blade_03"],
	"enemy_attack": ["blade_02", "blade_03"],
	"player_hurt": ["creature_hurt_01"],
	"enemy_hurt": ["creature_hurt_02"],
	"enemy_die": ["creature_die_01"],
	"gold_pickup": ["item_coins_01", "item_coins_02"],
	"gold_deposit": ["item_coins_03", "item_coins_04"]
}

const SFX_VOLUME_DB := {
	"player_attack": -8.0,
	"enemy_attack": -8.0,
	"player_hurt": -6.0,
	"enemy_hurt": -7.0,
	"enemy_die": -5.0,
	"gold_pickup": -5.0,
	"gold_deposit": -3.5
}

var _streams: Dictionary = {}
var _download_queue: Array = []
var _current_download: Dictionary = {}
var _request: HTTPRequest
var _music_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_cursor := 0

func _ready() -> void:
	var user_dir := DirAccess.open("user://")
	if is_instance_valid(user_dir):
		user_dir.make_dir_recursive("audio_cache")

	_music_player = AudioStreamPlayer.new()
	_music_player.name = "MusicPlayer"
	_music_player.volume_db = -40.0
	add_child(_music_player)

	for i in range(8):
		var player := AudioStreamPlayer.new()
		player.name = "SFXPlayer%d" % i
		player.volume_db = DEFAULT_SFX_VOLUME_DB
		add_child(player)
		_sfx_players.append(player)

	_request = HTTPRequest.new()
	_request.name = "AudioDownloader"
	_request.timeout = 30.0
	add_child(_request)
	_request.request_completed.connect(_on_request_completed)

	_prepare_audio()

func _prepare_audio() -> void:
	for entry in DOWNLOADS:
		var path := CACHE_DIR.path_join(String(entry["file"]))
		if FileAccess.file_exists(path):
			_load_cached_stream(entry, path)
		else:
			_download_queue.append(entry)

	_try_start_music()
	_begin_next_download()

func _begin_next_download() -> void:
	if not _current_download.is_empty() or _download_queue.is_empty():
		return

	_current_download = _download_queue.pop_front()
	var error := _request.request(String(_current_download["url"]))
	if error != OK:
		push_warning("Audio download could not start: %s" % String(_current_download["file"]))
		_current_download = {}
		_begin_next_download()

func _on_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if _current_download.is_empty():
		return

	var entry := _current_download
	_current_download = {}

	if result == HTTPRequest.RESULT_SUCCESS and response_code >= 200 and response_code < 300 and not body.is_empty():
		var path := CACHE_DIR.path_join(String(entry["file"]))
		var file := FileAccess.open(path, FileAccess.WRITE)
		if is_instance_valid(file):
			file.store_buffer(body)
			file.close()
			_load_cached_stream(entry, path)
			if String(entry["key"]) == "music_old_tower_inn":
				_try_start_music()
		else:
			push_warning("Could not write audio cache file: %s" % path)
	else:
		push_warning("Audio download failed (%d): %s" % [response_code, String(entry["file"])])

	_begin_next_download()

func _load_cached_stream(entry: Dictionary, path: String) -> void:
	var stream: AudioStream
	match String(entry["type"]):
		"mp3":
			var mp3 := AudioStreamMP3.load_from_file(path)
			if is_instance_valid(mp3):
				mp3.loop = true
				stream = mp3
		"ogg":
			var ogg := AudioStreamOggVorbis.load_from_file(path)
			if is_instance_valid(ogg):
				stream = ogg

	if is_instance_valid(stream):
		_streams[String(entry["key"])] = stream

func _try_start_music() -> void:
	if not is_instance_valid(_music_player) or _music_player.playing:
		return
	var stream = _streams.get("music_old_tower_inn")
	if stream == null:
		return

	_music_player.stream = stream
	_music_player.volume_db = -40.0
	_music_player.play()
	var fade := create_tween()
	fade.tween_property(_music_player, "volume_db", MUSIC_VOLUME_DB, 2.2)

func play_sfx(event_name: StringName) -> void:
	if _sfx_players.is_empty():
		return
	var choices: Array = SFX_GROUPS.get(String(event_name), [])
	if choices.is_empty():
		return

	var available: Array[String] = []
	for key in choices:
		if _streams.has(String(key)):
			available.append(String(key))
	if available.is_empty():
		return

	var chosen_key := available[randi() % available.size()]
	var player := _sfx_players[_sfx_cursor]
	_sfx_cursor = (_sfx_cursor + 1) % _sfx_players.size()
	player.stop()
	player.stream = _streams[chosen_key]
	player.volume_db = float(SFX_VOLUME_DB.get(String(event_name), DEFAULT_SFX_VOLUME_DB))
	player.pitch_scale = randf_range(0.97, 1.03)
	player.play()

func set_music_volume_db(value: float) -> void:
	if is_instance_valid(_music_player):
		_music_player.volume_db = value

func stop_music(fade_seconds := 0.6) -> void:
	if not is_instance_valid(_music_player) or not _music_player.playing:
		return
	var fade := create_tween()
	fade.tween_property(_music_player, "volume_db", -40.0, maxf(0.01, fade_seconds))
	fade.tween_callback(_music_player.stop)
