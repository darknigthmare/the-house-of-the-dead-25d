extends RefCounted

## Places of the arcade campaign for saga_sets.gd, one per timeline node. The
## arcade boxes keep their collisions; only what is listed in KEPT stays visible.

const HALL := {"shell": "hall", "end": -21.4, "half": 6.3}
const VAULT := {"shell": "vault", "end": -21.4, "half": 6.3, "tall": 6.4, "inside": "stone", "channel": true}
const LAB := {"shell": "hall", "end": -21.4, "half": 6.3, "tall": 5.8, "ceil": "plate", "trim": "iron", "inside": "iron", "mood": "cold", "over": "strips", "hero": "fan"}
const ROOF := {"shell": "roof", "end": -21.4, "half": 6.3, "mood": "night", "wall": "ashlar", "floor": "slate", "inside": "stone", "rain": 0.6}

# node id: [shared shell, what is particular to the place]
const PLACES := {
	"garden_rescue": [{}, {"shell": "yard", "mood": "night", "half": 6.0, "floor": "rock", "props": ["lamp", "statue", "plant", "fountain"], "beyond": ["tree", "statue", "tree"], "hero": "mansion", "glow": "#ffb45e", "rain": 0.7}],
	"mansion_entrance": [{}, {"shell": "yard", "mood": "night", "half": 6.2, "end": -24.0, "floor": "cobble", "props": ["statue", "lamp", "plant"], "beyond": ["tree"], "hero": "mansion", "glow": "#ffb45e", "rain": 0.7}],
	"under_bridge": [VAULT, {"mood": "green", "wall": "ashlar", "floor": "cobble", "over": "lamps", "hero": "rose"}],
	"foyer_choice": [HALL, {"mood": "warm", "tall": 7.4, "wall": "panel", "floor": "tile", "trim": "brass", "props": ["armor", "column", "statue", "column"], "walls": ["painting", "sconce", "lit"], "over": "chandeliers", "hero": "rose"}],
	"upper_stairs": [HALL, {"mood": "warm", "tall": 7.6, "wall": "plaster", "floor": "wood", "trim": "timber", "props": ["armor", "plant", "statue"], "walls": ["painting", "sconce", "moonlit"], "over": "chandeliers", "hero": "rose"}],
	"ground_hall": [HALL, {"mood": "dim", "tall": 6.2, "wall": "plaster", "floor": "wood", "props": ["rubble", "books", "rubble", "column"], "walls": ["painting", "moonlit"], "over": "webs", "glow": "#ffb45e"}],
	"wall_passage_impact": [HALL, {"mood": "warm", "tall": 5.4, "wall": "panel", "floor": "carpet", "props": ["rubble", "statue", "armor"], "walls": ["sconce", "painting"], "over": "lamps"}],
	"wall_passage_high": [HALL, {"mood": "violet", "tall": 7.4, "wall": "plaster", "floor": "wood", "props": ["bench", "armor", "statue"], "walls": ["moonlit", "painting"], "over": "chandeliers", "glow": "#ffc890", "hero": "rose"}],
	"wall_passage_fall": [VAULT, {"mood": "green", "wall": "brick", "floor": "cobble", "over": "pipes", "hero": "fan"}],
	"painting_corridor_impact": [HALL, {"mood": "warm", "tall": 6.0, "wall": "panel", "floor": "carpet", "trim": "brass", "props": ["bench", "statue", "plant"], "walls": ["painting", "painting", "sconce"], "over": "chandeliers"}],
	"painting_gallery_high": [HALL, {"mood": "violet", "tall": 7.0, "wall": "limewash", "floor": "wood", "trim": "brass", "props": ["statue", "bench", "column"], "walls": ["painting", "painting", "moonlit"], "over": "chandeliers", "glow": "#ffc890", "hero": "rose"}],
	"painting_floor_fall": [VAULT, {"mood": "dim", "wall": "stone", "floor": "cobble", "over": "webs", "hero": "rose", "glow": "#ffb45e"}],
	"sophie_antechamber": [HALL, {"mood": "warm", "tall": 6.2, "wall": "panel", "floor": "carpet", "trim": "brass", "props": ["books", "fireplace", "piano", "armor"], "walls": ["sconce", "painting"], "over": "chandeliers"}],
	"sophie_corridor": [HALL, {"mood": "dim", "tall": 5.6, "wall": "plaster", "floor": "carpet", "trim": "panel", "props": ["armor", "", "statue", ""], "walls": ["sconce", "painting", "moonlit"], "over": "lamps", "glow": "#ffb45e"}],
	"chariot_battle": [HALL, {"mood": "red", "tall": 8.0, "wall": "ashlar", "floor": "tile", "trim": "ashlar", "props": ["armor", "column", "armor", "column"], "walls": ["arch", "sconce", "flag"], "over": "chandeliers", "hero": "rose", "glow": "#ff9a4a"}],
	"chain_plate": [HALL, {"mood": "dim", "tall": 6.0, "wall": "stone", "floor": "cobble", "trim": "iron", "props": ["cage", "barrels", "cage", "crates"], "walls": ["arch", "sconce"], "over": "lamps", "glow": "#ffb45e", "inside": "iron"}],
	"underground_passage": [VAULT, {"mood": "green", "wall": "brick", "floor": "cobble", "over": "pipes", "hero": "fan"}],
	"great_doors": [HALL, {"mood": "warm", "tall": 7.8, "wall": "ashlar", "floor": "tile", "trim": "ashlar", "props": ["statue", "column", "armor", "column"], "walls": ["arch", "flag"], "over": "chandeliers", "hero": "gate"}],
	"library_rescue": [HALL, {"mood": "warm", "tall": 7.0, "wall": "panel", "floor": "wood", "props": ["books", "books", "desk", "books"], "walls": ["lit", "sconce"], "over": "chandeliers", "hero": "clock"}],
	"raised_bridge": [HALL, {"mood": "violet", "tall": 7.4, "wall": "stone", "floor": "tile", "trim": "timber", "props": ["column", "statue", "column"], "walls": ["moonlit", "arch"], "over": "chandeliers", "glow": "#ffc890", "hero": "rose"}],
	"lower_stairs": [VAULT, {"mood": "dim", "wall": "stone", "floor": "cobble", "over": "lamps", "glow": "#ffb45e", "hero": "fan"}],
	"roof_approach": [ROOF, {"props": ["", "statue", ""], "hero": "cathedral"}],
	"corridor_cache": [HALL, {"mood": "warm", "tall": 5.6, "wall": "plaster", "floor": "wood", "props": ["shelf", "crates", "armor", "boxes"], "walls": ["sconce", "painting"], "over": "lamps"}],
	"roof_rescue": [ROOF, {"mood": "violetout", "props": ["statue", "", "lamp"], "hero": "clock"}],
	"hangedman_battle": [ROOF, {"mood": "night", "end": -26.0, "props": ["statue", ""], "hero": "clock", "rain": 0.9}],
	"elevator_switch": [LAB, {"wall": "tile", "floor": "tile", "props": ["console", "lockers", "desk", "server"], "walls": ["screen", "pipes"], "hero": "vault"}],
	"left_elevator": [LAB, {"mood": "greenlit", "wall": "tile", "floor": "tile", "props": ["tank", "desk", "tank", "server"], "walls": ["screen", "vent"], "tank": "#7affc0", "hero": "screen"}],
	"right_elevator": [LAB, {"mood": "dim", "wall": "brick", "floor": "plate", "props": ["generator", "barrels", "machine"], "walls": ["pipes"], "over": "pipes", "glow": "#ffb45e"}],
	"back_attack_rescue": [LAB, {"mood": "green", "wall": "tile", "floor": "grate", "props": ["tank", "tank", "console"], "walls": ["screen", "pipes"], "over": "pipes", "tank": "#9aff6a"}],
	"security_door": [LAB, {"wall": "plate", "floor": "grate", "props": ["server", "lockers", "console"], "walls": ["vent", "screen"], "hero": "vault"}],
	"vent_key_route": [VAULT, {"mood": "dim", "wall": "plate", "floor": "grate", "inside": "iron", "over": "pipes", "hero": "fan"}],
	"steel_door_choice": [LAB, {"wall": "plate", "floor": "plate", "props": ["console", "generator", "server"], "walls": ["screen", "pipes"], "glow": "#ff9a5a", "hero": "vault"}],
	"steel_door_upper_route": [LAB, {"mood": "greenlit", "wall": "plate", "floor": "grate", "props": ["server", "tank", "desk"], "walls": ["screen", "vent"], "tank": "#7affc0"}],
	"steel_door_lower_route": [VAULT, {"mood": "green", "wall": "plate", "floor": "grate", "inside": "iron", "over": "pipes", "hero": "fan"}],
	"curien_tunnel": [VAULT, {"mood": "toxicin", "wall": "plate", "floor": "grate", "inside": "iron", "channel": false, "props": ["tank", "machine", "tank"], "tank": "#b8ff5a", "over": "pipes", "hero": "fan"}],
	"hermit_battle": [{}, {"shell": "cavern", "mood": "dim", "half": 6.2, "tall": 6.0, "end": -23.0, "wall": "rock", "floor": "rock", "props": ["coffin", "rubble", "roots"], "over": "webs", "glow": "#9affc0", "inside": "stone"}],
	"chariot_rematch": [LAB, {"mood": "red", "tall": 7.0, "wall": "plate", "floor": "plate", "props": ["machine", "generator", "machine"], "walls": ["pipes", "vent"], "over": "pipes", "glow": "#ff9a4a", "hero": "core"}],
	"hangedman_rematch": [ROOF, {"mood": "blood", "end": -26.0, "props": ["statue", "", "rubble"], "hero": "clock", "rain": 0.0}],
	"bonus_gate": [LAB, {"wall": "plate", "floor": "tile", "props": ["server", "lockers"], "walls": ["screen"], "hero": "vault"}],
	"bonus_room": [LAB, {"mood": "warm", "wall": "paint", "floor": "tile", "props": ["stock", "crates", "shelf", "boxes"], "walls": ["poster", "vent"], "hero": "vault"}],
	"final_waves": [LAB, {"mood": "greenlit", "wall": "tile", "floor": "grate", "props": ["tank", "vat", "tank"], "walls": ["pipes", "screen"], "tank": "#7affc0", "hero": "core"}],
	"curien_confrontation": [LAB, {"mood": "toxicin", "tall": 7.0, "wall": "plate", "floor": "grate", "props": ["tank", "console", "vat"], "walls": ["screen", "pipes"], "over": "cables", "tank": "#b8ff5a", "hero": "core"}],
	"magician_battle": [LAB, {"mood": "red", "tall": 8.0, "wall": "plate", "floor": "plate", "props": ["tank", "generator", "tank"], "walls": ["pipes", "screen"], "over": "cables", "glow": "#ff8a4a", "tank": "#ff7a3a", "hero": "core"}],
}

# Arcade boxes that carry actors or read as part of the place.
const KEPT: Array[String] = [
	"FrontStep", "FrontLanding", "FrontBalustrade", "UpperStair", "UpperGallery", "FoyerBalcony", "Collapsed", "RaisedBridgeDeck", "RaisedBridgeSupport",
	"ChannelWalk", "HatchGallery", "HatchFrame", "LowerStep", "LibraryReadingDais", "RoofRescue", "RoofLedge",
	"HangedmanPl", "HangedmanPinnacle", "RematchRoof", "RematchArena", "LabBridgeDeck", "BioreactorDeck", "MagicianArenaDeck", "ChariotDais", "ChariotCarpet",
]


static func plan(node_id: String) -> Dictionary:
	if not PLACES.has(node_id):
		return {}
	var place := (PLACES[node_id][0] as Dictionary).duplicate()
	place.merge(PLACES[node_id][1] as Dictionary, true)
	place["doors"] = [["next", 0.0, place.get("inside", "timber")]]
	return place


static func is_kept(box_name: String) -> bool:
	return KEPT.any(func(prefix: String) -> bool: return box_name.begins_with(prefix))
