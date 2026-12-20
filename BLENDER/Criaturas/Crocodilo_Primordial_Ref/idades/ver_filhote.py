"""Toca os JSON dos clipes do filhote no corpo CR_Croc_Filhote.blend: mede o chao e tira fotos. Uso: blender -b CR_Croc_Filhote.blend -P ver_filhote.py -- <dir json> <dir saida> <clipe:q1,q2..> ..."""
import bpy,sys,json,os,math
import numpy as np
from mathutils import Vector as V, Quaternion as Q
A=sys.argv[sys.argv.index("--")+1:]; D,OUT=A[0],A[1]; os.makedirs(OUT,exist_ok=True)
arm=bpy.data.objects["CR_Croc_Rig"]; me=bpy.data.objects["CR_Croc_LOW"]
for o in bpy.data.objects:
    if o.name=="CR_Croc_Sela": o.hide_render=True
for pb in arm.pose.bones:
    pb.rotation_mode="QUATERNION"
    for c in pb.constraints: c.mute=True
sc=bpy.context.scene; sc.render.engine="BLENDER_WORKBENCH"; sc.display.shading.color_type="TEXTURE"; sc.display.shading.light="STUDIO"; sc.render.resolution_x,sc.render.resolution_y=480,300
sc.world=sc.world or bpy.data.worlds.new("w"); sc.display.shading.show_shadows=True
bpy.ops.mesh.primitive_plane_add(size=120); chao=bpy.context.object
m=bpy.data.materials.new("c"); m.diffuse_color=(.4,.45,.38,1); chao.data.materials.append(m)
cd=bpy.data.cameras.new("v"); cam=bpy.data.objects.new("v",cd); sc.collection.objects.link(cam); sc.camera=cam; cd.lens=40
CAMS={"a":(V((20,-24,11)),V((0,-2,2))),"t":(V((0.1,-3,42)),V((0,-3,0)))}
for a in A[2:]:
    n,qs=a.split(":"); d=json.load(open(os.path.join(D,"Crocodilo_%s.json"%n))); N=d["quadros"]; mins=[]
    agua="Brincar" in n; chao.location.z=4.3 if agua else 0
    chao.hide_render=False
    def por(q):
        for o,s in d["ossos"].items():
            pb=arm.pose.bones[o]; x=s[q*7:q*7+7]; pb.rotation_quaternion=Q((x[3],x[0],x[1],x[2])); pb.location=x[4:7]
        bpy.context.view_layer.update()
    for q in range(0,N,3):
        por(q); e=me.evaluated_get(bpy.context.evaluated_depsgraph_get()); z=np.empty(len(e.data.vertices)*3,"f"); e.data.vertices.foreach_get("co",z); mins.append((q,round(float(z[2::3].min()),2)))
    vmax=0; ant=None
    for q in range(N):
        at={o:Q((s[q*7+3],*s[q*7:q*7+3])) for o,s in d["ossos"].items()}
        if ant:
            for o in at:
                g=math.degrees(at[o].rotation_difference(ant[o]).angle); g=min(g,360-g)
                if g>vmax: vmax=g; onde=(o,q)
        ant=at
    print("MED",n,"min z",mins,"salto max",round(vmax,1),onde)
    for q in map(int,qs.split(",")):
        por(q)
        for c,(p,l) in CAMS.items():
            cam.location=p; cam.rotation_euler=(l-p).to_track_quat("-Z","Y").to_euler()
            sc.render.filepath=os.path.join(OUT,"%s_%03d_%s.png"%(n,q,c)); bpy.ops.render.render(write_still=True)
