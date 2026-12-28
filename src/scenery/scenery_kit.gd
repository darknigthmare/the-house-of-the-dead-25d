extends Node3D

## Procedural architecture kit. Pieces are appended to one batch per material
## and depth cell, so a set with hundreds of pieces costs a few dozen draw calls.

const MATERIAL_ROOT := "res://assets/environments_v2/materials/%s/%s_%s.png"
# Drawn by tools/blender/textures.py.
const PROP_ROOT := "res://assets/materials/%s/%s_%s.png"
const Arsenal := preload("res://src/gameplay/arsenal.gd")
const SHADERS := "res://src/scenery/shaders/%s.gdshader"
# Kept short so no batch is reached by more lamps than the renderer allows.
const CELL_DEPTH := 11.0
# name: [texture set, tiles per metre, tint, metal, roughness scale, wet]
const SURFACES := {
	"stone": ["estate_weathered_stone", 0.30, Vector3(1.15, 1.12, 1.05), 0.0, 1.0, 0.5],
	"ashlar": ["roof_gothic_stone", 0.36, Vector3(1.3, 1.25, 1.1), 0.0, 0.9, 0.45],
	"quay": ["sewer_slick_stone", 0.34, Vector3(1.5, 1.45, 1.35), 0.0, 0.8, 0.62],
	"cobble": ["garden_flagstone", 0.42, Vector3(1.25, 1.2, 1.15), 0.0, 0.85, 0.6],
	"brick": ["sewer_wet_brick", 0.42, Vector3(1.9, 1.35, 1.1), 0.0, 1.0, 0.5],
	"plaster": ["mansion_damp_plaster", 0.25, Vector3(0.62, 0.62, 0.60), 0.0, 1.0, 0.45],
	"limewash": ["mansion_damp_plaster", 0.25, Vector3(0.92, 0.95, 0.98), 0.0, 1.0, 0.4],
	"slate": ["roof_weathered_slate", 0.45, Vector3(0.9, 0.95, 1.0), 0.0, 0.7, 0.3],
	"wood": ["mansion_oak_door", 0.55, Vector3(0.62, 0.60, 0.58), 0.0, 1.0, 0.25],
	"deck": ["mansion_oak_door", 0.42, Vector3(0.85, 0.85, 0.86), 0.0, 0.85, 0.52],
	"timber": ["mansion_oak_door", 0.9, Vector3(0.42, 0.40, 0.38), 0.0, 1.0, 0.4],
	"panel": ["mansion_dark_wood_panel", 0.33, Vector3(1.9, 1.6, 1.35), 0.0, 0.75, 0.0],
	"books": ["library_dark_oak_shelf", 0.42, Vector3(1.8, 1.7, 1.5), 0.0, 1.0, 0.0],
	"carpet": ["mansion_worn_red_carpet", 0.5, Vector3(0.9, 0.9, 0.9), 0.0, 1.0, 0.0],
	"tile": ["mansion_marble_floor", 0.5, Vector3(0.62, 0.68, 0.66), 0.0, 0.6, 0.55],
	"rust": ["sewer_rusted_iron", 0.5, Vector3(1.15, 1.1, 1.05), 0.45, 0.95, 0.4],
	"iron": ["sewer_rusted_iron", 0.7, Vector3(0.42, 0.50, 0.56), 0.6, 0.75, 0.3],
	"paint": ["lab_painted_metal", 0.40, Vector3(1.1, 1.05, 1.0), 0.3, 0.8, 0.4],
	"paint_red": ["lab_painted_metal", 0.40, Vector3(2.2, 0.55, 0.36), 0.3, 0.8, 0.4],
	"paint_white": ["lab_grimy_glass", 0.30, Vector3(1.45, 1.38, 1.22), 0.1, 0.7, 0.4],
	"plate": ["lab_bio_machine_panel", 0.33, Vector3(1.1, 1.1, 1.05), 0.4, 0.8, 0.45],
	"grate": ["lab_grated_floor", 0.8, Vector3(1.7, 1.7, 1.7), 0.5, 0.8, 0.2],
	"brass": ["lab_grimy_glass", 0.6, Vector3(1.75, 1.15, 0.48), 0.85, 0.55, 0.0],
	"glass": ["lab_grimy_glass", 0.4, Vector3(0.30, 0.42, 0.46), 0.3, 0.22, 0.2],
	"rubble": ["garden_mud_moss", 0.55, Vector3(1.55, 1.40, 1.45), 0.0, 1.0, 0.1],
	"rock": ["garden_mud_moss", 0.38, Vector3(0.95, 1.05, 1.15), 0.0, 0.8, 0.55],
	"reef": ["sewer_slick_stone", 0.24, Vector3(1.15, 1.35, 1.35), 0.0, 0.75, 0.65],
	"oilskin": ["mansion_worn_red_carpet", 0.9, Vector3(0.5, 0.9, 1.5), 0.0, 0.7, 0.2],
	"coral": ["garden_mud_moss", 0.8, Vector3(3.4, 1.0, 1.05), 0.0, 0.7, 0.2],
	"sculpture": ["prop_marble", 0.55, Vector3(0.80, 0.82, 0.80), 0.0, 1.0, 0.45],
	"bone": ["prop_marble", 1.4, Vector3(1.0, 0.86, 0.62), 0.0, 0.9, 0.1],
	"cloth": ["prop_weave", 0.9, Vector3(0.85, 0.85, 0.83), 0.0, 1.0, 0.2],
	"rope": ["prop_straw", 1.1, Vector3(0.95, 0.90, 0.80), 0.0, 1.0, 0.0],
	"straw": ["prop_straw", 0.8, Vector3(1.05, 1.0, 0.9), 0.0, 1.0, 0.0],
	"weed": ["prop_leaf", 1.3, Vector3(0.80, 0.95, 0.80), 0.0, 0.8, 0.2],
	"leaf": ["prop_leaf", 0.8, Vector3(0.75, 0.85, 0.75), 0.0, 0.9, 0.15],
	"petal": ["prop_meat", 1.1, Vector3(0.85, 0.28, 0.32), 0.0, 1.0, 0.0],
	"bark": ["prop_bark", 0.8, Vector3(0.95, 0.95, 0.95), 0.0, 1.0, 0.3],
	"meat": ["prop_meat", 0.7, Vector3(0.62, 0.52, 0.50), 0.0, 0.8, 0.2],
	"leather": ["prop_leather", 1.6, Vector3(1.0, 1.0, 1.0), 0.0, 1.0, 0.0],
	"rubber": ["prop_leather", 2.2, Vector3(0.28, 0.32, 0.38), 0.0, 1.1, 0.2],
	"steel": ["prop_gunmetal", 0.8, Vector3(0.95, 0.98, 1.02), 0.55, 1.0, 0.1],
	"chrome": ["prop_gunmetal", 0.5, Vector3(1.35, 1.35, 1.38), 0.7, 0.5, 0.05],
	"copper": ["prop_gunmetal", 0.8, Vector3(1.7, 0.85, 0.50), 0.6, 0.9, 0.0],
	"ceramic": ["prop_marble", 0.8, Vector3(1.0, 0.94, 0.82), 0.0, 0.45, 0.0],
	"cardboard": ["prop_cardboard", 0.8, Vector3(1.0, 1.0, 1.0), 0.0, 1.0, 0.0],
	"flaked": ["prop_paint", 0.5, Vector3(0.75, 0.80, 0.82), 0.3, 1.0, 0.3],
	"sleeve": ["prop_weave", 0.9, Vector3(0.22, 0.25, 0.30), 0.0, 1.0, 0.0],
	"shell": ["lab_painted_metal", 0.4, Vector3(2.0, 0.35, 0.25), 0.0, 0.7, 0.0],
	"scope": ["lab_grimy_glass", 0.4, Vector3(0.20, 0.38, 0.55), 0.3, 0.15, 0.0],
	"shaftwood": ["mansion_oak_door", 0.9, Vector3(0.9, 0.85, 0.8), 0.0, 1.0, 0.0],
	"fletch": ["mansion_worn_red_carpet", 0.9, Vector3(1.6, 0.9, 0.7), 0.0, 1.0, 0.0],
	"ebony": ["mansion_dark_wood_panel", 0.33, Vector3(0.42, 0.38, 0.36), 0.05, 0.45, 0.0],
	"mattress": ["prop_weave", 0.6, Vector3(0.95, 0.86, 0.70), 0.0, 1.0, 0.0],
	"specimen": ["prop_meat", 0.8, Vector3(1.5, 1.6, 1.45), 0.0, 0.7, 0.0],
	"flesh": ["hermit_web_membrane", 0.26, Vector3(0.95, 0.30, 0.26), 0.0, 0.55, 0.3],
}
const MODELS := "res://assets/models/%s.glb"
const HELD_TILES := 5.0
const PICTURES: Array[String] = ["mansion-exterior", "mansion-hall", "underground-tunnel", "curien-laboratory"]
const GLASS: Array[String] = ["room", "liquid", "frosted"]
const VEIN_GLOW := {"flesh": Vector3(0.95, 0.20, 0.05)}

