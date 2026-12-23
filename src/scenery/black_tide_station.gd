extends "res://src/scenery/black_tide_town.gd"

## Places added to the lighthouse and the heart, and act IV: the station under
## the island. This is the script the runtime loads: it holds every place.


# --- Act III, continued: the lighthouse -----------------------------------------

## Signal room: racks of valves, a wall map with lamps, two ways to the gallery.
func bt_signal_room() -> void:
	_mood("cold_room", false, Color("#22302f"), 0.013, Color("#7f958c"), 0.55, 1.3, Vector3(-40, 64, 0))
	hall(7.0, 5.4, "limewash", "tile", "wood", -20.0, [-3.4, 3.4], "iron")
	skirting(7.0, "iron", -20.0, [0.1, 5.2], 0.2)
	for side: float in [-1.0, 1.0]:
		for index in 6:
			var z := 11.0 - index * 4.9
			place(Vector3(side * 6.4, 0, z), -side * 90.0, _radio_rack.bind(index))
			box("timber", Vector3(side * 6.8, 2.7, z - 2.45), Vector3(0.3, 5.4, 0.3))
		for run in 4:
			tube("iron", [Vector3(side * (6.6 - run * 0.12), 4.5 + run * 0.1, 15), Vector3(side * (6.6 - run * 0.12), 4.3 + run * 0.1, -2), Vector3(side * (6.6 - run * 0.12), 4.5 + run * 0.1, -20)], 0.035, -1.0, 4, 5)
		place(Vector3(side * 4.5, 0, 1.5 - side * 2.0), -side * 78.0, func() -> void:
			table(2.4, 1.0)
			box("paint", Vector3(0, 1.15, -0.1), Vector3(1.3, 0.6, 0.6))
			box("light:#8affd0:1.4", Vector3(-0.3, 1.2, 0.22), Vector3(0.45, 0.3, 0.02))
			gauge(Vector3(0.3, 1.22, 0.22), 0.24)
			box("cloth", Vector3(0.8, 0.86, 0.2), Vector3(0.4, 0.03, 0.55), Vector3(0, 14, 0))
			place(Vector3(0, 0, 1.0), 170, chair)
		)
		_lever_stand(Vector3(side * 2.4, 0, -10.75))
		light(Vector3(side * 3.4, 3.4, -17.6), WARM if side < 0.0 else COLD, 3.4, 7.0)
	# Map of the island, one lamp per place that stopped answering.
	box("timber", Vector3(0, 2.7, -19.7), Vector3(3.9, 3.4, 0.14))
	box("cloth", Vector3(0, 2.7, -19.6), Vector3(3.6, 3.1, 0.08))
	rock("rock", Vector3(0.1, 2.7, -19.66), Vector3(2.2, 1.7, 0.22), 12.0)
	for spot: Array in [[-0.7, 2.3, 1], [0.5, 3.2, 0], [0.2, 2.5, 1], [0.8, 2.2, 1], [-0.4, 3.1, 0], [-1.2, 1.7, 1], [1.2, 3.7, 1]]:
		ball("light:%s:3.4" % ["#8affd0", "#ff4a34"][spot[2]], Vector3(spot[0], spot[1], -19.48), Vector3.ONE * 0.13)
		halo(Vector3(spot[0], spot[1], -19.4), ["#8affd0", "#ff4a34"][spot[2]], 0.9, 0.45)
	# Aerial mast through the roof.
	place(Vector3(0, 0, -17.6), 0, table.bind(2.0, 0.9))
	post("brass", Vector3(-0.6, 0.86, -17.6), 0.05, 0.8)
	lathe("brass", Vector3(0.5, 0.86, -17.6), [Vector2(0.24, 0), Vector2(0.05, 0.1), Vector2(0.05, 0.5), Vector2(0.3, 0.9)], Vector3.ZERO, 14)
	for index in 3:
		hanging_lamp(Vector3([2.0, -2.0, 2.0][index], 5.3, 7.0 - index * 8.0), 1.4, "#d8f0e0", 3.6, 10.0)
	mist(Vector3(0, 0.3, -6), Vector2(12, 28), "#a8c4b8", 0.1)
	gate("bt_clockwork", Vector3(-3.4, 0, -19.8), 0, "timber", [Vector3(-0.4, 1.7, -9.0)], "", WARM)
	gate("bt_rookery", Vector3(3.4, 0, -19.8), 0, "iron", [Vector3(0.4, 1.7, -9.0)], "", "#cfeaf2")


func _radio_rack(kind: int) -> void:
	box("plate", Vector3(0, 1.3, 0), Vector3(2.8, 2.6, 0.6))
	for row in 3:
		box("iron", Vector3(0, 0.5 + row * 0.8, 0.31), Vector3(2.6, 0.05, 0.05))
		for index in 6:
			var at := Vector3(-1.1 + index * 0.44, 0.85 + row * 0.8, 0.33)
			match (index + row * 2 + kind) % 4:
				0: gauge(at, 0.2)
				1:
					post("glass", at - Vector3(0, 0.15, 0), 0.09, 0.26)
					ball("light:#ff9a48:3.0", at, Vector3(0.07, 0.14, 0.07))
				2: ball("light:%s:3.0" % ["#8affd0", "#ff4a34", "#ffd08a"][(index + kind) % 3], at, Vector3.ONE * 0.08)
				_: post("brass", at, 0.09, 0.06, -1.0, Vector3(90, 0, 0), 10)


## Clockwork that turns the lens: the walk runs between two walls of gears.
func bt_clockwork() -> void:
	_mood("warm_room", false, Color("#2a2219"), 0.012, Color("#9a7f58"), 0.55, 1.1, Vector3(-46, 70, 0))
	hall(7.4, 8.6, "brick", "plate", "wood", -20.6, [0.0])
	box("grate", Vector3(0, 0.03, -2.5), Vector3(5.0, 0.06, 36))
	for side: float in [-1.0, 1.0]:
		for data: Array in [[9.0, 2.6, 2.2, 0.35], [5.4, 4.3, 1.5, -0.51], [2.6, 2.4, 1.7, 0.45], [-1.2, 4.4, 2.3, -0.34], [-4.9, 2.7, 1.6, 0.48], [-8.0, 4.6, 1.9, -0.41], [-11.4, 2.6, 2.1, 0.37], [-15.2, 4.4, 1.8, -0.43]]:
			gear(Vector3(side * 6.5, data[1], data[0]), 90, data[2], data[3] * side, "brass" if int(data[0] * 10.0) % 3 else "rust")
			tube("iron", [Vector3(side * 7.4, data[1], data[0]), Vector3(side * 5.9, data[1], data[0])], 0.14, -1.0, 1, 8)
		for index in 7:
			var z := 12.6 - index * 5.2
			girder(Vector3(side * 5.2, 0, z), Vector3(side * 5.2, 8.4, z), 0.34)
			girder(Vector3(side * 5.2, 7.4, z), Vector3(side * 5.2, 7.4, z - 5.2), 0.3)
		place(Vector3(side * 4.3, 0, -2.5), 90, rail.bind(34.0, "brass"))
	for index in 7:
		girder(Vector3(-5.2, 7.9, 12.6 - index * 5.2), Vector3(5.2, 7.9, 12.6 - index * 5.2), 0.4)
	# Driving weights and the pendulum.
	for data: Array in [[-2.6, 5.6, -6.0], [2.6, 4.9, 1.0], [2.6, 5.8, -13.0]]:
		moving(Vector3(data[0], data[1], data[2]), 0, "bob", 0.5, Vector3(0, 0.6, 0), func() -> void:
			post("iron", Vector3(0, -0.7, 0), 0.34, 1.2)
			ring("brass", Vector3(0, 0.3, 0), 0.36, 0.05)
			tube("brass", [Vector3(0, 0.5, 0), Vector3(0, 5.0, 0)], 0.02, -1.0, 1, 5)
		)
	# The great wheel over the door drives the shaft to the lamp.
	gear(Vector3(0, 5.9, -19.9), 0, 2.4, 0.3)
	gear(Vector3(-3.4, 5.2, -19.8), 0, 1.3, -0.55, "rust")
	gear(Vector3(3.6, 6.4, -19.8), 0, 1.5, -0.48)
	halo(Vector3(0, 5.9, -19.2), WARM, 7.0, 0.4)
	for index in 4:
		hanging_lamp(Vector3([-1.8, 1.8][index % 2], 7.8, 8.0 - index * 7.4), 3.4, WARM, 3.8, 10.5)
	for index in 3:
		shaft(Vector3(3.4, 8.2, 4.0 - index * 8.0), Vector3(-1.4, 0.1, 2.0 - index * 8.0), 0.6, 2.2, "#ffd8a0", 0.14)
	light(Vector3(0, 3.6, -17.6), WARM, 3.6, 8.0)
	mist(Vector3(0, 0.3, -6), Vector2(12, 28), "#d0ac78", 0.1)
	gate("bt_gallery_watch", Vector3(0, 0, -20.4), 0, "timber")


