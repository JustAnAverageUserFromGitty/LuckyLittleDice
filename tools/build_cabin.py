"""The aeroplane of F083: a block of three seats, one bay of the side wall with its window, lockers and ceiling, the trolley, a mask, a blind, the belt, the wing.
Run: blender -b --factory-startup --python tools/build_cabin.py -- <project>
Makes game/assets/cabin/cabin.glb. Godot's space, metres, up +Y, the nose of the aeroplane is towards -Z. The helpers come from tools/build_dressing.py.
A bay is .80 long, the distance from row to row. Seats: x is given from the middle of the block, the wall and lockers are for the right side (+X)."""
import sys, os, math, random
P_ = sys.argv[sys.argv.index('--')+1]; src = open(P_+'/tools/build_dressing.py', encoding='utf8').read(); exec(src[:src.index('# ---', src.index('R = random.uniform'))]); random.seed(83)
sin, cos, pi = math.sin, math.cos, math.pi
house = open(P_+'/tools/build_house.py', encoding='utf8').read(); a_ = house.index('def sheet('); b_ = house.index('def ', house.index('def loft(')+5); exec(house[a_:b_])
BAY = .80
def rrect(w, h, r, n=8):
    """A rounded rectangle, counter-clockwise, starting at the right."""
    out = []
    for cx, cy, a0 in ((w/2-r, h/2-r, 0), (-w/2+r, h/2-r, pi/2), (-w/2+r, -h/2+r, pi), (w/2-r, -h/2+r, 1.5*pi)):
        for i in range(n+1): a = a0+pi/2*i/n; out.append((cx+r*cos(a), cy+r*sin(a)))
    return out
def padded(mat, outline, depth, at, tilt=0., puff=.018, lean=None):
    """A cushion: an outline in x and y, thick along z, with rounded edges and a seam."""
    rows = []
    for k, (z, s) in enumerate(((0., .0), (-.002, .55), (.004, .86), (.012, .965), (.026, 1.), (depth-.026, 1.), (depth-.012, .965), (depth-.004+puff*.4, .86), (depth+puff*.8, .55), (depth+puff, .0))):
        rows.append([])
        for x, y in outline:
            px, py, pz = x*max(s, .002), y*max(s, .002), z
            c, s_ = cos(tilt), sin(tilt); rows[-1].append((at[0]+px, at[1]+py*c-pz*s_, at[2]+py*s_+pz*c))
    sheet(mat, rows, True, .2)
# ------------------------------------------------------------------ three seats
part('Seats')
W = .445
TILT = .21                 # how far the back leans
for i in (-1, 0, 1):
    x = i*W
    padded('fabric', rrect(W-.055, .45, .05), .10, (x, .395, .02), -pi/2+.05, .020)                            # what one sits on; its top is at .47
    low = [(x_, y_) for x_, y_ in rrect(W-.05, .60, .07)]
    padded('fabric', low, .085, (x, .76, .330), TILT, -.004)                                                     # his back, looking forward (-z)
    padded('fabric', rrect(W-.09, .22, .06), .075, (x, 1.075, .392), TILT, .0)                                   # his head
    padded('linen', rrect(W-.10, .16, .02), .006, (x, 1.110, .390), TILT, .0)
    # the shell behind it, which whoever sits behind looks at
    padded('plastic', rrect(W-.03, .74, .08), .030, (x, .800, .425), TILT, .006)
    padded('plastic', rrect(W-.09, .25, .03), .020, (x, .800, .470), TILT, .002)                                 # the table, folded up
    box('metal', (x, .945, .510), (.050, .016, .012), .004, (TILT, 0, 0))
    padded('dark', rrect(W-.08, .20, .02), .024, (x, .575, .415), TILT, .010)                                    # the pocket
    box('paper', (x+.02, .690, .452), (.15, .13, .003), .001, (TILT, 0, .04))
    box('metal', (x, .392, .19), (W-.03, .030, .40), .008)
for i in range(4):
    x = (i-1.5)*W
    box('plastic', (x, .640, .19), (.046, .034, .36), .015, (0, 0, 0), 2, 3); box('plastic', (x, .52, .33), (.034, .24, .07), .012, (TILT, 0, 0), 1); box('metal', (x, .44, .24), (.020, .13, .34), .008)
