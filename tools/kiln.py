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

# Northern coast. Geometry is authored in metres, with Y up.
R = rng.uniform
V = Vector
up = V((0,1,0))
ink, leather, bronze, bone = "211e1a","55301c","c39047","d7c6a0"

def radial(a):
    return V((cos(a),0,sin(a)))

def panel(points,c,values=None):
    k=len(verts)
    for i,(x,y,z) in enumerate(points):
        verts.append((x,-z,y))
        colors.append(paint(c,values[i] if values else 1))
    faces.append(tuple(range(k,k+len(points))))

def bough(p,end,r,c):
    # Tapered cross-section rather than cylindrical twigs
    p,end=V(p),V(end)
    d=end-p
    side=d.cross(up if abs(d.normalized().y)<.98 else V((0,0,1))).normalized()*r
    norm=d.cross(side).normalized()*r
    for a,b in [(side,norm),(norm,-side),(-side,-norm),(-norm,side)]:
        panel([p+a,p+b,end+b*.24,end+a*.24],c,[.56,.64,1,1])

def blade(p,d,side,c,shade):
    mid=p+d*.48
    panel([p-side*.46,p+side*.46,mid+side,p+d,mid-side],c,[shade*.35,shade*.36,shade*.88,shade*1.38,shade])

def rock(p,w,h,d,c,lean=0):
    x,y,z=p
    n=rng.randrange(7,12)
    ring=[(a*tau/n,R(.79,1.15),R(-.15,.12)) for a in range(n)]
    prev=[]
    for level,size in [(-.38,.79),(.12,1),(.64,.89),(.86,.64),(1,.41)]:
        row=[]
        for a,k,offset in ring:
            row.append((x+w*(cos(a)*size*k+level*lean),y+h*(level+offset+R(-.045,.045)),z+d*sin(a)*size*k))
        if prev:
            for i in range(n):
                b=R(.71,1.11)
                panel([prev[i-1],row[i-1],row[i],prev[i]],c,[b*.71,b,b,b*.75])
        prev=row
    panel(prev,c)

def pine(j):
    height=[6.7,8.,5.8][j]
    bark="534236"
    cols=[["234438","32523a","566539","868050"],["1c3631","284a40","3b6151","657658"],["353821","47502d","787333","b59745"]][j]
    lathe([(sin(y)*.051,y,0,r,r) for y,r in [(-.75,.39),(.08,.27),(.51,.21),(1.2,.164),(3,.13),(5,.072),(height,.012)]],bark,12,.12)
    for i in range(7):
        a=i*2.39
        stem((0,.45,0),radial(a)*R(.52,1.03)-up*.18,R(.09,.18),bark,.02,6)
    for k in range(100):
        t=(k+.1)/100
        level=1.02+t*(height-1.11)
        a=k*2.399+R(-.21,.21)
        direction=radial(a)
        side=radial(a+pi/2)
        p=up*level+V((sin(level)*.047,0,0))
        length=(1.74*(1.-t)**.67+.1)*R(.58,1.2)
        dead=t<(.14 if j==1 else .043) or rng.random()<.05
        slope=R(-.39,-.06)+t*.42
        base=direction+up*slope
        bough(p,p+base*length,.055*(1.-t)+.012,bark)
        if dead: continue
        colour=cols[min(2,int(t*2.1+rng.random()*.92))]
        for i in range(11):
            f=.14+i*.079
            origin=p+base*(length*f)+up*(length*.12*f*f)
            s=(-1)**i
            reach=(.46+.47*(1-f))*min(length,.89)
            tip=(side*s*R(.25,.68)+direction*R(.45,.84)+up*R(-.49,.18))*reach
            leafside=(side*.72-direction*s*.37)
            shade=R(.62,1.33)*(.78+.36*f)
            blade(origin,tip,leafside*reach*.17,colour,shade)
            for q in range(5):
                needle=origin+tip*(q*.158)
                vec=tip*.62+leafside*((-1)**q*R(.13,.41)*reach)+up*R(-.17,.155)*reach
                blade(needle,vec,leafside*(reach*.06),colour if q<4 else cols[min(3,int(t*2+1.25))],shade)
    finish("tree"+str(j))

for j in range(3):
    pine(j)
for j in range(3):
    for i in range(29):
        a=i*2.4
        direction=radial(a)
        v=radial(a+R(1,2))
        p=direction*R(.012,.29)-up*.05
        height=R(.14,.41)*[.88,.75,1.46][j]
        end=up*height+direction*R(.045,.26)
        c=rng.choice([["5c662e","83813c","97994d","71733d"],["394c27","667032","707940"],["877538","b39a56","948846"]][j])
        blade(p,end,v*R(.009,.029),c,R(.83,1.28))
        if j==2 and i%7==0:
            bough(p+end,p+end*1.37,.018,"d8b374")
    finish(["tuft","bloom0","bloom1"][j])
for i in range(9):
    a=i*2.399
    e=radial(a)
    w=radial(a+pi/2)
    point=V((0,-.055,0))
    scale=R(.62,1.18)
    for k in range(11):
        t=k*.09
        nxt=scale*(e*.61*t+up*.58*sin(t*2.3))
        bough(point,nxt,.012,"827e41")
        for s in [-1,1]:
            blade(nxt,(w*s*.155+e*.09+up*(.05-.065*t))*(1.12-t),e*.033*(1.2-t),"536833",R(.68,1.21))
        point=nxt
finish("bloom2")
for i in range(6):
    rock(radial(2.4*i)*R(.09,.6),R(.28,.65),R(.25,1.13),R(.32,.68),rng.choice(["64645b","6d6c66","474c49","4b504a"]),.24)
finish("stone")

