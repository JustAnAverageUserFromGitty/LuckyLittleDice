"""The excavation in "Sounding Line" (F014): platform, winch, lamp-weight, log stand, door, shaft lining.
Run: blender -b --factory-startup --python tools/build_shaft.py -- <project>
Makes game/assets/shaft/shaft.glb. Godot's space: metres, up +Y. The platform floor is y=0, the shaft wall is at z=3.2
behind the player, the shaft's axis is x=0 z=-20.8. The player works at the right-hand rail, x=1.8.
Shares its modelling helpers with build_dressing.py."""
import sys
P = sys.argv[sys.argv.index('--')+1]
exec(open(P+'/tools/build_dressing.py', encoding='utf8').read().split('# ----')[0])
random.seed(14)
def bolt(mat, c, r, axis='y', h=.008): lathe(mat, [(0, 0), (r, 0), (r, h*.8), (r*.8, h), (0, h)], c, 6, {'y': (0, 0, 0), 'x': (0, 0, -math.pi/2), 'z': (math.pi/2, 0, 0)}[axis])
def ring(mat, c, R_, r, axis='x', n=24, m=8):
    f = {'x': lambda a: (0, math.cos(a), math.sin(a)), 'y': lambda a: (math.cos(a), 0, math.sin(a)), 'z': lambda a: (math.cos(a), math.sin(a), 0)}[axis]
    tube(mat, [tuple(c[i]+R_*f(k/n*math.tau)[i] for i in range(3)) for k in range(n+1)], r, m)
# ------------------------------------------------------------------ the platform: x +-1.8, z -4.6..3.1
part('Deck')
for x in (-1.8, 1.8):
    box('steel', (x, -.09, -.75), (.012, .20, 7.7), .002); box('steel', (x-.035*(1 if x > 0 else -1), .006, -.75), (.08, .012, 7.7), .003); box('steel', (x-.035*(1 if x > 0 else -1), -.185, -.75), (.08, .012, 7.7), .003)
    box('warn', (x-(.008 if x > 0 else -.008), .075, -.75), (.006, .13, 7.7), .002)
box('steel', (0, -.09, -4.6), (3.6, .20, .012), .002); box('warn', (0, .075, -4.59), (3.6, .13, .006), .002)
for z in (-3.4, -2.1, -.8, .5, 1.8, 2.95): box('steel', (0, -.12, z), (3.58, .14, .05), .004)
x = -1.755      # grating: bearing bars and twisted cross rods. You can see through all of it.
while x < 1.76: box('grate', (x, -.016, -.75), (.0045, .032, 7.66), 0, grain=2); x += .0335
z = -4.55
while z < 3.05: box('grate', (0, -.003, z), (3.52, .006, .0055), 0, grain=0); z += .10
for x, zs in ((-1.8, (-4.6, -3.3, -2., -.7, .6, 1.9, 2.95)), (1.8, (-4.6, -3.3, -1.45, -.4, .6, 1.9, 2.95))):
    for z in zs:
        tube('rail', [(x, -.05, z), (x, 1.08, z)], .021, 12); box('steel', (x-(.012 if x > 0 else -.012), -.02, z), (.02, .12, .09), .003)
        for d in (-.028, .028): bolt('rawsteel', (x-(.024 if x > 0 else -.024), .0, z+d), .009, 'x')
    for y in (.56, 1.09): tube('rail', [(x, y, -4.6), (x, y, 3.05)], .021 if y > 1 else .016, 12)
