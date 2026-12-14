extends SceneTree
const Fighter := preload("res://src/dossier_curien/combatant.gd")
const Painter := preload("res://src/dossier_curien/presentation.gd")
const Motion := preload("res://src/dossier_curien/saga_motion.gd")
const Arena := preload("res://src/dossier_curien/arena.gd")

# Records the real presentation calls with real imported textures. This is a
# geometry/dispatch probe, not a rendered screenshot or a replacement loader.
class PaintRecorder:
	extends RefCounted
	const Fighter := preload("res://src/dossier_curien/combatant.gd")
	var costumes := preload("res://src/dossier_curien/saga_costumes.gd").new()
	var phase := "fight"
	var resume_phase := ""
	var case_id := "scarlet"
	var preview := 6
	var winner := -1
	var stage := 0
	var elapsed := 0
	var finish_ticks := 72
	var transform := Transform2D.IDENTITY
	var drawings: Array = []
	var flashes: Array = []
	var lines: Array = []
	func clear() -> void:
		drawings.clear()
		flashes.clear()
		lines.clear()
		transform = Transform2D.IDENTITY
	func draw_set_transform_matrix(value: Transform2D) -> void: transform = value
	func draw_texture_rect(texture: Texture2D, rectangle: Rect2, _tile: bool, _modulate := Color.WHITE) -> void:
		drawings.append({"texture":texture, "rect":rectangle, "transform":transform})
	func draw_line(from: Vector2, to: Vector2, _color: Color, _width := 1.0, _antialiased := false) -> void:
		lines.append({"from":from,"to":to,"transform":transform})
	func draw_circle(position: Vector2, _radius: float, _color: Color) -> void: flashes.append(position)

var checks := 0
var failures := 0
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)
func _initialize() -> void: call_deferred("run")
func entry(art_id := "linda", pose := "block") -> Dictionary:
	return {"fighter_id":"linda", "art_id":art_id, "pose":pose, "path":"assets/dossier_curien/motion_2026-11-19/"+art_id+"_"+pose+".png", "dimensions":[1254,1254], "pivot_px":[620,1160], "standing_height_px":1000, "emitter_px":[910,249], "anchors_px":{"hand":[800,400]}}

func manifest_validation() -> void:
	var library := Motion.new()
	var valid := entry()
	check(library.load_data({"schema_version":1,"assets":[valid]},false), "Native pose accepts pixel pivots")
	check(library.has_pose("linda","block") and library.get_entry("linda_block").path.begins_with("res://"), "Pose identity and path normalize")
	var duplicate := valid.duplicate(true)
	duplicate.pivot_px = [1,1]
	check(library.load_data({"schema_version":1,"assets":[valid,duplicate]},false) and library.entries.size()==1, "Duplicate cannot replace first accepted drawing")
	check(library.get_entry("linda_block").pivot_px == [620,1160], "Duplicate leaves accepted calibration intact")
	for path in ["assets/dossier_curien/motion_2026-11-19/../escape.png","assets/dossier_curien/motion_2026-11-19//pose.png","assets/dossier_curien/motion_2026-11-19/./pose.png","assets/dossier_curien/motion_2026-11-19/a\\b.png","user://pose.png","assets/elsewhere/pose.png"]:
		var invalid := valid.duplicate(true)
		invalid.path = path
		check(not library.load_data({"schema_version":1,"assets":[invalid]},false) and library.entries.is_empty(), "Unsafe path leaves no active pose: "+path)
	for field in [{"dimensions":[0,1254]},{"dimensions":[1254.5,1254]},{"pivot_px":[1500,10]},{"standing_height_px":0},{"standing_height_px":"1000"},{"fighter_id":"../linda"},{"pose":"unknown"}]:
		var invalid := valid.duplicate(true)
		invalid.merge(field,true)
		check(not library.load_data({"schema_version":1,"assets":[invalid]},false), "Malformed pose ignored: "+str(field))
	var optional := valid.duplicate(true)
	optional.emitter_px = [-1,0]
	optional.anchors_px = {"bad":[9999,0],"good":[200,300]}
	check(library.load_data({"schema_version":1,"assets":[optional]},false), "Invalid optional anchor keeps usable body art")
	var clean: Dictionary = library.get_entry("linda_block")
	check(not clean.has("emitter_px") and clean.anchors_px.keys()==["good"], "Only bounded optional anchors exposed")
	check(not library.load_data(null) and library.entries.is_empty(), "Malformed manifest clears preceding library")
	check(not library.load_manifest("res://data/assets/not_present_motion.json"), "Missing manifest falls back safely")
	check(library.load_data({"schema_version":1,"assets":[valid]},false), "Historical fixture reloads")
	var addition := entry("rikiya","crouch")
	addition.fighter_id = "rikiya"
	addition.path = "assets/dossier_curien/motion_2026-11-20_lot6/rikiya_crouch.png"
	check(library.append_data({"schema_version":1,"assets":[addition]},false) and library.entries.size()==2, "Dated collection adds a distinct action without clearing history")
	check(not library.append_data(null,false) and library.entries.size()==2, "Malformed addition preserves preceding poses")
	var collision := valid.duplicate(true)
	collision.path = "assets/dossier_curien/motion_2026-11-20_lot6/linda_block.png"
	collision.pivot_px = [5,5]
	check(not library.append_data({"schema_version":1,"assets":[collision]},false), "Duplicate from a later collection cannot replace historical identity")
	check(library.get_entry("linda_block").pivot_px == [620,1160], "Historical native calibration survives collection collision")
	for path in ["res://assets/dossier_curien/motion_2026-11-20_lot6/../escape.png","res://assets/dossier_curien/motion_2026-11-20_lot6_extra/pose.png"]:
		check(not Motion.safe_path(path), "New collection cannot extend its path boundary: "+path)

func cosmetic_timing() -> void:
	var f := Fighter.new(23,400,1)
	f.step(0,false,"taunt",700)
	check(f.taunt_ticks==60 and f.action=="" and f.ammo==8 and f.buffer_ticks==0, "Neutral taunt has no damage state, ammo cost or input buffer")
	for tick in 59: f.step(0,false,"",700)
	check(f.taunt_ticks==1, "Taunt remains through final display tick")
	f.step(0,false,"",700)
	check(f.taunt_ticks==0, "Taunt expires at sixty idle simulation ticks")
	f.step(1,false,"taunt",700)
	check(f.taunt_ticks==0 and f.x>400, "Simultaneous movement prevents taunt immediately")
	f.step(0,false,"taunt",700)
	check(f.taunt_ticks==60, "Releasing movement permits taunt immediately")
	f.step(0,true,"taunt",700)
	check(f.crouching and f.taunt_ticks==0, "Crouch cancels taunt and cannot restart it")
	f.step(0,false,"taunt",700)
	f.step(0,false,"jump",700)
	check(f.altitude>0 and f.taunt_ticks==0, "Jump cancels taunt without action delay")
	f = Fighter.new(23,400,1)
	f.begin("taunt")
	f.step(0,false,"special",700)
	check(f.taunt_ticks==0 and f.action=="special" and f.tick==1 and f.ammo==7, "Attack cancels taunt with normal startup and ammunition")
	check(not f.begin("taunt") and f.action=="special", "Taunt cannot interrupt committed attack")
	check(not f.begin("unrecognized"), "Unknown input cannot enter undefined action")
	var attacker := Fighter.new(0,480,-1)
	var target := Fighter.new(23,400,1)
	target.begin("taunt")
	attacker.begin("light")
	attacker.tick = attacker.move_data().start
	check(attacker.hit(target) and target.taunt_ticks==0 and target.health==93, "Real hit cancels taunt and deals normal damage")
	target = Fighter.new(23,400,1)
	target.guarding = true
	attacker.connected = false
	check(not attacker.hit(target) and target.block_ticks==8 and target.health==100, "Guard impact triggers block pose without damage")
	target.guarding = false
	check(not target.begin("taunt"), "Guard impact must finish before neutral taunt")
	for tick in 8: target.step(0,false,"",700)
	check(target.block_ticks==0, "Block reaction expires independently")

