extends "res://tests/f042_play.gd"
## Escape stops a room and goes on where it was: nothing in it moves, no clock runs, and the pause itself can be left.
##   -s tests/room_pause.gd -- F042|F032 [shots]
func run():
	ROOM_=args[0]
	await super()

func play():
	for at in [1.6,6.,9.]:
		while r.t<at:await process_frame
		if at>8. and r.has_method("_lean") and r.get_method_argument_count("_lean")==0:r._lean()           # in the middle of a movement of his own
		for i in 8:await process_frame
		key(KEY_ESCAPE)
		for i in 6:await process_frame
		check(r.room_paused,"Escape stops it")
		var t0:float=r.t
		var c0:Transform3D=r.cam.global_transform
		for i in 45:await process_frame
		check(absf(r.t-t0)<.001,"its clock stands still: %.3f"%(r.t-t0))
		check(r.cam.global_transform.is_equal_approx(c0),"and so does he")
		await shot("paused")
		key(KEY_ESCAPE)
		for i in 10:await process_frame
		check(not r.room_paused and r.t>t0,"Escape again goes on")
	print("PASS pause ",ROOM_)
	quit(0)
