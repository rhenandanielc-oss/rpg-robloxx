import bpy, sys, os
from mathutils import Vector as V
sc=bpy.context.scene; cam=sc.camera; cd=cam.data; cd.type="ORTHO"; cd.clip_end=500; sc.view_settings.view_transform="Standard"; out=os.path.abspath(sys.argv[-1])
for m in bpy.data.materials:
    if m.name=="M_Basilisco": nt=m.node_tree; e=nt.nodes.new("ShaderNodeEmission"); nt.links.new(nt.nodes["cor"].outputs[0],e.inputs[0]); nt.links.new(e.outputs[0],nt.nodes["Material Output"].inputs[0])
sc.render.resolution_x=1200; sc.render.resolution_y=750; sc.eevee.taa_render_samples=8
cam.location=(60,-12.5,6.75); cam.rotation_euler=(1.5707963,0,1.5707963); cd.ortho_scale=8; sc.render.filepath=out+"/g_cab.png"; bpy.ops.render.render(write_still=True)
