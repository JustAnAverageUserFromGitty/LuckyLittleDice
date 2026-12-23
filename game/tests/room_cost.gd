extends "res://tests/room_speed.gd"
## What each effect costs the graphics card, one switched off at a time. -s tests/room_cost.gd -- ID SPOT shots x
const Graphics:=preload("res://scripts/core/graphics.gd")
func cost(words:String):
	var vp:RID=r.view.get_viewport_rid()
	for i in 4:await process_frame
	var all:=[]
	var to:=Time.get_ticks_msec()+900
	while Time.get_ticks_msec()<to or all.size()<5:
		await process_frame
		all.append(RenderingServer.viewport_get_measured_render_time_gpu(vp))
	all.sort()
	print("COST %-22s gpu %.1f ms"%[words,all[all.size()/2]])
func run():
	var a:=OS.get_cmdline_user_args()
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	Graphics.adapt=false
	m.fears.open_room(a[0],true)
	r=m.meta.hall
	while not r.visible:await process_frame
	Engine.max_fps=0
	RenderingServer.viewport_set_measure_render_time(r.view.get_viewport_rid(),true)
	r.view.size=root.size
	Graphics._fit(r.view)
	var spots:Array=SPOTS[a[0]] if not SPOTS[a[0]].is_empty() else r.SPOTS
	for s in spots:
		if s[0]==a[1]:r.speed_spot({"at":s[1],"to":s[2],"stage":s[3]})
	await create_timer(.6).timeout
	print("SIZE ",r.view.size," drawn at ",r.view.scaling_3d_scale)
	await cost("as it is")
	var e:Environment=r.cam.environment
	for q in ["ssao_enabled","ssil_enabled","glow_enabled","fog_enabled","volumetric_fog_enabled"]:
		if not e.get(q):continue
		e.set(q,false)
		await cost("without "+q)
		e.set(q,true)
	r.view.msaa_3d=Viewport.MSAA_DISABLED
	await cost("without msaa")
	r.view.msaa_3d=Viewport.MSAA_2X
	var lit:=[]
	for l in r.view.find_children("*","Light3D",true,false):
		if l.shadow_enabled:lit.append(l)
	for l in lit:l.shadow_enabled=false
	await cost("without shadows (%d)"%lit.size())
	for l in lit:l.shadow_enabled=true
	RenderingServer.directional_soft_shadow_filter_set_quality(0)
	RenderingServer.positional_soft_shadow_filter_set_quality(0)
	await cost("hard shadows")
	RenderingServer.directional_soft_shadow_filter_set_quality(2)
	RenderingServer.positional_soft_shadow_filter_set_quality(2)
	var probes:Array=r.view.find_children("*","ReflectionProbe",true,false)
	if not probes.is_empty():
		for p in probes:p.hide()
		await cost("without probes")
		for p in probes:p.show()
	var many:Array=r.view.find_children("*","MultiMeshInstance3D",true,false).filter(func(n):return n.visible)
	for n in many:n.hide()
	await cost("without multimeshes")
	for n in many:n.show()
	r.view.debug_draw=Viewport.DEBUG_DRAW_UNSHADED
	await cost("unlit")
	r.view.debug_draw=Viewport.DEBUG_DRAW_DISABLED
	for k in [0,1]:
		Graphics.preset=k
		Graphics._everywhere()
		Graphics._fit(r.view)
		await cost("preset "+Graphics.NAMES[k])
	print("PASS room cost")
	quit()
