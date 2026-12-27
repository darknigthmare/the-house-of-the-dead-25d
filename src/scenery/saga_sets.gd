extends "res://src/scenery/black_tide_station.gd"

## Places of the saga campaigns, composed from the "place" of a timeline node:
## a shell (street, hall, tunnel...), furniture along both sides, something
## overhead and one landmark ("hero") on the camera axis. The fighting lane
## (|x| < 3.6) stays clear. Place ids that have a function of their own still
## use it.

const MOODS := {
	# sky, outdoors, fog, density, ambient, ambient energy, key light, key turn
	"dusk": ["dusk", true, "#4a3a44", 0.010, "#a48c94", 0.62, 1.7, Vector3(-24, 152, 0)],
	"night": ["harbor", true, "#22323f", 0.011, "#74899a", 0.60, 1.6, Vector3(-34, 150, 0)],
	"dawn": ["dawn", true, "#6a5a52", 0.009, "#b8a69a", 0.66, 2.0, Vector3(-18, 168, 0)],
	"ash": ["dead_light", true, "#4c4a42", 0.013, "#99958a", 0.62, 1.6, Vector3(-40, 140, 0)],
	"blood": ["blood", true, "#3a2222", 0.011, "#a4847c", 0.60, 1.8, Vector3(-26, 164, 0)],
	"violetout": ["harbor", true, "#33284a", 0.010, "#9a88b8", 0.62, 1.6, Vector3(-30, 158, 0)],
	"toxic": ["toxic", true, "#33421f", 0.013, "#93a47a", 0.60, 1.6, Vector3(-36, 150, 0)],
	"warm": ["warm_room", false, "#2c2620", 0.011, "#96846e", 1.05, 0.0, Vector3.ZERO],
	"cold": ["cold_room", false, "#20333a", 0.012, "#8199a2", 0.92, 0.0, Vector3.ZERO],
	"dim": ["cold_room", false, "#1b2022", 0.015, "#7b8488", 0.95, 0.0, Vector3.ZERO],
	"green": ["cold_room", false, "#1c3322", 0.013, "#86a489", 0.9, 0.0, Vector3.ZERO],
	"red": ["heart", false, "#33140f", 0.013, "#a4786c", 1.0, 0.0, Vector3.ZERO],
	"toxicin": ["cold_room", false, "#2c3a16", 0.014, "#98a474", 0.9, 0.0, Vector3.ZERO],
	"greenlit": ["cold_room", false, "#2c4434", 0.010, "#9cb8a0", 0.9, 0.0, Vector3.ZERO],
	"violetin": ["cold_room", false, "#2e1c34", 0.013, "#a088a8", 1.0, 0.0, Vector3.ZERO],
	"violet": ["cold_room", false, "#2b1f38", 0.012, "#9684aa", 1.05, 0.0, Vector3.ZERO],
}
const MORE_SKIES := {
	"dusk": {"zenith": Color("#1b1a2c"), "horizon": Color("#8a4c3c"), "moon": Color("#ffc79a"), "at": Vector3(-0.2, 0.24, -0.95)},
	"dawn": {"zenith": Color("#2c3a52"), "horizon": Color("#c98a5c"), "moon": Color("#ffe0b0"), "at": Vector3(0.12, 0.18, -0.97)},
	"blood": {"zenith": Color("#160c14"), "horizon": Color("#5c2420"), "moon": Color("#ffa488"), "at": Vector3(0.24, 0.3, -0.92)},
	"toxic": {"zenith": Color("#10180c"), "horizon": Color("#4c5630"), "moon": Color("#cfd8a0"), "at": Vector3(0.3, 0.34, -0.88)},
}

var plan: Dictionary = {}
var half: float
var tall: float
var end: float
var glow: String


func build(node_id: String, place_plan: Dictionary = {}) -> void:
	if place_plan.is_empty():
		super.build(node_id)
		return
	name = "Scenery_%s" % node_id
	rng.seed = hash(node_id)
	plan = place_plan
	_compose()
	commit()


func _sky_tone(id: String) -> Dictionary:
	return MORE_SKIES[id] if MORE_SKIES.has(id) else super._sky_tone(id)


func _compose() -> void:
	var tone := MOODS[plan.mood] as Array
	glow = str(plan.get("glow", COLD if tone[0] == "cold_room" else WARM))
	half = float(plan.get("half", 6.6))
	tall = float(plan.get("tall", 5.6))
	end = float(plan.get("end", -20.0))
	_mood(tone[0], tone[1], Color(str(tone[2])), tone[3], Color(str(tone[4])), tone[5], tone[6], tone[7], float(plan.get("rain", 0.0)))
	call("_shell_" + str(plan.shell))
	_sides()
	_ground_cover(bool(tone[1]))
	if plan.has("over"):
		call("_over_" + str(plan.over))
	if plan.has("hero"):
		place(Vector3(0, 0, end), 0, Callable(self, "_hero_" + str(plan.hero)))
	for item: Array in plan.get("extra", []):
		place(Vector3(item[1], item[2], item[3]), float(item[4]), prop.bind(str(item[0])))
	if plan.get("levers", false):
		for side: float in [-1.0, 1.0]:
			_lever_stand(Vector3(side * 2.4, 0, -10.75))
	if plan.get("switch", false):
		_lever_stand(Vector3(2.4, 0, -10.75))
	# Three pools of light along the lane, the last one on the way out.
	var color := glow
	light(Vector3(-2.4, minf(tall - 0.8, 4.4), 6.0), color, 5.2, 12.5)
	light(Vector3(2.4, minf(tall - 0.8, 4.4), -5.0), str(plan.get("glow2", color)), 5.2, 12.5)
	light(Vector3(0, minf(tall - 1.0, 4.0), end + 3.4), color, 5.2, 11.0)
	mist(Vector3(0, 0.3, -7), Vector2(half * 1.8, 28), str(MOODS[plan.mood][4]), float(plan.get("mist", 0.12)))


## Grass, gravel or chips according to the floor.
func _ground_cover(outdoors: bool) -> void:
	var reach := half - 0.3
	if str(plan.shell) in ["bridge", "car", "canal"]:
		reach = 3.4
	elif _channel():
		reach = half - 3.0
	var floor_id := _floor()
	if outdoors and floor_id in ["rock", "reef", "cobble", "quay"] and str(plan.shell) in ["yard", "street"]:
		var wild := floor_id in ["rock", "reef"]
		var tones: Array = {"ash": ["#17150f", "#5c5438"], "toxic": ["#10180a", "#5f7228"], "blood": ["#170d0a", "#5e4028"]}.get(plan.mood, ["#0c140c", "#3f5230"])
		_grass(2.4 if wild else reach - 1.6, reach + (4.0 if wild else 0.0), end, 3600 if wild else 900, tones[0], tones[1], 0.42 if wild else 0.24)
	match floor_id:
		"wood", "carpet", "deck": _litter(reach, end, 240, "#1d140d", "#4a3524", 0.045)
		"tile", "limewash", "plate", "grate": _litter(reach, end, 260, "#2a2a28", "#6a6862", 0.045)
		_: _litter(reach, end, 520, "#1c1c1a", "#4c4a44", 0.075)


func _doors(shell: String = "") -> void:
	for door: Array in plan.get("doors", []):
		var x := float(door[1])
		var via: Array = [] if x == 0.0 else [Vector3(0, 1.7, -11.8)]
		gate(str(door[0]), Vector3(x, 0, end + 0.2), 0, str(door[2]), via, shell, glow)


func _door_offsets() -> Array:
	return (plan.get("doors", []) as Array).map(func(door: Array) -> float: return float(door[1]))


func _inside() -> String:
	return str(plan.get("inside", "timber"))


func _wall() -> String:
	# The tile material is a floor pattern: tiled rooms get painted walls.
	return _pane(str(plan.get("wall", "plaster")).replace("tile", "paint_white"))


## Conservatory panes: frosted glass with the evening behind it.
func _pane(material: String) -> String:
	return "frosted:%s:0.6" % {"greenlit": "#7fae98", "violet": "#8c78b8", "warm": "#b89a78"}.get(plan.mood, "#7f9fb0") if material == "glasswall" else material


func _floor() -> String:
	return str(plan.get("floor", "cobble"))


# --- Shells ---------------------------------------------------------------------

func _shell_hall() -> void:
	hall(half, tall, _wall(), _floor(), _pane(str(plan.get("ceil", "panel"))), end, _door_offsets(), _inside())
	var trim := str(plan.get("trim", "timber"))
	skirting(half, trim, end, [0.12, 1.2, tall - 0.25], 0.16)
	for index in 8:
		var z := 13.0 - index * 4.6
		if z < end + 1.0:
			break
		box(trim, Vector3(0, tall - 0.16, z), Vector3(half * 2.0, 0.3, 0.3))
		for side: float in [-1.0, 1.0]:
			box(trim, Vector3(side * (half - 0.1), tall * 0.5, z), Vector3(0.26, tall, 0.34))
			box(trim, Vector3(side * (half - 0.45), tall - 0.55, z), Vector3(0.9, 0.18, 0.2), Vector3(0, 0, side * 42))
	_doors()


func _shell_vault() -> void:
	var length := 16.0 - end
	box(_floor(), Vector3(0, -0.2, (16.0 + end) * 0.5), Vector3(half * 2.0 + 0.6, 0.4, length + 0.6))
	lathe(_wall(), Vector3(0, tall - half, end), [Vector2(half, 0), Vector2(half, length)], Vector3(90, 0, 0), 28, false, true)
	var trim := str(plan.get("trim", "ashlar"))
	for index in 9:
		var z := 14.0 - index * 4.0
		if z > end + 1.0:
			ring(trim, Vector3(0, tall - half, z), half - 0.05, 0.17, Vector3(90, 0, 0), 28)
	for side: float in [-1.0, 1.0]:
		if _channel():
			water(Vector3(side * (half - 1.5), 0.05, (16.0 + end) * 0.5), Vector2(2.2, length), {"chop": 0.02, "foam": 0.12})
			box(trim, Vector3(side * (half - 2.7), 0.1, (16.0 + end) * 0.5), Vector3(0.3, 0.26, length))
	pierced_wall(_wall(), Vector3(0, tall * 0.5, end), Vector3(half * 2.0 + 0.6, tall + 0.4, 0.4), _door_offsets())
	rear(_wall(), half * 2.0 + 0.6, tall + 0.4, _inside())
	_doors()


## Water runs along both sides unless a second door needs the bank.
func _channel() -> bool:
	return bool(plan.get("channel", false)) and _door_offsets().size() < 2


func _street_ground() -> void:
	box(_floor(), Vector3(0, -0.5, -10), Vector3(half * 2.0 + 12.0, 1.0, 60))
	for side: float in [-1.0, 1.0]:
		box("ashlar", Vector3(side * (half - 1.6), 0.05, -3), Vector3(0.24, 0.24, 38))


