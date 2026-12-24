extends "res://tests/dice_alpha.gd"
## Astra's 27 trial items among the ordinary ones (Settings, "More shop items"): they turn up, can be bought, do what the card says, and can be
## copied. Today's 16 charms and the ordinary prices stay. The demo never has them.   -s tests/all_items.gd     (with a renderer for the card check)
const Lucky_:=preload("res://scripts/core/lucky.gd")
var bad:=0
func ok(is_:bool,what:String):
	if not is_:
		bad+=1
		print("FAIL ",what)

func run():
	# A copy does what it copies: these add something, so twice is more.
	for q in [[[2,2,1,3,5],"pocket",{}],[[2,3,4,5,6],"gears",{}],[[2,2,2,3,6],"baton",{"ready":[0,1,2]}],[[2,2,2,3,6],"relay",{"streak":2}],[[2,2,3,5,6],"jar",{"coins":15}],[[2,2,3,5,6],"receipt",{"spent":8}]]:
		var one:Dictionary=calc(q[0],[q[1]],"",q[2])
		var two:Dictionary=calc(q[0],["tracing",q[1]],"",q[2])
		ok(two.total>=one.total and (two.total>one.total or two.gold>one.gold),"Tracing Paper copies "+q[1])
	# Those that change what the hand counts as: once is enough, and a copy may not undo it.
	for q in [[[1,1,3,5,6],"skip"],[[1,1,2,2,6],"guest"],[[1,1,1,6,6],"bridge"],[[1,2,3,4,6],"prism"],[[1,1,2,3,3],"tandem"],[[1,1,2,3,5],"recipe"],[[1,1,2,3,4],"reverse"]]:
		ok(calc(q[0],["tracing",q[1]]).total==calc(q[0],[q[1]]).total,"a copy leaves %s as it is"%q[1])
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.tut=-1
	m.seen_shop=true
	m.phase="shop"
	var trial:=B.CARDS.map(func(c):return c.id)
	for joined in [false,true]:
		m.builds.joined=joined
		var seen_:={}
		var lucky_:=0
		for n in 1500:
			m.round_n=1+n%12
			m.charms=[[],["pairs"],["skip"],["flip","odd","jar"]][n%4].duplicate()
			m.builds.refreshes=n%3
			m._gen_shop()
			ok(m.shop.size()<=4,"four cards at most")
			var ids:Array=m.shop.map(func(q):return str(q.k)+str(q.id))
			for id in ids:
				ok(ids.count(id)==1,"twice in one shop: "+id)
				seen_[id]=true
			for q in m.shop:
				if q.k=="c":ok(not q.id in m.charms,"he has it already: "+q.id)
			if m.shop.any(func(q):return q.k=="c" and q.id in Lucky_.CARDS.map(func(c):return c.id)):lucky_+=1
		var missing:=[]
		for id in trial.map(func(id):return "c"+id)+P.STAMPS.keys().map(func(id):return "f"+id)+P.FOOD.keys().map(func(id):return "i"+id):
			if joined!=seen_.has(id):missing.append(id)
		ok(missing.is_empty(),"%s with the switch %s: %s"%["never seen" if joined else "seen",joined,missing])
		ok(lucky_>200,"today's charms still come: %d of 1500"%lucky_)
		print("  switch %s: %d different things, one of today's 16 charms in %d of 1500 shops"%[joined,seen_.size(),lucky_])
	# The ordinary prices.
	m.builds.shop_opens(false)
	ok(m.builds.cost()==2,"first reroll 2")
	# Every one of the 27 is really bought, with a click on its card.
	for id in trial:
		m.charms=[]
		m.coins=20
		m.shop=[{"k":"c","id":id}]
		m._build_shop()
		m.buy(0)
		ok(m.charms==[id] and m.coins==20-m.R.price(id),"bought "+id)
	m.charms=[]
	for id in P.FOOD:
		m.coins=20
		m.builds.stock.clear()
		m.powers.charge=[0,0,0,0,0]
		m.shop=[{"k":"i","id":id}]
		m._build_shop()
		m.buy(0)
		ok(m.coins==20-int(P.FOOD[id].c) and (id in m.builds.stock or id=="cocoa" and m.powers.charge.any(func(c):return c>0)),"bought "+id)
	# Receipt: never more than its card says, also at the ordinary prices.
	m.builds.spent=40
	ok(calc([2,2,3,5,6],["receipt"],"",m.builds.context(0,[])).points-calc([2,2,3,5,6]).points==36,"Receipt gives 36 at most")
	# A scene at the table gives back what was bought and what was going on.
	m.builds.stock=["pie"]
	m.builds.food=["jam"]
	m.builds.streak=2
	m.builds.last="full"
	var was:Dictionary=m.builds.now()
	m.builds.commit("pair",1,["carry"],{},["jam"])
	m.builds.begin_round()
	m.builds.back(was)
	ok(m.builds.stock==["pie"] and m.builds.food==["jam"] and m.builds.streak==2 and m.builds.last=="full" and m.builds.extra==0,"a scene gives it back")
	print("FAILED %d"%bad if bad else "PASS all items")
	m.free()
	quit(1 if bad else 0)
