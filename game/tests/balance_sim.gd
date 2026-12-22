extends SceneTree
## Balance check: plays whole runs with a simple "keep the most common number" strategy.
## Plain = never shops. Builder = buys a sensible charm each round.
## Prints how far runs get, so we can see where the wall is.
const R := preload("res://scripts/rules.gd")

var rng := RandomNumberGenerator.new()


func _hand(charms: Array, levels: Dictionary, cleared: int, momentum: int) -> Dictionary:
	var v := []
	for i in 5:
		v.append(rng.randi_range(1, 6))
	var rolls_left := 2
	for roll in 2:
		var counts := {}
		for x in v:
			counts[x] = counts.get(x, 0) + 1
		var best := 1
		for k in counts:
			if counts[k] > counts.get(best, 0) or (counts[k] == counts.get(best, 0) and k > best):
				best = k
		for i in 5:
			if v[i] != best:
				v[i] = rng.randi_range(1, 6)
		rolls_left -= 1
	var faces := []
	for x in v:
		faces.append({"v": x, "mod": ""})
	return R.evaluate(faces, charms, rolls_left, momentum, levels, cleared)


func _run(builder: bool, runs := 999) -> int:
	var charms := []
	var levels := {}
	var momentum := 0
	var plan := ["grow", "momentum", "hug", "dreams", "pairs"]
	for r in range(1, 40):
		var score := 0
		for h in 4:
			var res := _hand(charms, levels, r - 1, momentum)
			levels[res["t"]] = levels.get(res["t"], 0) + 1
			if charms.has("momentum") and R.BIG.has(res["t"]):
				momentum += 1
			score += res["total"]
			if score >= R.target(r, runs):
				break
		if score < R.target(r, runs):
			return r
		if builder and not plan.is_empty():
			charms.append(plan.pop_front())
	return 40


func _init() -> void:
	rng.seed = 7
	for runs in [1, 5, 10, 15]:
		print("run %d goals: " % runs, range(1, 11).map(func(r): return R.target(r, runs)))
		for builder in [false, true]:
			var total := 0
			var past8 := 0
			for k in 2000:
				var r := _run(builder, runs)
				total += r
				if r > 8:
					past8 += 1
			print("  %s  avg round lost: %.1f   got past round 8: %d%%" % ["builder" if builder else "plain  ", total / 2000.0, past8 * 100 / 2000])
	quit()
