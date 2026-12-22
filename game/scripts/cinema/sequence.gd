extends Node
## Room owns presentation and its state snapshot. One clock advances all tracks.
signal caption(speaker:String, line:String)
signal finished(outcome:String)
var time:=0.
var duration:=0.
var cues:Array=[]
var tracks:Array[Callable]=[]
var cursor:=0
var running:=false
var held:=false
var suspended:=false
var restore:Callable
var players:Array[Node]=[]
var panel:=CanvasLayer.new()
var previous_mouse:=Input.MOUSE_MODE_VISIBLE
var skip_allowed:=true
var level:=1.
var stopped_by_tree:=false

func _ready():
	process_mode=PROCESS_MODE_ALWAYS
	add_child(panel)
	panel.layer=121
	panel.hide()
	var shade:=ColorRect.new()
	shade.color=Color(0.01,.024,.036,.84)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.add_child(shade)
	var middle:=CenterContainer.new()
	middle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.add_child(middle)
	var list:=VBoxContainer.new()
	middle.add_child(list)
	list.add_theme_constant_override("separation",10)
	for item in [["Resume    Esc",pause.bind(false)],["Skip introduction",skip],["Leave encounter",finish.bind("leave")]]:
		var button:=Button.new()
		button.text=item[0]
		button.custom_minimum_size=Vector2(205,34)
		button.pressed.connect(item[1])
		list.add_child(button)
		if item[0]=="Skip introduction":button.visible=skip_allowed

func at(seconds:float, action:Callable):
	assert(not running)
	cues.append([seconds,action,cues.size()])

func dialogue(seconds:float,who:String,line:String):
	at(seconds,func():caption.emit(who,line))

func start(length:float, hand_back:Callable):
	assert(not running)
	duration=length
	restore=hand_back
	cues.sort_custom(func(a,b):return a[0]<b[0] or (a[0]==b[0] and a[2]<b[2]))
	time=0.
	cursor=0
	previous_mouse=Input.mouse_mode
	running=true
	advance(0)

func advance(dt:float):
	if stopped_by_tree!=get_tree().paused:
		stopped_by_tree=get_tree().paused
		_sync()
	if not running or held or suspended or get_tree().paused or dt<0 or dt>.5:return
	time=minf(time+dt,duration)
	while cursor<cues.size() and time>=cues[cursor][0]:
		var action:Callable=cues[cursor][1]
		cursor+=1
		action.call()
		if not running:return
	for track in tracks:track.call(time,dt)
	if time>=duration:finish("complete")

func pause(on:bool):
	if not running:return
	held=on
	panel.visible=on
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if held else previous_mouse
	_sync()

func _sync():
	for p in players:
		if is_instance_valid(p):p.stream_paused=held or suspended or get_tree().paused

func _physics_process(_dt):
	# Positional audio can begin on the physics tick after a cue was scheduled.
	if running and (held or suspended or get_tree().paused):_sync()

func _notification(what:int):
	if not running:return
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED]:
		suspended=true
		_sync()
	elif what in [NOTIFICATION_APPLICATION_FOCUS_IN,NOTIFICATION_APPLICATION_RESUMED]:
		suspended=false
		_sync()

func _input(e:InputEvent):
	if not running or not e is InputEventKey:return
	if e.keycode in [KEY_ESCAPE,KEY_P,KEY_ENTER,KEY_KP_ENTER] or held:
		get_viewport().set_input_as_handled()
		if e.pressed and not e.echo and e.keycode in [KEY_ESCAPE,KEY_P]:pause(not held)

func skip():
	if running and skip_allowed and held:finish("skip")

func finish(reason:String):
	if not running:return
	running=false
	panel.hide()
	held=false
	suspended=false
	for p in players:
		if is_instance_valid(p):
			p.stop()
			if p.has_meta("owned_cue"):p.queue_free()
	players.clear()
	Input.mouse_mode=previous_mouse
	caption.emit("","")
	if restore.is_valid():restore.call(reason)
	finished.emit(reason)

func _exit_tree():
	if running:finish("leave")

func sound(where:Node3D,stream:AudioStream,db:float,pitch:=1.,offset:=Vector3.ZERO):
	var p:=AudioStreamPlayer3D.new()
	p.stream=stream
	p.set_meta("owned_cue",true)
	p.position=offset
	p.pitch_scale=pitch
	p.volume_db=db+linear_to_db(maxf(.00001,level))
	p.unit_size=1.6
	where.add_child(p)
	p.finished.connect(p.queue_free)
	players=players.filter(is_instance_valid)
	players.append(p)
	p.play()
	return p

static func weight(t:float,a:float,b:float,fade:=.6)->float:
	var edge:=minf((b-a)*.5,fade)
	return smoothstep(a,a+edge,t)*(1.-smoothstep(b-edge,b,t))

static func route(keys:Array,t:float)->Vector3:
	# Keys carry arrival time, position and optional velocity in metres/sec.
	if t<=keys[0][0]:return keys[0][1]
	for i in range(1,keys.size()):
		var a:Array=keys[i-1]
		var b:Array=keys[i]
		if t>b[0]:continue
		var span:float=b[0]-a[0]
		var u:float=(t-a[0])/span
		var m:Vector3=a[2] if a.size()>2 else Vector3.ZERO
		var n:Vector3=b[2] if b.size()>2 else Vector3.ZERO
		return a[1].lerp(b[1],u*u*(3-2*u))+span*u*(1.-u)*((1.-u)*m-u*n)
	return keys[-1][1]

static func eyes(camera:Camera3D,body:Transform3D,head:Vector3,focus:Vector3,tilt:=0.):
	var origin:=body*head
	camera.global_transform=Transform3D(Basis.looking_at(focus-origin)*Basis(Vector3.BACK,tilt),origin)
