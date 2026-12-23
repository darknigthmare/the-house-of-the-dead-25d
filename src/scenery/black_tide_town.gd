extends "res://src/scenery/black_tide_sets.gd"

## Places added to act I, and act II: the drowned town.

# --- Shared shells and furniture ----------------------------------------------

## Closed hall from the entrance to `end`: floor, walls, ceiling, pierced end wall, wall behind.
func hall(half: float, height: float, wall: String, floor_kind: String, ceiling: String, end: float, doors: Array, inside: String = "timber") -> void:
	var length := 16.0 - end
	var middle := (16.0 + end) * 0.5
	box(floor_kind, Vector3(0, -0.2, middle), Vector3(half * 2.0 + 0.6, 0.4, length + 0.6))
	for side: float in [-1.0, 1.0]:
		box(wall, Vector3(side * (half + 0.15), height * 0.5, middle), Vector3(0.3, height, length))
	if ceiling != "":
		box(ceiling, Vector3(0, height + 0.12, middle), Vector3(half * 2.0 + 0.6, 0.24, length))
	pierced_wall(wall, Vector3(0, height * 0.5, end), Vector3(half * 2.0 + 0.4, height, 0.4), doors)
	rear(wall, half * 2.0 + 0.4, height, inside)


## Closes the ends under a pitched roof.
func _gables(material: String, width: float, from: float, height: float, end: float) -> void:
	for z: float in [15.6, end]:
		box(material, Vector3(0, from + height * 0.5, z), Vector3(width, height, 0.3))


func skirting(half: float, material: String, end: float, levels: Array, thick: float = 0.12) -> void:
	for side: float in [-1.0, 1.0]:
		for level: float in levels:
			box(material, Vector3(side * (half - thick * 0.5), level, (16.0 + end) * 0.5), Vector3(thick, 0.16, 16.0 - end))


func column(at: Vector3, height: float, radius: float = 0.34, material: String = "ashlar") -> void:
	lathe(material, at, [Vector2(radius * 1.6, 0), Vector2(radius * 1.6, 0.25), Vector2(radius * 1.15, 0.45), Vector2(radius, 0.6), Vector2(radius * 0.88, height - 0.7), Vector2(radius * 1.2, height - 0.55), Vector2(radius * 1.7, height - 0.1), Vector2(radius * 1.7, height)], Vector3.ZERO, 14)


func chandelier(at: Vector3, radius: float = 1.0, energy: float = 3.6) -> void:
	tube("brass", [at, at - Vector3(0, 1.2, 0)], 0.035, -1.0, 1, 6)
	ring("brass", at - Vector3(0, 1.2, 0), radius, 0.05)
	ring("brass", at - Vector3(0, 0.85, 0), radius * 0.5, 0.04)
	for index in 9:
		var way := Vector3(0, 0, radius).rotated(Vector3.UP, TAU * index / 9.0)
		ball("light:%s:3.6" % WARM, at + way - Vector3(0, 0.98, 0), Vector3(0.08, 0.16, 0.08))
		if index % 3 == 0:
			tube("brass", [at + way - Vector3(0, 1.2, 0), at - Vector3(0, 0.35, 0)], 0.02, -1.0, 1, 5)
	halo(at - Vector3(0, 1.0, 0), WARM, radius * 4.4, 0.45)
	light(at - Vector3(0, 1.7, 0), WARM, energy, 10.0)


func chair(material: String = "wood") -> void:
	box(material, Vector3(0, 0.46, 0), Vector3(0.46, 0.06, 0.46))
	box(material, Vector3(0, 0.86, -0.21), Vector3(0.44, 0.5, 0.05), Vector3(-6, 0, 0))
	for x: float in [-0.19, 0.19]:
		for z: float in [-0.19, 0.19]:
			box(material, Vector3(x, 0.22, z), Vector3(0.05, 0.44, 0.05))


func dining_table(cloth: bool = true) -> void:
	lathe("wood", Vector3.ZERO, [Vector2(0.4, 0), Vector2(0.09, 0.12), Vector2(0.09, 0.7), Vector2(0.8, 0.74), Vector2(0.8, 0.8), Vector2(0.001, 0.8)], Vector3.ZERO, 18)
	if cloth:
		lathe("cloth", Vector3.ZERO, [Vector2(0.9, 0.42), Vector2(0.86, 0.8), Vector2(0.001, 0.83)], Vector3.ZERO, 12)
	for index in 3:
		place(Vector3(0, 0, 1.05).rotated(Vector3.UP, TAU * index / 3.0 + 0.5), rad_to_deg(TAU * index / 3.0 + 0.5) + rng.randf_range(-20, 20), chair)
	post("glass", Vector3(0.2, 0.83, 0.1), 0.05, 0.3, 0.02)
	lathe("paint_white", Vector3(-0.25, 0.83, 0.2), [Vector2(0.001, 0), Vector2(0.17, 0.03)], Vector3.ZERO, 12)


func shelving(width: float, height: float, stock: Array, material: String = "wood") -> void:
	for side: float in [-1.0, 1.0]:
		box(material, Vector3(side * width * 0.5, height * 0.5, 0), Vector3(0.08, height, 0.5))
	var level := 0.12
	while level < height:
		box(material, Vector3(0, level, 0), Vector3(width, 0.06, 0.5))
		var x := -width * 0.5 + 0.2
		while x < width * 0.5 - 0.15:
			if rng.randf() < 0.8:
				var tall := rng.randf_range(0.16, 0.42)
				if rng.randf() < 0.5:
					box(stock[rng.randi() % stock.size()], Vector3(x, level + tall * 0.5 + 0.03, 0.02), Vector3(0.24, tall, 0.3))
				else:
					post(stock[rng.randi() % stock.size()], Vector3(x, level + 0.03, 0.05), 0.1, tall, -1.0, Vector3.ZERO, 9)
			x += rng.randf_range(0.26, 0.4)
		level += 0.62


func gravestone(kind: int) -> void:
	match kind % 4:
		0:
			box("stone", Vector3(0, 0.55, 0), Vector3(0.75, 1.1, 0.16))
			post("stone", Vector3(0, 1.1, -0.08), 0.375, 0.16, -1.0, Vector3(90, 0, 0), 16)
		1:
			box("ashlar", Vector3(0, 0.2, 0), Vector3(0.9, 0.4, 0.6))
			box("ashlar", Vector3(0, 1.05, 0), Vector3(0.18, 1.5, 0.16))
			box("ashlar", Vector3(0, 1.35, 0), Vector3(0.85, 0.18, 0.16))
			ring("ashlar", Vector3(0, 1.35, 0), 0.3, 0.05, Vector3(90, 0, 0), 16)
		2:
			box("stone", Vector3(0, 0.3, -0.6), Vector3(1.0, 0.6, 2.0))
			box("ashlar", Vector3(0, 0.66, -0.6), Vector3(1.15, 0.12, 2.15), Vector3(0, 5, 0))
		_:
			lathe("stone", Vector3.ZERO, [Vector2(0.45, 0), Vector2(0.45, 0.4), Vector2(0.3, 0.45), Vector2(0.2, 2.0), Vector2(0.001, 2.35)], Vector3(0, 45, 0), 4)


func dead_tree(height: float) -> void:
	var trunk := [Vector3.ZERO, Vector3(0.15, height * 0.3, 0.1), Vector3(-0.1, height * 0.55, 0), Vector3(0.25, height * 0.8, -0.1)]
	tube("timber", trunk, height * 0.05, height * 0.022, 4, 8)
	for index in 9:
		var from := (trunk[2] as Vector3).lerp(trunk[3], index / 8.0) if index > 3 else (trunk[1] as Vector3).lerp(trunk[2], index / 3.0)
		var out := Vector3(0, 0, 1).rotated(Vector3.UP, index * 2.4)
		tube("timber", [from, from + out * height * 0.16 + Vector3(0, height * 0.09, 0), from + out * height * 0.3 + Vector3(0, height * 0.08, 0), from + out * height * 0.38 + Vector3(0, height * 0.2, 0)], height * 0.017, 0.012, 3, 5)


func container(color: String) -> void:
	box(color, Vector3(0, 1.3, 0), Vector3(2.4, 2.56, 6.0))
	for index in 14:
		for side: float in [-1.0, 1.0]:
			box(color, Vector3(side * 1.22, 1.3, -2.7 + index * 0.415), Vector3(0.08, 2.3, 0.2))
	for x: float in [-1.15, 1.15]:
		for z: float in [-2.95, 2.95]:
			box("iron", Vector3(x, 1.3, z), Vector3(0.16, 2.62, 0.16))
	for x: float in [-0.75, -0.3, 0.3, 0.75]:
		post("iron", Vector3(x, 0.1, 3.05), 0.035, 2.4, -1.0, Vector3.ZERO, 6)
	box("paint_white", Vector3(0, 1.9, 3.03), Vector3(1.3, 0.35, 0.03))


