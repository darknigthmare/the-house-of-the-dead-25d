extends "res://src/gameplay/gameplay_runtime_presentation.gd"

## Data-driven layer for original campaigns (see original_campaigns.gd): own actors,
## bosses, endings, combo scoring and adaptive rank. Every override falls back
## to the arcade runtime when the loaded campaign declares nothing.

const OriginalCampaigns := preload("res://src/gameplay/original_campaigns.gd")
const SetsScript := preload("res://src/scenery/saga_sets.gd")
const ArcadePlaces := preload("res://src/scenery/arcade_places.gd")
const LightRigScript := preload("res://src/scenery/light_rig.gd")
const CameraWalkScript := preload("res://src/rail/camera_walk.gd")
const WALK_SPEED := 6.4
const AIRLOCK_SPEED := 3.2
# The place is swapped this far inside the passage, with every wall around the camera.
const SWAP_DEPTH := 1.7
const EYE := 1.7
# Semantic states 0-7 of the arcade runtime mapped to the six authored poses.
const POSE_FRAMES: Array[int] = [0, 1, 0, 2, 3, 4, 5, 5]
const COMBO_STEPS: Array[int] = [5, 12, 25]
const MAX_RANK := 4.0
# Arcade runtime wording -> [French, English] wording for the islanders.
const TEXT_OVERRIDES := {
	"SCIENTIST SAVED": ["INSULAIRE SAUVÉ", "ISLANDER SAVED"],
	"RESCUE FAILED": ["SAUVETAGE MANQUÉ", "RESCUE FAILED"],
	"The scientist is still under visible attack!": ["L'insulaire est toujours attaqué !", "The islander is still under attack!"],
	"Scientist lost! The route has changed.": ["Insulaire perdu...", "Islander lost..."],
	"Thank you! Take the safe route.": ["Merci ! Je file au bateau.", "Thank you! I'm heading for the boat."],
	"Route selected. Moving through the chosen steel door.": ["Le levier cède. La voie est choisie.", "The lever gives. The way is chosen."],
	"The enemy impact gives way beneath the agents!": ["Le sol se dérobe sous le choc !", "The ground gives way under the blow!"],
}
# The saga campaigns have no island.
const SURVIVOR_WORDS := {
	"INSULAIRE": "SURVIVANT", "ISLANDER": "SURVIVOR", "L'insulaire": "Le survivant", "Insulaires": "Survivants", "Insulaire": "Survivant",
	"insulaires": "survivants", "Islanders": "Survivors", "Islander": "Survivor", "islanders": "survivors", "islander": "survivor", "au bateau": "à l'abri", "for the boat": "for cover",
}

var combo: Array[int] = [0, 0]
var best_combo: int = 0
var rank: float = 0.0
var boss_stagger: float = 0.0
var combo_label: Label
var scenery: Node3D
var ready_sets: Dictionary = {}
var light_rig: Node
var walk: CameraWalkScript
var walk_time: float = 0.0
var airlock: Node3D
var airlock_leaves: Array[Node3D] = []
var pending_gate: Dictionary = {}
var sprite_sheets: Array[Resource] = []


func _is_original() -> bool:
	return OriginalCampaigns.LIST.has(str(configuration.get("mode", "")))


func _tr(french: String, english: String) -> String:
	var wording := french if str(configuration.get("language", "fr")) == "fr" else english
	if configuration.get("mode") != "black_tide":
		for word: String in SURVIVOR_WORDS:
			wording = wording.replace(word, SURVIVOR_WORDS[word])
	return wording