for x in (-.6, .6): tube('rail', [(x, -.05, -4.6), (x, 1.08, -4.6)], .021, 12)
for y in (.56, 1.09): tube('rail', [(-1.8, y, -4.6), (1.8, y, -4.6)], .021 if y > 1 else .016, 12)
for x in (-1.6, 1.6): tube('steel', [(x, -.2, -3.2), (x, -3.2, 3.15)], .055, 10); box('steel', (x, -3.2, 3.14), (.34, .34, .05), .01)
part('Plate'); box('tread', (1.18, .006, -2.75), (1.1, .008, 1.5), .002)       # a worn plate where he has stood
# lamp over the work
part('WorkLamp', (1.62, 0, -3.62)); tube('steel', [(0, 0, 0), (0, 2.55, 0), (-.06, 2.68, .05), (-.26, 2.70, .18)], .018, 10); box('steel', (0, .012, 0), (.12, .02, .12), .004); lathe('enamel', [(.02, .06), (.035, .05), (.05, .0), (.145, -.075), (.15, -.085), (.142, -.083), (.045, -.01), (0, -.01)], (-.32, 2.68, .22), 28, (.12, 0, .1)); lathe('bulb', [(0, -.11), (.02, -.102), (.032, -.075), (.03, -.05), (.014, -.02), (.014, 0)], (-.32, 2.68, .22), 20, (.12, 0, .1))
# ------------------------------------------------------------------ winch, drum along z, frame on the right rail
W = (1.42, -1.95)
part('Winch', (W[0], 0, W[1]))
for z in (-.27, .27):
    for s in (-1, 1): tube('green', [(s*.20, .02, z), (s*.045, .80, z)], .020, 10)
    box('green', (0, .78, z), (.15, .17, .035), .012); box('green', (0, .03, z), (.50, .05, .05), .006); lathe('rawsteel', [(0, 0), (.036, 0), (.036, .05), (.022, .055), (0, .055)], (0, .78, z+(.018 if z > 0 else -.073)), 20, (math.pi/2, 0, 0))
    for s in (-1, 1): bolt('rawsteel', (s*.18, .055, z), .012)