func shop(width: float, height: float, body: String, sign_color: String, lit: bool) -> void:
	house(width, height, body, 0.35, "paint")
	box("panel", Vector3(0, 1.5, 0.12), Vector3(width * 0.86, 3.0, 0.2))
	box("light:#ffc070:%.2f" % (1.5 if lit else 0.2), Vector3(-width * 0.12, 1.55, 0.24), Vector3(width * 0.5, 1.7, 0.05))
	for bar in 4:
		box("timber", Vector3(-width * 0.37 + bar * width * 0.167, 1.55, 0.28), Vector3(0.07, 1.8, 0.06))
	box("wood", Vector3(width * 0.3, 1.2, 0.24), Vector3(0.95, 2.3, 0.06))
	box(sign_color, Vector3(0, 3.05, 0.35), Vector3(width * 0.84, 0.5, 0.14))
	sheet(sign_color, Vector3(-width * 0.42, 2.85, 0.3), Vector3(width * 0.2, 2.85, 0.3), Vector3(-width * 0.42, 2.35, 1.5), Vector3(width * 0.2, 2.35, 1.5), Vector3(0, -0.08, 0), 0.04)
	if lit:
		halo(Vector3(-width * 0.12, 1.6, 0.9), WARM, 4.6, 0.35)


# --- Act I, continued ----------------------------------------------------------

## Customs hall: a counter under a great clock, scales, seized goods; one way out per side.
func bt_customs_house() -> void:
	_mood("warm_room", false, Color("#2b2c2a"), 0.012, Color("#8f8672"), 0.58, 1.5, Vector3(-38, 112, 0))
	hall(7.2, 6.2, "plaster", "tile", "", -20.0, [-3.4, 3.4])
	box("panel", Vector3(0, 6.4, -2), Vector3(15, 0.3, 37))
	skirting(7.2, "panel", -20.0, [0.1, 1.5, 5.7], 0.2)
	for side: float in [-1.0, 1.0]:
		for index in 5:
			var z := 11.0 - index * 6.4
			column(Vector3(side * 6.3, 0, z), 6.2, 0.36, "ashlar")
			box("timber", Vector3(0, 6.05, z), Vector3(14.4, 0.4, 0.45))
			if index < 4:
				place(Vector3(side * 6.75, 0, z - 3.2), -side * 90.0, shelving.bind(4.6, 3.4, ["paint_red", "cloth", "brass", "oilskin", "wood"]))
				if side > 0.0:
					shaft(Vector3(6.9, 5.3, z - 3.2), Vector3(-1.5, 0.1, z - 5.4), 1.6, 3.0, "#cfd8d0", 0.13)
				place(Vector3(side * 7.0, 4.75, z - 3.2), -side * 90.0, window.bind(Vector3.ZERO, Vector2(2.2, 1.5), false, "timber"))
	# Counters along the lane, brass grilles on top.
	for side: float in [-1.0, 1.0]:
		box("panel", Vector3(side * 4.4, 0.55, -4.6), Vector3(0.9, 1.1, 9.0))
		box("wood", Vector3(side * 4.4, 1.13, -4.6), Vector3(1.1, 0.08, 9.2))
		for index in 12:
			post("brass", Vector3(side * 4.75, 1.16, -0.4 - index * 0.76), 0.02, 0.9, -1.0, Vector3.ZERO, 5)
		tube("brass", [Vector3(side * 4.75, 2.06, 0), Vector3(side * 4.75, 2.06, -9.1)], 0.03, -1.0, 1, 6)
		place(Vector3(side * 4.7, 0, 4.4), 14 * side, cargo.bind(5))
		place(Vector3(side * 4.8, 0, -13.2), -20 * side, cargo.bind(4))
	# Beam scale.
	place(Vector3(-4.3, 1.17, -2.4), 80, func() -> void:
		post("brass", Vector3.ZERO, 0.05, 0.8)
		box("brass", Vector3(0, 0.8, 0), Vector3(1.0, 0.05, 0.05), Vector3(0, 0, 9))
		for x: float in [-0.48, 0.48]:
			lathe("brass", Vector3(x, 0.32 + x * 0.16, 0), [Vector2(0.001, 0), Vector2(0.2, 0.06)], Vector3.ZERO, 12)
			tube("brass", [Vector3(x, 0.38 + x * 0.16, 0.15), Vector3(x, 0.8 + x * 0.16, 0)], 0.01, -1.0, 1, 4)
	)
	# Clock and coat of arms between the two doors.
	box("ashlar", Vector3(0, 3.0, -19.6), Vector3(2.6, 6.0, 0.5))
	_round_window(Vector3(0, 4.3, -19.3), 1.0, "#f2e4b8", 1.6, "brass")
	box("iron", Vector3(0.2, 4.5, -19.1), Vector3(0.07, 0.75, 0.04), Vector3(0, 0, -28))
	box("iron", Vector3(-0.15, 4.15, -19.1), Vector3(0.07, 0.5, 0.04), Vector3(0, 0, -50))
	tube("brass", [Vector3(-0.5, 2.1, -19.2), Vector3(0.5, 1.3, -19.2)], 0.05)
	tube("brass", [Vector3(0.5, 2.1, -19.2), Vector3(-0.5, 1.3, -19.2)], 0.05)
	hanging_lamp(Vector3(-2.2, 6.0, 5.0), 2.0, WARM, 3.6, 10.0)
	hanging_lamp(Vector3(2.2, 6.0, -3.5), 2.0, WARM, 3.6, 10.0)
	hanging_lamp(Vector3(-2.2, 6.0, -12.0), 2.0, WARM, 3.6, 10.0)
	for side: float in [-1.0, 1.0]:
		_lever_stand(Vector3(side * 2.4, 0, -10.75))
		light(Vector3(side * 3.4, 3.4, -17.5), COLD if side < 0.0 else WARM, 3.4, 7.0)
	mist(Vector3(0, 0.3, -8), Vector2(12, 26), "#c9b48a", 0.08)
	gate("bt_container_yard", Vector3(-3.4, 0, -19.8), 0, "iron", [Vector3(-0.4, 1.7, -9.0)], "", "#cfeaf2")
	gate("bt_ice_house", Vector3(3.4, 0, -19.8), 0, "timber", [Vector3(0.4, 1.7, -9.0)], "", WARM)


## Canyon of stacked containers under a gantry crane.
func bt_container_yard() -> void:
	_mood("harbor", true, Color("#2a434e"), 0.012, Color("#7490a0"), 0.6, 1.8, Vector3(-36, 152, 0), 0.8)
	_sea(-3.0, 0.4, 0.8)
	box("cobble", Vector3(0, -0.4, -10), Vector3(34, 0.8, 58))
	var paints := ["paint_red", "paint", "rust", "paint_white", "plate"]
	for side: float in [-1.0, 1.0]:
		for index in 6:
			var z := 12.5 - index * 6.6
			var levels: int = [3, 2, 4, 2, 3, 3][(index + (2 if side > 0.0 else 0)) % 6]
			for level in levels:
				place(Vector3(side * (5.6 + rng.randf_range(-0.12, 0.25)), level * 2.6, z), rng.randf_range(-2, 2), container.bind(paints[(index + level + (1 if side > 0.0 else 3)) % 5]))
			place(Vector3(side * 9.0, 0, z), 0, container.bind(paints[(index * 2) % 5]))
			place(Vector3(side * 9.0, 2.6, z), 0, container.bind(paints[(index * 3 + 1) % 5]))
	# Rail lines set into the ground.
	for x: float in [-1.5, 1.5]:
		box("iron", Vector3(x, 0.02, -8), Vector3(0.1, 0.06, 50))
	# Gantry across the lane, its hook hanging.
	for z: float in [-3.0, -21.0]:
		for side: float in [-1.0, 1.0]:
			girder(Vector3(side * 7.4, 0, z), Vector3(side * 7.0, 15.0, z), 0.7, "paint_red")
		girder(Vector3(-7.4, 15.0, z), Vector3(7.4, 15.0, z), 0.9, "paint_red")
	for x: float in [-1.6, 1.6]:
		girder(Vector3(x, 15.2, 4), Vector3(x, 15.2, -28), 0.6, "paint_red")
	moving(Vector3(0, 14.6, -14), 0, "sway", 0.5, Vector3(0.6, 0, 1), func() -> void:
		for x: float in [-0.6, 0.6]:
			tube("iron", [Vector3(x, 0, 0), Vector3(x * 0.4, -5.6, 0)], 0.04, -1.0, 1, 5)
		box("paint_red", Vector3(0, -5.9, 0), Vector3(2.4, 0.5, 1.4))
	)
	for data: Array in [[-4.1, 5.5, "#cfeaf2"], [4.1, -3.0, "#cfeaf2"], [-4.1, -11.5, "#ff6a48"]]:
		box("iron", Vector3(data[0], 4.6, data[1]), Vector3(0.5, 0.2, 0.4))
		lamp(Vector3(data[0] * 0.95, 4.4, data[1]), data[2], 4.0, 11.0, 0.24)
		shaft(Vector3(data[0] * 0.95, 4.3, data[1]), Vector3(data[0] * 0.3, 0, data[1] - 1.0), 0.4, 3.6, data[2], 0.14)
	for spot: Vector3 in [Vector3(3.7, 0, 3.4), Vector3(-3.7, 0, -7.0)]:
		place(spot, 20, cargo.bind(4))
	place(Vector3(-14, -1, -44), 200, crane.bind(17.0, 10.0))
	place(Vector3(16, -1, -52), 160, crane.bind(20.0, 11.0))
	place(Vector3(6, 0, -74), 0, lighthouse.bind(28.0))
	mist(Vector3(0, 0.3, -10), Vector2(16, 34), "#a9c4cf", 0.18)
	gate("bt_ferry_deck", Vector3(0, 0, -21.5), 0, "iron", [], "plate", "#cfeaf2")


