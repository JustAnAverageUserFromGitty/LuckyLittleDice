extends RefCounted
## What makes it a hospital: signs, lines on the floor, what hangs on the walls, what stands round a bed. All of it on the kit of trypano_kit.gd.
## `n` is a node that gets baked, `turn` 0 looks along +z. Walls: give the surface, not the middle.
var kit
var teal:Material
var paper:Material
var red:Material
var yellow:Material
var screen:ImageTexture

func _init(kit_):
	kit=kit_
	teal=kit.plain("23524f",.45)
	paper=kit.plain("f2f1ea",.95)
	red=kit.plain("a8241c",.38)
	yellow=kit.plain("e0b01e",.42)

## Lines on the floor that lead to the departments. points: [x,z]
func line(n:Node3D,tone:String,points:Array):
	var m:Material=kit.plain(tone,.5)
	for i in points.size()-1:
		var a:=Vector3(points[i][0],.0014,points[i][1])
		var b:=Vector3(points[i+1][0],.0014,points[i+1][1])
		var d:=b-a
		kit.box(n,(a+b)*.5,Vector3(.055,.0026,d.length()+.055),m,0.,Vector3(0,atan2(d.x,d.z),0))

## Hangs from the ceiling on two rods, read from both sides. rows: [words, arrow -1 left 0 ahead 1 right, colour of its line]
func sign_(n:Node3D,at:Vector3,turn:float,rows:Array,ceiling:=2.7):
	var q:Node3D=kit.node(n,at,turn)
	var high:=.17*rows.size()+.05
	kit.box(q,Vector3.ZERO,Vector3(1.55,high,.045),teal,.008)
	for s in [-1,1]:kit.rod(q,[Vector3(s*.62,high*.5,0),Vector3(s*.62,ceiling-at.y,0)],.007,kit.grey,6)
	for side in [1,-1]:
		var f:Node3D=kit.node(q,Vector3(0,0,side*.0235),0. if side>0 else PI)
		for i in rows.size():
			var y:=high*.5-.11-i*.17
			var way:int=rows[i][1]*side
			kit.box(f,Vector3(-.735,y,.001),Vector3(.022,.12,.002),kit.plain(rows[i][2],.5))
			var l:Label3D=kit.letters(f,Vector3(-.40,y,.003),rows[i][0],.00135,"f0f4ee")
			l.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
			l.position.x=-.50
			var a:Node3D=kit.node(f,Vector3(-.58,y,.002))
			a.rotation.z=-PI*.5*way
			kit.box(a,Vector3(0,-.008,0),Vector3(.016,.085,.002),paper)
			for s in [-1,1]:kit.box(a,Vector3(s*.017,.022,0),Vector3(.016,.055,.002),paper,0.,Vector3(0,0,s*.80))

func sanitizer(n:Node3D,at:Vector3,turn:float):
	var q:Node3D=kit.node(n,at,turn)
	kit.box(q,Vector3(0,0,.045),Vector3(.115,.235,.09),kit.white,.018)
	kit.box(q,Vector3(0,.035,.0915),Vector3(.060,.10,.003),kit.plain("3f7fb0",.4),.001)
	kit.box(q,Vector3(0,-.125,.055),Vector3(.035,.02,.045),kit.grey,.005)
	kit.box(q,Vector3(0,-.30,.050),Vector3(.13,.012,.10),kit.grey,.005)
	kit.box(q,Vector3(0,.215,.002),Vector3(.15,.13,.003),kit.plain("2f6fa3",.6))
	kit.letters(q,Vector3(0,.215,.005),"CLEAN\nHANDS",.00042,"ffffff")

func gloves(n:Node3D,at:Vector3,turn:float):
	var q:Node3D=kit.node(n,at,turn)
	for i in 3:
		kit.box(q,Vector3(0,.14-i*.14,.05),Vector3(.245,.125,.095),kit.plain(["6f9fc4","8fb7a4","c4a4b4"][i],.8),.004)
		kit.box(q,Vector3(0,.14-i*.14,.098),Vector3(.12,.045,.002),kit.black)
		kit.box(q,Vector3(.01,.135-i*.14,.106),Vector3(.075,.035,.022),kit.plain(["7f86c0","cfd8d2","7f86c0"][i],.7),.01,Vector3(.3,0,.2))