func _facades(side: float, at: float) -> void:
	var fronts := plan.get("fronts", [["house", "brick"], ["house", "plaster"]]) as Array
	var z := 13.0
	var index := 0 if side < 0.0 else 1
	while z > end - 3.0:
		var front := fronts[index % fronts.size()] as Array
		var width := rng.randf_range(6.0, 7.4)
		var height := rng.randf_range(6.5, 10.5) * float(plan.get("rise", 1.0))
		var build_front := house.bind(width, height, str(front[1]), float(plan.get("lit", 0.35)))
		match str(front[0]):
			"shop": build_front = shop.bind(width, height, str(front[1]), str(front[2]), rng.randf() < 0.6)
			"block": build_front = _block.bind(width, height * 1.5, str(front[1]))
			"arcade": build_front = _arcade_front.bind(width, height, str(front[1]))
		place(Vector3(side * at, 0, z - width * 0.5), -side * 90.0, build_front)
		z -= width + 0.1
		index += 1


## Modern block: bands of glass between floors.
func _block(width: float, height: float, body: String) -> void:
	box(body, Vector3(0, height * 0.5, -3), Vector3(width, height, 6))
	for level in int(height / 2.8):
		for column in int(width / 1.6):
			var lit := rng.randf() < float(plan.get("lit", 0.35))
			box("room:%s:%.1f" % [["#ffd49a", "#cfe8ff", "#ffbe78"][rng.randi() % 3], 1.3] if lit else "glass", Vector3(-width * 0.5 + 0.95 + column * 1.55, 1.7 + level * 2.8, 0.04), Vector3(1.25, 1.7, 0.08))
		box("ashlar", Vector3(0, 0.45 + level * 2.8, 0.08), Vector3(width + 0.1, 0.3, 0.3))
	box("iron", Vector3(width * 0.2, height + 0.7, -2), Vector3(1.6, 1.4, 1.4))


## Colonnade with a dark gallery behind it.
func _arcade_front(width: float, height: float, body: String) -> void:
	box(body, Vector3(0, height * 0.5 + 1.9, -3), Vector3(width, height - 3.8, 6))
	box(body, Vector3(0, 1.9, -4.4), Vector3(width, 3.8, 3.2))
	for index in 3:
		var x := (index - 1) * width / 3.0
		arch("ashlar", Vector3(x, 0, 0.0), width / 3.0 - 0.35, 3.5, 0.34, 0.6, 9)
		window(Vector3(x, 5.2, 0.0), Vector2(0.95, 1.6), rng.randf() < 0.45, "wood")
		if height > 8.0:
			window(Vector3(x, 8.0, 0.0), Vector2(0.95, 1.4), rng.randf() < 0.3, "wood")
	box("ashlar", Vector3(0, 3.95, 0.15), Vector3(width + 0.1, 0.24, 0.5))
	box("ashlar", Vector3(0, height, 0.15), Vector3(width + 0.2, 0.3, 0.6))
	light(Vector3(0, 2.6, -1.4), WARM, 1.6, 5.0)


## Building across the lane: the way on goes through it.
func _end_facade(width: float, height: float) -> void:
	pierced_wall(_wall(), Vector3(0, height * 0.5, end), Vector3(width, height, 0.5), _door_offsets())
	for level in int((height - 3.4) / 2.6):
		for x: float in [-4.8, -2.4, 0.0, 2.4, 4.8]:
			if absf(x) < width * 0.5 - 0.8 and not (plan.has("hero") and absf(x) < 3.0):
				window(Vector3(x, 5.0 + level * 2.6, end + 0.26), Vector2(0.95, 1.4), rng.randf() < 0.4, "wood")
	box("ashlar", Vector3(0, 3.7, end + 0.3), Vector3(width, 0.24, 0.5))
	box("ashlar", Vector3(0, height, end + 0.2), Vector3(width + 0.3, 0.34, 0.8))
	_doors()


func _shell_street() -> void:
	_street_ground()
	for side: float in [-1.0, 1.0]:
		_facades(side, half)
	_end_facade(half * 2.0 + 1.0, float(plan.get("front", 7.0)))
	_rear_house()


func _rear_house() -> void:
	rear(_wall(), half * 2.0 + 1.0, 7.0, _inside())
	for x: float in [-4.4, -2.4, 2.4, 4.4]:
		place(Vector3(x, 4.8, 15.38), 180, window.bind(Vector3.ZERO, Vector2(0.95, 1.4), rng.randf() < 0.5))


## Quay along a canal: houses on the left, water and the far bank on the right.
func _shell_canal() -> void:
	box(_floor(), Vector3(-6.0, -1.0, -10), Vector3(20.4, 2.0, 60))
	box("ashlar", Vector3(4.0, 0.03, -10), Vector3(0.6, 0.2, 60))
	water(Vector3(11.5, -0.9, -14), Vector2(15.0, 76), {"chop": 0.05, "foam": 0.18})
	_facades(-1.0, half)
	_facades(1.0, 18.0)
	for index in 7:
		pile_group(Vector3(4.9, -1.4, 11.0 - index * 5.6))
	for index in 3:
		place(Vector3(7.4 + index % 2 * 2.4, -0.85, 8.0 - index * 10.0), 90 + rng.randf_range(-8, 8), _gondola)
	arch("ashlar", Vector3(11.4, -1.0, -16.0), 11.0, 5.0, 0.6, 3.2, 17)
	box("ashlar", Vector3(11.4, 4.4, -16.0), Vector3(15.0, 0.4, 3.4))
	_end_facade(half * 2.0 - 2.0, float(plan.get("front", 7.0)))
	pierced_wall(_wall(), Vector3(-1.4, 3.5, 15.55), Vector3(half * 2.0 - 2.0, 7.0, 0.3), [0.0])
	_kiosk_rear()


func pile_group(at: Vector3) -> void:
	for index in 2:
		post("timber", at + Vector3(index * 0.4, 0, index * 0.3), 0.11, 2.9 + index * 0.4, 0.09, Vector3(rng.randf_range(-3, 3), 0, rng.randf_range(-3, 3)), 8)
	ring("paint_red", at + Vector3(0, 2.2, 0), 0.12, 0.03, Vector3.ZERO, 10)


func _gondola() -> void:
	tube("iron", [Vector3(-3.6, 0.9, 0), Vector3(-2.4, 0.15, 0), Vector3(0, 0, 0), Vector3(2.4, 0.15, 0), Vector3(3.5, 1.2, 0)], 0.16, 0.05, 5, 6)
	for side: float in [-1.0, 1.0]:
		sheet("panel", Vector3(-2.9, 0.62, side * 0.1), Vector3(2.9, 0.68, side * 0.1), Vector3(-2.2, 0.0, 0), Vector3(2.2, 0.0, 0), Vector3(0, 0, side * 0.6), 0.0, 12, 4)
	box("wood", Vector3(0, 0.12, 0), Vector3(4.0, 0.06, 0.8))
	box("carpet", Vector3(0.4, 0.38, 0), Vector3(0.7, 0.4, 0.7))


func _kiosk_rear() -> void:
	rear(_wall() if not plan.has("rear_wall") else str(plan.rear_wall), 4.6, 4.4, _inside())
	box("slate", Vector3(0, 4.5, 16.2), Vector3(5.0, 0.24, 2.0))


func _skyline(radius: float, base: float, count: int, height: float) -> void:
	for index in count:
		var angle := lerpf(-78.0, 78.0, (index + rng.randf()) / count)
		var way := Vector3(0, 0, -radius * rng.randf_range(0.8, 1.35)).rotated(Vector3.UP, deg_to_rad(angle))
		var up := height * rng.randf_range(0.45, 1.3)
		place(way + Vector3(0, base, -8), -angle, func() -> void:
			var wide := rng.randf_range(5.0, 11.0)
			box("stone", Vector3(0, up * 0.5, 0), Vector3(wide, up, wide))
			for row in int(up / 4.0):
				for column in 4:
					if rng.randf() < 0.35:
						box("room:#ffc07a:1.6", Vector3((column - 1.5) * wide * 0.22, 2.0 + row * 3.6, wide * 0.5 + 0.05), Vector3(0.8, 1.2, 0.05))
		)


func _shell_roof() -> void:
	box(_floor(), Vector3(0, -0.4, -4), Vector3(half * 2.0 + 0.8, 0.8, 42))
	box(_wall(), Vector3(0, -8.4, -4), Vector3(half * 2.0, 15.4, 41))
	for side: float in [-1.0, 1.0]:
		box("ashlar", Vector3(side * half, 0.5, -4), Vector3(0.45, 1.0, 42))
		box("ashlar", Vector3(side * half, 1.05, -4), Vector3(0.7, 0.14, 42.2))
	_skyline(48.0, -18.0, 26, 26.0)
	_kiosk_doors()


## Doors on open ground stand in small buildings of their own.
func _kiosk_doors() -> void:
	_doors(str(plan.get("kiosk", "ashlar")))
	_kiosk_rear()


func _shell_bridge() -> void:
	box(_floor(), Vector3(0, -0.35, -10), Vector3(half * 2.0, 0.7, 66))
	for side: float in [-1.0, 1.0]:
		box("ashlar", Vector3(side * half, 0.3, -10), Vector3(0.5, 0.75, 66))
		place(Vector3(side * half, 0.6, -10), 90, rail.bind(60.0, "iron", 0.8))
		for index in 5:
			var z := 12.0 - index * 11.0
			girder(Vector3(side * (half + 0.6), -6, z), Vector3(side * (half + 0.6), 12.5, z), 0.6, "paint")
			if index < 4:
				tube("iron", [Vector3(side * (half + 0.6), 12.2, z), Vector3(side * (half + 0.6), 4.6, z - 5.5), Vector3(side * (half + 0.6), 12.2, z - 11.0)], 0.12)
				for drop in 5:
					var at := z - 1.8 - drop * 1.85
					var low := 4.6 + 7.6 * pow(absf((at - (z - 5.5)) / 5.5), 2.0)
					tube("iron", [Vector3(side * (half + 0.6), low, at), Vector3(side * (half + 0.6), 0.6, at)], 0.035, -1.0, 1, 5)
	for z: float in [1.0, -21.0]:
		girder(Vector3(-half - 0.6, 12.4, z), Vector3(half + 0.6, 12.4, z), 0.6, "paint")
	if plan.get("river", true):
		water(Vector3(0, -8.0, -30), Vector2(170, 130), {"chop": 0.3, "foam": 0.4})
	_skyline(62.0, -9.0, 22, 24.0)
	_kiosk_doors()


func _shell_yard() -> void:
	box(_floor(), Vector3(0, -0.5, -12), Vector3(90, 1.0, 90))
	for side: float in [-1.0, 1.0]:
		place(Vector3(side * (half + 3.4), 0, -6), 90, rail.bind(44.0, "iron", 1.9))
		for index in 6:
			place(Vector3(side * (half + rng.randf_range(4.6, 9.0)), 0, 12.0 - index * 8.0), rng.randf_range(0, 360), prop.bind(str((plan.get("beyond", ["tree"]) as Array)[index % (plan.get("beyond", ["tree"]) as Array).size()])), rng.randf_range(1.1, 1.6))
	if plan.get("skyline", true):
		_skyline(60.0, -1.0, 16, 13.0)
	_kiosk_doors()


