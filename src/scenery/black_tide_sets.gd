extends "res://src/scenery/scenery_props.gd"

## The first 23 places of Black Tide. Each set keeps the fighting lane clear
## (|x| < 3.6 from z 8 to -15) and puts its landmark on the camera axis.

const SKIES := {
	"harbor": {"zenith": Color("#0a1420"), "horizon": Color("#2f5560"), "moon": Color("#cfe6f2"), "at": Vector3(-0.30, 0.30, -0.90)},
	"dead_light": {"zenith": Color("#0b1220"), "horizon": Color("#46605f"), "moon": Color("#e8e2c4"), "at": Vector3(0.34, 0.34, -0.88)},
	"warm_room": {"zenith": Color("#1a120b"), "horizon": Color("#4a3320"), "moon": Color("#ffb868"), "at": Vector3(0.2, 0.5, -0.8)},
	"cold_room": {"zenith": Color("#0a1414"), "horizon": Color("#1f403f"), "moon": Color("#9fd4c8"), "at": Vector3(-0.3, 0.6, -0.7)},
	"heart": {"zenith": Color("#190806"), "horizon": Color("#54200f"), "moon": Color("#ff7a34"), "at": Vector3(0.0, 0.35, -0.93)},
}


var environment: Environment
var rainfall: CPUParticles3D
var splashes: CPUParticles3D
var drifting: CPUParticles3D
var drift_kind: String = ""
var by_the_sea: bool = false
var _rain: float = -1.0
var _snow: float = 0.0


func build(node_id: String, _place_plan: Dictionary = {}) -> void:
	name = "Scenery_%s" % node_id
	rng.seed = hash(node_id)
	call(node_id)
	# The lane is flat and dry wherever no water covers it.
	if mirror_level < -0.3 or mirror_level > 0.3 or caustic_zone == Vector4.ZERO:
		_litter(4.2, -15.0, 220, "#23211e", "#57524a")
	commit()


## The lit window that throws god rays into a room.
func _ray_window(at: Vector3, radius: float, color: String) -> void:
	if not ray_open:
		var centre := _xf * at
		ray_source = Vector4(centre.x, centre.y, centre.z, radius)
		ray_color = Color(color)


## Gravel and chips, thicker away from the middle of the lane.
func _litter(reach: float, far: float, count: int, low: String, high: String, size: float = 0.055) -> void:
	var rows: Array = []
	for index in count:
		var x := (1.0 - pow(rng.randf(), 1.8)) * reach * (1.0 if index % 2 else -1.0)
		var turn := Basis.from_euler(Vector3(rng.randf_range(-0.4, 0.4), rng.randf() * TAU, rng.randf_range(-0.4, 0.4)))
		rows.append([Transform3D(turn.scaled(Vector3.ONE * size * rng.randf_range(0.4, 2.0)), Vector3(x, 0.004, rng.randf_range(far, 11.0))), rng.randf()])
	scatter(chip_mesh(), {"low": Color(low), "high": Color(high), "height": 0.4}, rows)


func _grass(from: float, reach: float, far: float, count: int, low: String, high: String, tall_blades: float) -> void:
	var rows: Array = []
	var patches := FastNoiseLite.new()
	patches.seed = rng.randi() % 1000
	patches.frequency = 0.22
	for index in count:
		var x := lerpf(from, reach, sqrt(rng.randf())) * (1.0 if index % 2 else -1.0)
		var z := rng.randf_range(far, 12.0)
		# It grows in patches.
		var thick := patches.get_noise_2d(x, z) + 0.35
		if thick > 0.0:
			var high_blade := tall_blades * rng.randf_range(0.45, 1.1) * clampf(thick * 1.6, 0.4, 1.2)
			rows.append([Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(1.0, high_blade, 1.0)), Vector3(x, -0.01, z)), rng.randf()])
	scatter(grass_mesh(), {"low": Color(low), "high": Color(high), "sway": 0.06, "translucency": Vector3(0.35, 0.5, 0.12)}, rows)


# Sets are built ahead of time: shared rain only changes when one is entered.
func _enter_tree() -> void:
	if _rain >= 0.0:
		set_weather(_rain, _snow)


## Keeps the rain ahead of the walker; `clear` metres stay dry (a roof overhead).
func follow(camera: Camera3D, clear: float) -> void:
	var ahead := -camera.global_basis.z
	var at := camera.global_position + Vector3(ahead.x, 0, ahead.z).normalized() * (clear + 9.0)
	if drifting != null:
		drifting.global_position = Vector3(at.x, 3.4, at.z)
	if rainfall != null:
		rainfall.global_position = Vector3(at.x, 9.0, at.z)
		splashes.global_position = Vector3(at.x, 0.03, at.z)


func _sky_tone(id: String) -> Dictionary:
	return SKIES[id] as Dictionary


## Sky, fog, exposure and key light. key 0 keeps the set lamp-lit.
func _mood(sky_id: String, outdoors: bool, fog: Color, density: float, ambient: Color, ambient_energy: float, key: float, key_turn: Vector3 = Vector3(-38, 28, 0), rain: float = 0.0) -> void:
	var tone := _sky_tone(sky_id)
	var sky := Sky.new()
	sky.radiance_size = Sky.RADIANCE_SIZE_64
	sky.process_mode = Sky.PROCESS_MODE_QUALITY
	sky.sky_material = shader_material("sky", {"zenith": tone.zenith, "horizon": tone.horizon, "moon_color": tone.moon, "moon_direction": tone.at})
	environment = Environment.new()
	environment.sky = sky
	environment.background_mode = Environment.BG_SKY if outdoors else Environment.BG_COLOR
	environment.background_color = fog.darkened(0.55)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = ambient
	environment.ambient_light_energy = ambient_energy * (1.0 if outdoors else 3.0)
	environment.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	environment.fog_enabled = true
	environment.fog_light_color = fog
	environment.fog_density = density
	environment.fog_sky_affect = 0.25
	environment.fog_sun_scatter = 0.12
	environment.tonemap_mode = Environment.TONE_MAPPER_ACES
	environment.tonemap_exposure = 1.3 if outdoors else 1.7
	environment.tonemap_white = 5.0
	environment.ssao_enabled = true
	environment.ssao_radius = 1.1
	environment.ssao_intensity = 2.4
	environment.glow_enabled = true
	environment.glow_intensity = 0.55
	environment.glow_bloom = 0.03
	environment.glow_hdr_threshold = 1.05
	environment.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	environment.adjustment_enabled = true
	environment.adjustment_contrast = 1.06
	environment.adjustment_saturation = 1.12
	var world := WorldEnvironment.new()
	world.environment = environment
	add_child(world)
	ray_open = outdoors
	ray_color = tone.moon
	if outdoors:
		ray_source = Vector4(tone.at.x, tone.at.y, tone.at.z, 0.55)
	else:
		# Dust that hangs in the lamplight.
		spray(Vector3(0, 2.0, -3.0), Vector3(5.0, 1.8, 10.0), {
			"amount": 70, "lifetime": 9.0, "direction": Vector3(0.4, 0.3, 0.2), "spread": 180.0, "gravity": Vector3.ZERO,
			"initial_velocity_min": 0.03, "initial_velocity_max": 0.14, "scale_amount_min": 0.4, "scale_amount_max": 1.4,
			"color": Color(ambient.lightened(0.4), 0.30), "size": 0.028,
		})
	if key > 0.0:
		var moon := DirectionalLight3D.new()
		moon.light_color = tone.moon
		moon.light_energy = key
		# A full highlight would burn the puddles white.
		moon.light_specular = 0.22
		moon.rotation_degrees = key_turn
		moon.shadow_enabled = true
		moon.shadow_blur = 2.2
		moon.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
		moon.directional_shadow_max_distance = 42.0
		add_child(moon)
	else:
		# Lamp-lit places have one lamp that throws shadows down the lane.
		var key_lamp := SpotLight3D.new()
		key_lamp.light_color = ambient.lerp(Color.WHITE, 0.35)
		key_lamp.light_energy = 5.0
		key_lamp.light_specular = 0.3
		key_lamp.position = Vector3(-2.6, 4.2, 1.5)
		key_lamp.rotation_degrees = Vector3(-21, -11, 0)
		key_lamp.spot_range = 24.0
		key_lamp.spot_angle = 38.0
		key_lamp.shadow_enabled = true
		key_lamp.shadow_blur = 2.0
		add_child(key_lamp)
	if rain > 0.0 and outdoors:
		var flash := DirectionalLight3D.new()
		flash.light_color = Color("#cfe2ff")
		flash.light_energy = 0.0
		flash.rotation_degrees = Vector3(-24, -150, 0)
		add_child(flash)
		animate(flash, "lightning", 1.0)
	if rain > 0.0:
		_rainfall()
	_rain = rain


## What the air carries, beside rain: kind -> settings of the cloud.
const DRIFTS := {
	"snow": {"amount": 700, "speed": 1.25, "way": Vector3(0.35, -1, 0.1), "size": 0.055, "shape": 0, "sway": 0.22, "color": Color(0.90, 0.95, 1.0, 0.85)},
	"ash": {"amount": 300, "speed": 0.55, "way": Vector3(0.5, -1, 0.2), "size": 0.06, "shape": 2, "sway": 0.35, "color": Color(0.46, 0.44, 0.41, 0.85)},
	"embers": {"amount": 130, "speed": 0.85, "way": Vector3(0.6, 1, 0.1), "size": 0.034, "shape": 0, "sway": 0.45, "color": Color(4.2, 1.35, 0.30, 0.95)},
	"leaves": {"amount": 150, "speed": 1.7, "way": Vector3(1.0, -0.42, 0.25), "size": 0.16, "shape": 1, "sway": 0.40, "color": Color(0.46, 0.27, 0.10, 1.0)},
	"spores": {"amount": 200, "speed": 0.22, "way": Vector3(0.4, 0.5, 0.2), "size": 0.05, "shape": 0, "sway": 0.50, "color": Color(0.75, 1.5, 0.45, 0.70)},
}


func _drift(kind: String) -> void:
	drift_kind = kind
	var look := DRIFTS[kind] as Dictionary
	drifting = CPUParticles3D.new()
	drifting.amount = look.amount
	drifting.lifetime = 5.0
	drifting.preprocess = 5.0
	drifting.position = Vector3(0, 3.4, -4)
	drifting.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	drifting.emission_box_extents = Vector3(9, 3.6, 9)
	drifting.direction = look.way
	drifting.spread = 14.0
	drifting.gravity = Vector3.ZERO
	drifting.initial_velocity_min = float(look.speed) * 0.7
	drifting.initial_velocity_max = float(look.speed) * 1.3
	drifting.scale_amount_min = 0.55
	drifting.scale_amount_max = 1.35
	var tint := look.color as Color
	var card := QuadMesh.new()
	card.size = Vector2.ONE * float(look.size)
	card.material = shader_material("drift", {"color": Vector4(tint.r, tint.g, tint.b, tint.a), "shape": look.shape, "sway": look.sway})
	drifting.mesh = card
	drifting.layers = 2
	drifting.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(drifting)


func _rainfall() -> void:
	var drops := CPUParticles3D.new()
	drops.amount = 420
	drops.lifetime = 0.62
	drops.preprocess = 1.0
	drops.position = Vector3(0, 9.0, -2)
	drops.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	drops.emission_box_extents = Vector3(9, 1.5, 9)
	drops.direction = Vector3(0.12, -1, 0.05)
	drops.spread = 2.0
	drops.gravity = Vector3.ZERO
	drops.initial_velocity_min = 15.0
	drops.initial_velocity_max = 19.0
	var streak := BoxMesh.new()
	streak.size = Vector3(0.010, 0.55, 0.010)
	var water_drop := StandardMaterial3D.new()
	water_drop.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	water_drop.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water_drop.albedo_color = Color(0.72, 0.84, 0.92, 0.26)
	# A drop right against the lens would draw a bar across the screen.
	water_drop.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA
	water_drop.distance_fade_min_distance = 1.0
	water_drop.distance_fade_max_distance = 3.0
	streak.material = water_drop
	drops.mesh = streak
	drops.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(drops)
	rainfall = drops
	# Each drop bursts on the ground.
	splashes = spray(Vector3(0, 0.03, -2), Vector3(8, 0.01, 9), {
		"amount": 260, "lifetime": 0.28, "randomness": 1.0, "direction": Vector3.UP, "spread": 48.0,
		"initial_velocity_min": 0.7, "initial_velocity_max": 1.9, "gravity": Vector3(0, -11, 0),
		"scale_amount_min": 0.5, "scale_amount_max": 1.4, "color": Color(0.74, 0.86, 0.94, 0.42), "size": 0.035,
	})


## Support for a route lever, drawn by the runtime as a sprite at eye level.
func _lever_stand(at: Vector3) -> void:
	box("ashlar", at + Vector3(0, 0.12, 0), Vector3(1.5, 0.24, 0.9))
	box("plate", at + Vector3(0, 0.5, 0), Vector3(1.0, 0.7, 0.5))
	pipe([at + Vector3(0.62, 0, -0.1), at + Vector3(0.62, 0.95, -0.1)], 0.07, "brass")


func _sea(level: float = -1.4, chop: float = 0.32, foam: float = 0.6) -> void:
	by_the_sea = true
	water(Vector3(0, level, -34), Vector2(150, 110), {"chop": chop, "foam": foam})


# --- Act I: the last crossing -------------------------------------------------

## Harbour street: houses on the left, moored boats on the right, the lighthouse ahead.
func bt_quay() -> void:
	_mood("harbor", true, Color("#2b4a52"), 0.011, Color("#6d8c96"), 0.62, 1.5, Vector3(-30, 150, 0), 1.0)
	_sea()
	box("quay", Vector3(-3.5, -1.5, -8), Vector3(16, 3, 56))
	box("ashlar", Vector3(4.25, 0.06, -8), Vector3(0.7, 0.34, 56))
	for index in 5:
		place(Vector3(-6.6 - (index % 2) * 0.6, 0, 12.5 - index * 8.1), 90, house.bind(7.4, [5.6, 7.9, 6.2, 8.6, 5.9][index], ["plaster", "brick", "limewash", "stone", "plaster"][index], 0.45, ["paint", "wood", "paint_red", "wood", "paint"][index]))
	for z: float in [6.5, -4.0, -14.5]:
		place(Vector3(-4.7, 0, z), 90, street_lamp.bind(3.6))
	for z: float in [8.0, 2.0, -4.0, -10.0, -16.0]:
		place(Vector3(4.2, 0.2, z), 0, bollard)
	var fleet := [[Vector3(7.6, -1.3, 1.5), 84.0, 7.5, "paint_red"], [Vector3(7.9, -1.3, -8.5), 94.0, 8.6, "paint"], [Vector3(8.0, -1.3, -19.0), 88.0, 7.0, "paint_white"]]
	for data: Array in fleet:
		moving(data[0], data[1], "bob", 0.9, Vector3.UP, boat.bind(data[2], data[3]))
		tube("rope", [Vector3(4.2, 0.55, data[0].z + 2.0), Vector3(5.2, -0.35, data[0].z + 1.4), Vector3(6.4, -0.3, data[0].z + 0.8)], 0.03)
	for spot: Vector3 in [Vector3(-5.2, 0, 2.6), Vector3(3.2, 0, -17.5), Vector3(-4.9, 0, -9.5)]:
		place(spot, 20, cargo.bind(4))
	for spot: Vector3 in [Vector3(3.3, 0, 5.2), Vector3(3.3, 0, 4.2), Vector3(-4.0, 0, -5.8)]:
		place(spot, rng.randf_range(60, 110), fish_box)
	sheet("net", Vector3(-5.9, 3.2, 0.6), Vector3(-5.9, 3.0, -3.0), Vector3(-5.2, 0.3, 0.9), Vector3(-5.1, 0.1, -3.2), Vector3(0.6, 0, 0))
	for index in 3:
		var z := 3.0 - index * 9.0
		tube("rope", [Vector3(-6.4, 5.2, z), Vector3(-1.0, 4.35, z - 1.0), Vector3(4.4, 4.9, z - 2.0)], 0.018)
		post("timber", Vector3(4.4, 0, z - 2.0), 0.08, 5.0)
		for bulb in 7:
			var t := (bulb + 1) / 8.0
			var at := Vector3(lerpf(-6.4, 4.4, t), 5.2 - sin(t * PI) * 0.72 - t * 0.3, z - 2.0 * t)
			ball("light:%s:3.2" % ["#ffb45e", "#ff6a4a", "#ffe0a0"][bulb % 3], at - Vector3(0, 0.1, 0), Vector3.ONE * 0.13)
			halo(at, "#ff9c48", 1.1, 0.3)
	place(Vector3(13, -1, -26), 200, crane.bind(12.0, 7.0))
	shore(Vector3(-6, -1.6, -46), Vector3(26, -1.6, -58), 14, 5.0)
	place(Vector3(9, 1.0, -60), 0, lighthouse.bind(27.0))
	place(Vector3(-14, 0, -52), 12, village.bind(5, 26.0))
	mist(Vector3(3, 0.25, -14), Vector2(34, 34), "#8fb6bf", 0.16)
	gate("bt_net_loft", Vector3(-3.7, 0, -20.2), 24, "timber", [Vector3(-0.9, 1.7, -11)], "stone")
	gate("bt_fish_market", Vector3(1.0, 0, -21.5), 0, "iron", [Vector3(0.6, 1.7, -11)], "brick", "#bdf0e2")


