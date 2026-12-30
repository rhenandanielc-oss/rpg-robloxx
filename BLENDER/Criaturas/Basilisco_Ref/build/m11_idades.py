# Corpos por idade do Basilisco (27/12): mesma malha, mesmos UVs, mesmos ossos (nomes) e mesmos clipes; so mudam as proporcoes.
# blender -b Basilisco_completo_v2.blend --python m11_idades.py -- <Filhote|Jovem|PreAdulto|Adulto> <saida.glb|-> [render.png]
import bpy, sys, os, math
from mathutils import Vector as V
ar=sys.argv[sys.argv.index("--")+1:]; ID,SAI=ar[0],ar[1]; PNG=ar[2] if len(ar)>2 else None
#            cabeca larg/alt, cabeca compr, olho, crista, fios de musgo, tapete de musgo, cauda, patas, pescoco grosso, membros
P={"Filhote":dict(cab=1.42,foc=.98,olho=1.42,cri=.36,fio=.34,cauda=.80,pata=1.16,pes=1.10,mem=1.06),
   "Jovem":dict(cab=1.22,foc=.99,olho=1.22,cri=.60,fio=.58,cauda=.90,pata=1.09,pes=1.06,mem=1.03),
   "PreAdulto":dict(cab=1.09,foc=1.0,olho=1.09,cri=.82,fio=.80,cauda=.96,pata=1.03,pes=1.03,mem=1.0),
   "Adulto":dict(cab=1,foc=1,olho=1,cri=1,fio=1,cauda=1,pata=1,pes=1,mem=1)}[ID]
A=bpy.data.objects["Basilisco_Rig"]; ms=[o for o in bpy.context.scene.objects if o.type=="MESH" and o.name.startswith("Basilisco_")]
for p in A.pose.bones: p.matrix_basis.identity()
B=A.data.bones; H={b.name:b.head_local.copy() for b in B}; PAI={b.name:b.parent.name if b.parent else None for b in B}
S={}
for n in H:
    s=V((1,1,1))
    if n in("Cabeca","Mandibula"): s=V((P["cab"],P["foc"],P["cab"]*(.94 if n=="Cabeca" else .9)))
    elif n.startswith(("Olho","Palpebra")): k=P["cab"]*(1+(P["olho"]-1)*.45); s=V((k,k,k))
    elif n.startswith("Musgo"): s=V((1,1,P["fio"]))
    elif n.startswith("Cauda"): s=V((1,P["cauda"],1))
    elif n.startswith("Pescoco"): s=V((P["pes"],.94 if ID=="Filhote" else 1,P["pes"]))
    elif n.startswith(("Mao","DedosE","DedosD","Pe","DedosPe")) and n not in("Peito","Pelve","Pescoco1","Pescoco2"): s=V((P["pata"],P["pata"],P["pata"]))
    elif n.startswith(("Antebraco","Canela")): s=V((P["mem"],P["mem"],1))
    S[n]=s
mul=lambda s,v:V((s.x*v.x,s.y*v.y,s.z*v.z))
N={}
def novo(n):
    if n in N: return N[n]
    p=PAI[n]; N[n]=H[n].copy() if not p else novo(p)+mul(S[p],H[n]-H[p]); 
    if n.startswith(("Mao","DedosE","DedosD","Pe","DedosPe")) and n not in("Peito","Pelve","Pescoco1","Pescoco2"): N[n].z=H[n].z
    return N[n]
for n in H: novo(n)
est={}
def membro(n): return n.startswith(("Braco","Antebraco","Mao","DedosE","DedosD","Coxa","Canela","PeE","PeD","DedosPe"))
def pe(n): return n.startswith(("Mao","DedosE","DedosD","PeE","PeD","DedosPe"))
# --- a crista abaixa: perfil do lombo por faixa de y (sem os espinhos)
C=bpy.data.objects["Basilisco_Corpo"]; faixas={}
EIXO=[(-12.4,6.4),(-8.8,5.4),(-5.8,5.0),(1.6,5.1),(7,4.3),(12.4,3.7),(17,3.3)]
def eixo(y):
    for (a,za),(b_,zb) in zip(EIXO,EIXO[1:]):
        if y<=b_: return za+(zb-za)*max(0,(y-a)/(b_-a))
    return EIXO[-1][1]
for v in C.data.vertices:
    if abs(v.co.x)<.6 and v.co.y>-12.4 and v.co.z>eixo(v.co.y)+.2 and v.normal.z>.1: faixas.setdefault(round(v.co.y/.5),[]).append(v.co.z)