## Ice house: blue walls of stacked ice, hooks and frozen catch.
func bt_ice_house() -> void:
	_mood("cold_room", false, Color("#26404c"), 0.016, Color("#86aebc"), 0.62, 1.4, Vector3(-46, 60, 0))
	hall(6.4, 5.6, "wood", "tile", "wood", -20.0, [0.0])
	for side: float in [-1.0, 1.0]:
		for index in 13:
			var z := 13.6 - index * 2.4
			var levels := rng.randi_range(2, 5)
			for level in levels:
				var size := Vector3(1.5, 0.78, 2.2)
				var at := Vector3(side * (5.6 - rng.randf_range(0.0, 0.25)), 0.4 + level * 0.8, z)
				box("limewash" if rng.randf() < 0.75 else "light:#7fc4da:0.4", at, size * 0.98, Vector3(0, rng.randf_range(-4, 4), 0))
		for index in 6:
			post("timber", Vector3(side * 4.5, 0, 12.0 - index * 5.6), 0.16, 5.6, -1.0, Vector3.ZERO, 8)
		tube("iron", [Vector3(side * 2.9, 4.7, 15), Vector3(side * 2.9, 4.7, -19)], 0.06, -1.0, 1, 6)
		for index in 9:
			var at := Vector3(side * 2.9, 4.7, 8.0 - index * 3.0 - (1.4 if side > 0.0 else 0.0))
			chain(at, at - Vector3(0, 0.7, 0), 0.0, 0.1)
			if index % 3 != 1:
				# Big frozen fish hanging head down, above eye level.
				lathe("glass" if index % 2 else "paint_white", at - Vector3(0, 2.0, 0), [Vector2(0.001, 0), Vector2(0.16, 0.25), Vector2(0.24, 0.7), Vector2(0.08, 1.2), Vector2(0.22, 1.35)], Vector3.ZERO, 10)
	for index in 6:
		box("timber", Vector3(0, 5.35, 12.0 - index * 5.6), Vector3(12.8, 0.36, 0.36))
		for icicle in 7:
			lathe("light:#a8dcee:0.35", Vector3(rng.randf_range(-4.2, 4.2), 5.2, 12.0 - index * 5.6 + 0.25), [Vector2(0.07, 0), Vector2(0.001, -rng.randf_range(0.3, 0.9))], Vector3.ZERO, 6)
	for index in 3:
		hanging_lamp(Vector3([-1.6, 1.6, -1.6][index], 5.4, 6.0 - index * 8.0), 1.4, "#cfeef8", 3.8, 10.5)
	place(Vector3(3.9, 0, 1.6), 82, table.bind(2.6, 1.0))
	for index in 4:
		fish(Vector3(3.9, 0.97, 0.6 + index * 0.6), 90)
	box("light:#8fd4e8:0.7", Vector3(0, 4.2, -19.7), Vector3(5.0, 1.3, 0.1))
	for bar in 7:
		box("timber", Vector3(-2.5 + bar * 0.83, 4.2, -19.6), Vector3(0.1, 1.4, 0.1))
	shaft(Vector3(0, 4.2, -19.4), Vector3(0, 0.2, -10), 4.0, 5.4, "#a8dcee", 0.18)
	mist(Vector3(0, 0.25, -6), Vector2(10, 32), "#cfeaf2", 0.3)
	gate("bt_ferry_deck", Vector3(0, 0, -19.8), 0, "timber", [], "", "#cfeef8")


## First-class saloon: gilt columns, set tables, a small stage, the sea at the windows.
func bt_ferry_saloon() -> void:
	_mood("warm_room", false, Color("#2c251c"), 0.011, Color("#a18463"), 0.5, 1.2, Vector3(-30, 118, 0))
	hall(7.6, 4.8, "limewash", "wood", "panel", -21.0, [0.0])
	box("carpet", Vector3(0, 0.02, -2.5), Vector3(4.4, 0.05, 36))
	skirting(7.6, "panel", -21.0, [0.35, 0.7, 1.05], 0.2)
	skirting(7.6, "brass", -21.0, [1.24, 4.5], 0.08)
	for side: float in [-1.0, 1.0]:
		for index in 6:
			var z := 11.6 - index * 5.8
			column(Vector3(side * 4.0, 0, z), 4.8, 0.2, "brass")
			if index < 6:
				_porthole_wall(Vector3(side * 7.55, 2.6, z - 2.9), -side * 90.0)
			place(Vector3(side * 5.7, 0, z - 2.6), rng.randf_range(0, 90), dining_table.bind(index != 2))
		sheet("carpet", Vector3(side * 5.6, 4.7, -20.4), Vector3(side * 2.2, 4.7, -20.4), Vector3(side * 5.4, 0.1, -20.3), Vector3(side * 3.6, 0.1, -20.3), Vector3.ZERO, 0.1, 16, 6)
	for index in 8:
		box("brass", Vector3(0, 4.72, 13.0 - index * 4.6), Vector3(15.0, 0.14, 0.2))
	chandelier(Vector3(0, 4.8, 6.0), 1.0)
	chandelier(Vector3(0, 4.8, -13.0), 1.0)
	# Tipped tables: somebody made a stand here.
	place(Vector3(3.2, 0.7, 0.5), 30, func() -> void:
		lathe("wood", Vector3.ZERO, [Vector2(0.8, 0), Vector2(0.8, 0.07), Vector2(0.001, 0.07)], Vector3(80, 0, 0), 18)
	)
	# Bandstand piano.
	place(Vector3(-5.2, 0, -17.6), 40, func() -> void:
		box("panel", Vector3(0, 0.75, 0), Vector3(1.8, 1.3, 0.7))
		box("bone", Vector3(0, 0.82, 0.42), Vector3(1.5, 0.05, 0.22))
		for index in 14:
			box("iron", Vector3(-0.68 + index * 0.104, 0.86, 0.37), Vector3(0.045, 0.04, 0.12))
		place(Vector3(0, 0, 1.0), 180, chair)
	)
	candles(Vector3(-5.2, 1.42, -17.7), 5, 2.4)
	light(Vector3(5.0, 2.6, -17.0), WARM, 3.0, 8.0)
	light(Vector3(-5.0, 2.4, -3.0), COLD, 2.4, 8.0, false)
	mist(Vector3(0, 0.3, -8), Vector2(13, 28), "#d8b88a", 0.08)
	gate("bt_ferryman_battle", Vector3(0, 0, -20.8), 0, "timber")


func _porthole_wall(at: Vector3, yaw: float) -> void:
	place(at, yaw, func() -> void:
		box("light:#6f9fb0:0.8", Vector3(0, 0, 0.04), Vector3(2.3, 1.5, 0.05))
		for bar: float in [-1.15, 0.0, 1.15]:
			box("brass", Vector3(bar, 0, 0.09), Vector3(0.09, 1.6, 0.08))
		for bar: float in [-0.76, 0.76]:
			box("brass", Vector3(0, bar, 0.09), Vector3(2.4, 0.09, 0.08))
	)


# --- Act II: the drowned town ---------------------------------------------------