## The yellow box for what has been in somebody.
func sharps(n:Node3D,at:Vector3,turn:=0.):
	var q:Node3D=kit.node(n,at,turn)
	kit.box(q,Vector3(0,.10,0),Vector3(.17,.20,.13),yellow,.012)
	kit.box(q,Vector3(0,.215,0),Vector3(.18,.035,.14),red,.01)
	kit.box(q,Vector3(0,.235,.01),Vector3(.07,.012,.05),kit.black,.004)
	kit.box(q,Vector3(0,.10,.0662),Vector3(.12,.09,.001),paper)
	kit.letters(q,Vector3(0,.115,.068),"SHARPS",.00034,"a8241c")

## off: how far behind its place the wall is. It hangs there on a bracket, out over the handrail, and its sign is on the wall.
func extinguisher(n:Node3D,at:Vector3,turn:float,off:float):
	var q:Node3D=kit.node(n,at,turn)
	for y in [.56,.82]:
		kit.box(q,Vector3(0,y,-off+.004),Vector3(.075,.055,.008),kit.grey,.002)
		kit.box(q,Vector3(0,y,(.030-off)*.5),Vector3(.032,.026,off+.030),kit.grey,.002)
		kit.turned(q,[Vector2(.0785,-.011),Vector2(.0805,-.011),Vector2(.0805,.011),Vector2(.0785,.011)],kit.grey,Vector3(0,y,.095),Vector3.ZERO,24)
	kit.turned(q,[Vector2(0,0),Vector2(.072,.004),Vector2(.078,.02),Vector2(.078,.40),Vector2(.060,.455),Vector2(.022,.485),Vector2(.020,.51)],red,Vector3(0,.42,.095),Vector3.ZERO,20)
	kit.box(q,Vector3(0,.945,.115),Vector3(.03,.03,.10),kit.black,.006)
	kit.rod(q,[Vector3(.02,.93,.10),Vector3(.10,.90,.12),Vector3(.095,.62,.125)],.010,kit.black,6)
	kit.box(q,Vector3(0,.66,.1735),Vector3(.075,.13,.002),paper)
	kit.box(q,Vector3(0,1.45,.003-off),Vector3(.20,.20,.006),red)
	kit.letters(q,Vector3(0,1.45,.0105-off),"FIRE",.0011,"ffffff")
	kit.solid(q,Vector3(0,0,.09),Vector3(.24,1,.20))

## Two boxes of a bin with a pedal.
func bin(n:Node3D,at:Vector3,turn:float,tone:="d9dcd6"):
	var q:Node3D=kit.node(n,at,turn)
	kit.box(q,Vector3(0,.33,0),Vector3(.34,.62,.32),kit.plain(tone,.45),.02)
	kit.box(q,Vector3(0,.66,0),Vector3(.36,.045,.34),kit.grey,.012)
	kit.box(q,Vector3(0,.04,.18),Vector3(.12,.02,.07),kit.black,.006)
	kit.solid(q,Vector3.ZERO,Vector3(.36,1,.38))

## A rail behind a bed: light, sockets, oxygen, the button nobody answers.
func bedhead(n:Node3D,at:Vector3,turn:float,number:String):
	var q:Node3D=kit.node(n,at,turn)
	kit.box(q,Vector3(0,1.36,.035),Vector3(1.55,.17,.07),kit.plain("d5d9d3",.4),.01)
	kit.box(q,Vector3(0,1.36,.0715),Vector3(1.50,.035,.002),teal)
	for i in 4:
		var x:=-.62+i*.13
		kit.box(q,Vector3(x,1.325,.072),Vector3(.082,.066,.006),paper,.003)
		for s in [-1,1]:kit.box(q,Vector3(x+s*.014,1.325,.0755),Vector3(.006,.014,.001),kit.black)
	for i in 3:
		var x:=.20+i*.12
		kit.turned(q,[Vector2(0,0),Vector2(.028,0),Vector2(.028,.018),Vector2(.014,.022),Vector2(0,.022)],kit.plain(["e9ebe6","2a2d30","e0b01e"][i],.4),Vector3(x,1.33,.070),Vector3(PI*.5,0,0),16)
	kit.rod(q,[Vector3(.20,1.33,.10),Vector3(.20,1.42,.115)],.011,kit.chrome,8)
	kit.turned(q,[Vector2(0,0),Vector2(.017,0),Vector2(.017,.13),Vector2(0,.13)],kit.glass("dbe8e6",.35),Vector3(.20,1.42,.115),Vector3.ZERO,12)
	kit.turned(q,[Vector2(0,0),Vector2(.026,0),Vector2(.03,.07),Vector2(0,.07)],kit.glass("9fc4c8",.45),Vector3(.20,1.20,.115),Vector3.ZERO,14)
	kit.rod(q,[Vector3(.20,1.21,.13),Vector3(.24,1.02,.16),Vector3(.10,.86,.26),Vector3(.02,.80,.36)],.004,kit.glass("cfe6df",.6),6)
	# the lamp on its arm
	kit.rod(q,[Vector3(.62,1.40,.07),Vector3(.62,1.70,.12),Vector3(.44,1.78,.34)],.010,kit.white,8)
	kit.turned(q,[Vector2(.02,0),Vector2(.065,-.07),Vector2(.060,-.07),Vector2(0,-.01)],kit.white,Vector3(.44,1.78,.34),Vector3(-.4,0,0),18)
	kit.rod(q,[Vector3(-.10,1.30,.075),Vector3(-.16,1.0,.12),Vector3(-.22,.80,.30)],.004,kit.grey,6)
	kit.box(q,Vector3(-.22,.79,.32),Vector3(.03,.02,.085),paper,.006)
	kit.box(q,Vector3(-.22,.803,.33),Vector3(.014,.006,.014),red,.002)
	kit.box(q,Vector3(-.70,1.62,.004),Vector3(.20,.20,.006),teal)
	kit.letters(q,Vector3(-.70,1.62,.009),number,.0019,"f0f4ee")

