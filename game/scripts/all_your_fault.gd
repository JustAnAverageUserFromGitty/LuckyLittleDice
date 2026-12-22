extends CanvasLayer
## The last piece is off and nothing of Pip's own face is left. The scream goes on behind a wall, and then, without
## any warning, there is only the face, blood running down over all of it, and four words.
## pip_morph.gd puts this in the tree when the tear begins (the shader is built then, long before it is
## needed), calls `muffle` when the scream starts and waits for `play`. The pictures come from tools/all_your_fault.py.
## With flashing images off it fades in and out, stays darker, and nothing jumps.

const SAID := [1.5, 2.25, 3.0, 4.1]                    # IT'S / ALL / YOUR / FAULT
const END := 7.2
const AT := [Vector2(119, 609), Vector2(481, 634), Vector2(814, 609), Vector2(1270, 608)]
const SCREAM := 2.3                                   # how long you hear it through the wall
const SHADER := """shader_type canvas_item;
render_mode unshaded;
uniform sampler2D face : filter_nearest;
uniform sampler2D noise : filter_nearest;
uniform sampler2D runs : filter_nearest;
uniform float u;
uniform float eyes;
uniform float dim = 1.;
uniform vec2 jump;
const vec2 SIZE = vec2(480., 270.);
float wet(vec2 p) {
	float a = smoothstep(.3, .6, texture(noise, p / SIZE).r);
	for (int i = 0; i < RUNS; i++) {
		vec4 s = floor(texelFetch(runs, ivec2(i, 0), 0) * 255. + .5);
		vec4 e = floor(texelFetch(runs, ivec2(i, 1), 0) * 255. + .5);
		float x = (s.r * 256. + s.g) / 128. - 8.;
		if (abs(p.x - x) > 13.) continue;
		float wide = e.r / 20.;
		float phase = e.b / 28.;
		float end = (s.b * 256. + s.a) / 128. - 64. + e.g / 5. * u + 5. * sin(u * 1.7 + phase);
		if (end < 0.) continue;
		float k = clamp(p.y / end, 0., 1.);
		float line = abs(p.x - x - 1.6 * sin(k * 11.2 + phase));
		if (p.y <= end) a = max(a, 1. - smoothstep(-.5, .7, line - wide * (.625 - .3 * k)));
		float b = wide * .62 + .8;                     // the drop at the end of it
		vec2 q = p - vec2(x + 1.6 * sin(11.2 + phase), end);
		if (q.y > 0.) q.y /= 1.5;
		a = max(a, 1. - smoothstep(-.5, .7, length(q) - b));
	}
	float broad = texture(noise, p / SIZE).b;
	return max(a, step(.62, 1.25 - p.y / SIZE.y * 6.5 + (broad - .5) * 1.5 + u * .06));
}
void fragment() {
	vec2 p = floor(UV * SIZE) + .5;
	float wide = 128. - 14. * pow(u / 7.2, 1.5);
	vec2 span = vec2(wide, wide * SIZE.y / SIZE.x);
	vec2 corner = vec2(68., 70.) + jump - span * .5;
	vec4 skin = texture(face, (corner + p / SIZE * span) / 136.);
	vec3 c = mix(vec3(.157, 0., .016), skin.rgb, skin.a);
	float lum = (c.r + c.g + c.b) / 3.;
	c = pow(clamp(lum * 1.275, 0., 1.), 1.5) * vec3(.808, .18, .173) + c * vec3(.12, .03, .03);
	vec2 f = corner + p / SIZE * span;                 // no glint left in a mended eye either
	vec2 l = (f - vec2(45.5, 57.)) / vec2(13., 9.);
	vec2 r = (f - vec2(91., 57.)) / vec2(13., 9.);
	c *= mix(.12, 1., smoothstep(.7, 1.05, min(length(l), length(r))));
	float a = wet(p);
	float edge = wet(p - vec2(1.6)) - a;               // it is wet: lit from the upper left
	vec4 n = texture(noise, p / SIZE);
	vec3 red = vec3(.376, .012, .031) * (.8 + .7 * n.g * n.b);
	red += max(-edge, 0.) * vec3(.55, .16, .14) - max(edge, 0.) * .16;
	c = mix(c, red, step(.45, a));
	vec2 v = (UV - .5) * vec2(1.75, 1.5);
	c *= clamp(1. - .62 * dot(v, v), .12, 1.);
	for (int k = 0; k < 2; k++) {                      // something in the empty eyes
		vec2 q = p - (vec2(k == 0 ? 45.5 : 93.5, k == 0 ? 60. : 58.) - corner) / span * SIZE;
		c += exp(-dot(q, q) / 90.) * .59 * eyes * vec3(1., .25, .15);
		if (max(abs(q.x), abs(q.y)) < 3.) c = mix(c, vec3(1., .91, .816), eyes);
	}
	COLOR = vec4(clamp(c, 0., 1.) * dim, 1.);
}"""