## Market square under a hand of water: shops, a dry fountain, the belfry ahead.
func bt_drowned_square() -> void:
	_mood("harbor", true, Color("#2c4149"), 0.011, Color("#7d8f98"), 0.62, 1.7, Vector3(-34, 158, 0), 0.9)
	box("cobble", Vector3(0, -0.5, -12), Vector3(30, 1.0, 64))
	water(Vector3(0, 0.025, -12), Vector2(30, 60), {"chop": 0.012, "foam": 0.1, "deep": Color("#0c1a1e"), "crest": Color("#2f4c52")})
	var fronts := [["plaster", "paint_red"], ["brick", "paint"], ["limewash", "oilskin"], ["stone", "carpet"], ["plaster", "paint_white"]]
	for side: float in [-1.0, 1.0]:
		for index in 5:
			var look: Array = fronts[(index + (2 if side > 0.0 else 0)) % 5]
			place(Vector3(side * 7.4, 0, 12.0 - index * 7.0), -side * 90.0, shop.bind(6.8, 5.6 + (index * 7 % 4) * 0.9, look[0], look[1], (index + int(side > 0.0)) % 2 == 0))
		for z: float in [6.0, -6.0]:
			place(Vector3(side * 5.0, 0, z), -side * 90.0, street_lamp.bind(3.6))
		place(Vector3(side * 4.7, 0, -1.0), 30, cargo.bind(3))
	# Fountain: a bronze net-mender, off the lane.
	place(Vector3(-5.0, 0, -13.5), 0, func() -> void:
		lathe("ashlar", Vector3.ZERO, [Vector2(1.7, 0), Vector2(1.7, 0.6), Vector2(1.45, 0.6), Vector2(1.45, 0.3), Vector2(0.001, 0.3)], Vector3.ZERO, 8)
		column(Vector3(0, 0.2, 0), 1.5, 0.3)
		lathe("brass", Vector3(0, 1.7, 0), [Vector2(0.4, 0), Vector2(0.3, 0.8), Vector2(0.34, 1.2), Vector2(0.12, 1.45), Vector2(0.17, 1.7), Vector2(0.001, 1.85)], Vector3.ZERO, 12)
	)
	# Overturned cart and strung bunting.
	place(Vector3(4.4, 0.5, -10.0), 50, func() -> void:
		box("wood", Vector3.ZERO, Vector3(2.4, 0.12, 1.3), Vector3(28, 0, 0))
		for x: float in [-0.8, 0.8]:
			ring("wood", Vector3(x, 0.1, 0.7), 0.5, 0.05, Vector3(60, 0, 0), 16)
	)
	for index in 3:
		var z := 5.0 - index * 8.0
		tube("rope", [Vector3(-6.6, 5.0, z), Vector3(0, 4.2, z - 1.0), Vector3(6.6, 5.0, z - 2.0)], 0.018)
		for flag in 10:
			var t := (flag + 1) / 11.0
			box(["paint_red", "cloth", "oilskin"][flag % 3], Vector3(lerpf(-6.6, 6.6, t), 4.72 - sin(t * PI) * 0.62, z - 2.0 * t), Vector3(0.32, 0.36, 0.02), Vector3(0, 0, 45))
	# Belfry over the roofs, on the axis.
	place(Vector3(0, 0, -52), 0, belfry.bind(27.0))
	place(Vector3(-13, 0, -44), 14, village.bind(4, 18.0))
	place(Vector3(14, 0, -44), -14, village.bind(4, 18.0))
	mist(Vector3(0, 0.3, -12), Vector2(18, 40), "#a4bcc4", 0.17)
	gate("bt_hotel", Vector3(-2.3, 0, -20.0), 10, "timber", [Vector3(-0.6, 1.7, -9.0)], "brick", WARM)
	gate("bt_cannery", Vector3(2.3, 0, -20.0), -10, "iron", [Vector3(0.6, 1.7, -9.0)], "plate", GREEN)


func belfry(height: float) -> void:
	box("stone", Vector3(0, height * 0.38, 0), Vector3(6.4, height * 0.76, 6.4))
	for level: float in [0.2, 0.45, 0.74]:
		box("ashlar", Vector3(0, height * level, 0), Vector3(7.0, 0.5, 7.0))
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			box("ashlar", Vector3(x * 2.9, height * 0.83, z * 2.9), Vector3(0.9, height * 0.17, 0.9))
			lathe("slate", Vector3(x * 2.9, height * 0.93, z * 2.9), [Vector2(0.7, 0), Vector2(0.001, 2.4)], Vector3.ZERO, 8)
	lathe("brass", Vector3(0, height * 0.79, 0), [Vector2(1.5, 0), Vector2(1.0, 0.8), Vector2(0.8, 1.9), Vector2(0.001, 2.4)], Vector3.ZERO, 18)
	lathe("slate", Vector3(0, height * 0.92, 0), [Vector2(4.9, 0), Vector2(2.4, 3.6), Vector2(0.001, 11.0)], Vector3(0, 45, 0), 4)
	_round_window(Vector3(0, height * 0.6, 3.3), 1.5, "#ffd890", 2.4)
	halo(Vector3(0, height * 0.82, 3.5), "#7ff0d0", 12.0, 0.55)


## Grand Hotel lobby: twin stair, reception, lift cage, luggage afloat.
func bt_hotel() -> void:
	_mood("warm_room", false, Color("#2c241d"), 0.012, Color("#9a7f60"), 0.6, 1.3, Vector3(-34, 120, 0))
	hall(8.2, 7.4, "panel", "tile", "plaster", -20.6, [0.0])
	box("carpet", Vector3(0, 0.02, -3), Vector3(4.0, 0.05, 34))
	for side: float in [-1.0, 1.0]:
		for index in 5:
			var z := 11.0 - index * 5.6
			column(Vector3(side * 5.0, 0, z), 3.9, 0.3, "tile")
		# Gallery on columns, balustrade.
		box("panel", Vector3(side * 6.7, 4.05, -3.0), Vector3(3.6, 0.34, 34))
		place(Vector3(side * 5.0, 4.2, -3.0), 90, rail.bind(34.0, "brass"))
		for index in 6:
			place(Vector3(side * 8.1, 0, 10.0 - index * 5.4), -side * 90.0, func() -> void:
				box("wood", Vector3(0, 1.15, 0.03), Vector3(1.1, 2.3, 0.08))
				box("brass", Vector3(0.36, 1.1, 0.1), Vector3(0.07, 0.07, 0.07))
				box("wood", Vector3(0, 5.4, 0.03), Vector3(1.1, 2.2, 0.08))
				ball("light:%s:3.0" % WARM, Vector3(1.4, 2.3, 0.16), Vector3(0.14, 0.24, 0.14))
				halo(Vector3(1.4, 2.3, 0.3), WARM, 1.8, 0.4)
			)
		# Stairs rising along the end wall.
		place(Vector3(side * 6.4, 0, -14.6), 0, stairs.bind(18, 2.6, 0.225, 0.3, "tile"))
	# Reception, keys, bell.
	place(Vector3(-4.2, 0, -6.6), 78, func() -> void:
		box("panel", Vector3(0, 0.58, 0), Vector3(3.8, 1.16, 0.8))
		box("tile", Vector3(0, 1.2, 0), Vector3(4.0, 0.08, 1.0))
		lathe("brass", Vector3(1.1, 1.24, 0.1), [Vector2(0.13, 0), Vector2(0.1, 0.07), Vector2(0.001, 0.12)], Vector3.ZERO, 12)
		box("cloth", Vector3(-0.4, 1.27, 0.05), Vector3(0.7, 0.05, 0.5), Vector3(0, 8, 0))
	)
	lamp(Vector3(-4.2, 1.75, -5.4), WARM, 2.8, 7.5)
	# Lift cage.
	place(Vector3(4.6, 0, -9.4), -90, func() -> void:
		for index in 9:
			post("brass", Vector3(-1.1 + index * 0.275, 0, 0.8), 0.025, 3.4, -1.0, Vector3.ZERO, 5)
		for level: float in [0.1, 1.2, 2.4, 3.4]:
			box("brass", Vector3(0, level, 0.8), Vector3(2.3, 0.07, 0.07))
		box("panel", Vector3(0, 1.7, -0.5), Vector3(2.2, 3.4, 0.1))
		lathe("brass", Vector3(0, 3.6, 0.8), [Vector2(0.55, 0), Vector2(0.55, 0.06), Vector2(0.001, 0.06)], Vector3(90, 0, 0), 16)
	)
	for spot: Vector3 in [Vector3(3.9, 0, 2.6), Vector3(-3.9, 0, 4.4), Vector3(4.0, 0, -3.6)]:
		place(spot, rng.randf_range(0, 80), func() -> void:
			for level in 3:
				box(["carpet", "wood", "oilskin"][level], Vector3(0, 0.22 + level * 0.4, 0), Vector3(0.95 - level * 0.14, 0.38, 0.5), Vector3(0, level * 14.0, 0))
				for strap: float in [-0.25, 0.25]:
					box("brass", Vector3(strap, 0.22 + level * 0.4, 0.26 - level * 0.01), Vector3(0.06, 0.4, 0.02), Vector3(0, level * 14.0, 0))
		)
	chandelier(Vector3(0, 7.3, 4.0), 1.6, 5.0)
	chandelier(Vector3(0, 7.3, -11.0), 1.6, 5.0)
	_round_window(Vector3(0, 5.6, -20.3), 1.5, "#8fc4d0", 1.0, "brass")
	light(Vector3(0, 3.0, -17.8), COLD, 3.0, 8.0)
	mist(Vector3(0, 0.25, -7), Vector2(13, 28), "#caa67a", 0.09)
	gate("bt_cemetery", Vector3(0, 0, -20.4), 0, "timber")