## Heart, breath, blood: green, blue, yellow, and it goes on whoever lies there. Stands on a pole or hangs on a wall arm.
func monitor(n:Node3D,at:Vector3,turn:float,pole:=true,rate:="72"):
	if screen==null:
		var im:=Image.create(192,120,false,Image.FORMAT_RGB8)
		im.fill(Color("04080a"))
		for row in 3:
			var last:=0
			for x in 140:
				var u:=fposmod(x/([31.,31.,70.][row]),1.)
				var v:=0.
				if row==0:v=.10*exp(-pow((u-.22)/.05,2.))-.18*exp(-pow((u-.38)/.02,2.))+1.*exp(-pow((u-.43)/.022,2.))-.28*exp(-pow((u-.48)/.022,2.))+.20*exp(-pow((u-.70)/.06,2.))
				elif row==1:v=.75*exp(-pow((u-.30)/.13,2.))+.30*exp(-pow((u-.60)/.12,2.))
				else:v=.45+.35*sin(u*TAU)
				var y:=int(33+row*36-v*22.)
				for k in range(mini(y,last) if x>0 else y,(maxi(y,last) if x>0 else y)+1):im.set_pixel(4+x,clampi(k,0,119),[Color("45ff7a"),Color("58c8ff"),Color("ffe25a")][row])
				last=y
		screen=ImageTexture.create_from_image(im)
	var q:Node3D=kit.node(n,at,turn)
	if pole:
		kit.rod(q,[Vector3(0,.05,0),Vector3(0,1.18,0)],.016,kit.chrome)
		for i in 5:
			var a:=TAU*i/5.
			kit.rod(q,[Vector3(0,.09,0),Vector3(cos(a)*.24,.06,sin(a)*.24)],.012,kit.grey,6)
			kit.caster(q,Vector3(cos(a)*.24,0,sin(a)*.24),.025,a)
		kit.solid(q,Vector3.ZERO,Vector3(.34,1,.34))
	else:kit.rod(q,[Vector3(0,1.26,-.14),Vector3(0,1.26,0)],.016,kit.grey)
	kit.box(q,Vector3(0,1.32,0),Vector3(.36,.27,.10),kit.plain("c9cdc8",.4),.014)
	var glow:=StandardMaterial3D.new()
	glow.albedo_color=Color.BLACK
	glow.emission_enabled=true
	glow.emission_texture=screen
	glow.emission_energy_multiplier=1.3
	glow.roughness=.2
	var plate:=QuadMesh.new()
	plate.size=Vector2(.31,.20)
	var s_:MeshInstance3D=kit.Forms.put(q,plate,glow,Vector3(0,1.335,.0515))
	s_.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 3:kit.letters(q,Vector3(.118,1.395-i*.060,.0535),[rate,"98","14"][i],.00058,["45ff7a","58c8ff","ffe25a"][i],0.,1.)
	for i in 5:kit.box(q,Vector3(-.12+i*.05,1.212,.051),Vector3(.026,.014,.006),kit.grey,.002)
	kit.rod(q,[Vector3(-.18,1.25,.0),Vector3(-.24,1.05,.05),Vector3(-.20,.80,.12)],.004,kit.black,6)

