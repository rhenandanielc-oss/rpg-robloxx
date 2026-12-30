import sys,io,numpy as np; from bebe import ler,vista; from texpos import texpos; from PIL import Image
C='../../../BLENDER/Criaturas/'
j,B=ler(C+'Envio_2712/Cerbero/envio/Cerbero_Filhote.glb')
m=[m for m in j['meshes'] if m['name'].startswith('Cerbero_Cabeca')][0]; p=m['primitives'][0]; a=p['attributes']; P=vista(j,B,a['POSITION']).astype(float); uv=vista(j,B,a['TEXCOORD_0']); T=vista(j,B,p['indices']).reshape(-1,3).astype(int)
X=texpos(P,uv,T,1024); im=np.asarray(Image.open(C+'Envio_2712/Cerbero/tex/T_carbonizado_filhote_cor_cabeca.png').convert('RGB').resize((1024,1024))).astype(int); print('tex',Image.open(C+'Envio_2712/Cerbero/tex/T_carbonizado_filhote_cor_cabeca.png').size)
r=(im[...,0]>110)&(im[...,0]>2*im[...,1])&~np.isnan(X[...,0]); Q=X[r]
Q=Q[Q[:,1]>14]; left=Q.copy()
while len(left)>8:
    c=np.median(left[np.linalg.norm(left-left[0],axis=1)<.8],0); s=np.linalg.norm(left-c,axis=1)<.9; print(np.round(c,2),s.sum()); left=left[~s&(np.linalg.norm(left-left[0],axis=1)>0)]