# Light that comes through a material (subsurface scattering).
const TRANSLUCENT := {"flesh": Vector3(2.6, 0.7, 0.4), "weed": Vector3(0.7, 1.0, 0.3), "leaf": Vector3(0.7, 1.0, 0.3), "petal": Vector3(1.6, 0.5, 0.4), "meat": Vector3(1.0, 0.3, 0.25), "specimen": Vector3(0.7, 0.6, 0.45), "coral": Vector3(1.6, 0.5, 0.4), "sculpture": Vector3(0.6, 0.62, 0.55), "bone": Vector3(0.9, 0.7, 0.45), "cloth": Vector3(0.7, 0.6, 0.45)}

static var _materials: Dictionary = {}
static var _shapes: Dictionary = {}
static var _grunge: ImageTexture

var rng := RandomNumberGenerator.new()
var piece_count: int = 0
# Read by light_rig.gd: the reflecting plane and the water that lights the walls.
var mirror_level: float = 0.0
var caustic_zone := Vector4.ZERO
var caustic_light := Vector2.ZERO
# Where god rays come from: a point and its radius or, in `ray_open` places, the
# direction of the moon and the size of its glow.
var ray_source := Vector4.ZERO
var ray_color := Color.BLACK
## A flash has just begun.
signal thundered

var ray_open: bool = false
var _xf := Transform3D.IDENTITY
var _batches: Dictionary = {}
var _motions: Array[Dictionary] = []
var _elapsed: float = 0.0


