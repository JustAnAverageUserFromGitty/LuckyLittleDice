extends CanvasLayer
const Card:=preload("res://scripts/core/card.gd")
const People:=preload("res://scripts/rooms/people.gd")
# A single confirmed transition. Never request a second room during normal play.
const MODELS := {
	"hall.gd":"night metal_office_desk workstation long_structure wooden_crate_01 workshop water chair shroud blackout_cloth",
	"out_of_reach_intro.gd":"dive mooring intake whalebones anchor helmet amphorae mine,m032 Set Door Vest Pull Lantern Goggles,people june dad",
	"out_of_reach.gd":"dive cabin ocean mooring intake anchor mitten leviathan",
	"f095.gd":"house house_long",
	"f014.gd":"shaft shaft",
	"f002.gd":"house house",
	"f065.gd":"house house_long",
	"route9.gd":"house house",
}
## Sounds a room asks for by name when they are heard. Read beforehand and held by the room (room.sounds_held): or a slow disk holds the
## picture at that very moment, and that moment is mostly the fright.
const SOUNDS:={"f007.gd":"wash","f013.gd":"bridge place","f014.gd":"shaft","f031.gd":"shop","f032.gd":"attic","f041.gd":"holes honey","f042.gd":"web","f051.gd":"gantry","f071.gd":"archive","f081.gd":"fire","f083.gd":"cabin","f094.gd":"theatre","scopo.gd":"place","trypano.gd":"place foley"}
const SOUNDS_ALL:=["hands","night","breath"]
static var files:={}
var made_for:Node                             # the room all of this is for
var keep:Array[Resource]=[]
var pending:Array[String]=[]                  # being read now
var waiting:Array[String]=[]                  # not yet asked for
var pause_requested:=false
var caption:=Label.new()
var started:=Time.get_ticks_msec()

func _notification(what:int):
	if what==NOTIFICATION_PREDELETE:preload("res://scripts/core/tidy.gd").pieces(self)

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
	_ask(room)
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
	await fetch()

## What it is made of comes from the disk while the game goes on.
func _ask(room):
	var file:String=room.get_script().resource_path.get_file()
	var wanted:=[]
	for parts:String in MODELS.get(file,"").split(","):
		var names:=parts.split(" ")
		for i in range(1,names.size()):wanted.append("assets/%s/%s.glb"%[names[0],names[i]])
	# And everything else it was seen to read (tests/room_files.gd): or each of them stands in the way of a picture while the room is made.
	if files.is_empty():files=JSON.parse_string(FileAccess.get_file_as_string("res://scripts/core/room_files.json"))
	for f in files.get(file,[]):if not f in wanted:wanted.append(f)
	if wanted.any(func(f):return f.begins_with("assets/people/")):wanted.append(People.LIB.trim_prefix("res://"))    # read once, for all of people.fit_ahead
	made_for=room
	if "sounds_held" in room:
		for folder in Array(SOUNDS.get(file,"").split(" ",false))+SOUNDS_ALL:
			for f in ResourceLoader.list_directory("res://audio/"+folder):if f.ends_with(".wav"):wanted.append("audio/%s/%s"%[folder,f])
	for f in wanted:
		var path:String="res://"+f
		if ResourceLoader.exists(path) and not path in waiting:waiting.append(path)
	_next()

## Only a few at a time. The card's programs are built on the same processor threads, and the picture waits for those, while a file that is being
## read can wait for the picture. With a file on every thread the demo stood still for good at one start in three.
func _next():
	while not waiting.is_empty() and pending.size()<clampi(OS.get_processor_count()/4,1,4):
		var path:String=waiting.pop_front()
		if ResourceLoader.load_threaded_request(path)==OK:pending.append(path)

func fetch(room=null):
	if room:_ask(room)
	while not pending.is_empty():
		for path in pending.duplicate():
			var status:=ResourceLoader.load_threaded_get_status(path)
			if status==ResourceLoader.THREAD_LOAD_IN_PROGRESS:continue
			if status==ResourceLoader.THREAD_LOAD_LOADED:
				keep.append(ResourceLoader.load_threaded_get(path))
				if keep[-1] is AudioStream and is_instance_valid(made_for) and "sounds_held" in made_for:made_for.sounds_held.append(keep[-1])
			else:push_warning("Room will retry "+path+" during construction")
			pending.erase(path)
		_next()
		if not pending.is_empty():await Engine.get_main_loop().process_frame
	var people:=keep.filter(func(r):return r is PackedScene and r.resource_path.begins_with("res://assets/people/"))
	if people.is_empty():return
	for task in People.fit_ahead(people):
		while not WorkerThreadPool.is_task_completed(task):await Engine.get_main_loop().process_frame
		WorkerThreadPool.wait_for_task_completion(task)
	await Engine.get_main_loop().process_frame