## Cliff rookery outside the tower: planks, nests, the drop on both sides.
func bt_rookery() -> void:
	_mood("dead_light", true, Color("#33474a"), 0.010, Color("#8498a0"), 0.6, 1.9, Vector3(-30, 200, 0), 0.9)
	_sea(-16.0, 0.7, 0.9)
	box("deck", Vector3(0, -0.14, -4), Vector3(7.4, 0.24, 42))
	for index in 9:
		box("timber", Vector3(0, -0.4, 14.0 - index * 4.5), Vector3(8.4, 0.3, 0.34))
		for side: float in [-1.0, 1.0]:
			post("timber", Vector3(side * 3.9, -7.0, 14.0 - index * 4.5), 0.18, 8.3)
			tube("timber", [Vector3(side * 3.9, -0.5, 14.0 - index * 4.5), Vector3(side * 1.0, -5.0, 14.0 - index * 4.5)], 0.12, -1.0, 1, 6)
	for side: float in [-1.0, 1.0]:
		place(Vector3(side * 3.9, 0, -4), 90, rail.bind(41.0, "timber", 1.1))
		for index in 5:
			var z := 9.0 - index * 6.4
			# Stacks of the cliff with nests on their heads.
			rock("rock", Vector3(side * (8.6 + (index % 2) * 1.8), -6.0 + index % 3, z), Vector3(5.0, 13.0 + (index % 3) * 2.0, 5.0))
			place(Vector3(side * (7.3 + (index % 2) * 0.9), 1.3 + (index % 3) * 0.7, z), 0, _nest)
	for spot: Array in [[-3.1, 1.6], [3.1, -7.4], [-3.0, -14.0]]:
		place(Vector3(spot[0], 0, spot[1]), 0, _nest)
	# The tower wall the walk leads back into.
	lathe("limewash", Vector3(0, 4.2, -29.5), [Vector2(9.4, 0), Vector2(8.6, 20)], Vector3.ZERO, 30)
	rock("rock", Vector3(0, -9.0, -30), Vector3(24, 17, 20))
	for level: float in [6.0, 12.5]:
		ring("ashlar", Vector3(0, level, -29.5), 9.2 - level * 0.03, 0.3, Vector3.ZERO, 30)
	_round_window(Vector3(0, 6.4, -20.55), 0.9, "#ffd890", 1.8)
	halo(Vector3(0, 6.4, -20.0), WARM, 5.0, 0.4)
	pierced_wall("ashlar", Vector3(0, 2.1, -20.2), Vector3(17.0, 4.6, 0.6), [0.0])
	for data: Array in [[-3.6, 5.0], [3.6, -3.4], [-3.6, -11.4]]:
		post("timber", Vector3(data[0], 0, data[1]), 0.08, 3.0)
		lamp(Vector3(data[0] * 0.94, 2.9, data[1]), WARM, 3.8, 10.0, 0.22)
	place(Vector3(34, -17, -60), 0, village.bind(6, 26.0), 1.2)
	shore(Vector3(-60, -17, -50), Vector3(-14, -17, -70), 12, 13.0)
	mist(Vector3(0, -1.6, -8), Vector2(40, 40), "#b4c8cc", 0.2)
	gate("bt_gallery_watch", Vector3(0, 0, -20.0), 0, "iron", [], "", WARM)


func _nest() -> void:
	for index in 16:
		var way := Vector3(0, 0, 0.62).rotated(Vector3.UP, TAU * index / 16.0)
		tube("timber", [way + Vector3(0, 0.05 + index % 3 * 0.12, 0), way.rotated(Vector3.UP, 0.9) * 1.1 + Vector3(0, 0.12 + index % 2 * 0.2, 0)], 0.035, 0.015, 1, 4)
	for index in 3:
		ball("bone", Vector3(0, 0.22, 0.2).rotated(Vector3.UP, index * 2.1), Vector3(0.26, 0.34, 0.26))
	ball("light:#7ff0d0:1.0", Vector3(0.05, 0.3, 0), Vector3(0.2, 0.28, 0.2))


# --- Act IV: the station --------------------------------------------------------

func _pressure_hull(from: float, to: float, radius: float, center: float, material: String = "paint") -> void:
	var length := from - to
	lathe(material, Vector3(0, center, to), [Vector2(radius, 0), Vector2(radius, length)], Vector3(90, 0, 0), 26, false, true)
	for index in int(length / 2.6) + 1:
		ring("iron", Vector3(0, center, from - index * 2.6), radius - 0.06, 0.13, Vector3(90, 0, 0), 26)


func _strip_light(at: Vector3, length: float, color: String = "#d8f4ec", energy: float = 0.0) -> void:
	box("iron", at + Vector3(0, 0.07, 0), Vector3(0.36, 0.1, length + 0.1))
	box("light:%s:3.0" % color, at, Vector3(0.2, 0.06, length))
	halo(at - Vector3(0, 0.12, 0), color, 2.6, 0.3)
	if energy > 0.0:
		light(at - Vector3(0, 0.7, 0), color, energy, 10.0)


func _console(lit: String = "#8affd0") -> void:
	box("plate", Vector3(0, 0.5, 0), Vector3(2.2, 1.0, 0.9))
	box("paint", Vector3(0, 1.1, -0.1), Vector3(2.2, 0.3, 0.8), Vector3(18, 0, 0))
	for index in 9:
		ball("light:%s:2.6" % [lit, "#ff5a3c", "#ffd08a"][index % 3], Vector3(-0.9 + index * 0.225, 1.26 - index % 2 * 0.06, 0.1 + index % 2 * 0.16), Vector3.ONE * 0.07)
	box("plate", Vector3(0, 1.75, -0.42), Vector3(2.2, 1.1, 0.2))
	box("light:%s:1.0" % lit, Vector3(-0.5, 1.78, -0.31), Vector3(0.9, 0.7, 0.03))
	gauge(Vector3(0.35, 1.8, -0.3), 0.36)
	gauge(Vector3(0.82, 1.8, -0.3), 0.3)


func _warning_stripes(at: Vector3, width: float) -> void:
	for index in int(width / 0.4):
		box("brass" if index % 2 else "iron", at + Vector3(-width * 0.5 + 0.2 + index * 0.4, 0, 0), Vector3(0.4, 0.03, 0.36))


