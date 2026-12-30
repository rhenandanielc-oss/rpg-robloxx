"""Monta os 4 GLB do jogo: texturas dentro, e a sela aprovada junto no adulto (mesmos ossos). python build/k6_embutir.py [Adulto PreAdulto Jovem Filhote]"""
import sys,io,os,struct,json,array
B=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
def le(p):
    b=open(p,'rb').read(); L=struct.unpack('<I',b[12:16])[0]; g=json.loads(b[20:20+L]); q=20+L; T=struct.unpack('<I',b[q:q+4])[0]; return g,b[q+8:q+8+T]
def grava(p,g,bi):
    while len(bi)%4: bi.append(0)
    g['buffers']=[dict(byteLength=len(bi))]; j=json.dumps(g,separators=(',',':')).encode(); j+=b' '*(-len(j)%4)
    open(p,'wb').write(struct.pack('<III',0x46546C67,2,28+len(j)+len(bi))+struct.pack('<II',len(j),0x4E4F534A)+j+struct.pack('<II',len(bi),0x004E4942)+bytes(bi)); return round(os.path.getsize(p)/1e6,2)
from PIL import Image
T=B+'/e4b/tex/Leao_Solar_E4b_%s_1024.png'; X=B+'/export/tex/'
def fonte(n,k):
    if n=='Filhote': return X+dict(cor='T_dourado_filhote_cor.png',normal='T_filhote_normal.png',rugosidade='T_filhote_rug.png')[k]
    return T%k
def embute(n):
    g,b=le(B+'/export/%s_cru.glb'%n); bi=bytearray(b); lado=512 if n in('Filhote','Jovem') else 1024
    def png(k):
        im=Image.open(fonte(n,k)).convert('RGB')
        if k=='rugosidade': c=im.split(); im=Image.merge('RGB',(Image.new('L',im.size,255),c[1],Image.new('L',im.size,0)))
        ld=1024 if n=='Filhote' and k=='cor' else lado; m=io.BytesIO(); (im if im.size[0]==ld else im.resize((ld,ld),Image.LANCZOS)).save(m,'PNG',optimize=True); return m.getvalue()
    g['images'],g['textures'],g['samplers']=[],[],[dict(magFilter=9729,minFilter=9987,wrapS=10497,wrapT=10497)]
    for i,k in enumerate(('cor','normal','rugosidade')):
        while len(bi)%4: bi.append(0)
        d=png(k); g['bufferViews'].append(dict(buffer=0,byteOffset=len(bi),byteLength=len(d))); bi+=d; g['images'].append(dict(bufferView=len(g['bufferViews'])-1,mimeType='image/png',name='T_%s_%s'%(n,k))); g['textures'].append(dict(source=i,sampler=0))
    assert len(g['materials'])==1; g['materials'][0]=dict(name='M_Leao_'+n,pbrMetallicRoughness=dict(baseColorTexture=dict(index=0),metallicRoughnessTexture=dict(index=2),metallicFactor=0,roughnessFactor=1),normalTexture=dict(index=1),doubleSided=True)
    k=next(x for x in g['nodes'] if 'mesh' in x); k['name']='Leao_Solar'; g['meshes'][k['mesh']]['name']='Leao_Solar'; return g,bi
def sela(g,bi):
    h,c=le(B+'/export/sela/Leao_Solar_Sela.glb')
    n1=[g['nodes'][j]['name'] for j in g['skins'][0]['joints']]; n2=[h['nodes'][j]['name'] for j in h['skins'][0]['joints']]
    def mats(G,bb): a=G['accessors'][G['skins'][0]['inverseBindMatrices']]; v=G['bufferViews'][a['bufferView']]; o=v.get('byteOffset',0)+a.get('byteOffset',0); return array.array('f',bytes(bb[o:o+a['count']*64]))
    ma,mb=mats(g,bi),mats(h,c); ordem=[n1.index(x) for x in n2]; d=max(abs(ma[ordem[i]*16+k]-mb[i*16+k]) for i in range(len(n2)) for k in range(16)); print('sela: mesma ordem de ossos',n1==n2,len(n1),'diferenca das matrizes',round(d,5)); assert sorted(n1)==sorted(n2) and d<2e-3
    while len(bi)%4: bi.append(0)
    of,nv,na,ni,nt,ns,nm,nh=len(bi),len(g['bufferViews']),len(g['accessors']),len(g['images']),len(g['textures']),len(g['samplers']),len(g['materials']),len(g['meshes']); bi+=c
    for v in h['bufferViews']: v['byteOffset']=v.get('byteOffset',0)+of; g['bufferViews'].append(v)
    for a in h['accessors']:
        if 'bufferView' in a: a['bufferView']+=nv
        g['accessors'].append(a)
    for i in h['images']: i['bufferView']+=nv; g['images'].append(i)
    g['samplers']+=h.get('samplers',[])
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
    sk=0
    if n1!=n2:                                                                 # ordem diferente: a sela usa a propria lista de ossos, apontando para os mesmos nos
        s=dict(h['skins'][0]); s['joints']=[next(i for i,n in enumerate(g['nodes']) if n.get('name')==x) for x in n2]; s['inverseBindMatrices']+=na
        s.pop('skeleton',None); g['skins'].append(s); sk=1
    alvo=[n for n in h['nodes'] if 'mesh' in n]; pai=next(i for i,n in enumerate(g['nodes']) if any('mesh' in g['nodes'][x] for x in n.get('children',[])))
    for n in alvo: g['nodes'].append(dict(name='Leao_Solar_Sela',mesh=n['mesh']+nh,skin=sk)); g['nodes'][pai]['children'].append(len(g['nodes'])-1)
if __name__=="__main__":
    os.makedirs(B+'/export/envio',exist_ok=True)
    for n in sys.argv[1:] or ('Adulto','PreAdulto','Jovem','Filhote'):
        g,bi=embute(n)
        if n=='Adulto': sela(g,bi)
        tri=[(x['name'],sum(g['accessors'][p['indices']]['count']//3 for p in g['meshes'][x['mesh']]['primitives'])) for x in g['nodes'] if 'mesh' in x]
        print(n,grava(B+'/export/envio/Leao_%s.glb'%n,g,bi),'MB',tri,'ossos',len(g['skins'][0]['joints']))