## Timber loft under a high roof, moonlight through the gable.
func bt_net_loft() -> void:
	_mood("warm_room", false, Color("#2a2a2a"), 0.014, Color("#a08c74"), 0.75, 2.2, Vector3(-40, 66, 0))
	box("deck", Vector3(0, -0.2, -6), Vector3(14, 0.4, 46))
	_barn_shell(7.0, 4.2, 8.2, "wood", 16.0, -24.0)
	for index in 9:
		var z := 13.0 - index * 4.4
		_truss(z, 7.0, 4.2, 8.2)
		if index % 2 == 1:
			hanging_lamp(Vector3([-2.6, 2.6][index / 2 % 2], 4.3, z), 0.9, WARM, 3.0, 9.0)
	for index in 6:
		var side := -1.0 if index % 2 == 0 else 1.0
		var z := 7.0 - index * 4.6
		sheet("net", Vector3(side * 2.4, 5.6, z), Vector3(side * 6.2, 5.0, z - 1.0), Vector3(side * 3.6, 1.9, z), Vector3(side * 6.4, 1.2, z - 1.4), Vector3(0, -0.9, 0.3))
		for float_index in 6:
			ball(["paint_red", "limewash", "brass"][float_index % 3], Vector3(side * lerpf(2.5, 6.2, float_index / 5.0), 5.45 - float_index * 0.1, z - float_index * 0.18), Vector3.ONE * 0.24)
	for spot: Vector3 in [Vector3(-5.2, 0, 4.0), Vector3(5.3, 0, -1.0), Vector3(-5.2, 0, -6.5), Vector3(5.2, 0, -13.0), Vector3(-5.0, 0, -16.0)]:
		place(spot, 10, cargo.bind(5))
	# Net bench and half-built hull: what the loft is for.
	place(Vector3(5.2, 0, -6.5), 90, table.bind(3.6, 1.1, "wood"))
	for index in 5:
		ring("rope", Vector3(5.0 + rng.randf_range(-0.3, 0.3), 0.97, -5.2 - index * 0.65), 0.2, 0.05, Vector3.ZERO, 14)
	place(Vector3(-4.6, 1.5, -11.5), 82, boat.bind(6.0, "wood", false))
	for z: float in [-9.8, -13.0]:
		box("timber", Vector3(-4.6, 0.45, z), Vector3(1.6, 0.9, 0.2))
	# Gable with a great round window, on the axis.
	_round_window(Vector3(0, 5.2, -23.7), 1.7, "#bfe0f0", 1.6)
	for side: float in [-1.0, 1.0]:
		window(Vector3(side * 3.6, 2.2, -23.75), Vector2(1.4, 1.8), false)
	shaft(Vector3(0, 5.2, -23.0), Vector3(0.8, 0.2, -9.0), 2.6, 4.8, "#a9d2e6", 0.22)
	for index in 4:
		shaft(Vector3(6.6, 5.4, 6.0 - index * 6.5), Vector3(-1.5, 0.0, 3.0 - index * 6.5), 0.4, 1.5, "#a9d2e6", 0.16)
	light(Vector3(0, 4.6, -19), "#a9d2e6", 4.5, 13.0, false)
	mist(Vector3(0, 0.3, -8), Vector2(12, 26), "#c9a878", 0.06)
	gate("bt_breakwater", Vector3(0, 0, -23.7), 0, "timber")


func _barn_shell(half: float, eaves: float, ridge: float, wall: String, from_z: float, to_z: float) -> void:
	var length := from_z - to_z
	var middle := (from_z + to_z) * 0.5
	var pitch := rad_to_deg(atan2(ridge - eaves, half))
	for side: float in [-1.0, 1.0]:
		box(wall, Vector3(side * (half + 0.1), eaves * 0.5, middle), Vector3(0.2, eaves, length))
		box("timber", Vector3(side * half, 0.35, middle), Vector3(0.14, 0.24, length))
		box("timber", Vector3(side * half, eaves - 0.2, middle), Vector3(0.3, 0.3, length))
		# Boards with gaps the moon gets through.
		var boards := 9
		for index in boards:
			var t := (index + 0.5) / boards
			box("wood", Vector3(side * half * (1.0 - t), lerpf(eaves, ridge, t), middle), Vector3(half / boards / cos(deg_to_rad(pitch)) * 0.95, 0.07, length), Vector3(0, 0, -side * pitch))
	pierced_wall(wall, Vector3(0, eaves * 0.5, to_z), Vector3(half * 2.0, eaves, 0.25), [0.0])
	for index in 10:
		var t := (index + 0.5) / 10.0
		box(wall, Vector3(0, lerpf(eaves, ridge, t), to_z), Vector3(half * 2.0 * (1.0 - t) + 0.3, (ridge - eaves) / 10.0 + 0.02, 0.25))


func _truss(z: float, half: float, eaves: float, ridge: float) -> void:
	for side: float in [-1.0, 1.0]:
		box("timber", Vector3(side * (half - 0.25), eaves * 0.5, z), Vector3(0.36, eaves, 0.36))
		tube("timber", [Vector3(side * half, eaves, z), Vector3(0, ridge - 0.15, z)], 0.17, -1.0, 1, 4)
		tube("timber", [Vector3(side * (half - 0.3), eaves - 1.4, z), Vector3(side * (half - 1.7), eaves, z)], 0.12, -1.0, 1, 4)
		tube("timber", [Vector3(side * 0.2, eaves + 0.1, z), Vector3(side * half * 0.5, (eaves + ridge) * 0.5, z)], 0.11, -1.0, 1, 4)
	box("timber", Vector3(0, eaves, z), Vector3(half * 2.0, 0.34, 0.3))
	box("timber", Vector3(0, (eaves + ridge) * 0.5, z), Vector3(0.28, ridge - eaves, 0.28))
	for side: float in [-1.0, 1.0]:
		box("iron", Vector3(side * (half - 0.3), eaves, z + 0.17), Vector3(0.5, 0.5, 0.03))


func _round_window(at: Vector3, radius: float, color: String, energy: float, frame: String = "ashlar") -> void:
	_ray_window(at, radius, color)
	post("light:%s:%.1f" % [color, energy], at, radius, 0.06, -1.0, Vector3(90, 0, 0), 28)
	ring(frame, at + Vector3(0, 0, 0.1), radius * 1.06, radius * 0.1, Vector3(90, 0, 0), 28)
	ring("iron", at + Vector3(0, 0, 0.1), radius * 0.5, radius * 0.025, Vector3(90, 0, 0), 20)
	for spoke in 6:
		box("iron", at + Vector3(0, 0, 0.1), Vector3(radius * 0.05, radius * 2.0, 0.07), Vector3(0, 0, spoke * 30.0))
	halo(at + Vector3(0, 0, 0.5), color, radius * 5.0, 0.4)


## Cast-iron market hall, flooded ankle-deep, fish stalls on both sides.
func bt_fish_market() -> void:
	_mood("cold_room", false, Color("#16302f"), 0.017, Color("#5f8a84"), 0.55, 1.8, Vector3(-58, 30, 0))
	box("tile", Vector3(0, -0.2, -6), Vector3(20, 0.4, 48))
	for index in 8:
		var z := 12.0 - index * 5.0
		for side: float in [-1.0, 1.0]:
			place(Vector3(side * 4.4, 0, z), 0, _iron_column.bind(4.3))
			tube("paint", [Vector3(side * 4.4, 4.2, z), Vector3(side * 6.6, 5.6, z), Vector3(side * 9.2, 4.6, z)], 0.09)
		tube("paint", [Vector3(-4.4, 4.2, z), Vector3(-3.2, 6.0, z), Vector3(0, 7.2, z), Vector3(3.2, 6.0, z), Vector3(4.4, 4.2, z)], 0.12, -1.0, 4)
		ring("paint", Vector3(-3.7, 4.75, z), 0.42, 0.04, Vector3(90, 0, 0), 14)
		ring("paint", Vector3(3.7, 4.75, z), 0.42, 0.04, Vector3(90, 0, 0), 14)
		if index % 2 == 0:
			hanging_lamp(Vector3(-2.3 if index % 4 == 0 else 2.3, 5.6, z - 2.2), 1.9, "#bdf0e2", 3.4, 9.5)
	for side: float in [-1.0, 1.0]:
		box("tile", Vector3(side * 9.6, 2.2, -6), Vector3(0.3, 4.4, 48))
		for row in 3:
			box("paint", Vector3(side * [4.4, 2.9, 1.0][row], [4.3, 6.2, 7.1][row], -6), Vector3(0.14, 0.2, 48))
		# Glazed roof: lit sky panes, some missing.
		for index in 16:
			if rng.randf() < 0.82:
				box("light:#6fa9b5:0.45", Vector3(side * 1.95, 6.72, 14.0 - index * 2.5), Vector3(2.3, 0.03, 2.3), Vector3(0, 0, -side * 24.0))
			box("paint", Vector3(side * 7.0, 5.2, 14.0 - index * 2.5), Vector3(5.4, 0.08, 2.5), Vector3(0, 0, side * 14.0))
	for index in 5:
		var z := 6.5 - index * 5.2
		for side: float in [-1.0, 1.0]:
			place(Vector3(side * 6.0, 0, z), -side * 90.0, _fish_stall.bind(["oilskin", "carpet", "weed", "cloth"][(index + (1 if side > 0.0 else 0)) % 4]))
	for index in 4:
		shaft(Vector3(1.6, 6.8, 6.0 - index * 6.5), Vector3(-1.2, 0.1, 3.5 - index * 6.5), 1.6, 3.0, "#8fd0d8", 0.13)
	# Clock gate closing the hall.
	pierced_wall("brick", Vector3(0, 3.6, -26), Vector3(20, 7.4, 0.6), [0.0])
	arch("ashlar", Vector3(0, 0, -25.6), 4.2, 4.4, 0.5, 0.5)
	pierced_wall("paint", Vector3(0, 2.0, -25.66), Vector3(4.2, 4.0, 0.08), [0.0])
	_round_window(Vector3(0, 6.0, -25.5), 0.95, "#e8f4d8", 1.5, "brass")
	box("iron", Vector3(0.12, 6.2, -25.2), Vector3(0.07, 0.8, 0.04), Vector3(0, 0, -20))
	box("iron", Vector3(-0.2, 5.95, -25.2), Vector3(0.07, 0.55, 0.04), Vector3(0, 0, 70))
	mist(Vector3(0, 0.35, -8), Vector2(18, 34), "#8fd0c4", 0.13)
	gate("bt_breakwater", Vector3(0, 0, -25.6), 0, "iron", [], "", "#bdf0e2")


func _iron_column(height: float) -> void:
	lathe("paint", Vector3.ZERO, [Vector2(0.001, 0), Vector2(0.32, 0), Vector2(0.32, 0.25), Vector2(0.2, 0.42), Vector2(0.22, 0.6), Vector2(0.13, 0.72), Vector2(0.11, height - 0.6), Vector2(0.18, height - 0.5), Vector2(0.14, height - 0.4), Vector2(0.32, height - 0.05), Vector2(0.32, height)], Vector3.ZERO, 12)


func _fish_stall(awning: String) -> void:
	box("tile", Vector3(0, 0.45, 0), Vector3(3.6, 0.9, 1.3))
	box("paint_white", Vector3(0, 0.96, 0.1), Vector3(3.7, 0.08, 1.5), Vector3(9, 0, 0))
	box("limewash", Vector3(0, 1.02, 0.1), Vector3(3.4, 0.09, 1.25), Vector3(9, 0, 0))
	for index in 14:
		fish(Vector3(rng.randf_range(-1.55, 1.55), 1.09, rng.randf_range(-0.25, 0.5)), rng.randf_range(60, 120))
	for side: float in [-1.0, 1.0]:
		post("iron", Vector3(side * 1.75, 0, 0.75), 0.035, 2.5)
		post("iron", Vector3(side * 1.75, 0, -0.7), 0.035, 3.1)
	sheet(awning, Vector3(-1.9, 3.1, -0.75), Vector3(1.9, 3.1, -0.75), Vector3(-1.9, 2.45, 1.1), Vector3(1.9, 2.45, 1.1), Vector3(0, -0.12, 0), 0.03)
	for index in 7:
		tube("iron", [Vector3(-1.5 + index * 0.5, 2.6, -0.4), Vector3(-1.5 + index * 0.5, 2.3, -0.4), Vector3(-1.42 + index * 0.5, 2.2, -0.4)], 0.014, -1.0, 2, 5)
		if rng.randf() < 0.6:
			ball("glass", Vector3(-1.48 + index * 0.5, 1.92, -0.4), Vector3(0.14, 0.62, 0.22))


