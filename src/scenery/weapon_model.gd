extends "res://src/scenery/scenery_kit.gd"

## Weapon held in view, built from the scenery kit. Muzzle toward -Z.

var muzzle_at := Vector3(0, 0.1, -0.5)
var kick: float = 0.0
var _finish: String


func assemble(weapon: String, finish: String) -> void:
	_finish = finish
	call("_" + weapon)
	commit()
	for part: Node in get_children():
		(part as MeshInstance3D).layers = 2
		(part as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _part(name_of_part: String) -> String:
	return "finish:%s:%s" % [_finish, name_of_part]


func _pipe(part: String, at: Vector3, radius: float, length: float, sides: int = 14) -> void:
	post(_part(part), at, radius, length, -1.0, Vector3(-90, 0, 0), sides)


func _handle(z: float, height: float = 0.2) -> void:
	box(_part("grip"), Vector3(0, -height * 0.5, z), Vector3(0.05, height, 0.075), Vector3(-16, 0, 0))
	for ridge in 4:
		box(_part("trim"), Vector3(0, -0.04 - ridge * height * 0.19, z + (ridge * 0.19 - 0.34) * height * 0.28), Vector3(0.054, 0.008, 0.078), Vector3(-16, 0, 0))
	ring(_part("body"), Vector3(0, -0.03, z - 0.085), 0.036, 0.007, Vector3(0, 0, 90), 16)
	box(_part("trim"), Vector3(0, -0.02, z - 0.075), Vector3(0.012, 0.04, 0.012), Vector3(-18, 0, 0))


func _none() -> void:
	muzzle_at = Vector3(0, 0.065, -0.34)
	_handle(0.02)
	box(_part("body"), Vector3(0, 0.02, -0.11), Vector3(0.046, 0.05, 0.31))
	box(_part("body"), Vector3(0, 0.068, -0.12), Vector3(0.052, 0.052, 0.36))
	for groove in 6:
		box(_part("trim"), Vector3(0, 0.068, 0.03 - groove * 0.013), Vector3(0.055, 0.044, 0.005))
	_pipe("trim", Vector3(0, 0.068, -0.29), 0.016, 0.03)
	box(_part("trim"), Vector3(0.027, 0.075, -0.13), Vector3(0.004, 0.022, 0.07))
	for sight: float in [-0.285, 0.045]:
		box(_part("trim"), Vector3(0, 0.1, sight), Vector3(0.014, 0.016, 0.02))


func _magnum() -> void:
	muzzle_at = Vector3(0, 0.075, -0.52)
	_handle(0.05, 0.23)
	box(_part("body"), Vector3(0, 0.045, -0.06), Vector3(0.042, 0.13, 0.2))
	_pipe("body", Vector3(0, 0.05, -0.02), 0.052, 0.13, 18)
	for chamber in 6:
		var way := Vector2(0.041, 0).rotated(TAU * chamber / 6.0)
		_pipe("trim", Vector3(way.x, 0.05 + way.y, -0.015), 0.013, 0.14, 8)
	_pipe("body", Vector3(0, 0.075, -0.15), 0.024, 0.36)
	box(_part("body"), Vector3(0, 0.038, -0.3), Vector3(0.026, 0.05, 0.28))
	box(_part("trim"), Vector3(0, 0.106, -0.32), Vector3(0.012, 0.012, 0.34))
	box(_part("trim"), Vector3(0, 0.12, -0.49), Vector3(0.008, 0.026, 0.03))
	box(_part("trim"), Vector3(0, 0.11, 0.065), Vector3(0.014, 0.05, 0.02), Vector3(-34, 0, 0))


func _shotgun() -> void:
	muzzle_at = Vector3(0, 0.09, -0.78)
	_handle(0.08, 0.18)
	box(_part("body"), Vector3(0, 0.05, -0.02), Vector3(0.06, 0.11, 0.3))
	box(_part("grip"), Vector3(0, 0.0, 0.26), Vector3(0.05, 0.12, 0.3), Vector3(10, 0, 0))
	_pipe("body", Vector3(0, 0.09, -0.12), 0.025, 0.68)
	_pipe("body", Vector3(0, 0.035, -0.12), 0.022, 0.52)
	box(_part("grip"), Vector3(0, 0.035, -0.42), Vector3(0.07, 0.06, 0.2))
	for rib in 7:
		box(_part("trim"), Vector3(0, 0.035, -0.34 - rib * 0.026), Vector3(0.074, 0.064, 0.008))
	for band: float in [-0.6, -0.2]:
		ring(_part("trim"), Vector3(0, 0.064, band), 0.05, 0.007, Vector3(90, 0, 0), 14)
	for shell in 4:
		_pipe("trim", Vector3(0.045, 0.03 + shell * 0.001, 0.02 - shell * 0.034 + 0.06), 0.013, 0.028, 8)


func _smg() -> void:
	muzzle_at = Vector3(0, 0.06, -0.5)
	_handle(0.04, 0.18)
	box(_part("body"), Vector3(0, 0.055, -0.08), Vector3(0.06, 0.085, 0.38))
	_pipe("trim", Vector3(0, 0.06, -0.26), 0.022, 0.23)
	for hole in 5:
		ring(_part("body"), Vector3(0, 0.06, -0.29 - hole * 0.04), 0.026, 0.006, Vector3(90, 0, 0), 12)
	box(_part("body"), Vector3(0, -0.09, -0.16), Vector3(0.034, 0.26, 0.055), Vector3(-9, 0, 0))
	box(_part("grip"), Vector3(0, -0.02, -0.25), Vector3(0.04, 0.11, 0.045), Vector3(8, 0, 0))
	box(_part("trim"), Vector3(0, 0.11, -0.06), Vector3(0.02, 0.02, 0.3))
	for rail: float in [-0.018, 0.018]:
		tube(_part("trim"), [Vector3(rail, 0.07, 0.1), Vector3(rail, 0.06, 0.32), Vector3(rail, -0.05, 0.34)], 0.007, -1.0, 4, 6)


func _crossbow() -> void:
	muzzle_at = Vector3(0, 0.09, -0.62)
	_handle(0.08, 0.17)
	box(_part("grip"), Vector3(0, 0.03, -0.12), Vector3(0.05, 0.06, 0.62))
	box(_part("grip"), Vector3(0, 0.0, 0.26), Vector3(0.045, 0.11, 0.24), Vector3(9, 0, 0))
	box(_part("body"), Vector3(0, 0.066, -0.14), Vector3(0.022, 0.014, 0.58))
	for side: float in [-1.0, 1.0]:
		tube(_part("body"), [Vector3(0, 0.055, -0.4), Vector3(side * 0.17, 0.06, -0.39), Vector3(side * 0.31, 0.066, -0.27)], 0.018, 0.009, 6, 8)
		tube(_part("trim"), [Vector3(side * 0.31, 0.068, -0.27), Vector3(0, 0.076, -0.04)], 0.0035, -1.0, 1, 5)
		ball(_part("trim"), Vector3(side * 0.31, 0.066, -0.27), Vector3.ONE * 0.03)
	_pipe("trim", Vector3(0, 0.086, -0.04), 0.008, 0.56, 8)
	lathe(_part("body"), Vector3(0, 0.086, -0.6), [Vector2(0.018, 0), Vector2(0.001, 0.07)], Vector3(-90, 0, 0), 4)


func _launcher() -> void:
	muzzle_at = Vector3(0, 0.07, -0.6)
	_handle(0.08, 0.19)
	box(_part("body"), Vector3(0, 0.03, 0.02), Vector3(0.07, 0.08, 0.2))
	_pipe("body", Vector3(0, 0.05, -0.06), 0.1, 0.16, 20)
	for chamber in 6:
		var way := Vector2(0.066, 0).rotated(TAU * chamber / 6.0)
		_pipe("trim", Vector3(way.x, 0.05 + way.y, -0.05), 0.028, 0.18, 10)
	_pipe("body", Vector3(0, 0.07, -0.22), 0.052, 0.38, 18)
	ring(_part("trim"), Vector3(0, 0.07, -0.59), 0.052, 0.01, Vector3(90, 0, 0), 18)
	ring(_part("trim"), Vector3(0, 0.07, -0.28), 0.056, 0.008, Vector3(90, 0, 0), 18)
	box(_part("grip"), Vector3(0, -0.05, -0.36), Vector3(0.045, 0.13, 0.05), Vector3(8, 0, 0))
	box(_part("grip"), Vector3(0, 0.0, 0.24), Vector3(0.055, 0.12, 0.26), Vector3(8, 0, 0))


func _tesla() -> void:
	muzzle_at = Vector3(0, 0.07, -0.56)
	_handle(0.05, 0.19)
	box(_part("body"), Vector3(0, 0.05, -0.04), Vector3(0.07, 0.11, 0.24))
	_pipe("grip", Vector3(0, 0.07, -0.14), 0.024, 0.34)
	for coil in 7:
		ring(_part("trim"), Vector3(0, 0.07, -0.18 - coil * 0.04), 0.052 - coil * 0.003, 0.009, Vector3(90, 0, 0), 18)
	ball("light:#9fe0ff:2.4", Vector3(0, 0.07, -0.52), Vector3.ONE * 0.07)
	for side: float in [-1.0, 1.0]:
		tube(_part("body"), [Vector3(side * 0.03, 0.05, -0.12), Vector3(side * 0.085, 0.07, -0.3), Vector3(side * 0.03, 0.07, -0.55)], 0.009, 0.005, 6, 6)
		post("light:#9fe0ff:1.6", Vector3(side * 0.03, 0.1, 0.02), 0.012, 0.06, -1.0, Vector3.ZERO, 8)
