"""Confere o que vai para o jogo: abre o GLB num Blender vazio, toca o JSON final e mede/fotografa. 
blender -b --factory-startup -P build/k9_quadros.py -- <Idade> medir                -> tabela de todos os movimentos (chao, patas, altura)
blender -b --factory-startup -P build/k9_quadros.py -- <Idade> foto <prefixo> <vistas> <larg> <cor|-> <brilho|-> Clipe:q1,q2 Clipe:...   (env VARIANTE=... desloca)"""
import bpy,sys,os,json,numpy as np
from mathutils import Quaternion,Vector as V
_a=sys.argv[sys.argv.index("--")+1:]; ID=_a[0]; _B=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
bpy.ops.import_scene.gltf(filepath=_B+"/export/envio/Leao_%s.glb"%ID,bone_heuristic="BLENDER")
for o in list(bpy.data.objects):
    if o.name.startswith("Icosphere"): bpy.data.objects.remove(o)
arm=next(o for o in bpy.data.objects if o.type=="ARMATURE"); PB=arm.pose.bones; corpo=next(o for o in bpy.data.objects if o.type=="MESH" and "Sela" not in o.name)
for p in PB: p.rotation_mode="QUATERNION"
def carrega(n): return json.load(open(_B+"/export/clipes/json/%s.json"%n))
def aplica(d,f,base=None):
    for p in PB: p.matrix_basis.identity()
    for src,q in ((base,0),(d,f)):
        if not src: continue
        for b,a in src["ossos"].items(): x=a[q*7:q*7+7]; PB[b].rotation_quaternion=Quaternion((x[3],x[0],x[1],x[2])); PB[b].location=V(x[4:7])
    bpy.context.view_layer.update()
def malha():
    e=corpo.evaluated_get(bpy.context.evaluated_depsgraph_get()); m=e.to_mesh(); c=np.empty(len(m.vertices)*3,np.float32); m.vertices.foreach_get("co",c); e.to_mesh_clear(); return c.reshape(-1,3)@np.array(corpo.matrix_world.to_3x3()).T+np.array(corpo.matrix_world.translation)
if _a[1]=="medir":
    nm={g.index:g.name for g in corpo.vertex_groups}; dom=[nm[max(v.groups,key=lambda g:g.weight).group] for v in corpo.data.vertices]; G={p:np.array([i for i,k in enumerate(dom) if k in("Dedos_"+p,"Mao_"+p,"Metatarso_"+p)]) for p in("DD","DE","TD","TE")}; R={}
    base=carrega("Repouso"); C=malha(); print("REPOUSO_BIND z %.2f a %.2f x %.2f a %.2f y %.2f a %.2f"%(C[:,2].min(),C[:,2].max(),C[:,0].min(),C[:,0].max(),C[:,1].min(),C[:,1].max()))
    for arq in sorted(os.listdir(_B+"/export/clipes/json")):
        n=arq[:-5]
        if len(_a)>2 and n not in _a[2:]: continue
        if n.endswith('_Filhote') and ID!='Filhote': continue
        d=carrega(n); parc=len(d["ossos"])<63; Z=[]; T=[]
        for f in range(0,d["quadros"],max(1,d["quadros"]//24)): aplica(d,f,base if parc else None); C=malha(); Z.append([C[g,2].min() for g in G.values()]+[C[:,2].min(),C[:,2].max(),C[:,1].min(),C[:,1].max(),np.abs(C[:,0]).max()]); 
        Z=np.array(Z); R[n]=dict(patas_min=[round(float(x),2) for x in Z[:,:4].min(0)],patas_max=[round(float(x),2) for x in Z[:,:4].max(0)],min=round(float(Z[:,4].min()),2),max_do_min=round(float(Z[:,4].max()),2),topo=round(float(Z[:,5].max()),2),frente=round(float(-Z[:,6].min()),2),tras=round(float(Z[:,7].max()),2),meia_larg=round(float(Z[:,8].max()),2)); print("M %-18s min %.2f  maior-minimo %.2f  patas min %s max %s topo %.1f"%(n,R[n]["min"],R[n]["max_do_min"],R[n]["patas_min"],R[n]["patas_max"],R[n]["topo"]))
    _m=_B+"/export/clipes/medidas_%s.json"%ID; R={**(json.load(open(_m)) if len(_a)>2 and os.path.exists(_m) else {}),**R}; json.dump(R,open(_m,"w"),indent=0); print("MEDIR_OK")   # medicao parcial junta com a anterior
else:
    _pre,_vis,larg,cor,bri=_a[2:7]; pre=_pre; clipes=_a[7:]; sys.argv=["x","--",_pre+"_x",_vis,larg,cor,"-",bri]; _k=open(_B+"/build/k_ver.py",encoding="utf-8").read(); _i=_k.index("quad=[None]"); exec(_k[:_i]); _H=int(int(larg)*.72); sc.render.resolution_x,sc.render.resolution_y=int(larg),_H; sc.render.resolution_percentage=100; base=carrega("Repouso")
    for cl in clipes:
        n,q=cl.split(":"); d=carrega(n)
        for f in q.split(","):
            aplica(d,min(int(f),d["quadros"]-1),base if len(d["ossos"])<63 else None)
            for v in _vis.split(","):
                az,el,dd,al=VIS[v]; az,el=math.radians(az),math.radians(el); al=V(al)+V((0,0,CZ))
                if v.startswith(("rosto","boca")): al=arm.matrix_world@((PB["Cabeca"].head+PB["Cabeca"].tail)*.5+V((0,-.4,-.6)))
                cam.location=al+V((-math.sin(az)*math.cos(el),-math.cos(az)*math.cos(el),math.sin(el)))*dd*ESC; cam.rotation_euler=(al-cam.location).to_track_quat("-Z","Y").to_euler(); sc.render.filepath=os.path.abspath("%s_%s_%s_%03d.png"%(_pre,n,v,int(f))); bpy.ops.render.render(write_still=True)
    print("FOTOS_OK")
