extends SceneTree
## Films for review. -- faces | designs | after     (tests/one film each, on the real table with a close look beside it)
var m
var V
var big:TextureRect
var label:Label
func secs(s:float):
	var to:float=m.t_time+s
	while m.t_time<to:
		m.glow=80.
		big.texture=m.pip_rect.texture
		big.material=m.pip_rect.material
		big.visible=V.on()
		await process_frame
func point(at:Vector2):
	var e:=InputEventMouseMotion.new()
	e.position=at
	root.push_input(e,true)
func says(t:String,feel:String,s:float,note:=""):
	if note!="":label.text=note
	m.say(t,feel)
	await secs(s)
func sweep(a:Vector2,b:Vector2,s:float):
	var to:float=m.t_time+s
	while m.t_time<to:
		point(a.lerp(b,smoothstep(0.,1.,1.-(to-m.t_time)/s)))
		await secs(.001)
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
	m.text_speed=32.
	for n in [m.arc,m.flashes,m.hiccup,m.props,m.spiral,m.friends,m.memory,m.campaign,m.clock,m.morph]:
		if n is Node:n.set_process(false)
	V=m.alive
	V.rng.seed=8
	var card:=ColorRect.new()
	card.color=Color("fff4e4")
	card.position=Vector2(444,218)
	card.size=Vector2(188,136)
	card.z_index=90
	card.mouse_filter=Control.MOUSE_FILTER_IGNORE
	m.stage.add_child(card)
	big=TextureRect.new()
	big.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	big.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	big.size=Vector2(68,68)
	big.scale=Vector2.ONE*1.5
	big.position=Vector2(43,0)
	card.add_child(big)
	label=Label.new()
	label.position=Vector2(4,102)
	label.size=Vector2(180,34)
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_constant_override("line_spacing",-2)
	label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size",16)
	label.add_theme_color_override("font_color",m.INK)
	card.add_child(label)
	m.do_roll()
	while m.busy:await secs(.02)
	V.still_next=999.
	V.against_next=999.
	V.odd_next=999.
	if args.has("faces"):await faces()
	elif args.has("designs"):await designs()
	else:await after()
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()
func acting():
	await says("Hi! You came back! Okay. Okay, I'm ready.","happy",4.2)
	await sweep(Vector2(600,300),Vector2(120,300),1.6)
	await says("...What was that?","worried",3.)
	V.held="doubt"
	await secs(1.6)
	V.held="giggle"
	await secs(1.5)
	V.held="sad"
	await secs(2.6)
	V.held="sleepy"
	await secs(1.6)
	V.held="surprised"
	await secs(1.2)
	V.held=""
func faces():
	await secs(1.)
	label.text="Drawn Pip"
	await acting()
	label.text="A friend's gesture, copied"
	V.imitate(1,1)
	await secs(2.4)
	V.imitate(0,2)
	await secs(2.8)
	label.text="Eyes that disagree"
	m.say("I'm fine! Everything's fine. Roll!","happy")
	V.against={"part":"eyes","feel":"worried","left":1.6}
	await secs(4.)
	for f in [["Stage 5",{"wounds":2,"sewn":1}],["Stage 7",{"wounds":4,"sewn":3}],["Stage 9",{"wounds":6,"sewn":5}],["Stage 10",{"wounds":6,"sewn":6}]]:
		V.preview=f[1]
		label.text=f[0]
		V.held="happy"
		m.say("It doesn't hurt. Look, it doesn't hurt!","happy")
		await secs(3.2)
		V.held="worried"
		await secs(1.6)
		V.held="down"
		await secs(1.6)
		V.held=""
		await secs(.6)
	label.text="Completely still"
	V.blink=-9.
	V.still=4.
	await secs(4.6)
	label.text="Blinks"
	for k in ["double","slow","half","apart","under"]:
		V._blink()
		V.lid_kind=k
		await secs(1.9)
func designs():
	await secs(.5)
	for d in 3:
		V.preview={"final":true,"design":d,"after":false}
		label.text=["A  The Kept Smile","B  The Hollow","C  The Portrait"][d]
		await secs(1.)
		await acting()
		await says("I like it when it's quiet. You can stay as long as you want.","normal",5.4)
		await secs(1.5)
func after():
	var show:=[[0,"kept","The smile stays"],[1,"split","Two feelings at once"],[1,"turned","The head turns. The eyes don't"],[0,"innocent","For one line, the old Pip"],[2,"skip","Moments are missing"],[0,"rewind","Crying, backwards"],[1,"reads","Reading its own words"],[2,"menu","The button that lets you leave"],[1,"counts","Goal, hands, rolls, you"],[2,"ahead","Where your hand will be"],[0,"edges","The corners of the window"]]
	for r in show:
		V.preview={"final":true,"design":r[0],"after":true}
		label.text=r[2]
		V.odd_next=999.
		if r[1]!="kept" and r[1]!="reads":await says(["Four rolls. That's plenty!","You're doing so well.","Shall we?"][r[0]],"normal",1.6)
		if r[1]=="reads":m.say("I like it when it's quiet. You can stay as long as you want.","normal")
		if r[1]=="innocent":m.say("Hi! I'm Pip! Do you want to be friends?","happy")
		V.play_odd(r[1])
		match r[1]:
			"kept":
				for w in [["Oh. That's a shame.","sad"],["I don't think anyone's coming.","worried"],["It's all right.","normal"],["You can stop now.","normal"]]:await says(w[0],w[1],2.6)
			"menu":
				await secs(4.2)
				await sweep(Vector2(320,300),Vector2(601,40),1.2)
				await secs(3.4)
				point(Vector2(320,300))
			"ahead":
				for k in 3:
					await sweep(Vector2(140,230),Vector2(500,120+k*70),1.1)
					await sweep(Vector2(500,120+k*70),Vector2(140,230),1.1)
		while V.odd!="":await secs(.05)
		await secs(.7)
