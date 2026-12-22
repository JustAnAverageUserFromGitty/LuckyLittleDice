extends Node
## Takes eighteen pictures of his hand each time it turns something in a room: add it with the word "knobs" in scopo_play or trypano_play.
## Says of everything he takes how far the palm is from it and how many fingers touch it (GRIP).
## user://knob_N.png, with a small lamp on so that one sees the hand.
var room:Callable
var began:=-9.
var n:=99
var k:=0
var sheet:Image
var lamp:=OmniLight3D.new()
var last:=-1.
var told_:=-1.
var every:=false
func _process(_dt):
	var r=room.call()
	if not is_instance_valid(r) or not "job" in r:return
	if not r.job.is_empty() and r.job.at!=told_ and r.job.grip>.97:
		told_=r.job.at
		var f:Dictionary=r.felt.get(r.job.side,{})
		var to:Vector3=r.job.follow.call(0.) if r.job.has("follow") else r.job.aim
		var hand_:Vector3=r.cam.global_transform*r.arms[r.job.side].at
		print("GRIP %s near %s: palm %.3f away, fingers on it %s"%[r.job.side,to.snapped(Vector3.ONE*.01),hand_.distance_to(to),f.get("touching","pinched") if not f.is_empty() else "pinched"])
	if n>=18:
		if r.job.is_empty() or not (every or r.job.has("turn")) or r.job.at==last or r.t-r.job.at<r.job.go*.75 or k>(15 if every else 3):return
		last=r.job.at
		began=r.t
		n=0
		sheet=Image.create(400*6,300*3,false,Image.FORMAT_RGB8)
		if lamp.get_parent()==null:
			lamp.light_energy=.5
			lamp.omni_range=3.
			lamp.position=Vector3(-.4,.4,.1)
			r.cam.add_child(lamp)
	if r.t-began<n*.075:return
	var at:Vector2=Vector2(.5,.5)
	if not r.job.is_empty() and not r.cam.is_position_behind(r.job.aim):at=r.cam.unproject_position(r.job.aim)/r.cam.get_viewport().get_visible_rect().size
	var im:Image=r.cam.get_viewport().get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
	var h:=im.get_height()
	var w:=im.get_width()
	im=im.get_region(Rect2i(clampi(int(w*at.x-h*.34),0,w-int(h*.8)),clampi(int(h*at.y-h*.3),0,h-int(h*.6)),int(h*.8),int(h*.6)))
	im.resize(400,300)
	sheet.blit_rect(im,Rect2i(0,0,400,300),Vector2i(n%6*400,n/6*300))
	n+=1
	if n==18:
		sheet.save_png("user://knob_%d.png"%k)
		print("KNOB ",k," ",r.job.get("aim",""))
		k+=1