## Dry dock cut in the rock: a submarine on its cradle, gantries, sea doors.
func bt_dry_dock() -> void:
	_mood("cold_room", false, Color("#1d3138"), 0.010, Color("#7894a0"), 0.6, 1.6, Vector3(-48, 60, 0))
	box("cobble", Vector3(0, -0.3, -2), Vector3(12, 0.6, 40))
	box("rock", Vector3(0, -4.2, -12), Vector3(60, 1.0, 70))
	for side: float in [-1.0, 1.0]:
		for index in 8:
			rock("rock", Vector3(side * (17.0 + rng.randf_range(-1, 2)), 4.0, 13.0 - index * 6.0), Vector3(9.0, 22.0, 9.0))
	rock("rock", Vector3(0, 19.0, -8), Vector3(44, 9.0, 56))
	rear("ashlar", 26.0, 14.0, "iron")
	# Submarine on the left, tender hull on the right.
	place(Vector3(-9.6, 0.2, -5.0), 0, _submarine)
	place(Vector3(9.8, -2.4, -4.0), 90, boat.bind(17.0, "paint_red"))
	for index in 6:
		var z := 9.0 - index * 5.6
		for side: float in [-1.0, 1.0]:
			box("timber", Vector3(side * 8.4, -2.6, z), Vector3(3.4, 2.6, 0.7))
			girder(Vector3(side * 5.7, -3.6, z), Vector3(side * 5.7, 0, z), 0.34)
	for side: float in [-1.0, 1.0]:
		place(Vector3(side * 5.6, 0, -2.5), 90, rail.bind(34.0, "paint_red"))
		box("brass", Vector3(side * 5.2, 0.02, -2.5), Vector3(0.24, 0.04, 34))
		for index in 3:
			girder(Vector3(side * 13.0, -3.6, 6.0 - index * 11.0), Vector3(side * 13.0, 13.0, 6.0 - index * 11.0), 0.7, "paint")
	for index in 3:
		girder(Vector3(-13, 13.0, 6.0 - index * 11.0), Vector3(13, 13.0, 6.0 - index * 11.0), 0.9, "paint")
		for x: float in [-6.4, 6.4]:
			hanging_lamp(Vector3(x * 0.5, 12.8, 6.0 - index * 11.0), 6.4, "#d8f0f4", 4.4 if x < 0.0 else 0.6, 14.0)
	moving(Vector3(3.6, 12.6, -9.0), 0, "sway", 0.4, Vector3(1, 0, 0.4), func() -> void:
		tube("iron", [Vector3.ZERO, Vector3(0, -6.0, 0)], 0.05, -1.0, 1, 5)
		ring("iron", Vector3(0, -6.4, 0), 0.4, 0.1, Vector3(90, 0, 0), 16)
	)
	for spot: Vector3 in [Vector3(-4.4, 0, 4.0), Vector3(4.4, 0, 0.0), Vector3(-4.4, 0, -8.6)]:
		place(spot, spot.z * 20.0, cargo.bind(4))
	place(Vector3(4.6, 0, -11.6), -70, _console)
	# End wall with the caisson doors.
	pierced_wall("ashlar", Vector3(0, 6.5, -21.0), Vector3(34, 13.0, 0.9), [-2.4, 2.4])
	for index in 9:
		box("rust", Vector3(-10.0 + index * 2.5, 7.8, -20.5), Vector3(0.4, 7.0, 0.3))
	_round_window(Vector3(0, 7.0, -20.4), 1.7, "#7fd0e0", 1.2, "rust")
	for side: float in [-1.0, 1.0]:
		lamp(Vector3(side * 2.4, 3.5, -20.0), "#ff6a48" if side < 0.0 else "#8affd0", 3.4, 8.0, 0.24)
	_warning_stripes(Vector3(0, 0.02, -19.2), 9.6)
	mist(Vector3(0, -1.6, -4), Vector2(30, 36), "#9cbcc8", 0.22)
	gate("bt_submarine", Vector3(-2.4, 0, -20.7), 0, "iron", [Vector3(-0.6, 1.7, -9.0)], "", "#ff8a5a")
	gate("bt_mess_hall", Vector3(2.4, 0, -20.7), 0, "iron", [Vector3(0.6, 1.7, -9.0)], "", "#8affd0")


func _submarine() -> void:
	lathe("paint", Vector3(0, 1.4, -13.0), [Vector2(0.001, 0), Vector2(1.6, 1.6), Vector2(2.7, 5.0), Vector2(2.9, 9.0), Vector2(2.9, 17.0), Vector2(2.4, 21.0), Vector2(1.2, 24.0), Vector2(0.001, 24.8)], Vector3(90, 0, 0), 24)
	box("rust", Vector3(0, 4.35, 0), Vector3(1.6, 0.24, 17))
	lathe("paint", Vector3(0, 4.2, 0.6), [Vector2(1.1, 0), Vector2(0.95, 2.6), Vector2(0.001, 2.7)], Vector3.ZERO, 16)
	post("iron", Vector3(0, 6.8, 0.8), 0.08, 2.4)
	post("iron", Vector3(0.3, 6.8, 0.2), 0.05, 1.7)
	for index in 6:
		post("light:#ffc880:1.6", Vector3(2.86, 1.8, 6.0 - index * 2.6), 0.26, 0.08, -1.0, Vector3(0, 0, 90), 14)
		ring("brass", Vector3(2.94, 1.8, 6.0 - index * 2.6), 0.3, 0.06, Vector3(0, 0, 90), 16)
	for blade in 4:
		box("brass", Vector3(0, 1.4, -13.2) + Vector3(0, 0.8, 0).rotated(Vector3.BACK, TAU * blade / 4.0), Vector3(0.4, 1.4, 0.1), Vector3(0, 24, 90.0 * blade))


## Inside the boat: bunks, torpedoes, valves, red battle light.
func bt_submarine() -> void:
	_mood("heart", false, Color("#2a1512"), 0.016, Color("#a07868"), 0.6, 0.0)
	_pressure_hull(15.8, -21.0, 4.9, 1.7, "paint")
	box("plate", Vector3(0, -0.15, -2.6), Vector3(9.4, 0.3, 37))
	box("grate", Vector3(0, 0.02, -2.6), Vector3(2.6, 0.05, 37))
	for side: float in [-1.0, 1.0]:
		for index in 5:
			var z := 10.0 - index * 5.4
			if index % 2 == 0:
				for level: float in [0.55, 1.75]:
					box("iron", Vector3(side * 4.0, level, z), Vector3(1.1, 0.08, 2.6))
					box("cloth", Vector3(side * 4.0, level + 0.13, z), Vector3(1.0, 0.2, 2.5))
					box("paint_white", Vector3(side * 4.0, level + 0.28, z - 1.0), Vector3(0.7, 0.14, 0.4))
				for end: float in [-1.3, 1.3]:
					post("iron", Vector3(side * 3.45, 0, z + end), 0.035, 3.6, -1.0, Vector3.ZERO, 6)
			else:
				for level: float in [0.5, 1.2]:
					lathe("brass" if level < 1.0 else "paint", Vector3(side * 4.0, level, z - 2.0), [Vector2(0.001, 0), Vector2(0.2, 0.2), Vector2(0.27, 0.8), Vector2(0.27, 3.4), Vector2(0.001, 4.0)], Vector3(90, 0, 0), 14)
				for end: float in [-1.0, 1.0]:
					box("iron", Vector3(side * 4.0, 0.85, z + end), Vector3(0.8, 1.7, 0.12))
			for valve in 3:
				ring("paint_red", Vector3(side * 4.05, 3.0, z - 2.7 + valve * 0.62), 0.2, 0.035, Vector3(0, 0, 90), 12)
		pipe([Vector3(side * 3.5, 3.9, 15), Vector3(side * 3.5, 3.9, -20)], 0.13, "brass")
		pipe([Vector3(side * 3.0, 4.5, 15), Vector3(side * 3.0, 4.5, -20)], 0.18, "rust")
	# Bulkhead ring half way, and periscope beside the lane.
	for z: float in [3.0, -9.5]:
		arch("paint", Vector3(0, 0, z), 7.4, 4.6, 0.8, 0.3, 15)
	post("brass", Vector3(-2.9, 0, -5.0), 0.16, 6.4)
	box("iron", Vector3(-2.9, 1.7, -4.8), Vector3(0.5, 0.4, 0.4))
	place(Vector3(3.7, 0, -5.4), -80, _console.bind("#ff8a5a"))
	pierced_wall("paint", Vector3(0, 1.9, -20.6), Vector3(9.6, 5.2, 0.4), [0.0])
	for side: float in [-1.0, 1.0]:
		for level: float in [1.0, 2.4]:
			ring("brass", Vector3(side * 2.9, level, -20.3), 0.5, 0.1, Vector3(90, 0, 0), 20)
			post("iron", Vector3(side * 2.9, level, -20.35), 0.44, 0.08, -1.0, Vector3(90, 0, 0), 18)
	for index in 5:
		_strip_light(Vector3(0, 5.6, 10.0 - index * 6.4), 1.6, "#ff5a3c" if index % 2 else "#ffb890", 4.0)
	mist(Vector3(0, 0.3, -5), Vector2(8, 30), "#d87a5a", 0.12)
	rear("paint", 9.6, 6.6, "iron")
	gate("bt_specimen_lab", Vector3(0, 0, -20.4), 0, "iron", [], "", "#8affd0")


