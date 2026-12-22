extends "res://tests/shaft_play.gd"
## Does the brake matter? The same 61 m drop, worked four ways. Prints what each one costs.
##   ready: brakes as the line goes slack. late: 1.5 s after. never: lets it run. careful: stops every 15 m on the way.
func run():
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.fears.taste().set_limit("motion","standard")
	check(m.fears.open_room("F014",true),"opens")
	r=m.meta.hall
	while not r.visible:await process_frame
	await arrive(2.)
	var costs:={}
	for how in ["ready","late","never","careful"]:
		r.paid=.35
		r.pace=0.
		r.running=false
		r.bow=0.
		r.written=r.page.length
		r.to_stage(r.SOUND1)
		await go(r.AT_WINCH)
		await look(r.WINCH+Vector3(-.05,.95,-.3))
		var from:float=r.t
		var presses:=1
		var loud:=0.
		await press("Let the line down")
		var next:=15.
		while not r.landed:
			loud=maxf(loud,r.fall)
			if how=="careful" and r.paid>next:
				next+=15.
				await press("Brake")
				var at:float=r.paid
				await wait(.8)
				check(r.paid-at<.35,"the brake holds, slipped %s"%(r.paid-at))
				check(r.fall<loud*.35,"the sound dies with it: %s of %s"%[r.fall,loud])
				await press("Let it down")
				presses+=2
			await process_frame
		var slack:=0.
		if how=="ready":await wait(.12)
		elif how=="late":await wait(1.5)
		if how!="never":
			await press("Brake")
			presses+=1
		else:
			while r.running:await process_frame
		slack=r.slack()
		var cranked:=0.
		if r.stage==r.SOUND1:
			var c:float=r.t
			await press("Take up the slack")
			presses+=1
			await idle()
			cranked=r.t-c
		check(r.stage==r.WRITE1 and r.counter.text.begins_with("061"),"same true answer, "+r.counter.text)
		costs[how]={"seconds":snappedf(r.t-from,.1),"presses":presses,"slack":snappedf(slack,.01),"cranking":snappedf(cranked,.1)}
	print("PASS brake ",costs)
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()
