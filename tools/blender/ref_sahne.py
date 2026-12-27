import bpy,math,random,sys
from mathutils import Vector
random.seed(7)
bpy.ops.wm.read_factory_settings(use_empty=True)
S=bpy.context.scene

def mat(name,col,rough=.8,emit=None,es=0,bump=0,bs=6,var=0):
    m=bpy.data.materials.new(name);m.use_nodes=True
    nt=m.node_tree;b=nt.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value=(*col,1);b.inputs["Roughness"].default_value=rough
    if emit:
        b.inputs["Emission Color"].default_value=(*emit,1);b.inputs["Emission Strength"].default_value=es
    if bump or var:
        g=nt.nodes.new("ShaderNodeNewGeometry")
        n=nt.nodes.new("ShaderNodeTexNoise");n.inputs["Scale"].default_value=bs;n.inputs["Detail"].default_value=8
        nt.links.new(g.outputs["Position"],n.inputs["Vector"])
        if var:
            r=nt.nodes.new("ShaderNodeValToRGB");e=r.color_ramp.elements
            e[0].position=.35;e[0].color=(*[c*(1-var) for c in col],1);e[1].position=.7;e[1].color=(*[min(1,c*(1+var)) for c in col],1)
            nt.links.new(n.outputs["Fac"],r.inputs["Fac"]);nt.links.new(r.outputs["Color"],b.inputs["Base Color"])
        if bump:
            bp=nt.nodes.new("ShaderNodeBump");bp.inputs["Strength"].default_value=bump;bp.inputs["Distance"].default_value=.12
            nt.links.new(n.outputs["Fac"],bp.inputs["Height"]);nt.links.new(bp.outputs["Normal"],b.inputs["Normal"])
    return m
stone=mat("stone",(.13,.14,.19),.85,bump=1,bs=3.5,var=.55)
rock=mat("rock",(.05,.045,.07),.95,bump=1,bs=2,var=.5)
moss=mat("moss",(.03,.11,.08),.9,bump=1,bs=14,var=.6)
cloak=mat("cloak",(.32,.025,.02),.8,bump=.4,bs=30,var=.25)
skin=mat("skin",(.6,.35,.22),.6)
box=mat("box",(.34,.18,.065),.7,bump=.5,bs=18,var=.3)
strap=mat("strap",(.04,.025,.015),.6)
metal=mat("metal",(.45,.48,.55),.3);metal.node_tree.nodes["Principled BSDF"].inputs["Metallic"].default_value=1
beast=mat("beast",(.012,.012,.02),.45,bump=.8,bs=12)
eye=mat("eye",(0,0,0),emit=(.2,1,.6),es=14)
lava=mat("lava",(0,0,0),emit=(1,.22,.02),es=9)
warm=mat("warm",(0,0,0),emit=(1,.55,.15),es=22)
cold=mat("cold",(0,0,0),emit=(.2,.7,1),es=18)

def add(o,m,smooth=False):
    o.data.materials.append(m)
    if smooth:
        for p in o.data.polygons:p.use_smooth=True
    return o
def ob():return bpy.context.object
def sph(p,r,m,s=(1,1,1)):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=r,location=p,segments=32,ring_count=16);o=ob();o.scale=s;return add(o,m,True)
def cone(p,r1,r2,h,m,rot=(0,0,0),v=32,sm=True):
    bpy.ops.mesh.primitive_cone_add(vertices=v,radius1=r1,radius2=r2,depth=h,location=p,rotation=rot);return add(ob(),m,sm and v>12)
def cube(p,d,m,rot=(0,0,0),bev=.05):
    bpy.ops.mesh.primitive_cube_add(size=1,location=p,rotation=rot);o=ob();o.scale=d
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    b=o.modifiers.new("b",'BEVEL');b.width=bev;b.segments=3;return add(o,m)
def light(t,p,col,e,size=.2,rot=(0,0,0)):
    l=bpy.data.lights.new("l",t);l.color=col;l.energy=e
    if t=='AREA':l.size=size
    elif t=='POINT':l.shadow_soft_size=size
    o=bpy.data.objects.new("l",l);o.location=p;o.rotation_euler=rot;S.collection.objects.link(o);return o

