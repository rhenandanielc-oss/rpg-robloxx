"""Video dos 24 animais se mexendo, com os mesmos clipes que vao para o jogo.
blender -b -t 4 -P build/video_fauna.py -- nome [nome ...]  -> review/video/<nome>/f0000.jpg (30 quadros por segundo)"""
import bpy, sys, os, json, math, random, time
from mathutils import Vector as V, Matrix as M
R=os.path.abspath(os.path.join(os.path.dirname(__file__),'..')); FPS=30
BI={'pantano':((.045,.05,.022),(.10,.075,.04),(.42,.50,.44),(.09,.15,.04)),'montanhas':((.11,.12,.10),(.06,.10,.035),(.62,.72,.82),(.13,.19,.07)),'floresta':((.05,.10,.03),(.10,.075,.04),(.55,.68,.62),(.07,.17,.04)),'planicies':((.30,.24,.09),(.20,.19,.07),(.80,.74,.58),(.42,.33,.12)),
 'tundra':((.40,.48,.60),(.27,.34,.46),(.56,.66,.78),(.60,.66,.66)),'deserto':((.55,.40,.23),(.44,.30,.17),(.86,.74,.58),(.36,.30,.14)),'costas':((.62,.54,.38),(.48,.42,.30),(.62,.78,.88),(.28,.36,.12)),'corrompidas':((.055,.045,.06),(.10,.05,.06),(.20,.15,.21),(.10,.07,.09))}
Q={'garca':('pantano',[('garca','Andar',1.6),('garca','Comer',1.5),('garca_voo','Voar',1.8)]),'javali_brejo':('pantano',[('javali_brejo','Andar',1.6),('javali_brejo','Correr',1.4),('javali_brejo','Ataque',1)]),'besouro_luminoso':('pantano',[('besouro_luminoso','Andar',2),('besouro_luminoso','Esconder',1.6)]),
 'ibex':('montanhas',[('ibex','Andar',1.6),('ibex','Correr',1.4),('ibex','Ataque',1)]),'aguia':('montanhas',[('aguia','Alerta',1.5),('aguia_voo','Voar',1.8),('aguia_voo','Ataque',1)]),'besouro_rochoso':('montanhas',[('besouro_rochoso','Andar',2),('besouro_rochoso','Ataque',.9)]),
 'cervo':('floresta',[('cervo','Andar',1.6),('cervo','Comer',1.4),('cervo','Correr',1.5)]),'javali':('floresta',[('javali','Andar',1.6),('javali','Comer',1.4),('javali','Correr',1.4)]),'coruja':('floresta',[('coruja','Alerta',1.7),('coruja_voo','Voar',2)]),
 'antilope':('planicies',[('antilope','Andar',1.6),('antilope','Correr',1.8)]),'avestruz':('planicies',[('avestruz','Andar',1.6),('avestruz','Correr',1.5),('avestruz','Ataque',1)]),'tatu':('planicies',[('tatu','Andar',1.7),('tatu','Enrolar',1.1),('tatu','Enrolado',.5)]),
 'lebre':('tundra',[('lebre','Alerta',1.5),('lebre','Correr',1.7)]),'cabra_neves':('tundra',[('cabra_neves','Andar',1.6),('cabra_neves','Ataque',1),('cabra_neves','Correr',1.2)]),'mariposa':('tundra',[('mariposa','Parado',1.6),('mariposa','Voar',2)]),
 'raposa':('deserto',[('raposa','Andar',1.6),('raposa','Correr',1.6)]),'abutre':('deserto',[('abutre','Andar',1.5),('abutre_voo','Voar',1),('abutre_voo','Planar',1.2)]),'escaravelho':('deserto',[('escaravelho','Andar',1.8),('escaravelho','Esconder',1.5)]),
 'gaivota':('costas',[('gaivota','Andar',1.6),('gaivota_voo','Voar',2)]),'caranguejo':('costas',[('caranguejo','Andar',1.8),('caranguejo','Ataque',1)]),'lagarto':('costas',[('lagarto','Andar',1.8),('lagarto','Correr',1.5)]),
 'corvo':('corrompidas',[('corvo','Comer',1.6),('corvo_voo','Voar',2)]),'rato_espinhoso':('corrompidas',[('rato_espinhoso','Andar',1.5),('rato_espinhoso','Ericar',1.8)]),'besouro_cinzas':('corrompidas',[('besouro_cinzas','Andar',1.8),('besouro_cinzas','Esconder',1.5)])}
