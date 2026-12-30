"""monta o escorpiao de jogo (2 malhas com pele + esqueleto) numa idade. Usado como modulo ou:
blender -b Escorpiao_baixa.blend -P build/m5_monta.py -- Adulto saida.blend"""
import bpy, sys, os, json, math, numpy as np; sys.path.insert(0,os.path.abspath('build')); from montar import *
IDADES={'Adulto':dict(f=1.0),'PreAdulto':dict(f=.78,pinca=.94,cauda=.95,chifre=.88),'Jovem':dict(f=.52,pinca=.84,cauda=.86,chifre=.66),'Filhote':dict(f=.30,pinca=.72,cauda=.74,ferrao=.85,quel=.85,chifre=.34)}
RIG=('BracoE','AntebracoE','MaoE','DedoE','QueliceraE','BracoD','AntebracoD','MaoD','DedoD','QueliceraD')
def pais():
    p={'Raiz':None,'Corpo':'Raiz','Cauda1':'Corpo'}; p.update({'Cauda%d'%i:'Cauda%d'%(i-1) for i in range(2,6)}); p['Ferrao']='Cauda5'
    for l in 'ED':
        p['Quelicera'+l]='Corpo'; p['Braco'+l]='Corpo'; p['Antebraco'+l]='Braco'+l; p['Mao'+l]='Antebraco'+l; p['Dedo'+l]='Mao'+l
        for k in '1234': p['Quadril'+k+l]='Corpo'; p['Coxa'+k+l]='Quadril'+k+l; p['Canela'+k+l]='Coxa'+k+l; p['Pe'+k+l]='Canela'+k+l
    return p
def ossos(idade='Adulto'):
    """{osso:(head,tail,normal)} da idade e {osso:(centro velho, centro novo, escala)}"""
    E=esq(); B={}
    for k,(h,t,n) in E.items():
        B[k]=(np.array(h),np.array(t),np.array(n))
        if k.endswith('E') : m=np.array((-1.,1,1)); B[k[:-1]+'D']=(B[k][0]*m,B[k][1]*m,B[k][2]*m)
    a=IDADES[idade]; f=a['f']; pai=pais(); S={}
    for k in pai:
        s=1.
        if k[:-1] in('Braco','Antebraco','Mao','Dedo'): s=a.get('pinca',1); s=1-(1-s)*.6 if k[:-1] in('Braco','Antebraco') else s
        if k.startswith('Cauda') or k=='Ferrao': s=a.get('cauda',1)*(a.get('ferrao',1) if k=='Ferrao' else 1)
        if k.startswith('Quel'): s=a.get('quel',1)
        S[k]=s*f
    NH={}
    for k,p in pai.items(): NH[k]=B[k][0]*f if p in(None,'Raiz') else NH[p]+S[p]*(B[k][0]-B[p][0])
    return {k:(NH[k],NH[k]+S[k]*(B[k][1]-B[k][0]),B[k][2]) for k in pai},{k:(B[k][0],NH[k],S[k]) for k in pai}
def material(nome,cor,nor,rug):
    m=bpy.data.materials.new(nome); m.use_nodes=True; nt=m.node_tree; b=nt.nodes['Principled BSDF']; b.inputs['Metallic'].default_value=0; m.use_backface_culling=False
    def im(c,ncol): 
        t=nt.nodes.new('ShaderNodeTexImage'); t.image=bpy.data.images.load(os.path.abspath(c),check_existing=True)
        if ncol: t.image.colorspace_settings.name='Non-Color'
        return t
    nt.links.new(im(cor,False).outputs[0],b.inputs['Base Color']); s=nt.nodes.new('ShaderNodeSeparateColor'); nt.links.new(im(rug,True).outputs[0],s.inputs[0]); nt.links.new(s.outputs[1],b.inputs['Roughness']); n=nt.nodes.new('ShaderNodeNormalMap'); nt.links.new(im(nor,True).outputs[0],n.inputs['Color']); nt.links.new(n.outputs[0],b.inputs['Normal']); return m
