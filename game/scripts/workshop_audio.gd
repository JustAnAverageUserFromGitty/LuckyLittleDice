extends RefCounted
## Room geometry in metres. First/last positions are the actual back walls.
const WALLS := [3.68, -6.0, -16.2, -24.88]
const DOORS := [Vector3(-.54,1.28,-6.29),Vector3(-.54,1.28,-16.49)]
const PROPS := [
	["drawer_open",Vector3(.85,.63,.78),2.12,-16.0],
	["turn_page",Vector3(-1.77,1.46,-5.8),1.41,-14.0],
	["pickup_keys",Vector3(-2.71,1.43,-5.27),1.35,-20.0],
	["loose",Vector3(1.91,1.22,-5.55),1.52,-18.0],
	["weight",Vector3(3.92,2.07,-10.94),2.18,-24.0],
	["catch",Vector3(-3.42,1.4,-13.72),1.54,-15.0],
	["cant_open",Vector3(-1.86,1.38,-15.7),1.53,-15.0],
	["pipes",Vector3(-.58,1.29,-20.79),3.33,-18.0],
	["clang_glass",Vector3(-.08,1.04,-20.66),1.21,-17.0],
]
var echo := AudioEffectReverb.new()
var reflections := AudioEffectDelay.new()
var inside := {}
var cooldown := {}
var clock := 0.0
var door_count := [0,0]
var profile := .3
var last_mix := -1.0
var last_door := -10.0
var ring := false

func install(bus: int) -> void:
	# Fixed delay heads avoid pitch glitches while walking. Crossfade sends.
	reflections.tap1_delay_ms = 25.0
	reflections.tap2_delay_ms = 61.0
	reflections.tap1_pan = -.41
	reflections.tap2_pan = .45
	reflections.feedback_active = false
	echo.predelay_msec = 26
	AudioServer.add_bus_effect(bus,reflections)
	AudioServer.add_bus_effect(bus,echo)
	mix(Vector3.ZERO,0,1.0)

func mix(pos: Vector3, speed: float, dt: float) -> void:
	var bay := 0 if pos.z>WALLS[1] else (1 if pos.z>WALLS[2] else 2)
	var length: float = WALLS[bay]-WALLS[bay+1]
	var enclosure := smoothstep(0,2.9,4.27-absf(pos.x))
	var open_door := 1.0-smoothstep(.1,1.83,minf(absf(pos.z-WALLS[1]),absf(pos.z-WALLS[2])))
	# The empty centre has hard glass and iron. Files and shelving absorb the ends.
	var hard := .32 if bay==0 else (.91 if bay==1 else .46)
	var target := clampf(hard*.66+.12*(length-8.6)+.13*enclosure-.18*open_door,.14,1.0)
	profile = lerpf(profile,target,1.0-exp(-dt*4.7))
	if clock-last_mix < .065:
		return
	last_mix = clock
	var motion := clampf(speed*.42,0,1)
	echo.room_size = .46+.44*profile
	echo.wet = .122+.27*profile+.033*motion
	echo.damping = .71-.35*profile
	reflections.tap1_level_db = -22+profile*6+2*(1-enclosure)
	reflections.tap2_level_db = -33+profile*13+motion*1.75
	reflections.tap1_pan = clampf(-.4-.115*pos.x,-.9,.05)
	reflections.tap2_pan = clampf(.43-.106*pos.x,.0,.9)

func crossed(id: String, dist: float, radius: float, wait: float) -> bool:
	if dist>radius+.88:
		inside.erase(id)
	if dist>radius or inside.has(id) or clock<cooldown.get(id,0.0):
		return false
	inside[id] = true
	cooldown[id] = clock+wait
	return true

func update(h, dt: float, speed: float) -> void:
	var pos: Vector3 = h.cam.position
	clock += dt
	mix(pos,speed,dt)
	# Preserve the cricket cue. Do not fire missed triggers in a cluster afterwards.
	if h.warning>=0 and h.warning<3.55:
		return
	for i in DOORS.size():
		var door: Vector3 = DOORS[i]
		if crossed("gate"+str(i),pos.distance_to(door),2.48,4.5):
			var index: int = (i+door_count[i]*2)%4
			door_count[i] += 1
			last_door = clock
			h._foley(["timber","reply","insistent","wood_tap"][index],door,[-6,-11,-12,-23][index])
			h.knock_wait = maxf(h.knock_wait,6.0)
		if crossed("hinge"+str(i),pos.distance_to(door),.94,7):
			h._foley("door_creak_open",door+Vector3(.1,.5,-.49),-18)
	for prop in PROPS:
		if crossed(prop[0],pos.distance_to(prop[1]),prop[2],12):
			h._foley(prop[0],prop[1],prop[3]- (4 if clock-last_door<1.4 else 0))
	if h.back and not ring and pos.z> -3.84:
		ring = true
		h._foley("drawer_close",Vector3(.74,.61,.82),-12)
