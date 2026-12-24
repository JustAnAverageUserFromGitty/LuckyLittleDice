extends SceneTree
## What the luck charms are worth, and what they do to a whole run.   -s tests/lucky_balance.gd -- worth | runs OLD|NEW|ALL [n] [seed]
##   ALL: with the 15 cards of the trial as well (Settings, "More shop items")
##   worth  average points a hand against no charm, next to some that were there before
##   runs   whole runs with a player who keeps the most common number and buys what helps most of what the shop shows. OLD: without core/lucky.gd
const R:=preload("res://scripts/rules.gd")
const Lucky:=preload("res://scripts/core/lucky.gd")
const Pantry:=preload("res://scripts/core/pantry.gd")
var luck:=RandomNumberGenerator.new()
var now_:={"coins":0,"spent":0,"streak":0,"last":""}     # what the trial cards look at
var hands_:=[]                                # [values, rolls left], played beforehand: every charm is judged on the same ones
func _init():
	seed(21 if OS.get_cmdline_user_args().size()<4 else int(OS.get_cmdline_user_args()[3]))
	luck.seed=4
	for n in 6000:hands_.append(_play([]))
	var args:=OS.get_cmdline_user_args()
	if args[0]=="worth":worth()
	else:runs(args[1]!="OLD",int(args[2]) if args.size()>2 else 200,args[1]=="ALL")
	quit()

func _face(charms:Array)->int:
	var t:=randf()
	var w:=Lucky.weights(charms)
	for v in w:
		if t<w[v]:return v
		t-=w[v]
	return randi_range(1,6)

func _play(charms:Array)->Array:
	var v:=[]
	for i in 5:v.append(_face(charms))
	var rolls:=2
	var free:=3 if "doover" in Lucky.effective(charms) else 0
	var chance:=(2. if "clover" in charms else 1.)/3.
	while rolls>0:
		var best:int=v[0]
		for x in v:if v.count(x)>v.count(best) or (v.count(x)==v.count(best) and x>best):best=x
		if v.count(best)==5:break
		for i in 5:if v[i]!=best:v[i]=_face(charms)
		if free>0 and randf()<chance:free-=1
		else:rolls-=1
	return [v,rolls]

func _score(charms:Array,h:Array,n:int,round_n:int,grown:={},levels:={},real:=true)->Dictionary:
	var with:={"last":"","left":4-n%4,"glow":.65,"played":n%4,"grown":grown}
	with.merge(now_,true)
	if real:with.luck=luck
	return R.evaluate(h[0].map(func(x):return {"v":x,"mod":""}),charms,h[1],int(grown.get("momentum",0)),levels,round_n-1,with)

func _mean(charms:Array,round_n:int,many:int,grown:={})->float:
	var sum:=0.
	for n in many:
		grown.raffle=n%6+1
		sum+=_score(charms,hands_[n] if not ("doover" in charms or charms.any(func(c):return c in Lucky.WEIGHTS)) else _play(charms),n,round_n,grown).total
	return sum/many

func worth():
	var base:=_mean([],3,6000)
	var out:=[]
	for c in R.CHARMS+Lucky.CARDS:out.append([snappedf(_mean([c.id],3,6000,{"sock":4,"window":4,"hungry":10})/base,.01),c.id,c.c,c in Lucky.CARDS])
	out.sort()
	print("BASE %.1f a hand, round 3. Sock and window at +4, box at +10"%base)
	for q in out:print("  x%.2f  %-10s %d coins%s"%[q[0],q[1],q[2],"   NEW" if q[3] else ""])
	for set_ in [["tracing","eight","clover"],["clover","flip","eight","sock"],["leader","hug","dreams"],["crown","pairs","allin","still","tracing"],["fuzzy","weight6","weight1","weight3"],["domino","pairs","allin","steps","lonely"],["tracing","dreams"],["grow","dreams"]]:
		print("  x%.2f  %s"%[_mean(set_,3,6000,{"sock":6})/base," + ".join(set_)])

