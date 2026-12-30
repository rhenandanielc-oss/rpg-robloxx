"""grade a partir de low/x.blend. blender -b low/x.blend -P build/grade_low.py"""
import bpy,os,sys,math,json
from mathutils import Vector as V
R=os.path.abspath(os.path.join(os.path.dirname(__file__),'..')); n=os.path.basename(bpy.data.filepath)[:-6]; o=bpy.data.objects['Corpo']; bb=[v.co for v in o.data.vertices]; mn=V([min(b[i] for b in bb) for i in range(3)]); mx=V([max(b[i] for b in bb) for i in range(3)]); c=(mn+mx)/2; T=max(mx-mn)*1.06; s=bpy.context.scene
for x in list(s.objects):
    if x is not o: bpy.data.objects.remove(x)
s.render.engine='BLENDER_EEVEE'; s.view_settings.view_transform='Standard'; w=bpy.data.worlds.new('w'); s.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.8,.8,.82,1); w.node_tree.nodes['Background'].inputs[1].default_value=.9
l=bpy.data.objects.new('S',bpy.data.lights.new('S','SUN')); l.data.energy=2.5; l.rotation_euler=(.7,.3,.5); s.collection.objects.link(l); cam=bpy.data.objects.new('C',bpy.data.cameras.new('C')); s.collection.objects.link(cam); s.camera=cam; cam.data.type='ORTHO'; cam.data.ortho_scale=T
s.render.resolution_x=s.render.resolution_y=820; json.dump(dict(c=list(c),T=T),open(f'{R}/review/_g_{n}.json','w'))
for i,d in enumerate(((1,0,0),(0,-1,0),(0,0,1))): d=V(d); cam.location=c+d*T*3; cam.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler() if i<2 else (0,0,0); s.render.filepath=f'{R}/review/_g_{n}{i}.png'; bpy.ops.render.render(write_still=True)
