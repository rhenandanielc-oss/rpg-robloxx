"""Base do corpo do Basilisco. Medidas em pixels de ref/basilisco_painel.png (chao y=262): 1 px = 0,0424 stud (ombro 7,5).
Cauda desenrolada; pernas em pose neutra; larguras e lado de cima inferidos. Cabeca aprovada entra depois (31_juntar.py)."""
import bpy, bmesh, math, os, numpy as np
from mathutils import Vector as V
RAIZ=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); U=.0424
bpy.ops.wm.read_factory_settings(use_empty=True)
W=lambda x,y,d=0: V(((x-300)*U,d,(262-y)*U))
P=lambda d:(np.array([a for a,_ in d],float),np.array([b for _,b in d],float))
_X=np.linspace(200,830,1261); _G=np.exp(-.5*(np.arange(-60,61)/22.)**2); _G/=_G.sum()
def perfil(d): y=np.interp(_X,*P(d)); s=np.convolve(np.pad(y,60,mode='edge'),_G,'valid'); return lambda x: float(np.interp(x,_X,s))
topo=perfil([(200,50),(233,62),(262,76),(290,85),(330,90),(370,93),(410,93),(450,92),(480,98),(520,116),(580,138),(660,160),(740,178),(823,192)])
fundo=perfil([(200,118),(233,136),(262,166),(290,186),(330,194),(370,197),(410,193),(450,186),(480,180),(520,180),(580,184),(660,190),(740,196),(823,199)])
larg=perfil([(200,30),(233,37),(262,43),(290,50),(330,56),(370,60),(410,57),(450,50),(480,42),(520,32),(580,24),(660,16),(740,9),(823,2)])
def objeto(nome,bm):
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces); me=bpy.data.meshes.new(nome); bm.to_mesh(me); bm.free(); o=bpy.data.objects.new(nome,me); bpy.context.collection.objects.link(o); return o
def tampa(bm,A):
    for a,b in zip(A,A[1:]):
        for j in range(len(a)): bm.faces.new((a[j],a[(j+1)%len(a)],b[(j+1)%len(b)],b[j]))
    bm.faces.new(A[0][::-1]); bm.faces.new(A[-1])
bm=bmesh.new(); A=[]
for i in range(221):
    x=205+(822-205)*i/220; t,b,w=topo(x),fundo(x),larg(x); zc=t*.52+b*.48; an=[]
    for j in range(72):
        a=2*math.pi*j/72; c,s=math.cos(a),math.sin(a); h=(zc-t) if s>0 else (b-zc); e=2.0 if s>0 else 2.35
        y=math.copysign(abs(c)**(2/e),c)*w*(1-.10*max(0,s)); z=math.copysign(abs(s)**(2/e),s)*h; an.append(bm.verts.new(W(x,zc-z,y*U)))
    A.append(an)
tampa(bm,A); objeto("tronco",bm)
def tubo(nome,pts,seg=36,sub=10):
    """pts: (x,y,lateral em studs, raio frente-tras, raio lateral)"""
    Q=[(W(a,b,d),ra,rb) for a,b,d,ra,rb in pts]; S=[]
    for i in range(len(Q)-1):
        q=[Q[max(0,i-1)],Q[i],Q[i+1],Q[min(len(Q)-1,i+2)]]
        for k in range(sub):
            u=k/sub; cr=lambda a,b,c,d:.5*(2*b+(c-a)*u+(2*a-5*b+4*c-d)*u*u+(3*b-a-3*c+d)*u**3)
            S.append((cr(*[v[0] for v in q]),cr(*[v[1] for v in q]),cr(*[v[2] for v in q])))
    S.append(Q[-1]); bm=bmesh.new(); A=[]
    for i,(c,ra,rb) in enumerate(S):
        t=(S[min(i+1,len(S)-1)][0]-S[max(i-1,0)][0]).normalized(); lat=V((0,1,0)); lat=(lat-t*lat.dot(t)).normalized(); fr=t.cross(lat)
        A.append([bm.verts.new(c+fr*ra*math.cos(a)+lat*rb*math.sin(a)) for a in (2*math.pi*j/seg for j in range(seg))])
    tampa(bm,A); return objeto(nome,bm)
PES=[]
for s in (1,-1):
    tubo("braco",[(292,104,1.25*s,.35,.2),(296,120,1.6*s,1.15,.6),(301,142,1.95*s,1.45,.92),(312,164,2.3*s,1.12,.92),(322,188,2.55*s,.86,.80),(313,212,2.6*s,.70,.66),(302,233,2.6*s,.56,.58),(297,248,2.6*s,.62,.70),(293,255,2.6*s,.52,.72)])
    tubo("perna",[(464,102,.95*s,.4,.2),(461,118,1.35*s,1.35,.6),(454,141,1.75*s,1.85,1.02),(442,166,2.25*s,1.45,1.0),(436,190,2.55*s,1.0,.86),(452,212,2.55*s,.72,.66),(464,230,2.5*s,.54,.54),(458,246,2.5*s,.66,.70),(452,255,2.5*s,.55,.74)])
    for bx,d0 in ((292,2.6),(451,2.5)):
        for k,(ang,comp) in enumerate(((-38,1.15),(-15,1.45),(8,1.5),(32,1.25),(78,.8))):
            a=math.radians(ang)*s*1; q0=W(bx,253,d0*s); dx,dy=-math.cos(a),math.sin(a)
            L=[(0,.0,.40),(.35,.10,.36),(.70,.16,.30),(.96,-.02,.24),(1.12,-.16,.07)]; pts=[]
            for u,sobe,r in L:
                q=q0+V((dx,dy,0))*(comp*u+.25); pts.append((q.x/U+300,262-(max(r*.92,.36+sobe-.10*u)/U),q.y,r*.95,r))
            tubo("dedo",pts,18,6); PES.append((q0.x+dx*(comp+.42),q0.y+dy*(comp+.42),dx,dy))
bpy.ops.object.select_all(action='SELECT'); bpy.context.view_layer.objects.active=bpy.data.objects["tronco"]; bpy.ops.object.join(); o=bpy.context.object; o.name="Basilisco_Corpo"
o.data.remesh_voxel_size=.045; bpy.ops.object.voxel_remesh()
m=o.modifiers.new("liso",'SMOOTH'); m.factor=.5; m.iterations=9; bpy.ops.object.modifier_apply(modifier="liso"); o.data.remesh_voxel_size=.032; bpy.ops.object.voxel_remesh(); bpy.ops.object.shade_smooth()
o.data.use_mirror_x=False; o.data.use_mirror_y=True; o["dedos"]=[c for q in PES for c in q]
bpy.ops.wm.save_as_mainfile(filepath=RAIZ+"/Basilisco_Corpo.blend"); d=o.dimensions; print("VERTS",len(o.data.vertices),"DIM",[round(v,2) for v in d],"zmin",round(min(v.co.z for v in o.data.vertices),2))