func registered_revisions() -> void:
	var library := Motion.new()
	var previous := entry("kate_soiree","reload")
	previous.fighter_id = "kate"
	previous.path = "assets/dossier_curien/motion_2026-12-14_lot7/kate_soiree_reload.png"
	previous.sha256 = "a".repeat(64)
	var revision := previous.duplicate(true)
	revision.path = "assets/dossier_curien/motion_2026-12-14_lot9/kate_soiree_reload.png"
	revision.sha256 = "b".repeat(64)
	revision.pivot_px = [610,1150]
	revision.change_kind = "registered_fidelity_revision"
	revision.counts_as_named_pose_resolution = false
	revision.replaces = {"path":previous.path,"sha256":previous.sha256}
	check(library.load_data({"schema_version":1,"assets":[previous]},false), "Registered revision fixture starts from its historical entry")
	check(library.append_data({"schema_version":1,"assets":[revision]},false) and library.entries.size()==1, "A verified revision succeeds without creating another active identity")
	check(library.get_entry("kate_soiree_reload").path=="res://"+revision.path and library.get_entry("kate_soiree_reload").pivot_px==revision.pivot_px, "Explicit revision installs its own native path and calibration")
	check(not library.append_data({"schema_version":1,"assets":[revision]},false), "Replaying a declaration against the superseded source is rejected")
	check(previous.path.ends_with("lot7/kate_soiree_reload.png") and previous.pivot_px==[620,1160], "Input metadata of the historical drawing is not rewritten")
	for changes in [
		{"replaces":null},
		{"replaces":{"path":previous.path,"sha256":"0".repeat(64)}},
		{"replaces":{"path":previous.path,"sha256":previous.sha256,"extra":true}},
		{"replaces":{"path":"res://"+previous.path,"sha256":previous.sha256}},
		{"replaces":{"path":"assets/dossier_curien/motion_2026-12-14_lot7/other.png","sha256":previous.sha256}},
		{"fighter_id":"gary"},{"art_id":"kate"},{"pose":"crouch"},
		{"counts_as_named_pose_resolution":true},{"counts_as_named_pose_resolution":0},
		{"change_kind":"missing_named_pose"},{"sha256":"bad"},
		{"path":previous.path},{"standing_height_px":0}
	]:
		library.load_data({"schema_version":1,"assets":[previous]},false)
		var invalid := revision.duplicate(true)
		invalid.merge(changes,true)
		check(not library.append_data({"schema_version":1,"assets":[invalid]},false) and library.entries.size()==1 and library.get_entry("kate_soiree_reload").path=="res://"+previous.path, "Invalid revision preserves the prior accepted art: "+str(changes))
	library.load_data({"schema_version":1,"assets":[previous]},false)
	var missing := revision.duplicate(true)
	missing.path = "assets/dossier_curien/motion_2026-12-14_lot9/absent_test.png"
	check(not library.append_data({"schema_version":1,"assets":[missing]}) and library.get_entry("kate_soiree_reload").path=="res://"+previous.path, "Unavailable replacement texture cannot discard the accepted source")
	var ordinary := revision.duplicate(true)
	ordinary.erase("replaces")
	ordinary.erase("change_kind")
	check(not library.append_data({"schema_version":1,"assets":[ordinary]},false), "Ordinary cross-collection duplicate still cannot replace historical art")
	check(library.load_data({"schema_version":1,"assets":[previous,revision]},false) and library.get_entry("kate_soiree_reload").path=="res://"+previous.path, "One collection still keeps its first accepted identity")
	check(not library.load_data({"schema_version":1,"assets":[revision]},false) and library.entries.is_empty(), "A revision cannot create an identity when its target was never accepted")

func pose_selection_and_scale() -> void:
	var painter := Painter.new()
	var assets: Array = []
	for pose in ["guard","jump_rise","jump_fall","crouch","crouch_guard","block","throw","victory","taunt","finish","reload"]: assets.append(entry("linda",pose))
	assets.append(entry("kate_soiree","block"))
	assets.append(entry("rogan","crouch"))
	assets.append(entry("zobio","guard"))
	check(painter.motion.load_data({"schema_version":1,"assets":assets},false), "Authored set loads for pose selection")
	var f := Fighter.new(23,400,1)
	f.vy = 13.2
	check(painter.pose_suffix(f)=="_jump_rise", "Takeoff resolves rising art before altitude update")
	f.altitude = 50
	f.vy = -1
	check(painter.pose_suffix(f)=="_jump_fall", "Descent follows vertical velocity")
	f.altitude = 0
	f.vy = 0
	f.crouching = true
	check(painter.pose_suffix(f)=="_crouch", "Ground crouch resolves its own drawing")
	f.guarding = true
	check(painter.pose_suffix(f)=="_crouch_guard", "Low guard uses dedicated low silhouette")
	f.crouching = false
	f.guarding = false
	f.block_ticks = 8
	check(painter.pose_suffix(f)=="_block", "Standing impact resolves block art")
	f.block_ticks = 0
	f.taunt_ticks = 60
	check(painter.pose_suffix(f)=="_taunt", "Neutral taunt resolves dedicated drawing")
	f.action = "reload"
	check(painter.pose_suffix(f)=="_reload", "Reload beats stale cosmetic timer")
	f.action = "throw"
	check(painter.pose_suffix(f)=="_throw", "Firearm fighter uses dedicated throw")
	f.stun = 10
	check(painter.pose_suffix(f)=="_recoil", "Damage reaction takes priority")
	var arena := {"winner":0,"phase":"finish","resume_phase":""}
	check(painter.pose_suffix(f,"linda",arena,0)=="_victory", "Winner celebrates during finisher opportunity")
	arena.phase = "cinematic"
	check(painter.pose_suffix(f,"linda",arena,0)=="_finish", "Finisher resolves dedicated winner art")
	arena.phase = "pause"
	arena.resume_phase = "finish"
	check(painter.pose_suffix(f,"linda",arena,0)=="_victory", "Pause preserves underlying celebration")
	check(painter.pose_suffix(f,"linda",arena,1)=="_recoil", "Loser does not inherit celebration")
	var kate := Fighter.new(6,400,1)
	kate.block_ticks = 8
	check(painter.pose_suffix(kate,"kate_soiree")=="_block" and painter.pose_suffix(kate,"kate")!="_block", "Costume pose never leaks to another outfit")
	var zobio := Fighter.new(9,400,1)
	zobio.crouching = true
	check(is_equal_approx(painter.pose_height(zobio,"zobio","_guard"),213.0), "Authored standing guard still lowers for crouch fallback")
	var rogan := Fighter.new(0,400,1)
	rogan.crouching = true
	rogan.guarding = true
	check(painter.pose_suffix(rogan)=="_crouch", "Low guard reuses painted crouch before standing fallback")
	check(is_equal_approx(painter.pose_height(rogan,"rogan","_crouch"),278.0), "Painted crouch retains anatomical scale")
	check(Painter.action_effects_active({"phase":"fight","resume_phase":""}), "Live attack retains effects")
	check(Painter.action_effects_active({"phase":"pause","resume_phase":"fight"}), "Pause preserves active fight effects")
	for phase in ["finish","cinematic","round","result"]:
		check(not Painter.action_effects_active({"phase":phase,"resume_phase":""}), "Final shot never leaks into "+phase)
	check(not Painter.action_effects_active({"phase":"pause","resume_phase":"finish"}), "Pause during finisher opportunity does not restore old shot")
	var cinematic_arena := {"winner":0,"stage":0}
	painter.rendered_pose_emitters[0] = {"pose":"_finish","position":Vector2(480.25,407.5)}
	check(painter.finisher_origin(cinematic_arena,f).is_equal_approx(Vector2(480.25,407.5)), "Finisher uses exact rendered barrel position")
	painter.rendered_pose_emitters[0].pose = "_contact"
	check(not painter.finisher_origin(cinematic_arena,f).is_equal_approx(Vector2(480.25,407.5)), "Finisher rejects old ordinary contact emitter")
	var pose := entry()
	var size := Motion.canvas_size(pose,261.0)
	var pivot := Vector2(620,1160)/Vector2(1254,1254)
	var right := Transform2D(0.0,Vector2(400,601))
	var left := right
	left.x *= -1
	check(Painter.painted_point(Vector2(620,1160),Vector2(1254,1254),size,pivot,right).is_equal_approx(Vector2(400,601)), "Native foot pivot stays on floor")
	var muzzle_right := Painter.painted_point(Vector2(910,249),Vector2(1254,1254),size,pivot,right)
	var muzzle_left := Painter.painted_point(Vector2(910,249),Vector2(1254,1254),size,pivot,left)
	check(is_equal_approx(muzzle_right.x-400,400-muzzle_left.x) and is_equal_approx(muzzle_right.y,muzzle_left.y), "Facing mirrors barrel around body without changing height")
	check(is_equal_approx(size.y/1254.0,261.0/1000.0), "Low and aerial art use standing anatomical reference")

