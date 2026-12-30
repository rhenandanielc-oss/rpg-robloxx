import bpy, math, os
from mathutils import Vector as V
VIS={'alto':(38,30,(0,0,3.2),23),'frente':(0,4,(0,0,4.6),19),'lado':(90,0,(0,0,4.6),23.2),'dir':(-90,0,(0,0,4.6),23.2),'cima':(90,89.9,(0,0,0),23.2),'baixo':(90,-89.9,(0,0,0),23.2),'tras':(145,30,(0,1,3.4),22),'costas':(180,10,(0,0,4.6),19),'tq':(40,10,(0,0,4.0),21),
 'cabeca':(40,10,(0,-8.6,4.2),6),'cabl':(90,0,(0,-8.6,4.2),6),'cabf':(0,0,(0,-9,4.2),6),'mao':(40,25,(3,-5,1),5),'cauda':(110,20,(0,7,4),11),'dorso':(60,50,(0,-1,6),12)}
def luz(sc,eng='BLENDER_WORKBENCH',cor=(.62,.57,.52),tex=False):
    sc.render.engine=eng; sc.view_settings.view_transform='Standard'; sc.render.resolution_x,sc.render.resolution_y=1160,580
    if eng=='BLENDER_WORKBENCH':
        s=sc.display.shading; s.light='STUDIO'; s.color_type='TEXTURE' if tex else 'SINGLE'; s.single_color=cor; s.show_cavity=True; s.cavity_type='BOTH'; s.show_specular_highlight=False; s.background_type='VIEWPORT'; s.background_color=(.72,.72,.72); s.show_shadows=False
    else:
        w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; b=w.node_tree.nodes['Background']; b.inputs[0].default_value=(.80,.82,.85,1); b.inputs[1].default_value=.75
        for r,e in (((.75,.15,.6),3.0),((1.0,-.3,-2.2),1.0)): l=bpy.data.objects.new('S',bpy.data.lights.new('S','SUN')); l.data.energy=e; l.data.angle=.1; l.rotation_euler=r; sc.collection.objects.link(l)
def camera(sc,az,el,al,es):
    c=bpy.data.objects.get('CamV')
    if not c: c=bpy.data.objects.new('CamV',bpy.data.cameras.new('CamV')); sc.collection.objects.link(c)
    sc.camera=c; c.data.type='ORTHO'; c.data.clip_end=500; a=math.radians(az); e=math.radians(el); d=V((math.sin(a)*math.cos(e),-math.cos(a)*math.cos(e),math.sin(e))); c.location=V(al)+d*90; c.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler(); c.data.ortho_scale=es
def vista(sc,v,arq,res=None):
    camera(sc,*VIS[v]); sc.render.filepath=os.path.abspath(arq)
    if res: sc.render.resolution_x,sc.render.resolution_y=res
    bpy.ops.render.render(write_still=True)