## Crew mess: long tables, a galley, the meal of sixty years ago.
func bt_mess_hall() -> void:
	_mood("cold_room", false, Color("#21302e"), 0.013, Color("#859a90"), 0.6, 1.2, Vector3(-52, 66, 0))
	hall(7.6, 4.4, "paint", "tile", "paint", -20.6, [0.0], "iron")
	skirting(7.6, "paint_red", -20.6, [1.4], 0.06)
	for side: float in [-1.0, 1.0]:
		for index in 4:
			place(Vector3(side * 5.0, 0, 8.6 - index * 6.4), 0, func() -> void:
				box("paint_white", Vector3(0, 0.76, 0), Vector3(1.3, 0.07, 4.4))
				for end: float in [-1.7, 1.7]:
					post("iron", Vector3(0, 0, end), 0.06, 0.76)
				for bench: float in [-0.95, 0.95]:
					box("wood", Vector3(bench, 0.44, 0), Vector3(0.36, 0.06, 4.4))
					for end: float in [-1.8, 1.8]:
						box("iron", Vector3(bench, 0.22, end), Vector3(0.3, 0.44, 0.06))
				for plate_index in 6:
					lathe("plate", Vector3(-0.35 if plate_index % 2 else 0.35, 0.8, -1.7 + plate_index * 0.68), [Vector2(0.001, 0), Vector2(0.18, 0.04)], Vector3.ZERO, 12)
					post("paint", Vector3(-0.1 if plate_index % 2 else 0.1, 0.8, -1.5 + plate_index * 0.68), 0.06, 0.12)
			)
		for index in 6:
			girder(Vector3(side * 7.3, 0, 12.0 - index * 5.6), Vector3(side * 7.3, 4.3, 12.0 - index * 5.6), 0.3, "plate")
			_wall_port(Vector3(side * 7.45, 2.5, 9.2 - index * 5.6), side)
		pipe([Vector3(side * 6.6, 3.9, 15), Vector3(side * 6.6, 3.9, -20)], 0.18)
	# Galley hatch and pans at the end.
	for side: float in [-1.0, 1.0]:
		box("plate", Vector3(side * 4.9, 0.5, -18.8), Vector3(4.4, 1.0, 1.2))
		box("light:#ffb870:0.9", Vector3(side * 4.7, 2.1, -20.3), Vector3(3.6, 1.2, 0.05))
		box("iron", Vector3(side * 4.7, 2.8, -20.1), Vector3(4.0, 0.12, 0.5))
		for index in 5:
			lathe("brass", Vector3(side * (3.2 + index * 0.72), 1.02, -18.7), [Vector2(0.24, 0), Vector2(0.27, 0.3)], Vector3.ZERO, 12)
			tube("iron", [Vector3(side * (3.2 + index * 0.72), 2.76, -19.9), Vector3(side * (3.2 + index * 0.72), 2.2, -19.9)], 0.03, -1.0, 1, 5)
		light(Vector3(side * 4.2, 2.6, -18.0), WARM, 3.2, 7.5)
	for index in 4:
		_strip_light(Vector3(0, 4.3, 9.0 - index * 7.0), 2.4, "#d8f4ec" if index != 2 else "#ff8a5a", 3.4)
	for side: float in [-1.0, 1.0]:
		anemones(Vector3(side * 6.4, 0, 1.0 + side * 5.0), "#8affd0", 7, 0.8)
	mist(Vector3(0, 0.3, -6), Vector2(13, 28), "#a8c4b8", 0.12)
	gate("bt_specimen_lab", Vector3(0, 0, -20.4), 0, "iron", [], "", "#8affd0")


## Window on the deep in a side wall.
func _wall_port(at: Vector3, side: float) -> void:
	place(at, -side * 90.0, func() -> void:
		post("light:#2f8a9a:0.9", Vector3(0, 0, 0), 0.6, 0.06, -1.0, Vector3(90, 0, 0), 22)
		ring("brass", Vector3(0, 0, 0.08), 0.66, 0.1, Vector3(90, 0, 0), 22)
		for bolt in 8:
			ball("iron", Vector3(cos(bolt * TAU / 8.0) * 0.68, sin(bolt * TAU / 8.0) * 0.68, 0.18), Vector3.ONE * 0.09)
	)


## Specimen lab: lit tanks both sides, dissection tables, a whale-sized jar ahead.
func bt_specimen_lab() -> void:
	_mood("cold_room", false, Color("#17322f"), 0.013, Color("#72988c"), 0.58, 0.0)
	hall(7.8, 5.2, "paint", "tile", "paint", -20.6, [-2.4, 2.4], "iron")
	for side: float in [-1.0, 1.0]:
		for index in 6:
			var z := 11.0 - index * 5.2
			place(Vector3(side * 6.2, 0, z), 0, tank.bind(["#58e0b0", "#6fb8ff", "#58e0b0", "#ff8aa0", "#58e0b0", "#ffd08a"][(index + int(side > 0.0) * 2) % 6]), 1.25)
			place(Vector3(side * 7.4, 0, z - 2.6), -side * 90.0, shelving.bind(1.7, 2.9, ["glass", "brass", "paint_white", "glass"], "plate"))
			if index % 2 == int(side > 0.0) and index < 5:
				place(Vector3(side * 4.3, 0, z - 2.4), 90, func() -> void:
					box("plate", Vector3(0, 0.86, 0), Vector3(2.1, 0.08, 0.9))
					post("iron", Vector3.ZERO, 0.14, 0.86)
					ball("cloth", Vector3(0, 0.98, 0), Vector3(1.7, 0.3, 0.6))
					tube("coral", [Vector3(0.6, 1.0, 0.2), Vector3(0.9, 1.2, 0.5), Vector3(1.0, 0.6, 0.6)], 0.09, 0.03)
				)
		pipe([Vector3(side * 5.6, 4.7, 15), Vector3(side * 5.6, 4.7, -20)], 0.16, "brass")
	# The big jar above the exit, something curled in it.
	lathe("iron", Vector3(0, 3.3, -19.4), [Vector2(2.7, 0), Vector2(2.7, 0.3)], Vector3.ZERO, 28)
	post("light:#3fb890:0.5", Vector3(0, 3.6, -19.7), 2.3, 1.5, -1.0, Vector3.ZERO, 28)
	for index in 4:
		tube("iron", [Vector3(-1.4 + index * 0.9, 3.8, -17.4), Vector3(-1.0 + index * 0.6, 4.5, -17.3), Vector3(-0.4 + index * 0.6, 4.9, -17.4)], 0.13, 0.05)
	halo(Vector3(0, 4.3, -17.0), "#58e0b0", 7.0, 0.5)
	light(Vector3(0, 3.4, -16.4), "#58e0b0", 4.4, 10.0)
	light(Vector3(-4.0, 3.0, 5.0), "#58e0b0", 3.6, 10.0)
	light(Vector3(4.0, 3.0, 1.0), "#6fb8ff", 3.6, 10.0)
	light(Vector3(-4.0, 3.0, -8.0), "#ff8aa0", 3.4, 9.0)
	for index in 3:
		_strip_light(Vector3(0, 5.1, 8.0 - index * 8.0), 2.0, "#d8f4ec", 2.6)
	_lever_stand(Vector3(2.4, 0, -10.75))
	mist(Vector3(0, 0.3, -6), Vector2(13, 28), "#8fdcc0", 0.13)
	gate("bt_cold_store", Vector3(-2.4, 0, -20.4), 0, "iron", [Vector3(-0.4, 1.7, -9.0)], "", "#cfeef8")
	gate("bt_vent_shaft", Vector3(2.4, 0, -20.4), 0, "iron", [Vector3(0.4, 1.7, -9.0)], "", "#ff8a5a")



## Freezer: frosted racks, hanging sheets, bodies kept for later.
func bt_cold_store() -> void:
	_mood("cold_room", false, Color("#2f4a55"), 0.02, Color("#8fb4c0"), 0.62, 0.0)
	hall(6.6, 4.8, "paint_white", "plate", "paint", -20.6, [0.0], "iron")
	for side: float in [-1.0, 1.0]:
		for index in 6:
			var z := 11.4 - index * 5.0
			for level: float in [0.4, 1.6, 2.8]:
				box("plate", Vector3(side * 5.6, level, z), Vector3(1.6, 0.08, 3.6))
				# Wrapped bodies, one with a glow inside.
				if (index + int(level)) % 4 != 3:
					ball("cloth", Vector3(side * 5.5, level + 0.24, z), Vector3(0.66, 0.44, 2.4))
					for tie: float in [-0.7, 0.0, 0.7]:
						ring("rope", Vector3(side * 5.5, level + 0.24, z + tie), 0.27, 0.02, Vector3(90, 0, 0), 12)
				else:
					box("light:#9fe0f4:0.6", Vector3(side * 5.5, level + 0.3, z), Vector3(0.9, 0.5, 1.6))
			for end: float in [-1.8, 1.8]:
				post("iron", Vector3(side * 4.85, 0, z + end), 0.05, 3.9)
			for icicle in 5:
				lathe("light:#bfe8f6:0.35", Vector3(side * 4.85, 2.78, z - 1.4 + icicle * 0.7), [Vector2(0.05, 0), Vector2(0.001, -rng.randf_range(0.2, 0.6))], Vector3.ZERO, 5)
		pipe([Vector3(side * 3.9, 4.5, 15), Vector3(side * 3.9, 4.5, -20)], 0.14, "paint_white")
	for index in 6:
		# Plastic curtains drawn back to the sides.
		var z := 9.0 - index * 5.0
		box("iron", Vector3(0, 4.55, z), Vector3(8.4, 0.08, 0.08))
		for side: float in [-1.0, 1.0]:
			sheet("cloth", Vector3(side * 4.3, 4.5, z), Vector3(side * 3.3, 4.5, z), Vector3(side * 4.3, 0.3, z), Vector3(side * 3.5, 0.3, z), Vector3.ZERO, 0.08, 10, 4)
	for index in 4:
		_strip_light(Vector3(0, 4.7, 8.6 - index * 7.0), 2.2, "#cfeef8", 3.6)
	lathe("iron", Vector3(0, 3.95, -20.3), [Vector2(1.1, 0), Vector2(1.1, 0.2)], Vector3(90, 0, 0), 20)
	flywheel(Vector3(0, 3.95, -20.0), 0, 0.9, 2.4, "plate")
	light(Vector3(0, 3.0, -17.8), "#9fe0f4", 3.8, 8.5)
	mist(Vector3(0, 0.2, -5), Vector2(11, 30), "#dff4fa", 0.34)
	gate("bt_archive", Vector3(0, 0, -20.4), 0, "iron", [], "", WARM)


