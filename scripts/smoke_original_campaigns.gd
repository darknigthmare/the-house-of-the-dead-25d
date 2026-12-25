extends SceneTree

## Validates one original campaign, then lets a bot really play one act (or all
## of them) at accelerated speed: `-- --campaign=saga_2 --act=2 --route=failure`.
## route=failure lets every branch fail, so both sides of the graph are driven.

const MAX_GAME_SECONDS := 700.0

var mode := "black_tide"
var acts := 0
var game: Node
var fail_branches := false
var visited: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var act := 0
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--act="):
			act = int(argument.trim_prefix("--act="))
		if argument.begins_with("--campaign="):
			mode = argument.trim_prefix("--campaign=")
		fail_branches = fail_branches or argument == "--route=failure"
	var path := (load("res://src/gameplay/original_campaigns.gd") as GDScript).path(mode) as String
	var campaign := JSON.parse_string(FileAccess.get_file_as_string(path)) as Dictionary
	acts = campaign.chapters.size()
	var errors := _validate(campaign)
	if not errors.is_empty():
		_fail("\n".join(errors))
		return
	game = (load("res://scenes/gameplay/gameplay.tscn") as PackedScene).instantiate()
	game.configure({"mode": mode, "players": 1, "language": "fr", "start_chapter": maxi(1, act)})
	root.add_child(game)
	await process_frame
	await process_frame
	Engine.time_scale = 8.0
	Engine.physics_ticks_per_second = 480
	Engine.max_physics_steps_per_frame = 64
	var elapsed := 0.0
	var node_time := 0.0
	var previous := ""
	while elapsed < MAX_GAME_SECONDS * (float(acts) if act == 0 else 1.0):
		await process_frame
		var delta := root.get_process_delta_time()
		elapsed += delta
		node_time += delta
		var state := str(game.state)
		if state == "ending" or (act > 0 and state == "chapter_result"):
			break
		var id := str(game.current_node_id)
		if id != previous:
			previous = id
			node_time = 0.0
			visited.append(id)
		if node_time > 220.0:
			_fail("stuck in %s (%s): %s %s" % [id, state, game.active_actors.map(func(actor: Node3D) -> Array: return [actor.get_meta("actor_id"), actor.position, actor.get_meta("health")]), game.route_condition_context])
			return
		# Nothing may interrupt the walk from one place to the next.
		if state == "node_transition" and (game.center_overlay.visible or not game.walk is RefCounted or game.camera_3d.position.distance_to(game.walk.position_at(game.walk_time)) > 0.05):
			_fail("the walk to %s is interrupted" % game.current_node_id)
			return
		if state == "node_transition" and node_time > 0.5 and not game.ready_sets.has(id):
			_fail("%s was not built ahead of time" % id)
			return
		# The bot checks progression, not difficulty.
		game.players[0].lives = 5
		if state in ["node", "boss"]:
			_play(delta)
	Engine.time_scale = 1.0
	print(mode, " route: ", " > ".join(visited))
	print("%s score %d, combo %d, saved %d/%d, %.0f s" % [mode, game._combined_score(), game.best_combo, game.scientists_saved, game.scientists_total, elapsed])
	if str(game.state) not in ["ending", "chapter_result"]:
		_fail("campaign did not finish: %s in %s" % [game.state, game.current_node_id])
		return
	if game.session_bosses_defeated.size() != (acts if act == 0 else 1):
		_fail("unexpected bosses: %s" % str(game.session_bosses_defeated.keys()))
		return
	if act == 0 and not campaign.endings.any(func(ending: Dictionary) -> bool: return ending.id == game.pending_ending_id):
		_fail("no ending of this campaign was reached")
		return
	print(mode, ": OK")
	game.free()
	quit(0)


var _cooldown := 0.0


