"""Folha/video de clipes. blender -b Basilisco_completo.blend -P v_clipe.py -- <pasta clipes> <saida> <nomes> <n quadros|video> [lado|frente|angulo]"""
import bpy, sys, os, json
from mathutils import Vector as V, Quaternion as Q, Matrix as M
a=sys.argv[sys.argv.index("--")+1:]; pasta,out,nomes,modo=os.path.abspath(a[0]),os.path.abspath(a[1]),a[2].split(","),a[3]; vista=a[4] if len(a)>4 else "angulo"
sc=bpy.context.scene; A=bpy.data.objects["Basilisco_Rig"]; cam=sc.camera; cd=cam.data; cd.clip_end=500; sc.render.engine="BLENDER_EEVEE"; sc.view_settings.view_transform="Khronos PBR Neutral"; sc.eevee.taa_render_samples=4; sc.render.resolution_x=640; sc.render.resolution_y=360; os.makedirs(out,exist_ok=True)
if "Chao" not in bpy.data.objects:
    m=bpy.data.meshes.new("Chao"); m.from_pydata([(-60,-60,0),(60,-60,0),(60,60,0),(-60,60,0)],[],[(0,1,2,3)]); o=bpy.data.objects.new("Chao",m); sc.collection.objects.link(o); mt=bpy.data.materials.new("Chao"); mt.use_nodes=True; mt.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value=(.16,.17,.13,1); m.materials.append(mt)
p,al,cd.lens={"lado":(V((46,-1,5)),V((0,-1,4)),46),"frente":(V((5,-40,9)),V((0,-6,3.6)),50),"cima":(V((0,-3.01,46)),V((0,-3,0)),40),"outro":(V((-24,-30,14)),V((0,-2,3)),38),"angulo":(V((27,-31,12)),V((0,-2,3.2)),38)}[vista]; cam.location=p; cam.rotation_euler=(al-p).to_track_quat("-Z","Y").to_euler(); cd.type="PERSP"
C=bpy.data.objects["Basilisco_Corpo"]
for n in nomes:
    d=json.load(open(f"{pasta}/Basilisco_{n}.json")); Qn=d["quadros"]; ks=range(Qn) if modo=="video" else [round(i*(Qn-(0 if d["loop"] else 1))/(int(modo)-(0 if d["loop"] else 1))) for i in range(int(modo))]; zm=9
    for j,i in enumerate(ks):
        i=min(i,Qn-1)
        for pb in A.pose.bones:
            v=d["ossos"].get(pb.name); pb.rotation_mode="QUATERNION"
            if v: x=v[i*7:i*7+7]; pb.rotation_quaternion=(x[3],x[0],x[1],x[2]); pb.location=x[4:7]
            else: pb.matrix_basis=M()
        bpy.context.view_layer.update(); e=C.evaluated_get(bpy.context.evaluated_depsgraph_get()); zz=min(v.co.z for v in e.data.vertices); zm=min(zm,zz)
        sc.render.filepath=f"{out}/{n}_{vista}_{j:03d}.png"; bpy.ops.render.render(write_still=True)
    print("ZMIN",n,round(zm,3))
