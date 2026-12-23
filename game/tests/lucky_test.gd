extends SceneTree
## Luck, order and copies (core/lucky.gd and rules.gd).   -s tests/lucky_test.gd [-- same OLD_RULES.gd]
##   same   every charm that was there before still counts exactly what it did, on random hands against an older rules.gd
##   (none) odds as they are written, copies, order, previews without luck, weighted dice, prices
const R:=preload("res://scripts/rules.gd")
const Lucky:=preload("res://scripts/core/lucky.gd")
const Builds:=preload("res://scripts/core/builds.gd")
const Pantry:=preload("res://scripts/core/pantry.gd")
var bad:=0
func check(ok:bool,what:String):
	if not ok:
		bad+=1
		print("FAIL ",what)

func _init():
	seed(7)
	var args:=OS.get_cmdline_user_args()
	if args.has("same"):same(args[args.find("same")+1])
	else:
		odds()
		copies()
		row()
		dice_()
		words()
	print("PASS lucky" if bad==0 else "FAILED lucky %d"%bad)
	quit(0 if bad==0 else 1)

func plain(v:Array)->Array:return v.map(func(x):return {"v":x,"mod":""})

func same(path:String):
	var Old:=GDScript.new()
	Old.source_code=FileAccess.get_file_as_string(path)
	check(Old.reload()==OK,"the older rules load")
	var pool:Array=(R.CHARMS+Builds.CARDS).map(func(c):return c.id)
	var stickers:Array=[""]+R.FACES.keys()+Pantry.STAMPS.keys()
	var food:=Pantry.FOOD.keys()
	var other:=0
	for n in 40000:
		pool.shuffle()
		var charms:Array=pool.slice(0,randi()%6)
		var faces:=[]
		for i in 5:
			var mod:String=stickers.pick_random() if randf()<.3 else ""
			var v:=randi_range(1,6)
			if mod!="":v=R.FACES[mod].v if mod in R.FACES else Pantry.STAMPS[mod].v
			faces.append({"v":v,"mod":mod,"lv":randi_range(1,2)})
		var with:={"coins":randi()%30,"spent":randi()%12,"streak":randi()%4,"ready":[[],[0,1,2],[1,3]].pick_random(),"last":["","pair","three","large"].pick_random(),
			"food":[food.pick_random()] if randf()<.2 else [],"trial":randf()<.3,"income_limit":6,"played":randi()%4,"left":randi_range(1,4),"glow":randf(),"marble":randf()<.1}
		var levels:={"pair":randi()%6,"three":randi()%6,"large":randi()%3}
		var q:=[charms,randi()%3,randi()%9,levels,randi()%14,with]
		var a:Dictionary=Old.evaluate(faces.duplicate(true),q[0],q[1],q[2],q[3],q[4],q[5])
		var b:Dictionary=R.evaluate(faces.duplicate(true),q[0],q[1],q[2],q[3],q[4],q[5])
		for k in ["t","lv","idx","points","mult","gold","total","effects"]:
			if a[k]!=b[k] and not (k=="total" and absi(a[k]-b[k])<=1):
				other+=1
				if other<6:print("OTHER ",k," ",a[k]," ",b[k]," ",charms," ",faces.map(func(f):return str(f.v)+f.mod))
				break
	print("40000 hands, ",other," different")
	check(other==0,"%d hands count differently"%other)

func odds():
	var luck:=RandomNumberGenerator.new()
	luck.seed=11
	var hand:=plain([6,6,2,3,5])
	for q in [["flip",2.],["eight",8.],["scratch",6.]]:
		for more in [[],["clover"]]:
			var hits:=0
			for i in 20000:hits+=R.evaluate(hand,[q[0]]+more,0,0,{},0,{"luck":luck}).hits
			var said_:float=minf(1.,(2. if not more.is_empty() else 1.)/q[1])
			check(absf(hits/20000.-said_)<.012,"%s %s: %.3f, the card says %.3f"%[q[0],more,hits/20000.,said_])
	# Two sixes, two chances.
	var mean:=0.
	for i in 20000:mean+=R.evaluate(hand,["wish"],0,0,{},0,{"luck":luck}).hits/20000.
	check(absf(mean-2/3.)<.02,"wishbone, one chance for each 6: %.3f"%mean)
	# A preview never shows luck, and says that there is some.
	for id in ["flip","eight","scratch","wish"]:
		var none:=R.evaluate(hand,[],0,0,{},0,{})
		for i in 50:
			var r:=R.evaluate(hand,[id],0,0,{},0,{})
			check(r.total==none.total and r.gold==0 and r.maybe>0,"preview of "+id)
	# A wild sticker must not try its luck six times.
	var wild:=hand.duplicate(true)
	wild[4]={"v":0,"mod":"wild"}
	var got:=0
	for i in 20000:got+=R.evaluate(wild,["eight"],0,0,{},0,{"luck":luck}).hits
	check(absf(got/20000.-.125)<.01,"the wild sticker keeps the odds: %.3f"%(got/20000.))
	check(R.evaluate(wild,["eight"],0,0,{},0,{"luck":luck}).t==R.evaluate(wild,["eight"],0,0,{},0,{}).t,"and scores what the preview said")
	# The crystal cracks one time in four, the lucky one pays as it says.
	var face:=hand.duplicate(true)
	face[0]={"v":4,"mod":"crystal"}
	face[1]={"v":4,"mod":"lucky"}
	var cracks:=0
	for i in 20000:cracks+=R.evaluate(face,[],0,0,{},0,{"luck":luck}).cracked.size()
	check(absf(cracks/20000.-.25)<.015,"crystal %.3f"%(cracks/20000.))
	check(R.evaluate(face,[],0,0,{},0,{}).cracked.is_empty(),"and never while he looks")