func rikiya_runtime_poses() -> void:
	var painter := Painter.new()
	painter.load_textures()
	var historical = JSON.parse_string(FileAccess.get_file_as_string(Motion.MANIFEST))
	var additions = JSON.parse_string(FileAccess.get_file_as_string(Motion.MANIFESTS[1]))
	var expected_total := 0
	var expected_keys := {}
	var explicit_revisions := 0
	for manifest_path in Motion.MANIFESTS:
		var collection = JSON.parse_string(FileAccess.get_file_as_string(manifest_path))
		expected_total += collection.assets.size()
		for item in collection.assets:
			expected_keys[str(item.get("art_id",item.fighter_id))+"_"+str(item.pose)] = true
			if item.has("replaces"): explicit_revisions += 1
	check(painter.motion.entries.size()==expected_keys.size(), "Default renderer loads every active identity across dated collections")
	check(expected_total-expected_keys.size()==explicit_revisions, "Only explicit registered revisions separate raw files from active identities")
	for item in historical.assets:
		var key: String = str(item.get("art_id",item.fighter_id))+"_"+str(item.pose)
		var actual: Dictionary = painter.motion.get_entry(key)
		check(actual.get("path","")=="res://"+str(item.path) and actual.get("pivot_px")==item.pivot_px and actual.get("standing_height_px")==item.standing_height_px, "Historical drawing and native calibration retained: "+key)
	var rikiya := Fighter.new(16,400,1)
	for item in additions.assets:
		var texture := painter.saga_texture(item.id)
		check(texture != null and texture.get_size()==Vector2(item.dimensions[0],item.dimensions[1]), "Renderer consumes native texture: "+str(item.id))
		var native_size := Vector2(item.dimensions[0],item.dimensions[1])
		var pivot := Vector2(item.pivot_px[0],item.pivot_px[1])
		var size := Motion.canvas_size(item,float(rikiya.profile.height))
		for facing in [-1,1]:
			var transform := Transform2D(0.0,Vector2(400,601))
			transform.x *= facing
			check(Painter.painted_point(pivot,native_size,size,pivot/native_size,transform).is_equal_approx(Vector2(400,601)), "Native pivot pins both facings: "+str(item.id)+" "+str(facing))
		check(not painter.motion.has_pose("rikiya_zr_alt_suit",str(item.pose)), "Base motion does not leak into gallery-only costume: "+str(item.pose))
	rikiya.step(0,true,"",700)
	check(painter.pose_suffix(rikiya)=="_crouch", "Real down input selects new crouch")
	check(is_equal_approx(painter.pose_height(rikiya,"rikiya","_crouch"),284.0), "Authored crouch avoids secondary 71-percent body shrink")
	rikiya.step(-1,true,"",700)
	check(painter.pose_suffix(rikiya)=="_crouch_guard" and not rikiya.moving, "Real down-back input selects new low guard")
	check(is_equal_approx(painter.pose_height(rikiya,"rikiya","_crouch_guard"),284.0), "Low guard keeps its calibrated anatomical scale")
	rikiya.step(0,false,"",700)
	check(painter.pose_suffix(rikiya)=="", "Releasing low guard returns to neutral artwork")
	rikiya.step(0,false,"jump",700)
	check(painter.pose_suffix(rikiya)=="_jump_rise", "Real jump command selects rise before apex")
	var saw_descent := false
	for tick in 60:
		rikiya.step(0,false,"",700)
		if rikiya.altitude > 0 and rikiya.vy <= 0:
			saw_descent = true
			check(painter.pose_suffix(rikiya)=="_jump_fall", "Real negative jump velocity selects descent")
		if rikiya.altitude == 0: break
	check(saw_descent and rikiya.altitude==0 and painter.pose_suffix(rikiya)=="", "Jump completes rise, fall and neutral landing")
	rikiya = Fighter.new(16,400,1)
	rikiya.step(-1,false,"",470)
	var attacker := Fighter.new(0,470,-1)
	attacker.begin("light")
	attacker.tick = int(attacker.move_data().start)
	check(not attacker.hit(rikiya) and rikiya.block_ticks>0 and rikiya.health==100, "Real blocked hit retains original damage rules")
	check(painter.pose_suffix(rikiya)=="_block", "Real standing guard impact selects new block over moving guard")
	for tick in 8: rikiya.step(0,false,"",470)
	check(painter.pose_suffix(rikiya)=="", "Block timer expires to neutral pose")
	rikiya.step(0,false,"throw",470)
	check(rikiya.action=="throw" and painter.pose_suffix(rikiya)=="_throw", "Real throw command selects dedicated grasp art")
	var throw_end := int(rikiya.move_data().end)
	for tick in throw_end:
		rikiya.step(0,false,"",470)
		if rikiya.action=="throw": check(painter.pose_suffix(rikiya)=="_throw", "Throw retains dedicated drawing during its existing timing")
	check(rikiya.action=="" and painter.pose_suffix(rikiya)=="", "Throw recovery returns to existing neutral artwork")
	rikiya.stun = 4
	check(painter.pose_suffix(rikiya)=="_recoil", "Existing hit reaction still overrides new neutral action poses")

func lot7_runtime_poses() -> void:
	var painter := Painter.new()
	painter.load_textures()
	var additions = JSON.parse_string(FileAccess.get_file_as_string("res://data/assets/dossier_curien_motion_2026-12-14_lot7.json"))
	for item in additions.assets:
		var identity := str(item.art_id)
		# Preserve direct coverage of every historical source even when an exact
		# path/hash declaration later supplies a revised active drawing.
		var texture := painter.cached("res://"+str(item.path))
		check(texture != null and texture.resource_path=="res://"+str(item.path) and texture.get_size()==Vector2(item.dimensions[0],item.dimensions[1]), "Lot 7 drawing remains loadable at its original path and dimensions: "+str(item.id))
		var active: Dictionary = painter.motion.get_entry(str(item.id))
		if not active.has("replaces"):
			var selected := painter.classic_art(item.id) if identity in ["rogan","g","chariot"] else painter.saga_texture(item.id)
			check(selected==texture, "Unrevised lot 7 entry remains the rendered source: "+str(item.id))
		else:
			check(active.replaces.path==item.path and active.replaces.sha256==item.sha256, "Revised lot 7 entry names the preserved historical path and hash: "+str(item.id))
		var native_size := Vector2(item.dimensions[0],item.dimensions[1])
		var pivot := Vector2(item.pivot_px[0],item.pivot_px[1])
		var size := Motion.canvas_size(item,278.0)
		for facing in [-1,1]:
			var transform := Transform2D(0.0,Vector2(400,601))
			transform.x *= facing
			check(Painter.painted_point(pivot,native_size,size,pivot/native_size,transform).is_equal_approx(Vector2(400,601)), "Lot 7 support pivot stays on the floor in either facing: "+str(item.id)+" "+str(facing))
	for identity in [0,2]:
		var walker := Fighter.new(identity,400,1)
		var seen := {}
		for tick in 24:
			walker.step(1,false,"",1000)
			seen[painter.pose_suffix(walker)] = true
		check(seen.has("_walk1") and seen.has("_walk2") and seen.has("_guard"), "Actual forward movement uses both authored contacts and the existing passing pose: "+str(walker.profile.id))
		check(walker.x>400 and walker.action=="" and walker.ammo==walker.profile.ammo, "Walking artwork preserves movement and ammunition rules: "+str(walker.profile.id))
		walker.step(0,false,"",1000)
		check(painter.pose_suffix(walker)=="", "Releasing movement returns to neutral art: "+str(walker.profile.id))
		seen.clear()
		for tick in 24:
			walker.step(-1,false,"",1000)
			seen[painter.pose_suffix(walker)] = true
		check(walker.guarding and seen.has("_walk1") and seen.has("_walk2"), "Backward guarding movement retains both walking contacts: "+str(walker.profile.id))
	for identity in [0,1,6]:
		var shooter := Fighter.new(identity,400,1)
		var art_id: String = "kate_soiree" if identity==6 else str(shooter.profile.id)
		shooter.step(0,false,"special",1000)
		for tick in int(shooter.move_data().end): shooter.step(0,false,"",1000)
		var depleted: int = shooter.ammo
		check(depleted<shooter.profile.ammo and shooter.action=="", "Ordinary special spends ammunition before the reload integration check: "+art_id)
		shooter.step(0,false,"reload",1000)
		check(shooter.action=="reload" and painter.pose_suffix(shooter,art_id)=="_reload" and shooter.ammo==depleted, "Actual reload input selects authored reload without early ammunition: "+art_id)
		for tick in int(shooter.profile.reload)-2: shooter.step(0,false,"",1000)
		check(shooter.action=="reload" and shooter.ammo==depleted and painter.pose_suffix(shooter,art_id)=="_reload", "Reload drawing and depleted ammunition persist through the penultimate timing tick: "+art_id)
		shooter.step(0,false,"",1000)
		check(shooter.ammo==shooter.profile.ammo and shooter.action=="" and painter.pose_suffix(shooter,art_id)=="", "Reload completes at existing timing and returns to neutral: "+art_id)
	var kate := Fighter.new(6,400,1)
	kate.step(0,true,"",1000)
	check(painter.pose_suffix(kate,"kate_soiree")=="_crouch", "Kate reception down input selects her dedicated low pose")
	check(is_equal_approx(painter.pose_height(kate,"kate_soiree","_crouch"),266.0), "Kate low pose uses anatomical calibration without extra shrink")
	kate.step(-1,true,"",1000)
	# Keep exercising the fallback even after a later lot supplies low-guard art.
	painter.motion.entries.erase("kate_soiree_crouch_guard")
	check(painter.pose_suffix(kate,"kate_soiree")=="_crouch", "Kate low guard keeps crouch art when dedicated low-guard art is unavailable")
	check(not painter.motion.has_pose("kate","reload") and not painter.motion.has_pose("kate","crouch"), "Reception costume drawings never replace the base outfit")
	kate.step(0,false,"",1000)
	check(painter.pose_suffix(kate,"kate_soiree")=="", "Kate returns to the existing standing outfit after release")

