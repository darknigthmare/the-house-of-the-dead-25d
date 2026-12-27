extends "res://src/gameplay/gameplay_runtime_sound.gd"

## Side weapon of each player (see arsenal.gd), the weapon held in view, and the
## lit material and special skins of the actors. With no side weapon chosen the
## arcade rules are untouched.

const Arsenal := preload("res://src/gameplay/arsenal.gd")
const WeaponModelScript := preload("res://src/scenery/weapon_model.gd")
## Time to reach each pose, by columns of the sheet: idle, strides, wind-up, strike, recoil, fall.
const POSE_SECONDS := {8: [0.143, 0.143, 0.143, 0.143, 0.16, 0.09, 0.07, 0.26], 6: [0.143, 0.143, 0.143, 0.16, 0.09, 0.07]}
const ACTOR_SHADER := preload("res://src/scenery/shaders/actor.gdshader")

# Per player: weapon id, whether it is in hand, rounds put away, spare magazines.
var side_arms: Array[Dictionary] = []
var side_labels: Array[Label] = []
var held_models: Array[Node3D] = [null, null]
var shot_clock: float = 0.0
var next_shot: Array[float] = [0.0, 0.0]
var shooting: int = -1
var flash_light: OmniLight3D
var skin_rng := RandomNumberGenerator.new()


func _setup_players(requested_count: int) -> void:
	side_arms.clear()
	for index in 2:
		var weapon := str(configuration.get("p%d_weapon" % (index + 1), "none"))
		if not Arsenal.WEAPONS.has(weapon) or bool(configuration.get("demo", false)):
			weapon = "none"
		var data := Arsenal.WEAPONS[weapon] as Dictionary
		side_arms.append({"weapon": weapon, "held": false, "stowed": int(data.get("magazine", 0)), "spares": int(data.get("spares", 0))})
		if weapon != "none" and not audio_players.has("shot_" + weapon):
			var player := _create_audio_player("Sfx_shot_" + weapon, &"Effects")
			player.volume_db = SHOT_VOLUME
			player.stream = load(SOUNDS % ("shot_" + weapon)) as AudioStream
			audio_players["shot_" + weapon] = player
		if side_labels.size() < 2:
			var label := _hud_label(Vector2(178.0 if index == 0 else 794.0, 92.0), Vector2(300.0, 24.0), 15, Color("#d8b46a"))
			side_labels.append(label)
	super._setup_players(requested_count)


func _begin_chapter(index: int) -> void:
	for arm: Dictionary in side_arms:
		arm.spares = int(Arsenal.WEAPONS[arm.weapon].get("spares", 0))
	super._begin_chapter(index)


func _held(player_index: int) -> Dictionary:
	if player_index < 0 or player_index >= side_arms.size() or not bool(side_arms[player_index].held):
		return {}
	return Arsenal.WEAPONS[side_arms[player_index].weapon]


func _swap_weapon(player_index: int) -> void:
	if player_index < 0 or player_index >= side_arms.size() or not bool(players[player_index].active):
		return
	var arm := side_arms[player_index]
	if arm.weapon == "none" or (not arm.held and int(arm.stowed) == 0 and int(arm.spares) == 0):
		return
	var rounds := int(players[player_index].ammo)
	players[player_index].ammo = int(arm.stowed)
	arm.stowed = rounds
	arm.held = not arm.held
	_play_sfx("reload")
	_drop_model(player_index)
	_update_hud()


func _unhandled_input(event: InputEvent) -> void:
	if session_started and not paused_by_player and event.is_pressed() and not event.is_echo():
		var wheel: bool = event is InputEventMouseButton and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]
		if wheel or event is InputEventKey and event.physical_keycode == KEY_E:
			_swap_weapon(0)
		elif event is InputEventKey and event.physical_keycode == KEY_H:
			_swap_weapon(1)
		elif event is InputEventJoypadButton and event.button_index == JOY_BUTTON_Y:
			_swap_weapon(0 if event.device == 0 else 1)
	super._unhandled_input(event)


