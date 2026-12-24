extends SceneTree
## Does every shader in the game compile? A broken one draws nothing special: the plain picture stays, and nobody notices (Pip's last three
## faces, for days). Any "SHADER ERROR" in the log is a failure; the runner looks for it. -s tests/all_shaders.gd  (also headless)
func _init():
	var n:=0
	var bad:=[]
	var todo:=["res://scripts"]
	while not todo.is_empty():
		var d:String=todo.pop_back()
		for q in DirAccess.get_directories_at(d):todo.append(d+"/"+q)
		for f in DirAccess.get_files_at(d):
			if not f.ends_with(".gdshader"):continue
			var s:Shader=load(d+"/"+f)
			n+=1
			if s==null or s.code.contains("uniform ") and s.get_shader_uniform_list().is_empty():bad.append(f)
	print("SHADERS ",n)
	if bad.is_empty():print("PASS all shaders")
	else:print("FAIL these do not compile: ",bad)
	quit(int(not bad.is_empty()))
