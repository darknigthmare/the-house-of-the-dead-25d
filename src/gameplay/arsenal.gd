extends RefCounted

## Side weapons, their finishes and the special skins of the creatures.

# names, magazine, seconds between shots, damage, reach around the sight in
# pixels, further targets, spare magazines per act, colour of the shot, sound
const WEAPONS := {
	"none": {"name": ["Aucune", "None"], "info": ["Pistolet de service seul, comme en salle d'arcade.", "Service pistol only, as in the arcade."]},
	"magnum": {"name": ["Magnum « Justice »", "Justice Magnum"], "info": ["6 coups, dégâts x2,2. Fait tomber les gros.", "6 rounds, x2.2 damage. Drops the big ones."], "magazine": 6, "wait": 0.42, "damage": 2.2, "reach": 0.0, "others": 0, "spares": 4, "color": "#ffd08a", "tone": [92.0, 0.26, 0.62, 12.0, 0.75]},
	"shotgun": {"name": ["Fusil à pompe « Fossoyeur »", "Gravedigger Shotgun"], "info": ["5 cartouches, gerbe large jusqu'à 5 cibles.", "5 shells, wide spread, up to 5 targets."], "magazine": 5, "wait": 0.55, "damage": 1.6, "reach": 95.0, "others": 4, "spares": 4, "color": "#ffb45e", "tone": [58.0, 0.34, 0.7, 9.0, 0.9]},
	"smg": {"name": ["Mitraillette « Crécelle »", "Rattle SMG"], "info": ["30 coups, tir continu en gardant la détente.", "30 rounds, keeps firing while held."], "magazine": 30, "wait": 0.075, "damage": 0.45, "reach": 0.0, "others": 0, "spares": 4, "auto": true, "color": "#ffe0a0", "tone": [170.0, 0.07, 0.42, 30.0, 0.7]},
	"crossbow": {"name": ["Arbalète « Pieu »", "Stake Crossbow"], "info": ["3 carreaux qui traversent toute la file.", "3 bolts that pierce the whole line."], "magazine": 3, "wait": 0.7, "damage": 3.0, "reach": 36.0, "others": 9, "spares": 5, "color": "#cfe8ff", "tone": [310.0, 0.16, 0.34, 14.0, 0.35]},
	"launcher": {"name": ["Lance-grenades « Glas »", "Knell Launcher"], "info": ["2 grenades, souffle sur tout un groupe.", "2 grenades, blast over a whole group."], "magazine": 2, "wait": 0.9, "damage": 4.5, "reach": 190.0, "others": 9, "spares": 3, "color": "#ff8a3a", "tone": [40.0, 0.62, 0.75, 5.0, 0.85]},
	"tesla": {"name": ["Bobine « Foudre »", "Thunder Coil"], "info": ["12 décharges, l'arc saute sur 2 voisins.", "12 discharges, the arc jumps to 2 neighbours."], "magazine": 12, "wait": 0.22, "damage": 0.9, "reach": 230.0, "others": 2, "spares": 3, "color": "#7fd0ff", "tone": [540.0, 0.18, 0.36, 12.0, 0.55]},
}

