extends RefCounted

## Campaigns built on the original runtime, in menu order: game mode ->
## [game it pays homage to, French title, English title].
const LIST := {
	"black_tide": ["", "MARÉE NOIRE", "BLACK TIDE"],
	"saga_2": ["THE HOUSE OF THE DEAD 2", "LES EAUX DE FÉVRIER", "FEBRUARY WATERS"],
	"saga_3": ["THE HOUSE OF THE DEAD III", "HIVER SANS FIN", "ENDLESS WINTER"],
	"saga_4": ["THE HOUSE OF THE DEAD 4", "SOUS LES DÉCOMBRES", "UNDER THE RUBBLE"],
	"saga_overkill": ["THE HOUSE OF THE DEAD: OVERKILL", "MINUIT À BAYOU CITY", "MIDNIGHT IN BAYOU CITY"],
	"saga_dawn": ["THE HOUSE OF THE DEAD: SCARLET DAWN", "LE DERNIER BAL", "THE LAST BALL"],
	"saga_revenge": ["ZOMBIE REVENGE", "ZONE DE QUARANTAINE", "QUARANTINE ZONE"],
}


static func path(mode: String) -> String:
	return "res://data/runtime/%s_timeline.json" % mode