func lot8_runtime_visuals() -> void:
	var painter := Painter.new()
	painter.load_textures()
	var canvas := PaintRecorder.new()
	var additions = JSON.parse_string(FileAccess.get_file_as_string("res://data/assets/dossier_curien_motion_2026-12-14_lot8.json"))
	for item in additions.assets:
		var texture := painter.classic_art(item.id) if item.art_id in ["g","chariot"] else painter.saga_texture(item.id)
		check(texture != null and texture.resource_path=="res://"+str(item.path), "Lot 8 real texture resolves through the presentation loader: "+str(item.id))
		if item.has("legacy_replacement"):
			check(ResourceLoader.exists("res://"+str(item.legacy_replacement.path)), "Corrected drawing retains the historical source resource: "+str(item.id))
	canvas.phase = "select"
	painter.illustration(canvas)
	check(canvas.drawings.size()==1 and canvas.drawings[0].texture.resource_path.ends_with("motion_2026-12-14_lot8/kate_soiree_select.png"), "Actual reception selection layout consumes the corrected portrait")
	canvas.costumes.preference[6] = 1
	canvas.clear()
	painter.illustration(canvas)
	check(canvas.drawings.size()==1 and canvas.drawings[0].texture.resource_path.ends_with("saga/kate_select.png"), "Base-outfit selection keeps its own portrait")
	canvas.costumes.preference[6] = 0
	canvas.phase = "fight"
	var kate := Fighter.new(6,400,1)
	canvas.clear()
	painter.draw_fighter(canvas,kate,0)
	check(canvas.drawings.size()==1 and canvas.drawings[0].texture.resource_path.ends_with("motion_2026-12-14_lot8/kate_soiree_guard.png"), "Actual neutral fight draw uses corrected guard rather than selection art")
	for facing in [-1,1]:
		kate = Fighter.new(6,400,facing)
		var other_x := 1000.0 if facing==1 else 0.0
		kate.step(0,false,"special",other_x)
		var seen := {}
		var contact_count := 0
		var emitter_matches_body := true
		var flash_matches_muzzle := true
		var authored_paths := true
		var contact: Dictionary = painter.motion.get_entry("kate_soiree_contact")
		var duration := int(kate.move_data().end)
		for tick in duration:
			canvas.clear()
			var pose := painter.pose_suffix(kate,"kate_soiree")
			seen[pose] = true
			painter.draw_fighter(canvas,kate,0)
			if pose in ["_windup","_contact","_recovery"]:
				authored_paths = authored_paths and canvas.drawings.size()==1 and canvas.drawings[0].texture.resource_path.ends_with("motion_2026-12-14_lot8/kate_soiree"+pose+".png")
			if pose=="_contact" and canvas.drawings.size()==1:
				contact_count += 1
				var drawing: Dictionary = canvas.drawings[0]
				var muzzle: Vector2 = Vector2(contact.emitter_px[0],contact.emitter_px[1]) / drawing.texture.get_size()
				var expected: Vector2 = drawing.transform * (drawing.rect.position + muzzle*drawing.rect.size)
				var actual: Dictionary = painter.rendered_pose_emitters.get(0,{})
				emitter_matches_body = emitter_matches_body and actual.get("pose","")=="_contact" and actual.get("position",Vector2.INF).is_equal_approx(expected)
				flash_matches_muzzle = flash_matches_muzzle and canvas.flashes.size()==1 and canvas.flashes[0].is_equal_approx(expected)
			kate.step(0,false,"",other_x)
		check(seen.has("_windup") and seen.has("_contact") and seen.has("_recovery") and authored_paths, "Real Kate burst consumes corrected preparation, contact and new recovery: "+str(facing))
		check(contact_count==9 and emitter_matches_body and flash_matches_muzzle, "All three real burst pulses originate at the MP7 rim in this facing: "+str(facing))
		check(kate.action=="" and kate.ammo==9 and painter.pose_suffix(kate,"kate_soiree")=="", "Corrected burst retains three-round cost and returns to neutral: "+str(facing))
	for identity in [1,6]:
		var art_id: String = "g" if identity==1 else "kate_soiree"
		for facing in [-1,1]:
			var walker := Fighter.new(identity,400,facing)
			var seen := {}
			var native_geometry := true
			for tick in 24:
				walker.step(facing,false,"",1000.0 if facing==1 else 0.0)
				var pose := painter.pose_suffix(walker,art_id)
				seen[pose] = true
				canvas.clear()
				painter.draw_fighter(canvas,walker,0)
				if pose in ["_walk1","_walk2"]:
					var item: Dictionary = painter.motion.get_entry(art_id+pose)
					var drawing: Dictionary = canvas.drawings[0]
					var pivot: Vector2 = Vector2(item.pivot_px[0],item.pivot_px[1]) / drawing.texture.get_size()
					var foot: Vector2 = drawing.transform * (drawing.rect.position+pivot*drawing.rect.size)
					native_geometry = native_geometry and drawing.texture.resource_path==item.path and drawing.rect.size.is_equal_approx(Motion.canvas_size(item,float(walker.profile.height))) and foot.is_equal_approx(Vector2(walker.x,Painter.floor_y(0)))
			check(seen.has("_walk1") and seen.has("_walk2") and native_geometry, "Actual walking paint preserves registered scale and planted pivot: "+art_id+" "+str(facing))
	var agent_g := Fighter.new(1,400,1)
	agent_g.step(0,true,"",1000)
	canvas.clear()
	painter.draw_fighter(canvas,agent_g,0)
	var g_low: Dictionary = painter.motion.get_entry("g_crouch")
	check(painter.pose_suffix(agent_g)=="_crouch" and canvas.drawings[0].texture.resource_path==g_low.path and canvas.drawings[0].rect.size.is_equal_approx(Motion.canvas_size(g_low,267.0)), "Real G down input paints calibrated crouch without the legacy extra shrink")
	kate = Fighter.new(6,400,1)
	kate.step(-1,true,"",1000)
	canvas.clear()
	painter.draw_fighter(canvas,kate,0)
	check(kate.guarding and painter.pose_suffix(kate,"kate_soiree")=="_crouch_guard" and canvas.drawings[0].texture.resource_path.ends_with("motion_2026-12-14_lot8/kate_soiree_crouch_guard.png"), "Real reception down-back input consumes dedicated low guard")
	var attacker := Fighter.new(0,470,-1)
	attacker.begin("light")
	attacker.tick = int(attacker.move_data().start)
	kate = Fighter.new(6,400,1)
	check(attacker.hit(kate), "Actual hit starts Kate's corrected damage reaction")
	canvas.clear()
	painter.draw_fighter(canvas,kate,0)
	check(painter.pose_suffix(kate,"kate_soiree")=="_recoil" and canvas.drawings[0].texture.resource_path.ends_with("motion_2026-12-14_lot8/kate_soiree_recoil.png"), "Actual stun paints corrected reception recoil")
	var chariot := Fighter.new(2,400,1)
	chariot.step(-1,false,"",470)
	attacker.connected = false
	check(not attacker.hit(chariot) and chariot.block_ticks>0 and chariot.health==100, "Actual Chariot guard impact keeps existing damage rules")
	canvas.clear()
	painter.draw_fighter(canvas,chariot,0)
	check(painter.pose_suffix(chariot)=="_block" and canvas.drawings[0].texture.resource_path.ends_with("motion_2026-12-14_lot8/chariot_block.png"), "Actual Chariot blocked impact consumes its new drawing")

# Independent pixel measurement belongs in validation, never in the draw loop.
# It checks the native PNG named by the actual selected texture resource.
func native_alpha_bounds(path: String, threshold: int) -> Rect2:
	var source := Image.new()
	var png := FileAccess.get_file_as_bytes(path)
	if png.is_empty() or source.load_png_from_buffer(png) != OK: return Rect2()
	source.convert(Image.FORMAT_RGBA8)
	var pixels := source.get_data()
	var width := source.get_width()
	var left := width
	var top := source.get_height()
	var right := -1
	var bottom := -1
	for y in source.get_height():
		for x in width:
			if pixels[(y*width+x)*4+3] <= threshold: continue
			left = mini(left,x)
			top = mini(top,y)
			right = maxi(right,x)
			bottom = maxi(bottom,y)
	return Rect2(left,top,right-left+1,bottom-top+1) if right >= left else Rect2()

