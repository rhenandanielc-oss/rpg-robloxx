# Corpos por idade do Bufalo Colossal (27/12): mesma base aprovada, mesmos UVs, ossos e clipes; so mudam as proporcoes e o peso da malha.
# blender -b montaria/Bufalo_M1_sela.blend -P build/j2_idades.py -- <Filhote|Jovem|PreAdulto|Adulto> <saida.glb|-> [render.png]
import bpy, sys, os, math
from mathutils import Vector as V
ar=sys.argv[sys.argv.index("--")+1:]; ID,SAI=ar[0],ar[1]; PNG=ar[2] if len(ar)>2 else None
B0=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
#  cab larg/alt cabeca, foc comprimento da cabeca, chi chifre, bar barba, cor corcova, jub juba/pescoco, tro largura do tronco, ven altura da barriga, per grossura das pernas, com comprimento do tronco, red triangulos
P={"Filhote":dict(cab=1.16,foc=.88,chi=.20,bar=.25,cor=.12,jub=.68,tro=.68,ven=.66,per=.82,com=.84,red=.50),
   "Jovem":dict(cab=1.08,foc=.95,chi=.46,bar=.55,cor=.50,jub=.84,tro=.82,ven=.82,per=.91,com=.94,red=.62),
   "PreAdulto":dict(cab=1.03,foc=.98,chi=.78,bar=.80,cor=.80,jub=.94,tro=.93,ven=.93,per=.97,com=.98,red=1),
   "Adulto":dict(cab=1,foc=1,chi=1,bar=1,cor=1,jub=1,tro=1,ven=1,per=1,com=1,red=1)}[ID]
A=bpy.data.objects["Bufalo_Rig"]; C=bpy.data.objects["Bufalo_Colossal"]; R=bpy.data.objects["Bufalo_Colossal_Rigidos"]; s=bpy.data.objects.get("Bufalo_Colossal_Sela")
if s: bpy.data.objects.remove(s,do_unlink=True)
A.animation_data_clear()
for p in A.pose.bones:
    for c in p.constraints: c.mute=True
    p.matrix_basis.identity()
ms=[C,R]; B=A.data.bones; H={b.name:b.head_local.copy() for b in B}; PAI={b.name:b.parent.name if b.parent else None for b in B}
PERNA=("Escapula","Braco","Antebraco","Canela","Quartela","Coxa","Perna"); S={}
for n in H:
    v=V((1,1,1))
    if n in("Cabeca","Mandibula"): v=V((P["cab"],P["foc"],P["cab"]))
    elif n=="Barba": v=V((P["cab"]*.9,P["bar"]*.7+.3,P["bar"]))
    elif n.startswith("Pescoco"): v=V((P["jub"],P["com"],P["jub"]*.5+.5))
    elif n in("Coluna3","Corcova"): v=V((P["jub"]*.5+P["tro"]*.5,P["com"],1))
    elif n in("Coluna1","Coluna2","Pelve"): v=V((P["tro"],P["com"],1))
    elif n.startswith("Escapula"): v=V((P["jub"],P["com"]*.5+.5,1))
    elif n.startswith("Cauda"): v=V((P["per"],P["per"],.92 if ID in("Filhote","Jovem") else 1))
    elif n.startswith(PERNA): v=V((P["per"],P["per"],1))
    S[n]=v
mul=lambda a,v:V((a.x*v.x,a.y*v.y,a.z*v.z)); N={}
def novo(n):
    if n in N: return N[n]
    p=PAI[n]; N[n]=H[n].copy() if not p else novo(p)+mul(S[p],H[n]-H[p])
    if n.startswith(PERNA): N[n].z=H[n].z
    return N[n]
