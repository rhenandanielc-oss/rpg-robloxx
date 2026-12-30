"""reabre os GLB num Blender vazio e confere: ossos, triangulos, texturas, influencias, pes no chao, e aplica clipes do .rbxmx (o arquivo final) para medir de novo.  blender -b --factory-startup -P build/c1_confere.py"""
import bpy, os, sys, json, re, numpy as np
from mathutils import Matrix as M
import xml.etree.ElementTree as ET
os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); C=json.load(open('export/envio/clipes.json'))['clipes']; tot={}
for n in('Adulto','PreAdulto','Jovem','Filhote'):
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=os.path.abspath('export/envio/Escorpiao_%s.glb'%n)); rg=[o for o in bpy.data.objects if o.type=='ARMATURE'][0]; ms=[o for o in bpy.data.objects if o.type=='MESH' and o.name.startswith('Escorpiao')]
    print('==',n,'ossos',len(rg.data.bones),'raiz',[b.name for b in rg.data.bones if not b.parent],{o.name:len(o.data.polygons) for o in ms},'imgs',[(i.name,i.size[0]) for i in bpy.data.images if i.size[0]])
    for o in ms:
        k=np.array([len([g for g in v.groups if g.weight>.0001]) for v in o.data.vertices]); s=np.array([sum(g.weight for g in v.groups) for v in o.data.vertices]); print('  ',o.name,'infl max',k.max(),'min',k.min(),'soma',s.min().round(3),s.max().round(3))
    RMs={b.name:np.array(b.matrix_local) for b in rg.data.bones}; dg=[]
    P=[]; W=[]
    for o in ms:
        gn=[g.name for g in o.vertex_groups]; mw=np.array(rg.matrix_world.inverted()@o.matrix_world); co=np.array([v.co[:] for v in o.data.vertices])@mw[:3,:3].T+mw[:3,3]; P.append(co); W+=[gn[max(v.groups,key=lambda g:g.weight).group] for v in o.data.vertices]
    P=np.concatenate(P); W=np.array(W); PAI={b.name:(b.parent.name if b.parent else None) for b in rg.data.bones}; ordem=[b.name for b in rg.data.bones]
    pes=[b for b in ordem if b.startswith('Pe')]; rw=np.array(rg.matrix_world); alt=lambda q:(q@rw[:3,:3].T+rw[:3,3])[:,2]
    print('  repouso: pe mais baixo',{b:round(float(alt(P[W==b]).min()),3) for b in pes[:8]})
    for c in sorted(C):
        if c in('Enterrar','Enterrado','Emergir'): continue
        t=ET.parse('export/clipes/Escorpiao_%s.rbxmx'%c).getroot().find('Item'); mn=9; mx=-9; pmin={b:9 for b in pes}
        for kf in t.findall('Item'):
            L={}
            def anda(it):
                nm=it.find("Properties/string[@name='Name']").text; cf=it.find("Properties/CoordinateFrame")
                if cf is not None: v={x.tag:float(x.text) for x in cf}; m=np.eye(4); m[:3,3]=[v['X'],v['Y'],v['Z']]; m[:3,:3]=[[v['R%d%d'%(i,j)] for j in range(3)] for i in range(3)]; L[nm]=m
                for f in it.findall('Item'):
                    if f.get('class')=='Pose': anda(f)
            for it in kf.findall('Item'):
                if it.get('class')=='Pose': anda(it)
            X={}
            for b in ordem:
                p=PAI[b]; R=RMs[b]; loc=(np.linalg.inv(RMs[p])@R if p else R)@L.get(b,np.eye(4)); X[b]=(X[p]@loc) if p else loc
            z=9
            for b in ordem:
                q=P[W==b]
                if not len(q): continue
                D=X[b]@np.linalg.inv(RMs[b]); h=alt(q@D[:3,:3].T+D[:3,3]).min(); z=min(z,h)
                if b in pmin: pmin[b]=min(pmin[b],h)
            mn=min(mn,z); mx=max(mx,min(pmin.values()))
        tot[(n,c)]=(round(float(mn),2),round(float(max(pmin.values())),2))
    print('  clipes: (mais fundo, pe que menos toca o chao)',{c:v for (a,c),v in tot.items() if a==n and (v[0]<-.12 or v[1]>.1)} or 'todos entre -0.12 e 0.10')
print('PRONTO')
