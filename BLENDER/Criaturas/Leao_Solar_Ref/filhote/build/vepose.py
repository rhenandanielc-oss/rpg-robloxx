# blender -b -P build/vepose.py -- in.npz saida.png textura colunas [az,el,zoom[,cy,cz]] ... : cada pose x cada camera
import bpy,sys,math,os,numpy as np; from mathutils import Vector as V
a=sys.argv[sys.argv.index('--')+1:]; z=np.load(a[0]); tex=os.path.abspath(a[2]); W=H=int(a[3]); cams=[[float(x) for x in c.split(',')] for c in a[4:]]; bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene
S,T,U=z['S'],z['T'],z['U']; mt=bpy.data.materials.new('m'); mt.use_nodes=True; nt=mt.node_tree; ti=nt.nodes.new('ShaderNodeTexImage'); ti.image=bpy.data.images.load(tex); nt.links.new(ti.outputs[0],[n for n in nt.nodes if n.type=='BSDF_PRINCIPLED'][0].inputs[0])
r=sc.render; r.resolution_x=W; r.resolution_y=H; r.engine='BLENDER_WORKBENCH'; s=sc.display.shading; s.light='STUDIO'; s.color_type='TEXTURE'; s.show_cavity=True; s.show_backface_culling=True; sc.display.render_aa='8'; sc.view_settings.view_transform='Standard'; w=bpy.data.worlds.new('w'); sc.world=w; w.color=(.5,.55,.57); s.background_type='WORLD'
cd=bpy.data.cameras.new('c'); cd.type='ORTHO'; cam=bpy.data.objects.new('c',cd); sc.collection.objects.link(cam); sc.camera=cam; cd.clip_end=200; L=[]
me=bpy.data.meshes.new('ch'); me.from_pydata([(-30,-30,0),(30,-30,0),(30,30,0),(-30,30,0)],[],[(0,1,2,3)]); ch=bpy.data.objects.new('ch',me); sc.collection.objects.link(ch)
for q in S:
    me=bpy.data.meshes.new('c'); me.from_pydata(np.c_[q[:,0],-q[:,2],q[:,1]].tolist(),[],T.tolist()); uv=me.uv_layers.new(); uv.data.foreach_set('uv',np.c_[U[:,0],1-U[:,1]][T.ravel()].astype('f').ravel()); me.materials.append(mt); me.shade_smooth(); o=bpy.data.objects.new('c',me); sc.collection.objects.link(o); ln=[]
    for c in cams:
        az,el=math.radians(c[0]),math.radians(c[1]); d=V((math.sin(az)*math.cos(el),-math.cos(az)*math.cos(el),math.sin(el))); al=V((0,-c[4],c[3])) if len(c)>3 else V((0,0,6)); cam.location=al+d*60; cam.rotation_euler=d.to_track_quat('Z','Y').to_euler(); cd.ortho_scale=c[2]; p=a[1]+'_t.png'; r.filepath=p; bpy.ops.render.render(write_still=True); im=bpy.data.images.load(p); ln.append(np.array(im.pixels[:]).reshape(H,W,4)); bpy.data.images.remove(im)
    L.append(np.concatenate(ln,0)); bpy.data.objects.remove(o)
os.remove(p); M=np.concatenate(L,1); im=bpy.data.images.new('o',M.shape[1],M.shape[0]); im.pixels=M.ravel().tolist(); im.filepath_raw=a[1]; im.file_format='PNG'; im.save()
