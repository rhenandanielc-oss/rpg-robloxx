"""Cristas em leque, garras, olhos, dentes, cor, musgo e imagens do Basilisco inteiro.
Uso: blender -b Basilisco_Esculpido.blend --python build/40_final.py -- [amostras]"""
import bpy, bmesh, math, os, sys, random
from mathutils import Vector as V, Matrix, Quaternion
RAIZ=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); AM=int(sys.argv[-1]) if sys.argv[-1].isdigit() else 40
if bpy.context.object and bpy.context.object.mode!='OBJECT': bpy.ops.object.mode_set(mode='OBJECT')
random.seed(21); S=bpy.context.scene; o=bpy.data.objects["Basilisco_Corpo"]; U=.0424; E=U/6/.005
MC=Matrix.Translation(((60+560/6-300)*U,0,(262-(15+340/6))*U))@Matrix.Scale(E,4)
xw=lambda x:(x-300)*U
with bpy.data.libraries.load(RAIZ+"/Basilisco_Cabeca_final.blend") as (a,b): b.objects=["Olho_E","Olho_D","Dentes"]; b.materials=["Pele","Fio"]
for q in b.objects: S.collection.objects.link(q); q.matrix_world=MC@Matrix.Translation(q.location)
pele,fio_m=b.materials
for n in pele.node_tree.nodes:                                   # a mascara do musgo e as manchas passam para a escala do corpo
    if n.type=='MATH' and n.operation=='ADD' and abs(n.inputs[1].default_value-.75)<1e-4: n.inputs[1].default_value=7.6
    if n.type=='MATH' and n.operation=='MULTIPLY' and abs(n.inputs[1].default_value-1.3)<1e-4: n.inputs[1].default_value=.8
    if n.type=='TEX_NOISE':
        e=n.inputs['Scale'].default_value; n.inputs['Scale'].default_value={2.2:.9}.get(round(e,1),1.5 if abs(e-3.4)<.01 else e*.7)
    if n.type=='VALTORGB' and abs(n.color_ramp.elements[0].position-.47)<1e-4 and len(n.color_ramp.elements)==2: n.color_ramp.elements[0].position=.54; n.color_ramp.elements[1].position=.66
N,L=pele.node_tree.nodes,pele.node_tree.links
for n in N:
    if n.type=='MATH' and n.operation=='ADD' and abs(n.inputs[1].default_value-.25)<1e-4: n.inputs[1].default_value=-.12           # musgo so no que olha para cima
    if n.type=='VALTORGB':
        e=n.color_ramp.elements
        if abs(e[0].position-.35)<1e-4 and e[0].color[2]<.01: e[0].color=(.022,.034,.005,1); e[1].color=(.13,.15,.016,1)          # musgo mais escuro
        if len(e)==4 and abs(e[0].position-.47)<1e-3: e[1].color=(.022,.019,.012,1); e[2].color=(.050,.046,.026,1); e[3].color=(.19,.15,.085,1)
bu=next(n for n in N if n.type=='BUMP'); tc=next(n for n in N if n.type=='TEX_COORD'); vo=N.new('ShaderNodeTexVoronoi'); vo.inputs['Scale'].default_value=6.5; L.new(tc.outputs['Object'],vo.inputs['Vector'])
b2=N.new('ShaderNodeBump'); b2.invert=True; b2.inputs['Strength'].default_value=.55; b2.inputs['Distance'].default_value=.045; L.new(vo.outputs['Distance'],b2.inputs['Height']); L.new(b2.outputs[0],bu.inputs['Normal'])   # escamas miudas no que ficou liso
o.data.materials.clear(); o.data.materials.append(pele)
x1=max(v.co.x for v in o.data.vertices); zc=sum(v.co.z for v in o.data.vertices if v.co.x>x1-.1)/max(1,sum(1 for v in o.data.vertices if v.co.x>x1-.1))
for v in o.data.vertices:                                        # ponta da cauda afina ate acabar
    if v.co.x>x1-3.2: k=(x1-v.co.x)/3.2; k=k**.62; c=zc+(x1-v.co.x)*.03; v.co.y*=k; v.co.z=c+(v.co.z-c)*k
