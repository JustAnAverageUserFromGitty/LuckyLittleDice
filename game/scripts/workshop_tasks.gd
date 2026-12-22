extends RefCounted
## What Dad does on the way to the water: the work light, a drawing on the floor, the breaker,
## pinning the drawing up. On the way back, some of it has been undone.
## Dad's lines only say what he is doing. New facts about the family need the user's approval.

const ORDER := ["light","page","breaker","pin","water"]
const SPOT := {"light":Vector3(1.12,1.36,-5.78),"page":Vector3(-.95,.02,-11.35),"breaker":Vector3(-3.86,1.42,-8.7),"pin":Vector3(-.2,1.26,-21.136)}
const PROMPT := {"light":"Turn on the work light","page":"Pick up the drawing","breaker":"Reset the breaker","pin":"Pin up the drawing","water":"Pour the water","desk":"Sit down"}
const REMIND := {"light":"Work light first.","page":"Something’s on the floor by the window.","breaker":"The breaker’s on the left wall.","pin":"I’ll pin this up by the sink.","water":"Now the water."}

var h
var stage := 0
var idle := 0.0
var outage := -1.0
var undone := false
var told := false
var page: MeshInstance3D
var pinned: MeshInstance3D
var pilots := {}
var kept := []

func build(hall) -> void:
	h = hall
	h.practicals[0].light_energy = 0
	page = _sheet(false)
	page.position = SPOT.page
	page.rotation = Vector3(-PI*.5,.5,0)
	pinned = _sheet(false)
	pinned.position = SPOT.pin
	pinned.rotation.z = .05
	pinned.hide()
	pilots["light"] = _switch(SPOT.light,0.0)
	pilots["breaker"] = _switch(SPOT.breaker,PI*.5)
	_pilot("breaker",false)

func now() -> String:
	return ORDER[stage] if stage<ORDER.size() else "desk"

func ready_for_water() -> bool:
	return now() == "water"

## What E would do right now, or "".
func reach() -> String:
	var job := now()
	if job == "water":
		return job if h._near_water() else ""
	if job == "desk":
		return job if h.back and h._near_desk() and (h.warning<0 or h.warning>3.55) else ""
	if job == "pin":
		return job if h._near_water() else ""
	var to: Vector3 = SPOT[job]-h.cam.position
	var flat := Vector2(to.x,to.z)
	var look := Vector2(-sin(h.yaw),-cos(h.yaw))
	return job if flat.length()<1.75 and (flat.length()<.6 or look.dot(flat.normalized())>.55) and outage<0 else ""

func use() -> bool:
	var job := reach()
	if not job in ["light","page","breaker","pin"]:
		return false
	match job:
		"light":
			h._foley("switch_on",SPOT.light,-8)
			h.practicals[0].light_energy = .74
			_pilot("light",false)
			h.say("That’s better.")
		"page":
			h._close_sound("turn_page",-12)
			page.hide()
			outage = 0
			h.say("Another one of June’s.")
		"breaker":
			h._foley("switch_on",SPOT.breaker,-4)
			_power(true)
			_pilot("breaker",false)
			h.say("There we go.")
		"pin":
			h._foley("wood_tap",SPOT.pin,-15)
			pinned.show()
			h.say("There. With the others.")
	stage += 1
	idle = 0
	return true

func took_water() -> void:
	stage = ORDER.size()

var hint_stage:=-1
var reminders:=0
func direction()->String:
	var target:Vector3=Vector3.ZERO if h.back else SPOT.get(now(),SPOT.pin)
	var delta:Vector3=target-h.cam.position
	var local:=Vector2(delta.x,delta.z).rotated(h.yaw)
	if local.length()<1.5:
		if now()=="page":return "Look down."
		if now() in ["water","pin"]:return "Closer to the sink."
		return "Face the "+("desk" if h.back else "switch")+"."
	if local.y>absf(local.x):return "Behind me."
	if -local.y>absf(local.x)*1.8:return "Straight ahead."
	return "To my left." if local.x<0 else "To my right."

func guide():
	if h.scare>=0 or h.hushed() or h.sip>=0 or outage>=0:return
	var action:String=PROMPT[now()]
	h.say(action+". "+(direction() if reach()=="" else "Press E."),3.8)

