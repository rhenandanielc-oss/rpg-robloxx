from PIL import Image
g=lambda n:Image.open('review/q/%s.png'%n).convert('RGB')
r=Image.open('../Quatro_Criaturas_Ref/imagem/serpente_1.png').convert('RGB')
O=Image.new('RGB',(1500,2130),(178,179,183)); O.paste(r.resize((1000,333)),(0,60)); O.paste(g('k_azul_cab').resize((500,329)),(1000,60)); p=g('k_azul_q34').crop((60,120,740,360)).resize((1500,529)); y=330+60
O=Image.new('RGB',(1500,1880),(178,179,183)); O.paste(r.resize((1500,500)),(0,0)); O=O.crop((0,0,1500,500)); T=Image.new('RGB',(1500,500+529+990+420),(178,179,183)); T.paste(O,(0,0)); T.paste(p,(0,500)); y=1029
for k in('g_E','g_D','g_cima'): T.paste(g(k),(0,y)); y+=330
for i,k in enumerate(('g_fr','g_tr','g_cab')): T.paste(g(k),(i*500,y))
T.save('review/01_quatro_lados.jpg',quality=88)
C=('azul','verde','prata','lend'); T=Image.new('RGB',(1840,1440))
for i,c in enumerate(C):
    x,y=(i%2)*920,(i//2)*694; T.paste(g('k_%s_q34'%c).crop((60,110,740,370)).resize((920,352)),(x,y)); T.paste(g('k_%s_cab'%c).resize((520,342)).crop((40,0,500,342)),(x,y+352)); T.paste(g('k_%s_meio'%c).resize((520,342)).crop((30,0,490,342)),(x+460,y+352))
T.crop((0,0,1840,1388)).save('review/02_cores.jpg',quality=88)
T=Image.new('RGB',(1500,1520)); T.paste(g('g_id1'),(0,0)); T.paste(g('g_id2'),(0,760)); T.save('review/03_idades.jpg',quality=88)