def robes(rows,c,n=48,fold=.043):
    prev=[]
    for y,rx,rz,z in rows:
        row=[]
        for i in range(n):
            a=tau*i/n
            pleat=1+fold*(cos(12*a+y*1.8)+sin(7*a-2*y))
            row.append((rx*cos(a)*pleat,y+.009*cos(a*8),z+rz*sin(a)*pleat))
        if prev:
            for i in range(n):
                v=.83+.17*cos(12*tau*i/n+y*1.8)
                panel([prev[i-1],row[i-1],row[i],prev[i]],c,[v*.83,v,v,v*.83])
        prev=row

def crown(j,s):
    if j%3==0:
        base=V((s*.128,1.83,-.016))
        for i in range(6):
            nxt=base+V((s*(.093-i*.015),.039+i*.012,-.041))
            stem(base,nxt,.039-i*.005,bone,.033-i*.005,7)
            if i in (1,3,4):
                t=nxt+V((s*.024,R(.073,.135),.058))
                stem(nxt,t,.021,bone,.013,6)
                bough(t,t+V((-s*.02,.09,.04)),.013,bone)
            base=nxt
    elif j%3==1:
        for i in range(6):
            start=V((s*.13,1.72+i*.029,0))
            blade(start,V((s*(.23-.023*i),.086+.032*i,-.135)),V((s*.027,-.022,0)),bronze,1)
    else:
        stem((s*.112,1.8,0),(s*.182,1.94,-.07),.054,bronze,.032)
        bough((s*.182,1.94,-.07),(s*.129,2.1,-.093),.033,bronze)

for j,cloth in enumerate(["853528","254d47","635332","433946","34516a","76332c"]):
    # Wool mantle, split tunic, waxed leather harness and layered fur
    robes([(.44,.325,.247,-.035),(.5,.31,.248,-.034),(.75,.24,.188,0),(.98,.17,.134,0),(1.21,.211,.157,.005),(1.4,.267,.149,0),(1.49,.125,.11,0)],cloth)
    robes([(.47,.308,.241,-.035),(.488,.305,.241,-.034)],bronze)
    robes([(.94,.21,.157,0),(1.026,.19,.158,0)],leather,32,.012)
    for h in [.946,1.018]:
        robes([(h,.211,.164,0),(h+.007,.211,.164,0)],bronze,32,.009)
    stem((-.19,1.36,.137),(.161,.98,.15),.041,leather,.04)
    for k in range(7):
        t=k/7
        egg(-.19+.35*t,1.36-.38*t,.18,.01,.01,.008,bronze,n=7)
    hoop(0,.989,.17,.046,.01,bronze,True,16)
    egg(.18,.868,.133,.079,.12,.064,leather,pear=.15)
    for i in range(29):
        a=pi*(i/28-.5)
        b=pi*((i+1)/28-.5)
        def edge(v,h):
            f=(1.49-h)/1.34
            return (.28*sin(v)*(1+f*.42),h+f*.05*cos(7*v),-.15*cos(v)-f*(.31+.041*sin(12*v)))
        panel([edge(a,1.45),edge(b,1.45),edge(b,.16),edge(a,.16)],cloth,[.59,.77,.71,.55])
    egg(0,1.408,0,.341,.137,.216,"44352c",n=23)
    for k in range(189):
        a=k*2.39
        start=V((.28*cos(a),R(1.39,1.515),.193*sin(a)))
        col=rng.choice(["4c4237","635449","9d8868","564336","b3a68d"] if j%2==0 else ["322f2c","393731","57534b","736652"])
        blade(start,V((.102*cos(a),R(-.221,-.084),.078*sin(a))),radial(a+pi/2)*R(.019,.052),col,R(.65,1.28))
    hoop(0,1.35,.245,.054,.009,bronze,True,21)
    egg(0,1.35,.245,.035,.035,.014,"26615c")
    # Hood and carved funerary mask, inlaid brow, elongated nose guard
    egg(0,1.663,-.03,.181,.235,.179,cloth,pear=.1,n=25)
    egg(0,1.654,.072,.145,.2,.109,ink,n=24)
    mask=[bone,"b0894f","796249","bba788","99958c","b77f44"][j]
    for k in range(19):
        # Embroidered edging with a notch at the front
        a=.37+k*.134
        p=V((.309*cos(a),.535,-.018+.25*sin(a)))
        bough(p,p+up*(.024+.04*(k%2)),.009,bronze)
    for s in (-1,1):
        crown(j,s)
        panel([(0,1.728,.242),(s*.14,1.753,.127),(s*.11,1.835,.093),(0,1.866,.137)],mask,[.65,.85,1.,1.])
        panel([(0,1.662,.214),(s*.136,1.682,.146),(s*.103,1.562,.16),(s*.05,1.49,.173)],mask,[.78,1,.72,.56])
        egg(s*.063,1.686,.195,.029,.006,.009,"ffcc76",s*.15,n=12)
        stem((0,1.71,.222),(s*.146,1.773,.104),.014,bronze,.019)
        for i in range(3):
            stem((s*(.039+.024*i),1.622,.211-.009*i),(s*(.046+.015*i),1.535+.017*i,.184-.005*i),.006,ink,.004,6)
        for i in range(5):
            y=1.54-i*.032
            egg(s*(.154+i*.006),y,.103,.024,.031,.023,bronze if i==3 else leather,n=8)
    panel([(-.036,1.74,.215),(0,1.756,.249),(0,1.55,.269)],bronze)
    panel([(.036,1.74,.215),(0,1.756,.249),(0,1.55,.269)],mask)
    stem((0,1.72,.219),(0,1.888,.084),.014,bronze,.026)
    finish("pip"+str(j))

# Pivot at shoulder, elbow, hip, knee
stem((0,0,0),(0,-.288,0),.089,"392f27",.068,13)
egg(0,-.051,0,.115,.126,.112,"483c35",pear=-.13)
for y in [-.11,-.245]:
    stem((0,y,0),(0,y-.029,0),.092 if y>-.2 else .076,bronze)
