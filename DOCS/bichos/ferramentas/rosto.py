# blender -b -P rosto.py -- saida.png a.glb[:Cabeca] ... : rosto de perto, linha 1 textura clareada, linha 2 barro (3/4, lado, frente)
import bpy,sys,os,math; import numpy as np; from mathutils import Vector as V
A=sys.argv[sys.argv.index('--')+1:]; out=A[0]; W=H=460; linhas=[]
for g in A[1:]:
    g,nb=(g.rsplit('#',1)+['Cabeca'])[:2]
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=g); sc=bpy.context.scene; ar=[o for o in sc.objects if o.type=='ARMATURE'][0]; ar.data.pose_position='REST'
    me=[o for o in sc.objects if o.type=='MESH' and any(m.type=='ARMATURE' for m in o.modifiers)]
    for o in sc.objects: o.hide_render=o not in me
    bpy.context.view_layer.update(); suf=nb[6:]; nm={nb,'Mandibula'+suf}; pts=[]
    for o in me:
        ids={vg.index for vg in o.vertex_groups if vg.name in nm}
        pts+=[o.matrix_world@v.co for v in o.data.vertices if any(q.group in ids and q.weight>.5 for q in v.groups)]
    a=V([min(p[i] for p in pts) for i in range(3)]); b=V([max(p[i] for p in pts) for i in range(3)]); hc=(a+b)/2; hr=max(b-a)*1.25
    r=sc.render; r.engine='BLENDER_WORKBENCH'; r.resolution_x=W; r.resolution_y=H; s=sc.display.shading; s.light='STUDIO'; s.show_cavity=True; sc.view_settings.view_transform='Standard'
    w=bpy.data.worlds.new('w'); sc.world=w; w.color=(.5,.55,.58); s.background_type='WORLD'; s.single_color=(.75,.7,.62)
    cd=bpy.data.cameras.new('c'); cd.type='ORTHO'; cam=bpy.data.objects.new('c',cd); sc.collection.objects.link(cam); sc.camera=cam; L=[]; cd.ortho_scale=hr; giro={'D':32,'E':-32}.get(suf,0)
    for ct in('TEXTURE','SINGLE'):
        s.color_type=ct; sc.view_settings.exposure=1.3 if ct=='TEXTURE' else 0
        for az in(35,90,0):
            az+=giro; d=V((math.sin(math.radians(az)),-math.cos(math.radians(az)),.1)).normalized(); cam.location=hc+d*hr*6; cam.rotation_euler=d.to_track_quat('Z','Y').to_euler(); cd.clip_start=.01; cd.clip_end=hr*20
            f=out+'_t.png'; r.filepath=f; bpy.ops.render.render(write_still=True); im=bpy.data.images.load(f); L.append(np.array(im.pixels[:]).reshape(H,W,4)); bpy.data.images.remove(im); os.remove(f)
    linhas.insert(0,np.concatenate(L,1))
M=np.concatenate(linhas,0); bpy.ops.wm.read_factory_settings(use_empty=True); im=bpy.data.images.new('o',M.shape[1],M.shape[0]); im.pixels=M.ravel().tolist(); im.filepath_raw=out; im.file_format='PNG'; im.save()
