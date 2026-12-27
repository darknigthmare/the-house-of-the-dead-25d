extends SceneTree

## Renders an arena of Dossier Curien, back, middle and front planes, from the 3D kit.
## Needs a display:
## godot --path . --script tools/arena/render_planes.gd -- <arena> <output folder>

const SIZE := Vector2i(1672, 941)


## Condemned AMS post: the first stage of the original extension.
class AmsPost extends "res://src/scenery/saga_sets.gd":
	func build_plane(plane: String) -> void:
		plan = {"mood": "dim", "shell": "hall", "wall": "plate", "floor": "plate", "tank": "#7affc0"}
		glow = "#cfe6ff"
		rng.seed = 41
		_mood("cold_room", false, Color("#0c1418"), 0.012, Color("#7f97a6"), 0.62, 0.9)
		call("_" + plane)
		commit()

	func _back() -> void:
		box("plate", Vector3(0, -0.2, 0), Vector3(22, 0.4, 16))
		pierced_wall("paint", Vector3(0, 3.0, -4.6), Vector3(22, 6.4, 0.4), [])
		box("plate", Vector3(0, 0.55, -4.36), Vector3(22, 1.1, 0.12))
		box("brass", Vector3(0, 1.16, -4.34), Vector3(22, 0.07, 0.16))
		box("iron", Vector3(0, 5.2, -2.0), Vector3(22, 0.3, 6.0))
		for index in 7:
			var x := -9.6 + index * 3.2
			if index == 3:
				continue
			girder(Vector3(x, 0, -4.2), Vector3(x, 5.2, -4.2), 0.24, "iron")
		# The way out, planked over in a hurry.
		place(Vector3(0, 0, -4.3), 0, func() -> void:
			box("paint_red", Vector3(0, 1.45, 0), Vector3(3.0, 2.9, 0.2))
			box("iron", Vector3(0, 2.98, 0.02), Vector3(3.4, 0.2, 0.34))
			for side: float in [-1.0, 1.0]:
				box("iron", Vector3(side * 1.6, 1.45, 0.02), Vector3(0.2, 2.9, 0.34))
				box("steel", Vector3(side * 0.22, 1.2, 0.16), Vector3(0.06, 0.5, 0.08))
			box("ebony", Vector3(-0.68, 1.95, 0.12), Vector3(0.7, 0.5, 0.06))
			box("ebony", Vector3(0.68, 1.95, 0.12), Vector3(0.7, 0.5, 0.06))
			box("glow:#ff5a40:2.2", Vector3(0, 3.24, 0.12), Vector3(0.9, 0.12, 0.08))
			box("iron", Vector3(0, 1.45, 0.12), Vector3(0.05, 2.9, 0.06))
			for board: Array in [[0.55, 9.0], [1.15, -6.0], [1.7, 4.0], [2.45, -11.0]]:
				box("wood", Vector3(0, board[0], 0.22), Vector3(3.5, 0.26, 0.07), Vector3(0, 0, board[1])))
		for item: Array in [["console", -6.6, -3.3, 0], ["server", -7.9, -3.7, 0], ["lockers", 4.3, -3.8, 0], ["generator", 7.6, -3.2, -20], ["stock", -3.95, -3.9, 0]]:
			place(Vector3(item[1], 0, item[2]), item[3], prop.bind(str(item[0])))
		pipe([Vector3(-11, 4.5, -4.1), Vector3(-2.2, 4.5, -4.1), Vector3(-2.2, 3.5, -4.1), Vector3(2.2, 3.5, -4.1), Vector3(2.2, 4.5, -4.1), Vector3(11, 4.5, -4.1)], 0.11)
		pipe([Vector3(-11, 4.1, -4.15), Vector3(-6.4, 4.1, -4.15), Vector3(-6.4, 0, -4.15)], 0.07, "brass")
		place(Vector3(5.9, 2.5, -4.36), 0, _mark.bind("screen"))
		place(Vector3(-4.4, 2.6, -4.36), 0, _mark.bind("vent"))
		hanging_lamp(Vector3(-4.6, 5.0, -2.4), 0.9, "#d7ecff", 3.4, 8.0)
		hanging_lamp(Vector3(4.6, 5.0, -2.4), 0.9, "#d7ecff", 2.6, 8.0)
		light(Vector3(0, 3.1, -3.4), "#ff4a34", 1.6, 4.0)
		light(Vector3(0, 2.6, 0.6), "#c8dce8", 3.4, 8.0)
		light(Vector3(-6.0, 2.2, 1.5), "#9fc4e0", 2.4, 9.0)
		light(Vector3(6.0, 2.2, 1.5), "#ffb070", 1.8, 9.0)
		_litter(8.0, -4.0, 420, "#1d2224", "#59605f", 0.05)

	func _mid() -> void:
		for side: float in [-1.0, 1.0]:
			girder(Vector3(side * 3.75, -0.6, -0.6), Vector3(side * 3.75, 6.0, -0.6), 0.34, "rust")
		place(Vector3(-3.45, 0, -0.9), 14, crate.bind(0.62))
		place(Vector3(3.5, 0, -0.8), -10, barrel.bind("iron"))
		light(Vector3(-2.5, 3.2, 2.2), "#d7ecff", 3.0, 9.0)
		light(Vector3(2.5, 3.2, 2.2), "#ffc090", 2.6, 9.0)

	func _front() -> void:
		for side: float in [-1.0, 1.0]:
			for sack: Array in [[0.0, 0.0], [0.55, 0.0], [0.26, 0.2]]:
				ball("oilskin", Vector3(side * (2.5 + sack[0]), 0.44 + sack[1], 1.2), Vector3(0.66, 0.26, 0.4))
		light(Vector3(0, 2.4, 3.4), "#9fb8c8", 1.6, 8.0)


func _initialize() -> void:
	_render.call_deferred()


func _render() -> void:
	var asked := OS.get_cmdline_user_args()
	for plane: String in ["back", "mid", "front"]:
		var view := SubViewport.new()
		view.size = SIZE * 2
		view.own_world_3d = true
		view.msaa_3d = Viewport.MSAA_4X
		view.transparent_bg = plane != "back"
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(view)
		var set_ := AmsPost.new()
		set_.build_plane(plane)
		view.add_child(set_)
		# Closer to the painted arenas than the campaign mood.
		set_.environment.adjustment_saturation = 0.72
		if plane != "back":
			set_.environment.background_mode = Environment.BG_CLEAR_COLOR
			set_.environment.fog_enabled = false
			set_.environment.glow_enabled = false
		var eye := Camera3D.new()
		eye.fov = 34.0
		eye.position = Vector3(0, 2.05, 6.6)
		view.add_child(eye)
		for index in 12:
			await process_frame
		var image := view.get_texture().get_image()
		image.convert(Image.FORMAT_RGB8 if plane == "back" else Image.FORMAT_RGBA8)
		image.resize(SIZE.x, SIZE.y, Image.INTERPOLATE_LANCZOS)
		image.save_png("%s/%s_%s.png" % [asked[1], asked[0], plane])
		view.queue_free()
	quit()
