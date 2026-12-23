extends SceneTree
## Every script in the game can be loaded: catches a name used twice up and down a chain of rooms. No window, a few seconds. -s tests/all_scripts.gd
func look(dir:String,bad:Array)->int:
	var n:=0
	for f in DirAccess.get_files_at(dir):
		if not f.ends_with(".gd"):continue
		n+=1
		var s=load(dir+"/"+f)
		if s==null or not s is Script or not s.can_instantiate() and not s.is_abstract():bad.append(dir+"/"+f)
	for d in DirAccess.get_directories_at(dir):n+=look(dir+"/"+d,bad)
	return n
func _initialize():
	var bad:=[]
	var n:=look("res://scripts",bad)
	print("SCRIPTS %d, broken %s"%[n,bad])
	print("PASS all scripts" if bad.is_empty() else "FAIL all scripts")
	quit(bad.size())
