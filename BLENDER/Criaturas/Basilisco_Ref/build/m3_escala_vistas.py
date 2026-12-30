"""Escala X e Z x1,095 (proporcao do desenho aprovado) e render chapado (cor do Meshy) de lado/frente/costas em 64 px/stud."""
import bpy, sys, os, numpy as np
from mathutils import Matrix, Vector as V
sc=bpy.context.scene; o=bpy.data.objects["Basilisco_ALTA"]; me=o.data
if not o.get("esc"):
    me.transform(Matrix.Diagonal((1.095,1,1.095,1))); me.update(); o["esc"]=1; bpy.ops.wm.save_mainfile()
a=np.empty(len(me.vertices)*3); me.vertices.foreach_get("co",a); a=a.reshape(-1,3); print("CAIXA",a.min(0).round(3),a.max(0).round(3))
mt=me.materials[0]; nt=mt.node_tree; b=next(n for n in nt.nodes if n.type=="BSDF_PRINCIPLED"); src=b.inputs["Base Color"].links[0].from_socket
e=nt.nodes.new("ShaderNodeEmission"); nt.links.new(src,e.inputs[0]); s=next(n for n in nt.nodes if n.type=="OUTPUT_MATERIAL"); nt.links.new(e.outputs[0],s.inputs[0])
sc.world.node_tree.nodes["Background"].inputs[1].default_value=0; sc.view_settings.view_transform="Standard"; sc.eevee.taa_render_samples=8; sc.render.film_transparent=True
cam=sc.camera; cd=cam.data; cd.type="ORTHO"; cd.clip_end=500
for n,p,w in (("lado",(60,0,5.5),34),("ladoD",(-60,0,5.5),34),("frente",(0,-60,5.5),12),("costas",(0,60,5.5),12)):
    p=V(p); cam.location=p; cam.rotation_euler=(V((0,0,5.5))-p).to_track_quat("-Z","Y").to_euler(); sc.render.resolution_x=w*64; sc.render.resolution_y=768; cd.ortho_scale=w if w*64>768 else 12
    sc.render.filepath=os.path.abspath(sys.argv[-1]+f"/chapa_{n}.png"); bpy.ops.render.render(write_still=True)
