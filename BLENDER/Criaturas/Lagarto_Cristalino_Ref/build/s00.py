import bpy,os,numpy as np; from mathutils import Matrix as M
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=os.path.abspath('sela/m/modelo.glb')); s=[o for o in bpy.context.selected_objects if o.type=='MESH'][0]; c=np.array([(s.matrix_world@v.co)[:] for v in s.data.vertices])
print('MAT',[ (n.image.name,n.image.size[:]) for n in s.data.materials[0].node_tree.nodes if n.type=='TEX_IMAGE'])
for nm,m in (('manta tras',(c[:,0]>.35)&(c[:,0]<.6)),('manta frente',(c[:,0]<-.45)&(c[:,0]>-.7)),('meio aba',(c[:,0]>-.3)&(c[:,0]<.2))):
    print(nm,[(round(y,2),*[round(float(x),2) for x in np.percentile(q,[2,50,98])]) for y in np.arange(-.9,.01,.1) if len(q:=c[m&(abs(c[:,1]-y)<.05),2])])
print('assento meio z',[round(float(c[(abs(c[:,1])<.15)&(abs(c[:,0]-x)<.06),2].max()),2) for x in np.arange(-.8,.96,.1)])
