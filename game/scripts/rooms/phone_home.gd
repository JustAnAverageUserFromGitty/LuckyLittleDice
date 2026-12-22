extends RefCounted
## The way back from a 3D room to the dice: the dark in the pit rises until it is over his head, he calls for help on his phone, Pip
## answers, and the game starts up on it, on the very table he left. The last frame is the room's own picture of that table, so
## nothing in the dice game has to be put back. A room with arms (worker.gd) makes one, then start() and frame(dt); it ends the room.
const SCREEN:=Vector2(.1280,.0720)
const BLACK:=4.5
const WAKE:=5.9
const DIAL:=[7.05,7.5,7.95]
const CALL:=8.7
const PICK:=12.6
const TURN:=18.9
const BOOT:=19.8
const TABLE:=22.2
const PUSH:=22.5
const END:=26.1
const FAR:=Vector3(0,3000,0)
const REACH:={"raise":1.,"grip":.3,"tips":Vector3(-.70,.52,-.48),"top":Vector3(.25,.62,.74),"back":.083,"over":.040,"across":.052,"fingers":.50,"thumb":.45,"point":true}
var h
var u:=-1.
var slow:=1.
var dark:=MeshInstance3D.new()
var cover:=TextureRect.new()
var done:={}
var phone:=Node3D.new()
var glow:=OmniLight3D.new()
var port:=SubViewport.new()
var call_page:=Control.new()
var boot_page:=Control.new()
var number:=Label.new()
var status:=Label.new()
var pip:=TextureRect.new()
var button:=ColorRect.new()
var bar:=ColorRect.new()
var table:=TextureRect.new()

func build(room):
	h=room
	slow=1.15 if h.soft else 1.
	var m:=ShaderMaterial.new()
	m.shader=preload("res://scripts/rooms/pit_dark.gdshader")
	m.render_priority=127             # over every lamp's glow as well
	dark.mesh=QuadMesh.new()
	dark.material_override=m
	dark.extra_cull_margin=16000.
	dark.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dark.hide()
	h.cam.add_child(dark)
	dark.position.z=-1.
	cover.texture=h.picture
	cover.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	cover.size=Vector2(640,360)
	cover.mouse_filter=Control.MOUSE_FILTER_IGNORE
	cover.hide()
	h.add_child(cover)
	_phone()
	_page()
	_game()

func _part(mesh:Mesh,stuff:Material,at:=Vector3.ZERO)->MeshInstance3D:
	var n:=MeshInstance3D.new()
	n.mesh=mesh
	n.material_override=stuff
	n.position=at
	phone.add_child(n)
	return n

func _phone():
	h.view.add_child(phone)
	phone.hide()
	var shell:=StandardMaterial3D.new()
	shell.albedo_color=Color("15171b")
	shell.metallic=.4
	shell.roughness=.35
	var w:=SCREEN.x+.014
	var t:=SCREEN.y+.006
	var r:=.009
	for b in [Vector3(w-2*r,t,.0078),Vector3(w,t-2*r,.0078)]:
		var box:=BoxMesh.new()
		box.size=b
		_part(box,shell)
	for x in [-1,1]:
		for y in [-1,1]:
			var c:=CylinderMesh.new()
			c.top_radius=r
			c.bottom_radius=r
			c.height=.0078
			_part(c,shell,Vector3(x*(w*.5-r),y*(t*.5-r),0)).rotation.x=PI/2
	port.size=Vector2i(1920,1080)
	port.size_2d_override=Vector2i(640,360)
	port.size_2d_override_stretch=true
	port.render_target_update_mode=SubViewport.UPDATE_DISABLED
	h.add_child(port)
	var lit:=StandardMaterial3D.new()
	lit.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	lit.albedo_texture=port.get_texture()
	lit.disable_fog=true
	var glass:=QuadMesh.new()
	glass.size=SCREEN
	_part(glass,lit,Vector3(0,0,.0041))
	phone.add_child(glow)
	glow.position=Vector3(0,0,.11)
	glow.light_color=Color("cfe0ff")
	glow.omni_range=.9
	glow.omni_attenuation=.9
	glow.light_energy=0.

func _text(into:Control,n:Label,words:String,at:Vector2,room:Vector2,tall:int,tone:String,font:Font=ThemeDB.fallback_font)->Label:
	n.text=words
	n.position=at
	n.size=room
	n.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	if font:n.add_theme_font_override("font",font)
	n.add_theme_font_size_override("font_size",tall)
	n.add_theme_color_override("font_color",Color(tone))
	into.add_child(n)
	return n