func _process(delta: float) -> void:
	_elapsed += delta
	for motion: Dictionary in _motions:
		var node := motion.node as Node3D
		var phase := _elapsed * float(motion.speed) + float(motion.phase)
		match str(motion.kind):
			"spin":
				node.rotation = (motion.axis as Vector3) * wrapf(phase, 0.0, TAU)
			"sway":
				node.rotation = (motion.axis as Vector3) * sin(phase) * 0.07
			"bob":
				node.position.y = float(motion.base) + sin(phase) * 0.12
				node.rotation = Vector3(sin(phase * 0.7) * 0.02, node.rotation.y, sin(phase * 0.9 + 1.0) * 0.045)
			"pulse":
				node.scale = Vector3.ONE * (1.0 + pow(maxf(0.0, sin(phase)), 6.0) * 0.07)
			"flicker":
				(node as Light3D).light_energy = float(motion.base) * (0.86 + 0.1 * sin(phase * 7.0) + 0.06 * sin(phase * 17.3))
			"lightning":
				var beat := fmod(phase, 9.0)
				if beat < fmod(phase - delta * float(motion.speed), 9.0):
					thundered.emit()
				(node as Light3D).light_energy = 2.2 * maxf(0.0, 1.0 - beat * 5.0) + 1.4 * maxf(0.0, 1.0 - absf(beat - 0.32) * 9.0)


# --- Materials ---------------------------------------------------------------

static func grunge() -> ImageTexture:
	if _grunge == null:
		var noise := FastNoiseLite.new()
		noise.seed = 71
		noise.frequency = 0.018
		noise.fractal_octaves = 5
		var image := noise.get_seamless_image(256, 256)
		image.generate_mipmaps()
		_grunge = ImageTexture.create_from_image(image)
	return _grunge


static func shader_material(shader: String, parameters: Dictionary) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = load(SHADERS % shader) as Shader
	if shader != "net":
		material.set_shader_parameter("grunge_map", grunge())
	for key: String in parameters:
		material.set_shader_parameter(key, parameters[key])
	return material


static func map_path(texture_set: String, map: String) -> String:
	return (PROP_ROOT if texture_set.begins_with("prop_") else MATERIAL_ROOT) % [texture_set, texture_set, map]


static func _maps(texture_set: String) -> Dictionary:
	var maps := {}
	for map: String in ["albedo", "normal", "orm"]:
		maps[map + "_map"] = load(map_path(texture_set, map))
	return maps


static func surface(id: String) -> Material:
	if _materials.has(id):
		return _materials[id]
	var material: Material
	if SURFACES.has(id):
		var data := SURFACES[id] as Array
		var maps := _maps(data[0])
		maps.merge({"tiles": data[1], "tint": data[2], "metal": data[3], "roughness_scale": data[4], "wet": data[5], "vein_glow": VEIN_GLOW.get(id, Vector3.ZERO), "translucency": TRANSLUCENT.get(id, Vector3.ZERO)})
		material = shader_material("surface", maps)
	elif id.begins_with("lacquer:"):
		# "lacquer:#rrggbb": car paint, dusty and scratched.
		var paint := Color(id.get_slice(":", 1))
		var coat := _maps("prop_gunmetal")
		coat.merge({"tiles": 0.35, "tint": Vector3(paint.r, paint.g, paint.b) * 2.0, "metal": 0.2, "roughness_scale": 0.62, "wet": 0.12})
		material = shader_material("surface", coat)
	elif id.begins_with("held:"):
		# Same surface at the scale of something held in the hand.
		var close := (surface(id.get_slice(":", 1)) as ShaderMaterial).duplicate() as ShaderMaterial
		close.set_shader_parameter("tiles", HELD_TILES)
		close.set_shader_parameter("wet", 0.0)
		close.set_shader_parameter("self_light", 0.32)
		material = close
	elif id.begins_with("finish:"):
		var finish := Arsenal.finish_material(id)
		var parameters := finish["values"] as Dictionary
		parameters.merge(_maps(finish.texture))
		material = shader_material("surface", parameters)
	elif id == "net":
		material = shader_material("net", {})
	elif id.begins_with("picture:"):
		var canvas := StandardMaterial3D.new()
		canvas.albedo_texture = load("res://assets/environments/%s.png" % PICTURES[int(id.get_slice(":", 1))])
		# Old varnish.
		canvas.albedo_color = Color(1.0, 0.86, 0.66)
		canvas.roughness = 0.4
		canvas.normal_enabled = true
		canvas.normal_texture = load(MATERIAL_ROOT % ["mansion_worn_red_carpet", "mansion_worn_red_carpet", "normal"])
		canvas.normal_scale = 0.35
		material = canvas
	elif id.get_slice(":", 0) in GLASS:
		# "room:#rrggbb:energy", "liquid:..." and "frosted:..."
		var tone := Color(id.get_slice(":", 1))
		material = shader_material("glass", {"color": tone, "energy": float(id.get_slice(":", 2)), "kind": GLASS.find(id.get_slice(":", 0))})
	else:
		# "light:#rrggbb:energy" is a self-lit pane or bulb.
		var parts := id.split(":")
		var lit := StandardMaterial3D.new()
		lit.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		lit.albedo_color = Color(parts[1]) * float(parts[2])
		material = lit
	_materials[id] = material
	return material


## Kit surface made from a texture set of the arcade environments.
static func surface_of(texture_set: String) -> Material:
	for id: String in SURFACES:
		if SURFACES[id][0] == texture_set:
			return surface(id)
	return surface("stone")


## Rain runs on the walls and pits the puddles; snow settles on what faces the sky.
static func set_weather(rain: float, snow: float) -> void:
	for id: String in _materials:
		if _materials[id] is ShaderMaterial and not (id.begins_with("held:") or id.begins_with("finish:")):
			_materials[id].set_shader_parameter("rain", rain)
			_materials[id].set_shader_parameter("snow", snow)


# --- Batching ----------------------------------------------------------------

