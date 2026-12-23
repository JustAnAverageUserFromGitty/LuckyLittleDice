extends SceneTree
## A story scene at the table gives everything back afterwards, also what the charms had grown to: -s tests/grown_kept.gd
func _init():
	var E := load("res://scripts/events/events.gd")
	var bad := 0
	var m = load("res://main.tscn").instantiate()
	for k in E.KEEP:
		if not k in m: print("FAIL the table has no ", k); bad += 1
	for k in ["charms", "grown", "momentum", "levels", "dice", "coins"]:
		if not k in E.KEEP: print("FAIL not kept: ", k); bad += 1
	print("FAILED" if bad else "PASS a scene gives back all %d things" % E.KEEP.size())
	m.free()
	quit(bad)
