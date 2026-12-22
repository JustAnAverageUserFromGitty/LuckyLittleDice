extends CanvasLayer
## Debug only. Feedback is explicitly submitted and stored only in the current test slot.
const QUESTIONS=["Fear","Enjoyment","Physical discomfort","Desire to continue"]
var enabled:=false
var ratings:=[]
var comment:LineEdit
var campaign
var target
var encounter:=""
var last_us:=0
var returning:=""
var settle:=0

func _ready():
	process_mode=PROCESS_MODE_ALWAYS
	layer=127
	hide()

func _build():
	var shade:=ColorRect.new()
	shade.color=Color(.05,.025,.08,.96)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var box:=VBoxContainer.new()
	box.position=Vector2(56,22)
	box.size=Vector2(528,316)
	box.add_theme_constant_override("separation",9)
	shade.add_child(box)
	var heading:=Label.new()
	heading.text="Optional playtest feedback  ·  0 low, 10 high"
	box.add_child(heading)
	for title in QUESTIONS:
		var row:=HBoxContainer.new()
		box.add_child(row)
		var label:=Label.new()
		label.custom_minimum_size.x=185
		label.text=title
		row.add_child(label)
		var group:=ButtonGroup.new()
		ratings.append(group)
		for i in 11:
			var button:=Button.new()
			button.text=str(i)
			button.custom_minimum_size=Vector2(26,29)
			button.toggle_mode=true
			button.button_group=group
			button.add_theme_font_size_override("font_size",13)
			row.add_child(button)
	comment=LineEdit.new()
	comment.max_length=320
	comment.placeholder_text="Optional note. Please leave out personal details."
	box.add_child(comment)
	var notice:=Label.new()
	notice.text="Saved on this device and included in your local report."
	notice.add_theme_font_size_override("font_size",14)
	box.add_child(notice)
	var actions:=HBoxContainer.new()
	box.add_child(actions)
	for label in ["Skip  (Esc)","Save feedback"]:
		var b:=Button.new()
		b.text=label
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		b.pressed.connect(close.bind(label=="Save feedback"))
		actions.add_child(b)

func offer(id:String):
	if not enabled or visible or not campaign.live() or get_tree().paused:return
	if not comment:_build()
	target=campaign.slot
	encounter=id
	for group in ratings:
		if group.get_pressed_button():group.get_pressed_button().set_pressed_no_signal(false)
	comment.clear()
	show()
	get_tree().paused=true

func close(submit:bool):
	if not visible:return
	if submit and campaign.live() and target==campaign.slot:
		var row:Dictionary={"encounter":encounter,"note":comment.text.strip_edges()}
		for i in QUESTIONS.size():
			var b=ratings[i].get_pressed_button()
			if b:row[QUESTIONS[i]]=int(b.text)
		record("feedback",row,100)
		campaign.m._save()
	comment.clear()
	target=null
	hide()
	get_tree().paused=false
	last_us=0

func _input(event):
	if not visible or not event is InputEventKey:return
	if event.keycode in [KEY_ESCAPE,KEY_F9]:
		get_viewport().set_input_as_handled()
		if event.pressed and not event.echo:close(false)

func record(key:String,row:Dictionary,limit:=128):
	var d:Dictionary=campaign.data()
	if not d.has(key):d[key]=[]
	d[key].append(row)
	if d[key].size()>limit:d[key].pop_front()

func transition(id:String,phase:String):
	var d:Dictionary=campaign.data()
	record("memory",{"room":id,"point":phase,"seconds":int(d.get("elapsed",0)),
		"engine_bytes":OS.get_static_memory_usage(),"video_bytes":RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED),
		"nodes":get_tree().get_node_count(),"orphans":Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)},256)
	if phase=="exit":
		returning=id
		settle=8

func tick(dt:float,active:bool):
	var now:=Time.get_ticks_usec()
	var ms:float=(now-last_us)/1000. if last_us else 0.
	last_us=now if active else 0
	if not active:return
	var d:Dictionary=campaign.data()
	if settle>0:
		settle-=1
		if settle==0:transition(returning,"settled")
	if ms>33.34:
		record("spikes",{"seconds":int(d.get("elapsed",0)),"room":campaign.current,"ms":snappedf(ms,.01)},64)
		d.peak_ms=maxf(ms,d.get("peak_ms",0.))
	if ms<=2000.:d.wall_seconds=float(d.get("wall_seconds",0.))+ms*.001
	if dt<=.5:d.elapsed=float(d.get("elapsed",0.))+dt

func milestone(id:String,status:String):
	var d:Dictionary=campaign.data()
	var at:=float(d.get("elapsed",0.))
	var row:={"id":id,"status":status,"seconds":at}
	if d.has("previous_major"):row.interval=at-float(d.previous_major)
	d.previous_major=at
	record("milestones",row)

func blocked(reason:String):
	var d:Dictionary=campaign.data()
	var slot=campaign.slot
	var ledger:Dictionary=slot.answers.m013
	var event:String=campaign.m.clock.pending(ledger,slot.answers,slot.meta.has("admitted"),slot.meta)
	if event=="" or event=="advance":return
	var key:=event+"/"+reason
	if not d.has("held_story"):d.held_story={}
	d.held_story[key]=int(d.held_story.get(key,0))+1