# Packed arrays are appended through the untyped element: a cast would copy them.
func _emit(material: String, shape: Array, at: Transform3D) -> void:
	piece_count += 1
	var world := _xf * at
	var key := "%s|%d" % [material, floori(world.origin.z / CELL_DEPTH)]
	if not _batches.has(key):
		_batches[key] = [PackedVector3Array(), PackedVector3Array(), PackedVector2Array(), PackedColorArray()]
	var batch := _batches[key] as Array
	batch[0].append_array(world * (shape[0] as PackedVector3Array))
	batch[1].append_array(Transform3D(world.basis.inverse().transposed(), Vector3.ZERO) * (shape[1] as PackedVector3Array))
	batch[2].append_array(shape[2] as PackedVector2Array)
	batch[3].append_array(shape[3] if shape.size() > 3 else _plain(shape[0].size()))


## Vertex colours of a piece with neither baked shade nor worn edges.
static func _plain(count: int) -> PackedColorArray:
	var colors := PackedColorArray()
	colors.resize(count)
	colors.fill(Color.WHITE)
	return colors


## Bevels are worn: their triangles join corners that face different ways.
static func _wear(normals: PackedVector3Array) -> PackedColorArray:
	var colors := _plain(normals.size())
	for index in range(0, normals.size(), 3):
		if normals[index] != normals[index + 1] or normals[index] != normals[index + 2]:
			for corner in 3:
				colors[index + corner].g = 0.35
	return colors


## Model made in Blender (tools/blender), split by kit material.
static func _model_shapes(id: String) -> Dictionary:
	var key := "model:" + id
	if not _shapes.has(key):
		var shapes := {}
		var scene := (load(MODELS % id) as PackedScene).instantiate()
		for instance: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
			for part in instance.mesh.get_surface_count():
				var arrays := instance.mesh.surface_get_arrays(part)
				var points := PackedVector3Array()
				var normals := PackedVector3Array()
				var colors := PackedColorArray()
				for index: int in arrays[Mesh.ARRAY_INDEX]:
					points.append(arrays[Mesh.ARRAY_VERTEX][index])
					normals.append(arrays[Mesh.ARRAY_NORMAL][index])
					colors.append(arrays[Mesh.ARRAY_COLOR][index])
				var uvs := PackedVector2Array()
				uvs.resize(points.size())
				shapes[instance.mesh.surface_get_material(part).resource_name] = [points, normals, uvs, colors]
		scene.free()
		_shapes[key] = shapes
	return _shapes[key]


## `swap` replaces kit materials of the model by others.
func model(id: String, at: Vector3 = Vector3.ZERO, turn: Vector3 = Vector3.ZERO, size: Vector3 = Vector3.ONE, swap: Dictionary = {}) -> void:
	var shapes := _model_shapes(id)
	var pose := _turn(turn, at)
	pose.basis = pose.basis.scaled_local(size)
	for material: String in shapes:
		_emit(swap.get(material, material), shapes[material], pose)


func commit(parent: Node3D = self) -> void:
	for key: String in _batches:
		var batch := _batches[key] as Array
		var arrays: Array = []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = batch[0]
		arrays[Mesh.ARRAY_NORMAL] = batch[1]
		arrays[Mesh.ARRAY_TEX_UV] = batch[2]
		arrays[Mesh.ARRAY_COLOR] = batch[3]
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		var instance := MeshInstance3D.new()
		instance.mesh = mesh
		var id := key.get_slice("|", 0)
		instance.material_override = surface(id)
		if id.begins_with("light"):
			instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(instance)
	_batches = {}


## Builds `build` in its own local frame.
func place(at: Vector3, yaw: float, build: Callable, size: float = 1.0) -> void:
	var saved := _xf
	_xf = _xf * Transform3D(Basis(Vector3.UP, deg_to_rad(yaw)).scaled(Vector3.ONE * size), at)
	build.call()
	_xf = saved


## Same, but as a separate node that moves: spin, sway, bob or pulse.
func moving(at: Vector3, yaw: float, kind: String, speed: float, axis: Vector3, build: Callable) -> Node3D:
	var node := Node3D.new()
	add_child(node)
	node.transform = _xf * Transform3D(Basis(Vector3.UP, deg_to_rad(yaw)), at)
	var pivot := node
	if kind == "spin" or kind == "sway":
		pivot = Node3D.new()
		node.add_child(pivot)
	var saved := _xf
	var saved_batches := _batches
	_xf = Transform3D.IDENTITY
	_batches = {}
	build.call()
	commit(pivot)
	_xf = saved
	_batches = saved_batches
	animate(pivot, kind, speed, axis)
	return pivot


func animate(node: Node3D, kind: String, speed: float, axis: Vector3 = Vector3.UP) -> void:
	var base := (node as Light3D).light_energy if node is Light3D else node.position.y
	_motions.append({"node": node, "kind": kind, "speed": speed, "axis": axis, "phase": rng.randf() * TAU, "base": base})


# --- Shapes ------------------------------------------------------------------

static func _triangle(shape: Array, points: Array[Vector3], normals: Array[Vector3], uvs: Array[Vector2]) -> void:
	# Godot front faces are clockwise.
	var outward := normals[0] + normals[1] + normals[2]
	var order := [0, 2, 1] if (points[1] - points[0]).cross(points[2] - points[0]).dot(outward) > 0.0 else [0, 1, 2]
	for index: int in order:
		shape[0].append(points[index])
		shape[1].append(normals[index])
		shape[2].append(uvs[index])