func locker(n:Node3D,at:Vector3,turn:float):
	var q:Node3D=kit.node(n,at,turn)
	kit.box(q,Vector3(0,.45,0),Vector3(.44,.78,.42),kit.mat("boards","b39a78","8b7253",{"rough":.45,"still":true}),.008)
	kit.box(q,Vector3(0,.85,0),Vector3(.47,.03,.45),kit.white,.008)
	for y in [.62,.30]:
		kit.box(q,Vector3(0,y,.212),Vector3(.40,.27 if y<.5 else .16,.008),kit.mat("boards","a58a68","8b7253",{"rough":.45,"still":true}),.004)
		kit.rod(q,[Vector3(-.06,y+.03,.216),Vector3(-.06,y+.03,.236),Vector3(.06,y+.03,.236),Vector3(.06,y+.03,.216)],.005,kit.chrome,6)
	kit.turned(q,[Vector2(0,0),Vector2(.034,0),Vector2(.038,.10),Vector2(.034,.10),Vector2(.030,.008),Vector2(0,.008)],kit.glass("dbe8e6",.4),Vector3(-.10,.866,.04),Vector3.ZERO,16)
	kit.turned(q,[Vector2(0,0),Vector2(.055,0),Vector2(.060,.15),Vector2(.045,.21),Vector2(0,.21)],kit.glass("bcd8e0",.35),Vector3(.08,.866,-.06),Vector3.ZERO,18)
	kit.box(q,Vector3(.10,.875,.12),Vector3(.13,.020,.19),kit.plain("6a3a44",.7),.003,Vector3(0,.3,0))
	kit.solid(q,Vector3.ZERO,Vector3(.46,1,.44))

## The table that goes over a bed, with what he left of lunch.
func over_bed(n:Node3D,at:Vector3,turn:float):
	var q:Node3D=kit.node(n,at,turn)
	kit.box(q,Vector3(0,.99,0),Vector3(.86,.025,.42),kit.mat("boards","b39a78","8b7253",{"rough":.4,"still":true}),.010)
	kit.rod(q,[Vector3(.38,.98,0),Vector3(.38,.08,0)],.022,kit.chrome)
	for z in [-.17,.17]:kit.rod(q,[Vector3(.38,.07,z),Vector3(-.28,.07,z)],.016,kit.grey)
	kit.rod(q,[Vector3(.38,.07,-.17),Vector3(.38,.07,.17)],.016,kit.grey)
	kit.box(q,Vector3(-.08,1.010,0),Vector3(.42,.014,.30),kit.plain("7a9a92",.5),.008)
	kit.turned(q,[Vector2(0,0),Vector2(.06,.002),Vector2(.105,.018),Vector2(.10,.020),Vector2(0,.006)],paper,Vector3(-.13,1.017,.01),Vector3.ZERO,24)
	kit.turned(q,[Vector2(0,0),Vector2(.030,0),Vector2(.036,.075),Vector2(.032,.075),Vector2(0,.006)],kit.plain("4f8a9a",.4),Vector3(.07,1.017,-.07),Vector3.ZERO,16)

func whiteboard(n:Node3D,at:Vector3,turn:float):
	var q:Node3D=kit.node(n,at,turn)
	kit.box(q,Vector3(0,0,.012),Vector3(1.60,.95,.024),kit.grey,.006)
	kit.box(q,Vector3(0,0,.026),Vector3(1.54,.89,.004),kit.plain("f4f6f3",.22))
	kit.letters(q,Vector3(-.30,.37,.030),"WARD 4      TODAY",.0011,"23524f")
	for i in 5:kit.box(q,Vector3(0,.28-i*.145,.0288),Vector3(1.48,.003,.001),kit.grey)
	for x in [-.52,.10,.45]:kit.box(q,Vector3(x,-.03,.0288),Vector3(.003,.62,.001),kit.grey)
	for i in 4:
		kit.letters(q,Vector3(-.64,.205-i*.145,.030),"%d"%(i+1),.0010,"1c3d8a")
		kit.letters(q,Vector3(-.21,.205-i*.145,.030),["bloods 10:00","injection 10:00","injection 10:00","injection 10:00"][i],.00080,["1c3d8a","1c3d8a","a8241c","a8241c"][i])
		kit.letters(q,Vector3(.27,.205-i*.145,.030),["Dr","Dr","all","all"][i],.0008,"1c3d8a")
		kit.box(q,Vector3(.60,.205-i*.145,.030),Vector3(.05,.05,.004),[teal,teal,red,red][i])
	kit.box(q,Vector3(0,-.485,.045),Vector3(1.1,.014,.05),kit.grey,.004)
	for i in 3:kit.rod(q,[Vector3(-.2+i*.13,-.470,.045),Vector3(-.1+i*.13,-.470,.05)],.008,[teal,red,kit.black][i],8)

