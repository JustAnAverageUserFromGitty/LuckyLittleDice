extends RefCounted
## How long Pip waits inside a line. Every pause has its own length: what the mark is, what Pip feels, how long the thought before
## it was, and a small difference that belongs to that line, so the same line always breathes the same way and no two lines alike.
const MARK := {",": .13, ";": .2, ":": .2, ".": .34, "!": .17, "?": .40}
const FEEL := {"happy": .6, "normal": .85, "worried": 1.15, "sad": 1.6, "blank": 1.9}
const MOST := {"happy": .8, "normal": 1.3, "worried": 1.9, "sad": 2.8, "blank": 3.}      # all the pauses of one line together
const HEAVY := ["sorry", "please", "alone", "gone", "stay", "leave", "remember", "forgot", "promise", "hurt", "miss"]

## {letter: seconds to wait after it}. speed: letters a second. Instant text waits for nothing.
static func of(text: String, expr: String, speed := 45.) -> Dictionary:
	var out := {}
	if speed > 500.: return out
	var feel: float = FEEL.get(expr, 1.)
	var total := 0.
	var since := 0
	var i := 0
	while i < text.length():
		var c := text[i]
		if not MARK.has(c):
			since += 1
			i += 1
			continue
		var end := i
		while end+1 < text.length() and MARK.has(text[end+1]): end += 1
		if end >= text.length()-1: break                      # nothing follows: that silence belongs to whoever spoke
		var run := end-i+1
		var s: float = MARK[c]
		if run >= 3 and c == ".": s = .62 if i > 0 else .95     # trailing off, or not knowing how to begin
		var before := text.substr(maxi(0, i-since), since).to_lower()
		for w in HEAVY:
			if before.contains(w): s += .22
		s *= feel*lerpf(.75, 1.2, clampf(since/34., 0., 1.))
		s *= .82+.36*(absi(hash(text+str(i)))%1000/1000.)
		out[end] = s
		total += s
		since = 0
		i = end+1
	var k := minf(1., MOST.get(expr, 1.6)/maxf(total, .01))*clampf(45./maxf(speed, 1.), .4, 1.35)
	for at in out: out[at] *= k
	return out

## Pip says nothing for a moment after a loss. Longer when it was close, or a long way in.
static func after_loss(round_n: int, share: float) -> float:
	return .85+.55*smoothstep(.55, .98, share)+.95*smoothstep(1., 12., float(round_n))

static func after_mistake(hands: int, round_n: int) -> float:
	return (.6 if hands > 2 else 1.)+(.5 if hands <= 1 else 0.)+.04*mini(round_n, 12)
