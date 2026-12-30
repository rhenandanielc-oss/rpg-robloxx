"""blender -b <blend> -P vistas.py -- <saida> <prefixo> [vista,vista]"""
import bpy, sys, os
from mathutils import Vector as V
A=sys.argv[sys.argv.index("--")+1:]; OUT,PRE=os.path.abspath(A[0]),A[1]; os.makedirs(OUT,exist_ok=True); sc=bpy.context.scene; cam=sc.camera; cd=cam.data; cd.clip_end=500; sc.render.engine='BLENDER_EEVEE'; sc.view_settings.view_transform='Khronos PBR Neutral'; sc.eevee.taa_render_samples=16
W={"ladoE":((60,0,4.6),(0,0,4.6),0,34),"ladoD":((-60,0,4.6),(0,0,4.6),0,34),"frente":((0,-60,4.6),(0,0,4.6),0,20),"costas":((0,60,4.6),(0,0,4.6),0,20),"topo":((0,0,60),(0,.01,0),0,34),
 "angulo":((26,-27,9),(0,-3,3.6),38,0),"cabeca":((10,-24,7.5),(0,-12,5.4),45,0),"cabecaF":((0,-30,6),(0,-13,5.2),55,0),"ventre":((14,-14,-3),(0,-2,3),30,0),"pes":((14,-16,2.2),(0,-6.5,1.6),40,0),"tras":((-24,26,11),(0,2,3.6),36,0)}
for n in (A[2].split(",") if len(A)>2 else W):
    p,a,l,o=W[n]; p,a=V(p),V(a); cam.location=p; cam.rotation_euler=(a-p).to_track_quat("-Z","Y").to_euler()
    if o: cd.type="ORTHO"; cd.ortho_scale=o
    else: cd.type="PERSP"; cd.lens=l
    sc.render.filepath=os.path.join(OUT,f"{PRE}_{n}.png"); bpy.ops.render.render(write_still=True)
print("VISTAS_OK")
