extends ColorRect
## The way from the dice table into a 3D room, and back. No static: he looks up from the game.
##   let_go(u)  the table loses focus, u 0 to 1. room_prep.gd shows this while the room loads
##   arrive(s)  s seconds after the room is ready: its lights take over, then it comes into focus. True when done
##   go_back(s) the same thing the other way round. True when done
## Nothing flashes and nothing is loud, so it is the same for every setting.
const LET_GO:=.65
const ARRIVE:=2.05
const RETURN:=1.5
var mat:=ShaderMaterial.new()

func setup(still:Texture2D):
	mat.shader=preload("res://scripts/rooms/crossing.gdshader")
	var image:=still.get_image()
	if image!=null and not image.is_empty():
		if not image.has_mipmaps():image.generate_mipmaps()
		still=ImageTexture.create_from_image(image)
	mat.set_shader_parameter("picture",still)
	material=mat
	size=Vector2(640,360)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	return self

func share(other):
	mat=other.mat.duplicate()
	material=mat
	size=Vector2(640,360)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	return self

func _put(d:Dictionary):
	for k in d:mat.set_shader_parameter(k,d[k])

func let_go(u:float):
	var k:=smoothstep(0.,1.,u)
	_put({"room":0.,"loose_a":k,"near_a":1.+.07*k,"light":1.-.42*k})

func arrive(s:float)->bool:
	# An eye overshoots, comes back, and only then is it sharp.
	var sharp:=smoothstep(.55,1.45,s)
	var hunt:=.16*sin(PI*smoothstep(1.32,1.98,s))
	var dip:=1.-.30*sin(PI*smoothstep(0.,.95,s))
	_put({"room":smoothstep(.05,.80,s),"loose_a":1.,"near_a":1.07+.05*smoothstep(0.,.9,s),
		"loose_b":clampf(1.-sharp+hunt,0.,1.),"near_b":1.075-.075*smoothstep(.1,2.,s),"light":lerpf(.58,1.,smoothstep(.35,1.3,s))*dip})
	return s>=ARRIVE

func go_back(s:float)->bool:
	_put({"room":1.-smoothstep(.36,.92,s),"loose_b":smoothstep(0.,.55,s),"near_b":1.+.05*smoothstep(0.,.9,s),
		"loose_a":1.-smoothstep(.72,1.42,s),"near_a":1.06-.06*smoothstep(.5,1.45,s),"light":1.-.34*sin(PI*smoothstep(0.,1.4,s))})
	return s>=RETURN
