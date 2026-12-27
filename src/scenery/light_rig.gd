extends Node

## What the compatibility renderer does not offer: planar reflections on wet
## ground and water, volumetric fog around the lamps, and the shared values that
## feed the caustics. Last comes the lens, under the interface. One rig serves whichever place is on show.

const LAMPS := 8
const HIDDEN_FROM_MIRROR := 2
# Seconds under the target rate before the costly passes are dropped.
const PATIENCE := 4.0
const SLOW_FRAME := 1.0 / 38.0

# Remembered for the session, or every new place would stutter again.
static var too_slow: bool = false

var camera: Camera3D
# Two pictures, drawn in turn: the shaders read one while the other is drawn,
# as WebGL refuses to read the picture it is writing.
var mirrors: Array[SubViewport] = []
var turn: int = 0
var fog: MeshInstance3D
var lens: ColorRect
var level: float = 0.0
var slow_time: float = 0.0


func _init(main_camera: Camera3D) -> void:
	camera = main_camera
	# After the camera walk.
	process_priority = 100


func _ready() -> void:
	for index in 2:
		var mirror := SubViewport.new()
		mirror.world_3d = camera.get_world_3d()
		mirror.use_hdr_2d = true
		mirror.positional_shadow_atlas_size = 0
		mirror.render_target_update_mode = SubViewport.UPDATE_DISABLED
		var eye := Camera3D.new()
		eye.cull_mask = 1
		mirror.add_child(eye)
		add_child(mirror)
		eye.current = true
		mirrors.append(mirror)
	var quad := QuadMesh.new()
	fog = MeshInstance3D.new()
	fog.mesh = quad
	fog.layers = HIDDEN_FROM_MIRROR
	fog.extra_cull_margin = 16384.0
	fog.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fog.position.z = -1.0
	camera.add_child(fog)
	var glass := CanvasLayer.new()
	glass.layer = -1
	lens = ColorRect.new()
	lens.set_anchors_preset(Control.PRESET_FULL_RECT)
	lens.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material := ShaderMaterial.new()
	material.shader = preload("res://src/scenery/shaders/lens.gdshader")
	lens.material = material
	glass.add_child(lens)
	add_child(glass)


func _exit_tree() -> void:
	RenderingServer.global_shader_parameter_set("mirror_amount", 0.0)
	RenderingServer.global_shader_parameter_set("caustic_light", Vector2.ZERO)


## Takes the lamps, sky and water of a set that has just come on show.
func show_place(place: Node3D) -> void:
	level = place.mirror_level
	var environment := place.environment.duplicate() as Environment
	environment.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	environment.tonemap_exposure = 1.0
	environment.glow_enabled = false
	environment.ssao_enabled = false
	environment.adjustment_enabled = false
	for mirror: SubViewport in mirrors:
		mirror.get_camera_3d().environment = environment
	RenderingServer.global_shader_parameter_set("mirror_level", level)
	RenderingServer.global_shader_parameter_set("mirror_amount", 1.0)
	RenderingServer.global_shader_parameter_set("caustic_zone", place.caustic_zone)
	RenderingServer.global_shader_parameter_set("caustic_light", place.caustic_light)
	var material: ShaderMaterial = place.shader_material("volume", {})
	material.render_priority = 100
	var tone := place.environment.fog_light_color as Color
	material.set_shader_parameter("fog_color", Vector3(tone.r, tone.g, tone.b))
	material.set_shader_parameter("density", clampf(place.environment.fog_density * 2.6, 0.018, 0.06))
	material.set_shader_parameter("ray_source", place.ray_source)
	material.set_shader_parameter("ray_color", Vector3(place.ray_color.r, place.ray_color.g, place.ray_color.b))
	material.set_shader_parameter("open", place.ray_open)
	var lamps: Array[OmniLight3D] = []
	for child: Node in place.get_children():
		if child is OmniLight3D:
			lamps.append(child)
		elif child is DirectionalLight3D and child.shadow_enabled:
			var moon := child as DirectionalLight3D
			material.set_shader_parameter("moon_color", Vector3(moon.light_color.r, moon.light_color.g, moon.light_color.b) * moon.light_energy * 0.25)
			material.set_shader_parameter("moon_direction", moon.basis.z)
	lamps.sort_custom(func(a: OmniLight3D, b: OmniLight3D) -> bool: return a.light_energy * a.omni_range > b.light_energy * b.omni_range)
	var places := PackedVector4Array()
	var colors := PackedVector3Array()
	for index in LAMPS:
		var lamp: OmniLight3D = lamps[index] if index < lamps.size() else null
		places.append(Vector4(lamp.position.x, lamp.position.y, lamp.position.z, lamp.omni_range) if lamp != null else Vector4(0, 0, 0, 1))
		colors.append(Vector3(lamp.light_color.r, lamp.light_color.g, lamp.light_color.b) * lamp.light_energy * 0.55 if lamp != null else Vector3.ZERO)
	material.set_shader_parameter("lamp_place", places)
	material.set_shader_parameter("lamp_color", colors)
	fog.material_override = material
	(lens.material as ShaderMaterial).set_shader_parameter("rain", maxf(place._rain, 0.0))


func _process(delta: float) -> void:
	RenderingServer.global_shader_parameter_set("mirror_map", mirrors[turn].get_texture())
	turn = 1 - turn
	var mirror := mirrors[turn]
	mirror.size = Vector2i((camera.get_viewport().get_visible_rect().size * 0.5).max(Vector2(2, 2)))
	var eye := mirror.get_camera_3d()
	eye.fov = camera.fov
	eye.keep_aspect = camera.keep_aspect
	eye.near = camera.near
	eye.far = camera.far
	eye.global_transform = mirrored(camera.global_transform, level)
	mirror.render_target_update_mode = SubViewport.UPDATE_ONCE
	# A machine that cannot follow keeps its frame rate and loses these passes.
	slow_time = slow_time + delta if delta > SLOW_FRAME and delta < 0.5 else maxf(0.0, slow_time - delta * 2.0)
	if slow_time > PATIENCE:
		too_slow = true
		queue_free()
		fog.queue_free()


## View from under the plane. Its right side is flipped so that the basis stays
## a rotation; the shaders sample the picture flipped back.
static func mirrored(view: Transform3D, height: float) -> Transform3D:
	var flip := Vector3(1, -1, 1)
	var basis := Basis(-view.basis.x * flip, view.basis.y * flip, view.basis.z * flip)
	return Transform3D(basis, Vector3(view.origin.x, height * 2.0 - view.origin.y, view.origin.z))
