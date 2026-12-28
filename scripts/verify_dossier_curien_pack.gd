extends SceneTree
## Verify resources in the mounted standalone PCK, without the source checkout,
## editor imports, a rendered UI, or direct reads of remapped PNG source bytes.
##
## Godot 4.7:
## godot --headless --main-pack GAME.pck --script /absolute/this.gd
## Optional report: -- --report /absolute/report.json --label final-build

const MANIFEST_PATH := "res://data/assets/dossier_curien_expansion.json"
const MOTION_MANIFEST_PATHS := [
	"res://data/assets/dossier_curien_motion.json",
	"res://data/assets/dossier_curien_motion_2026-11-20_lot6.json",
	"res://data/assets/dossier_curien_motion_2026-12-14_lot7.json",
	"res://data/assets/dossier_curien_motion_2026-12-14_lot8.json",
	"res://data/assets/dossier_curien_motion_2026-12-14_lot9.json",
	"res://data/assets/dossier_curien_motion_2026-12-14_lot10.json",
	"res://data/assets/dossier_curien_motion_2026-12-14_lot11.json"
]
const ART_ROOT := "res://assets/dossier_curien/expansion/"
const GALLERY_COLLECTIONS := [
	{"manifest":"res://data/assets/dossier_curien_gallery_2026-11-20.json", "art_root":"res://assets/dossier_curien/gallery_2026-11-20/"},
	{"manifest":"res://data/assets/dossier_curien_gallery_2026-11-20_lot2.json", "art_root":"res://assets/dossier_curien/gallery_2026-11-20_lot2/"},
	{"manifest":"res://data/assets/dossier_curien_gallery_2026-11-20_lot3.json", "art_root":"res://assets/dossier_curien/gallery_2026-11-20_lot3/"},
	{"manifest":"res://data/assets/dossier_curien_gallery_2026-11-20_lot4.json", "art_root":"res://assets/dossier_curien/gallery_2026-11-20_lot4/"},
	{"manifest":"res://data/assets/dossier_curien_gallery_2026-11-20_lot5.json", "art_root":"res://assets/dossier_curien/gallery_2026-11-20_lot5/"},
	{"manifest":"res://data/assets/dossier_curien_gallery_2026-11-20_lot6.json", "art_root":"res://assets/dossier_curien/gallery_2026-11-20_lot6/"},
	{"manifest":"res://data/assets/dossier_curien_support_2026-12-14_lot7.json", "art_root":"res://assets/dossier_curien/support_2026-12-14_lot7/"}
]
const SCRIPT_ROOT := "res://src/dossier_curien/"
const REQUIRED_SCRIPTS := [
	"arena.gd", "combatant.gd", "presentation.gd", "saga.gd", "saga_bestiary.gd",
	"saga_archives.gd", "saga_costumes.gd", "saga_lab.gd", "saga_rush.gd", "saga_stage.gd", "saga_motion.gd", "saga_hud.gd"
]
const HIDDEN_CATEGORIES := ["fighter_pose", "animation_pose"]

var checks := 0
var failures: Array[String] = []
var texture_results: Array[Dictionary] = []
var script_results: Array[Dictionary] = []
var counters: Dictionary = {}
var linda_results: Dictionary = {}
var report_path := ""
var build_label := "mounted-pack"
var expected_engine_minor := 7
var compatibility_engine := false
var motion_results: Array[Dictionary] = []
var motion_source_results: Array[Dictionary] = []
var motion_revision_results: Array[Dictionary] = []


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, label: String) -> bool:
	checks += 1
	if not condition:
		failures.append(label)
		printerr("PACK CHECK FAILED: " + label)
	return condition


func _read_object(path: String) -> Dictionary:
	if not _check(FileAccess.file_exists(path), "Pack contains JSON " + path):
		return {}
	var parser := JSON.new()
	if not _check(parser.parse(FileAccess.get_file_as_string(path)) == OK, "Pack JSON parses: " + path):
		return {}
	if not _check(parser.data is Dictionary, "Pack JSON is an object: " + path):
		return {}
	return parser.data