## Cannery: a belt that still runs, presses, a wall of tins.
func bt_cannery() -> void:
	_mood("cold_room", false, Color("#1d3230"), 0.016, Color("#6f8f84"), 0.56, 1.4, Vector3(-50, 66, 0))
	hall(7.6, 6.4, "brick", "plate", "", -20.6, [0.0], "iron")
	_gables("brick", 15.6, 6.4, 1.4, -20.6)
	for index in 8:
		var z := 13.0 - index * 4.8
		girder(Vector3(-7.6, 5.6, z), Vector3(0, 7.4, z), 0.34)
		girder(Vector3(7.6, 5.6, z), Vector3(0, 7.4, z), 0.34)
		for side: float in [-1.0, 1.0]:
			box("rust", Vector3(side * 3.9, 6.65, z - 2.4), Vector3(7.9, 0.08, 4.7), Vector3(0, 0, -side * 13.4))
			girder(Vector3(side * 7.2, 0, z), Vector3(side * 7.2, 5.8, z), 0.34)
	for side: float in [-1.0, 1.0]:
		# Canning lines, tins in single file.
		box("iron", Vector3(side * 4.9, 0.9, -3.5), Vector3(1.1, 0.12, 25))
		for index in 9:
			for x: float in [-0.45, 0.45]:
				box("iron", Vector3(side * 4.9 + x, 0.42, 8.0 - index * 2.9), Vector3(0.1, 0.84, 0.1))
		for index in 34:
			post("brass" if index % 5 else "paint_red", Vector3(side * 4.9 + rng.randf_range(-0.06, 0.06), 0.97, 8.4 - index * 0.72), 0.13, 0.17, -1.0, Vector3.ZERO, 10)
		for z: float in [4.6, -4.0, -12.4]:
			place(Vector3(side * 5.0, 0, z - (2.0 if side > 0.0 else 0.0)), -side * 90.0, func() -> void:
				box("paint", Vector3(0, 2.4, -0.5), Vector3(1.7, 2.4, 1.0))
				box("iron", Vector3(0, 1.35, 0), Vector3(1.2, 0.3, 1.0))
				post("brass", Vector3(0, 1.4, 0), 0.12, 0.8)
				gauge(Vector3(0.5, 2.9, 0.03), 0.3)
				gauge(Vector3(-0.5, 2.9, 0.03), 0.3)
			)
			flywheel(Vector3(side * 6.6, 2.7, z - 1.4 - (2.0 if side > 0.0 else 0.0)), 90, 0.95, 1.2 * side)
		pipe([Vector3(side * 6.9, 4.6, 15), Vector3(side * 6.9, 4.6, -20)], 0.2)
	# Pyramids of tins at the end.
	for side: float in [-1.0, 1.0]:
		for row in 7:
			for index in 7 - row:
				post(["brass", "paint_red", "paint_white"][(row + index) % 3], Vector3(side * 4.4 + (index - (6 - row) * 0.5) * 0.42, row * 0.42, -18.6), 0.2, 0.4, -1.0, Vector3.ZERO, 12)
	# Great sign of the house: a tin sardine.
	place(Vector3(0, 4.7, -20.2), 0, func() -> void:
		ball("paint", Vector3.ZERO, Vector3(5.2, 1.3, 0.3))
		sheet("paint", Vector3(2.3, 0.1, 0), Vector3(3.6, 0.9, 0), Vector3(2.3, -0.1, 0), Vector3(3.6, -0.9, 0))
		ball("light:#c9ff8a:3.0", Vector3(-1.9, 0.18, 0.16), Vector3.ONE * 0.22)
	)
	for index in 4:
		hanging_lamp(Vector3([-2.0, 2.0][index % 2], 6.6, 7.0 - index * 7.0), 2.4, "#c4f0dc" if index != 2 else "#ff6a48", 3.6, 10.0)
	for index in 3:
		shaft(Vector3(3.0, 6.6, 4.0 - index * 8.0), Vector3(-1.0, 0.1, 2.0 - index * 8.0), 0.8, 2.6, "#a4dcd0", 0.16)
	light(Vector3(0, 3.6, -17.6), GREEN, 3.4, 9.0)
	mist(Vector3(0, 0.3, -6), Vector2(12, 30), "#a4c8bc", 0.14)
	gate("bt_cemetery", Vector3(0, 0, -20.4), 0, "iron", [], "", GREEN)


## Cemetery on the hill: leaning stones, bare trees, two ways: down, or under glass.
func bt_cemetery() -> void:
	_mood("dead_light", true, Color("#2e3f3f"), 0.014, Color("#7d9088"), 0.6, 1.9, Vector3(-32, 204, 0), 0.4)
	box("rock", Vector3(0, -0.5, -12), Vector3(60, 1.0, 66))
	for index in 17:
		box("cobble", Vector3(rng.randf_range(-0.15, 0.15), 0.0, 15.0 - index * 2.2), Vector3(3.4 + rng.randf_range(-0.4, 0.4), 0.08, 2.1), Vector3(0, rng.randf_range(-4, 4), 0))
	for row in 11:
		for side: float in [-1.0, 1.0]:
			for line in 3:
				if rng.randf() < 0.86:
					place(Vector3(side * (4.2 + line * 2.3 + rng.randf_range(-0.3, 0.3)), -0.05, 11.0 - row * 2.8 + rng.randf_range(-0.4, 0.4)), rng.randf_range(-14, 14) + (0.0 if rng.randf() < 0.8 else 180.0), gravestone.bind(rng.randi()))
	for data: Array in [[-6.8, 6.5, 6.5], [7.6, 0.5, 7.5], [-7.8, -9.0, 8.0], [7.0, -15.5, 6.5], [-12.0, -2.0, 9.0], [13.0, -10.0, 9.0]]:
		place(Vector3(data[0], 0, data[1]), data[1] * 31.0, dead_tree.bind(data[2]))
	for side: float in [-1.0, 1.0]:
		for index in 5:
			var z := 7.0 - index * 5.6
			post("iron", Vector3(side * 2.9, 0, z), 0.04, 1.5)
			if index % 2 == (0 if side > 0.0 else 1):
				lamp(Vector3(side * 2.9, 1.62, z), WARM if index < 3 else GREEN, 3.4, 9.0, 0.2)
	# Mausoleum with a kneeling figure.
	place(Vector3(-8.6, 0, -17.0), 34, func() -> void:
		box("ashlar", Vector3(0, 1.9, -1.5), Vector3(4.4, 3.8, 3.6))
		for x: float in [-1.7, -0.6, 0.6, 1.7]:
			column(Vector3(x, 0.2, 0.7), 3.3, 0.2)
		box("ashlar", Vector3(0, 0.1, 0.5), Vector3(5.0, 0.24, 2.0))
		lathe("ashlar", Vector3(0, 3.7, -0.6), [Vector2(3.6, 0), Vector2(3.5, 0.3), Vector2(0.001, 1.7)], Vector3(0, 45, 0), 4)
		box("iron", Vector3(0, 1.4, 0.32), Vector3(1.2, 2.6, 0.08))
	)
	_lever_stand(Vector3(2.4, 0, -10.75))
	shore(Vector3(-30, -1, -46), Vector3(30, -1, -46), 14, 8.0)
	place(Vector3(12, 1, -56), 0, belfry.bind(24.0))
	place(Vector3(-30, 4, -80), 0, lighthouse.bind(30.0))
	for index in 4:
		mist(Vector3(rng.randf_range(-3, 3), 0.35 + index * 0.25, 4.0 - index * 7.0), Vector2(32, 16), "#a8bcb0", 0.22)
	gate("bt_crypt", Vector3(-2.3, 0, -20.0), 10, "stone", [Vector3(-0.4, 1.7, -9.0)], "ashlar", GREEN)
	gate("bt_glasshouse", Vector3(2.3, 0, -20.0), -10, "iron", [Vector3(0.3, 1.7, -9.0)], "paint", "#d8f0c8")


## Crypt: niches of bones, sarcophagi, low vaults.
func bt_crypt() -> void:
	_mood("warm_room", false, Color("#221f1c"), 0.02, Color("#84765f"), 0.52, 0.0)
	hall(5.8, 4.6, "stone", "cobble", "stone", -20.4, [0.0], "stone")
	for index in 8:
		var z := 13.4 - index * 4.6
		arch("ashlar", Vector3(0, 0, z), 9.0, 4.4, 0.6, 0.8, 13)
		for side: float in [-1.0, 1.0]:
			if index < 7:
				# Niches stacked with skulls.
				for level in 3:
					var at := Vector3(side * 5.5, 0.75 + level * 1.0, z - 2.3)
					box("iron", at, Vector3(0.5, 0.76, 2.8))
					box("ashlar", at + Vector3(-side * 0.1, -0.45, 0), Vector3(0.7, 0.14, 3.1))
					for skull in 6:
						if rng.randf() < 0.85:
							ball("bone", at + Vector3(-side * 0.24, -0.2, -1.1 + skull * 0.44), Vector3(0.26, 0.28, 0.3))
							ball("iron", at + Vector3(-side * 0.38, -0.18, -1.17 + skull * 0.44), Vector3(0.05, 0.07, 0.07))
							ball("iron", at + Vector3(-side * 0.38, -0.18, -1.03 + skull * 0.44), Vector3(0.05, 0.07, 0.07))
	for spot: Array in [[-3.9, 4.0], [3.9, -1.4], [-3.9, -7.0], [3.9, -12.6]]:
		place(Vector3(spot[0], 0, spot[1]), 90, func() -> void:
			box("ashlar", Vector3(0, 0.4, 0), Vector3(2.5, 0.8, 1.0))
			box("stone", Vector3(0, 0.88, 0.12), Vector3(2.6, 0.16, 1.1), Vector3(0, rng.randf_range(-9, 9), 0))
			ball("stone", Vector3(-0.9, 1.05, 0.1), Vector3(0.34, 0.3, 0.3))
			ball("stone", Vector3(0.1, 1.02, 0.1), Vector3(1.6, 0.34, 0.5))
		)
	for index in 5:
		candles(Vector3([-3.2, 3.2][index % 2], 0.02, 6.6 - index * 5.2), 7, 3.2 if index < 5 else 0.0)
	# The altar lamp has never gone out.
	_round_window(Vector3(0, 3.7, -20.1), 0.6, "#ffa858", 2.4)
	halo(Vector3(0, 3.6, -19.6), "#ffa858", 6.0, 0.5)
	light(Vector3(0, 3.2, -17.8), "#ffa858", 3.8, 9.0)
	for index in 8:
		tube("weed", [Vector3(rng.randf_range(-4, 4), 4.6, 9.0 - index * 3.4), Vector3(rng.randf_range(-4, 4), 3.9, 9.0 - index * 3.4)], 0.05, 0.01)
	mist(Vector3(0, 0.3, -6), Vector2(9, 30), "#c8a878", 0.16)
	gate("bt_schoolhouse", Vector3(0, 0, -20.2), 0, "stone", [], "", "#ffa858")


