extends SceneTree
## Clicking Pip: never a picture, no words twice, nothing twice within five, a good share of silence, the buttons always work, and it survives a save.
## Also: every pause in a line has its own length, and repeating a button costs you nothing. -- [shots] [film]
var m
var log_:=[]
func check(ok:bool,what:String):
	if not ok:
		print("FAIL ",what)
		quit(1)
		assert(false,what)
func point(at:Vector2):
	var e:=InputEventMouseMotion.new()
	e.position=at
	root.push_input(e,true)
func click(at:Vector2):
	m.pokes.clear()                       # five quick ones may start the itching when the story has it due: itch_test covers that
	point(at)
	for down in [true,false]:
		var e:=InputEventMouseButton.new()
		e.button_index=MOUSE_BUTTON_LEFT
		e.pressed=down
		e.position=at
		root.push_input(e,true)
func secs(s:float):
	var to:float=m.t_time+s
	while m.t_time<to:
		m.glow=maxf(m.glow,60.)                # nobody is playing: the run would end by itself
		await process_frame
func stage(runs:int):
	m.runs=runs
	m.hz.answers.merge({"group_photo":true,"fake_end":true,"story":0.},true)
	m.hz.answers.erase("m013")
	for k in ["admitted","devlog","fakeend"]:
		if not m.hz.meta.has(k):m.hz.meta.append(k)
	m._rebuild_faces()
func picture()->bool:return m.album.visible or m.meta.breaking or m.staring or is_instance_valid(m.meta.photo) or m.meta.blocking()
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
	m.morph.set_process(false)
	for n in [m.arc,m.flashes,m.hiccup,m.props,m.spiral,m.friends,m.memory,m.campaign,m.clock]:
		if n is Node:n.set_process(false)     # only this is being looked at
	m.do_roll()
	while m.busy:await process_frame
	await secs(1.5)
	if args.has("hands"):
		await hands()
		await preload("res://tests/finish_audio.gd").drain(m)
		quit()
		return
	if args.has("film"):
		await film()
		await preload("res://tests/finish_audio.gd").drain(m)
		quit()
		return
	var T=m.touch
	var Beats=load("res://scripts/beats.gd")
	# 1. Pauses.
	var all:={}
	for l in [["Oh, no. I forgot to count them.","worried"],["Yay! We did it! Again!","happy"],["...I think so, yes.","blank"],["It's late. You should go, I'm sorry.","sad"]]:
		var b:Dictionary=Beats.of(l[0],l[1],45.)
		print("PAUSE ",l[0]," ",b.values().map(func(v):return snappedf(v,.01)))
		for v in b.values():all[snappedf(v,.01)]=true
		check(Beats.of(l[0],l[1],45.)==b,"the same line always breathes the same way")
	check(all.size()>=6,"pauses differ: %d"%all.size())
	check(Beats.of("Oh, no. Yes.","sad",9999.).is_empty(),"instant text waits for nothing")
	var same:="Well. I see. Okay."
	check(Beats.of(same,"sad",45.).values()[0]>Beats.of(same,"happy",45.).values()[0]*1.8,"sad is slower than happy")
	# 2. A hundred clicks, through four parts of the story.
	var P:Vector2=m.pip_rect.position+Vector2(34,30)
	var last:=[]
	var silent:=0
	var lines:={}
	var words:=0
	for s in [[2,"A"],[8,"B"],[12,"C"],[18,"D"]]:
		stage(s[0])
		check(T.stage()==s[1],"stage "+s[1]+" is "+T.stage()+" at %d"%m.arc_stage())
		for i in 25:
			m.hands=1 if i%7==5 else 3
			m.score=int(m.target*.8) if i%5==3 else 0
			click(P+Vector2((i*13)%25-12,(i*7)%21-10))
			if i%9==8:
				for k in 5:
					await secs(.18)
					click(P)
			await secs(.1)
			check(not m.scene(),"no scene from a click: %s %s at run %d click %d, %s"%[[m.morph.busy,m.friends.busy,m.memory.active,m.meta.blocking(),m.spiral.active,m.arc.busy,m.props.visiting,m.smack.active,m.album.visible,m.offer.active,m.puppet.active,m.endings.active],log_.slice(-2),m.runs,i,m.bubble_lbl.text])
			if not T.now.is_empty():
				var id:String=T.now[0]
				check(not last.has(id),"came back too soon: "+id)
				last.append(id)
				if last.size()>5:last.pop_front()
				log_.append(id)
				if T.said=="":silent+=1
				else:
					words+=1
					check(not lines.has(id) or id.ends_with("_grab"),"the same words twice: "+id)      # "Yeet!" comes with every throw: the user asked for it
					lines[id]=true
			check(not picture(),"a picture or a stare came from a click")
			check(not m.roll_btn.disabled or m.rolls<=0,"the buttons stay")
			var until:float=m.t_time+30.
			while not T.now.is_empty() and m.t_time<until:await secs(.03)
			check(T.now.is_empty(),"it ends by itself: "+str(log_[-1]))
			await secs(.3)                 # (the next frame gives Pip back, and the dent springs out)
			check(absf(m.pip_rect.rotation)<.01 and absf(m.pip_rect.position.x-12.)<.01 and T.paws.is_empty(),"Pip is put back: %s turn %.3f at %s paws %d"%[log_[-1],m.pip_rect.rotation,m.pip_rect.position,T.paws.size()])
			await secs(6. if i%2 else 1.)
	var kinds:={}
	for id in log_:kinds[id]=kinds.get(id,0)+1
	print("TOUCH ",log_.size()," reactions, ",kinds.size()," different, ",silent," silent, ",words," spoken")
	check(log_.size()>=60 and kinds.size()>=40 and silent>=log_.size()*.35,"enough of them")
	# 3. Rolling ends it at once.
	stage(8)
	m.hands=3
	m.rolls=3
	await secs(70.)
	click(P)
	await secs(.2)
	check(not T.now.is_empty(),"answers: phase %s scene %s table %s last %s stage %s"%[m.phase,m.scene(),T.at_table(),T.book().last,T.stage()])
	m.say("Something important.","normal")
	await secs(.2)
	if not T.now.is_empty() and not T.said=="":check(false,"gives way to a line")
	T.stop()
	# 4. The same buttons, over and over, for six runs.
	var shown:=0
	for r in 6:
		m.runs=18+r
		m.meta.rep_next=0.
		for base in ["roll","reroll","score:pair","hold:2"]:
			for i in 30:
				m.meta.rep_next=0.
				m.meta.repeat(base)
				if picture():
					shown+=1
					check(not m.staring,"playing never brings the stare")
					var until:float=m.t_time+12.
					while picture() and m.t_time<until:await process_frame
					await secs(1.)
	print("REPEAT pictures in six runs of mashing: ",shown)
	check(shown==3,"each of the three once, none lost")
	# 5. The save remembers.
	m._save()
	var book:Dictionary=m.hz.answers.touch.duplicate(true)
	m._load()
	check(m.hz.answers.touch.seen.size()==book.seen.size() and m.hz.answers.touch.last==book.last,"remembered")
	print("PASS touch")
	if args.has("shots"):await shots()
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()
func shots():
	var T=m.touch
	stage(2)
	m.hz.answers.wounds=0
	m._rebuild_faces()
	var F=load("res://scripts/pip_faces.gd")
	var all:=Image.create_empty(34*8*5,34*2*5,false,Image.FORMAT_RGBA8)
	var i:=0
	for k in F.FACES:
		var im:Image=F.get_it(k).get_image()
		im.resize(170,170,Image.INTERPOLATE_NEAREST)
		all.blit_rect(im,Rect2i(0,0,170,170),Vector2i(i%8*170,i/8*170))
		i+=1
	all.save_png("user://faces.png")
	var done:={}
	var n:=0
	for r in T.LIST:
		if not r[1].contains("A") and not r[1].contains("C"):continue
		if done.has(r[4]+r[1]):continue
		done[r[4]+r[1]]=true
		stage(2 if r[1].contains("A") else 12)
		point(m.pip_rect.position+Vector2(52,30))
		T.stop()
		T.start(r)
		for k in 3:
			await secs(T.long*[.2,.3,.3][k])
			await RenderingServer.frame_post_draw
			var f:float=root.get_texture().get_image().get_width()/640.
			root.get_texture().get_image().get_region(Rect2i(Vector2i(0,0),Vector2i(int(220*f),int(100*f)))).save_png("user://g_%02d_%s_%d.png"%[n,r[0],k])
		T.stop()
		n+=1