func _load_campaign() -> void:
	if not _is_original():
		super._load_campaign()
		return
	var path := OriginalCampaigns.path(str(configuration.mode))
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Original campaign is missing or invalid: %s" % path)
		return
	campaign = parsed as Dictionary
	if str(configuration.get("language", "fr")) == "fr":
		_apply_french(campaign)
	chapters = campaign.get("chapters", []) as Array
	gameplay_support_library.projectiles.merge(campaign.get("projectiles", {}) as Dictionary, true)
	for chapter: Dictionary in chapters:
		for node: Dictionary in chapter.nodes:
			environment_asset_library.nodes[node.id] = node.environment
	for profile: Dictionary in (campaign.actors as Dictionary).values() + (campaign.bosses as Dictionary).values():
		sprite_sheets.append(load(str(profile.texture)))
	var latch := _create_audio_player("Sfx_door", &"Effects")
	latch.stream = ProceduralSfxScript.tone(82.0, 0.42, 0.5, 9.0, 0.62)
	audio_players["door"] = latch
	combo_label = _hud_label(Vector2(178.0, 128.0), Vector2(300.0, 30.0), 20, Color("#ffcf7e"))


func _enter_node(node_id: String) -> void:
	super._enter_node(node_id)
	if _is_original():
		route_label.text = _safe_ui_text(str(current_node.get("name", node_id.trim_prefix("bt_").replace("_", " "))).to_upper())


## Authored 3D sets replace the shared arcade corridor.
func _build_environment(style: String) -> void:
	if not _is_original():
		super._build_environment(style)
		_dress_arcade()
		return
	var previous: Environment = scenery.environment if is_instance_valid(scenery) else null
	EnvironmentSceneLifecycleScript.clear_immediately(world_root)
	environment_scene_profile = environment_asset_library.get_scene_profile(current_node_id, style)
	_set_ambience_for_style(str(environment_scene_profile.style))
	get_viewport().msaa_3d = Viewport.MSAA_2X
	# The horizon and the lighthouse beams reach past the arcade corridor.
	camera_3d.far = 170.0
	scenery = _take_set(current_node_id)
	world_root.add_child(scenery)
	_light_place()
	# The passage must not change colour at the moment the place changes around it.
	if previous != null and airlock != null:
		var blend := scenery.create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
		for property: String in ["ambient_light_color", "ambient_light_energy", "fog_light_color", "fog_density", "tonemap_exposure"]:
			blend.tween_property(scenery.environment, property, scenery.environment.get(property), 1.3).from(previous.get(property))


## The arcade corridor keeps its walkable boxes and blockers, under a 3D set.
func _dress_arcade() -> void:
	var plan := ArcadePlaces.plan(current_node_id)
	if plan.is_empty():
		return
	for child: Node in world_root.get_children():
		if child is WorldEnvironment or child is Light3D:
			child.queue_free()
		elif child is MeshInstance3D and ArcadePlaces.is_kept(child.name):
			child.material_override = SetsScript.surface_of(str(child.get_meta("material_id", "")))
		elif child is MeshInstance3D or child is Sprite3D and child.has_meta("environment_prop_id"):
			child.visible = false
	get_viewport().msaa_3d = Viewport.MSAA_2X
	camera_3d.far = 170.0
	scenery = SetsScript.new()
	scenery.build(current_node_id, plan)
	world_root.add_child(scenery)
	_light_place()


func _light_place() -> void:
	if LightRigScript.too_slow or DisplayServer.get_name() == "headless" or not bool(configuration.get("advanced_graphics", true)):
		return
	if light_rig == null:
		light_rig = LightRigScript.new(camera_3d)
		add_child(light_rig)
	# The rig frees itself on a machine that cannot follow.
	if is_instance_valid(light_rig):
		light_rig.show_place(scenery)


func _take_set(node_id: String) -> Node3D:
	if ready_sets.has(node_id):
		var built := ready_sets[node_id] as Node3D
		ready_sets.erase(node_id)
		return built
	var fresh := SetsScript.new()
	for node: Dictionary in current_chapter.nodes:
		if node.id == node_id:
			fresh.build(node_id, node.get("place", {}) as Dictionary)
	return fresh


## Five acts share the four chapter themes; the last one keeps the finale.
func _set_music_for_chapter(index: int) -> void:
	super._set_music_for_chapter(([0, 1, 2, 0, 3][clampi(index, 0, 4)] as int) if _is_original() else index)


