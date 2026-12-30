import bpy, sys, os, numpy as np; sys.path.insert(0,os.path.abspath('build')); from cena import *
sc=bpy.context.scene; luz(sc); sc.render.resolution_x,sc.render.resolution_y=900,560; R={}
for o in list(bpy.data.objects):
    if o.name.startswith('L_'):
        m=o.data; q=np.empty(len(m.loops)*2); m.uv_layers[0].data.foreach_get('uv',q); i=np.empty(len(m.polygons),int); m.attributes['ilha'].data.foreach_get('value',i); R[o.name]=q.reshape(-1,3,2); R[o.name+'_i']=i
np.savez('review/q/uvs.npz',**R)
W=dict(olho=(65,6,(2.8,-23,8.2),4),cabE=(70,8,(0,-22,6),20),bocaE=(40,5,(0,-24,5),14),dorsoE=(75,40,(0,-4,8),26),topo=(90,89.9,(10,0,0),66),lado=(90,0,(0,0,7),66),face=(12,5,(0,-24,6),17)); VIS.update(W)
for o in list(bpy.data.objects):
    if o.name.startswith('L_'): p=o.copy(); sc.collection.objects.link(p); p.scale.x=-1
for k in W: vista(sc,k,'review/q/b_%s.png'%k)