func motion_bounds_registration() -> void:
	var painter := Painter.new()
	painter.load_textures()
	for suffix in ["_walk1","_walk2"]:
		var key: String = "kate_soiree"+suffix
		var selected := painter.saga_texture(key)
		var authored: Dictionary = painter.motion.get_entry(key)
		check(selected != null and not authored.is_empty() and selected.resource_path==authored.path, "Bounds refer to the actually selected Motion walk: "+key)
		if selected != null:
			var measured := native_alpha_bounds(selected.resource_path,16)
			check(measured.has_area() and painter.visible_bounds(selected).is_equal_approx(measured), "Motion walk bounds match native alpha-16 pixels: "+key)
		# Explicit legacy paths retain coverage even when Motion supersedes them.
		for costume in ["kate","kate_soiree"]:
			var legacy_path: String = "res://assets/dossier_curien/saga/"+costume+suffix+".png"
			var legacy := painter.cached(legacy_path)
			check(legacy != null and legacy.resource_path==legacy_path, "Preserved legacy walk remains independently loadable: "+costume+suffix)
			if legacy != null:
				var measured := native_alpha_bounds(legacy_path,16)
				check(measured.has_area() and painter.visible_bounds(legacy).is_equal_approx(measured), "Legacy walk registration still matches its own alpha-16 pixels: "+costume+suffix)
	# The oldest Motion collection has no alpha-16 review box; its own measured
	# visible-alpha box must remain usable without borrowing another pose's data.
	var older: Dictionary = painter.motion.get_entry("linda_block")
	var older_texture := painter.saga_texture("linda_block")
	check(not older.has("review_bbox_alpha_gt16") and older_texture != null and painter.visible_bounds(older_texture).is_equal_approx(native_alpha_bounds(older_texture.resource_path,int(older.visible_alpha_threshold))), "Older Motion collection retains its recorded visible-alpha threshold")
	var fallback := {"dimensions":[100,120],"review_bbox_alpha_gt16":[2,3,90,110],"visible_bbox":[4,5,80,100],"alpha_bbox":[1,1,99,119]}
	check(Painter.motion_visible_bounds(fallback)==Rect2(2,3,88,107), "Reviewed bounds take precedence over older measurements")
	for invalid in [[-1,3,90,110],[2,3,101,110],[2,3,90,121],[90,3,2,110],[2,3,2,110],[2,3,INF,110],[2,3,"90",110],[]]:
		var candidate := fallback.duplicate(true)
		candidate.review_bbox_alpha_gt16 = invalid
		check(Painter.motion_visible_bounds(candidate)==Rect2(4,5,76,95), "Invalid reviewed bounds fall back to valid measured bounds: "+str(invalid))
	fallback.erase("review_bbox_alpha_gt16")
	fallback.erase("visible_bbox")
	check(Painter.motion_visible_bounds(fallback)==Rect2(1,1,98,118), "Any-alpha bounds remain the final measured fallback")
	fallback.alpha_bbox = [0,0,100,120]
	check(Painter.motion_visible_bounds(fallback)==Rect2(0,0,100,120), "Valid bounds may touch the native canvas edges")
	fallback.alpha_bbox = [0,0,101,120]
	check(not Painter.motion_visible_bounds(fallback).has_area(), "No invalid measured rectangle is registered")
	fallback.dimensions = [100,NAN]
	check(not Painter.motion_visible_bounds(fallback).has_area(), "Nonfinite dimensions cannot define registered bounds")

func draws_registered_pose(painter, canvas: PaintRecorder, fighter, art_id: String, pose: String) -> bool:
	if painter.pose_suffix(fighter,art_id) != "_"+pose: return false
	var authored: Dictionary = painter.motion.get_entry(art_id+"_"+pose)
	if authored.is_empty(): return false
	canvas.clear()
	painter.draw_fighter(canvas,fighter,0)
	if canvas.drawings.size() != 1: return false
	var drawing: Dictionary = canvas.drawings[0]
	var native := Vector2(authored.dimensions[0],authored.dimensions[1])
	var expected_size: Vector2 = native*float(fighter.profile.height)/float(authored.standing_height_px)
	var source_pivot := Vector2(authored.pivot_px[0],authored.pivot_px[1])/native
	var support: Vector2 = drawing.transform*(drawing.rect.position+source_pivot*drawing.rect.size)
	return drawing.texture.resource_path==authored.path and drawing.rect.size.is_equal_approx(expected_size) and support.is_equal_approx(Vector2(fighter.x,Painter.floor_y(canvas.stage)))

func lot9_runtime_poses() -> void:
	var painter := Painter.new()
	painter.load_textures()
	var canvas := PaintRecorder.new()
	var collection = JSON.parse_string(FileAccess.get_file_as_string("res://data/assets/dossier_curien_motion_2026-12-14_lot9.json"))
	var resolved := 0
	var revised := 0
	for item in collection.assets:
		var texture := painter.classic_art(item.id) if item.art_id in ["g","chariot","magician"] else painter.saga_texture(item.id)
		var active: Dictionary = painter.motion.get_entry(str(item.id))
		check(texture != null and texture.resource_path=="res://"+str(item.path) and active.path==texture.resource_path, "Lot 9 native texture is the accepted active source: "+str(item.id))
		if texture != null:
			var box: Array = item.review_bbox_alpha_gt16
			check(painter.visible_bounds(texture).is_equal_approx(Rect2(box[0],box[1],box[2]-box[0],box[3]-box[1])), "Lot 9 selected texture carries its own reviewed bounds: "+str(item.id))
		check(item.pose!="select" and item.runtime_role=="fighter_pose" and not item.has("emitter_px"), "Non-firing combat pose cannot become portrait or inherited emitter: "+str(item.id))
		if item.has("replaces"):
			revised += 1
			check(active.replaces==item.replaces and not item.counts_as_named_pose_resolution and ResourceLoader.exists("res://"+str(item.replaces.path)), "Active registered revision keeps its declared historical resource: "+str(item.id))
		else:
			resolved += int(item.counts_as_named_pose_resolution)
	var portraits := 0
	for active in painter.motion.entries.values():
		if active.pose=="select": portraits += 1
	check(resolved==12 and revised==2 and portraits==5, "Lot 9 retains twelve missing poses and two revisions alongside the five current selection portraits")
	for identity in [4,19,6]:
		var fighter := Fighter.new(identity,400,1)
		var art_id: String = "kate_soiree" if identity==6 else str(fighter.profile.id)
		fighter.step(0,false,"special",1000)
		var duration := int(fighter.move_data().end)
		var expected_cost := fighter.shots_per_special
		var recovery_seen := false
		var recovery_correct := true
		for tick in duration:
			if identity != 6 and painter.pose_suffix(fighter,art_id)=="_recovery":
				recovery_seen = true
				recovery_correct = recovery_correct and draws_registered_pose(painter,canvas,fighter,art_id,"recovery") and canvas.flashes.is_empty()
			fighter.step(0,false,"",1000)
		if identity != 6:
			check(recovery_seen and recovery_correct, "Actual special consumes calibrated non-firing recovery: "+art_id)
		check(fighter.action=="" and fighter.ammo==fighter.profile.ammo-expected_cost, "New pose retains existing special duration and shot cost: "+art_id)
		var depleted: int = fighter.ammo
		fighter.step(0,false,"reload",1000)
		check(fighter.ammo==depleted and draws_registered_pose(painter,canvas,fighter,art_id,"reload"), "Actual reload selects new source with no early ammunition or scale change: "+art_id)
		for tick in int(fighter.profile.reload)-2: fighter.step(0,false,"",1000)
		check(fighter.ammo==depleted and draws_registered_pose(painter,canvas,fighter,art_id,"reload"), "New reload art persists through its penultimate timing tick: "+art_id)
		fighter.step(0,false,"",1000)
		check(fighter.action=="" and fighter.ammo==fighter.profile.ammo and painter.pose_suffix(fighter,art_id)=="", "Reload refills at the existing final tick and returns to neutral: "+art_id)
	for identity in [4,19,6,2]:
		var fighter := Fighter.new(identity,400,1)
		var art_id: String = "kate_soiree" if identity==6 else str(fighter.profile.id)
		fighter.step(0,true,"",1000)
		check(draws_registered_pose(painter,canvas,fighter,art_id,"crouch"), "Actual down input consumes new crouch at standing-equivalent scale: "+art_id)
		fighter.step(0,false,"",1000)
		check(not fighter.crouching and painter.pose_suffix(fighter,art_id)=="", "Releasing down restores the normal standing selection: "+art_id)
	for identity in [1,2]:
		var fighter := Fighter.new(identity,400,1)
		fighter.step(-1,true,"",1000)
		check(fighter.guarding and draws_registered_pose(painter,canvas,fighter,str(fighter.profile.id),"crouch_guard"), "Actual down-back consumes dedicated low guard: "+str(fighter.profile.id))
	var agent_g := Fighter.new(1,400,1)
	agent_g.step(-1,false,"",470)
	var attacker := Fighter.new(0,470,-1)
	attacker.begin("light")
	attacker.tick = int(attacker.move_data().start)
	check(not attacker.hit(agent_g) and agent_g.health==100 and agent_g.block_ticks>0 and draws_registered_pose(painter,canvas,agent_g,"g","block"), "Actual G blocked impact consumes new guard art without damage")
	for facing in [-1,1]:
		var magician := Fighter.new(3,400,facing)
		var seen := {}
		var native_geometry := true
		for tick in 24:
			magician.step(facing,false,"",1000.0 if facing==1 else 0.0)
			var pose := painter.pose_suffix(magician)
			seen[pose] = true
			if pose in ["_walk1","_walk2"]:
				native_geometry = native_geometry and draws_registered_pose(painter,canvas,magician,"magician",pose.trim_prefix("_"))
		check(seen.has("_walk1") and seen.has("_walk2") and native_geometry and magician.action=="", "Actual Magician movement paints both native frames in this facing: "+str(facing))