finish("mitt")
stem((0,.022,0),(0,-.268,0),.074,leather,.052)
for i in range(4):
    y=-.06*i
    stem((0,y,0),(0,y-.023,0),.076-i*.005,bronze if i==0 else "312822")
egg(0,-.307,.02,.055,.092,.057,"443123")
for i in range(4):
    stem(((i-1.5)*.021,-.33,.047),((i-1.5)*.019,-.408,.063),.013,leather,.011)
finish("glove")
stem((0,0,0),(0,-.405,0),.116,"342d27",.082)
finish("thigh")
stem((0,0,0),(0,-.385,0),.084,"38281d",.069,12)
egg(0,-.401,.06,.084,.067,.166,"35251d",n=16)
for y in [-.03,-.104,-.27,-.32]:
    stem((0,y,0),(0,y-.024,0),.085 if y>-.2 else .077,"856441")
egg(0,-.447,.066,.085,.027,.169,ink,n=16)
finish("boot")

for name,c in [("fruit","ad2715"),("plum","5e345a")]:
    for j in range(5):
        a=j*tau/5
        p=radial(a)*.155
        egg(p.x,.112,p.z,.125,.12,.124,c,pear=-.13,n=16,wave=.04)
        stem((p.x,.21,p.z),(p.x+.027,.275,p.z),.012,leather)
        blade(p+up*.245,radial(a)*.134+up*.042,radial(a+1.57)*.036,"657033",1.)
    egg(0,.27,0,.129,.125,.128,c,n=18)
    finish(name)
for i in range(7):
    x,y=[(-.24,.095),(0,.095),(.24,.095),(-.12,.25),(.12,.25),(0,.41),(.31,.21)][i]
    stem((x,y,-.55),(x,y,.56),.109,"513825")
    stem((x,y,.55),(x,y,.563),.087,"c89756")
    stem((x,y,.56),(x,y,.567),.053,"a37343")
for z in [-.31,.33]:
    hoop(0,.196,z,.332,.021,"96794d",True,19)
finish("wood")
hoop(0,0,0,1,.008,"dbab60",n=64)
for i in range(24):
    stem(radial(tau*i/24),radial(tau*i/24)*1.063,.008,bone)
finish("orbit")
for s in [-1,1]:
    stem((0,.39,0),(s*.18,0,0),.017,bronze)
    stem((0,-.39,0),(s*.18,0,0),.017,bronze)
    for i in range(3):
        bough((s*.16,.02-i*.036,0),(s*(.42-.058*i),.21-.1*i,0),.026,bronze)
hoop(0,0,0,.111,.013,bone,True,24)
egg(0,0,0,.038,.129,.042,"ffcf78")
finish("eye")

for j,name in enumerate(["hut","mill"]):
    plank=["70513b","75543a","64452f","876044","483122"]
    for s in (-1,1):
        for i in range(11):
            y=.079+i*.159
            stem((1.13*s,y,-1.34),(1.13*s,y,1.34),.097,rng.choice(plank),n=8)
        for z in (-1.19,1.19):
            stem((1.17*s,0,z),(1.17*s,1.83,z),.124,leather)
            stem((1.55*s,1.39,z*1.3),(0,3.55,z*1.3),.119,leather)
        for i in range(21):
            t=i/21
            for k in range(12):
                z=(k-6)*.27+.11*(i%2)
                def roof(u,v):
                    return (s*(1.59*(1-u)+.043),1.43+u*2.04+R(-.024,.024),v)
                panel([roof(t,z),roof(t+.078,z),roof(t+.078,z+.29),roof(t,z+.29)],rng.choice(["2e3435","4c4a43","514d44","51433a","373b39"]),[.69,1.,1,.69])
        for k in range(21):
            y=.08+k*.153
            w=min(1.13,(3.51-y)*.7)
            stem((-w,y,1.17*s),(w,y,1.17*s),.097,rng.choice(plank),n=8)
        for i in range(9):
            rock((s*1.19,.01,(i-4)*.33),.23,.31,.26,"5f5c52")
        for z in [-1.59,1.59]:
            stem((s*1.55,1.41,z),(-s*.27,3.9,z),.081,"412c1e")
            stem((s*1.25,1.83,z),(0,1.83,z),.085,"533823")
        stem((s*.382,-.04,1.331),(s*.382,1.61,1.331),.062,leather)
        for k in range(4):
            stem((s*(.67+.067*k),.93,1.295),(s*(.67+.067*k),1.39,1.295),.031,"ffd184")
        for y in [.87,1.17,1.41]:
            stem((s*.58,y,1.318),(s*.98,y,1.318),.032,leather)
    for i in range(7):
        x=(i-3)*.102
        stem((x,-.06,1.306),(x,1.592,1.306),.062,plank[i%3])
    for y in [.16,1.42]:
        stem((-.33,y,1.36),(.33,y,1.36),.035,ink)
    hoop(.19,.81,1.364,.067,.017,bronze,True,12)
    stem((0,3.51,-1.71),(0,3.51,1.71),.102,leather)
    for i in range(11):
        rock((-.8,i*.285,-.58),.26,.39,.255,"565352")
    if j:
        for i in range(4):
            d=V((sin(.5+i*pi/2),cos(.5+i*pi/2),0))
            b=V((d.y,-d.x,0))
            origin=V((0,2.52,1.725))
            stem(origin,origin+d*1.97,.044,leather)
            panel([origin+d*.4,origin+d*1.94,origin+d*1.94+b*.41,origin+d*.4+b*.12],"ab9264")
            for k in range(8):
                pt=origin+d*(.4+k*.21)+V((0,0,.019))
                stem(pt,pt+b*(.13+k*.041),.018,leather)
        stem((0,2.52,1.153),(0,2.52,1.873),.141,"704622")
    finish(name)
