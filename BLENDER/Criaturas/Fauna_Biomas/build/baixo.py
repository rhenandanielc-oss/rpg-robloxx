"""vista por baixo e 3/4 por baixo de varios low. blender -b -P build/baixo.py -- nomes"""
import bpy,sys,os,math
from mathutils import Vector as V
R=os.path.abspath(os.path.join(os.path.dirname(__file__),'..')); ns=sys.argv[sys.argv.index('--')+1:]
for n in ns:
    bpy.ops.wm.open_mainfile(filepath=f'{R}/low/{n}.blend'); s=bpy.context.scene; o=bpy.data.objects['Corpo']; bb=[v.co for v in o.data.vertices]; mn=V([min(b[i] for b in bb) for i in range(3)]); mx=V([max(b[i] for b in bb) for i in range(3)]); c=(mn+mx)/2; T=max(mx-mn)*1.05
    s.render.engine='BLENDER_EEVEE'; s.view_settings.view_transform='Standard'; w=bpy.data.worlds.new('w'); s.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.8,.8,.82,1); w.node_tree.nodes['Background'].inputs[1].default_value=1.4
    cam=bpy.data.objects.new('C',bpy.data.cameras.new('C')); s.collection.objects.link(cam); s.camera=cam; cam.data.type='ORTHO'; cam.data.ortho_scale=T; s.render.resolution_x=s.render.resolution_y=700
    for i,d in enumerate(((0,0,-1),(.8,-1,-.7),(.8,-1,.8))): d=V(d).normalized(); cam.location=c+d*T*3; cam.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler(); s.render.filepath=f'{R}/review/q/b_{n}{i}.png'; bpy.ops.render.render(write_still=True)
