extends "res://src/scenery/scenery_kit.gd"

## Reusable set pieces of the island. Local frame: ground at y 0, front toward +Z.

const WARM := "#ffae5c"
const COLD := "#9fd4e0"
const GREEN := "#7fe0b8"


# --- Harbour -----------------------------------------------------------------

func house(width: float, height: float, body: String, lit: float = 0.4, trim: String = "wood") -> void:
	var depth := 6.0
	box(body, Vector3(0, height * 0.5, -depth * 0.5), Vector3(width, height, depth))
	box("ashlar", Vector3(0, 0.35, -depth * 0.5), Vector3(width + 0.22, 0.7, depth + 0.22))
	for side: float in [-1.0, 1.0]:
		for step in int(height / 0.55):
			box("ashlar", Vector3(side * (width * 0.5 - 0.12), 0.95 + step * 0.55, 0.03), Vector3(0.5 if step % 2 == 0 else 0.32, 0.46, 0.14))
	box("ashlar", Vector3(0, height, 0.05), Vector3(width + 0.3, 0.22, 0.4))
	# Gabled slate roof with deep eaves.
	var pitch := 38.0
	var run := depth * 0.5 + 0.55
	var slope := run / cos(deg_to_rad(pitch))
	var ridge := height + run * tan(deg_to_rad(pitch))
	for side: float in [-1.0, 1.0]:
		box("slate", Vector3(0, (height + ridge) * 0.5 - 0.08, -depth * 0.5 + side * run * 0.5), Vector3(width + 0.7, 0.16, slope), Vector3(side * pitch, 0, 0))
	box("ashlar", Vector3(0, ridge - 0.02, -depth * 0.5), Vector3(width + 0.75, 0.2, 0.34))
	var chimney := width * (0.3 if rng.randf() < 0.5 else -0.3)
	box("brick", Vector3(chimney, ridge, -depth * 0.5 - 0.6), Vector3(0.8, 2.2, 0.7))
	for pot: float in [-0.18, 0.18]:
		post("rust", Vector3(chimney + pot, ridge + 1.1, -depth * 0.5 - 0.6), 0.1, 0.4)
	tube("iron", [Vector3(-width * 0.5, height - 0.12, 0.33), Vector3(width * 0.5, height - 0.12, 0.33)], 0.08)
	tube("iron", [Vector3(width * 0.44, height - 0.15, 0.3), Vector3(width * 0.44, height - 0.5, 0.12), Vector3(width * 0.44, 0.2, 0.12)], 0.06, -1.0, 2)
	var columns := maxi(2, int(width / 2.1))
	var door := rng.randi() % columns
	for floor_index in maxi(1, int(height / 2.7)):
		for column in columns:
			var at := Vector3((column + 0.5) / columns * width - width * 0.5, 1.65 + floor_index * 2.7, 0.0)
			if floor_index == 0 and column == door:
				door_way(Vector3(at.x, 0, 0), trim)
			else:
				window(at, Vector2(0.95, 1.35), rng.randf() < lit, trim)


func window(at: Vector3, size: Vector2, lit: bool, trim: String = "wood") -> void:
	box("light:%s:%.1f" % [["#ffb45e", "#ff9c48", "#ffc983"][rng.randi() % 3], [1.2, 1.7, 2.3][rng.randi() % 3]] if lit else "glass", at + Vector3(0, 0, 0.02), Vector3(size.x, size.y, 0.05))
	for side: float in [-1.0, 1.0]:
		box("ashlar", at + Vector3(side * (size.x * 0.5 + 0.07), 0, 0.09), Vector3(0.15, size.y + 0.1, 0.2))
	box("ashlar", at + Vector3(0, size.y * 0.5 + 0.12, 0.1), Vector3(size.x + 0.5, 0.24, 0.24))
	box("ashlar", at + Vector3(0, -size.y * 0.5 - 0.08, 0.15), Vector3(size.x + 0.42, 0.14, 0.34))
	box(trim, at + Vector3(0, 0, 0.07), Vector3(0.05, size.y, 0.05))
	for row: float in [-0.17, 0.17]:
		box(trim, at + Vector3(0, row * size.y, 0.07), Vector3(size.x, 0.04, 0.05))
	if trim == "wood" or trim == "paint" or trim == "paint_red":
		for side: float in [-1.0, 1.0]:
			box(trim, at + Vector3(side * (size.x * 0.75 + 0.18), 0, 0.12), Vector3(size.x * 0.5, size.y + 0.05, 0.06), Vector3(0, side * rng.randf_range(4.0, 26.0), 0))
	if lit:
		halo(at + Vector3(0, 0, 0.35), "#ff9c48", 2.6, 0.22)


func door_way(at: Vector3, trim: String = "wood") -> void:
	box(trim, at + Vector3(0, 1.12, 0.04), Vector3(1.15, 2.24, 0.1))
	for side: float in [-1.0, 1.0]:
		box("ashlar", at + Vector3(side * 0.68, 1.15, 0.12), Vector3(0.22, 2.3, 0.3))
	box("ashlar", at + Vector3(0, 2.42, 0.14), Vector3(1.8, 0.28, 0.36))
	box("ashlar", at + Vector3(0, 0.09, 0.4), Vector3(1.7, 0.18, 0.8))
	for hinge: float in [0.55, 1.75]:
		box("iron", at + Vector3(-0.12, hinge, 0.1), Vector3(0.85, 0.07, 0.03))
	ball("brass", at + Vector3(0.42, 1.08, 0.14), Vector3.ONE * 0.09)


func street_lamp(energy: float = 3.4, color: String = WARM) -> void:
	lathe("iron", Vector3.ZERO, [Vector2(0.001, 0), Vector2(0.24, 0), Vector2(0.24, 0.12), Vector2(0.15, 0.3), Vector2(0.17, 0.5), Vector2(0.075, 0.62), Vector2(0.055, 3.3), Vector2(0.1, 3.36), Vector2(0.05, 3.45)], Vector3.ZERO, 10)
	tube("iron", [Vector3(0, 3.3, 0), Vector3(0, 3.75, 0.12), Vector3(0, 3.82, 0.5), Vector3(0, 3.6, 0.72)], 0.035)
	lathe("iron", Vector3(0, 3.42, 0.72), [Vector2(0.22, 0.0), Vector2(0.17, 0.16), Vector2(0.04, 0.24)], Vector3.ZERO, 8)
	lamp(Vector3(0, 3.32, 0.72), color, energy, 10.0)