for y, x in ((.30, .13), (.30, -.13)): tube('green', [(x, y, -.27), (x, y, .27)], .014, 8)
box('green', (.03, .30, .05), (.20, .22, .30), .022, seg=3)                       # motor and gear case
for i in range(7): box('green', (.03, .30, -.06+i*.036), (.225, .20, .008), .003)
lathe('green', [(0, 0), (.115, 0), (.12, .01), (.12, .05), (.10, .07), (0, .07)], (0, .78, .30), 28, (math.pi/2, 0, 0))
for i in range(7): bolt('rawsteel', (.10*math.cos(i*math.tau/7), .78+.10*math.sin(i*math.tau/7), .355), .008, 'z')
# the instruments: a counter and a tension dial that never lie, on the end he stands at, tilted up at him
HN = Vector((0, math.sin(.5), -math.cos(.5))); HU = Vector((0, math.cos(.5), math.sin(.5))); H = Vector((0, 1.13, -.25))
def face(x, y, d): return tuple(H+Vector((x, 0, 0))+HU*y+HN*d)
box('green', tuple(H), (.36, .18, .10), .018, (.5, 0, 0), seg=3); box('green', (0, .97, -.25), (.10, .18, .05), .006)
box('brass', face(.085, .0, .050), (.146, .070, .006), .003, (.5, 0, 0)); box('dark', face(.085, .0, .0515), (.134, .058, .007), .002, (.5, 0, 0))
DR = (-(math.pi/2-.5), 0, 0); lathe('brass', [(0, 0), (.073, 0), (.075, .004), (.075, .014), (.067, .018), (.065, .009), (0, .009)], face(-.085, 0, .049), 36, DR); lathe('paper', [(0, .0095), (.064, .0095)], face(-.085, 0, .049), 36, DR)
for i in range(9): a = -1.1+i*.275; q = face(-.085-.052*math.sin(a), .052*math.cos(a), .0590); box('dark', q, (.0022, .010 if i % 2 else .015, .0008), 0, (.5, 0, 0))
box('dark', (-.26, .70, -.33), (.075, .17, .055), .012, seg=3); box('green', (-.17, .66, -.28), (.16, .03, .03), .004)      # motor switch
tube('dark', [(-.26, .62, -.33), (-.25, .42, -.33), (-.14, .33, -.22), (.0, .31, -.10)], .008, 8)
part('Up', (W[0]-.26, .740, W[1]-.358)); lathe('greenbtn', [(0, 0), (.017, 0), (.017, .008), (.014, .012), (0, .013)], (0, 0, 0), 20, (-math.pi/2, 0, 0))
part('Down', (W[0]-.26, .675, W[1]-.358)); lathe('red', [(0, 0), (.017, 0), (.017, .006), (.014, .009), (0, .010)], (0, 0, 0), 20, (-math.pi/2, 0, 0))
part('Drum', (W[0], .78, W[1])); lathe('rawsteel', [(0, -.235), (.145, -.235), (.145, -.225), (.082, -.222), (.082, .222), (.145, .225), (.145, .235), (0, .235)], (0, 0, 0), 36, (math.pi/2, 0, 0))
for i in range(52): ring('line', (0, 0, -.208+i*.0082), .100+.004*(i % 2), .0046, 'z', 22, 5)
for i in range(6): a = i*math.tau/6; bolt('rawsteel', (.115*math.cos(a), .115*math.sin(a), -.236), .009, 'z')
part('Crank', (W[0], .78, W[1]-.30)); box('rawsteel', (0, .10, 0), (.034, .25, .014), .005); lathe('rawsteel', [(0, -.015), (.028, -.015), (.028, .02), (0, .02)], (0, 0, 0), 20, (math.pi/2, 0, 0)); lathe('rawwood', [(0, 0), (.013, 0), (.0175, .02), (.0185, .06), (.016, .10), (.012, .112), (0, .113)], (0, .205, -.005), 20, (-math.pi/2, 0, 0))
part('Brake', (W[0]-.11, .60, W[1]-.33)); box('rawsteel', (0, .15, 0), (.030, .34, .012), .005); lathe('rawsteel', [(0, -.012), (.03, -.012), (.03, .012), (0, .012)], (0, 0, 0), 20, (math.pi/2, 0, 0)); lathe('rubber', [(0, 0), (.014, .0), (.0175, .01), (.017, .10), (.019, .115), (.012, .125), (0, .127)], (0, .30, 0), 20)
part('Needle', (0, 0, 0)); box('red', (0, .026, 0), (.0035, .062, .0015), 0); lathe('brass', [(0, -.002), (.006, -.002), (.006, .003), (0, .004)], (0, 0, 0), 14, (math.pi/2, 0, 0))
part('Davit', (W[0], 0, W[1]))
tube('green', [(.32, .05, .06), (.32, 1.50, .06), (.36, 1.80, -.02), (.50, 1.97, -.20), (.80, 2.03, -.49)], .030, 12); tube('green', [(.32, 1.15, .06), (.62, 1.94, -.33)], .016, 8); box('green', (.32, .03, .06), (.14, .03, .16), .005)
for d in (-.022, .022): box('green', (.865, 1.985, -.55+d), (.16, .13, .008), .004)
part('Sheave', (W[0]+.93-.095, 1.965, W[1]-.55)); lathe('rawsteel', [(0, -.014), (.095, -.014), (.095, -.010), (.078, -.003), (.078, .003), (.095, .010), (.095, .014), (0, .014)], (0, 0, 0), 30, (math.pi/2, 0, 0))
for i in range(5): a = i*math.tau/5; box('dark', (.045*math.cos(a), .045*math.sin(a), .0146), (.026, .026, .001), 0)
# ------------------------------------------------------------------ the weight: lead with a lamp in it. Origin at the eye on top
part('Weight')
ring('rawsteel', (0, -.045, 0), .032, .0065, 'x', 20, 8); tube('rawsteel', [(-.085, -.17, 0), (-.085, -.11, 0), (-.05, -.085, 0), (.05, -.085, 0), (.085, -.11, 0), (.085, -.17, 0)], .0075, 10)
lathe('lead', [(0, -.16), (.088, -.16), (.098, -.168), (.102, -.19), (.100, -.285), (.094, -.30), (.04, -.302), (0, -.302)], (0, 0, 0), 32)
lathe('brass', [(0, -.302), (.050, -.302), (.052, -.318), (0, -.318)], (0, 0, 0), 24); lathe('brass', [(0, -.455), (.050, -.455), (.056, -.462), (.056, -.474), (.05, -.480), (0, -.480)], (0, 0, 0), 24)
for i in range(6): a = i*math.tau/6; tube('rawsteel', [(.045*math.cos(a), -.315, .045*math.sin(a)), (.066*math.cos(a), -.35, .066*math.sin(a)), (.066*math.cos(a), -.42, .066*math.sin(a)), (.047*math.cos(a), -.458, .047*math.sin(a))], .0034, 6)
ring('rawsteel', (0, -.385, 0), .067, .003, 'y', 24, 6)
part('WeightGlass'); lathe('glow', [(0, -.452), (.030, -.450), (.038, -.43), (.038, -.345), (.030, -.322), (0, -.320)], (0, 0, 0), 24)
# ------------------------------------------------------------------ bolts on the rail
part('Tin', (1.70, 1.09, -3.42)); lathe('tin', [(0, -.09), (.055, -.09), (.057, -.086), (.057, .012), (.054, .012), (.053, -.080), (0, -.080)], (0, 0, 0), 28); tube('rawsteel', [(.03, .0, -.04), (.10, .02, -.03), (.125, -.02, 0), (.10, .02, .03), (.03, 0, .04)], .003, 6)
def abolt(c, rot):
    M = Euler(rot).to_matrix()
    lathe('rust', [(0, 0), (.0125, 0), (.0125, .010), (.0105, .0115), (0, .0115)], c, 6, rot); lathe('rust', [(0, 0), (.0065, 0), (.0065, .052), (.005, .055), (0, .055)], tuple(Vector(c)+M @ Vector((0, .0115, 0))), 12, rot)
