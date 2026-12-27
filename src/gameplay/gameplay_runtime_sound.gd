extends "res://src/gameplay/gameplay_runtime_events.gd"

## Recorded score, places, weather and creatures (tools/audio/compose.py) in place of
## the cues synthesised on the fly, which stay for the interface and the radio.

const SOUNDS := "res://assets/audio/%s.ogg"
const REPLACED: Array[String] = ["shot", "reload", "empty", "hit"]
const THUNDER_DELAY := 0.9
# Shots stay in front of the music without burying it.
const SHOT_VOLUME := -7.0

var weather_player: AudioStreamPlayer
var thunder_player: AudioStreamPlayer
var throats: Array[AudioStreamPlayer] = []
var next_groan: float = 2.0
# Its own dice, so that the encounters stay the same.
var sound_dice := RandomNumberGenerator.new()


func _build_audio() -> void:
	super._build_audio()
	for key: String in REPLACED + ["door"]:
		if not audio_players.has(key):
			audio_players[key] = _create_audio_player("Sfx_" + key, &"Effects")
		audio_players[key].stream = load(SOUNDS % key)
	audio_players["shot"].volume_db = SHOT_VOLUME
	weather_player = _create_audio_player("Weather", &"Ambience")
	thunder_player = _create_audio_player("Thunder", &"Ambience")
	thunder_player.stream = load(SOUNDS % "thunder")
	for index in 4:
		throats.append(_create_audio_player("Throat%d" % index, &"Effects"))


func _release_audio_resources() -> void:
	super._release_audio_resources()
	for player: AudioStreamPlayer in throats + [weather_player, thunder_player]:
		if is_instance_valid(player):
			player.stop()
			player.stream = null


## Starts a loop softly, unless it is already the one playing.
func _loop(player: AudioStreamPlayer, sound: String, volume: float = 0.0) -> void:
	var stream := load(SOUNDS % sound) as AudioStreamOggVorbis
	if player.stream == stream and player.playing:
		return
	stream.loop = true
	player.stream = stream
	player.volume_db = -24.0
	player.play()
	create_tween().tween_property(player, "volume_db", volume, 0.9)


func _music(fight: bool) -> void:
	var mode := str(configuration.get("mode", "arcade"))
	active_music_cue = "music_%s%s" % [mode if _is_original() else "arcade", "_fight" if fight else ""]
	_loop(music_audio_player, active_music_cue, -3.0)


func _set_music_for_chapter(_index: int) -> void:
	_music(false)


func _set_music_for_boss(_boss_id: String) -> void:
	_music(true)


func _start_boss(boss_id: String) -> void:
	super._start_boss(boss_id)
	_music(true)


func _set_ambience_for_style(style: String) -> void:
	active_ambience_cue = "place_" + (style if style in ["garden", "mansion", "sewer", "roof", "laboratory"] else "mansion")


func _build_environment(style: String) -> void:
	super._build_environment(style)
	if is_instance_valid(scenery) and scenery.by_the_sea:
		active_ambience_cue = "place_sea"
	_loop(ambience_audio_player, active_ambience_cue, -2.0)
	var sound := weather_sound()
	if sound.is_empty():
		weather_player.stop()
	else:
		_loop(weather_player, sound, -2.0)
	if is_instance_valid(scenery) and not scenery.thundered.is_connected(_thunder):
		scenery.thundered.connect(_thunder)


func weather_sound() -> String:
	if not is_instance_valid(scenery):
		return ""
	if scenery._rain > 0.0:
		return "place_rain"
	return str({"snow": "place_wind", "ash": "place_wind", "leaves": "place_wind", "embers": "place_fire"}.get(scenery.drift_kind, ""))


func _thunder() -> void:
	if not paused_by_player:
		thunder_player.pitch_scale = sound_dice.randf_range(0.8, 1.15)
		get_tree().create_timer(THUNDER_DELAY).timeout.connect(thunder_player.play)


func _process(delta: float) -> void:
	super._process(delta)
	if not session_started or paused_by_player:
		return
	next_groan -= delta
	if next_groan <= 0.0:
		next_groan = sound_dice.randf_range(1.4, 3.6)
		var near := _creatures()
		if not near.is_empty():
			_utter("groan", 4, near[sound_dice.randi() % near.size()])


func _creatures() -> Array[Node3D]:
	var found: Array[Node3D] = []
	for actor: Node3D in active_actors:
		if is_instance_valid(actor) and str(actor.get_meta("role", "")) in ["enemy", "boss"] and not bool(actor.get_meta("dead", false)):
			found.append(actor)
	return found


## Bigger bodies speak lower; far ones are quieter.
func _utter(kind: String, variants: int, actor: Node3D) -> void:
	for player: AudioStreamPlayer in throats:
		if not player.playing:
			var size := 1.5 if str(actor.get_meta("role", "")) == "boss" else 1.0
			player.stream = load(SOUNDS % (kind + str(sound_dice.randi() % variants)))
			player.pitch_scale = sound_dice.randf_range(0.88, 1.16) / size
			player.volume_db = clampf(-actor.global_position.distance_to(camera_3d.global_position) * 0.7, -14.0, 0.0)
			player.play()
			return


func _play_sfx(key: String) -> void:
	super._play_sfx(key)
	if key == "danger":
		var near := _creatures()
		near.sort_custom(func(a: Node3D, b: Node3D) -> bool: return a.global_position.distance_squared_to(camera_3d.global_position) < b.global_position.distance_squared_to(camera_3d.global_position))
		if not near.is_empty():
			_utter("snarl", 3, near[0])


func _kill_actor(actor: Node3D, player_index: int, award: bool) -> void:
	if is_instance_valid(actor) and str(actor.get_meta("role", "")) in ["enemy", "boss"] and not bool(actor.get_meta("dead", false)):
		_utter("dying", 3, actor)
	super._kill_actor(actor, player_index, award)