## Box with bevelled edges: the bevels catch the light like real worn edges.
static func _box_shape(size: Vector3) -> Array:
	var key := "box%s" % size
	if _shapes.has(key):
		return _shapes[key]
	var half := size * 0.5
	var bevel := minf(0.045, minf(half.x, minf(half.y, half.z)) * 0.35)
	var shape: Array = [PackedVector3Array(), PackedVector3Array(), PackedVector2Array()]
	var signs := [-1.0, 1.0]
	var corner := func(axis: int, s: Vector3) -> Vector3:
		var point := (half - Vector3.ONE * bevel) * s
		point[axis] = half[axis] * s[axis]
		return point
	var facing := func(axis: int, s: Vector3) -> Vector3:
		var normal := Vector3.ZERO
		normal[axis] = s[axis]
		return normal
	var uv: Array[Vector2] = [Vector2.ZERO, Vector2.RIGHT, Vector2.DOWN]
	for axis in 3:
		var b := (axis + 1) % 3
		var c := (axis + 2) % 3
		for sa: float in signs:
			var quad: Array[Vector3] = []
			for pair: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				var s := Vector3.ZERO
				s[axis] = sa
				s[b] = pair.x
				s[c] = pair.y
				quad.append(corner.call(axis, s))
			var up := Vector3.ZERO
			up[axis] = sa
			_triangle(shape, [quad[0], quad[1], quad[2]], [up, up, up], uv)
			_triangle(shape, [quad[0], quad[2], quad[3]], [up, up, up], uv)
			for sb: float in signs:
				var low := Vector3.ZERO
				low[axis] = sa
				low[b] = sb
				low[c] = -1.0
				var high := low
				high[c] = 1.0
				var na: Vector3 = facing.call(axis, low)
				var nb: Vector3 = facing.call(b, low)
				_triangle(shape, [corner.call(axis, low), corner.call(b, low), corner.call(b, high)], [na, nb, nb], uv)
				_triangle(shape, [corner.call(axis, low), corner.call(b, high), corner.call(axis, high)], [na, nb, na], uv)
	for sx: float in signs:
		for sy: float in signs:
			for sz: float in signs:
				var s := Vector3(sx, sy, sz)
				_triangle(shape, [corner.call(0, s), corner.call(1, s), corner.call(2, s)], [facing.call(0, s), facing.call(1, s), facing.call(2, s)], uv)
	shape.append(_wear(shape[1]))
	_shapes[key] = shape
	return shape


## Skin over successive rings of points. inward shows the inside, both the two sides.
static func _loft_shape(rings: Array, inward: bool = false, both: bool = false) -> Array:
	var shape: Array = [PackedVector3Array(), PackedVector3Array(), PackedVector2Array()]
	var rows := rings.size()
	var columns := (rings[0] as PackedVector3Array).size()
	var closed := (rings[0] as PackedVector3Array)[0].is_equal_approx((rings[0] as PackedVector3Array)[columns - 1])
	var normals: Array = []
	for r in rows:
		var row := PackedVector3Array()
		for c in columns:
			var before := columns - 2 if closed and c == 0 else maxi(c - 1, 0)
			var after := 1 if closed and c == columns - 1 else mini(c + 1, columns - 1)
			var across: Vector3 = rings[r][after] - rings[r][before]
			var along: Vector3 = rings[mini(r + 1, rows - 1)][c] - rings[maxi(r - 1, 0)][c]
			if across.is_zero_approx():
				across = rings[mini(r + 1, rows - 1)][after] + rings[maxi(r - 1, 0)][after] - rings[mini(r + 1, rows - 1)][before] - rings[maxi(r - 1, 0)][before]
			row.append(across.cross(along).normalized() * (-1.0 if inward else 1.0))
		normals.append(row)
	for side: float in ([1.0, -1.0] if both else [1.0]):
		for r in rows - 1:
			for c in columns - 1:
				var corners := [Vector2i(r, c), Vector2i(r, c + 1), Vector2i(r + 1, c + 1), Vector2i(r + 1, c)]
				for triangle: Array in [[0, 1, 2], [0, 2, 3]]:
					var points: Array[Vector3] = []
					var ns: Array[Vector3] = []
					var uvs: Array[Vector2] = []
					for index: int in triangle:
						var at: Vector2i = corners[index]
						points.append(rings[at.x][at.y])
						ns.append(normals[at.x][at.y] * side)
						uvs.append(Vector2(float(at.y) / (columns - 1), float(at.x) / (rows - 1)))
					_triangle(shape, points, ns, uvs)
	return shape


static func _turn(degrees: Vector3, at: Vector3) -> Transform3D:
	return Transform3D(Basis.from_euler(degrees * (PI / 180.0)), at)


func box(material: String, at: Vector3, size: Vector3, turn: Vector3 = Vector3.ZERO) -> void:
	_emit(material, _box_shape(size), _turn(turn, at))


## Surface of revolution around Y. profile points are (radius, height); every
## segment keeps a crisp edge unless soft is set.
func lathe(material: String, at: Vector3, profile: Array, turn: Vector3 = Vector3.ZERO, sides: int = 16, soft: bool = false, inward: bool = false, arc: float = 360.0) -> void:
	var key := "lathe%s%d%s%s%s" % [profile, sides, soft, inward, arc]
	if not _shapes.has(key):
		var rings: Array = []
		for point: Vector2 in profile:
			var ring := PackedVector3Array()
			for index in sides + 1:
				var angle := deg_to_rad(arc) * float(index) / sides
				ring.append(Vector3(sin(angle) * point.x, point.y, cos(angle) * point.x))
			if arc == 360.0:
				ring[sides] = ring[0]
			rings.append(ring)
		if soft:
			_shapes[key] = _loft_shape(rings, inward)
		else:
			var joined: Array = [PackedVector3Array(), PackedVector3Array(), PackedVector2Array()]
			for index in rings.size() - 1:
				var part := _loft_shape([rings[index], rings[index + 1]], inward)
				for layer in 3:
					joined[layer].append_array(part[layer])
			_shapes[key] = joined
	_emit(material, _shapes[key], _turn(turn, at))