for i in range(17): a = R(0, 6.3); r = R(0, .03); abolt((r*math.cos(a), -.070+.006*i*.7, r*math.sin(a)), (R(.9, 2.2), R(0, 6.3), R(-.6, .6)))
part('Bolt'); abolt((0, -.025, 0), (0, 0, 0))
# ------------------------------------------------------------------ the log stand, at the far rail. He writes facing -z
part('Log', (.55, 0, -4.30))
tube('steel', [(0, .02, -.03), (0, .98, -.03)], .018, 10); box('steel', (0, .012, -.03), (.22, .02, .22), .004); box('rawwood', (0, 1.03, 0), (.44, .020, .34), .004, (.42, 0, 0), grain=0); box('rawwood', (0, .972, .155), (.44, .028, .016), .003, (.42, 0, 0), grain=0); box('tin', (0, 1.107, -.137), (.10, .012, .035), .003, (.42, 0, 0))
tube('steel', [(-.19, 1.10, -.15), (-.19, 1.36, -.20), (-.15, 1.44, -.14), (-.12, 1.44, -.08)], .006, 8); lathe('green', [(.010, .03), (.022, .024), (.055, -.018), (.058, -.022), (.053, -.02), (.02, .012), (0, .012)], (-.10, 1.43, -.05), 24, (.35, 0, -.35)); lathe('bulb', [(0, -.022), (.014, -.016), (.017, 0), (.010, .014)], (-.10, 1.43, -.05), 16, (.35, 0, -.35))
part('Paper', (.55, 1.0415, -4.296)); box('paper', (0, 0, 0), (.23, .0012, .30), 0, (.42, 0, 0))
part('Pencil', (0, 0, 0)); lathe('pencil', [(0, 0), (.0012, .004), (.0036, .020)], (0, 0, 0), 7); lathe('yellow', [(.0036, .020), (.0037, .150)], (0, 0, 0), 7); lathe('brass', [(.0038, .150), (.0038, .160)], (0, 0, 0), 12); lathe('eraser', [(.0036, .160), (.0036, .170), (0, .172)], (0, 0, 0), 12)
# ------------------------------------------------------------------ the door he came through
part('Doorway', (-.55, 0, 3.1)); box('steel', (-.50, 1.06, 0), (.10, 2.2, .20), .01); box('steel', (.50, 1.06, 0), (.10, 2.2, .20), .01); box('steel', (0, 2.14, 0), (1.10, .10, .20), .01); box('door', (0, 1.04, .03), (.90, 2.06, .05), .006)
for y in (.35, 1.04, 1.75): box('door', (0, y, -.002), (.84, .05, .02), .006)
for y in (.35, 1.75): tube('steel', [(-.445, y-.07, -.01), (-.445, y+.07, -.01)], .016, 12)
tube('rawsteel', [(.34, 1.04, -.01), (.34, 1.04, -.06), (.22, 1.02, -.065)], .011, 10); lathe('steel', [(0, 0), (.07, 0), (.075, .02), (.06, .075), (0, .085)], (0, 2.42, .08), 24, (-math.pi/2, 0, 0)); lathe('redlamp', [(0, .05), (.045, .055), (.05, .10), (.03, .14), (0, .15)], (0, 2.42, .08), 20, (-math.pi/2, 0, 0))
box('steel', (.80, 2.22, -.02), (.05, .05, .16), .004); lathe('enamel', [(0, 0), (.045, 0), (.05, .10), (.075, .17), (.135, .24), (.130, .24), (.06, .16), (.02, .10), (0, .10)], (.80, 2.22, -.08), 26, (-math.pi/2, 0, 0))      # the horn they shout through
# ------------------------------------------------------------------ shaft lining. One panel is 6.32 x 8 m, its face at z=0 looking along +z
def lining(name, more=None, beam=False):
    part(name)
    box('concrete', (0, 4, -.25), (6.34, 7.94, .50), .03, grain=0, seg=1)
    if beam: box('concrete', (0, 0, -.16), (6.40, .42, .86), .05, grain=0, seg=1)      # a ring beam, only on some rings
    for x in (-3.16,): box('concrete', (x, 4, .05), (.42, 8, .28), .05, grain=1, seg=1)
    if more: more()