func _numeric_array(value: Variant, length: int) -> bool:
	if not value is Array or value.size() != length:
		return false
	for number: Variant in value:
		if typeof(number) not in [TYPE_INT, TYPE_FLOAT] or not is_finite(float(number)):
			return false
	return true


func _resource_path(value: String) -> String:
	return value if value.begins_with("res://") else "res://" + value


func _load_scripts() -> Dictionary:
	var result: Dictionary = {}
	for filename: String in REQUIRED_SCRIPTS:
		var path := SCRIPT_ROOT + filename
		if not _check(FileAccess.file_exists(path), "Pack contains script source " + filename):
			continue
		if not _check(ResourceLoader.exists(path, "GDScript"), "Script is a resource: " + filename):
			continue
		var script: Resource = ResourceLoader.load(path, "GDScript")
		if not _check(script is GDScript and script.can_instantiate(), "Script loads and parses: " + filename):
			continue
		result[filename] = script
		script_results.append({"path": path, "sha256": FileAccess.get_sha256(path)})
	return result


func _manifest_textures(entries: Array, summary: Dictionary, art_root := ART_ROOT) -> Dictionary:
	var by_id: Dictionary = {}
	var paths: Dictionary = {}
	var expected_gallery: Dictionary = {}
	var declared_bytes := 0
	var previously_loaded := texture_results.size()
	for value: Variant in entries:
		if not _check(value is Dictionary, "Expansion manifest entry is an object"):
			continue
		var entry: Dictionary = value
		var identity := str(entry.get("id", ""))
		var path := _resource_path(str(entry.get("path", "")))
		if not _check(not identity.is_empty() and not by_id.has(identity), "Unique nonempty identity: " + identity):
			continue
		by_id[identity] = entry
		if not _check(path.begins_with(art_root) and path.ends_with(".png") and not ".." in path.split("/") and not path.contains("\\"), "Safe collection resource path: " + identity):
			continue
		_check(not paths.has(path), "One manifest entry per texture: " + path)
		paths[path] = true
		if entry.get("gallery", true) != false and str(entry.get("category", "")) not in HIDDEN_CATEGORIES:
			expected_gallery[identity] = path
		declared_bytes += int(entry.get("bytes", 0))
		var dimensions: Variant = entry.get("dimensions", [])
		if not _check(_numeric_array(dimensions, 2) and dimensions[0] > 0 and dimensions[1] > 0, "Native dimensions declared: " + identity):
			continue
		var expected := Vector2(float(dimensions[0]), float(dimensions[1]))
		# Exported PNG paths can exist only through .import -> .ctex remapping.
		# ResourceLoader is the production loading path; FileAccess PNG reads are
		# intentionally absent from this verifier.
		if not _check(ResourceLoader.exists(path, "Texture2D"), "Pack texture resource exists: " + identity):
			continue
		var texture: Resource = ResourceLoader.load(path, "Texture2D")
		if not _check(texture is Texture2D, "Pack texture loads as Texture2D: " + identity):
			continue
		var actual: Vector2 = texture.get_size()
		_check(actual.is_equal_approx(expected), "Pack texture retains native dimensions: " + identity)
		texture_results.append({"id": identity, "path": path, "expected_dimensions": dimensions, "loaded_dimensions": [actual.x, actual.y], "matches": actual.is_equal_approx(expected)})
	_check(int(summary.get("assets", -1)) == entries.size(), "Summary asset count equals manifest rows")
	_check(int(summary.get("gallery_entries", -1)) == expected_gallery.size(), "Summary gallery count equals visible subject rows")
	if summary.has("bytes"):
		_check(int(summary.bytes) == declared_bytes, "Summary source byte count equals its manifest receipts")
	_check(texture_results.size() - previously_loaded == entries.size(), "Every manifest image loaded from the actual pack")
	counters["manifest_assets"] = int(counters.get("manifest_assets", 0)) + entries.size()
	counters["loaded_textures"] = texture_results.size()
	counters["expected_gallery_entries"] = int(counters.get("expected_gallery_entries", 0)) + expected_gallery.size()
	counters["hidden_pose_entries"] = int(counters.get("hidden_pose_entries", 0)) + entries.size() - expected_gallery.size()
	counters["declared_source_bytes"] = int(counters.get("declared_source_bytes", 0)) + declared_bytes
	return {"by_id": by_id, "expected_gallery": expected_gallery}