def slab(pts,z,th,m,rot=(0,0,0),bev=.06):
    cx=sum(p[0] for p in pts)/len(pts);cy=sum(p[1] for p in pts)/len(pts);n=len(pts)
    V=[(x-cx,y-cy,0) for x,y in pts]+[((x-cx)*.93,(y-cy)*.93,-th) for x,y in pts]
    F=[list(range(n)),list(range(2*n-1,n-1,-1))]+[[i,i+n,(i+1)%n+n,(i+1)%n] for i in range(n)]
    me=bpy.data.meshes.new("s");me.from_pydata(V,[],F);me.update()
    o=bpy.data.objects.new("s",me);o.location=(cx,cy,z);o.rotation_euler=rot;S.collection.objects.link(o)
    b=o.modifiers.new("b",'BEVEL');b.width=bev;b.segments=2
    me.materials.append(m);return o
# cracked floor
N=8;G={}
for i in range(N+1):
    for j in range(N+1):
        G[i,j]=((i-N/2)*1.25+random.uniform(-.3,.3),(j-N/2)*1.25+random.uniform(-.3,.3))
def center(q):return (sum(p[0] for p in q)/4,sum(p[1] for p in q)/4)
for i in range(N):
    for j in range(N):
        q=[G[i,j],G[i+1,j],G[i+1,j+1],G[i,j+1]];cx,cy=center(q);d=math.hypot(cx,cy*.85)
        if d>4.6+random.uniform(-.5,.3):continue
        q=[(cx+(x-cx)*.95,cy+(y-cy)*.95) for x,y in q]
        falling=(cx>1.6 and cy<-.6) or d>4.1 and random.random()<.5
        z=random.uniform(-.04,.04);rot=(0,0,0)
        if falling:
            z=-random.uniform(.25,1.8);rot=(random.uniform(-.4,.4),random.uniform(-.4,.4),random.uniform(-.2,.2))
        slab(q,z,.45,stone,rot)
        if not falling:
            slab([(cx+(x-cx)*random.uniform(.75,.9),cy+(y-cy)*.85) for x,y in q],z-.55,random.uniform(.5,1.1)*max(.4,4.6-d),rock,bev=.2)
            for k in range(random.randint(0,2)):
                x,y=random.choice(q)
                for t in range(14):
                    sph((cx+(x-cx)*.85+random.gauss(0,.12),cy+(y-cy)*.85+random.gauss(0,.12),z+.02),random.uniform(.025,.08),moss,(1,1,.55))
# ember crack
pts=[(.9,-.2),(1.35,-.55),(1.3,-1.1),(1.85,-1.5),(1.75,-2.1),(2.2,-2.6)]
for a,b in zip(pts,pts[1:]):
    a,b=Vector((*a,.06)),Vector((*b,.06));v=b-a
    cube((a+b)/2,(v.length,.055,.04),lava,(0,0,math.atan2(v.y,v.x)),.01)
light('POINT',(1.7,-1.4,.35),(1,.3,.05),90,.4)
for k in range(55):
    p=(random.uniform(-6,6),random.uniform(-4,4),random.uniform(-5,-.8))
    if abs(p[0])<4.5 and abs(p[1])<3.5:p=(p[0]+(3 if p[0]>0 else -3),p[1],p[2])
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1,radius=random.uniform(.06,.35),location=p,rotation=(random.random()*3,random.random()*3,0));add(ob(),rock)
# courier
x,y=-.1,-.5
before=set(S.collection.all_objects)
for s in(-1,1):
    cube((x+s*.17,y,.14),(.2,.32,.28),strap)
cone((x,y,.75),.55,.22,1.05,cloak,v=48)
sph((x,y-.04,1.46),.27,skin)
sph((x,y+.04,1.55),.35,cloak,(1,.95,1))
sph((x,y-.19,1.45),.245,skin)
for s in(-1,1):
    sph((x+s*.09,y-.42,1.49),.035,strap)
    cone((x+s*.36,y-.08,.98),.11,.07,.55,cloak,(0,s*-.55,0))
    sph((x+s*.53,y-.1,.76),.085,skin)