func bollard() -> void:
	lathe("iron", Vector3.ZERO, [Vector2(0.001, 0), Vector2(0.27, 0), Vector2(0.27, 0.08), Vector2(0.15, 0.16), Vector2(0.14, 0.46), Vector2(0.25, 0.56), Vector2(0.2, 0.7), Vector2(0.001, 0.72)], Vector3.ZERO, 12)
	for turn in 3:
		ring("rope", Vector3(0, 0.22 + turn * 0.07, 0), 0.17, 0.035, Vector3(rng.randf_range(-5, 5), 0, 0), 12)


func crate(size: float = 0.8) -> void:
	box("wood", Vector3(0, size * 0.5, 0), Vector3.ONE * size * 0.93)
	for x: float in [-1.0, 1.0]:
		for y: float in [0.06, 0.94]:
			box("timber", Vector3(0, y * size, x * size * 0.47), Vector3(size, 0.1 * size, 0.07 * size))
			box("timber", Vector3(x * size * 0.47, y * size, 0), Vector3(0.07 * size, 0.1 * size, size))
		for z: float in [-1.0, 1.0]:
			box("timber", Vector3(x * size * 0.46, size * 0.5, z * size * 0.46), Vector3(0.12 * size, size, 0.12 * size))
	box("timber", Vector3(0, size * 0.5, size * 0.475), Vector3(0.1 * size, size * 1.15, 0.05 * size), Vector3(0, 0, 43))


func barrel(material: String = "wood") -> void:
	lathe(material, Vector3.ZERO, [Vector2(0.001, 0.03), Vector2(0.27, 0.03), Vector2(0.29, 0.0), Vector2(0.36, 0.3), Vector2(0.37, 0.48), Vector2(0.36, 0.66), Vector2(0.29, 0.96), Vector2(0.27, 0.93), Vector2(0.001, 0.93)], Vector3.ZERO, 14)
	for hoop: Vector2 in [Vector2(0.325, 0.13), Vector2(0.372, 0.36), Vector2(0.372, 0.6), Vector2(0.325, 0.83)]:
		ring("iron", Vector3(0, hoop.y, 0), hoop.x, 0.018, Vector3.ZERO, 14)


func cargo(count: int) -> void:
	for index in count:
		var at := Vector3(rng.randf_range(-0.9, 0.9), 0, rng.randf_range(-1.2, 1.2))
		var size := snappedf(rng.randf_range(0.65, 0.95), 0.1)
		if rng.randf() < 0.35:
			place(at, rng.randf() * 90.0, barrel)
		else:
			place(at, rng.randf_range(-20.0, 20.0), crate.bind(size))
			if rng.randf() < 0.5:
				place(at + Vector3(0.05, size, 0), rng.randf_range(-35.0, 35.0), crate.bind(size * 0.75))


func fish_box() -> void:
	box("paint_white", Vector3(0, 0.05, 0), Vector3(1.1, 0.06, 0.7))
	for side: float in [-1.0, 1.0]:
		box("paint_white", Vector3(0, 0.17, side * 0.34), Vector3(1.1, 0.26, 0.05))
		box("paint_white", Vector3(side * 0.54, 0.17, 0), Vector3(0.05, 0.26, 0.7))
	box("limewash", Vector3(0, 0.15, 0), Vector3(1.0, 0.12, 0.6))
	for index in 6:
		fish(Vector3(-0.38 + index * 0.15, 0.25, rng.randf_range(-0.05, 0.05)), rng.randf_range(70, 110))


func fish(at: Vector3, yaw: float) -> void:
	ball("glass", at, Vector3(0.46, 0.1, 0.15), Vector3(0, yaw, 0))
	ball("glass", at + Vector3(0.26, 0, 0).rotated(Vector3.UP, deg_to_rad(yaw)), Vector3(0.05, 0.16, 0.12), Vector3(0, yaw, 0))


func rail(length: float, material: String = "iron", height: float = 1.05) -> void:
	var posts := maxi(2, int(length / 1.6) + 1)
	for index in posts:
		var x := length * (float(index) / (posts - 1) - 0.5)
		post(material, Vector3(x, 0, 0), 0.045, height, -1.0, Vector3.ZERO, 8)
		ball(material, Vector3(x, height + 0.02, 0), Vector3.ONE * 0.13)
	for level: float in [0.35, 0.68, 1.0]:
		tube(material, [Vector3(-length * 0.5, height * level, 0), Vector3(length * 0.5, height * level, 0)], 0.034 if level > 0.9 else 0.022)


func stairs(count: int, width: float, rise: float = 0.19, going: float = 0.32, material: String = "ashlar") -> void:
	for index in count:
		box(material, Vector3(0, rise * (index + 0.5), -going * index), Vector3(width, rise, going * 1.25))


func pile(height: float, lean: float = 0.0) -> void:
	post("timber", Vector3(0, -2.5, 0), 0.2, height + 2.5, 0.17, Vector3(lean, 0, lean * 0.6), 9)
	ring("iron", Vector3(0, height * 0.92, 0), 0.19, 0.03, Vector3.ZERO, 10)
	for index in 4:
		ball("reef", Vector3(rng.randf_range(-0.17, 0.17), rng.randf_range(-0.3, 0.6), rng.randf_range(-0.17, 0.17)), Vector3.ONE * rng.randf_range(0.12, 0.26))


