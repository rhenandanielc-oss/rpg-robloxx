import bpy,sys,os,json
from mathutils import Vector as V, Matrix as M
R=os.path.abspath(os.path.join(os.path.dirname(__file__),'..'))
for n in sys.argv[sys.argv.index('--')+1:]:
    bpy.ops.wm.open_mainfile(filepath=f'{R}/rig/{n}.blend'); s=bpy.context.scene; A=bpy.data.objects['Rig']; C=bpy.data.objects['Corpo']; k='Planar' if n.endswith('_voo') or n=='mariposa' else 'Parado'; d=json.load(open(f'{R}/clipes/{n}_{k}.json'))
    for p in A.pose.bones:
        v=d['ossos'].get(p.name); p.rotation_mode='QUATERNION'
        if v: p.rotation_quaternion=(v[3],v[0],v[1],v[2]); p.location=v[4:7]
    bpy.context.view_layer.update(); e=C.evaluated_get(bpy.context.evaluated_depsgraph_get()); m=e.to_mesh(); vs=[C.matrix_world@v.co for v in m.vertices]; dr=V((.7,-1,.42)).normalized(); q=(-dr).to_track_quat('-Z','Y'); L=[q.inverted()@v for v in vs]; mn=V([min(a[i] for a in L) for i in range(3)]); mx=V([max(a[i] for a in L) for i in range(3)]); c=q@((mn+mx)/2)
    s.render.engine='BLENDER_EEVEE'; s.render.film_transparent=False; s.view_settings.view_transform='Standard'; w=bpy.data.worlds.new('w'); s.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.75,.78,.82,1); w.node_tree.nodes['Background'].inputs[1].default_value=.85
    l=bpy.data.objects.new('S',bpy.data.lights.new('S','SUN')); l.data.energy=3; l.rotation_euler=(.6,.35,.4); s.collection.objects.link(l)
    cam=bpy.data.objects.new('C',bpy.data.cameras.new('C')); s.collection.objects.link(cam); s.camera=cam; cam.data.type='ORTHO'; cam.data.ortho_scale=max(mx.x-mn.x,mx.y-mn.y)*1.12; cam.location=c+dr*40; cam.rotation_euler=q.to_euler(); s.render.resolution_x=s.render.resolution_y=440; s.render.filepath=f'{R}/review/q/t_{n}.png'; bpy.ops.render.render(write_still=True)
