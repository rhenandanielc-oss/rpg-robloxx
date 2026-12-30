import bpy,sys,json,os
import numpy as np
A=bpy.data.objects["Basilisco_Rig"]; C=bpy.data.objects["Basilisco_Corpo"]; me=C.data; g={x.index:x.name for x in C.vertex_groups}
dom=[]; 
for v in me.vertices: w=max(v.groups,key=lambda q:q.weight); dom.append(g[w.group])
dom=np.array(dom); reg={"barriga":np.isin(dom,["Pelve","Coluna1","Coluna2","Peito"]),"cabeca":np.isin(dom,["Cabeca","Mandibula","Pescoco1","Pescoco2"]),"cauda":np.char.startswith(dom.astype(str),"Cauda"),"pes":np.char.startswith(dom.astype(str),("Mao")) | np.char.startswith(dom.astype(str),"Ded")|np.char.startswith(dom.astype(str),"Pe")&~np.isin(dom,["Pelve","Peito","Pescoco1","Pescoco2"])}
for n in sys.argv[sys.argv.index("--")+1].split(","):
    d=json.load(open(f"clipes/Basilisco_{n}.json")); N=d["quadros"]; r={k:9. for k in reg}
    for i in (range(0,N,max(1,N//10)) if d["loop"] else [N-1]):
        for p in A.pose.bones:
            v=d["ossos"].get(p.name); p.rotation_mode="QUATERNION"
            if v: x=v[i*7:i*7+7]; p.rotation_quaternion=(x[3],x[0],x[1],x[2]); p.location=x[4:7]
            else: p.rotation_quaternion=(1,0,0,0); p.location=(0,0,0)
        bpy.context.view_layer.update(); e=C.evaluated_get(bpy.context.evaluated_depsgraph_get()); co=np.empty(len(e.data.vertices)*3); e.data.vertices.foreach_get("co",co); z=co.reshape(-1,3)[:,2]
        for k,m in reg.items(): r[k]=min(r[k],z[m].min())
    print("Z",n,{k:round(float(v),2) for k,v in r.items()})
