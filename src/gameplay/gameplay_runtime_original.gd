extends "res://src/gameplay/gameplay_runtime_presentation.gd"

## Data-driven layer for original campaigns (mode "black_tide"): own actors,
## bosses, endings, combo scoring and adaptive rank. Every override falls back
## to the arcade runtime when the loaded campaign declares nothing.

const BlackTideSetsScript := preload("res://src/scenery/black_tide_sets.gd")
const ORIGINAL_CAMPAIGNS := {"black_tide": "res://data/runtime/black_tide_timeline.json"}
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

var combo: Array[int] = [0, 0]
var best_combo: int = 0
var rank: float = 0.0
var boss_stagger: float = 0.0
var combo_label: Label


func _is_original() -> bool:
	return ORIGINAL_CAMPAIGNS.has(str(configuration.get("mode", "")))


func _tr(french: String, english: String) -> String:
	return french if str(configuration.get("language", "fr")) == "fr" else english


func _load_campaign() -> void:
	if not _is_original():
		super._load_campaign()
		return
	var path := str(ORIGINAL_CAMPAIGNS[configuration.mode])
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
	combo_label = _hud_label(Vector2(178.0, 128.0), Vector2(300.0, 30.0), 20, Color("#ffcf7e"))


func _enter_node(node_id: String) -> void:
	super._enter_node(node_id)
	if _is_original():
		route_label.text = _safe_ui_text(node_id.trim_prefix("bt_").to_upper().replace("_", " "))


## Authored 3D sets replace the shared arcade corridor.
func _build_environment(style: String) -> void:
	if not _is_original():
		super._build_environment(style)
		return
	EnvironmentSceneLifecycleScript.clear_immediately(world_root)
	environment_scene_profile = environment_asset_library.get_scene_profile(current_node_id, style)
	_set_ambience_for_style(str(environment_scene_profile.style))
	get_viewport().msaa_3d = Viewport.MSAA_2X
	# The horizon and the lighthouse beams reach past the arcade corridor.
	camera_3d.far = 170.0
	var scenery := BlackTideSetsScript.new()
	world_root.add_child(scenery)
	scenery.build(current_node_id)


## Decals do not render on this backend: ground every body with a soft blob.
func _create_actor(actor_id: String, at: Vector3, stats: Dictionary, role: String) -> Node3D:
	var actor := super._create_actor(actor_id, at, stats, role)
	if _is_original() and at.y < 0.1:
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
	for zone: Dictionary in zones:
		var at := zone.position as Array
		var extent := zone.size as Array
		_add_hit_zone(actor, str(zone.zone), Vector3(at[0], at[1], at[2]) * actor_scale, Vector3(extent[0], extent[1], extent[2]) * actor_scale, float(zone.multiplier))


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
	return text_value if wording.is_empty() else _tr(str(wording[0]), str(wording[1]))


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
		_show_overlay(str(campaign.get("title", "")), _tr("Campagne originale : histoire, personnages, créatures, niveaux et dessins créés pour ce projet.\n\nÉchap : retour au menu", "Original campaign: story, characters, creatures, levels and art made for this project.\n\nPress Escape to return"), state_timer)