## A hand clicking Pip, in four parts of the story. Pip chooses; nothing is picked for the camera.
func film():
	var T=m.touch
	T.rng.seed=5
	for s in [[2,9],[8,7],[12,6],[18,5]]:
		stage(s[0])
		T.spoke.clear()
		m.say("Your turn!" if s[0]==2 else "...","normal")
		await secs(1.6)
		for i in s[1]:
			m.hands=1 if i==5 else 3
			m.score=int(m.target*.8) if i==3 else 0
			var P:Vector2=m.pip_rect.position+Vector2(34,32)+Vector2(T.rng.randf_range(-16,16),T.rng.randf_range(-12,14))
			for k in (5 if i==4 else 1):
				click(P)
				await secs(.16)
			while not T.now.is_empty():await secs(.03)
			if i%3==1:T.spoke.clear()
			await secs([.7,1.2,.4,.9][i%4])
	print("PASS film")

## Every way it holds its paws, drawn at each of the five stages of its body. One picture each.
func hands():
	var T=m.touch
	root.size=Vector2i(1280,720)
	for level in 5:
		stage([2,8,12,14,18][level])
		m.pip_detail=level
		m._rebuild_faces()
		for want in ["wave","press","guard","rub"]:
			for r in T.LIST:
				if r[4]!=want:continue
				m.pip_detail=level
				T.start(r,true)
				await secs(T.gesture_length*.45)
				check(T.arms.size()==T.paws.size(),"one arm for each paw: %s"%want)
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("user://look_%d_%s.png"%[level,want])
				T.stop()
				await secs(.4)
				break
	print("PASS hands")
