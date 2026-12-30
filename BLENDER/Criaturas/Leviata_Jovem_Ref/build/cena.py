import bpy, math, os
from mathutils import Vector as V
# (azimute 0=frente, 90=lado E ; elevacao ; alvo ; largura em studs)
VIS={'ref':(62,10,(0,0,6),66),'tq':(35,25,(0,0,6),58),'frente':(0,4,(0,0,6),40),'lado':(90,0,(0,0,6),66),'dir':(-90,0,(0,0,6),66),'cima':(90,89.9,(0,0,0),66),'baixo':(90,-89.9,(0,0,0),66),'tras':(145,30,(0,0,5),58),'costas':(180,10,(0,0,6),40),'cabeca':(60,8,(0,-23,6.5),21),'cabf':(12,8,(0,-23,6.5),17),'cabl':(90,0,(0,-22,6.5),22),'boca':(35,-6,(0,-24,6),13),'olho':(75,6,(3,-20,8),6),'nadf':(70,40,(10,-9,3),24),'nadt':(100,40,(8,14,3),20),'cauda':(125,30,(0,24,6),26),'sela':(60,35,(0,-8,11),14),'garg':(35,-30,(0,-18,3),26)}
def luz(sc,eng='BLENDER_WORKBENCH',cor=(.60,.62,.66)):
    sc.render.engine=eng; sc.view_settings.view_transform='Standard'; sc.render.resolution_x,sc.render.resolution_y=1000,560
    if eng=='BLENDER_WORKBENCH':
        s=sc.display.shading; s.light='STUDIO'; s.color_type='SINGLE'; s.single_color=cor; s.show_cavity=True; s.cavity_type='BOTH'; s.show_specular_highlight=False; s.background_type='VIEWPORT'; s.background_color=(.72,.72,.72); s.show_shadows=False
    else:
        w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; b=w.node_tree.nodes['Background']; b.inputs[0].default_value=(.80,.82,.85,1); b.inputs[1].default_value=.75
        for r,e in (((.75,.15,.6),3.0),((1.0,-.3,-2.2),1.0)): l=bpy.data.objects.new('S',bpy.data.lights.new('S','SUN')); l.data.energy=e; l.data.angle=.1; l.rotation_euler=r; sc.collection.objects.link(l)
def camera(sc,az,el,al,es):
    c=bpy.data.objects.get('CamV')
    if not c: c=bpy.data.objects.new('CamV',bpy.data.cameras.new('CamV')); sc.collection.objects.link(c)
    sc.camera=c; c.data.type='ORTHO'; c.data.clip_end=800; a=math.radians(az); e=math.radians(el); d=V((math.sin(a)*math.cos(e),-math.cos(a)*math.cos(e),math.sin(e))); c.location=V(al)+d*200; q=(-d).to_track_quat('-Z','Y'); c.rotation_euler=q.to_euler(); c.data.ortho_scale=es
def vista(sc,v,arq): camera(sc,*VIS[v]); sc.render.filepath=os.path.abspath(arq); bpy.ops.render.render(write_still=True)