func _play(delta: float) -> void:
	_cooldown -= delta
	if _cooldown > 0.0:
		return
	_cooldown = 0.2
	if int(game.players[0].ammo) == 0:
		game._reload(0)
		return
	var branching: bool = (game.current_node as Dictionary).has("next_success")
	var best: Area3D
	var best_depth := INF
	for actor: Node3D in game.active_actors:
		var role := str(actor.get_meta("role"))
		if bool(actor.get_meta("dead", false)) or role in ["civilian", "pickup"]:
			continue
		if role == "breakable" and branching:
			var target := str(actor.get_meta("route_target_id", ""))
			var condition := game.current_node.get("route_condition", {}) as Dictionary
			var wanted := str(condition.get("failure_target" if fail_branches else "success_target", target))
			if target != wanted or (fail_branches and condition.is_empty()):
				continue
		for zone: Node in actor.get_children():
			if not zone is Area3D or (role == "boss" and not game._boss_zone_is_vulnerable(str(zone.get_meta("zone")))):
				continue
			var depth: float = (game.camera_3d as Camera3D).global_position.distance_to(zone.global_position)
			# Marks first: the menace does not wait.
			if role == "breakable" and actor.has_meta("mark"):
				if fail_branches:
					continue
				depth *= 0.1
			if depth >= best_depth or game.camera_3d.is_position_behind(zone.global_position) or not game.camera_3d.get_viewport().get_visible_rect().has_point(game.camera_3d.unproject_position(zone.global_position)):
				continue
			var hit := game._raycast_actor(game.camera_3d.unproject_position(zone.global_position)) as Dictionary
			if hit.is_empty() or str((hit.actor as Node3D).get_meta("role")) != "civilian":
				best_depth = depth
				best = zone
	# A failing run abandons the islander and takes the hit.
	if fail_branches and branching and game.node_elapsed < 14.0 and not (game.current_node as Dictionary).has("breakable") and best != null and str(best.get_meta("actor").get_meta("role")) != "breakable":
		return
	if best != null:
		game._attempt_shot(0, game.camera_3d.unproject_position(best.global_position))


