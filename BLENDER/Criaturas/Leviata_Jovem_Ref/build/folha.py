"""junta imagens numa folha. python build/folha.py saida.jpg colunas largura img1 img2 ..."""
import sys; from PIL import Image, ImageDraw
s,c,w=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]); L=[Image.open(p).convert('RGB') for p in sys.argv[4:]]; L=[i.resize((w,int(i.height*w/i.width)),Image.LANCZOS) for i in L]; h=max(i.height for i in L); r=(len(L)+c-1)//c; F=Image.new('RGB',(c*w,r*h),(200,200,200))
for k,i in enumerate(L): F.paste(i,((k%c)*w,(k//c)*h))
F.save(s,quality=88); print(F.size)
