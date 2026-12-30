# blender -b -P ver.py -- saida.png modelo.glb|.blend [WxH] : lado, 3/4, frente, costas / rosto 3/4, rosto lado, rosto frente, pescoco por cima
import bpy,sys,math,numpy as np,os; from mathutils import Vector as V
a=sys.argv[sys.argv.index('--')+1:]; out,g=a[:2]; W,H=560,460
if g.endswith('.blend'): bpy.ops.wm.open_mainfile(filepath=os.path.abspath(g))
else: bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=g)
sc=bpy.context.scene; ms=[o for o in sc.objects if o.type=='MESH' and not o.name.startswith('Ico')]
for o in sc.objects:
    if o.type=='MESH' and o not in ms: o.hide_render=True
co=np.concatenate([np.array([o.matrix_world@v.co for v in o.data.vertices]) for o in ms]); lo,hi=co.min(0),co.max(0); print('MED verts',len(co),'tris',sum(len(o.data.loop_triangles) or len(o.data.polygons) for o in ms),'lo',lo.round(3),'hi',hi.round(3))
c=(lo+hi)/2; R=(hi-lo).max(); f=co[co[:,1]<lo[1]+.2*(hi[1]-lo[1])]; h=(f.min(0)+f.max(0))/2; h=np.array([c[0],h[1],hi[2]-.2*(hi[2]-lo[2])]); hr=.36*R
r=sc.render; r.resolution_x,r.resolution_y=W,H; r.engine='BLENDER_WORKBENCH'; s=sc.display.shading; s.light='STUDIO'; s.color_type='TEXTURE' if 'barro' not in a else 'MATERIAL'; s.show_cavity=True; sc.display.render_aa='8'; sc.view_settings.view_transform='Standard'
w=bpy.data.worlds.new('w'); sc.world=w; w.color=(.5,.55,.57); s.background_type='WORLD'; cd=bpy.data.cameras.new('c'); cd.type='ORTHO'; cam=bpy.data.objects.new('c',cd); sc.collection.objects.link(cam); sc.camera=cam; L=[]
for k,(al,sz,az,el) in enumerate([(c,R*1.08,90,3),(c,R*1.05,35,10),(c,R*.95,0,3),(c,R*.95,180,5),(h,hr*1.5,35,6),(h,hr*1.5,90,2),(h,hr*1.5,0,2),(h,hr*2.2,140,40)]):
    az,el=math.radians(az),math.radians(el); d=V((math.sin(az)*math.cos(el),-math.cos(az)*math.cos(el),math.sin(el))); cam.location=V(al)+d*R*3; cam.rotation_euler=d.to_track_quat('Z','Y').to_euler(); cd.ortho_scale=sz; cd.clip_end=R*10
    p=out+'_%d.png'%k; r.filepath=p; bpy.ops.render.render(write_still=True); im=bpy.data.images.load(p); L.append(np.array(im.pixels[:]).reshape(H,W,4)); os.remove(p)
M=np.concatenate([np.concatenate(L[4:],1),np.concatenate(L[:4],1)],0); im=bpy.data.images.new('o',M.shape[1],M.shape[0]); im.pixels=M.ravel().tolist(); im.filepath_raw=out; im.file_format='PNG'; im.save()
