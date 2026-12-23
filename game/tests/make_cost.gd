extends SceneTree
## What making one person costs, part by part.   -s tests/make_cost.gd
func _init(): call_deferred("run")
func ms(a: int) -> float: return snappedf((Time.get_ticks_usec()-a)/1000.,.1)
func run():
	var People = load("res://scripts/rooms/people.gd")
	for who in ["man_tee","man_still","woman_dress","man_tee"]:
		var a := Time.get_ticks_usec()
		var glb = load("res://assets/people/%s.glb" % who)
		var l := ms(a)
		a = Time.get_ticks_usec()
		var n = glb.instantiate()
		var i := ms(a)
		n.free()
		var p = People.new()
		root.add_child(p)
		a = Time.get_ticks_usec()
		p.make(who,{"seed":3})
		print(who," load ",l," instantiate ",i," make ",ms(a))
		a = Time.get_ticks_usec()
		p.step(1/30.)
		print("  first step ",ms(a))
	quit()