## Floors, walls and paths are mostly seen from a low angle, and the plain filter smears exactly those. Every surface with a picture on it is
## read along its slope instead. Before the programs are built, or it would cost one of them while he looks.
static func sharp(view:Node):
	for g in view.find_children("*","GeometryInstance3D",true,false):
		var mats:=[g.material_override]
		var mesh:Mesh=g.mesh if g is MeshInstance3D else (g.multimesh.mesh if g is MultiMeshInstance3D and g.multimesh else null)
		if mesh:
			for i in mesh.get_surface_count():mats.append(g.get_active_material(i) if g is MeshInstance3D else mesh.surface_get_material(i))
		for mat in mats:
			if mat is BaseMaterial3D and mat.texture_filter==BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS and (mat.albedo_texture or mat.normal_texture):
				mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC

func warm(room):
	sharp(room.view)
	# Real camera, lights and renderer. No simulated time, cues or mic startup.
	await Card.settle()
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

## The same while he is still playing (room.start(m, true)): what stands in the room is shown to the card a few things at a time, in small
## pictures nobody sees, looking all the way round. Only then is it as ready as it gets.
func warm_slowly(room):
	sharp(room.view)
	var view:SubViewport=room.view
	var full:Vector2i=room.whole
	var things:=view.find_children("*","GeometryInstance3D",true,false).filter(func(g):return g.is_visible_in_tree())
	for g in things:RenderingServer.instance_set_visible(g.get_instance(),false)
	await Card.settle()
	view.size=Vector2i(320,180)
	var cam:Camera3D=room.cam
	var stood:=cam.transform
	var known:={}
	var some:=0
	for g in things:
		if not is_instance_valid(g):continue
		RenderingServer.instance_set_visible(g.get_instance(),true)
		var id:=_look_of(g)
		if known.has(id) or room.make_fast:continue
		known[id]=true
		some+=1
		# Right in front of him for one picture: the card has to do all of it, not find out later
		var box:AABB=g.global_transform*g.get_aabb()
		cam.global_transform=Transform3D(Basis.IDENTITY,box.get_center()+Vector3(0,0,clampf(box.size.length(),.6,30.)))
		view.render_target_update_mode=SubViewport.UPDATE_ONCE
		await _pause(room,4)
		if room.closed or not is_instance_valid(room):return
	for k in 8:
		if room.make_fast:break
		cam.transform=stood
		cam.rotation.y+=TAU*k/8.
		view.render_target_update_mode=SubViewport.UPDATE_ONCE
		await _pause(room,6)
		if room.closed:return
	cam.transform=stood
	view.size=full
	var vp:RID=view.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp,true)
	for i in 12:
		view.render_target_update_mode=SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw
		if i%4==3 and not room.Graphics.watch(RenderingServer.viewport_get_measured_render_time_gpu(vp),true):break
		if not room.make_fast:await _pause(room,4)
	view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	if OS.is_debug_build() and room.game.skip_menu:print("AHEAD ",room.get_script().resource_path.get_file()," looks ",some," of ",things.size()," ms ",Time.get_ticks_msec()-started)
	set_process_input(false)
	queue_free()

func _pause(room,frames:int):
	for i in (1 if room.make_fast else frames):await Engine.get_main_loop().process_frame

func _look_of(g:GeometryInstance3D)->String:
	var o:=str(g.get_class(),g.cast_shadow,g.material_overlay)
	var mesh:Mesh=g.mesh if g is MeshInstance3D else (g.multimesh.mesh if g is MultiMeshInstance3D and g.multimesh else null)
	if g.material_override:o+=str(g.material_override.get_instance_id())
	elif mesh:
		for i in mesh.get_surface_count():
			var mat:Material=g.get_active_material(i) if g is MeshInstance3D else mesh.surface_get_material(i)
			o+=str(mat.get_instance_id() if mat else 0)+","
	if mesh and not mesh is PrimitiveMesh:
		for i in mesh.get_surface_count():o+=str(mesh.surface_get_format(i)) if mesh is ArrayMesh else ""
	return o