## Upright cylinder or cone, from its base.
func post(material: String, at: Vector3, radius: float, height: float, top: float = -1.0, turn: Vector3 = Vector3.ZERO, sides: int = 12) -> void:
	var end := radius if top < 0.0 else top
	lathe(material, at, [Vector2(0.001, 0.0), Vector2(radius, 0.0), Vector2(end, height), Vector2(0.001, height)], turn, sides)


func ball(material: String, at: Vector3, size: Vector3, turn: Vector3 = Vector3.ZERO) -> void:
	var profile: Array = []
	for index in 9:
		var angle := PI * index / 8.0
		profile.append(Vector2(maxf(0.001, sin(angle) * 0.5), -cos(angle) * 0.5))
	if not _shapes.has("ball"):
		var before := _batches
		_batches = {}
		lathe("rock", Vector3.ZERO, profile, Vector3.ZERO, 14, true)
		_batches = before
		piece_count -= 1
		_shapes["ball"] = _shapes["lathe%s%d%s%s%s" % [profile, 14, true, false, 360.0]]
	_emit(material, _shapes["ball"], Transform3D(Basis.from_euler(turn * (PI / 180.0)) * Basis.from_scale(size), at))


func ring(material: String, at: Vector3, radius: float, thickness: float, turn: Vector3 = Vector3.ZERO, sides: int = 24) -> void:
	var profile: Array = []
	for index in 9:
		var angle := -TAU * index / 8.0
		profile.append(Vector2(radius + cos(angle) * thickness, sin(angle) * thickness))
	lathe(material, at, profile, turn, sides, true, true)


## Tube through control points: ropes, pipes, cables, tentacles, ribs.
func tube(material: String, points: Array, radius: float, end_radius: float = -1.0, steps: int = 5, sides: int = 7) -> void:
	var path := PackedVector3Array()
	if points.size() == 2 or steps <= 1:
		path = PackedVector3Array(points)
	else:
		for index in points.size() - 1:
			var a: Vector3 = points[maxi(index - 1, 0)]
			var d: Vector3 = points[mini(index + 2, points.size() - 1)]
			for step in steps:
				path.append((points[index] as Vector3).cubic_interpolate(points[index + 1], a, d, float(step) / steps))
		path.append(points[-1])
	var last := radius if end_radius < 0.0 else end_radius
	var rings: Array = []
	var side := Vector3.ZERO
	for index in path.size():
		var forward := (path[mini(index + 1, path.size() - 1)] - path[maxi(index - 1, 0)]).normalized()
		side = side - forward * side.dot(forward)
		if side.length_squared() < 0.001:
			side = forward.cross(Vector3.UP if absf(forward.y) < 0.9 else Vector3.RIGHT)
		side = side.normalized()
		var other := forward.cross(side)
		var width := lerpf(radius, last, float(index) / maxi(1, path.size() - 1))
		var circle := PackedVector3Array()
		for corner in sides + 1:
			var angle := TAU * float(corner % sides) / sides
			circle.append(path[index] + (side * cos(angle) + other * sin(angle)) * width)
		rings.append(circle)
	_emit(material, _loft_shape(rings), Transform3D.IDENTITY)


## Hanging or stretched sheet between four corners (top left, top right, bottom left, bottom right).
func sheet(material: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3, sag: Vector3 = Vector3.ZERO, folds: float = 0.0, columns: int = 10, rows: int = 6) -> void:
	var out := (b - a).cross(c - a).normalized()
	var rings: Array = []
	for r in rows + 1:
		var v := float(r) / rows
		var row := PackedVector3Array()
		for k in columns + 1:
			var u := float(k) / columns
			row.append(a.lerp(b, u).lerp(c.lerp(d, u), v) + sag * sin(u * PI) * sin(clampf(v + 0.12, 0.0, 1.0) * PI) + out * sin(u * 19.0 + v * 2.0) * folds)
		rings.append(row)
	_emit(material, _loft_shape(rings, false, true), Transform3D.IDENTITY)


## Broken boulder; five shared shapes.
func rock(material: String, at: Vector3, size: Vector3, yaw: float = -1.0) -> void:
	var variant := rng.randi() % 5
	var key := "rock%d" % variant
	if not _shapes.has(key):
		var noise := FastNoiseLite.new()
		noise.seed = variant * 13 + 5
		noise.frequency = 0.9
		var rings: Array = []
		for r in 8:
			var row := PackedVector3Array()
			var polar := PI * clampf(r / 7.0, 0.002, 0.998)
			for k in 12:
				var angle := TAU * float(k % 11) / 11.0
				var direction := Vector3(sin(polar) * sin(angle), -cos(polar), sin(polar) * cos(angle))
				row.append(direction * (0.5 + noise.get_noise_3dv(direction * 1.3) * 0.34))
			rings.append(row)
		var shape := _loft_shape(rings)
		# Flat facets: broken stone, not a pebble.
		for index in range(0, (shape[0] as PackedVector3Array).size(), 3):
			var normal: Vector3 = -(shape[0][index + 1] - shape[0][index]).cross(shape[0][index + 2] - shape[0][index]).normalized()
			for corner in 3:
				shape[1][index + corner] = (shape[1][index + corner] * 0.45 + normal).normalized()
		_shapes[key] = shape
	_emit(material, _shapes[key], Transform3D(Basis(Vector3.UP, rng.randf() * TAU if yaw < 0.0 else deg_to_rad(yaw)) * Basis.from_scale(size), at))