func _begin_chapter(index: int) -> void:
	walk = null
	_free_airlock()
	super._begin_chapter(index)
	if _is_original() and state == "chapter_intro":
		_prepare_sets()


## Builds the act's other places behind its title card, so no doorway ever waits.
func _prepare_sets() -> void:
	_free_ready_sets()
	var chapter := current_chapter
	for node: Dictionary in chapter.nodes:
		await get_tree().process_frame
		if current_chapter != chapter:
			return
		if node.id != current_node_id and not ready_sets.has(node.id):
			ready_sets[node.id] = _take_set(str(node.id))
		# Ambiences are synthesised on first use: do it now, not in a doorway.
		audio_cue_library.build_stream("ambience_%s" % node.style)
	for cue_id: String in ["voice_radio_rogan", "voice_radio_curien", "voice_radio_scientist", "voice_radio_g"]:
		audio_cue_library.build_stream(cue_id)


func _free_ready_sets() -> void:
	for built: Node3D in ready_sets.values():
		built.free()
	ready_sets.clear()


func _free_airlock() -> void:
	if is_instance_valid(airlock):
		airlock.free()
	airlock = null


func _exit_tree() -> void:
	_free_ready_sets()
	super._exit_tree()


# --- One continuous camera move -----------------------------------------------

func _finish_node() -> void:
	super._finish_node()
	if not _is_original() or state != "node_transition":
		return
	route_label.text = _safe_ui_text(_override_text(route_label.text))
	pending_environment_origin = Vector3.ZERO
	pending_gate = scenery.gates[current_node_id]
	_free_airlock()
	airlock = SetsScript.new()
	add_child(airlock)
	airlock.airlock(str(pending_gate.inside))
	airlock.transform = pending_gate.frame
	airlock_leaves = airlock.gates.exit.leaves
	var speed := walk.speed_at(walk_time) if walk != null else Vector3.ZERO
	_start_walk(exit_walk(camera_3d.position, speed, -camera_3d.basis.z, pending_gate))
	state_timer = walk.duration
	var swing := create_tween()
	swing.tween_interval(maxf(0.0, walk.duration - 1.5))
	swing.tween_callback(_open_door.bind(pending_gate.leaves))


func _open_door(leaves: Array[Node3D]) -> void:
	SetsScript.open_gate(leaves, 0.5)
	_play_sfx("door")


func _start_walk(next_walk: CameraWalkScript) -> void:
	walk = next_walk
	walk_time = 0.0


## From wherever the fight ended, through the door, to the middle of the passage.
static func exit_walk(from: Vector3, speed: Vector3, aim: Vector3, gate: Dictionary) -> CameraWalkScript:
	var frame := gate.frame as Transform3D
	var out := -frame.basis.z
	var route: Array[Vector3] = []
	var onward := (frame.origin - from) * Vector3(1, 0, 1)
	onward = onward.normalized()
	for via: Vector3 in gate.via:
		# A quick player may leave before the end of the rail, another one after it.
		if (via - from).dot(onward) > 1.5:
			route.append(via)
	route.append(frame * Vector3(0, EYE, 3.0))
	route.append(frame * Vector3(0, EYE, 0.2))
	route.append(frame * Vector3(0, EYE, -SWAP_DEPTH))
	var stops: Array = []
	# Turning back from a fight at the side or behind takes its time.
	var time := 0.45 + aim.angle_to(onward) * 0.35
	var at := from
	for index in route.size():
		var last := index >= route.size() - 2
		time += at.distance_to(route[index]) / (AIRLOCK_SPEED if last else WALK_SPEED)
		at = route[index]
		var way := out if index >= route.size() - 3 else (route[index + 1] - at).normalized()
		stops.append({"time": time, "position": at, "aim": way})
	return CameraWalkScript.new(from, speed, aim, stops, out * AIRLOCK_SPEED)


