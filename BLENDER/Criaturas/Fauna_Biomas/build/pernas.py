"""Linhas de centro das pernas medidas na malha (fatias). blender -b low/x.blend -P build/pernas.py -- nome  -> imprime por pe: contato e centros por altura"""
import bpy, sys, numpy as np
me=bpy.data.objects['Corpo'].data; co=np.empty(len(me.vertices)*3); me.vertices.foreach_get('co',co); co=co.reshape(-1,3); H=co[:,2].max()
def pes(co,lim=.05):
    p=co[co[:,2]<lim*H]; g=[]; 
    r=.09*max(np.ptp(co[:,0]),np.ptp(co[:,1]))
    idx=np.zeros(len(p),int)-1; k=0
    for i in range(len(p)):
        if idx[i]>=0: continue
        f=[i]; idx[i]=k
        while f:
            j=f.pop(); viz=np.flatnonzero((idx<0)&(np.linalg.norm(p[:,:2]-p[j,:2],axis=1)<r*.45)); idx[viz]=k; f+=list(viz)
        k+=1
    return [p[idx==i] for i in range(k) if (idx==i).sum()>3]
if __name__=='__main__':
    for f in pes(co):
        c=f.mean(0); print('PE x %.2f..%.2f y %.2f..%.2f'%(f[:,0].min(),f[:,0].max(),f[:,1].min(),f[:,1].max()),end=' | '); q=c[:2].copy(); r=max(np.ptp(f[:,0]),np.ptp(f[:,1]))*.75
        for h in np.linspace(.04,.5,12)*H:
            s=co[(abs(co[:,2]-h)<.03*H)&(np.linalg.norm(co[:,:2]-q,axis=1)<r)]
            if len(s)<3: continue
            q=(s[:,:2].min(0)+s[:,:2].max(0))/2; print('z%.2f(%.2f,%.2f;%.2f)'%(h,q[0],q[1],np.ptp(s[:,1])),end=' ')
        print()
