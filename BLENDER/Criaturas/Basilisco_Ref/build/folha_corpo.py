from PIL import Image
D='review/corpo/r_'; g=lambda n,s: Image.open(D+n+'.png').convert('RGB').resize(s,Image.LANCZOS)
f=Image.new('RGB',(1600,2360)); r=Image.open('ref/basilisco_painel.png').convert('RGB')
f.paste(r.resize((800,362),Image.LANCZOS),(0,0)); f.paste(g('tras',(800,450)).crop((0,44,800,406)),(800,0)); f.paste(g('lado',(1600,560)),(0,362)); f.paste(g('34',(1600,900)),(0,922)); f.paste(g('topo',(1005,352)),(0,1822)); f.paste(g('frente',(595,535)),(1005,1822)); f=f.crop((0,0,1600,2357)); f.save('review/corpo/folha_corpo.jpg',quality=90)
