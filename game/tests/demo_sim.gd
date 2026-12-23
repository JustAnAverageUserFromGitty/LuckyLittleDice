extends "res://tests/balance_sim.gd"
## How far the demo's goals let people get: the simple player from balance_sim.gd, with only the demo's charms. -s tests/demo_sim.gd
const Demo := preload("res://scripts/demo.gd")
func go(plan:Array,growth:float)->int:
	var charms:=[]
	var levels:={}
	for r in range(1,17):
		var score:=0
		for h in 4:
			var res:=_hand(charms,levels,r-1,0)
			levels[res["t"]]=levels.get(res["t"],0)+1
			score+=res["total"]
		if score<Demo.goal(r,growth):return r
		if r%2==1 and not plan.is_empty():charms.append(plan.pop_front())
	return 16
func _init()->void:
	rng.seed=7
	for g in [1.2,1.23,1.26,1.29,1.32]:
		for plan in [["pairs","sixes"],["pairs","grow","sixes","patience","cozy"]]:
			var past:=0
			var five:=0
			var ten:=0
			for k in 1500:
				var r:=go(plan.duplicate(),g)
				if r>15:past+=1
				if r>5:five+=1
				if r>10:ten+=1
			print("growth ",g," goal15 ",Demo.goal(15,g)," charms ",plan.size(),": past 5 ",five/15,"%  past 10 ",ten/15,"%  past 15 ",past/15,"%")
	quit()