## Fishing boat, bow toward +X, water line at y 0.
func boat(length: float = 7.0, paint: String = "paint", cabin: bool = true) -> void:
	var beam := length * 0.17
	var rings: Array = []
	for index in 11:
		var t := float(index) / 10.0
		var fullness := pow(sin(clampf(t * 0.62 + 0.30, 0.0, 1.0) * PI), 0.75) if t < 0.995 else 0.0
		var sheer := 0.75 + pow(absf(t - 0.35), 2.0) * 1.7
		var x := (t - 0.5) * length
		rings.append(PackedVector3Array([
			Vector3(x, sheer, beam * fullness), Vector3(x * 0.97, 0.15, beam * fullness * 0.86), Vector3(x * 0.90, -0.45, beam * fullness * 0.4),
			Vector3(x * 0.88, -0.6, 0), Vector3(x * 0.90, -0.45, -beam * fullness * 0.4), Vector3(x * 0.97, 0.15, -beam * fullness * 0.86), Vector3(x, sheer, -beam * fullness)]))
	_emit(paint, _loft_shape(rings, false, true), Transform3D.IDENTITY)
	for side in [0, 6]:
		var gunwale: Array = []
		for ring_points: PackedVector3Array in rings:
			gunwale.append(ring_points[side] + Vector3(0, 0.03, 0))
		tube("timber", gunwale, 0.065, -1.0, 1, 6)
	box("deck", Vector3(-length * 0.06, 0.5, 0), Vector3(length * 0.76, 0.06, beam * 1.7))
	box("paint_white", Vector3(-length * 0.5, 0.55, 0), Vector3(0.1, 0.75, beam * 1.35))
	if cabin:
		box("paint_white", Vector3(-length * 0.16, 1.35, 0), Vector3(length * 0.25, 1.65, beam * 1.15))
		box(paint, Vector3(-length * 0.15, 2.24, 0), Vector3(length * 0.31, 0.12, beam * 1.4))
		for side: float in [-1.0, 1.0]:
			box("glass", Vector3(-length * 0.15, 1.7, side * beam * 0.58), Vector3(length * 0.16, 0.5, 0.04))
		box("glass", Vector3(-length * 0.034, 1.7, 0), Vector3(0.04, 0.5, beam * 0.9))
		post("timber", Vector3(length * 0.1, 0.5, 0), 0.07, length * 0.62, 0.04)
		tube("timber", [Vector3(length * 0.1, 1.3, 0), Vector3(-length * 0.02, length * 0.55, 0)], 0.045)
		for end: float in [-0.48, 0.48]:
			tube("rope", [Vector3(length * 0.1, length * 0.66, 0), Vector3(length * end, 1.1, 0)], 0.012)


func crane(height: float = 11.0, reach: float = 8.0) -> void:
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			box("rust", Vector3(x, height * 0.35, z), Vector3(0.22, height * 0.7, 0.22))
	for level in 4:
		var y := height * 0.7 * (level + 0.5) / 4.0
		for side: float in [-1.0, 1.0]:
			box("rust", Vector3(0, y, side), Vector3(0.1, height * 0.26, 0.08), Vector3(0, 0, 45))
			box("rust", Vector3(side, y, 0), Vector3(0.08, height * 0.26, 0.1), Vector3(45, 0, 0))
	box("paint_red", Vector3(0, height * 0.74, 0), Vector3(2.8, 1.9, 2.8))
	box("light:#ffb45e:1.6", Vector3(1.42, height * 0.76, 0), Vector3(0.04, 0.7, 1.6))
	var tip := Vector3(reach, height * 1.15, 0)
	for z: float in [-0.35, 0.35]:
		tube("rust", [Vector3(1.0, height * 0.72, z), tip], 0.1)
		tube("rust", [Vector3(0.6, height * 0.92, z), tip], 0.07)
	for index in 6:
		var t := (index + 0.5) / 6.0
		tube("rust", [Vector3(1.0, height * 0.72, 0).lerp(tip, t), Vector3(0.6, height * 0.92, 0).lerp(tip, t + 0.07)], 0.05)
	tube("iron", [tip, tip + Vector3(0, -height * 0.45, 0)], 0.025)
	ring("iron", tip + Vector3(0, -height * 0.47, 0), 0.22, 0.05, Vector3(90, 0, 0), 12)


func sea_block(size: float) -> void:
	# Four-legged concrete breakwater unit.
	for leg: Vector3 in [Vector3(0, 0, 0), Vector3(110, 0, 0), Vector3(110, 120, 0), Vector3(110, 240, 0)]:
		post("limewash", Vector3.ZERO, 0.34 * size, size, 0.22 * size, leg, 8)


func lighthouse(height: float, body: String = "limewash", beam: float = 0.5) -> void:
	lathe("ashlar", Vector3.ZERO, [Vector2(height * 0.16, -2), Vector2(height * 0.15, height * 0.05), Vector2(height * 0.115, height * 0.06)], Vector3.ZERO, 20)
	var rows := 5
	for index in rows:
		var low := float(index) / rows
		var high := float(index + 1) / rows
		lathe(body if index % 2 == 0 else "paint_red", Vector3.ZERO, [Vector2(height * lerpf(0.11, 0.07, low), height * (0.05 + low * 0.77)), Vector2(height * lerpf(0.11, 0.07, high), height * (0.05 + high * 0.77))], Vector3.ZERO, 20)
	lathe("ashlar", Vector3(0, height * 0.82, 0), [Vector2(height * 0.07, 0), Vector2(height * 0.105, height * 0.02), Vector2(height * 0.105, height * 0.035), Vector2(0.001, height * 0.035)], Vector3.ZERO, 20)
	ring("iron", Vector3(0, height * 0.885, 0), height * 0.1, height * 0.0025, Vector3.ZERO, 24)
	lathe("light:#ffd58a:3.2", Vector3(0, height * 0.855, 0), [Vector2(height * 0.045, 0), Vector2(height * 0.045, height * 0.07)], Vector3.ZERO, 12)
	for index in 8:
		var angle := TAU * index / 8.0
		box("iron", Vector3(sin(angle) * height * 0.049, height * 0.89, cos(angle) * height * 0.049), Vector3(height * 0.006, height * 0.075, height * 0.006))
	lathe("iron", Vector3(0, height * 0.925, 0), [Vector2(height * 0.06, 0), Vector2(height * 0.045, height * 0.03), Vector2(0.001, height * 0.055)], Vector3.ZERO, 16)
	post("iron", Vector3(0, height * 0.975, 0), height * 0.004, height * 0.05)
	for index in 4:
		var angle := 0.5 + index * 0.9
		var y := height * (0.18 + index * 0.17)
		box("light:#ffb45e:1.7", Vector3(sin(angle) * height * 0.098, y, cos(angle) * height * 0.098), Vector3(height * 0.02, height * 0.035, height * 0.02), Vector3(0, rad_to_deg(angle), 0))
	halo(Vector3(0, height * 0.89, 0), "#ffd58a", height * 0.55, 1.1)
	var turning := moving(Vector3(0, height * 0.89, 0), 0.0, "spin", 0.55, Vector3.UP, func() -> void: pass)
	for side: float in [-1.0, 1.0]:
		shaft(Vector3.ZERO, Vector3(side * 58.0, -2.0, 0), height * 0.05, 11.0, "#ffe2a4", beam, turning)


