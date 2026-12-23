extends "res://src/gameplay/gameplay_runtime_original.gd"

## Waves and set-piece events of original campaigns. A node may list `waves`:
## once a fight is won the camera walks to the next stand and the next wave
## starts, without any cut. A wave can hold spawns, an islander, items, a
## blackout ("dark") or a menace: something that must be shot apart in time.

const MENACE_TARGET := "bt_target"

var waves: Array = []
var wave_spawns: Array = []
var wave_time: float = 0.0
var wave_lead: float = 0.0
var menace: Node3D
var menace_data: Dictionary = {}
var menace_targets: Array[Node3D] = []
var menace_age: float = 0.0
var champion: Node3D
var dark: bool = false
var daylight: float = 1.0
var muzzle: float = 0.0
var event_label: Label


func _load_campaign() -> void:
	super._load_campaign()
	if not _is_original():
		return
	environment_asset_library.destructibles[MENACE_TARGET] = {"intact": "res://assets/black_tide/target.png", "world_scale": 1.0}
	environment_asset_library.destructibles["bt_crate"] = {"intact": "res://assets/black_tide/supply_crate.png", "world_scale": 0.9}
	event_label = _hud_label(Vector2(340.0, 516.0), Vector2(600.0, 44.0), 26, Color("#ff8a5a"))
	event_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func _begin_chapter(index: int) -> void:
	_end_wave()
	waves = []
	super._begin_chapter(index)


func _enter_node(node_id: String) -> void:
	_end_wave()
	super._enter_node(node_id)
	waves = (current_node.get("waves", []) as Array).duplicate() if _is_original() else []


func _update_node(delta: float) -> void:
	if _is_original():
		_update_wave(delta)
	super._update_node(delta)


## The arcade flow asks to leave as soon as nothing hostile is left.
func _finish_node() -> void:
	if _is_original() and state == "node":
		if not wave_spawns.is_empty() or menace != null or wave_time < wave_lead:
			return
		if not waves.is_empty():
			_start_wave(waves.pop_front())
			return
		_end_wave()
	super._finish_node()


static func wave_walk(from: Vector3, speed: Vector3, aim: Vector3, wave: Dictionary) -> CameraWalkScript:
	var at := wave.get("stand", [from.x, from.y, from.z]) as Array
	var look := wave.look as Array
	var stand := Vector3(at[0], at[1], at[2])
	var way := Vector3(look[0], look[1], look[2]) - stand
	var seconds := maxf(from.distance_to(stand) / WALK_SPEED * 1.5, aim.angle_to(way) * 0.62) + 0.5
	return CameraWalkScript.new(from, speed, aim, [{"time": float(wave.get("seconds", seconds)), "position": stand, "aim": way}])


func _start_wave(wave: Dictionary) -> void:
	_end_wave()
	if active_civilian != null and is_instance_valid(active_civilian) and not bool(active_civilian.get_meta("dead", false)):
		_rescue_civilian(active_civilian)
	node_clear_elapsed = 0.0
	wave_time = 0.0
	_start_walk(wave_walk(camera_3d.position, walk.speed_at(walk_time), -camera_3d.basis.z, wave))
	# Long enough to arrive, even when nothing waits there.
	wave_lead = walk.duration * 0.8
	# Pursuit speed is planned against the end of the current camera move.
	rail_duration = node_elapsed + walk.duration + 8.0
	wave_spawns = (wave.get("spawns", []) as Array).duplicate()
	if wave.has("dialogue"):
		_set_subtitle(str(wave.dialogue), 3.4)
	objective_label.text = _safe_ui_text(str(wave.get("objective", current_node.get("objective", ""))))
	if wave.has("civilian"):
		_spawn_civilian(wave.civilian)
	for item: Dictionary in wave.get("breakables", []):
		_spawn_breakable(item)
	for item: Dictionary in wave.get("pickups", []):
		_spawn_pickup(item)
	if bool(wave.get("dark", false)):
		dark = true
		daylight = scenery.environment.tonemap_exposure
		_play_sfx("danger")
	if wave.has("menace"):
		_start_menace(wave.menace)


func _end_wave() -> void:
	if dark and is_instance_valid(scenery):
		scenery.environment.tonemap_exposure = daylight
	dark = false
	wave_spawns = []
	wave_lead = 0.0
	menace_data = {}
	menace_targets.clear()
	if is_instance_valid(menace):
		menace.queue_free()
	menace = null
	if champion != null:
		boss_panel.visible = false
	champion = null
	if event_label != null:
		event_label.text = ""


func _update_wave(delta: float) -> void:
	wave_time += delta
	while not wave_spawns.is_empty():
		var spawn := wave_spawns[0] as Dictionary
		var at := spawn.position as Array
		var way := (Vector3(at[0], EYE, at[2]) - camera_3d.position).normalized()
		# Nobody may step out of a wall the camera has not turned to yet.
		if wave_time < float(spawn.delay) or (way.dot(-camera_3d.basis.z) < 0.78 and wave_time < walk.duration):
			break
		wave_spawns.pop_front()
		_spawn_enemy(spawn)
	if menace != null:
		_update_menace(delta)


func _update_camera_rail(delta: float) -> void:
	super._update_camera_rail(delta)
	if dark and is_instance_valid(scenery):
		muzzle = maxf(0.0, muzzle - delta)
		var lit := 0.62 if bool(configuration.get("reduced_flashes", false)) else 1.0
		scenery.environment.tonemap_exposure = daylight * (lit if muzzle > 0.0 else move_toward(scenery.environment.tonemap_exposure / daylight, 0.26, delta * 4.0))


