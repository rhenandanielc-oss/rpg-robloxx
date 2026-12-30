"""junta os quadros do ver_mar2 em review/mar_2812/<saida>.jpg com nome e tempo. python folha_mar2.py <pasta da criatura> <saida> <colunas> clipe:vista:tempos[:op] ..."""
import sys, os, json; from PIL import Image, ImageDraw, ImageFont
B,o,c=sys.argv[1],sys.argv[2],int(sys.argv[3]); F=ImageFont.truetype('C:/Windows/Fonts/arial.ttf',15); FT=ImageFont.truetype('C:/Windows/Fonts/arialbd.ttf',17); L=[]
for e in sys.argv[4:]:
    p=e.split(':'); d=json.load(open('%s/anim/json_mar2/%s.json'%(B,p[0]))); I=[Image.open('%s/review/q/m2/%s_%s_%d.png'%(B,p[0],p[1],i)).convert('RGB') for i,_ in enumerate(p[2].split('/'))]; L.append((p,d,I))
W=max(I[0].width for _,_,I in L)*c; H=sum(26+I[0].height*(-(-len(I)//c)) for _,_,I in L); S=Image.new('RGB',(W,H),(28,34,42)); D=ImageDraw.Draw(S); y=0
for p,d,I in L:
    D.text((8,y+3),'%s   %.2f s%s   %s'%(p[0],d['duracao'],'  (laco)' if d['loop'] else '','raiz a %g studs/s'%d['velocidade'] if d['velocidade'] else 'raiz parada'),font=FT,fill=(240,240,240)); y+=26; w,h=I[0].size
    for i,(t,im) in enumerate(zip(p[2].split('/'),I)): x=(i%c)*w; yy=y+(i//c)*h; S.paste(im,(x,yy)); D.text((x+w-58,yy+4),'%.2f s'%float(t),font=F,fill=(15,15,15)); D.rectangle([x,yy,x+w-1,yy+h-1],outline=(60,70,80))
    y+=h*(-(-len(I)//c))
os.makedirs(B+'/review/mar_2812',exist_ok=True); S.save('%s/review/mar_2812/%s.jpg'%(B,o),quality=88); print(o,S.size)