# names, then for body, grip and trim: texture set, tint, metal, roughness, glow
const FINISHES := {
	"service": {"name": ["Bleu de service", "Service blue"], "body": ["lab_painted_metal", Vector3(0.52, 0.60, 0.72), 0.8, 0.45, Vector3.ZERO], "grip": ["mansion_dark_wood_panel", Vector3(1.6, 1.3, 1.0), 0.0, 0.8, Vector3.ZERO], "trim": ["lab_painted_metal", Vector3(1.4, 1.4, 1.4), 0.9, 0.35, Vector3.ZERO]},
	"gold": {"name": ["Or massif", "Solid gold"], "body": ["lab_painted_metal", Vector3(2.9, 1.6, 0.42), 0.95, 0.3, Vector3.ZERO], "grip": ["mansion_marble_floor", Vector3(1.7, 1.6, 1.4), 0.0, 0.4, Vector3.ZERO], "trim": ["lab_painted_metal", Vector3(3.0, 2.3, 1.1), 1.0, 0.2, Vector3.ZERO]},
	"rust": {"name": ["Rouille d'égout", "Sewer rust"], "body": ["sewer_rusted_iron", Vector3(1.5, 1.2, 1.0), 0.4, 1.0, Vector3.ZERO], "grip": ["mansion_oak_door", Vector3(0.7, 0.6, 0.5), 0.0, 1.0, Vector3.ZERO], "trim": ["sewer_rusted_iron", Vector3(2.2, 1.3, 0.8), 0.5, 0.9, Vector3.ZERO]},
	"frost": {"name": ["Givre", "Frost"], "body": ["lab_grimy_glass", Vector3(1.3, 1.9, 2.4), 0.3, 0.25, Vector3(0.05, 0.16, 0.26)], "grip": ["lab_painted_metal", Vector3(0.7, 0.9, 1.2), 0.5, 0.5, Vector3.ZERO], "trim": ["lab_grimy_glass", Vector3(2.0, 2.4, 2.6), 0.1, 0.1, Vector3(0.1, 0.3, 0.45)]},
	"ember": {"name": ["Braise", "Ember"], "body": ["garden_mud_moss", Vector3(0.45, 0.4, 0.4), 0.2, 0.9, Vector3(2.6, 0.55, 0.06)], "grip": ["sewer_rusted_iron", Vector3(0.4, 0.3, 0.28), 0.3, 0.9, Vector3.ZERO], "trim": ["sewer_rusted_iron", Vector3(1.6, 0.6, 0.3), 0.5, 0.6, Vector3(1.4, 0.3, 0.02)]},
	"bone": {"name": ["Ossuaire", "Ossuary"], "body": ["mansion_damp_plaster", Vector3(1.6, 1.45, 1.15), 0.0, 0.7, Vector3.ZERO], "grip": ["mansion_worn_red_carpet", Vector3(0.7, 0.6, 0.6), 0.0, 1.0, Vector3.ZERO], "trim": ["mansion_damp_plaster", Vector3(0.7, 0.55, 0.4), 0.0, 0.6, Vector3.ZERO]},
	"flesh": {"name": ["Chair vive", "Living flesh"], "body": ["hermit_web_membrane", Vector3(1.3, 0.42, 0.36), 0.0, 0.35, Vector3(0.8, 0.12, 0.05)], "grip": ["mansion_damp_plaster", Vector3(1.2, 1.0, 0.8), 0.0, 0.8, Vector3.ZERO], "trim": ["mansion_damp_plaster", Vector3(1.5, 1.35, 1.0), 0.0, 0.6, Vector3.ZERO]},
	"toxic": {"name": ["Toxine", "Toxin"], "body": ["lab_bio_machine_panel", Vector3(0.7, 1.5, 0.5), 0.4, 0.5, Vector3(0.12, 0.7, 0.05)], "grip": ["lab_painted_metal", Vector3(0.35, 0.4, 0.3), 0.3, 0.8, Vector3.ZERO], "trim": ["lab_painted_metal", Vector3(1.6, 1.8, 0.4), 0.4, 0.4, Vector3(0.15, 0.3, 0.0)]},
	"neon": {"name": ["Néon", "Neon"], "body": ["lab_painted_metal", Vector3(0.22, 0.18, 0.34), 0.7, 0.3, Vector3(0.5, 0.05, 0.6)], "grip": ["lab_painted_metal", Vector3(0.2, 0.2, 0.3), 0.3, 0.6, Vector3.ZERO], "trim": ["lab_grimy_glass", Vector3(0.6, 1.8, 2.4), 0.0, 0.2, Vector3(0.1, 1.6, 2.2)]},
	"marble": {"name": ["Marbre et laiton", "Marble and brass"], "body": ["mansion_marble_floor", Vector3(1.5, 1.5, 1.45), 0.0, 0.3, Vector3.ZERO], "grip": ["mansion_dark_wood_panel", Vector3(1.4, 1.1, 0.9), 0.0, 0.6, Vector3.ZERO], "trim": ["lab_painted_metal", Vector3(2.5, 1.7, 0.7), 0.95, 0.25, Vector3.ZERO]},
	"tide": {"name": ["Marée noire", "Black tide"], "body": ["sewer_slick_stone", Vector3(0.45, 0.75, 0.8), 0.5, 0.2, Vector3(0.02, 0.22, 0.2)], "grip": ["garden_mud_moss", Vector3(0.6, 1.2, 0.8), 0.0, 0.7, Vector3.ZERO], "trim": ["lab_painted_metal", Vector3(2.0, 1.4, 0.7), 0.9, 0.35, Vector3.ZERO]},
	"void": {"name": ["Néant", "Void"], "body": ["roof_weathered_slate", Vector3(0.18, 0.12, 0.26), 0.6, 0.25, Vector3(0.35, 0.1, 0.9)], "grip": ["roof_gothic_stone", Vector3(0.4, 0.35, 0.55), 0.2, 0.7, Vector3.ZERO], "trim": ["lab_grimy_glass", Vector3(1.2, 0.6, 2.4), 0.2, 0.2, Vector3(0.6, 0.2, 1.4)]},
}
const PART_TILES := 3.2