func _best_place(charms:Array,id:String,round_n:int,grown:Dictionary)->Array:
	var most:=[-1.,[]]
	var places:=[charms.size()] if not id in Lucky.ORDER and not charms.any(func(c):return c in Lucky.ORDER) else range(charms.size()+1)
	for at in places:
		var c:=charms.duplicate()
		c.insert(at,id)
		var x:=_mean(c,round_n,60,grown.duplicate())
		if x>most[0]:most=[x,c]
	return most

func runs(new_:bool,many:int,all_:=false):
	var shop:=preload("res://scripts/core/builds.gd").new()
	var ends:=[]
	var bought:={}
	for n in many:
		var charms:=[]
		var coins:=4
		var levels:={}
		var grown:={}
		var r:=1
		now_={"coins":4,"spent":0,"streak":0,"last":""}
		while r<40:
			if "hungry" in charms and r>1:
				var at:=charms.find("hungry")
				if at+1<charms.size():
					grown.hungry=int(grown.get("hungry",0))+2*R.price(charms[at+1])
					charms.remove_at(at+1)
			grown.raffle=randi_range(1,6)
			var score:=0
			var left:=4
			while left>0 and score<R.target(r,3):
				var q:=_score(charms,_play(charms),4-left,r,grown,levels)
				score+=q.total
				coins+=q.gold
				now_={"coins":coins,"spent":0,"last":q.t,"streak":mini(3,now_.streak+1) if "relay" in charms and q.t in ["three","small","full","large","four","five"] else 0}
				levels[q.t]=levels.get(q.t,0)+1
				if "momentum" in charms and q.t in R.BIG:grown.momentum=int(grown.get("momentum",0))+1
				if "sock" in charms:grown.sock=int(grown.get("sock",0))+q.misses
				left-=1
			if score<R.target(r,3):break
			coins+=3+left
			var paid:=0
			for refresh in 5:
				var offers:=Pantry.deal(R.CHARMS+(shop.CARDS if all_ else []),charms,r,refresh,false)
				if all_:offers=shop.join(offers,charms)
				if new_:offers=Lucky.deal(offers,charms,r)
				var now:=_mean(charms,r+1,60,grown.duplicate())
				var pick:=[now*1.03,[],null]
				for c in offers:
					if c.c>coins:continue
					var trial:=charms
					if charms.size()>=5:
						# He lets go of the one that helps least.
						var worst:=[INF,null]
						for id in charms:
							var without:=charms.filter(func(k):return k!=id)
							var x:=-_mean(without,r+1,40,grown.duplicate())
							if x<worst[0]:worst=[x,without]
						trial=worst[1]
					var got:=_best_place(trial,c.id,r+1,grown)
					if got[0]>pick[0]:pick=[got[0],got[1],c]
				if pick[2]!=null:
					charms=pick[1]
					coins-=pick[2].c
					now_.spent=mini(12,now_.spent+pick[2].c)
					bought[pick[2].id]=bought.get(pick[2].id,0)+1
				var cost:=2+paid if new_ else 2
				if coins<cost+7:break
				coins-=cost
				now_.spent=mini(12,now_.spent+cost)
				paid+=1
				if "window" in charms:grown.window=int(grown.get("window",0))+1
			r+=1
		ends.append(r)
	ends.sort()
	var sum:=0.
	for e in ends:sum+=e
	print("RUNS %s  %d runs: round %.2f on average, middle %d, one in ten gets to %d, longest %d"%["ALL" if all_ else "NEW" if new_ else "OLD",many,sum/many,ends[many/2],ends[many*9/10],ends[-1]])
	var most:=bought.keys()
	most.sort_custom(func(a,b):return bought[a]>bought[b])
	print("  bought: "+", ".join(most.slice(0,16).map(func(id):return "%s %d"%[id,bought[id]])))
