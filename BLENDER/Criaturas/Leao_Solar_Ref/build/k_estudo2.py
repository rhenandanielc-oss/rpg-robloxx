import bpy,sys,os,numpy as np,math
from mathutils import Vector as V
z=np.load("export/clipes/estudo.npz"); co,C,jub,cab=z["co"],z["C"],z["jub"],z["cab"]; o=bpy.data.objects["Leao_Solar_E4b"]; me=o.data
A=next(a for a in bpy.data.objects if a.type=="ARMATURE")
for n in("Orelha_D","Orelha_E","Cabeca","Pescoco1","Pescoco2","Palpebra_D","Labio_D","Mandibula"): b=A.data.bones[n]; print(n,[round(x,2) for x in b.head_local],[round(x,2) for x in b.tail_local])
nm={g.index:g.name for g in o.vertex_groups}
for lado in("Orelha_D","Orelha_E"):
    s=[v.index for v in me.vertices if any(nm[g.group]==lado and g.weight>.3 for g in v.groups)]; print(lado,len(s),co[s].min(0).round(2),co[s].max(0).round(2),C[s].mean(0).round(2))
sat=(C.max(1)-C.min(1))/(C.max(1)+1e-6); q=lambda x,a,b:np.clip((x-a)/(b-a),0,1)**2*(3-2*np.clip((x-a)/(b-a),0,1))
M=q(sat,.60,.80)*q(-co[:,1],1.0,4.0)*q(co[:,2],3.2,4.6); M=np.maximum(M,q(jub,.25,.6))
ca=me.color_attributes.new("M","FLOAT_COLOR","POINT"); ca.data.foreach_set("color",np.c_[M,1-M,np.zeros_like(M),np.ones_like(M)].astype(np.float32).ravel())
m=bpy.data.materials.new("mm"); m.use_nodes=True; nt=m.node_tree; a=nt.nodes.new("ShaderNodeVertexColor"); a.layer_name="M"; nt.links.new(a.outputs[0],nt.nodes["Principled BSDF"].inputs["Base Color"]); me.materials[0]=m
sys.argv=["x","--","review/jogo/q/mm","lado,rosto,rosto3,tqe","640"]; exec(open("build/k_ver.py",encoding="utf-8").read())
