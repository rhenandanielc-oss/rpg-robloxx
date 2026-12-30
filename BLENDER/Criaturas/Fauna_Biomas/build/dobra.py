"""Endireita a cabeca (giro suave a partir de y0 ate y1) e/ou nivela a malha. blender -b low/x.blend -P build/dobra.py -- y0 y1 giro xlim arfa   (le sempre low/x_0.blend se existir)"""
import bpy, sys, os, shutil, math, numpy as np
f=bpy.data.filepath; o=f[:-6]+'_0.blend'; a=[float(x) for x in sys.argv[sys.argv.index('--')+1:]]
if not os.path.exists(o): shutil.copy(f,o)
bpy.ops.wm.open_mainfile(filepath=o); me=bpy.data.objects['Corpo'].data; co=np.empty(len(me.vertices)*3); me.vertices.foreach_get('co',co); co=co.reshape(-1,3); y0,y1,g,xl,p=a
c,s=math.cos(math.radians(p)),math.sin(math.radians(p)); y,z=co[:,1].copy(),co[:,2].copy(); co[:,1]=y*c-z*s; co[:,2]=y*s+z*c
k=np.clip((co[:,1]-y0)/(y1-y0),0,1); k=k*k*(3-2*k)*(abs(co[:,0])<xl); t=np.radians(g)*k; dy=co[:,1]-y0; x=co[:,0]*np.cos(t)-dy*np.sin(t); y=co[:,0]*np.sin(t)+dy*np.cos(t)+y0; co[:,0]=x; co[:,1]=y; co[:,2]-=co[:,2].min()
me.vertices.foreach_set('co',co.astype('f').ravel()); me.update(); bpy.ops.wm.save_as_mainfile(filepath=f,compress=True); print('OK dobra',co.min(0).round(2),co.max(0).round(2))
