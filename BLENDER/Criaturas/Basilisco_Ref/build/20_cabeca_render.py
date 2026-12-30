"""Dentes, olho, cor, musgo e imagens da cabeca esculpida. Uso: blender -b Basilisco_Cabeca_esculpida.blend --python build/20_cabeca_render.py -- [amostras]"""
import bpy, math, os, sys, random, bmesh
from mathutils import Vector as V, Matrix
RAIZ=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); AM=int(sys.argv[-1]) if sys.argv[-1].isdigit() else 48
if bpy.context.object and bpy.context.object.mode!='OBJECT': bpy.ops.object.mode_set(mode='OBJECT')
random.seed(3); S=bpy.context.scene; o=bpy.data.objects["Basilisco_Cabeca"]
p=lambda x,y,d=0: V(((x-560)*.005,d,(340-y)*.005))
def mat(nome,cor,rug,**k):
    m=bpy.data.materials.new(nome); m.use_nodes=True; b=next(n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED'); b.inputs['Base Color'].default_value=(*cor,1); b.inputs['Roughness'].default_value=rug; return m,b
# --- pele: marrom de lama no fundo das escamas, verde escuro no alto, pontas claras, musgo so por cima
m,b=mat("Pele",(.1,.12,.06),.6); t=m.node_tree; N,L=t.nodes,t.links
geo=N.new('ShaderNodeNewGeometry'); tc=N.new('ShaderNodeTexCoord')
def rampa(ent,pts):
    r=N.new('ShaderNodeValToRGB'); L.new(ent,r.inputs[0]); e=r.color_ramp.elements
    while len(e)<len(pts): e.new(.5)
    for q,(x,c) in zip(e,pts): q.position=x; q.color=(*c,1)
    return r.outputs[0]
def ruido(esc,det=6):
    n=N.new('ShaderNodeTexNoise'); n.inputs['Scale'].default_value=esc; n.inputs['Detail'].default_value=det; L.new(tc.outputs['Object'],n.inputs['Vector']); return n.outputs[0]
def mistura(f,a,c,modo='MIX'):
    x=N.new('ShaderNodeMix'); x.data_type='RGBA'; x.blend_type=modo
    if isinstance(f,(int,float)): x.inputs[0].default_value=f
    else: L.new(f,x.inputs[0])
    L.new(a,x.inputs[6]); L.new(c,x.inputs[7]); return x.outputs[2]
def conta(op,a,c):
    x=N.new('ShaderNodeMath'); x.operation=op; x.use_clamp=True
    for i,v in enumerate((a,c)):
        if isinstance(v,(int,float)): x.inputs[i].default_value=v
        else: L.new(v,x.inputs[i])
    return x.outputs[0]
pele=rampa(geo.outputs['Pointiness'],[(.470,(.006,.005,.004)),(.494,(.030,.027,.016)),(.508,(.050,.055,.030)),(.545,(.23,.19,.11))])
manchas=rampa(ruido(2.2),[(.36,(1.0,.62,.42)),(.5,(.9,.85,.62)),(.64,(.62,.85,.72))]); cor=mistura(.8,pele,manchas,'MULTIPLY')
sep=N.new('ShaderNodeSeparateXYZ'); L.new(geo.outputs['Normal'],sep.inputs[0])
cima=conta('MULTIPLY',conta('ADD',sep.outputs[2],.25),1.8)
r2=N.new('ShaderNodeValToRGB'); L.new(ruido(3.4,9),r2.inputs[0]); r2.color_ramp.elements[0].position=.47; r2.color_ramp.elements[1].position=.53
pos=N.new('ShaderNodeSeparateXYZ'); L.new(tc.outputs['Object'],pos.inputs[0]); atras=conta('MULTIPLY',conta('ADD',pos.outputs[0],.75),1.3)   # focinho mais limpo
musgo=conta('MULTIPLY',conta('MULTIPLY',cima,r2.outputs[0]),atras); verde=rampa(ruido(28,8),[(.35,(.045,.065,.006)),(.65,(.30,.32,.02))])
L.new(mistura(musgo,cor,verde),b.inputs['Base Color']); L.new(rampa(ruido(14),[(.3,(.42,)*3),(.7,(.72,)*3)]),b.inputs['Roughness'])
bp=N.new('ShaderNodeBump'); bp.inputs['Strength'].default_value=.35; bp.inputs['Distance'].default_value=.02; L.new(ruido(45,10),bp.inputs['Height']); L.new(bp.outputs[0],b.inputs['Normal'])
o.data.materials.clear(); o.data.materials.append(m)
# --- olhos: iris amarelo-palida com fenda
mo,bo=mat("Olho",(.8,.6,.1),.08); t=mo.node_tree; N,L=t.nodes,t.links; tc=N.new('ShaderNodeTexCoord'); sp=N.new('ShaderNodeSeparateXYZ'); L.new(tc.outputs['Object'],sp.inputs[0])
fx=conta('ABSOLUTE',sp.outputs[0],0); mz=conta('ABSOLUTE',sp.outputs[2],0); fenda=conta('LESS_THAN',conta('ADD',conta('MULTIPLY',fx,4.2),mz),.125)
ang=N.new('ShaderNodeVectorMath'); ang.operation='LENGTH'; cz=N.new('ShaderNodeCombineXYZ'); L.new(sp.outputs[0],cz.inputs[0]); L.new(sp.outputs[2],cz.inputs[1]); L.new(cz.outputs[0],ang.inputs[0])
iris=rampa(conta('MULTIPLY',ang.outputs['Value'],5.0),[(.0,(.95,.62,.06)),(.55,(.72,.40,.03)),(.82,(.14,.09,.015)),(.95,(.02,.018,.01))])
pr=N.new('ShaderNodeRGB'); pr.outputs[0].default_value=(.002,.002,.002,1); L.new(mistura(fenda,iris,pr.outputs[0]),bo.inputs['Base Color'])
for n in ("Olho_E","Olho_D"):
    e=bpy.data.objects[n]; e.data.materials.clear(); e.data.materials.append(mo)
# --- dentes pequenos e irregulares saindo do labio de cima
BOCA=[(88,297),(150,309),(220,314),(290,322),(350,343),(420,362)]
def yb(x):
    for a,c in zip(BOCA,BOCA[1:]):
        if a[0]<=x<=c[0]: return a[1]+(c[1]-a[1])*(x-a[0])/(c[0]-a[0])
md,_=mat("Dente",(.50,.41,.24),.4); bm=bmesh.new(); x=126
while x<400:
    ok,loc,nn,_i=o.ray_cast(p(x,yb(x)-9,-4),V((0,1,0)))
    if ok:
        c=random.choice((.05,.07,.09,.15))
        for s in (1,-1):
            g=bmesh.ops.create_cone(bm,cap_ends=True,segments=10,radius1=.026,radius2=.003,depth=c)['verts']
            bmesh.ops.transform(bm,matrix=Matrix.Translation((loc.x,(loc.y+.022)*s,loc.z-.045-c/2))@Matrix.Rotation(math.pi,4,'X'),verts=g)
    x+=random.uniform(17,34)
me=bpy.data.meshes.new("Dentes"); bm.to_mesh(me); bm.free(); [setattr(f,'use_smooth',True) for f in me.polygons]; dt=bpy.data.objects.new("Dentes",me); me.materials.append(md); S.collection.objects.link(dt)
# --- poucos fios de musgo no queixo e atras (balancam no jogo; aqui so aparencia)
mf,_=mat("Fio",(.13,.13,.022),.9); cu=bpy.data.curves.new("Fios",'CURVE'); cu.dimensions='3D'; cu.bevel_depth=.016; cu.bevel_resolution=2
QUEI=[(100,330),(150,380),(250,412),(350,432),(450,456),(550,490),(650,530),(760,572),(900,640),(1000,690)]
yq=lambda x: next(a[1]+(c[1]-a[1])*(x-a[0])/(c[0]-a[0]) for a,c in zip(QUEI,QUEI[1:]) if a[0]<=x<=c[0])
def fio(pts,raios):
    q=cu.splines.new('POLY'); q.points.add(len(pts)-1)
    for a,c,r in zip(q.points,pts,raios): a.co=(*c,1); a.radius=r
for x0 in (126,178,232,300,372,440,520,610,690,770,850,930):
    for k in range(random.randint(2,3)):
        x=x0+random.uniform(-16,16); lado=random.choice((-1,1)); ok,loc,nn,_i=o.ray_cast(p(x,yq(x)-24,-4),V((0,1,0)))
        if not ok: continue
        comp=random.uniform(.35,1.35); n=14; w=random.uniform(-3,3); eixo=[]
        for i in range(n):
            u=i/(n-1); eixo.append(V((loc.x+.035*math.sin(u*6+w),loc.y*(-lado)*(1-.08*u)+.03*math.sin(u*5+w*2),loc.z+.05-comp*u)))
        fio(eixo,[1.5*(1-u/n)**.5+.25 for u in range(n)])
        for i in range(int(comp*70)):
            u=random.random()**.8*.96; a=eixo[int(u*(n-1))].lerp(eixo[min(n-1,int(u*(n-1))+1)],u*(n-1)%1); g=random.uniform(0,6.28); l=random.uniform(.05,.13)*(1-.6*u)
            fio([a,a+V((math.cos(g)*l*.6,math.sin(g)*l*.6,-l*.5)),a+V((math.cos(g)*l*.7,math.sin(g)*l*.7,-l*1.4))],[.8,.6,.15])
of=bpy.data.objects.new("Fios",cu); cu.materials.append(mf); S.collection.objects.link(of)
# --- luz e cameras
S.render.engine='CYCLES'; S.cycles.samples=AM; S.cycles.use_denoising=True; S.cycles.device='CPU'; S.render.threads_mode='FIXED'; S.render.threads=6
S.render.resolution_x,S.render.resolution_y=1200,750; S.view_settings.view_transform='AgX'; S.view_settings.look='AgX - Medium High Contrast'
w=bpy.data.worlds.new("Mundo"); S.world=w; w.use_nodes=True; bg=next(n for n in w.node_tree.nodes if n.type=='BACKGROUND'); bg.inputs[0].default_value=(.20,.23,.24,1); bg.inputs[1].default_value=.55
def luz(n,pos,e,tam,cor):
    l=bpy.data.lights.new(n,'AREA'); l.energy=e; l.size=tam; l.color=cor; x=bpy.data.objects.new(n,l); x.location=pos; x.rotation_euler=(V((0,0,0))-V(pos)).to_track_quat('-Z','Y').to_euler(); S.collection.objects.link(x)
luz("Sol",(2.5,1.8,5),480,1.6,(1,.80,.52)); luz("Frente",(-4,-5,2.2),520,2.2,(.95,.97,1)); luz("Contra",(-3,4.5,2.5),300,2,(1,.85,.6))
def cam(n,pos,alvo,esc=None,lente=60):
    c=bpy.data.cameras.new(n); c.lens=lente; x=bpy.data.objects.new(n,c); x.location=pos; x.rotation_euler=(V(alvo)-V(pos)).to_track_quat('-Z','Y').to_euler(); S.collection.objects.link(x)
    if esc: c.type='ORTHO'; c.ortho_scale=esc
    S.camera=x; S.render.filepath=f"{RAIZ}/review/cabeca/r_{n}.png"; bpy.ops.render.render(write_still=True)
cam("lado",(-.15,-9,.05),(-.15,0,-.35),5.6); cam("34",(-5.6,-5.4,1.3),(-.35,0,-.2)); cam("frente",(-8.2,-.9,.7),(-.3,0,-.15))
bpy.ops.wm.save_as_mainfile(filepath=RAIZ+"/Basilisco_Cabeca_final.blend"); print("TRIS",sum(len(q.vertices)-2 for q in o.data.polygons))
