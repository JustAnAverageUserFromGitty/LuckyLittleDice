extends Node2D

var screen := ColorRect.new()
var mat := ShaderMaterial.new()
var cracks: Array[PackedVector2Array] = []
var font := SystemFont.new()
var age := 0.0

func start(hit: Vector2) -> void:
	font.font_names = PackedStringArray(["Segoe UI Variable", "Segoe UI", "Arial"])
	var shader := Shader.new()
	shader.code = """shader_type canvas_item;
uniform sampler2D board : hint_screen_texture, repeat_disable, filter_nearest;
uniform vec2 impact;
uniform float seed;
uniform float age;
float hash(float x){return fract(sin(x*12.71+seed)*4375.31);}
void fragment(){
	vec2 uv=SCREEN_UV;
	vec2 p=(uv-impact)*vec2(640.,360.);
	float x=floor(uv.x*1920.);
	float y=floor(uv.y*1080.);
	float tick=floor(age*11.);
	float bank=hash(floor(x/36.));
	float wire=hash(x);
	float strip=hash(floor(x/5.));
	float row=hash(y+tick);
	float split=step(.96,hash(floor(y/13.)+tick));
	vec2 src=uv+vec2(split*.04*(row-.5),step(.63,bank)*.08*(strip-.5));
	vec3 col=texture(board,src).rgb;
	float damage=clamp(.16+bank*.65+strip*.3,0.,1.);
	vec3 phosphor=mix(vec3(.78,.9,1.),vec3(.24,1.,.51),smoothstep(.04,.76,uv.y));
	vec3 line=mix(phosphor,vec3(hash(x+2.),hash(x+7.),1.),step(.83,wire));
	col=mix(col,line*pow(wire,2.)*(.6+strip),damage);
	col*=.78+.21*mod(y,2.)+.11*row;
	col+=step(.994,wire)*.45+split*.12;
	float a=atan(p.y,p.x);
	float radius=length(p*vec2(.92,1.24));
	float iris=(49.+sin(a*5.)*8.+cos(a*11.)*4.+sin(27.*a)*2.+wire*3.)*(.77+.23*smoothstep(0.,1.6,age));
	float bleed=radius-iris;
	float leak=abs(p.x)-iris*.72+abs(p.y)*.17-10.*strip;
	if(leak<0. && wire<.69)col*=.04;
	if(bleed<7.)col=mix(col,line*wire*1.6,.75);
	if(bleed<0. || (bleed<24. && hash(floor(y/6.)+tick)>.79))col=vec3(.004,.005,.012)+.009*row;
	COLOR=vec4(col,1.);
}"""
	mat.shader = shader
	mat.set_shader_parameter("impact", hit / Vector2(640,360))
	mat.set_shader_parameter("seed", randf()*90)
	screen.size = Vector2(640,360)
	screen.material = mat
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.show_behind_parent = true
	add_child(screen)
	for i in 21:
		var direction := Vector2.from_angle((i + randf()) * TAU / 21)
		var path := PackedVector2Array([hit + direction * 25])
		for j in randi_range(5,23):
			direction = direction.rotated(randf_range(-.17,.17))
			path.append(path[-1] + direction * randf_range(5,22))
			if randf() < .22:
				var branch := direction.rotated(randf_range(.42,1.1))
				cracks.append(PackedVector2Array([path[-1],path[-1]+branch*9,path[-1]+branch.rotated(.19)*randf_range(14,47)]))
		cracks.append(path)

func advance(t: float) -> void:
	age = t
	screen.visible = age < 2.2
	mat.set_shader_parameter("age",age)
	queue_redraw()

func _draw() -> void:
	if age < 2.2:
		for path in cracks:
			draw_polyline(path,Color("000314ad"),.9,true)
		draw_set_transform(Vector2(.45,-.4))
		for path in cracks:
			draw_polyline(path,Color("d3ffff90"),.32,true)
		return
	draw_rect(Rect2(0,0,640,360),Color.BLACK)
	if age < 4.1:
		return
	draw_rect(Rect2(0,0,640,360),Color("0067b8"))
	for i in 6:
		var phase := fposmod((age-4.1)*.67-i*.048,1.)
		var angle := TAU*phase - .77*sin(TAU*phase)
		draw_circle(Vector2(320,165)+Vector2.DOWN.rotated(angle)*9,1.06,Color.WHITE,true,-1,true)
	draw_string(font,Vector2(0,198),"Signing out",HORIZONTAL_ALIGNMENT_CENTER,640,12,Color.WHITE)