## Storm-beaten jetty between two seas, a ship breaking up on the right.
func bt_breakwater() -> void:
	_mood("harbor", true, Color("#28434f"), 0.010, Color("#7496a4"), 0.6, 1.9, Vector3(-28, 160, 0), 1.0)
	_sea(-1.0, 0.55, 1.0)
	box("quay", Vector3(0, -1.4, -10), Vector3(8.6, 2.8, 62))
	for side: float in [-1.0, 1.0]:
		for index in 15:
			box("ashlar", Vector3(side * 4.05, 0.2 + (0.0 if index % 4 else -0.12), 17.0 - index * 3.5), Vector3(0.8, 0.62, 3.3), Vector3(0, 0, rng.randf_range(-3, 3)))
		for index in 22:
			place(Vector3(side * rng.randf_range(6.0, 9.2), rng.randf_range(-1.2, 0.1), 14.0 - index * 2.1), rng.randf() * 360.0, sea_block.bind(rng.randf_range(1.5, 2.2)))
	for z: float in [7.0, -5.0, -17.0]:
		place(Vector3(-3.7, 0, z), 90, street_lamp.bind(3.2, "#a8dcea"))
	for z: float in [3.0, -3.0, -9.0, -15.0]:
		place(Vector3(3.5, 0, z), 0, bollard)
		chain(Vector3(3.5, 0.55, z), Vector3(3.5, 0.55, z - 6.0), 0.35, 0.2)
	place(Vector3(3.2, 0, 1.0), 70, fish_box)
	place(Vector3(-3.3, 0, -12.5), 0, cargo.bind(3))
	# The wreck: keel up on the rocks, ribs showing.
	place(Vector3(15, -0.6, -20), 118, func() -> void:
		_xf.basis = _xf.basis * Basis.from_euler(Vector3(0.42, 0, 0.16))
		boat(24.0, "rust", false)
		box("paint_white", Vector3(-5, 3.4, 0), Vector3(5, 4.2, 4.6))
		for index in 4:
			box("glass", Vector3(-6.6 + index * 1.1, 4.2, 2.33), Vector3(0.7, 0.7, 0.05))
		lathe("paint_red", Vector3(-5.5, 5.4, 0), [Vector2(0.9, 0), Vector2(0.75, 3.4), Vector2(0.001, 3.4)], Vector3.ZERO, 14)
		post("iron", Vector3(4, 1, 0), 0.16, 9.0, 0.07)
		for line: float in [-9.0, 10.5]:
			tube("rope", [Vector3(4, 9.6, 0), Vector3(line, 2, 0)], 0.03)
	)
	shore(Vector3(11, -1.4, -10), Vector3(22, -1.4, -30), 12, 3.4)
	shore(Vector3(-12, -1.6, -18), Vector3(-26, -1.6, -34), 10, 3.8)
	place(Vector3(0, 0, -31), 0, func() -> void:
		lathe("paint_red", Vector3.ZERO, [Vector2(1.7, -1), Vector2(1.5, 0.6), Vector2(1.0, 0.7), Vector2(0.75, 5.0), Vector2(1.2, 5.1), Vector2(1.2, 5.3), Vector2(0.001, 5.3)], Vector3.ZERO, 16)
		ball("light:#ff5a3c:4.0", Vector3(0, 5.8, 0), Vector3.ONE * 0.6)
		halo(Vector3(0, 5.8, 0), "#ff4a30", 7.0, 0.9)
		rail(2.6)
	)
	place(Vector3(-17, 1, -62), 0, lighthouse.bind(25.0))
	for index in 3:
		mist(Vector3(rng.randf_range(-7, 7), 0.5 + index * 0.35, 6.0 - index * 8.0), Vector2(20, 14), "#a9c9d4", 0.15)
	gate("bt_crane_walk", Vector3(-1.75, 0, -20.0), 8, "iron", [Vector3(-0.4, 1.7, -10)], "plate", "#cfeaf2")
	gate("bt_undertow", Vector3(1.95, 0, -20.4), -8, "stone", [Vector3(0.4, 1.7, -10)], "stone", "#8fe0dc")


## High steel walkway in the crane's arms, water twelve metres below.
func bt_crane_walk() -> void:
	_mood("harbor", true, Color("#2a4654"), 0.010, Color("#7b9cab"), 0.62, 2.0, Vector3(-34, 145, 0), 0.6)
	_sea(-12.0, 0.4, 0.8)
	box("grate", Vector3(0, -0.08, -8), Vector3(7.4, 0.16, 56))
	for side: float in [-1.0, 1.0]:
		girder(Vector3(side * 3.8, -0.4, 20), Vector3(side * 3.8, -0.4, -36), 0.9)
		place(Vector3(side * 3.75, 0, -8), 90, rail.bind(56.0, "paint_red"))
	for index in 8:
		var z := 13.0 - index * 6.0
		for side: float in [-1.0, 1.0]:
			girder(Vector3(side * 4.3, -6.0, z), Vector3(side * 4.3, 6.4, z), 0.42)
			girder(Vector3(side * 4.3, 6.2, z), Vector3(side * 4.3, 2.6, z - 5.8), 0.2)
			tube("rust", [Vector3(side * 4.3, 3.8, z), Vector3(side * 2.4, 6.2, z)], 0.1)
		girder(Vector3(-4.3, 6.3, z), Vector3(4.3, 6.3, z), 0.5)
		if index % 2 == 1:
			lamp(Vector3(-4.0 if index % 4 == 1 else 4.0, 3.1, z + 0.3), "#cfeaf2" if index % 4 == 1 else "#ff6a48", 3.4, 9.5, 0.22)
	for side: float in [-1.0, 1.0]:
		girder(Vector3(side * 1.6, 6.8, 18), Vector3(side * 1.6, 6.8, -34), 0.5, "paint_red")
		pipe([Vector3(side * 4.05, -0.9, 18), Vector3(side * 4.05, -0.9, -34)], 0.14, "iron")
	# Trolley, hook and a swinging container ahead.
	box("paint_red", Vector3(0, 6.2, -19), Vector3(3.4, 0.8, 2.2))
	moving(Vector3(0, 6.0, -19), 8.0, "sway", 0.6, Vector3(0.5, 0, 1), func() -> void:
		for x: float in [-1.0, 1.0]:
			tube("iron", [Vector3(x * 0.3, 0, 0), Vector3(x * 1.7, -1.3, 0)], 0.03)
	)
	for data: Array in [[Vector3(-12, -12, -16), 20.0, 24.0], [Vector3(14, -12, -26), 160.0, 28.0], [Vector3(-20, -12, -44), 40.0, 30.0]]:
		place(data[0], data[1], crane.bind(data[2], 13.0))
	for stack in 12:
		place(Vector3(rng.randf_range(9, 20), -11.5, rng.randf_range(-40, 2)), 90.0 * (stack % 2), func() -> void:
			for level in rng.randi_range(1, 3):
				box(["paint", "paint_red", "rust", "paint_white"][rng.randi() % 4], Vector3(0, 1.3 + level * 2.6, 0), Vector3(6.0, 2.5, 2.4))
		)
	box("quay", Vector3(16, -12.4, -20), Vector3(20, 2.0, 60))
	place(Vector3(-13, -12, -8), 85, boat.bind(17.0, "paint_red"))
	place(Vector3(-4, -10, -74), 0, lighthouse.bind(32.0))
	# Cabin at the end of the walk.
	pierced_wall("paint", Vector3(0, 1.8, -25.1), Vector3(6.4, 3.8, 0.2), [0.0])
	for side: float in [-1.0, 1.0]:
		box("paint", Vector3(side * 3.1, 1.8, -28.2), Vector3(0.2, 3.8, 6.4))
		box("light:#ffb45e:1.5", Vector3(side * 2.3, 2.0, -24.96), Vector3(1.4, 1.0, 0.05))
	box("rust", Vector3(0, 3.75, -28.0), Vector3(6.8, 0.16, 6.6))
	halo(Vector3(0, 2.0, -24.4), WARM, 7.0, 0.35)
	light(Vector3(0, 2.6, -22.5), WARM, 3.6, 9.0)
	mist(Vector3(0, -3.5, -12), Vector2(50, 50), "#8fb0bc", 0.2)
	gate("bt_customs_house", Vector3(0, 0, -25.0), 0, "iron")


## Under the pier: forest of piles, planks overhead, water on both sides.
func bt_undertow() -> void:
	_mood("cold_room", true, Color("#15363c"), 0.021, Color("#5a8f90"), 0.52, 2.4, Vector3(-52, 158, 0))
	_sea(-0.75, 0.16, 0.7)
	for index in 16:
		box("deck", Vector3(rng.randf_range(-0.06, 0.06), -0.1, 17.5 - index * 2.9), Vector3(6.4, 0.18, 2.8), Vector3(rng.randf_range(-0.6, 0.6), rng.randf_range(-1, 1), rng.randf_range(-0.7, 0.7)))
	for index in 11:
		var z := 14.0 - index * 3.8
		for x: float in [-10.5, -7.2, -3.9, 3.9, 7.2, 10.5]:
			place(Vector3(x + rng.randf_range(-0.2, 0.2), 0, z), 0, pile.bind(4.0, rng.randf_range(-2, 2)))
		box("timber", Vector3(0, 3.95, z), Vector3(24, 0.36, 0.34))
		if index % 2 == 0:
			for side: float in [-1.0, 1.0]:
				tube("timber", [Vector3(side * 3.9, 0.4, z), Vector3(side * 7.2, 3.6, z)], 0.1, -1.0, 1, 5)
	for index in 21:
		if index % 5 != 3:
			box("deck", Vector3(0, 4.2, 16.0 - index * 2.0), Vector3(24, 0.12, 1.8))
		else:
			for ray in 3:
				shaft(Vector3(-5.0 + ray * 4.6, 4.3, 16.0 - index * 2.0), Vector3(-6.2 + ray * 4.6, -0.7, 14.2 - index * 2.0), 0.8, 1.9, "#8fe0dc", 0.20)
	for index in 8:
		var side := -1.0 if index % 2 == 0 else 1.0
		var z := 7.0 - index * 3.4
		tube("weed", [Vector3(side * 3.7, 3.8, z), Vector3(side * 3.5, 2.6, z + 0.2), Vector3(side * 3.65, 1.5, z)], 0.05, 0.015)
		anemones(Vector3(side * 4.0, 0.0, z), GREEN if index % 3 else "#ff8a70", 4, 0.35)
	lamp(Vector3(-3.6, 2.5, 3.0), "#ffb45e", 2.6, 8.0)
	lamp(Vector3(3.6, 2.5, -8.0), GREEN, 3.2, 9.0)
	light(Vector3(-3.4, 1.4, -15.0), GREEN, 3.2, 9.0)
	moving(Vector3(7.0, -0.7, -5.0), 70, "bob", 0.8, Vector3.UP, boat.bind(5.0, "paint", false))
	sheet("net", Vector3(3.9, 3.7, -12.0), Vector3(7.2, 3.6, -12.4), Vector3(4.1, 0.0, -11.6), Vector3(7.0, 0.3, -12.2), Vector3(0, 0, 0.7))
	# Way out: stone arch with the sea's light behind it.
	box("quay", Vector3(-7.0, 2.0, -27), Vector3(8.8, 6.0, 1.2))
	box("quay", Vector3(7.0, 2.0, -27), Vector3(8.8, 6.0, 1.2))
	arch("ashlar", Vector3(0, -0.4, -26.6), 5.2, 4.2, 0.6, 1.4)
	pierced_wall("timber", Vector3(0, 1.8, -26.9), Vector3(5.6, 4.4, 0.16), [0.0])
	gate("bt_customs_house", Vector3(0, 0, -26.7), 0, "timber", [], "", GREEN)
	halo(Vector3(0, 1.8, -29), "#8fe0dc", 12.0, 0.55)
	mist(Vector3(0, 0.05, -10), Vector2(24, 30), "#7fd0c8", 0.2)


## Upper deck of the ferry, wheelhouse and funnel ahead.
func bt_ferry_deck() -> void:
	_mood("harbor", true, Color("#2b3f49"), 0.010, Color("#76909c"), 0.6, 1.7, Vector3(-30, 150, 0), 1.0)
	_sea(-5.0, 0.6, 0.9)
	_ferry_deck(4.7, 20.0, -20.0)
	for index in 4:
		for side: float in [-1.0, 1.0]:
			var z := 8.5 - index * 7.6
			place(Vector3(side * 5.0, 1.35, z), 90, boat.bind(4.4, "paint_white", false))
			for end: float in [-1.4, 1.4]:
				tube("paint_white", [Vector3(side * 3.95, 0, z + end), Vector3(side * 4.0, 2.4, z + end), Vector3(side * 4.4, 3.0, z + end), Vector3(side * 5.0, 2.7, z + end)], 0.07)
				tube("rope", [Vector3(side * 5.0, 2.7, z + end), Vector3(side * 5.0, 1.8, z + end)], 0.02, -1.0, 1, 5)
	for z: float in [5.0, -5.0, -13.0]:
		for side: float in [-1.0, 1.0]:
			lathe("paint_white", Vector3(side * 3.0, 0, z), [Vector2(0.22, 0), Vector2(0.2, 0.75), Vector2(0.28, 0.95), Vector2(0.42, 1.25)], Vector3(0, 0, 0), 14)
			ball("paint_red", Vector3(side * 3.0, 1.2, z), Vector3(0.7, 0.36, 0.7))
	# Superstructure: two storeys of lit saloon, bridge, twin funnels.
	pierced_wall("paint_white", Vector3(0, 1.7, -20.6), Vector3(9.2, 3.4, 0.2), [0.0])
	for side: float in [-1.0, 1.0]:
		box("paint_white", Vector3(side * 4.5, 1.7, -23.6), Vector3(0.2, 3.4, 6.0))
	box("deck", Vector3(0, 3.5, -22.6), Vector3(10.4, 0.18, 6.4))
	place(Vector3(0, 3.6, -19.6), 0, rail.bind(10.2, "paint_white"))
	box("paint_white", Vector3(0, 5.0, -24), Vector3(6.6, 2.8, 3.6))
	box("timber", Vector3(0, 6.5, -23.6), Vector3(7.8, 0.2, 5.0))
	for index in 5:
		box("light:#ffb45e:1.7", Vector3(-2.5 + index * 1.25, 5.4, -22.17), Vector3(1.05, 1.0, 0.05))
		if index != 2:
			_porthole(Vector3(-3.6 + index * 1.8, 2.0, -20.48), 0.36)
	gate("bt_ferry_saloon", Vector3(0, 0, -20.5), 0, "timber")
	for x: float in [-1.7, 1.7]:
		lathe("paint_red", Vector3(x, 6.4, -28), [Vector2(1.0, 0), Vector2(0.85, 4.2), Vector2(0.95, 4.3), Vector2(0.95, 4.8), Vector2(0.001, 4.8)], Vector3(6, 0, 0), 18)
		lathe("iron", Vector3(x, 9.7, -27.6), [Vector2(0.9, 0), Vector2(0.88, 0.8)], Vector3(6, 0, 0), 18)
	halo(Vector3(0, 5.4, -21.6), WARM, 11.0, 0.4)
	light(Vector3(0, 4.4, -18.5), WARM, 5.0, 12.0)
	for data: Array in [[Vector3(-3.9, 2.9, 4.0), WARM], [Vector3(3.9, 2.9, -3.5), WARM], [Vector3(-3.9, 2.9, -11.0), "#ff6a4a"]]:
		post("paint_white", Vector3(data[0].x, 0, data[0].z), 0.05, 2.85)
		lamp(data[0], data[1], 3.2, 9.0)
	for index in 6:
		tube("rope", [Vector3(-3.6 + index * 1.45, 10.8, -24), Vector3(-4.45 if index < 3 else 4.45, 1.1, -2.0 - index % 3 * 5.5)], 0.014, -1.0, 1, 4)
	place(Vector3(-26, -4, -60), 0, lighthouse.bind(26.0))
	shore(Vector3(-40, -5, -58), Vector3(-10, -5, -66), 9, 6.0)
	mist(Vector3(0, -3.4, -14), Vector2(50, 50), "#8fb0bc", 0.2)


