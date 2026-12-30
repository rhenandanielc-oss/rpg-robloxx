"""Gira/desloca a malha low antes do esqueleto. blender -b low/x.blend -P build/girar.py -- graus_z dx"""
import bpy, sys, math, os, shutil
from mathutils import Matrix as M
a=sys.argv[sys.argv.index('--')+1:]; f=bpy.data.filepath; o=f[:-6]+'_0.blend'
if not os.path.exists(o): shutil.copy(f,o)
me=bpy.data.objects['Corpo'].data; me.transform(M.Translation((float(a[1]),0,0))@M.Rotation(math.radians(float(a[0])),4,'Z')); me.update(); bpy.ops.wm.save_as_mainfile(filepath=f,compress=True); print('OK girado')