func _process(delta: float) -> void:
	super._process(delta)
	if not session_started or paused_by_player:
		return
	shot_clock += delta
	if _held(0).has("auto") and (Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Input.is_joy_button_pressed(0, JOY_BUTTON_A)):
		_hold_trigger(0)
	if _held(1).has("auto") and (Input.is_physical_key_pressed(KEY_F) or Input.is_joy_button_pressed(1, JOY_BUTTON_A)):
		_hold_trigger(1)
	for index in 2:
		_update_model(index, delta)
	if flash_light != null:
		flash_light.light_energy = move_toward(flash_light.light_energy, 0.0, delta * 60.0)


## A held trigger neither reloads nor clicks on an empty magazine.
func _hold_trigger(player_index: int) -> void:
	if int(players[player_index].ammo) > 0 and active_play_rect.has_point(players[player_index].cursor) and state != "continue":
		_attempt_shot(player_index, players[player_index].cursor)


# --- Shooting ----------------------------------------------------------------

func _attempt_shot(player_index: int, screen_position: Vector2) -> void:
	var weapon := _held(player_index)
	if not weapon.is_empty() and shot_clock < next_shot[player_index] and active_play_rect.has_point(screen_position) and state != "continue":
		return
	if player_index < 0 or player_index >= players.size():
		return
	var before := int(players[player_index].shots)
	shooting = player_index
	super._attempt_shot(player_index, screen_position)
	shooting = -1
	if int(players[player_index].shots) == before:
		return
	if not weapon.is_empty():
		next_shot[player_index] = shot_clock + float(weapon.wait)
	_kick_model(player_index, Color(str(weapon.get("color", "#ffd9a0"))))


## The first target takes the shot; a wide weapon then reaches its neighbours.
func _damage_actor(actor: Node3D, zone: String, multiplier: float, player_index: int) -> void:
	var weapon := _held(shooting)
	if weapon.is_empty():
		super._damage_actor(actor, zone, multiplier, player_index)
		return
	var reach := float(weapon.reach)
	var near: Array[Node3D] = []
	if reach > 0.0:
		near = _targets_around(players[shooting].cursor if actor == null else camera_3d.unproject_position(actor.global_position + Vector3.UP), reach, actor)
	shooting = -1
	super._damage_actor(actor, zone, multiplier * float(weapon.damage), player_index)
	for index in mini(near.size(), int(weapon.others)):
		if is_instance_valid(near[index]) and not bool(near[index].get_meta("dead", false)):
			super._damage_actor(near[index], "torso", float(weapon.damage) * 0.7, player_index)


## Creatures and projectiles only: nobody loses a survivor to a stray pellet.
func _targets_around(at: Vector2, reach: float, except: Node3D) -> Array[Node3D]:
	var found: Array[Node3D] = []
	for actor: Node3D in active_actors:
		if is_instance_valid(actor) and actor != except and not bool(actor.get_meta("dead", false)) and str(actor.get_meta("role")) in ["enemy", "projectile"]:
			var middle := actor.global_position + Vector3.UP * float(actor.get_meta("visual_scale", 1.0))
			if not camera_3d.is_position_behind(middle) and camera_3d.unproject_position(middle).distance_to(at) <= reach:
				found.append(actor)
	found.sort_custom(func(a: Node3D, b: Node3D) -> bool: return a.global_position.distance_squared_to(camera_3d.global_position) < b.global_position.distance_squared_to(camera_3d.global_position))
	return found


func _screen_pick_actor(screen_position: Vector2) -> Dictionary:
	var picked := super._screen_pick_actor(screen_position)
	var weapon := _held(shooting)
	if picked.is_empty() and not weapon.is_empty() and float(weapon.reach) > 60.0:
		var near := _targets_around(screen_position, float(weapon.reach), null)
		if not near.is_empty():
			return {"actor": near[0], "zone": "torso", "multiplier": 1.0}
	return picked


