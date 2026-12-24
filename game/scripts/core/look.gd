extends RefCounted
## How the mouse turns his head in every 3D room: how fast, and which way is up. Kept with the settings (menus.gd).
const SPEEDS:=[.4,.55,.7,.85,1.,1.2,1.45,1.75,2.1,2.6]
const EACH:=.0026                   # radians for one count of the mouse at 100 %
static var speed:=1.
static var flipped:=false
static var told:=false                # he has been shown the keys once

static func by(e:InputEventMouseMotion)->Vector2:
	return Vector2(e.screen_relative.x,e.screen_relative.y*(-1. if flipped else 1.))*EACH*speed

static func take(d):
	if not d is Dictionary:return
	speed=clampf(float(d.get("speed",1.)),SPEEDS[0],SPEEDS[-1])
	flipped=bool(d.get("flipped",false))
	told=bool(d.get("told",false))
static func keep()->Dictionary:return {"speed":speed,"flipped":flipped,"told":told}

static func label()->String:return "Mouse  %d %%"%roundi(speed*100.)
static func way()->String:return "Up is down" if flipped else "Up is up"

## Two buttons, for the settings and for the pause of a room. The first goes round through the speeds, right click goes back.
static func buttons(changed:Callable)->Array:
	var a:=Button.new()
	a.focus_mode=Control.FOCUS_NONE
	a.text=label()
	a.tooltip_text="Mouse speed in 3D. Click for faster, right click for slower."
	a.gui_input.connect(func(e):
		if not e is InputEventMouseButton or not e.pressed or not e.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:return
		var near:=0
		for i in SPEEDS.size():if absf(SPEEDS[i]-speed)<absf(SPEEDS[near]-speed):near=i
		speed=SPEEDS[posmod(near+(1 if e.button_index==MOUSE_BUTTON_LEFT else -1),SPEEDS.size())]
		a.text=label()
		changed.call())
	var b:=Button.new()
	b.focus_mode=Control.FOCUS_NONE
	b.text=way()
	b.tooltip_text="Which way the mouse looks up in 3D."
	b.pressed.connect(func():
		flipped=not flipped
		b.text=way()
		changed.call())
	return [a,b]
