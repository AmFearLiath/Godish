"""Blender 4.2 background build. Coordinates below are right, up, towards camera."""
from pathlib import Path
import bpy
import random
from math import sin, cos, pi, tau
from mathutils import Vector

root = Path(__file__).resolve().parents[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
rng = random.Random(31)
ink, cream, gold, clay, mint = "232040", "fff2ca", "ffbd39", "ac5040", "57eec5"
verts, faces, colors = [], [], []

def paint(c, light):
    return [min(1, (int(c[i:i+2],16)/255)**2.2 * light) for i in (0,2,4)] + [1]

def finish(name):
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(verts,[],faces)
    mesh.update()
    attr=mesh.color_attributes.new(name="Color", type="FLOAT_COLOR",domain="POINT")
    for d,c in zip(attr.data,colors):
        d.color=c
    for p in mesh.polygons:
        p.use_smooth=True
    obj=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    verts.clear()
    faces.clear()
    colors.clear()

def lathe(rows,c,n=18,wave=0,tilt=0,axis=None):
    """Variable cross section with scalloped lips, curvature and vertical pigment gradient."""
    start=len(verts)
    for j,(x,y,z,rx,rz) in enumerate(rows):
        for i in range(n):
            a=tau*i/n
            k=1+wave*cos(5*a+j*.24)
            u,v=k*rx*cos(a),k*rz*sin(a)
            if axis:
                pt=axis[0]+axis[1]@Vector((u,y,v))
                X,Y,Z=pt
            else:
                X,Y,Z=x+u*cos(tilt)-y*sin(tilt),y*cos(tilt)+u*sin(tilt),z+v
            verts.append((X,-Z,Y))
            colors.append(paint(c,.68+.46*j/(len(rows)-1)+.035*cos(3*a)))
            if j:
                t=start+j*n+i
                q=start+j*n+(i+1)%n
                faces.append((t-n,t,q,q-n))
    faces.append(tuple(range(start,start+n)))
    faces.append(tuple(reversed(range(len(verts)-n,len(verts)))))

def egg(x,y,z,w,h,d,c,lean=0,pear=0,n=14,wave=0):
    rows=[]
    bands=22 if n>=24 else 10
    for j in range(bands):
        a=-1.55+3.1*j/(bands-1)
        r=cos(a)*(1-pear*sin(a))
        rows.append((x,y+h*sin(a),z,w*r,d*r))
    if lean:
        rows=[(x+y*sin(lean)/cos(lean),Y+y*(1/cos(lean)-1),z,W,D) for X,Y,z,W,D in rows]
    lathe(rows,c,n,wave,lean)

def stem(a,b,r,c,tip=None,n=9):
    v=Vector(b)-Vector(a)
    tip=r if tip is None else tip
    lathe([(0,t*v.length,0,s,s) for t,s in [(0,r*.78),(.08,r),(.91,tip),(1,tip*.75)]],
          c,n,axis=(Vector(a),Vector((0,1,0)).rotation_difference(v)))

def hoop(x,y,z,r,thick,c,vertical=False,n=32):
    def at(a):
        return (x+r*cos(a),y+(r*sin(a) if vertical else 0),z+(0 if vertical else r*sin(a)))
    for i in range(n):
        stem(at(tau*i/n),at(tau*(i+1)/n),thick,c,n=6)

for j,c in enumerate(["ff714d","57d6bb","f7b338","ac82ee","54a9eb","fb87a4"]):
    egg(0,.68,0,.57,.65,.49,c,pear=.19,n=28)
    egg(0,.79,.23,.55,.49,.36,cream,n=36)
    egg(0,.83,.33,.495,.392,.31,ink,n=36)
    for s in [-1,1]:
        egg(s*.48,1.14,0,.133,.28,.126,c,-s*.55)
        egg(s*.34,.735,.556,.071,.036,.03,"ef8068")
        egg(s*.155,.9,.625,.086,.14,.045,"fffaf0",n=18)
        egg(s*.155,.94,.658,.046,.078,.024,"382747")
        egg(s*.155-.012,.979,.68,.018,.021,.009,"ffffff",n=8)
        egg(s*.164,.42,.49,.15,.062,.047,gold,s*.41)
    egg(0,.74,.64,.082,.054,.072,gold)
    egg(0,.4,.54,.066,.081,.05,clay)
    for i in range(j%3+1):
        a=(i-(j%3)/2)*.75+.22
        egg(.18*sin(a),1.375,0,.092,.259,.07,mint if j%2==0 else gold,-a,.39)
    finish("pip"+str(j))
egg(0,-.13,0,.115,.22,.115,cream,pear=.1)
finish("mitt")
egg(0,0,.04,.143,.098,.19,clay)
finish("boot")
for c,name in [("ff493a","fruit"),("9250ed","plum")]:
    egg(0,.34,0,.39,.362,.38,c,pear=-.15,n=22,wave=.05)
    stem((0,.63,0),(.07,.88,0),.044,clay)
    egg(-.12,.8,0,.2,.08,.107,"8cdb46",-.48)
    egg(.135,.52,.309,.052,.086,.029,cream,-.5)
    finish(name)
for i in [-1,0,1]:
    a=(i*.213,.17+(.27 if i==0 else 0),-.43)
    stem(a,(a[0],a[1],.43),.164,"924438")
    stem((a[0],a[1],.41),(a[0],a[1],.44),.13,"ffd083")
    stem((a[0],a[1],.44),(a[0],a[1],.45),.072,"d98747")
finish("wood")
for k,cols in enumerate([["087772","12ae80","64d755","b4e754"],["aa365b","ee5148","ff8640","ffce53"],["184c69","126b7c","119d98","53d8ac"]]):
    lathe([(0,-.45,0,.45,.42),(.04,.25,0,.34,.36),(-.13,1.2,0,.23,.21),(.25,2.4,0,.13,.13)],"7f4334",14,.18)
    for i in range(5):
        a=i*tau/5
        stem((0,.4,0),(.73*cos(a),-.08,.73*sin(a)),.18,clay,.05)
        stem((0,.92,0),(.96*cos(a),1.95,.96*sin(a)),.15,clay,.061)
    for j,(r,h,w) in enumerate([(.82,2,.81),(.61,2.6,.79),(.34,3.13,.62),(.12,3.53,.39)]):
        for i in range(6-j):
            a=i*tau/(6-j)+j*2
            egg(r*cos(a)+j*.086,h+rng.uniform(-.13,.13),r*sin(a),w,w*(1.55 if k==2 else .91),w,cols[j],-.21,.19,12,.06)
    for i in range(18):
        a=i*2.4
        egg(1.38*cos(a),2.29+.17*sin(a*7),1.38*sin(a),.106,.16,.108,gold if k!=1 else cream,.24,n=8)
    finish("tree"+str(k))
for i in range(7):
    a=tau*i/7
    egg(.21*cos(a),.22,.21*sin(a),.087,.34,.106,"70bf36" if i%2 else "369659",-cos(a)*.89,.44,7)
finish("tuft")
for k,c in enumerate([cream,"ff8077",gold]):
    for i in range(5):
        a=i*tau/5
        egg(.105*cos(a),.37,.105*sin(a),.092,.056,.091,c,n=7)
    stem((0,-.1,0),(0,.39,0),.026,"549333",n=5)
    egg(0,.41,0,.078,.071,.078,gold,n=7)
    finish("bloom"+str(k))
for i in range(4):
    egg(.31*cos(i*2),.04,.3*sin(i*2),.47,.31+i*.132,.44,["68678d","a599a1","797995","888ba0"][i],.2,.17,9,.085)
finish("stone")

for kind,color in [("hut","df4941"),("mill","058d94")]:
    egg(0,.65,0,1.28,1.27,1.14,"ffe6a3",pear=.14,n=30)
    for i in range(14):
        a=tau*i/14
        egg(1.19*cos(a),.11,1.07*sin(a),.32,.236,.3,clay,n=9)
    for j in range(3):
        w=1.6-.323*j
        y=1.31+.416*j
        lathe([(j*.09,y-.12,0,w*.7,w*.69),(j*.09,y,0,w,w),(.12*j,y+.17,0,w*.98,w*.98),(.17*j,y+.66,0,w*.53,w*.53),(.47,y+.98,0,.14,.14)],color,42,.055)
        for i in range(15):
            a=tau*i/15
            egg(j*.09+.922*w*cos(a),y+.061,.922*w*sin(a),w*.213,.16,w*.213,color,n=10)
    egg(.49,3.11,0,.22,.31,.23,gold,-.43)
    for s in [-1,1]:
        egg(.86*s,.811,.789,.313,.32,.231,"90423b")
        egg(.86*s,.811,.85,.251,.26,.23,gold)
        stem((.86*s,.57,1.08),(.86*s,1.06,1.08),.035,clay)
        stem((.63*s,.8,1.08),(1.09*s,.8,1.08),.038,clay)
    for w,z,c in [(.5,1.075,"89394a"),(.392,1.135,"403046")]:
        egg(0,.35,z,w,.73,.19,c,n=20)
    egg(.21,.43,1.297,.071,.064,.08,gold)
    if kind=="mill":
        for i in range(4):
            a=tau*i/4+.48
            egg(.58*cos(a),1.98+.58*sin(a),1.63,.65,.15,.082,cream,a,.32)
        egg(0,1.98,1.68,.22,.22,.18,gold)
    finish(kind)
for kind,c,t in [("sun","ffad3d","fff1b1"),("moon","6334ae","e992fa")]:
    for j,r in enumerate([1.37,1.2,.91,.72]):
        lathe([(0,.21*j-.22,0,r,r),(0,.21*j+.13,0,r,r),(0,.21*j+.22,0,r*.93,r*.93)],c if j%2 else ink,14)
    for i in range(9):
        a=tau*i/9
        egg(.82*cos(a),1.19,.82*sin(a),.237,.81 if kind=="moon" else .48,.22,c,-cos(a)*(.17 if kind=="moon" else .89),.56)
    hoop(0,2.1,0,.81,.083,t,True)
    egg(0,2.1,0,.464,.42,.43,t)
    egg(0,2.1,.38,.177,.276,.1,ink)
    egg(.055,2.2,.482,.065,.076,.044,cream)
    finish(kind)
hoop(0,0,0,1,.021,cream,n=48)
finish("orbit")
egg(0,0,0,.225,.33,.214,cream,pear=-.33)
egg(0,.06,.162,.135,.153,.083,ink)
egg(.019,.084,.234,.046,.061,.041,cream)
hoop(0,.43,0,.25,.034,gold)
for s in [-1,1]:
    for j in range(3):
        egg(s*(.29+j*.055),.02+j*.096,0,.166,.057,.086,cream,s*(.36+j*.29))
finish("eye")
# Postal snail. A wax seal spiral on either side of the shell.
egg(0,.29,0,.53,.307,1.21,mint,n=23)
egg(0,.65,.79,.53,.57,.53,"89e4a4",pear=.14,n=22)
egg(0,.54,1.279,.13,.064,.043,ink)
egg(0,.86,-.18,.66,.79,.79,"ed6465",n=28)
for s in [-1,1]:
    stem((s*.19,.92,.82),(s*.46,1.46,1.),.098,mint,.06)
    egg(s*.46,1.46,1.,.239,.248,.239,cream,n=19)
    egg(s*.46,1.49,1.2,.119,.149,.061,ink)
    egg(s*.49,1.55,1.254,.034,.04,.021,cream)
    egg(s*.282,.707,1.213,.085,.044,.036,"ff8673")
    points=[]
    for i in range(53):
        r=.06+i*.011
        a=i*.22
        points.append((s*.66*(1-(r/.8)**2)**.5,.86+r*sin(a),-.18+r*cos(a)))
    for a,b in zip(points,points[1:]):
        stem(a,b,.052,gold,n=6)
finish("post")
bpy.ops.export_scene.gltf(filepath=str(root/"game/assets/kiln.glb"),export_format='GLB',export_vertex_color='ACTIVE',export_materials='NONE')
