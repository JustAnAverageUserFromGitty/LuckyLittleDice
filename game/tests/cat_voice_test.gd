extends SceneTree
## Renders to user://: `-- notes` (every third note, long note, joined notes, chord, dry), `-- <track>` (one tune), `-- old` (the existing tunes, to compare with before).
const RATE:=22050
func save(n:String,b:PackedByteArray):
	var f:=FileAccess.open("user://%s.pcm"%n,FileAccess.WRITE)
	f.store_buffer(b)
func pcm(b:PackedFloat32Array)->PackedByteArray:
	var o:=PackedByteArray()
	o.resize(b.size()*2)
	for i in b.size():o.encode_s16(i*2,int(clampf(b[i],-1.,1.)*32767))
	return o
func blank(s:float)->PackedFloat32Array:
	var b:=PackedFloat32Array()
	b.resize(int(s*RATE))
	return b
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	var G=load("res://scripts/music_gen.gd")
	for a in OS.get_cmdline_user_args():
		var t:=Time.get_ticks_msec()
		if a=="notes":
			var c=load("res://scripts/cat_voice.gd").new()
			assert(c.ok)
			c.rng.seed=3
			var b:=blank(37.)
			for k in 18:b=c.sing(b,RATE,[[k*2.,1.4,36+k*3]],.5,{"vibrato":0.,"drift":0.})
			save("scale",pcm(b))
			b=blank(14.)
			save("long",pcm(c.sing(b,RATE,[[.2,12.,69]],.5)))
			b=blank(7.)
			save("joined",pcm(c.sing(b,RATE,[[.2,1.,69],[1.2,1.,72],[2.2,1.,76],[3.2,2.5,64]],.5)))
			b=blank(4.)
			for m in [60,64,67,71]:b=c.sing(b,RATE,[[.2,2.5,m]],.2)
			save("chord",pcm(b))
			b=blank(4.)
			for m in [60,64,67,71]:b=c.sing(b,RATE,[[.2,2.5,m]],.2,{"chorus":.8})
			save("chorus",pcm(b))
			b=blank(9.)
			for k in 25:b=c.sing(b,RATE,[[.1+k*.34,.3 if k<24 else .45,48+k*2 if k<13 else 72+(k-12)]],.5)
			save("steps",pcm(b))
			b=blank(3.)
			save("same",pcm(c.sing(b,RATE,[[.2,.6,74.7]],.5,{"attack":.02,"scoop":1.,"fall":1.,"vibrato":0.,"soft":0.,"opens_in":.16,"early":0.})))
		elif a=="solo":                   # one phrase, one held note, one chord: each voice alone
			for w in ["BITS","SOFT"]:
				var c=load("res://scripts/cat_voice.gd").new()
				c.rng.seed=3
				var how:Dictionary=c.get_script().get_script_constant_map()[w]
				var b:=blank(10.5)
				for l in [[[.1,.3,74]],[[.6,.3,77]],[[1.1,.2,79],[1.3,.9,77]],[[2.6,.35,69],[2.95,.35,72],[3.3,.6,76],[3.9,1.2,72]],[[5.6,2.2,69]]]:b=c.sing(b,RATE,l,.35,how)
				for n in [60,64,67,71]:b=c.sing(b,RATE,[[8.2,1.6,n]],.15,how)
				save("solo_"+w,pcm(b))
				b=blank(26.)
				for k in 13:b=c.sing(b,RATE,[[k*2.,1.4,48+k*3]],.35,how.merged({"vibrato":0.,"drift":0.,"chorus":0.,"yawn":0.},true))
				save("tuned_"+w,pcm(b))
		elif a.ends_with("-"):            # a tune without its cat, and at the same scale as with it
			var n:=a.trim_suffix("-")
			for gain in [1.,0.]:
				var g=G.new()
				g.cat_gain=gain
				g.rng.seed=1
				g.cats=3
				g.call("_"+n)
				for i in g.buf.size():g.buf[i]*=.5
				save("%s_%d"%[n,gain],pcm(g.buf))
		elif a=="old":
			for n in ["theme","jazz","shop","intense","slowed"]:save("old_"+n,G.new().render(n))
		else:save(a,G.new().render(a))
		print("PASS made %s in %d ms"%[a,Time.get_ticks_msec()-t])
	quit()