signal over
var m
var u := -1.0
var calm := false
var said := 0
var small := SubViewport.new()                        # the game's own pixels: 480 x 270
var shown := TextureRect.new()
var paint := ShaderMaterial.new()
var words: Array[TextureRect] = []
var muted := {}
var tick := -1

func _ready() -> void:
	layer = 118
	calm = not m.menus.flashes_ok
	var runs: Texture2D = preload("res://art/real/fault_runs.png")
	var code := Shader.new()
	code.code = SHADER.replace("RUNS", str(runs.get_width()))
	paint.shader = code
	paint.set_shader_parameter("runs", runs)
	paint.set_shader_parameter("noise", preload("res://art/real/fault_noise.png"))
	paint.set_shader_parameter("face", m.pip_rect.texture)
	small.size = Vector2i(480, 270)
	small.disable_3d = true
	small.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(small)
	var all := ColorRect.new()
	all.size = Vector2(480, 270)
	all.material = paint
	small.add_child(all)
	shown.texture = small.get_texture()
	shown.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	shown.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shown.size = Vector2(640, 360)
	shown.mouse_filter = Control.MOUSE_FILTER_STOP     # nothing under it can be pressed
	shown.hide()
	add_child(shown)
	for k in 4:
		var w := TextureRect.new()
		w.texture = load("res://art/real/fault_%d.png" % (k + 1))
		w.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		w.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		w.size = w.texture.get_size() / 3.
		w.position = AT[k] / 3.
		w.pivot_offset = w.size * .5
		w.mouse_filter = Control.MOUSE_FILTER_IGNORE
		w.hide()
		shown.add_child(w)
		words.append(w)
	set_process(false)

## The same scream, heard through a wall.
func muffle(voice: AudioStreamPlayer) -> void:
	var at := AudioServer.get_bus_index("Muffled")
	if at < 0:
		AudioServer.add_bus()
		at = AudioServer.bus_count - 1
		AudioServer.set_bus_name(at, "Muffled")
		var low := AudioEffectLowPassFilter.new()
		low.cutoff_hz = 480.
		low.resonance = .3
		AudioServer.add_bus_effect(at, low)
	AudioServer.set_bus_send(at, voice.bus)
	voice.bus = "Muffled"

func play(voice: AudioStreamPlayer) -> void:
	voice.stop()
	voice.bus = AudioServer.get_bus_send(AudioServer.get_bus_index("Muffled"))
	for b in ["Music", "Room"]:
		var i := AudioServer.get_bus_index(b)
		if i >= 0:
			muted[b] = AudioServer.is_bus_mute(i)
			AudioServer.set_bus_mute(i, true)
	paint.set_shader_parameter("face", m.pip_rect.texture)
	small.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	u = 0.
	shown.show()
	set_process(true)
	_draw_it()
	if not calm: m.sfx.play("slam", -7.)

func _process(dt: float) -> void:
	# The pause menu lies under this. The scene waits, out of sight, until it is closed.
	var held: bool = m.menus.blocking_menu()
	visible = not held
	if held: return
	u += minf(dt, .1)
	if u >= END:
		finish()
		return
	_draw_it()
	if said < 4 and u >= SAID[said]:
		words[said].show()
		m.sfx.play_pitched("blip", -5., [.42, .40, .38, .30][said])
		m.sfx.play_pitched("slam", -20. if said < 3 else (-14. if calm else -8.), .6)
		said += 1

func _draw_it() -> void:
	paint.set_shader_parameter("u", u)
	var fade := smoothstep(0., .9, u)*(1.-smoothstep(END-.8, END, u)) if calm else 1.
	paint.set_shader_parameter("dim", .62 if calm else 1.)
	shown.modulate.a = fade
	if not calm:
		paint.set_shader_parameter("eyes", clampf((u - SAID[3]) / .25, 0., 1.))
		if int(u * 14.) != tick:
			tick = int(u * 14.)
			paint.set_shader_parameter("jump", Vector2(randf_range(-.35, .35), randf_range(-.35, .35)) * (3. if u > SAID[3] else 1.))
	for k in said:
		var v := clampf((u - SAID[k]) / (.5 if calm else .08), 0., 1.)
		words[k].modulate.a = v if calm else 1.
		words[k].scale = Vector2.ONE * (1. if calm else 1.22 - .22 * v + .008 * (u - SAID[k]))

func finish() -> void:
	set_process(false)
	_give_back()
	hide()
	over.emit()

func _give_back() -> void:
	for b in muted:
		AudioServer.set_bus_mute(AudioServer.get_bus_index(b), muted[b])
	muted.clear()

func _exit_tree() -> void:
	_give_back()