## Rock or living matter closing over a trodden path.
func _shell_cavern() -> void:
	var wall := _wall()
	hall(half + 1.0, tall + 1.0, wall, _floor(), wall, end, _door_offsets(), _inside())
	var living := wall == "flesh"
	for index in 9:
		var z := 13.4 - index * 4.0
		if z < end + 2.0:
			break
		for side: float in [-1.0, 1.0]:
			rock("reef" if living else wall, Vector3(side * (half + 0.2), 0.7, z), Vector3(2.6, rng.randf_range(2.0, 3.6), 3.2))
			rock("reef" if living else wall, Vector3(side * (half + 0.3), tall - 0.4, z - 2.0), Vector3(3.0, 2.4, 3.6))
		if living:
			place(Vector3(0, 0, z), 0, rib_pair.bind(half * 2.0, tall, 0.24))
		else:
			for spike in 3:
				lathe(wall, Vector3(rng.randf_range(-half + 1.6, half - 1.6), tall + 0.7, z + rng.randf_range(-1.5, 1.5)), [Vector2(0.32, 0), Vector2(0.14, -0.8), Vector2(0.001, -rng.randf_range(1.3, 2.2))], Vector3.ZERO, 7)
	_doors()


## Inside of a rail car or a bus: seats, straps, dark glass.
func _shell_car() -> void:
	hall(half, tall, "paint_white", _floor(), "paint_white", end, _door_offsets(), "iron")
	for side: float in [-1.0, 1.0]:
		for index in 11:
			var z := 13.4 - index * 3.1
			if z < end + 1.2:
				break
			box("glass", Vector3(side * (half - 0.03), 1.95, z), Vector3(0.1, 1.15, 2.3))
			box("iron", Vector3(side * (half - 0.06), 1.3, z), Vector3(0.14, 0.08, 2.5))
			box("light:%s:0.7" % glow, Vector3(side * (half - 0.05), 1.95 + rng.randf_range(-0.4, 0.4), z + rng.randf_range(-0.9, 0.9)), Vector3(0.13, 0.05, 0.5))
			box(str(plan.get("trim", "paint_red")), Vector3(side * (half - 0.36), 0.5, z), Vector3(0.66, 0.14, 2.4))
			box(str(plan.get("trim", "paint_red")), Vector3(side * (half - 0.09), 0.92, z), Vector3(0.12, 0.7, 2.4))
			post("brass", Vector3(side * (half - 0.8), 0, z + 1.5), 0.03, tall, -1.0, Vector3.ZERO, 6)
		tube("brass", [Vector3(side * (half - 0.8), tall - 0.5, 15), Vector3(side * (half - 0.8), tall - 0.5, end + 0.5)], 0.028, -1.0, 1, 6)
		_strip_light(Vector3(side * 1.1, tall - 0.1, -2.5), 32.0, glow)
	_doors()


## Round arena under a wall of arches; bosses only.
func _shell_arena() -> void:
	var radius := half
	post(_floor(), Vector3(0, -0.4, 0), radius + 1.6, 0.4, -1.0, Vector3.ZERO, 40)
	var bays := int(TAU * radius / 4.4)
	for index in bays:
		var angle := TAU * index / bays
		var way := Vector3(sin(angle), 0, cos(angle)) * radius
		if way.z > 0.0 and absf(way.x) < 5.0:
			continue
		place(way, rad_to_deg(angle) + 180.0, func() -> void:
			for level in 2:
				arch(_wall(), Vector3(0, level * 4.3, 0), 3.7, 3.8, 0.42, 1.1, 9)
				box(_wall(), Vector3(0, level * 4.3 + 4.1, 0), Vector3(4.8, 0.44, 1.3))
			box("stone", Vector3(0, 4.2, -1.6), Vector3(5.4, 8.8, 0.4))
			if index % 3 == 0:
				ball("light:%s:3.0" % glow, Vector3(0, 2.4, -0.4), Vector3(0.3, 0.44, 0.3))
				halo(Vector3(0, 2.4, -0.2), glow, 3.2, 0.5)
		)
	rear(_wall(), 13.0, 8.6, _inside())


# --- Things along both sides -----------------------------------------------------

func _sides() -> void:
	var step := float(plan.get("step", 4.6))
	for side: float in [-1.0, 1.0]:
		var key := "left" if side < 0.0 else "right"
		var things := plan.get(key, plan.get("props", [])) as Array
		var inset := half - 1.0
		if str(plan.shell) in ["street", "canal"]:
			inset = half - 1.5
			if str(plan.shell) == "canal" and side > 0.0:
				continue
		elif str(plan.shell) == "arena":
			inset = 8.0
		elif str(plan.shell) == "yard":
			inset = half + 0.6
		elif str(plan.shell) == "vault" and _channel():
			continue
		var count := int((12.4 - end - 1.6) / step)
		for index in count:
			if things.is_empty():
				break
			var thing := str(things[(index + (0 if side < 0.0 else 1)) % things.size()])
			if thing != "":
				place(Vector3(side * inset, 0, 11.6 - index * step), -side * 90.0 + rng.randf_range(-4, 4), prop.bind(thing))
		var marks := plan.get("walls", []) as Array
		if marks.is_empty() or str(plan.shell) not in ["hall", "cavern"]:
			continue
		for index in count:
			var mark := str(marks[(index + (0 if side < 0.0 else 1)) % marks.size()])
			if mark != "":
				place(Vector3(side * (half - 0.03), 0, 10.7 - index * 4.6), -side * 90.0, _mark.bind(mark))


## Flat features hung on a wall; front toward +Z.
func _mark(kind: String) -> void:
	match kind:
		"window": window(Vector3(0, 2.7, 0), Vector2(1.5, 2.2), false, "timber")
		"lit": window(Vector3(0, 2.7, 0), Vector2(1.5, 2.2), true, "timber")
		"moonlit":
			box("light:#9fc4d8:1.0", Vector3(0, 3.0, 0.04), Vector3(1.6, 2.6, 0.05))
			for x: float in [-0.8, 0.0, 0.8]:
				box("timber", Vector3(x, 3.0, 0.09), Vector3(0.1, 2.7, 0.1))
			for y: float in [1.7, 3.0, 4.3]:
				box("timber", Vector3(0, y, 0.09), Vector3(1.8, 0.1, 0.1))
			shaft(Vector3(0, 3.6, 0.2), Vector3(0, 0.1, 3.6), 1.5, 2.8, "#a8cfe0", 0.13)
		"stained":
			for index in 5:
				box("light:%s:1.3" % ["#d8503c", "#4a7ad8", "#e0a83c", "#4aa86a", "#a050c0"][index], Vector3((index - 2) * 0.34, 3.1, 0.04), Vector3(0.3, 2.6 - absf(index - 2.0) * 0.4, 0.05))
			ring("ashlar", Vector3(0, 4.5, 0.08), 0.5, 0.1, Vector3(90, 0, 0), 18)
			shaft(Vector3(0, 3.4, 0.2), Vector3(0, 0.1, 3.4), 1.6, 2.6, "#e0a070", 0.12)
		"painting":
			box("timber", Vector3(0, 2.6, 0.03), Vector3(2.3, 1.42, 0.06))
			sheet("picture:%d" % rng.randi_range(0, 3), Vector3(-1.06, 3.2, 0.07), Vector3(1.06, 3.2, 0.07), Vector3(-1.06, 2.0, 0.07), Vector3(1.06, 2.0, 0.07), Vector3.ZERO, 0.0, 2, 2)
			for step in 2:
				var x := 1.10 + step * 0.07
				var y := 0.64 + step * 0.07
				tube("brass", [Vector3(-x, 2.6 - y, 0.1), Vector3(x, 2.6 - y, 0.1)], 0.045 - step * 0.012, -1.0, 1, 6)
				tube("brass", [Vector3(-x, 2.6 + y, 0.1), Vector3(x, 2.6 + y, 0.1)], 0.045 - step * 0.012, -1.0, 1, 6)
				for side: float in [-1.0, 1.0]:
					tube("brass", [Vector3(side * x, 2.6 - y, 0.1), Vector3(side * x, 2.6 + y, 0.1)], 0.045 - step * 0.012, -1.0, 1, 6)
			for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
				ball("brass", Vector3(corner.x * 1.14, 2.6 + corner.y * 0.68, 0.11), Vector3(0.2, 0.2, 0.09))
			lamp(Vector3(0, 3.8, 0.4), WARM, 0.0, 1.0, 0.08)
		"sconce":
			tube("brass", [Vector3(0, 2.3, 0.05), Vector3(0, 2.2, 0.3), Vector3(0, 2.5, 0.35)], 0.04)
			ball("light:%s:3.4" % glow, Vector3(0, 2.68, 0.35), Vector3(0.18, 0.28, 0.18))
			halo(Vector3(0, 2.7, 0.45), glow, 3.0, 0.5)
		"screen":
			box("iron", Vector3(0, 2.7, 0.08), Vector3(2.3, 1.5, 0.16))
			box("light:#3f8fa8:1.2", Vector3(0, 2.7, 0.18), Vector3(2.1, 1.3, 0.03))
			for index in 5:
				box("light:#bdf0ff:2.0", Vector3(-0.3 + rng.randf_range(-0.3, 0.3), 2.25 + index * 0.22, 0.2), Vector3(rng.randf_range(0.6, 1.4), 0.05, 0.02))
		"neon":
			for index in 3:
				box("light:%s:3.2" % ["#ff4a7a", "#4ae0ff", "#ffd24a"][index], Vector3(0, 2.4 + index * 0.4, 0.14), Vector3(1.9 - index * 0.4, 0.09, 0.06))
			ring("light:#ff4a7a:3.0", Vector3(0, 3.9, 0.14), 0.42, 0.045, Vector3(90, 0, 0), 20)
			halo(Vector3(0, 2.9, 0.5), "#ff6a9a", 4.4, 0.5)
		"poster":
			for index in 3:
				box(["cloth", "oilskin", "carpet"][index], Vector3(-0.75 + index * 0.75, 2.1 + rng.randf_range(-0.15, 0.15), 0.03), Vector3(0.62, 0.92, 0.03), Vector3(0, 0, rng.randf_range(-4, 4)))
		"pipes":
			for index in 3:
				pipe([Vector3(-2.2, 1.6 + index * 0.5, 0.2), Vector3(2.2, 1.6 + index * 0.5, 0.2)], 0.07 + index * 0.03, ["rust", "brass", "paint"][index])
			gauge(Vector3(0.4, 1.35, 0.3), 0.3)
		"vent":
			box("iron", Vector3(0, 3.4, 0.05), Vector3(1.6, 1.0, 0.12))
			for index in 6:
				box("plate", Vector3(0, 3.0 + index * 0.16, 0.12), Vector3(1.5, 0.05, 0.1), Vector3(35, 0, 0))
		"arch":
			arch("ashlar", Vector3(0, 0, 0.1), 2.6, 3.4, 0.3, 0.5, 11)
			box("stone", Vector3(0, 1.6, 0.0), Vector3(2.4, 3.2, 0.1))
			candles(Vector3(0, 0.9, 0.3), 4)
			box("ashlar", Vector3(0, 0.45, 0.3), Vector3(1.2, 0.9, 0.5))
		"vines":
			for index in 9:
				var x := -1.8 + index * 0.45
				var low := rng.randf_range(0.2, 2.6)
				tube("weed", [Vector3(x, 5.0, 0.12), Vector3(x + 0.2, (5.0 + low) * 0.5, 0.22), Vector3(x - 0.1, low, 0.12)], 0.06, 0.02, 3, 5)
				ball("weed", Vector3(x, rng.randf_range(low, 4.6), 0.2), Vector3(0.4, 0.5, 0.2))
		"web":
			for index in 6:
				tube("light:#c8b8ae:0.35", [Vector3(-1.6 + index * 0.6, 4.8, 0.05), Vector3(rng.randf_range(-1, 1), 2.4, 0.5), Vector3(rng.randf_range(-1.6, 1.6), 0.4, 0.1)], 0.025, 0.012, 4, 4)
		"meat":
			for index in 4:
				tentacle([Vector3(-1.6 + index, 5.0, 0.1), Vector3(-1.2 + index * 0.8, 3.0, 0.4), Vector3(-1.7 + index * 1.1, 0.4, 0.1)], 0.2)
			anemones(Vector3(0, 1.4, 0.3), "#ff8a5a", 4, 0.8)
		"flag":
			sheet(str(plan.get("cloth", "carpet")), Vector3(-0.8, 4.6, 0.1), Vector3(0.8, 4.6, 0.1), Vector3(-0.8, 1.9, 0.15), Vector3(0.8, 1.9, 0.15), Vector3(0, 0, 0.12), 0.08)
			tube("brass", [Vector3(-1.0, 4.62, 0.14), Vector3(1.0, 4.62, 0.14)], 0.04, -1.0, 1, 6)
		"door": door_way(Vector3(0, 0, 0.02), "wood")


