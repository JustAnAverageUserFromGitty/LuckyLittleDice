extends RefCounted
## One track per hand. An object owns its palm markers, including their rotation.
## Move the object first, then sample both tracks with the same pausable clock.
## The caller supplies the resting pose, shoulder and bend direction in arm-parent space.
var marker:Node3D
var fingers:Vector4
var thumb:float
var spread:float

func _init(socket:Node3D,curls:Vector4,opposition:float,splay:=0.):
	marker=socket
	fingers=curls.clamp(Vector4.ZERO,Vector4.ONE)
	thumb=clampf(opposition,0.,1.)
	spread=splay

func solve(arm,rest:Transform3D,shoulder:Vector3,pole:Vector3,reach:float,close:float,lift:=.045)->bool:
	if not is_instance_valid(marker) or not marker.is_inside_tree():return false
	var parent:Node3D=arm.get_parent()
	var target:Transform3D=parent.global_transform.affine_inverse()*marker.global_transform
	target.basis=target.basis.orthonormalized()
	# Don't stretch the sleeve to compensate for a bad socket or unready actor.
	var wrist:Vector3=target*arm.model.transform*arm._above(arm.bones)*arm._rest("hand").origin
	var distance:=wrist.distance_to(shoulder)
	if distance>arm.fore+arm.upper-.004 or distance<absf(arm.fore-arm.upper)+.01:return false
	var u:=smoothstep(0.,1.,reach)
	var grip:=smoothstep(0.,1.,close)
	var at:=rest.interpolate_with(target,u)
	at.origin+=Vector3.UP*(4.*lift*u*(1.-u))
	var open:=Vector4(.14,.18,.22,.28).lerp(Vector4(.03,.04,.06,.09),u)
	arm.reach(at,shoulder,pole)
	arm.articulate(open.lerp(fingers,grip),lerpf(.16,thumb,grip),lerpf(.35,spread,grip))
	return true
