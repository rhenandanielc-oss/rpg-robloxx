"""Junta num GLB so: corpo + chifres/cascos (R4 aprovado) + sela aprovada, mesmos ossos. python build/j1_glb.py -> export/envio/Bufalo_Adulto.glb. Nada das malhas muda."""
import json,struct,os
B=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
def le(p):
    b=open(p,'rb').read(); L=struct.unpack('<I',b[12:16])[0]; g=json.loads(b[20:20+L]); q=20+L; T=struct.unpack('<I',b[q:q+4])[0]; return g,b[q+8:q+8+T]
def grava(p,g,bi):
    while len(bi)%4: bi.append(0)
    g['buffers']=[dict(byteLength=len(bi))]; j=json.dumps(g,separators=(',',':')).encode(); j+=b' '*(-len(j)%4)
    open(p,'wb').write(struct.pack('<III',0x46546C67,2,28+len(j)+len(bi))+struct.pack('<II',len(j),0x4E4F534A)+j+struct.pack('<II',len(bi),0x004E4942)+bytes(bi)); return round(os.path.getsize(p)/1e6,2)
if __name__=="__main__":
    g,b=le(B+'/export/envio/Bufalo_Adulto.glb'); h,c=le(B+'/montaria/export/sela/Bufalo_Colossal_Sela.glb'); bi=bytearray(b)
    while len(bi)%4: bi.append(0)
    of,nv,na,ni,nt,ns,nm,nh=len(bi),len(g['bufferViews']),len(g['accessors']),len(g['images']),len(g['textures']),len(g.get('samplers',[])),len(g['materials']),len(g['meshes']); bi+=c
    for v in h['bufferViews']: v['byteOffset']=v.get('byteOffset',0)+of; g['bufferViews'].append(v)
    for a in h['accessors']: a['bufferView']+=nv; g['accessors'].append(a)
    for i in h['images']: i['bufferView']+=nv; g['images'].append(i)
    g.setdefault('samplers',[]); g['samplers']+=h.get('samplers',[])
    for t in h['textures']:
        t['source']+=ni
        if 'sampler' in t: t['sampler']+=ns
        g['textures'].append(t)
    def tx(o):
        if isinstance(o,dict):
            for k,v in o.items():
                if k.endswith('Texture') and isinstance(v,dict): v['index']+=nt
                else: tx(v)
    for m in h['materials']: tx(m); g['materials'].append(m)
    for m in h['meshes']:
        for p in m['primitives']: p['attributes']={k:v+na for k,v in p['attributes'].items()}; p['indices']+=na; p['material']+=nm
        g['meshes'].append(m)
    n1=[g['nodes'][j]['name'] for j in g['skins'][0]['joints']]; n2=[h['nodes'][j]['name'] for j in h['skins'][0]['joints']]; print("ossos iguais",n1==n2,len(n1))
    import array
    def mats(G,bb): a=G['accessors'][G['skins'][0]['inverseBindMatrices']]; v=G['bufferViews'][a['bufferView']]; o=v.get('byteOffset',0); return array.array('f',bytes(bb[o:o+a['count']*64]))
    g0,b0=le(B+'/export/envio/Bufalo_Adulto.glb'); h0,c0=le(B+'/montaria/export/sela/Bufalo_Colossal_Sela.glb'); d=max(abs(x-y) for x,y in zip(mats(g0,b0),mats(h0,c0))); print("dif matrizes",round(d,5)); assert n1==n2 and d<1e-3
    alvo=[n for n in h['nodes'] if 'mesh' in n]; pai=next(i for i,n in enumerate(g['nodes']) if any('mesh' in g['nodes'][x] for x in n.get('children',[])))
    for n in alvo: g['nodes'].append(dict(name=n['name'],mesh=n['mesh']+nh,skin=0)); g['nodes'][pai]['children'].append(len(g['nodes'])-1)
    print("MB",grava(B+'/export/envio/Bufalo_Adulto.glb',g,bi),[(n['name'],n.get('mesh')) for n in g['nodes'] if 'mesh' in n],[m['name'] for m in g['materials']],[(i.get('name'),) for i in g['images']])
