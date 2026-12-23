extends CanvasLayer
# A single confirmed transition. Never request a second room during normal play.
const MODELS := {
	"hall.gd":"night metal_office_desk workstation long_structure wooden_crate_01 workshop water chair shroud blackout_cloth",
	"out_of_reach_intro.gd":"dive cabin ocean mooring intake anchor mitten leviathan",
	"out_of_reach.gd":"dive cabin ocean mooring intake anchor mitten leviathan",
	"f095.gd":"house house",
	"f014.gd":"shaft shaft",
}
var keep:Array[Resource]=[]
var pause_requested:=false
var caption:=Label.new()
var started:=Time.get_ticks_msec()

func _input(event:InputEvent):
	if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_ESCAPE,KEY_P]:
		pause_requested=true
		caption.text="Pausing after loading…"
		get_viewport().set_input_as_handled()

func prepare(room, still:Texture2D):
	layer=105
	process_mode=Node.PROCESS_MODE_ALWAYS
	room.get_tree().root.add_child(self)
	room.tree_exiting.connect(queue_free,CONNECT_ONE_SHOT)
	var cover:=ColorRect.new()
	if room.crossing_in and room._way_in()!="":
		# The table stays exactly as it was: its own dice and buttons are the way in (rooms/ui_in.gd).
		cover.color=Color.BLACK
		cover.size=Vector2(640,360)
		var same:=TextureRect.new()
		same.texture=still
		same.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		same.size=cover.size
		cover.add_child(same)
	elif room.crossing_in:
		# The table loses focus first. It stays that way while the room is made, and the room takes over from there.
		cover=preload("res://scripts/rooms/crossing.gd").new().setup(still)
		cover.let_go(0.)
	else:
		cover.color=Color.BLACK
		cover.size=Vector2(640,360)
		var dim:=TextureRect.new()
		dim.texture=still
		dim.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		dim.size=Vector2(640,360)
		dim.modulate=Color(.22,.22,.25)
		cover.add_child(dim)
	add_child(cover)
	caption.text="Loading…"
	caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	caption.position=Vector2(300,320)
	caption.size=Vector2(320,30)
	add_child(caption)
	caption.modulate.a=.5
	var file:String=room.get_script().resource_path.get_file()
	var parts:String=MODELS.get(file,"")
	var names:=parts.split(" ")
	var pending:Array[String]=[]
	for i in range(1,names.size()):
		var path:="res://assets/%s/%s.glb"%[names[0],names[i]]
		if ResourceLoader.exists(path) and ResourceLoader.load_threaded_request(path)==OK:
			pending.append(path)
	await RenderingServer.frame_post_draw
	if room.crossing_in and room._way_in()=="":
		caption.hide()
		var gone:=0.
		while gone<cover.LET_GO:
			await get_tree().process_frame
			if not is_inside_tree():return
			gone+=minf(get_process_delta_time(),.05)
			cover.let_go(gone/cover.LET_GO)
		caption.show()
	while not pending.is_empty():
		for path in pending.duplicate():
			var status:=ResourceLoader.load_threaded_get_status(path)
			if status==ResourceLoader.THREAD_LOAD_IN_PROGRESS:continue
			if status==ResourceLoader.THREAD_LOAD_LOADED:keep.append(ResourceLoader.load_threaded_get(path))
			else:push_warning("Room will retry "+path+" during construction")
			pending.erase(path)
		if not pending.is_empty():await get_tree().process_frame

func warm(room):
	# Real camera, lights and renderer. No simulated time, cues or mic startup.
	var stable:=0
	var last:=-1
	for i in 12:
		await RenderingServer.frame_post_draw
		var now:=RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_DRAW)
		stable=stable+1 if last==now else 0
		last=now
		if stable>=3:break
	# How long the card needs for this room, before anybody sees it. A slow one gets fewer pixels from the first picture on.
	var vp:RID=room.view.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp,true)
	for i in 12:
		await RenderingServer.frame_post_draw
		if i%4==3 and not room.Graphics.watch(RenderingServer.viewport_get_measured_render_time_gpu(vp),true):break
	if OS.is_debug_build() and room.game.skip_menu:
		print("PREP ",room.get_script().resource_path.get_file()," assets ",keep.size()," ms ",Time.get_ticks_msec()-started)
	hide()
	set_process_input(false)
	queue_free()
