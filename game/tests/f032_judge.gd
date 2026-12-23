extends SceneTree
## Every way the screen can stand (16 turns, every 10 cm) with the chest in four places: the room's own rule must agree with
## plain geometry worked out another way, and there must be answers for many turns. Astra's card asks for this one.
func _init():
	var R:=preload("res://scripts/rooms/f032.gd")
	var Attic:=preload("res://scripts/rooms/f032_attic.gd")
	var room=R.new()
	room.done_={"unfold":true}
	var chests:=[Attic.FIRST.chest,[Vector2(-.62,-.78),0.],[Vector2(1.2,-1.5),PI*.5],[Vector2(-1.3,-2.4),PI*.5]]
	var good:={}
	var n:=0
	var wrong:=0
	var xs:=[]
	for ci in chests.size():
		var c:Array=chests[ci]
		room.parts={"chest":c,"screen":[Vector2(-9,-9),0.]}
		var cp:PackedVector2Array=room._shape("chest",c[0],c[1])[0]
		for k in 16:
			var turn:=PI*k/8.
			for ix in 25:
				for iz in 60:
					var at:=Vector2(-1.2+.1*ix,-6.1+.1*iz)
					if not room._fits("screen",at,turn):continue
					n+=1
					var j:Dictionary=R.judge([at,turn],cp)
					# the same three questions, asked by walking along the lines in steps of 2 cm
					var panels:=Attic.lines(at,turn)
					var near:=func(a:Vector2,b:Vector2,l:Array)->bool:
						var s0:=signf((l[1]-l[0]).cross(a-l[0]))
						var s1:=signf((l[1]-l[0]).cross(b-l[0]))
						var s2:=signf((b-a).cross(l[0]-a))
						var s3:=signf((b-a).cross(l[1]-a))
						return s0!=s1 and s2!=s3
					var shy:=true
					for z in [-2.6,-3.3,-4.2]:
						for h in [R.HEAD+Vector2(0,-.12),R.HEAD,R.HEAD+Vector2(0,.40)]:
							var hit:=false
							for l in panels:hit=hit or near.call(Vector2(-5.4,z),h,l)
							shy=shy and hit
					if shy!=j.shy:wrong+=1
					if j.shy and j.door and j.out:
						good[k]=good.get(k,0)+1
						xs.append(at)
						if ci<2:wrong+=1            # a chest in her line of sight, or on the hatch, can never be right
	print("tried ",n," right ",xs.size()," by turn ",good," disagreements ",wrong)
	var lo:=Vector2.INF
	var hi:=-Vector2.INF
	for x in xs:
		lo=lo.min(x)
		hi=hi.max(x)
	print("the screen stands between ",lo," and ",hi)
	print("PASS judge" if wrong==0 and good.size()>=6 and xs.size()>40 else "FAIL judge")
	room.free()
	quit()