func copies():
	check(Lucky.effective(["tracing","odd","leader"])==["odd","odd","odd"],"the top one is itself a copy that ends at odd... %s"%[Lucky.effective(["tracing","odd","leader"])])
	check(Lucky.effective(["odd","tracing","leader"])==["odd","odd","odd"],"through one another")
	check(Lucky.effective(["leader","odd"])==["","odd"],"the leader has nobody to follow")
	check(Lucky.effective(["odd","tracing"])==["odd",""],"nothing below it")
	check(Lucky.effective(["tracing","leader"])==["",""],"round and round")
	var hand:=plain([3,3,5,1,1])
	var one:=R.evaluate(hand,["odd"],0,0,{},0,{})
	var two:=R.evaluate(hand,["tracing","odd"],0,0,{},0,{})
	check(two.mult-one.mult==2,"a copy does it once more")
	for id in ["jackpot","grow","echo","momentum","sixes","steps","hug","piggy"]:
		var v:=plain([6,6,6,6,6] if id in ["jackpot","sixes"] else [1,2,3,4,5])
		var a:=R.evaluate(v,[id],0,4,{},5,{})
		var b:=R.evaluate(v,["tracing",id],0,4,{},5,{})
		check(b.total>a.total or b.gold>a.gold,"copies "+id)

func row():
	var hand:=plain([6,6,2,3,5])
	var base:=R.evaluate(hand,[],0,0,{},0,{})
	var x:=func(c:Array,with:={}):return R.evaluate(hand,c,0,0,{},0,with)
	check(is_equal_approx(x.call(["domino","odd","evens"]).mx,1.2) and is_equal_approx(x.call(["odd","evens","domino"]).mx,1.),"dominoes count what lies below")
	check(is_equal_approx(x.call(["fuzzy","weight6","weight1"]).mx,2.25),"fuzzy dice")
	check(is_equal_approx(x.call(["crown","odd","evens","still"]).mx,1.728),"paper crown %s"%x.call(["crown","odd","evens","still"]).mx)
	check(x.call(["raffle"],{"grown":{"raffle":6}}).mult==base.mult+6,"raffle, two of them scored")
	check(x.call(["sock","tracing","hungry"],{"grown":{"sock":3,"hungry":8}}).mult==base.mult+3+16,"what has grown, and its copy")
	var f:Array=x.call(["odd","domino","weight6"]).fired
	check(f==[[1,"x1.1",-1]],"it says which one did what: %s"%[f])

func dice_():
	for q in [[["weight6"],{6:.05}],[["weight6","tracing"],{6:.05}],[["tracing","weight6"],{6:.10}],[["leader","weight6","weight1"],{6:.05,1:.05}],[["weight6","weight1","weight3","tracing","leader"],{6:.15,1:.05,3:.05}]]:
		var w:=Lucky.weights(q[0])
		var all_:=0.
		for v in w:all_+=w[v]
		for v in q[1]:
			var p:float=(1.-all_)/6.+w.get(v,0.)
			check(absf(p-1/6.-q[1][v])<.0001,"%s: %d comes %.3f more often"%[q[0],v,p-1/6.])
		check(all_<1.,"possible")

## Every card says what it does in two lines of its size, and costs something.
func words():
	var ids:={}
	for c in R.CHARMS+Builds.CARDS+Lucky.CARDS:
		check(not ids.has(c.id),"one id each: "+c.id)
		ids[c.id]=true
	for c in Lucky.CARDS:check(c.n.length()<=16 and c.d.length()<=58 and c.c in range(3,11),"%s fits: %d %d"%[c.id,c.n.length(),c.d.length()])
