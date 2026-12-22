"""Additional Blender props for Dad's 3 AM break."""
from pathlib import Path
exec(Path("tools/build_night.py").read_text().split("for name,dims in")[0])
clear()
cloth=mat('faded flannel',(.041,.053,.069))
seam=mat('rib',(.022,.033,.043))
skin=mat('skin',(.37,.201,.136))
nail=mat('nail',(.46,.292,.215))
# Local Y runs from elbow through wrist. Right forearm, mirrored at runtime.
tube((0,-.06,0),(0,.26,0),.077,.043,cloth,48,.009)
for i in range(7):
    oval((0,.20+i*.009,0),(.109-i*.002,.018,.107-i*.002),seam)
for i in range(5):
    oval((0,.02+.036*i,0),(.158-.011*i,.051,.155-.011*i),cloth).rotation_euler.y=.1*i
oval((0,.282,0),(.081,.095,.067),skin)
oval((0,.329,0),(.108,.126,.059),skin)
for i,h in enumerate([.078,.087,.081,.061]):
    x=(i-1.5)*.023
    a=(x,.36,0);mid=(x*1.14,.36+h*.56,-.005);tip=(x*1.21,.36+h,-.024)
    tube(a,mid,.013,.011,skin,24,.004)
    tube(mid,tip,.011,.009,skin,24,.004)
    oval(mid,(.022,.023,.022),skin)
    oval(tip,(.019,.022,.021),skin)
    oval((tip[0],tip[1]-.003,tip[2]+.009),(.012,.016,.004),nail)
oval((-.038,.316,-.011),(.049,.076,.048),skin)
tube((-.036,.302,-.009),(-.073,.364,-.032),.022,.012,skin,32,.008)
oval((-.073,.364,-.032),(.025,.03,.025),skin)
save('stretch')
clear()
fabric=mat('upholstery',(.039,.028,.024))
steel=mat('brushed steel',(.16,.15,.142),.81,.33)
black=mat('frame',(.015,.016,.018))
box((0,.49,0),(.59,.114,.56),fabric,.053)
box((0,.85,-.25),(.54,.72,.115),fabric,.055).rotation_euler.x=.12
tube((0,.095,0),(0,.45,0),.039,.034,steel)
for i in range(5):
    a=i*math.tau/5;x=.304*math.cos(a);z=.304*math.sin(a)
    tube((0,.14,0),(x,.072,z),.033,.023,steel)
    oval((x,.04,z),(.085,.084,.065),black)
for side in [-1,1]:
    tube((.27*side,.46,0),(.312*side,.687,0),.017,.018,steel)
    box((.312*side,.699,0),(.063,.053,.315),black,.018)
save('chair')
clear()
blue=mat('enamel',(.054,.128,.158),.27,.25)
rim=mat('rim',(.37,.43,.42),.5,.17)
water=mat('water',(.046,.099,.113),.4,.08)
tube((0,0,0),(0,.119,0),.048,.054,blue,72,.003)
tube((0,.119,0),(0,.123,0),.055,.055,rim,72)
tube((0,.123,0),(0,.124,0),.051,.051,water,72,0)
cable([(.045,.099,0),(.092,.091,0),(.088,.038,0),(.045,.024,0)],.008,blue)
save('water')
