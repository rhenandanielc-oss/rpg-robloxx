# cortar_silencio.py: adianta o inicio de cada tomada ate 0,05 s antes da subida medida no Play (28/12). Roda UMA vez.
import re
M='''agua_bolha:1 .82,agua_bolha:2 .47,bas_boca:1 .15,bas_dor:1 .13,bas_rosna:1 .20,buf_muge:1 1.27,esc_chia:1 .78,esc_chia:2 .59,fogo_estoura:1 .48,fogo_estoura:2 .87,fogo_voo:1 .13,leo_arfa:1 .13,leo_ataca:1 .32,leo_ataca:2 .25,leo_ataca:3 .13,leo_filhote:1 .89,leo_geme:1 .17,leo_geme:2 .38,leo_respira:1 .55,leo_respira:2 .80,leo_respira:3 .70,leo_rosna:1 .52,leo_rosna:2 .37,leo_rosna:3 .23,leo_ruge:1 .33,leo_ruge:2 .53,lobo_ataca:1 .17,lobo_rosna:1 .43,lobo_uivo:1 .18,mar_rosna:1 .13,mar_rosna:2 .13'''
F='fauna/src/replicado/Sons_Bichos.luau'; b=open(F,encoding='utf8').read(); n=0
for x in M.split(','):
    k,s=x.split(); nome,i=k.split(':'); m=re.search(r'\n\t'+nome+r' = \{ ids = \{(.*?)\} \}',b); ids=re.findall(r'\{ (\d+), ([\d.]+), (\d+)',m.group(1)+' }'); novo=list(map(list,ids)); novo[int(i)-1][1]='%g'%round(float(novo[int(i)-1][1])+float(s)-.05,2)
    b=b[:m.start(1)]+' '+', '.join('{ %s, %s, %s }'%tuple(q) for q in novo)+b[m.end(1)+1:]; n+=1
open(F,'w',encoding='utf8',newline='\n').write(b); print(n)
