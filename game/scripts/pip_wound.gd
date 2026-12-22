extends RefCounted
## What is under Pip's face, one patch for each part (pip_morph.PARTS). Painted once at 136 x 136 as colour and height, then lit from the
## upper left like the rest of the face: the torn edge of the skin, fat, bundles of muscle, and what that part has behind it.
## Open flesh is marked by its alpha (RAW), so pip_alive.gdshader can keep it wet and let it twitch.
const N := 136
const RAW := 248./255.
static var made := {}

static func h1(x: float, y: float) -> float:
	return fposmod(sin(x*127.1+y*311.7)*43758.5453, 1.)

static func noise(x: float, y: float) -> float:
	var ix := floorf(x)
	var iy := floorf(y)
	var fx := x-ix
	var fy := y-iy
	fx *= fx*(3.-2.*fx)
	fy *= fy*(3.-2.*fy)
	return lerpf(lerpf(h1(ix, iy), h1(ix+1., iy), fx), lerpf(h1(ix, iy+1.), h1(ix+1., iy+1.), fx), fy)

static func _line(p: Vector2, a: Vector2, b: Vector2) -> Vector2:
	var u := clampf((p-a).dot(b-a)/(b-a).length_squared(), 0., 1.)
	return Vector2(p.distance_to(a.lerp(b, u)), u)