## Sill the player comes out of, -Z leading into the place.
static func entrance_frame(node: Dictionary) -> Transform3D:
	var entrance := node.get("entrance", {}) as Dictionary
	var at := entrance.get("at", [0, 0, 15.2]) as Array
	return Transform3D(Basis(Vector3.UP, deg_to_rad(float(entrance.get("yaw", 0.0)))), Vector3(at[0], at[1], at[2]))


## Out of the passage (or from the opening view) along the authored rail.
static func rail_walk(node: Dictionary, seconds: float, from: Vector3, speed: Vector3, aim: Vector3, through_door: bool) -> CameraWalkScript:
	var stops: Array = []
	if through_door:
		var frame := entrance_frame(node)
		stops.append({"time": 1.25, "position": frame * Vector3(0, EYE, -0.3), "aim": -frame.basis.z})
	var rail := node.rail as Dictionary
	var points := rail.get("points", []) as Array
	if points.is_empty():
		var stand := Vector3(rail.x, rail.y, rail.z)
		stops.append({"time": 4.0, "position": stand, "aim": Vector3(0, 1.35, -9) - stand})
	for index in points.size():
		if index == 0 and not through_door:
			continue
		var place := points[index].position as Array
		var look := points[index].look as Array
		var position := Vector3(place[0], place[1], place[2])
		stops.append({"time": seconds * [0.26, 0.55, 0.9][index], "position": position, "aim": Vector3(look[0], look[1], look[2]) - position})
	return CameraWalkScript.new(from, speed, aim, stops)


## Entering a place: the passage and the camera inside it move as one block from
## the old door to the new one, which is invisible from within.
func _apply_node_entry_camera_pose(node_data: Dictionary) -> void:
	if not _is_original() or airlock == null:
		super._apply_node_entry_camera_pose(node_data)
		if _is_original() and state == "chapter_intro":
			scenery.close_rear()
			_start_walk(rail_walk(node_data, rail_duration, camera_3d.position, Vector3.ZERO, -camera_3d.basis.z, false))
		return
	rail_duration = SequenceTimingPolicyScript.rail_duration(node_data, SequenceTimingPolicyScript.campaign_policy(campaign))
	var target := entrance_frame(node_data) * Transform3D(Basis.IDENTITY, Vector3(0, 0, SetsScript.AIRLOCK_LENGTH))
	var shift := target * airlock.transform.affine_inverse()
	var speed := shift.basis * walk.speed_at(walk_time)
	airlock.transform = target
	camera_3d.transform = shift * camera_3d.transform
	_start_walk(rail_walk(node_data, rail_duration, camera_3d.position, speed, -camera_3d.basis.z, true))
	_open_door(airlock_leaves)


func _update_camera_rail(delta: float) -> void:
	if not _is_original():
		super._update_camera_rail(delta)
		return
	if walk == null or state not in ["node", "node_transition", "boss"]:
		return
	walk_time += delta
	camera_3d.position = walk.position_at(walk_time)
	camera_3d.look_at(camera_3d.position + walk.aim_at(walk_time), Vector3.UP)
	var under_roof := state == "node_transition" and walk.duration - walk_time < 2.2 or state != "node_transition" and airlock != null
	# Past the sill only the passage is in view.
	if state == "node_transition" and walk.duration - walk_time < 0.3:
		scenery.visible = false
	scenery.follow(camera_3d, 8.0 if under_roof else 0.0)
	if state != "node_transition" and airlock != null and walk_time > 2.6:
		_free_airlock()
		scenery.close_rear()


func _update_sequence_transition_camera() -> void:
	if not _is_original():
		super._update_sequence_transition_camera()


func _mask_environment_swap() -> void:
	if not _is_original():
		super._mask_environment_swap()


