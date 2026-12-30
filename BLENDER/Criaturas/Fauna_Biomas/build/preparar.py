"""Malha do Meshy -> limpa, em studs, olhando para -Y, pes em z=0, eixo no centro. blender -b -P build/preparar.py -- nome ...
Sai low/<nome>.blend (objeto Corpo) e review/g_<nome>.png (grade de leitura: lado, frente, cima; linhas a cada .5)."""
import bpy, sys, os, math, numpy as np
from mathutils import Vector as V, Matrix as M
R=os.path.abspath(os.path.join(os.path.dirname(__file__),'..')); sys.path.insert(0,R+'/build'); from dados import TAM
for n in sys.argv[sys.argv.index('--')+1:]:
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=f'{R}/modelo/{n}/{n}.glb')
    o=[x for x in bpy.data.objects if x.type=='MESH'][0]; [bpy.data.objects.remove(x) for x in list(bpy.data.objects) if x is not o and x.type!='MESH']
    o.parent=None; me=o.data; me.transform(o.matrix_world); o.matrix_world=M(); o.name='Corpo'; me.name='Corpo'
    if n=='mariposa': me.transform(M.Rotation(math.radians(90),4,'X'))
    bpy.context.view_layer.objects.active=o; o.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.mesh.remove_doubles(threshold=1e-5); bpy.ops.object.mode_set(mode='OBJECT')
    co=np.empty(len(me.vertices)*3); me.vertices.foreach_get('co',co); co=co.reshape(-1,3); mn,mx=co.min(0),co.max(0); e,v=TAM[n]; k=v/(mx-mn)['xyz'.index(e)]
    tr=V((-(mn[0]+mx[0])/2,-(mn[1]+mx[1])/2,-mn[2])); me.transform(M.Scale(k,4)@M.Translation(tr)); 
    co=(co+np.array(tr))*k
    # eixo: pes (abaixo de 6% da altura) definem o centro em x quando ha pes; y=0 no meio dos pes
    if not n.endswith('_voo') and n!='mariposa':
        p=co[co[:,2]<.06*co[:,2].max()]; dx,dy=-(p[:,0].min()+p[:,0].max())/2,-(p[:,1].min()+p[:,1].max())/2; me.transform(M.Translation((dx,dy,0))); co=co+[dx,dy,0]
    print('INFO',n,'verts',len(co),'dim',np.round(co.max(0)-co.min(0),2),'min',np.round(co.min(0),2))
    bpy.ops.wm.save_as_mainfile(filepath=f'{R}/low/{n}.blend',compress=True)
    s=bpy.context.scene; s.render.engine='BLENDER_EEVEE'; s.view_settings.view_transform='Standard'; w=bpy.data.worlds.new('w'); s.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.8,.8,.82,1); w.node_tree.nodes['Background'].inputs[1].default_value=.9
    l=bpy.data.objects.new('S',bpy.data.lights.new('S','SUN')); l.data.energy=2.5; l.rotation_euler=(.7,.3,.5); s.collection.objects.link(l)
    cam=bpy.data.objects.new('C',bpy.data.cameras.new('C')); s.collection.objects.link(cam); s.camera=cam; cam.data.type='ORTHO'; mn,mx=co.min(0),co.max(0); c=(mn+mx)/2; T=max(mx-mn)*1.06; cam.data.ortho_scale=T
    s.render.resolution_x=s.render.resolution_y=820; import json; json.dump(dict(c=list(map(float,c)),T=float(T)),open(f'{R}/review/_g_{n}.json','w'))
    for i,d in enumerate(((1,0,0),(0,-1,0),(0,0,1))):    # lado visto de +X (frente para a esquerda), frente, cima (frente para baixo)
        d=V(d); cam.location=V(c)+d*float(T)*3; cam.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler() if i<2 else (0,0,0); s.render.filepath=f'{R}/review/_g_{n}{i}.png'; bpy.ops.render.render(write_still=True)