func lot10_runtime_visuals() -> void:
	var painter := Painter.new()
	painter.load_textures()
	var canvas := PaintRecorder.new()
	canvas.case_id = "hotd2"
	var collection = JSON.parse_string(FileAccess.get_file_as_string("res://data/assets/dossier_curien_motion_2026-12-14_lot10.json"))
	var corrections := 0
	var resolutions := 0
	for item in collection.assets:
		var texture := painter.saga_texture(str(item.id))
		var active: Dictionary = painter.motion.get_entry(str(item.id))
		check(texture != null and texture.resource_path=="res://"+str(item.path) and active.get("path")==texture.resource_path, "Lot 10 texture is selected ahead of its legacy fallback: "+str(item.id))
		var expected_role := "selection_illustration" if item.pose=="select" else "fighter_pose"
		check(item.runtime_role==expected_role and (active.has("emitter_px")== (item.pose=="contact")), "Selection portraits and non-firing poses never inherit a native muzzle: "+str(item.id))
		if item.change_kind=="legacy_fidelity_correction":
			corrections += 1
			var legacy_path := "res://"+str(item.legacy_replacement.path)
			check(not item.counts_as_named_pose_resolution and ResourceLoader.exists(legacy_path) and FileAccess.get_sha256(legacy_path)==item.legacy_replacement.sha256, "Legacy correction preserves the original imported resource and exact PNG bytes: "+str(item.id))
		elif item.change_kind=="missing_named_pose":
			resolutions += int(item.counts_as_named_pose_resolution)
		if item.pose in ["walk1","walk2"] and texture != null:
			var native_bounds := native_alpha_bounds(texture.resource_path,16)
			check(native_bounds.has_area() and painter.visible_bounds(texture).is_equal_approx(native_bounds), "Generic bounds follow the actually selected James/Gary walk pixels: "+str(item.id))
	check(corrections==14 and resolutions==4 and collection.assets.size()==18, "Lot 10 adds four missing guards and fourteen separate legacy corrections including two portraits")
	for identity in [4,19]:
		var fighter := Fighter.new(identity,400,1)
		var art_id: String = fighter.profile.id
		canvas.phase = "select"
		canvas.preview = identity
		canvas.clear()
		painter.illustration(canvas)
		check(canvas.drawings.size()==1 and canvas.drawings[0].texture.resource_path.ends_with("motion_2026-12-14_lot10/"+art_id+"_select.png"), "Actual character selection consumes the corrected HOTD2 portrait: "+art_id)
		canvas.phase = "fight"
		canvas.clear()
		painter.draw_fighter(canvas,fighter,0)
		check(canvas.drawings.size()==1 and canvas.drawings[0].texture.resource_path.ends_with("motion_2026-12-14_lot10/"+art_id+"_guard.png") and canvas.flashes.is_empty(), "Entering combat uses the corrected guard instead of selection art, with no firing effect: "+art_id)
		for facing in [-1,1]:
			var other_x := 1000.0 if facing==1 else 0.0
			for direction in [facing,-facing]:
				var walker := Fighter.new(identity,400,facing)
				var seen := {}
				var native_geometry := true
				for tick in 24:
					walker.step(direction,false,"",other_x)
					var pose := painter.pose_suffix(walker)
					seen[pose] = true
					if pose in ["_walk1","_walk2"]:
						native_geometry = native_geometry and draws_registered_pose(painter,canvas,walker,art_id,pose.trim_prefix("_"))
				check(seen.has("_walk1") and seen.has("_walk2") and native_geometry and walker.guarding==(direction==-facing), "Forward/backward walking keeps both corrected poses and planted pivots: "+art_id+" "+str(facing)+" "+str(direction))
			fighter = Fighter.new(identity,400,facing)
			fighter.step(-facing,true,"",other_x)
			check(fighter.guarding and fighter.crouching and not fighter.moving and draws_registered_pose(painter,canvas,fighter,art_id,"crouch_guard"), "Actual down-back command paints the dedicated low guard at anatomical scale: "+art_id+" "+str(facing))
			fighter.step(0,false,"",other_x)
			check(not fighter.guarding and not fighter.crouching and painter.pose_suffix(fighter)=="", "Releasing the low guard returns to neutral: "+art_id+" "+str(facing))
			fighter = Fighter.new(identity,400,facing)
			fighter.step(-facing,false,"",other_x)
			var attacker := Fighter.new(0,400+facing*70,-facing)
			attacker.step(0,false,"light",fighter.x)
			while attacker.tick < int(attacker.move_data().start): attacker.step(0,false,"",fighter.x)
			check(attacker.can_strike(fighter) and not attacker.hit(fighter) and fighter.health==100 and fighter.ammo==6 and fighter.block_ticks==8 and draws_registered_pose(painter,canvas,fighter,art_id,"block"), "Actual blocked hit consumes the new standing guard without damage or ammunition cost: "+art_id+" "+str(facing))
			fighter = Fighter.new(identity,400,facing)
			attacker.connected = false
			check(attacker.can_strike(fighter) and attacker.hit(fighter) and fighter.health==93 and draws_registered_pose(painter,canvas,fighter,art_id,"recoil"), "Unblocked impact paints the corrected recoil and retains the seven-point light hit: "+art_id+" "+str(facing))

func lot10_native_gunfire() -> void:
	var painter := Painter.new()
	painter.load_textures()
	# A non-identity arena transform catches flashes transformed twice, while
	# both player sides exercise the renderer's different breathing offsets.
	painter.origin_transform = Transform2D(0.13,Vector2(32,-19))
	var canvas := PaintRecorder.new()
	canvas.case_id = "hotd2"
	for expectation in [
		{"identity":4,"flash_ticks":[10,11,12,15,16,17],"hit_ticks":[10,15],"ammo":4,"health":86,"retreat":0.0},
		{"identity":19,"flash_ticks":[15,16,17],"hit_ticks":[15],"ammo":5,"health":89,"retreat":40.0}
	]:
		for facing in [-1,1]:
			for side in [0,1]:
				var fighter := Fighter.new(expectation.identity,400,facing)
				var target := Fighter.new(0,400+facing*250,-facing)
				var art_id: String = fighter.profile.id
				var contact: Dictionary = painter.motion.get_entry(art_id+"_contact")
				check(contact.has("emitter_px"), "Corrected contact supplies its measured pistol muzzle: "+art_id)
				if not contact.has("emitter_px"): continue
				fighter.step(0,false,"special",target.x)
				var seen := {}
				var flash_ticks := []
				var hit_ticks := []
				var native_emission := true
				var authored_paths := true
				var no_stale_effect := true
				for frame in 38:
					var pose := painter.pose_suffix(fighter)
					seen[pose] = true
					canvas.clear()
					painter.draw_fighter(canvas,fighter,side)
					var displayed: String = "_guard" if pose.is_empty() else pose
					var active: Dictionary = painter.motion.get_entry(art_id+displayed)
					authored_paths = authored_paths and canvas.drawings.size()==1 and canvas.drawings[0].texture.resource_path==active.get("path")
					if pose=="_contact" and canvas.drawings.size()==1:
						var drawing: Dictionary = canvas.drawings[0]
						var muzzle: Vector2 = Vector2(contact.emitter_px[0],contact.emitter_px[1])/drawing.texture.get_size()
						var drawn_position: Vector2 = drawing.transform*(drawing.rect.position+muzzle*drawing.rect.size)
						var recorded: Dictionary = painter.rendered_pose_emitters.get(side,{})
						native_emission = native_emission and recorded.get("pose")=="_contact" and (painter.origin_transform*recorded.get("position",Vector2.INF)).is_equal_approx(drawn_position)
						native_emission = native_emission and canvas.flashes.size()==1 and (painter.origin_transform*canvas.flashes[0]).is_equal_approx(drawn_position)
					else:
						no_stale_effect = no_stale_effect and canvas.flashes.is_empty() and not painter.rendered_pose_emitters.has(side)
					if not canvas.flashes.is_empty(): flash_ticks.append(fighter.tick)
					if fighter.can_strike(target) and fighter.hit(target): hit_ticks.append(fighter.tick)
					fighter.step(0,false,"",target.x)
				var label := art_id+" facing="+str(facing)+" side="+str(side)
				check(seen.has("_windup") and seen.has("_contact") and seen.has("_recovery") and authored_paths, "Actual special selects corrected attack frames and the retained lot 9 recovery: "+label)
				check(native_emission and flash_ticks==expectation.flash_ticks and no_stale_effect, "Every actual pistol flash follows the drawn native muzzle in the transformed arena: "+label)
				check(hit_ticks==expectation.hit_ticks and target.health==expectation.health and fighter.ammo==expectation.ammo, "Corrected artwork preserves real hit windows, damage and ammunition: "+label)
				check(fighter.action=="" and fighter.tick==38 and is_equal_approx(fighter.x,400-facing*expectation.retreat), "Corrected artwork preserves the 38-tick action and Gary's forty-unit retreat: "+label)