## Main ventilation shaft: riveted ducts, turning fans, light through the blades.
func bt_vent_shaft() -> void:
	_mood("cold_room", false, Color("#1c2a2c"), 0.015, Color("#7d9294"), 0.6, 0.0)
	_pressure_hull(15.8, -21.0, 5.4, 2.4, "paint")
	box("grate", Vector3(0, -0.06, -2.6), Vector3(9.4, 0.12, 37))
	for side: float in [-1.0, 1.0]:
		place(Vector3(side * 3.9, 0, -2.6), 90, rail.bind(35.0, "iron"))
		for index in 5:
			var z := 9.6 - index * 6.2
			# Side fans, lit from behind.
			post("light:#ff9a58:0.9", Vector3(side * 5.25, 2.6, z), 1.15, 0.05, -1.0, Vector3(0, 0, 90), 24)
			ring("iron", Vector3(side * 5.0, 2.6, z), 1.25, 0.14, Vector3(0, 0, 90), 24)
			moving(Vector3(side * 4.95, 2.6, z), 90, "spin", 2.2 * side, Vector3(0, 0, 1), func() -> void:
				for blade in 5:
					box("iron", Vector3(0, 0.6, 0).rotated(Vector3.BACK, TAU * blade / 5.0), Vector3(0.42, 1.05, 0.05), Vector3(0, 0, 72.0 * blade))
				ball("iron", Vector3.ZERO, Vector3(0.36, 0.36, 0.2))
			)
			if index % 2 == 0:
				shaft(Vector3(side * 5.0, 2.8, z), Vector3(side * 0.6, 0.1, z - 2.4), 1.2, 2.6, "#ff9a58", 0.18)
				light(Vector3(side * 3.8, 2.6, z), "#ff9a58", 3.4, 8.5)
	for index in 3:
		pipe([Vector3(-2.4 + index * 2.4, 6.9 - absf(index - 1.0) * 0.5, 15), Vector3(-2.4 + index * 2.4, 6.9 - absf(index - 1.0) * 0.5, -20)], 0.26, "rust")
	# Great fan over the exit.
	pierced_wall("paint", Vector3(0, 2.6, -20.6), Vector3(10.6, 5.2, 0.4), [0.0])
	post("light:#bfe8e0:1.0", Vector3(0, 5.4, -20.5), 1.9, 0.05, -1.0, Vector3(90, 0, 0), 28)
	flywheel(Vector3(0, 5.4, -20.2), 0, 1.9, 1.5)
	halo(Vector3(0, 5.4, -19.8), "#bfe8e0", 7.0, 0.5)
	light(Vector3(0, 4.4, -17.4), "#bfe8e0", 4.0, 10.0)
	mist(Vector3(0, 0.3, -6), Vector2(9, 30), "#c8a890", 0.14)
	rear("paint", 10.6, 7.6, "iron")
	gate("bt_archive", Vector3(0, 0, -20.4), 0, "iron", [], "", WARM)


## Archive: mobile shelves of files, a projector running, two bulkheads.
func bt_archive() -> void:
	_mood("warm_room", false, Color("#292620"), 0.012, Color("#93866c"), 0.58, 1.0, Vector3(-48, 68, 0))
	hall(7.6, 5.4, "paint", "tile", "paint", -20.6, [-3.4, 3.4], "iron")
	for side: float in [-1.0, 1.0]:
		for index in 8:
			var z := 11.6 - index * 3.7
			place(Vector3(side * 5.9, 0, z), 0, bookcase.bind(3.0, 3.9))
			place(Vector3(side * 5.9, 0, z - 0.5), 180, bookcase.bind(3.0, 3.9))
			box("iron", Vector3(side * 4.35, 2.0, z - 0.25), Vector3(0.12, 4.0, 1.1))
			ring("brass", Vector3(side * 4.24, 1.3, z - 0.25), 0.3, 0.04, Vector3(0, 0, 90), 16)
			box("light:#ffe8b8:0.8", Vector3(side * 4.27, 2.5, z - 0.25), Vector3(0.03, 0.26, 0.5))
		_lever_stand(Vector3(side * 2.4, 0, -10.75))
		light(Vector3(side * 3.4, 3.4, -17.8), "#ff9a48" if side < 0.0 else "#6fd0e8", 3.6, 7.5)
	for index in 26:
		box("cloth", Vector3(rng.randf_range(-3.6, 3.6), 0.02, rng.randf_range(-16, 12)), Vector3(0.3, 0.015, 0.42), Vector3(0, rng.randf_range(0, 180), 0))
	# The projector still shows the first dive.
	place(Vector3(-4.0, 0, -14.6), 0, func() -> void:
		post("iron", Vector3.ZERO, 0.06, 1.2)
		box("iron", Vector3(0, 1.4, 0), Vector3(0.4, 0.4, 0.7))
		for end: float in [-0.25, 0.3]:
			ring("iron", Vector3(0, 1.85, end), 0.26, 0.04, Vector3(0, 0, 90), 16)
	)
	box("light:#d8e8dc:0.9", Vector3(0, 3.3, -20.3), Vector3(3.4, 2.3, 0.04))
	ball("iron", Vector3(-0.4, 3.0, -20.26), Vector3(0.9, 1.4, 0.04))
	ball("iron", Vector3(-0.4, 3.75, -20.26), Vector3(0.6, 0.6, 0.04))
	for index in 5:
		tube("iron", [Vector3(0.4 + index * 0.16, 2.2, -20.27), Vector3(0.6 + index * 0.2, 3.2, -20.27), Vector3(0.3 + index * 0.24, 4.0, -20.27)], 0.03)
	shaft(Vector3(-3.9, 1.5, -15.2), Vector3(0, 3.3, -20.0), 0.2, 2.6, "#e8f4e8", 0.35)
	for index in 3:
		_strip_light(Vector3([-1.6, 1.6, -1.6][index], 5.3, 8.0 - index * 8.0), 2.0, "#ffe8c0", 3.6)
	mist(Vector3(0, 0.3, -6), Vector2(12, 28), "#d0bc90", 0.1)
	gate("bt_reactor", Vector3(-3.4, 0, -20.4), 0, "iron", [Vector3(-0.4, 1.7, -9.0)], "", "#ff9a48")
	gate("bt_deep_gallery", Vector3(3.4, 0, -20.4), 0, "iron", [Vector3(0.4, 1.7, -9.0)], "", "#6fd0e8")