## Free-standing furniture; front toward +Z, about 1 m deep.
func prop(kind: String) -> void:
	match kind:
		"crates": cargo(5)
		"barrels":
			for index in 3:
				place(Vector3(-0.9 + index * 0.85, 0, rng.randf_range(-0.3, 0.2)), 0, barrel.bind(["wood", "rust", "paint"][index]))
		"shelf": shelving(3.4, 3.0, ["paint_red", "cloth", "brass", "oilskin", "wood"])
		"stock": shelving(3.6, 2.6, ["paint_white", "paint", "glass", "paint_red"], "iron")
		"books": bookcase(3.2, 3.6)
		"table": dining_table()
		"grave": gravestone(rng.randi())
		"tree": dead_tree(rng.randf_range(5.0, 7.5))
		"lamp": street_lamp(2.2, glow)
		"tank": tank(str(plan.get("tank", "#58e0b0")))
		"bed":
			bed()
			post("iron", Vector3(1.0, 0, -0.3), 0.025, 1.9, -1.0, Vector3.ZERO, 6)
			ball("light:#d8f0e8:0.6", Vector3(1.0, 1.8, -0.2), Vector3(0.18, 0.3, 0.1))
		"curtain":
			tube("iron", [Vector3(-1.3, 2.5, 0.3), Vector3(1.3, 2.5, 0.3)], 0.025, -1.0, 1, 5)
			sheet("cloth", Vector3(-1.3, 2.5, 0.3), Vector3(0.7, 2.5, 0.3), Vector3(-1.3, 0.3, 0.3), Vector3(0.5, 0.3, 0.3), Vector3.ZERO, 0.12, 16, 4)
			bed()
		"desk":
			table(2.0, 0.9, "panel")
			box("paint_white", Vector3(-0.3, 1.12, -0.1), Vector3(0.62, 0.48, 0.4))
			box("light:#6fc4d8:1.4", Vector3(-0.3, 1.13, 0.11), Vector3(0.5, 0.36, 0.02))
			for index in 4:
				box("cloth", Vector3(0.55, 0.86 + index * 0.035, 0.05), Vector3(0.32, 0.03, 0.42), Vector3(0, rng.randf_range(-14, 14), 0))
			place(Vector3(0.1, 0, 0.85), 200, chair.bind("iron"))
		"server":
			for index in 3:
				var x := -1.1 + index * 1.1
				box("iron", Vector3(x, 1.25, 0), Vector3(1.0, 2.5, 0.9))
				for row in 9:
					box("light:%s:2.2" % ["#4affc0", "#4aa8ff", "#ff5a4a"][rng.randi() % 3], Vector3(x + rng.randf_range(-0.36, 0.36), 0.35 + row * 0.24, 0.47), Vector3(0.12, 0.03, 0.02))
					box("plate", Vector3(x, 0.28 + row * 0.24, 0.46), Vector3(0.9, 0.05, 0.03))
		"lockers":
			for index in 5:
				box("paint", Vector3(-1.2 + index * 0.6, 1.05, 0), Vector3(0.56, 2.1, 0.6), Vector3(0, 12 if index == 3 else 0, 0))
				for slot in 3:
					box("iron", Vector3(-1.2 + index * 0.6, 1.6 + slot * 0.1, 0.31), Vector3(0.32, 0.03, 0.03))
		"vending":
			for index in 2:
				var x := -0.65 + index * 1.3
				box(["paint_red", "oilskin"][index], Vector3(x, 1.0, 0), Vector3(1.15, 2.0, 0.85))
				box("light:%s:1.8" % ["#ffe0c0", "#c0e8ff"][index], Vector3(x - 0.12, 1.3, 0.44), Vector3(0.75, 1.0, 0.03))
				for can in 9:
					post(["paint_red", "brass", "oilskin"][can % 3], Vector3(x - 0.38 + can % 3 * 0.25, 0.95 + can / 3 * 0.32, 0.47), 0.055, 0.2, -1.0, Vector3.ZERO, 7)
			halo(Vector3(0, 1.4, 0.8), glow, 3.0, 0.35)
		"cage":
			for index in 15:
				post("iron", Vector3(-1.5 + index * 0.214, 0, 0.5), 0.028, 2.7, -1.0, Vector3.ZERO, 5)
			for y: float in [0.06, 1.4, 2.7]:
				box("iron", Vector3(0, y, 0.5), Vector3(3.1, 0.09, 0.09))
			box("iron", Vector3(0, 2.75, -0.1), Vector3(3.1, 0.1, 1.3))
			for index in 3:
				ball("bone", Vector3(rng.randf_range(-1, 1), 0.12, rng.randf_range(-0.3, 0.3)), Vector3(0.24, 0.24, 0.28))
		"pew":
			for index in 2:
				box("panel", Vector3(0, 0.5, index * 0.9 - 0.4), Vector3(2.6, 0.09, 0.5), Vector3(0, 90, 0))
				box("panel", Vector3(index * 0.9 - 0.7, 0.85, 0), Vector3(0.08, 0.9, 2.2))
				box("panel", Vector3(index * 0.9 - 0.4, 0.46, 0), Vector3(0.5, 0.08, 2.2))
		"statue":
			box("ashlar", Vector3(0, 0.12, 0), Vector3(1.35, 0.24, 1.35))
			box("ashlar", Vector3(0, 0.6, 0), Vector3(1.0, 0.8, 1.0))
			box("ashlar", Vector3(0, 1.05, 0), Vector3(1.2, 0.14, 1.2))
			# Robe falling in folds, bowed hood, joined hands, folded wings.
			lathe("sculpture", Vector3(0, 1.1, 0), [Vector2(0.44, 0), Vector2(0.38, 0.2), Vector2(0.30, 0.75), Vector2(0.23, 1.05), Vector2(0.31, 1.42), Vector2(0.26, 1.58), Vector2(0.10, 1.70)], Vector3.ZERO, 18, true)
			for index in 11:
				var way := Vector3(0, 0, 1).rotated(Vector3.UP, TAU * index / 11.0)
				tube("sculpture", [way * 0.22 + Vector3(0, 2.15, 0), way * 0.31 + Vector3(0, 1.75, 0), way * (0.42 + 0.04 * (index % 2)) + Vector3(0, 1.12, 0)], 0.03, 0.065, 5, 6)
			ball("sculpture", Vector3(0, 2.92, 0.06), Vector3(0.26, 0.34, 0.28))
			lathe("sculpture", Vector3(0, 2.72, -0.02), [Vector2(0.24, 0), Vector2(0.25, 0.2), Vector2(0.18, 0.4), Vector2(0.001, 0.5)], Vector3(14, 0, 0), 14, true)
			for side: float in [-1.0, 1.0]:
				tube("sculpture", [Vector3(side * 0.30, 2.5, 0), Vector3(side * 0.40, 2.12, 0.16), Vector3(side * 0.05, 2.18, 0.40)], 0.095, 0.05, 6, 9)
				for feather in 7:
					var spread := feather / 6.0
					tube("sculpture", [Vector3(side * 0.12, 2.55, -0.20), Vector3(side * (0.42 + spread * 0.22), 3.0 - spread * 0.35, -0.34), Vector3(side * (0.62 - spread * 0.12), 2.45 - spread * 0.95, -0.36)], 0.075, 0.03, 6, 6)
			ball("sculpture", Vector3(0, 2.2, 0.42), Vector3(0.14, 0.22, 0.12))
		"armor":
			box("panel", Vector3(0, 0.15, 0), Vector3(0.9, 0.3, 0.8))
			for side: float in [-1.0, 1.0]:
				post("plate", Vector3(side * 0.16, 0.3, 0), 0.11, 0.85, 0.13)
				tube("plate", [Vector3(side * 0.34, 1.75, 0), Vector3(side * 0.42, 1.35, 0.08), Vector3(side * 0.3, 1.1, 0.26)], 0.08)
				ball("brass", Vector3(side * 0.34, 1.78, 0), Vector3(0.28, 0.22, 0.28))
			lathe("plate", Vector3(0, 1.12, 0), [Vector2(0.24, 0), Vector2(0.32, 0.5), Vector2(0.14, 0.7)], Vector3.ZERO, 12, true)
			ball("plate", Vector3(0, 2.0, 0), Vector3(0.28, 0.36, 0.3))
			tube("wood", [Vector3(0.46, 0.3, 0.3), Vector3(0.46, 2.6, 0.3)], 0.03, -1.0, 1, 6)
			box("iron", Vector3(0.56, 2.35, 0.3), Vector3(0.34, 0.5, 0.04))
		"fireplace":
			box("ashlar", Vector3(0, 1.3, -0.3), Vector3(3.0, 2.6, 0.9))
			box("iron", Vector3(0, 0.8, 0.12), Vector3(1.6, 1.4, 0.2))
			for index in 5:
				lathe("light:#ff8a3a:3.4", Vector3(-0.5 + index * 0.25, 0.2, 0.26), [Vector2(0.12, 0), Vector2(0.1, 0.25), Vector2(0.001, rng.randf_range(0.5, 0.9))], Vector3.ZERO, 6)
			box("ashlar", Vector3(0, 2.0, 0.2), Vector3(3.4, 0.22, 0.7))
			halo(Vector3(0, 0.6, 0.5), "#ff7a30", 3.6, 0.6)
			light(Vector3(0, 1.0, 1.2), "#ff8038", 3.0, 7.0)
			candles(Vector3(0, 2.1, 0.3), 5)
		"piano":
			box("panel", Vector3(0, 0.75, 0), Vector3(1.8, 1.3, 0.7))
			box("bone", Vector3(0, 0.82, 0.42), Vector3(1.5, 0.05, 0.22))
			for index in 14:
				box("iron", Vector3(-0.68 + index * 0.104, 0.86, 0.37), Vector3(0.045, 0.04, 0.12))
			place(Vector3(0, 0, 1.0), 180, chair)
			candles(Vector3(0, 1.4, 0), 3)
		"car": _car(["paint_red", "paint_white", "oilskin", "paint", "rust"][rng.randi() % 5], false)
		"wreck": _car("rust", true)
		"stall":
			box("wood", Vector3(0, 0.5, 0), Vector3(3.0, 1.0, 1.0))
			for index in 12:
				ball(["paint_red", "coral", "weed", "brass"][index / 3], Vector3(-1.25 + index * 0.23, 1.08, rng.randf_range(-0.3, 0.35)), Vector3.ONE * rng.randf_range(0.2, 0.32))
			for x: float in [-1.45, 1.45]:
				post("timber", Vector3(x, 0, 0.5), 0.045, 2.3)
			sheet(["carpet", "oilskin", "cloth"][rng.randi() % 3], Vector3(-1.7, 2.9, -0.6), Vector3(1.7, 2.9, -0.6), Vector3(-1.7, 2.25, 0.8), Vector3(1.7, 2.25, 0.8), Vector3(0, -0.1, 0), 0.05)
		"bench":
			box("wood", Vector3(0, 0.48, 0), Vector3(2.0, 0.08, 0.5))
			box("wood", Vector3(0, 0.85, -0.24), Vector3(2.0, 0.4, 0.06), Vector3(-10, 0, 0))
			for x: float in [-0.8, 0.8]:
				box("iron", Vector3(x, 0.24, 0), Vector3(0.08, 0.48, 0.5))
		"trash":
			post("iron", Vector3(-0.5, 0, 0), 0.3, 0.9, 0.34)
			for index in 6:
				rock("oilskin" if index % 2 else "rock", Vector3(rng.randf_range(-0.2, 1.1), 0.2, rng.randf_range(-0.4, 0.4)), Vector3(0.6, 0.5, 0.6))
		"barricade":
			for index in 4:
				box("wood", Vector3(0, 0.4 + index * 0.42, 0.1), Vector3(2.8, 0.26, 0.09), Vector3(0, 0, rng.randf_range(-9, 9)))
			for x: float in [-1.0, 0.9]:
				box("timber", Vector3(x, 0.95, 0), Vector3(0.16, 1.9, 0.16), Vector3(6, 0, rng.randf_range(-5, 5)))
			ball("light:#ff9a3a:4.0", Vector3(1.0, 2.0, 0.1), Vector3.ONE * 0.2)
			halo(Vector3(1.0, 2.0, 0.2), "#ff9a3a", 2.4, 0.5)
		"sandbags":
			for row in 4:
				for index in 5 - row % 2:
					ball("cloth", Vector3(-1.2 + index * 0.6 + row % 2 * 0.3, 0.15 + row * 0.24, 0), Vector3(0.66, 0.3, 0.45))
		"firebarrel":
			post("rust", Vector3.ZERO, 0.34, 1.0)
			for index in 6:
				lathe("light:#ff8a3a:3.6", Vector3(rng.randf_range(-0.2, 0.2), 0.9, rng.randf_range(-0.2, 0.2)), [Vector2(0.12, 0), Vector2(0.09, 0.3), Vector2(0.001, rng.randf_range(0.5, 1.0))], Vector3.ZERO, 6)
			halo(Vector3(0, 1.4, 0.2), "#ff8a3a", 4.0, 0.6)
			light(Vector3(0, 1.7, 0.4), "#ff8438", 2.6, 7.0)
		"turnstile":
			for index in 3:
				box("plate", Vector3(-1.1 + index * 1.1, 0.5, 0), Vector3(0.3, 1.0, 1.1))
				tube("iron", [Vector3(-1.0 + index * 1.1, 0.9, 0), Vector3(-0.45 + index * 1.1, 0.7, 0)], 0.03, -1.0, 1, 5)
				box("light:#6aff9a:2.0", Vector3(-1.1 + index * 1.1, 1.02, 0.3), Vector3(0.14, 0.02, 0.14))
		"seats":
			for index in 4:
				box(str(plan.get("trim", "paint_red")), Vector3(-1.2 + index * 0.8, 0.46, 0), Vector3(0.62, 0.08, 0.6))
				box(str(plan.get("trim", "paint_red")), Vector3(-1.2 + index * 0.8, 0.86, -0.28), Vector3(0.6, 0.7, 0.08), Vector3(-8, 0, 0))
			box("iron", Vector3(0, 0.3, 0), Vector3(3.0, 0.1, 0.12))
		"column": column(Vector3.ZERO, tall, 0.36)
		"pillar":
			box("tile", Vector3(0, tall * 0.5, 0), Vector3(0.9, tall, 0.9))
			box("light:%s:1.4" % glow, Vector3(0, 2.4, 0.47), Vector3(0.7, 0.9, 0.03))
		"machine":
			box("plate", Vector3(0, 0.9, 0), Vector3(2.8, 1.8, 1.1))
			for index in 3:
				gauge(Vector3(-0.9 + index * 0.6, 1.45, 0.57), 0.3)
			pipe([Vector3(1.0, 1.8, 0), Vector3(1.0, 3.0, 0), Vector3(1.0, 3.0, -0.6)], 0.14)
			box("light:#ff6a3a:2.4", Vector3(0.9, 0.8, 0.57), Vector3(0.6, 0.5, 0.02))
			flywheel(Vector3(-0.9, 0.7, 0.62), 0, 0.42, 0.8)
		"vat":
			lathe("brass", Vector3.ZERO, [Vector2(1.0, 0), Vector2(1.1, 0.3), Vector2(1.1, 1.9), Vector2(0.95, 2.1)], Vector3.ZERO, 20)
			post("light:%s:1.4" % str(plan.get("tank", "#8aff7a")), Vector3(0, 1.98, 0), 0.95, 0.04, -1.0, Vector3.ZERO, 20)
			for y: float in [0.5, 1.5]:
				ring("iron", Vector3(0, y, 0), 1.1, 0.05)
			halo(Vector3(0, 2.3, 0.4), str(plan.get("tank", "#8aff7a")), 3.4, 0.45)
		"conveyor":
			box("iron", Vector3(0, 0.8, 0), Vector3(4.2, 0.14, 1.0))
			for index in 9:
				post("plate", Vector3(-2.0 + index * 0.5, 0.86, -0.5), 0.07, 1.0, -1.0, Vector3(90, 0, 0), 8)
			for index in 3:
				box(["paint_white", "wood", "coral"][index], Vector3(-1.3 + index * 1.3, 1.12, 0), Vector3(0.7, 0.42, 0.6))
			for x: float in [-1.8, 1.8]:
				box("iron", Vector3(x, 0.4, 0), Vector3(0.1, 0.8, 0.9))
		"carcass":
			for index in 2:
				var at := Vector3(-0.8 + index * 1.6, 3.9, 0)
				chain(at, at - Vector3(0, 0.8, 0), 0.0, 0.1)
				lathe("coral", at - Vector3(0, 2.7, 0), [Vector2(0.001, 0), Vector2(0.24, 0.2), Vector2(0.42, 0.9), Vector2(0.34, 1.5), Vector2(0.12, 1.9)], Vector3.ZERO, 10, true)
				for rib in 5:
					ring("bone", at - Vector3(0, 1.5 + rib * 0.17, 0), 0.4 - absf(rib - 2.0) * 0.03, 0.03, Vector3.ZERO, 12)
		"hay":
			for index in 4:
				box("rope", Vector3(-0.7 + index % 2 * 1.35, 0.4 + index / 2 * 0.78, rng.randf_range(-0.1, 0.1)), Vector3(1.25, 0.74, 0.8), Vector3(0, rng.randf_range(-8, 8), 0))
		"booth":
			for x: float in [-1.6, 1.6]:
				post("paint_white", Vector3(x, 0, 0.6), 0.06, 2.9)
			box("paint_red", Vector3(0, 0.5, 0.5), Vector3(3.3, 1.0, 0.3))
			for index in 8:
				sheet("carpet" if index % 2 else "cloth", Vector3(-1.8 + index * 0.45, 3.9, -0.5), Vector3(-1.35 + index * 0.45, 3.9, -0.5), Vector3(-1.8 + index * 0.45, 2.8, 0.9), Vector3(-1.35 + index * 0.45, 2.8, 0.9), Vector3.ZERO, 0.0, 2, 3)
				ball("light:%s:3.4" % ["#ffd24a", "#ff5a6a"][index % 2], Vector3(-1.6 + index * 0.45, 2.74, 0.94), Vector3.ONE * 0.11)
			for index in 5:
				ball(["coral", "oilskin", "brass", "weed", "paint_red"][index], Vector3(-1.2 + index * 0.6, 2.0, -0.3), Vector3(0.4, 0.5, 0.35))
			halo(Vector3(0, 2.5, 1.0), "#ffb85a", 4.0, 0.4)
		"popcorn":
			box("paint_red", Vector3(0, 0.7, 0), Vector3(1.3, 0.9, 0.8))
			box("light:#ffe6b0:1.2", Vector3(0, 1.55, 0), Vector3(1.1, 0.8, 0.7))
			sheet("carpet", Vector3(-0.8, 2.3, -0.5), Vector3(0.8, 2.3, -0.5), Vector3(-0.8, 2.05, 0.6), Vector3(0.8, 2.05, 0.6))
			for x: float in [-0.6, 0.6]:
				ring("brass", Vector3(x, 0.38, 0.45), 0.34, 0.04, Vector3(90, 0, 0), 16)
		"plant":
			for index in 7:
				var way := Vector3(0, 0, 1).rotated(Vector3.UP, index * 0.9)
				tube("weed", [Vector3.ZERO, way * 0.4 + Vector3(0, 1.5, 0), way * 1.0 + Vector3(0, 1.9, 0), way * 1.4 + Vector3(0, 1.2, 0)], 0.09, 0.02)
			tube("weed", [Vector3.ZERO, Vector3(0.2, 1.6, 0.1), Vector3(0, 2.7, 0.3)], 0.13, 0.07)
			# Corolla: two rows of petals opening toward the lane.
			for index in 13:
				var turn := TAU * index / 7.0 + (0.45 if index > 6 else 0.0)
				var open := 0.52 if index < 7 else 0.30
				var out := Vector3(sin(turn), cos(turn), 0)
				var side := Vector3(cos(turn), -sin(turn), 0)
				var middle := Vector3(0, 2.75, 0.34)
				sheet("coral", middle + out * 0.06 - side * 0.05, middle + out * 0.06 + side * 0.05, middle + out * open - side * 0.13 + Vector3(0, 0, 0.16), middle + out * open + side * 0.13 + Vector3(0, 0, 0.16), Vector3(0, 0, 0.12), 0.0, 4, 5)
			for index in 6:
				tube("weed", [Vector3(0, 2.75, 0.34), Vector3(rng.randf_range(-0.1, 0.1), 2.75 + rng.randf_range(-0.1, 0.1), 0.62)], 0.012, 0.006, 2, 5)
			ball("light:#ffd06a:1.5", Vector3(0, 2.75, 0.42), Vector3(0.13, 0.13, 0.1))
		"roots":
			for index in 6:
				var x := -1.8 + index * 0.7
				tube("timber", [Vector3(x, 4.8, -0.6), Vector3(x + 0.5, 2.4, 0.1), Vector3(x - 0.3, 0.9, 0.3), Vector3(x + rng.randf_range(-0.6, 0.6), -0.1, 0.7)], 0.15, 0.05, 9, 8)
				for fork in 2:
					var from := Vector3(x + 0.3 - fork * 0.4, 2.0 - fork * 0.9, 0.2)
					tube("timber", [from, from + Vector3(rng.randf_range(-0.7, 0.7), -0.7, 0.25), from + Vector3(rng.randf_range(-1.0, 1.0), -1.9 + fork * 0.8, 0.5)], 0.06, 0.012, 6, 6)
				rock("rock", Vector3(x, 0.05, 0.4), Vector3(0.9, 0.4, 0.7))
		"eggs":
			for index in 5:
				var at := Vector3(rng.randf_range(-1.3, 1.3), 0, rng.randf_range(-0.5, 0.4))
				var high := rng.randf_range(0.7, 1.5)
				lathe("flesh", at, [Vector2(0.45, 0), Vector2(0.42, high * 0.4), Vector2(0.28, high * 0.8), Vector2(0.001, high)], Vector3.ZERO, 10, true)
				ball("light:#ffb04a:1.4", at + Vector3(0, high * 0.45, 0.26), Vector3(0.3, high * 0.4, 0.36))
		"rubble":
			for index in 7:
				rock(_wall() if _wall() != "plaster" else "stone", Vector3(rng.randf_range(-1.6, 1.6), rng.randf_range(0.1, 0.5), rng.randf_range(-0.7, 0.4)), Vector3.ONE * rng.randf_range(0.5, 1.2))
			tube("rust", [Vector3(-0.6, 0, 0), Vector3(-0.3, 1.3, 0.1), Vector3(0.3, 1.7, 0.2)], 0.035, -1.0, 3, 5)
		"generator":
			box("paint", Vector3(0, 0.75, 0), Vector3(2.4, 1.3, 1.1))
			for index in 7:
				box("iron", Vector3(-0.9 + index * 0.24, 0.8, 0.57), Vector3(0.09, 0.9, 0.05))
			post("rust", Vector3(0.9, 1.4, 0), 0.1, 1.1)
			ball("light:#6aff9a:3.0", Vector3(0.85, 1.1, 0.58), Vector3.ONE * 0.12)
			tube("iron", [Vector3(-1.2, 0.4, 0.3), Vector3(-1.7, 0.05, 0.6), Vector3(-2.4, 0.04, 0.3)], 0.05)
		"console":
			box("plate", Vector3(0, 0.5, 0), Vector3(2.8, 1.0, 0.9))
			box("paint", Vector3(0, 1.08, 0.05), Vector3(2.8, 0.1, 1.0), Vector3(18, 0, 0))
			for index in 14:
				box("light:%s:2.4" % ["#ff5a4a", "#4affa0", "#ffd24a", "#4ac8ff"][index % 4], Vector3(-1.2 + index % 7 * 0.4, 1.17 - index / 7 * 0.09, 0.02 + index / 7 * 0.28), Vector3(0.12, 0.05, 0.1), Vector3(18, 0, 0))
			for index in 2:
				box("light:#3f9fb8:1.4", Vector3(-0.7 + index * 1.4, 1.75, -0.3), Vector3(1.2, 0.8, 0.05), Vector3(-6, 0, 0))
				box("iron", Vector3(-0.7 + index * 1.4, 1.75, -0.36), Vector3(1.34, 0.94, 0.1), Vector3(-6, 0, 0))
		"coffin":
			box("panel", Vector3(0, 0.45, 0), Vector3(2.3, 0.7, 0.8))
			box("panel", Vector3(0.2, 0.86, 0.14), Vector3(2.3, 0.12, 0.85), Vector3(0, 9, 5))
			box("ashlar", Vector3(0, 0.06, 0), Vector3(2.7, 0.14, 1.2))
			box("brass", Vector3(0.2, 0.94, 0.14), Vector3(0.9, 0.03, 0.08), Vector3(0, 9, 5))
		"boxes":
			for index in 6:
				box("rope", Vector3(-0.9 + index % 3 * 0.8, 0.32 + index / 3 * 0.62, rng.randf_range(-0.15, 0.15)), Vector3(0.7, 0.6, 0.6), Vector3(0, rng.randf_range(-12, 12), 0))
		"bar":
			box("panel", Vector3(0, 0.55, 0.2), Vector3(4.2, 1.1, 0.6))
			box("wood", Vector3(0, 1.13, 0.25), Vector3(4.4, 0.08, 0.8))
			for index in 4:
				post("iron", Vector3(-1.5 + index, 0, 0.95), 0.04, 0.7)
				post("carpet", Vector3(-1.5 + index, 0.7, 0.95), 0.2, 0.1)
			for index in 16:
				post(["glass", "brass", "weed", "coral"][index % 4], Vector3(-1.8 + index * 0.24, 1.5 + index % 2 * 0.62, -0.6), 0.055, 0.4, 0.025, Vector3.ZERO, 7)
			for y: float in [1.48, 2.1]:
				box("light:%s:1.0" % str(plan.get("glow2", glow)), Vector3(0, y - 0.03, -0.62), Vector3(4.0, 0.05, 0.3))
		"fountain":
			lathe("ashlar", Vector3.ZERO, [Vector2(1.2, 0), Vector2(1.2, 0.6), Vector2(1.0, 0.6), Vector2(1.0, 0.35), Vector2(0.001, 0.35)], Vector3.ZERO, 20)
			lathe("stone", Vector3(0, 0.3, 0), [Vector2(0.26, 0), Vector2(0.14, 1.0), Vector2(0.6, 1.3), Vector2(0.56, 1.4), Vector2(0.1, 1.36), Vector2(0.1, 2.0), Vector2(0.001, 2.3)], Vector3.ZERO, 14)
		_: push_error("Unknown prop: " + kind)


