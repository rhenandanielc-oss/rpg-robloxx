# nivelar_sons.py: iguala a altura dos sons dos animais pela medida real (nivel A a 35 studs, banca de 28/12). Alvo por tipo; a referencia e o kit do Urso aprovado (-32 a -37). Roda UMA vez por medida.
import re,sys
med=dict(p.rsplit(' ',1) for p in open(sys.argv[1]).read().strip().split('  ')); F='fauna/src/replicado/Sons_Bichos.luau'
G={-35:'cer_ruge leo_ruge lobo_uivo buf_muge',-36:'fogo_estoura gelo_quebra raio_forte agua_onda buf_tremor buf_racha bas_tomba bas_morre',-40:'mordida esc_pinca esc_ferrao esc_aperta cristal_bate raio_estala golpeado luz_dispara agua_salta bas_boca neve_onda',
 -41:'leo_ataca lobo_ataca mar_rosna bas_olhar baque fogo_sopro neve_corre leo_filhote',-43:'leo_rosna lobo_rosna bas_rosna bas_chia bas_dor buf_geme leo_geme buf_bufa fogo_voo fogo_junta gelo_voo gelo_tinido luz_junta leo_luz esc_areia esc_chia',
 -47:'bas_escamas bas_some vento terra_voa agua_bolha',-54:'bas_respira leo_respira leo_arfa buf_respira bas_sela buf_pasta'}
b=open(F,encoding='utf8').read(); o=[]
for alvo,ns in G.items():
    for n in ns.split():
        d=max(-9,min(15,alvo-int(med[n]))); r=re.compile(r'(\n\t'+n+r' = \{.*?\bvol = )([\d.]+)'); m=r.search(b); assert m,n; v=float(m.group(2)); w=round(v*10**(d/20),3); b=b[:m.start(2)]+('%g'%w)+b[m.end(2):]; o.append(f'{n} {v}>{w}')
open(F,'w',encoding='utf8',newline='\n').write(b); print('; '.join(o))