## Boiler core: a burning column behind bars, catwalk over the glow.
func bt_reactor() -> void:
	_mood("heart", false, Color("#2f170c"), 0.012, Color("#a8785a"), 0.62, 0.0)
	hall(9.0, 9.0, "paint", "plate", "paint", -21.0, [0.0], "iron")
	box("grate", Vector3(0, 0.04, -2.6), Vector3(6.6, 0.08, 37))
	for side: float in [-1.0, 1.0]:
		box("light:#ff7a34:1.4", Vector3(side * 5.0, 0.03, -2.6), Vector3(1.2, 0.05, 36))
		for index in 18:
			box("iron", Vector3(side * 5.0, 0.08, 14.6 - index * 2.05), Vector3(1.4, 0.06, 0.16))
		place(Vector3(side * 4.1, 0, -2.6), 90, rail.bind(35.0, "paint_red"))
		for index in 4:
			var z := 9.6 - index * 7.2
			place(Vector3(side * 7.2, 0, z), 0, func() -> void:
				lathe("rust", Vector3.ZERO, [Vector2(1.4, 0), Vector2(1.4, 0.4), Vector2(1.15, 0.6), Vector2(1.15, 5.2), Vector2(0.7, 6.4), Vector2(0.7, 9.0)], Vector3.ZERO, 20)
				for level: float in [1.6, 3.2, 4.8]:
					ring("brass", Vector3(0, level, 0), 1.17, 0.09)
				box("light:#ffb04a:2.0", Vector3(-side * 1.12, 2.4, 0), Vector3(0.1, 0.7, 0.4))
				gauge(Vector3(-side * 0.9, 3.8, 0.75), 0.4)
			)
			halo(Vector3(side * 5.9, 2.4, z), "#ff9a48", 3.0, 0.5)
			girder(Vector3(side * 8.7, 0, z - 3.6), Vector3(side * 8.7, 8.8, z - 3.6), 0.5)
			girder(Vector3(side * 8.7, 7.6, z - 3.6), Vector3(0, 8.8, z - 3.6), 0.4)
			light(Vector3(side * 4.8, 1.4, z - 1.0), "#ff7a34", 3.2, 8.0) if index % 2 == int(side > 0.0) else null
	# Core column over the way out.
	for index in 12:
		post("light:#ffd08a:2.4", Vector3(cos(index * TAU / 12.0) * 1.1, 4.0, -19.0 + sin(index * TAU / 12.0) * 1.1), 0.12, 4.9, -1.0, Vector3.ZERO, 8)
	for level: float in [3.9, 5.4, 6.9, 8.6]:
		ring("iron", Vector3(0, level, -19.0), 1.5, 0.16)
	halo(Vector3(0, 6.2, -17.2), "#ffb04a", 11.0, 0.7)
	light(Vector3(0, 5.0, -16.0), "#ff9a48", 6.0, 14.0)
	box("iron", Vector3(0, 3.7, -19.0), Vector3(5.0, 0.24, 3.4))
	_warning_stripes(Vector3(0, 0.1, -17.0), 6.4)
	light(Vector3(0, 6.0, 5.0), "#ffc890", 4.4, 13.0)
	mist(Vector3(0, 0.3, -6), Vector2(16, 30), "#ff9a58", 0.13)
	gate("bt_pressure_lock", Vector3(0, 0, -20.8), 0, "iron", [], "", "#ffb04a")


## Glass gallery on the sea floor: the abyss all around, a wreck, slow lights.
func bt_deep_gallery() -> void:
	_mood("harbor", false, Color("#0f3340"), 0.014, Color("#5f94a4"), 0.7, 1.3, Vector3(-64, 40, 0))
	# Open water closes the view: no night sky down here.
	lathe("light:#0c3442:1.0", Vector3(0, -12, -6), [Vector2(52, 0), Vector2(52, 24), Vector2(34, 46), Vector2(0.001, 56)], Vector3.ZERO, 24, true, true)
	box("grate", Vector3(0, -0.06, -2.6), Vector3(7.4, 0.12, 37))
	for index in 13:
		ring("brass", Vector3(0, 1.4, 15.0 - index * 3.0), 4.6, 0.16, Vector3(90, 0, 0), 30)
	for angle: float in [-60.0, -30.0, 0.0, 30.0, 60.0]:
		var way := Vector3(sin(deg_to_rad(angle)), cos(deg_to_rad(angle)), 0) * 4.6
		tube("brass", [Vector3(0, 1.4, 15.6) + way, Vector3(0, 1.4, -21.0) + way], 0.07, -1.0, 1, 6)
	for side: float in [-1.0, 1.0]:
		place(Vector3(side * 3.6, 0, -2.6), 90, rail.bind(35.0, "brass"))
		box("light:#8fe8f4:1.2", Vector3(side * 3.5, 0.04, -2.6), Vector3(0.08, 0.04, 35))
	# Sea floor.
	box("rock", Vector3(0, -3.6, -14), Vector3(120, 1.0, 90))
	shore(Vector3(-13, -3.4, 12), Vector3(-17, -3.4, -36), 9, 6.0, "reef")
	shore(Vector3(13, -3.4, 12), Vector3(17, -3.4, -36), 9, 6.0, "reef")
	for index in 12:
		var side := -1.0 if index % 2 else 1.0
		coral_tree(Vector3(side * rng.randf_range(7.5, 13.0), -3.1, 12.0 - index * 3.4), rng.randf_range(2.4, 4.6), "coral" if index % 3 else "weed")
		anemones(Vector3(side * rng.randf_range(6.4, 9.0), -3.1, 10.0 - index * 3.4), ["#8affd0", "#ff9aa8", "#ffd08a"][index % 3], 5, 1.2)
	place(Vector3(-20, -2.4, -16), 60, boat.bind(20.0, "rust"), 1.2)
	for index in 7:
		# Drifting jellies.
		var at := Vector3([-7.5, 8.4, -9.0, 7.2, -6.6, 9.4, 0.0][index], [3.4, 5.0, 6.4, 2.6, 5.0, 4.2, 8.2][index], 6.0 - index * 5.2)
		moving(at, 0, "bob", 0.5 + index * 0.06, Vector3(0, 0.7, 0), func() -> void:
			lathe("light:#6fd0e8:0.9", Vector3.ZERO, [Vector2(0.8, 0), Vector2(0.7, 0.4), Vector2(0.4, 0.7), Vector2(0.001, 0.8)], Vector3.ZERO, 14)
			for arm in 6:
				var way := Vector3(0, 0, 0.5).rotated(Vector3.UP, arm)
				tube("light:#6fd0e8:0.5", [way, way * 1.2 + Vector3(0.1, -0.9, 0), way * 0.8 + Vector3(-0.1, -1.8, 0)], 0.03, 0.01, 3, 4)
		)
		halo(at, "#6fd0e8", 3.4, 0.5)
	for index in 3:
		shaft(Vector3(-8.0 + index * 9.0, 18, -14.0 - index * 5.0), Vector3(-3.0 + index * 4.0, -3, -10.0 - index * 5.0), 1.6, 5.0, "#8fd8e8", 0.14)
	pierced_wall("paint", Vector3(0, 2.2, -21.0), Vector3(9.6, 7.6, 0.6), [0.0], 0.0)
	light(Vector3(0, 4.4, 6.0), "#8fe8f4", 4.0, 12.0, false)
	light(Vector3(0, 4.4, -6.0), "#8fe8f4", 4.0, 12.0, false)
	light(Vector3(0, 3.4, -17.6), "#8fe8f4", 4.0, 9.0, false)
	mist(Vector3(0, -2.4, -10), Vector2(50, 46), "#2f7a8a", 0.22)
	rear("paint", 9.6, 6.6, "iron")
	gate("bt_pressure_lock", Vector3(0, 0, -20.7), 0, "iron", [], "", "#8fe8f4")