cube((x,y+.48,1.1),(.8,.52,.68),box,(-.08,0,0),.06)
cube((x,y+.48,1.11),(.13,.55,.72),strap,(-.08,0,0),.02)
cone((x-.5,y-.1,1.0),.02,.02,1.1,strap,(0,.35,0))
sph((x-.7,y-.1,1.55),.13,warm);light('POINT',(x-.75,y-.35,1.65),(1,.55,.18),120,.15)
from mathutils import Matrix
bpy.context.view_layer.update()
T=Matrix.Translation((x,y,0));M=T@Matrix.Rotation(math.radians(58),4,'Z')@Matrix.Scale(1.12,4)@T.inverted()
for o in set(S.collection.all_objects)-before:o.matrix_world=M@o.matrix_world
# beasts
for bx,by,r in[(-2.3,-.3,.55),(-1.9,1.4,.45),(-3.1,.9,.35),(1.9,.9,.62),(2.6,-.1,.36),(.9,2.3,.42),(-.7,2.8,.34),(-2.4,-1.8,.38)]:
    d=Vector((x-bx,y-by,0)).normalized();c=Vector((bx,by,r*.9));side=Vector((-d.y,d.x,0))
    sph(c,r,beast,(1,1,.85))
    for s in(-1,1):
        sph(c+d*r*.88+side*s*r*.3+Vector((0,0,r*.2)),r*.11,eye)
        cone(c+side*s*r*.55+Vector((0,0,r*.85)),r*.18,0,r*.9,beast,Vector((side.x*s*.5,side.y*s*.5,1)).to_track_quat('Z','Y').to_euler())
        for k in(-.5,.5):
            cone(c+side*s*r*.95+d*r*k+Vector((0,0,-r*.45)),0,r*.11,r*1.0,beast,(0,0,0))
    light('POINT',c+d*r*1.3,(.2,1,.6),7*r,.1)
# spikes
cube((-1.5,-2.45,.04),(1.3,.95,.1),strap)
for i in range(4):
    for j in range(3):
        cone((-1.95+i*.3,-2.75+j*.3,.34),.09,0,.55,metal,v=6)
# lanterns & ruins
for lx,ly,m,c in[(-3.3,2.3,warm,(1,.5,.15)),(3.2,1.9,cold,(.2,.65,1))]:
    cube((lx,ly,.15),(.5,.5,.3),stone);cone((lx,ly,1.0),.08,.06,1.6,strap)
    sph((lx,ly,1.97),.18,m,(1,1,1.3));cone((lx,ly,2.3),.34,0,.3,strap,v=6)
    light('POINT',(lx,ly-.35,1.9),c,230,.2)
for px,py,h in[(-1.6,3.8,2.9),(1.6,3.9,2.0),(3.5,.4,1.0)]:
    cone((px,py,h/2),.38,.3,h,stone,v=8)
    cube((px+.05,py,h+.1),(.85,.85,.22),stone,(random.uniform(-.2,.2),.15,.3))
    cube((px,py,.1),(.95,.95,.25),stone)
for k in range(70):
    sph((random.uniform(-4,4),random.uniform(-3,4),random.uniform(.3,3.5)),random.uniform(.006,.018),warm if k%3 else cold)
for k in range(60):
    p=(random.uniform(-4,4),random.uniform(-3.6,3.6))
    if math.hypot(*p)<4 and not(p[0]>1.2 and p[1]<-.3):
        bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1,radius=random.uniform(.03,.1),location=(*p,.06));add(ob(),stone)
w=bpy.data.worlds.new("w");S.world=w;w.use_nodes=True
bg=w.node_tree.nodes["Background"];bg.inputs[0].default_value=(.02,.03,.07,1);bg.inputs[1].default_value=1
light('SUN',(0,0,10),(.45,.6,1),2.2,rot=(math.radians(-45),math.radians(-30),0))
light('AREA',(-3,-6,7),(.55,.6,.9),180,5,(math.radians(42),math.radians(-22),0))
cam=bpy.data.cameras.new("c");cam.lens=60
cam.dof.use_dof=True;cam.dof.aperture_fstop=.5
co=bpy.data.objects.new("c",cam);S.collection.objects.link(co);S.camera=co
tgt=Vector((0,0,.3));co.location=Vector((0,-15.5,13));co.rotation_euler=(tgt-co.location).to_track_quat('-Z','Y').to_euler()
cam.dof.focus_distance=(Vector((x,y,1))-co.location).length
R=S.render;R.engine='CYCLES';R.film_transparent=True
S.cycles.samples=32;S.cycles.use_denoising=True
R.resolution_x,R.resolution_y=900,1200;R.resolution_percentage=80
R.image_settings.file_format='PNG';R.image_settings.color_mode='RGBA'
S.view_settings.view_transform='AgX';S.view_settings.look='AgX - Medium High Contrast';S.view_settings.exposure=.35
R.filepath=bpy.path.abspath('//')+'ref_sahne.png';bpy.ops.render.render(write_still=True)