func _reload(player_index: int) -> void:
	var weapon := _held(player_index)
	if weapon.is_empty() or not bool(players[player_index].active):
		super._reload(player_index)
		return
	var arm := side_arms[player_index]
	if int(players[player_index].ammo) == int(weapon.magazine):
		return
	if int(arm.spares) == 0:
		if int(players[player_index].ammo) == 0:
			_swap_weapon(player_index)
		return
	arm.spares = int(arm.spares) - 1
	super._reload(player_index)
	players[player_index].ammo = int(weapon.magazine)
	if held_models[player_index] != null:
		held_models[player_index].kick = -1.0
	_update_hud()


## The arcade layers give back six rounds on joining and continuing: pistol rounds.
func _join_player(index: int) -> void:
	_holster(index)
	super._join_player(index)


func _accept_continue() -> void:
	for index in 2:
		_holster(index)
	super._accept_continue()


func _holster(index: int) -> void:
	if index >= 0 and index < side_arms.size() and bool(side_arms[index].held):
		side_arms[index].stowed = int(players[index].ammo)
		side_arms[index].held = false
		players[index].ammo = MAGAZINE_SIZE
		_drop_model(index)


func _apply_pickup(pickup: String, player_index: int) -> void:
	super._apply_pickup(pickup, player_index)
	var arm := side_arms[maxi(0, player_index)]
	if arm.weapon != "none" and not pickup.is_empty():
		arm.spares = int(arm.spares) + 1
		_feed("+1 %s" % _tr("CHARGEUR", "MAGAZINE"), Color("#d8b46a"))


func _play_sfx(key: String) -> void:
	if key == "shot" and not _held(shooting).is_empty():
		key = "shot_" + str(side_arms[shooting].weapon)
	super._play_sfx(key)


func _update_support_hud() -> void:
	super._update_support_hud()
	for index in mini(side_labels.size(), players.size()):
		var arm := side_arms[index]
		var data := Arsenal.WEAPONS[arm.weapon] as Dictionary
		side_labels[index].visible = bool(players[index].active) and arm.weapon != "none"
		if arm.weapon == "none":
			continue
		var weapon_name := _safe_ui_text(_tr(data.name[0], data.name[1])).to_upper()
		side_labels[index].text = "%s %d/%d  x%d" % [weapon_name, players[index].ammo, data.magazine, arm.spares] if arm.held else "%s : %s" % ["E" if index == 0 else "H", weapon_name]
		if arm.held:
			var full := ceili(float(players[index].ammo) / float(data.magazine) * MAGAZINE_SIZE)
			var icons := bullet_icon_rows[index] as Array
			for icon in icons.size():
				(icons[icon] as TextureRect).modulate = Color(str(data.color)) if icon < full else Color(0.18, 0.2, 0.22, 0.36)


# --- Hits ----------------------------------------------------------------------

## A burst of droplets, sparks or gold instead of the plain ball.
func _spawn_impact(at: Vector3, zone: String) -> void:
	var bloody := zone not in ["armor", "projectile", "pickup"] and int(configuration.get("blood_level", 2)) > 0
	var toward := (camera_3d.global_position - at).normalized()
	var hot := {"armor": Color("#ffd28a"), "projectile": Color("#ffb060"), "pickup": Color("#ffe27a")}.get(zone, Color("#f1c267")) as Color
	if bloody:
		_burst(at, toward + Vector3.UP * 0.6, Color("#5a0a0e"), 26 + 10 * int(configuration.get("blood_level", 2)), 0.075, 1.0, 3.6, 0.6)
		_burst(at, toward + Vector3.UP * 0.2, Color(0.25, 0.02, 0.03, 0.28), 7, 0.42, 1.0, 0.8, 0.5)
	else:
		_burst(at, toward + Vector3.UP * 0.5, hot, 30, 0.026, 1.8, 5.0, 0.42)
		_burst(at, Vector3.UP, Color(0.6, 0.57, 0.52, 0.22), 5, 0.5, 1.0, 0.6, 0.7)