## Lock chamber: racks of empty suits, pressure wheels, a round vault door.
func bt_pressure_lock() -> void:
	_mood("cold_room", false, Color("#1e2f33"), 0.012, Color("#8299a0"), 0.58, 0.0)
	hall(7.4, 6.6, "paint", "grate", "paint", -20.6, [0.0], "iron")
	box("plate", Vector3(0, -0.5, -2.4), Vector3(15, 0.3, 37))
	for side: float in [-1.0, 1.0]:
		for index in 6:
			var z := 11.0 - index * 5.0
			# Diving suits on hooks, one of them never empty.
			place(Vector3(side * 6.2, 0, z), -side * 90.0, func() -> void:
				box("iron", Vector3(0, 1.6, -0.5), Vector3(1.7, 3.2, 0.1))
				ball("paint", Vector3(0, 1.45, 0), Vector3(0.95, 1.3, 0.6))
				for x: float in [-1.0, 1.0]:
					tube("paint", [Vector3(x * 0.42, 1.9, 0), Vector3(x * 0.66, 1.4, 0.05), Vector3(x * 0.62, 0.9, 0.1)], 0.17, 0.13)
					tube("paint", [Vector3(x * 0.2, 0.95, 0), Vector3(x * 0.24, 0.2, 0)], 0.2, 0.17)
					box("iron", Vector3(x * 0.24, 0.1, 0.08), Vector3(0.3, 0.2, 0.5))
				ball("brass", Vector3(0, 2.35, 0), Vector3(0.7, 0.72, 0.7))
				post("light:%s:%.1f" % ["#8affd0" if index == 3 else "#24383c", 2.4 if index == 3 else 0.4], Vector3(0, 2.36, 0.28), 0.2, 0.1, -1.0, Vector3(90, 0, 0), 16)
				ring("brass", Vector3(0, 2.36, 0.37), 0.22, 0.05, Vector3(90, 0, 0), 16)
				if index == 3:
					halo(Vector3(0, 2.36, 0.6), "#8affd0", 1.8, 0.5)
			)
			girder(Vector3(side * 7.1, 0, z - 2.5), Vector3(side * 7.1, 6.4, z - 2.5), 0.4, "paint")
		for index in 2:
			flywheel(Vector3(side * 4.9, 3.0, -18.6 + index * 0.2), 0, 1.0 - index * 0.3, 0.6 * side, "brass")
		pipe([Vector3(side * 5.4, 5.4, 15), Vector3(side * 5.4, 5.4, -17), Vector3(side * 5.4, 0.4, -17)], 0.24, "paint_red")
	# Vault ring around the door.
	ring("plate", Vector3(0, 1.6, -20.2), 2.7, 0.5, Vector3(90, 0, 0), 32)
	for bolt in 16:
		var angle := TAU * bolt / 16.0
		if sin(angle) > -0.45:
			ball("brass", Vector3(cos(angle) * 2.7, 1.6 + sin(angle) * 2.7, -19.8), Vector3.ONE * 0.3)
	for side: float in [-1.0, 1.0]:
		moving(Vector3(side * 3.6, 5.0, -19.8), 0, "spin", 3.0, Vector3.UP, func() -> void:
			ball("light:#ff5a3c:3.6", Vector3.ZERO, Vector3(0.4, 0.5, 0.4))
			shaft(Vector3.ZERO, Vector3(3.4, 0, 0), 0.2, 1.6, "#ff5a3c", 0.3)
		)
		light(Vector3(side * 3.4, 4.6, -18.6), "#ff5a3c", 3.6, 9.0)
	for index in 3:
		_strip_light(Vector3(0, 6.5, 8.6 - index * 8.0), 2.4, "#d8f0f4", 4.2)
	_warning_stripes(Vector3(0, 0.02, -17.6), 8.0)
	mist(Vector3(0, 0.3, -6), Vector2(13, 28), "#a8c8d0", 0.13)
	gate("bt_moon_pool_battle", Vector3(0, 0, -20.4), 0, "iron", [], "", "#8affd0")


## Moon pool: a ring of deck round open black water, lit from below.
func bt_moon_pool_battle() -> void:
	_mood("cold_room", false, Color("#12303a"), 0.009, Color("#7398a4"), 0.66, 1.4, Vector3(-60, 40, 0))
	box("plate", Vector3(0, -0.25, 6.0), Vector3(26, 0.5, 20))
	box("grate", Vector3(0, -0.06, -9.0), Vector3(9.0, 0.12, 12.0))
	water(Vector3(0, -0.9, -16), Vector2(40, 40), {"chop": 0.16, "foam": 0.3, "deep": Color("#06343a"), "crest": Color("#2fb8a4")})
	for index in 11:
		var angle := deg_to_rad(-90.0 + index * 18.0)
		var at := Vector3(sin(angle) * 13.4, 0, -10.0 - cos(angle) * 13.4)
		place(at, -rad_to_deg(angle), func() -> void:
			box("paint", Vector3(0, 5.2, -0.6), Vector3(4.6, 12.5, 0.5))
			girder(Vector3(-2.2, -1, 0), Vector3(-2.2, 11.0, 0), 0.5, "paint")
			box("grate", Vector3(0, -0.06, 1.0), Vector3(4.8, 0.12, 2.4))
			box("light:#3fb8c4:0.8", Vector3(0, 5.6, -0.3), Vector3(2.4, 3.4, 0.08))
			for bar: float in [-1.2, 0.0, 1.2]:
				box("brass", Vector3(bar, 5.6, -0.2), Vector3(0.14, 3.6, 0.12))
			for bar: float in [-1.7, 0.0, 1.7]:
				box("brass", Vector3(0, 5.6 + bar, -0.2), Vector3(2.5, 0.14, 0.12))
		)
	for side: float in [-1.0, 1.0]:
		for index in 3:
			girder(Vector3(side * 12.6, 0, 13.0 - index * 7.0), Vector3(side * 12.6, 11.0, 13.0 - index * 7.0), 0.6, "paint")
			box("paint", Vector3(side * 13.0, 5.4, 9.5 - index * 7.0), Vector3(0.4, 11.8, 7.4))
		place(Vector3(side * 4.5, 0, -9.0), 90, rail.bind(11.6, "paint_red"))
		place(Vector3(side * 8.4, 0, 1.6), side * -60.0, _console)
		place(Vector3(side * 7.0, 0, 7.0), 20, cargo.bind(5))
		light(Vector3(side * 6.6, 0.2, -13.0), "#2fe0c4", 5.0, 13.0)
		light(Vector3(side * 5.0, 5.4, 2.0), "#d8f0f4", 4.0, 12.0)
	# Diving bell and its winch over the pool.
	for x: float in [-2.6, 2.6]:
		girder(Vector3(x, 10.6, 10), Vector3(x, 10.6, -24), 0.8, "paint_red")
	moving(Vector3(-6.8, 10.4, -15.0), 0, "sway", 0.4, Vector3(0.4, 0, 1), func() -> void:
		tube("iron", [Vector3.ZERO, Vector3(0, -4.0, 0)], 0.07, -1.0, 1, 6)
		lathe("brass", Vector3(0, -6.6, 0), [Vector2(1.5, 0), Vector2(1.5, 1.4), Vector2(1.1, 2.3), Vector2(0.001, 2.7)], Vector3.ZERO, 20)
		post("light:#ffd08a:2.2", Vector3(0, -5.6, 1.4), 0.42, 0.16, -1.0, Vector3(90, 0, 0), 18)
	)
	for index in 5:
		halo(Vector3(-6.0 + index * 3.0, -0.6, -15.0 - (index % 2) * 3.0), "#2fe0c4", 5.0, 0.35)
	light(Vector3(0, 6.6, -14.0), "#8ff0e0", 5.0, 15.0, false)
	box("paint", Vector3(0, 11.6, -4), Vector3(28, 0.4, 44))
	mist(Vector3(0, -0.4, -14), Vector2(28, 24), "#6fe0d0", 0.22)
	rear("paint", 26.0, 11.6, "iron")


# --- Act V, continued: the heart --------------------------------------------------

## Brood chamber: rows of egg sacs under a ribbed vault.
func bt_brood() -> void:
	_mood("heart", false, Color("#351812"), 0.013, Color("#a87a6c"), 0.62, 0.0)
	_flesh_hall(7.4, 6.4, -20.6)
	for side: float in [-1.0, 1.0]:
		for index in 9:
			var z := 12.0 - index * 3.6
			for egg in 3:
				var at := Vector3(side * (4.4 + egg * 0.95), 0.0, z + rng.randf_range(-0.8, 0.8))
				var tall := rng.randf_range(1.0, 1.9)
				lathe("flesh", at, [Vector2(0.62, 0), Vector2(0.55, tall * 0.35), Vector2(0.42, tall * 0.75), Vector2(0.16, tall)], Vector3(rng.randf_range(-8, 8), 0, rng.randf_range(-8, 8)), 12, true)
				ball("light:%s:1.6" % ["#ffb04a", "#ff7a5a"][egg % 2], at + Vector3(-side * 0.42, tall * 0.45, 0.1), Vector3(0.34, tall * 0.4, 0.44))
			if index % 3 == 0:
				light(Vector3(side * 4.2, 1.6, z), "#ff8a4a", 3.4, 8.5)
	for index in 14:
		var at := Vector3(rng.randf_range(-4.5, 4.5), 6.2, 10.0 - index * 2.2)
		var drop := rng.randf_range(0.8, 2.0)
		tube("flesh", [at, at - Vector3(0, drop, 0)], 0.05, 0.03, 1, 5)
		ball("light:#ffb878:1.4", at - Vector3(0, drop + 0.3, 0), Vector3(0.42, 0.66, 0.42))
	tentacle([Vector3(-6.4, 4.8, -13), Vector3(-3.4, 5.6, -15), Vector3(-2.6, 3.6, -17), Vector3(-3.6, 1.6, -18)], 0.5)
	tentacle([Vector3(6.4, 4.8, -13), Vector3(3.4, 5.6, -15), Vector3(2.6, 3.6, -17), Vector3(3.6, 1.6, -18)], 0.5)
	halo(Vector3(0, 4.4, -19.6), "#ff8a3c", 8.0, 0.55)
	light(Vector3(0, 3.6, -17.4), "#ff8a3c", 4.6, 10.0)
	mist(Vector3(0, 0.3, -6), Vector2(12, 28), "#ff9a6a", 0.15)
	gate("bt_drowned_fleet", Vector3(0, 0, -20.4), 0, "stone", [], "", "#ff8a3c")


