extends "res://tests/scopo_play.gd"
## F051 as pictures: the stairs from where he stands, and everything that can be different.   -s tests/stairs_look.gd -- shots places|changes|KIND [...]
func _process(_dt:float)->bool:return false

func run():
	var asked:=Array(OS.get_cmdline_user_args())
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	check(m.fears.open_room("F051",true),"opens")
	r=m.meta.hall
	while not r.visible:await process_frame
	while r.t<1.2:await process_frame
	r.title_out=-9.
	r.held_at={"at":r.cam.position,"yaw":0.,"pitch":0.,"way":Vector3.BACK}       # nobody walks, nobody comes
	r.w=-1.9
	var P=r.Place
	var see:=func(way:float,yaw:float,pitch:float,n:String,dx:=0.):
		var p:Vector3=P.on_path(way)
		r.at_=way
		r.held_at={"at":p+Vector3(dx,r.eye,-.50 if pitch<-1. else 0.),"yaw":yaw,"pitch":pitch,"way":Vector3.BACK}
		r.yaw=yaw
		r.pitch=pitch
		r.w=way-1.9
		for i in 14:await process_frame
		await shot(n)
	if asked.has("places"):
		for q in [["door",.0,PI,-.06,0.],["rule",.08,PI,-.10,0.],["over",.0,0.,-1.05,0.],["start",.0,0.,-.30,0.],["down",.06,.25,-.35,0.],["shaft",.24,-PI*.5,-1.05,.33],["up",.24,-PI*.5,.9,.33],["flight",.20,.0,-.28,0.],["window",.42,-.55,-.02,0.],["turn",.5,-PI+.5,-.2,0.],["second",.63,PI,-.22,0.],["number",.80,PI-.05,-.1,0.],["arrive",.88,PI+.35,-.02,0.]]:
			await see.call(q[1],q[2],q[3],"p_"+q[0],q[4])
	if asked.has("over"):
		# Whoever leans over the rail
		r.held_at={}
		r.at_=0.
		r.was_at=0.
		for q in [["over1",Vector3(.18,0,-.46),0.,-1.08],["over2",Vector3(-.66,0,-2.0),-PI*.5+.25,-1.08],["over3",Vector3(0,0,-.46),0.,1.05]]:
			r.cam.position=q[1]+Vector3(0,r.eye,0)
			r.was_xz=Vector2(q[1].x,q[1].z)
			r.at_=P.ring(q[1].x,q[1].z)
			r.yaw=q[2]
			r.pitch=q[3]
			r.w=-1.2 if q[0]=="over3" else r.at_-1.35
			for i in 20:await process_frame
			await shot("p_"+q[0])
		r.held_at={"at":r.cam.position,"yaw":0.,"pitch":0.,"way":Vector3.BACK}
	var kinds:Array=asked.filter(func(a):return P.CHANGES.has(a)) if not asked.has("changes") else P.CHANGES.keys()
	for k in kinds:
		r.change=k
		r.place.change(k)
		if k in ["end","up"]:await see.call(.0,0.,-1.05,"c_"+k,0.)
		else:await see.call(.27,-.16,-.20,"c_"+k,0.)
	print("SPEED ",Engine.get_frames_per_second())
	print("PASS stairs look")
	quit()
