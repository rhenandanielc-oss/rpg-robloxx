"""vistas rapidas. blender -b x.blend -P build/ver.py -- prefixo obj1,obj2 vista1 vista2 ... [E|W]"""
import bpy, os, sys; sys.path.insert(0,os.path.abspath('build')); from cena import *
a=sys.argv[sys.argv.index('--')+1:]; sc=bpy.context.scene; eng='BLENDER_WORKBENCH' if a[-1]=='W' else 'BLENDER_EEVEE'; luz(sc,eng); sc.render.resolution_x,sc.render.resolution_y=760,560
if eng!='BLENDER_WORKBENCH': sc.eevee.taa_render_samples=16
Q=a[1].split(',')
for o in bpy.data.objects:
    if o.type=='MESH': o.hide_render=o.hide_viewport=not(a[1]=='*' or o.name in Q)
    elif o.type=='ARMATURE': o.hide_render=True
VIS.update(ha=(60,8,(0,-10.3,1.7),5.2),hb=(90,0,(0,-10.0,1.7),5.4),hc=(8,4,(0,-10,1.7),4.2),hd=(0,89.9,(0,-10,1.7),5.4),he=(140,30,(0,-9.5,1.8),5),hf=(50,-35,(0,-10.4,1.2),4.6),corpo=(60,18,(0,6,2),32),lado=(90,3,(0,6.8,2.2),41),lado2=(90,3,(0,-6,3),16),perto=(75,12,(0,5,1.9),6),pertob=(60,-12,(0,1,1.6),6),nuca=(70,10,(0,-6,4),6.5),cima=(0,89.9,(0,6.8,2),41),fr=(0,5,(0,0,2.5),12),t34=(35,16,(0,-3,3),18),t34b=(145,22,(0,12,2.5),22),dorso=(65,30,(0,8,2.5),16),frente34=(32,12,(0,-8.5,2.6),9))
for k in a[2:]:
    if k in VIS: vista(sc,k,'review/q/%s_%s.png'%(a[0],k))
print('PRONTO')
