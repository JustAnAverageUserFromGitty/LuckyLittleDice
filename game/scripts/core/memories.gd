extends RefCounted
## The 3D fears in the order the story meets them, after the chapters in docs/phobia-design-bible.md. (the user, 2026-12-23)
## fact: what the player must have found first (core/campaign.gd sync). line: what Pip says when his dice lie there, just before the table turns.
## Pip never says what it is about, and never asks: nobody can say no to it. (the user, 2026-12-23) Esc leaves any room, and Settings keeps a fear out.
const ORDER := [
	["F001", "photo", "The light's on in there again."],
	["F002", "photo", "I counted the shadows. There's one too many."],
	["SCOPO", "admission", "Everybody looks at you when you win. Have you noticed?"],
	["MARCO", "admission", "I know a game where you close your eyes! ...You first."],
	["F031", "admission", "I've been practising! Watch me do it just like you."],
	["F065", "admission", "Shh. Somebody's talking on the other side."],
	["M008", "admission", "I found a boat ticket! It's for there and back. Only \"there\" is used."],
	["F032", "admission", "There's a smaller house upstairs. Somebody's home."],
	["F007", "credits", "Something's rolling. It isn't one of mine."],
	["F095", "credits", "You look different when you roll."],
	["TRYPANO", "credits", "You're doing so well. Hold still for me."],
	["F042", "credits", "Something keeps pulling on my string. ...I didn't know I had a string."],
	["F041", "credits", "I poked a hole in it, so it could breathe! ...Then I couldn't stop."],
	["F071", "credits", "He kept all of it! There's still a little bit of room."],
	["F051", "archive", "Just one more, and then we're at the top!"],
	["F083", "credits", "Tray tables up! ...I always wanted to say that."],
	["F081", "archive", "Is it warm in here? It's getting warm in here."],
	["F014", "archive", "I dropped something once. It hasn't landed yet."],
	["F013", "archive", "I can see your house from up here!"],
	["F094", "archive", "Nothing happens in this one. I promise."],
	["ROUTE9", "last", "...It's the 9th again. I don't have a game for this one."],
]
const LAST := "ROUTE9"
const ENOUGH := 7                  # rooms behind him before the last one may come, if he keeps saying "Not now" to the others
const TRIES := 2                   # caught or left twice: the story goes on without it
const LAST_STAGE := 9
const GAP := [180.0, 300.0]        # active seconds between two of them: with everything else that has to be over first, about one every seven or eight minutes (tests/story_route.gd)
const AFTER_BIG := 120.0           # and after any other big moment
const MADE_EARLY := 90.0           # seconds before it is due, the room starts being made

static func ids() -> Array:
	return ORDER.map(func(r): return r[0])

static func fact(id: String) -> String:
	for r in ORDER:
		if r[0] == id: return r[1]
	return "never"

static func line(id: String) -> String:
	for r in ORDER:
		if r[0] == id: return r[2]
	return ""
