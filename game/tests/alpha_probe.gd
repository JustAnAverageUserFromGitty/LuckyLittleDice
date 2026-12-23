extends "res://tests/campaign_sprint.gd"
func run():
	if "notices" in OS.get_cmdline_user_args():
		var path:=ProjectSettings.globalize_path("res://").path_join("../builds/DiceAlpha/notices/Godot.txt")
		if OS.get_environment("NOTICES_TO")!="":path=OS.get_environment("NOTICES_TO").path_join("Godot.txt")     # tools/demo_build.ps1
		var notices=FileAccess.open(path,FileAccess.WRITE)
		assert(notices)
		notices.store_line(Engine.get_license_text())
		notices.store_line(JSON.stringify(Engine.get_copyright_info(),"\t"))
		var licenses=Engine.get_license_info()
		for id in licenses:
			notices.store_line(id)
			notices.store_line(licenses[id])
		notices.close()
		print("PASS notices")
		quit()
		return
	var old={"runs":2,"timeline":2,"best":8,"tut":-1,"seen_shop":true,"horror":{"answers":{"group_photo":true,"tapes":["021"],"friendship_v1":{"1-2":1},"collapse_v1":{"stage":2},"m008_complete":true},"meta":["admitted"],"notes":[1]}}
	var file=FileAccess.open("user://test_save.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.mic.allowed=false
	m.menus.outside_ok=false
	assert(m.best==8 and m.runs==3 and not m.builds.enabled and not m.collapse.enabled)
	m._save()
	var data=JSON.parse_string(FileAccess.get_file_as_string(m.save_path))
	assert(data.horror.answers.tapes==["021"] and data.horror.answers.group_photo and data.horror.answers.m008_complete)
	assert(data.horror.answers.friendship_v1["1-2"]==1 and data.horror.answers.collapse_v1.stage==2)
	assert(data.horror.meta.has("admitted") and data.horror.notes.has(1.))
	print("PASS legacy profile and experimental memory")
	m.tut=-1
	m.target=99999
	m.hands=4
	m.rolls=3
	for i in 50:await process_frame
	var timings:=[]
	for i in 640:
		if i>=10 and not m.busy and m.rolls>0:m.do_roll()
		var start:=Time.get_ticks_usec()
		await process_frame
		timings.append((Time.get_ticks_usec()-start)/1000.)
	timings.sort()
	print("PLAY median ms ",timings[320]," p95 ",timings[608]," max ",timings[-1]," size ",root.size," roll count ",3-m.rolls)
	assert(m.rolls==0)
	m.builds.enabled=true
	m.phase="shop"
	m.round_n=1
	seed(23)
	m._gen_shop()
	m.refresh()
	for i in 10:await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://shop.png")
	print("PASS shop ",m.shop)
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()