func village(count: int, spread: float) -> void:
	for index in count:
		var x := (float(index) / count - 0.5) * spread + rng.randf_range(-1, 1)
		place(Vector3(x, rng.randf_range(-0.5, 2.5), rng.randf_range(-6, 0)), rng.randf_range(-14, 14), house.bind(rng.randf_range(4, 6), rng.randf_range(3.5, 7.0), "plaster", 0.35))


func shore(from: Vector3, to: Vector3, count: int, size: float, material: String = "rock") -> void:
	for index in count:
		var at := from.lerp(to, (index + 0.5) / count) + Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.25, 0.1), rng.randf_range(-1, 1)) * size * 0.55
		rock(material, at, Vector3(rng.randf_range(0.8, 1.5), rng.randf_range(0.6, 1.25), rng.randf_range(0.8, 1.5)) * size)


# --- Industry ----------------------------------------------------------------

func pipe(points: Array, radius: float, material: String = "rust") -> void:
	for index in points.size() - 1:
		var a: Vector3 = points[index]
		var b: Vector3 = points[index + 1]
		tube(material, [a, b], radius, -1.0, 1, 10)
		ball(material, b, Vector3.ONE * radius * 2.25)
		for t: float in [0.08, 0.92]:
			tube(material, [a.lerp(b, t) - (b - a).normalized() * 0.05, a.lerp(b, t) + (b - a).normalized() * 0.05], radius * 1.4, -1.0, 1, 10)


func gauge(at: Vector3, size: float = 0.3) -> void:
	post("brass", at, size * 0.55, 0.1, -1.0, Vector3(90, 0, 0), 14)
	post("light:#ffe7bd:0.8", at + Vector3(0, 0, 0.1), size * 0.44, 0.015, -1.0, Vector3(90, 0, 0), 14)
	box("iron", at + Vector3(0.03, 0.03, 0.13), Vector3(0.02, size * 0.42, 0.015), Vector3(0, 0, rng.randf_range(-120, 40)))


func flywheel(at: Vector3, yaw: float, radius: float, speed: float = 0.9, material: String = "iron") -> void:
	moving(at, yaw, "spin", speed, Vector3(0, 0, 1), func() -> void:
		ring(material, Vector3.ZERO, radius, radius * 0.075, Vector3(90, 0, 0), 28)
		ring("brass", Vector3(0, 0, 0), radius * 0.86, radius * 0.02, Vector3(90, 0, 0), 28)
		post(material, Vector3(0, 0, -radius * 0.14), radius * 0.16, radius * 0.28, -1.0, Vector3(90, 0, 0))
		for spoke in 6:
			box(material, Vector3(0, radius * 0.5, 0).rotated(Vector3(0, 0, 1), TAU * spoke / 6.0), Vector3(radius * 0.09, radius * 0.9, radius * 0.07), Vector3(0, 0, 60.0 * spoke))
	)


func gear(at: Vector3, yaw: float, radius: float, speed: float, material: String = "brass") -> void:
	moving(at, yaw, "spin", speed, Vector3(0, 0, 1), func() -> void:
		ring(material, Vector3.ZERO, radius * 0.84, radius * 0.09, Vector3(90, 0, 0), 24)
		post(material, Vector3(0, 0, -0.06), radius * 0.2, 0.16, -1.0, Vector3(90, 0, 0))
		var teeth := int(radius * 14.0) + 6
		for tooth in teeth:
			box(material, Vector3(0, radius * 0.97, 0).rotated(Vector3(0, 0, 1), TAU * tooth / teeth), Vector3(radius * 0.13, radius * 0.17, radius * 0.16), Vector3(0, 0, 360.0 * tooth / teeth))
		for spoke in 5:
			box(material, Vector3(0, radius * 0.47, 0).rotated(Vector3(0, 0, 1), TAU * spoke / 5.0), Vector3(radius * 0.1, radius * 0.72, 0.07), Vector3(0, 0, 72.0 * spoke))
	)


func pump() -> void:
	box("ashlar", Vector3(0, 0.25, 0), Vector3(2.6, 0.5, 2.6))
	lathe("paint", Vector3(0, 0.5, 0), [Vector2(1.0, 0), Vector2(1.0, 0.2), Vector2(0.8, 0.3), Vector2(0.8, 2.0), Vector2(0.95, 2.1), Vector2(0.95, 2.25), Vector2(0.55, 2.7), Vector2(0.3, 2.85), Vector2(0.3, 3.3), Vector2(0.001, 3.3)], Vector3.ZERO, 18)
	for bolt in 12:
		var angle := TAU * bolt / 12.0
		post("brass", Vector3(sin(angle) * 0.88, 2.72, cos(angle) * 0.88), 0.05, 0.1, -1.0, Vector3.ZERO, 6)
	gauge(Vector3(-0.3, 1.9, 0.78))
	gauge(Vector3(0.3, 1.9, 0.78))
	pipe([Vector3(0, 3.7, 0), Vector3(0, 5.4, 0), Vector3(0, 5.4, -3.0)], 0.28)
	pipe([Vector3(0.7, 0.9, 0), Vector3(1.6, 0.9, 0), Vector3(1.6, 0.2, 0)], 0.2)
	ring("paint_red", Vector3(0, 1.1, 0.92), 0.3, 0.035, Vector3(90, 0, 0), 16)
	flywheel(Vector3(0, 1.7, -1.35), 0.0, 1.35)


func girder(a: Vector3, b: Vector3, size: float = 0.32, material: String = "rust") -> void:
	var along := b - a
	var flat := Vector3(along.x, 0, along.z)
	var yaw := rad_to_deg(atan2(along.x, along.z)) if flat.length() > 0.01 else 0.0
	var pitch := -rad_to_deg(atan2(along.y, flat.length()))
	var middle := (a + b) * 0.5
	var turn := Vector3(pitch, yaw, 0)
	var up := Basis.from_euler(turn * (PI / 180.0)).y
	for side: float in [-1.0, 1.0]:
		box(material, middle + up * side * size * 0.45, Vector3(size * 0.75, size * 0.12, along.length()), turn)
	box(material, middle, Vector3(size * 0.12, size * 0.8, along.length()), turn)


