"""Tatu fechado de verdade: a mesma malha do tatu, com o casco dobrado em volta de uma esfera. blender -b rig/tatu.blend -P build/bola.py -> rig/tatu_bola.blend
O casco (peito ate a anca) da quase a volta toda; a cabeca e a cauda fecham o vao, que fica virado para o chao; barriga e patas ficam dentro."""
import bpy, os, math, numpy as np
from mathutils import Vector as V
R=os.path.abspath(os.path.join(os.path.dirname(__file__),'..')); C=bpy.data.objects['Corpo']; me=C.data; n=len(me.vertices); co=np.empty(n*3); me.vertices.foreach_get('co',co); co=co.reshape(-1,3)
nm=[g.name for g in C.vertex_groups]; dom=np.array([nm[max(v.groups,key=lambda g:g.weight).group] for v in me.vertices]); cau=np.array([d.startswith('Cauda') for d in dom]); cab=np.array([d.startswith(('Cabeca','Orelha','Mandibula')) for d in dom]); per=np.array([d.startswith(('Braco','Ante','Mao','Dedos','Coxa','Canela','Pe')) and not d.startswith(('Peito','Pelve','Pescoco')) for d in dom])
x,y,z=co.T; RAIO=.74; su=lambda t:np.clip(t,0,1)**2*(3-2*np.clip(t,0,1))
# perfil do dorso
yb=np.linspace(y.min(),y.max(),90); topo=np.array([z[(abs(y-b)<.06)].max() if (abs(y-b)<.06).any() else np.nan for b in yb]); topo=np.interp(yb,yb[~np.isnan(topo)],topo[~np.isnan(topo)]); topo=np.convolve(np.pad(topo,4,'edge'),np.ones(9)/9,'valid')
Y0,Y1=-.80,1.02; print('dorso',[(round(b,2),round(t,2)) for b,t in zip(yb[::6],topo[::6])])
s=np.concatenate([[0],np.cumsum(np.hypot(np.diff(yb),np.diff(topo)))]); S=lambda v:np.interp(v,yb,s); sa,sb=S(Y0),S(Y1); G=136                      # casco: -136 a +136 graus
sv=S(y); th=np.where(y<Y0,-G-(sa-sv)/max(1e-6,sa-s[0])*50,np.where(y>Y1,G+(sv-sb)/(s[-1]-sb)*74,-G+(sv-sa)/(sb-sa)*2*G)); th=np.radians(th)
# secao do casco: angulo em volta do centro da secao
zb=.62; H=np.interp(y,yb,topo); lar=np.array([np.percentile(abs(x[(abs(y-b)<.08)&~per]),98) if ((abs(y-b)<.08)&~per).any() else .1 for b in yb]); lar=np.convolve(np.pad(lar,3,'edge'),np.ones(7)/7,'valid'); W=np.maximum(np.interp(y,yb,lar),.05)
u=x/W; w=(z-zb)/np.maximum(H-zb,.1); a=np.degrees(np.arctan2(u,w)); rho=np.hypot(u,w)
FM=74; dentro=(abs(a)>100)|per; phi=np.where(abs(a)<=100,a/100*FM,np.sign(a)*FM*(1-(abs(a)-100)/80)); rel=np.clip((rho-1)*.5,-.10,.07); r=RAIO*(1+rel)
r=np.where(dentro,RAIO*.70*np.clip(rho,.3,1),r); phi=np.where(per,np.clip(phi,-45,45),phi)
# cabeca e cauda: largura propria, deitadas sobre a esfera
def tubo(m,larg,zc,esp,base):
    ph=np.degrees(np.clip(x[m]*larg/RAIO,-1.2,1.2)); rr=RAIO*base+np.clip((z[m]-zc[m])*esp,-.16,.10); return ph,rr
