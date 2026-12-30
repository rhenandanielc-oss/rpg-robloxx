import bpy, sys, numpy as np
A=sys.argv[sys.argv.index("--")+1:]; ZA=float(A[0])
P=bpy.data.objects["Bufalo_Colossal"]; arm=bpy.data.objects["Bufalo_Rig"]; g={x.index:x.name for x in P.vertex_groups}
dom=np.array([g[max(v.groups,key=lambda q:q.weight).group] if v.groups else "" for v in P.data.vertices]); co0=np.array([v.co[:] for v in P.data.vertices])
cab=np.where(dom=="Cabeca")[0]; foc=cab[np.argsort(co0[cab,1])[:40]]    # 40 vertices da ponta do focinho (narinas)
olho=cab[np.argmin(np.abs(co0[cab,1]+11.2)+np.abs(co0[cab,2]-10.8)*0.3)]
cor=np.where(dom=="Corcova")[0]; tron=np.where(np.isin(dom,["Coluna1","Coluna2","Coluna3","Pelve"]))[0]
arm.animation_data_create()
for cl in A[1:]:
    act=bpy.data.actions["Bufalo_"+cl]; arm.animation_data.action=act; f0=int(act.frame_range[0]); n=int(act.frame_range[1])-f0+1; res=[]
    for q in range(n):
        bpy.context.scene.frame_set(f0+q); dg=bpy.context.evaluated_depsgraph_get(); ev=P.evaluated_get(dg); m=ev.to_mesh(); c=np.empty(len(m.vertices)*3); m.vertices.foreach_get("co",c); ev.to_mesh_clear(); c=c.reshape(-1,3)
        res.append((c[foc,2].max(), c[foc,2].min(), c[cor,2].max(), c[tron,2].max()))
    r=np.array(res); print("AGUA",cl,"Z_AGUA",ZA,"focinho topo min %.2f / base min %.2f | corcova max min %.2f | dorso max (min no clipe) %.2f"%(r[:,0].min(),r[:,1].min(),r[:,2].min(),r[:,3].min()))