func hanging_lamp(at: Vector3, drop: float, color: String = WARM, energy: float = 2.8, reach: float = 8.5) -> void:
	moving(at, rng.randf() * 180.0, "sway", rng.randf_range(0.7, 1.1), Vector3(1, 0, 0.4), func() -> void:
		tube("iron", [Vector3.ZERO, Vector3(0, -drop, 0)], 0.018)
		lathe("paint", Vector3(0, -drop - 0.05, 0), [Vector2(0.42, -0.12), Vector2(0.36, 0.0), Vector2(0.12, 0.18), Vector2(0.05, 0.26)], Vector3.ZERO, 16)
		ball("light:%s:3.4" % color, Vector3(0, -drop - 0.13, 0), Vector3.ONE * 0.2)
	)
	halo(at + Vector3(0, -drop - 0.15, 0), color, 2.6, 0.6)
	shaft(at + Vector3(0, -drop - 0.2, 0), at + Vector3(0, -drop - 3.6, 0), 0.5, 3.4, color, 0.10)
	if energy > 0.0:
		light(at + Vector3(0, -drop - 0.4, 0), color, energy, reach)


func chain(a: Vector3, b: Vector3, sag: float, link: float = 0.16) -> void:
	var count := maxi(2, int(a.distance_to(b) / (link * 1.35)))
	for index in count:
		var t := (index + 0.5) / count
		var at := a.lerp(b, t) - Vector3(0, sin(t * PI) * sag, 0)
		var along := b - a
		ring("iron", at, link * 0.55, link * 0.13, Vector3(90 if index % 2 == 0 else 0, rad_to_deg(atan2(along.x, along.z)) + 90.0, 90 if absf(along.y) > absf(along.x) + absf(along.z) else 0), 8)


func tank(color: String = "#58e0b0") -> void:
	lathe("plate", Vector3.ZERO, [Vector2(0.001, 0), Vector2(0.85, 0), Vector2(0.85, 0.5), Vector2(0.68, 0.6)], Vector3.ZERO, 18)
	lathe("light:%s:0.55" % color, Vector3(0, 0.6, 0), [Vector2(0.58, 0), Vector2(0.58, 2.2)], Vector3.ZERO, 18)
	lathe("plate", Vector3(0, 2.8, 0), [Vector2(0.68, 0), Vector2(0.85, 0.1), Vector2(0.8, 0.45), Vector2(0.4, 0.7), Vector2(0.001, 0.7)], Vector3.ZERO, 18)
	for index in 5:
		var angle := TAU * index / 5.0 + 0.3
		box("iron", Vector3(sin(angle) * 0.66, 1.7, cos(angle) * 0.66), Vector3(0.08, 2.3, 0.08))
	coral_tree(Vector3(0, 0.6, 0.5), 1.5)
	halo(Vector3(0, 1.7, 0.6), color, 4.2, 0.35)
	pipe([Vector3(0, 3.4, 0), Vector3(0, 5.4, 0)], 0.14)


# --- Interiors ---------------------------------------------------------------

func bookcase(width: float = 2.4, height: float = 3.2) -> void:
	box("panel", Vector3(0, height * 0.5, -0.2), Vector3(width, height, 0.1))
	for side: float in [-1.0, 1.0]:
		box("panel", Vector3(side * width * 0.5, height * 0.5, 0), Vector3(0.12, height, 0.5))
	box("panel", Vector3(0, height, 0.03), Vector3(width + 0.3, 0.16, 0.62))
	box("panel", Vector3(0, 0.1, 0.03), Vector3(width + 0.2, 0.2, 0.58))
	for shelf in int(height / 0.55):
		var y := 0.22 + shelf * 0.55
		box("panel", Vector3(0, y, 0), Vector3(width, 0.06, 0.46))
		var x := -width * 0.5 + 0.12
		while x < width * 0.5 - 0.18:
			var thick := snappedf(rng.randf_range(0.04, 0.1), 0.02)
			if rng.randf() < 0.86:
				var tall := snappedf(rng.randf_range(0.28, 0.42), 0.04)
				box(["carpet", "timber", "oilskin", "weed", "wood"][rng.randi() % 5], Vector3(x + thick * 0.5, y + 0.03 + tall * 0.5, 0.02), Vector3(thick, tall, 0.28), Vector3(0, 0, rng.randf_range(-2, 7) if rng.randf() < 0.3 else 0.0))
			x += thick + 0.012


func table(width: float = 2.2, depth: float = 1.1, material: String = "wood") -> void:
	box(material, Vector3(0, 0.86, 0), Vector3(width, 0.09, depth))
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			lathe("timber", Vector3(x * (width * 0.5 - 0.12), 0, z * (depth * 0.5 - 0.12)), [Vector2(0.05, 0), Vector2(0.07, 0.2), Vector2(0.04, 0.35), Vector2(0.075, 0.6), Vector2(0.07, 0.82)], Vector3.ZERO, 8)


func globe(at: Vector3) -> void:
	ball("oilskin", at + Vector3(0, 0.95, 0), Vector3.ONE * 0.85)
	ring("brass", at + Vector3(0, 0.95, 0), 0.5, 0.025, Vector3(70, 20, 0))
	lathe("timber", at, [Vector2(0.4, 0), Vector2(0.3, 0.06), Vector2(0.06, 0.12), Vector2(0.05, 0.5)], Vector3.ZERO, 10)


