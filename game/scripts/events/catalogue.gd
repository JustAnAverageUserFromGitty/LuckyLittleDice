extends RefCounted
## The major horror sequences. What each one is, for whoever schedules them (the narrative director).
## Nothing here decides WHEN. `moment`: "any" quiet point of a hand, or "after_score" (right after a hand
## is scored). `weight`: 1 sad, 2 disturbing, 3 the strongest. `suggest`: earliest arc stage I would use.
## `knows`: what the player should have found first, or the scene loses its meaning.
const LIST := {
	"happier": {"title": "One More, Happier", "file": "happier", "seconds": 75, "moment": "any", "weight": 2, "suggest": 6,
		"knows": "June's voice memo 014, or tape 004", "what": "Pip records her own cheerfulness, and needs someone to say it's enough"},
	"count": {"title": "The Count", "file": "count", "seconds": 50, "moment": "after_score", "weight": 1, "suggest": 7,
		"knows": "The number 4,812", "what": "The score keeps counting. So do the days"},
	"closer": {"title": "Closer", "file": "closer", "seconds": 70, "moment": "any", "weight": 3, "suggest": 8,
		"knows": "Nothing", "what": "Pip can't see you very well, so she comes nearer"},
	"turns": {"title": "He Turns Around", "file": "turns", "seconds": 80, "moment": "any", "weight": 3, "suggest": 9,
		"knows": "The memory of January 9, or tape 031", "what": "The table is a screen in June's house. Pip tells that night the way she wants it"},
	"email": {"title": "The Warning Email", "file": "email", "seconds": 130, "moment": "any", "weight": 3, "suggest": 99,
		"knows": "Nothing", "what": "M041, F9 only, not to be scheduled. A message that isn't Pip's. She climbs out over a pretend desktop and tears it up"},
	"others": {"title": "Like the Others", "file": "others", "seconds": 65, "moment": "any", "weight": 2, "suggest": 99,
		"knows": "Nothing", "what": "Prototype for review, F9 only, not to be scheduled. Pip goes quiet. All the places anyone ever touched Pip come up"},
	"bye_door": {"title": "Goodbye: the door", "file": "goodbye_door", "seconds": 60, "moment": "any", "weight": 2, "suggest": 99,
		"knows": "Nothing", "what": "Prototype for review, F9 only, not to be scheduled. Biscuit knows that knock. Nobody is there, only a warm room, and he goes home"},
	"bye_mirror": {"title": "Goodbye: the reflection", "file": "goodbye_mirror", "seconds": 65, "moment": "any", "weight": 2, "suggest": 99,
		"knows": "Nothing", "what": "Prototype for review, F9 only, not to be scheduled. Tilly poses. The one in the mirror keeps going after she stops"},
	"bye_error": {"title": "Goodbye: the corruption", "file": "goodbye_error", "seconds": 55, "moment": "any", "weight": 2, "suggest": 99,
		"knows": "Nothing", "what": "Prototype for review, F9 only, not to be scheduled. Mags finds the mistake in the numbers, and the table repairs itself"},
	"bye_window": {"title": "Goodbye: the window", "file": "goodbye_window", "seconds": 80, "moment": "any", "weight": 2, "suggest": 99,
		"knows": "Nothing", "what": "Prototype for review, F9 only, not to be scheduled. Bo types out his ending in a pretend window on the table. It stops answering"},
	"bye_board": {"title": "Goodbye: the box", "file": "goodbye_board", "seconds": 60, "moment": "any", "weight": 2, "suggest": 99,
		"knows": "Nothing", "what": "Prototype for review, F9 only, not to be scheduled. The board opens under Nib. There is a space in it exactly the right size"},
}

static func ids() -> Array:
	return LIST.keys()

static func info(id: String) -> Dictionary:
	return LIST.get(id, {})

static func script_of(id: String) -> GDScript:
	return load("res://scripts/events/%s.gd" % LIST[id].file) if LIST.has(id) else null
