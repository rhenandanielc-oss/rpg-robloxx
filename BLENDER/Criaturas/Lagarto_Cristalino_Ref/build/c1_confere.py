"""reabre os GLB num Blender vazio e confere: ossos, triangulos, texturas, chao, e os movimentos em cada idade. blender -b --factory-startup -P build/c1_confere.py"""
import bpy, os, json, glob, numpy as np; from mathutils import Matrix as M, Quaternion as Q
J={os.path.basename(a)[:-5]:json.load(open(a)) for a in sorted(glob.glob('anim/json/*.json'))}; base=None
for i in('Adulto','PreAdulto','Jovem','Filhote'):
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=os.path.abspath('export/envio/Lagarto_%s.glb'%i),bone_heuristic='BLENDER'); rg=[o for o in bpy.data.objects if o.type=='ARMATURE'][0]; ms=[o for o in bpy.data.objects if o.type=='MESH' and o.parent==rg]; bo=[b.name for b in rg.data.bones]; base=base or bo
    print(i,'ossos',len(bo),'iguais' if bo==base else 'DIFERENTES','|',[(o.name,len(o.data.polygons),[m.name for m in o.data.materials]) for o in ms],'| imagens',[(x.name,x.size[:]) for x in bpy.data.images if x.size[0]])
    for o in ms:
        g=np.zeros(len(o.data.vertices)); nn=np.zeros(len(g),int)
        for v in o.data.vertices: g[v.index]=sum(e.weight for e in v.groups); nn[v.index]=sum(e.weight>0 for e in v.groups)
        w=np.array([(o.matrix_world@v.co)[:] for v in o.data.vertices]); print('  ',o.name,'pesos soma %.3f..%.3f max %d ossos'%(g.min(),g.max(),nn.max()),'min',w.min(0).round(3),'max',w.max(0).round(2))
    usados={b for o in ms for b in [g.name for g in o.vertex_groups]}; print('   ossos sem peso',set(bo)-usados)
    ob=[o for o in ms if 'Sela' not in o.name]; pior=[]
    for n,d in J.items():
        mn=9; q=d['quadros']; quem=''
        for f in range(0,q,max(1,q//8)):
            for b,v in d['ossos'].items(): w=v[f*7:f*7+7]; rg.pose.bones[b].matrix_basis=M.Translation(w[4:])@Q((w[3],w[0],w[1],w[2])).to_matrix().to_4x4()
            bpy.context.view_layer.update(); dg=bpy.context.evaluated_depsgraph_get()
            for o in ob:
                e=o.evaluated_get(dg); me=e.data; c=np.empty(len(me.vertices)*3); me.vertices.foreach_get('co',c); z=c.reshape(-1,3)@np.array(e.matrix_world)[:3,:3].T[:,2]+e.matrix_world[2][3]; k=z.argmin()
                if z[k]<mn: mn=float(z[k]); gg=max(o.data.vertices[int(k)].groups,key=lambda x:x.weight).group; quem='%s t%.2f'%(o.vertex_groups[gg].name,f/30)
        if mn<-.05 or (mn>.08 and not n.startswith('Nado')): pior.append((n,round(mn,2),quem))
    print('   movimentos com chao fora de -0,05..0,08:',pior)
print('PRONTO')