## Stack of glass prisms around a flame, like a first-order lighthouse lens.
func great_lens(radius: float, energy: float = 4.0) -> void:
	lathe("brass", Vector3.ZERO, [Vector2(0.001, 0), Vector2(radius * 0.8, 0), Vector2(radius * 0.8, 0.15), Vector2(radius * 0.45, 0.3), Vector2(radius * 0.45, 0.7), Vector2(radius * 0.9, 0.85), Vector2(radius * 0.9, 1.0), Vector2(0.001, 1.0)], Vector3.ZERO, 20)
	var rings := 11
	for index in rings:
		var t := (index + 0.5) / rings * 2.0 - 1.0
		var y := 1.0 + radius * 1.3 * (t + 1.0)
		var wide := radius * sqrt(1.0 - t * t * 0.62)
		lathe("light:#ffd38a:%.1f" % (1.9 - absf(t) * 1.2), Vector3(0, y, 0), [Vector2(wide * 0.93, -0.05 * radius), Vector2(wide, 0.0), Vector2(wide * 0.93, 0.06 * radius)], Vector3.ZERO, 20)
		ring("brass", Vector3(0, y + radius * 0.10, 0), wide * 0.94, 0.02 * radius, Vector3.ZERO, 20)
	for index in 6:
		var points: Array = []
		for step in 7:
			var t := step / 3.0 - 1.0
			var wide := radius * sqrt(1.0 - t * t * 0.62) * 1.03
			points.append(Vector3(sin(TAU * index / 6.0) * wide, 1.0 + radius * 1.3 * (t + 1.0), cos(TAU * index / 6.0) * wide))
		tube("brass", points, 0.035 * radius, -1.0, 2, 6)
	lathe("brass", Vector3(0, 1.0 + radius * 2.6, 0), [Vector2(radius * 0.66, 0), Vector2(radius * 0.5, 0.15), Vector2(radius * 0.15, 0.4), Vector2(0.001, 0.6)], Vector3.ZERO, 20)
	halo(Vector3(0, 1.0 + radius * 1.3, 0), "#ffd58a", radius * 6.0, 0.7)
	if energy > 0.0:
		light(Vector3(0, 1.0 + radius * 1.3, radius * 1.4), "#ffd08a", energy, 13.0)


func bed() -> void:
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			post("paint_white", Vector3(x * 0.48, 0, z * 1.0), 0.03, 1.15 if z < 0.0 else 0.85, -1.0, Vector3.ZERO, 6)
	for end: float in [-1.0, 1.0]:
		for bar in 5:
			tube("paint_white", [Vector3(-0.4 + bar * 0.2, 0.45, end), Vector3(-0.4 + bar * 0.2, 0.8, end)], 0.015)
		tube("paint_white", [Vector3(-0.48, 0.82, end), Vector3(0.48, 0.82, end)], 0.025)
	box("cloth", Vector3(0, 0.52, 0), Vector3(0.94, 0.2, 1.95))
	ball("cloth", Vector3(0, 0.68, -0.72), Vector3(0.7, 0.2, 0.4))
	sheet("cloth", Vector3(-0.5, 0.65, 0.9), Vector3(-0.5, 0.65, -0.3), Vector3(-0.56, 0.12, 0.8), Vector3(-0.58, 0.3, -0.2), Vector3.ZERO, 0.03)


# --- Living things -----------------------------------------------------------

func coral_tree(at: Vector3, size: float, material: String = "coral") -> void:
	for branch in 5:
		var angle := TAU * branch / 5.0 + rng.randf()
		var lean := Vector3(sin(angle), 0, cos(angle)) * size * rng.randf_range(0.2, 0.45)
		var middle := at + lean * 0.7 + Vector3(0, size * 0.45, 0)
		tube(material, [at, middle, at + lean + Vector3(0, size * rng.randf_range(0.7, 1.0), 0)], size * 0.055, size * 0.02, 3, 5)
		for twig in 2:
			var tip := middle + Vector3(rng.randf_range(-0.28, 0.28), rng.randf_range(0.2, 0.45), rng.randf_range(-0.28, 0.28)) * size
			tube(material, [middle, tip], size * 0.032, size * 0.014, 1, 5)
			ball(material, tip, Vector3.ONE * size * 0.05)


func anemones(at: Vector3, color: String, count: int = 5, spread: float = 0.6) -> void:
	for index in count:
		var spot := at + Vector3(rng.randf_range(-spread, spread), 0, rng.randf_range(-spread, spread))
		var tall := rng.randf_range(0.25, 0.6)
		tube("weed", [spot, spot + Vector3(0.05, tall, 0.03)], 0.04, 0.025, 1, 5)
		ball("light:%s:2.0" % color, spot + Vector3(0.05, tall + 0.04, 0.03), Vector3.ONE * rng.randf_range(0.07, 0.15))
	halo(at + Vector3(0, 0.4, 0.2), color, spread * 4.0, 0.4)


func tentacle(points: Array, radius: float) -> void:
	tube("flesh", points, radius, radius * 0.22, 6, 9)


## Pair of whale ribs meeting overhead, arch across X.
func rib_pair(width: float, height: float, thickness: float, material: String = "bone") -> void:
	for side: float in [-1.0, 1.0]:
		tube(material, [Vector3(side * width * 0.40, -0.4, 0.2), Vector3(side * width * 0.52, height * 0.32, 0.05), Vector3(side * width * 0.44, height * 0.72, -0.1), Vector3(side * width * 0.18, height * 0.97, -0.05), Vector3(side * 0.12, height, 0)], thickness, thickness * 0.55, 4, 9)
		ball(material, Vector3(side * width * 0.40, 0.0, 0.2), Vector3(thickness * 3.4, thickness * 2.2, thickness * 3.0))
	ball(material, Vector3(0, height + thickness * 0.4, 0), Vector3(thickness * 4.0, thickness * 3.2, thickness * 5.0))
	box(material, Vector3(0, height + thickness * 2.2, 0), Vector3(thickness * 0.7, thickness * 3.4, thickness * 1.6), Vector3(18, 0, 0))


func candles(at: Vector3, count: int, lit: float = 0.0) -> void:
	for index in count:
		var spot := at + Vector3(rng.randf_range(-0.45, 0.45), 0, rng.randf_range(-0.3, 0.3))
		var tall := rng.randf_range(0.12, 0.42)
		post("bone", spot, 0.045, tall, 0.04, Vector3.ZERO, 7)
		ball("light:#ffb95e:4.0", spot + Vector3(0, tall + 0.05, 0), Vector3(0.035, 0.09, 0.035))
	halo(at + Vector3(0, 0.4, 0.1), "#ff9a40", 2.2, 0.55)
	if lit > 0.0:
		light(at + Vector3(0, 0.9, 0.3), "#ff9a48", lit, 7.5)


# --- Ways out ------------------------------------------------------------------

const DOOR := Vector2(2.0, 2.65)
const AIRLOCK_LENGTH := 5.4

## next node id -> {"frame": Transform3D of the sill, -Z leads out, "leaves": , "via": , "inside": }
var gates: Dictionary = {}