func _ferry_deck(half: float, from_z: float, to_z: float) -> void:
	var length := from_z - to_z
	var middle := (from_z + to_z) * 0.5
	box("deck", Vector3(0, -0.12, middle), Vector3(half * 2.0, 0.24, length))
	for side: float in [-1.0, 1.0]:
		box("timber", Vector3(side * (half - 0.1), 0.03, middle), Vector3(0.36, 0.14, length))
		box("rust", Vector3(side * (half + 0.02), -2.6, middle), Vector3(0.24, 5.0, length))
		box("paint_white", Vector3(side * (half + 0.04), -0.55, middle), Vector3(0.26, 0.5, length))
		place(Vector3(side * (half - 0.25), 0, middle), 90, rail.bind(length, "paint_white", 1.1))


func _porthole(at: Vector3, radius: float) -> void:
	post("light:#ffb45e:1.7", at, radius, 0.05, -1.0, Vector3(90, 0, 0), 18)
	ring("brass", at + Vector3(0, 0, 0.05), radius * 1.08, radius * 0.16, Vector3(90, 0, 0), 18)
	halo(at + Vector3(0, 0, 0.3), WARM, radius * 5.0, 0.3)


## The bow, ringed with lanterns: the Ferryman's arena.
func bt_ferryman_battle() -> void:
	_mood("harbor", true, Color("#2a3b45"), 0.009, Color("#74889a"), 0.55, 1.9, Vector3(-26, 158, 0), 1.0)
	_sea(-4.0, 0.75, 1.0)
	_ferry_deck(6.2, 18.0, -8.0)
	# Tapering bow.
	for index in 12:
		var t := index / 12.0
		var half := 6.2 * sqrt(1.0 - pow(t, 2.2))
		var z := -8.7 - index * 1.4
		box("deck", Vector3(0, -0.12, z), Vector3(half * 2.0, 0.24, 1.42))
		for side: float in [-1.0, 1.0]:
			box("rust", Vector3(side * half, -1.7, z), Vector3(0.35, 4.6, 1.75), Vector3(0, side * lerpf(2.0, 52.0, t * t), 0))
			post("paint_white", Vector3(side * (half - 0.2), 0, z), 0.05, 1.15)
	for side: float in [-1.0, 1.0]:
		var edge: Array = []
		for index in 12:
			edge.append(Vector3(side * (6.0 * sqrt(1.0 - pow(index / 12.0, 2.2))), 1.12, -8.7 - index * 1.4))
		tube("paint_white", edge, 0.05, -1.0, 1, 6)
	# Foremast with a lantern crown, and the great wheel of the ship behind the boss.
	post("timber", Vector3(0, 0, -19.5), 0.34, 15.0, 0.16)
	for level: float in [5.6, 9.4]:
		tube("timber", [Vector3(-5.2, level, -19.4), Vector3(5.2, level, -19.4)], 0.14, -1.0, 1, 8)
		sheet("cloth", Vector3(-4.7, level + 3.4, -19.7), Vector3(4.7, level + 3.4, -19.7), Vector3(-5.0, level + 0.2, -19.6), Vector3(5.0, level + 0.2, -19.6), Vector3(0, 0, 1.1), 0.04, 14, 7)
		for x: float in [-4.6, -2.3, 2.3, 4.6]:
			moving(Vector3(x, level, -19.3), 0, "sway", 0.9, Vector3(1, 0, 0.5), _lantern.bind(0.9))
			halo(Vector3(x, level - 1.0, -19.2), WARM, 2.6, 0.5)
	light(Vector3(0, 4.0, -16.5), WARM, 5.5, 13.0)
	for side: float in [-1.0, 1.0]:
		for z: float in [5.0, -2.5, -10.0]:
			post("timber", Vector3(side * 5.4, 0, z), 0.11, 4.2)
			tube("timber", [Vector3(side * 5.4, 4.1, z), Vector3(side * 4.4, 4.2, z)], 0.07, -1.0, 1, 6)
			moving(Vector3(side * 4.4, 4.15, z), 0, "sway", 0.85, Vector3(0.4, 0, 1), _lantern.bind(0.7))
			halo(Vector3(side * 4.4, 3.3, z), WARM, 2.6, 0.5)
		light(Vector3(side * 4.0, 3.0, -3.5), WARM, 4.0, 10.5)
		# Paddle boxes: the ferry never stopped turning.
		flywheel(Vector3(side * 8.6, -1.0, -3.0), 90, 4.2, 0.5, "rust")
		for z: float in [-13.0, -6.0]:
			tube("rope", [Vector3(0, 14.0, -19.5), Vector3(side * 5.8, 1.1, z)], 0.025, -1.0, 1, 5)
		place(Vector3(side * 5.0, 0, 1.4), 0, bollard)
		place(Vector3(side * 4.9, 0, -6.8), 15, cargo.bind(3))
	box("rust", Vector3(0, 0.45, -16.3), Vector3(2.6, 0.9, 1.5))
	for side: float in [-1.0, 1.0]:
		lathe("iron", Vector3(side * 0.7, 0.9, -16.3), [Vector2(0.35, 0), Vector2(0.24, 0.3), Vector2(0.36, 0.7), Vector2(0.001, 0.75)], Vector3.ZERO, 14)
		chain(Vector3(side * 0.7, 1.0, -16.3), Vector3(side * 2.4, 0.2, -20.5), 0.2, 0.3)
	place(Vector3(22, -4, -66), 0, lighthouse.bind(28.0))
	for index in 3:
		mist(Vector3(0, -2.6 + index, -20.0 - index * 9.0), Vector2(60, 24), "#9fbcc6", 0.2)


func _lantern(drop: float) -> void:
	chain(Vector3(0, 0, 0), Vector3(0, -drop + 0.2, 0), 0.0, 0.1)
	lathe("brass", Vector3(0, -drop, 0), [Vector2(0.04, 0.3), Vector2(0.2, 0.12), Vector2(0.2, 0.06)], Vector3.ZERO, 8)
	lathe("light:#ffae52:3.4", Vector3(0, -drop - 0.3, 0), [Vector2(0.13, 0), Vector2(0.16, 0.18), Vector2(0.13, 0.36)], Vector3.ZERO, 8)
	lathe("brass", Vector3(0, -drop - 0.38, 0), [Vector2(0.001, 0), Vector2(0.18, 0), Vector2(0.18, 0.08)], Vector3.ZERO, 8)
	for index in 4:
		post("brass", Vector3(0.16, -drop - 0.32, 0).rotated(Vector3.UP, TAU * index / 4.0), 0.015, 0.42, -1.0, Vector3.ZERO, 5)


# --- Act II: dead light -------------------------------------------------------

## Tidal causeway climbing to the lighthouse, which fills the sky.
func bt_causeway() -> void:
	_mood("dead_light", true, Color("#2f4a52"), 0.009, Color("#809490"), 0.62, 1.9, Vector3(-32, 200, 0), 0.8)
	_sea(-0.9, 0.35, 0.8)
	for index in 18:
		box("cobble", Vector3(rng.randf_range(-0.08, 0.08), -0.7 + maxf(0.0, index - 15) * 0.3, 18.0 - index * 2.8), Vector3(8.2 + rng.randf_range(-0.3, 0.5), 1.4, 2.78))
	for side: float in [-1.0, 1.0]:
		for index in 9:
			var z := 15.0 - index * 4.4
			box("stone", Vector3(side * 3.95, 0.55, z), Vector3(0.62, 1.1, 0.62), Vector3(0, 0, rng.randf_range(-5, 5)))
			lathe("ashlar", Vector3(side * 3.95, 1.1, z), [Vector2(0.42, 0), Vector2(0.42, 0.1), Vector2(0.001, 0.4)], Vector3(0, 45, 0), 4)
			chain(Vector3(side * 3.95, 0.85, z), Vector3(side * 3.95, 0.85, z - 4.4), 0.3, 0.22)
		shore(Vector3(side * 7.0, -1.0, 12), Vector3(side * 9.0, -1.0, -26), 15, 2.0)
	for data: Array in [[Vector3(-3.95, 1.45, 6.2), WARM], [Vector3(3.95, 1.45, -2.6), WARM], [Vector3(-3.95, 1.45, -11.4), WARM]]:
		post("iron", data[0], 0.05, 1.9)
		lamp(data[0] + Vector3(0, 2.0, 0), data[1], 3.4, 9.5, 0.24)
	_lever_stand(Vector3(2.5, 0, -9.85))
	# Islet, keeper's house, tower on the axis.
	shore(Vector3(-15, -1.5, -40), Vector3(15, -1.5, -40), 16, 5.5)
	shore(Vector3(-11, 0.5, -46), Vector3(11, 0.5, -46), 10, 6.0)
	place(Vector3(0, 0.8, -28.5), 0, stairs.bind(16, 5.0, 0.22, 0.42, "ashlar"))
	place(Vector3(-0.5, 3.6, -48), 0, lighthouse.bind(34.0, "limewash", 0.8))
	place(Vector3(-11, 2.6, -39), 24, house.bind(7.0, 4.4, "limewash", 0.7, "paint"))
	place(Vector3(11.5, 2.2, -41), -26, house.bind(5.0, 3.6, "stone", 0.5))
	place(Vector3(8.6, -0.6, -8), 25, boat.bind(5.5, "paint_red", false))
	light(Vector3(0, 5.5, -30), "#ffd58a", 5.0, 14.0)
	for index in 4:
		mist(Vector3(rng.randf_range(-6, 6), 0.35 + index * 0.4, 2.0 - index * 9.0), Vector2(34, 16), "#a9bcb8", 0.17)
	gate("bt_service_lift", Vector3(-2.1, 0, -17.0), 10, "iron", [Vector3(-0.7, 1.7, -8)], "plate", "#7fe0b8")
	gate("bt_spiral_stairs", Vector3(2.1, 0, -17.0), -10, "stone", [Vector3(-0.2, 1.7, -8)], "stone")


## Goods lift: open cage ahead, moving counterweights, gear train overhead.
func bt_service_lift() -> void:
	_mood("warm_room", false, Color("#22302f"), 0.016, Color("#7d8a80"), 0.55, 0.0)
	box("plate", Vector3(0, -0.2, -6), Vector3(13, 0.4, 46))
	for side: float in [-1.0, 1.0]:
		box("brick", Vector3(side * 6.6, 5.0, -6), Vector3(0.5, 10.4, 46))
		for index in 8:
			var z := 13.0 - index * 5.0
			girder(Vector3(side * 5.9, 0, z), Vector3(side * 5.9, 9.6, z), 0.55)
			girder(Vector3(side * 5.9, 8.8, z), Vector3(side * 5.9, 8.8, z - 5.0), 0.4)
			box("ashlar", Vector3(side * 6.0, 0.3, z), Vector3(0.9, 0.6, 0.9))
		pipe([Vector3(side * 5.5, 3.6, 16), Vector3(side * 5.5, 3.6, -9), Vector3(side * 5.5, 6.2, -9), Vector3(side * 5.5, 6.2, -24)], 0.2)
		pipe([Vector3(side * 5.7, 1.2, 16), Vector3(side * 5.7, 1.2, -24)], 0.12, "brass")
	for index in 8:
		girder(Vector3(-5.9, 9.2, 13.0 - index * 5.0), Vector3(5.9, 9.2, 13.0 - index * 5.0), 0.6)
	box("wood", Vector3(0, 10.1, -4), Vector3(13.4, 0.3, 34))
	# The shaft and its cage.
	box("brick", Vector3(-5.0, 5.0, -21), Vector3(3.6, 10.0, 0.8))
	box("brick", Vector3(5.0, 5.0, -21), Vector3(3.6, 10.0, 0.8))
	box("brick", Vector3(0, 8.6, -21), Vector3(6.6, 3.0, 0.8))
	arch("ashlar", Vector3(0, 0, -20.5), 6.2, 6.6, 0.6, 0.7, 13)
	for x: float in [-2.8, 2.8]:
		for z: float in [-22.0, -26.5]:
			girder(Vector3(x, -4, z), Vector3(x, 14, z), 0.34)
	box("grate", Vector3(0, -0.12, -24.2), Vector3(5.2, 0.16, 4.6))
	for index in 11:
		tube("brass", [Vector3(-2.5 + index * 0.5, 0.1, -27.4), Vector3(-2.5 + index * 0.5, 4.2, -27.4)], 0.03, -1.0, 1, 5)
	for level: float in [1.2, 2.6, 4.2]:
		box("brass", Vector3(0, level, -27.4), Vector3(5.2, 0.1, 0.08))
	box("paint_red", Vector3(0, 4.5, -24.2), Vector3(5.4, 0.4, 4.7))
	hanging_lamp(Vector3(0, 4.4, -20.9), 0.5, WARM, 5.0, 11.0)
	for x: float in [-0.5, 0.5]:
		tube("iron", [Vector3(x, 4.6, -24.2), Vector3(x, 15, -24.2)], 0.05, -1.0, 1, 6)
	gear(Vector3(-2.0, 7.9, -19.8), 0, 1.5, 0.5)
	gear(Vector3(0.75, 7.6, -19.8), 0, 1.1, -0.68, "rust")
	gear(Vector3(2.85, 8.3, -19.8), 0, 0.9, 0.83)
	for side: float in [-1.0, 1.0]:
		flywheel(Vector3(side * 5.2, 2.0, -14.0), 90, 1.6, 0.8)
		place(Vector3(side * 4.9, 0, 3.0 - side * 3.0), -side * 90, func() -> void:
			box("plate", Vector3(0, 0.7, 0), Vector3(2.2, 1.4, 0.7))
			box("plate", Vector3(0, 1.55, -0.1), Vector3(2.2, 0.6, 0.35), Vector3(-24, 0, 0))
			for index in 4:
				gauge(Vector3(-0.75 + index * 0.5, 1.62, 0.1), 0.26)
				tube("iron", [Vector3(-0.75 + index * 0.5, 1.1, 0.35), Vector3(-0.75 + index * 0.5, 1.45, 0.6)], 0.025, -1.0, 1, 6)
				ball("paint_red", Vector3(-0.75 + index * 0.5, 1.48, 0.62), Vector3.ONE * 0.1)
		)
		place(Vector3(side * 4.7, 0, -7.0 * side - 4.0), 10, cargo.bind(4))
	hanging_lamp(Vector3(-3.2, 8.8, 4.0), 4.4, WARM, 3.6, 10.0)
	hanging_lamp(Vector3(3.2, 8.8, -5.0), 4.4, WARM, 3.6, 10.0)
	lamp(Vector3(-3.6, 4.9, -20.0), "#ff5a3c", 2.6, 7.0, 0.3)
	lamp(Vector3(3.6, 4.9, -20.0), "#7fe0b8", 2.6, 7.0, 0.3)
	mist(Vector3(0, 0.3, -10), Vector2(12, 28), "#c9b48a", 0.1)
	pierced_wall("plate", Vector3(0, 2.1, -21.6), Vector3(6.4, 4.2, 0.2), [0.0])
	gate("bt_lens_workshop", Vector3(0, 0, -21.5), 0, "iron", [], "", "#7fe0b8")


