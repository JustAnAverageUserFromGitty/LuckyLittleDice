extends SceneTree
## Pip at the edge of the screen and Pip walking on the desktop: Windows itself must report both windows as cut to shape, not square.
## Also saves how the peek looks from each side, with the outline: edge_*.png
func region(w:Window)->String:
	var out:=[]
	var ps:="Add-Type -Name R -Namespace W -MemberDefinition '[DllImport(\"user32.dll\")] public static extern int GetWindowRgnBox(IntPtr h, out RC r); [DllImport(\"user32.dll\")] public static extern int GetWindowRgn(IntPtr h, IntPtr g); public struct RC { public int a,b,c,d; }'; $r=New-Object W.R+RC; $k=[W.R]::GetWindowRgnBox([IntPtr]%d,[ref]$r); \"$k $($r.a) $($r.b) $($r.c) $($r.d)\""%DisplayServer.window_get_native_handle(DisplayServer.WINDOW_HANDLE,w.get_window_id())
	OS.execute("powershell",["-NoProfile","-EncodedCommand",Marshalls.raw_to_base64(ps.to_utf16_buffer())],out)
	return str(out[0]).strip_edges()
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	var m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	var board:=SubViewport.new()
	board.size=Vector2i(224*6,224*3)
	board.transparent_bg=true
	board.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(board)
	for side in 3:
		for k in 6:
			var clip:=Control.new()
			clip.clip_contents=true
			clip.size=Vector2.ONE*224
			clip.position=Vector2(k,side)*224
			board.add_child(clip)
			var v=preload("res://scripts/edge_pip.gd").new()
			clip.add_child(v)
			v.size=clip.size
			var level:int=[0,2,4][side]
			v.setup(m.pip_tex,false,side==2,[-1,1,0][side],k,m.morph._paw(level),level>0)
			for i in int([.2,.45,.9,1.8,3.,4.6][k]*30.):v.advance(1./30.,Vector2(28,15))
			if k==5:
				v.retreat=0.
				for i in 6:v.advance(1./30.,Vector2(28,15))
			var l:=Line2D.new()
			l.points=v.outline()
			l.width=1.
			l.default_color=Color(0,1,1,.8)
			clip.add_child(l)
	for i in 3:await process_frame
	await RenderingServer.frame_post_draw
	board.get_texture().get_image().save_png("user://edge_all.png")
	var o=m.meta.outside
	o.set_process(false)
	o.force=true
	m.menus.outside_ok=true
	m.menus.streamer=false
	o.peek(Vector2(100,100))
	for i in 50:
		o.eyes_life=5.
		o._eyes_tick(1./30.)
		if o.visitor.retreat>=0.:o.visitor.retreat=-1.
		await process_frame
	var a:=region(o.eyes)
	print("EDGE ",a," of ",o.eyes.size)
	assert(a.begins_with("3 "),"the window at the edge is a square")
	o._hide_eyes()
	var d=null
	for n in m.find_children("*","Node",true,false):
		if n.get_script()==load("res://scripts/desk_pip.gd"):d=n
	assert(d!=null)
	d._make()
	d.size_px=120
	d.win.size=Vector2i(120,120)
	d.win.position=Vector2i(-3000,-3000)
	d._cut()
	d.win.show()
	for i in 3:await process_frame
	a=region(d.win)
	print("DESK ",a)
	assert(a.begins_with("3 "),"the walking window is a square")
	d.win.hide()
	print("PASS cut to shape")
	quit()
