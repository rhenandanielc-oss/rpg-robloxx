import sys; from PIL import Image
o=sys.argv[1]; import os; D='review/'+os.environ.get('PASTA','cabeca')+'/'; ims=[Image.open(D+n).convert('RGB').crop((50,110,1280,790)) for n in sys.argv[2:]]
c=2 if len(ims)>1 else 1; W,H=(820,453); l=(len(ims)+c-1)//c; f=Image.new('RGB',(W*c,H*l))
for i,m in enumerate(ims): f.paste(m.resize((W,H),Image.LANCZOS),((i%c)*W,(i//c)*H))
f.save(D+o,quality=90)