func _car(paint: String, burnt: bool) -> void:
	# Rounded shell: cross-sections from the rear bumper to the bonnet.
	var rings: Array = []
	for rib: Array in [[-2.1, 0.5, 0.80, 0.70], [-2.0, 0.36, 0.95, 0.80], [-1.5, 0.30, 1.0, 0.84], [0.9, 0.30, 0.98, 0.84], [1.7, 0.32, 0.88, 0.80], [2.05, 0.38, 0.80, 0.74], [2.15, 0.5, 0.68, 0.64]]:
		var row := PackedVector3Array()
		for k in 17:
			var way := Vector2.from_angle(TAU * k / 16.0)
			# Squared circle: flat flanks, soft shoulders.
			way = way.sign() * Vector2(pow(absf(way.x), 0.42), pow(absf(way.y), 0.42))
			row.append(Vector3(rib[0], lerpf(rib[1], rib[2], way.y * 0.5 + 0.5), way.x * rib[3]))
		rings.append(row)
	_emit(paint, _loft_shape(rings, false, true), Transform3D.IDENTITY)
	lathe("glass", Vector3(-0.35, 0.92, 0), [Vector2(1.42, 0), Vector2(0.98, 0.52), Vector2(0.001, 0.55)], Vector3(0, 45, 0), 4)
	box(paint, Vector3(-0.35, 1.46, 0), Vector3(1.5, 0.07, 1.42))
	for side: float in [-1.0, 1.0]:
		for post_x: float in [-0.42, 0.55, 0.0]:
			tube(paint, [Vector3(-0.35 + post_x * 2.3, 0.94, side * 0.86), Vector3(-0.35 + post_x * 1.5, 1.46, side * 0.70)], 0.045, 0.035, 2, 6)
		box("iron", Vector3(0, 0.58, side * 0.85), Vector3(3.2, 0.05, 0.03))
		ball(paint, Vector3(0.62, 1.04, side * 0.98), Vector3(0.12, 0.14, 0.2))
		box("brass", Vector3(-0.3, 0.78, side * 0.86), Vector3(0.2, 0.035, 0.04))
		for x: float in [-1.3, 1.3]:
			ball("iron", Vector3(x, 0.42, side * 0.72), Vector3(0.86, 0.78, 0.3))
			post("iron", Vector3(x, 0.34, side * 0.8 - 0.1), 0.33, 0.2, -1.0, Vector3(90, 0, 0), 18)
			ring("paint", Vector3(x, 0.34, side * 0.91), 0.18, 0.03, Vector3(90, 0, 0), 14)
			for spoke in 5:
				var out := Vector2.from_angle(TAU * spoke / 5.0) * 0.18
				tube("paint", [Vector3(x, 0.34, side * 0.92), Vector3(x + out.x, 0.34 + out.y, side * 0.91)], 0.022, -1.0, 1, 5)
		ball("light:#ffe2b0:2.6" if not burnt else "glass", Vector3(2.08, 0.66, side * 0.5), Vector3(0.12, 0.16, 0.28))
		ball("light:#ff3a2a:2.0" if not burnt else "glass", Vector3(-2.06, 0.72, side * 0.52), Vector3(0.08, 0.12, 0.28))
	box("iron", Vector3(2.13, 0.60, 0), Vector3(0.05, 0.16, 0.6))
	for bumper: float in [-2.14, 2.16]:
		tube("paint", [Vector3(bumper, 0.42, -0.72), Vector3(bumper * 1.03, 0.42, 0), Vector3(bumper, 0.42, 0.72)], 0.05, -1.0, 6, 7)
	if burnt:
		for index in 5:
			lathe("light:#ff8a3a:3.2", Vector3(1.0 + rng.randf_range(-0.5, 0.5), 0.9, rng.randf_range(-0.4, 0.4)), [Vector2(0.16, 0), Vector2(0.12, 0.35), Vector2(0.001, rng.randf_range(0.6, 1.3))], Vector3.ZERO, 6)
		halo(Vector3(1.0, 1.4, 0.4), "#ff8a3a", 5.0, 0.6)
		light(Vector3(1.0, 1.9, 1.2), "#ff8438", 3.0, 8.0)