## Botanical glasshouse where the wrong things grew.
func bt_glasshouse() -> void:
	_mood("dead_light", true, Color("#2a4038"), 0.015, Color("#7f9c88"), 0.62, 2.0, Vector3(-48, 206, 0))
	box("tile", Vector3(0, -0.2, -3), Vector3(17, 0.4, 40))
	for index in 9:
		var z := 15.4 - index * 4.4
		tube("paint_white", [Vector3(-7.6, 0, z), Vector3(-7.4, 3.6, z), Vector3(-4.6, 6.6, z), Vector3(0, 7.9, z), Vector3(4.6, 6.6, z), Vector3(7.4, 3.6, z), Vector3(7.6, 0, z)], 0.1, -1.0, 4, 6)
	for side: float in [-1.0, 1.0]:
		box("brick", Vector3(side * 7.6, 0.5, -2.2), Vector3(0.4, 1.0, 36))
		for data: Array in [[7.55, 1.0], [7.4, 3.6], [6.1, 5.4], [3.4, 7.1]]:
			tube("paint_white", [Vector3(side * data[0], data[1], 15.4), Vector3(side * data[0], data[1], -20)], 0.05, -1.0, 1, 5)
		for index in 16:
			tube("paint_white", [Vector3(side * 7.55, 1.0, 14.3 - index * 2.2), Vector3(side * 7.4, 3.6, 14.3 - index * 2.2), Vector3(side * 4.6, 6.6, 14.3 - index * 2.2)], 0.03, -1.0, 3, 4)
		for index in 8:
			# Beds of coral, weed and lit pods.
			var z := 11.0 - index * 4.0
			box("brick", Vector3(side * 5.6, 0.3, z), Vector3(2.6, 0.6, 3.0))
			box("rock", Vector3(side * 5.6, 0.62, z), Vector3(2.3, 0.1, 2.7))
			if index % 2 == 0:
				coral_tree(Vector3(side * 5.6, 0.6, z), 2.6, "coral" if index % 4 == 0 else "weed")
			else:
				for frond in 9:
					var way := Vector3(0, 0, 1).rotated(Vector3.UP, frond * 0.7)
					tube("weed", [Vector3(side * 5.6, 0.6, z), Vector3(side * 5.6, 2.0, z) + way * 0.4, Vector3(side * 5.6, 2.3, z) + way * 1.1, Vector3(side * 5.6, 1.5, z) + way * 1.6], 0.06, 0.015, 3, 5)
			anemones(Vector3(side * 4.7, 0.62, z), ["#ff9aa8", GREEN, "#ffd08a"][index % 3], 6, 0.5)
		light(Vector3(side * 5.0, 2.4, 6.0 - (4.0 if side > 0.0 else 0.0)), "#ff9aa8" if side > 0.0 else GREEN, 3.2, 9.0)
		light(Vector3(side * 5.0, 2.4, -10.0 - (4.0 if side > 0.0 else 0.0)), GREEN if side > 0.0 else "#ffd08a", 3.2, 9.0)
	# Vines over the walk.
	for index in 9:
		var z := 9.0 - index * 3.2
		tube("weed", [Vector3(-7.0, 4.4, z), Vector3(-3.0, 5.0, z - 0.6), Vector3(0, 5.6, z), Vector3(3.6, 4.9, z + 0.5), Vector3(7.0, 4.0, z)], 0.09, 0.05, 4, 6)
		ball("light:#ffd08a:1.4", Vector3(rng.randf_range(-3, 3), 4.9, z), Vector3(0.24, 0.36, 0.24))
	pierced_wall("brick", Vector3(0, 1.7, -20.2), Vector3(15.6, 3.4, 0.4), [0.0])
	for index in 8:
		box("light:#8fb8a4:0.35", Vector3(-5.6 + index * 1.6, 4.9, -20.2), Vector3(1.45, 2.8, 0.04))
	place(Vector3(0, 0, -42), 0, belfry.bind(24.0))
	mist(Vector3(0, 0.3, -6), Vector2(13, 30), "#b4d0b0", 0.17)
	rear("brick", 15.6, 3.4, "iron")
	gate("bt_schoolhouse", Vector3(0, 0, -20.0), 0, "iron", [], "", "#d8f0c8")


## Schoolhouse: rows of desks, chalk lessons nobody taught, two corridors.
func bt_schoolhouse() -> void:
	_mood("dead_light", false, Color("#292f30"), 0.013, Color("#8c9088"), 0.58, 1.7, Vector3(-34, 62, 0))
	hall(7.4, 5.0, "plaster", "wood", "plaster", -20.0, [-3.4, 3.4])
	skirting(7.4, "panel", -20.0, [0.3, 0.75, 1.2], 0.14)
	for side: float in [-1.0, 1.0]:
		for index in 5:
			var z := 9.4 - index * 5.4
			place(Vector3(side * 7.35, 2.95, z), -side * 90.0, func() -> void:
				box("light:#b9ccc4:%.2f" % (1.1 if side > 0.0 else 0.35), Vector3(0, 0, 0.03), Vector3(2.4, 2.5, 0.05))
				for bar in 4:
					box("paint_white", Vector3(-1.2 + bar * 0.8, 0, 0.09), Vector3(0.07, 2.6, 0.07))
				for bar: float in [-1.25, 0.0, 1.25]:
					box("paint_white", Vector3(0, bar, 0.09), Vector3(2.5, 0.07, 0.07))
			)
			if side > 0.0:
				shaft(Vector3(7.0, 3.6, z), Vector3(-1.6, 0.1, z - 2.6), 2.2, 3.2, "#cfe0d4", 0.14)
			for row in 2:
				place(Vector3(side * (4.5 + row * 1.35), 0, z + rng.randf_range(-0.3, 0.3)), rng.randf_range(-12, 12), func() -> void:
					box("wood", Vector3(0, 0.72, 0), Vector3(1.05, 0.06, 0.55), Vector3(9, 0, 0))
					for x: float in [-0.45, 0.45]:
						box("iron", Vector3(x, 0.36, 0), Vector3(0.05, 0.72, 0.4))
					place(Vector3(0, 0, 0.75), 180 + rng.randf_range(-25, 25), chair)
				)
	for index in 8:
		box("timber", Vector3(0, 4.85, 13.0 - index * 4.6), Vector3(14.8, 0.3, 0.3))
	# Blackboard with the tide's own alphabet.
	box("timber", Vector3(0, 2.6, -19.7), Vector3(3.9, 2.5, 0.12))
	box("slate", Vector3(0, 2.6, -19.6), Vector3(3.6, 2.2, 0.1))
	for index in 5:
		ring("light:#e8f0e0:0.9", Vector3(-1.4 + index * 0.7, 3.1, -19.52), 0.2, 0.018, Vector3(90, 0, 0), 14)
		tube("light:#e8f0e0:0.9", [Vector3(-1.6 + index * 0.7, 2.2, -19.52), Vector3(-1.3 + index * 0.7, 2.5 + sin(index * 2.0) * 0.2, -19.52), Vector3(-1.1 + index * 0.7, 2.1, -19.52)], 0.016)
	halo(Vector3(0, 2.6, -19.0), "#9fe0c8", 5.0, 0.25)
	place(Vector3(0, 0, -17.6), 0, table.bind(2.0, 0.8))
	globe(Vector3(-5.6, 0, -16.4))
	# Skeleton of a small whale over the class.
	for index in 15:
		ball("bone", Vector3(sin(index * 0.5) * 0.3, 4.2, 4.0 - index * 0.55), Vector3(0.24, 0.2, 0.42))
		if index > 2 and index < 11:
			for side: float in [-1.0, 1.0]:
				tube("bone", [Vector3(0, 4.2, 4.0 - index * 0.55), Vector3(side * 0.7, 3.95, 3.9 - index * 0.55), Vector3(side * 0.6, 3.4, 3.8 - index * 0.55)], 0.04, 0.02, 3, 5)
	ball("bone", Vector3(0, 4.15, 5.0), Vector3(0.7, 0.5, 1.5))
	for index in 3:
		hanging_lamp(Vector3([-2.4, 2.4, -2.4][index], 4.9, 8.0 - index * 8.0), 0.9, "#e8f0d8", 3.4, 10.0)
	for side: float in [-1.0, 1.0]:
		_lever_stand(Vector3(side * 2.4, 0, -10.75))
		light(Vector3(side * 3.4, 3.4, -17.6), "#ff8a5a" if side < 0.0 else GREEN, 3.4, 7.0)
	mist(Vector3(0, 0.3, -6), Vector2(12, 30), "#b8c4b4", 0.12)
	gate("bt_playhouse", Vector3(-3.4, 0, -19.8), 0, "timber", [Vector3(-0.4, 1.7, -9.0)], "", "#ff8a5a")
	gate("bt_tram_depot", Vector3(3.4, 0, -19.8), 0, "iron", [Vector3(0.4, 1.7, -9.0)], "", GREEN)


