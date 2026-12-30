"""poe cor/normal/rugosidade dentro dos GLB. python build/m8_embutir.py Adulto PreAdulto Jovem Filhote"""
import sys,io,os,struct,json
from PIL import Image
B=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
def le(p):
    b=open(p,'rb').read(); L=struct.unpack('<I',b[12:16])[0]; g=json.loads(b[20:20+L]); q=20+L; T=struct.unpack('<I',b[q:q+4])[0]; return g,b[q+8:q+8+T]
def grava(p,g,bi):
    while len(bi)%4: bi.append(0)
    g['buffers']=[dict(byteLength=len(bi))]; j=json.dumps(g,separators=(',',':')).encode(); j+=b' '*(-len(j)%4)
    open(p,'wb').write(struct.pack('<III',0x46546C67,2,28+len(j)+len(bi))+struct.pack('<II',len(j),0x4E4F534A)+j+struct.pack('<II',len(bi),0x004E4942)+bytes(bi)); return round(os.path.getsize(p)/1e6,2)
def png(im,lado): m=io.BytesIO(); im.resize((lado,lado),Image.LANCZOS).save(m,'PNG',optimize=True); return m.getvalue()
def rug(p,met=None): r=Image.open(p).convert('L'); return Image.merge('RGB',(Image.new('L',r.size,255),r,Image.open(met).convert('L').resize(r.size) if met else Image.new('L',r.size,0)))
if __name__=='__main__':
    for n in sys.argv[1:]:
        g,b=le(B+'/export/%s_cru.glb'%n); bi=bytearray(b); fil=n=='Filhote'; lado=1024 if n in('PreAdulto','Adulto') else 512; pr='filhote' if fil else 'azul'; T=B+'/tex/T_%s_%d.png'; L=[]; MAT={}
        for i in(1,2): MAT[str(i)]=len(L); L+=[('T_Leviata_%s_cor_%d'%(n,i),png(Image.open(T%(pr+'_cor',i)).convert('RGB'),lado)),('T_Leviata_%s_normal_%d'%(n,i),png(Image.open(T%(('filhote' if fil else 'adulto')+'_normal',i)).convert('RGB'),lado)),('T_Leviata_%s_rugosidade_%d'%(n,i),png(rug(T%('rug',i)),lado if lado==512 else 512))]
        if n=='Adulto':
            S=B+'/sela/m/T_%s.png'; MAT['Sela']=len(L); K=[('T_Leviata_Sela_Cor',png(Image.open(S%'base_color').convert('RGB'),1024)),('T_Leviata_Sela_Normal',png(Image.open(S%'normal').convert('RGB'),1024)),('T_Leviata_Sela_MetalRug',png(rug(S%'roughness',S%'metallic'),512))]; L+=K
            for k,d in K: open(B+'/export/tex/%s.png'%k,'wb').write(d)
        g['images'],g['textures'],g['samplers']=[],[],[dict(magFilter=9729,minFilter=9987,wrapS=10497,wrapT=10497)]
        for i,(k,d) in enumerate(L):
            while len(bi)%4: bi.append(0)
            g['bufferViews'].append(dict(buffer=0,byteOffset=len(bi),byteLength=len(d))); bi+=d; g['images'].append(dict(bufferView=len(g['bufferViews'])-1,mimeType='image/png',name=k)); g['textures'].append(dict(source=i,sampler=0))
        for i,m in enumerate(g['materials']):
            sela='Sela' in m['name']; o=MAT['Sela' if sela else m['name'][-1]]; g['materials'][i]=dict(name=m['name'],doubleSided=True,normalTexture=dict(index=o+1),pbrMetallicRoughness=dict(baseColorTexture=dict(index=o),metallicRoughnessTexture=dict(index=o+2),**({} if sela else dict(metallicFactor=0,roughnessFactor=1))))
        print(n,grava(B+'/export/envio/Leviata_%s.glb'%n,g,bi),'MB',[x['name'] for x in g['nodes'] if 'mesh' in x],len(g['skins'][0]['joints']),[(m['name'],g['materials'][m['primitives'][0]['material']]['name'],len(m['primitives'])) for m in g['meshes']])
