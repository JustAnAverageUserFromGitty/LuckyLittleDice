extends Node
## Rides along in a room's play test (word "gauge") and says of every grip how an arm would find it:
##   bend    the wrist, up (+, laid back) or down (-), in degrees. Comfortable -15..35, possible -70..60
##   side_   the wrist towards the little finger (+) or the thumb (-). Comfortable -10..20, possible -20..35
##   out     how far the elbow stands off from hanging straight down. A reaching arm: 10..45
##   high    how much higher the elbow is than the shoulder, in cm
##   grip    fingers that touch something, T the thumb too, P the palm. "loose" is a hand that holds nothing
##   in      bones that are inside something
## With the word "frames": user://gauge_N.png, a piece of the picture round his hands every .35 s while one is out.
## With the word "sheets": user://gauge_N.png, the whole picture a moment after each grip has closed.
const Touch:=preload("res://scripts/rooms/touch.gd")
var room:Callable
var now:={}                                   # side -> what is being measured
var rows:=[]
var feel
var sheet:Image
var n:=0
var wait:=[]
var told:=false
var lamp:=OmniLight3D.new()
var next_:=0.
var broken:=Broken.new()

## A script that breaks off leaves a hand where it was, and the play still ends well. So every error is counted here.
class Broken extends Logger:
	var count:=0
	var first:=""
	func _log_error(_what:String,file:String,line:int,code:String,why:String,_editor:bool,type:int,_trace:Array)->void:
		if type!=Logger.ERROR_TYPE_SCRIPT:return
		count+=1
		if first=="":first="%s (%s:%d)"%[why if why!="" else code,file.get_file(),line]
	func _log_message(_text:String,_error:bool)->void:pass

func _enter_tree():OS.add_logger(broken)
func _exit_tree():
	OS.remove_logger(broken)
	if broken.count>0:print("FAIL %d script errors, the first: %s"%[broken.count,broken.first])

func on(r:Callable)->Node:
	room=r
	return self

func _process(_dt):
	var r=room.call()
	if not is_instance_valid(r) or not "arms" in r or r.closed:
		if not told and not rows.is_empty():finish()
		return
	if feel==null:feel=Touch.new(r)
	if lamp.get_parent()==null and (OS.get_cmdline_user_args().has("sheets") or OS.get_cmdline_user_args().has("frames")):
		lamp.light_energy=.6
		lamp.omni_range=3.
		lamp.position=Vector3(-.4,.4,.1)
		r.cam.add_child(lamp)
	for side in r.arms:
		var plan:Dictionary=_plan(r,side)
		var id:String="" if plan.is_empty() else str(plan.id)
		if now.has(side) and now[side].id!=id:
			_close(now[side])
			now.erase(side)
		if id=="":continue
		if not now.has(side):now[side]={"id":id,"side":side,"kind":plan.kind,"from":r.t,"aim":plan.aim,"m":[],"shot":false,"c":-9.,"touch":[],"flat":plan.flat}
		_measure(r,side,now[side])
	if OS.get_cmdline_user_args().has("frames") and r.t>=next_:
		var mid:=Vector3.ZERO
		var many:=0
		for side in r.arms:
			var a=r.arms[side]
			if a.arm.visible and a._weight>.35:
				mid+=a.arm.global_position
				many+=1
		if many>0:
			next_=r.t+.35
			_shoot(r,{"t":r.t},mid/many)
	for w in wait.duplicate():
		if r.t>=w[0]:
			wait.erase(w)
			_shoot(r,w[1])