func _validate(campaign: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	var check := func(condition: bool, message: String) -> void:
		if not condition:
			errors.append(message)
	var original := load("res://src/gameplay/gameplay_runtime_events.gd") as GDScript
	var actors := campaign.actors as Dictionary
	for id: String in actors:
		check.call(ResourceLoader.exists(actors[id].texture), "missing texture: " + id)
	for id: String in campaign.bosses:
		var boss := campaign.bosses[id] as Dictionary
		check.call(ResourceLoader.exists(boss.texture), "missing texture: " + id)
		check.call(boss.weak_zones.size() == 3 and boss.attacks.size() == 3 and boss.weak_hints.size() == 3 and boss.reinforcements.size() == 2, "phases: " + id)
		var zones: Array = boss.zones.map(func(zone: Dictionary) -> String: return zone.zone)
		for phase: Array in boss.weak_zones:
			for zone: String in phase:
				check.call(zones.has(zone), "%s has no zone %s" % [id, zone])
	var seen := {}
	var sets := (load("res://src/scenery/saga_sets.gd") as GDScript).new() as Node3D
	for chapter: Dictionary in campaign.chapters:
		var nodes := {}
		for node: Dictionary in chapter.nodes:
			check.call(not seen.has(node.id), "duplicate node: " + str(node.id))
			seen[node.id] = true
			nodes[node.id] = node
			check.call(node.has("place") or sets.has_method(str(node.id)), "no 3D set for " + str(node.id))
			# A branch without switch or lever is decided by one islander or one menace.
			var deciders := 0
			for part: Dictionary in [node] + node.get("waves", []):
				for spawn: Dictionary in part.spawns:
					check.call(actors.has(spawn.actor), "unknown actor in " + str(node.id))
				if part.has("civilian"):
					deciders += 1
					check.call(actors.has(part.civilian.actor_id), "unknown islander in " + str(node.id))
				if part.has("menace"):
					deciders += 1
					check.call((part.menace.marks as Array).size() > 0, "menace without marks in " + str(node.id))
			if node.has("next_success") and not node.has("breakable") and not node.has("route_condition"):
				check.call(deciders == 1, "%d deciders for the branch of %s" % [deciders, node.id])
		var reached := {}
		var queue: Array = [chapter.start]
		while not queue.is_empty():
			var id: Variant = queue.pop_back()
			if id == null or id == "chapter_complete" or reached.has(id):
				continue
			check.call(nodes.has(id), "broken link: " + str(id))
			if not nodes.has(id):
				continue
			reached[id] = true
			queue.append_array([nodes[id].get("next"), nodes[id].get("next_success"), nodes[id].get("next_failure")])
		check.call(reached.size() == nodes.size(), "unreachable nodes in " + str(chapter.id))
	sets.free()
	errors.append_array(_check_walks(campaign, original))
	check.call(original.combo_multiplier(4) == 1 and original.combo_multiplier(5) == 2 and original.combo_multiplier(25) == 4, "combo steps")
	check.call(original.run_grade(1.0, 90, 0) == "S" and original.run_grade(0.0, 20, 3) == "D", "grades")
	return errors


## Walks every door of every place: no wall in the way, nothing sticking into the
## passage, and each walk hands over exactly where the next one begins.
func _check_walks(campaign: Dictionary, original: GDScript) -> Array[String]:
	var errors: Array[String] = []
	var sets := load("res://src/scenery/saga_sets.gd") as GDScript
	for chapter: Dictionary in campaign.chapters:
		for node: Dictionary in chapter.nodes:
			var place := sets.new() as Node3D
			place.build(node.id, node.get("place", {}))
			var solids: Array = []
			for item: MeshInstance3D in place.find_children("*", "MeshInstance3D", true, false):
				if not item.has_meta("air") and not _is_leaf(item, place):
					var frame := item.transform
					var parent := item.get_parent() as Node3D
					while parent != place:
						frame = parent.transform * frame
						parent = parent.get_parent() as Node3D
					solids.append([item.mesh.generate_triangle_mesh(), frame.affine_inverse()])
			var frames := {}
			var rail := node.rail as Dictionary
			var stand := Vector3(rail.x, rail.y, rail.z)
			if node.id != chapter.start:
				var entrance := original.entrance_frame(node) as Transform3D
				var inside := entrance * Transform3D(Basis.IDENTITY, Vector3(0, 0, 5.4))
				frames["entrance"] = inside
				_trace(errors, solids, original.rail_walk(node, 12.0, inside * Vector3(0, 1.7, -1.7), inside.basis * Vector3(0, 0, -3.2), -inside.basis.z, true), "%s entrance" % node.id)
			var aim := Vector3(0, 0, -1)
			for wave: Dictionary in node.get("waves", []):
				var move := original.wave_walk(stand, Vector3.ZERO, aim, wave) as RefCounted
				_trace(errors, solids, move, "%s wave to %s" % [node.id, wave.stand])
				stand = move.position_at(move.duration)
				aim = move.aim_at(move.duration)
				if aim.z > 0.7 and place.rear_door == null:
					errors.append("%s: nothing behind the player to look at" % node.id)
			for next: Variant in [node.get("next"), node.get("next_success"), node.get("next_failure")]:
				if next == null or next == "chapter_complete":
					continue
				if not place.gates.has(next):
					errors.append("%s has no door to %s" % [node.id, next])
					continue
				frames[next] = place.gates[next].frame
				_trace(errors, solids, original.exit_walk(stand, Vector3.ZERO, aim, place.gates[next]), "%s to %s" % [node.id, next])
			for id: String in frames:
				for x: float in [-1.0, 0.0, 1.0]:
					for y: float in [0.3, 1.4, 2.6]:
						if _blocked(solids, frames[id] * Vector3(x * 0.9, y, -0.4), frames[id] * Vector3(x * 0.9, y, -5.0)):
							errors.append("%s: scenery inside the passage %s at %s" % [node.id, id, Vector2(x, y)])
			place.free()
	return errors


func _is_leaf(item: Node, place: Node3D) -> bool:
	# The door behind the player only appears once they are inside.
	if place.rear_door != null and place.rear_door.is_ancestor_of(item):
		return true
	for gate: Dictionary in place.gates.values():
		if gate.leaves.has(item.get_parent()):
			return true
	return false


func _trace(errors: Array[String], solids: Array, walk: RefCounted, label: String) -> void:
	var time := 0.0
	while time < walk.duration:
		var from := walk.position_at(time) as Vector3
		var to := walk.position_at(time + 0.15) as Vector3
		if from.distance_to(to) > 1.4:
			errors.append("%s: camera jumps at %.1f s" % [label, time])
		for offset: Vector3 in [Vector3.ZERO, Vector3(0.4, 0, 0), Vector3(-0.4, 0, 0), Vector3(0, 0.35, 0), Vector3(0, -0.6, 0)]:
			if from.distance_to(to) > 0.01 and _blocked(solids, from + offset, to + offset):
				errors.append("%s: scenery in the way at %s" % [label, from + offset])
				return
		time += 0.15


func _blocked(solids: Array, from: Vector3, to: Vector3) -> bool:
	for solid: Array in solids:
		if not (solid[0] as TriangleMesh).intersect_segment(solid[1] * from, solid[1] * to).is_empty():
			return true
	return false


func _fail(message: String) -> void:
	push_error(mode + ": " + message)
	if game != null:
		game.free()
	quit(1)