## The patch for part i, its middle at c, r pixels wide. Transparent where the skin is still whole.
static func patch(i: int, name: String, eye: bool, c: Vector2, r: float) -> Image:
	if made.has(i): return made[i]
	var rng := RandomNumberGenerator.new()
	rng.seed = 77+i
	var edge := []
	for v in 12: edge.append(rng.randf_range(.75, 1.15))          # the same outline as the tear and the piece that came off
	var x0 := maxi(0, int(c.x-r*1.75))
	var x1 := mini(N-1, int(c.x+r*1.75))
	var y0 := maxi(0, int(c.y-r*1.75))
	var y1 := mini(N-1, int(c.y+r*1.75))
	var w := x1-x0+1
	var col := PackedColorArray()
	var high := PackedFloat32Array()
	var wet := PackedFloat32Array()
	col.resize(w*(y1-y0+1))
	high.resize(col.size())
	wet.resize(col.size())
	var cheek := name.contains("cheek")
	var flip := -1. if c.x > N*.5 else 1.
	for y in range(y0, y1+1):
		for x in range(x0, x1+1):
			var at := (y-y0)*w+x-x0
			var d := Vector2(x, y)-c
			var ang := atan2(d.y, d.x)
			var a := fposmod(ang, TAU)/TAU*12.
			var rr: float = lerpf(edge[int(a)%12], edge[(int(a)+1)%12], a-floorf(a))*r
			rr *= 1.+.055*(noise(ang*7.+20., i*3.)-.5)*2.+.05*(noise(ang*19.+50., i*5.)-.5)*2.
			var e := d.length()/rr
			var q := d/r
			var n1 := noise(x*.23+i*9., y*.23)
			var n2 := noise(x*.6, y*.6+i*7.)
			if e > 1.:
				# Skin that is still on, sore all round it.
				var sore := (1.-smoothstep(1., 1.42, e))*(.55+.45*n1)
				col[at] = Color(.52, .07, .13, sore*.62)
				if h1(x*1.3, y*1.7+i) > .985 and e < 1.6: col[at] = Color(.36, .02, .05, .85)       # specks
				continue
			var k := Color()
			var h := 0.
			var s := .55
			# ---- muscle, in bundles. Round the eye they go round it, in a cheek they run down to the corner of the mouth.
			var lane := 0.
			var along := 0.
			if eye:
				lane = d.length()/r*5.2+.55*noise(ang*2.4+9., i)
				along = ang*5.
			else:
				var way := Vector2(.52*flip, .85).normalized() if cheek else (Vector2(.12, 1.).normalized() if name == "forehead" else Vector2(1., .1).normalized())
				var bow := .20*sin(q.dot(way)*2.2+i)
				lane = (q.dot(way.orthogonal())+bow)*4.4
				along = q.dot(way)*5.
			var f := lane-floorf(lane)
			var id := floorf(lane)
			var bundle := sin(f*PI)
			var fibre := .5+.5*sin((f*4.+.35*noise(along*1.5, id))*TAU)
			h = 1.5*pow(bundle, .6)+.22*fibre+.35*n2+.5*(h1(id, i)-.5)
			k = Color("4d060c").lerp(Color("a81f2a"), clampf(bundle*.85+.18*fibre, 0., 1.)).lerp(Color("c9484a"), .35*bundle*h1(id, 3.+i))
			if noise(along*1.2+id*4., id*2.) > .74 and f > .35 and f < .62: k = k.lerp(Color("e6c3b4"), .60)       # white threads in it
			if f < .10 or f > .92: k = Color("2a0206")
			if n1 > .66: k = k.lerp(Color("3a0308"), smoothstep(.66, .82, n1)*.8)                             # clotting
			# ---- what lies behind it
			var deep := 1.
			if eye:
				var hole := e/(.55+.07*(noise(ang*3.+4., i)-.5)*2.)
				if hole < 1.:
					deep = 1.-hole
					h = -3.2*smoothstep(0., .45, deep)
					var back := q-Vector2(.05, .08)
					k = Color("5a0a10").lerp(Color("120102"), smoothstep(.02, .5, deep+.25*(-back.y)))
					k = k.lerp(Color("7c1820"), .30*smoothstep(.55, .8, noise(ang*4., hole*3.+i))*(1.-deep))        # veins on the wall
					if q.y > .17+.03*sin(q.x*9.):
						k = Color("5c0309").lerp(Color("8c0a14"), n2*.6)                                                 # it fills from below
						h = -1.4+.12*n2
						s = 1.
				elif hole < 1.17 and ang < -.5 and ang > -2.5 and noise(ang*4., 2.) > .30:
					k = Color("dcc7a6").lerp(Color("9a3b34"), n2*.55)                                                  # the bone of the brow
					h = 1.9
					s = .35
				# The nerve. It is still there, and it hangs out.
				var bits := [[Vector2(.02, -.02), Vector2(.12, .22), .085], [Vector2(.12, .22), Vector2(.09, .52), .075], [Vector2(.09, .52), Vector2(.16, .74), .06], [Vector2(-.12, .02), Vector2(-.22, .34), .036], [Vector2(-.22, .34), Vector2(-.19, .52), .03]]
				for b in bits:
					var o := _line(Vector2(q.x*flip, q.y)+Vector2(.018*sin(q.y*22.), 0.), b[0], b[1])
					if o.x < b[2]:
						var round_ := sqrt(1.-pow(o.x/b[2], 2.))
						h = .6+2.6*round_*b[2]*10.
						k = Color("b8434a").lerp(Color("eab9a4"), round_*(.45+.4*n2))
						if fposmod(q.y*13.+q.x*5., 1.) < .16: k = k.lerp(Color("7c0e18"), .7)
						s = .9
			elif cheek or name == "mouth":
				# Through the cheek: gums, and the teeth from the side. Where a mouth was: all of them.
				var tq := Vector2(q.x*flip+(.18 if cheek else 0.), q.y+(.02 if cheek else 0.))
				var big := Vector2(.56, .40) if cheek else Vector2(.80, .50)
				var o := (tq/big).length()+.10*(noise(ang*5., i+3.)-.5)
				if o < 1.:
					deep = 1.-o
					var up := tq.y < .015
					var wide := .185 if cheek else .165
					var tx := tq.x/wide+(.0 if up else .42)
					var tf := tx-floorf(tx)
					var tid := floorf(tx)
					var long := .23+.05*h1(tid, 4. if up else 7.)
					var ty := (-tq.y+.015 if up else tq.y-.015)-.022                        # from the bite, to the root
					k = Color("1c0104")
					h = -2.2
					if ty > 0. and ty < long and tf > .07 and tf < .93:
						var tr := 1.-pow(absf(tf-.5)*2., 4.)
						k = Color("d9cba8").lerp(Color("a5824f"), smoothstep(.4, 1., ty/long)*.75).lerp(Color("7c1218"), .55*smoothstep(.55, 1., n1+ty/long*.35))
						h = .3+1.5*tr
						s = .8
					elif ty >= long*.92:
						k = Color("a63a45").lerp(Color("6d1019"), n1)
						h = .5+.8*sin(tf*PI)
						s = .9
			elif name == "forehead":
				var o := (q/Vector2(.62, .44)).length()+.22*(noise(ang*4., i+2.)-.5)
				if o < 1.:
					k = Color("dccfae").lerp(Color("b79a72"), n1*.7).lerp(Color("7a1016"), .75*smoothstep(.55, .9, n1*.6+o*.45))
					h = .7+.12*n2
					s = .3
					var crack := absf(q.y-.16*sin(q.x*5.+1.)-.05*sin(q.x*17.))
					if crack < .028: k = Color("2b0507"); h = -.6
				elif o < 1.10: h += .7; k = k.lerp(Color("2a0206"), .5)
			# ---- fat, in beads, and the skin's own thickness, torn and turned out.
			if e > .80:
				var fat := smoothstep(.80, .86, e)*(1.-smoothstep(.90, .93, e))*smoothstep(.36, .52, noise(ang*3.+i, 8.))
				var bead := noise(x*.42+3., y*.42)
				k = k.lerp(Color("d79a58").lerp(Color("efcf94"), bead).lerp(Color("a32a2c"), .35*n1), fat)
				h = lerpf(h, 1.4+1.8*bead, fat)
				var lip := smoothstep(.90, .94, e+.03*(n2-.5))
				k = k.lerp(Color("e9b3ac").lerp(Color("b23a48"), .55*n2+.25*n1), lip)
				h = lerpf(h, 2.6+1.6*sin(clampf((e-.90)*10., 0., 1.)*PI), lip)
				if e > .855 and e < .905 and fat < .3: k = k.darkened(.45)                                         # the shadow under it
			col[at] = Color(k, 1.)
			high[at] = h
			wet[at] = s
	var im := Image.create_empty(N, N, false, Image.FORMAT_RGBA8)
	var sun := Vector3(-.50, -.62, .60).normalized()
	var half := (sun+Vector3(0, 0, 1)).normalized()
	for y in range(y0, y1+1):
		for x in range(x0, x1+1):
			var at := (y-y0)*w+x-x0
			var k := col[at]
			if k.a <= 0.: continue
			if k.a < 1.:
				im.set_pixel(x, y, k)
				continue
			var l := high[at-1] if x > x0 else high[at]
			var ri := high[at+1] if x < x1 else high[at]
			var t := high[at-w] if y > y0 else high[at]
			var b := high[at+w] if y < y1 else high[at]
			var nrm := Vector3((l-ri)*.55, (t-b)*.55, 1.).normalized()
			var lit := .42+.80*maxf(0., nrm.dot(sun))
			var glint := pow(maxf(0., nrm.dot(half)), 34.)*wet[at]*smoothstep(.42, .60, noise(x*.35, y*.35+4.))
			var out := Color(k.r*lit, k.g*lit, k.b*lit).lerp(Color("ffe6de"), clampf(glint*.85, 0., .8))
			out.a = RAW
			im.set_pixel(x, y, out)
	_run(im, c, r, rng, i)
	made[i] = im
	return im