func _game_contract(scripts: Dictionary) -> int:
	if not scripts.has("combatant.gd") or not scripts.has("saga.gd"):
		return -1
	var fighter_constants: Dictionary = scripts["combatant.gd"].get_script_constant_map()
	var saga_constants: Dictionary = scripts["saga.gd"].get_script_constant_map()
	var profiles: Array = fighter_constants.get("PROFILES", [])
	var manor_routes: Array = fighter_constants.get("STORY", [])
	var cases: Dictionary = saga_constants.get("CASES", {})
	var alternate: Dictionary = saga_constants.get("ALTERNATE_STORIES", {})
	var stages: Array = saga_constants.get("STAGES", [])
	var story_count := manor_routes.size() + cases.size() - (1 if cases.has("curien") else 0) + alternate.size()
	_check(profiles.size() == 24, "Mounted code contains the 24 combat profiles")
	_check(cases.has("curien") and manor_routes.size() == 4, "The manor Chronicle has four routes and is counted once")
	_check(story_count == 26, "Mounted code has 26 routes: manor + other Chronicles + alternates")
	_check(stages.size() == 34, "Mounted code contains 34 arenas")
	for prefix in ["zr_train", "creeping_flesh", "tower_canal", "strength_colosseum", "fool_enclosure", "sun_bio", "hangedman_roof", "hermit_dome", "prelude_square", "overkill_hospital", "zr_chemical_plant", "ams_underground", "scarlet_annex", "overkill_papa", "zr_sewage", "ams_post"]:
		for plane in ["back", "mid", "front"]:
			var path := "res://assets/dossier_curien/saga/%s_%s.png" % [prefix, plane]
			_check(ResourceLoader.exists(path, "Texture2D") and ResourceLoader.load(path, "Texture2D") is Texture2D, "Mounted arena plane loads: " + path)
	counters.merge({"fighters": profiles.size(), "chronicles": cases.size(), "manor_routes": manor_routes.size(), "alternate_stories": alternate.size(), "story_routes": story_count, "stages": stages.size()})
	var linda_id := -1
	for index: int in profiles.size():
		if str(profiles[index].get("id", "")) == "linda":
			linda_id = index
	_check(linda_id == 23, "Linda is the appended combat profile at index 23")
	if linda_id >= 0:
		_check(int(profiles[linda_id].get("ammo", 0)) == 8, "Linda's packed profile retains eight rounds")
		_check(alternate.has(linda_id) and alternate[linda_id].size() == 4, "Linda's packed story has four narrative beats")
	return linda_id


func _gallery(scripts: Dictionary, expected: Dictionary, linda_id: int) -> void:
	if not scripts.has("saga_bestiary.gd"):
		return
	var gallery: RefCounted = scripts["saga_bestiary.gd"].new()
	if not _check(gallery.load_manifest(), "Packed bestiary loads its manifest"):
		return
	var loaded: Array = gallery.get("assets")
	_check(loaded.size() == expected.size(), "Packed bestiary does not silently drop any subject")
	var seen: Dictionary = {}
	for entry: Dictionary in loaded:
		var identity := str(entry.get("id", ""))
		_check(expected.has(identity) and not seen.has(identity), "Packed gallery subject matches manifest: " + identity)
		seen[identity] = true
		if expected.has(identity):
			_check(str(entry.get("path", "")) == str(expected[identity]), "Packed gallery uses the declared texture: " + identity)
		if identity == "linda_rotta":
			_check(gallery.fighter_id(entry) == linda_id, "Linda's packed gallery card resolves to the combat profile")
		else:
			_check(gallery.fighter_id(entry) < 0, "Illustration is not exposed as a new playable fighter: " + identity)
	for identity: String in expected:
		_check(seen.has(identity), "Expected subject is visible in the packed gallery: " + identity)
	counters["loaded_gallery_entries"] = loaded.size()


