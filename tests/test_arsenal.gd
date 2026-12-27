extends SceneTree

## Side weapons, finishes, creature skins, arcade scenery and planar mirror.

const Arsenal := preload("res://src/gameplay/arsenal.gd")
const ArcadePlaces := preload("res://src/scenery/arcade_places.gd")
const LightRig := preload("res://src/scenery/light_rig.gd")
const SagaSets := preload("res://src/scenery/saga_sets.gd")
const OriginalCampaigns := preload("res://src/gameplay/original_campaigns.gd")
const WeaponModel := preload("res://src/scenery/weapon_model.gd")

var checks := 0
var failures := 0


func _initialize() -> void:
	call_deferred("_run")


func check(value: bool, label: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error("TEST FAILED: " + label)


func _open(mode: String, weapon: String) -> Node:
	var game: Node = load("res://scenes/gameplay/gameplay.tscn").instantiate()
	game.configure({"mode": mode, "players": 2, "language": "fr", "start_chapter": 1, "p1_weapon": weapon})
	root.add_child(game)
	await process_frame
	await process_frame
	game.state = "node"
	game.center_overlay.visible = false
	game.set_process(false)
	game.set_physics_process(false)
	return game


func _clear(game: Node) -> void:
	for actor: Node3D in game.active_actors:
		actor.free()
	game.active_actors.clear()


func _enemy(game: Node, id: String, x: float, health: float) -> Node3D:
	var camera: Camera3D = game.camera_3d
	var at := camera.to_global(Vector3(x, 0, -6))
	at.y = 0.0
	return game._spawn_enemy({"actor": id, "position": [at.x, at.y, at.z], "health": health, "delay": 0})


func _run() -> void:
	_models()
	_places()
	_mirror()
	_instances()
	for weapon: String in Arsenal.WEAPONS:
		if weapon != "none":
			await _magazine(weapon)
	_set_models()
	_weather()
	_motion()
	_sound()
	await _arcade_unchanged()
	await _spread()
	await _skins()
	print("Arsenal : %d contrôles, %d erreurs." % [checks, failures])
	quit(1 if failures > 0 else 0)


func _models() -> void:
	for weapon: String in Arsenal.WEAPONS:
		var finish: String = Arsenal.FINISHES.keys()[Arsenal.WEAPONS.keys().find(weapon)]
		var model := WeaponModel.new()
		model.assemble(weapon, finish)
		check(model.get_child_count() >= 3, "model of " + weapon)
		model.free()
	for finish: String in Arsenal.FINISHES:
		for part: String in ["body", "grip", "trim"]:
			var texture := str(Arsenal.finish_material("finish:%s:%s" % [finish, part]).texture)
			check(ResourceLoader.exists(SagaSets.map_path(texture, "albedo")), "texture of %s %s" % [finish, part])


## Every room of the arcade campaign must have a set that builds.
func _places() -> void:
	for file: String in DirAccess.get_files_at("res://data/routes"):
		if not file.ends_with(".json"):
			continue
		var route: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/routes/" + file))
		for node: Dictionary in route.get("nodes", []):
			check(ArcadePlaces.PLACES.has(node.id), "arcade set of " + str(node.id))


## Ground cover is one instanced draw call; a place knows where its rays come from.
func _instances() -> void:
	var yard := SagaSets.new()
	root.add_child(yard)
	yard.build("instances_yard", ArcadePlaces.plan("garden_rescue"))
	var crowds := yard.find_children("*", "MultiMeshInstance3D", true, false)
	check(crowds.size() == 2, "grass and gravel are two draw calls (%d)" % crowds.size())
	check(crowds.any(func(crowd: MultiMeshInstance3D) -> bool: return crowd.multimesh.instance_count > 1000), "grass by the thousand")
	check(yard.ray_open and yard.ray_source.w > 0.0, "the moon throws god rays")
	check(yard.splashes != null, "rain bursts on the ground")
	yard.free()
	var foyer := SagaSets.new()
	root.add_child(foyer)
	foyer.build("instances_foyer", ArcadePlaces.plan("foyer_choice"))
	check(not foyer.ray_open and foyer.ray_source.z < -15.0, "the rose window throws god rays")
	foyer.free()
	check((SagaSets.surface("flesh") as ShaderMaterial).get_shader_parameter("translucency") != Vector3.ZERO, "light goes through flesh")


## A point under the water plane is seen where its mirror image stands.
func _mirror() -> void:
	var view := Transform3D(Basis.from_euler(Vector3(-0.2, 0.7, 0)), Vector3(1, 1.6, 4))
	var seen := LightRig.mirrored(view, 0.1)
	check(is_equal_approx(seen.origin.y, 0.2 - 1.6), "mirror camera under the plane")
	check(seen.basis.determinant() > 0.0, "mirror camera is a rotation")
	check(is_equal_approx((-seen.basis.z).y, view.basis.z.y), "mirror camera looks the other way up")


func _magazine(weapon: String) -> void:
	var game := await _open("black_tide", weapon)
	var data := Arsenal.WEAPONS[weapon] as Dictionary
	var player := game.players[0] as Dictionary
	_clear(game)
	var sky := Vector2(400, 60)
	game._swap_weapon(0)
	check(int(player.ammo) == int(data.magazine), weapon + " starts loaded")
	game._attempt_shot(0, sky)
	game._attempt_shot(0, sky)
	check(int(player.ammo) == int(data.magazine) - 1, weapon + " keeps its rate of fire")
	game.shot_clock += 5.0
	game._reload(0)
	check(int(player.ammo) == int(data.magazine) and int(game.side_arms[0].spares) == int(data.spares) - 1, weapon + " reload takes a spare magazine")
	game.side_arms[0].spares = 0
	player.ammo = 0
	game._reload(0)
	check(not bool(game.side_arms[0].held) and int(player.ammo) == 6, weapon + " empty gives the pistol back")
	game._swap_weapon(0)
	check(not bool(game.side_arms[0].held), weapon + " empty stays holstered")
	game._begin_chapter(1)
	check(int(game.side_arms[0].spares) == int(data.spares), weapon + " spares return every act")
	game.queue_free()


func _arcade_unchanged() -> void:
	var game := await _open("arcade", "none")
	_clear(game)
	game._swap_weapon(0)
	for shot in 6:
		game._attempt_shot(0, Vector2(400, 60))
	check(int(game.players[0].ammo) == 0, "the pistol has no rate limit")
	game._reload(0)
	check(int(game.players[0].ammo) == 6, "the pistol reloads without spares")
	for index in 60:
		check(not _enemy(game, "sam_a1", 0.0, 3).has_meta("skin"), "no special skin in the arcade campaign")
	game.queue_free()


func _spread() -> void:
	var game := await _open("black_tide", "launcher")
	_clear(game)
	var enemies: Array[Node3D] = []
	for x: float in [-0.7, 0.0, 0.7]:
		enemies.append(_enemy(game, "drowned_walker", x, 1))
	game._swap_weapon(0)
	var aim: Vector2 = game.camera_3d.unproject_position(enemies[1].global_position + Vector3(0, 1.1, 0))
	game.players[0].cursor = aim
	game._attempt_shot(0, aim)
	var fallen := enemies.filter(func(actor: Node3D) -> bool: return not is_instance_valid(actor) or bool(actor.get_meta("dead", false))).size()
	check(fallen == 3, "a grenade takes the whole group (%d)" % fallen)
	check(int(game.players[0].shots) == 1 and int(game.players[0].hits) <= 3, "one grenade is one shot")
	game.queue_free()


func _skins() -> void:
	var game := await _open("black_tide", "none")
	_clear(game)
	var worn := {}
	for index in 200:
		var actor := _enemy(game, "drowned_walker", 0.0, 3)
		if actor.has_meta("skin"):
			worn[actor.get_meta("skin")] = true
	check(worn.size() >= 4, "special creatures appear in the original campaigns")
	var plain := _enemy(game, "drowned_walker", 0.0, 3)
	var score := int(plain.get_meta("score"))
	game.wear_skin(plain, "gold")
	check(int(plain.get_meta("score")) == score * 2, "a special creature is worth double")
	game.queue_free()


# Names the sets give when they place a model; the kit has no surface for them.
const SWAPPED := ["awning", "barlight", "body", "coldpane", "glow", "grip", "headlight", "lacquer", "lampglass", "pane", "screen", "shellseat", "taillight", "trim", "vendbody"]


func _set_models() -> void:
	var asked := RegEx.create_from_string("model\\(\\[?((?:\"[a-z_]+\"(?:, )?)+)")
	for script: String in ["black_tide_sets", "black_tide_station", "black_tide_town", "saga_sets", "scenery_props"]:
		for found: RegExMatch in asked.search_all(FileAccess.get_file_as_string("res://src/scenery/%s.gd" % script)):
			for id: String in found.get_string(1).replace("\"", "").replace(" ", "").split(",", false):
				check(ResourceLoader.exists(SagaSets.MODELS % id), "model %s exists" % id)
	for file: String in DirAccess.get_files_at("res://assets/models"):
		if file.ends_with(".import"):
			var id := file.get_slice(".", 0)
			var shapes := SagaSets._model_shapes(id)
			var triangles := 0
			for material: String in shapes:
				triangles += (shapes[material][0] as PackedVector3Array).size() / 3
				check(SagaSets.SURFACES.has(material) or material in SWAPPED or material.begins_with("light:"), "%s: material %s is known" % [id, material])
			check(triangles > 100 and triangles < 50000, "%s has a reasonable weight (%d)" % [id, triangles])


func _weather() -> void:
	for mood: String in SagaSets.WEATHER:
		check(SagaSets.MOODS[mood][1] and SagaSets.DRIFTS.has(SagaSets.WEATHER[mood]), "weather of %s" % mood)
	var plan := {"shell": "yard", "mood": "night", "floor": "rock", "inside": "stone", "weather": "snow"}
	var place := SagaSets.new()
	place.build("weather_test", plan)
	root.add_child(place)
	check(place.drifting != null and place.rainfall == null, "snow replaces rain")
	check(is_equal_approx((SagaSets.surface("rock") as ShaderMaterial).get_shader_parameter("snow"), 0.85), "snow settles")
	place.free()
	place = SagaSets.new()
	place.build("weather_test", {"shell": "yard", "mood": "night", "floor": "rock", "inside": "stone", "rain": 0.7})
	root.add_child(place)
	check(place.drifting == null and place.rainfall != null, "rain falls alone")
	check(is_zero_approx((SagaSets.surface("rock") as ShaderMaterial).get_shader_parameter("snow")), "snow is gone in the next place")
	place.free()


## Every drawn creature can move between its poses: one field per pair, per direction.
func _motion() -> void:
	var sheets: Array[String] = []
	var folders: Array[String] = ["black_tide", "saga_campaigns"]
	for role: String in ["enemies", "bosses", "npcs", "heroes"]:
		for id: String in ResourceLoader.list_directory("res://assets/sprites_v2/" + role):
			folders.append("sprites_v2/%s/%s" % [role, id.trim_suffix("/")])
	for folder: String in folders:
		for file: String in ResourceLoader.list_directory("res://assets/" + folder):
			if file.get_extension() in ["png", "webp"]:
				sheets.append("res://assets/%s/%s" % [folder, file])
	var gameplay := load("res://src/gameplay/gameplay_runtime_arsenal.gd") as GDScript
	var moving := 0
	for sheet: String in sheets:
		var size := (load(sheet) as Texture2D).get_size()
		var grid := Vector2i(8, 8) if "sprites_v2" in sheet else Vector2i(6, 1)
		if size.x * grid.y != size.y * grid.x:
			continue
		moving += 1
		var field := str(gameplay.motion_path(sheet))
		var wanted := Vector2(grid.x * (grid.x - 1) / 2, grid.y) * 32.0
		check(ResourceLoader.exists(field) and (load(field) as Texture2D).get_size() == wanted, "motion of " + sheet)
	check(moving > 70, "%d sheets move" % moving)


## The recorded score covers every campaign, and the loops loop.
func _sound() -> void:
	for mode: String in ["arcade"] + OriginalCampaigns.LIST.keys():
		for part: String in ["", "_fight"]:
			var theme := load("res://assets/audio/music_%s%s.ogg" % [mode, part]) as AudioStream
			check(theme != null and theme.get_length() > 20.0, "theme of " + mode + part)
	for place: String in ["garden", "mansion", "sewer", "roof", "laboratory", "rain", "wind", "fire", "sea"]:
		check(load("res://assets/audio/place_%s.ogg" % place) is AudioStream, "sound of " + place)
	for weapon: String in Arsenal.WEAPONS:
		check(weapon == "none" or load("res://assets/audio/shot_%s.ogg" % weapon) is AudioStream, "shot of " + weapon)
