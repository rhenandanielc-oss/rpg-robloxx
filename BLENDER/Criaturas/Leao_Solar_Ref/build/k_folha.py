"""junta imagens numa folha: python build/k_folha.py saida.jpg colunas img1 img2 ..."""
import sys
from PIL import Image
o,c=sys.argv[1],int(sys.argv[2]); I=[Image.open(p).convert("RGB") for p in sys.argv[3:]]; w,h=max(i.width for i in I),max(i.height for i in I); r=(len(I)+c-1)//c
S=Image.new("RGB",(w*c,h*r),(168,166,160))
for k,i in enumerate(I): S.paste(i,((k%c)*w+(w-i.width)//2,(k//c)*h+(h-i.height)//2))
S.thumbnail((2000,2400)); S.save(o,quality=90); print(o,S.size)
