import json, os, shutil
from PIL import Image
d=json.load(open('review/q/pes_uv.json')); N=2048; F=d['FX']
for k in ('base_color','normal','roughness','metallic'):
    a=f'modelo/aguia_voo/T_{k}.png'; o=a[:-4]+'_orig.png'
    if not os.path.exists(o): shutil.copy(a,o)
    A=Image.open(o); A=A.convert('RGB' if k in('base_color','normal') else 'L'); B=Image.open(f'modelo/aguia/T_{k}.png').convert(A.mode); r=Image.new(A.mode,(N,N),(128,128,255) if k=='normal' else (90,70,50) if k=='base_color' else 170); r.paste(A.resize((N,round(N*F)),Image.LANCZOS),(0,N-round(N*F))); Bw=B.width; m=.003
    for q in d['ret']:
        x0,y0,x1,y1=q['de']; X0,Y0,X1,Y1=q['para']; s=d['escala']; x0-=m; y0-=m; x1+=m; y1+=m; X0-=m*s; Y0-=m*s; X1+=m*s; Y1+=m*s
        c=B.crop((round(x0*Bw),round((1-y1)*Bw),round(x1*Bw),round((1-y0)*Bw))); r.paste(c.resize((max(1,round((X1-X0)*N)),max(1,round((Y1-Y0)*N))),Image.LANCZOS),(round(X0*N),round((1-Y1)*N)))
    r.save(a)
print('OK texturas')