o.data.update()
def mat(nome,c1,c2,rug,esc,transl=0):
    m=bpy.data.materials.new(nome); m.use_nodes=True; N,L=m.node_tree.nodes,m.node_tree.links; b=next(n for n in N if n.type=='BSDF_PRINCIPLED'); b.inputs['Roughness'].default_value=rug
    tc=N.new('ShaderNodeTexCoord'); n=N.new('ShaderNodeTexNoise'); n.inputs['Scale'].default_value=esc; n.inputs['Detail'].default_value=8; L.new(tc.outputs['Object'],n.inputs['Vector'])
    r=N.new('ShaderNodeValToRGB'); r.color_ramp.elements[0].position=.36; r.color_ramp.elements[1].position=.64; r.color_ramp.elements[0].color=(*c1,1); r.color_ramp.elements[1].color=(*c2,1); L.new(n.outputs[0],r.inputs[0]); L.new(r.outputs[0],b.inputs['Base Color'])
    bp=N.new('ShaderNodeBump'); bp.inputs['Strength'].default_value=.4; bp.inputs['Distance'].default_value=.03; L.new(n.outputs[0],bp.inputs['Height']); L.new(bp.outputs[0],b.inputs['Normal'])
    if transl:
        t=N.new('ShaderNodeBsdfTranslucent'); L.new(r.outputs[0],t.inputs[0]); mx=N.new('ShaderNodeMixShader'); mx.inputs[0].default_value=transl; out=next(n for n in N if n.type=='OUTPUT_MATERIAL'); L.new(b.outputs[0],mx.inputs[1]); L.new(t.outputs[0],mx.inputs[2]); L.new(mx.outputs[0],out.inputs[0])
    return m
raio_m=mat("Crista_Raio",(.045,.033,.02),(.24,.18,.10),.5,3); pano_m=mat("Crista_Membrana",(.045,.030,.012),(.24,.14,.035),.6,1.6,.40); garra_m=mat("Garra",(.012,.010,.008),(.07,.055,.035),.3,5)
br,bp_,bg_=bmesh.new(),bmesh.new(),bmesh.new()
def cone(bm,pts,raios,seg=9):
    A=[]
    for i,(c,r) in enumerate(zip(pts,raios)):
        t=(pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)]).normalized(); a=t.orthogonal().normalized(); d=t.cross(a); A.append([bm.verts.new(c+(a*math.cos(k*2*math.pi/seg)+d*math.sin(k*2*math.pi/seg))*r) for k in range(seg)])
    for p,q in zip(A,A[1:]):
        for j in range(seg): bm.faces.new((p[j],p[(j+1)%seg],q[(j+1)%seg],q[j]))
    bm.faces.new(A[0][::-1]); bm.faces.new(A[-1])
def pele_em(x,y,z0=20):
    ok,l,n,_=o.ray_cast(V((x,y,z0)),V((0,0,-1))); return (l,n) if ok else (None,None)
def leque(x,y,base,alt,nr=5,inclina=0,s=1,a0=72,a1=24):
    """leque: raios de osso curvados para tras e membrana rasgada entre eles; x em studs, y lateral, inclina = graus para fora"""
    R=[]; up=V((0,math.sin(math.radians(inclina))*s,math.cos(math.radians(inclina))))
    for i in range(nr):
        u=i/(nr-1); l,_n=pele_em(x+base*u,y)
        if l is None: return
        ang=math.radians(a0+(a1-a0)*u+random.uniform(-3,3)); h=alt*(1-.52*u**1.25)*random.uniform(.92,1.06); p=[]
        for k in range(9):
            t=k/8; an=ang-math.radians(26)*t*(1-.3*u); p.append((p[-1]+(V((1,0,0))*math.cos(an)+up*math.sin(an))*h/8) if p else l-up*.16)
        R.append(p); cone(br,p,[(.085*alt**.5)*(1-t/8)**.75+.006 for t in range(9)])
    for A,B in zip(R,R[1:]):
        g=[]; m=7
        for j in range(m+1):
            v=j/m; corte=1-.24*math.sin(math.pi*v)**.8-random.uniform(0,.10)*(0<j<m); col=[]
            for k in range(8):
                t=k/7*corte*7.4; i=min(7,int(t)); f=t-i; q=A[i].lerp(A[i+1],f).lerp(B[i].lerp(B[i+1],f),v); col.append(bp_.verts.new(q+V((0,.035*math.sin(j*2.1+k),0))))
            g.append(col)
        for a,c in zip(g,g[1:]):
            for k in range(7): bp_.faces.new((a[k],a[k+1],c[k+1],c[k]))
