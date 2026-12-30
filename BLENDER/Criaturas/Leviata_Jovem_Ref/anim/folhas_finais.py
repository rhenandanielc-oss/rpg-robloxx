"""folhas de TODOS os movimentos, com nome e tempo. python anim/folhas_finais.py -> review/mov_1..5.jpg"""
import subprocess, os, json; from PIL import Image, ImageDraw, ImageFont
os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); W=480; F=ImageFont.truetype('C:/Windows/Fonts/arial.ttf',17)
P=[['NadoParado:lado:0/1/2/3/4:ca','Nado:lado:0/.6/1.2/1.8/2.4:ca','NadoRapido:lado:0/.36/.72/1.08/1.44:ca','FundoParado:q34:0/1.1/2.2/3.3/4.4','Fundo:q34:0/.64/1.28/1.92/2.56:c','FundoRapido:q34:0/.34/.68/1.02/1.36','VirarE:top:0/.5/1/1.5/2'],
 ['VirarD:top:0/.5/1/1.5/2','Mergulhar:mer:.4/.9/1.3/1.8/2.6:ar','Emergir:eme:.2/.6/1/1.4/1.72:ar','Respirar:lado:.3/.72/1.2/1.7/2.4:a','Mordida:q34:.15/.34/.5/.62/.9:ca','MordidaMov:cab:.15/.28/.42/.5/.8','CaudaGolpe:lado:.3/.6/.85/.98/1.3:a'],
 ['OndaTitanica:q34:.4/.8/1.15/1.42/1.8:ca','Rugido:q34:.35/.8/1.5/2.2/2.8:a','RupturaMares:longe:.5/1.5/2.4/3.3/4.4:a','Ameaca:q34:.3/.8/1.2/1.6/2.3:a','ReacaoGolpe:q34:.07/.14/.3/.5/.8:a','ReacaoGolpeMov:cab:.06/.12/.25/.4/.6','Atordoado:q34:0/.8/1.6/2.4/3.2:a'],
 ['Comer:cab:.1/.5/.9/1.7/2.5:a','Descanso:q34:0/1.5/3/4.5/6:a','Terra:q34:0/.45/.95/1.4/2:sc','TerraParada:q34:0/1/2/3/4:s','Montar_E:monE:.2/.62/1.1/1.7/2.3:a','Montar_D:fr:.2/.62/1.1/1.7/2.3:a','Desmontar_E:monE:.3/.85/1.4/1.9/2.4:a'],
 ['Desmontar_D:fr:.3/.85/1.4/1.9/2.4:a','MontarAreia_E:monE:.2/.62/1.1/1.7/2.3:s','MontarAreia_D:fr:.2/.62/1.1/1.7/2.3:s','DesmontarAreia_E:monE:.3/.85/1.4/1.9/2.4:s','DesmontarAreia_D:fr:.3/.85/1.4/1.9/2.4:s','Morte:t34:.4/1/1.8/2.6/4.4:a','Morto:t34:0/2/4/6/7:a']]
import sys; SO=[int(x) for x in sys.argv[1:]]
for k,L in enumerate(P,1):
    if SO and k not in SO: continue
    subprocess.run(['bash','b.sh','review/q/adulto.blend','-P','anim/ver.py','--']+L,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL); h=int(340*W/560); S=Image.new('RGB',(W*5,(h+24)*len(L)),(30,34,40)); d=ImageDraw.Draw(S)
    for r,e in enumerate(L):
        n,v,t=e.split(':')[:3]; j=json.load(open('anim/json/%s.json'%n)); d.text((8,r*(h+24)+3),'%s   %.2f s%s%s'%(n,j['duracao'],'   laco' if j['loop'] else '','   %g studs/s'%j['velocidade'] if j['velocidade'] else ''),font=F,fill=(235,235,235))
        for i,q in enumerate(t.split('/')): im=Image.open('review/q/f_%s_%s_%d.png'%(n,v,i)).convert('RGB').resize((W,h),Image.LANCZOS); S.paste(im,(i*W,r*(h+24)+24)); d.text((i*W+W-62,r*(h+24)+28),q+' s',font=F,fill=(20,20,20))
    S.save('review/mov_%d.jpg'%k,quality=88); print('mov',k,flush=True)