# --- Overhead ---------------------------------------------------------------------

func _over_lamps() -> void:
	for index in 4:
		hanging_lamp(Vector3([-1.7, 1.7][index % 2], tall, 9.0 - index * 7.6), minf(1.6, tall - 3.6), glow, 1.6 if index % 2 else 0.0, 8.0)


func _over_chandeliers() -> void:
	for index in 3:
		chandelier(Vector3(0, tall, 8.0 - index * 10.0), 1.05, 2.4)


func _over_strips() -> void:
	for index in 7:
		var z := 12.0 - index * 4.6
		if z > end + 1.0:
			_strip_light(Vector3([-1.5, 1.5][index % 2], tall - 0.2, z), 2.4, glow)


func _over_pipes() -> void:
	for index in 5:
		var x := -half + 1.2 + index * (half * 2.0 - 2.4) / 4.0
		pipe([Vector3(x, tall - 0.45, 15), Vector3(x, tall - 0.45, end + 0.4)], [0.16, 0.09, 0.22, 0.08, 0.14][index], ["rust", "brass", "paint", "rust", "iron"][index])
	_over_strips()


func _over_cables() -> void:
	for index in 7:
		var z := 12.0 - index * 5.0
		tube("iron", [Vector3(-half, 6.2, z), Vector3(0, 5.0, z - 0.6), Vector3(half, 6.4, z - 1.2)], 0.03, -1.0, 6, 5)
		if index % 2 == 0:
			for bulb in 5:
				ball("light:%s:3.2" % glow, Vector3(-half * 0.7 + bulb * half * 0.35, 5.35 + absf(bulb - 2.0) * 0.2, z - 0.6), Vector3(0.13, 0.2, 0.13))


