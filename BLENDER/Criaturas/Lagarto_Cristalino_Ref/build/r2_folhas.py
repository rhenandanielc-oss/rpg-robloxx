"""folhas finais com legenda. python build/r2_folhas.py"""
import json, glob, os; from PIL import Image, ImageDraw, ImageFont
Q='review/q/'; F=lambda n:ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf',n)
def folha(sai,itens,col,t,fundo=(28,30,36)):
    w,h=t; r=-(-len(itens)//col); O=Image.new('RGB',(w*col+8*(col+1),(h+34)*r+8),fundo); d=ImageDraw.Draw(O)
    for i,(p,l) in enumerate(itens):
        x,y=8+(i%col)*(w+8),8+(i//col)*(h+34)
        if p and os.path.exists(p): m=Image.open(p).convert('RGB'); m.thumbnail((w,h),Image.LANCZOS); O.paste(m,(x+(w-m.width)//2,y+(h-m.height)//2))
        elif p: print('FALTA',p)
        d.text((x+4,y+h+3),l,fill=(230,230,230),font=F(18))
    O.save('review/'+sai,quality=88); print(sai,O.size)
R=json.load(open('export/envio/clipes.json')); C=R['clipes']; it=[]
import re
for l in open('build/r3_quadros.sh'):
    if not l.startswith('b ') or l.startswith('b G'): continue
    for e in l.split()[1:]:
        n,v,ts=e.split(':')[:3]; ts=ts.split('/'); c=C[n]; L=[(Q+'f_%s_%s_%d.png'%(n,v,i),('%s %.2fs %s| ' %(n,c['dur'],'laco ' if c['loop'] else '') if i==0 else '')+'t=%s%s'%(t,' IMPACTO' if abs(float(t)-c.get('impacto',-9))<.02 else '')) for i,t in enumerate(ts)]; it.append(L+[(None,'')]*(4-len(L)))
for k in range(0,len(it),9): folha('05_movimentos_%d.jpg'%(k//9+1),[x for L in it[k:k+9] for x in L],4,(414,297))
if os.path.exists(Q+'v_tq.png'):
    folha('01_modelo_e_desenho.jpg',[('ref/escolhida.png','desenho aprovado (referencia)'),(Q+'v_tq.png','modelo do jogo'),('ref/lado_c_a.png','lado (desenho)'),(Q+'v_lado.png','lado'),(Q+'v_frente.png','frente'),(Q+'v_tras.png','costas'),(Q+'v_cima.png','cima'),(Q+'v_cabeca.png','cabeca')],2,(860,430))
    folha('02_cores.jpg',[(Q+'v_tq.png','Quartzo Claro'),(Q+'v_ambar_tq.png','Ambar Dourado'),(Q+'v_ametista_tq.png','Ametista Rochosa'),(Q+'v_lend_tq.png','Lendaria (Luz) de dia'),(Q+'v_lendn_tq.png','Lendaria de noite'),(Q+'v_lend_lado.png','Lendaria de lado')],2,(860,430))
folha('03_idades.jpg',[(Q+'fam.png','as 4 idades no tamanho do jogo; boneco azul = 5,2 studs'),(Q+'fam2.jpg','filhote, jovem e pre-adulto de perto'),(Q+'fil.jpg','filhote com os mesmos movimentos: Andar, Mordida, Comer / Ameaca, Dormir, Morte')],1,(1700,725))
folha('04_sela_e_cavaleiro.jpg',[(Q+'c1.png','parado'),(Q+'c2.png','frente'),(Q+'c3.png','lado'),(Q+'s4.png','sela por tras'),(Q+'f_Corrida_cavv_0.png','Corrida t=0'),(Q+'f_Corrida_cavv_1.png','Corrida t=.27'),(Q+'f_Corrida_cavv_2.png','Corrida t=.40'),(Q+'f_Andar_cavv_0.png','Andar'),(Q+'f_Disparo_cavv_0.png','Disparo')],2,(760,560))
folha('06_texturas_de_efeito.jpg',[(Q+'ef.jpg','feixe, casca (2x lado a lado), estilhaco 2x2, folha de poderes, marca do pe')],1,(1560,1080))
