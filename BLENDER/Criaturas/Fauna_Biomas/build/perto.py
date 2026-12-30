"""vista de perto. blender -b arquivo -P build/perto.py -- saida.png dx dy dz cx cy cz tamanho [mais direcoes...]"""
import bpy,sys,os
from mathutils import Vector as V
a=sys.argv[sys.argv.index('--')+1:]; s=bpy.context.scene; d=V([float(x) for x in a[1:4]]).normalized(); c=V([float(x) for x in a[4:7]]); s.render.engine='BLENDER_EEVEE'; s.view_settings.view_transform='Standard'; w=bpy.data.worlds.new('w'); s.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.8,.8,.82,1); w.node_tree.nodes['Background'].inputs[1].default_value=1.2
cam=bpy.data.objects.new('C',bpy.data.cameras.new('C')); s.collection.objects.link(cam); s.camera=cam; cam.data.type='ORTHO'; cam.data.ortho_scale=float(a[7]); s.render.resolution_x=s.render.resolution_y=800; cam.location=c+d*30; cam.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler(); s.render.filepath=os.path.abspath(a[0]); bpy.ops.render.render(write_still=True)
