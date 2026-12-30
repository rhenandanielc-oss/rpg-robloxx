import bpy,sys,os,numpy as np
me=bpy.data.objects['Corpo'].data; uv=np.empty(len(me.loops)*2); me.uv_layers[0].data.foreach_get('uv',uv); uv=uv.reshape(-1,2); N=256; g=np.zeros((N,N),bool)
for p in me.polygons:
    a=uv[list(p.loop_indices)]*N; x0,y0=np.floor(a.min(0)).astype(int); x1,y1=np.ceil(a.max(0)).astype(int); 
    d=a[1]-a[0]; e=a[2]-a[0]; det=d[0]*e[1]-d[1]*e[0]
    if abs(det)<1e-9: continue
    X,Y=np.meshgrid(np.arange(x0,x1+1)+.5,np.arange(y0,y1+1)+.5); u=((X-a[0][0])*e[1]-(Y-a[0][1])*e[0])/det; v=((Y-a[0][1])*d[0]-(X-a[0][0])*d[1])/det; m=(u>-.3)&(v>-.3)&(u+v<1.3); g[np.clip(Y[m].astype(int),0,N-1),np.clip(X[m].astype(int),0,N-1)]=1
# maior quadrado livre
S=np.zeros((N+1,N+1),int); b=(0,0,0)
for i in range(N):
    for j in range(N):
        if not g[i,j]: S[i+1,j+1]=1+min(S[i,j],S[i,j+1],S[i+1,j]); 
        if S[i+1,j+1]>b[0]: b=(S[i+1,j+1],j+1-S[i+1,j+1],i+1-S[i+1,j+1])
print('USO %.2f'%g.mean(),'maior quadrado livre (lado,x,y)/256',b, 'uv',uv.min(0).round(3),uv.max(0).round(3))
