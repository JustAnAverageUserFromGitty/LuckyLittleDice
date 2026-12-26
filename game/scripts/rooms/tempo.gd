extends RefCounted
## How he gets along, as people expect it of a game seen through somebody's eyes (research: docs/core/Claude-moving-like-a-game.md):
##   Shift              he runs. His arms come up, he sees a little wider, and his breath runs out after nine seconds
##   Ctrl or C          he crouches: lower, slower, quieter
##   right mouse button he walks carefully and holds the lamp still
## room.walk() asks speed() how fast, and takes bend() off the height of his eyes. A room changes `rush` and `can_crouch` in _build().
const Lungs:=preload("res://scripts/rooms/lungs.gd")
const RUN_MOST:=2.95                # metres a second. Indoors, in boots, afraid. Nobody sprints here
const LASTS:=9.                     # seconds of running in one breath
const REST:=6.5                     # and how long until he has all of it back
var room
var rush:=1.75                      # how much faster than his walk he runs here. 1: nobody runs here
var can_crouch:=true
var hurry:=0.                       # 0 walking, 1 running because he wants to
var wind:=1.
var winded:=false
var squat:=0.                       # metres his eyes are lower
var squat_v:=0.
var give:=0.                        # metres his knees have given way by themselves (F013)
var low:=false
var wide:=0.                        # degrees the picture is wider while he runs
var own_fov:=0.
var set_fov:=-1.
var asked:=-9.                      # when speed() was last asked
var pant:Node
var pant_db:=-60.

func _init(r):room=r

func careful()->bool:
	low=can_crouch and room.eye>1.3 and (Input.is_key_pressed(KEY_CTRL) or Input.is_key_pressed(KEY_C))
	return low or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)

## How fast he wants to go. ahead: he is going forwards, nobody runs backwards.
func speed(dt:float,ahead:bool,slow:bool)->float:
	if room.t-asked>.12:
		hurry=0.
		squat=0.
		squat_v=0.
	asked=room.t
	var pace:float=room.speed
	if slow:
		hurry=move_toward(hurry,0.,dt*3.)
		return pace*.5025
	# Where a room makes him creep, he creeps.
	# And where he runs for his life already, he can't do more than that: those chases keep the speed they were tuned for.
	var most:=pace if pace>2.2 else maxf(pace,minf(pace*lerpf(1.,rush,smoothstep(.95,1.25,pace)),RUN_MOST))
	var runs:=ahead and most>pace*1.04 and Input.is_key_pressed(KEY_SHIFT)
	if runs and room.going>pace*.7:wind=maxf(0.,wind-dt/LASTS)
	if wind<=0.:winded=true
	# Out of breath he still jogs. He is not nailed to the floor.
	hurry=move_toward(hurry,(.38 if winded else 1.) if runs else 0.,dt*(1.9 if runs else 3.2))
	return lerpf(pace,most,hurry)

## Down on his haunches and up again, with some weight in it.
func bend(dt:float)->float:
	var to:float=maxf(room.eye*.36 if low else 0.,give)
	var left:=minf(dt,.05)
	while left>.0001:
		var h:=minf(left,.008)
		left-=h
		squat_v+=((to-squat)*95.-squat_v*17.5)*h
		squat+=squat_v*h
	return maxf(0.,squat)

## Every frame, also while his hands are busy.
func frame(dt:float,much:float):
	var runs:bool=room.t-asked<.12 and hurry>.05
	if not runs:wind=minf(1.,wind+dt/REST)
	if wind>.45:winded=false
	if winded or wind<.6:room.bearing.spent=maxf(room.bearing.spent,1.-wind)
	_pant(dt)
	# The picture opens a little when he runs. If something else has hold of the lens (a hit, a zoom), it keeps it.
	if room.cam.fov!=set_fov:
		own_fov=room.cam.fov
		wide=0.
	var to:=4.5*smoothstep(1.9,2.8,room.going)*much if room.t-asked<.12 and room.scare<0. and room.exiting<0. else 0.
	wide=lerpf(wide,to,1.-exp(-dt*(3.2 if to>wide else 5.)))
	if wide<.01 and to==0.:wide=0.
	if room.cam.fov!=set_fov and set_fov>=0. and to>0.:
		set_fov=room.cam.fov
		wide=0.
		return
	room.cam.fov=own_fov+wide
	set_fov=room.cam.fov

## He is heard to be out of breath, unless the room lets him breathe already.
func _pant(dt:float):
	if pant==null:return
	var much:=smoothstep(.12,.75,1.-wind)
	var there:float=0.
	if "loops" in room and room.loops is Dictionary and room.loops.has("breath"):there=float(room.loops.breath.get("k",0.))
	if room.hushed():much=0.
	pant_db=lerpf(pant_db,lerpf(-46.,-15.,much)-16.*clampf(there*1.6,0.,1.),1.-exp(-dt*4.))
	pant.volume_db=pant_db+linear_to_db(maxf(.0001,room.game.sfx.sfx_vol))
	pant.step(dt,much if there<.25 else 0.,null)

## Made with the room, so that nothing is read when he first runs.
## After a fall into the dark (caught, choked) he starts again with all his breath: or he is caught again because he was caught before.
func fresh():
	wind=1.
	winded=false
	hurry=0.

func breath():
	pant=Lungs.new()
	pant.bus=room.step_bus
	pant.volume_db=-80.
	room.add_child(pant)
