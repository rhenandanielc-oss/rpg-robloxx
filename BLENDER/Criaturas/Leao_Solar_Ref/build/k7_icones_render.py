"""Fotos do proprio leao, com luz de fogo, para os icones dos poderes. blender -b Leao_Solar_Ref_J_clipes_jogo.blend -t 2 -P build/k7_icones_render.py -- [mordida salto rugido garra] -> export/clipes/ico_*.png (fundo transparente)"""
import bpy,sys,os,math
from mathutils import Vector as V
so=sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else []
sc=bpy.context.scene; arm=next(o for o in bpy.data.objects if o.type=="ARMATURE"); arm.hide_render=True
for o in list(bpy.data.objects):
    if o.type in("LIGHT","CAMERA"): bpy.data.objects.remove(o)
    elif o.type=="MESH" and o.name!="Leao_Solar_E4b": o.hide_render=True
w=bpy.data.worlds.new("I"); sc.world=w; w.use_nodes=True; w.node_tree.nodes["Background"].inputs[0].default_value=(.10,.055,.03,1); w.node_tree.nodes["Background"].inputs[1].default_value=.55
sc.render.engine="BLENDER_EEVEE"; sc.eevee.taa_render_samples=48; sc.view_settings.view_transform="Standard"; sc.render.film_transparent=True; sc.render.image_settings.file_format="PNG"; sc.render.image_settings.color_mode="RGBA"; sc.render.resolution_x=sc.render.resolution_y=768
cam=bpy.data.objects.new("C",bpy.data.cameras.new("C")); sc.collection.objects.link(cam); sc.camera=cam; cam.data.lens=70; cam.data.clip_end=900
L=[bpy.data.objects.new("L%d"%i,bpy.data.lights.new("L%d"%i,"SUN")) for i in range(3)]
for l in L: sc.collection.objects.link(l); l.data.angle=.12
def luz(i,d,e,c): L[i].rotation_euler=V(d).to_track_quat("-Z","Y").to_euler(); L[i].data.energy=e; L[i].data.color=c
OURO=(1,.62,.22); BR=(1,.86,.66)
def foto(nome,acao,q,al,az,el,dist,luzes,roda=0):
    if so and nome not in so: return
    act=bpy.data.actions[acao]; arm.animation_data_create(); arm.animation_data.action=act
    try: arm.animation_data.action_slot=act.slots[0]
    except Exception: pass
    sc.frame_set(q); al=V(al) if not callable(al) else al(); az,el=math.radians(az),math.radians(el); d=V((-math.sin(az)*math.cos(el),-math.cos(az)*math.cos(el),math.sin(el))); cam.location=al+d*dist; cam.rotation_euler=(al-cam.location).to_track_quat("-Z","Y").to_euler(); cam.rotation_euler.rotate_axis("Z",math.radians(roda))
    cr=cam.matrix_world; bpy.context.view_layer.update(); M=cam.matrix_world.to_3x3()
    for i,(v,e,c) in enumerate(luzes): luz(i,M@V(v),e,c)
    sc.render.filepath=os.path.abspath("export/clipes/ico_%s.png"%nome); bpy.ops.render.render(write_still=True)
P=arm.pose.bones; cab=lambda dx=0,dy=0,dz=0:(lambda:arm.matrix_world@((P["Cabeca"].head+P["Cabeca"].tail)*.5)+V((dx,dy,dz)))
# luz: direcao em que ela viaja, no espaco da camera (x direita, y cima, z para tras da camera)
K=[((-.7,-.8,-.55),2.6,BR),((.85,-.15,.75),5.0,OURO),((-.9,-.05,.85),3.2,OURO)]
foto("mordida","Leao_J_Mordida",int(os.environ.get("QM","17")),cab(0,2.4,-1.1),58,1,29,K)
foto("rugido","Leao_Rugido",int(os.environ.get("QR","72")),cab(0,1.6,-1.5),24,-4,30,K)
foto("salto","Leao_Bote",int(os.environ.get("QS","32")),lambda:arm.matrix_world@P["Coluna1"].head+V((0,-3.2,-1.2)),62,-5,74,K)
foto("garra","Leao_J_GarraSolar",int(os.environ.get("QG","21")),(-.6,-11.0,13.0),16,0,39,K)
print("ICO_OK")