func _over_laundry() -> void:
	for index in 5:
		var z := 11.0 - index * 6.4
		tube("rope", [Vector3(-half, 6.0, z), Vector3(0, 5.3, z), Vector3(half, 6.2, z)], 0.02, -1.0, 6, 4)
		for item in 5:
			var x := -3.2 + item * 1.5
			sheet(["cloth", "carpet", "oilskin"][(item + index) % 3], Vector3(x, 5.5, z), Vector3(x + 0.9, 5.45, z), Vector3(x + 0.05, 4.3, z + 0.1), Vector3(x + 0.85, 4.35, z + 0.1), Vector3.ZERO, 0.06, 5, 4)


func _over_flags() -> void:
	for index in 7:
		var z := 12.0 - index * 5.0
		tube("rope", [Vector3(-half - 0.5, 6.0, z), Vector3(0, 5.0, z), Vector3(half + 0.5, 6.0, z)], 0.02, -1.0, 6, 4)
		for item in 13:
			var t := (item - 6) / 6.0
			box(["carpet", "oilskin", "brass", "cloth"][item % 4], Vector3(t * half, 4.85 + t * t, z), Vector3(0.34, 0.34, 0.02), Vector3(0, 0, 45))


func _over_webs() -> void:
	for index in 14:
		var z := 12.0 - index * 2.2
		if z > end + 1.0:
			tube("light:#c8b8ae:0.35", [Vector3(-half, tall - rng.randf_range(0.2, 2.0), z), Vector3(rng.randf_range(-2, 2), tall - rng.randf_range(0.5, 1.4), z), Vector3(half, tall - rng.randf_range(0.2, 2.0), z + rng.randf_range(-2, 2))], 0.03, 0.02, 5, 4)
	_over_lamps()


func _over_vines() -> void:
	for index in 16:
		var at := Vector3(rng.randf_range(-half + 1, half - 1), tall, 12.0 - index * 2.0)
		if at.z > end + 1.0:
			tube("weed", [at, at + Vector3(0.2, -0.7, 0.1), at + Vector3(-0.1, -rng.randf_range(0.9, 2.0), 0)], 0.06, 0.02, 3, 5)
			ball("weed", at - Vector3(0, 0.4, 0), Vector3(0.9, 0.5, 0.9))
	_over_lamps()


# --- Landmarks, at the end of the lane; doors stay clear below 3.4 m -----------------

func _hero_clock() -> void:
	box("ashlar", Vector3(0, 11.0, -10.5), Vector3(5.4, 22, 5.4))
	_round_window(Vector3(0, 17.0, -7.7), 2.0, "#ffe6ae", 2.2)
	for turn: float in [-24.0, 80.0]:
		box("iron", Vector3(0, 17.0, -7.4) + Vector3(-sin(deg_to_rad(turn)), cos(deg_to_rad(turn)), 0) * 0.7, Vector3(0.14, 1.5, 0.06), Vector3(0, 0, turn))
	lathe("slate", Vector3(0, 22.0, -10.5), [Vector2(4.4, 0), Vector2(3.0, 2.0), Vector2(0.001, 9.0)], Vector3(0, 45, 0), 4)
	for x: float in [-1.4, 1.4]:
		box("light:#ffb45e:1.4", Vector3(x, 11.5, -7.75), Vector3(0.7, 2.4, 0.1))


func _hero_cathedral() -> void:
	box("ashlar", Vector3(0, 9.0, -9.0), Vector3(13.0, 18.0, 6.0))
	_round_window(Vector3(0, 11.0, -5.9), 2.4, "#ff9a6a", 1.8)
	for side: float in [-1.0, 1.0]:
		box("stone", Vector3(side * 6.8, 13.0, -8.6), Vector3(3.8, 26.0, 4.4))
		lathe("slate", Vector3(side * 6.8, 26.0, -8.6), [Vector2(3.0, 0), Vector2(0.001, 9.0)], Vector3(0, 45, 0), 4)
		box("light:#ffb45e:1.2", Vector3(side * 6.8, 19.0, -6.3), Vector3(0.9, 3.4, 0.1))
	lathe("slate", Vector3(0, 18.0, -9.0), [Vector2(8.6, 0), Vector2(0.001, 5.0)], Vector3(0, 45, 0), 4)


func _hero_tower() -> void:
	# Glass headquarters, lit from inside.
	box("glass", Vector3(0, 24, -24), Vector3(16, 48, 12))
	for level in 15:
		box("plate", Vector3(0, 2 + level * 3.2, -17.9), Vector3(16.3, 0.3, 0.4))
		for column in 9:
			if rng.randf() < 0.55:
				box("light:%s:1.5" % ["#ffd49a", "#bfe4ff"][rng.randi() % 2], Vector3(-7.1 + column * 1.78, 3.6 + level * 3.2, -17.95), Vector3(1.4, 2.2, 0.06))
	tube("iron", [Vector3(0, 48, -24), Vector3(0, 60, -24)], 0.3, 0.08, 1, 6)
	ball("light:#ff3a2a:5.0", Vector3(0, 60, -24), Vector3.ONE * 0.8)
	halo(Vector3(0, 60, -23), "#ff3a2a", 8.0, 0.7)


func _hero_rose() -> void:
	_round_window(Vector3(0, tall - 1.35, 0.4), 1.15, glow, 1.9)
	shaft(Vector3(0, tall - 1.3, 0.8), Vector3(0, 0.1, 11.0), 1.8, 5.0, glow, 0.16)


func _hero_screen() -> void:
	box("iron", Vector3(0, tall - 1.3, 0.35), Vector3(5.4, 2.0, 0.2))
	box("light:#2f7a94:1.2", Vector3(0, tall - 1.3, 0.47), Vector3(5.1, 1.75, 0.04))
	for index in 9:
		box("light:#bff4ff:2.4", Vector3(-2.2 + index * 0.55, tall - 1.9 + rng.randf_range(0.1, 1.0), 0.5), Vector3(0.4, 0.06, 0.02))
	halo(Vector3(0, tall - 1.3, 0.9), "#5fc8e0", 8.0, 0.4)


func _hero_fan() -> void:
	_ray_window(Vector3(0, tall - 1.35, 0.3), 1.2, glow)
	ring("rust", Vector3(0, tall - 1.35, 0.35), 1.25, 0.16, Vector3(90, 0, 0), 28)
	post("light:%s:1.2" % glow, Vector3(0, tall - 1.35, 0.22), 1.2, 0.04, -1.0, Vector3(90, 0, 0), 24)
	moving(Vector3(0, tall - 1.35, 0.42), 0, "spin", 1.6, Vector3(0, 0, 1), func() -> void:
		for blade in 5:
			box("iron", Vector3(0, 0.56, 0).rotated(Vector3(0, 0, 1), TAU * blade / 5.0), Vector3(0.42, 1.1, 0.06), Vector3(0, 0, 72.0 * blade))
	)
	shaft(Vector3(0, tall - 1.3, 0.8), Vector3(0, 0.2, 10.0), 2.0, 4.6, glow, 0.2)


func _hero_organ() -> void:
	for index in 17:
		var x := (index - 8) * 0.34
		if absf(x) < 1.5 and not _door_offsets().is_empty():
			post("brass", Vector3(x, 3.6, 0.45), 0.13, tall - 3.9 + absf(x) * 0.1, -1.0, Vector3.ZERO, 10)
		else:
			post("brass", Vector3(x * 1.1, 1.6, 0.5), 0.15, tall - 2.2 - absf(x) * 0.2, -1.0, Vector3.ZERO, 10)
	box("panel", Vector3(0, 3.55, 0.5), Vector3(6.4, 0.24, 0.7))


func _hero_wheel() -> void:
	# Ferris wheel, turning, all bulbs on.
	for x: float in [-3.6, 3.6]:
		girder(Vector3(x, 0, -14), Vector3(0, 11, -14), 0.5, "paint_white")
	moving(Vector3(0, 11, -13.4), 0, "spin", 0.16, Vector3(0, 0, 1), func() -> void:
		ring("paint_red", Vector3.ZERO, 8.6, 0.14, Vector3(90, 0, 0), 36)
		ring("paint_white", Vector3.ZERO, 5.2, 0.1, Vector3(90, 0, 0), 30)
		for index in 12:
			var way := Vector3(0, 8.6, 0).rotated(Vector3(0, 0, 1), TAU * index / 12.0)
			tube("iron", [Vector3.ZERO, way], 0.07, -1.0, 1, 5)
			box(["paint_red", "oilskin", "brass"][index % 3], way, Vector3(1.4, 1.2, 1.1))
			for bulb in 5:
				ball("light:%s:9.0" % ["#ffd24a", "#ff5a7a", "#5ae0ff"][index % 3], way * (0.25 + bulb * 0.17), Vector3.ONE * 0.4)
	)
	halo(Vector3(0, 11, -12.6), "#ffb06a", 24.0, 0.35)


func _hero_carousel() -> void:
	moving(Vector3(0, 0, -12.5), 0, "spin", 0.3, Vector3.UP, func() -> void:
		post("paint_red", Vector3.ZERO, 5.2, 0.4, -1.0, Vector3.ZERO, 30)
		post("brass", Vector3.ZERO, 0.8, 4.6, -1.0, Vector3.ZERO, 14)
		for index in 10:
			var way := Vector3(0, 0, 4.2).rotated(Vector3.UP, TAU * index / 10.0)
			post("brass", way, 0.05, 4.4, -1.0, Vector3.ZERO, 6)
			ball(["paint_white", "bone", "coral"][index % 3], way + Vector3(0, 1.5, 0), Vector3(0.7, 0.6, 1.3), Vector3(0, 36.0 * index + 90.0, 0))
			ball("light:#ffd24a:9.0", way * 1.2 + Vector3(0, 4.9, 0), Vector3.ONE * 0.45)
	)
	lathe("light:#a8382c:0.7", Vector3(0, 4.8, -12.5), [Vector2(6.4, 0), Vector2(0.5, 4.4), Vector2(0.001, 5.6)], Vector3.ZERO, 20)
	halo(Vector3(0, 4.0, -7.5), "#ffc46a", 13.0, 0.4)


func _hero_tent() -> void:
	for index in 24:
		var angle := TAU * index / 24.0
		var next := TAU * (index + 1) / 24.0
		var a := Vector3(sin(angle), 0, cos(angle)) * 9.0
		var b := Vector3(sin(next), 0, cos(next)) * 9.0
		var top := Vector3(0, 13.0, 0)
		sheet("carpet" if index % 2 else "cloth", top, top + (b - a) * 0.02, a + Vector3(0, 5.6, 0), b + Vector3(0, 5.6, 0), Vector3(0, -0.7, 0), 0.0, 2, 6)
	post("brass", Vector3(0, 12.6, 0), 0.12, 2.0)
	halo(Vector3(0, 6.0, 9.4), "#ffb45a", 12.0, 0.35)


func _hero_train() -> void:
	box("plate", Vector3(0, 5.0, 0.3), Vector3(7.0, 1.0, 0.3))
	box("light:%s:2.0" % glow, Vector3(0, 5.0, 0.48), Vector3(5.6, 0.5, 0.04))
	for x: float in [-half + 1.6, half - 1.6]:
		box("light:#ff4a3a:4.0", Vector3(x, 3.8, 0.4), Vector3(0.24, 0.24, 0.1))
		halo(Vector3(x, 3.8, 0.7), "#ff4a3a", 2.4, 0.6)


