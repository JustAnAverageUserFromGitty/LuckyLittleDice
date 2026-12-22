extends SceneTree
## Deterministic standalone economy model. No narrative, saves, microphones or player data.
const R=preload("res://scripts/rules.gd")
const B=preload("res://scripts/core/builds.gd")
const P=preload("res://scripts/core/pantry.gd")
const N=80
const CAP=20
const PATHS:={
	"six":["sixes","weight6","dreams","jackpot"],
	"low":["steps","pocket","tiny","recipe"],
	"odd":["odd","skip","weight1","weight3"],
	"even":["evens","gears","weight6","guest"],
	"straight":["prism","streak","hug","switch"],
	"pairs":["pairs","tandem","guest","cozy"],
	"house":["cozy","tandem","bridge","hug"],
	"early":["patience","carry","jar","baton"],
	"late":["allin","relay","third","momentum"]}
const SCALE=["echo","rent","grow","film","momentum","collector","relay"]
var report:={}
var dice:=[]
var c:=[]
var b
var lv:={}
var coins:=4
var mom:=0
var charge:=[]
var style:=""
var stats:Dictionary
var skill:=0
var sim_seed:=0
var pool:Array
var variant:=""
var wild:=false

func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	if "offers" in OS.get_cmdline_user_args():
		for mode in ["standard","trial","cheaper","complement","try_pair"]:
			variant=mode
			pool=R.CHARMS+(B.CARDS if mode!="standard" else [])
			for tier in 3:
				skill=tier
				style="adaptive"
				stats={"offers":{},"buys":{},"refresh":0,"cap":0,"both":0}
				var total:=0
				var sets:={}
				var wallets:=0
				var scale:=[0,0,0,0]
				for run in N:
					sim_seed=73000+run*4096
					var reached:=play(mode!="standard")
					total+=reached
					wallets+=coins
					c.sort()
					bump(sets,",".join(c))
					var k:=0 if c.filter(func(id):return id in SCALE).size()<2 else 2
					scale[k]+=1
					scale[k+1]+=reached
				print("STUDY ",mode," ",tier," ",[total/float(N),sets.size(),stats.cap,wallets/float(N),stats.both,scale])
		quit()
		return
	if "isolate" in OS.get_cmdline_user_args():
		for mode in ["standard","trial","flat","uncapped","old_charms","old_stamps","old_treats","old_deal","cheaper"]:
			variant=mode
			pool=R.CHARMS+(B.CARDS if mode not in ["standard","old_charms"] else [])
			style="adaptive"
			var means:=[]
			for tier in 3:
				skill=tier
				stats={"offers":{},"buys":{},"refresh":0,"cap":0}
				var total:=0
				for run in N:
					sim_seed=73000+run*4096
					total+=play(mode!="standard")
				means.append(total/float(N))
			print("FACTOR ",mode," ",means)
		quit()
		return
	for trial in [false,true]:
		pool=R.CHARMS+(B.CARDS if trial else [])
		for tier in 3:
			skill=tier
			for strategy in (["adaptive"]+PATHS.keys() if tier==2 else ["adaptive"]):
				style=strategy
				stats={"offers":{},"buys":{},"ends":{},"pairs":{},"round":0,"wallet":0,"peak":0,"refresh":0,"cap":0}
				for run in N:
					sim_seed=73000+run*4096
					var reached:=play(trial)
					stats.round+=reached
					stats.wallet+=coins
					stats.peak=maxi(stats.peak,coins)
					bump(stats.ends,str(reached))
					var ordered:=c.duplicate()
					ordered.sort()
					for i in ordered.size():
						for j in range(i+1,ordered.size()):
							var k:String=ordered[i]+"+"+ordered[j]
							if not stats.pairs.has(k):stats.pairs[k]=[0,0]
							stats.pairs[k][0]+=1
							stats.pairs[k][1]+=reached
				var key:=("trial" if trial else "base")+str(skill)+"_"+style
				report[key]=stats
				print(key," ",stats.round/float(N)," wallet ",stats.wallet/float(N))
	var out:=FileAccess.open(ProjectSettings.globalize_path("res://").path_join("../docs/core/dice-results.json"),FileAccess.WRITE)
	assert(out!=null)
	out.store_string(JSON.stringify({"runs":N,"cap":CAP,"groups":report},"\t"))
	out.close()
	print("PASS study")
	quit()

func bump(dict:Dictionary,id:String):
	dict[id]=int(dict.get(id,0))+1

func play(trial:bool)->int:
	coins=4
	c=[]
	mom=0
	lv={}
	b=B.new()
	b.enabled=trial
	if variant=="flat":
		b.prices=[2]
		b.price_step=0
	if variant=="uncapped":
		b.receipt_limit=99999
		b.income_limit=99999
	charge=[0,0,0,0,0]
	wild=false
	dice=[]
	for i in 5:
		var sides:=[]
		for v in range(1,7):sides.append({"v":v,"mod":""})
		dice.append(sides)
	var treat:=""
	for rd in range(1,CAP+1):
		b.begin_round()
		var target:=R.target(rd,1)
		if treat=="penny":target=roundi(target*.085)*10
		var hands:=4+int(treat=="snack")
		var score:=0
		while hands>0 and score<target:
			seed(sim_seed+rd*96+hands)
			var r:=hand(rd,3+int(treat=="juice")+b.extra,target-score)
			b.commit(r.t,r.left,c,lv,r.effects)
			bump(lv,r.t)
			var dbl:bool=skill>0 and charge[2]>=3 and (r.t in R.BIG or hands==1)
			if dbl:charge[2]=0
			for i in r.idx:charge[i]=mini(charge[i]+1,4 if i==4 else 3)
			score+=r.total*(2 if dbl else 1)
			coins+=r.gold
			if "momentum" in c and r.t in R.BIG:mom+=1
			hands-=1
		if score<target:return rd
		if rd==CAP:
			stats.cap+=1
			return rd
		coins+=3+hands
		seed(sim_seed+rd*96+64)
		treat=shop(rd)
	return CAP