## Wall along X, pierced from the floor at the given offsets.
func pierced_wall(material: String, at: Vector3, size: Vector3, doors: Array, sill: float = 0.0) -> void:
	var top := at.y + size.y * 0.5
	var bottom := at.y - size.y * 0.5
	var from := at.x - size.x * 0.5
	var half := DOOR.x * 0.5 + 0.2
	var head := sill + DOOR.y + 0.15
	for door: float in doors + [INF]:
		var to := minf(door - half, at.x + size.x * 0.5)
		if to - from > 0.02:
			box(material, Vector3((from + to) * 0.5, at.y, at.z), Vector3(to - from, size.y, size.z))
		if door != INF:
			if top > head:
				box(material, Vector3(door, (head + top) * 0.5, at.z), Vector3(half * 2.0, top - head, size.z))
			if sill - bottom > 0.05:
				box(material, Vector3(door, (sill + bottom) * 0.5, at.z), Vector3(half * 2.0, sill - bottom, size.z))
		from = door + half


## A real door the camera walks through towards `next_id`. With a shell it is a
## small building of its own; without one it sits in a pierced wall.
func gate(next_id: String, at: Vector3, yaw: float, inside: String, via: Array = [], shell: String = "", glow: String = WARM) -> void:
	var frame := Transform3D(Basis(Vector3.UP, deg_to_rad(yaw)), at)
	var leaves: Array[Node3D] = []
	var trim: String = {"timber": "timber", "stone": "ashlar", "iron": "rust"}[inside]
	place(at, yaw, func() -> void:
		_door_frame(inside)
		ball("light:%s:3.0" % glow, Vector3(0, 3.28, 0.42), Vector3(0.22, 0.3, 0.22))
		box("iron", Vector3(0, 3.48, 0.24), Vector3(0.1, 0.08, 0.5))
		halo(Vector3(0, 3.28, 0.5), glow, 3.0, 0.5)
		leaves.append_array(_door_leaves(inside))
		if shell != "":
			var length := AIRLOCK_LENGTH + 0.5
			for side: float in [-1.0, 1.0]:
				box(shell, Vector3(side * 1.6, 2.15, -length * 0.5 - 0.02), Vector3(0.4, 4.3, length))
				box("slate" if shell != "plate" else "paint", Vector3(side * 1.05, 4.98, -length * 0.5 + 0.1), Vector3(2.5, 0.14, length + 0.7), Vector3(0, 0, -side * 33.0))
				# Corner piers and lit slits: a building, not a box.
				box(trim, Vector3(side * 1.72, 2.1, 0.08), Vector3(0.42, 4.2, 0.5))
				box(trim, Vector3(side * 1.72, 0.25, 0.1), Vector3(0.6, 0.5, 0.7))
				box(trim, Vector3(side * 1.72, 4.25, 0.1), Vector3(0.62, 0.2, 0.74))
			box(shell, Vector3(0, 2.15, -length), Vector3(3.6, 4.3, 0.3))
			for level in 7:
				box(shell, Vector3(0, 3.22 + level * 0.36, -0.16), Vector3(3.5 - maxf(0.0, level - 2.6) * 0.85, 0.37, 0.3))
			post("light:%s:1.3" % glow, Vector3(0, 4.3, 0.0), 0.36, 0.05, -1.0, Vector3(90, 0, 0), 18)
			ring(trim, Vector3(0, 4.3, 0.04), 0.4, 0.09, Vector3(90, 0, 0), 18)
			box("iron", Vector3(0, 4.3, 0.06), Vector3(0.05, 0.72, 0.05))
			box("iron", Vector3(0, 4.3, 0.06), Vector3(0.72, 0.05, 0.05))
	)
	gates[next_id] = {"frame": frame, "leaves": leaves, "via": via, "inside": inside}


func _door_frame(inside: String) -> void:
	var trim: String = {"timber": "timber", "stone": "ashlar", "iron": "rust"}[inside]
	for side: float in [-1.0, 1.0]:
		box(trim, Vector3(side * (DOOR.x * 0.5 + 0.2), DOOR.y * 0.5, 0), Vector3(0.4, DOOR.y, 0.5))
	box(trim, Vector3(0, DOOR.y + 0.2, 0), Vector3(DOOR.x + 0.9, 0.42, 0.56))
	box(trim, Vector3(0, 0.0, 0), Vector3(DOOR.x, 0.07, 0.7))


func _door_leaves(inside: String) -> Array[Node3D]:
	var leaves: Array[Node3D] = []
	for side: float in [-1.0, 1.0]:
		leaves.append(moving(Vector3(side * DOOR.x * 0.5, 0.04, -0.05), 0, "still", 0.0, Vector3.UP, func() -> void:
			var middle := -side * DOOR.x * 0.25
			if inside == "iron":
				box("paint", Vector3(middle, DOOR.y * 0.5, 0), Vector3(DOOR.x * 0.5 - 0.02, DOOR.y - 0.06, 0.1))
				for level: float in [0.35, 1.25, 2.3]:
					box("rust", Vector3(middle, level, 0), Vector3(DOOR.x * 0.5 - 0.1, 0.12, 0.16))
				ring("brass", Vector3(middle, 1.8, 0), 0.2, 0.05, Vector3(90, 0, 0), 16)
				post("glass", Vector3(middle, 1.8, -0.06), 0.2, 0.12, -1.0, Vector3(90, 0, 0), 16)
			else:
				for plank in 4:
					box("wood", Vector3(-side * (0.125 + plank * 0.245), DOOR.y * 0.5, 0), Vector3(0.235, DOOR.y - 0.06, 0.09))
				for level: float in [0.4, 2.2]:
					box("iron", Vector3(middle, level, 0), Vector3(DOOR.x * 0.5 - 0.06, 0.11, 0.14))
				ball("brass", Vector3(-side * (DOOR.x * 0.5 - 0.12), 1.2, 0), Vector3(0.12, 0.12, 0.26))
		))
	return leaves


