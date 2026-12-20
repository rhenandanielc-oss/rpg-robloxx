"""Renders de perto do rosto. Uso: blender -b <arquivo.blend> --factory-startup -P idades/rosto.py -- <saida_prefixo>"""
import bpy, sys, math
from mathutils import Vector as V
p=sys.argv[-1]; sc=bpy.context.scene; A=[o for o in bpy.data.objects if o.type=="ARMATURE"][0]
for pb in A.pose.bones:
    for c in list(pb.constraints): pb.constraints.remove(c)
    pb.matrix_basis.identity()
if A.animation_data: A.animation_data.action=None
L=[o for o in bpy.data.objects if o.type=="MESH" and "LOW" in o.name][0]
for o in bpy.data.objects:
    if o.type in("LIGHT","CAMERA") or (o.type=="MESH" and o is not L and "Olhos" not in o.name): o.hide_render=True
bpy.context.view_layer.update()
g={x.index:x.name for x in L.vertex_groups}
for nome in ("Cabeca","Mandibula","OrelhaE","PalpebraE","PalpebraD"):
    ids=[v for v in L.data.vertices if any(g[k.group]==nome and k.weight>.5 for k in v.groups)]
    co=[L.matrix_world@v.co for v in ids]; b=A.data.bones[nome]
    if co: print("INFO",nome,len(co),[ (round(min(c[i] for c in co),2),round(max(c[i] for c in co),2)) for i in range(3)],"osso",[round(x,2) for x in A.matrix_world@b.head_local],[round(x,2) for x in A.matrix_world@b.tail_local])
sc.render.engine="BLENDER_EEVEE"; sc.render.resolution_x=sc.render.resolution_y=700; sc.view_settings.view_transform="Standard"
w=bpy.data.worlds.new("W"); sc.world=w; w.use_nodes=True; w.node_tree.nodes["Background"].inputs[0].default_value=(.5,.56,.62,1)
s=bpy.data.objects.new("S",bpy.data.lights.new("S","SUN")); s.data.energy=2.5; s.rotation_euler=(math.radians(50),0,math.radians(25)); sc.collection.objects.link(s)
cd=bpy.data.cameras.new("C"); c=bpy.data.objects.new("C",cd); sc.collection.objects.link(c); sc.camera=c; cd.lens=100
h=A.matrix_world@A.data.bones["Cabeca"].head_local; t=h+V((0,-.9,-1.0))
for n,d in (("frente",(0,-13,1)),("tq",(7,-11,2)),("lado",(13,-1,0.5))):
    c.location=t+V(d); c.rotation_euler=(t-c.location).to_track_quat("-Z","Y").to_euler(); sc.render.filepath=f"{p}_{n}.png"; bpy.ops.render.render(write_still=True)

import json, os
from mathutils import Quaternion                                       # clipes do jogo: boca e olhos em movimento
inv=json.load(open("studio/inventario.json",encoding="utf8"))
c.location=t+V((6,-11.5,2)); c.rotation_euler=(t-c.location).to_track_quat("-Z","Y").to_euler(); sc.render.resolution_x=sc.render.resolution_y=450; cd.lens=55
for k,fr in (("DormirEnrolado",.5),("Bocejar",.5),("Mordida",.4),("Uivo",.5)):
    d=json.load(open(inv[k]["fonte"])); q=int(d["quadros"]*fr)
    for pb in A.pose.bones: pb.matrix_basis.identity()
    for n,x in d["ossos"].items():
        if n not in A.pose.bones: continue
        m=x[q*7:q*7+7] if len(x)>=(q+1)*7 else x[-7:]; b=Quaternion((m[3],m[0],m[1],m[2])).normalized().to_matrix().to_4x4(); b.translation=V(m[4:7]); A.pose.bones[n].matrix_basis=b
    bpy.context.view_layer.update(); M=A.matrix_world@A.pose.bones["Cabeca"].matrix; R=M.to_3x3()@A.data.bones["Cabeca"].matrix_local.to_3x3().inverted(); a=M.translation+R@V((0,-.9,-1.0))
    c.location=a+R@V((6,-11.5,2)); c.rotation_euler=(a-c.location).to_track_quat("-Z","Y").to_euler(); sc.render.filepath=f"{p}_{k}.png"; bpy.ops.render.render(write_still=True)

for pb in A.pose.bones: pb.matrix_basis.identity()
d=json.load(open(inv["DormirEnrolado"]["fonte"]))["ossos"]
for n in ("PalpebraE","PalpebraD"): x=d[n]; A.pose.bones[n].matrix_basis=Quaternion((x[3],x[0],x[1],x[2])).to_matrix().to_4x4()
t=h+V((0,-1.4,-.5)); cd.lens=130; c.location=t+V((4,-11.5,1)); c.rotation_euler=(t-c.location).to_track_quat("-Z","Y").to_euler(); sc.render.filepath=f"{p}_fechado.png"; bpy.ops.render.render(write_still=True)