for n in H: novo(n)
eh=lambda n,L:n.startswith(L)
def macio(t,k,a): return t*k+(1-k)*a*(1-math.exp(-t/a))                       # aperta o que passa da linha sem quebrar a curva
def pre(co,cabe,perna):
    c=co.copy(); f=max(0,1-cabe)
    if c.z>11.6: c.z=c.z+(11.6+macio(c.z-11.6,P["cor"],1.1)-c.z)*f
    if c.z<8.2: c.z=c.z+((8.2-(8.2-c.z)*P["ven"])-c.z)*f*max(0,1-perna*1.4)
    return c
# chifres: cada um encolhe em volta da propria base
gc=R.vertex_groups["Cabeca"].index; chif=[v.index for v in R.data.vertices if any(g.group==gc and g.weight>.5 for g in v.groups)]
from mathutils.bvhtree import BVHTree
_c=set(chif); arv=BVHTree.FromPolygons([v.co.copy() for v in R.data.vertices],[tuple(p.vertices) for p in R.data.polygons if all(i in _c for i in p.vertices)])
for lado in(-1,1):
    L=[i for i in chif if R.data.vertices[i].co.x*lado>0]; L.sort(key=lambda i:abs(R.data.vertices[i].co.x)); b=V()
    for i in L[:60]: b+=R.data.vertices[i].co/60
    # o chifre antigo continua por baixo, preso na cabeca: encolhe junto (e entra no novo)
    for v in C.data.vertices:
        if v.co.x*lado<1.5 or v.co.y>-9.6 or v.co.z<8: continue
        q=arv.find_nearest(v.co)
        if q[0] is None or q[3]>.42: continue
        t=min(1,max(0,(abs(v.co.x)-1.5)/.6)); k=1-(1-P["chi"]*(.94 if P["chi"]<1 else 1))*t; v.co=b+(v.co-b)*k
    for i in L: v=R.data.vertices[i]; v.co=b+(v.co-b)*P["chi"]
    if P["chi"]<.6:                                                            # a pele em volta do toco volta a ficar lisa
        VZ={}
        for e in C.data.edges: x,y=e.vertices; VZ.setdefault(x,[]).append(y); VZ.setdefault(y,[]).append(x)
        perto=[v.index for v in C.data.vertices if (v.co-b).length<1.5 and v.index in VZ]
        for _ in range(14):
            nv={i:C.data.vertices[i].co*.45+sum((C.data.vertices[j].co for j in VZ[i]),V())/len(VZ[i])*.55 for i in perto}
            for i,c in nv.items(): C.data.vertices[i].co=c
for o in ms:
    nm={g.index:g.name for g in o.vertex_groups}; out=[]
    for v in o.data.vertices:
        W={}; 
        for g in v.groups:
            n=nm[g.group]
            if n in H and g.weight>0: W[n]=W.get(n,0)+g.weight
        t=sum(W.values())
        if not t: out.append(v.co.copy()); continue
        cabe=sum(w for n,w in W.items() if n in("Cabeca","Mandibula","Barba"))/t; per=sum(w for n,w in W.items() if eh(n,PERNA) and not n.startswith("Escapula"))/t
        co=pre(v.co,cabe,per) if o is C else v.co; r=V()
        for n,w in W.items():
            h,q=H[n].copy(),N[n].copy()
            if eh(n,PERNA): h.z=0; q.z=0
            r+=(q+mul(S[n],co-h))*w
        out.append(r/t)
    for v,c in zip(o.data.vertices,out): v.co=c
    o.data.update()
# a corcova baixa leva o osso junto; os outros ossos so mudam de lugar, com a mesma direcao (os clipes continuam valendo)
bpy.context.view_layer.objects.active=A; bpy.ops.object.mode_set(mode="EDIT"); T={b.name:b.tail_local.copy()-b.head_local for b in B}
for e in A.data.edit_bones: e.use_connect=False
for e in A.data.edit_bones: rol=e.roll; d=T[e.name]; e.head=N[e.name]; e.tail=N[e.name]+d; e.roll=rol
bpy.ops.object.mode_set(mode="OBJECT")
if P["red"]<1:
    for o in ms:
        m=o.modifiers.new("Leve","DECIMATE"); m.ratio=P["red"]; m.use_collapse_triangulate=True; bpy.context.view_layer.objects.active=o
        while o.modifiers[0].name!="Leve": bpy.ops.object.modifier_move_up(modifier="Leve")
        bpy.ops.object.modifier_apply(modifier="Leve")
        for f in o.data.polygons: f.use_smooth=True
