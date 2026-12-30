import bpy, sys, os
from mathutils import Vector as V
sc=bpy.context.scene; o=bpy.data.objects["Basilisco_ALTA"]; m=bpy.data.materials.new("S"); m.use_nodes=True; nt=m.node_tree; nt.nodes.clear(); e=nt.nodes.new("ShaderNodeEmission"); e.inputs[0].default_value=(1,1,1,1); s=nt.nodes.new("ShaderNodeOutputMaterial"); nt.links.new(e.outputs[0],s.inputs[0])
o.data.materials.clear(); o.data.materials.append(m); sc.world.node_tree.nodes["Background"].inputs[1].default_value=0; sc.view_settings.view_transform="Standard"; sc.eevee.taa_render_samples=1
cam=sc.camera; cd=cam.data; cd.type="ORTHO"; cd.clip_end=500; sc.render.resolution_x=2048; sc.render.resolution_y=768
for n,p,sz in (("lado",(60,0,6),34),("frente",(0,-60,6),34),("costas",(0,60,6),34)):
    p=V(p); cam.location=p; cam.rotation_euler=(V((0,0,6))-p).to_track_quat("-Z","Y").to_euler(); cd.ortho_scale=sz; sc.render.filepath=os.path.abspath(sys.argv[-1]+f"/sil_{n}.png"); bpy.ops.render.render(write_still=True)
