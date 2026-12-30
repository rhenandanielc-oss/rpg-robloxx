"""reabre os GLB num Blender vazio e confere ossos, triangulos, texturas, influencias, barriga no chao; aplica os .rbxmx (arquivo final) e mede de novo. bash b.sh --factory-startup -P build/c1_confere.py"""
import bpy, os, json, numpy as np, xml.etree.ElementTree as ET
os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); C=json.load(open('export/envio/clipes.json',encoding='utf-8'))['clipes']; ref=None; rel=json.load(open('anim/relatorio.json'))
for n in('Adulto','PreAdulto','Jovem','Filhote'):
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=os.path.abspath('export/envio/Leviata_%s.glb'%n)); rg=[o for o in bpy.data.objects if o.type=='ARMATURE'][0]; ms=[o for o in bpy.data.objects if o.type=='MESH' and o.name.startswith('Leviata')]; nb=[b.name for b in rg.data.bones]; ref=ref or nb
    print('==',n,'ossos',len(nb),'iguais ao adulto',set(nb)==set(ref),'raiz',[b.name for b in rg.data.bones if not b.parent],{o.name:len(o.data.polygons) for o in ms},'imgs',[(i.name,i.size[0]) for i in bpy.data.images if i.size[0]])
    P,WI,WP=[],[],[]; rw=np.array(rg.matrix_world)
    for o in ms:
        k=np.array([len([g for g in v.groups if g.weight>.0001]) for v in o.data.vertices]); s=np.array([sum(g.weight for g in v.groups) for v in o.data.vertices]); mw=np.array(rg.matrix_world.inverted()@o.matrix_world); co=np.array([v.co[:] for v in o.data.vertices])@mw[:3,:3].T+mw[:3,3]; w=co@rw[:3,:3].T+rw[:3,3]; print('  ',o.name,'influencias',k.min(),'a',k.max(),'soma',s.min().round(3),s.max().round(3),'altura min',w[:,2].min().round(3),'max',w[:,2].max().round(2))
        if 'Sela' in o.name: continue
        gn=[nb.index(g.name) for g in o.vertex_groups]
        for v in o.data.vertices: g=sorted([(x.weight,gn[x.group]) for x in v.groups],reverse=True)[:4]; g+=[(0,0)]*(4-len(g)); WI.append([x[1] for x in g]); WP.append([x[0] for x in g])
        P.append(co)
    P=np.concatenate(P); WI=np.array(WI); WP=np.array(WP); com=set(np.unique(WI[WP>0])); print('   ossos sem peso',[b for i,b in enumerate(nb) if i not in com]); RMs={b.name:np.array(b.matrix_local) for b in rg.data.bones}; PAI={b.name:(b.parent.name if b.parent else None) for b in rg.data.bones}; R={}
    for c in sorted(C):
        t=ET.parse('export/clipes/Leviata_%s.rbxmx'%c).getroot().find('Item'); mn,mx=9e9,-9e9; q0=q1=None; KF=t.findall('Item')
        for ki,kf in enumerate(KF[::(1 if n=='Adulto' else 6)]):
            L={}
            def anda(it):
                nm=it.find("Properties/string[@name='Name']").text; cf=it.find("Properties/CoordinateFrame")
                if cf is not None: v={x.tag:float(x.text) for x in cf}; m=np.eye(4); m[:3,3]=[v['X'],v['Y'],v['Z']]; m[:3,:3]=[[v['R%d%d'%(i,j)] for j in range(3)] for i in range(3)]; L[nm]=m
                for f in it.findall('Item'):
                    if f.get('class')=='Pose': anda(f)
            for it in kf.findall('Item'):
                if it.get('class')=='Pose': anda(it)
            X={}
            for b in nb: p=PAI[b]; loc=(np.linalg.inv(RMs[p])@RMs[b] if p else RMs[b])@L.get(b,np.eye(4)); X[b]=(X[p]@loc) if p else loc
            D=np.stack([X[b]@np.linalg.inv(RMs[b]) for b in nb]); r=np.zeros_like(P)
            for k in range(4): r+=WP[:,k:k+1]*(np.einsum('nij,nj->ni',D[WI[:,k],:3,:3],P)+D[WI[:,k],:3,3])
            z=(r@rw[:3,:3].T+rw[:3,3])[:,2]; mn=min(mn,z.min()); mx=max(mx,z.max()); q1=r; q0=r if q0 is None else q0
        R[c]=(round(float(mn),2),round(float(mx),2),round(float(np.abs(q1-q0).max()),2) if C[c]['loop'] else None)
    if n=='Adulto': print('  confere com o motor:',{c:(v[0],rel[c]['minz']) for c,v in R.items() if abs(v[0]-rel[c]['minz'])>.35} or 'todos iguais'); print('  lacos (salto do ultimo para o primeiro quadro):',{c:v[2] for c,v in R.items() if v[2] is not None})
    print('  na areia (altura min):',{c:v[0] for c,v in R.items() if C[c]['meio']=='areia'})
print('PRONTO')