def ladder():
    for x in (-.23, .23): box('iron', (x, 4, .34), (.05, 8, .012), 0)
    for i in range(27): tube('iron', [(-.23, .15+i*.30, .34), (.23, .15+i*.30, .34)], .011, 5)
    for y in (1.2, 3.2, 5.2, 7.2):
        for x in (-.23, .23): box('iron', (x, y, .17), (.04, .04, .34), 0)
        tube('iron', [(.36*math.cos(a), y+.5, .40+.38*math.sin(a)) for a in [i*math.pi/6 for i in range(7)]], .012, 5)
def mouth():
    box('void', (.3, 1.75, .006), (1.7, 2.5, .01), 0)
    for x in (-.65, 1.25): box('concrete', (x, 1.75, .06), (.26, 2.9, .2), .03, grain=1, seg=1)
    box('concrete', (.3, 3.12, .06), (2.16, .26, .2), .03, grain=0, seg=1); box('iron', (.3, .40, .55), (2.2, .05, 1.1), 0); tube('iron', [(-.8, 1.45, 1.08), (1.4, 1.45, 1.08)], .022, 6)
    for x in (-.8, .3, 1.4): tube('iron', [(x, .4, 1.08), (x, 1.45, 1.08)], .02, 6)
def pipes():
    for x, r in ((-1.2, .14), (-.82, .09), (-.6, .05), (1.6, .20)):
        lathe('iron', [(r, 0), (r, 8)], (x, 0, .12+r), 14)
        for y in (1.0, 5.0): lathe('iron', [(r*1.35, y), (r*1.35, y+.07)], (x, 0, .12+r), 14)
    for y in (2.4, 6.4): box('iron', (.2, y, .12), (4.2, .07, .12), 0)
