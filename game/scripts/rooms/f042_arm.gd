extends RefCounted
## F042: the ones that come up his arm. Three moments of the story, never by chance (the user, 25 December: "that was good and you removed it").
##   over(n)     n of them come round his hand from below, stop on the back of it, and go up his sleeve
##   along(n)    they come down the thread he is pulling, over his fingers and up his arm, one after the other
##   crosses()   one big one walks over his hand on the floor, slowly, while he must not move
## The animal is house_spider.gd, the map of his arm arm_chart.gd. Everything is on the arm itself: he can look about as he likes.
const Spider:=preload("res://scripts/rooms/house_spider.gd")
const Chart:=preload("res://scripts/rooms/arm_chart.gd")
var r
var chart
var all:=[]                                    # {one, goals, wait, late, on}
var since:=-1.
var felt:=Callable()                           # when the first one stands on the back of his hand

func _init(room):
	r=room
	chart=Chart.new(r.arms[1].arm)
	for big in [2.1,1.6,1.3]:
		var one=Spider.new(r,r.arms[1].arm,big)
		one.on=chart.on
		chart.fresh()
		one.stand(Vector2.ZERO,0.)
		all.append({"one":one,"goals":[],"wait":0.,"late":0.,"on":false,"slow":1.})
		one.show(false)

func busy()->bool:return all.any(func(q):return q.on)

func _send(i:int,from:Vector2,way:float,goals:Array,late:float):
	var q:Dictionary=all[i]
	q.one.stand(from,way)
	q.goals=goals
	q.wait=0.
	q.late=late
	q.on=true
	since=0.

func over(n:=1):
	chart.fresh()
	chart.aim(r.cam.global_position)
	var s:float=chart.back
	for i in n:_send(i,Vector2(s*.120,-.058+.03*i),-s*PI*.5,[[Vector2(s*.066,-.050),.22,.10],[Vector2(s*.006,-.032+.02*i),.16,1.35],[Vector2(-s*.004,.020),.12,.30],[Vector2(-s*.010,.105),.34,.12],[Vector2(-s*.020,.215),.40,0.]],.55*i)

func along(n:=3):
	chart.fresh()
	chart.aim(r.cam.global_position)
	var s:float=chart.back
	for i in n:_send(i,Vector2(s*(.060-.04*i),-.078),0.,[[Vector2(s*(.02-.014*i),-.045),.13,.22],[Vector2(-s*.006*i,.010),.17,.16],[Vector2(s*.012*(i-1),.100),.24,.10],[Vector2(-s*.02*(i-1),.215),.34,0.]],.42*i)

func crosses():
	chart.fresh()
	chart.aim(r.cam.global_position)
	var s:float=chart.back
	_send(0,Vector2(-s*.110,-.020),s*PI*.5,[[Vector2(-s*.040,-.034),.045,.7],[Vector2(-s*.004,-.040),.035,1.7],[Vector2(s*.020,-.030),.030,.5],[Vector2(s*.115,-.044),.075,0.]],0.)

func off():
	for q in all:
		q.on=false
		q.one.show(false)

func frame(dt:float):
	if since<0. or not busy():return
	since+=dt
	chart.fresh()
	for q in all:
		if not q.on:continue
		if q.late>0.:
			q.late-=dt
			continue
		q.one.show(true)
		if q.wait>0.:
			q.wait-=dt
			q.one.speed=0.
			q.one.walk(dt)
			continue
		if q.goals.is_empty():
			q.on=false
			q.one.show(false)
			continue
		var g:Array=q.goals[0]
		var to:Vector2=g[0]-q.one.at
		if to.length()<maxf(.006,g[1]*dt*1.3):
			q.wait=g[2]
			q.goals.pop_front()
			q.one.speed=0.
			q.one.walk(dt)
			if felt.is_valid() and g[2]>=.2:
				felt.call()
				felt=Callable()
			continue
		var want:=atan2(to.x,to.y)+.5*sin(r.t*11.+to.length()*31.)*minf(1.,to.length()/.05)
		q.one.way=lerp_angle(q.one.way,want,1.-exp(-dt*20.))
		q.one.speed=g[1]*(.82+.3*sin(r.t*17.))
		q.one.walk(dt)