# pescoco: cristas grandes no meio e dos lados (referencia); sela livre; depois menores ate o fim da cauda
for x,b,h in ((-3.5,1.3,1.7),(-2.5,1.7,2.9),(-1.25,1.8,3.4),(.05,1.25,2.2)): leque(x,0,b,h)
for x,yy,b,h in ((-3.2,.62,1.3,1.7),(-1.9,.85,1.6,2.4),(-.5,1.05,1.3,1.8)):
    for s in (1,-1): leque(x,yy*s,b,h,4,38,s,58,18)
for x,b,h in ((4.9,.85,.95),(5.75,1.0,1.25),(6.85,1.0,1.2),(7.95,.95,1.05),(9.0,.9,.95),(10.0,.85,.85),(10.95,.8,.76),(11.85,.75,.68),(12.7,.7,.6),(13.5,.64,.53),(14.25,.58,.47),(14.95,.52,.41),(15.6,.48,.36),(16.2,.44,.32),(16.8,.4,.28),(17.35,.36,.25),(17.9,.32,.22),(18.4,.3,.2),(18.9,.28,.18),(19.35,.25,.16)): leque(x,0,b*1.15,h*1.45,4 if h>.5 else 3,0,1,66,22)
# garras
d=list(o["dedos"])
for i in range(0,len(d),4):
    tx,ty,dx,dy=d[i:i+4]; f=V((dx,dy,0)); q=V((tx,ty,0))-f*.42; pts=[q+f*(.60*t)+V((0,0,.27+.13*math.sin(t*2.6)-.26*t*t)) for t in (0,.2,.4,.6,.8,1)]; cone(bg_,pts,[.15,.155,.13,.095,.05,.006],10)
def obj(n,bm,m,liso=True):
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces); me=bpy.data.meshes.new(n); bm.to_mesh(me); bm.free(); me.materials.append(m); [setattr(f,'use_smooth',liso) for f in me.polygons]; q=bpy.data.objects.new(n,me); S.collection.objects.link(q); return q
obj("Cristas_Raios",br,raio_m); obj("Cristas_Membrana",bp_,pano_m); obj("Garras",bg_,garra_m)
# musgo: poucos fios no queixo, pescoco e cauda; nada no lugar da sela
cu=bpy.data.curves.new("Fios",'CURVE'); cu.dimensions='3D'; cu.bevel_depth=.022; cu.bevel_resolution=1; cu.materials.append(fio_m); S.collection.objects.link(bpy.data.objects.new("Fios",cu)); cont=[0]
def fio(pts,raios):
    q=cu.splines.new('POLY'); q.points.add(len(pts)-1)
    for a,c,r in zip(q.points,pts,raios): a.co=(*c,1); a.radius=r
