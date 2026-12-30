# blender -b -P ver_bebes.py -- saida.png a.glb b.glb ... : uma linha por GLB (3/4, lado, frente, rosto 3/4, rosto de lado)
import bpy,sys,os,math; from mathutils import Vector as V
A=sys.argv[sys.argv.index('--')+1:]; out=A[0]; T=os.path.dirname(out)
import numpy as np
W,H=460,360; linhas=[]
for g in A[1:]:
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=g); sc=bpy.context.scene
    ar=[o for o in sc.objects if o.type=='ARMATURE'][0]; ar.data.pose_position='REST'; me=[o for o in sc.objects if o.type=='MESH' and o.name[:3]!='Ico' and o.visible_get() and any(m.type=='ARMATURE' for m in o.modifiers)]
    for o in sc.objects:
        if o.type=='MESH' and o not in me: o.hide_render=True
    bpy.context.view_layer.update(); P=[o.matrix_world@V(c) for o in me for c in o.bound_box]; lo=V([min(p[i] for p in P) for i in range(3)]); hi=V([max(p[i] for p in P) for i in range(3)]); c=(lo+hi)/2; R=max(hi-lo)
    hb=[b for b in ar.data.bones if b.name in('Cabeca','CabecaC')][0]; h=ar.matrix_world@hb.head_local; pts=[]
    for o in me:
        ids={vg.index for vg in o.vertex_groups if vg.name.startswith(('Cabeca','Mandibula','Orelha'))}
        for v in o.data.vertices:
            if any(q.group in ids and q.weight>.5 for q in v.groups): pts.append(o.matrix_world@v.co)
    a=V([min(p[i] for p in pts) for i in range(3)]); b=V([max(p[i] for p in pts) for i in range(3)]); hc=(a+b)/2; hr=max(b-a)
    r=sc.render; r.engine='BLENDER_WORKBENCH'; r.resolution_x=W; r.resolution_y=H; s=sc.display.shading; s.light='STUDIO'; s.color_type='TEXTURE'; s.show_cavity=True; sc.view_settings.view_transform='Standard'
    w=bpy.data.worlds.new('w'); sc.world=w; w.color=(.55,.6,.62); s.background_type='WORLD'
    cd=bpy.data.cameras.new('c'); cd.type='ORTHO'; cam=bpy.data.objects.new('c',cd); sc.collection.objects.link(cam); sc.camera=cam; L=[]
    for k,(al,sz,az,el) in enumerate([(c,R*1.05,35,12),(c,R*1.05,90,4),(c,R*1.0,0,6),(hc,hr*1.35,35,8),(hc,hr*1.35,90,2),(hc,hr*1.35,0,4)]):
        d=V((math.sin(math.radians(az))*math.cos(math.radians(el)),-math.cos(math.radians(az))*math.cos(math.radians(el)),math.sin(math.radians(el)))); cam.location=al+d*R*3; cam.rotation_euler=d.to_track_quat('Z','Y').to_euler(); cd.ortho_scale=sz*(W/H if k!=9 else 1); cd.clip_end=R*10
        f=out+'_%d.png'%k; r.filepath=f; bpy.ops.render.render(write_still=True); im=bpy.data.images.load(f); q=np.array(im.pixels[:]).reshape(H,W,4); L.append(q); bpy.data.images.remove(im); os.remove(f)
    linhas.insert(0,np.concatenate(L,1))
M=np.concatenate(linhas,0); bpy.ops.wm.read_factory_settings(use_empty=True); im=bpy.data.images.new('o',M.shape[1],M.shape[0]); im.pixels=M.ravel().tolist(); im.filepath_raw=out; im.file_format='PNG'; im.save()
