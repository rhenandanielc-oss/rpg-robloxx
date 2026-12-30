from PIL import Image, ImageDraw
import numpy as np
# leva a vista para o quadro do modelo: 64 px/stud, caixa do modelo igual a caixa do desenho
def bb(q): r=np.where(q.sum(1)>2)[0]; c=np.where(q.sum(0)>2)[0]; return c.min(),r.min(),c.max(),r.max()
def quadro(n,ch):
    m=np.asarray(Image.open(f'../review/m2/chapa_{ch}.png'))[...,3]>100; b=bb(m)
    i=Image.open(f'vistas/{n}.png').convert('RGB'); a=np.asarray(i).astype(int); bg=np.median(a[:20,:20].reshape(-1,3),0); c=bb(np.abs(a-bg).sum(2)>36)
    sx=(c[2]-c[0])/(b[2]-b[0]); sy=(c[3]-c[1])/(b[3]-b[1])
    o=i.transform((m.shape[1],m.shape[0]),Image.AFFINE,(sx,0,c[0]-b[0]*sx,0,sy,c[1]-b[1]*sy),Image.BICUBIC,fillcolor=(229,229,229)); return o
if __name__=='__main__':
    for n,ch in (('lado','lado'),('frente','frente'),('costas','costas')):
        q=quadro(n,ch); q.save(f'../review/m2/quadro_{ch}.png'); m=Image.open(f'../review/m2/chapa_{ch}.png'); f=Image.new('RGB',m.size,(229,229,229)); f.paste(m,(0,0),m)
        cortes=[(0,1100),(1000,2176)] if ch=='lado' else [(0,768)]
        for k,(x0,x1) in enumerate(cortes):
            o=Image.new('RGB',(x1-x0,1400 if ch=='lado' else 1536))
            for j,im in enumerate((f,q)):
                im=im.copy(); d=ImageDraw.Draw(im)
                for x in range(0,im.width,50): d.line((x,0,x,768),fill=(255,0,0) if x%100==0 else (120,170,255)); 
                for y in range(0,768,50): d.line((0,y,im.width,y),fill=(255,0,0) if y%100==0 else (120,170,255))
                for x in range(0,im.width,100): d.text((x+2,40),str(x),fill=(0,0,0))
                for y in range(0,768,100): d.text((x0+2,y+2),str(y),fill=(0,0,0))
                o.paste(im.crop((x0,34 if ch=='lado' else 0,x1,734 if ch=='lado' else 768)),(0,j*(700 if ch=='lado' else 768)))
            o.save(f'../review/m2/marcos_{ch}{k}.png')