## Decals do not render on this backend: ground every body with a soft blob.
func _create_actor(actor_id: String, at: Vector3, stats: Dictionary, role: String) -> Node3D:
	var actor := super._create_actor(actor_id, at, stats, role)
	# Side-view art always faces the middle of the lane.
	if _is_mirrored(actor):
		var sprite := actor.get_node("Sprite3D") as Sprite3D
		sprite.flip_h = true
		sprite.offset.x = -sprite.offset.x
	if (_is_original() or is_instance_valid(scenery)) and at.y < 0.1:
		var fade := GradientTexture2D.new()
		fade.gradient = Gradient.new()
		fade.gradient.colors = PackedColorArray([Color(0, 0, 0, 0.75), Color(0, 0, 0, 0)])
		fade.fill = GradientTexture2D.FILL_RADIAL
		fade.fill_from = Vector2(0.5, 0.5)
		fade.fill_to = Vector2(1.0, 0.5)
		fade.width = 64
		fade.height = 64
		var ink := StandardMaterial3D.new()
		ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		ink.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		ink.albedo_texture = fade
		ink.render_priority = -1
		var plane := PlaneMesh.new()
		plane.size = Vector2(1.7, 1.1) * float(stats.get("scale", 1.0))
		plane.material = ink
		var blob := MeshInstance3D.new()
		blob.name = "GroundShadow"
		blob.mesh = plane
		blob.position.y = 0.035
		actor.add_child(blob)
	return actor


## The sets have ground all along the 9 m between two places: no arcade corridor.
func _build_sequence_connector(from_pose: Dictionary, to_pose: Dictionary, next_profile: Dictionary) -> void:
	if not _is_original():
		super._build_sequence_connector(from_pose, to_pose, next_profile)
		connector_root.visible = not is_instance_valid(scenery)


static func _apply_french(value: Variant) -> void:
	if value is Array:
		for item: Variant in value:
			_apply_french(item)
	elif value is Dictionary:
		for key: String in (value as Dictionary).keys():
			if key.ends_with("_fr"):
				value[key.trim_suffix("_fr")] = value[key]
			else:
				_apply_french(value[key])


func _campaign_actor(actor_id: String) -> Dictionary:
	var actors := campaign.get("actors", {}) as Dictionary
	return actors.get(actor_id, _campaign_boss(actor_id)) as Dictionary


func _is_mirrored(actor: Node3D) -> bool:
	return actor.position.x > 0.3 and bool(_campaign_actor(str(actor.get_meta("actor_id"))).get("side", false))


func _campaign_boss(boss_id: String) -> Dictionary:
	return (campaign.get("bosses", {}) as Dictionary).get(boss_id, {}) as Dictionary


func _runtime_stats_for_actor(actor_id: String) -> Dictionary:
	var stats := _campaign_actor(actor_id)
	return super._runtime_stats_for_actor(actor_id) if stats.is_empty() else stats.duplicate(true)


func _configure_actor_sprite(sprite: Sprite3D, actor_id: String, actor_scale: float) -> bool:
	var profile := _campaign_actor(actor_id)
	if profile.is_empty():
		return super._configure_actor_sprite(sprite, actor_id, actor_scale)
	sprite.texture = load(str(profile.texture)) as Texture2D
	if sprite.texture == null:
		return false
	sprite.hframes = 6
	sprite.pixel_size = float(profile.pixel_size) * actor_scale
	# ground_row is the pixel row of the sheet that touches the actor's floor.
	sprite.position.y = (float(profile.ground_row) - sprite.texture.get_height() * 0.5) * sprite.pixel_size
	sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sprite.offset.x = float(profile.get("shift", 0.0))
	sprite.set_meta("pose_sheet", true)
	return true


func _apply_directional_sprite_frame(actor: Node3D, local_frame: int) -> int:
	var sprite := actor.get_node_or_null("Sprite3D") as Sprite3D
	if sprite == null or not sprite.has_meta("pose_sheet"):
		return super._apply_directional_sprite_frame(actor, local_frame)
	sprite.frame = POSE_FRAMES[clampi(local_frame, 0, 7)]
	return 0


func _add_actor_hit_zones(actor: Node3D, role: String, actor_scale: float) -> void:
	var zones := _campaign_actor(str(actor.get_meta("actor_id"))).get("zones", []) as Array
	if zones.is_empty():
		super._add_actor_hit_zones(actor, role, actor_scale)
		return
	var side := -1.0 if _is_mirrored(actor) else 1.0
	for zone: Dictionary in zones:
		var at := zone.position as Array
		var extent := zone.size as Array
		_add_hit_zone(actor, str(zone.zone), Vector3(at[0] * side, at[1], at[2]) * actor_scale, Vector3(extent[0], extent[1], extent[2]) * actor_scale, float(zone.multiplier))