tri=lambda o:sum(len(p.vertices)-2 for p in o.data.polygons); zs=[(o.matrix_world@v.co).z for o in ms for v in o.data.vertices]
omb=max(v.co.z for v in C.data.vertices); print("IDADE",ID,"z",round(min(zs),2),round(max(zs),2),"corcova",round(omb,2),"dim",[round(x,1) for x in C.dimensions],"tris",tri(C),tri(R))
if PNG:
    sc=bpy.context.scene; cam=bpy.data.objects.new("CamJ",bpy.data.cameras.new("CamJ")); sc.collection.objects.link(cam); sc.camera=cam; cam.data.type="ORTHO"; cam.data.clip_end=500; sc.render.engine="BLENDER_WORKBENCH"; sc.display.shading.light="STUDIO"; sc.display.shading.color_type="TEXTURE"; sc.display.shading.show_cavity=True; sc.display.shading.show_specular_highlight=False
    nt=bpy.data.materials["M_Bufalo_Colossal"].node_tree
    for n in nt.nodes: n.select=False
    tx=next(n for n in nt.nodes if n.type=="TEX_IMAGE" and "cor" in n.image.name); nt.nodes.active=tx
    if len(ar)>3: tx.image=bpy.data.images.load(os.path.abspath(ar[3]))
    A.hide_render=True; sc.render.resolution_x,sc.render.resolution_y=700,520; sc.display.shading.background_type="VIEWPORT"; sc.display.shading.background_color=(.62,.62,.6)
    for nome,pos,alvo,esc in(("lado",V((60,0,8)),V((0,.5,7.6)),30),("tq",V((38,-52,22)),V((0,-2,7.4)),27)):
        cam.location=pos; cam.rotation_euler=(alvo-pos).to_track_quat("-Z","Y").to_euler(); cam.data.ortho_scale=esc; sc.render.filepath=os.path.abspath(PNG.replace(".png","_"+nome+".png")); bpy.ops.render.render(write_still=True)
if SAI!="-":
    m=bpy.data.materials.new("M_Liso")
    for o in ms:
        for i in range(len(o.material_slots)): o.material_slots[i].material=m
        for v in o.data.vertices:
            for g in sorted(v.groups,key=lambda g:-g.weight)[4:]: o.vertex_groups[g.group].remove([v.index])
            t=sum(g.weight for g in v.groups)
            for g in v.groups: g.weight/=t or 1
    us=set()
    for o in ms:
        nm={g.index:g.name for g in o.vertex_groups}
        for v in o.data.vertices:
            for g in v.groups:
                if g.weight>.001: us.add(nm[g.group])
    for b in A.data.bones:
        if b.name in us: continue
        v=min(C.data.vertices,key=lambda v:(v.co-b.head_local).length)
        if b.name not in C.vertex_groups: C.vertex_groups.new(name=b.name)
        C.vertex_groups[b.name].add([v.index],.02,"REPLACE"); t=sum(g.weight for g in v.groups)
        for g in v.groups: g.weight/=t
        print("GARANTIDO",b.name)
    for o in bpy.context.scene.objects: o.select_set(o in ms or o is A)
    bpy.context.view_layer.objects.active=A
    bpy.ops.export_scene.gltf(filepath=os.path.abspath(SAI),export_format="GLB",use_selection=True,export_animations=False,export_skins=True,export_all_influences=False,export_tangents=False)
    print("EXPORT",round(os.path.getsize(SAI)/1e6,2),"MB")