## A cage on wheels, full of folded sheets.
func linen(n:Node3D,at:Vector3,turn:float):
	var q:Node3D=kit.node(n,at,turn)
	for x in [-.36,.36]:
		for z in [-.27,.27]:
			kit.rod(q,[Vector3(x,.12,z),Vector3(x,1.62,z)],.012,kit.chrome,6)
			kit.caster(q,Vector3(x*.92,0,z*.92),.05,x)
	for y in [.18,.66,1.14,1.60]:
		for z in [-.27,.27]:kit.rod(q,[Vector3(-.36,y,z),Vector3(.36,y,z)],.007,kit.chrome,6)
		for x in [-.36,.36]:kit.rod(q,[Vector3(x,y,-.27),Vector3(x,y,.27)],.007,kit.chrome,6)
		if y<1.5:
			kit.box(q,Vector3(0,y,0),Vector3(.71,.012,.53),kit.grey)
			for i in 2:
				for k in 5+(i+int(y*7.))%3:kit.box(q,Vector3(-.17+i*.34,y+.035+k*.052,.0),Vector3(.30,.048,.46),kit.mat("cloth",["e6ebe8","c9dbd8","dfe5e2"][(k+i)%3],"808080",{"still":true}),.018,Vector3(0,.03*sin(k*3.+i),0))
	kit.solid(q,Vector3.ZERO,Vector3(.76,1,.58))

func oxygen(n:Node3D,at:Vector3,turn:float):
	var q:Node3D=kit.node(n,at,turn)
	kit.turned(q,[Vector2(0,.10),Vector2(.085,.10),Vector2(.09,.13),Vector2(.09,.88),Vector2(.06,.98),Vector2(.025,1.01),Vector2(.025,1.05)],kit.plain("22282a",.35),Vector3.ZERO,Vector3.ZERO,20)
	kit.turned(q,[Vector2(.0905,.86),Vector2(.061,.982),Vector2(.026,1.012)],paper,Vector3.ZERO,Vector3.ZERO,20)
	kit.rod(q,[Vector3(-.05,1.07,0),Vector3(.05,1.07,0)],.018,kit.chrome,8)
	kit.turned(q,[Vector2(0,0),Vector2(.032,0),Vector2(.032,.02),Vector2(0,.02)],paper,Vector3(.05,1.09,.02),Vector3(PI*.5,0,0),16)
	for s in [-1,1]:
		kit.wheel(q,Vector3(s*.13,.10,-.10),.10,.03)
		kit.rod(q,[Vector3(s*.09,.12,-.11),Vector3(s*.09,1.12,-.13)],.010,kit.grey,6)
	kit.rod(q,[Vector3(-.09,1.12,-.13),Vector3(.09,1.12,-.13)],.010,kit.grey,6)
	kit.solid(q,Vector3.ZERO,Vector3(.30,1,.30))

func vending(n:Node3D,at:Vector3,turn:float):
	var q:Node3D=kit.node(n,at,turn)
	kit.box(q,Vector3(0,.95,0),Vector3(.95,1.86,.74),kit.plain("2f4f63",.4),.02)
	var in_:=StandardMaterial3D.new()
	in_.albedo_color=Color("dfe8e4")
	in_.emission_enabled=true
	in_.emission=Color("cfe0dc")
	in_.emission_energy_multiplier=.35
	kit.box(q,Vector3(-.12,1.12,.366),Vector3(.62,1.28,.012),in_)
	for r in 5:
		kit.box(q,Vector3(-.12,.60+r*.245,.385),Vector3(.62,.012,.04),kit.grey)
		for c in 6:kit.box(q,Vector3(-.375+c*.102,.69+r*.245,.388),Vector3(.066,.13+.03*((c+r)%2),.030),kit.plain(["b8493f","d8a83a","3f6a8a","5a7a52","7a4a7a","d8cfae"][(c*2+r)%6],.35),.008)
	kit.box(q,Vector3(-.12,1.12,.412),Vector3(.64,1.30,.005),kit.glass("cfe0e4",.12))
	kit.box(q,Vector3(.33,1.20,.372),Vector3(.18,.46,.012),kit.black,.004)
	for i in 9:kit.box(q,Vector3(.29+(i%3)*.04,1.22-(i/3)*.045,.381),Vector3(.026,.026,.006),kit.grey,.003)
	kit.box(q,Vector3(-.12,.30,.370),Vector3(.60,.18,.012),kit.black,.006)
	kit.solid(q,Vector3.ZERO,Vector3(.98,1,.80))