for name,c in [("sun","c09c54"),("moon","826c68")]:
    for i in range(3):
        w=1.38-i*.193
        lathe([(0,i*.21-.1,0,w,w),(0,i*.21+.129,0,w,w),(0,i*.21+.147,0,w-.048,w-.048)],"575857",11,.014)
    for s in (-1,1):
        for i in range(4):
            a=s*(.25+i*.61)
            p=radial(a-pi/2)*.92
            h=1.18+(3-i)*(.54 if name=="moon" else .28)
            lathe([(p.x,.36,p.z,.265,.231),(p.x,h,p.z,.182,.153),(p.x*1.33,h+.56,p.z,.017,.021)],"474645" if name=="moon" else "868379",7,.072)
            for k in range(4):
                stem((p.x-.115,h-.17*k,p.z+.153),(p.x+.115,h-.17*k+.086,p.z+.17),.014,c)
    for k in range(2):
        hoop(0,2.23,.48,.771+k*.08,.034,c,True,34)
    for i in range(16):
        a=tau*i/16
        bough((.8*cos(a),2.23+.8*sin(a),.48),(1.1*cos(a),2.23+1.1*sin(a),.48),.053,c)
    rock((0,.5,0),.54,.87,.49,"434747")
    lathe([(0,1.61,.426,.022,.03),(0,2.23,.426,.21,.23),(0,2.96,.426,.012,.02)],"fbc356" if name=="sun" else "947aca",6)
    finish(name)

# Courier with a layered, ridged shell and old leather saddle.
egg(0,.265,0,.48,.293,1.28,"534e36",n=24,wave=.035)
lathe([(0,.17,.69,.38,.48),(0,.42,.81,.39,.43),(0,.85,1.03,.22,.33),(0,1.,1.02,.089,.092)],"625e40",22,.068)
egg(0,.855,-.18,.66,.796,.793,"694025",n=32,wave=.034)
for s in [-1,1]:
    stem((s*.127,.89,1.07),(s*.341,1.38,1.29),.052,"51492d",.024)
    egg(s*.341,1.38,1.29,.061,.059,.058,ink)
    for k in range(2):
        prev=None
        for i in range(111):
            r=.026+i*.00668
            a=i*.131
            p=(s*.661*(1-(r/.8)**2)**.5,.855+r*sin(a),-.18+r*cos(a))
            if prev:
                stem(prev,p,.043 if k==0 else .031,"402318" if k==0 else "99754d",n=6)
            prev=p
    egg(.48*s,1.215,-.16,.183,.263,.29,leather)
    hoop(.48*s,1.215,.125,.061,.014,bronze,True,13)
egg(0,1.56,-.174,.444,.12,.31,"49291a")
finish("post")
# The watch. Shiplap hull and stitched sail, long axis +Z, waterline at zero.
timbers = ["533426","6c4129","825133","40271e"]
def hull(v,t):
    bow = abs(t)**2.5
    return V((.69*(1-bow*.966)*(.35+.65*sin(v*1.72)), -.32+.87*v+bow*(.35+.44*v), t*2.35))
for side in [-1,1]:
    def plank(v,t):
        x,y,z=hull(v,t)
        return V((side*x,y,z))
    for k in range(7):
        a,b=k/7,(k+1)/7
        for i in range(-16,16):
            u,v=i/16,(i+1)/16
            panel([plank(a,u),plank(a,v),plank(b,v),plank(b,u)],timbers[(k+1)%4],[.66,.62,1.,1.])
            if k in [3,6]:
                stem(plank(b,u),plank(b,v),.028,bronze if k==6 else leather,n=6)
    for i in range(-4,5):
        d=i*.167
        stem(plank(.25,d),plank(1,d),.029,leather,n=6)
        egg(*plank(.9,d),.043,.044,.044,bronze,n=7)
    a=V((0,1.18,side*2.31))
    for i in range(8):
        b=a+V((0,.086*cos(i*.31),side*.085*sin(i*.31)))
        stem(a,b,.088-.006*i,bronze if i in [1,6] else leather,n=8)
        a=b
    for z in [-1.47,1.47]:
        stem((0,3.83,0),(.52*side,.59,z),.014,"cda26a",n=5)
for i in range(-8,9):
    t=i/10
    stem(plank(.89,t),V((-plank(.89,t).x,plank(.89,t).y,2.35*t)),.094,timbers[i%3],n=7)
stem((0,0,0),(0,4.23,0),.075,"61402b",.039)
stem((-1.63,3.63,0),(1.63,3.63,0),.043,leather)
def sail(u,v):
    return V((1.48*u*(1-.09*v),3.57-v*2.37+.19*v*u*u,.56*sin(pi*v)*(1-.36*u*u)+v*.19))
for i in range(-8,8):
    for k in range(10):
        a,b=i/8,(i+1)/8
        j,l=k/10,(k+1)/10
        panel([sail(a,j),sail(b,j),sail(b,l),sail(a,l)],["862e20","9a3724","bca477","ccb88d"][i%4],[.88,.97,1.,.92])
    stem(sail(i/8,0),sail(i/8,1)-V((0,0,.03)),.01,"89633a",n=5)
for side in [-1,1]:
    stem(sail(side,1),(.62*side,.52,-.37),.013,bronze)
    for i in range(28):
        def rune(a):
            p=sail(.36*cos(a),.5+.22*sin(a))
            return p+V((0,0,.04*side))
        stem(rune(tau*i/28),rune(tau*(i+1)/28),.037,"37271c",n=6)
    for v in [-1,1]:
        bough(rune(0),sail(0,.5+v*.39)+V((0,0,side*.046)),.042,"37271c")
        bough(rune(pi),sail(0,.5+v*.39)+V((0,0,side*.046)),.042,"37271c")
panel([(0,4.18,0),(-1.16,4.06,-.31),(0,3.89,.01)],"922f20")
egg(0,1.09,1.91,.094,.155,.094,"ffcd60")
finish("cutter")

# Wreckage with raised lantern and a torn signal pennant.
for i in range(-3,4):
    stem((i*.19,.01,-R(.49,.8)),(i*.19,.04,R(.49,.8)),.108,rng.choice(timbers),n=9)