zc=np.interp(y,yb,[np.median(z[(abs(y-b)<.07)&(cau|cab)]) if ((abs(y-b)<.07)&(cau|cab)).any() else .8 for b in yb])
k=su((Y0+.10-y)/.22); m=cab|(y<Y0-.02); ph,rr=tubo(m,1.9,zc,.5,.95); phi[m]=phi[m]*(1-k[m])+ph*k[m]; r[m]=r[m]*(1-k[m])+rr*k[m]
k=su((y-Y1+.10)/.25); m=cau|(y>Y1-.1); ph,rr=tubo(m,1.5,zc,.6,.97); ph=ph+su((np.degrees(th[m])-160)/40)*20; phi[m]=phi[m]*(1-k[m])+ph*k[m]; r[m]=r[m]*(1-k[m])+rr*k[m]
f=np.radians(phi); P=np.stack([r*np.sin(f),r*np.cos(f)*np.sin(th),r*np.cos(f)*np.cos(th)],1)
g=math.radians(-14); P=P@np.array([[1,0,0],[0,math.cos(g),math.sin(g)],[0,-math.sin(g),math.cos(g)]])                                             # leve giro: a cabeca aparece um pouco na frente
P[:,2]-=(z0:=P[:,2].min()); P[:,1]+=.17; n0=n
me.vertices.foreach_set('co',P.ravel()); me.update(); 
for p in me.polygons: p.use_smooth=True
try: C.data.free_normals_split()
except Exception: pass
if me.has_custom_normals:
    bpy.context.view_layer.objects.active=C; C.select_set(True); bpy.ops.mesh.customdata_custom_splitnormals_clear()
# miolo: fecha os lados com a pele escamosa das patas recolhidas (pedaco da mesma textura)
import bmesh
bm=bmesh.new(); bm.from_mesh(me); uv=bm.loops.layers.uv.active; ant=len(bm.verts); g_=bmesh.ops.create_uvsphere(bm,u_segments=28,v_segments=14,radius=1); novos=set(g_['verts'])
for v in g_['verts']: c=v.co.copy(); rr=RAIO*(.93-.10*abs(c.z)**6); v.co=V((c.z*rr,c.x*rr+.17,c.y*rr-z0))
for f_ in bm.faces:
    if all(v in novos for v in f_.verts):
        f_.smooth=True
        for l in f_.loops: a_,b_=(l.vert.co.y-.17)/RAIO,(l.vert.co.z+z0)/RAIO; l[uv].uv=((45+155*(.5+.5*a_))/1024,1-(648+84*(.5+.5*b_))/1024)
bmesh.ops.recalc_face_normals(bm,faces=[f_ for f_ in bm.faces if all(v in novos for v in f_.verts)]); bm.to_mesh(me); bm.free(); n=len(me.vertices)
A=bpy.data.objects['Rig']; [C.modifiers.remove(q) for q in list(C.modifiers)]; C.parent=None; bpy.data.objects.remove(A); C.vertex_groups.clear()
ad=bpy.data.armatures.new('Rig'); A=bpy.data.objects.new('Rig',ad); bpy.context.scene.collection.objects.link(A); bpy.context.view_layer.objects.active=A; bpy.ops.object.mode_set(mode='EDIT')
b=ad.edit_bones.new('Raiz'); b.head=(0,0,0); b.tail=(0,-.4,0); q=ad.edit_bones.new('Corpo'); q.head=(0,0,.7); q.tail=(0,-.4,.7); q.parent=b; bpy.ops.object.mode_set(mode='OBJECT')
C.vertex_groups.new(name='Corpo').add(list(range(n)),1,'REPLACE'); mo=C.modifiers.new('Rig','ARMATURE'); mo.object=A; C.parent=A
print('BOLA',np.round(P.min(0),2),np.round(P.max(0),2)); bpy.ops.wm.save_as_mainfile(filepath=f'{R}/rig/tatu_bola.blend',compress=True)
sc=bpy.context.scene; sc.render.engine='BLENDER_EEVEE'; sc.view_settings.view_transform='Standard'; w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.62,.66,.72,1); w.node_tree.nodes['Background'].inputs[1].default_value=.8
l=bpy.data.objects.new('S',bpy.data.lights.new('S','SUN')); l.data.energy=3; l.rotation_euler=(.6,.35,.4); sc.collection.objects.link(l); cam=bpy.data.objects.new('Cam',bpy.data.cameras.new('Cam')); sc.collection.objects.link(cam); sc.camera=cam; cam.data.type='ORTHO'; cam.data.ortho_scale=1.9; sc.render.resolution_x=sc.render.resolution_y=420
for i,d in enumerate(((1,0,.05),(0,-1,.1),(.75,-1,.55),(-.8,.9,.5),(.6,-.7,-.9))):
    d=V(d).normalized(); cam.location=V((0,.17,.74))+d*8; cam.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler(); sc.render.filepath=f'{R}/review/q/bola{i}.png'; bpy.ops.render.render(write_still=True)
