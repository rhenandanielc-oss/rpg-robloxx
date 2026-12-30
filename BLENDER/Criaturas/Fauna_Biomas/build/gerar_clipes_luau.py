# gera DOCS/fauna/src/replicado/Fauna_Clipes.luau a partir de export/clipes.json e export/ids.json (ids das animacoes enviadas)
import json,os
B='BLENDER/Criaturas/Fauna_Biomas/export/'; c=json.load(open(B+'clipes.json',encoding='utf-8')); ids=json.load(open(B+'ids.json',encoding='utf-8')) if os.path.exists(B+'ids.json') else {}
o=['-- Fauna_Clipes: movimentos da fauna (gerado por gerar_clipes_luau.py; nao editar a mao). vel = passada em studs/s; dano = instante do golpe','return {']
for n,t in c.items():
    L=[]
    for k,x in t.items():
        i=ids.get('anim',{}).get(n+'_'+k,''); d=(x.get('eventos') or {}).get('dano')
        L.append('%s = { id = "%s", dur = %g, loop = %s%s%s }'%(k,('rbxassetid://'+str(i)) if i else '',round(x['dur'],3),'true' if x['loop'] else 'false',', vel = %g'%round(x['vel'],2) if x.get('vel') else '',', dano = %g'%d if d else ''))
    o.append('\t%s = { %s },'%(n,', '.join(L)))
o.append('}'); open('DOCS/fauna/src/replicado/Fauna_Clipes.luau','w',encoding='utf-8',newline='\n').write('\n'.join(o)+'\n')