func _linda(scripts: Dictionary, by_id: Dictionary, linda_id: int) -> void:
	if not scripts.has("presentation.gd") or linda_id < 0:
		return
	if not _check(by_id.has("linda_rotta") and by_id.has("linda_contact"), "Pack declares Linda guard and contact artwork"):
		return
	var painter: RefCounted = scripts["presentation.gd"].new()
	painter.load_textures()
	var profiles: Variant = painter.get("pose_profiles")
	var emitters: Variant = painter.get("pose_emitters")
	if not _check(profiles is Dictionary and emitters is Dictionary, "Packed presentation exposes pose pivots and emitters"):
		return
	var guard: Variant = painter.guard_art(linda_id)
	var contact: Variant = painter.saga_texture("linda_contact")
	_check(guard is Texture2D, "Packed presentation resolves Linda's guard")
	_check(contact is Texture2D, "Packed presentation resolves Linda's contact")
	if guard is Texture2D:
		_check(guard.resource_path == _resource_path(str(by_id.linda_rotta.path)), "Linda guard binds the declared expansion image")
	if contact is Texture2D:
		_check(contact.resource_path == _resource_path(str(by_id.linda_contact.path)), "Linda contact binds the declared expansion image")
	var pose_results: Array[Dictionary] = []
	for identity: String in by_id:
		var entry: Dictionary = by_id[identity]
		var stem := str(entry.get("path", "")).get_file().get_basename()
		if stem != "linda_rotta_base" and not stem.begins_with("linda_"):
			continue
		var key := "linda_guard" if stem == "linda_rotta_base" else stem
		var bounds: Variant = entry.get("visible_bbox", entry.get("alpha_bbox", []))
		var dimensions: Variant = entry.get("dimensions", [])
		if not _check(_numeric_array(bounds, 4) and _numeric_array(dimensions, 2), "Linda calibration metadata exists: " + key):
			continue
		if not _check(profiles.has(key), "Packed presentation registers Linda's pivot: " + key):
			continue
		var expected_pivot := Vector2(float(bounds[0] + bounds[2]) * 0.5 / float(dimensions[0]), float(bounds[3]) / float(dimensions[1]))
		var metrics: Dictionary = profiles[key]
		var pivot: Variant = metrics.get("pivot", [])
		if _check(_numeric_array(pivot, 2), "Linda pivot is a numeric pair: " + key):
			_check(Vector2(float(pivot[0]), float(pivot[1])).is_equal_approx(expected_pivot), "Linda foot pivot matches the visible artwork: " + key)
		var expected_fraction := maxf(0.01, float(bounds[3] - bounds[1]) / float(dimensions[1]))
		_check(is_equal_approx(float(metrics.get("body_fraction", 0.0)), expected_fraction), "Linda scale matches its visible height: " + key)
		var emitter: Variant = entry.get("emitter_px", [])
		if entry.has("emitter_px") and _check(_numeric_array(emitter, 2), "Linda emitter is a native pixel pair: " + key):
			var expected_emitter := Vector2(float(emitter[0]), float(emitter[1]))
			_check(emitters.has(key) and emitters[key] is Vector2 and emitters[key].is_equal_approx(expected_emitter), "Packed Linda emitter matches the painted contact: " + key)
		pose_results.append({"pose": key, "expected_pivot": [expected_pivot.x, expected_pivot.y], "body_fraction": expected_fraction, "emitter_px": emitter})
	var contact_emitter: Variant = by_id.linda_contact.get("emitter_px", [])
	_check(_numeric_array(contact_emitter, 2) and Vector2(float(contact_emitter[0]), float(contact_emitter[1])).is_equal_approx(Vector2(910, 249)), "Linda standing contact retains the calibrated emitter [910, 249]")
	_check(painter.has_walk_cycle(linda_id, "linda"), "Both Linda walk contacts can be loaded from the pack")
	# The earlier 46-image pack has no low poses. Once those entries are packed,
	# their standing pixel scale becomes part of the contract automatically.
	for low_pose: String in ["linda_crouch", "linda_crouch_guard", "linda_slide_contact"]:
		if not by_id.has(low_pose):
			continue
		if not _check(painter.has_method("linda_low_canvas_size"), "Packed presentation handles native low-pose scaling"):
			continue
		var dims: Array = by_id[low_pose].dimensions
		var guard_bounds: Array = by_id.linda_rotta.visible_bbox
		var expected_size := Vector2(float(dims[0]), float(dims[1])) * 261.0 / float(guard_bounds[3] - guard_bounds[1])
		var actual_size: Vector2 = painter.linda_low_canvas_size(Vector2(float(dims[0]), float(dims[1])), 261.0)
		_check(actual_size.is_equal_approx(expected_size), "Low pose retains standing anatomical scale: " + low_pose)
	linda_results = {"fighter_id": linda_id, "poses": pose_results, "standing_contact_emitter_px": contact_emitter}


