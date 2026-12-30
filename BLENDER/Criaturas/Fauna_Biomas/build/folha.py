"""Folha de quadros a partir dos JSON (confere a mesma conversao que vai para o jogo). blender -b rig/x.blend -P build/folha.py -- nome [Clipe,Clipe] -> review/f_<nome>.jpg (via montar_folha.py)"""
import bpy, sys, os, json, glob, math
from mathutils import Vector as V, Matrix as M
R=os.path.abspath(os.path.join(os.path.dirname(__file__),'..')); a=sys.argv[sys.argv.index('--')+1:]; n=a[0]; so=a[1].split(',') if len(a)>1 and a[1] else None
sc=bpy.context.scene; A=bpy.data.objects['Rig']; C=bpy.data.objects['Corpo']; bb=[V(b) for b in C.bound_box]; mn=V([min(b[i] for b in bb) for i in range(3)]); mx=V([max(b[i] for b in bb) for i in range(3)]); T=max(mx-mn); c=(mn+mx)/2; voa=n.endswith('_voo') or n=='mariposa'
sc.render.engine='BLENDER_EEVEE'; sc.eevee.taa_render_samples=4; sc.view_settings.view_transform='Standard'; sc.render.resolution_x=sc.render.resolution_y=230
w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.75,.78,.82,1); w.node_tree.nodes['Background'].inputs[1].default_value=.8
l=bpy.data.objects.new('S',bpy.data.lights.new('S','SUN')); l.data.energy=3; l.rotation_euler=(.6,.35,.4); sc.collection.objects.link(l)
m=bpy.data.meshes.new('Chao'); m.from_pydata([(-60,-60,0),(60,-60,0),(60,60,0),(-60,60,0)],[],[(0,1,2,3)]); o=bpy.data.objects.new('Chao',m); sc.collection.objects.link(o); mt=bpy.data.materials.new('Chao'); mt.use_nodes=True; mt.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value=(.23,.25,.17,1); m.materials.append(mt); o.hide_render=voa
cam=bpy.data.objects.new('Cam',bpy.data.cameras.new('Cam')); sc.collection.objects.link(cam); sc.camera=cam; cam.data.type='ORTHO'; al=V((0,c.y,mn.z+(mx.z-mn.z)*(.45 if not voa else .5)))
def olha(d,k): d=V(d).normalized(); cam.location=al+d*T*4; cam.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler(); cam.data.ortho_scale=T*k
fs=sorted(glob.glob(f'{R}/clipes/{n}_*.json')); L=[]
for f in fs:
    k=os.path.basename(f)[len(n)+1:-5]
    if k.startswith(("voo_","brejo_")) or (so and k not in so): continue
    d=json.load(open(f)); N=d['quadros']; NL,NP=6,4; L.append(k)
    for t,(nv,vista) in enumerate(((NL,((1,-.06,.10),1.18)),(NP,((.75,-1,.55),1.12)))):
        olha(*vista)
        for j in range(nv):
            i=min(N-1,round(j*(N-(0 if d['loop'] else 1))/(nv-(0 if d['loop'] else 1))))
            for p in A.pose.bones:
                v=d['ossos'].get(p.name); p.rotation_mode='QUATERNION'
                if v: x=v[i*7:i*7+7]; p.rotation_quaternion=(x[3],x[0],x[1],x[2]); p.location=x[4:7]
                else: p.matrix_basis=M()
            sc.render.filepath=f'{R}/review/q/{n}_{k}_{t}{j}.png'; bpy.ops.render.render(write_still=True)
json.dump(L,open(f'{R}/review/q/{n}.json','w'))