## Playhouse seen from the stalls: red seats, boxes, a set that is still lit.
func bt_playhouse() -> void:
	_mood("warm_room", false, Color("#2b1a17"), 0.013, Color("#a8846e"), 0.72, 0.0)
	hall(8.6, 9.4, "plaster", "wood", "panel", -21.0, [0.0])
	skirting(8.6, "panel", -21.0, [0.4, 0.9, 1.4, 2.8, 5.6, 8.9], 0.2)
	box("carpet", Vector3(0, 0.02, -2), Vector3(3.6, 0.05, 34))
	for side: float in [-1.0, 1.0]:
		for row in 9:
			for seat in 3:
				place(Vector3(side * (3.9 + seat * 0.85), 0, 9.6 - row * 1.9), 180, func() -> void:
					box("carpet", Vector3(0, 0.45, 0), Vector3(0.7, 0.2, 0.6))
					box("carpet", Vector3(0, 0.85, -0.3), Vector3(0.7, 0.8, 0.14), Vector3(-7, 0, 0))
					box("iron", Vector3(0.38, 0.45, 0), Vector3(0.05, 0.6, 0.5))
				)
		# Two tiers of boxes.
		for level: float in [3.2, 6.0]:
			for index in 4:
				var z := 9.0 - index * 5.2
				lathe("panel", Vector3(side * 8.4, level, z), [Vector2(1.2, 0), Vector2(1.7, 0.4), Vector2(1.7, 1.2)], Vector3.ZERO, 18)
				ring("brass", Vector3(side * 8.4, level + 1.2, z), 1.7, 0.07)
				sheet("carpet", Vector3(side * 8.4, level + 2.7, z + 1.7), Vector3(side * 7.0, level + 2.7, z + 1.1), Vector3(side * 8.4, level + 0.9, z + 1.5), Vector3(side * 7.9, level + 0.9, z + 1.4), Vector3.ZERO, 0.08)
				ball("light:%s:3.0" % WARM, Vector3(side * 6.6, level + 0.8, z), Vector3.ONE * 0.16)
				if level < 4.0 and index % 2 == 0:
					light(Vector3(side * 5.9, 4.2, z), WARM, 3.0, 8.5)
				halo(Vector3(side * 6.5, level + 0.8, z), WARM, 2.0, 0.4)
	# Proscenium and curtains framing the way on, between painted waves.
	arch("brass", Vector3(0, 0, -17.4), 10.6, 7.8, 0.7, 0.7, 17)
	for side: float in [-1.0, 1.0]:
		box("panel", Vector3(side * 7.2, 4.6, -17.4), Vector3(3.4, 9.4, 0.4))
		sheet("carpet", Vector3(side * 5.4, 7.6, -17.8), Vector3(side * 1.6, 8.2, -17.8), Vector3(side * 5.2, 0.1, -17.7), Vector3(side * 3.7, 0.1, -17.7), Vector3.ZERO, 0.16, 22, 8)
		for index in 3:
			sheet(["paint", "oilskin", "weed"][index], Vector3(side * 6.0, 2.4 - index * 0.4, -20.2 + index * 0.6), Vector3(side * 1.8, 1.7 - index * 0.4, -20.2 + index * 0.6), Vector3(side * 6.0, 0, -20.2 + index * 0.6), Vector3(side * 1.8, 0, -20.2 + index * 0.6), Vector3(0, 0, 0.1), 0.05)
	post("light:#ffe9b0:1.8", Vector3(2.6, 6.0, -20.6), 1.0, 0.05, -1.0, Vector3(90, 0, 0), 24)
	halo(Vector3(2.6, 6.0, -20.0), "#ffe9b0", 6.0, 0.5)
	for index in 9:
		ball("light:#ffd08a:4.0", Vector3(-4.4 + index * 1.1, 0.14, -16.6), Vector3(0.2, 0.16, 0.2)) if absf(-4.4 + index * 1.1) > 1.4 else null
	light(Vector3(-2.6, 2.6, -18.6), "#ffb878", 4.0, 8.0)
	light(Vector3(2.6, 3.4, -18.6), "#ffe0a0", 4.0, 8.0)
	for side: float in [-1.0, 1.0]:
		shaft(Vector3(side * 7.0, 9.0, 4.0), Vector3(side * 0.8, 0.2, -14.0), 0.4, 3.2, "#ffe0b0", 0.2)
	chandelier(Vector3(0, 9.3, 1.0), 2.0, 5.0)
	mist(Vector3(0, 0.3, -6), Vector2(13, 28), "#d89a78", 0.1)
	gate("bt_chapel_nave", Vector3(0, 0, -20.8), 0, "timber", [], "", "#ffb878")


## Tram depot: two stabled cars, inspection pits, wires overhead.
func bt_tram_depot() -> void:
	_mood("cold_room", false, Color("#22333a"), 0.013, Color("#7e949a"), 0.58, 1.6, Vector3(-52, 68, 0))
	hall(9.0, 6.6, "brick", "cobble", "", -20.6, [0.0], "iron")
	_gables("brick", 18.4, 6.6, 2.4, -20.6)
	for index in 8:
		var z := 13.0 - index * 4.8
		arch("rust", Vector3(0, 3.0, z), 17.4, 5.4, 0.3, 0.3, 17)
		for side: float in [-1.0, 1.0]:
			girder(Vector3(side * 8.7, 0, z), Vector3(side * 8.7, 4.6, z), 0.36)
			box("light:#86b4bc:0.5" if index % 3 else "rust", Vector3(side * 3.4, 8.0, z - 2.4), Vector3(4.6, 0.06, 4.4), Vector3(0, 0, -side * 16.0))
			box("rust", Vector3(side * 7.2, 6.9, z - 2.4), Vector3(4.4, 0.08, 4.7), Vector3(0, 0, -side * 24.0))
	for x: float in [-6.1, -4.7, -0.7, 0.7, 4.7, 6.1]:
		box("iron", Vector3(x, 0.03, -2.5), Vector3(0.09, 0.08, 36))
	for x: float in [-5.4, 0.0, 5.4]:
		tube("iron", [Vector3(x, 5.7, 15.0), Vector3(x, 5.5, -2.0), Vector3(x, 5.7, -20.0)], 0.02, -1.0, 4, 5)
	for data: Array in [[-5.7, 1.5, "paint_red"], [5.7, -6.5, "paint"], [5.9, 9.6, "paint_red"]]:
		place(Vector3(data[0], 0, data[1]), 0, func() -> void:
			box(data[2], Vector3(0, 1.0, 0), Vector3(2.3, 1.3, 9.0))
			box("paint_white", Vector3(0, 2.2, 0), Vector3(2.2, 1.2, 9.0))
			box("slate", Vector3(0, 2.95, 0), Vector3(2.5, 0.26, 9.4))
			box("slate", Vector3(0, 3.2, 0), Vector3(1.5, 0.3, 7.0))
			for index in 7:
				for side: float in [-1.0, 1.0]:
					box("light:#ffc880:%.2f" % (1.2 if index % 3 == 0 else 0.15), Vector3(side * 1.12, 2.2, -3.7 + index * 1.23), Vector3(0.05, 0.85, 0.95))
			for z: float in [-3.0, 3.0]:
				for side: float in [-1.0, 1.0]:
					post("iron", Vector3(side * 0.85, 0.42, z), 0.42, 0.16, -1.0, Vector3(0, 0, 90), 16)
			ball("light:#ffe6b0:4.0", Vector3(0, 0.95, 4.55), Vector3(0.4, 0.4, 0.16))
			halo(Vector3(0, 0.95, 4.8), "#ffe6b0", 3.0, 0.5)
			tube("iron", [Vector3(0, 3.3, 0), Vector3(0, 5.5, -2.6)], 0.03, -1.0, 1, 5)
		)
	for side: float in [-1.0, 1.0]:
		place(Vector3(side * 8.2, 0, -16.0), -side * 90.0, shelving.bind(4.4, 2.8, ["rust", "brass", "paint_red", "iron"], "iron"))
		for z: float in [-15.0, -17.0]:
			ring("rust", Vector3(side * 4.4, 0.45, z), 0.42, 0.1, Vector3(90, side * 30.0, 0), 18)
	_round_window(Vector3(0, 5.2, -20.3), 1.3, "#e6f0d8", 1.4, "rust")
	for index in 4:
		hanging_lamp(Vector3([-2.6, 2.6][index % 2], 7.4, 7.0 - index * 7.4), 3.0, "#d8f0e8" if index != 3 else "#ff6a48", 3.8, 11.0)
	for index in 3:
		shaft(Vector3(3.4, 7.8, 5.0 - index * 9.6), Vector3(-1.4, 0.1, 3.0 - index * 9.6), 2.0, 3.6, "#b4dce0", 0.14)
	mist(Vector3(0, 0.3, -6), Vector2(16, 30), "#a4bcc4", 0.13)
	gate("bt_chapel_nave", Vector3(0, 0, -20.4), 0, "iron", [], "", GREEN)