func hand(rd:int,left:int,goal:int)->Dictionary:
	var faces:=[]
	var keep:=[]
	var ready:=[]
	for i in 5:
		if charge[i]>=(4 if i==4 else 3):ready.append(i)
	var ctx:Dictionary=b.context(coins,ready)
	b.extra=0
	var weights:=[]
	for v in [6,1,3]:
		if "weight"+str(v) in c:weights.append(v)
	var first:=left
	var best:Dictionary
	while left>0:
		left-=1
		var v:=[]
		for i in 5:
			if i not in keep:
				var side:=randi()%6
				var w:=int(randf()*(6-weights.size())/.30)
				if w<weights.size():
					var options:=[]
					for k in 6:
						if dice[i][k].v==weights[w]:options.append(k)
					if options.size():side=options.pick_random()
				if faces.size()<=i:faces.append(dice[i][side])
				else:faces[i]=dice[i][side]
			v.append(faces[i].v)
		best=R.evaluate(faces,c,left,mom,lv,rd-1,ctx)
		best.left=left
		if skill==0 and left<first-1:break
		if skill>0 and (best.total>=goal or best.t in ["large","full","five","four"]):break
		if skill==2 and ((style=="early" and best.t!="high") or ("patience" in c and best.total>=170)):break
		keep=[]
		var route:=style
		if route=="adaptive":
			route="straight" if "prism" in c or "streak" in c else ("low" if "steps" in c or "pocket" in c else "pairs")
		var chosen:int=v[0]
		for x in v:
			if v.count(x)>v.count(chosen) or (v.count(x)==v.count(chosen) and x>chosen):chosen=x
		var unique:=[]
		for i in 5:
			var x:int=v[i]
			var lock:bool=x==chosen
			if skill==2:
				match route:
					"six":lock=x==6
					"low":lock=x<=2
					"odd":lock=x%2==1
					"even":lock=x%2==0
					"straight":lock=x not in unique
					"pairs","house":lock=v.count(x)>=2
				if x==0:lock=true
			if lock:keep.append(i)
			unique.append(x)
		if keep.size()==5:break
	return best

func shop(rd:int)->String:
	b.refreshes=0
	var treat:=""
	for visit in 3:
		var paired:=variant in ["complement","try_pair"]
		var offers:=P.deal(pool,c,rd,b.refreshes,b.enabled and variant!="old_deal",paired)
		if variant=="cheaper":
			offers=offers.duplicate(true)
			for offer in offers:offer.c=maxi(1,offer.c-1)
		var stamps:=R.FACES.duplicate()
		var items:=R.ITEMS.duplicate()
		if b.enabled:
			if variant!="old_stamps":stamps.merge(P.STAMPS)
			if variant!="old_treats":items.merge(P.FOOD)
		var ids:=stamps.keys()
		ids.shuffle()
		var sticker:String=ids[0]
		var snack:String=items.keys().pick_random()
		for card in offers:bump(stats.offers,card.id)
		bump(stats.offers,sticker)
		bump(stats.offers,snack)
		var choice:={}
		var rank:=-1
		for card in offers:
			if c.size()>=5 or card.c>coins:continue
			var score:=1
			if card.id in SCALE:score=5
			if card.id in PATHS.get(style,[]):score=7
			if card.id in ["still","reverse"]:score=0
			if skill==0:score=1
			if variant=="try_pair" and rd==1 and visit==0 and offers[0].c+offers[1].c<=coins:score=6
			if score>rank:
				rank=score
				choice=card
		if rank>0 and (skill<2 or rank>=5 or visit==2 or coins<8):
			c.append(choice.id)
			bump(stats.buys,choice.id)
			coins-=choice.c
			b.spent+=choice.c
			if paired and rd==1 and visit==0:
				for other in offers:
					if other.id not in c and other.c<=coins and c.size()<5:
						c.append(other.id)
						bump(stats.buys,other.id)
						stats.both+=1
						coins-=other.c
						b.spent+=other.c
		elif skill==2 and visit<2 and c.size()<5 and coins>=8+b.cost():
			coins-=b.cost()
			b.spent+=b.cost()
			b.refreshes+=1
			stats.refresh+=1
			continue
		if skill>0 and coins>=stamps[sticker].c and (sticker!="wild" or not wild):
			var f:Dictionary=stamps[sticker]
			var seat:=rd%5
			var side:=0 if style!="low" else 5
			while side in range(0,6) and dice[seat][side].mod!="":side+=-1 if style=="low" else 1
			if side in range(0,6):
				dice[seat][side]={"v":f.v,"mod":sticker}
				if sticker=="wild":wild=true
				bump(stats.buys,sticker)
				coins-=f.c
				b.spent+=f.c
		if coins>=items[snack].c and (rd>=5 or skill==0):
			coins-=items[snack].c
			b.spent+=items[snack].c
			bump(stats.buys,snack)
			treat=snack
			if snack=="book":
				var k:="pair"
				for id in lv:
					if lv[id]>lv.get(k,0):k=id
				lv[k]=lv.get(k,0)+2
			elif snack=="cocoa":
				for i in 5:charge[i]=mini(charge[i]+1,4 if i==4 else 3)
			elif snack in P.FOOD:b.stock.append(snack)
		break
	return treat
