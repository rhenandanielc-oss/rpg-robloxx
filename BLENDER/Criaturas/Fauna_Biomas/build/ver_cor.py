import bpy,sys,os
from mathutils import Vector as V
R=os.path.abspath('.'); n=sys.argv[-1]; C=bpy.data.objects['Corpo']; sc=bpy.context.scene
mt=bpy.data.materials.new('v'); mt.use_nodes=True; t=mt.node_tree.nodes.new('ShaderNodeTexImage'); t.image=bpy.data.images.load(f'{R}/export/tex/T_{n}_cor.png'); mt.node_tree.links.new(t.outputs[0],mt.node_tree.nodes['Principled BSDF'].inputs['Base Color']); C.data.materials.clear(); C.data.materials.append(mt)
bb=[V(b) for b in C.bound_box]; c=sum(bb,V())/8; T=max(C.dimensions); sc.render.engine='BLENDER_EEVEE'; sc.view_settings.view_transform='Standard'; w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.86,.9,.96,1)
l=bpy.data.objects.new('S',bpy.data.lights.new('S','SUN')); l.data.energy=2.5; l.rotation_euler=(.6,.35,.4); sc.collection.objects.link(l); cam=bpy.data.objects.new('Cam',bpy.data.cameras.new('Cam')); sc.collection.objects.link(cam); sc.camera=cam; cam.data.type='ORTHO'; cam.data.ortho_scale=T*1.1; sc.render.resolution_x=sc.render.resolution_y=480
for i,d in enumerate(((0,-.01,1),(.6,-.8,.6),(.3,-.3,-1))): d=V(d).normalized(); cam.location=c+d*T*4; cam.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler(); sc.render.filepath=f'{R}/review/q/vc{i}.png'; bpy.ops.render.render(write_still=True)