## Seamen's chapel: tall nave, votive ships on wires, flood light through glass.
func bt_chapel_nave() -> void:
	_mood("dead_light", false, Color("#27302f"), 0.012, Color("#84908a"), 0.58, 1.6, Vector3(-40, 64, 0))
	hall(8.0, 11.0, "stone", "cobble", "stone", -21.0, [0.0], "stone")
	for index in 8:
		var z := 13.4 - index * 4.7
		for side: float in [-1.0, 1.0]:
			column(Vector3(side * 4.9, 0, z), 6.4, 0.42)
			tube("ashlar", [Vector3(side * 4.9, 6.2, z), Vector3(side * 4.2, 8.8, z), Vector3(0, 10.8, z)], 0.2, -1.0, 4, 6)
			tube("ashlar", [Vector3(side * 4.9, 6.2, z), Vector3(side * 6.4, 7.6, z), Vector3(side * 8.0, 7.8, z)], 0.16, -1.0, 4, 6)
			if index < 7:
				place(Vector3(side * 7.95, 4.6, z - 2.35), -side * 90.0, func() -> void:
					for pane in 3:
						box("light:%s:1.0" % ["#5fa8c8", "#d89048", "#5fc8a0"][(pane + index) % 3], Vector3(0, -1.2 + pane * 1.3, 0.05), Vector3(1.3, 1.24, 0.05))
					box("light:#c84a3c:1.0", Vector3(0, 2.6, 0.05), Vector3(0.9, 0.9, 0.05), Vector3(0, 0, 45))
					for bar: float in [-0.65, 0.0, 0.65]:
						box("iron", Vector3(bar, 0.2, 0.1), Vector3(0.06, 4.4, 0.06))
				)
				if side > 0.0:
					shaft(Vector3(7.6, 5.2, z - 2.35), Vector3(-1.4, 0.1, z - 4.6), 1.4, 3.0, ["#8fc8e0", "#f0b878", "#8fe0c0"][index % 3], 0.16)
				# Pews.
				if index < 6:
					place(Vector3(side * 4.7 - side * 0.6, 0, z - 2.3), 0, func() -> void:
						box("wood", Vector3(0, 0.45, 0), Vector3(1.7, 0.08, 0.5))
						box("wood", Vector3(0, 0.85, 0.24), Vector3(1.7, 0.7, 0.07), Vector3(8, 0, 0))
					)
	# Votive ships sailing overhead.
	for data: Array in [[-1.6, 7.0, 5.0], [1.8, 6.4, -1.5], [-1.4, 7.2, -8.5]]:
		moving(Vector3(data[0], data[1], data[2]), 100, "sway", 0.5, Vector3(0.3, 0, 1), func() -> void:
			boat(2.6, "paint_red", false)
			post("timber", Vector3(0, 0.3, 0), 0.03, 1.5)
			sheet("cloth", Vector3(-0.5, 1.7, 0), Vector3(0.5, 1.7, 0), Vector3(-0.6, 0.7, 0), Vector3(0.6, 0.7, 0), Vector3(0, 0, 0.2))
			tube("iron", [Vector3(0, 1.8, 0), Vector3(0, 4.2, 0)], 0.012, -1.0, 1, 4)
		)
	# Altar wall: rose window over the stair door to the bells.
	_round_window(Vector3(0, 7.2, -20.7), 2.4, "#9fd8e8", 1.5)
	for spoke in 8:
		ball("light:%s:1.8" % ["#d89048", "#5fc8a0"][spoke % 2], Vector3(0, 7.2, -20.5) + Vector3(0, 1.7, 0).rotated(Vector3.BACK, TAU * spoke / 8.0), Vector3(0.7, 0.7, 0.1))
	for side: float in [-1.0, 1.0]:
		candles(Vector3(side * 2.9, 0.02, -18.4), 9, 3.2)
		candles(Vector3(side * 3.6, 0.02, 3.0), 6, 2.6)
		place(Vector3(side * 5.8, 0, -18.8), side * -30.0, func() -> void:
			box("ashlar", Vector3(0, 0.6, 0), Vector3(1.0, 1.2, 1.0))
			lathe("stone", Vector3(0, 1.2, 0), [Vector2(0.4, 0), Vector2(0.32, 1.0), Vector2(0.4, 1.5), Vector2(0.14, 1.75), Vector2(0.2, 2.0), Vector2(0.001, 2.2)], Vector3.ZERO, 12)
		)
	light(Vector3(0, 5.0, -16.0), "#a8dcea", 4.6, 13.0, false)
	mist(Vector3(0, 0.3, -7), Vector2(14, 30), "#b4c8c0", 0.14)
	gate("bt_belfry_battle", Vector3(0, 0, -20.8), 0, "stone")


## Bell chamber open to the storm: the Bellringer's arena.
func bt_belfry_battle() -> void:
	_mood("dead_light", true, Color("#33433f"), 0.009, Color("#8a9c92"), 0.6, 1.8, Vector3(-28, 200, 0), 0.5)
	_sea(-28.0, 0.7, 0.9)
	box("cobble", Vector3(0, -0.4, -1.5), Vector3(20, 0.8, 38))
	for side: float in [-1.0, 1.0]:
		for index in 5:
			var z := 13.0 - index * 7.6
			box("ashlar", Vector3(side * 9.2, 5.0, z), Vector3(1.8, 10.8, 1.8))
			box("ashlar", Vector3(side * 9.0, 0.5, z), Vector3(2.4, 1.0, 2.4))
			if index < 4:
				place(Vector3(side * 9.2, 5.0, z - 3.8), 90, arch.bind("ashlar", Vector3.ZERO, 6.4, 4.4, 0.6, 1.4, 13))
				place(Vector3(side * 9.2, 0, z - 3.8), 90, rail.bind(5.6, "iron", 1.1))
	for x: float in [-5.6, 0.0, 5.6]:
		box("ashlar", Vector3(x * 1.05, 5.0, -20.0), Vector3(1.4 if x == 0.0 else 1.8, 10.8, 1.8)) if x != 0.0 else null
	arch("ashlar", Vector3(0, 4.0, -20.0), 9.6, 5.6, 0.7, 1.4, 15)
	box("ashlar", Vector3(0, 0.55, -20.0), Vector3(19, 1.1, 0.7))
	# Bell frame: three great bells swinging above the fight.
	for z: float in [4.0, -7.0, -17.0]:
		for x: float in [-7.8, 7.8]:
			tube("timber", [Vector3(x, 0, z), Vector3(x * 0.62, 9.8, z)], 0.3, -1.0, 1, 4)
		box("timber", Vector3(0, 9.7, z), Vector3(17, 0.6, 0.6))
	for data: Array in [[0.0, -16.6, 1.7], [-4.7, -7.4, 1.15], [4.7, -7.4, 1.15]]:
		moving(Vector3(data[0], 9.5, data[1]), 0, "sway", 0.9, Vector3(0, 0, 1) if data[0] == 0.0 else Vector3(1, 0, 0), func() -> void:
			var size: float = data[2]
			lathe("brass", Vector3(0, -3.4 * size, 0), [Vector2(1.5, 0) * size, Vector2(1.4, 0.2) * size, Vector2(1.05, 0.9) * size, Vector2(0.9, 2.0) * size, Vector2(0.6, 2.6) * size, Vector2(0.001, 2.8) * size], Vector3.ZERO, 28)
			lathe("iron", Vector3(0, -3.4 * size, 0), [Vector2(1.35, 0.02) * size, Vector2(0.95, 0.9) * size, Vector2(0.001, 1.6) * size], Vector3.ZERO, 24, false, true)
			ball("iron", Vector3(0, -3.4 * size, 0), Vector3.ONE * 0.55 * size)
			box("timber", Vector3(0, -0.3, 0), Vector3(2.4, 0.5, 0.4) * size)
		)
	lathe("slate", Vector3(0, 10.4, -3.0), [Vector2(15.5, 0), Vector2(7.0, 7.0), Vector2(0.001, 17.0)], Vector3(0, 45, 0), 4, false, true)
	for side: float in [-1.0, 1.0]:
		for z: float in [2.0, -12.0]:
			lathe("iron", Vector3(side * 6.4, 0, z), [Vector2(0.3, 0), Vector2(0.08, 0.2), Vector2(0.08, 1.1), Vector2(0.45, 1.5)], Vector3.ZERO, 12)
			ball("light:#7ff0d0:4.0", Vector3(side * 6.4, 1.6, z), Vector3(0.6, 0.6, 0.6))
			halo(Vector3(side * 6.4, 1.8, z), "#7ff0d0", 5.0, 0.6)
			light(Vector3(side * 5.9, 2.7, z), "#7ff0d0", 4.0, 11.0)
		for index in 3:
			tube("rope", [Vector3(side * (3.0 + index), 9.5, -15.0 + index * 5.0), Vector3(side * (3.6 + index), 4.0, -14.6 + index * 5.0), Vector3(side * (4.4 + index), 0.1, -14.0 + index * 5.0)], 0.05)
	light(Vector3(0, 4.4, -15.5), "#ffd58a", 5.0, 13.0)
	place(Vector3(-26, -26, -64), 0, village.bind(6, 40.0), 1.3)
	place(Vector3(20, -26, -76), 0, lighthouse.bind(44.0))
	mist(Vector3(0, 0.3, -7), Vector2(18, 24), "#b8d0c4", 0.14)
	rear("ashlar", 19.0, 10.4, "stone")
