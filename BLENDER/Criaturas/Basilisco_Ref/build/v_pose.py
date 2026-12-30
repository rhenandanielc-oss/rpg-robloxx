"""poses de teste: blender -b rig.blend -P v_pose.py -- saida"""
import bpy, sys, os, math
from mathutils import Vector as V, Quaternion as Q, Matrix
sc=bpy.context.scene; A=bpy.data.objects["Basilisco_Rig"]; out=os.path.abspath(sys.argv[-1]); cam=sc.camera; cd=cam.data; cd.clip_end=500; sc.render.engine='BLENDER_EEVEE'; sc.view_settings.view_transform="Khronos PBR Neutral"; sc.eevee.taa_render_samples=12; sc.render.resolution_x=1100; sc.render.resolution_y=620
def gira(b,eixo,g):                                  # giro em torno de eixo do MUNDO (rig sem rotacao) no pivo do osso
    p=A.pose.bones[b]; p.rotation_mode="QUATERNION"; m=p.bone.matrix_local.to_3x3(); e=m.inverted()@V(eixo); p.rotation_quaternion=Q(e,math.radians(g))@p.rotation_quaternion
def limpa():
    for p in A.pose.bones: p.matrix_basis=Matrix()
def foto(n,p,a,l=40): p,a=V(p),V(a); cam.location=p; cam.rotation_euler=(a-p).to_track_quat("-Z","Y").to_euler(); cd.type="PERSP"; cd.lens=l; sc.render.filepath=f"{out}/pose_{n}.png"; bpy.ops.render.render(write_still=True)
X,Y,Z=(1,0,0),(0,1,0),(0,0,1)
gira("Mandibula",X,27); gira("Cabeca",X,-8); foto("boca",(9,-23,7.2),(0,-12.4,5.6),48); foto("boca_lado",(16,-14,6),(0,-13,5.8),55); limpa()
for i,b in enumerate(("Pescoco1","Pescoco2","Cabeca")): gira(b,Z,22)
for i in range(1,9): gira("Cauda%d"%i,Z,-14)
gira("Coluna1",Z,8); gira("Coluna2",Z,8); foto("curva",(16,-24,16),(0,-1,3.5),30); limpa()
gira("BracoE",X,-28); gira("AntebracoE",X,30); gira("BracoD",X,24); gira("AntebracoD",X,-10); gira("CoxaE",X,26); gira("CanelaE",X,-14); gira("CoxaD",X,-30); gira("CanelaD",X,28); foto("passo",(24,-18,6),(0,-3,3.4),38); foto("passo2",(-20,-20,5),(0,-4,3.4),42); limpa()