# --- Adaptive rank and combo -------------------------------------------------

func _spawn_enemy(spawn: Dictionary) -> Node3D:
	if not _is_original():
		return super._spawn_enemy(spawn)
	var ranked := spawn.duplicate(true)
	ranked["attack_delay"] = float(spawn.get("attack_delay", 4.2)) * (1.0 - 0.06 * rank)
	var actor := super._spawn_enemy(ranked)
	actor.set_meta("speed", float(actor.get_meta("speed")) * (1.0 + 0.07 * rank))
	return actor


static func combo_multiplier(hits: int) -> int:
	var multiplier := 1
	for step: int in COMBO_STEPS:
		if hits >= step:
			multiplier += 1
	return multiplier


func _attempt_shot(player_index: int, screen_position: Vector2) -> void:
	if not _is_original() or player_index < 0 or player_index >= players.size():
		super._attempt_shot(player_index, screen_position)
		return
	var shots_before := int(players[player_index].shots)
	var hits_before := int(players[player_index].hits)
	super._attempt_shot(player_index, screen_position)
	if int(players[player_index].shots) == shots_before:
		return
	if int(players[player_index].hits) == hits_before:
		combo[player_index] = 0
		return
	combo[player_index] += 1
	best_combo = maxi(best_combo, combo[player_index])
	rank = minf(MAX_RANK, rank + 0.04)
	if combo[player_index] in COMBO_STEPS:
		_feed("COMBO x%d" % combo_multiplier(combo[player_index]), Color("#ffcf7e"))


func _add_score(player_index: int, value: int, source: String, target: String = "", shot_type: String = "") -> void:
	if _is_original():
		if value > 0 and source in ["TARGET DOWN", "HEAD SHOT"] and player_index >= 0 and player_index < combo.size():
			value *= combo_multiplier(combo[player_index])
		source = _override_text(source)
	super._add_score(player_index, value, source, target, shot_type)


func _damage_player(player_index: int, amount: int, source: String, score_penalty: bool = true) -> void:
	var was_hit := _is_live_player(player_index) and amount > 0
	super._damage_player(player_index, amount, source, score_penalty)
	if was_hit and _is_original():
		combo[player_index] = 0
		rank = maxf(0.0, rank - 1.0)


func _set_subtitle(text_value: String, duration: float) -> void:
	super._set_subtitle(_override_text(text_value) if _is_original() else text_value, duration)


func _override_text(text_value: String) -> String:
	var wording := TEXT_OVERRIDES.get(text_value, []) as Array
	if wording.is_empty():
		return text_value.replace("BOSS APPROACH", _tr("LE GARDIEN APPROCHE", "BOSS APPROACH")).replace("ADVANCING", _tr("EN AVANT", "ADVANCING")).replace("NEXT: ", _tr("", "NEXT: "))
	return _tr(str(wording[0]), str(wording[1]))


func _update_hud() -> void:
	super._update_hud()
	if combo_label == null:
		return
	var parts: Array[String] = []
	for index in combo.size():
		if combo[index] >= 2:
			parts.append("P%d COMBO %d  x%d" % [index + 1, combo[index], combo_multiplier(combo[index])])
	combo_label.text = "\n".join(parts)


# --- Data-driven bosses ------------------------------------------------------

func _boss_stats(boss_id: String) -> Dictionary:
	var boss := _campaign_boss(boss_id)
	if boss.is_empty():
		return super._boss_stats(boss_id)
	return {
		"health": float(boss.health), "scale": float(boss.scale), "score": int(boss.score),
		"name": str(boss.name), "type": "", "weak_hint": str(boss.weak_hints[0]), "intro": str(boss.intro),
	}


