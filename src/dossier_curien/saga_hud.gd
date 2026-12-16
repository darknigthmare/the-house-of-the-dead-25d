extends RefCounted

# This binding reads an existing counter. It does not equip an item, change
# ammunition, or make the rail-shooter campaign use another episode's art.
const MANIFEST := "res://data/assets/dossier_curien_support_2026-12-14_lot7.json"
const BULLET_ID := "hotd2_bullet_round"
const BULLET_PATH := "res://assets/dossier_curien/support_2026-12-14_lot7/hotd2_bullet_round.png"
const RUNTIME_ROLE := "bestiary_and_episode_hud"
const BINDING := {
	"consumer":"dossier_curien_ammunition", "case_id":"hotd2", "edition_id":"",
	"fighter_ids":["james","gary"], "capacity":6
}
const VISIBLE_HEIGHT := 26.0
const SLOT_STEP := 18.0
const EMPTY_TINT := Color(0.35, 0.39, 0.42, 0.28)

var texture: Texture2D
var canvas_size := Vector2.ZERO

static func is_ammunition_entry(entry: Dictionary) -> bool:
	return (str(entry.get("id", "")) == BULLET_ID
		and str(entry.get("path", "")).trim_prefix("res://") == BULLET_PATH.trim_prefix("res://")
		and entry.get("game") == "hotd2" and entry.get("category") == "hud_asset"
		and entry.get("gallery") == true and entry.get("playable") == false
		and entry.get("animation_complete") == false and entry.get("runtime_role") == RUNTIME_ROLE
		and entry.get("hud_enabled") == true and entry.get("gameplay_enabled") == false
		and entry.get("integration_status") == "episode_hud" and _binding_matches(entry.get("hud_binding")))

static func _binding_matches(value: Variant) -> bool:
	if not value is Dictionary or value.size() != BINDING.size(): return false
	# JSON numbers are floats. Compare fields rather than dictionary storage
	# types, so a parsed capacity of 6.0 matches the integer contract of 6.
	for key in BINDING:
		if not value.has(key) or value[key] != BINDING[key]: return false
	return true

func load_manifest(path := MANIFEST) -> bool:
	texture = null
	canvas_size = Vector2.ZERO
	if not FileAccess.file_exists(path): return false
	return load_data(JSON.parse_string(FileAccess.get_file_as_string(path)))

func load_data(data: Variant) -> bool:
	texture = null
	canvas_size = Vector2.ZERO
	if not data is Dictionary or data.get("schema_version") != 1 or not data.get("assets") is Array: return false
	var matches: Array = []
	for item in data.assets:
		if item is Dictionary and str(item.get("id", "")) == BULLET_ID: matches.append(item)
	if matches.size() != 1 or not is_ammunition_entry(matches[0]): return false
	var entry: Dictionary = matches[0]
	var dimensions = entry.get("dimensions")
	var bounds = entry.get("visible_bbox")
	if not _numbers(dimensions, 2) or not _numbers(bounds, 4): return false
	if dimensions[0] <= 0 or dimensions[1] <= 0 or bounds[0] < 0 or bounds[1] < 0 or bounds[2] > dimensions[0] or bounds[3] > dimensions[1]: return false
	if bounds[2] <= bounds[0] or bounds[3] <= bounds[1]: return false
	if not ResourceLoader.exists(BULLET_PATH, "Texture2D"): return false
	var native := ResourceLoader.load(BULLET_PATH, "Texture2D") as Texture2D
	if native == null or native.get_size() != Vector2(dimensions[0], dimensions[1]): return false
	texture = native
	# Size from the measured silhouette, but draw the entire original canvas.
	# No region, crop, mirror or re-encoded image is used by this HUD.
	canvas_size = native.get_size() * VISIBLE_HEIGHT / float(bounds[3] - bounds[1])
	return true

static func _numbers(value: Variant, count: int) -> bool:
	if not value is Array or value.size() != count: return false
	for number in value:
		if typeof(number) not in [TYPE_INT, TYPE_FLOAT] or not is_finite(float(number)): return false
	return true

func applies_to(arena, fighter) -> bool:
	return (texture != null and arena.case_id == BINDING.case_id and arena.edition_id == BINDING.edition_id
		and str(fighter.profile.id) in BINDING.fighter_ids and int(fighter.profile.ammo) == BINDING.capacity)

func row_width() -> float:
	return canvas_size.x + SLOT_STEP * (BINDING.capacity - 1)

func draw_ammunition(canvas, fighter, at: Vector2) -> void:
	for slot in BINDING.capacity:
		var color := Color.WHITE if slot < clampi(fighter.ammo, 0, BINDING.capacity) else EMPTY_TINT
		canvas.draw_texture_rect(texture, Rect2(at + Vector2(slot * SLOT_STEP, 0), canvas_size), false, color)
