extends "res://tests/campaign_soak.gd"
# Use -- 5 profile. Only collect native 1080p. Include initial frames.
var previous:=0
var label:="boot"
var counters:={}
func gaps():
	var tick:=Time.get_ticks_usec()
	if previous>0 and tick-previous>50000:
		var totals:=[]
		for id in counters.values():totals.append(RenderingServer.get_rendering_info(id))
		var room=m.dive_room if is_instance_valid(m.dive_room) else m.meta.hall
		print("GAP ",label," ",(tick-previous)*.001," pipelines ",totals," clock ",room.t if is_instance_valid(room) else "-")
	previous=tick

func sample(tag:String,view:Viewport=root):
	# Restored slots can have a one-shot player still finishing at the baseline.
	# Keep the original node-count assertion on both sides of the encounter.
	if tag=="before" and OS.get_cmdline_user_args().has("settle"):
		for i in 120:await process_frame
	if not process_frame.is_connected(gaps):
		for key in ClassDB.class_get_integer_constant_list("RenderingServer"):
			if "PIPELINE_COMPILATIONS_" in key:
				counters[key]=ClassDB.class_get_integer_constant("RenderingServer",key)
		print("counters ",counters)
		process_frame.connect(gaps)
	if tag.begins_with("720_"):
		await process_frame
		return
	label=tag
	assert(view.size==Vector2i(1920,1080))
	var a: Array[float]=[]
	var last:=Time.get_ticks_usec()
	var sum:=0.
	for i in 300:
		await process_frame
		var ticks:=Time.get_ticks_usec()
		a.append((ticks-last)*.001)
		sum+=a.back()
		last=ticks
		if tag=="MARCO1" and i in [171,208] and OS.get_cmdline_user_args().has("contact"):
			view.get_texture().get_image().save_png("user://hands%d.png"%i)
			last=Time.get_ticks_usec()
	a.sort()
	print("AUD ",tag," ",view.size," mean %.2f slowest 1%% fps %.1f max %.2f heap %.1f video %.1f"%[sum/a.size(),3000./(a[-1]+a[-2]+a[-3]),a.back(),OS.get_static_memory_usage()/1048576.,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED)/1048576.])
	label=tag+" exit/readback"
	if tag=="MARCO1":
		var probe=m.meta.hall
		var start:=Time.get_ticks_usec()
		var a1=probe._make_thud()
		var a2=probe._make_polo()
		var mid:=Time.get_ticks_usec()
		var thud=probe._own("thud",probe._make_thud)
		var call_sound=probe._own("polo",probe._make_polo)
		print("SFX direct/cache us ",mid-start," ",Time.get_ticks_usec()-mid)
		assert(thud==probe._own("thud",probe._make_thud) and call_sound==probe._own("polo",probe._make_polo))
		assert(a1.get_length()>0. and a2.get_length()>0.)
	if view==root:label=tag+" next entry"