## Masonry or steel arch across X, springing from the ground, one block at a time.
func arch(material: String, at: Vector3, width: float, height: float, thickness: float, depth: float, blocks: int = 11) -> void:
	var radius := width * 0.5
	var spring := maxf(0.0, height - radius)
	for side: float in [-1.0, 1.0]:
		if spring > 0.05:
			box(material, at + Vector3(side * (radius + thickness * 0.5), spring * 0.5, 0.0), Vector3(thickness, spring, depth))
	for index in blocks:
		var angle := PI * (index + 0.5) / blocks
		var middle := radius + thickness * 0.5
		box(material, at + Vector3(cos(angle) * middle, spring + sin(angle) * middle, 0.0), Vector3(thickness, PI * middle / blocks * 1.03, depth), Vector3(0.0, 0.0, rad_to_deg(angle)))


# --- Light -------------------------------------------------------------------

func light(at: Vector3, color: String, energy: float, reach: float, flicker: bool = true) -> void:
	var lamp := OmniLight3D.new()
	lamp.position = _xf * at
	lamp.light_color = Color(color)
	lamp.light_energy = energy
	lamp.omni_range = reach
	lamp.omni_attenuation = 1.3
	add_child(lamp)
	if flicker:
		animate(lamp, "flicker", 0.6)


func _air(mesh: Mesh, at: Transform3D, color: Color, strength: float, shape: int, parent: Node3D) -> void:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.material_override = shader_material("glow", {"color": Vector3(color.r, color.g, color.b) * strength, "shape": shape})
	instance.transform = at
	instance.set_meta("air", true)
	if shape == 2:
		instance.layers = 2
	parent.add_child(instance)


func halo(at: Vector3, color: String, size: float, strength: float = 0.5) -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * size
	_air(quad, Transform3D(Basis.IDENTITY, _xf * at), Color(color), strength, 0, self)


## Living fire: three cards of flame, sparks and a glow. No light of its own.
func flames(at: Vector3, wide: float, high: float, color: String = "#ff8a3a") -> void:
	for index in 3:
		var card := MeshInstance3D.new()
		if not _shapes.has("flame"):
			var quad := QuadMesh.new()
			quad.center_offset = Vector3(0, 0.5, 0)
			_shapes["flame"] = quad
		card.mesh = _shapes["flame"]
		card.material_override = _fire()
		card.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		card.set_meta("air", true)
		var way := Vector3(rng.randf_range(-0.22, 0.22), 0, rng.randf_range(-0.1, 0.1)) * wide
		card.transform = Transform3D(Basis.from_scale(Vector3(wide, high * rng.randf_range(0.75, 1.1), 1.0)), _xf * (at + way))
		add_child(card)
	spray(at + Vector3(0, high * 0.4, 0), Vector3(wide * 0.3, 0.1, wide * 0.2), {
		"amount": 12, "lifetime": 1.7, "randomness": 0.8, "direction": Vector3.UP, "spread": 24.0, "gravity": Vector3(0.3, 0.9, 0),
		"initial_velocity_min": 0.5, "initial_velocity_max": 1.5, "scale_amount_min": 0.4, "scale_amount_max": 1.2,
		"color": Color(1.0, 0.55, 0.18, 0.9), "size": 0.03, "glow": 3.0,
	})
	halo(at + Vector3(0, high * 0.45, 0.2), color, maxf(wide, high) * 3.2, 0.5)


static func _fire() -> ShaderMaterial:
	if not _materials.has("fire"):
		_materials["fire"] = shader_material("fire", {})
	return _materials["fire"]


## Lit bulb with its halo and, unless energy is 0, a real light.
func lamp(at: Vector3, color: String = "#ffb060", energy: float = 3.0, reach: float = 9.0, bulb: float = 0.16) -> void:
	ball("light:%s:3.0" % color, at, Vector3.ONE * bulb)
	halo(at, color, 1.7 + bulb * 5.0, 0.55)
	if energy > 0.0:
		light(at, color, energy, reach)


## Visible beam from a to b, as two crossed fading cards.
func shaft(a: Vector3, b: Vector3, width: float, end_width: float, color: String, strength: float = 0.25, parent: Node3D = null) -> void:
	var along := b - a
	var side := along.cross(Vector3.UP if absf(along.normalized().y) < 0.9 else Vector3.RIGHT).normalized()
	for turn: float in [0.0, PI * 0.5]:
		var out := side.rotated(along.normalized(), turn)
		var shape := _loft_shape([
			PackedVector3Array([a - out * width * 0.5, a, a + out * width * 0.5]),
			PackedVector3Array([b - out * end_width * 0.5, b, b + out * end_width * 0.5]),
		])
		var arrays: Array = []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = shape[0]
		arrays[Mesh.ARRAY_NORMAL] = shape[1]
		arrays[Mesh.ARRAY_TEX_UV] = shape[2]
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		_air(mesh, _xf if parent == null else Transform3D.IDENTITY, Color(color), strength, 1, self if parent == null else parent)


func mist(at: Vector3, size: Vector2, color: String, strength: float = 0.12) -> void:
	var plane := PlaneMesh.new()
	plane.size = size
	_air(plane, Transform3D(Basis.IDENTITY, _xf * at), Color(color), strength, 2, self)


# --- Instances and particles ---------------------------------------------------

## Small things by the thousand in one draw call. `rows` are [transform, tint].
func scatter(mesh: Mesh, parameters: Dictionary, rows: Array) -> void:
	if rows.is_empty():
		return
	var crowd := MultiMesh.new()
	crowd.transform_format = MultiMesh.TRANSFORM_3D
	crowd.use_custom_data = true
	crowd.mesh = mesh
	crowd.instance_count = rows.size()
	for index in rows.size():
		crowd.set_instance_transform(index, rows[index][0])
		crowd.set_instance_custom_data(index, Color(rows[index][1], rng.randf(), 0, 0))
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = crowd
	instance.material_override = shader_material("clutter", parameters)
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Too small to matter in a puddle.
	instance.layers = 2
	add_child(instance)


