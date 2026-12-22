extends SceneTree
## What a charm is worth on its own: average points a hand, against no charm. One strategy for all: keep the most common number.
const R:=preload("res://scripts/rules.gd")
const HANDS:=24000
func _init():
	var out:=[]
	var base:=_mean([],1)
	for c in R.CHARMS:out.append([snappedf(_mean([c.id],1)/base,.01),c.id,c.c])
	out.sort()
	print("BASE ",snappedf(base,.1))
	for q in out:print("  x%.2f  %-10s %d coins%s"%[q[0],q[1],q[2],"   NEW" if q[1] in ["middle","bookends","ladder","lonely","heavy","lastlight","thirteen","parrot","nightlight","glass","stub","frame","button","tag"] else ""])
	quit()
func _mean(charms:Array,seed_:int)->float:
	var g:=RandomNumberGenerator.new()
	g.seed=seed_
	var sum:=0.
	var last:=""
	for h in HANDS:
		var v:=[]
		for i in 5:v.append(g.randi_range(1,6))
		for roll in 2:
			var best:int=v[0]
			for x in v:if v.count(x)>v.count(best) or (v.count(x)==v.count(best) and x>best):best=x
			for i in 5:if v[i]!=best:v[i]=g.randi_range(1,6)
		var faces:=v.map(func(x):return {"v":x,"mod":""})
		var r:=R.evaluate(faces,charms,0,0,{},2,{"last":last,"left":4-h%4,"glow":.65,"played":h%4})
		sum+=r.total
		last=r.t
	return sum/HANDS