def tufo(x,z,lado,comp,yraio=None):
    ok,l,n,_=o.ray_cast(V((x,-20*lado,z)),V((0,lado,0)))
    if not ok: return
    n_=14; w=random.uniform(-3,3); eixo=[V((l.x+.05*math.sin(i/13*6+w),l.y+.04*math.sin(i/13*5+w*2),l.z+.05-comp*i/13)) for i in range(n_)]; fio(eixo,[1.6*(1-i/n_)**.5+.25 for i in range(n_)]); cont[0]+=1
    for i in range(int(comp*42)):
        u=random.random()**.8*.96; k=int(u*13); a=eixo[k].lerp(eixo[min(13,k+1)],u*13%1); g=random.uniform(0,6.28); c=random.uniform(.08,.19)*(1-.6*u)
        fio([a,a+V((math.cos(g)*c*.6,math.sin(g)*c*.6,-c*.5)),a+V((math.cos(g)*c*.7,math.sin(g)*c*.7,-c*1.4))],[.8,.6,.15])
def baixo(x):                                                    # altura da pele por baixo, no meio do corpo
    ok,l,n,_=o.ray_cast(V((x,0,-5)),V((0,0,1))); return l.z if ok else None
for x in (-8.9,-8.35,-7.8,-7.1,-6.4,-5.7,-4.9,-4.1,-3.4,-2.7):
    z=baixo(x)
    for k in range(random.randint(2,3)): tufo(x+random.uniform(-.2,.2),z+random.uniform(.16,.35),random.choice((1,-1)),random.uniform(.6,1.9))
for x in (9.2,10.3,11.6,12.8,14.2,15.6,17.0):
    z=baixo(x)
    for k in range(2): tufo(x+random.uniform(-.2,.2),z+random.uniform(.12,.3),random.choice((1,-1)),random.uniform(.4,1.0)*(1.3-x/20))
# chao, luz, cameras
bpy.ops.mesh.primitive_plane_add(size=200,location=(0,0,-.02)); ch=bpy.context.object; ch.name="Chao"; ch.data.materials.append(mat("ChaoM",(.045,.05,.05),(.06,.066,.066),.8,.4))
S.render.engine='CYCLES'; S.cycles.samples=AM; S.cycles.use_denoising=True; S.cycles.device='CPU'; S.render.threads_mode='FIXED'; S.render.threads=6; S.view_settings.view_transform='AgX'; S.view_settings.look='AgX - Medium High Contrast'
w=bpy.data.worlds.new("Mundo"); S.world=w; w.use_nodes=True; g=next(n for n in w.node_tree.nodes if n.type=='BACKGROUND'); g.inputs[0].default_value=(.20,.24,.25,1); g.inputs[1].default_value=.7
def luz(n,pos,e,tam,cor,alvo=(3,0,4)):
    l=bpy.data.lights.new(n,'AREA'); l.energy=e; l.size=tam; l.color=cor; x=bpy.data.objects.new(n,l); x.location=pos; x.rotation_euler=(V(alvo)-V(pos)).to_track_quat('-Z','Y').to_euler(); S.collection.objects.link(x)
luz("Sol",(10,12,22),14000,5,(1,.82,.56)); luz("Frente",(-14,-20,12),11000,10,(.95,.97,1)); luz("Cauda",(20,-16,10),5000,8,(.95,.97,1),(12,0,3))
def cam(n,pos,alvo,lente,res):
    S.render.resolution_x,S.render.resolution_y=res; c=bpy.data.cameras.new(n); c.lens=lente; x=bpy.data.objects.new(n,c); x.location=pos; x.rotation_euler=(V(alvo)-V(pos)).to_track_quat('-Z','Y').to_euler(); S.collection.objects.link(x)
    S.camera=x; S.render.filepath=f"{RAIZ}/review/corpo/r_{n}.png"; bpy.ops.render.render(write_still=True)
cam("lado",(6,-62,6),(6,0,4.4),62,(1600,560)); cam("34",(-20,-19,8),(-.2,0,4.3),45,(1600,900)); cam("frente",(-30,-7,6),(-1,0,4.8),62,(1000,900)); cam("topo",(6,-.1,60),(6,0,0),62,(1600,560)); cam("tras",(26,-21,11),(6,0,3.6),40,(1600,900))
bpy.ops.wm.save_as_mainfile(filepath=RAIZ+"/Basilisco_Final.blend"); print("TRIS",sum(len(q.vertices)-2 for q in o.data.polygons),"FIOS",cont[0])