for s in [-1,1]:
    stem((-.66,.116,s*.4),(.66,.116,s*.4),.065,leather)
stem((.26,.1,0),(.34,1.85,0),.037,"5f4526")
panel([(.34,1.81,0),(-.49,1.64,.12),(-.26,1.55,.09),(-.6,1.39,.14),(.32,1.45,0)],"b5421a")
egg(.34,1.94,0,.103,.155,.103,"ffca59")
for i in range(2):
    x=-.23+i*.23
    egg(x,.38,-.16,.22,.25,.225,"735038")
    for h in [.26,.47]:
        hoop(x,h,-.16,.201,.015,"302b27",False,12)
finish("flotsam")

# Tapered stone tower with a stave gallery and open copper fire cage.
for i in range(18):
    y=i*.206
    r=1.09-i*.025
    lathe([(0,y-.12,0,r,r),(0,y+.115,0,r-.021,r-.021)],"44433e",14)
    for j in range(13):
        a=(j+.5*(i%2))*tau/13
        b=a+tau/13-.018
        c=rng.choice(["615d52","716757","56544b","696458","827969"])
        l=r+R(.012,.053)
        def block(u,v):
            return radial(u)*(l-.013*v)+up*(y-.094+v*.194)
        panel([block(a,0),block(a,1),block(b,1),block(b,0)],c,[.69,.99,1.,.75])
        panel([block(a,1),block(a,1)-radial(a)*.1,block(b,1)-radial(b)*.1,block(b,1)],c)
for i in range(9):
    x=(i-4)*.078
    stem((x,-.06,1.066),(x,1.29-.17*(i/4-1)**2,.968),.051,timbers[i%4])
for h in [.24,1.03]:
    stem((-.342,h,1.14-.1*h),(.342,h,1.14-.1*h),.026,ink)
for h,r in [(.21,1.15),(1.54,.991),(2.87,.81),(3.63,1.27),(4.29,1.23),(5.16,.821)]:
    hoop(0,h,0,r,.059,leather if h<3.64 else bronze,False,22)
for i in range(12):
    d=radial(i*tau/12)
    stem(d*.71+up*2.74,d*1.29+up*3.64,.072,leather)
    stem(d*1.23+up*3.61,d*1.23+up*4.29,.041,leather)
    stem(d*.74+up*3.61,d*.74+up*5.2,.044,bronze)
    stem(d*.79+up*5.1,d*.93+up*5.57,.055,bronze,.008)
    if i%3==0:
        panel([d*.91+up*3.22,d*.93+up*2.34+radial(i*tau/12+1.57)*.22,d*.93+up*1.827,d*.93+up*2.34-radial(i*tau/12+1.57)*.22],"842f21")
lathe([(0,3.54,0,1.19,1.19),(0,3.683,0,1.28,1.28),(0,3.71,0,.64,.64),(0,4.13,0,.72,.72)],"49362a",16)
finish("beacon")

# Outbuildings. Each module has its own footprint, roof and working frontage.
boards=["70513b","75543a","64452f","876044","483122"]
def framed(w,d,h,rise,palette,open_front=False):
    for sign in (-1,1):
        for end in (-1,1):
            x,z=w*end,d*sign
            stem((x,-.21,z),(x,h+.07,z),.087,"473225")
            stem((x,h-.52,z),(x*.6,h,z),.063,"714328")
            rock((x,.03,z),.19,.25,.19,"625a50")
        for i in range(round(h/.144)):
            y=i*.144
            stem((w*sign,y,-d),(w*sign,y,d),.085,rng.choice(boards),n=7)
            if sign<0 or not open_front:
                stem((-w,y,d*sign),(w,y,d*sign),.085,rng.choice(boards),n=7)
        for end in (-1,1):
            stem((sign*(w+.22),h-.05,end*(d+.31)),(0,h+rise+.09,end*(d+.31)),.082,"41271c")
        for row in range(13):
            for i in range(10):
                dz=(2*d+.51)/10
                z=-(d+.29)+i*dz+.055*(row%2)
                def shingle(a,b):
                    return (sign*((w+.23)*(1-a)+.028),h+a*rise+R(-.024,.024),b)
                a=row/13
                b=a+.098
                panel([shingle(a,z),shingle(b,z),shingle(b,z+dz+.016),shingle(a,z+dz+.016)],rng.choice(palette),[.47,.96,1,.65])
    for end in (-1,1):
        z=end*d
        for i in range(1,round(rise/.125)):
            x=w*(1-.12*i/rise)
            stem((-x,h+i*.12,z),(x,h+i*.12,z),.074,rng.choice(boards),n=7)
        stem((-w-.15,h,z*1.1),(w+.15,h,z*1.1),.093,leather)
    stem((0,h+rise+.09,-d-.4),(0,h+rise+.09,d+.4),.09,leather)
    if not open_front:
        for i in range(7):
            x=(i-3)*.094
            stem((x,0,d+.1),(x,1.43,d+.1),.06,boards[i%4])
        for y in [.11,.98,1.43]:
            stem((-.36,y,d+.15),(.36,y,d+.15),.041,ink)
        for s in (-1,1):
            x=w*s*.7
            for i in range(-2,3):
                u=x+.055*i
                stem((u,.75,d+.093),(u,1.24,d+.093),.028,"ffcf78")
            for y in [.74,1,1.25]:
                stem((x-.19,y,d+.12),(x+.19,y,d+.12),.03,leather)

def tub(x,z,r,h,contents):
    lathe([(x,-.07,z,r*.84,r*.84),(x,h,z,r,r),(x,h,z,r-.06,r-.06),(x,h-.11,z,r-.06,r-.06)],"83542f",16)
    for y in [.15,h-.09]:
        hoop(x,y,z,r*(.86+.15*y/h),.035,"423732",n=18)
    lathe([(x,h-.11,z,r-.054,r-.054),(x,h-.08,z,r-.054,r-.054)],contents)