func _motion(scripts: Dictionary) -> void:
	var assets: Array = []
	for manifest_path: String in MOTION_MANIFEST_PATHS:
		var data := _read_object(manifest_path)
		if not _check(data.get("assets") is Array and not data.assets.is_empty(), "Mounted motion manifest contains authored poses: " + manifest_path): return
		_check(data.get("provisional", false) != true, "Packed motion manifest is finalized: " + manifest_path)
		var collection_keys := {}
		for item: Variant in data.assets:
			if not _check(item is Dictionary, "Packed motion row is an object: " + manifest_path): continue
			var key := str(item.get("art_id", item.get("fighter_id", ""))) + "_" + str(item.get("pose", ""))
			_check(not collection_keys.has(key), "Each motion collection accepts a key only once: " + key)
			collection_keys[key] = true
		assets.append_array(data.assets)
	if not scripts.has("saga_motion.gd") or not scripts.has("presentation.gd"): return
	var motion: RefCounted = scripts["saga_motion.gd"].new()
	if not _check(motion.load_manifest(), "Packed motion library accepts native textures and dimensions"): return
	var active := {}
	var source_paths := {}
	for value: Variant in assets:
		if not value is Dictionary: continue
		var asset: Dictionary = value
		_check(asset.get("provenance_pending", false) != true, "Packed provenance complete: " + str(asset.get("path", "")))
		var key := str(asset.get("art_id", asset.get("fighter_id", ""))) + "_" + str(asset.get("pose", ""))
		var path := _resource_path(str(asset.get("path", "")))
		if not _check(scripts["saga_motion.gd"].safe_path(path) and not source_paths.has(path), "Distinct safe native motion source: " + path): continue
		source_paths[path] = true
		var dimensions: Variant = asset.get("dimensions")
		if not _check(_numeric_array(dimensions, 2) and dimensions[0] > 0 and dimensions[1] > 0, "Motion source declares native dimensions: " + key): continue
		if not _check(_sha256_hex(asset.get("sha256")), "Motion source declares a SHA-256: " + key): continue
		if not _check(ResourceLoader.exists(path, "Texture2D"), "Every motion source remains in the pack: " + path): continue
		var native: Resource = ResourceLoader.load(path, "Texture2D")
		if not _check(native is Texture2D and native.get_size().is_equal_approx(Vector2(dimensions[0], dimensions[1])), "Historical or active native texture retains dimensions: " + path): continue
		motion_source_results.append({"key": key, "path": path, "dimensions": dimensions, "sha256": asset.sha256})
		if asset.has("replaces") or asset.get("change_kind") == "registered_fidelity_revision":
			if not _check(_motion_revision_matches(asset, active.get(key, {})), "Explicit revision binds the active identity, old path and SHA-256: " + key): continue
			motion_revision_results.append({"key": key, "path": path, "replaces": asset.replaces})
		elif not _check(not active.has(key), "An ordinary duplicate cannot replace an accepted pose: " + key):
			continue
		active[key] = asset
	_check(motion.entries.size() == active.size(), "Packed loader contains every active pose after explicit revisions")
	_check(assets.size() == active.size() + motion_revision_results.size(), "Only explicit revisions explain preserved inactive motion sources")
	var painter: RefCounted = scripts["presentation.gd"].new()
	painter.load_textures()
	for key: String in active:
		var asset: Dictionary = active[key]
		var path := _resource_path(str(asset.get("path", "")))
		var entry: Dictionary = motion.get_entry(key)
		if not _check(not entry.is_empty() and str(entry.get("path", "")) == path, "Packed pose resolves declared path: " + key): continue
		var texture: Variant = painter.saga_texture(key)
		if not _check(texture is Texture2D, "Packed renderer loads authored art: " + key): continue
		_check(texture.resource_path == path, "Authored art overrides the old fallback: " + key)
		var dimensions: Array = asset.dimensions
		_check(texture.get_size().is_equal_approx(Vector2(dimensions[0], dimensions[1])), "Native texture dimensions preserved: " + key)
		var metrics: Dictionary = painter.pose_profiles.get(key, {})
		if not _check(not metrics.is_empty(), "Packed native calibration registered: " + key): continue
		var pivot := Vector2(asset.pivot_px[0] / float(dimensions[0]), asset.pivot_px[1] / float(dimensions[1]))
		_check(Vector2(metrics.pivot[0], metrics.pivot[1]).is_equal_approx(pivot), "Native pivot follows metadata: " + key)
		_check(is_equal_approx(float(metrics.body_fraction), float(asset.standing_height_px) / float(dimensions[1])), "Standing anatomical scale preserved: " + key)
		if asset.has("emitter_px"):
			_check(painter.pose_emitters.has(key) and painter.pose_emitters[key].is_equal_approx(Vector2(asset.emitter_px[0], asset.emitter_px[1])), "Native emitter replaces previous drawing: " + key)
		else:
			_check(not painter.pose_emitters.has(key), "No unrelated old emitter retained: " + key)
		motion_results.append({"key":key, "path":path, "dimensions":dimensions, "pivot_px":asset.pivot_px, "standing_height_px":asset.standing_height_px})
	counters["motion_manifests"] = MOTION_MANIFEST_PATHS.size()
	counters["motion_manifest_assets"] = assets.size()
	counters["motion_active_poses"] = active.size()
	counters["motion_superseded_assets"] = motion_revision_results.size()
	counters["loaded_motion_textures"] = motion_source_results.size()
	counters["loaded_active_motion_poses"] = motion_results.size()
	_check(motion_source_results.size() == assets.size(), "Every historical and active authored texture remains usable from the mounted PCK")
	_check(motion_results.size() == active.size(), "Every active authored pose has its declared renderer calibration")