## Inside the tower: the stair winds up the wall around the drop.
func bt_spiral_stairs() -> void:
	_mood("dead_light", false, Color("#2b3639"), 0.012, Color("#84908c"), 0.58, 0.0)
	var centre := Vector3(0, 0, -11)
	var radius := 9.2
	lathe("stone", centre, [Vector2(radius, 5.0), Vector2(radius, 26)], Vector3.ZERO, 36, false, true)
	# Open towards the entry passage and, lower, at the way out.
	lathe("stone", centre, [Vector2(radius, 2.8), Vector2(radius, 5.0)], Vector3(0, 24, 0), 32, false, true, 312.0)
	for turn: float in [24.0, 187.5]:
		lathe("stone", centre, [Vector2(radius, -1), Vector2(radius, 2.8)], Vector3(0, turn, 0), 16, false, true, 148.5)
	lathe("cobble", centre, [Vector2(0.001, 0.0), Vector2(radius, 0.0)], Vector3.ZERO, 36, false, true)
	# Entry passage the camera arrives through.
	for side: float in [-1.0, 1.0]:
		box("stone", Vector3(side * 4.6, 3.0, 9.0), Vector3(1.6, 6.4, 20))
	box("stone", Vector3(0, 5.6, 9.0), Vector3(10, 1.4, 20))
	box("cobble", Vector3(0, -0.21, 8), Vector3(8, 0.4, 22))
	for z: float in [12.0, 6.0, 0.4]:
		arch("ashlar", Vector3(0, 0, z), 6.8, 5.0, 0.55, 0.7, 13)
	var steps := 84
	for index in steps:
		var angle := deg_to_rad(28.0 + index * 7.2)
		var y := 0.24 * (index + 1)
		var out := Vector3(sin(angle), 0, cos(angle))
		if y > 5.4 or out.z < 0.55:
			box("ashlar", centre + out * (radius - 1.35) + Vector3(0, y - 0.18, 0), Vector3(2.7, 0.36, 1.32), Vector3(0, rad_to_deg(angle) + 90.0, 0))
			if index % 2 == 0:
				post("iron", centre + out * (radius - 2.62) + Vector3(0, y, 0), 0.035, 1.05, -1.0, Vector3.ZERO, 6)
	var handrail: Array = []
	for index in steps:
		var angle := deg_to_rad(28.0 + index * 7.2)
		handrail.append(centre + Vector3(sin(angle), 0, cos(angle)) * (radius - 2.62) + Vector3(0, 0.24 * (index + 1) + 1.05, 0))
	tube("brass", handrail.slice(12), 0.05, -1.0, 1, 7)
	# Clockwork weight falling down the well.
	moving(centre + Vector3(0, 24, 0), 0, "sway", 0.5, Vector3(1, 0, 0.6), func() -> void:
		tube("iron", [Vector3.ZERO, Vector3(0, -16.4, 0)], 0.045, -1.0, 1, 6)
		lathe("brass", Vector3(0, -18.4, 0), [Vector2(0.001, 0), Vector2(0.3, 0.2), Vector2(0.55, 0.5), Vector2(0.55, 1.5), Vector2(0.2, 1.9), Vector2(0.06, 2.1)], Vector3.ZERO, 16)
	)
	for index in 6:
		var angle := deg_to_rad(120.0 + index * 47.0)
		var y := 3.2 + index * 2.5
		var out := Vector3(sin(angle), 0, cos(angle))
		place(centre + out * (radius - 0.06) + Vector3(0, y, 0), rad_to_deg(angle) + 180.0, func() -> void:
			box("light:#dfe6cf:1.7", Vector3(0, 0, 0.02), Vector3(0.55, 2.0, 0.05))
			for side: float in [-1.0, 1.0]:
				box("ashlar", Vector3(side * 0.42, 0, 0.12), Vector3(0.3, 2.3, 0.35))
			box("ashlar", Vector3(0, 1.2, 0.12), Vector3(1.2, 0.3, 0.4))
			box("ashlar", Vector3(0, -1.15, 0.16), Vector3(1.2, 0.2, 0.5))
		)
		shaft(centre + out * (radius - 0.3) + Vector3(0, y, 0), centre - out * 4.0 + Vector3(0, y - 4.6, 0), 0.7, 2.6, "#e8e0b8", 0.22)
	for data: Array in [[-4.2, 7.0], [4.2, 1.5], [-6.6, -9.0], [6.6, -13.0], [2.6, -18.6]]:
		var at := Vector3(data[0], 2.9, data[1])
		if data[1] > 0.0:
			at.x *= 0.86
		box("iron", at + Vector3(0, -0.35, 0), Vector3(0.3, 0.1, 0.3))
		lamp(at, WARM, 3.6, 9.5, 0.24)
	arch("ashlar", Vector3(0, 0, -19.6), 2.8, 3.4, 0.45, 0.7)
	gate("bt_lens_workshop", Vector3(0, 0, -19.8), 0, "stone")
	for spot: Vector3 in [Vector3(-6.2, 0, -5.0), Vector3(6.4, 0, -8.0)]:
		place(spot, 30, cargo.bind(5))
	halo(centre + Vector3(0, 21, 0), "#ffe2a4", 22.0, 0.55)
	light(centre + Vector3(0, 13, 0), "#ffe2a4", 5.0, 16.0)
	mist(Vector3(0, 0.3, -11), Vector2(16, 16), "#c4c4a8", 0.12)


## Workshop where the great lenses are cut.
func bt_lens_workshop() -> void:
	_mood("warm_room", false, Color("#2c302a"), 0.013, Color("#93866c"), 0.55, 1.6, Vector3(-32, 118, 0))
	box("wood", Vector3(0, -0.2, -6), Vector3(15, 0.4, 46))
	for side: float in [-1.0, 1.0]:
		# Left, the hidden door; right, the way down to the cellar.
		var door := 13.5 if side < 0.0 else 9.1
		place(Vector3(side * 7.4, 0, -6), 90, func() -> void:
			pierced_wall("stone", Vector3(0, 3.2, 0), Vector3(46, 6.6, 0.5), [door])
			pierced_wall("panel", Vector3(0, 0.7, -side * 0.3), Vector3(46, 1.4, 0.12), [door])
		)
	for index in 9:
		var z := 13.5 - index * 4.4
		for side: float in [-1.0, 1.0]:
			box("ashlar", Vector3(side * 6.9, 3.0, z), Vector3(0.6, 6.0, 0.7))
			tube("timber", [Vector3(side * 6.7, 3.9, z), Vector3(side * 4.7, 5.9, z)], 0.15, -1.0, 1, 4)
		box("timber", Vector3(0, 6.1, z), Vector3(14, 0.42, 0.4))
	box("wood", Vector3(0, 6.45, -6), Vector3(15, 0.14, 46))
	for index in 4:
		place(Vector3(7.1, 3.2, 6.2 - index * 6.4), -90, func() -> void:
			box("light:#e6dcae:1.35", Vector3(0, 0, 0.03), Vector3(2.6, 3.0, 0.05))
			for bar in 5:
				box("iron", Vector3(-1.3 + bar * 0.65, 0, 0.09), Vector3(0.05, 3.0, 0.06))
				box("iron", Vector3(0, -1.5 + bar * 0.75, 0.09), Vector3(2.6, 0.05, 0.06))
			box("ashlar", Vector3(0, -1.65, 0.2), Vector3(3.2, 0.2, 0.5))
		)
		shaft(Vector3(6.8, 3.4, 6.2 - index * 6.4), Vector3(-2.2, 0.0, 4.2 - index * 6.4), 2.6, 3.4, "#f0dca0", 0.13)
	place(Vector3(0, 0, -20.0), 0, great_lens.bind(1.75, 5.0))
	place(Vector3(-5.0, 0, -13.0), 0, great_lens.bind(0.85, 0.0))
	place(Vector3(5.1, 0, -10.0), 0, great_lens.bind(0.7, 0.0))
	place(Vector3(-5.0, 0, 1.0), 0, great_lens.bind(0.75, 2.8))
	# Grinding bench, tools, gear train on the wall.
	for z: float in [-5.0, -8.6]:
		place(Vector3(-5.3, 0, z), 90, table.bind(3.2, 1.2))
		for index in 5:
			var at := Vector3(-5.3 + rng.randf_range(-0.35, 0.35), 0.93, z - 1.3 + index * 0.62)
			lathe("light:#cfe8d8:0.5", at, [Vector2(0.001, 0), Vector2(0.2, 0.0), Vector2(0.17, 0.08), Vector2(0.001, 0.14)], Vector3.ZERO, 14)
			ring("brass", at + Vector3(0, 0.02, 0), 0.21, 0.02, Vector3.ZERO, 14)
	place(Vector3(5.4, 0, -3.5), 90, table.bind(3.0, 1.2))
	for index in 4:
		post("brass", Vector3(5.3, 0.9, -4.6 + index * 0.7), 0.05, rng.randf_range(0.3, 0.7))
		ring("brass", Vector3(5.3, 1.6, -4.6 + index * 0.7), 0.2, 0.025, Vector3(90, 40, 0), 14)
	gear(Vector3(-6.7, 3.6, -3.0), 90, 1.2, 0.4)
	gear(Vector3(-6.7, 4.2, -5.0), 90, 0.85, -0.56, "rust")
	gear(Vector3(-6.7, 3.1, -6.6), 90, 0.95, 0.5)
	hanging_lamp(Vector3(-2.6, 5.9, 5.5), 2.2, WARM, 3.2, 9.0)
	hanging_lamp(Vector3(2.6, 5.9, -8.0), 2.2, WARM, 3.2, 9.0)
	for index in 3:
		place(Vector3(5.8, 0, 2.6 - index * 1.1), 90, crate.bind(0.8))
	_round_window(Vector3(0, 3.4, -28.7), 2.6, "#f0e2b0", 1.3)
	box("stone", Vector3(0, 3.2, -29), Vector3(15, 6.6, 0.5))
	gate("bt_chart_room", Vector3(-7.05, 0, -19.5), 90, "timber", [Vector3(-0.6, 1.7, -9), Vector3(-2.6, 1.7, -17.6)])
	gate("bt_flooded_cellar", Vector3(7.05, 0, -15.1), -90, "stone", [Vector3(0.8, 1.7, -7), Vector3(3.0, 1.7, -13.6)], "", GREEN)


## Chart room: panelling, shelves, the island's map under a storm lamp.
func bt_chart_room() -> void:
	_mood("warm_room", false, Color("#2a231b"), 0.012, Color("#94795a"), 0.6, 1.5, Vector3(-26, 180, 0))
	box("wood", Vector3(0, -0.2, -6), Vector3(12.6, 0.4, 44))
	box("carpet", Vector3(0, 0.02, -5), Vector3(4.6, 0.05, 32))
	for side: float in [-1.0, 1.0]:
		place(Vector3(side * 6.2, 0, -6), 90, pierced_wall.bind("panel", Vector3(0, 2.6, 0), Vector3(44, 5.2, 0.3), [8.4] if side > 0.0 else []))
		box("timber", Vector3(side * 5.95, 0.2, -6), Vector3(0.24, 0.4, 44))
		box("panel", Vector3(side * 5.85, 4.95, -6), Vector3(0.6, 0.3, 44))
		for index in 6:
			var z := 9.0 - index * 5.2
			lathe("panel", Vector3(side * 5.75, 0, z), [Vector2(0.34, 0), Vector2(0.34, 0.5), Vector2(0.24, 0.6), Vector2(0.2, 4.2), Vector2(0.32, 4.5), Vector2(0.32, 4.9)], Vector3.ZERO, 12)
			if index != (4 if side > 0.0 else 2):
				place(Vector3(side * 5.75, 0, z - 2.6), -side * 90, bookcase.bind(3.8, 3.6))
	for index in 9:
		box("timber", Vector3(0, 5.15, 14.0 - index * 4.4), Vector3(12.4, 0.36, 0.4))
		box("panel", Vector3(0, 5.4, 11.8 - index * 4.4), Vector3(12.4, 0.12, 4.3))
	# Wall map with the seven lamps marked, where a shelf is missing.
	place(Vector3(-5.95, 2.6, -4.0), 90, func() -> void:
		box("brass", Vector3(0, 0, 0.05), Vector3(4.0, 2.6, 0.1))
		box("cloth", Vector3(0, 0, 0.12), Vector3(3.7, 2.3, 0.05))
		for index in 7:
			ball("rock", Vector3(rng.randf_range(-1.1, 1.1), rng.randf_range(-0.6, 0.6), 0.14), Vector3(rng.randf_range(0.4, 1.0), rng.randf_range(0.3, 0.7), 0.03))
			ball("light:#ff6a3c:2.6", Vector3(-1.5 + index * 0.5, sin(index * 2.1) * 0.8, 0.2), Vector3.ONE * 0.08)
		halo(Vector3(0, 0, 0.5), "#ff8a4a", 4.0, 0.22)
	)
	place(Vector3(4.4, 0, -8.5), 8, table.bind(2.8, 1.6))
	sheet("cloth", Vector3(3.2, 0.93, -9.2), Vector3(5.6, 0.93, -9.0), Vector3(3.3, 0.93, -7.9), Vector3(5.5, 0.93, -7.8), Vector3(0, 0.03, 0), 0.006)
	lamp(Vector3(4.6, 1.5, -8.6), WARM, 3.4, 8.5, 0.24)
	for index in 4:
		tube("cloth", [Vector3(3.5 + index * 0.18, 0.98, -8.9), Vector3(3.8 + index * 0.18, 0.98, -8.2)], 0.05, -1.0, 1, 8)
	globe(Vector3(-4.3, 0, -8.4))
	globe(Vector3(4.4, 0, 1.2))
	place(Vector3(-4.6, 0, 3.0), 90, table.bind(2.2, 1.0))
	candles(Vector3(-4.6, 0.92, 3.0), 6, 2.8)
	# Bay window over the sea, on the axis.
	_sea(-9.0, 0.4, 0.8)
	for index in 7:
		var x := -4.5 + index * 1.5
		var z := -22.0 + absf(x) * 0.45
		box("timber", Vector3(x, 2.7, z), Vector3(0.18, 5.2, 0.24))
		if index < 6:
			var pane := Vector3(x + 0.75, 2.9, -22.0 + absf(x + 0.75) * 0.45)
			box("light:#6f9aa6:0.75", pane, Vector3(1.4, 3.6, 0.04), Vector3(0, (-1.0 if x + 0.75 > 0.0 else 1.0) * 24.0, 0))
			for bar in 3:
				box("timber", pane + Vector3(0, -1.0 + bar, 0.05), Vector3(1.5, 0.06, 0.08), Vector3(0, (-1.0 if x + 0.75 > 0.0 else 1.0) * 24.0, 0))
			box("carpet", Vector3(x + 0.75, 0.55, z + 0.7), Vector3(1.5, 0.3, 1.1))
			box("panel", Vector3(x + 0.75, 0.22, z + 0.7), Vector3(1.5, 0.42, 1.0))
	for side: float in [-1.0, 1.0]:
		sheet("carpet", Vector3(side * 5.4, 4.8, -19.4), Vector3(side * 3.9, 4.8, -19.8), Vector3(side * 5.4, 0.1, -19.2), Vector3(side * 4.7, 0.1, -19.6), Vector3.ZERO, 0.09, 16, 6)
	shaft(Vector3(0, 3.6, -21.0), Vector3(0.6, 0.1, -8.0), 5.0, 6.0, "#9fc4cc", 0.12)
	light(Vector3(0, 3.2, -18.5), "#a4ccd6", 3.6, 11.0, false)
	hanging_lamp(Vector3(0, 5.1, 3.0), 1.5, WARM, 3.4, 10.0)
	hanging_lamp(Vector3(0, 5.1, -12.5), 1.4, WARM, 3.4, 10.0)
	gate("bt_signal_room", Vector3(5.98, 0, -14.4), -90, "timber", [Vector3(0.2, 1.7, -6), Vector3(1.8, 1.7, -12.6)])


