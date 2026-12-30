import bpy, sys, numpy as np
A=sys.argv[sys.argv.index("--")+1:]; ZA=float(A[0])
P=bpy.data.objects["Bufalo_Colossal"]; RG=bpy.data.objects["Bufalo_Colossal_Rigidos"]; arm=bpy.data.objects["Bufalo_Rig"]
def dom(o):
    g={x.index:x.name for x in o.vertex_groups}; return np.array([g[max(v.groups,key=lambda q:q.weight).group] if v.groups else "" for v in o.data.vertices])
DP=dom(P); DR=dom(RG)
cab=np.where(np.isin(DP,["Cabeca","Mandibula"]))[0]; bar=np.where(DP=="Barba")[0]; chi=np.where(DR=="Cabeca")[0]
def m(o):
    dg=bpy.context.evaluated_depsgraph_get(); ev=o.evaluated_get(dg); me=ev.to_mesh(); c=np.empty(len(me.vertices)*3); me.vertices.foreach_get("co",c); ev.to_mesh_clear(); return c.reshape(-1,3)
arm.animation_data_create()
for cl in A[1:]:
    act=bpy.data.actions["Bufalo_"+cl]; arm.animation_data.action=act; f0=int(act.frame_range[0]); n=int(act.frame_range[1])-f0+1; r=[]
    for q in range(n):
        bpy.context.scene.frame_set(f0+q); c=m(P); cr=m(RG)
        r.append((c[cab,2].min(), c[bar,2].min(), cr[chi,2].min(), float((c[cab,2]<ZA).mean())))
    r=np.array(r); print("CAB",cl,"agua",ZA,"cabeca+mandibula min %.2f | barba min %.2f | chifres min %.2f | fracao da cabeca submersa max %.2f"%(r[:,0].min(),r[:,1].min(),r[:,2].min(),r[:,3].max()))
