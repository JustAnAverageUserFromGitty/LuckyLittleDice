extends RefCounted
## Puts whoever is in f013.gd on his feet out on the glass bridge, for tests that want him to walk there.
static func put(r,z:=-50.):
	r.ringing=false
	r.read_=true
	r.opened=0.
	r.hut.door(1.)
	r.holds.clear()
	r.lid.hide()
	r.figure_below.visible=true
	r.hit_at=1.
	r.look_done[13]=true
	r.look_done[29]=true
	r.to("bridge")
	r.cam.position=Vector3(.1,1.62,z)
	r.yaw=0.
	r.pitch=-.2
	r.place.inside(0.)
