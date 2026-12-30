import bpy, math, os
from mathutils import Vector as V
VIS={'alto':(22,38,(0,-1.5,5),25),'frente':(0,5,(0,0,6.5),25),'lado':(90,4,(0,-1.8,6.5),27),'dir':(-90,4,(0,-1.8,6.5),27),'cima':(0,89.9,(0,-1.8,0),29),'baixo':(0,-89,(0,-1.8,0),29),'tras':(150,28,(0,0,5),26),'costas':(180,15,(0,0,6),25),'tq':(38,16,(0,-2,5.5),25),'cabeca':(20,14,(0,-5,3.6),9),'garra':(25,40,(4.5,-10,3),11),'pe':(60,15,(6,0,3),12),'dorso':(25,50,(0,1,5),14),'cauda':(120,15,(0,7,8),13)}
def luz(sc,eng='BLENDER_WORKBENCH',cor=(.62,.57,.52)):
    sc.render.engine=eng; sc.view_settings.view_transform='Standard'; sc.render.resolution_x,sc.render.resolution_y=900,650
    if eng=='BLENDER_WORKBENCH':
        s=sc.display.shading; s.light='STUDIO'; s.color_type='SINGLE'; s.single_color=cor; s.show_cavity=True; s.cavity_type='BOTH'; s.show_specular_highlight=False; s.background_type='VIEWPORT'; s.background_color=(.72,.72,.72); s.show_shadows=False
    else:
        w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; b=w.node_tree.nodes['Background']; b.inputs[0].default_value=(.80,.82,.85,1); b.inputs[1].default_value=.75
        for r,e in (((.75,.15,.6),3.0),((1.0,-.3,-2.2),1.0)): l=bpy.data.objects.new('S',bpy.data.lights.new('S','SUN')); l.data.energy=e; l.data.angle=.1; l.rotation_euler=r; sc.collection.objects.link(l)
def camera(sc,az,el,al,es):
    c=bpy.data.objects.get('CamV')
    if not c: c=bpy.data.objects.new('CamV',bpy.data.cameras.new('CamV')); sc.collection.objects.link(c)
    sc.camera=c; c.data.type='ORTHO'; c.data.clip_end=500; a=math.radians(az); e=math.radians(el); d=V((math.sin(a)*math.cos(e),-math.cos(a)*math.cos(e),math.sin(e))); c.location=V(al)+d*90; c.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler(); c.data.ortho_scale=es
def vista(sc,v,arq): camera(sc,*VIS[v]); sc.render.filepath=os.path.abspath(arq); bpy.ops.render.render(write_still=True)
VIS.update({'sela1':(35,35,(0,-.8,5.2),9),'sela2':(145,30,(0,-.3,5.2),9),'sela3':(90,8,(0,-.8,4.6),10),'sela4':(0,20,(0,-.8,4.6),9),'sela5':(60,-30,(0,.3,3),9)}); VIS.update({'capa':(35,20,(0,-1.5,6.2),27)}); VIS.update({'olho':(18,8,(1.2,-4.6,3.5),2.6)}); VIS.update({'punho':(60,45,(5.5,-7,4),6),'punho2':(-20,30,(5.0,-7,4),6),'punhob':(40,-50,(5.2,-7,4),6),'soq':(75,20,(3.5,1,3),9),'soqb':(60,-35,(3,1,2),10),'costura':(60,55,(1,.5,5),7),'raboB':(140,20,(0,6,4),7),'face':(0,6,(0,-5,3.4),6.5)})