func update(dt: float) -> void:
	if hint_stage!=stage:
		hint_stage=stage
		reminders=0
		idle=0.
	if outage>=0:
		outage += dt
		if outage>1.9:
			outage = -1
			_power(false)
			_pilot("breaker",true)
			h._foley("switch_off",SPOT.breaker,-3)
			h.say("Breaker again.")
			h.lurker.wait = minf(h.lurker.wait,2.4)  # company, while it's dark
	if not h.back:
		idle += dt
		if idle>(4.8 if stage==0 else 16.0) and h.said()=="" and reach()=="":
			idle = 0.0 if stage>0 else -11.0
			var hint:String=REMIND[now()]
			if reminders>0:hint+=" "+direction()
			elif stage==0:hint+="  [H] Hint"
			h.say(hint)
			reminders+=1
	elif not undone and h.cam.position.z>-18.6:
		undone = true
		h.practicals[0].light_energy = 0
		pinned.hide()
		# The same page, back where he found it. The door in it is open now.
		page.queue_free()
		page = _sheet(true)
		page.position = SPOT.page
		page.rotation = Vector3(-PI*.5,.5,0)
	elif undone and not told and h.cam.position.z>-5.2 and (h.warning<0 or h.warning>4.7):
		told = true
		h.say("I left that on.")
	if h.back and (h.warning<0 or h.warning>4.7) and not h._near_desk():
		idle+=dt
		if idle>13. and h.said()=="":
			h.say("Back to the desk. "+direction())
			idle=-6.
	if reach() != "":
		h.offer(PROMPT[reach()])

func _power(on: bool) -> void:
	var all: Array = h.practicals+h.lamps
	if not on:
		kept = all.map(func(l): return l.light_energy)
	for i in all.size():
		all[i].light_energy = kept[i] if on else 0.0

func _pilot(id: String, lit: bool) -> void:
	pilots[id][0].visible = lit
	pilots[id][1].light_energy = .16 if lit else 0.0

## A small metal switch box with a red pilot lamp, so it can be found in the dark.
func _switch(p: Vector3, turn: float) -> Array:
	var root := Node3D.new()
	h.view.add_child(root)
	root.position = p
	root.rotation.y = turn
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color("3b4042")
	metal.metallic = .6
	metal.roughness = .55
	for part in [[Vector3(.17,.25,.07),Vector3.ZERO],[Vector3(.03,.08,.05),Vector3(0,-.02,.05)],[Vector3(.025,1.1,.025),Vector3(0,.67,-.01)]]:
		var mesh := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = part[0]
		box.material = metal
		mesh.mesh = box
		mesh.position = part[1]
		root.add_child(mesh)
	var bulb := MeshInstance3D.new()
	var ball := SphereMesh.new()
	ball.radius = .011
	ball.height = .022
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = Color(2.6,.22,.12)
	ball.material = glow
	bulb.mesh = ball
	bulb.position = Vector3(.05,.085,.04)
	root.add_child(bulb)
	var light := OmniLight3D.new()
	light.light_color = Color("ff3b20")
	light.omni_range = .9
	light.light_energy = .16
	light.position = Vector3(.05,.09,.12)
	root.add_child(light)
	return [bulb,light]

## June's pencil drawing of a door. Pip mentions a door later, so this one is only a hint.
func _sheet(open: bool) -> MeshInstance3D:
	var door := "<path d='M72 66 L128 64 L130 196 L70 197 Z' fill='none' stroke='#3c3a42' stroke-width='3'/><circle cx='119' cy='134' r='4' fill='#3c3a42'/>"
	if open:
		door = "<path d='M72 66 L128 64 L130 196 L70 197 Z' fill='#17151b' stroke='#3c3a42' stroke-width='3'/><path d='M72 66 L42 78 L41 212 L70 197' fill='#e6dfce' stroke='#3c3a42' stroke-width='3'/><path d='M78 80 L122 100 M76 104 L124 128 M76 130 L126 152 M76 156 L127 180' stroke='#2a2730' stroke-width='5'/>"
	var svg := "<svg xmlns='http://www.w3.org/2000/svg' width='200' height='260'><rect width='200' height='260' fill='#e2dac7'/><path d='M14 200 Q60 195 100 198 T188 201' fill='none' stroke='#6b6670' stroke-width='2.5'/>"+door+"<path d='M150 44 l8 8 l-8 8 l-8 -8 z M40 40 l10 3 M38 48 l14 -2' fill='none' stroke='#7a6a52' stroke-width='2'/></svg>"
	var img := Image.new()
	img.load_svg_from_string(svg,2.0)
	img.generate_mipmaps()
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = ImageTexture.create_from_image(img)
	mat.albedo_color = Color(.56,.54,.49)  # old paper
	mat.roughness = .95
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var quad := QuadMesh.new()
	quad.size = Vector2(.23,.30)
	quad.material = mat
	var sheet := MeshInstance3D.new()
	sheet.mesh = quad
	h.view.add_child(sheet)
	return sheet
