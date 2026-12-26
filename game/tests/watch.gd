extends "res://tests/stranger.gd"
## The stranger plays a room, and this looks over his shoulder: a picture every few seconds, and a quick row of them at every hit
## and at every random fright, just as he sees it. Then a line for each hit: was it in front of his eyes, how much of the picture
## changed, how bright it was, how long after the last one.
##   -s tests/watch.gd -- ROOM PERSONA [every 4] [seed N] [gentle]        pictures: user://w_*.jpg
const AFTER:=[0.,.07,.17,.30,.5,.8,1.2,1.8,2.6]
var every:=4.
var next_:=0.
var hits_:=0
var fright_:=""
var due_:=[]                                  # [when, name]
var row:=0
var last_pic:Image
var hit_log:=[]
var clock:=0.
var last_hit:=0.
var busy:=false
var quiet_:=0.

func _init():
	var s:=args.find("every")
	if s>=0:every=float(args[s+1])
	super()

func _process(dt:float)->bool:
	clock+=dt
	if not is_instance_valid(r) or not r.visible or busy:return false
	var sh=r.get("shock")
	burst=not due_.is_empty()
	if sh is Object and sh.struck>hits_:
		hits_=sh.struck
		row+=1
		burst=true                             # from this very frame on every one of them is drawn
		RenderingServer.render_loop_enabled=true
		for s in AFTER:due_.append([clock+s,"h%02d_%02d"%[row,int(s*10)]])
		var e=sh.eyes_on
		var p=null
		if e is Callable and e.is_valid():p=e.call()
		elif e is Vector3:p=e
		hit_log.append("HIT %d %s at %.1f (%.1f since the last)  steered %s  seen %s  %.1f m"%[row,str(sh.latest),r.t,r.t-last_hit,sh.eyes_for>0.,"-" if p==null else sh.seen(p),0. if p==null else r.cam.global_position.distance_to(p)])
		last_hit=r.t
	var f=r.get("fright")
	if f is Object and str(f.kind)!=fright_:
		fright_=str(f.kind)
		if fright_!="":
			row+=1
			burst=true
			hit_log.append("FRIGHT %d %s at %.1f"%[row,fright_,r.t])
			for s in [0.,.4,.9,1.5,2.4,3.6]:due_.append([clock+s,"f%02d_%s_%02d"%[row,fright_,int(s*10)]])
	var name_:=""
	for d in due_:
		if clock>=d[0]-.001:
			name_=d[1]
			due_.erase(d)
			break
	if name_=="" and clock>=next_ and not DisplayServer.get_name()=="headless":
		name_="a"
		next_=clock+every
	if name_!="":
		RenderingServer.render_loop_enabled=true
		pic(name_)
	return false

func pic(n:String):
	busy=true
	await RenderingServer.frame_post_draw
	var im:=root.get_texture().get_image()
	var small:=im.duplicate() as Image
	small.resize(48,27,Image.INTERPOLATE_BILINEAR)
	var light:=0.
	var other:=0.
	for y in 27:for x in 48:
		var c:=small.get_pixel(x,y)
		light+=c.get_luminance()
		if last_pic!=null:
			var q:=last_pic.get_pixel(x,y)
			other+=absf(c.r-q.r)+absf(c.g-q.g)+absf(c.b-q.b)
	last_pic=small
	im.save_jpg("user://w_%06d_%s.jpg"%[int(clock*100),n],.9)
	if n!="a":hit_log.append("   %s light %.3f new %.3f"%[n,light/1296.,other/3888.])
	busy=false

func _finalize():
	for l in hit_log:print(l)