def repairs():      # patch plates, anchor heads, a row of old brackets
    box('iron', (.9, 5.1, .05), (1.9, 1.4, .05), .01); box('iron', (-1.7, 2.2, .05), (1.1, 2.3, .05), .01)
    for x in (.1, 1.7):
        for y in (4.6, 5.6): bolt('iron', (x, y, .07), .06, 'z', .05)
    for y in (1.2, 4.1, 6.9): box('iron', (2.3, y, .22), (.12, .12, .5), .01); box('iron', (2.3, y+.1, .40), (.5, .05, .12), 0)
def conduit():      # thin runs that change their mind
    tube('iron', [(-2.2, 0, .12), (-2.2, 3.1, .12), (-.4, 4.3, .12), (-.4, 8, .12)], .055, 8); tube('iron', [(-2.0, 0, .12), (-2.0, 3.0, .12), (-.2, 4.2, .12), (-.2, 8, .12)], .035, 8)
    box('iron', (-1.3, 3.55, .16), (.7, .9, .30), .02); box('iron', (1.6, 4.4, .14), (.9, 1.5, .26), .02)
lining('WallA', None, True); lining('WallB', ladder); lining('WallC', mouth); lining('WallD', pipes); lining('WallE'); lining('WallF', repairs); lining('WallG', conduit)
part('Mast')      # 8 m of a lift mast: four legs and their lacing
for a in (-.62, .62):
    for b in (-.62, .62): box('iron', (a, 4, b), (.11, 8, .11), 0)
for i in range(6):
    y = i*8/6; h = 8/6
    for s in (-.62, .62):
        tube('iron', [(-.62, y, s), (.62, y+h, s)], .03, 5); tube('iron', [(s, y+h, -.62), (s, y, .62)], .03, 5); box('iron', (0, y, s), (1.24, .07, .07), 0); box('iron', (s, y, 0), (.07, .07, 1.24), 0)
box('iron', (.80, 4, 0), (.05, 8, .16), 0)
part('Cage')      # the lift, where it stopped
for a in (-1., 1.):
    for b in (-.8, .8): box('iron', (a, 1.2, b), (.08, 2.4, .08), 0)
for y in (0, 2.4): box('iron', (0, y, 0), (2.1, .08, 1.7), 0)
for i in range(14): box('iron', (-1.+i*2/13, 1.2, .8), (.02, 2.3, .02), 0); box('iron', (-1.+i*2/13, 1.2, -.8), (.02, 2.3, .02), 0)
box('sheet', (.2, .75, -.2), (.9, 1.4, .7), .03); box('tubelight', (0, 2.28, 0), (.5, .05, .12), 0)
part('Bridge')      # 14.6 m of footbridge
for z in (-.75, .75):
    for y in (-.55, .55): box('iron', (0, y, z), (14.6, .11, .09), 0)
    tube('iron', [(-7.3, 1.15, z), (7.3, 1.15, z)], .028, 6)
    for i in range(11):
        x = -7.3+i*1.46; box('iron', (x, .28, z), (.07, 1.75, .07), 0)
        if i < 10: tube('iron', [(x, -.55 if i % 2 else .55, z), (x+1.46, .55 if i % 2 else -.55, z)], .028, 5)
