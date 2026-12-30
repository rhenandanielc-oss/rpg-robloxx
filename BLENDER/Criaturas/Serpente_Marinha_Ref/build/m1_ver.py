import bpy, os, sys, numpy as np; sys.path.insert(0,os.path.abspath('build')); from cena import *
sc=bpy.context.scene; o=bpy.data.objects['Alta']; luz(sc,'BLENDER_EEVEE'); sc.eevee.taa_render_samples=16; sc.render.resolution_x,sc.render.resolution_y=760,560
VIS.update(a=(60,-8,(0,-.6,-.1),.85),b=(20,10,(0,-.75,-.1),.75),c=(90,0,(0,-.5,-.05),1.05),d=(0,3,(0,-.8,-.05),.8),e=(-90,0,(0,-.5,-.05),1.05),f=(62,14,(.2,-.35,.05),.75))
for k in 'abcdef': vista(sc,k,'review/q/m1c_%s.png'%k)
me=o.data; co=np.empty(len(me.vertices)*3); me.vertices.foreach_get('co',co); co=co.reshape(-1,3).astype('f4'); np.save('meshy/m1_co.npy',co)
# corte no meio (x=0) e em x=.12: pontos para ver a boca
import json
for y in np.arange(-.95,.96,.1):
    q=co[abs(co[:,1]-y)<.004]; print('y %.2f'%y,'x',q[:,0].min().round(3),q[:,0].max().round(3),'z',q[:,2].min().round(3),q[:,2].max().round(3))
print('PRONTO')
