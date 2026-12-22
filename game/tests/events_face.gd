extends SceneTree
## A sheet of Pip's face rig: drawn eyes becoming real on a drawn Pip, then the real face's feelings.
func _init():
	var f=preload("res://scripts/events/pip_face.gd").new()
	var back:=ColorRect.new()
	back.color=Color("8fb8a8")
	back.size=Vector2(640,360)
	root.add_child(back)
	root.add_child(f)
	f.blinking=false
	var shots:=[]
	for k in [0.,.25,.5,.75,1.]:shots.append(["a%03d"%int(k*100),{"r":150.,"cell":9.7,"eyes":k}])
	shots.append(["a_shut",{"r":150.,"cell":9.7,"eyes":1.,"lids":0.}])
	shots.append(["a_happy",{"r":150.,"cell":9.7,"eyes":1.,"squint":.8,"smile":.9,"look":Vector2(-.6,0),"apart":1.,"look_r":Vector2(.7,.2)}])
	for k in [.3,.6]:shots.append(["b%d"%int(k*100),{"r":150.,"cell":2.,"real":k}])
	for how in f.FEEL:shots.append(["c_"+how,{"r":150.,"cell":.5,"real":1.,"feel":how}])
	shots.append(["d_talk",{"r":150.,"cell":.5,"real":1.,"feel":"happy","jaw":.6}])
	shots.append(["d_strain",{"r":150.,"cell":.5,"real":1.,"smile":1.,"stretch":1.,"jaw":.35,"tear":.8,"lids":1.12,"pupil":.15,"tired":.5}])
	for s in shots:
		f.at=Vector2(320,180)
		f._feel={}
		for k in ["smile","stretch","jaw","tear","tired","squint","brow","apart","real","eyes"]:f.set(k,.5 if k=="smile" else 0.)
		f.lids=1.
		f.look=Vector2.ZERO
		f.pupil=.5
		for k in s[1]:
			if k=="feel":f.feel(s[1][k],40.)
			else:f.set(k,s[1][k])
		for i in 30:
			f.step(1./30.)
			await process_frame
		root.get_texture().get_image().save_png("user://face_%s.png"%s[0])
	print("PASS face")
	quit()
