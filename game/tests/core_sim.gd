extends SceneTree
const Clock=preload("res://scripts/core/story_clock.gd")
const B=preload("res://scripts/core/builds.gd")
const R=preload("res://scripts/rules.gd")
const L=preload("res://scripts/lore.gd")
var failures:=0
func expect(ok:bool,key:String):
	if not ok:
		failures+=1
		push_error(key)

func profile(label:String,length:int,hands:int):
	var c:=Clock.new()
	var a:={}
	var d:=c.data(a,1)
	var admitted:=false
	var discovered:=[]
	var stages:=[]
	var seen:=[]
	var calm_count:=0
	var losses:=0
	var recovery:=0
	for attempt in range(1,31):
		c.start(d,attempt)
		var limit:=1 if attempt==1 else length
		if d.relief:calm_count+=1
		for r in range(1,limit+1):
			# One full round in a wrap, then reveal. A loss also starts a new round.
			if recovery>0:
				recovery-=1
				a.wrap_due=[]
				a.wrapped=recovery>0
				d.gap=c.GAP
			var win:=r<limit
			var n:=hands if win else 4
			for hand in n:
				for frame in 18:
					c.active(d,.4)
					if d.relief and d.run_clears<c.CALM_CLEARS:continue
					var event:=c.pending(d,a,admitted,seen)
					match event:
						"advance":c.advance(d,admitted)
						"fakeend","devlog":
							seen.append(event)
							d.gap=c.GAP
						"photo","admit","face":
							if event=="photo":a.group_photo=true
							elif event=="admit":
								expect(a.get("group_photo",false),"photo first")
								admitted=true
							else:
								var st:=L.stage_of(int(d.story),admitted)
								expect(admitted and not stages.has(st),"unique face after admission")
								a.rip_stage=st
								a.wounds=int(a.get("wounds",0))+1
								a.wrap_due=[attempt,r]
								recovery=2
								stages.append(st)
							discovered.append("%s@%d/%d"%[event,attempt,r])
							d.gap=c.GAP
				c.score(d,win and hand==n-1)
			if label=="expert" and attempt==2 and r==26:
				expect(not stages.is_empty(),"missing change on second run")
				expect(L.stage_of(L.story_of(2)+int(.75),false)==2,"legacy reproduction")
		c.loss(d)
		losses+=1
		expect(d.losses==losses,"loss credit")
		if stages.size()==6 and d.story>=50:break
	print(label," ",discovered," calm ",calm_count," losses ",losses)
	expect(stages==[5,6,7,8,9,10],"stage sequence")
	expect(discovered.size()==8 and seen==["fakeend","devlog"],"duplicate or missed events")
	expect(d.story>=50,"retained must remain reachable")

func evaluate(v:Array,ids:Array,rolls:=0,ctx:={})->Dictionary:
	var f:=[]
	for x in v:f.append({"mod":"","v":x})
	return R.evaluate(f,ids,rolls,0,{},0,ctx)

func _init():
	for spec in [["beginner",1,4],["average",6,3],["expert",60,1]]:
		profile(spec[0],spec[1],spec[2])
	var b:=B.new()
	expect(b.cost()==2,"legacy shop")
	b.enabled=true
	for amount in [2,3,4,6,8,10,12]:
		expect(b.cost()==amount,"prices")
		b.refreshes+=1
	b.reset()
	expect(b.cost()==2,"fresh shop")
	expect(evaluate([1,1,1,3,4],["pocket"]).gold==1,"low values")
	expect(evaluate([1,2,4,5,6],["prism"]).t=="large","distinct")
	expect(evaluate([1,1,4,4,3],["tandem"]).t=="full","pairs")
	expect(evaluate([4,1,6,4,1],["tandem"]).t=="two","outside value stays two pair")
	expect(evaluate([4,1,2,4,1],["tandem"]).idx.size()==5,"between pairs includes fifth")
	expect(evaluate([5,1,2,3,1],["recipe"]).t=="five","exact")
	b.commit("large",2,["relay","carry"])
	expect(b.streak==1 and b.extra==1,"relay and bank")
	var set1:=[1,2,3,4,5]
	var base:=evaluate(set1,[])
	expect(evaluate(set1,["relay"],0,{"streak":1}).mult==base.mult+2,"chain")
	b.commit("high",0,["relay","carry"])
	expect(b.streak==0 and b.extra==0,"break chain")
	expect(evaluate(set1,["jar"],0,{"coins":30}).mult==base.mult+4,"saver")
	expect(evaluate(set1,["receipt"],0,{"spent":11}).points==base.points+33,"spend")
	expect(evaluate([1,1,1,1,1],["reverse"]).total==evaluate([6,6,6,6,6],[]).total,"inversion")
	# Same three throws per hand. Deterministic keeps, no bonus coins or upgrades.
	var rng:=RandomNumberGenerator.new()
	var report:={}
	for id in ["sixes","pocket","prism","tandem","recipe","reverse","pairs","low","full","six_combo","low_combo","pair_combo","straight_combo","exact_combo"]:
		var combo:Array={"pairs":[],"low":[],"full":[],"six_combo":["sixes","evens"],"low_combo":["pocket","steps"],"pair_combo":["tandem","cozy"],"straight_combo":["prism","relay"],"exact_combo":["recipe","relay"]}.get(id,[id])
		var strategy:String={"pairs":"tandem","low":"pocket","full":"sixes","six_combo":"sixes","low_combo":"pocket","pair_combo":"tandem","straight_combo":"prism","exact_combo":"recipe"}.get(id,id)
		var chain:=B.new()
		rng.seed=847
		var total:=0
		for j in 1800:
			var v:=[0,0,0,0,0]
			for attempt in 3:
				var prior:=v.duplicate()
				var kept:=[]
				for k in 5:
					var x:int=v[k]
					var draw:=rng.randi_range(1,6)
					var hold:=x==6
					match strategy:
						"pocket","reverse":hold=x==1
						"prism":hold=x>0 and not kept.has(x)
						"tandem":hold=x>0 and prior.count(x)>=2
						"recipe":hold=kept.count(x)<[1,1,2,3,5].count(x)
					if hold:kept.append(x)
					else:v[k]=draw
			var hand:=evaluate(v,combo,0,{"streak":chain.streak})
			total+=hand.total
			chain.commit(hand.t,0,combo)
		report[id]=total/1800
	print("Fixed-seed means, no upgrades. pairs/low/full are no-charm controls ",report)
	print("SIM failures ",failures)
	quit(int(failures>0))