for s in (-1, 1):
    x = s*.42; tube('metal', [(x, .37, .06), (x, .02, .14)], .016, 10); tube('metal', [(x, .37, .33), (x, .02, .40)], .016, 10); box('metal', (x, .012, .26), (.040, .022, .42), .006); tube('metal', [(x, .06, .15), (x, .34, .34)], .010, 8)
tube('metal', [(-.64, .385, .05), (.64, .385, .05)], .018, 10)
# ------------------------------------------------------------------ one bay of the wall
def side(v):
    """The inside of the hull, from the floor (v 0) to under the lockers (v 1)."""
    y = v*1.66; return (1.70+.115*sin(min(1., y/1.66)*pi*.80)-.19*max(0., y-1.05)**1.5, y)
part('Wall')
WY = 1.03/1.66; pts = []; n = 72
win = rrect(.235, .335, .10, 17)[:72]; mid = rrect(.31, .42, .13, 17)[:72]
def rect(a): c, s = cos(a), sin(a); k = 1/max(abs(c)/.5, abs(s)/.5); return (c*k, s*k)
rows = []
def at(z, v, out=0.): x, y = side(min(1., max(0., v))); return (x+out, y, z)
box_ = []
for i, (zz, yy) in enumerate(win):
    a = math.atan2(yy*.235/.335, zz)
    # the edge of the bay, seen from the window: down to the floor and up to the lockers
    c, s = cos(a), sin(a); k = 1/max(abs(c)/(BAY/2), abs(s)/(1.66*WY if s < 0 else 1.66*(1-WY))); box_.append((c*k, s*k))
corner = [(BAY/2, 1.66*(1-WY)), (-BAY/2, 1.66*(1-WY)), (-BAY/2, -1.66*WY), (BAY/2, -1.66*WY)]
for c in corner:
    j = min(range(72), key=lambda i: (box_[i][0]-c[0])**2+(box_[i][1]-c[1])**2); box_[j] = c
rows.append([at(z, WY+y/1.66, .075) for z, y in win]); rows.append([at(z, WY+y/1.66, .020) for z, y in win]); rows.append([at(z*1.03, WY+y*1.02/1.66, .006) for z, y in win]); rows.append([at(z, WY+y/1.66, .0) for z, y in mid])
for k in (.18, .4, .7, .92, 1.): rows.append([at(m[0]*(1-k)+b[0]*k, WY+(m[1]*(1-k)+b[1]*k)/1.66, .003 if k == 1. else 0.) for m, b in zip(mid, box_)])
sheet('panel', rows, True)
sheet('dark', [[at(z*1.02, WY+y*1.02/1.66, .080) for z, y in rrect(.27, .37, .11, 17)[:72]], [at(z, WY+y/1.66, .076) for z, y in win]], True)
box('plastic', (1.700, .06, 0), (.03, .12, BAY-.004), .008, grain=2)
# lockers, the strip under them, and the ceiling as far as the middle
part('Above')
def run(mat, prof, inset=.0015): sheet(mat, [[(x, y, z) for x, y in prof] for z in (-BAY/2+inset, -BAY/2+inset+.004, BAY/2-inset-.004, BAY/2-inset)])
run('panel', [(1.60, 1.665), (1.40, 1.640), (1.05, 1.655)][::-1], 0.)
run('panel', [(.98, 2.045), (.80, 2.10), (.52, 2.165), (.25, 2.195), (0., 2.20)][::-1], 0.)
run('glow', [(.985, 2.030), (1.02, 2.000)][::-1], 0.)
box('plastic', (1.30, 1.640, 0), (.30, .016, .34), .006); [lathe('metal', [(0, 0), (.017, 0), (.020, .006), (.014, .010), (0, .008)], (1.20+.10*i, 1.630, -.10), 16, (pi, 0, 0)) for i in range(3)]
box('panel', (1.44, 1.86, 0), (.22, .40, BAY), 0)
part('Locker', (.985, 2.015, 0))       # its door. Origin: the hinge along the top
prof = [(0., 0.), (-.030, -.03), (-.052, -.10), (-.056, -.18), (-.040, -.27), (-.006, -.335), (.045, -.365), (.075, -.365)]
sheet('panel', [[(x, y, z) for x, y in prof] for z in (-BAY/2+.003, -BAY/2+.008, BAY/2-.008, BAY/2-.003)])
sheet('panel', [[(x+.02, y+(.01 if y < -.3 else -.004), z) for x, y in prof][::-1] for z in (-BAY/2+.003, BAY/2-.003)])
box('plastic', (-.012, -.335, 0), (.026, .020, .12), .006)
part('Inside'); box('dark', (1.20, 1.68, 0), (.46, .012, BAY), 0); box('dark', (1.42, 1.85, 0), (.012, .36, BAY), 0); box('dark', (1.20, 2.03, 0), (.46, .012, BAY), 0)
part('Blind')                          # origin: its top edge, in the middle of the window
sheet('panel', [[(-.0015*(j % 2), -.345*j/12, z) for z in (-.130, -.120, 0, .120, .130)] for j in range(13)]); box('panel', (-.007, -.335, 0), (.012, .016, .10), .004)
part('Pane'); sheet('glass', [[(.0, y*k, z*k) for z, y in rrect(.25, .35, .108, 17)[:72]] for k in (1., .01)], True)
# ------------------------------------------------------------------ the trolley. Origin: the middle of it on the floor
part('Trolley')
box('steel', (0, .56, 0), (.300, .86, .80), .012)
for s in (-1, 1):
    box('steel', (0, .56, s*.402), (.272, .80, .012), .006); box('metal', (.115, .58, s*.414), (.014, .16, .018), .005); box('plastic', (0, .90, s*.411), (.20, .05, .004), .002); box('paper', (-.05, .72, s*.4095), (.10, .13, .002), .0005)
    for t in (-1, 1): lathe('dark', [(0, -.016), (.040, -.016), (.050, -.010), (.050, .010), (.040, .016), (0, .016)], (s*.120, .050, t*.33), 20, (0, 0, pi/2)); box('metal', (s*.120, .095, t*.33), (.036, .070, .040), .006); box('metal', (s*.147, .56, t*.386), (.012, .84, .020), .004)