func cooler(n:Node3D,at:Vector3,turn:float):
	var q:Node3D=kit.node(n,at,turn)
	kit.box(q,Vector3(0,.50,0),Vector3(.31,.98,.32),kit.white,.02)
	kit.box(q,Vector3(0,.80,.162),Vector3(.22,.20,.006),kit.grey,.01)
	for s in [-1,1]:kit.box(q,Vector3(s*.045,.87,.185),Vector3(.025,.035,.04),kit.plain("2f6fa3" if s<0 else "a8241c",.4),.005)
	kit.turned(q,[Vector2(0,0),Vector2(.05,0),Vector2(.06,.04),Vector2(.135,.08),Vector2(.135,.17),Vector2(.128,.18),Vector2(.135,.19),Vector2(.135,.36),Vector2(.11,.40),Vector2(0,.40)],kit.glass("8fc0d4",.38),Vector3(0,.99,0),Vector3.ZERO,24)
	kit.turned(q,[Vector2(.030,0),Vector2(.036,0),Vector2(.036,.34),Vector2(.030,.34)],paper,Vector3(.19,.62,.02),Vector3.ZERO,14)
	kit.solid(q,Vector3.ZERO,Vector3(.36,1,.38))

func leaflets(n:Node3D,at:Vector3,turn:float):
	var q:Node3D=kit.node(n,at,turn)
	kit.box(q,Vector3(0,0,.012),Vector3(.72,.86,.016),kit.glass("cfe0e4",.35))
	for r in 3:
		for c in 4:
			var p:=Vector3(-.262+c*.175,.27-r*.27,.038)
			kit.box(q,p,Vector3(.115,.21,.012),paper,.001,Vector3(-.12,0,0))
			kit.box(q,p+Vector3(0,.060,.009),Vector3(.115,.07,.002),kit.plain(["3f7fb0","4f8a6a","b8693f","7a5a9a"][(c+r*3)%4],.5),0.,Vector3(-.12,0,0))
			for k in 3:kit.box(q,p+Vector3(-.01,.0-k*.022,.0085-k*.0026),Vector3(.075,.005,.001),kit.grey,0.,Vector3(-.12,0,0))
		kit.box(q,Vector3(0,.185-r*.27,.056),Vector3(.72,.075,.004),kit.glass("cfe0e4",.4))

func plant(n:Node3D,at:Vector3):
	var q:Node3D=kit.node(n,at)
	kit.turned(q,[Vector2(0,0),Vector2(.13,0),Vector2(.17,.30),Vector2(.18,.31),Vector2(.165,.32),Vector2(.15,.28),Vector2(0,.28)],kit.plain("d9dcd6",.4),Vector3.ZERO,Vector3.ZERO,24)
	var leaf:Material=kit.plain("3f6a3a",.45)
	for i in 17:
		var a:=i*2.4
		var up:=.35+.040*i
		var out_:=.34-.010*i
		var tip:=Vector3(cos(a)*out_,.30+up+.10,sin(a)*out_)
		var mid:=Vector3(cos(a)*out_*.45,.32+up*.8,sin(a)*out_*.45)
		kit.rod(q,[Vector3(0,.28,0),mid],.006,leaf,5)
		kit.box(q,(mid+tip)*.5,Vector3(.085,.004,mid.distance_to(tip)*1.15),leaf,.002,Vector3(-atan2(tip.y-mid.y,Vector2(tip.x-mid.x,tip.z-mid.z).length()),atan2(tip.x-mid.x,tip.z-mid.z),0))
	kit.solid(q,Vector3.ZERO,Vector3(.40,1,.40))

func tv(n:Node3D,at:Vector3,turn:float,words:String):
	var q:Node3D=kit.node(n,at,turn)
	kit.rod(q,[Vector3(0,0,0),Vector3(0,0,.14)],.022,kit.grey)
	kit.box(q,Vector3(0,0,.17),Vector3(.98,.58,.05),kit.black,.010,Vector3(.12,0,0))
	var m:=StandardMaterial3D.new()
	m.albedo_color=Color("0e3a4a")
	m.emission_enabled=true
	m.emission=Color("1c6a80")
	m.emission_energy_multiplier=.7
	var f:Node3D=kit.node(q,Vector3(0,0,.17))
	f.rotation.x=.12
	kit.box(f,Vector3(0,0,.0265),Vector3(.93,.53,.002),m)
	kit.letters(f,Vector3(0,.04,.030),words,.0013,"eaf4f4",0.,1.)
	kit.letters(f,Vector3(0,-.17,.030),"thank you for your patience",.0007,"bcd8dc",0.,1.)