func _attempt_shot(player_index: int, screen_position: Vector2) -> void:
	var before := int(players[player_index].shots) if player_index >= 0 and player_index < players.size() else 0
	super._attempt_shot(player_index, screen_position)
	if dark and int(players[player_index].shots) != before:
		muzzle = 0.07


# --- Menace: shoot every mark before it arrives --------------------------------

func _start_menace(data: Dictionary) -> void:
	menace_data = data
	menace_age = 0.0
	menace = BlackTideSetsScript.new()
	menace.menace(str(data.kind))
	world_root.add_child(menace)
	menace.position = _menace_place(0.0)
	for index in (data.marks as Array).size():
		var mark := data.marks[index] as Array
		_spawn_breakable({
			"id": "%s_mark_%d" % [current_node_id, index], "asset": MENACE_TARGET, "health": 1, "score": 150, "pickup": "",
			"position": [0, 0, 0], "blocks_enemy_motion": false, "persist_broken_visual": false,
		})
		var target := active_actors[-1]
		target.set_meta("mark", Vector3(mark[0], mark[1], mark[2]))
		target.position = menace.position + target.get_meta("mark")
		menace_targets.append(target)
	_play_sfx("danger")


func _menace_place(progress: float) -> Vector3:
	var from := menace_data.from as Array
	var start := Vector3(from[0], from[1], from[2])
	# It starts slowly and stops an arm's length from the player.
	var end := walk.position_at(walk.duration) + (start - walk.position_at(walk.duration)).normalized() * 2.6
	return start.lerp(end, pow(progress, 1.7))


func _update_menace(delta: float) -> void:
	menace_age += delta
	var seconds := float(menace_data.seconds)
	menace.position = _menace_place(clampf(menace_age / seconds, 0.0, 1.0))
	var left := 0
	for target: Node3D in menace_targets:
		if is_instance_valid(target) and not bool(target.get_meta("dead", false)):
			left += 1
			target.position = menace.position + target.get_meta("mark")
	event_label.text = _tr("DÉTRUISEZ LES CIBLES : %d  —  %.1f s", "SHOOT THE MARKS: %d  —  %.1f s") % [left, maxf(0.0, seconds - menace_age)]
	if left == 0:
		branch_success = true
		_set_subtitle(str(menace_data.win), 2.4)
		_add_score(_first_active_player(), 500, _tr("DANGER ÉCARTÉ", "DANGER AVERTED"))
		_drop_menace()
	elif menace_age >= seconds:
		branch_success = false
		_set_subtitle(str(menace_data.lose), 2.4)
		for index in players.size():
			_damage_player(index, 1, "hazard")
		for target: Node3D in menace_targets:
			if is_instance_valid(target) and not bool(target.get_meta("dead", false)):
				active_actors.erase(target)
				target.queue_free()
		_drop_menace()


func _drop_menace() -> void:
	for index in 6:
		_spawn_impact(menace.global_position + Vector3((index % 3 - 1) * 1.1, index * 0.35 - 0.6, 0.8), "armor")
	_play_sfx("hit")
	var falling := menace.create_tween().set_parallel().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	falling.tween_property(menace, "position:y", menace.position.y - 9.0, 0.8)
	falling.tween_property(menace, "rotation", Vector3(-0.7, 0.3, 0.5), 0.8)
	falling.chain().tween_callback(menace.queue_free)
	menace = null
	menace_targets.clear()
	event_label.text = ""
	# The way must be clear before the camera walks through it.
	wave_lead = maxf(wave_lead, wave_time + 0.7)


## A crate shot later must not undo the switch that opened the way.
func _kill_actor(actor: Node3D, player_index: int, award: bool) -> void:
	var thrown := destroyed_breakable_id
	super._kill_actor(actor, player_index, award)
	if _is_original() and thrown == str((current_node.get("breakable", {}) as Dictionary).get("asset", "-")):
		destroyed_breakable_id = thrown


## An empty reward is no reward: marks and levers are not medals.
func _apply_pickup(pickup: String, player_index: int) -> void:
	if not (_is_original() and pickup.is_empty()):
		super._apply_pickup(pickup, player_index)


# --- Entrances and champions ---------------------------------------------------

func _spawn_enemy(spawn: Dictionary) -> Node3D:
	var actor := super._spawn_enemy(spawn)
	if not _is_original() or actor == null:
		return actor
	var sprite := actor.get_node_or_null("Sprite3D") as Sprite3D
	if sprite != null and float((spawn.position as Array)[1]) < 0.1:
		# They climb out of the ground, the water or the dark, never pop in.
		var height := sprite.position.y
		sprite.position.y = height - 2.0
		sprite.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT).tween_property(sprite, "position:y", height, 0.4)
	var title := str(_campaign_actor(str(spawn.actor)).get("champion", ""))
	if not title.is_empty():
		champion = actor
		boss_panel.visible = true
		boss_name_label.text = _safe_ui_text(title)
		boss_weak_label.text = _safe_ui_text(str(_campaign_actor(str(spawn.actor)).get("weak_hint", "")))
		boss_weakpoint_texture.texture = null
		boss_health_bar.max_value = float(actor.get_meta("health"))
		_play_sfx("danger")
	return actor


func _update_hud() -> void:
	super._update_hud()
	if champion == null:
		return
	var standing: bool = is_instance_valid(champion) and not bool(champion.get_meta("dead", false))
	boss_panel.visible = standing
	if standing:
		boss_health_bar.value = float(champion.get_meta("health"))
	else:
		champion = null