## Blood that found its own way down: thick where it leaves, thin on the way, a drop at the end.
static func _run(im: Image, c: Vector2, r: float, rng: RandomNumberGenerator, i: int) -> void:
	for n in 4:
		var x := c.x+(n-1.5)*r*.42+rng.randf_range(-3., 3.)
		var y := c.y+r*.45
		var long := rng.randf_range(.16, .46)*N*(1.2 if n == 1 else .8)
		var fat := rng.randf_range(1.1, 2.3)
		var s := 0.
		while s < long and y < N-1:
			var u := s/long
			x += (noise(y*.11, n*7.+i*3.)-.5)*.75
			var half := maxf(.7, fat*(1.-.62*u)+(1.1*smoothstep(.90, .97, u)))
			for o in range(-3, 4):
				var px := int(x)+o
				var far := absf(px+.5-x)/half
				if far > 1. or px < 0 or px >= N: continue
				var k := Color("8e0b16").lerp(Color("4a0209"), far*far)
				if o == int(-half*.4) and noise(y*.4, n) > .45: k = Color("d8575c")
				im.set_pixel(px, int(y), Color(k, RAW))
			y += 1.
			s += 1.

## Over a face of any size.
static func onto(im: Image, i: int, part: Array) -> void:
	var w := im.get_width()
	var h := im.get_height()
	var p := patch(i, part[0], part[3], part[1]*N, part[2]*N*1.3)
	if w != N:
		p = p.duplicate()
		p.resize(w, h, Image.INTERPOLATE_TRILINEAR if w < N else Image.INTERPOLATE_NEAREST)
	for y in h:
		for x in w:
			var k := p.get_pixel(x, y)
			if k.a <= .01: continue
			var under := im.get_pixel(x, y)
			if under.a < .5: continue
			if k.a > .9: im.set_pixel(x, y, Color(k, RAW))
			else: im.set_pixel(x, y, under.lerp(Color(k, under.a), k.a))