slate=["383d42","454447","545554","414242"]
turf=["3e4a35","655f35","636332","515733"]
red=["844732","783d2d","693327","944d33"]
framed(1.17,.92,1.39,.69,slate,True)
for i in range(5):
    for j in range(7-i):
        x=(j-(6-i)*.5)*.303
        y=.17+i*.251
        z=R(.9,1.17)
        stem((x,y,-.8),(x,y,z),.163,"53311f")
        stem((x,y,z),(x,y,z+.035),.127,rng.choice(["b18149","cf9c64","a46f38"]))
        stem((x,y,z+.032),(x,y,z+.04),.075,"946032")
finish("yard")
framed(.99,.88,1.53,1.24,turf)
for s in [-1,1]:
    tub(1.09*s,1.07,.346,.48,"3a3020")
    for i in range(14):
        a=tau*i/14
        pt=V((1.09*s,.38,1.07))
        tip=pt+radial(a)*R(.16,.42)+up*R(.25,.68)
        bough(pt,tip,.042,"537040")
        egg(*tip,.068,.084,.063,rng.choice(["bdaf8e","a86880","78894e"]),n=7)
for a,b in [((0,1.65,1.03),(0,2.3,1.03)),((-.29,1.98,1.03),(.29,1.98,1.03))]:
    stem(a,b,.074,"e5cda3")
finish("herbs")
framed(1.16,1.12,1.85,1.57,red)
for s in [-1,1]:
    for end in [-1,1]:
        stem((s*.31,2.87,end*.31),(s*.31,4.2,end*.31),.064,leather)
    stem((s*1.17,.17,1.25),(s*1.17,2.65,1.25),.061,bronze)
    panel([(s*1.23,2.5,1.29),(s*.8,2.5,1.29),(s*.8,1.76,1.29),(s*1.025,1.49,1.29),(s*1.23,1.76,1.29)],"8c3827")
lathe([(0,3.54,0,.24,.24),(0,3.61,0,.18,.18),(0,3.96,0,.12,.12),(0,4.02,0,.05,.05)],bronze)
lathe([(0,4.06,0,.66,.66),(0,4.15,0,.68,.68),(0,4.84,0,.046,.046)],"465959",8)
finish("school")
for i in range(14):
    a=tau*i/14
    p=radial(a)*1.24
    rock(p,.32,.28,.31,"716654")
    bough(p,p+up*R(.48,.8),.07,"425735")
    for k in range(5):
        egg(*(p+up*R(.28,.65)+radial(k*1.3)*.14),.13,.14,.12,rng.choice(["43602e","a9994c","688139"]),n=6)
for s in [-1,1]:
    for x in [-.79,.79]:
        stem((x,0,.64*s),(x,2.25,.64*s),.079,leather)
    stem((-1.14,2.13,.64*s),(1.14,2.13,.64*s),.091,"65482f")
for i in range(9):
    x=(i-4)*.249
    stem((x,2.19,-1.23),(x,2.19,1.23),.061,leather)
    for j in range(9):
        z=(j-4)*.26
        egg(x,R(2.16,2.28),z,.206,.138,.246,rng.choice(turf),n=6)
        if i%2==0 and j%2==0:
            egg(x,R(1.84,2),z,.107,.127,.106,"b34726",n=7)
finish("garden")
framed(.94,.88,1.57,.82,slate,True)
for i in range(15):
    rock((-.81,.24*i,-.37),.42-i*.012,.37,.38-i*.009,rng.choice(["544f46","675c54","574e47"]))
for j in range(3):
    lathe([(.39,.17+j*.23,.67,.67,.56),(.39,.37+j*.23,.67,.67,.56)],"49403a",12)
for i in range(11):
    rock((.4+R(-.41,.4),R(.88,1.),.72+R(-.31,.31)),.148,.109,.123,rng.choice(["f39e45","e56828","503226"]))
hoop(-.73,.63,1.04,.45,.082,bronze,True)
for k in range(6):
    a=tau*k/6
    stem((-.73,.63,1.04),(-.73+.45*cos(a),.63+.45*sin(a),1.04),.041,leather)
finish("forge")
tub(0,.27,1.26,.91,"36716c")
for i in range(12):
    rock((R(-1,1),.24,-1.02),.39,.57,.34,"554e42")
for s in [-1,1]:
    stem((s*.89,0,-.8),(s*.89,2.74,-.8),.089,leather)
    panel([(s*.89,2.52,-.78),(0,2.52,-.78),(0,1.12,-.78),(s*.89,1.17,-.78)],"345461")