func _plan(r,side:int)->Dictionary:
	var a=r.arms[side]
	if not a.arm.visible or a._weight<.9:return {}
	var p:Dictionary={}
	var id=""
	if not r.job.is_empty() and r.job.side==side:
		if r.job.grip<.9:return {}
		p=r.job.shape.merged({"aim":r.job.aim})
		id="job%.2f"%r.job.at
	elif r.holds.has(side):
		p=r.holds[side]
		if p.get("raise",0.)<.95 or (p.get("grip",0.)<.8 and p.get("fingers",.6)>.3):return {}
		id="hold%s"%str(p.get("id",r.phase if "phase" in r else ""))
	else:return {}
	var aim:Vector3=p.get("aim",a.arm.global_position)
	if r.holds.has(side) and p.has("hold") and p.get("grip",0.)<.97:return {}
	return {"id":id,"kind":p.hold[0] if p.has("hold") else "pinch" if p.has("pinch") else "poke" if p.has("poke") else "cam" if p.has("cam") else "curls" if p.has("curls") else "palm","aim":aim,"flat":p.get("fingers",.6)<=.3}

func _bone(a,b:String)->Vector3:return a.bones.global_transform*a.bones.get_bone_global_pose(a.bones.find_bone(b)).origin

func _measure(r,side:int,q:Dictionary):
	var a=r.arms[side].arm
	var wrist:Vector3=_bone(a,"hand")
	var elbow:Vector3=_bone(a,"upper")
	var top:Transform3D=a.bones.global_transform*a.bones.get_bone_global_pose(a.bones.find_bone("upper"))
	var shoulder:Vector3=top.origin+top.basis.y.normalized()*a.upper
	var f:Vector3=a.global_basis.orthonormalized().inverse()*(elbow-wrist).normalized()
	var line:=(shoulder-wrist).normalized()
	var out:Vector3=(elbow-wrist).slide(line)
	var down:=Vector3.DOWN.slide(line)
	var right:Vector3=r.cam.global_basis.x*side
	q.across=maxf(q.get("across",-9.),-side*(Basis(Vector3.UP,r.yaw).inverse()*(wrist-r.cam.global_position)).x)      # how far he reaches past his middle
	q.m.append([rad_to_deg(atan2(f.y,f.z)),rad_to_deg(atan2(f.x*side,f.z)),rad_to_deg(out.angle_to(down))*(1. if out.dot(right)>=0. else -1.) if out.length()>.01 and down.length()>.05 else 0.,(elbow.y-shoulder.y)*100.,rad_to_deg(asin(clampf((elbow-wrist).normalized().y,-1.,1.)))])
	if not q.shot and r.t-q.from>.30 and OS.get_cmdline_user_args().has("sheets"):
		q.shot=true
		wait.append([r.t,q])
	if r.t-q.c<.35:return
	q.c=r.t
	feel.gather(a.global_position,.30)
	var held:={}
	var w:Transform3D=a.bones.global_transform
	for k in 5:
		var name_:String=Touch.FINGERS[k]
		var gap:=9.
		for part in [1,2]:
			var at:Transform3D=w*a.bones.get_bone_global_pose(a.bones.find_bone(name_+str(part)))
			var long_:float=Touch.TIP if part==2 else at.origin.distance_to(_bone(a,name_+"2"))
			for along in [.35,.85]:
				var p:Vector3=at.origin+at.basis.y.normalized()*long_*along
				var d:float=feel.depth(p+at.basis.z.normalized()*.004,p-at.basis.z.normalized()*.035)
				if d>=0.:gap=minf(gap,d-.004-Touch.PAD[part])
		held[k]=gap
	var palm:float=feel.depth(a.global_position+a.global_basis.y*.02,a.global_position-a.global_basis.y*.05)
	var deep:Array=feel.through(a)
	q.touch.append([held,palm>=0. and palm-.02-Touch.UNDER<.008,deep])

func _mid(rows_:Array,k:int)->float:
	var v:=rows_.map(func(x):return x[k])
	v.sort()
	return v[v.size()/2]

