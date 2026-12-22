extends SceneTree
## Does every room script still compile? A name used twice in a parent and a child only shows when that room opens. -s tests/parse_all.gd
func _init():
	var bad:=0
	var n:=0
	for dir in ["res://scripts/rooms/","res://scripts/","res://scripts/core/","res://scripts/fears/"]:
		if DirAccess.open(dir)==null:continue
		for f in DirAccess.get_files_at(dir):
			if not f.ends_with(".gd"):continue
			n+=1
			var s=load(dir+f)
			if s==null or not s.can_instantiate():
				bad+=1
				print("BAD ",dir+f)
	print("%s parse_all %d scripts"%["PASS" if bad==0 else "FAIL",n])
	quit(1 if bad else 0)
