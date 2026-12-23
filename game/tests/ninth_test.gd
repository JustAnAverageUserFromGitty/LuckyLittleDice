extends SceneTree
## What comes after January 9: Pip's goodbye, and a title screen with nobody at the table, once.
##   -s tests/ninth_test.gd -- [shots] [stay]      stay: "Not yet" first
var m
var args:=OS.get_cmdline_user_args()
var n:=0
var said:=[]
var said_card:=[]

func _init():
	run()

func check(ok:bool,what:String):
	if ok:return
	print("FAIL ",what)
	quit(1)
	assert(ok,what)

func shot(id:String):
	if not args.has("shots"):return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://fear_%02d_%s.png"%[n,id])
	n+=1

func run():
	m=load("res://main.tscn").instantiate()
	m.save_path="user://test_save.json"
	m.skip_menu=true
	root.add_child(m)
	await create_timer(.6).timeout
	m.text_speed=9999.
	m.endings.closes=false
	m.meta.G.erase("came")
	m.endings.play("ninth")
	var late:=Time.get_ticks_msec()+80000
	var step:=""
	while m.endings.active and Time.get_ticks_msec()<late:
		await process_frame
		var e=m.endings
		if e.text.text!="" and not said.has(e.text.text):
			said.append(e.text.text)
			await create_timer(.4).timeout
			await shot("line%d"%said.size())
			step="line"
		if step=="line" and e.hint.visible:
			step=""
			e._go=true
		if e.choice_row.get_child_count()>0:
			await shot("choice")
			var pick:=1 if args.has("stay") else 0
			(e.choice_row.get_child(pick) as Button).pressed.emit()
			await process_frame
			await process_frame
		if e.mitts.modulate.a>.99 and not said_card.has("mitts"):
			said_card.append("mitts")
			await shot("mittens")
		if e.big.text!="" and e.big.modulate.a>.95 and not said_card.has(e.big.text):
			said_card.append(e.big.text)
			await shot("card")
	check(not m.endings.active,"it ends")
	check(said.size()==(6 if args.has("stay") else 5),"his lines: "+str(said))
	check(m.endings.has_seen("ninth"),"it is remembered")
	check(m.menus.title.visible and not m.menus.title_pip.visible and m.menus.title_mitts.visible,"nobody at the table")
	check(m.menus.jun_btn.text.contains("4,813 runs"),m.menus.jun_btn.text)
	check(m.sfx.music.stream_paused,"and no music")
	await create_timer(.4).timeout
	await shot("title")
	# The next start of the game says the same, for as long as no file is opened.
	m.menus.show_title()
	check(m.menus.title_mitts.visible,"still nobody")
	m.menus._pick_file(1)
	await create_timer(1.2).timeout
	check(m.menus.title_pip.visible and not m.menus.title_mitts.visible and not m.sfx.music.stream_paused,"he is back with a file")
	m.quit_to_menu()
	await create_timer(.3).timeout
	check(m.menus.title_pip.visible and m.menus.jun_btn.text.contains("4,813 runs"),"and on the title: "+m.menus.jun_btn.text)
	print("PASS the goodbye, ",said.size()," lines")
	quit()
