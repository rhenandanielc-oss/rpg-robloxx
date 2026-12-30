import numpy as np, sys; from PIL import Image
co=np.load(sys.argv[1])['co'] if len(sys.argv)>1 else np.load('meshy/m1_geo.npz')['co']
im=np.asarray(Image.open('ref/lado_s_a.png').convert('RGB')).astype(int); H,W=im.shape[:2]
ref=(im.max(-1)-im.min(-1)>10)|(im.mean(-1)<190)
E=77.4; px=((co[:,1]+10.915)*E+45); py=790-co[:,2]*E
m=np.zeros((H,W),bool); m[np.clip(py.astype(int),0,H-1),np.clip(px.astype(int),0,W-1)]=True
o=np.asarray(Image.open('ref/lado_s_a.png').convert('RGB')).copy(); o[m]=(o[m]*.4+np.array((255,40,40))*.6).astype('u1'); Image.fromarray(o).save('review/q/perfil.png')
for x in range(60,1740,80):
    r=np.where(ref[:,x])[0]; q=np.where(m[:,x])[0]
    print(x,'ref',r.min(),r.max(),'mod',(q.min(),q.max()) if len(q) else None)
