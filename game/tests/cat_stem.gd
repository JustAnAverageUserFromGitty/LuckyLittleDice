extends SceneTree
## Lets scripts/cat_voice.gd sing what tools/cat_songs.py wrote down: -- DIR reads DIR/<song>.json and writes DIR/<song>_1.f32 and _2.f32.
## A second argument picks one song. Touches nothing in the game or in a save.
const Voice:=preload("res://scripts/cat_voice.gd")
## Closer to a meow than the soft voice in the table tune, because here the cat has the melody: the mouth opens further and closes again on every note.
const LEAD:={"high":2300.,"scoop":.55,"fall":.6,"yawn":.55,"chorus":.3,"release":.10}
func _init():
	var a:=OS.get_cmdline_user_args()
	var d:=DirAccess.open(a[0])
	for f in d.get_files():
		if not f.ends_with(".json") or (a.size()>1 and f!=a[1]+".json"):continue
		var job:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(a[0]+"/"+f))
		for i in job.cats.size():
			var c:=Voice.new()
			assert(c.ok)
			c.rng.seed=11+i*5
			var b:=PackedFloat32Array()
			b.resize(roundi(job.seconds*job.rate))
			var how:=Voice.SOFT.merged(LEAD,true)
			if i==1:how.merge({"size":.35,"high":1900.,"vibrato_rate":5.4},true)   # the other cat is a little bigger
			for line in job.cats[i]:b=c.sing(b,int(job.rate),line,.3,how)
			var o:=FileAccess.open("%s/%s_%d.f32"%[a[0],f.trim_suffix(".json"),i+1],FileAccess.WRITE)
			o.store_buffer(b.to_byte_array())
		print("PASS sung ",f)
	quit()