## Living hall: ribs, membranes, a floor of reef.
func _flesh_hall(half: float, height: float, end: float) -> void:
	hall(half + 0.6, height + 1.0, "flesh", "reef", "flesh", end, [0.0], "stone")
	for index in 9:
		place(Vector3(0, 0, 13.6 - index * 4.1), 0, rib_pair.bind(half * 2.0, height, 0.3))
		for side: float in [-1.0, 1.0]:
			rock("reef", Vector3(side * (half - 0.2), 0.2, 11.6 - index * 4.1), Vector3(2.4, 1.6, 2.6))


## Old salt mine: white walls, pit props, ore carts, crystals that light up.
func bt_salt_mine() -> void:
	_mood("cold_room", false, Color("#3a4044"), 0.012, Color("#98a8b0"), 0.34, 0.0)
	hall(7.6, 6.0, "limewash", "limewash", "limewash", -20.6, [0.0], "timber")
	for side: float in [-1.0, 1.0]:
		for index in 10:
			rock("limewash", Vector3(side * (7.0 + rng.randf_range(-0.4, 0.4)), 2.2, 13.0 - index * 3.6), Vector3(2.6, 6.4, 4.2))
		for index in 7:
			var z := 11.0 - index * 4.6
			box("timber", Vector3(side * 4.6, 2.4, z), Vector3(0.36, 4.8, 0.36), Vector3(0, 0, side * 3.0))
			# Crystal clusters.
			for shard in 5:
				var turn := Vector3(rng.randf_range(-34, 34), 0, side * rng.randf_range(8, 46))
				lathe("light:%s:%.2f" % (["#9fe8f4", 1.1] if (index + shard) % 3 else ["#ffb878", 1.2]), Vector3(side * 5.7, 0.1, z - 2.3 + shard * 0.25), [Vector2(0.16, 0), Vector2(0.18, 0.9), Vector2(0.001, 1.3 + shard * 0.12)], turn, 6)
			if index % 2 == int(side > 0.0):
				light(Vector3(side * 4.4, 1.5, z - 2.3), "#9fe8f4" if index % 3 else "#ffb878", 3.4, 8.5)
				halo(Vector3(side * 5.2, 0.9, z - 2.2), "#9fe8f4", 3.0, 0.4)
	for index in 7:
		box("timber", Vector3(0, 4.9, 11.0 - index * 4.6), Vector3(10.0, 0.42, 0.42))
		box("timber", Vector3(0, 0.03, 12.0 - index * 4.6), Vector3(2.6, 0.08, 0.3))
		box("timber", Vector3(0, 0.03, 9.7 - index * 4.6), Vector3(2.6, 0.08, 0.3))
	for x: float in [-0.8, 0.8]:
		box("iron", Vector3(x, 0.1, -2.5), Vector3(0.09, 0.12, 36))
	for data: Array in [[-3.9, 4.6, 14.0], [3.9, -5.6, -20.0]]:
		place(Vector3(data[0], 0, data[1]), data[2], func() -> void:
			box("rust", Vector3(0, 0.85, 0), Vector3(1.4, 0.9, 2.2))
			for x: float in [-0.6, 0.6]:
				for z: float in [-0.7, 0.7]:
					post("iron", Vector3(x, 0.3, z), 0.3, 0.12, -1.0, Vector3(0, 0, 90), 14)
			for index in 7:
				rock("bone", Vector3(rng.randf_range(-0.45, 0.45), 1.35, rng.randf_range(-0.8, 0.8)), Vector3.ONE * rng.randf_range(0.4, 0.7))
		)
	hanging_lamp(Vector3(-1.6, 4.8, 5.0), 0.9, WARM, 3.4, 9.5)
	hanging_lamp(Vector3(1.6, 4.8, -8.0), 0.9, WARM, 3.4, 9.5)
	light(Vector3(0, 3.6, -17.6), "#ff8a3c", 4.2, 9.0)
	halo(Vector3(0, 4.2, -19.8), "#ff8a3c", 5.0, 0.5)
	tentacle([Vector3(4.4, 0, -16), Vector3(3.8, 2.6, -17), Vector3(3.0, 4.6, -19), Vector3(1.0, 5.2, -20)], 0.4)
	mist(Vector3(0, 0.3, -6), Vector2(13, 28), "#e0e8ea", 0.15)
	gate("bt_drowned_fleet", Vector3(0, 0, -20.4), 0, "timber", [], "", "#ff8a3c")


## Cavern where every lost ship ended: hulls stacked round a walkway of wreckage.
func bt_drowned_fleet() -> void:
	_mood("heart", true, Color("#33201a"), 0.010, Color("#a07c6e"), 0.62, 1.6, Vector3(-40, 172, 0))
	water(Vector3(0, -1.2, -20), Vector2(110, 90), {"chop": 0.1, "foam": 0.3, "deep": Color("#1c0a08"), "crest": Color("#5a2414")})
	for index in 21:
		box("deck", Vector3(rng.randf_range(-0.2, 0.2), -0.12, 15.0 - index * 1.75), Vector3(6.8 + rng.randf_range(-0.5, 0.5), 0.2, 1.66), Vector3(0, rng.randf_range(-3, 3), 0))
	for side: float in [-1.0, 1.0]:
		tube("timber", [Vector3(side * 2.8, -0.4, 16), Vector3(side * 2.8, -0.4, -21)], 0.24, -1.0, 1, 7)
	for data: Array in [[-10.5, -1.4, 6.0, 72.0, 11.0, "paint", 14.0], [10.8, -1.2, 1.0, 104.0, 12.0, "paint_red", -12.0], [-11.5, -1.0, -9.0, 100.0, 13.0, "rust", 10.0], [11.5, -1.6, -14.0, 78.0, 13.0, "paint", -18.0], [-6.5, -1.5, -30.0, 40.0, 18.0, "paint_red", 8.0], [15.0, 2.0, -30.0, 130.0, 20.0, "rust", -24.0]]:
		place(Vector3(data[0], data[1], data[2]), data[3], func() -> void:
			place(Vector3.ZERO, 0, boat.bind(data[4], data[5]))
			post("timber", Vector3(0, 0.6, 0), 0.16, data[4] * 0.8)
			box("timber", Vector3(0, data[4] * 0.62, 0), Vector3(data[4] * 0.4, 0.14, 0.14), Vector3(0, 0, data[6]))
			sheet("cloth", Vector3(-data[4] * 0.18, data[4] * 0.6, 0), Vector3(data[4] * 0.18, data[4] * 0.6, 0), Vector3(-data[4] * 0.2, data[4] * 0.24, 0.3), Vector3(data[4] * 0.08, data[4] * 0.34, 0.2), Vector3(0, 0, 0.5), 0.1)
		)
	for side: float in [-1.0, 1.0]:
		for index in 4:
			tentacle([Vector3(side * 8.0, -2.0, 8.0 - index * 8.0), Vector3(side * 6.4, 3.4, 7.0 - index * 8.0), Vector3(side * 8.8, 7.0, 6.0 - index * 8.0), Vector3(side * 11.5, 6.2, 5.0 - index * 8.0)], 0.6)
			if index < 3:
				lamp(Vector3(side * 3.5, 1.9, 6.0 - index * 8.6 - side), WARM if index % 2 else "#ff8a3c", 3.8, 10.0, 0.22)
				post("timber", Vector3(side * 3.5, -0.4, 6.0 - index * 8.6 - side), 0.07, 2.2)
	for index in 9:
		rock("reef", Vector3(-34.0 + index * 8.5, 6.0, -52.0 + absf(index - 4.0) * 3.0), Vector3(12, 26, 10))
	halo(Vector3(0, 8.0, -40.0), "#ff7a34", 30.0, 0.7)
	light(Vector3(0, 4.0, -17.0), "#ff8a3c", 4.8, 12.0)
	mist(Vector3(0, -0.6, -12), Vector2(46, 44), "#d8704a", 0.22)
	gate("bt_last_tide", Vector3(0, 0, -20.8), 0, "stone", [], "reef", "#ff8a3c")
