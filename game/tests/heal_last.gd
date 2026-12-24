extends SceneTree
## The last piece of Pip's face heals like the others: -s tests/heal_last.gd -- last | old | rest | steps | shed 1-3 [shots]
## last: it is torn off, he wraps it, the bandage comes off and everything on it moves again. old: a save in which it stayed open.
## shed: he pulls his whole face off, and the first, second or third of the last three is underneath, moves, and stays after loading.
## rest: at the last stage the pieces that are left still come, but not straight after each other.
var m
func check(ok:bool,what:String):
	if ok:return
	print("FAIL ",what)
	quit(1)
	assert(false,what)

func settle():
	for k in 4:await process_frame
	var n:=0
	while m.morph.busy and n<9000:
		n+=1
		await process_frame
	check(not m.morph.busy,"it never ends")

func next_round():
	m.round_n+=1
	await settle()

func shed(k:int):
	var mo=m.morph
	m.hz.answers.merge({"wounds":6,"sewn":6,"shed":k,"group_photo":true,"ended":"june"},true)
	m._rebuild_faces()
	for n in 30:await process_frame
	var shots:="shots" in OS.get_cmdline_user_args()
	mo.any_stage=true
	mo.tear_next()
	check(mo.busy,"it begins")
	var f:=0
	var most:=0
	while mo.busy and f<2400:
		f+=1
		most=maxi(most,mo.chunks.size())
		if shots and f%9==0:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg("user://shed_%04d.jpg"%f)
		await process_frame
	check(not mo.busy,"it ends")
	mo.any_stage=false
	check(mo.shed()==k+1 and most==1,"the next face, and the old one on the table: %d, %d"%[mo.shed(),most])
	for n in 40:await process_frame
	print("AFTER wounds ",mo.wounds()," shed ",mo.shed()," busy ",mo.busy," away ",m.alive.away()," endings ",m.endings.active," title ",m.menus.title.visible," false normal ",m.arc.false_normal," changed ",m.pip_changed())
	for q in mo.limbs:check(not is_instance_valid(q[0]) or (q[0].global_position+q[0].pivot_offset).distance_to(m.pip_rect.global_position+m.pip_rect.size*.5)>44.,"his hand has let go of the face")
	check(m.alive.form=="final" and m.alive.design()==k and m.pip_rect.material==m.alive.head(k),"it moves: %s %d"%[m.alive.form,m.alive.design()])
	check(m.pip_tex["happy"].get_width()==136,"and has a picture of its own")
	var title=preload("res://scripts/title_portrait.gd").face({"horror":{"answers":m.hz.answers}})
	check(int(title.get_meta("shed",0))==k+1,"the start screen knows it")
	print("PASS shed ",k+1," in ",snappedf(f/30.,.1)," s")
	quit()

func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	var how:String=OS.get_cmdline_user_args()[0]
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.hz=m.Horror.new()
	for e in m.meta.EVENTS:m.hz.meta.append(e["id"])
	m.hz.meta.append_array(["admitted","fakeend","devlog"])
	m.hz.answers.merge({"group_photo":true,"fake_end":true,"rip_stage":10,"wounds":5,"sewn":5,"story":80.,"ended":"kind"},true)
	m.clock.data(m.hz.answers,80).merge({"story":80,"credit":80.,"clears":20},true)
	m.runs=9
	m.new_run()
	if not m.hz.meta.has("devlog"):m.hz.meta.append("devlog")
	m._rebuild_faces()
	check(m.arc_stage()==10,"the last stage, not %d: %s %s, photo %s"%[m.arc_stage(),m.hz.answers.get("m013"),m.hz.meta.has("admitted"),m.hz.answers.get("group_photo")])
	await settle()
	m.friends.queue.clear()
	var mo=m.morph
	mo.test_hold=1
	if how=="rest":
		var a:Dictionary=m.hz.answers
		check(m.clock.face_due(a,10),"a save from before is not kept waiting")
		a.face_rest=20
		check(not m.clock.face_due(a,10),"not straight after the last one healed")
		a.m013.clears=24
		check(m.clock.face_due(a,10),"four rounds later")
		a.merge({"wounds":6,"sewn":5},true)
		check(not m.clock.face_due(a,10),"the sixth has to heal")
		a.merge({"sewn":6,"face_rest":24},true)
		check(not m.clock.face_due(a,10),"and he keeps that face for a while")
		a.m013.clears=28
		check(m.clock.face_due(a,10),"then the whole of it")
		a.shed=3
		check(not m.clock.face_due(a,10),"and after the third nothing more")
		a.erase("shed")
		a.merge({"wounds":2,"sewn":2,"rip_stage":7},true)
		check(not m.clock.face_due(a,7) and m.clock.face_due(a,8),"before that, one for every stage, as it was")
		print("PASS rest")
		quit()
		return
	if how=="steps":                         # what the button in F9 does, pressed until nothing is left
		var did:=[]
		for press in 8:
			mo.next_step()
			var f:=0
			while (mo.busy or m.scene()) and f<3000:
				f+=1
				await process_frame
			for n in 20:await process_frame
			did.append("%d/%d%s/%d"%[mo.wounds(),mo.sewn(),"w" if mo.wrapped() else "",mo.shed()])
		print("STEPS ",did)
		check(did.slice(0,6)==["6/5/0","6/5w/0","6/6/0","6/6/1","6/6/2","6/6/3"] and did[7]=="6/6/3","piece, bandage, healed, and three faces: %s"%[did])
		print("PASS steps")
		quit()
		return
	if how=="shed":
		await shed(int(OS.get_cmdline_user_args()[1])-1)
		return
	if how=="last":
		mo.any_stage=true
		mo.tear_next()
		check(mo.busy,"it begins")
		await settle()
		mo.any_stage=false
	else:
		m.hz.answers.merge({"wounds":6,"sewn":5,"wrapped":false,"wrap_due":[]},true)
		m.new_run()
	check(mo.wounds()==6 and (mo.sewn()==5 or how=="old"),"open: %d of %d"%[mo.sewn(),mo.wounds()])
	var rounds:=0
	while mo.sewn()<6 and rounds<3:
		if how=="last" or rounds>0:await next_round()
		else:await settle()
		rounds+=1
		print("ROUND ",rounds,": wrapped ",mo.wrapped(),", healed pieces ",mo.sewn())
	check(mo.sewn()==6 and not mo.wrapped(),"healed")
	for k in 40:await process_frame
	check(m.alive.has==[true,true,true],"both eyes and the mouth move again")
	var mouth:={}
	for e in ["happy","worried","sad"]:
		m.alive.against={}                    # (not the moment for half a face to feel something else)
		m.alive.against_next=99.
		m.pip_expr=e
		for k in 40:
			m.pip_expr=e                       # (he may start a line of his own meanwhile)
			m.pip_rect.texture=m.pip_tex[e]
			await process_frame
		mouth[e]=snappedf(m.alive.p.smile,.01)
		if DisplayServer.get_name()!="headless":
			await RenderingServer.frame_post_draw
			var im:=root.get_texture().get_image()
			var z:=im.get_width()/640.
			im.get_region(Rect2i(int(6*z),int(12*z),int(76*z),int(76*z))).save_png("user://healed_%s.png"%e)
	check(mouth.happy>.3 and mouth.worried<-.15 and mouth.sad<-.15 and mouth.worried!=mouth.sad,"three feelings, three mouths: %s"%[mouth])
	await next_round()
	check(mo.sewn()==6 and not mo.wrapped() and mo.wounds()==6,"and it stays healed")
	print("PASS ",how,", healed after ",rounds," rounds")
	quit()