func lot11_runtime_visuals() -> void:
	var painter := Painter.new()
	painter.load_textures()
	var canvas := PaintRecorder.new()
	var collection = JSON.parse_string(FileAccess.get_file_as_string("res://data/assets/dossier_curien_motion_2026-12-14_lot11.json"))
	var corrections := 0
	var resolutions := 0
	var portraits := 0
	for item in collection.assets:
		var texture := painter.saga_texture(str(item.id))
		var active: Dictionary = painter.motion.get_entry(str(item.id))
		check(texture != null and texture.resource_path=="res://"+str(item.path) and active.get("path")==texture.resource_path, "Lot 11 selects the native Lisa/Isaac drawing: "+str(item.id))
		var selection: bool = item.pose=="select"
		portraits += int(selection)
		check(item.runtime_role==("selection_illustration" if selection else "fighter_pose") and active.has("emitter_px")==(item.pose=="contact"), "Portrait/combat roles and measured firing emitters remain distinct: "+str(item.id))
		if item.change_kind=="legacy_fidelity_correction":
			corrections += 1
			var legacy_path := "res://"+str(item.legacy_replacement.path)
			check(not item.counts_as_named_pose_resolution and ResourceLoader.exists(legacy_path) and FileAccess.get_sha256(legacy_path)==item.legacy_replacement.sha256, "Legacy Lisa/Isaac source remains imported with exact preserved bytes: "+str(item.id))
		elif item.change_kind=="missing_named_pose":
			resolutions += int(item.counts_as_named_pose_resolution)
		if item.pose in ["walk1","walk2"] and texture != null:
			var measured := native_alpha_bounds(texture.resource_path,16)
			check(measured.has_area() and painter.visible_bounds(texture).is_equal_approx(measured), "Generic bounds follow the actually selected Lisa/Isaac walk: "+str(item.id))
	check(corrections==12 and resolutions==9 and portraits==2 and collection.assets.size()==21, "Lot 11 separates nine missing poses, ten combat corrections and two portrait corrections")
	check(painter.motion.entries.size()==111 and not painter.motion.has_pose("rogan","block") and not painter.motion.has_pose("rogan","crouch_guard") and not painter.motion.has_pose("rogan","jump_fall") and not painter.motion.has_pose("g","jump_rise") and not painter.motion.has_pose("g","jump_fall"), "All 111 active visuals load while the five deferred Rogan/G proposals remain absent")
	for identity in [5,8]:
		var fighter := Fighter.new(identity,400,1)
		var art_id: String = fighter.profile.id
		canvas.case_id = fighter.profile.home
		canvas.phase = "select"
		canvas.preview = identity
		canvas.clear()
		painter.illustration(canvas)
		check(canvas.drawings.size()==1 and canvas.drawings[0].texture.resource_path.ends_with("motion_2026-12-14_lot11/"+art_id+"_select.png"), "Actual character selection paints the corrected portrait: "+art_id)
		canvas.phase = "fight"
		canvas.clear()
		painter.draw_fighter(canvas,fighter,0)
		check(canvas.drawings.size()==1 and canvas.drawings[0].texture.resource_path.ends_with("motion_2026-12-14_lot11/"+art_id+"_guard.png") and canvas.flashes.is_empty() and canvas.lines.is_empty(), "Entering combat selects the coherent guard without a firing effect: "+art_id)
		for facing in [-1,1]:
			var other_x := 1000.0 if facing==1 else 0.0
			for direction in [facing,-facing]:
				var walker := Fighter.new(identity,400,facing)
				var seen := {}
				var geometry := true
				for tick in 24:
					walker.step(direction,false,"",other_x)
					var pose := painter.pose_suffix(walker)
					seen[pose] = true
					if pose in ["_walk1","_walk2"]:
						geometry = geometry and draws_registered_pose(painter,canvas,walker,art_id,pose.trim_prefix("_")) and canvas.lines.is_empty() and canvas.flashes.is_empty()
				check(seen.has("_walk1") and seen.has("_walk2") and geometry and walker.guarding==(direction==-facing), "Forward/backward walking consumes both poses at native scale and planted pivots: "+art_id+" "+str(facing)+" "+str(direction))
			if identity==5:
				fighter = Fighter.new(identity,400,facing)
				fighter.step(0,true,"",other_x)
				check(fighter.crouching and not fighter.guarding and draws_registered_pose(painter,canvas,fighter,art_id,"crouch"), "Lisa down input paints the dedicated crouch without applying generic squat shrink: "+str(facing))
				fighter.step(-facing,true,"",other_x)
				check(fighter.guarding and fighter.crouching and not fighter.moving and draws_registered_pose(painter,canvas,fighter,art_id,"crouch_guard"), "Lisa down-back paints the distinct low guard at anatomical scale: "+str(facing))
				fighter.step(0,false,"",other_x)
				check(not fighter.guarding and not fighter.crouching and painter.pose_suffix(fighter)=="", "Releasing Lisa low input restores the coherent neutral pose: "+str(facing))
				fighter.step(-facing,false,"",other_x)
				var blocker_attacker := Fighter.new(0,fighter.x+facing*70,-facing)
				blocker_attacker.step(0,false,"light",fighter.x)
				while blocker_attacker.tick < int(blocker_attacker.move_data().start): blocker_attacker.step(0,false,"",fighter.x)
				check(blocker_attacker.can_strike(fighter) and not blocker_attacker.hit(fighter) and fighter.health==100 and fighter.ammo==6 and fighter.block_ticks==8 and draws_registered_pose(painter,canvas,fighter,art_id,"block"), "Actual Lisa blocked impact consumes standing guard with no damage or ammunition cost: "+str(facing))
			fighter = Fighter.new(identity,400,facing)
			var attacker := Fighter.new(0,400+facing*70,-facing)
			attacker.step(0,false,"light",fighter.x)
			while attacker.tick < int(attacker.move_data().start): attacker.step(0,false,"",fighter.x)
			check(attacker.can_strike(fighter) and attacker.hit(fighter) and fighter.health==93 and draws_registered_pose(painter,canvas,fighter,art_id,"recoil"), "Unblocked impact consumes the calibrated recoil and preserves light-hit damage: "+art_id+" "+str(facing))

func lot11_reload_timing() -> void:
	var painter := Painter.new()
	painter.load_textures()
	var canvas := PaintRecorder.new()
	for identity in [5,8]:
		for facing in [-1,1]:
			var fighter := Fighter.new(identity,400,facing)
			var art_id: String = fighter.profile.id
			canvas.case_id = fighter.profile.home
			var other_x := 1000.0 if facing==1 else 0.0
			# Spend two rounds through real commands so Lisa's shell reload and
			# Isaac's complete refill have different observable outcomes.
			var recovery_seen := false
			var recovery_geometry := true
			for attack in 2:
				fighter.step(0,false,"special",other_x)
				for tick in int(fighter.profile.move.end):
					if painter.pose_suffix(fighter)=="_recovery":
						recovery_seen = true
						recovery_geometry = recovery_geometry and draws_registered_pose(painter,canvas,fighter,art_id,"recovery") and canvas.lines.is_empty() and canvas.flashes.is_empty()
					fighter.step(0,false,"",other_x)
			check(recovery_seen and recovery_geometry and fighter.action=="" and fighter.ammo==4, "Real specials consume two rounds and select a nonfiring calibrated recovery: "+art_id+" "+str(facing))
			fighter.step(0,false,"reload",other_x)
			check(fighter.ammo==4 and draws_registered_pose(painter,canvas,fighter,art_id,"reload"), "Reload command paints the native source before ammunition changes: "+art_id+" "+str(facing))
			for tick in int(fighter.profile.reload)-2: fighter.step(0,false,"",other_x)
			check(fighter.ammo==4 and draws_registered_pose(painter,canvas,fighter,art_id,"reload"), "Reload retains native geometry and the depleted count through its penultimate tick: "+art_id+" "+str(facing))
			fighter.step(0,false,"",other_x)
			var expected_ammo := 5 if identity==5 else 6
			var expected_duration := 18 if identity==5 else 34
			check(fighter.ammo==expected_ammo and fighter.tick==expected_duration and fighter.action=="" and painter.pose_suffix(fighter)=="", "Lisa inserts one shell at tick 18 while Isaac refills at tick 34: "+art_id+" "+str(facing))
			if identity==5:
				fighter.step(0,false,"reload",other_x)
				for tick in 17: fighter.step(0,false,"",other_x)
				check(fighter.ammo==6 and fighter.action=="", "Lisa's second real reload inserts the remaining shell: "+str(facing))

