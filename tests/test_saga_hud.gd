extends SceneTree

const Fighter := preload("res://src/dossier_curien/combatant.gd")
const Painter := preload("res://src/dossier_curien/presentation.gd")
const EpisodeHud := preload("res://src/dossier_curien/saga_hud.gd")
const Bestiary := preload("res://src/dossier_curien/saga_bestiary.gd")
const Saga := preload("res://src/dossier_curien/saga.gd")
const Archives := preload("res://src/dossier_curien/saga_archives.gd")
var checks := 0
var failures := 0

class HudCanvas:
	extends RefCounted
	const Rush := preload("res://src/dossier_curien/saga_rush.gd")
	const STAGES := ["Quai du test"]
	var fighters: Array = []
	var case_id := "hotd2"
	var edition_id := ""
	var mode := 1
	var stage := 0
	var clock_ticks := 3600
	var wins := [0, 0]
	var rule_awarded := [false, false]
	var textures: Array = []
	var texts: Array = []
	func draw_rect(_rect: Rect2, _color: Color) -> void: pass
	func draw_string(_font, at: Vector2, line: String, _align, width: float, _size: int, _color: Color) -> void:
		texts.append({"at":at, "line":line, "width":width})
	func draw_texture_rect(native: Texture2D, rect: Rect2, tile: bool, color: Color) -> void:
		textures.append({"texture":native, "rect":rect, "tile":tile, "color":color})

class GalleryCanvas:
	extends RefCounted
	const PAGE_SIZE := 5
	var phase := ""
	var paragraphs: Array[String] = []
	var buttons: Array[String] = []
	func sheet(_title: String, _subtitle: String) -> void:
		paragraphs.clear()
		buttons.clear()
	func paragraph(line: String) -> void: paragraphs.append(line)
	func button(label: String, _action: Callable) -> void: buttons.append(label)
	func menu() -> void: pass

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func _initialize() -> void: call_deferred("run")

func draw_hud(painter, canvas) -> void:
	canvas.textures.clear()
	canvas.texts.clear()
	painter.hud(canvas)

func active_slots(canvas, side: int) -> int:
	var count := 0
	for index in range(side * 6, mini((side + 1) * 6, canvas.textures.size())):
		if canvas.textures[index].color == Color.WHITE: count += 1
	return count