## Vaulted cellar taken by the sea.
func bt_flooded_cellar() -> void:
	_mood("cold_room", false, Color("#14302f"), 0.022, Color("#5d8f86"), 0.55, 0.0)
	water(Vector3(0, -0.1, -8), Vector2(24, 48), {"chop": 0.05, "foam": 0.35, "deep": Color("#04110f"), "crest": Color("#1f5a50")})
	box("cobble", Vector3(0, -0.16, -8), Vector3(6.4, 0.34, 48))
	for index in 9:
		var z := 13.0 - index * 5.0
		arch("ashlar", Vector3(0, 0, z), 7.2, 5.0, 0.6, 0.8, 13)
		for side: float in [-1.0, 1.0]:
			arch("ashlar", Vector3(side * 7.6, 0, z), 6.6, 4.4, 0.5, 0.7, 9)
			lathe("ashlar", Vector3(side * 4.0, -0.4, z), [Vector2(0.85, 0), Vector2(0.85, 0.7), Vector2(0.6, 0.9), Vector2(0.55, 1.8), Vector2(0.85, 2.1)], Vector3.ZERO, 10)
			box("brick", Vector3(side * 7.6, 4.9, z - 2.5), Vector3(8.0, 0.4, 5.1))
	box("brick", Vector3(0, 5.6, -8), Vector3(9.0, 0.4, 48))
	for side: float in [-1.0, 1.0]:
		box("brick", Vector3(side * 11.2, 2.4, -8), Vector3(0.5, 5.6, 48))
		for index in 4:
			place(Vector3(side * 10.2, 0.6, 7.0 - index * 7.6), -side * 90, func() -> void:
				for row in 2:
					for cask in 3 - row:
						lathe("wood", Vector3(-1.5 + cask * 1.35 + row * 0.68, 0.1 + row * 1.15, -0.8), [Vector2(0.001, 0.05), Vector2(0.5, 0.05), Vector2(0.52, 0.0), Vector2(0.64, 0.7), Vector2(0.52, 1.4), Vector2(0.5, 1.35), Vector2(0.001, 1.35)], Vector3(90, 0, 0), 14)
						ring("iron", Vector3(-1.5 + cask * 1.35 + row * 0.68, 0.1 + row * 1.15, 0.3), 0.58, 0.03, Vector3(90, 0, 0), 14)
			)
	for index in 7:
		var side := -1.0 if index % 2 == 0 else 1.0
		moving(Vector3(side * rng.randf_range(5.2, 7.4), -0.45, 5.0 - index * 3.6), rng.randf() * 180.0, "bob", 0.8, Vector3.UP, barrel if index % 3 else crate.bind(0.8))
		tube("weed", [Vector3(side * 3.6, 4.6, 3.0 - index * 4.0), Vector3(side * 3.4, 3.4, 3.1 - index * 4.0), Vector3(side * 3.5, 2.4, 3.0 - index * 4.0)], 0.05, 0.01)
	for data: Array in [[Vector3(-3.9, 2.1, 5.4), 3.0], [Vector3(3.9, 2.1, -4.6), 3.2], [Vector3(-3.9, 2.1, -14.4), 3.2]]:
		place(data[0] - Vector3(0, 0.25, 0), 0, candles.bind(Vector3.ZERO, 5, data[1]))
	for index in 5:
		anemones(Vector3((-1.0 if index % 2 else 1.0) * 4.5, 0.0, 1.0 - index * 4.6), GREEN, 5, 0.5)
	light(Vector3(6.5, 1.0, 0), GREEN, 3.0, 9.0)
	light(Vector3(-6.5, 1.0, -9), GREEN, 3.0, 9.0)
	# Stair up to a door leaking light.
	place(Vector3(0, -0.1, -21), 0, stairs.bind(10, 5.0, 0.22, 0.4))
	box("brick", Vector3(-6.0, 3.0, -26), Vector3(9.4, 7.0, 0.6))
	box("brick", Vector3(6.0, 3.0, -26), Vector3(9.4, 7.0, 0.6))
	pierced_wall("brick", Vector3(0, 4.3, -26), Vector3(2.8, 4.4, 0.5), [0.0], 2.1)
	gate("bt_signal_room", Vector3(0, 2.1, -25.7), 0, "stone", [Vector3(0.2, 1.5, -10), Vector3(0, 1.9, -19)])
	arch("ashlar", Vector3(0, 2.0, -25.7), 2.6, 3.4, 0.5, 0.7)
	halo(Vector3(0, 3.8, -25.4), "#ffc983", 9.0, 0.6)
	shaft(Vector3(0, 3.8, -25.8), Vector3(0, 0.2, -10), 2.2, 4.4, "#ffd38a", 0.2)
	light(Vector3(0, 3.6, -23.5), "#ffc983", 4.5, 11.0)
	mist(Vector3(0, 0.15, -9), Vector2(20, 34), "#7fd0bc", 0.17)


## Outer gallery: lantern on the left, nothing but storm on the right.
func bt_gallery_watch() -> void:
	_mood("dead_light", true, Color("#2f4856"), 0.007, Color("#8298a0"), 0.62, 2.0, Vector3(-30, 205, 0), 0.8)
	_sea(-26.0, 0.8, 0.9)
	var centre := Vector3(-26, 0, -10)
	# The walk bends around the tower: deck, corbels and rail follow the arc.
	for index in 26:
		var angle := deg_to_rad(38.0 + index * 4.2)
		var out := Vector3(sin(angle), 0, cos(angle))
		box("ashlar", centre + out * 26.0 + Vector3(0, -0.2, 0), Vector3(9.0, 0.4, 2.15), Vector3(0, rad_to_deg(angle) - 90.0, 0))
		box("ashlar", centre + out * 27.6 + Vector3(0, -1.0, 0), Vector3(4.0, 1.2, 0.5), Vector3(0, rad_to_deg(angle) - 90.0, -14))
		box("stone", centre + out * 21.2 + Vector3(0, 0.9, 0), Vector3(0.7, 1.8, 1.9), Vector3(0, rad_to_deg(angle) - 90.0, 0))
		if index % 2 == 0:
			post("iron", centre + out * 30.2, 0.06, 1.25)
			ball("brass", centre + out * 30.2 + Vector3(0, 1.3, 0), Vector3.ONE * 0.18)
			box("iron", centre + out * 21.2 + Vector3(0, 4.3, 0), Vector3(0.24, 5.2, 0.24))
		# Lit panes of the lantern.
		box("light:#ffdb92:%.2f" % (0.62 if index % 2 else 0.5), centre + out * 21.0 + Vector3(0, 4.3, 0), Vector3(0.05, 4.8, 1.7), Vector3(0, rad_to_deg(angle) - 90.0, 0))
	for level: float in [0.45, 0.85, 1.22]:
		var bar: Array = []
		for index in 27:
			var angle := deg_to_rad(36.0 + index * 4.2)
			bar.append(centre + Vector3(sin(angle), 0, cos(angle)) * 30.2 + Vector3(0, level, 0))
		tube("iron", bar, 0.045 if level > 1.0 else 0.025, -1.0, 1, 7)
	for level: float in [2.0, 4.3, 6.7]:
		var frame: Array = []
		for index in 27:
			var angle := deg_to_rad(36.0 + index * 4.2)
			frame.append(centre + Vector3(sin(angle), 0, cos(angle)) * 21.3 + Vector3(0, level, 0))
		tube("brass", frame, 0.09, -1.0, 1, 7)
	lathe("iron", centre + Vector3(0, 6.9, 0), [Vector2(22.6, 0), Vector2(20.0, 1.6), Vector2(12.0, 5.0), Vector2(0.001, 7.0)], Vector3.ZERO, 40)
	var turning := moving(centre + Vector3(8, 4.0, 0), 0, "spin", 0.5, Vector3.UP, func() -> void: pass)
	for side: float in [-1.0, 1.0]:
		shaft(Vector3(side * 13.0, 0, 0), Vector3(side * 72.0, 1.0, 0), 3.0, 16.0, "#ffe2a4", 0.16, turning)
	for z: float in [6.0, -4.0, -14.0]:
		light(Vector3(-3.6 - absf(z + 10.0) * 0.12, 3.4, z), "#ffd58a", 4.2, 10.5)
	place(Vector3(2.9, 0, 3.0), 0, func() -> void:
		post("brass", Vector3.ZERO, 0.06, 1.35)
		lathe("brass", Vector3(-0.1, 1.3, 0.5), [Vector2(0.001, 0), Vector2(0.09, 0), Vector2(0.11, 1.0), Vector2(0.001, 1.0)], Vector3(-78, 0, 0), 12)
	)
	# Far below: reefs, harbour lights, a ship that will not make it.
	shore(Vector3(16, -26, -30), Vector3(46, -26, -52), 14, 7.0)
	place(Vector3(20, -25, -58), 14, village.bind(6, 34.0), 1.4)
	place(Vector3(30, -25.5, -24), 150, boat.bind(18.0, "paint_red"))
	for index in 5:
		mist(Vector3(14 + index * 5.0, -18 + index * 1.6, -14.0 - index * 8.0), Vector2(60, 36), "#8fa8b0", 0.16)
	mist(Vector3(0, 0.3, -8), Vector2(9, 26), "#cfc9a8", 0.12)
	gate("bt_lamp_widow_battle", Vector3(-3.6, 0, -21.9), 28, "iron", [Vector3(-0.3, 1.8, -7), Vector3(-0.5, 1.8, -14.5)], "plate", "#ffd58a")


## Lantern room: ring of glass, the great lens burning behind the Widow.
func bt_lamp_widow_battle() -> void:
	_mood("dead_light", true, Color("#3a4a4c"), 0.007, Color("#97a096"), 0.6, 1.7, Vector3(-26, 196, 0), 0.0)
	_sea(-26.0, 0.8, 0.9)
	var centre := Vector3(0, 0, -7)
	var radius := 16.0
	lathe("tile", centre, [Vector2(0.001, 0.0), Vector2(radius, 0.0)], Vector3.ZERO, 40, false, true)
	for index in 3:
		ring("brass", centre + Vector3(0, 0.0, 0), 3.6 + index * 3.6, 0.06, Vector3.ZERO, 48)
	for index in 32:
		var angle := TAU * index / 32.0
		var out := Vector3(sin(angle), 0, cos(angle))
		var yaw := rad_to_deg(angle)
		if out.z > 0.93:
			continue
		box("stone", centre + out * radius + Vector3(0, 0.55, 0), Vector3(3.25, 1.1, 0.6), Vector3(0, yaw, 0))
		box("brass", centre + out * radius + Vector3(0, 1.14, 0), Vector3(3.3, 0.1, 0.75), Vector3(0, yaw, 0))
		box("iron", centre + out * (radius - 0.05) + Vector3(0, 5.0, 0), Vector3(0.22, 7.8, 0.3), Vector3(0, yaw + 5.6, 0))
		# Diagonal glazing bars, as in real lantern rooms.
		for tilt: float in [-1.0, 1.0]:
			box("iron", centre + out * radius + Vector3(0, 3.1, 0), Vector3(0.07, 4.6, 0.08), Vector3(0, yaw, tilt * 34.0))
			box("iron", centre + out * radius + Vector3(0, 6.9, 0), Vector3(0.07, 4.6, 0.08), Vector3(0, yaw, tilt * 34.0))
	for level: float in [5.0, 8.8]:
		ring("brass", centre + Vector3(0, level, 0), radius - 0.05, 0.12, Vector3.ZERO, 40)
	# The low rail stops at the doorway.
	var low_rail: Array = []
	for index in 33:
		low_rail.append(centre + Vector3(0, 1.3, radius - 0.05).rotated(Vector3.UP, deg_to_rad(24.0 + index * 9.75)))
	tube("brass", low_rail, 0.12, -1.0, 1, 7)
	lathe("iron", centre + Vector3(0, 8.8, 0), [Vector2(radius + 0.4, 0), Vector2(radius * 0.8, 2.4), Vector2(radius * 0.4, 4.4), Vector2(0.001, 5.4)], Vector3.ZERO, 32, true, true)
	for index in 16:
		var angle := TAU * index / 16.0
		var out := Vector3(sin(angle), 0, cos(angle))
		tube("brass", [centre + out * radius + Vector3(0, 8.8, 0), centre + out * radius * 0.78 + Vector3(0, 11.1, 0), centre + out * radius * 0.38 + Vector3(0, 13.1, 0), centre + Vector3(0, 14.0, 0)], 0.12, -1.0, 2, 6)
	# The lens stands behind the fight, the Widow's silhouette against it.
	place(Vector3(0, 0, -15.6), 0, func() -> void:
		lathe("ashlar", Vector3.ZERO, [Vector2(3.6, 0), Vector2(3.6, 0.3), Vector2(3.1, 0.3), Vector2(3.1, 0.6), Vector2(0.001, 0.6)], Vector3.ZERO, 24)
		_xf.origin.y += 0.6
		great_lens(2.35, 6.0)
	)
	var turning := moving(Vector3(0, 4.6, -15.6), 0, "spin", 0.35, Vector3.UP, func() -> void: pass)
	for beam in 4:
		var way := Vector3(1, 0, 0).rotated(Vector3.UP, TAU * beam / 4.0)
		shaft(way * 2.4, way * 40.0 + Vector3(0, 1.5, 0), 1.8, 9.0, "#ffe0a0", 0.22, turning)
	gear(Vector3(-5.0, 1.6, -13.6), 35, 1.3, 0.35)
	gear(Vector3(5.0, 1.6, -13.6), -35, 1.3, -0.35)
	for side: float in [-1.0, 1.0]:
		light(Vector3(side * 7.0, 4.0, -4.0), "#ffd08a", 4.2, 12.0)
		# Webs of wet cable: she has been nesting.
		for index in 5:
			tube("weed", [Vector3(side * (4.0 + index * 1.8), 9.6, -14.0 + index * 2.6), Vector3(side * (4.8 + index * 1.5), 6.4 - index * 0.3, -13.0 + index * 2.6), Vector3(side * 11.6, 2.0 + index * 0.6, -11.5 + index * 2.4)], 0.07, 0.03)
		place(Vector3(side * 7.6, 0, -8.0), side * 40.0, cargo.bind(3))
	place(Vector3(-24, -25, -62), 0, village.bind(5, 30.0))
	mist(Vector3(0, 0.3, -8), Vector2(22, 20), "#e0d3a4", 0.13)


# --- Act III: heart of the tides ----------------------------------------------