func _hero_core() -> void:
	# Containment column behind the arena.
	post("glass", Vector3(0, 0.6, 2.2), 1.7, tall - 1.0, -1.0, Vector3.ZERO, 24)
	post("light:%s:2.6" % glow, Vector3(0, 0.6, 2.2), 0.7, tall - 1.0, -1.0, Vector3.ZERO, 16)
	for index in 5:
		ring("iron", Vector3(0, 0.6 + index * (tall - 1.0) / 4.0, 2.2), 1.8, 0.14)
	halo(Vector3(0, tall * 0.5, 4.2), glow, 13.0, 0.55)
	light(Vector3(0, 3.0, 4.6), glow, 4.5, 12.0)
	for side: float in [-1.0, 1.0]:
		for index in 3:
			pipe([Vector3(side * 1.8, 1.2 + index, 2.2), Vector3(side * 4.0, 1.6 + index, 1.4), Vector3(side * (half - 0.4), 2.2 + index, 0.8)], 0.16)


func _hero_vault() -> void:
	# Around a single door, above two of them.
	var wide := minf(tall * 0.5, 3.4) - 0.2 if _door_offsets().size() < 2 else 1.0
	var middle := Vector3(0, tall * 0.5 if wide > 1.0 else tall - 1.5, 0.4)
	ring("plate", middle, wide, 0.12 * wide, Vector3(90, 0, 0), 32)
	for index in 14:
		ball("brass", middle + Vector3(0, wide, 0.3).rotated(Vector3(0, 0, 1), TAU * index / 14.0), Vector3.ONE * 0.08 * wide)
	box("light:#ff5a3a:3.4", Vector3(0, tall - 0.5, 0.5), Vector3(1.8, 0.16, 0.1))
	halo(Vector3(0, tall - 0.5, 0.9), "#ff5a3a", 5.0, 0.5)


func _hero_stage() -> void:
	for side: float in [-1.0, 1.0]:
		sheet("carpet", Vector3(side * (half - 0.2), tall, 1.6), Vector3(side * 2.0, tall, 1.6), Vector3(side * (half - 0.2), 0.1, 1.7), Vector3(side * 3.0, 0.1, 1.7), Vector3.ZERO, 0.16, 20, 8)
		shaft(Vector3(side * 4.4, tall - 0.4, 8.0), Vector3(side * 0.6, 0.1, 2.6), 0.4, 2.8, str(plan.get("glow2", glow)), 0.3)
	sheet("carpet", Vector3(-half, tall, 1.75), Vector3(half, tall, 1.75), Vector3(-half, tall - 1.1, 1.8), Vector3(half, tall - 1.1, 1.8), Vector3.ZERO, 0.14, 26, 3)
	for index in 15:
		ball("light:#ffd98a:3.6", Vector3((index - 7) * half / 7.6, tall - 1.15, 1.95), Vector3.ONE * 0.14)


func _hero_tree() -> void:
	# A tree grown through the ceiling.
	tube("timber", [Vector3(0, -0.5, 1.4), Vector3(0.4, 2.6, 1.6), Vector3(-0.3, tall, 1.0)], 1.5, 0.8, 5, 12)
	for index in 11:
		var way := Vector3(0, 0, 1).rotated(Vector3.UP, index * TAU / 11.0)
		tube("timber", [Vector3(0, 1.4, 1.5), Vector3(0, 0.6, 1.5) + way * 1.8, Vector3(0, -0.1, 1.5) + way * 3.6], 0.36, 0.08)
		tube("weed", [Vector3(0, tall - 1.6, 1.4), Vector3(0, tall - 0.5, 1.4) + way * 2.4, Vector3(0, tall - 1.8, 1.4) + way * 4.2], 0.16, 0.03)
	for index in 7:
		ball("light:#ffd06a:2.2", Vector3((index - 3) * 1.1, tall - 1.7 - absf(index - 3.0) * 0.24, 2.6), Vector3(0.34, 0.5, 0.34))
	halo(Vector3(0, tall - 1.8, 3.2), "#ffd06a", 9.0, 0.4)


func _hero_mansion() -> void:
	place(Vector3(0, 0, -12), 0, house.bind(20.0, 12.0, "stone", 0.5, "timber"))
	for side: float in [-1.0, 1.0]:
		place(Vector3(side * 12.5, 0, -10), 0, func() -> void:
			post("stone", Vector3(0, 0, -3), 3.2, 15.0, -1.0, Vector3.ZERO, 14)
			lathe("slate", Vector3(0, 15.0, -3), [Vector2(3.9, 0), Vector2(0.001, 7.0)], Vector3.ZERO, 14)
			for level in 3:
				box("light:#ffb45e:1.6", Vector3(0, 4.0 + level * 4.0, 0.22), Vector3(0.7, 1.8, 0.1))
		)


func _hero_heart() -> void:
	tentacle([Vector3(-half, tall, 1), Vector3(-3.0, tall - 1.6, 2.2), Vector3(-1.4, tall * 0.5, 2.0)], 0.5)
	tentacle([Vector3(half, tall, 1), Vector3(3.0, tall - 1.6, 2.2), Vector3(1.4, tall * 0.5, 2.0)], 0.5)
	moving(Vector3(0, tall - 1.9, 1.6), 0, "pulse", 1.4, Vector3.ONE, func() -> void:
		ball("flesh", Vector3.ZERO, Vector3(2.8, 2.6, 1.8))
		ball("light:#ff7a4a:2.4", Vector3(0, 0, 0.6), Vector3(1.1, 1.3, 0.9))
	)
	halo(Vector3(0, tall - 1.9, 3.0), "#ff7a4a", 9.0, 0.6)
	light(Vector3(0, tall - 2.2, 4.0), "#ff7038", 4.6, 11.0)


func _hero_helipad() -> void:
	post("paint", Vector3(0, 0.0, 9.0), 5.4, 0.06, -1.0, Vector3.ZERO, 36)
	ring("light:#ffd24a:1.4", Vector3(0, 0.07, 9.0), 4.7, 0.09, Vector3.ZERO, 36)
	for x: float in [-1.1, 1.1]:
		box("paint_white", Vector3(x, 0.08, 9.0), Vector3(0.4, 0.03, 3.4))
	box("paint_white", Vector3(0, 0.08, 9.0), Vector3(2.0, 0.03, 0.4))
	for index in 10:
		var way := Vector3(0, 0.14, 5.3).rotated(Vector3.UP, TAU * index / 10.0)
		ball("light:#ff5a3a:4.0", way + Vector3(0, 0, 9.0), Vector3.ONE * 0.2)


func _hero_gate() -> void:
	# Wrought iron arch over the way in.
	for side: float in [-1.0, 1.0]:
		box("ashlar", Vector3(side * 5.2, 2.6, 4.0), Vector3(1.2, 5.2, 1.2))
		ball("ashlar", Vector3(side * 5.2, 5.7, 4.0), Vector3.ONE * 1.2)
		for bar in 7:
			post("iron", Vector3(side * (4.5 - bar * 0.26), 0, 4.0 + bar * 0.24), 0.03, 4.2 + sin(bar * 0.5) * 0.5, 0.01, Vector3.ZERO, 5)
	tube("iron", [Vector3(-5.0, 5.0, 4.0), Vector3(-2.4, 6.6, 4.0), Vector3(0, 7.2, 4.0), Vector3(2.4, 6.6, 4.0), Vector3(5.0, 5.0, 4.0)], 0.09)
	lamp(Vector3(0, 6.6, 4.1), glow, 2.4, 9.0, 0.24)


func _hero_billboard() -> void:
	for x: float in [-4.0, 4.0]:
		post("iron", Vector3(x, 0, -2.4), 0.22, 9.0)
	box("iron", Vector3(0, 10.0, -2.4), Vector3(12.0, 4.6, 0.4))
	box("light:%s:0.9" % str(plan.get("glow2", "#d85a3a")), Vector3(0, 10.0, -2.15), Vector3(11.4, 4.0, 0.06))
	for index in 5:
		box("light:#fff0c8:2.6", Vector3(0, 8.8 + index * 0.6, -2.08), Vector3(8.4 - index % 2 * 3.0, 0.22, 0.04))
	for index in 12:
		ball("light:#ffd24a:4.0", Vector3(-5.8 + index * 1.05, 12.5, -2.0), Vector3.ONE * 0.24)
	halo(Vector3(0, 10.0, -1.4), "#ffb06a", 16.0, 0.35)


# --- More things that come at the player ---------------------------------------------

func menace(kind: String) -> void:
	match kind:
		"car":
			place(Vector3(0, -0.7, 0), -90, _car.bind("paint_red", true))
			for index in 6:
				rock("stone", Vector3(rng.randf_range(-1.8, 1.8), rng.randf_range(0.2, 1.6), -2.4), Vector3.ONE * rng.randf_range(0.5, 0.9))
		"barrels":
			for index in 5:
				var at := Vector3([-1.7, 0.1, 1.8, -0.8, 0.9][index], [0.0, 0.0, 0.0, 1.05, 1.05][index], 0)
				post("rust" if index % 2 else "paint_red", at + Vector3(-0.75, 0, 0), 0.52, 1.5, -1.0, Vector3(0, 0, -90), 16)
				ring("iron", at + Vector3(-0.3, 0, 0), 0.53, 0.04, Vector3(0, 0, 90), 16)
				ring("iron", at + Vector3(0.3, 0, 0), 0.53, 0.04, Vector3(0, 0, 90), 16)
				ball("light:#ff8a3a:3.4", at + Vector3(0, 0.4, 0.4), Vector3(0.3, 0.6, 0.3))
			halo(Vector3(0, 0.6, 0.8), "#ff8a3a", 6.0, 0.6)
		"boat":
			place(Vector3(0, -0.6, 0), 90, _gondola, 1.5)
			box("timber", Vector3(0, 0.8, 0.6), Vector3(2.6, 1.0, 2.0))
			box("light:#ffb45e:1.6", Vector3(0, 0.9, 1.62), Vector3(1.4, 0.4, 0.04))
			for index in 4:
				tentacle([Vector3((index - 1.5) * 0.9, -1.8, -0.6), Vector3((index - 1.5) * 1.3, 0.4, 0.6), Vector3((index - 1.5) * 1.0, 1.5, 1.2)], 0.26)
		"blade":
			lathe("plate", Vector3(0, 0, 0), [Vector2(1.7, -0.05), Vector2(1.75, 0.0), Vector2(1.7, 0.05), Vector2(0.001, 0.12)], Vector3(90, 0, 0), 30)
			for index in 18:
				box("iron", Vector3(0, 1.72, 0).rotated(Vector3(0, 0, 1), TAU * index / 18.0), Vector3(0.3, 0.34, 0.09), Vector3(0, 0, 20.0 * index + 30.0))
			post("brass", Vector3(0, 0, -0.1), 0.4, 0.4, -1.0, Vector3(90, 0, 0), 16)
			tube("iron", [Vector3(0, 0, -0.2), Vector3(0, 12, -0.2)], 0.14, -1.0, 1, 8)
		_:
			super.menace(kind)
			return
	commit()
