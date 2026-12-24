extends SceneTree
## Pip's moving face after the drawn one. -- [shots] [film]
## Checks: every form moves, each eye and brow by itself, feelings arrive eyes first, the mouth speaks and closes, it lets go for the story's own
## scenes, the final form stays behind F9, and nothing is written to the save by a preview.
var m
const FORMS:=[[1,0],[2,1],[3,2],[4,3],[5,4],[6,5],[6,6]]
func check(ok:bool,what:String):
	if not ok:
		print("FAIL ",what)
		quit(1)
		assert(false,what)
func secs(s:float):
	var to:float=m.t_time+s
	while m.t_time<to:
		m.glow=maxf(m.glow,60.)
		await process_frame
func point(at:Vector2,down:=false):
	var e:InputEvent=InputEventMouseButton.new() if down else InputEventMouseMotion.new()
	if down:
		e.button_index=MOUSE_BUTTON_LEFT
		e.pressed=true
	e.position=at
	root.push_input(e,true)
func real(wounds:int,sewn:int,runs:int):
	m.runs=runs
	m.hz.answers.merge({"group_photo":true,"fake_end":true,"story":0.},true)
	m.hz.answers.erase("m013")
	for k in ["admitted","devlog","fakeend"]:
		if not m.hz.meta.has(k):m.hz.meta.append(k)
	m.hz.answers.wounds=wounds
	m.hz.answers.sewn=sewn
	m._rebuild_faces()
func face()->Image:
	await RenderingServer.frame_post_draw
	var all:Image=root.get_texture().get_image()
	var f:float=all.get_width()/640.
	return all.get_region(Rect2i(Vector2i((m.pip_rect.position-Vector2(3,3))*f),Vector2i(int(74*f),int(74*f))))
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	var args:=OS.get_cmdline_user_args()
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.text_speed=45.
	for n in [m.arc,m.flashes,m.hiccup,m.props,m.spiral,m.friends,m.memory,m.campaign,m.clock,m.morph]:
		if n is Node:n.set_process(false)
	m.do_roll()
	while m.busy:await process_frame
	await secs(1.)
	m.alive.rng.seed=3
	if args.has("film"):await film()
	elif args.has("shots"):await shots()
	else:await checks()
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()
func checks():
	var V=m.alive
	# 0. The drawn Pip has muscles too, and a body.
	check(V.form=="drawn" and m.pip_rect.material==V.inked,"the drawn Pip moves: "+V.form)
	V.want=Vector2.ZERO
	m.say("Look at that. Look at it!","happy")
	var wide:=0.
	var high:=[9.,-9.]
	var until0:float=m.t_time+9.
	while m.t_time<until0:
		m.glow=80.
		await process_frame
		wide=maxf(wide,V.jaw)
		high=[minf(high[0],V.air),maxf(high[1],V.air)]
	check(wide>.2 and V.jaw<.03 and high[1]-high[0]>.5,"talks and breathes %.2f %s"%[wide,high])
	m.pip_rect.texture=preload("res://scripts/art.gd").pip("stare")
	m.blink_t=9.
	for k in 4:
		m.pip_rect.texture=preload("res://scripts/art.gd").pip("stare")
		await process_frame
	check(m.pip_rect.material==null,"any other picture is left alone %s %s %s %s"%[V.form,V.live,m.pip_rect.texture in m.pip_tex.values(),V.could_be()])
	m.pip_rect.texture=m.pip_tex[m.pip_expr]
	for k in 3:
		V.imitate(k,k+1)
		check(V.act!="","copies a friend")
		await secs(3.2)
		check(V.act=="","and stops")
	V.disagree()
	check(V.against.part in ["eyes","mouth"],"half a face disagrees")
	await secs(3.)
	check(V.against.is_empty(),"for one line")
	V.blink=-9.
	V.still=2.4
	await secs(1.)
	var b0:Array=[V.breath,V.gaze[0],V.lid[0]]
	await secs(.8)
	check(V.still>0. and str(b0)==str([V.breath,V.gaze[0],V.lid[0]]),"nothing moves %s %s %s"%[V.still,b0,[V.breath,V.gaze[0],V.lid[0]]])
	await secs(1.2)
	check(V.still==0.,"and then it does")
	# 1. Every form of the story.
	for i in FORMS.size():
		var f:Array=FORMS[i]
		real(f[0],f[1],[9,10,12,14,16,18,18][i])
		m.say("I'm fine. Look, I'm fine!","happy")
		var most:=0.
		var blinks:=0
		var shut:=false
		var until:float=m.t_time+9.
		while m.t_time<until:
			m.glow=80.
			await process_frame
			most=maxf(most,V.jaw)
			var now:bool=V.lid[0]<.2
			if now and not shut:blinks+=1
			shut=now
		check(V.form=="portrait" and m.pip_rect.material==V.painted,"moves %s: %s"%[f,V.form])
		check(most>.2 and V.jaw<.03 and blinks>0,"talks, closes and blinks %s jaw %.2f now %.2f blinks %d"%[f,most,V.jaw,blinks])
		check(V.has[0]==(f[1]>0) and V.has[1]==(f[0]<3 or f[1]>2),"only the eyes that are there %s %s"%[f,V.has])
	# 2. Eyes first, then brows, then the mouth.
	V.held="normal"
	await secs(2.)
	var a:Dictionary=V.p.duplicate()
	V.held="surprised"
	await secs(.12)
	var early:Dictionary=V.p.duplicate()
	await secs(2.5)
	var part:=func(k):return (early[k]-a[k])/(V.p[k]-a[k])
	print("ORDER lids %.2f brow %.2f mouth %.2f"%[part.call("lids"),part.call("lift_l"),part.call("stretch")])
	check(part.call("lids")>part.call("lift_l") and part.call("lift_l")>part.call("stretch"),"eyes, then brows, then the mouth")
	V.held="doubt"
	await secs(1.5)
	check(absf(V.p.lift_l-V.p.lift_r)>.3,"brows by themselves")
	V.held=""
	# 3. Lets go for the story's scenes.
	m.morph.busy=true
	await secs(.5)
	check(m.pip_rect.material==null and not V.on(),"lets go while Pip is being changed")
	m.morph.busy=false
	await secs(.5)
	check(V.on(),"and comes back")
	# 4. Clicking Pip uses the same muscles.
	var T=m.touch
	T.start(T.LIST.filter(func(r):return r[0]=="b_hurt")[0])
	await secs(.4)
	check(V.touch=="wince","a click reaches the face: "+V.touch)
	T.stop()
	check(V.touch=="","and lets go")
	# 5. The final form is only a preview.
	real(6,6,18)
	await secs(1.)
	check(m.morph.shed()==0 and V.form=="portrait","the last faces wait until he has pulled the others off")
	V.preview={"final":true,"after":true}
	await secs(1.)
	check(V.form=="final" and m.pip_rect.material==V.flesh,"preview")
	for d in 3:
		V.preview={"final":true,"design":d,"after":true}
		await secs(1.)
		check(m.pip_rect.material==V.heads[d],"design %d"%d)
	for id in V.ODD:
		V.preview.design=V.ODD.find(id)%3
		V.play_odd(id)
		var until:float=m.t_time+30.
		while V.odd==id and m.t_time<until:await secs(.03)
		check(V.odd=="","ends by itself: "+id)
		await secs(.3)
	V.preview={}
	await secs(.6)
	check(m.hz.answers.wounds==6 and m.hz.answers.sewn==6 and not JSON.stringify(m.hz.answers).contains("preview"),"nothing left behind")
	check(V.form=="portrait","and the story's own face is back: "+V.form)
	print("PASS alive")