func _close(q:Dictionary):
	if q.m.size()<6:return
	var fingers:=0
	var thumb:=false
	var palm:=false
	var gaps:=[]
	var inside:={}
	if not q.touch.is_empty():
		var c:Array=q.touch[q.touch.size()/2]
		for k in 4:
			fingers+=int(c[0][k]<.007)
			gaps.append("%.0f"%(c[0][k]*1000.) if c[0][k]<8. else "-")
		thumb=c[0][4]<.009
		gaps.append("%.0f"%(c[0][4]*1000.) if c[0][4]<8. else "-")
		palm=c[1]
		for d in c[2]:inside[d[0]]=d[1]
	var firm:bool=(thumb and fingers>=1) or (palm and fingers>=2) or (q.flat and (palm or fingers>=2)) or (q.kind=="poke" and fingers>=1)
	var row:=[_mid(q.m,0),_mid(q.m,1),_mid(q.m,2),_mid(q.m,3),_mid(q.m,4)]
	var bad:=maxf(0.,row[0]-35.)+maxf(0.,-15.-row[0])+maxf(0.,row[1]-20.)+maxf(0.,-10.-row[1])+maxf(0.,absf(row[2])-60.)*.5
	rows.append([bad,firm])
	print("HAND %7.2f s %s %-5s at %s  bend %4.0f  side_ %4.0f  out %4.0f  high %4.0f  fore %3.0f  grip %d%s%s %s gaps %s in %s  #%s%s"%[q.from,"L" if q.side<0 else "R",q.kind,(q.aim as Vector3).snapped(Vector3.ONE*.01),row[0],row[1],row[2],row[3],row[4],fingers,"T" if thumb else "","P" if palm else "","firm " if firm else "LOOSE",",".join(gaps),str(inside).left(70) if not inside.is_empty() else "-",q.get("pic",""),"  ACROSS %.2f"%q.across if q.across>.08 else ""])

func finish():
	told=true
	for s in now:_close(now[s])
	now.clear()
	var bad:=rows.filter(func(x):return x[0]>10.).size()
	var loose:=rows.filter(func(x):return not x[1]).size()
	print("HANDS %d grips, %d with an awkward wrist or elbow, %d that hold nothing, mean strain %.1f"%[rows.size(),bad,loose,rows.reduce(func(s,x):return s+x[0],0.)/maxf(rows.size(),1.)])
	if sheet!=null:sheet.save_png("user://gauge_%d.png"%((n-1)/12))

func _notification(what:int):
	if what==NOTIFICATION_PREDELETE and not told and not rows.is_empty():finish()

func _shoot(r,q:Dictionary,round_=null):
	if n%12==0:
		if sheet!=null:sheet.save_png("user://gauge_%d.png"%(n/12-1))
		sheet=Image.create(1920,1440,false,Image.FORMAT_RGB8)
	var im:Image=r.cam.get_viewport().get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
	if round_!=null and not r.cam.is_position_behind(round_):
		var c:Vector2=r.cam.unproject_position(round_)*Vector2(im.get_size())/Vector2(r.cam.get_viewport().get_visible_rect().size)
		var w:=Vector2(im.get_width()*.60,im.get_width()*.60*9./16.)
		c=(c-w*.5+Vector2(0,20)).clamp(Vector2.ZERO,Vector2(im.get_size())-w)
		im=im.get_region(Rect2i(Vector2i(c),Vector2i(w)))
	im.resize(640,360,Image.INTERPOLATE_LANCZOS)
	im.adjust_bcs(1.35,1.,1.)
	var at:=Vector2i(n%3*640,n%12/3*360)
	sheet.blit_rect(im,Rect2i(0,0,640,360),at)
	# How many the picture is, as dots along its edge: the same number as in the list.
	for i in n%12+1:sheet.fill_rect(Rect2i(at+Vector2i(8+i*14,6),Vector2i(9,9)),Color(1,.9,.2))
	q.pic="%d.%d"%[n/12,n%12+1]
	if q.has("t"):print("FRAME %s  %.2f s"%[q.pic,q.t])
	n+=1