func _sha256_hex(value: Variant) -> bool:
	if not value is String or value.length() != 64: return false
	for character in value:
		if not character in "0123456789abcdef": return false
	return true


func _motion_revision_matches(candidate: Dictionary, previous: Dictionary) -> bool:
	if previous.is_empty() or candidate.get("change_kind") != "registered_fidelity_revision": return false
	if typeof(candidate.get("counts_as_named_pose_resolution")) != TYPE_BOOL or candidate.counts_as_named_pose_resolution: return false
	var target: Variant = candidate.get("replaces")
	if not target is Dictionary or target.size() != 2 or not target.has("path") or not target.has("sha256"): return false
	if not target.path is String or target.path.begins_with("res://") or not _sha256_hex(target.sha256): return false
	if target.path != previous.get("path") or target.sha256 != previous.get("sha256") or candidate.get("path") == target.path: return false
	return (candidate.get("fighter_id") == previous.get("fighter_id")
		and candidate.get("art_id", candidate.get("fighter_id")) == previous.get("art_id", previous.get("fighter_id"))
		and candidate.get("pose") == previous.get("pose"))


func _options() -> bool:
	var args := OS.get_cmdline_user_args()
	var index := 0
	while index < args.size():
		if index + 1 >= args.size() or args[index] not in ["--report", "--label", "--compatibility-engine"]:
			return _check(false, "Expected --report ABSOLUTE_PATH, --label BUILD_LABEL or --compatibility-engine 4.6")
		var value := str(args[index + 1])
		if args[index] == "--report":
			if not _check(value.is_absolute_path() and not value.contains("://"), "Report destination is an absolute filesystem path"):
				return false
			report_path = value
		elif args[index] == "--compatibility-engine":
			if not _check(value == "4.6", "Only separately labelled Godot 4.6 compatibility builds are supported"): return false
			expected_engine_minor = 6
			compatibility_engine = true
		else:
			build_label = value
		index += 2
	return true