def chao(sc,bio,k):
    a,b,ceu,cap=BI[bio]; random.seed(5); vs,fs,mi=[(-90*k,-90*k,0),(90*k,-90*k,0),(90*k,90*k,0),(-90*k,90*k,0)],[(0,1,2,3)],[0]
    for _ in range(5200 if bio not in('deserto','costas','tundra') else 420):
        x,y=random.uniform(-17,17)*k,random.uniform(-46,16)*k
        if abs(x)<.9*k and random.random()<.8: continue
        for _ in range(4):
            g=random.uniform(0,6.28); h=random.uniform(.14,.40)*k; w=.018*k; dx,dy=math.cos(g)*w,math.sin(g)*w; i=len(vs); vs+=[(x-dy,y+dx,0),(x+dy,y-dx,0),(x+dx*6*random.random()+random.uniform(-.05,.05)*k,y+dy*6,h)]; fs.append((i,i+1,i+2)); mi.append(1)
    m=bpy.data.meshes.new('Chao'); m.from_pydata(vs,[],fs); m.polygons.foreach_set('material_index',mi); o=bpy.data.objects.new('Chao',m); sc.collection.objects.link(o)
    for cor,cor2 in ((a,b),(cap,tuple(x*.6 for x in cap))):
        mt=bpy.data.materials.new('Chao'); mt.use_nodes=True; n,l=mt.node_tree.nodes,mt.node_tree.links; p=n['Principled BSDF']; p.inputs['Roughness'].default_value=.95; o_=n['Material Output']
        tc=n.new('ShaderNodeTexCoord'); nz=n.new('ShaderNodeTexNoise'); nz.inputs['Scale'].default_value=1.4/k; nz.inputs['Detail'].default_value=8; mx=n.new('ShaderNodeMix'); mx.data_type='RGBA'; mx.inputs[6].default_value=(*cor,1); mx.inputs[7].default_value=(*cor2,1); rp=n.new('ShaderNodeMapRange'); rp.inputs[1].default_value=.40; rp.inputs[2].default_value=.62
        l.new(tc.outputs['Object'],nz.inputs['Vector']); l.new(nz.outputs[0],rp.inputs[0]); l.new(rp.outputs[0],mx.inputs[0]); l.new(mx.outputs[2],p.inputs['Base Color']); bp=n.new('ShaderNodeBump'); bp.inputs['Strength'].default_value=.9; bp.inputs['Distance'].default_value=.12*k; l.new(nz.outputs[0],bp.inputs['Height']); l.new(bp.outputs[0],p.inputs['Normal'])
        cd=n.new('ShaderNodeCameraData'); mr=n.new('ShaderNodeMapRange'); mr.inputs[1].default_value=17*k; mr.inputs[2].default_value=62*k; em=n.new('ShaderNodeEmission'); em.inputs[0].default_value=(*ceu,1); ms=n.new('ShaderNodeMixShader'); l.new(cd.outputs['View Distance'],mr.inputs[0]); l.new(mr.outputs[0],ms.inputs[0]); l.new(p.outputs[0],ms.inputs[1]); l.new(em.outputs[0],ms.inputs[2]); l.new(ms.outputs[0],o_.inputs['Surface']); m.materials.append(mt)
    return o,ceu