func shots():
	var V=m.alive
	point(Vector2(600,330))
	var kinds:=["normal","happy","worried","sad","giggle","surprised","smirk","doubt","wince","down","sleepy","pout"]
	var all:=Image.create_empty(190*kinds.size(),190*(FORMS.size()+1),false,Image.FORMAT_RGB8)
	for y in FORMS.size()+1:
		V.preview={"wounds":FORMS[y][0],"sewn":FORMS[y][1]} if y<FORMS.size() else {"final":true}
		for x in kinds.size():
			V.held=kinds[x]
			V.blink_at=V.t+9.
			await secs(1.1 if kinds[x]!="sad" else 2.6)
			var im:Image=await face()
			im.resize(190,190,Image.INTERPOLATE_NEAREST)
			im.convert(Image.FORMAT_RGB8)
			all.blit_rect(im,Rect2i(0,0,190,190),Vector2i(x*190,y*190))
	all.save_png("user://alive.png")
	V.held=""
	all=Image.create_empty(190*8,190*V.ODD.size(),false,Image.FORMAT_RGB8)
	V.preview={"final":true,"after":true}
	for y in V.ODD.size():
		V.play_odd(V.ODD[y])
		for x in 8:
			await secs(.55)
			var im:Image=await face()
			im.resize(190,190,Image.INTERPOLATE_NEAREST)
			im.convert(Image.FORMAT_RGB8)
			all.blit_rect(im,Rect2i(0,0,190,190),Vector2i(x*190,y*190))
		V.odd=""
		V.odd_next=99.
	all.save_png("user://odd.png")
	print("PASS shots")
## Pip through the story: talking, watching the dice, being clicked. Then the final form, then what happens after it.
func film():
	var V=m.alive
	var said:=[["I'm okay! Roll! I can see fine with one.","happy"],["Does it look better? Be honest.","worried"],["I'm fixing it. Don't look yet. ...Okay. Look.","normal"],["You're still here. Good.","normal"],["I'm a bit tired. Is that allowed?","sad"],["...","blank"],["There. All better. How do I look?","happy"]]
	for i in FORMS.size():
		V.preview={"wounds":FORMS[i][0],"sewn":FORMS[i][1]}
		point(Vector2(420,300))
		await secs(.8)
		m.say(said[i][0],said[i][1])
		await secs(4.2)
		point(m.pip_rect.position+Vector2(50,30))
		await secs(1.3)
		if i in [1,3,4]:
			point(m.pip_rect.position+Vector2(40,32),true)
			await secs(2.6)
			while not m.touch.now.is_empty():await secs(.03)
		if i in [0,2,5]:
			m.rolls=3
			point(Vector2(300,300))
			m.do_roll()
			await secs(2.6)
	V.preview={"final":true,"after":false}
	point(Vector2(420,300))
	await secs(1.2)
	for l in [["Hi! I'm Pip, and these are my friends!","happy"],["Was I always this warm?","worried"],["It's okay. It's okay. I remember how to smile.","happy"]]:
		m.say(l[0],l[1])
		await secs(5.2)
	for k in ["surprised","giggle","doubt","wince","sad","content"]:
		V.held=k
		await secs(1.9)
	V.held=""
	m.say("Your turn!","happy")
	await secs(3.)
	V.preview={"final":true,"after":true}
	m.pip_expr="normal"
	for id in V.ODD:
		V.odd_next=99.
		V.play_odd(id)
		if id=="mute":m.say("I didn't say anything.","normal")
		while V.odd==id:
			await secs(.03)
			if id=="slip" and V.odd_t>6.5:point(m.pip_rect.position+Vector2(60,40))
		point(Vector2(420,300))
		await secs(1.3)
	print("PASS film")
