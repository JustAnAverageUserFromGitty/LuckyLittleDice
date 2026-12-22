extends RefCounted
## The quiet wrongness. Which "uncanny" effects are active depends on how many runs
## the player has played (the phases in docs/blueprint.md). Effects are picked per run,
## never explained, and usually gone again the next run.

## id -> what it does (shown only in the developer panel, F9).
const EFFECTS := {
	"again": "Pip's cheer repeats one word too many",
	"swap": "a friend says another friend's catchphrase",
	"blip": "Pip's voice is a little lower",
	"slow": "the music plays 2% slower",
	"shift": "the whole table moved one pixel left",
	"seven": "a die flashes 7 pips while rolling",
	"slip": "Pip slips: \"Like last time- I mean!\"",
	"memory": "Pip remembers a run you never played",
	"stare": "Pip forgets to blink",
	"name": "Pip almost calls you June",
	"deflect": "Pip deflects: \"Don't worry about it!\"",
	"die": "Pip says die instead of dice",
	"cursor": "your hand is missing a finger",
	"order": "two friends have swapped seats. Nobody says anything",
	"flip": "a friend's face is upside down",
	"dim": "the lights are a little lower this run",
	"count": "the run counter is one ahead",
	"silence": "SCARE: one second where everything stops",
	"sixth": "SCARE: a sixth die on the table that nobody owns",
	"frame": "SCARE: Pip's face is wrong for one frame",
}
const GENTLE := ["again", "swap", "blip", "slow", "shift", "seven", "slip", "memory", "stare", "cursor", "order", "flip", "dim", "count"]
const LATE := ["deflect", "die"]
const LAST := ["name"]  # held back: phase 4 only
## Scares: at most one per run, never in phase 1, and only about one run in four.
const SCARES := ["silence", "sixth", "frame"]

## 1 Cozy (runs 1-5), 2 Off (6-15), 3 Cracks (16-35), 4 Honest (36+).
static func phase_of(runs: int) -> int:
	if runs <= 5:
		return 1
	if runs <= 15:
		return 2
	if runs <= 35:
		return 3
	return 4


const PHASE_NAMES := ["", "Cozy", "Off", "Cracks", "Honest"]

## THE ARC (horror-notes Part 2m). Phases group the stages: 1 = stages 1-2, 2 = 3-5, 3 = 6-8, 4 = 9-10.
const STAGE_NAMES := ["", "omg so cute", "I love them", "is that a bug?", "huh... again?", "ok, it's not a bug",
	"what is going on?", "is this my fault?", "I feel uncomfortable", "I can't stop", "I am scared, help"]


## Keep the opening gentle, then advance every one or two attempts.
static func story_of(real: int) -> int:
	if real <= 0:
		return 0
	if real <= 2:
		return 2*real-1
	if real <= 13:
		return 6+(real-3)*3
	return 36+(real-13)*2


static func stage_of(sr: int, admitted: bool) -> int:
	if sr <= 2:
		return 1
	if sr <= 5:
		return 2
	if sr <= 10:
		return 3
	if not admitted:
		return 4  # the bugs carry on until the game admits it knows
	if sr <= 15:
		return 5
	if sr <= 26:
		return 6
	if sr <= 31:
		return 7
	if sr <= 35:
		return 8
	if sr <= 37:
		return 9
	return 10


## THE SEVEN (horror-notes Part 2k). Never named in play. Bo, Tilly, Mags, Biscuit by friend index;
## Nib (June's courage) has none: the one innocent thing at the table. Pip wants to be wanted. The Maker
## is wrath (the whole game is his revenge). The seventh is whoever is holding the dice.
const SINS := ["acedia", "superbia", "invidia", "gula", ""]
const SIN_WORDS := ["acedia", "superbia", "invidia", "gula", "luxuria", "ira", "avaritia"]


## CALM RUNS (horror-notes Part 2i): some runs, nothing strange happens at all. Pip is just sweet,
## the music is whole, nothing moves. Relief, so the next wrong thing lands harder. Never two in a row.
static func _calm_roll(runs: int) -> bool:
	var ph := phase_of(runs)
	if ph < 2:
		return false
	var rng := RandomNumberGenerator.new()
	rng.seed = runs * 104729 + 7
	return rng.randf() < {2: 0.2, 3: 0.28}.get(ph, 0.33)


static func calm(runs: int) -> bool:
	return _calm_roll(runs) and not _calm_roll(runs - 2)  # (the story clock moves 2 per real run)


## The effects for this run. Same run number = same effects, so it feels deliberate.
## seen: how often each effect has been shown on this file. Worn-out effects (8+) are mostly retired,
## so the late game reaches for the ones you haven't had yet: deeper, not denser.
static func pick(runs: int, seen: Dictionary = {}) -> Array:
	if calm(runs):
		return []
	if phase_of(runs) == 2:
		# "Is that a bug?": only things that could be software bugs. Nothing spooky yet.
		var rb := RandomNumberGenerator.new()
		rb.seed = runs * 7919 + 13
		var bugs := ["again", "blip", "slow", "shift", "seven", "slip", "cursor", "order", "flip", "count"]
		return [bugs[rb.randi() % bugs.size()]] if rb.randf() < 0.7 else []
	var rng := RandomNumberGenerator.new()
	rng.seed = runs * 7919 + 13
	var ph := phase_of(runs)
	var pool: Array = GENTLE.duplicate()
	var count := 0
	match ph:
		1:
			return []
		2:
			count = 1 + (1 if rng.randf() < 0.4 else 0)  # was 60% one: too quiet to notice
		3:
			pool += LATE
			count = 1 + (1 if rng.randf() < 0.5 else 0)
		_:
			pool += LATE + LAST
			count = 1 + (1 if rng.randf() < 0.4 else 0)  # was 2-3: late game is fewer, bigger, newer
	var out := []
	for k in count:
		# Every time an effect fires, its weight drops: weight = 1 / (1 + seen/3). A worn trick fades
		# away and leaves room for the ones you haven't had yet. (Back-half problem: deeper, not denser.)
		var total := 0.0
		for e in pool:
			total += 1.0 / (1.0 + float(seen.get(e, 0)) / 3.0)
		var roll := rng.randf() * total
		var id: String = pool[-1]
		for e in pool:
			roll -= 1.0 / (1.0 + float(seen.get(e, 0)) / 3.0)
			if roll <= 0.0:
				id = e
				break
		pool.erase(id)
		out.append(id)
	if rng.randf() < (0.2 if ph == 2 else 0.3):
		out.append(SCARES[rng.randi() % SCARES.size()])
	return out


## Pip's first line of a run, if an effect changes it. "" = use the normal line.
static func start_line(fx: Array, runs: int, friends: Array) -> String:
	if fx.has("die"):
		return "Ready to roll the die? ...The dice! Roll the dice. I said dice. Hehe."
	if fx.has("name"):
		return "Ready, Jun- ...ready? Hehe! Roll!"
	if fx.has("slip"):
		return "Like last time- I mean! Hi! Let's roll!"
	if fx.has("memory"):
		var who: String = friends[(runs * 3) % friends.size()]["n"]
		return "Remember when %s rolled five sixes? That was SO fun! ...No? Hehe." % who
	return ""
