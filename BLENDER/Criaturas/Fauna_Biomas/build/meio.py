import bpy,sys,os,numpy as np
from mathutils import Vector as V
R=os.path.abspath(os.path.join(os.path.dirname(__file__),'..'))
for n in sys.argv[sys.argv.index('--')+1:]:
    bpy.ops.wm.open_mainfile(filepath=f'{R}/low/{n}.blend'); me=bpy.data.objects['Corpo'].data; co=np.empty(len(me.vertices)*3); me.vertices.foreach_get('co',co); co=co.reshape(-1,3); H=co[:,2].max(); y0,y1=co[:,1].min(),co[:,1].max()
    print('MEIO',n,co.min(0).round(2),co.max(0).round(2))
    for y in np.arange(y0,y1,.2):
        s=co[(abs(co[:,1]-y)<.1)&(co[:,2]>.55*H)]
        t=co[(abs(co[:,1]-y)<.1)&(co[:,2]>.3*H)&(abs(co[:,0]-(s[:,0].mean() if len(s) else 0))<.6)]
        print('  y %.2f'%y, ('casca %.2f..%.2f meio %.2f topo x %.2f'%(s[:,0].min(),s[:,0].max(),(s[:,0].min()+s[:,0].max())/2,s[s[:,2].argmax(),0]) if len(s) else '-'),' n',len(t))