stem((-1.12,2.54,-.8),(1.12,2.54,-.8),.088,bronze)
hoop(0,1.91,-.73,.36,.038,bronze,True)
finish("baths")
# A lantern and a split swallowtail mark an upgrade even at a distance.
stem((1.23,-.19,1.04),(1.23,3.15,1.04),.048,leather)
stem((.85,2.95,1.04),(1.59,2.95,1.04),.045,bronze)
panel([(.91,2.92,1.074),(1.54,2.92,1.074),(1.54,1.86,1.074),(1.21,2.11,1.074),(.91,1.86,1.074)],"397972")
hoop(1.23,2.56,1.1,.171,.025,bronze,True)
lathe([(1.23,1.1,1.17,.19,.19),(1.23,1.21,1.17,.141,.141),(1.23,1.58,1.17,.136,.136),(1.23,1.76,1.17,.036,.036)],"ffc269",8)
finish("pennant")
# Complete second-tier meshes. Retain the original shell and its vertex pigment.
def renovated(shell):
    mesh=bpy.data.objects[shell].data
    verts.extend(tuple(v.co) for v in mesh.vertices)
    faces.extend(tuple(f.vertices) for f in mesh.polygons)
    colors.extend(tuple(v.color) for v in mesh.color_attributes["Color"].data)
    for i in range(18):
        a=tau*i/18
        rock((1.37*cos(a),.04,1.31*sin(a)),.3,.24,.31,rng.choice(["756755","62564c","887869"]))
    def turret(x,z,h,w,color):
        lathe([(x,.10,z,w,w),(x,h-.4,z,w*.84,w*.84),(x,h-.31,z,w,w),(x,h,z,w,w)],"74523b",10)
        for i in range(8):
            a=tau*i/8
            p=V((x,h-.38,z))+radial(a)*w
            stem(p,p+up*.29,.064,"ffbc62")
        for j in range(4):
            r=w*(1.46-j*.32)
            y=h+j*.18
            lathe([(x,y,z,r,r),(x,y+.05,z,r,r),(x,y+.29,z,r*.55,r*.55)],color,10)
        egg(x,h+.85,z,.085,.12,.085,bronze)
    if shell in ["hut","herbs","school"]:
        turret(-.99,-.48,3.54 if shell!="school" else 4.2,.56,dict(hut="394850",herbs="66734b",school="98412e")[shell])
        if shell=="school":
            turret(.99,-.48,4.2,.56,"98412e")
        for s in [-1,1]:
            stem((s*.78,.1,1.47),(s*.78,2.1,1.47),.079,leather)
        for i in range(14):
            x=-.93+i*.143
            stem((x,2.35,.76),(x,1.96,1.57),.107,["465355","69726a","495254"][i%3])
    elif shell=="mill":
        # Second, higher set of linen sails.
        hub=V((0,3.44,1.51))
        stem((0,1.26,.86),hub,.17,leather)
        for i in range(4):
            a=tau*i/4+.4
            d=V((sin(a),cos(a),0))
            cross=V((cos(a),-sin(a),0))
            stem(hub,hub+d*1.58,.054,leather)
            for j in range(6):
                p=hub+d*(.42+.18*j)
                panel([p,p+d*.17,p+d*.17+cross*.36,p+cross*.36],"e6c799" if j!=4 else "9d4228")
        egg(*hub,.19,.19,.16,bronze)
    elif shell in ["moon","sun","beacon"]:
        h=3.12 if shell!="beacon" else 3.73
        for i in range(8):
            p=radial(tau*i/8)*1.32
            stem(p,p+up*h,.142,"897b6b",.103)
            stem(p+up*h,radial(tau*(i+1)/8)*1.32+up*h,.13,bronze)
            egg(*(p+up*(h+.16)),.108,.215,.108,"ffc16b")
        if shell!="beacon":
            lathe([(0,h,0,1.52,1.52),(0,h+.14,0,1.55,1.55),(0,h+.53,0,.92,.92),(0,h+.93,0,.49,.49),(0,h+1.24,0,.09,.09)],"45645e" if shell=="moon" else "926239",8)
    elif shell=="yard":
        for x in [-1.12,1.12]:
            stem((x,.2,0),(x,3.38,0),.14,leather)
        for i in range(7):
            stem((-1.43,3.23,(i-3)*.25),(1.43,3.23,(i-3)*.25),.162,"91552e")
        for x in [-1.,1.]:
            for z in [-.62,.62]:
                stem((x,3.09,z),(x,3.56,z),.075,bronze)
    elif shell=="forge":
        turret(.87,-.53,3.24,.48,"525860")
        for i in range(13):
            y=i*.32
            rock((-.81,y,-.37),.44,.38,.43,"5c5550")
        for k in range(3):
            y=3.31+k*.28
            lathe([(-.81,y,-.37,.52,.52),(-.81,y+.12,-.37,.52,.52)],bronze)
    else:
        # Raised vine arbour or open steam pavilion.
        h=2.41 if shell=="garden" else 2.67
        for i in range(8):
            p=radial(tau*i/8)*1.38
            stem(p,p+up*h,.08,leather)
            stem(p+up*h,up*(h+1.21),.09,bronze)
            if shell=="garden":
                for j in range(10):
                    q=p*(1-j*.1)+up*(h+j*.12)
                    egg(*q,.28,.22,.28,rng.choice(turf),n=7)
                    if j%2==0:
                        egg(*(q-up*.2),.12,.14,.12,"ca5934",n=8)
        if shell=="baths":
            lathe([(0,h,0,1.62,1.62),(0,h+.13,0,1.65,1.65),(0,h+1.1,0,.22,.22)],"377472",8)
            stem((0,h+1,0),(0,h+1.74,0),.23,bronze)
    finish(shell+"_ii")

for name in ["hut","mill","moon","sun","beacon","yard","herbs","school","garden","forge","baths"]:
    renovated(name)