for nome in sys.argv[sys.argv.index('--')+1:]:
    bio,seq=Q[nome]; D=f'{R}/review/video/{nome}'; os.makedirs(D,exist_ok=True); [os.remove(D+'/'+x) for x in os.listdir(D)]; fr=0; t0=time.time(); az=[-34,-52,-22][list(Q).index(nome)%3]; feito=None; dur=sum(x[2] for x in seq); tt=0
    for arq,cl,seg in seq:
        if arq!=feito:
            bpy.ops.wm.open_mainfile(filepath=f'{R}/rig/{arq}.blend'); feito=arq; sc=bpy.context.scene; A=bpy.data.objects['Rig']; C=bpy.data.objects['Corpo']
            for o in sc.objects: o.hide_render=o.type!='MESH' or o.name!='Corpo'
            bb=[V(b) for b in C.bound_box]; mn=V([min(b[i] for b in bb) for i in range(3)]); mx=V([max(b[i] for b in bb) for i in range(3)]); T=max(mx-mn); voa=arq.endswith('_voo') or arq=='mariposa' and cl!='Parado'; k=T/5; G,ceu=chao(sc,bio,k)
            sc.render.engine='BLENDER_EEVEE'; sc.eevee.taa_render_samples=10; sc.view_settings.view_transform='Standard'; sc.render.resolution_x,sc.render.resolution_y,sc.render.resolution_percentage=960,540,100; sc.render.image_settings.file_format='JPEG'; sc.render.image_settings.quality=92; sc.render.film_transparent=False
            w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; bg=w.node_tree.nodes['Background']; bg.inputs[0].default_value=(*ceu,1); bg.inputs[1].default_value=1
            for (e,r,c) in ((3.6 if bio!='tundra' else 2.2,(.72,.30,.5),(1,.95,.86)),(.7,(1.0,-.5,-2.2),(.8,.88,1))):
                l=bpy.data.objects.new('S',bpy.data.lights.new('S','SUN')); l.data.energy=e; l.data.angle=.03; l.data.color=c; l.rotation_euler=r; sc.collection.objects.link(l)
            cam=bpy.data.objects.new('Cam',bpy.data.cameras.new('Cam')); sc.collection.objects.link(cam); sc.camera=cam; cam.data.lens=60; cam.data.clip_end=500*k; an=0.
        if arq=='mariposa': voa=cl!='Parado'
        d=json.load(open(f'{R}/clipes/{arq}_{cl}.json')); N=d['quadros']; vel=d.get('velocidade') or 0
        if voa: vel=T*1.6
        for j in range(round(seg*FPS)):
            i=j%N if d['loop'] else min(N-1,j)
            for p in A.pose.bones:
                v=d['ossos'].get(p.name); p.rotation_mode='QUATERNION'
                if v and len(v)>=7: x=v[i*7:i*7+7] if len(v)>=(i+1)*7 else v[-7:]; p.rotation_quaternion=(x[3],x[0],x[1],x[2]); p.location=x[4:7]
                else: p.matrix_basis=M()
            an+=vel/FPS; G.location=(-an if nome=='caranguejo' else 0,0 if nome=='caranguejo' else an,-T*.42 if voa else 0)
            g=math.radians(az+9*(tt/dur-.5)); alvo=V((0,(mn.y+mx.y)/2,mn.z+(mx.z-mn.z)*.5)); dr=V((math.sin(-g),-math.cos(g),.30 if not voa else .22)).normalized(); cam.location=alvo+dr*max(T*2.75,(mx.z-mn.z)*3.95); cam.rotation_euler=(-dr).to_track_quat('-Z','Y').to_euler()
            sc.render.filepath=f'{D}/f{fr:04d}.jpg'; bpy.ops.render.render(write_still=True); fr+=1; tt+=1/FPS
    open(D+'/pronto.txt','w').write(str(fr)); print('PRONTO',nome,fr,'quadros',round(time.time()-t0),'s',flush=True)
