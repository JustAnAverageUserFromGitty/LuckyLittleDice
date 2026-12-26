extends Node3D
## A flat mirror for any room. It faces its own +Z, so turn the node, or put it in a hand. It is an honest mirror by default: a second camera stands
## where your reflection's eye would be and looks out through the glass, with its near plane lying exactly
## in the glass, so perspective, parallax and clipping are right from any place in the room.
## Everything strange belongs to the room, and it has only these ways of making it:
##   only_here(node) / only_there(node)   something on one side of the glass
##   remember(pose) + recall(seconds)     a reflection that comes late
##   change(point, do)                    do something in the glass while nobody can see that spot
## A light given to only_there() lights the reflected room alone.
const ROOM := 1
const THERE := 4
const HERE := 8
const LAYERS := [4,16,32,64,128,256,512,1024,2048,4096,8192,16384,32768,65536]     # one for each mirror that shows its own things
var pane := MeshInstance3D.new()
var picture := SubViewport.new()
var eye := Camera3D.new()
var face := ShaderMaterial.new()
var wide := Vector2.ONE
var cam: Camera3D
var there := THERE                # set before open(): what only this mirror shows
var deep := 9.                    # how far into the reflected room it sees
var on := true                    # false: behind a wall, nothing to draw
var past: Array = []
var waiting: Array = []
var clock := 0.

func open(to: Camera3D, size: Vector2, pixels: int) -> void:
	cam = to
	wide = size
	for bit in LAYERS: cam.cull_mask &= ~bit
	picture.size = Vector2i(pixels,roundi(pixels*size.y/size.x))
	picture.world_3d = cam.get_viewport().find_world_3d()
	picture.msaa_3d = Viewport.MSAA_2X
	picture.use_hdr_2d = true         # the room's own camera does the tone mapping, once
	picture.render_target_update_mode = SubViewport.UPDATE_DISABLED # step enables visible reflections
	add_child(picture)
	picture.add_child(eye)
	eye.current = true
	eye.cull_mask &= ~HERE
	eye.cull_mask &= ~262144      # his own legs, seen from his own eyes (own_body.gd)
	for bit in LAYERS:
		if bit!=there: eye.cull_mask &= ~bit
	eye.environment = cam.environment.duplicate()
	eye.environment.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	eye.environment.tonemap_exposure = 1.
	eye.environment.glow_enabled = false
	eye.environment.adjustment_enabled = false
	eye.rotation.y = PI
	var quad := QuadMesh.new()
	quad.size = size
	face.shader = preload("res://scripts/rooms/looking_glass.gdshader")
	face.set_shader_parameter("seen",picture.get_texture())
	face.set_shader_parameter("size",size)
	quad.material = face
	pane.mesh = quad
	pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	only_here(pane)
	add_child(pane)

## Where something in the room appears behind the glass.
func other_side(p: Vector3) -> Vector3:
	var l := global_transform.affine_inverse()*p
	return global_transform*Vector3(l.x,l.y,-l.z)

## The same, for a whole thing: a hand that comes through.
func flip(at: Transform3D) -> Transform3D:
	return global_transform*Transform3D(Basis.from_scale(Vector3(1,1,-1)),Vector3.ZERO)*global_transform.affine_inverse()*at

func step(dt: float) -> void:
	clock += dt
	var p := global_transform.affine_inverse()*cam.global_position
	var gap := maxf(.05,p.z)
	eye.global_transform = global_transform.orthonormalized()*Transform3D(Basis(Vector3.UP,PI),Vector3(p.x,p.y,-gap))
	eye.set_frustum(wide.y,Vector2(p.x,-p.y),gap,gap+deep)
	picture.render_target_update_mode = SubViewport.UPDATE_ALWAYS if on and p.z>0. and in_view() else SubViewport.UPDATE_DISABLED
	if picture.render_target_update_mode==SubViewport.UPDATE_ALWAYS: _fine_enough(p)
	for i in range(waiting.size()-1,-1,-1):
		if clock>=waiting[i].from and not visible_at(waiting[i].point,waiting[i].room):
			var what: Callable = waiting[i].what
			waiting.remove_at(i)
			what.call()