func _block(into:Control,n:ColorRect,tone:String,at:Vector2,room:Vector2):
	n.color=Color(tone)
	n.position=at
	n.size=room
	into.add_child(n)

## The phone's own page, 360 x 640, upright while he holds it upright.
func _page():
	var back:=Control.new()
	port.add_child(back)
	_block(back,ColorRect.new(),"0b0d12",Vector2.ZERO,Vector2(640,360))
	port.add_child(call_page)
	call_page.rotation=-PI/2          # his left hand is under it when he turns it over
	call_page.position=Vector2(0,360)
	_text(call_page,Label.new(),"3:07",Vector2(10,14),Vector2(80,24),17,"c9ced8")
	_text(call_page,Label.new(),"Emergency calls only",Vector2(170,15),Vector2(180,24),14,"8c93a0")
	_text(call_page,number,"",Vector2(0,96),Vector2(360,70),50,"f2f4f8")
	_text(call_page,status,"",Vector2(0,166),Vector2(360,30),18,"9aa2b0")
	for i in 12:_text(call_page,Label.new(),"123456789*0#"[i],_key(i)-Vector2(40,27),Vector2(80,54),32,"dfe3ea").set_meta("key",true)
	_block(call_page,button,"2fae5b",Vector2(110,530),Vector2(140,52))
	pip.texture=h.game.pip_tex["happy"]
	pip.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	pip.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	pip.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pip.size=Vector2(230,230)
	pip.position=Vector2(65,660)
	call_page.add_child(pip)

func _key(i:int)->Vector2:return Vector2(100+(i%3)*80,277+(i/3)*62)

## The game, starting.
func _game():
	boot_page.hide()
	port.add_child(boot_page)
	_block(boot_page,ColorRect.new(),"1b1526",Vector2.ZERO,Vector2(640,360))
	var small:=pip.duplicate()
	small.size=Vector2(96,96)
	small.position=Vector2(272,78)
	boot_page.add_child(small)
	boot_page.theme=h.way_in._theme(h.game.goal_lbl)
	_text(boot_page,Label.new(),"Lucky Little Dice",Vector2(0,186),Vector2(640,60),48,"ffc2d4",null)
	_block(boot_page,ColorRect.new(),"3a2f4c",Vector2(220,268),Vector2(200,10))
	_block(boot_page,bar,"9be3c1",Vector2(220,268),Vector2(0,10))
	table.texture=h.picture
	table.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	table.size=Vector2(640,360)
	table.hide()
	port.add_child(table)

func start():
	if u>=0.:return
	u=0.
	dark.show()
	h.forced=2.6                      # he looks where it comes from
	h.ring("rise",h.cam.position,-9. if h.soft else -3.,1./slow)

func once(id:String,at:float)->bool:
	if done.has(id) or u<at:return false
	done[id]=true
	return true

func skip():
	if u>=WAKE and u<TURN:u=TURN

func frame(dt:float):
	u+=dt/slow
	_rise()
	if u<BLACK:return
	if once("away",BLACK):_leave()
	if once("look",BLACK+.5):h.say("My phone.",1.6)
	_call()
	_hold()
	_boot()
	_see()
	if u>=END:h._finish("completed")

## From the bottom up: row after row of lamps, the landings, the rail, his hands, his eyes. Quick where it is far, slow where it is near.
func _rise():
	if u>=BLACK:
		dark.hide()
		return
	var k:=clampf(u/(BLACK-.1),0.,1.)
	var level:=lerpf(-95.,-2.,1.-pow(1.-minf(1.,k/.62),1.8)) if k<.62 else lerpf(-2.,h.cam.global_position.y+.35,smoothstep(0.,1.,(k-.62)/.38))
	(dark.material_override as ShaderMaterial).set_shader_parameter("level",level)
	h.dark_below=maxf(h.dark_below,level-2.)

func _leave():
	h.cam.transform=Transform3D(Basis.IDENTITY,FAR)
	h.cam.fov=63.
	h.cam.near=.02
	var env:Environment=h.cam.environment
	env.background_color=Color.BLACK
	env.fog_enabled=false
	env.ambient_light_energy=.02
	h.torch.hide()
	h.lens.material.set_shader_parameter("abyss",0.)
	port.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	phone.show()

func _pip(words:String,seconds:float):
	h.say(words,seconds)
	for i in int(words.length()/3.):h._later(i*.075,func():h.game.sfx.play("blip",-9.))