box('red', (.02, .125, .405), (.06, .012, .07), .004); box('green', (-.05, .125, .405), (.05, .012, .07), .004)
box('steel', (0, 1.000, 0), (.302, .022, .802), .010); box('dark', (0, 1.012, 0), (.270, .003, .77), .001)
for s in (-1, 1): box('steel', (s*.146, 1.022, 0), (.010, .030, .80), .004); box('steel', (0, 1.022, s*.396), (.30, .030, .010), .004); tube('metal', [(-.12, 1.045, s*.430), (.12, 1.045, s*.430)], .011, 10); [tube('metal', [(t*.12, 1.045, s*.430), (t*.12, 1.025, s*.396)], .009, 8) for t in (-1, 1)]
for i in range(3):
    for k in range(5): lathe('linen', [(.024, 0), (.034, .075), (.036, .077), (.032, .075), (.022, .004), (0, .004)], (-.09+.0*i, 1.014+.018*k, .15+.085*i), 20)
for i, c in enumerate(('red', 'green', 'red', 'paper')): lathe(c, [(0, 0), (.030, 0), (.033, .006), (.033, .108), (.026, .120), (0, .118)], (.085, 1.014, .10+.08*i), 20)
box('paper', (.07, 1.07, -.31), (.075, .115, .07), .002); box('steel', (-.05, 1.05, -.30), (.13, .075, .15), .008)
part('Pot')                            # the coffee pot. Origin: the middle of its handle. It stands .075 beside it
loft('steel', [(-.105, -.085, 0, .050, .050, 2), (-.10, -.085, 0, .056, .056, 2), (.02, -.085, 0, .055, .055, 2), (.075, -.085, 0, .043, .043, 2), (.090, -.085, 0, .044, .044, 2), (.098, -.085, 0, .030, .030, 2), (.106, -.085, 0, .012, .012, 2), (.112, -.085, 0, .001, .001, 2)], 32)
tube('dark', [(-.040, .062, 0), (.0, .055, 0), (.004, .02, 0), (.004, -.055, 0), (-.035, -.075, 0)], .011, 12)
tube('steel', [(-.128, .060, 0), (-.158, .088, 0)], .012, 12)
part('Cup'); lathe('linen', [(.024, -.038), (.034, .038), (.036, .040), (.032, .038), (.022, -.034), (0, -.034)], (0, 0, 0), 28)
# ------------------------------------------------------------------ a mask on its hose. Origin: up there, where it comes out
part('Mask')
tube('tube', [(0, 0, 0), (0, -.16, 0), (0, -.32, 0), (0, -.50, 0)], .0045, 8)
loft('yellow', [(-.50, 0, 0, .012, .012, 2), (-.505, 0, 0, .030, .030, 2), (-.535, 0, 0, .037, .035, 2.2), (-.565, 0, 0, .043, .040, 2.4), (-.572, 0, 0, .046, .043, 2.4), (-.572, 0, 0, .040, .037, 2.4), (-.545, 0, 0, .034, .031, 2.2), (-.515, 0, 0, .020, .020, 2)], 26)
loft('bag', [(-.40, .034, 0, .004, .004, 2), (-.42, .036, 0, .022, .010, 2.4), (-.47, .038, 0, .034, .013, 3), (-.54, .038, 0, .034, .011, 3), (-.575, .037, 0, .026, .005, 3), (-.580, .037, 0, .001, .001, 2)], 20); tube('dark', [(.040, -.555, .0), (.052, -.50, .035), (.040, -.45, .05)], .0022, 6)
# ------------------------------------------------------------------ the belt. Origin: the middle of the buckle, lying on his lap. x across him, z towards his knees
part('Buckle'); box('metal', (0, .006, 0), (.066, .014, .050), .006); box('metal', (.004, .016, 0), (.050, .006, .042), .003, (0, 0, .06)); box('dark', (-.030, .006, 0), (.010, .008, .046), .002)
part('Tongue'); box('metal', (-.020, .004, 0), (.050, .004, .036), .0015); box('metal', (-.052, .006, 0), (.018, .010, .052), .003)
part('Strap'); sheet('strap', [[(x_, .012*0+.0, z) for z in (-.024, -.022, .022, .024)] for x_ in (0, .33, .66, 1.)])
# ------------------------------------------------------------------ outside. Origin: on the wall at the wing's middle. For the left side (-X)
part('Wing')
rows = []
for k in range(15):
    u = k/14; x_ = -1.9-14.5*u; c_ = 4.6*(1-u)+1.25*u; z0 = -2.2+5.6*u; y0 = -1.05+1.15*u+.35*u*u; t = .46*(1-u)+.10*u; ring = []
    for j in range(32): a = j/32*math.tau; ring.append((x_, y0+t/2*sin(a)*(1 if sin(a) > 0 else .55)*(1-.55*max(0, cos(a)))**.5, z0+c_/2-c_/2*-cos(a)))
    rows.append(ring)