## A plan of the floor with a red dot. The dot is where he is; the rest of it doesn't quite fit.
func plan(n:Node3D,at:Vector3,turn:float):
	var q:Node3D=kit.node(n,at,turn)
	kit.box(q,Vector3(0,0,.008),Vector3(.62,.44,.016),kit.grey,.004)
	kit.box(q,Vector3(0,0,.017),Vector3(.58,.40,.002),paper)
	kit.letters(q,Vector3(0,.165,.020),"IN CASE OF FIRE",.0006,"a8241c")
	for r in [[-.20,.05,.14,.12],[-.05,.05,.12,.12],[.09,.05,.12,.12],[.21,.0,.08,.22],[-.20,-.10,.14,.12],[-.02,-.10,.18,.12]]:
		for s in [[0,.5],[0,-.5],[.5,0],[-.5,0]]:
			kit.box(q,Vector3(r[0]+s[0]*r[2],r[1]+s[1]*r[3],.0190),Vector3(.003 if s[1]==0 else r[2],.003 if s[0]==0 else r[3],.001),kit.black)
	kit.box(q,Vector3(.10,-.03,.0195),Vector3(.012,.012,.002),red)

# ---------------------------------------------------------------- where all of it stands

func waiting(n:Node3D):
	sign_(n,Vector3(-.6,2.40,-6.9),0.,[["Wards 1 to 4",0,"3f8fa8"],["Radiology",0,"d8a83a"],["Way out",0,"4f9a5a"]])
	line(n,"3f8fa8",[[-.75,-4.6],[-.75,-8.]])
	line(n,"d8a83a",[[-.62,-4.6],[-.62,-8.]])
	line(n,"a8241c",[[-.49,-4.6],[-.49,-8.]])
	kit.chairs(n,Vector3(.75,0,-3.9),PI*.5,4)
	vending(n,Vector3(-4.52,0,-5.80),PI*.5)
	cooler(n,Vector3(-4.70,0,-4.86),PI*.5)
	leaflets(n,Vector3(4.93,1.45,-6.9),-PI*.5)
	plan(n,Vector3(-4.93,1.60,-1.0),PI*.5)
	tv(n,Vector3(-.35,2.12,-.07),PI,"WAITING TIME\n4 HOURS")
	sanitizer(n,Vector3(1.12,1.25,-7.91),0.)
	bin(n,Vector3(3.55,0,-7.62),0.)
	plant(n,Vector3(-4.50,0,-.50))
	plant(n,Vector3(4.50,0,-7.45))
	extinguisher(n,Vector3(4.80,0,-.62),-PI*.5,.13)
	# what the one at the desk needs
	kit.box(n,Vector3(4.92,1.45,-5.45),Vector3(.02,.62,.9),kit.plain("cfd3cb",.6))
	for i in 12:kit.box(n,Vector3(4.905,1.62-(i/4)*.17,-5.76+(i%4)*.205),Vector3(.02,.14,.17),kit.plain(["d8cfae","c9d6dc","e4e0d6","d9b8a8"][(i*5)%4],.8),.002)
	for i in 5:kit.box(n,Vector3(4.10,.775+.022*i,-4.35),Vector3(.24,.02,.32),kit.plain(["d8cfae","b8c8cc","c9a48a"][i%3],.8),.002,Vector3(0,.1*sin(i*4.),0))

func corridor(n:Node3D,left:float,high:float):
	var w:=left+.07
	const E:=1.18
	line(n,"3f8fa8",[[-.75,-8.],[-.75,-24.6],[-.4,-26.2],[1.2,-26.2]])
	line(n,"d8a83a",[[-.62,-8.],[-.62,-10.3],[w,-10.3]])
	line(n,"a8241c",[[-.49,-8.],[-.49,-19.9],[w,-19.9]])
	sign_(n,Vector3((left+1.25)*.5,2.62,-12.),0.,[["Wards 2 to 4",0,"3f8fa8"],["Treatment",0,"a8241c"],["Radiology",0,"d8a83a"]],high)
	sign_(n,Vector3((left+1.25)*.5,2.66,-23.2),0.,[["Ward 4",1,"3f8fa8"],["Treatment",0,"a8241c"]],high)
	sanitizer(n,Vector3(w,1.28,-9.5),PI*.5)
	sanitizer(n,Vector3(E,1.28,-13.55),-PI*.5)
	sanitizer(n,Vector3(w,1.28,-19.3),PI*.5)
	plan(n,Vector3(w,1.62,-12.0),PI*.5)
	kit.notices(n,Vector3(w+.02,1.62,-16.9),PI*.5)
	leaflets(n,Vector3(E,1.62,-9.5),-PI*.5)
	gloves(n,Vector3(E,1.55,-18.75),-PI*.5)
	extinguisher(n,Vector3(w+.10,0,-13.9),PI*.5,.10)
	linen(n,Vector3(.78,0,-11.0),PI*.5)
	oxygen(n,Vector3(.93,0,-18.65),-PI*.5)
	bin(n,Vector3(E-.21,0,-21.05),-PI*.5,"e0b01e")
	sharps(n,Vector3(.86,.93,-19.72),-PI*.5+.2)
	monitor(n,Vector3(.86,0,-16.45),-PI*.5-.5,true,"61")
	# protective strips on the corner, where the beds hit it
	for z in [-25.38,-27.42]:kit.box(n,Vector3(1.175,.75,z),Vector3(.03,1.5,.06),kit.chrome,.004)