## A mirror is drawn as finely as it is seen, and no finer: the tall one on the wardrobe has more points than the whole screen, and across the room it is a hand high.
const STEPS := [.25,.35,.5,.6,.7,.85,1.]
func _fine_enough(p: Vector3) -> void:
	var off := Vector3(maxf(0.,absf(p.x)-wide.x*.5),maxf(0.,absf(p.y)-wide.y*.5),p.z).length()          # to the nearest of it
	var tall := cam.get_viewport().get_visible_rect().size.y*cam.get_viewport().scaling_3d_scale
	var needs := 1.15*wide.y*tall/(2.*tan(deg_to_rad(cam.fov*.5))*maxf(.2,off))/picture.size.y
	var now: float = picture.scaling_3d_scale
	# Finer at once. Coarser only when it is clearly enough, so that it doesn't go to and fro.
	var to := _step_for(needs)
	if to<now-.01: to = minf(now,_step_for(needs/.88))
	if absf(to-now)>.01: picture.scaling_3d_scale = to

func _step_for(needs: float) -> float:
	for k: float in STEPS:
		if k>=needs: return k
	return 1.

## Is any of the glass on screen?
func in_view() -> bool:
	for x in 5:
		for y in 3:
			if cam.is_position_in_frustum(global_transform*Vector3((x/4.-.5)*wide.x,(y/2.-.5)*wide.y,0)): return true
	return false

## Can the player see the reflection of this spot, or anything within `room` metres of it?
func visible_at(point: Vector3, room := .25) -> bool:
	var into := global_transform.affine_inverse()
	var far := other_side(point)
	var a := into*cam.global_position
	var b := into*far
	if a.z<=0. or b.z>=0.: return false
	var hit := a.lerp(b,a.z/(a.z-b.z))
	if absf(hit.x)>wide.x*.5+room or absf(hit.y)>wide.y*.5+room: return false
	var local := cam.global_transform.affine_inverse()*far
	if local.z>0.: return false
	var half := tan(deg_to_rad(cam.fov*.5))
	var size := cam.get_viewport().get_visible_rect().size
	return absf(local.y)< -local.z*half+room and absf(local.x)< -local.z*half*size.x/size.y+room

## Do something in the glass the first time that spot can't be seen.
func change(point: Vector3, what: Callable, room := .25, after := 0.) -> void:
	waiting.append({"point":point,"what":what,"room":room,"from":clock+after})

func only_here(node: Node) -> void: _layer(node,HERE)
func only_there(node: Node) -> void: _layer(node,there)
func both(node: Node) -> void: _layer(node,ROOM)

func _layer(node: Node, bits: int) -> void:
	if node is VisualInstance3D: node.layers = bits
	for n in node.find_children("*","VisualInstance3D",true,false): n.layers = bits

## A pose is {"eye": Vector3, "yaw": float, "pitch": float, "will": Dictionary}.
func remember(pose: Dictionary) -> void:
	past.append([clock,pose])
	while past.size()>2 and past[1][0]<clock-1.5: past.pop_front()

func recall(ago: float) -> Dictionary:
	var when := clock-ago
	for i in range(past.size()-1,0,-1):
		if past[i-1][0]<=when:
			var a: Dictionary = past[i-1][1]
			var b: Dictionary = past[i][1]
			var u := clampf((when-past[i-1][0])/maxf(.0001,past[i][0]-past[i-1][0]),0.,1.)
			return {"eye":a.eye.lerp(b.eye,u),"yaw":lerp_angle(a.yaw,b.yaw,u),"pitch":lerpf(a.pitch,b.pitch,u),"will":a.will if u<.5 else b.will}
	return past[0][1] if past.size()>0 else {}