sheet('wing', rows, True)
for u0, u1 in ((.12, .42), (.46, .70), (.74, .92)):
    for d in (0.,): m = (u0+u1)/2; box('seam', (-1.9-14.5*m, -1.05+1.15*m+.35*m*m+.02, -2.2+5.6*m+(4.6*(1-m)+1.25*m)*.80), (14.5*(u1-u0), .012, .030), 0, (0, math.atan2(5.6-.55*3.35, 14.5), -.085))
box('wing', (-16.75, .95, 4.0), (.10, 1.15, 1.0), .04, (.35, 0, .22))
part('Engine')                         # origin: the middle of its mouth
sheet('wing', [[(r*cos(a), r*sin(a), z) for a in (i*math.tau/48 for i in range(48))] for z, r in ((.45, .60), (.10, .64), (0., .70), (.0, .74), (.10, .80), (.8, .86), (1.9, .80), (2.9, .62), (2.9, .58), (2.2, .60))], True)
sheet('dark', [[(r*cos(a), r*sin(a), .5) for a in (i*math.tau/48 for i in range(48))] for r in (.62, .01)], True); lathe('metal', [(.16, 0), (.10, .18), (0, .28)], (0, 0, .5), 20, (-pi/2, 0, 0))
for i in range(22): a = i/22*math.tau; box('metal', (.36*cos(a), .36*sin(a), .47), (.46, .085, .012), .003, (0, .0, a))
box('wing', (0, .95, 2.0), (.16, .50, 2.2), .06)
sheet('hot', [[(r*cos(a), r*sin(a), 2.55) for a in (i*math.tau/40 for i in range(40))] for r in (.57, .01)], True)
os.makedirs(P_+'/game/assets/cabin', exist_ok=True); exec(src[src.index('# ---', src.index("part('Shade'")):].replace('dressing/dressing.glb', 'cabin/cabin.glb').replace("'DRESSING'", "'CABIN'"))
