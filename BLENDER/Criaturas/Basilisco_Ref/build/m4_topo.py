import bpy, sys, os
from mathutils import Vector as V
sc=bpy.context.scene; o=bpy.data.objects["Basilisco_ALTA"]; mt=o.data.materials[0]; nt=mt.node_tree; b=next(n for n in nt.nodes if n.type=="BSDF_PRINCIPLED"); src=b.inputs["Base Color"].links[0].from_socket
cam=sc.camera; cd=cam.data; cd.type="ORTHO"; cd.clip_end=500; cam.location=(0,0,60); cam.rotation_euler=(0,0,1.5707963*3); cd.ortho_scale=34; sc.render.resolution_x=34*64; sc.render.resolution_y=768; sc.render.film_transparent=True; sc.eevee.taa_render_samples=16
sc.render.filepath=os.path.abspath(sys.argv[-1]+"/topo_luz.png"); bpy.ops.render.render(write_still=True)