func _start_boss(boss_id: String) -> void:
	super._start_boss(boss_id)
	var boss := _campaign_boss(boss_id)
	if boss.is_empty() or current_boss == null:
		return
	# The fight opens once the player has walked in.
	boss_attack_timer += 2.4
	boss_stagger = 0.0
	boss_name_label.text = _safe_ui_text("%s — %s" % [boss.name, boss.epithet])
	objective_label.text = _safe_ui_text(str(current_node.get("objective", "")))
	_mark_boss_weak_zones()


func _boss_is_melee(boss_id: String) -> bool:
	var boss := _campaign_boss(boss_id)
	return super._boss_is_melee(boss_id) if boss.is_empty() else str(boss.attacks[boss_phase]) == "melee"


func _boss_home_position(boss_id: String, elapsed: float) -> Vector3:
	var boss := _campaign_boss(boss_id)
	if boss.is_empty():
		return super._boss_home_position(boss_id, elapsed)
	return Vector3(sin(elapsed * float(boss.sway[1])) * float(boss.sway[0]), 0.0, -9.5)


func _boss_attack(boss_id: String) -> bool:
	var boss := _campaign_boss(boss_id)
	if boss.is_empty() or _boss_is_melee(boss_id):
		return super._boss_attack(boss_id)
	if not bool(current_boss.get_meta("attack_telegraph_complete", false)) or not _actor_is_attack_visible(current_boss):
		return false
	current_boss.set_meta("projectile_asset", str(boss.projectile))
	current_boss.set_meta("projectile_destructible", true)
	current_boss.set_meta("projectile_speed", 4.4 + 0.5 * boss_phase)
	var projectile := _spawn_enemy_projectile(current_boss)
	if projectile == null:
		return false
	_play_sfx("boss_projectile")
	return true


func _boss_zone_is_vulnerable(zone: String) -> bool:
	var boss := _campaign_boss(str(current_boss.get_meta("boss_id", ""))) if current_boss != null else {}
	return super._boss_zone_is_vulnerable(zone) if boss.is_empty() else (boss.weak_zones[boss_phase] as Array).has(zone)


func _update_boss_phase() -> void:
	var previous_phase := boss_phase
	super._update_boss_phase()
	if current_boss == null or boss_phase == previous_phase:
		return
	var boss := _campaign_boss(str(current_boss.get_meta("boss_id", "")))
	if boss.is_empty():
		return
	_recover_boss()
	boss_weak_label.text = _safe_ui_text(str(boss.weak_hints[boss_phase]))
	_mark_boss_weak_zones()
	# One burst can skip a phase; its reinforcements still arrive.
	for phase in range(previous_phase, boss_phase):
		for spawn: Dictionary in boss.reinforcements[phase]:
			_spawn_enemy(spawn)


func _update_boss(delta: float) -> void:
	if current_boss != null and is_instance_valid(current_boss) and not bool(current_boss.get_meta("attack_telegraph_started", false)):
		boss_stagger = 0.0
	super._update_boss(delta)


func _damage_actor(actor: Node3D, zone: String, multiplier: float, player_index: int) -> void:
	var boss := _campaign_boss(str(actor.get_meta("boss_id", ""))) if is_instance_valid(actor) else {}
	var interrupts := (
		not boss.is_empty()
		and bool(actor.get_meta("attack_telegraph_started", false))
		and _boss_zone_is_vulnerable(zone)
	)
	super._damage_actor(actor, zone, multiplier, player_index)
	if not interrupts or current_boss != actor or not bool(actor.get_meta("attack_telegraph_started", false)):
		return
	boss_stagger += multiplier
	if boss_stagger >= float(boss.stagger):
		_feed(_tr("ATTAQUE BRISÉE", "ATTACK BROKEN"), Color("#8fe3dc"))
		_recover_boss()


