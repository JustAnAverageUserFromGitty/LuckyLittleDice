extends "res://tests/campaign_sprint.gd"
const R=preload("res://scripts/rules.gd")
const B=preload("res://scripts/core/builds.gd")
const P=preload("res://scripts/core/pantry.gd")
func calc(nums:Array,ids:=[],stamp:="",ctx:={},rolls:=0,lv:={})->Dictionary:
	var f:=[]
	for n in nums:f.append({"v":n,"mod":""})
	f[0].mod=stamp
	return R.evaluate(f,ids,rolls,0,lv,0,ctx)

func run():
	assert(R.CHARMS.size()+B.CARDS.size()>=40 and R.FACES.size()+P.STAMPS.size()>=12 and R.ITEMS.size()+P.FOOD.size()>=10)          # more have come since
	assert(calc([1,1,3,5,6],["skip"]).idx==[0,2,3])
	assert(calc([2,3,4,5,6],["gears"]).mx==2.)
	assert(calc([1,1,2,2,6],["guest"]).idx.size()==5)
	assert(calc([1,1,1,6,6],["bridge"]).t=="five")
	assert(calc([2,2,2,3,6],["baton"],"",{"ready":[0,1,2]}).mx==2.)
	assert(calc([2,2,2,3,6],["switch"],"",{"last":"pair"},0,{"pair":5}).lv==5)
	assert(0 in calc([1,4,4,4,6],[],"spare").idx)
	assert(calc([2,2,3,5,6],[],"twin").points==24)
	assert(calc([3,3,3,2,5],[],"key",{"ready":[0]}).mx==2.)
	assert(calc([4,2,3,5,6],[],"corner").mx==2.)
	assert(calc([5,5,2,3,6],[],"clock",{},2).mult==6)
	assert(calc([6,6,1,2,3],[],"token").gold==2)
	var b=B.new()
	b.enabled=true
	b.stock=["toast","mint","pie","jam","soda"]
	b.begin_round()
	var f:=calc([1,1,2,4,6],[],"",b.context(0,[]))
	assert(f.t=="two" and f.idx.size()==5 and f.mx==2 and b.food.size()==5)
	var levels:={}
	b.commit(f.t,0,[],levels,f.effects)
	assert(b.food==["pie","soda"])
	for nums in [[1,2,3,4,5],[2,2,3,3,3]]:
		f=calc(nums,[],"",b.context(0,[]))
		b.commit(f.t,0,[],levels,f.effects)
		if f.t=="large":assert(b.extra==2)
	assert(levels.pair==3 and b.food.is_empty())
	print("PASS 40/12/10 pool, all scoring and delayed items")
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.tut=-1
	m.seen_shop=true
	assert(not m.builds.enabled)
	m.phase="shop"
	m.builds.enabled=true
	m.coins=60
	m._gen_shop()
	m.refresh()
	await process_frame
	assert(m.shop.size()==4 and m._item(m.shop[0]).c<=7 and m._item(m.shop[1]).c<=7)
	assert(m.shop_row.get_child(0).tooltip_text!="")
	var cards:=[]
	for card in R.CHARMS+B.CARDS:cards.append({"k":"c","id":card.id})
	for id in R.FACES.keys()+P.STAMPS.keys():cards.append({"k":"f","id":id})
	for id in R.ITEMS.keys()+P.FOOD.keys():cards.append({"k":"i","id":id})
	for i in range(0,cards.size(),4):
		m.shop=cards.slice(i,i+4)
		m._build_shop()
		await process_frame
		await process_frame
		for j in m.shop.size():
			var box=m.shop_row.get_child(j).get_child(0)
			var desc=box.get_child(1)
			assert(desc.get_line_count()<=2 and box.get_child(0).size.x<=151,m.shop[j].id)
	print("PASS scanned ",cards.size()," cards")
	for price in [2,3,4,6,8,10]:
		assert(m.builds.cost()==price)
		m.reroll_shop()
		await process_frame
	assert(m.coins==27)
	for id in P.STAMPS:
		m.pending=id
		m.refresh()
		assert(P.STAMPS[id].n in m.faces_lbls[0].get_child(0).tooltip_text)
		m.apply_sticker(0,P.STAMPS[id].v-1)
		await create_timer(.55).timeout
		assert(m.dice[0][P.STAMPS[id].v-1].mod==id)
	m._use_treat("cocoa")
	assert(m.powers.charge==[1,1,1,1,1])
	m.start_round()
	var times:=[]
	for quick in [false,true]:
		m.new_hand()
		m.builds.quick=quick
		seed(42)
		m.do_roll()
		var frames:=0
		while m.busy and frames<90:
			await process_frame
			frames+=1
		assert(not m.busy and frames>1)
		times.append(frames)
	assert(times[1]<times[0])
	m.target=999999
	m.powers.double=true
	m.cur=[0,1,2,3,4]
	m.refresh()
	var r=m._evaluate(m._cur_faces())
	var expected:int=r.total*2+(m.seat.reward if m.seat.eligible(m,r.idx) else 0)+m.fears.bonus(r)
	assert(m.preview_lbl.text.ends_with(str(expected)))
	m.do_score()
	assert(m.score==expected)
	print("PASS prices, six live sticker placements, Cocoa, Mags preview and roll frames ",times)
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()