## Tuft of three bent blades.
static func grass_mesh() -> Mesh:
	if not _shapes.has("grass"):
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		for blade in 3:
			var turn := Basis(Vector3.UP, TAU * blade / 3.0 + 0.4)
			var lean := 0.10 + blade * 0.07
			var tip := 1.0 - blade * 0.18
			var points := [Vector3(-0.035, 0, 0.04), Vector3(0.035, 0, 0.04), Vector3(-0.022, tip * 0.6, 0.04 + lean * 0.4), Vector3(0.022, tip * 0.6, 0.04 + lean * 0.4), Vector3(0, tip, 0.04 + lean * 1.5)]
			for corner: int in [0, 2, 1, 1, 2, 3, 2, 4, 3]:
				# Mostly upward: a lawn is lit like the ground it grows from.
				tool.set_normal((turn * Vector3(0, 0.9, 0.45)).normalized())
				tool.add_vertex(turn * points[corner])
		_shapes["grass"] = tool.commit()
	return _shapes["grass"]


## Angular chip, for gravel, plaster and broken wood.
static func chip_mesh() -> Mesh:
	if not _shapes.has("chip"):
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		tool.set_smooth_group(-1)
		var ring := [Vector3(0.5, 0, 0.1), Vector3(0.1, 0, 0.45), Vector3(-0.42, 0, 0.24), Vector3(-0.36, 0, -0.34), Vector3(0.22, 0, -0.42)]
		for index in 5:
			for corner: Vector3 in [ring[index], ring[(index + 1) % 5], Vector3(-0.06, 0.42, 0.05)]:
				tool.add_vertex(corner)
		tool.generate_normals()
		_shapes["chip"] = tool.commit()
	return _shapes["chip"]


## Droplets, motes or splashes. Drawn as instances by the renderer.
func spray(at: Vector3, extents: Vector3, settings: Dictionary) -> CPUParticles3D:
	var drops := CPUParticles3D.new()
	drops.position = _xf * at
	drops.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	drops.emission_box_extents = extents
	drops.mesh = droplet(settings.get("color", Color.WHITE), float(settings.get("size", 0.05)), float(settings.get("glow", 1.0)))
	for key: String in settings:
		if key not in ["color", "size", "glow"]:
			drops.set(key, settings[key])
	drops.preprocess = drops.lifetime
	drops.layers = 2
	drops.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(drops)
	return drops


## Soft round card facing the camera, shared by every particle.
static func droplet(color: Color, size: float, glow_amount: float = 1.0) -> Mesh:
	var key := "droplet%s%.3f%.2f" % [color.to_html(), size, glow_amount]
	if not _shapes.has(key):
		var fade := GradientTexture2D.new()
		fade.gradient = Gradient.new()
		fade.gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)])
		fade.width = 32
		fade.height = 32
		fade.fill = GradientTexture2D.FILL_RADIAL
		fade.fill_from = Vector2(0.5, 0.5)
		fade.fill_to = Vector2(0.5, 0.0)
		var look := StandardMaterial3D.new()
		look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		look.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		look.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		look.vertex_color_use_as_albedo = true
		look.albedo_texture = fade
		look.albedo_color = Color(color.r * glow_amount, color.g * glow_amount, color.b * glow_amount, color.a)
		look.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA
		look.distance_fade_min_distance = 0.4
		look.distance_fade_max_distance = 1.6
		var card := QuadMesh.new()
		card.size = Vector2.ONE * size
		card.material = look
		_shapes[key] = card
	return _shapes[key]


func water(at: Vector3, size: Vector2, parameters: Dictionary = {}) -> void:
	var plane := PlaneMesh.new()
	plane.size = size
	plane.subdivide_width = clampi(int(size.x * 0.8), 2, 90)
	plane.subdivide_depth = clampi(int(size.y * 0.8), 2, 90)
	var instance := MeshInstance3D.new()
	instance.mesh = plane
	instance.transform = _xf * Transform3D(Basis.IDENTITY, at)
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.material_override = shader_material("water", parameters)
	instance.layers = 2
	add_child(instance)
	var centre := _xf * at
	# Rough water throws spray on both sides of the lane.
	if float(parameters.get("chop", 0.25)) >= 0.16:
		for side: float in [-1.0, 1.0]:
			spray(Vector3(at.x + side * minf(size.x * 0.32, 13.0), at.y + 0.1, minf(at.z + size.y * 0.3, -10.0)), Vector3(minf(size.x * 0.15, 6.0), 0.1, 12.0), {
				"amount": 90, "lifetime": 1.5, "randomness": 0.7, "direction": Vector3(-side * 0.3, 1, 0.3), "spread": 22.0,
				"initial_velocity_min": 2.2, "initial_velocity_max": 5.2, "gravity": Vector3(-1.2, -7.0, 0),
				"scale_amount_min": 0.4, "scale_amount_max": 1.8, "color": Color(0.70, 0.84, 0.88, 0.34), "size": 0.13,
			})
	# Wide water is what mirrors the place; a narrow channel only lights it.
	if size.x >= 9.0:
		mirror_level = centre.y
	caustic_zone = Vector4(centre.x, centre.z, size.x * 0.5, size.y * 0.5)
	if caustic_light != Vector2.ZERO:
		caustic_zone = Vector4(0, centre.z, absf(centre.x) + size.x * 0.5, size.y * 0.5)
	caustic_light = Vector2(centre.y, 0.5)
