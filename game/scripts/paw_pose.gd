extends RefCounted
## The fingers of one of Pip's flat hands (paw.gdshader). dress() after morph._fit_paw(), then frame() with the pose you want: no two
## fingers get there at the same time, and none of them is ever quite still.
const LOOK := preload("res://scripts/paw.gdshader")
const BACK := [[Vector2(.655, .65), Vector2(.765, .41)], [Vector2(.575, .47), Vector2(.60, .11)], [Vector2(.475, .46), Vector2(.475, .045)], [Vector2(.345, .455), Vector2(.335, .09)], [Vector2(.26, .48), Vector2(.205, .215)]]
const PALM := [[Vector2(.37, .66), Vector2(.24, .40)], [Vector2(.395, .44), Vector2(.37, .115)], [Vector2(.515, .43), Vector2(.505, .05)], [Vector2(.625, .43), Vector2(.64, .10)], [Vector2(.725, .46), Vector2(.775, .22)]]
## thumb, index, middle, ring, little; then how far the fingers are spread (radians between neighbours)
const POSES := {
	"rest": [.30, .34, .44, .52, .56, -.02],
	"open": [.02, .04, .0, .05, .10, .03],
	"wave": [.10, .10, .06, .14, .24, .035],
	"flat": [.0, .0, .0, .0, .02, .075],
	"cover": [.22, .10, .07, .11, .20, -.035],
	"through": [.22, .06, .05, .12, .22, -.03],
	"hush": [.62, .0, .93, .97, .97, .0],
	"rub": [.45, .52, .56, .60, .64, -.03],
	"scratch": [.36, .16, .20, .34, .52, .012],     # only the tips touch; `flex` draws them back
	"guard": [.12, .14, .10, .16, .24, .02],
	"reach": [.05, .12, .04, .10, .18, .06],
	"close": [.55, .72, .76, .78, .80, -.03],
	"grab": [.34, .27, .24, .28, .35, .03],       # round a wad of paper
	"dig": [.33, .34, .31, .35, .42, .01],        # the same, harder
	"spider": [.40, .40, .36, .38, .46, .10],      # it stands on its fingertips
	"fist": [.85, 1., 1., 1., 1., -.03],
	"hook": [.70, .30, .24, .28, .36, .015]}
static var CUT := ShaderMaterial.new()
var paw: TextureRect
var skin: ShaderMaterial
var now := [.3, .34, .44, .52, .56, -.02]
var speed := [0., 0., 0., 0., 0., 0.]
var t := randf()*20.
var front := false
var flex := 0.                     # quick work of the fingers, on top of the pose: index first, the others a little after and a little less
var walk := 0.                     # 0..1: the fingers step, one after the other, like legs
var gap := 0.                      # index and middle apart, to look through

func dress(q: TextureRect, palm: bool, grip := false) -> void:
	paw = q
	front = palm
	q.set_meta("fingers", self)               # paw_arm.gd bends the real ones the same way
	if grip:
		if CUT.shader == null:                                 # drawn closed already. Only its own end of the wrist goes
			CUT.shader = Shader.new()
			CUT.shader.code = "shader_type canvas_item;void fragment(){if(UV.x>.885)COLOR.a=0.;}"
		q.material = CUT
		return
	if skin == null:
		skin = ShaderMaterial.new()
		skin.shader = LOOK
	var a := PackedVector2Array()
	var b := PackedVector2Array()
	for f in (PALM if palm else BACK):
		a.append(f[0])
		b.append(f[1])
	skin.set_shader_parameter("base", a)
	skin.set_shader_parameter("tip", b)
	q.material = skin
	frame(0., "")

## As they are right now: thumb, index, middle, ring, little, and how far apart. Never quite still.
func living() -> Array:
	var o := []
	for i in 5: o.append(clampf(now[i]+work(i)+.028*sin(t*(1.1+.23*i)+i*1.9)+.018*sin(t*2.7-i), 0., 1.))
	o.append(now[5]+gap*.4)
	return o

## What a finger does on top of the pose
func work(i: int) -> float:
	return flex*[.05, 1., .92, .62, .30][i]+walk*.34*maxf(0., sin(t*15.+[0., 1.6, 4.7, 2.4, 5.6][i]))

func frame(dt: float, pose: String) -> void:
	if skin == null: return
	t += dt
	if pose != "":
		var to: Array = POSES[pose]
		for i in 6:
			var stiff := 210.-i*22. if i < 5 else 150.              # the little finger is always last
			speed[i] += ((to[i]-now[i])*stiff-speed[i]*2.*sqrt(stiff)*.82)*minf(dt, .033)
			now[i] += speed[i]*minf(dt, .033)
	var c := PackedFloat32Array()
	var b := PackedFloat32Array()
	var way := 1. if front else -1.
	for i in 5:
		c.append(clampf(now[i]+work(i)+.028*sin(t*(1.1+.23*i)+i*1.9)+.018*sin(t*2.7-i), 0., 1.))
		var out: float = [-2.2, -1., 0., 1., 2.][i]*now[5]
		if i == 1: out -= gap*.5
		if i > 1: out += gap*.5
		b.append(out*way)
	skin.set_shader_parameter("curl", c)
	skin.set_shader_parameter("bend", b)