func _burst(at: Vector3, way: Vector3, color: Color, amount: int, size: float, glow: float, speed: float, seconds: float) -> void:
	var drops := CPUParticles3D.new()
	drops.one_shot = true
	drops.explosiveness = 0.95
	drops.amount = amount
	drops.lifetime = seconds
	drops.lifetime_randomness = 0.4
	drops.mesh = SetsScript.droplet(color, size, glow)
	drops.direction = way
	drops.spread = 42.0
	drops.initial_velocity_min = speed * 0.3
	drops.initial_velocity_max = speed
	# Smoke hangs, drops and sparks fall.
	drops.gravity = Vector3(0, 0.3 if size > 0.2 else -9.0, 0)
	drops.scale_amount_min = 0.4
	drops.scale_amount_max = 1.5
	drops.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	drops.position = at
	fx_root.add_child(drops)
	drops.emitting = true
	drops.finished.connect(drops.queue_free)


# --- Weapon in view ------------------------------------------------------------

func _drop_model(index: int) -> void:
	if held_models[index] != null:
		held_models[index].queue_free()
		held_models[index] = null


func _update_model(index: int, delta: float) -> void:
	var shown := bool(configuration.get("show_weapon", true)) and bool(players[index].active) and state in ["node", "node_transition", "boss"] and DisplayServer.get_name() != "headless"
	if not shown:
		if held_models[index] != null:
			held_models[index].visible = false
		return
	var model := held_models[index]
	if model == null:
		model = WeaponModelScript.new()
		var finish := str(configuration.get("p%d_finish" % (index + 1), "service"))
		model.assemble(str(side_arms[index].weapon) if side_arms[index].held else "none", finish if Arsenal.FINISHES.has(finish) else "service")
		camera_3d.add_child(model)
		held_models[index] = model
		model.kick = -1.0
	model.visible = true
	model.kick = move_toward(model.kick, 0.0, delta * (7.0 if model.kick > 0.0 else 2.6))
	var both := bool(players[0].active) and bool(players[1].active)
	var side := -1.0 if both and index == 0 else 1.0
	# Toward the sight: a point some way down the ray under the cursor.
	var origin := camera_3d.project_ray_origin(players[index].cursor)
	var target := camera_3d.to_local(origin + camera_3d.project_ray_normal(players[index].cursor) * 9.0)
	model.position = Vector3(side * 0.29 + target.x * 0.012, -0.29 + target.y * 0.012 - maxf(0.0, -model.kick) * 0.35, -0.60 + maxf(0.0, model.kick) * 0.09)
	model.basis = Basis.looking_at(target - model.position, Vector3.UP) * Basis(Vector3.RIGHT, model.kick * 0.24)


func _kick_model(index: int, color: Color) -> void:
	var model := held_models[index]
	if model == null:
		return
	model.kick = 1.0
	if bool(configuration.get("reduced_flashes", false)):
		return
	if flash_light == null:
		flash_light = OmniLight3D.new()
		flash_light.omni_range = 11.0
		flash_light.light_energy = 0.0
		camera_3d.add_child(flash_light)
	flash_light.position = model.transform * model.muzzle_at
	flash_light.light_color = color
	flash_light.light_energy = 5.0
	model.halo(model.muzzle_at + Vector3(0, 0, -0.04), color.to_html(false), 0.42, 5.0)
	var burst := model.get_child(-1) as MeshInstance3D
	burst.layers = 2
	burst.material_override.set_shader_parameter("near_fade", 0.0)
	burst.rotation.z = randf() * TAU
	burst.create_tween().tween_property(burst, "scale", Vector3.ONE * 0.2, 0.06).finished.connect(burst.queue_free)


# --- Lit actors and special skins ------------------------------------------------

func _create_actor(actor_id: String, at: Vector3, stats: Dictionary, role: String) -> Node3D:
	var actor := super._create_actor(actor_id, at, stats, role)
	var sprite := actor.get_node("Sprite3D") as Sprite3D
	light_sprite(sprite)
	# A boss stays readable in the darkest hall.
	if role == "boss" and sprite.material_override != null:
		sprite.material_override.set_shader_parameter("self_light", 1.15)
	# Rare skins only where the score is not compared with the arcade's.
	if role == "enemy" and _is_original() and skin_rng.randf() < Arsenal.SKIN_ODDS:
		wear_skin(actor, Arsenal.SKINS.keys()[skin_rng.randi() % Arsenal.SKINS.size()])
	return actor