func ward(n:Node3D):
	const W:=19.572
	const E_:=29.428
	line(n,"3f8fa8",[[19.6,-26.4],[22.9,-26.4],[22.9,-44.2]])
	line(n,"a8241c",[[22.9,-28.6],[25.2,-28.6]])
	sign_(n,Vector3(22.9,2.36,-28.9),0.,[["Beds 1 to 12",0,"3f8fa8"],["Nurses",1,"a8241c"]])
	whiteboard(n,Vector3(23.0,1.55,-24.075),PI)
	kit.notices(n,Vector3(25.3,1.55,-24.09),PI)
	leaflets(n,Vector3(27.0,1.55,-24.075),PI)
	kit.clock(n,Vector3(21.2,2.2,-24.085),PI)
	linen(n,Vector3(28.85,0,-24.55),PI)
	oxygen(n,Vector3(29.1,0,-25.35),-PI*.5)
	extinguisher(n,Vector3(19.72,0,-24.6),PI*.5,.15)
	sanitizer(n,Vector3(W,1.25,-27.7),PI*.5)
	sanitizer(n,Vector3(W,1.25,-34.2),PI*.5)
	sanitizer(n,Vector3(E_,1.25,-37.75),-PI*.5)
	gloves(n,Vector3(W,1.50,-38.7),PI*.5)
	gloves(n,Vector3(E_,1.50,-31.0),-PI*.5)
	bin(n,Vector3(19.83,0,-34.8),PI*.5)
	bin(n,Vector3(19.83,0,-39.65),PI*.5,"e0b01e")
	sharps(n,Vector3(20.0,.93,-38.55),PI*.5)
	for q in [[-33.9,"1"],[-38.9,"2"]]:
		bedhead(n,Vector3(E_,0,q[0]),-PI*.5,q[1])
		locker(n,Vector3(29.13,0,q[0]+.80 if q[0]>-36. else q[0]+.80),-PI*.5)
		monitor(n,Vector3(28.95,0,q[0]-.92),-PI*.5+.35,true,"88" if q[1]=="1" else "104")
	# files behind the desk
	for i in 14:kit.box(n,Vector3(E_-.13,1.16,-29.0-i*.07),Vector3(.22,.31,.058),kit.plain(["b8493f","3f6a8a","d8cfae","5a7a52"][(i*3)%4],.6),.004)
	kit.box(n,Vector3(E_-.15,.98,-29.45),Vector3(.30,.03,1.1),kit.white,.004)
	kit.box(n,Vector3(E_-.15,1.36,-29.45),Vector3(.30,.03,1.1),kit.white,.004)

## Behind the ward: the same things, but nobody has looked after them for longer and longer.
func behind(n:Node3D):
	line(n,"3f8fa8",[[32.2,-39.1],[39.7,-39.1],[39.7,-29.3],[49.3,-29.3],[49.3,-46.3],[27.4,-46.3]])
	sanitizer(n,Vector3(33.6,1.25,-39.92),0.)
	kit.notices(n,Vector3(35.0,1.6,-39.91),0.)
	extinguisher(n,Vector3(40.82,0,-38.5),-PI*.5,.11)
	linen(n,Vector3(39.18,0,-30.4),PI*.5)
	plan(n,Vector3(40.92,1.6,-33.4),-PI*.5)
	sanitizer(n,Vector3(43.0,1.25,-28.08),PI)
	bin(n,Vector3(47.5,0,-29.98),0.,"e0b01e")
	oxygen(n,Vector3(48.75,0,-36.6),PI*.5)
