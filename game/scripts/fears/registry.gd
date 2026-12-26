extends RefCounted
## The 100 fears. Names, chapters and content tags come from phobias/catalogue.gd. A fear becomes
## playable by adding files with the right names:
##   dice rule  scripts/fears/f015.gd             (extends modifier.gd)
##   3D room    scripts/rooms/f015.gd or .tscn    (see director.open_room)

const CATALOGUE := preload("res://phobias/catalogue.gd")
# Rooms that were built before the naming rule.
# Fears that have a gentler version. Without one, "gentler" leaves the fear out.
const STUDIES := {"F095":"Mirror","F014":"Shaft","F051":"Stairs"}
## The finished 3D encounters by phobia, for the buttons at the top of the F9 panel, in the words of their title cards. M008 is the dive.
const PHOBIAS := [["F001","Nyctophobia","Fear of the dark"],["M008","Megalophobia","Fear of enormous things"],["F014","Bathophobia","Fear of depths"],
	["F051","Apeirophobia","Fear of what never ends"],["F095","Spectrophobia","Fear of mirrors and reflections"],["MARCO","Coulrophobia","Fear of clowns"],
	["F002","Sciophobia","Fear of shadows"],["F065","Phonophobia","Fear of sounds"],
	["F071","Claustrophobia","Fear of tight spaces"],["F094","Phobophobia","Fear of being afraid"],
	["SCOPO","Scopophobia","Fear of being stared at or watched"],["F042","Arachnophobia","Fear of spiders"],["F032","Pediophobia","Fear of dolls"],["F013","Acrophobia","Fear of heights"],["F041","Trypophobia","Fear of small holes"],["F083","Aerophobia","Fear of flying"],["F081","Pyrophobia","Fear of fire"],["F007","Quiet Hours","Fear of what you hear and can't see"],["F031","Automatonophobia","Fear of figures that look alive"],["TRYPANO","Trypanophobia","Fear of needles and injections"]]
const GENTLE := ["F001","F095","F014","F051","F002","F065","F071","F094","SCOPO","TRYPANO","F042","F032","F013","F031","F041","F083","F081","F007","ROUTE9"]
const ROOMS := {"F001": "res://scripts/hall.gd", "MARCO": "res://scripts/rooms/marco.gd","SCOPO":"res://scripts/rooms/scopo.gd","TRYPANO":"res://scripts/rooms/trypano.gd"}
# Room discovery is independent of permission to enter in a real run.
# M008 retains its bespoke shop launcher and is not a catalogue number.
const CAMPAIGN := {
	"F001":{"entry":"workshop","round":10,"switch":"","dice":true},
	"M008":{"entry":"shop","switch":"dive"},
	"MARCO":{"entry":"offer","switch":"marco"},
}

static func registered(id:String,entry:String,experiment:="")->bool:
	if not CAMPAIGN.has(id):return false
	var route:Dictionary=CAMPAIGN[id]
	return route.entry==entry and route.switch==experiment

static func campaign_rule(id:String)->bool:
	var route:Dictionary=CAMPAIGN.get(id,{})
	return route.get("dice",false) and route.get("switch","")==""
# Encounters without a place among the 100 yet. They work like a fear but aren't counted.
const EXTRA := {"MARCO": {"id": "MARCO", "title": "Marco Polo", "category": "imitation", "chapter": 2,
	"tags": ["imitation", "dark", "sound", "rooms", "surprise", "motion", "identity", "pursuit"]},
	# In the story since 2026-12-23 (the user), like all of core/memories.gd.
	"SCOPO": {"id": "SCOPO", "title": "They Were Just Looking", "category": "pursuit", "chapter": 3,
	"tags": ["pursuit", "surprise", "motion"]},
	"TRYPANO": {"id": "TRYPANO", "title": "What Kind of Hospital", "category": "rooms", "chapter": 3,
	"tags": ["rooms", "dark", "surprise", "motion", "flicker"]},
	# The end of the story. Not a fear.
	"ROUTE9": {"id": "ROUTE9", "title": "January 9", "category": "identity", "chapter": 7,
	"tags": ["identity", "dark", "sound", "loss"]}}


static func ids() -> Array:
	return CATALOGUE.ROWS.map(func(row): return row.id)


static func info(id: String) -> Dictionary:
	for row in CATALOGUE.ROWS:
		if row.id == id:
			return row
	return EXTRA.get(id, {})


static func rule_path(id: String) -> String:
	var path := "res://scripts/fears/%s.gd" % id.to_lower()
	return path if not info(id).is_empty() and ResourceLoader.exists(path) else ""


static func room_path(id: String) -> String:
	if info(id).is_empty():
		return ""
	if ROOMS.has(id):
		return ROOMS[id]
	for ext in ["tscn", "gd"]:
		var path := "res://scripts/rooms/%s.%s" % [id.to_lower(), ext]
		if ResourceLoader.exists(path):
			return path
	return ""


static func playable() -> Array:
	return ids().filter(func(id): return rule_path(id) != "")
