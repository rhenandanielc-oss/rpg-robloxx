"""malhas + esqueleto no Blender. blender -b --factory-startup -P build/m5_monta.py -- Adulto assado/adulto.blend"""
import bpy, sys, os, numpy as np; sys.path.insert(0,os.path.abspath('build')); import monta as M, esq as E; from mathutils import Vector as V
def material(nome,cor,nor,rug,brilho=None,forca=1.):
    m=bpy.data.materials.new(nome); m.use_nodes=True; nt=m.node_tree; b=nt.nodes['Principled BSDF']; b.inputs['Metallic'].default_value=0; m.use_backface_culling=False
    def im(c,nc):
        t=nt.nodes.new('ShaderNodeTexImage'); t.image=bpy.data.images.load(os.path.abspath(c),check_existing=True)
        if nc: t.image.colorspace_settings.name='Non-Color'
        return t
    ic=im(cor,False); ic.name='COR'; nt.links.new(ic.outputs[0],b.inputs['Base Color']); s=nt.nodes.new('ShaderNodeSeparateColor'); nt.links.new(im(rug,True).outputs[0],s.inputs[0]); nt.links.new(s.outputs[1],b.inputs['Roughness']); n=nt.nodes.new('ShaderNodeNormalMap'); nt.links.new(im(nor,True).outputs[0],n.inputs['Color']); nt.links.new(n.outputs[0],b.inputs['Normal'])
    if brilho: mx=nt.nodes.new('ShaderNodeMix'); mx.data_type='RGBA'; mx.blend_type='MULTIPLY'; mx.inputs[0].default_value=1; nt.links.new(im(brilho,True).outputs[0],mx.inputs[6]); nt.links.new(ic.outputs[0],mx.inputs[7]); nt.links.new(mx.outputs[2],b.inputs['Emission Color']); b.inputs['Emission Strength'].default_value=forca
    return m
def monta(idade,mat):
    S,O=M.monta(idade); sc=bpy.context.scene; ar=bpy.data.armatures.new('Serpente_Rig'); rg=bpy.data.objects.new('Serpente_Rig',ar); sc.collection.objects.link(rg); bpy.context.view_layer.objects.active=rg; bpy.ops.object.mode_set(mode='EDIT')
    for k,(h,t,n,p) in O.items():
        e=ar.edit_bones.new(k); e.head=V(h); e.tail=V(t); e.align_roll(V(n)); e.use_deform=True
        if p: e.parent=ar.edit_bones[p]
    bpy.ops.object.mode_set(mode='OBJECT'); obs=[]; usados=set()
    for nm,m in S.items():
        me=bpy.data.meshes.new(nm); me.from_pydata(m['co'].tolist(),[],m['t'].tolist()); u=me.uv_layers.new(name='UVMap'); u.data.foreach_set('uv',m['uv'].reshape(-1).astype('f4')); me.polygons.foreach_set('use_smooth',np.ones(len(m['t']),bool)); me.update(); me.normals_split_custom_set_from_vertices(m['no'].tolist()); x=bpy.data.objects.new(nm,me); sc.collection.objects.link(x); B,W=M.limpa(m['p'],len(m['co']))
        if nm=='Serpente_Marinha': 
            i=int(np.argmin(abs(m['co'][:,1])+m['co'][:,2]*3)); j=B.index('Corpo'); W[i,j]-=.02; B.append('Raiz'); W=np.concatenate([W,np.zeros((len(W),1))],1); W[i,-1]=.02
        for j,b in enumerate(B):
            q=np.where(W[:,j]>0)[0]
            if not len(q): continue
            g=x.vertex_groups.new(name=b); usados.add(b); [g.add([int(i)],float(W[i,j]),'REPLACE') for i in q]
        mo=x.modifiers.new('Rig','ARMATURE'); mo.object=rg; x.parent=rg; me.materials.append(mat); obs.append(x); print(nm,idade,'tris',len(m['t']),'verts',len(m['co']))
    print('ossos',len(O),'sem peso',set(O)-usados); return rg,obs
if __name__=='__main__':
    a=sys.argv[sys.argv.index('--')+1:]; pr='filhote' if a[0]=='Filhote' and os.path.exists('tex/T_filhote_cor.png') else 'azul'; [bpy.data.objects.remove(o) for o in list(bpy.data.objects)]
    monta(a[0],material('M_Serpente_'+a[0],'tex/T_%s_cor.png'%pr,'tex/T_adulto_normal.png','tex/T_azul_rug.png')); bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(a[1]),compress=True); print('PRONTO')
