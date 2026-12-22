extends RefCounted
## Footsteps that aren't the player's. They walk in the dark behind or beside them, never where
## they are looking. Turn around and they stop. A room calls lurker.update(self, dt). They don't count as noise and can't hurt anyone.

const FOV := .30           # how far in front counts as "in sight" (cosine)
const STEP := .56
var wait := 4.0
var eager := 1.0           # lower: they come more often
var left := 0
var gap := 0.0
var at := Vector3.ZERO
var way := Vector3.ZERO
var heard := 0             # steps played so far, for the test
var cut_short := 0

static func in_sight(h, p: Vector3) -> bool:
	var look: Vector3 = -h.cam.global_basis.z
	var to: Vector3 = p-h.cam.position
	return Vector2(look.x,look.z).normalized().dot(Vector2(to.x,to.z).normalized()) > FOV

func update(h, dt: float) -> void:
	if h.mild:
		return
	if h.hushed():
		left = 0  # when the crickets stop, so does everything
		return
	if left<=0:
		wait -= dt
		if wait<=0:
			begin(h)
		return
	gap -= dt
	if gap>0:
		return
	if in_sight(h,at):
		left = 0
		cut_short += 1
		wait = h.ear.randf_range(3.5,8.0)
		return
	var near := 1.0-smoothstep(2.0,6.5,at.distance_to(h.cam.position))
	h._at(h.SOLES[h.ear.randi()%h.SOLES.size()],at,lerpf(-15.0,-9.0,near),h.ear.randf_range(.70,.79))
	if h.ear.randf()<.16:
		h._foley("boards"+str(h.ear.randi_range(1,3)),at,-20)
	heard += 1
	left -= 1
	at = inside(h,at+way*STEP)
	gap = h.ear.randf_range(.50,.72)  # slower and heavier than the player
	if left<=0:
		wait = h.ear.randf_range(6.0,14.0)*eager

func begin(h) -> void:
	wait = 1.0
	var back: Vector3 = h.cam.global_basis.z
	back.y = 0
	back = back.normalized()
	for i in 8:
		var side: Vector3 = back.cross(Vector3.UP)*(1.0 if h.ear.randf()<.5 else -1.0)
		var p := inside(h,h.cam.position+back*h.ear.randf_range(1.6,5.2)+side*h.ear.randf_range(.6,3.0))
		if p.distance_to(h.cam.position)<2.1 or in_sight(h,p):
			continue
		at = p
		# Sometimes it crosses behind them. Sometimes it comes closer.
		way = (-side if h.ear.randf()<.55 else (h.cam.position-p)*Vector3(1,0,1)).normalized()
		left = h.ear.randi_range(3,6)
		gap = 0
		return

static func inside(h, p: Vector3) -> Vector3:
	var area: Rect2 = h.lurk_area if h.lurk_area.has_area() else h.bounds
	return Vector3(clampf(p.x,area.position.x,area.end.x),.06,clampf(p.z,area.position.y,area.end.y))