def monta(idade='Adulto',mat=None,arq='Escorpiao_baixa.blend'):
    if 'B_Corpo' not in bpy.data.objects:
        with bpy.data.libraries.load(os.path.abspath(arq)) as (a,b): b.objects=[n for n in a.objects if n.startswith('B_')]
    bx={}
    for o in bpy.data.objects:
        if o.name.startswith('B_') and o.type=='MESH':
            me=o.data; nv=len(me.vertices); co=np.empty(nv*3); me.vertices.foreach_get('co',co); no=np.empty(nv*3); me.vertices.foreach_get('normal',no); t=np.empty(len(me.polygons)*3,int); me.polygons.foreach_get('vertices',t); uv=np.empty(len(me.loops)*2); me.uv_layers.active.data.foreach_get('uv',uv); bx[o.name[2:]]=(co.reshape(-1,3),no.reshape(-1,3),t.reshape(-1,3),uv.reshape(-1,3,2))
    OS,TR=ossos(idade); pai=pais(); sc=bpy.context.scene
    ar=bpy.data.armatures.new('Escorpiao_Rig'); rg=bpy.data.objects.new('Escorpiao_Rig',ar); sc.collection.objects.link(rg); bpy.context.view_layer.objects.active=rg; bpy.ops.object.mode_set(mode='EDIT')
    for k,p in pai.items():
        e=ar.edit_bones.new(k); h,t,n=OS[k]; e.head=V(h); e.tail=V(t); e.align_roll(V(n)); e.use_deform=True
        if p: e.parent=ar.edit_bones[p]
    bpy.ops.object.mode_set(mode='OBJECT')
    G={'Escorpiao_Colossal':[], 'Escorpiao_Colossal_Rigidos':[]}
    LI=[(p,o,np.array(A),np.array(d),e) for p,o,A,d,e in instancias(esq())]+[(p,o,np.array(A),np.array(d),e) for p,o,A,d,e in json.load(open('build/extras.json'))]
    ch=IDADES[idade].get('chifre',1); LI=[(p,o,A*ch if p=='Chifre' else A,d,e) for p,o,A,d,e in LI]
    for p,o,A,d,e in LI: G['Escorpiao_Colossal_Rigidos' if o in RIG else 'Escorpiao_Colossal'].append((p,o,A,d,e))
    obs=[]
    for nm,li in G.items():
        CO,NO,TT,UV,BO=[],[],[],[],[]; b0=0
        for p,o,A,d,e in li:
            co,no,t,uv=bx[p]; c=co@A.T+d; A_=np.linalg.inv(A).T; n=no@A_.T; n/=np.linalg.norm(n,axis=1,keepdims=True)+1e-9; h0,h1,s=TR[o]; c=(c-h0)*s+h1
            if e: t=t[:,::-1]; uv=uv[:,::-1]
            CO.append(c); NO.append(n); TT.append(t+b0); UV.append(uv); BO+=[o]*len(c); b0+=len(c)
        CO,NO,TT,UV=map(np.concatenate,(CO,NO,TT,UV)); me=bpy.data.meshes.new(nm); me.from_pydata(CO.tolist(),[],TT.tolist()); u=me.uv_layers.new(name='UVMap'); u.data.foreach_set('uv',UV.reshape(-1)); me.polygons.foreach_set('use_smooth',np.ones(len(TT),bool)); me.update(); me.normals_split_custom_set_from_vertices(NO.tolist()); x=bpy.data.objects.new(nm,me); sc.collection.objects.link(x); BO=np.array(BO)
        for k in pai:
            i=np.where(BO==k)[0]
            if len(i): x.vertex_groups.new(name=k).add(i.tolist(),1.0,'REPLACE')
        if nm=='Escorpiao_Colossal':                                       # a Raiz precisa de um pouco de peso
            i=int(np.where(BO=='Corpo')[0][CO[BO=='Corpo'][:,2].argmin()]); x.vertex_groups['Corpo'].add([i],.98,'REPLACE'); x.vertex_groups.new(name='Raiz').add([i],.02,'REPLACE')
        m=x.modifiers.new('Rig','ARMATURE'); m.object=rg; x.parent=rg
        if mat: me.materials.append(mat)
        obs.append(x); print(nm,idade,'tris',len(TT),'verts',len(CO),CO.min(0).round(2),CO.max(0).round(2))
    for o in list(bpy.data.objects):
        if o.name[:2] in('B_','A_'): bpy.data.objects.remove(o)
    return rg,obs
if __name__=='__main__':
    a=sys.argv[sys.argv.index('--')+1:]; idade=a[0]; pr='filhote' if idade=='Filhote' else 'bronze'; c=lambda x:x if os.path.exists(x) else 'review/q/teste.png'
    monta(idade,material('M_'+idade,c('tex/T_%s_cor.png'%pr),c('tex/T_%s_normal.png'%('filhote' if idade=='Filhote' else 'adulto')),c('tex/T_%s_rug.png'%pr))); bpy.ops.outliner.orphans_purge(do_recursive=True); bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(a[1]),compress=True); print('PRONTO')
