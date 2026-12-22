extends RefCounted
## Something that walks a room looking for the player. It knows nothing about models or sound: the
## room reads `at`, `facing` and `lurch`, and listens to the signals. Set `config` per creature.
## A mechanical step is not necessarily audible. Only sight and reported noise steer pursuit.

signal stepped(at, weight)      # weight 0 to 1: how hard, and how close to a chase
signal answered(at)
signal changed(state)
signal caught

const CELL := .5

var config := {
	"stride": .62, "wander": 1.15, "chase": .40,   # metres, then seconds between steps
	"sight": 9.0, "cone": .42, "notice": .9, "reach": .95,
	"lose": 2.6, "search": 9.0, "grace": 10.0, "blur": 2.2, "pause": .75, "again": 2.4,
}
var state := "wait"             # wait, wander, investigate, search, chase, done
var at := Vector2.ZERO
var facing := Vector2(0,1)
var area := Rect2()
var walls: Array = []           # Rect2, in x and z
var grid := AStarGrid2D.new()
var route: PackedVector2Array = []
var ear := RandomNumberGenerator.new()
var gap := 0.0
var lurch := 1.0                # 0 to 1 through the current step
var from := Vector2.ZERO
var to := Vector2.ZERO
var sure := 0.0                 # 0 to 1: how certain it is that it sees the player
var last_seen := Vector2.ZERO
var lost := 0.0
var searching := 0.0
var age := 0.0
var answer := -1.0
var observed:=false
var foot_gap:=0.
var patrol:Array[Vector2]=[]
var circuit:Array[Vector2]=[]
var clues:=0
var cooldown := 0.0
var side := 1

func place(where: Vector2, room: Rect2, blocks: Array) -> void:
	at = where
	from = at
	to = at
	area = room
	walls = blocks
	ear.randomize()
	grid.region = Rect2i(Vector2i((area.position/CELL).floor()),Vector2i((area.size/CELL).ceil()))
	grid.cell_size = Vector2(CELL,CELL)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for x in range(grid.region.position.x,grid.region.end.x):
		for y in range(grid.region.position.y,grid.region.end.y):
			var p := Vector2(x,y)*CELL
			for wall in walls:
				if wall.grow(.34).has_point(p):
					grid.set_point_solid(Vector2i(x,y))

func _cell(p: Vector2) -> Vector2i:
	var c := Vector2i((p/CELL).round()).clamp(grid.region.position,grid.region.end-Vector2i.ONE)
	if not grid.is_point_solid(c):
		return c
	for r in range(1,8):
		for x in range(-r,r+1):
			for y in range(-r,r+1):
				var d := c+Vector2i(x,y)
				if grid.is_in_boundsv(d) and not grid.is_point_solid(d):
					return d
	return c

func go(p: Vector2) -> void:
	route = grid.get_point_path(_cell(to),_cell(p),true)
	if route.size()>1:
		route.remove_at(0)

func clear_line(a: Vector2, b: Vector2) -> bool:
	for wall in walls:
		var corners := [wall.position,Vector2(wall.end.x,wall.position.y),wall.end,Vector2(wall.position.x,wall.end.y)]
		for i in 4:
			if Geometry2D.segment_intersects_segment(a,b,corners[i],corners[(i+1)%4]) != null:
				return false
	return true

func sees(p: Vector2) -> bool:
	var d := p-at
	return d.length()<config.sight and (d.length()<1.2 or facing.dot(d.normalized())>config.cone) and clear_line(at,p)

## A clue is a noisy location, never the current target transform.
func hear(p:Vector2,reach:float):
	var far:=p.distance_to(at)
	if state=="done" or (state=="chase" and lost<=0) or far>reach:return
	var radius:float=config.blur*lerpf(.66,1.55,minf(1.,far/16.))
	var angle:=ear.randf()*TAU
	for i in 12:
		var candidate:=p+Vector2.from_angle(angle+i*2.39996)*radius*ear.randf_range(.6,1.)
		if not area.has_point(candidate) or walls.any(func(w):return w.grow(.36).has_point(candidate)):continue
		last_seen=candidate
		clues+=1
		go(last_seen)
		_become("investigate")
		return

## Coalesce overlapping utterances. A call neither locates the caller nor stalls a step.
func call_out(_p:Vector2)->bool:
	if state=="done" or answer>=0 or cooldown>0:return false
	answer=config.pause
	cooldown=config.again
	return true

func _become(next: String) -> void:
	if state != next:
		state = next
		changed.emit(next)

func update(dt:float,player:Vector2,_moving:float,watched:=false):
	if state=="done":return
	age+=dt
	cooldown-=dt
	foot_gap-=dt
	observed=watched
	if not observed:
		_look(dt,player)
		if state=="done":return
		_slide(dt)
		gap-=dt
		if gap<=0 and lurch>=1:_step()
	if answer>=0:
		answer-=dt
		if answer<0:answered.emit(at)

func _look(dt: float, player: Vector2) -> void:
	if age<config.grace:
		return
	if sees(player):
		var near: float = 1.0-clampf(at.distance_to(player)/config.sight,0,1)
		sure = minf(1,sure+dt/config.notice*(.45+near*1.6))
		lost = 0
		last_seen = player
		if sure>=1:
			if state != "chase":
				gap = minf(gap,.55)   # one beat of stillness, then it comes
			_become("chase")
		if at.distance_to(player)<config.reach:
			_become("done")
			caught.emit()
	else:
		sure = maxf(0,sure-dt*.5)
		lost += dt
		if state == "chase" and lost>config.lose:
			searching = config.search
			_become("search")
	if state == "search":
		searching -= dt
		if searching<=0:
			_become("wander")

func _step() -> void:
	if state == "chase":
		go(last_seen)
	elif state == "wait" and age>2:
		_become("wander")
	if route.is_empty():
		match state:
			"investigate":
				searching = config.search
				_become("search")
			"search":
				go(last_seen+Vector2.from_angle(ear.randf()*TAU)*ear.randf_range(1,3.5))
			"wander":
				if not patrol.is_empty():
					if circuit.is_empty():
						circuit.assign(patrol)
					go(circuit.pop_at(ear.randi_range(0,circuit.size()-1)))
				else:
					go(area.position+area.size*Vector2(ear.randf(),ear.randf()))
	# Skip corners it is already standing on, or a chase that replans every step never moves.
	while not route.is_empty() and route[0].distance_to(to)<(.3 if route.size()>1 else .05):
		route.remove_at(0)
	if route.is_empty():
		gap = .3
		return
	var aim := route[0]
	var d := aim-to
	from = to
	to = to+d.limit_length(config.stride)
	if to.distance_to(aim)<.05:
		route.remove_at(0)
	facing = (to-from).normalized()
	lurch = 0
	side = -side
	gap = config.chase if state == "chase" else config.wander

func _slide(dt: float) -> void:
	if lurch>=1:
		return
	lurch = minf(1,lurch+dt/(.31 if state == "chase" else .56))
	at = from.lerp(to,smoothstep(0,1,lurch))
	if lurch>=1 and foot_gap<=0:
		foot_gap=ear.randf_range(5.,12.)
		stepped.emit(at,.8 if state=="chase" else .42)