func _run() -> void:
	if not _options():
		_finish()
		return
	var version := Engine.get_version_info()
	_check(int(version.major) == 4 and int(version.minor) == expected_engine_minor, "Explicit Godot 4.%d engine contract" % expected_engine_minor)
	if compatibility_engine:
		_check(str(ProjectSettings.get_setting("dossier_curien/build_kind", "")) == "compatibility_from_sources", "Compatibility PCK is explicitly marked and does not claim the 4.7 release")
	if not _check(str(ProjectSettings.get_setting("application/run/main_scene", "")) == "res://demo.tscn", "Mounted standalone main scene is res://demo.tscn"):
		_finish()
		return
	_check(ResourceLoader.exists("res://demo.tscn", "PackedScene"), "Main scene exists in the mounted pack")
	_check(ResourceLoader.load("res://demo.tscn", "PackedScene") is PackedScene, "Main scene loads without instantiation")
	var scripts := _load_scripts()
	var manifest := _read_object(MANIFEST_PATH)
	if not _check(manifest.get("assets") is Array and not manifest.assets.is_empty(), "Mounted expansion manifest is nonempty"):
		_finish()
		return
	if not _check(manifest.get("summary") is Dictionary, "Mounted expansion manifest has a summary"):
		_finish()
		return
	var collection := _manifest_textures(manifest.assets, manifest.summary)
	for batch: Dictionary in GALLERY_COLLECTIONS:
		var extra := _read_object(batch.manifest)
		if not _check(extra.get("assets") is Array and not extra.assets.is_empty() and extra.get("summary") is Dictionary, "Mounted gallery extension has subjects and a summary: " + str(batch.manifest)):
			_finish()
			return
		var additional := _manifest_textures(extra.assets, extra.summary, batch.art_root)
		for identity in additional.by_id:
			_check(not collection.by_id.has(identity), "Gallery extension preserves distinct subject identities across every batch: " + str(identity))
			var entry: Dictionary = additional.by_id[identity]
			var bound_hud: bool = scripts.has("saga_hud.gd") and scripts["saga_hud.gd"].is_ammunition_entry(entry)
			_check(entry.get("gallery", false) == true and entry.get("playable", true) == false and entry.get("animation_complete", true) == false and (entry.get("runtime_role", "") == "bestiary" or bound_hud), "Gallery subject remains explicitly non-playable: " + str(identity))
		collection.by_id.merge(additional.by_id)
		collection.expected_gallery.merge(additional.expected_gallery)
	var linda_id := _game_contract(scripts)
	_gallery(scripts, collection.expected_gallery, linda_id)
	_linda(scripts, collection.by_id, linda_id)
	_motion(scripts)
	_finish()


func _finish() -> void:
	var summary := {
		"label": build_label, "status": "passed" if failures.is_empty() else "failed",
		"engine": Engine.get_version_info().get("string", "unknown"),
		"engine_contract": "4.%d" % expected_engine_minor, "compatibility_build": compatibility_engine,
		"scope": "mounted_pck_resources_only", "main_scene_instantiated": false,
		"checks": checks, "failures": failures, "counts": counters,
		"scripts": script_results, "textures": texture_results, "linda": linda_results, "motion": motion_results,
		"motion_sources": motion_source_results, "motion_revisions": motion_revision_results,
		"notes": ["Textures are loaded through ResourceLoader and import remapping; source PNG bytes are not required inside the PCK.", "Revision target hashes are compared against preserved manifest metadata; the source PNG byte hashes are verified by the Node release gate before packaging.", "This verifies packaging and resource calibration, not animation smoothness or canonical visual fidelity."]
	}
	if not report_path.is_empty():
		var file := FileAccess.open(report_path, FileAccess.WRITE)
		if file == null:
			_check(false, "Cannot write report: " + report_path)
			summary.status = "failed"
			summary.checks = checks
		else:
			file.store_string(JSON.stringify(summary, "\t") + "\n")
			file.close()
	print("DOSSIER CURIEN PACK: %s; %d checks; %d failures; %d/%d textures; %d gallery entries." % [summary.status, checks, failures.size(), int(counters.get("loaded_textures", 0)), int(counters.get("manifest_assets", 0)), int(counters.get("loaded_gallery_entries", 0))])
	print(JSON.stringify({"label": build_label, "status": summary.status, "counts": counters, "failures": failures, "report": report_path}))
	quit(0 if failures.is_empty() else 1)
