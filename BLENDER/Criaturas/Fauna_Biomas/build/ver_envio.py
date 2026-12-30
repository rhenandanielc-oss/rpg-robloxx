import bpy,sys,os,math
from mathutils import Vector as V
R=os.path.abspath(os.path.join(os.path.dirname(__file__),'..')); N=sys.argv[sys.argv.index('--')+1:]
bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene; x=0
for n in N:
    a=set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=f'{R}/export/envio/{n}.glb'); nv=[o for o in bpy.data.objects if o not in a]; me=[o for o in nv if o.type=='MESH' and 'Corpo' in o.name][0]
    im=[t.image.name+str(tuple(t.image.size)) for t in me.data.materials[0].node_tree.nodes if t.type=='TEX_IMAGE']; bb=[me.matrix_world@V(c) for c in me.bound_box]; mn=[min(b[i] for b in bb) for i in range(3)]; mx=[max(b[i] for b in bb) for i in range(3)]
    L=max(mx[i]-mn[i] for i in range(3)); s=3/L; top=[o for o in nv if o.parent is None]
    for o in top: o.scale=o.scale*s; o.location=V((x-(mn[0]+mx[0])/2*s,-(mn[1]+mx[1])/2*s,-mn[2]*s)); o.rotation_mode='XYZ'
    x+=3.4; print('VER',n,len(im),im,[round(mx[i]-mn[i],2) for i in range(3)],'ossos',len([o for o in nv if o.type=='ARMATURE'][0].data.bones),'clipes_escondidos',len([o for o in nv if o.type=='MESH']))
for o in bpy.data.objects:
    if o.type=='MESH' and 'Corpo' not in o.name: o.hide_render=True
w=(len(N)-1)*3.4; c=bpy.data.cameras.new('c'); co=bpy.data.objects.new('c',c); sc.collection.objects.link(co); sc.camera=co; c.type='ORTHO'; c.ortho_scale=w+4; co.location=(w/2+9,-16,9); co.rotation_euler=(V((w/2,0,1.1))-co.location).to_track_quat('-Z','Y').to_euler()
l=bpy.data.lights.new('s','SUN'); l.energy=4; lo=bpy.data.objects.new('s',l); lo.rotation_euler=(.7,.3,.5); sc.collection.objects.link(lo); sc.world=bpy.data.worlds.new('w'); sc.world.use_nodes=True; sc.world.node_tree.nodes['Background'].inputs[0].default_value=(.6,.65,.7,1)
sc.render.engine='CYCLES'; sc.cycles.samples=24; sc.cycles.use_denoising=False; sc.render.resolution_x=1500; sc.render.resolution_y=420; sc.view_settings.view_transform='Standard'; sc.render.filepath=f'{R}/review/envio/ver_{N[0]}.png'; bpy.ops.render.render(write_still=True)