## Bored tunnel carrying the undersea cable.
func bt_cable_tunnel() -> void:
	_mood("cold_room", false, Color("#123034"), 0.022, Color("#5d8c8a"), 0.55, 0.0)
	var radius := 4.9
	lathe("plate", Vector3(0, 2.3, 18), [Vector2(radius, 0), Vector2(radius, 46)], Vector3(-90, 0, 0), 28, false, true)
	box("grate", Vector3(0, -0.1, -5), Vector3(7.0, 0.2, 48))
	water(Vector3(0, -0.75, -5), Vector2(9.4, 48), {"chop": 0.03, "foam": 0.3})
	for index in 13:
		var z := 15.0 - index * 3.2
		ring("rust", Vector3(0, 2.3, z), radius - 0.12, 0.17, Vector3(90, 0, 0), 28)
		for bolt in 10:
			var angle := TAU * bolt / 10.0
			ball("brass", Vector3(cos(angle) * (radius - 0.3), 2.3 + sin(angle) * (radius - 0.3), z), Vector3.ONE * 0.13)
	for side: float in [-1.0, 1.0]:
		place(Vector3(side * 3.45, 0, -5), 90, rail.bind(46.0, "paint_red", 0.95))
		for cable in 6:
			var line: Array = []
			for index in 12:
				line.append(Vector3(side * (4.35 - absf(cable - 2.5) * 0.12), 1.35 + cable * 0.34 - (0.16 if index % 2 else 0.0), 17.0 - index * 3.6))
			tube(["iron", "rust", "oilskin", "iron", "carpet", "brass"][cable], line, 0.13 if cable != 2 else 0.2, -1.0, 2, 7)
		for index in 12:
			box("iron", Vector3(side * 4.4, 2.2, 13.4 - index * 3.6), Vector3(0.18, 2.4, 0.16))
	for index in 7:
		var z := 11.0 - index * 5.6
		var red := index % 3 == 2
		box("iron", Vector3(0, 6.75, z), Vector3(1.5, 0.2, 0.36))
		box("light:%s:2.6" % ("#ff5a3c" if red else "#a8f0e2"), Vector3(0, 6.62, z), Vector3(1.2, 0.08, 0.2))
		halo(Vector3(0, 6.4, z), "#ff5a3c" if red else "#8fe6d6", 3.6, 0.5)
		shaft(Vector3(0, 6.5, z), Vector3(0, 0.2, z), 1.0, 4.2, "#ff6a48" if red else "#8fe6d6", 0.10)
		if index < 6:
			light(Vector3(0, 5.4, z), "#ff6a48" if red else "#8fe6d6", 3.4, 8.0)
	# Leaks: the sea wants in.
	for data: Array in [[-1.0, 1.0], [1.0, -7.0], [-1.0, -13.5]]:
		for stream in 3:
			shaft(Vector3(data[0] * (4.2 - stream * 0.12), 4.9, data[1] + stream * 0.16), Vector3(data[0] * (3.2 - stream * 0.1), -1.6, data[1] + stream * 0.2), 0.10, 0.5, "#c4eef0", 0.55)
		mist(Vector3(data[0] * 3.1, 0.2, data[1]), Vector2(4, 4), "#a8dce0", 0.4)
	# Coral has reached the bulkhead.
	ring("paint_red", Vector3(0, 2.3, -24.6), 3.1, 0.35, Vector3(90, 0, 0), 28)
	lathe("plate", Vector3(0, 2.3, -25.0), [Vector2(2.2, 0), Vector2(5.0, 0)], Vector3(90, 0, 0), 28, false, true)
	pierced_wall("plate", Vector3(0, 2.3, -25.1), Vector3(4.8, 4.8, 0.2), [0.0])
	flywheel(Vector3(0, 4.9, -24.5), 0, 1.3, 0.12, "paint_red")
	gate("bt_sluice_choice", Vector3(0, 0, -24.9), 0, "iron", [], "", GREEN)
	halo(Vector3(0, 2.3, -24.0), "#5fe0c8", 9.0, 0.3)
	for index in 9:
		var angle := TAU * index / 9.0
		coral_tree(Vector3(cos(angle) * 3.3, 2.3 + sin(angle) * 3.3 - 0.4, -24.2), 1.4)
	for index in 4:
		anemones(Vector3((-1.0 if index % 2 else 1.0) * 3.3, 0.05, -4.0 - index * 4.4), "#ff8a70" if index % 2 else GREEN, 4, 0.3)
	mist(Vector3(0, 0.25, -8), Vector2(9, 30), "#7fd0c8", 0.15)


## Two giant sluice wheels, one lever before each.
func bt_sluice_choice() -> void:
	_mood("cold_room", false, Color("#1a3535"), 0.014, Color("#6f918c"), 0.58, 0.0)
	box("plate", Vector3(0, -0.2, -5), Vector3(17, 0.4, 46))
	for side: float in [-1.0, 1.0]:
		box("stone", Vector3(side * 8.6, 4.5, -5), Vector3(0.6, 9.4, 46))
		for index in 7:
			var z := 13.0 - index * 5.4
			box("ashlar", Vector3(side * 7.9, 4.4, z), Vector3(1.1, 8.8, 1.2))
			box("ashlar", Vector3(side * 7.8, 0.5, z), Vector3(1.5, 1.0, 1.6))
		pipe([Vector3(side * 7.0, 6.6, 16), Vector3(side * 7.0, 6.6, -18.6)], 0.42)
		pipe([Vector3(side * 7.1, 1.4, 16), Vector3(side * 7.1, 1.4, -18.6)], 0.24, "brass")
	for index in 7:
		girder(Vector3(-8.2, 8.8, 13.0 - index * 5.4), Vector3(8.2, 8.8, 13.0 - index * 5.4), 0.7)
	pierced_wall("ashlar", Vector3(0, 4.6, -19.8), Vector3(17.4, 9.6, 1.0), [-4.0, 4.0])
	for side: float in [-1.0, 1.0]:
		var bone := side < 0.0
		var glow := "#ff9450" if bone else "#6fe0c8"
		var wheel := Vector3(side * 4.0, 6.0, -19.2)
		post("light:%s:%.1f" % [glow, 0.85], wheel + Vector3(0, 0, -0.05), 2.7, 0.1, -1.0, Vector3(90, 0, 0), 28)
		ring("rust" if bone else "paint", wheel + Vector3(0, 0, 0.2), 2.95, 0.36, Vector3(90, 0, 0), 32)
		flywheel(wheel + Vector3(0, 0, 0.7), 0, 2.45, 0.22 * side, "bone" if bone else "iron")
		for bolt in 16:
			var angle := TAU * bolt / 16.0
			ball("brass", wheel + Vector3(cos(angle) * 2.95, sin(angle) * 2.95, 0.6), Vector3.ONE * 0.22)
		halo(wheel + Vector3(0, 0, 1.2), glow, 9.0, 0.45)
		light(wheel + Vector3(0, 0, 2.6), glow, 4.6, 10.0)
		if bone:
			for rib in 3:
				place(Vector3(-4.0, 0, -18.0 + rib * 0.5), 0, rib_pair.bind(6.4 + rib * 0.5, 6.8, 0.17))
			candles(Vector3(-6.2, 0.05, -14.5), 6, 0.0)
		else:
			pipe([Vector3(7.0, 0.6, -12.0), Vector3(7.0, 0.6, -18.0), Vector3(7.0, 3.4, -18.0)], 0.4, "paint")
			for index in 3:
				gauge(Vector3(6.4 + index * 0.45, 2.5, -18.9), 0.36)
		gate("bt_bone_nave" if bone else "bt_pump_hall", Vector3(side * 4.0, 0, -19.2), 0, "stone" if bone else "iron", [Vector3(side * 0.4, 1.7, -9.5), Vector3(side * 2.6, 1.7, -14.0)], "", glow)
		_lever_stand(Vector3(side * 2.4, 0, -10.75))
		# Path lit on the floor toward each gate.
		for step in 5:
			box("light:%s:1.5" % glow, Vector3(side * lerpf(1.4, 3.8, step / 4.0), 0.012, -4.0 - step * 2.9), Vector3(0.12, 0.03, 1.5), Vector3(0, -side * 11.0, 0))
		hanging_lamp(Vector3(side * 3.6, 8.5, 2.0), 3.4, WARM, 3.2, 10.0)
		place(Vector3(side * 6.0, 0, -3.0), -side * 90.0, cargo.bind(4))
	box("ashlar", Vector3(0, 3.4, -18.9), Vector3(1.0, 7.0, 0.9))
	lamp(Vector3(0, 6.2, -18.1), "#ff5a3c", 0.0, 0.0, 0.4)
	mist(Vector3(0, 0.3, -9), Vector2(16, 26), "#9fc8b8", 0.11)


## Nave of a leviathan: ribs for arches, candles for the drowned.
func bt_bone_nave() -> void:
	_mood("warm_room", false, Color("#2a2a26"), 0.015, Color("#86806c"), 0.55, 0.0)
	box("reef", Vector3(0, -0.4, -8), Vector3(22, 0.8, 52))
	for index in 10:
		var z := 13.0 - index * 4.0
		place(Vector3(0, 0, z), 0, rib_pair.bind(12.4 - absf(index - 4.0) * 0.25, 8.6 - absf(index - 4.0) * 0.12, 0.34))
		if index < 9:
			ball("bone", Vector3(0, 8.75, z - 2.0), Vector3(1.1, 0.8, 1.5))
	for side: float in [-1.0, 1.0]:
		shore(Vector3(side * 8.8, 0.8, 14), Vector3(side * 9.2, 0.8, -30), 14, 3.6, "reef")
		shore(Vector3(side * 9.8, 4.6, 14), Vector3(side * 9.8, 4.6, -30), 12, 4.4, "reef")
		shore(Vector3(side * 7.0, 9.6, 14), Vector3(side * 7.0, 9.6, -30), 11, 5.0, "reef")
		for index in 6:
			# Pews hewn from driftwood.
			place(Vector3(side * 5.0, 0, 5.0 - index * 3.4), 0, func() -> void:
				box("timber", Vector3(0, 0.45, 0), Vector3(2.6, 0.1, 0.5))
				box("timber", Vector3(0, 0.85, -0.25), Vector3(2.6, 0.6, 0.08), Vector3(-8, 0, 0))
				for end: float in [-1.2, 1.2]:
					box("timber", Vector3(end, 0.3, -0.05), Vector3(0.1, 0.6, 0.55))
			)
			if index % 2 == 0:
				candles(Vector3(side * 3.75, 0.02, 4.0 - index * 3.4), 6, 2.9 if (index / 2 + (1 if side > 0.0 else 0)) % 2 == 0 else 0.0)
	shore(Vector3(-3, 11.6, 12), Vector3(3, 11.6, -30), 11, 5.6, "reef")
	# Altar: skull of the beast, glowing throat.
	shore(Vector3(-8, 3, -34), Vector3(8, 3, -34), 8, 6.0, "reef")
	place(Vector3(0, 0, -23), 0, func() -> void:
		stairs(4, 7.0, 0.22, 0.6, "ashlar")
		_xf.origin.y += 1.9
		ball("bone", Vector3(0, 4.6, -4.2), Vector3(7.0, 4.4, 5.0))
		ball("bone", Vector3(0, 2.6, -2.6), Vector3(4.6, 1.8, 4.6))
		for side: float in [-1.0, 1.0]:
			ball("light:#ff7a34:1.6", Vector3(side * 1.75, 4.5, -2.0), Vector3(1.15, 1.0, 0.5))
			ring("bone", Vector3(side * 1.75, 4.5, -1.9), 0.72, 0.2, Vector3(80, side * 18.0, 0), 16)
			halo(Vector3(side * 1.75, 4.5, -1.4), "#ff7a34", 4.4, 0.65)
			tube("bone", [Vector3(side * 2.2, 2.6, -2.6), Vector3(side * 3.6, 1.4, -0.6), Vector3(side * 2.2, 1.0, 1.4)], 0.36, 0.1)
		for tooth in 9:
			var x := -1.8 + tooth * 0.45
			post("bone", Vector3(x, 2.35 - absf(x) * 0.1, -0.5 - absf(x) * 0.3), 0.13, 0.75, 0.02, Vector3(180, 0, 0), 7)
	)
	light(Vector3(0, 3.6, -20.5), "#ff8a48", 5.0, 12.0)
	for index in 6:
		coral_tree(Vector3((-1.0 if index % 2 else 1.0) * 6.4, 0, 2.0 - index * 4.0), 1.9)
	for index in 4:
		shaft(Vector3(rng.randf_range(-3, 3), 9.6, 2.0 - index * 6.0), Vector3(rng.randf_range(-2, 2), 0, 1.0 - index * 6.0), 0.5, 2.2, "#ffcf9a", 0.15)
	mist(Vector3(0, 0.3, -10), Vector2(18, 34), "#d8b48a", 0.12)
	gate("bt_coral_ward", Vector3(0, 0.88, -25.4), 0, "stone", [Vector3(0, 1.7, -12), Vector3(0, 2.0, -20)], "reef", "#ff7a34")


## Pump hall: a cathedral of machines still turning.
func bt_pump_hall() -> void:
	_mood("cold_room", false, Color("#1f3738"), 0.013, Color("#7a9690"), 0.56, 1.6, Vector3(-40, 62, 0))
	box("plate", Vector3(0, -0.2, -6), Vector3(20, 0.4, 48))
	box("grate", Vector3(0, 0.03, -6), Vector3(5.0, 0.06, 48))
	for side: float in [-1.0, 1.0]:
		place(Vector3(side * 10.0, 0, -6), 90, pierced_wall.bind("brick", Vector3(0, 5.5, 0), Vector3(48, 11.4, 0.6), [10.9] if side > 0.0 else []))
		for index in 5:
			var z := 9.0 - index * 7.4
			place(Vector3(side * 6.3, 0, z), -side * 90.0, pump)
			place(Vector3(side * 9.65, 0, z - 3.7), -side * 90.0, func() -> void:
				box("light:#8fc8c0:0.8", Vector3(0, 6.6, 0.02), Vector3(2.2, 5.6, 0.05))
				for bar in 4:
					box("iron", Vector3(-1.1 + bar * 0.73, 6.6, 0.09), Vector3(0.06, 5.6, 0.08))
				for bar in 7:
					box("iron", Vector3(0, 4.0 + bar * 0.87, 0.09), Vector3(2.2, 0.06, 0.08))
				arch("ashlar", Vector3(0, 3.4, 0.1), 2.3, 6.4, 0.4, 0.4)
			)
			girder(Vector3(side * 9.4, 0, z), Vector3(side * 9.4, 9.8, z), 0.5)
			girder(Vector3(side * 9.4, 9.6, z), Vector3(0, 11.6, z), 0.45)
			tube("rust", [Vector3(side * 9.4, 7.4, z), Vector3(side * 6.0, 10.2, z)], 0.12, -1.0, 1, 6)
		# Upper gallery.
		box("grate", Vector3(side * 8.4, 4.6, -6), Vector3(2.2, 0.12, 48))
		place(Vector3(side * 7.3, 4.65, -6), 90, rail.bind(48.0, "paint_red"))
		pipe([Vector3(side * 4.2, 6.6, 16), Vector3(side * 4.2, 6.6, -26)], 0.36, "paint")
	for index in 3:
		shaft(Vector3(9.4, 7.0, 5.3 - index * 7.4), Vector3(-3.0, 0.1, 2.6 - index * 7.4), 2.4, 3.6, "#a4dcd0", 0.16)
	# Main engine on the axis.
	place(Vector3(0, 0, -23), 0, func() -> void:
		box("ashlar", Vector3(0, 0.5, 0), Vector3(9.0, 1.0, 4.0))
		lathe("paint", Vector3(0, 4.0, -2.4), [Vector2(0.001, 0), Vector2(2.6, 0.2), Vector2(2.9, 0.8), Vector2(2.9, 3.4), Vector2(2.6, 3.9)], Vector3(90, 0, 0), 28)
		post("light:#ff9a48:1.5", Vector3(0, 4.0, 1.6), 1.1, 0.06, -1.0, Vector3(90, 0, 0), 22)
		ring("brass", Vector3(0, 4.0, 1.65), 1.2, 0.17, Vector3(90, 0, 0), 24)
		for bar in 5:
			box("iron", Vector3(-0.8 + bar * 0.4, 4.0, 1.72), Vector3(0.07, 2.1, 0.06))
		for bolt in 14:
			var angle := TAU * bolt / 14.0
			ball("brass", Vector3(cos(angle) * 2.3, 4.0 + sin(angle) * 2.3, 1.45), Vector3.ONE * 0.24)
		halo(Vector3(0, 4.0, 2.4), "#ff9a48", 8.0, 0.65)
	)
	for side: float in [-1.0, 1.0]:
		flywheel(Vector3(side * 4.6, 3.6, -21.6), 0, 2.7, 0.7 * side)
		pipe([Vector3(side * 1.9, 6.0, -23), Vector3(side * 1.9, 9.6, -23), Vector3(side * 8.0, 9.6, -23)], 0.4)
	light(Vector3(0, 3.8, -18.4), "#ff9a48", 5.5, 12.0)
	hanging_lamp(Vector3(-2.4, 10.8, 5.0), 5.4, WARM, 3.8, 11.0)
	hanging_lamp(Vector3(2.4, 10.8, -4.0), 5.4, WARM, 3.8, 11.0)
	hanging_lamp(Vector3(-2.4, 10.8, -12.0), 5.4, WARM, 3.8, 11.0)
	mist(Vector3(0, 0.3, -9), Vector2(16, 32), "#a4c8bc", 0.12)
	gate("bt_coral_ward", Vector3(9.6, 0, -16.9), -90, "iron", [Vector3(0.6, 1.7, -8), Vector3(3.4, 1.7, -15.6)], "", "#bdf0e2")


