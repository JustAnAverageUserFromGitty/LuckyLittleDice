extends SceneTree
## Pip at the edge of the screen and Pip walking on the desktop: Windows itself must report both windows as cut to shape, not square.
## Also saves how the peek looks from each side, with the outline: edge_*.png
## Every rectangle of the region Windows holds: how many pixels it lets show, and how many of those are not Pip.
func region(w:Window,img:Image)->Array:
	var out:=[]
	var ps:="Add-Type -Name R -Namespace W -MemberDefinition '[DllImport(\"user32.dll\")] public static extern int GetWindowRgn(IntPtr h, IntPtr g); [DllImport(\"gdi32.dll\")] public static extern IntPtr CreateRectRgn(int a,int b,int c,int d); [DllImport(\"gdi32.dll\")] public static extern int GetRegionData(IntPtr g,int n,byte[] b);'; $g=[W.R]::CreateRectRgn(0,0,0,0); $k=[W.R]::GetWindowRgn([IntPtr]%d,$g); $n=[W.R]::GetRegionData($g,0,$null); $b=New-Object byte[] $n; [void][W.R]::GetRegionData($g,$n,$b); $o=@($k); for($i=32;$i -lt $n;$i+=4){$o+=[BitConverter]::ToInt32($b,$i)}; $o -join ' '"%DisplayServer.window_get_native_handle(DisplayServer.WINDOW_HANDLE,w.get_window_id())
	OS.execute("powershell",["-NoProfile","-EncodedCommand",Marshalls.raw_to_base64(ps.to_utf16_buffer())],out)
	var n:=Array(str(out[0]).strip_edges().split(" ")).map(func(q):return int(q))
	var shown:=0
	var wrong:=0
	var solid:=0
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x,y).a>.55:solid+=1
	for i in range(1,n.size()-3,4):
		for y in range(n[i+1],n[i+3]):
			for x in range(n[i],n[i+2]):
				shown+=1
				if x>=img.get_width() or y>=img.get_height() or img.get_pixel(x,y).a<.3:wrong+=1
	return [n[0],shown,solid,wrong]
func check(a:Array):
	if a[1]>a[2]*.93 and a[3]<a[2]*.015:return
	print("FAIL something that isn't Pip shows, or Pip is cut")
	quit(1)
	assert(false)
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
	o.eyes.position=Vector2i(-30000,-30000)
	for i in 50:
		o.eyes_life=5.
		o._eyes_tick(1./30.)
		if o.visitor.retreat>=0.:o.visitor.retreat=-1.
		await process_frame
	o.set_process(false)
	var img:Image=o.eyes.get_texture().get_image()
	o._cut_eyes()
	img.save_png("user://edge_now.png")
	var t0:=Time.get_ticks_usec()
	for i in 10:o._cut_eyes()
	print("CUT ms ",(Time.get_ticks_usec()-t0)/10000.)
	var a:=region(o.eyes,img)
	print("EDGE region, shown, Pip's pixels, not Pip: ",a)
	check(a)
	o._hide_eyes()
	var d=null
	for n in m.find_children("*","Node",true,false):
		if n.get_script()==load("res://scripts/desk_pip.gd"):d=n
	assert(d!=null)
	d._make()
	d.size_px=120
	d.win.size=Vector2i(120,120)
	d.win.position=Vector2i(-3000,-3000)
	d.tex.size=Vector2(120,120)
	d.tex.texture=d._face("happy")
	d._cut()
	d.win.show()
	for i in 3:await process_frame
	img=d.tex.texture.get_image().duplicate()
	img.resize(120,120,Image.INTERPOLATE_NEAREST)
	a=region(d.win,img)
	print("DESK region, shown, Pip's pixels, not Pip: ",a)
	check(a)
	d.win.hide()
	print("PASS cut to shape")
	quit()
