extends SceneTree
## Ordinary actions only, with onboarding already skipped. Stop at an encounter or unanswered prompt.
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	call_deferred("run")

func run():
	var m=load("res://main.tscn").instantiate()
	m.save_path="user://test_save.json"
	m.skip_menu=true
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.seen_shop=true
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.skip_menu=false
	assert(not m.clock.enabled and not m.clock.marco and not m.clock.dive)
	var study:=OS.get_cmdline_user_args().has("study")
	if OS.get_cmdline_user_args().has("trial"):
		preload("res://scripts/rooms/room.gd").leave_mouse=true
		m.clock.focused=true
	if study:
		m.clock.focused=true # Headless display does not send a focus-in event.
		m.campaign.configure(true)
	await drive(self,m)
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()

static func drive(tree:SceneTree,m,pilot=null):
	var study:bool=m.campaign.enabled
	var trial:=OS.get_cmdline_user_args().has("trial")
	var intro:=OS.get_cmdline_user_args().has("intro")
	var cadence:=12
	if intro:cadence=6 if "fast" in OS.get_cmdline_user_args() else (30 if "slow" in OS.get_cmdline_user_args() else 15)
	var first_face:=-1.
	var first_room:=-1.
	var before_visit:=[]
	var seconds:=0.
	var admission:=-1.
	var last_room:=0
	var extended:bool=study and ("extended" in OS.get_cmdline_user_args() or pilot!=null)
	seed(42644)
	var last:=0
	var scored:int=m.campaign.report().hands if study else 0
	var retries:=0
	var best:=1
	var elapsed:=0
	var previous:=0
	var average:=OS.get_cmdline_user_args().has("average")
	var careful:=OS.get_cmdline_user_args().has("keep")
	var settle:=OS.get_cmdline_user_args().has("settle")
	var cleared:=false
	var visited:=false
	for frame in (54000 if extended else 21600):
		await tree.process_frame
		if trial:
			seconds+=m.get_process_delta_time()
			if admission<0 and m.hz.meta.has("admitted"):admission=seconds
			if first_face<0 and m.morph.wounds()>0:first_face=seconds
			if is_instance_valid(m.meta.hall):
				# Room.start awaits a board snapshot before its viewport and foley exist.
				if not m.meta.hall.visible:
					if not RenderingServer.render_loop_enabled:RenderingServer.force_draw(false)
					continue
				if not m.meta.hall.view.is_inside_tree():continue
				if first_room<0:
					first_room=seconds
					if intro:
						var data:Dictionary=m.campaign.data()
						print("INTRO %.2fs hands %d friends %s photo at %d run %d round %d stage %d"%[seconds,data.opening_hands,data.opening_friends,data.photo_hand,m.played_runs(),m.round_n,m.arc_stage()])
						assert(data.opening_hands>=12 and data.opening_hands>=data.photo_hand+3 and data.opening_friends.size()>=2)
						assert(first_face<0 and data.seconds<data.due)
				if last_room!=m.meta.hall.get_instance_id():
					last_room=m.meta.hall.get_instance_id()
					m.meta.hall.call_deferred("leave",false)
				continue
			if intro and not before_visit.is_empty():
				assert(before_visit==[m.cur,m.held,m.score,m.rolls,m.hands,m.round_n,m.coins,m.phase])
				print("PASS first visit returned unchanged board, rolled ",m.cur[0]>=0)
				before_visit.clear()
			if seconds>=900 or (first_room>=0 and first_face>=0 and not m.scene()):break
		if frame%cadence!=0:continue
		elapsed=frame
		if m.arc_stage()!=previous:
			previous=m.arc_stage()
			print("stage ",previous," run ",m.played_runs()," round ",m.round_n," hands ",scored)
		if not trial and (is_instance_valid(m.meta.hall) or (m.meta._hall_due() and not study)):
			print("Workshop entry eligible ",m.round_n)
			break
		if m.srun()>=12 and not cleared:
			cleared=true
			print("Before rest ",m.srun()," admitted ",m.hz.meta.has("admitted")," photo ",m.hz.answers.get("group_photo",false))
			if settle:
				for n in 720:await tree.process_frame
				print("After rest ",m.srun()," admitted ",m.hz.meta.has("admitted")," photo ",m.hz.answers.get("group_photo",false))
				break
		if extended and m.hz.meta.has("devlog"):
			if not pilot or m.campaign.data().resolved.size()==5:break
		if m.meta.archive_visible():
			var escape:=InputEventKey.new()
			escape.keycode=KEY_ESCAPE
			escape.pressed=true
			m.meta._console_key(escape)
			continue
		if m.meta.speaking:
			m.meta.press()
			continue
		if not trial and not extended and not settle and m.hz.meta.has("admitted") and (study or not careful):break
		if m.endings.active:
			var e:=InputEventKey.new()
			e.pressed=true
			e.keycode=KEY_ENTER
			m.endings._input(e)
			if m.endings.choice_row.get_child_count()>0:break
			continue
		if m.meta.asking and m.meta.ask_box.visible:
			if m.campaign.pending!="":
				if trial:
					if intro and first_room<0:
						before_visit=[m.cur.duplicate(),m.held.duplicate(),m.score,m.rolls,m.hands,m.round_n,m.coins,m.phase]
					m.meta._answer(2 if intro and first_room>=0 else 0)
				elif pilot:await pilot.visit(m.campaign.pending)
				else:m.meta._answer(2)
				continue
			if m.meta.name_edit.visible:m.meta.name_edit.text="Test"
			if m.meta.ask_row.get_children().any(func(b):return b is Button and b.text=="Keep playing"):
				m.meta._answer(1)
				continue
			for b in m.meta.ask_row.get_children():
				if b is Button and b.visible and not b.disabled:
					b.pressed.emit()
					break
			continue
		if frame-last>(4200 if extended else 1200):
			print("Busy flags ",[m.morph.busy,m.arc.busy,m.meta.blocking(),m.memory.active,m.friends.busy,m.spiral.active])
			print("Needs input at ",m.phase," scene ",m.scene()," modal ",m.menus.blocking_menu()," bubble ",m.bubble_lbl.text)
			break
		if m.busy or m.anim_lock or m.scene() or m.menus.blocking_menu():continue
		if pilot and m.campaign.safe() and m.campaign.candidate()!="":
			m.campaign.manual=true
			m.campaign.opportunity()
			continue
		match m.phase:
			"play":
				visited=false
				if m.cur[0]<0:m.do_roll()
				elif (careful or (average and m.rolls>=2)) and m.rolls>0 and not m.held.all(func(x):return x):
					var faces:Array=m._cur_faces()
					for i in 5:
						if not m.held[i] and faces[i].v>=5:m.hold(i)
					if not m.held.all(func(x):return x):m.do_roll()
				else:
					m.do_score()
					scored+=1
			"shop":
				if careful and not visited:
					visited=true
					for j in m.shop.size():
						if m.shop[j].k=="c" and m.coins>=m._item(m.shop[j]).c:
							m.buy(j)
							break
					continue
				m.next_round()
				best=maxi(best,m.round_n)
			"over":
				if retries>=(24 if extended else 10):break
				var before:int=m.srun()
				m.retry_after_loss()
				assert(m.srun()>=before)
				retries+=1
			_:continue
		last=frame
	print("ROUTE hands ",scored," retries ",retries," highest round ",best," story ",m.srun()," stage ",m.arc_stage()," frames ",elapsed)
	assert(scored>0)
	if trial:
		print("TRIAL end %.2f admission %.2f face %.2f room %.2f"%[seconds,admission,first_face,first_room])
		if intro:assert(first_room>0 and first_face>first_room and admission>first_room)
		if study:print("Held ",m.campaign.report().story_delay_frames," cooldown ",m.campaign.report().cooldown_blocked_boundaries)
		return
	if study:
		print("TIMES ",m.campaign.report().campaign_seconds," wall ",m.campaign.report().focused_wall_seconds)
		if DisplayServer.get_name()=="headless":
			print("Headless route only. Use a windowed run for focused time.")
		else:assert(m.campaign.report().campaign_seconds>0)
		if pilot:assert(m.campaign.data().resolved.size()==5)
		assert(m.hz.answers.get("group_photo",false) and m.hz.meta.has("admitted"))
		assert(m.campaign.report().hands==scored)
		if extended:
			print("Late milestones ",m.campaign.report().discoveries," wounds ",m.morph.wounds())
			assert(m.campaign.report().discoveries==["photo","admission","credits","archive"])
	elif careful:assert(best==10 and m.meta._hall_due())
	elif not settle:assert(m.hz.answers.get("group_photo",false) and m.hz.meta.has("admitted"))