func _spawn_story_actor(actor_id: String, at: Vector3, actor_scale: float, animate_idle: bool = true) -> Node3D:
	var root := super._spawn_story_actor(actor_id, at, actor_scale, animate_idle)
	light_sprite(root.get_node("Sprite3D") as Sprite3D)
	return root


func light_sprite(sprite: Sprite3D) -> void:
	if sprite.texture == null:
		return
	var material := ShaderMaterial.new()
	material.shader = ACTOR_SHADER
	material.set_shader_parameter("sheet", sprite.texture)
	material.set_shader_parameter("grunge_map", SetsScript.grunge())
	material.set_shader_parameter("full_billboard", sprite.billboard == BaseMaterial3D.BILLBOARD_ENABLED)
	if is_instance_valid(scenery):
		var tone := scenery.environment.ambient_light_color as Color
		material.set_shader_parameter("rim_color", Vector3(tone.r, tone.g, tone.b))
	sprite.material_override = material
	sprite.texture_changed.connect(func() -> void: material.set_shader_parameter("sheet", sprite.texture))
	var motion := motion_path(sprite.texture.resource_path)
	if ResourceLoader.exists(motion):
		material.set_shader_parameter("motion", load(motion))
		material.set_shader_parameter("grid", Vector2(sprite.hframes, sprite.vframes))
		material.set_shader_parameter("breath", 1.0)
		material.set_shader_parameter("own", float(sprite.get_instance_id() % 628) * 0.01)
		sprite.frame_changed.connect(_move_to_pose.bind(sprite, material))
		_move_to_pose(sprite, material)


static func motion_path(sheet: String) -> String:
	var name := sheet.get_file().get_basename().get_slice("__v2", 0)
	var folder := sheet.get_base_dir().get_file()
	return "res://assets/motion/%s.png" % (folder + "_" + name if folder in ["black_tide", "saga_campaigns"] else name)


## Glides from the pose on screen to the new one; another direction is shown at once.
func _move_to_pose(sprite: Sprite3D, material: ShaderMaterial) -> void:
	var pose := Vector2(sprite.frame_coords)
	var last: Variant = material.get_shader_parameter("pose")
	material.set_shader_parameter("pose", pose)
	material.set_shader_parameter("breath", 0.0 if pose.x == 7.0 else 1.0)
	if last == null or (last as Vector2).y != pose.y:
		material.set_shader_parameter("pose_before", pose.x)
		return
	material.set_shader_parameter("pose_before", (last as Vector2).x)
	material.set_shader_parameter("morph", 0.0)
	# The stride lasts as long as its step in _animate_actor, so walking never stops.
	sprite.create_tween().tween_property(material, "shader_parameter/morph", 1.0, POSE_SECONDS[sprite.hframes][int(pose.x)])


## A rare creature is worth twice its score.
func wear_skin(actor: Node3D, skin: String) -> void:
	var material := (actor.get_node("Sprite3D") as Sprite3D).material_override as ShaderMaterial
	if material == null:
		return
	for key: String in Arsenal.SKINS[skin]:
		if key != "name":
			material.set_shader_parameter(key, Arsenal.SKINS[skin][key])
	actor.set_meta("skin", skin)
	actor.set_meta("score", int(actor.get_meta("score")) * 2)


func _kill_actor(actor: Node3D, player_index: int, award: bool) -> void:
	if award and is_instance_valid(actor) and actor.has_meta("skin") and not bool(actor.get_meta("dead", false)):
		var skin_name := Arsenal.SKINS[actor.get_meta("skin")].name as Array
		_feed(_tr("SPÉCIMEN %s  x2", "%s SPECIMEN  x2") % _tr(skin_name[0], skin_name[1]), Color("#ffcf7e"))
	super._kill_actor(actor, player_index, award)
