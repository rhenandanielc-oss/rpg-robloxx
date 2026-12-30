"""Folhas do segundo lote de mar (serve para a Serpente e o Leviata). blender -b <adulto.blend> -P ver_mar2.py -- <serpente|leviata> clipe:vista:t1/t2/..[:op,op=valor] ...
A raiz anda na velocidade do clipe e a camera fica parada no mundo (op segue = camera presa na raiz). Painel de agua na frente = tudo que esta abaixo da linha fica azul. Boias a cada 10 studs.
op: cav (cavaleiro), alvo (espiral), segue, larg=, cy=, cz=, w=, h=, sub (tudo debaixo da agua), rz (sobe a raiz como manda o extra.raiz_z)"""
import bpy, sys, os, json, math; sys.path.insert(0,os.path.abspath('build')); from cena import luz; from mathutils import Matrix as M, Quaternion as Q, Vector as V
a=sys.argv[sys.argv.index('--')+1:]; quem=a.pop(0); S=quem=='serpente'; AG=2.4 if S else 5.2; sc=bpy.context.scene; luz(sc,'BLENDER_EEVEE'); sc.eevee.taa_render_samples=6; bpy.data.worlds['w'].node_tree.nodes['Background'].inputs[1].default_value=.62; [setattr(o.data,'energy',o.data.energy*(.72 if S else .9)) for o in bpy.data.objects if o.type=='LIGHT']
rg=bpy.data.objects['Serpente_Rig' if S else 'Leviata_Rig']; rg.hide_render=True
def mat(n,c,al=1.,r=.8,em=0.):
    m=bpy.data.materials.new(n); m.use_nodes=True; b=m.node_tree.nodes['Principled BSDF']; b.inputs['Base Color'].default_value=(*c,1); b.inputs['Alpha'].default_value=al; b.inputs['Roughness'].default_value=r
    if em: b.inputs['Emission Color'].default_value=(*c,1); b.inputs['Emission Strength'].default_value=em
    m.surface_render_method='BLENDED' if al<1 else 'DITHERED'; return m
SN='Serpente_Sela' if S else 'Leviata_Sela'
if SN not in bpy.data.objects:
    with bpy.data.libraries.load(os.path.abspath('sela/%s.blend'%SN)) as (x,y): y.objects=[SN]
    s=bpy.data.objects[SN]; sc.collection.objects.link(s); s.parent=rg; m=s.modifiers.new('R','ARMATURE'); m.object=rg
s=bpy.data.objects[SN]; mc=mat('cav',(.62,.10,.05)); cav=[]
if S:
    mp=mat('pele',(.55,.38,.28))
    def cx(c,t,rx=0,m=mc):
        bpy.ops.mesh.primitive_cube_add(size=1,location=c,rotation=(math.radians(rx),0,0)); o=bpy.context.object; o.scale=t; o.data.materials.append(m); cav.append(o)
    y=.42; z=3.77; cx((0,y,z+1.02),(1.9,.95,2.0)); cx((0,y,z+2.65),(1.05,1.05,1.15),0,mp)
    for l in(1,-1): cx((l*1.12,y-.75,z+1.25),(.55,2.0,.55),25,mp); cx((l*1.35,y-.55,z+.05),(.85,1.7,.85),20); cx((l*1.95,y-1.0,z-.80),(.62,.75,1.7))
    for o in cav: mw=M.Translation(o.location)@o.rotation_euler.to_matrix().to_4x4()@M.Diagonal((*o.scale,1)); o.parent=rg; o.parent_type='BONE'; o.parent_bone='Corpo'; bpy.context.view_layer.update(); o.matrix_world=mw
