extends RefCounted
## How finely the 3D rooms are drawn. The dice table, words, prompts and film grain always stay at the window's own resolution.
## Static and its own small file, so any room can read it. Nothing here changes light, fog density, colour or what can be seen.
##   lines: the 3D picture's height inside the window. fsr: rebuild it at full size with FSR 1 (sharper than plain stretching).
##   ao, il: steps of Godot's own quality (0 very low .. 3 high). fog: the fog volume's width. soft: shadow edge filtering.
const PATH := "user://graphics.json"
const NAMES := ["Performance","Balanced","Quality","Ultra"]
const PRESETS := [
	{"lines": 720, "msaa": Viewport.MSAA_DISABLED, "fxaa": true, "atlas": 2048, "ao": 0, "il": 0, "fog": 48, "soft": 1, "mirror": .55},
	{"lines": 900, "msaa": Viewport.MSAA_2X, "fxaa": false, "atlas": 4096, "ao": 1, "il": 0, "fog": 64, "soft": 2, "mirror": .75},
	{"lines": 1080, "msaa": Viewport.MSAA_2X, "fxaa": false, "atlas": 4096, "ao": 2, "il": 1, "fog": 64, "soft": 2, "mirror": 1.},
	{"lines": 99999, "msaa": Viewport.MSAA_4X, "fxaa": false, "atlas": 8192, "ao": 2, "il": 1, "fog": 96, "soft": 3, "mirror": 1.25},
]
const SHARES := [0,50,60,70,80,90,100]      # 3D resolution, in percent of the window. 0: the preset decides
static var preset := 2
static var share := 0
static var loaded := false
static var views: Array = []                # weak references to open 3D views

static func read() -> void:
	if loaded: return
	loaded = true
	if not FileAccess.file_exists(PATH): return
	var d = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if d is Dictionary:
		preset = clampi(int(d.get("preset",2)),0,NAMES.size()-1)
		share = int(d.get("share",0)) if int(d.get("share",0)) in SHARES else 0

static func save() -> void:
	var f := FileAccess.open(PATH,FileAccess.WRITE)
	if f: f.store_string(JSON.stringify({"preset":preset,"share":share}))

## Which share of its own size a view of this height is drawn at.
static func scale_for(lines: int) -> float:
	return clampf(share/100. if share>0 else float(PRESETS[preset].lines)/maxf(1.,lines),.25,1.)

## A 3D room opens its view with this. The choice can change while it is open.
static func take(view: SubViewport) -> void:
	read()
	views = views.filter(func(w): return w.get_ref()!=null)
	views.append(weakref(view))
	# The window's real size. A stretched viewport's texture reports several times that, and rooms were made at 4K on a 1080p screen.
	var tree := Engine.get_main_loop() as SceneTree
	if tree:
		var width := clampi(tree.root.size.x,1280,3840)
		view.size = Vector2i(width,roundi(width*9./16.))
	_fit(view)
	_everywhere()

static func _fit(view: SubViewport) -> void:
	var p: Dictionary = PRESETS[preset]
	var k := scale_for(view.size.y)
	view.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if k<.999 else Viewport.SCALING_3D_MODE_BILINEAR
	view.scaling_3d_scale = k
	view.fsr_sharpness = .35
	view.msaa_3d = p.msaa
	view.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if p.fxaa else Viewport.SCREEN_SPACE_AA_DISABLED
	view.positional_shadow_atlas_size = p.atlas

## Godot keeps these for the whole program. Only the 3D rooms use any of them.
static func _everywhere() -> void:
	var p: Dictionary = PRESETS[preset]
	RenderingServer.environment_set_ssao_quality(p.ao,p.ao<3,.5,2,50.,300.)
	RenderingServer.environment_set_ssil_quality(p.il,true,.5,4,50.,300.)
	RenderingServer.environment_set_volumetric_fog_volume_size(p.fog,64)
	RenderingServer.positional_soft_shadow_filter_set_quality(p.soft)
	RenderingServer.directional_soft_shadow_filter_set_quality(p.soft)

static func choose(new_preset: int, new_share: int) -> void:
	read()
	preset = clampi(new_preset,0,NAMES.size()-1)
	share = new_share
	save()
	_everywhere()
	for w in views:
		var v = w.get_ref()
		if v: _fit(v)

static func mirror(pixels: int) -> int:
	read()
	return maxi(640,roundi(pixels*PRESETS[preset].mirror))

static func label() -> String:
	read()
	return "Graphics     "+NAMES[preset]

static func share_label() -> String:
	read()
	return "3D resolution     "+("%d%%"%share if share>0 else "by preset")

## The two buttons, for any menu.
static func buttons() -> Array:
	var out := []
	for k in 2:
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.text = label() if k==0 else share_label()
		b.pressed.connect(func():
			if k==0: choose((preset+1)%NAMES.size(),share)
			else: choose(preset,SHARES[(SHARES.find(share)+1)%SHARES.size()])
			b.text = label() if k==0 else share_label())
		out.append(b)
	return out