# Parameters of actor.gdshader.
const SKINS := {
	"gold": {"name": ["DORÉ", "GOLDEN"], "skin_mix": 0.9, "skin_dark": Color("#3a1c04"), "skin_light": Color("#e8a83a"), "skin_edge": Vector3(0.7, 0.45, 0.1), "skin_shine": 0.35},
	"ember": {"name": ["ARDENT", "BURNING"], "skin_mix": 0.85, "skin_dark": Color("#0c0605"), "skin_light": Color("#6a4030"), "skin_cracks": Vector3(3.2, 0.8, 0.1), "skin_edge": Vector3(1.4, 0.4, 0.05)},
	"frost": {"name": ["GELÉ", "FROZEN"], "skin_mix": 0.88, "skin_dark": Color("#0c2338"), "skin_light": Color("#dff4ff"), "skin_edge": Vector3(0.6, 1.1, 1.5), "skin_shine": 0.8},
	"toxic": {"name": ["TOXIQUE", "TOXIC"], "skin_mix": 0.72, "skin_dark": Color("#0c1a06"), "skin_light": Color("#b8d868"), "skin_cracks": Vector3(0.4, 2.2, 0.2), "skin_edge": Vector3(0.3, 1.1, 0.1)},
	"ghost": {"name": ["SPECTRAL", "SPECTRAL"], "skin_mix": 0.9, "skin_dark": Color("#0a2a30"), "skin_light": Color("#b0fff0"), "skin_edge": Vector3(0.3, 1.3, 1.2), "skin_ghost": 0.75},
	"blood": {"name": ["SANGLANT", "BLOODIED"], "skin_mix": 0.8, "skin_dark": Color("#140002"), "skin_light": Color("#e0453a"), "skin_edge": Vector3(1.1, 0.1, 0.05), "skin_shine": 0.7},
	"void": {"name": ["DU NÉANT", "OF THE VOID"], "skin_mix": 0.94, "skin_dark": Color("#030106"), "skin_light": Color("#4a3a6a"), "skin_cracks": Vector3(0.9, 0.25, 2.4), "skin_edge": Vector3(0.8, 0.25, 1.8)},
}
const SKIN_ODDS := 0.14


static func finish_material(id: String) -> Dictionary:
	# "finish:gold:body"
	var part := FINISHES[id.get_slice(":", 1)][id.get_slice(":", 2)] as Array
	return {"texture": part[0], "values": {"tiles": PART_TILES, "tint": part[1], "metal": float(part[2]) * 0.5, "roughness_scale": part[3], "wet": 0.0, "vein_glow": part[4], "self_light": 0.22}}