func _call():
	for i in 3:
		if once("key%d"%i,DIAL[i]+.12):
			number.text+="911"[i]
			h.ring("key",phone.position,-20.)
	if once("dial",CALL+.12):
		status.text="Calling..."
		button.color=Color("c43a34")
		for k in call_page.get_children():
			if k.has_meta("key"):k.hide()
	for i in 2:
		if once("ring%d"%i,CALL+.5+i*2.):h.ring("ringback",phone.position,-21.,1.)
	if once("pick",PICK):h.ring("pickup",phone.position,-13.)
	if u>PICK and u<TURN:status.text="00:%02d"%int(u-PICK)
	if u>=TURN:return
	if once("help",PICK+.45):h.say("I need somebody out here. Please.",2.2)
	if once("who",PICK+2.9):_pip("I'm somebody!",1.7)
	if once("turn",PICK+4.7):_pip("It's your turn.",2.)
	# Pip comes up over the edge of the screen, looks, and then fills it.
	var rise:=smoothstep(PICK+1.3,PICK+2.2,u)*.42+smoothstep(PICK+2.7,PICK+3.0,u)*.58
	pip.position.y=lerpf(660.,300.,rise)+3.*sin(u*2.6)*rise
	button.modulate.a=1.-smoothstep(PICK+1.2,PICK+1.5,u)

func _boot():
	if once("boot",BOOT):
		call_page.hide()
		boot_page.show()
		h.game.sfx.play("pop",-8.)
	if boot_page.visible:bar.size.x=200.*floorf(8.*smoothstep(BOOT+.3,TABLE-.2,u))/8.
	if once("table",TABLE):
		boot_page.hide()
		table.show()

## Where the phone is, in front of his eyes. Upright in his left hand, then over on its side.
func _hold():
	var up:=smoothstep(WAKE,WAKE+.9,u)
	var over:=smoothstep(TURN,TURN+.85,u)
	var still:=1.-smoothstep(PUSH,END-.8,u)
	var at:=Vector3(-.012,-.004,-.215).lerp(Vector3(0,.008,-.190),over)+Vector3(.05,-.30,.05)*(1.-up)
	at+=Vector3(.0022*sin(u*1.7)+.0009*sin(u*31.)*(1.-over),.0030*sin(u*1.2)+.0008*sin(u*27.)*(1.-over),0)*still
	# A knock from each key, as a held thing gives.
	for k in DIAL+[CALL]:at.z-=.0035*sin(PI*clampf((u-k-.08)/.16,0.,1.))
	var tilt:=Basis.from_euler(Vector3(lerpf(-.22,0.,over),lerpf(.06,0.,over),lerpf(.05-PI/2,0.,over)-.12*sin(PI*over)))
	phone.transform=Transform3D(tilt,FAR+at)
	glow.light_energy=.035*smoothstep(WAKE+.1,WAKE+.5,u)
	var b:=phone.basis
	# The left hand lies across the back of it and goes where it goes.
	h.holds[-1]={"aim":phone.transform*Vector3(.014,-.004,-.004),"raise":smoothstep(WAKE-.1,WAKE+.3,u),"grip":1.,"tips":b*Vector3(-.30,.95,-.13),"top":-b.z,"back":.052,"over":.036,"fingers":.085,"thumb":.16,"point":true}
	if u<DIAL[0]-.9 or u>CALL+.5:return
	var aim:=phone.transform*Vector3(.03,.01,.045)
	for k in DIAL+[CALL]:
		var f:float=u-k
		var near:=smoothstep(-.34,-.04,f)*(1.-smoothstep(.22,.40,f))
		if near<=0.:continue
		var key:=Vector2(180,556) if k==CALL else _key(8 if k==DIAL[0] else 0)
		var on:=phone.transform*Vector3(SCREEN.x*(key.y/640.-.5),SCREEN.y*(key.x/360.-.5),.004)
		aim=aim.lerp(on+b.z*.022*(1.-sin(PI*clampf((f+.02)/.26,0.,1.))),near)
	var r:=REACH.duplicate()
	r.aim=aim
	h.holds[1]=r

## The last move: the screen comes up until there is nothing else, and then it is not a phone.
func _see():
	var k:=smoothstep(PUSH,END-.5,u)
	var near:=phone.transform*Transform3D(Basis.IDENTITY,Vector3(0,0,.0041+SCREEN.y*.5/tan(deg_to_rad(31.5))))
	h.cam.transform=Transform3D(Basis.IDENTITY,FAR).interpolate_with(near,k)
	h.lens.material.set_shader_parameter("amount",1.-smoothstep(PUSH,END-.9,u))
	h.lens.material.set_shader_parameter("gain",1.)
	cover.visible=u>END-.5
	cover.modulate.a=smoothstep(END-.5,END-.15,u)
