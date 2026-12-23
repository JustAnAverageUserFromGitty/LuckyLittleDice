extends SceneTree
## So close: four alike, a goal nearly reached and a run lost by a hair get their own words. The bar is as full as the score: -s tests/nearly_test.gd
var m
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.menus.outside_ok=false
	m.tut=-1
	m.seen_shop=true
	var heard:=[]
	for kind in ["five","goal","lost","far"]:
		for k in 6:
			m.hz=load("res://scripts/horror.gd").new()     # nobody lost and nothing going on
			m.runs=0
			m.new_run()
			m.tut=-1
			await process_frame
			m.uncanny=[]
			m.dares.clear()
			m.target=100000
			m.hands=3
			var faces:=[0,1,2,3,5]
			if kind=="five":faces=[3,3,3,3,1]
			for i in 5:m.cur[i]=faces[i]
			var worth:int=m._evaluate(m._cur_faces()).total
			if kind in ["goal","lost"]:
				m.score=900
				m.target=int((900+worth)/.95)
			if kind in ["lost","far"]:m.hands=1
			m.phase="play"
			m.busy=false
			m.do_score()
			var said:String=m.bubble_lbl.text
			for w in 150:
				await process_frame
				if not said.ends_with(m.bubble_lbl.text):said+=m.bubble_lbl.text
			var hit:=said.to_lower().contains("almost") or said.contains("RIGHT THERE")
			assert(hit==(kind!="far"),kind+": "+said)
			if kind=="lost":assert(m.phase=="over" and said.contains("%d more!"%(m.target-m.score)),said.right(300))
			if not said in heard:heard.append(said)
	print(heard)
	# The bar
	m.phase="play"
	var bar:Control=m.meter_fill.get_parent()
	for part in [0.,.25,.5,.9,1.,1.14]:
		m.target=1930
		m.score=int(1930*part)
		m.refresh()
		await process_frame
		var full:float=m.meter_fill.size.x/bar.size.x
		assert(absf(full-minf(part,1.))<.02,"%.2f of the goal fills %.2f of the bar"%[part,full])
	print("PASS so close, and the bar fits the goal")
	quit()