## Closed passage from its sill (z 0) to a second door at -AIRLOCK_LENGTH. While
## the camera is inside nothing else is visible: the place behind it is swapped.
func airlock(inside: String) -> void:
	var skin: Array = {"timber": ["panel", "wood", "timber"], "stone": ["ashlar", "cobble", "stone"], "iron": ["plate", "grate", "rust"]}[inside]
	var length := AIRLOCK_LENGTH - 0.5
	var middle := -AIRLOCK_LENGTH * 0.5
	box(skin[1], Vector3(0, -0.12, middle), Vector3(2.6, 0.3, AIRLOCK_LENGTH + 0.1))
	box(skin[0], Vector3(0, 3.0, middle), Vector3(2.8, 0.3, length + 0.3))
	for side: float in [-1.0, 1.0]:
		box(skin[0], Vector3(side * 1.32, 1.45, middle), Vector3(0.3, 3.0, length + 0.3))
		box(skin[2], Vector3(side * 1.14, 0.95, middle), Vector3(0.08, 0.14, length))
		box(skin[2], Vector3(side * 1.12, 0.14, middle), Vector3(0.1, 0.22, length))
	for index in 4:
		box(skin[2], Vector3(0, 2.8, -0.9 - index * 1.2), Vector3(2.3, 0.16, 0.16))
	if inside == "iron":
		pipe([Vector3(-1.0, 2.5, -0.5), Vector3(-1.0, 2.5, -length)], 0.09)
		pipe([Vector3(-1.02, 2.2, -0.5), Vector3(-1.02, 2.2, -length)], 0.05, "brass")
	var tone: String = "#ff8a5a" if inside == "iron" else WARM
	lamp(Vector3(0.9, 2.35, middle - 0.4), tone, 2.2, 5.0, 0.13)
	place(Vector3(0, 0, -AIRLOCK_LENGTH), 0, func() -> void:
		_door_frame(inside)
		gates["exit"] = {"leaves": _door_leaves(inside)}
	)
	commit()


## The doors are thrown open, away from whoever walks in.
static func open_gate(leaves: Array[Node3D], seconds: float) -> void:
	for index in leaves.size():
		var leaf := leaves[index]
		var turn := deg_to_rad(96.0) * (1.0 if index == 0 else -1.0)
		var swing := leaf.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		swing.tween_property(leaf, "rotation:y", leaf.rotation.y + turn, seconds)


## Closed door shown behind the player once the entry passage is gone.
var rear_door: Node3D


## Wall behind the player, around the default entrance (sill at z 15.2).
func rear(material: String, width: float, height: float, inside: String = "timber") -> void:
	pierced_wall(material, Vector3(0, height * 0.5, 15.55), Vector3(width, height, 0.3), [0.0])
	rear_door = moving(Vector3(0, 0, 15.4), 180, "still", 1.0, Vector3.UP, func() -> void:
		_door_frame(inside)
		box({"timber": "wood", "stone": "wood", "iron": "plate"}[inside], Vector3(0, DOOR.y * 0.5, -0.1), Vector3(DOOR.x + 0.1, DOOR.y, 0.12))
		for level: float in [0.5, 1.4, 2.2]:
			box("iron", Vector3(0, level, -0.02), Vector3(DOOR.x, 0.1, 0.06))
	)
	rear_door.visible = false


func close_rear() -> void:
	if rear_door != null:
		rear_door.visible = true


# --- Things that come at the player --------------------------------------------

## Built at its own origin, front toward +Z; shot apart or taken in the face.
func menace(kind: String) -> void:
	match kind:
		"container":
			box("paint_red", Vector3(0, 0, 0), Vector3(5.2, 2.5, 2.4))
			for index in 9:
				box("rust", Vector3(-2.4 + index * 0.6, 0, 1.22), Vector3(0.12, 2.4, 0.08))
			for x: float in [-2.2, 2.2]:
				tube("iron", [Vector3(x, 1.2, 0), Vector3(0, 6.0, 0)], 0.05, -1.0, 1, 6)
			tube("iron", [Vector3(0, 6.0, 0), Vector3(0, 16, 0)], 0.07, -1.0, 1, 6)
		"chandelier":
			for level in 3:
				ring("brass", Vector3(0, level * 0.55, 0), 1.7 - level * 0.45, 0.09)
				for index in 12 - level * 3:
					var way := Vector3(0, level * 0.55, 1.7 - level * 0.45).rotated(Vector3.UP, TAU * index / (12.0 - level * 3))
					post("bone", way, 0.04, 0.22)
					ball("light:#ffb95e:4.0", way + Vector3(0, 0.3, 0), Vector3(0.09, 0.17, 0.09))
					ball("glass", way - Vector3(0, 0.22, 0), Vector3(0.1, 0.3, 0.1))
			tube("brass", [Vector3(0, 0, 0), Vector3(0, 2.2, 0)], 0.09)
			halo(Vector3(0, 0.6, 0.6), WARM, 6.0, 0.6)
		"boulder":
			rock("reef", Vector3.ZERO, Vector3(3.0, 2.8, 2.8), 20.0)
			anemones(Vector3(0, 0.9, 1.0), GREEN, 7, 0.9)
		"tram":
			box("paint_red", Vector3(0, 0.5, -2.0), Vector3(2.9, 1.3, 6.0))
			box("paint_white", Vector3(0, 1.7, -2.0), Vector3(2.8, 1.2, 6.0))
			box("slate", Vector3(0, 2.45, -2.0), Vector3(3.1, 0.25, 6.4))
			for x: float in [-0.85, 0.0, 0.85]:
				box("glass", Vector3(x, 1.7, 1.02), Vector3(0.7, 0.85, 0.05))
			ball("light:#ffe6b0:6.0", Vector3(0, 0.7, 1.1), Vector3(0.45, 0.45, 0.2))
			halo(Vector3(0, 0.7, 1.5), "#ffe6b0", 5.0, 0.9)
			for x: float in [-1.0, 1.0]:
				for z: float in [0.0, -3.6]:
					post("iron", Vector3(x, -0.35, z), 0.5, 0.2, -1.0, Vector3(0, 0, 90), 16)
		"tentacle":
			for index in 3:
				var x := (index - 1) * 1.1
				tentacle([Vector3(x * 2.0, -3.5, -2.0), Vector3(x * 1.6, 0.4, -1.4), Vector3(x, 1.9, 0.0), Vector3(x * 0.4, 0.8, 1.2)], 0.62)
			anemones(Vector3(0, 0.4, 0.6), "#ff8a70", 6, 0.8)
		"bell":
			lathe("brass", Vector3(0, -1.3, 0), [Vector2(1.5, 0), Vector2(1.38, 0.25), Vector2(1.0, 0.9), Vector2(0.86, 1.9), Vector2(0.6, 2.4), Vector2(0.001, 2.6)], Vector3.ZERO, 28)
			ring("brass", Vector3(0, -1.1, 0), 1.48, 0.07)
			tube("iron", [Vector3(0, 1.2, 0), Vector3(0, 12, 0)], 0.08, -1.0, 1, 6)
	commit()