else: import cavaleiro; cav=cavaleiro.poe(rg,mc)
def caixa(n,c,t,m): bpy.ops.mesh.primitive_cube_add(size=1,location=c); o=bpy.context.object; o.name=n; o.scale=t; o.data.materials.append(m); return o
XP=30 if S else 45; ma=mat('agua',(.03,.24,.36),.50,.3); ma2=mat('fundo',(.10,.36,.47),1.,1.,.35); painel=caixa('painel',(XP,0,AG-60),(.1,900,120),ma); atras=caixa('atras',(-XP*1.5,0,AG-60),(.1,900,120),ma2); topo=caixa('topo',(0,0,AG),(900,900,.02),ma)
ceu=mat('boia',(.95,.95,.92),1.,.6,.5); boias=[caixa('b%d'%i,(-XP+3,-10*i,AG),(1.,.35,1.6 if i%5 else 3.2),ceu) for i in range(-8,16)]
bpy.ops.mesh.primitive_cylinder_add(radius=1.0,depth=5.0,location=(0,-11,3.2)); alv=bpy.context.object; alv.data.materials.append(mat('alvo',(.75,.18,.08)))
cam=bpy.data.objects.new('C',bpy.data.cameras.new('C')); sc.collection.objects.link(cam); sc.camera=cam; cam.data.type='ORTHO'; cam.data.clip_end=900; AZ=dict(lado=(90,1.2),ladoD=(-90,1.2),q34=(48,16),fr=(6,10),t34=(136,20),top=(90,80),alto=(64,34),lado2=(76,9)); os.makedirs('review/q/m2',exist_ok=True)
for e in a:
    p=e.split(':'); d=json.load(open('anim/json_mar2/%s.json'%p[0])); q=d['quadros']; op=dict((x.split('=')+['1'])[:2] for x in p[3].split(',')) if len(p)>3 else {}; g=lambda k,v:float(op.get(k,v)); sc.render.resolution_x,sc.render.resolution_y=int(g('w',560)),int(g('h',220)); lat=p[1].startswith('lado') and p[1]!='lado2'
    for o in cav: o.hide_render='cav' not in op
    s.hide_render='cav' not in op; alv.hide_render='alvo' not in op; painel.hide_render=not lat; topo.hide_render=lat or 'sub' in op; rz=d.get('extra',{}).get('raiz_z') if 'rz' in op else None
    painel.location.x=XP*(1 if p[1]!='ladoD' else -1); atras.hide_render=False; atras.location.x=-XP*1.5*(1 if p[1]!='ladoD' else -1); atras.location.z=(AG-60) if 'sub' not in op else 0; painel.hide_render=painel.hide_render or 'sub' in op
    if not lat: atras.hide_render='sub' not in op
    for b in boias: b.hide_render='sub' in op
    for i,t in enumerate(p[2].split('/')):
        t=float(t); f=int(round(t*30)); f=f%q if d['loop'] else min(q-1,f); r=d['velocidade']*t; h=0.
        for b,v in d['ossos'].items(): w=v[f*7:f*7+7]; pb=rg.pose.bones[b]; pb.matrix_basis=M.Translation(w[4:])@Q((w[3],w[0],w[1],w[2])).to_matrix().to_4x4()
        if rz:
            for (t0,z0),(t1,z1) in zip(rz,rz[1:]):
                if t>=t0: h=z0+(z1-z0)*min(1,(t-t0)/(t1-t0))
        rg.location=(0,-r,h); al=V((0,g('cy',0)-(r if 'segue' in op else 0),g('cz',4))); az,el=[math.radians(x) for x in AZ[p[1]]]; D=V((math.sin(az)*math.cos(el),-math.cos(az)*math.cos(el),math.sin(el))); cam.location=al+D*200; cam.rotation_euler=(-D).to_track_quat('-Z','Y').to_euler(); cam.data.ortho_scale=g('larg',60); bpy.context.view_layer.update(); sc.render.filepath=os.path.abspath('review/q/m2/%s_%s_%d.png'%(p[0],p[1],i)); bpy.ops.render.render(write_still=True)
print('PRONTO')
