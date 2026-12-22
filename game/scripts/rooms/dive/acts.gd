extends RefCounted
## One thing at a time, and nothing ever pops in or out. Each stretch of the shot line owns one big
## thing. It comes out of the haze as a black shape (`veil` 1 -> 0), the light then creeps over it
## from its nearest part to its farthest (`lit` 0 -> 1, driven by how far in he has swum), and when
## its stretch is over the dark closes (`murk`), it is gone, and the water opens again, empty.
## The way up shows a different set.
## Each act: [name, from metre, to metre, nodes, how deep its cello note is (0 = it has its own)].
const CLOSE := 2.4            # seconds for the dark to close in
const HOLD := .9              # and to stay shut
const OPEN := 4.2             # seconds for it to lift again
const SEEP := 6.              # seconds for a shape to come out of the haze
const CREEP := 8.             # the light never crosses a thing faster than this
var down := []
var up := []
var all := {}                 # every act's nodes, by name
var now := ""
var murk := 0.
var veil := 0.
var lit := 1.
var closing := false
var held := 0.
var box := AABB()             # what is out there now, in world space

func add(way: Array, name: String, from: float, to: float, nodes: Array, note := 0):
	way.append([name, from, to, nodes, note])
	if not all.has(name): all[name] = nodes

func act_at(s: float, rising: bool) -> String:
	for a in (up if rising else down):
		if s >= a[1] and s < a[2]: return a[0]
	return ""

func note_of(name: String) -> int:
	for a in down+up:
		if a[0] == name: return a[4]
	return 0

## How much of the act at `s` should be lit: a shape at first, all of it past the middle.
func wanted_light(s: float, rising: bool) -> float:
	for a in (up if rising else down):
		if a[0] != now: continue
		var span := minf(a[2]-a[1], 90.) if a[2] < 1e5 else 18.
		var along: float = (minf(a[2], a[1]+span if a[2] > 1e5 else a[2])-s) if rising else s-a[1]
		return smoothstep(.15, .62, along/span)
	return 1.

## Moves towards `want`, lighting what is there up to `light`. Returns "gone" when the dark starts
## to close, "dark" once it has, "shown" when the next shape begins to seep in, otherwise "".
func step(want: String, light: float, dt: float) -> String:
	if closing:
		murk = move_toward(murk, 1., dt/CLOSE)
		if murk < 1.: return ""
		if now != "":
			put("")
			held = HOLD
			return "dark"
		held -= dt
		if held <= 0.: closing = false
		return ""
	murk = move_toward(murk, 0., dt/OPEN)
	if want != now:
		if now != "":
			closing = true
			return "gone"
		if murk < .25:
			put(want)
			veil = 1.
			lit = 0.
			return "shown"
		return ""
	veil = move_toward(veil, 0., dt/SEEP)
	if veil < .35: lit = move_toward(lit, maxf(lit, light), dt/CREEP)
	return ""

## Straight to an act, fully seen, with the water already clear.
func settle(want: String):
	put(want)
	murk = 0.
	veil = 0.
	lit = 1.
	closing = false

func put(want: String):
	now = want
	var keep: Array = all.get(want, [])
	for name in all:
		for node in all[name]:
			if not node in keep: _set_there(node, false)
	box = AABB()
	for node in keep:
		_set_there(node, true)
		for part in ([node] if node is GeometryInstance3D else [])+node.find_children("*","GeometryInstance3D",true,false):
			if part.is_inside_tree():
				var b: AABB = part.global_transform*part.get_aabb()
				box = b if box.size == Vector3.ZERO else box.merge(b)

## Where the light has got to, as a distance from the lens: [front, softness, raggedness].
func light_front(eye: Vector3) -> Array:
	if now == "" or lit >= 1. or box.size == Vector3.ZERO: return [1e6, 1., 0.]
	var near := maxf(9., eye.distance_to(eye.clamp(box.position, box.end)))
	var deep := clampf(box.size.length(), 30., 240.)
	var soft := 2.+deep*.14
	return [lerpf(near-soft*1.3, near+deep*1.15, lit), soft, deep*.75*4.*lit*(1.-lit)]

## A hidden thing is really gone: it cannot be bumped into either.
func _set_there(node: Node3D, there: bool):
	node.visible = there
	for body in node.find_children("*","StaticBody3D",true,false): body.collision_layer = 1 if there else 0