# Cancels the current wind-up and eases a lunging boss back to its station.
func _recover_boss() -> void:
	boss_stagger = 0.0
	boss_attack_timer = 2.4
	current_boss.set_meta("attack_telegraph_started", false)
	current_boss.set_meta("attack_telegraph_complete", false)
	current_boss.set_meta("telegraph_played", false)
	current_boss.set_meta("attack_animation_timer", 0.0)
	current_boss.set_meta("melee_contact_position", current_boss.position)
	current_boss.set_meta("melee_recovery_remaining", BOSS_MELEE_RECOVERY_SECONDS)


func _mark_boss_weak_zones() -> void:
	for child in current_boss.get_children():
		if child.has_meta("weak_marker"):
			child.queue_free()
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.62, 0.8, 1.0])
	gradient.colors = PackedColorArray([Color(1, 0.8, 0.4, 0.12), Color(1, 0.8, 0.4, 0.1), Color(1, 0.86, 0.5, 0.9), Color(1, 0.8, 0.4, 0.0)])
	var ring := GradientTexture2D.new()
	ring.gradient = gradient
	ring.fill = GradientTexture2D.FILL_RADIAL
	ring.fill_from = Vector2(0.5, 0.5)
	ring.fill_to = Vector2(1.0, 0.5)
	for child in current_boss.get_children():
		if not (child is Area3D) or not _boss_zone_is_vulnerable(str(child.get_meta("zone", ""))):
			continue
		var marker := Sprite3D.new()
		marker.set_meta("weak_marker", true)
		marker.texture = ring
		marker.pixel_size = 0.014
		marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		marker.no_depth_test = true
		marker.position = (child as Area3D).position
		current_boss.add_child(marker)
		if not bool(configuration.get("reduced_flashes", false)):
			var pulse := marker.create_tween().set_loops()
			pulse.tween_property(marker, "scale", Vector3.ONE * 0.78, 0.45)
			pulse.tween_property(marker, "scale", Vector3.ONE, 0.45)


# --- Results -----------------------------------------------------------------

static func run_grade(rescue_ratio: float, accuracy: int, continues_used: int) -> String:
	var points := rescue_ratio * 50.0 + clampi(accuracy, 0, 100) * 0.5 - continues_used * 10.0
	for entry: Array in [[90.0, "S"], [75.0, "A"], [58.0, "B"], [40.0, "C"]]:
		if points >= float(entry[0]):
			return str(entry[1])
	return "D"


func _rescue_ratio() -> float:
	return 0.0 if scientists_total == 0 else float(scientists_saved) / float(scientists_total)


func _complete_chapter() -> void:
	super._complete_chapter()
	if _is_original():
		_show_overlay(_tr("ACTE TERMINÉ", "ACT COMPLETE"), _tr("Insulaires sauvés : %d/%d\nScore : %06d\nMeilleur combo : %d", "Islanders saved: %d/%d\nScore: %06d\nBest combo: %d") % [chapter_scientists_saved, chapter_scientists_total, _combined_score(), best_combo], state_timer)


func _resolve_ending(short_result: bool) -> void:
	super._resolve_ending(short_result)
	if not _is_original():
		return
	var continues_used := 0
	for player: Dictionary in players:
		continues_used += int(player.continues)
	for ending: Dictionary in campaign.endings:
		if _rescue_ratio() < float(ending.minimum_rescue_ratio):
			continue
		pending_ending_id = str(ending.id)
		_show_overlay(str(ending.title), _tr("%s\n\nRANG %s\nScore %06d  •  Précision %d%%  •  Combo %d  •  Insulaires %d/%d", "%s\n\nRANK %s\nScore %06d  •  Accuracy %d%%  •  Combo %d  •  Islanders %d/%d") % [
			ending.body, run_grade(_rescue_ratio(), _session_accuracy(), continues_used),
			_combined_score(), _session_accuracy(), best_combo, scientists_saved, scientists_total,
		], 12.0)
		return


func _show_credits() -> void:
	super._show_credits()
	if _is_original():
		_show_overlay(str(campaign.get("title", "")), _tr("%s\n\nÉchap : retour au menu", "%s\n\nPress Escape to return") % str(campaign.get("credits", "")), state_timer)
