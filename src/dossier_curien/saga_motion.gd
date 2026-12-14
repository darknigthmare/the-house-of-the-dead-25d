extends RefCounted

const MANIFEST := "res://data/assets/dossier_curien_motion.json"
const ART_ROOT := "res://assets/dossier_curien/motion_2026-11-19/"
const MANIFESTS := [
	MANIFEST,
	"res://data/assets/dossier_curien_motion_2026-11-20_lot6.json",
	"res://data/assets/dossier_curien_motion_2026-12-14_lot7.json",
	"res://data/assets/dossier_curien_motion_2026-12-14_lot8.json",
	"res://data/assets/dossier_curien_motion_2026-12-14_lot9.json",
	"res://data/assets/dossier_curien_motion_2026-12-14_lot10.json",
	"res://data/assets/dossier_curien_motion_2026-12-14_lot11.json"
]
const ART_ROOTS := [
	ART_ROOT,
	"res://assets/dossier_curien/motion_2026-11-20_lot6/",
	"res://assets/dossier_curien/motion_2026-12-14_lot7/",
	"res://assets/dossier_curien/motion_2026-12-14_lot8/",
	"res://assets/dossier_curien/motion_2026-12-14_lot9/",
	"res://assets/dossier_curien/motion_2026-12-14_lot10/",
	"res://assets/dossier_curien/motion_2026-12-14_lot11/"
]
const POSES := ["guard","windup","contact","recoil","recovery","jump_rise","jump_fall","crouch","crouch_guard","block","throw","victory","taunt","finish","reload","walk1","walk2","slide_contact","select"]
var entries := {}

func load_manifest(path := "") -> bool:
	entries.clear()
	# Dated collections are additive. Missing or malformed additions must not
	# discard historical poses. Only an explicit revision bound to the exact
	# active path/hash may replace a pose; ordinary duplicates keep the first.
	var paths: Array = MANIFESTS if path.is_empty() else [path]
	for manifest_path in paths:
		if FileAccess.file_exists(manifest_path):
			append_data(JSON.parse_string(FileAccess.get_file_as_string(manifest_path)))
	return not entries.is_empty()

func load_data(data: Variant, require_resources := true) -> bool:
	entries.clear()
	return append_data(data, require_resources)

func append_data(data: Variant, require_resources := true) -> bool:
	if not data is Dictionary or data.get("schema_version") != 1 or not data.get("assets") is Array: return false
	var accepted := {}
	for item in data.assets:
		if not item is Dictionary: continue
		var fighter := str(item.get("fighter_id", ""))
		var art_id := str(item.get("art_id",fighter))
		var pose := str(item.get("pose", ""))
		var key := art_id + "_" + pose
		var path := str(item.get("path", ""))
		if not path.begins_with("res://"): path = "res://" + path
		if not identifier(fighter) or not identifier(art_id) or pose not in POSES or accepted.has(key): continue
		if not safe_path(path): continue
		if item.has("replaces") or item.get("change_kind") == "registered_fidelity_revision":
			if not replacement_matches(item,entries.get(key,{}),path): continue
		elif entries.has(key): continue
		var dimensions = item.get("dimensions")
		var pivot = item.get("pivot_px")
		var height = item.get("standing_height_px")
		if not point(dimensions) or dimensions[0] <= 0 or dimensions[1] <= 0 or not point(pivot): continue
		if dimensions[0] != floor(dimensions[0]) or dimensions[1] != floor(dimensions[1]): continue
		if not within(pivot,dimensions) or not finite_number(height) or height <= 0: continue
		if require_resources:
			if not ResourceLoader.exists(path, "Texture2D"): continue
			var texture: Resource = ResourceLoader.load(path, "Texture2D")
			if not texture is Texture2D or texture.get_size() != Vector2(dimensions[0], dimensions[1]): continue
		var entry: Dictionary = item.duplicate(true)
		entry.path = path
		entry.art_id = art_id
		entry.erase("emitter_px")
		if within(item.get("emitter_px"),dimensions): entry.emitter_px = item.emitter_px
		var anchors := {}
		if item.get("anchors_px") is Dictionary:
			for name in item.anchors_px:
				if within(item.anchors_px[name],dimensions): anchors[name] = item.anchors_px[name]
		entry.anchors_px = anchors
		entries[key] = entry
		accepted[key] = true
	return not accepted.is_empty()

static func replacement_matches(candidate: Dictionary, previous: Dictionary, new_path: String) -> bool:
	if previous.is_empty() or candidate.get("change_kind") != "registered_fidelity_revision": return false
	if typeof(candidate.get("counts_as_named_pose_resolution")) != TYPE_BOOL or candidate.counts_as_named_pose_resolution: return false
	var target = candidate.get("replaces")
	if not target is Dictionary or target.size() != 2 or not target.has("path") or not target.has("sha256"): return false
	if not target.path is String or not sha256_hex(target.sha256) or not sha256_hex(candidate.get("sha256")): return false
	# Revision declarations use repository-relative paths, just like manifests.
	if target.path.begins_with("res://"): return false
	var old_path: String = "res://"+target.path
	if not safe_path(old_path) or old_path != previous.get("path") or new_path == old_path: return false
	if target.sha256 != previous.get("sha256"): return false
	return candidate.get("fighter_id") == previous.get("fighter_id") and candidate.get("art_id",candidate.get("fighter_id")) == previous.get("art_id") and candidate.get("pose") == previous.get("pose")

static func sha256_hex(value: Variant) -> bool:
	if not value is String or value.length() != 64: return false
	for character in value:
		if not (character >= "0" and character <= "9") and not (character >= "a" and character <= "f"): return false
	return true

func get_entry(key: String) -> Dictionary:
	return entries.get(key,{})

func has_pose(art_id: String, pose: String) -> bool:
	return entries.has(art_id+"_"+pose.trim_prefix("_"))

static func identifier(value: String) -> bool:
	if value.is_empty(): return false
	for character in value:
		if not (character >= "a" and character <= "z") and not (character >= "0" and character <= "9") and character != "_": return false
	return true

static func safe_path(path: String) -> bool:
	var registered_root := false
	for root in ART_ROOTS:
		if path.begins_with(root): registered_root = true
	if not registered_root or not path.ends_with(".png") or path.contains("\\") or path.to_utf8_buffer().has(0): return false
	for segment in path.trim_prefix("res://").split("/"):
		if segment in ["", ".", ".."] or segment.contains(":"): return false
	return true

static func finite_number(value: Variant) -> bool:
	return typeof(value) in [TYPE_INT,TYPE_FLOAT] and is_finite(float(value))

static func point(value: Variant) -> bool:
	return value is Array and value.size() == 2 and finite_number(value[0]) and finite_number(value[1])

static func within(value: Variant, dimensions: Array) -> bool:
	return point(value) and value[0] >= 0 and value[1] >= 0 and value[0] <= dimensions[0] and value[1] <= dimensions[1]

static func canvas_size(entry: Dictionary, standing_height: float) -> Vector2:
	return Vector2(entry.dimensions[0],entry.dimensions[1]) * standing_height / float(entry.standing_height_px)
