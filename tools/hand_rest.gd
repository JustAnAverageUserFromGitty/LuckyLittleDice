extends SceneTree
## Prints the resting joints of his hand as one line that starts with JSON. That line, without the word, is tools/hand_rest.json, which tools/hand_fit.py reads.
const H=preload("res://scripts/rooms/hands.gd")
func _init():
	var h=H.new(); root.add_child(h); h.make(1)
	var t=load("res://scripts/rooms/touch.gd").new(null)
	var l=t._links(h)
	var f:=func(x:Transform3D)->Array:return [x.basis.x.x,x.basis.x.y,x.basis.x.z,x.basis.y.x,x.basis.y.y,x.basis.y.z,x.basis.z.x,x.basis.z.y,x.basis.z.z,x.origin.x,x.origin.y,x.origin.z]
	print("JSON"+JSON.stringify({"hand":f.call(l[1]),"rest":l[0].map(func(q):return q.map(f))}))
	quit()
