extends SceneTree

## Validates the Black Tide data, then lets a bot really play one act (or all
## three) at accelerated speed: `-- --act=2 --route=failure`.
## route=failure lets every branch fail, so both sides of the graph are driven.

const TIMELINE := "res://data/runtime/black_tide_timeline.json"
const LayoutClassifier := preload("res://src/gameplay/environment_layout_classifier.gd")
const MAX_GAME_SECONDS := 420.0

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
		fail_branches = fail_branches or argument == "--route=failure"
	var errors := _validate(JSON.parse_string(FileAccess.get_file_as_string(TIMELINE)) as Dictionary)
	if not errors.is_empty():
		_fail("\n".join(errors))
		return
	game = (load("res://scenes/gameplay/gameplay.tscn") as PackedScene).instantiate()
	game.configure({"mode": "black_tide", "players": 1, "language": "fr", "start_chapter": maxi(1, act)})
	root.add_child(game)
	await process_frame
	await process_frame
	Engine.time_scale = 8.0
	Engine.physics_ticks_per_second = 480
	Engine.max_physics_steps_per_frame = 64
	var elapsed := 0.0
	var node_time := 0.0
	var previous := ""
	while elapsed < MAX_GAME_SECONDS * (3.0 if act == 0 else 1.0):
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
		if node_time > 150.0:
			_fail("stuck in %s (%s): %s %s" % [id, state, game.active_actors.map(func(actor: Node3D) -> Array: return [actor.get_meta("actor_id"), actor.position, actor.get_meta("health")]), game.route_condition_context])
			return
		# The bot checks progression, not difficulty.
		game.players[0].lives = 5
		if state in ["node", "boss"]:
			_play(delta)
	Engine.time_scale = 1.0
	print("BLACK TIDE route: ", " > ".join(visited))
	print("BLACK TIDE score %d, combo %d, islanders %d/%d, %.0f s" % [game._combined_score(), game.best_combo, game.scientists_saved, game.scientists_total, elapsed])
	if str(game.state) not in ["ending", "chapter_result"]:
		_fail("campaign did not finish: %s in %s" % [game.state, game.current_node_id])
		return
	if game.session_bosses_defeated.size() != (3 if act == 0 else 1):
		_fail("unexpected bosses: %s" % str(game.session_bosses_defeated.keys()))
		return
	if act == 0 and not str(game.pending_ending_id).begins_with("bt_"):
		_fail("no Black Tide ending was reached")
		return
	print("BLACK TIDE: OK")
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
			if depth >= best_depth or game.camera_3d.is_position_behind(zone.global_position):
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
	var original := load("res://src/gameplay/gameplay_runtime_original.gd") as GDScript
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
	for chapter: Dictionary in campaign.chapters:
		var nodes := {}
		for node: Dictionary in chapter.nodes:
			check.call(not seen.has(node.id), "duplicate node: " + str(node.id))
			seen[node.id] = true
			nodes[node.id] = node
			check.call(LayoutClassifier.is_known(node.environment.layout), "unknown layout in " + str(node.id))
			check.call(ResourceLoader.exists(node.environment.backdrop), "missing backdrop in " + str(node.id))
			for spawn: Dictionary in node.spawns:
				check.call(actors.has(spawn.actor), "unknown actor in " + str(node.id))
			if node.has("civilian"):
				check.call(actors.has(node.civilian.actor_id), "unknown islander in " + str(node.id))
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
	check.call(original.combo_multiplier(4) == 1 and original.combo_multiplier(5) == 2 and original.combo_multiplier(25) == 4, "combo steps")
	check.call(original.run_grade(1.0, 90, 0) == "S" and original.run_grade(0.0, 20, 3) == "D", "grades")
	return errors


func _fail(message: String) -> void:
	push_error("BLACK TIDE: " + message)
	if game != null:
		game.free()
	quit(1)