func lot11_native_firearms() -> void:
	var painter := Painter.new()
	painter.load_textures()
	painter.origin_transform = Transform2D(0.13,Vector2(32,-19))
	var canvas := PaintRecorder.new()
	for expectation in [
		{"identity":5,"effect_ticks":[13,14,15],"hit_ticks":[13],"health":81,"push":17.0,"lines":5,"flashes":0},
		{"identity":8,"effect_ticks":[16,17,18],"hit_ticks":[16],"health":86,"push":65.0,"lines":1,"flashes":1}
	]:
		for facing in [-1,1]:
			for side in [0,1]:
				var fighter := Fighter.new(expectation.identity,400,facing)
				var target := Fighter.new(0,400+facing*250,-facing)
				var target_start := target.x
				var art_id: String = fighter.profile.id
				canvas.case_id = fighter.profile.home
				var contact: Dictionary = painter.motion.get_entry(art_id+"_contact")
				check(contact.has("emitter_px"), "Contact supplies its measured native firearm bore: "+art_id)
				if not contact.has("emitter_px"): continue
				fighter.step(0,false,"special",target.x)
				var seen := {}
				var effect_ticks := []
				var hit_ticks := []
				var native_emission := true
				var authored_paths := true
				var no_stale_effect := true
				for frame in 42:
					var pose := painter.pose_suffix(fighter)
					seen[pose] = true
					canvas.clear()
					painter.draw_fighter(canvas,fighter,side)
					var displayed: String = "_guard" if pose.is_empty() else pose
					var active: Dictionary = painter.motion.get_entry(art_id+displayed)
					authored_paths = authored_paths and canvas.drawings.size()==1 and canvas.drawings[0].texture.resource_path==active.get("path")
					if pose=="_contact" and canvas.drawings.size()==1:
						var drawing: Dictionary = canvas.drawings[0]
						var muzzle: Vector2 = Vector2(contact.emitter_px[0],contact.emitter_px[1])/drawing.texture.get_size()
						var drawn_position: Vector2 = drawing.transform*(drawing.rect.position+muzzle*drawing.rect.size)
						var recorded: Dictionary = painter.rendered_pose_emitters.get(side,{})
						native_emission = native_emission and recorded.get("pose")=="_contact" and (painter.origin_transform*recorded.get("position",Vector2.INF)).is_equal_approx(drawn_position)
						native_emission = native_emission and canvas.lines.size()==expectation.lines and canvas.flashes.size()==expectation.flashes
						for line in canvas.lines:
							native_emission = native_emission and (line.transform*line.from).is_equal_approx(drawn_position)
						for flash in canvas.flashes:
							native_emission = native_emission and (painter.origin_transform*flash).is_equal_approx(drawn_position)
					else:
						no_stale_effect = no_stale_effect and canvas.lines.is_empty() and canvas.flashes.is_empty() and not painter.rendered_pose_emitters.has(side)
					if not canvas.lines.is_empty(): effect_ticks.append(fighter.tick)
					if fighter.can_strike(target) and fighter.hit(target): hit_ticks.append(fighter.tick)
					fighter.step(0,false,"",target.x)
				var label := art_id+" facing="+str(facing)+" side="+str(side)
				check(seen.has("_windup") and seen.has("_contact") and seen.has("_recovery") and authored_paths, "Actual special consumes all coherent Lisa/Isaac attack phases: "+label)
				check(native_emission and effect_ticks==expectation.effect_ticks and no_stale_effect, "Spread traces or handgun flash originate at the drawn muzzle under arena/player transforms: "+label)
				check(hit_ticks==expectation.hit_ticks and target.health==expectation.health and fighter.ammo==5 and is_equal_approx(target.x,target_start+facing*expectation.push), "Artwork preserves impact ticks, damage, shot cost and character-specific knockback: "+label)
				check(fighter.action=="" and fighter.tick==42 and is_equal_approx(fighter.x,400), "Both specials retain their existing 42-tick duration and stationary firing position: "+label)

func press(arena, keycode: int) -> void:
	var event := InputEventKey.new()
	event.pressed = true
	event.keycode = keycode
	arena._input(event)

func rikiya_match_end_states() -> void:
	var arena := Arena.new()
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.mode = 2
	arena.stage = 0
	arena.case_id = ""
	arena.edition_id = ""
	arena.phase = "fight"
	arena.clock_ticks = 3600
	arena.wins = [0,0]
	arena.fighters = [Fighter.new(16,400,1),Fighter.new(16,470,-1)]
	arena.panel.hide()
	press(arena,KEY_O)
	arena._physics_process(1.0/60.0)
	var winner = arena.fighters[0]
	check(winner.taunt_ticks==60 and arena.visuals.pose_suffix(winner)=="_taunt", "Rikiya O key selects the new cosmetic taunt through arena input")
	check(winner.action=="" and winner.health==100 and arena.fighters[1].health==100, "Taunt art adds no attack, damage or new action")
	for tick in 60: arena._physics_process(1.0/60.0)
	check(winner.taunt_ticks==0 and arena.visuals.pose_suffix(winner)=="", "Rikiya taunt expires to existing guard after sixty ticks")
	press(arena,KEY_O)
	arena._physics_process(1.0/60.0)
	press(arena,KEY_J)
	arena._physics_process(1.0/60.0)
	check(winner.taunt_ticks==0 and winner.action=="light" and arena.visuals.pose_suffix(winner)!="_taunt", "Real attack input cancels Rikiya's taunt without delay")
	# A real light hit produces the round/match transitions; no fake winner
	# dictionary substitutes for the arena's KO and finisher input handling.
	arena.fighters = [Fighter.new(16,400,1),Fighter.new(16,470,-1)]
	arena.fighters[1].health = 1
	press(arena,KEY_J)
	for tick in 20:
		arena._physics_process(1.0/60.0)
		if arena.phase != "fight": break
	winner = arena.fighters[0]
	check(arena.phase=="round" and arena.winner==0 and arena.wins[0]==1 and arena.fighters[1].health==0, "Actual Rikiya hit wins an ordinary round")
	check(arena.visuals.pose_suffix(winner,"rikiya",arena,0)=="_victory", "Ordinary round winner displays dedicated victory over frozen attack")
	check(arena.visuals.pose_suffix(arena.fighters[1],"rikiya",arena,1)!="_victory", "Same-character defeated fighter cannot inherit winner art")
	arena.phase = "fight"
	arena.clock_ticks = 3600
	arena.action_queue = ["",""]
	arena.fighters = [Fighter.new(16,400,1),Fighter.new(16,470,-1)]
	arena.fighters[1].health = 1
	arena.panel.hide()
	press(arena,KEY_J)
	for tick in 20:
		arena._physics_process(1.0/60.0)
		if arena.phase != "fight": break
	winner = arena.fighters[0]
	check(arena.phase=="finish" and arena.wins[0]==2 and arena.finish_ticks==150, "Second real KO opens the existing finisher opportunity")
	check(arena.visuals.pose_suffix(winner,"rikiya",arena,0)=="_victory", "Victory remains visible during the finisher opportunity")
	press(arena,KEY_ESCAPE)
	check(arena.phase=="pause" and arena.resume_phase=="finish" and arena.visuals.pose_suffix(winner,"rikiya",arena,0)=="_victory", "Pausing the actual finisher opportunity preserves winner celebration")
	press(arena,KEY_ESCAPE)
	press(arena,KEY_Y)
	check(arena.phase=="finish", "Defeated side's finisher key cannot trigger Rikiya's finish")
	press(arena,KEY_I)
	check(arena.phase=="cinematic" and arena.finish_ticks==72, "Winner's actual I key starts the existing finisher cinematic")
	check(arena.visuals.pose_suffix(winner,"rikiya",arena,0)=="_finish", "Finisher cinematic consumes the new open-palm contact drawing")
	check(arena.visuals.pose_suffix(arena.fighters[1],"rikiya",arena,1)!="_finish", "Defeated same-character fighter does not inherit finisher art")
	check(not Painter.action_effects_active(arena), "Frozen winning attack cannot leak ordinary combat effects into finisher")
	var finisher: Dictionary = arena.visuals.motion.get_entry("rikiya_finish")
	check(not finisher.has("emitter_px") and finisher.anchors_px.has("striking_palm"), "Target-centered palm cinematic retains a review anchor without unused projectile emitter")
	for tick in 71: arena._physics_process(1.0/60.0)
	check(arena.phase=="cinematic" and arena.finish_ticks==1 and arena.visuals.pose_suffix(winner,"rikiya",arena,0)=="_finish", "Finisher pose lasts through the final cinematic tick")
	arena._physics_process(1.0/60.0)
	check(arena.phase=="result" and arena.visuals.pose_suffix(winner,"rikiya",arena,0)=="_victory", "Completed finisher transitions back to victory on results")
	check(not Painter.action_effects_active(arena), "Result celebration does not restore stale combat effects")
	arena.audio_player.stop()
	arena.queue_free()
	# Match sheets defer their old controls' deletion; let the real scene tree
	# complete that cleanup before closing this headless integration test.
	await process_frame
	# Audio playback references drain on the mixer thread after the player stops.
	# Let that thread release the three hit voices before engine shutdown.
	await create_timer(0.1).timeout

func run() -> void:
	manifest_validation()
	registered_revisions()
	cosmetic_timing()
	pose_selection_and_scale()
	rikiya_runtime_poses()
	lot7_runtime_poses()
	lot8_runtime_visuals()
	motion_bounds_registration()
	lot9_runtime_poses()
	lot10_runtime_visuals()
	lot10_native_gunfire()
	lot11_runtime_visuals()
	lot11_reload_timing()
	lot11_native_firearms()
	await rikiya_match_end_states()
	print("SAGA MOTION: %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