func run() -> void:
	var manifest = JSON.parse_string(FileAccess.get_file_as_string(EpisodeHud.MANIFEST))
	var bullet: Dictionary = manifest.assets.filter(func(entry): return entry.id == EpisodeHud.BULLET_ID)[0]
	var hud := EpisodeHud.new()
	var loaded := hud.load_manifest()
	check(loaded, "The actual support manifest authorizes one HOTD2 ammunition display")
	if not loaded:
		quit(1)
		return
	check(hud.texture is Texture2D and hud.texture.resource_path == EpisodeHud.BULLET_PATH, "HUD consumes the native imported cartridge resource")
	check(hud.texture.get_size() == Vector2(bullet.dimensions[0], bullet.dimensions[1]), "Imported HUD texture retains native dimensions")
	check(manifest.summary.hud_assets_enabled == 1 and manifest.summary.archive_only_entries == 5, "Metadata distinguishes the active display from five archives")
	for entry in manifest.assets:
		if entry.id == EpisodeHud.BULLET_ID: continue
		check(not EpisodeHud.is_ammunition_entry(entry) and entry.integration_status == "archive_only" and not entry.gameplay_enabled, "Other support stays inactive: " + str(entry.id))
	for change in [
		{"game":"scarlet_dawn"}, {"id":"hotd2_life_flame"}, {"path":EpisodeHud.BULLET_PATH + "/../other.png"},
		{"runtime_role":"bestiary"}, {"hud_enabled":false}, {"gameplay_enabled":true}, {"integration_status":"archive_only"},
		{"hud_binding":{"consumer":"dossier_curien_ammunition", "case_id":"hotd2", "edition_id":"remake2", "fighter_ids":["james","gary"], "capacity":6}},
		{"hud_binding":{"consumer":"dossier_curien_ammunition", "case_id":"hotd2", "edition_id":"", "fighter_ids":["james","gary","rogan"], "capacity":6}},
		{"hud_binding":{"consumer":"dossier_curien_ammunition", "case_id":"hotd2", "edition_id":"", "fighter_ids":["james","gary"], "capacity":8}},
		{"visible_bbox":[0,0,0,0]}, {"dimensions":[8,8]}
	]:
		var invalid := bullet.duplicate(true)
		invalid.merge(change, true)
		check(not hud.load_data({"schema_version":1, "assets":[invalid]}) and hud.texture == null, "Rejected metadata clears the HUD texture: " + str(change))
	check(not hud.load_data({"schema_version":1, "assets":[bullet,bullet]}) and hud.texture == null, "Duplicate ammunition bindings cannot override each other")
	check(not hud.load_manifest("res://data/assets/not_present_hud.json") and hud.texture == null, "Missing HUD metadata safely falls back to the existing text counter")
	check(hud.load_manifest(), "Reviewed display reloads after rejected data")
	var painter := Painter.new()
	painter.episode_hud = hud
	var canvas := HudCanvas.new()
	canvas.fighters = [Fighter.new(4,400,1), Fighter.new(19,850,-1)]
	draw_hud(painter, canvas)
	check(canvas.textures.size() == 12 and active_slots(canvas,0) == 6 and active_slots(canvas,1) == 6, "Real presentation draws six full slots for James and Gary")
	for side in 2:
		var x := 48.0 if side == 0 else 763.0
		var slot_rect := Rect2(x, 66, 469, 45)
		for index in range(side * 6, side * 6 + 6):
			var call: Dictionary = canvas.textures[index]
			check(call.texture == hud.texture and not call.tile, "Every slot uses the full original texture, without a crop or atlas")
			check(slot_rect.encloses(call.rect) and is_equal_approx(call.rect.size.x/call.rect.size.y, hud.texture.get_size().x/hud.texture.get_size().y), "Native canvas stays within its player's HUD and preserves aspect ratio")
	for side in 2:
		var fighter = canvas.fighters[side]
		var before_health: int = fighter.health
		var expected_spend := 2 if side == 0 else 1
		while fighter.ammo > 0:
			var before: int = fighter.ammo
			fighter.step(0, false, "special", 1000)
			draw_hud(painter, canvas)
			check(fighter.ammo == before - expected_spend and active_slots(canvas, side) == fighter.ammo, "Actual firing updates the displayed slots with the fighter's existing consumption")
			for tick in int(fighter.move_data().end): fighter.step(0, false, "", 1000)
		check(fighter.health == before_health and fighter.profile.ammo == 6, "Read-only display leaves health and magazine capacity intact")
		fighter.step(0, false, "reload", 1000)
		for tick in int(fighter.profile.reload) - 2: fighter.step(0, false, "", 1000)
		draw_hud(painter, canvas)
		check(fighter.action == "reload" and fighter.ammo == 0 and active_slots(canvas,side) == 0, "Empty slots stay empty through the penultimate real reload tick")
		fighter.step(0, false, "", 1000)
		draw_hud(painter, canvas)
		check(fighter.action == "" and fighter.ammo == 6 and active_slots(canvas,side) == 6, "Final reload tick restores all six displayed slots")
	for case_id in Saga.CASES.keys() + [""]:
		if case_id == "hotd2": continue
		canvas.case_id = case_id
		draw_hud(painter, canvas)
		check(canvas.textures.is_empty() and canvas.texts.any(func(entry): return entry.line.contains("6 / 6")), "Other episode retains its text counter without HOTD2 imagery: " + str(case_id))
	canvas.case_id = "hotd2"
	for edition in Archives.CATALOG:
		canvas.edition_id = edition.id
		check(not hud.applies_to(canvas,canvas.fighters[0]) and not hud.applies_to(canvas,canvas.fighters[1]), "Derived edition cannot inherit classic HOTD2 cartridge art: " + str(edition.id))
	canvas.edition_id = ""
	for identity in Fighter.PROFILES.size():
		var guest := Fighter.new(identity,400,1)
		check(hud.applies_to(canvas,guest) == (str(guest.profile.id) in ["james","gary"]), "Binding admits only reviewed fighter identities: " + str(guest.profile.id))
	var gallery := Bestiary.new()
	check(gallery.load_manifest() and gallery.assets.size() == 99, "Actual gallery still has ninety-nine cards")
	var card := GalleryCanvas.new()
	var support_count := 0
	for index in gallery.assets.size():
		var entry: Dictionary = gallery.assets[index]
		if str(entry.get("category", "")) not in Bestiary.SUPPORT_CATEGORIES: continue
		support_count += 1
		gallery.detail(card, index)
		check(not card.buttons.any(func(label): return label.begins_with("Jouer")), "Equipment never gains a fighter launch action: " + str(entry.id))
		if entry.id == EpisodeHud.BULLET_ID:
			check(card.paragraphs.any(func(line): return line.contains("compteur de munitions de James et Gary")) and not card.paragraphs.any(func(line): return line.contains("reste à intégrer")), "Cartridge card describes its actual display instead of stale archive-only text")
		else:
			check(card.paragraphs.any(func(line): return line.contains("reste à intégrer") or line.contains("restent à intégrer")), "The other five cards keep their pending gameplay status: " + str(entry.id))
	check(support_count == 6, "HUD activation neither adds a duplicate card nor hides archival supports")
	print("SAGA HUD: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)