## Hospital ward the reef has claimed.
func bt_coral_ward() -> void:
	_mood("cold_room", false, Color("#2a3038"), 0.015, Color("#8c8a94"), 0.58, 1.5, Vector3(-36, 64, 0))
	box("tile", Vector3(0, -0.2, -6), Vector3(14.4, 0.4, 46))
	for side: float in [-1.0, 1.0]:
		box("limewash", Vector3(side * 7.2, 2.6, -6), Vector3(0.4, 5.4, 46))
		box("tile", Vector3(side * 6.97, 0.85, -6), Vector3(0.12, 1.7, 46))
		box("paint", Vector3(side * 6.95, 1.75, -6), Vector3(0.18, 0.1, 46))
		for index in 6:
			var z := 9.0 - index * 5.2
			place(Vector3(side * 5.4, 0, z), side * 90.0, bed)
			tube("iron", [Vector3(side * 6.8, 3.3, z + 1.7), Vector3(side * 3.9, 3.3, z + 1.7)], 0.025, -1.0, 1, 6)
			sheet("cloth", Vector3(side * 6.7, 3.25, z + 1.7), Vector3(side * rng.randf_range(4.0, 5.6), 3.25, z + 1.7), Vector3(side * 6.7, 0.5, z + 1.8), Vector3(side * rng.randf_range(4.2, 5.4), 0.7, z + 1.8), Vector3.ZERO, 0.08, 14, 5)
			place(Vector3(side * 6.95, 3.3, z), -side * 90.0, window.bind(Vector3.ZERO, Vector2(1.5, 1.9), rng.randf() < 0.0, "iron"))
			if index % 2 == (0 if side > 0.0 else 1):
				coral_tree(Vector3(side * 5.6, 0.5, z - 0.2), 2.4)
				coral_tree(Vector3(side * 6.5, 0.1, z - 1.6), 1.8)
				anemones(Vector3(side * 4.4, 0.0, z - 1.2), "#ff9aa8" if index % 4 else GREEN, 7, 0.6)
	box("limewash", Vector3(0, 5.3, -6), Vector3(14.4, 0.3, 46))
	for index in 8:
		var z := 12.0 - index * 4.8
		box("limewash", Vector3(0, 5.0, z), Vector3(14.2, 0.4, 0.5))
		if index % 2 == 0:
			box("paint_white", Vector3(0, 4.75, z - 2.2), Vector3(2.0, 0.12, 0.5))
			box("light:#ffd9d4:%.1f" % (2.4 if index != 4 else 0.3), Vector3(0, 4.68, z - 2.2), Vector3(1.8, 0.05, 0.34))
			if index != 4:
				halo(Vector3(0, 4.5, z - 2.2), "#ffc9c4", 3.8, 0.4)
				light(Vector3(0, 4.1, z - 2.2), "#ffd2cc", 3.3, 9.0)
	for index in 9:
		# Growth creeping along the ceiling and down the walls.
		var side := -1.0 if index % 2 == 0 else 1.0
		tentacle([Vector3(side * 6.9, 0.2, 6.0 - index * 3.2), Vector3(side * 6.6, 3.0, 5.4 - index * 3.2), Vector3(side * 4.6, 4.9, 4.6 - index * 3.2), Vector3(side * 1.6, 5.0, 3.4 - index * 3.2)], 0.26)
	for side: float in [-1.0, 1.0]:
		place(Vector3(side * 4.6, 0, -20.0), 0, tank.bind("#ff9aa8" if side > 0.0 else "#7fe0c8"))
	light(Vector3(-4.0, 2.2, -17.6), "#7fe0c8", 3.4, 8.0)
	light(Vector3(4.0, 2.2, -17.6), "#ff8a98", 3.4, 8.0)
	# Operating theatre behind glass.
	box("tile", Vector3(-5.6, 2.6, -25), Vector3(4.6, 5.4, 0.5))
	box("tile", Vector3(5.6, 2.6, -25), Vector3(4.6, 5.4, 0.5))
	pierced_wall("paint", Vector3(0, 2.6, -25.1), Vector3(6.6, 5.4, 0.2), [-1.65, 1.65])
	for side: float in [-1.0, 1.0]:
		box("light:#b85a60:0.9", Vector3(side * 1.65, 4.2, -24.98), Vector3(2.6, 1.0, 0.05))
		for bar in 4:
			box("iron", Vector3(side * (0.6 + bar * 0.7), 4.2, -24.92), Vector3(0.09, 1.1, 0.1))
		coral_tree(Vector3(side * 4.2, 0, -23.4), 2.6)
	gate("bt_brood", Vector3(-1.65, 0, -25.0), 0, "iron", [Vector3(-0.6, 1.7, -14.0)], "", "#ff9aa8")
	gate("bt_salt_mine", Vector3(1.65, 0, -25.0), 0, "iron", [Vector3(0.6, 1.7, -14.0)], "", "#cfeaf2")
	halo(Vector3(0, 2.6, -24.2), "#ff7a88", 9.0, 0.45)
	mist(Vector3(0, 0.3, -9), Vector2(13, 30), "#e0a8b0", 0.13)


## Broken dome: machines, ribs and tide in one last stand.
func bt_last_tide() -> void:
	_mood("heart", true, Color("#2b2f2e"), 0.012, Color("#7f908e"), 0.62, 1.0, Vector3(-44, 172, 0), 0.7)
	water(Vector3(0, -0.5, -14), Vector2(60, 70), {"chop": 0.18, "foam": 0.9, "deep": Color("#0a1212"), "crest": Color("#3a4a42")})
	box("cobble", Vector3(0, -0.5, -4), Vector3(8.4, 1.0, 42))
	for index in 26:
		rock("reef", Vector3((-1.0 if index % 2 else 1.0) * rng.randf_range(4.3, 5.6), -0.3, 12.0 - index * 1.35), Vector3.ONE * rng.randf_range(0.8, 1.6))
	for side: float in [-1.0, 1.0]:
		shore(Vector3(side * 13, 1.0, 12), Vector3(side * 12, 1.0, -30), 11, 6.0, "reef")
		shore(Vector3(side * 14, 7.0, 10), Vector3(side * 13, 7.0, -30), 9, 6.5, "reef")
		for index in 5:
			var z := 7.0 - index * 6.4
			place(Vector3(side * 7.4, -0.6, z), 0, _iron_column.bind(7.4))
			if index % 2 == 0:
				tube("rust", [Vector3(side * 7.4, 6.8, z), Vector3(side * 5.6, 9.6, z), Vector3(side * 2.2, 11.6, z + rng.randf_range(-1, 1))], 0.22, 0.12)
			else:
				tube("rust", [Vector3(side * 7.4, 6.8, z), Vector3(side * 6.4, 8.6, z + 0.3)], 0.22, 0.16)
			tentacle([Vector3(side * 8.6, -0.8, z - 3.0), Vector3(side * 7.2, 2.6, z - 2.6), Vector3(side * 7.8, 5.4, z - 2.2), Vector3(side * 6.2, 7.2, z - 1.8)], 0.55)
		flywheel(Vector3(side * 8.8, 1.2, -9.0), 62.0 * side, 3.2, 0.0, "rust")
		place(Vector3(side * 6.4, -0.4, -2.0), 30.0 * side, pump, 0.8)
	for data: Array in [[Vector3(-3.7, 0.0, 5.0), "#ff5236"], [Vector3(3.7, 0.0, -3.0), "#ff5236"], [Vector3(-3.7, 0.0, -11.0), "#ff5236"]]:
		# Rescue flares planted along the causeway.
		tube("paint_red", [data[0], data[0] + Vector3(0, 0.55, 0)], 0.04, -1.0, 1, 6)
		lamp(data[0] + Vector3(0, 0.66, 0), data[1], 4.0, 9.5, 0.14)
		shaft(data[0] + Vector3(0, 0.7, 0), data[0] + Vector3(0.6, 6.0, 0), 0.4, 2.8, "#ff6a48", 0.32)
	# Waterfall breaking in ahead, the heart's glow behind it.
	for index in 12:
		var x := -5.0 + index * 0.9
		# The fall breaks on the roof of the way in.
		var floor_y := 3.9 if absf(x + 0.1) < 2.4 else -3.0
		shaft(Vector3(x, 12.0, -24.6 - index % 3 * 0.4), Vector3(x + 0.2, floor_y, -23.0 - index % 3 * 0.4), 0.9, 1.5 if floor_y > 0.0 else 2.0, "#cfe6e0", 0.42)
	mist(Vector3(0, 0.3, -22), Vector2(20, 10), "#c4d4cc", 0.55)
	arch("ashlar", Vector3(0, -0.4, -21.5), 8.4, 8.4, 1.0, 1.4, 15)
	halo(Vector3(0, 4.0, -24.0), "#ff8a3c", 18.0, 0.65)
	light(Vector3(0, 4.0, -19.0), "#ff8a3c", 6.0, 14.0)
	light(Vector3(-6.0, 3.5, -3.0), "#ff8a48", 3.4, 10.0)
	light(Vector3(6.0, 3.5, 3.0), "#8fc8c0", 3.0, 10.0)
	mist(Vector3(0, 0.4, -8), Vector2(22, 26), "#d0a88a", 0.14)
	gate("bt_tideheart_battle", Vector3(0, 0, -20.6), 0, "stone", [], "reef", "#ff8a3c")


## Chamber of the Tideheart.
func bt_tideheart_battle() -> void:
	_mood("heart", false, Color("#3a1f18"), 0.013, Color("#96604c"), 0.6, 0.0)
	lathe("cobble", Vector3(0, 0, -4), [Vector2(0.001, 0.0), Vector2(6.6, 0.0)], Vector3.ZERO, 36, false, true)
	lathe("reef", Vector3(0, -1.2, -4), [Vector2(7.0, 0), Vector2(6.6, 1.2)], Vector3.ZERO, 36)
	box("cobble", Vector3(0, -0.52, 9.5), Vector3(7.0, 1.0, 19))
	water(Vector3(0, -0.65, -10), Vector2(46, 50), {"chop": 0.10, "foam": 0.3, "deep": Color("#140403"), "crest": Color("#5a1c0c"), "inner_glow": Vector3(0.55, 0.12, 0.03)})
	for index in 26:
		var angle := deg_to_rad(38.0 + index * 11.2)
		var out := Vector3(sin(angle), 0, cos(angle))
		for level in 3:
			rock("reef", Vector3(0, 0, -8) + out * (16.0 - level * 1.6) + Vector3(0, 1.0 + level * 5.0, 0), Vector3(5.6, 6.0, 5.6))
	for index in 9:
		var angle := TAU * index / 9.0
		rock("reef", Vector3(sin(angle) * 6.0, 15.0, -8 + cos(angle) * 6.0), Vector3(8, 5, 8))
	# Ribs closing over the heart, veins running into it.
	for index in 7:
		place(Vector3(0, -0.6, 2.0 - index * 3.6), 0, rib_pair.bind(17.0 - absf(index - 3.0) * 0.7, 11.4 - absf(index - 3.0) * 0.4, 0.42))
	for index in 12:
		var angle := deg_to_rad(100.0 + index * 14.5)
		var out := Vector3(sin(angle), 0, cos(angle))
		var foot := Vector3(0, -0.8, -9) + out * 12.5
		tentacle([foot, foot * 0.84 + Vector3(0, 3.2, -1.2), foot * 0.98 + Vector3(0, 6.6, -1.0), foot * 0.6 + Vector3(0, 9.6, -4.0), Vector3(0, 8.6, -17.5)], rng.randf_range(0.42, 0.75))
	for side: float in [-1.0, 1.0]:
		for index in 4:
			tentacle([Vector3(side * 6.6, -0.9, -1.0 - index * 3.6), Vector3(side * 7.6, 1.8, -1.6 - index * 3.6), Vector3(side * 6.2, 3.4, -1.2 - index * 3.6), Vector3(side * 5.6, 2.5, -0.4 - index * 3.6)], 0.34)
			anemones(Vector3(side * 5.9, 0.0, 3.0 - index * 3.2), "#ff7a3c", 5, 0.4)
	# The elder heart beats in the wall behind the boss.
	moving(Vector3(0, 7.4, -20.5), 0, "pulse", 2.6, Vector3.UP, func() -> void:
		ball("flesh", Vector3.ZERO, Vector3(8.4, 9.0, 6.0), Vector3(0, 0, 14))
		ball("flesh", Vector3(-2.7, 3.2, 0.4), Vector3(4.6, 4.2, 4.4))
		ball("flesh", Vector3(2.6, 3.5, 0.2), Vector3(4.2, 3.8, 4.2))
		for index in 6:
			tube("flesh", [Vector3(-2.6 + index, 3.6, 1.2), Vector3(-3.4 + index * 1.4, 6.0, 0.6), Vector3(-5.0 + index * 2.0, 8.4, 0)], 0.55, 0.32)
		ball("light:#ff7a2c:2.0", Vector3(0, -0.4, 2.35), Vector3(3.0, 3.8, 1.6))
	)
	halo(Vector3(0, 7.2, -17.0), "#ff6a24", 20.0, 0.7)
	light(Vector3(0, 5.4, -14.5), "#ff7a34", 7.0, 16.0)
	for data: Array in [[-6.4, 1.0], [6.4, 1.0], [-7.0, -9.0], [7.0, -9.0]]:
		light(Vector3(data[0], 2.4, data[1]), "#ff8a48", 3.8, 10.0)
	for index in 5:
		shaft(Vector3(-6.0 + index * 3.0, 13.0, -6.0 - index % 2 * 4.0), Vector3(-4.0 + index * 2.0, 0.0, -6.0 - index % 2 * 3.0), 0.6, 2.6, "#ffb080", 0.13)
	mist(Vector3(0, 0.3, -8), Vector2(22, 24), "#ff9a68", 0.13)