perf={k:sorted(L)[int(len(L)*.22)] for k,L in faixas.items() if len(L)>3}
ks=sorted(perf); suav={k:sorted(perf[j] for j in ks if abs(j-k)<=3)[len([j for j in ks if abs(j-k)<=3])//2] for k in ks}
suav={k:sum(suav[j] for j in ks if abs(j-k)<=2)/sum(1 for j in ks if abs(j-k)<=2) for k in ks}
def lombo(y):
    k=y/.5; a=[j for j in ks if j<=k]; b=[j for j in ks if j>k]
    if not a: return suav[ks[0]]
    if not b: return suav[ks[-1]]
    i,j=a[-1],b[0]; return suav[i]+(suav[j]-suav[i])*(k-i)/(j-i)
OL=[H["OlhoE"]+V((.15,-.08,0)),H["OlhoD"]+V((-.15,-.08,0))]
def pre(co,o):
    c=co.copy()
    if o.name in("Basilisco_Corpo","Basilisco_Musgo") and c.y>-12.4 and abs(c.x)<2.4:
        z=lombo(c.y)-.1
        if c.z>z: c.z=z+(c.z-z)*P["cri"]
    if o.name=="Basilisco_Corpo":
        for e in OL:
            d=(co-e).length
            if d<1.5: t=1-d/1.5; c+=(co-e)*(P["olho"]-1)*.75*(t*t*(3-2*t))
    return c
for o in ms:
    nm={g.index:g.name for g in o.vertex_groups}; out=[]
    for v in o.data.vertices:
        co=pre(v.co,o); r=V(); t=0; baixo=o is C and v.co.z<1.5 and any(membro(nm[g.group]) and g.weight>.05 for g in v.groups)
        for g in v.groups:
            n=nm[g.group]
            if n not in H or g.weight<=0: continue
            if baixo and not membro(n):
                est[n]=max(est.get(n,0),g.weight); continue
            h=H[n].copy(); q=N[n].copy()
            if pe(n): h.z=0; q.z=0
            r+=(q+mul(S[n],co-h))*g.weight; t+=g.weight
        out.append(r/t if t else co)
    for v,c in zip(o.data.vertices,out): v.co=c
    o.data.update()
bpy.context.view_layer.objects.active=A; bpy.ops.object.mode_set(mode="EDIT")
T={b.name:b.tail_local.copy()-b.head_local for b in B}
for e in A.data.edit_bones: e.use_connect=False
for e in A.data.edit_bones:
    rol=e.roll; d=T[e.name]; e.head=N[e.name]; e.tail=N[e.name]+d; e.roll=rol          # mesma direcao: os clipes continuam valendo
bpy.ops.object.mode_set(mode="OBJECT")
z=min((o.matrix_world@v.co).z for o in ms if o.name=="Basilisco_Corpo" for v in o.data.vertices)
print("IDADE",ID,"estranhos",{k:round(x,2) for k,x in est.items()},"z min",round(z,3),"dim",[round(x,2) for x in C.dimensions],"lombo",[round(lombo(y),2) for y in(-12,-8,-4,0,4,8,12)])
if PNG:
    sc=bpy.context.scene; cam=bpy.data.objects["Cam"]; sc.camera=cam; cam.data.type="ORTHO"; sc.render.engine="BLENDER_WORKBENCH"; sc.display.shading.light="STUDIO"; sc.display.shading.color_type="TEXTURE"; sc.display.shading.show_cavity=True
    sc.render.resolution_x,sc.render.resolution_y=1100,520; sc.render.film_transparent=False
    for nome,pos,alvo,esc in(("lado",V((40,0,5)),V((0,0,4.6)),34),("tq",V((22,-34,14)),V((0,-3,4.2)),26),("rosto",V((14,-34,9)),V((0,-12.6,6.4)),11)):
        cam.location=pos; cam.rotation_euler=(alvo-pos).to_track_quat("-Z","Y").to_euler(); cam.data.ortho_scale=esc; sc.render.filepath=PNG.replace(".png","_"+nome+".png"); bpy.ops.render.render(write_still=True)
if SAI!="-":
    m=bpy.data.materials.new("M_Liso")
    for o in ms:
        for i in range(len(o.material_slots)): o.material_slots[i].material=m
        nm={g.index:g.name for g in o.vertex_groups}
        for v in o.data.vertices:
            gs=sorted(v.groups,key=lambda g:-g.weight)
            for g in gs[4:]: o.vertex_groups[g.group].remove([v.index])
    us=set()
    for o in ms:
        nm={g.index:g.name for g in o.vertex_groups}
        for v in o.data.vertices:
            for g in v.groups:
                if g.weight>.001: us.add(nm[g.group])
    for b in A.data.bones:
        if b.name in us: continue
        v=min(C.data.vertices,key=lambda v:(v.co-b.head_local).length); C.vertex_groups[b.name].add([v.index],.02,"REPLACE"); s=sum(g.weight for g in v.groups)
        for g in v.groups: g.weight/=s
        print("GARANTIDO",b.name)
    for o in bpy.context.scene.objects: o.select_set(o in ms or o is A)
    bpy.context.view_layer.objects.active=A
    bpy.ops.export_scene.gltf(filepath=os.path.abspath(SAI),export_format="GLB",use_selection=True,export_animations=False,export_skins=True,export_all_influences=False,export_tangents=False)
    print("EXPORT",round(os.path.getsize(SAI)/1e6,2),"MB")
