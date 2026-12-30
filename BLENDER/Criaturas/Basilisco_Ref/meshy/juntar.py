# folha de escolha: ref em cima, opcoes embaixo. uso: python juntar.py saida.jpg img1 img2 ...
import sys
from PIL import Image
W=1500; L=[]
for p in sys.argv[2:]:
    i=Image.open(p).convert('RGB'); L.append(i.resize((W,round(i.height*W/i.width)),Image.LANCZOS))
o=Image.new('RGB',(W,sum(i.height for i in L)+12*(len(L)-1)),(20,20,20)); y=0
for i in L: o.paste(i,(0,y)); y+=i.height+12
o.save(sys.argv[1],quality=88); print(o.size)
