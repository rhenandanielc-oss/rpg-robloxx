# Iguala escala (altura total = 728 px), centro, chao e fundo das 4 vistas para o Meshy
from PIL import Image, ImageFilter
import numpy as np, os
os.makedirs('vistas/envio',exist_ok=True); N=2400; ALT=728
for k,n in enumerate(('frente','lado','costas','lado_direito')):
    i=Image.open(f'vistas/{n}.png').convert('RGB'); a=np.asarray(i).astype(int); bg=np.median(a[:20,:20].reshape(-1,3),0)
    m=(np.abs(a-bg).sum(2)>36); r=np.where(m.sum(1)>3)[0]; c=np.where(m.sum(0)>3)[0]; t,b,l,d=r.min(),r.max(),c.min(),c.max()
    M=Image.fromarray((m*255).astype('uint8')).filter(ImageFilter.MaxFilter(5)).filter(ImageFilter.GaussianBlur(1.2))
    cx=(max(0,l-12),max(0,t-12),min(i.width,d+12),min(i.height,b+12)); s=ALT/(b-t)
    I=i.crop(cx); M=M.crop(cx); sz=(round(I.width*s),round(I.height*s)); I=I.resize(sz,Image.LANCZOS); M=M.resize(sz,Image.LANCZOS)
    o=Image.new('RGB',(N,N),(232,232,232)); o.paste(I,((N-sz[0])//2,(N-sz[1])//2),M); o.save(f'vistas/envio/{k+1}_{n}.png'); print(n,sz)