# Body, head, legs, ears and tail are separate pivots, all facing +Z.
for animal,coat,pale in [("hare","bfafa7","eee3ca"),("deer","98633c","edc89b"),("cow","eee0c2","382e2a"),("sheep","dccbab","554339"),("pig","c48570","ebb290"),("hen","8e4727","eba543"),("cock","284541","dc7437")]:
    bird=animal in ("hen","cock")
    egg(0,0,0,.27,.31,.36 if bird else .49,coat,pear=.15)
    for s in [-1,1]:
        if bird:
            egg(s*.214,.016,-.05,.094,.21,.27,pale)
            for j in range(4):
                z=-.21+j*.06
                egg(s*.239,-.045,z,.069,.154,.08,coat)
        elif animal=="sheep":
            for j in range(24):
                a=tau*j/24
                egg(s*R(.12,.214),.21*sin(a),.36*cos(a),.136,.16,.152,"e1d3b9",n=7,wave=.09)
        else:
            egg(s*.135,-.052,-.264,.156,.25,.24,coat)
            if animal=="cow":
                egg(s*.145,.085,-.171,.157,.23,.22,pale)
            if animal=="deer":
                for i in range(7):
                    egg(s*.219,.159+.03*sin(i*3),-.26+i*.08,.031,.024,.027,pale,n=6)
    if animal=="deer":
        stem((0,0,.25),(0,.48,.48),.205,coat,.123)
    if animal in ["cow","sheep","pig","hare"]:
        egg(0,-.116,.28,.197,.18,.18,pale if animal=="hare" else coat)
    finish(animal+"_body")
    fur=pale if animal=="sheep" else coat
    egg(0,0,0,.191,.196,.199,fur,pear=-.09)
    if not bird:
        egg(0,-.068,.15,.142,.118,.165,"c58d78" if animal=="cow" else fur)
        snout=.114 if animal=="pig" else .066
        egg(0,-.058,.294,snout,snout*.79,.058,pale if animal=="pig" else "35262a")
        for s in [-1,1]:
            if animal=="pig": egg(s*.045,-.061,.35,.017,.024,.009,"834a48",n=7)
            if animal in ["deer","cow"]:
                stem((s*.12,.1,.01),(s*.253,.27,.016),.056,"baa681",.027)
                if animal=="deer":
                    stem((s*.253,.27,.016),(s*.34,.57,-.15),.033,"dbbe88",.009)
                    stem((s*.253,.27,.016),(s*.198,.48,.113),.026,"dbbe88",.007)
    else:
        stem((0,-.033,.14),(0,-.051,.34),.081,"e2a24a",.008)
        for j in range(4):
            egg(0,.162+j*.011,.12-j*.076,.046,.09 if animal=="hen" else .145,.058,"af2f1e")
        egg(0,-.156,.128,.077,.106,.064,"b23524")
    for s in [-1,1]:
        egg(s*.133,.029,.144,.049,.057,.044,"221d21",n=10)
        egg(s*.143,.032,.175,.028,.034,.025,"ffe999" if animal=="deer" else "523525",n=9)
        egg(s*.155,.046,.194,.011,.014,.011,"fffbd9",n=7)
    finish(animal+"_head")
    if not bird:
        h=.39 if animal=="hare" else .106
        egg(0,h,0,.086,h,.069,fur,n=12,wave=.044)
        egg(0,h,.046,.058,h*.84,.027,"e39a8b")
        if animal=="hare":
            for i in range(13):
                egg(.065*sin(i*2.7),.073+i*.05,-.012,.055,.092,.057,pale,n=7,wave=.083)
        finish(animal+"_ear")
    if bird:
        for i in range(5):
            egg(.047*(i-2),.18,-.045*i,.067,.328 if animal=="cock" else .169,.079,["254741","783c25",pale][i%3])
    elif animal=="cow":
        stem((0,0,0),(0,-.55,-.03),.023,pale)
        egg(0,-.58,-.03,.051,.103,.057,pale)
    else:
        egg(0,.056,-.045,.106,.139,.104,"fff596" if animal=="deer" else pale,wave=.095)
    finish(animal+"_tail")
    length=dict(deer=.75,cow=.59,sheep=.46,hare=.29,pig=.34,hen=.31,cock=.34)[animal]
    r=.025 if bird else (.049 if animal=="deer" else .077)
    stem((0,.027,0),(0,-length,.014),r,"bc8137" if bird else fur,r*.58)
    egg(0,-length,.044,r*1.25,.04,.109,"bb7337" if bird else "483935",n=8)
    finish(animal+"_foot")

# Salt-meadow poultry yard. A shingled grain crib and roost with nesting shelf.
for upgraded in [False, True]:
    for s in [-1,1]:
        x=s*.86
        stem((x,-.12,0),(x,1.14,0),.087,leather)
        stem((x,.71,-.38),(x,.71,.38),.06,bronze)
        for i in range(4):
            z=.18*i
            stem((x,.36,z*s),(x,.06,z*s),.052,boards[i])
        stem((-.99,.37,s*.26),(.99,.37,s*.26),.11,boards[3])
    egg(0,.35,0,.92,.119,.265,"e0ac4d")
    for j in range(45):
        egg(R(-.76,.76),R(.406,.46),R(-.15,.15),.034,.028,.041,rng.choice(["efc469","ce854b"]),n=6)
    tub(-.78,.78,.331,.35,"548394")
    if upgraded:
        for i in range(-5,6):
            z=i*.11
            y=1.48-abs(z)*.7
            stem((-1.12,y,z),(1.12,y,z),.087,rng.choice(red))
        for x in [.52,1.03]:
            tub(x,-.67,.31,.52,"d89f51")
    finish("trough_ii" if upgraded else "trough")
    w=.99 if upgraded else .74
    framed(w,.61,1.26,.68,red if upgraded else turf,True)
    for i in range(8):
        stem((-w,.46,.61-i*.15),(w,.46,.61-i*.15),.092,boards[i%4])
    for s in [-1,1]:
        stem((s*.27,.5,.61),(s*.27,.03,1.44),.05,leather)
        for j in range(5):
            stem((s*.31,.53+j*.14,.63),(s*w,.53+j*.14,.63),.079,boards[j%4])
        tub(s*(w+.29),0,.28,.62,"bc8943")
    for i in range(7):
        stem((-.28,.54-i*.067,.65+i*.119),(.28,.54-i*.067,.65+i*.119),.051,boards[3])
    for x in [-.15,0,.15]:
        egg(x,.62,.48,.071,.103,.071,"f8dcba")
    if upgraded:
        for j in range(11):
            a=tau*j/15
            x,z=1.43*sin(a),1.43*cos(a)
            if j>1:
                stem((x,-.12,z),(x,.73,z),.062,leather)
                if j>2:
                    for y in [.28,.58]:
                        stem((u,y,v),(x,y,z),.052,boards[2])
            u,v=x,z
        stem((0,2.,0),(0,2.52,0),.034,bronze)
        egg(0,2.62,0,.11,.21,.11,bronze)
    finish("coop_ii" if upgraded else "coop")

bpy.ops.export_scene.gltf(filepath=str(root/"game/assets/kiln.glb"),export_format='GLB',export_vertex_color='ACTIVE',export_materials='NONE')
