"""python build/folha.py saida.jpg colunas img..."""
import sys
from PIL import Image
o,c,L=sys.argv[1],int(sys.argv[2]),[Image.open(x).convert('RGB') for x in sys.argv[3:]]; w,h=L[0].size; r=-(-len(L)//c); O=Image.new('RGB',(w*c,h*r),(200,200,200))
for i,x in enumerate(L): O.paste(x.resize((w,h)),((i%c)*w,(i//c)*h))
O.save(o,quality=90)
