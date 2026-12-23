extends SceneTree
## The new charms at the real table and in the real shop, as a player meets them.   -s tests/lucky_table.gd -- [shots]
const R:=preload("res://scripts/rules.gd")
const Lucky:=preload("res://scripts/core/lucky.gd")
var m
var n:=0
var failed:=false
func check(ok:bool,what:String):
	print(("ok   " if ok else "FAIL ")+what)
	if not ok:failed=true
func wait(s:float):await create_timer(s).timeout
func shot(what:String):
	if not OS.get_cmdline_user_args().has("shots"):return
	n+=1
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("user://lk_%02d_%s.jpg"%[n,what],.95)
func quiet():
	m.meta.lines_off=true if "lines_off" in m.meta else false
func settled():
	m.glow=m.hz.glow_max()
	for i in 2400:
		if not m.busy and not m.scene():return
		await process_frame
	print("STUCK busy ",m.busy," phase ",m.phase)
func hand(v:Array):
	for i in 5:
		for k in 6:if m.dice[i][k].v==v[i]:m.cur[i]=k
	m.refresh()
func _init():
	seed(3)
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	for i in 20:await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.seen_shop=true
	m.luck.seed=5
	# --- the shop ---
	m.coins=60
	m.do_roll()
	await settled()
	m.score=m.target
	m.do_score()
	await wait(1.)
	check(m.phase=="shop","in the shop")
	var prices:=[]
	for i in 6:
		prices.append(m.builds.cost())
		check(m.reroll_button.text=="Reroll %d"%m.builds.cost(),"the button says %d"%m.builds.cost())
		var had:int=m.coins
		m.reroll_shop()
		check(m.coins==had-prices[-1],"and it cost that")
		await process_frame
		if i==1:await shot("rerolled")
		m.pending=""
	check(prices==[2,3,4,5,6,7],"a reroll costs more every time %s"%[prices])
	m.coins=1
	m.reroll_shop()
	check(m.coins==1 and m.builds.refreshes==6,"not enough coins: nothing happens")
	m.coins=60
	# Every new thing on its card: does it fit?
	var all_:=[]
	for c in Lucky.CARDS:all_.append({"k":"c","id":c.id})
	for id in Lucky.FOOD:all_.append({"k":"i","id":id})
	for id in Lucky.STAMPS:all_.append({"k":"f","id":id})
	for i in range(0,all_.size(),4):
		m.shop=all_.slice(i,i+4)
		m._build_shop()
		m.refresh()
		await process_frame
		await process_frame
		await shot("cards%d"%(i/4))
	# He buys them through the shop itself.
	m.shop=[{"k":"c","id":"tracing"},{"k":"c","id":"eight"},{"k":"i","id":"fortune"},{"k":"i","id":"dandelion"}]
	m._build_shop()
	m.buy(0)
	await wait(1.)
	m.buy(0)
	await wait(1.)
	check(m.charms==["tracing","eight"],"bought, one below the other")
	var had:int=m.coins
	m.buy(0)
	check(m.coins==had-3 or m.coins==had+5,"a cookie: %d"%(m.coins-had))
	m.buy(0)
	check(m.treat.get("wishing",false),"a dandelion")
	m._got("sock")
	m._got("still")
	m.refresh()
	m._got("weight6")
	m._charm_clicked("sock")
	await process_frame
	await process_frame
	await shot("picked")
	check(m.charms_panel.get_global_rect().end.x<=640. and m.charms_panel.get_global_rect().end.y<=360.,"five charms and the buttons fit: %s"%m.charms_panel.get_global_rect())
	m.sell_charm("weight6")
	m.move_charm("sock",-1)
	check(m.charms==["tracing","sock","eight","still"],"moved up")
	check(m.charms_box.find_children("*","Button",true,false).any(func(b):return b.tooltip_text.contains("Right now: Unlucky Sock")),"and the paper copies what is under it now")
	m.move_charm("sock",1)
	m.move_charm("still",-1)
	m.move_charm("still",-1)
	check(m.charms==["tracing","still","eight","sock"],"any order %s"%[m.charms])
	m.move_charm("still",1)
	m.sell_charm("still")
	check(m.charms==["tracing","eight","sock"],"and sold")
	# --- the table ---
	m.next_round()
	await wait(.6)
	check(m.phase=="play" and m.wishing and m.builds.cost()>0,"the next round, with the dandelion")
	m.target=99999999
	var misses:=0
	var hits:=0
	var most:=0
	for i in 12:
		m.hands=4
		await settled()
		m.do_roll()
		await settled()
		if m.phase!="play":break
		hand([6,6,2,3,4])
		var look:Dictionary=m._evaluate(m._cur_faces())
		check(look.maybe==2 and m.preview_lbl.text.ends_with("+?"),"two chances, and he doesn't know: "+m.preview_lbl.text) if i==0 else null
		if i==0:await shot("before")
		var was:int=m.score
		var sock:int=m.grown.get("sock",0)
		var expect:int=look.total
		m.do_score()
		var got:int=m.score-was
		var x:=roundi(float(got)/expect)
		if x>=8:hits+=1
		misses+=int(m.grown.get("sock",0))-sock
		most=maxi(most,x)
		if x>=8 and hits==1:
			await wait(.62)
			await shot("hit")
		elif i==0:
			await wait(.62)
			await shot("scored")
	print("HITS ",hits," misses ",misses," best x",most)
	check(misses+hits>10 and hits>0,"some hit, some miss, and the sock grows: %d"%m.grown.get("sock",0))
	# --- a free roll now and then, never more than three in a hand ---
	m.charms=["doover","clover"]
	m.refresh()
	var free:=0
	for i in 8:
		m.hands=4
		await settled()
		m.phase="play"
		m.new_hand()
		for k in 9:
			await settled()
			if m.rolls<=0:break
			m.held=[false,false,false,false,false]
			m.do_roll()
			if not m.busy:print("NO ROLL phase ",m.phase," scene ",m.scene()," rolls ",m.rolls," sleepy ",m.sleepy)
		await settled()
		free+=m.freed
		check(m.freed<=3 and m.rolled==3+m.freed,"rolled %d, %d of them free"%[m.rolled,m.freed])
	check(free>4,"free rolls: %d"%free)
	# --- the box eats ---
	m.charms=[]
	for id in ["rent","hungry","odd","evens"]:m._got(id)
	m.phase="shop"
	m.pending=""
	m.next_round()
	check(m.charms==["rent","hungry","evens"] and m.grown.hungry==8,"it ate Odd Party (4 coins): +8, %s %s"%[m.charms,m.grown])
	await wait(1.15)
	await shot("ate")
	# --- a crystal cracks ---
	m.charms=["clover"]
	m.target=99999999
	var cracks:=0
	for i in 14:
		m.hands=4
		await settled()
		m.do_roll()
		await settled()
		m.dice[0][3]={"v":4,"mod":"crystal"}
		hand([4,4,2,3,6])
		m.cur[0]=3
		m.do_score()
		if m.dice[0][3].mod=="":cracks+=1
	check(cracks>3 and cracks<12,"with a clover about half of them crack: %d of 14"%cracks)
	check(m.dice[0][3].v==4,"and a plain 4 is left")
	print("PASS lucky table" if not failed else "FAILED lucky table")
	quit(1 if failed else 0)
