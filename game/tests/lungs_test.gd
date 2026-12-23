extends SceneTree
## His breath, one at a time: in and out take turns, none twice running, faster when there is more of it, none when there is none,
## and his chest goes with what is heard. No window.  -s tests/lungs_test.gd
const Lungs:=preload("res://scripts/rooms/lungs.gd")
class Chest: var air:=0.
func _init():
	var bad:=0
	var l=Lungs.new()
	root.add_child(l)
	var c:=Chest.new()
	var pace:={}
	for much in [0.,.3,.95]:
		l.said.clear()
		var with_:=0
		var n:=0
		for i in 60*40:
			l.step(1./60.,much,c)
			if i>600 and much>0.:
				n+=1
				if (cos(c.air)>-.15)==l.in_ or absf(cos(c.air))<.3:with_+=1
		pace[much]=l.said.size()/80.*60.
		var same:=0
		var turn:=0
		for i in range(2,l.said.size()):
			if l.said[i][1]==l.said[i-2][1]:same+=1
		for i in range(1,l.said.size()):
			if l.said[i][1].begins_with("in")==l.said[i-1][1].begins_with("in"):turn+=1
		print("LUNGS much %.2f: %.0f breaths a minute, twice the same %d, out of turn %d, chest goes along %.0f%%"%[much,pace[much],same,turn,100.*with_/maxi(n,1)])
		if same+turn>0 or much>0. and with_<n*.8:bad+=1
	if pace[0.]!=0. or pace[.3]<12. or pace[.3]>26. or pace[.95]<pace[.3]*1.4 or pace[.95]>50.:bad+=1
	print("PASS lungs" if bad==0 else "FAIL lungs")
	quit(bad)