for i in range(49): box('iron', (-7.2+i*.3, .02, 0), (.10, .04, 1.45), 0)
tube('iron', [(-7.3, -.35, .5), (7.3, -.35, .5)], .12, 8)
part('Stage')      # a landing on the wall, with what somebody left on it
box('iron', (0, 0, 1.35), (4.6, .07, 2.7), 0); box('iron', (0, -.14, 2.68), (4.7, .26, .07), 0)
for y in (.55, 1.1):
    tube('iron', [(-2.3, y, .1), (-2.3, y, 2.68), (2.3, y, 2.68), (2.3, y, .1)], .024, 6)
for x in (-2.3, -1.15, 0, 1.15, 2.3): tube('iron', [(x, 0, 2.68), (x, 1.1, 2.68)], .022, 6)
for x in (-1.9, 1.9): tube('iron', [(x, -.05, 2.5), (x, -2.4, .05)], .06, 8)
box('void', (-.6, 1.12, .012), (1.0, 2.1, .01), 0); box('iron', (-.6, 2.24, .06), (1.24, .12, .14), 0)
for x in (-1.16, -.04): box('iron', (x, 1.12, .06), (.12, 2.24, .14), 0)
box('sheet', (1.25, .62, .42), (1.1, 1.2, .62), .03); box('iron', (1.25, 1.32, .30), (.8, .2, .3), .02); lathe('sheet', [(0, 0), (.29, 0), (.30, .3), (.29, .6), (.30, .88), (0, .88)], (-1.7, .04, 1.1), 18)
box('tubelight', (.5, 2.75, .30), (1.3, .05, .07), 0); box('iron', (.5, 2.81, .22), (1.4, .06, .34), 0)
part('Duct')      # 8 m of ventilation duct, on stays
lathe('sheet', [(.78, 0), (.78, 8)], (0, 0, 1.15), 22)
for y in (0, 2.67, 5.33): lathe('iron', [(.80, y), (.87, y), (.87, y+.09), (.80, y+.09)], (0, 0, 1.15), 22); box('iron', (0, y+.04, .25), (.12, .12, .55), 0)
part('Elbow')      # and how it ends: torn off
lathe('sheet', [(.78, 1.2), (.78, 8)], (0, 0, 1.15), 22); lathe('sheet', [(.80, 1.2), (.92, .5), (.80, .1)], (.10, 0, 1.2), 22, (.16, 0, .12))
part('Swag')      # cables nobody took down: 15 m, hanging
for k in range(5):
    tube('iron', [(-7.5+i*15/22, -(2.0+k*.28)*(1-((i-11)/11)**2), .05*math.sin(i*.9+k*2)+k*.06) for i in range(23)], .028+.008*(k % 3), 6)
part('Walk')      # a walkway all the way round, once every few rings
box('iron', (0, 0, .62), (6.5, .05, 1.2), 0, grain=0); box('iron', (0, -.10, 1.2), (6.6, .2, .05), 0, grain=0)
for y in (.55, 1.08): tube('iron', [(-3.3, y, 1.2), (3.3, y, 1.2)], .022, 6)
for x in (-2.2, 0, 2.2): tube('iron', [(x, 0, 1.2), (x, 1.08, 1.2)], .02, 6)
for x in (-2.2, 2.2): tube('iron', [(x, -.05, 1.1), (x, -1.1, .05)], .03, 6)
part('PitLamp'); box('iron', (0, .16, .16), (.10, .10, .32), .01); lathe('iron', [(.03, .12), (.06, .10), (.17, 0), (.18, -.02), (.05, .04), (0, .04)], (0, .06, .42), 16)
part('PitBulb'); lathe('pitglow', [(0, -.10), (.05, -.08), (.07, -.02), (.05, .04), (0, .05)], (0, .06, .42), 12)
# ------------------------------------------------------------------ out
tail = open(P+'/tools/build_dressing.py', encoding='utf8').read().split("# ------------------------------------------------------------------ out\n")[1]
import os; os.makedirs(P+'/game/assets/shaft', exist_ok=True)
exec(tail.replace('dressing/dressing.glb', 'shaft/shaft.glb').replace('DRESSING', 'SHAFT'))
