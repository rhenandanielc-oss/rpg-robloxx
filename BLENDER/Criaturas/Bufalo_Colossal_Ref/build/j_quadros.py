# folha de quadros de um clipe: blender -b anim_J_galope/<arq>.blend -P build/j_quadros.py -- <acao> <saida.png> t0 t1 n [lado|tq]
import bpy,sys,os,math
from mathutils import Vector as V
a=sys.argv[sys.argv.index("--")+1:]; arm=bpy.data.objects["Bufalo_Rig"]; sc=bpy.context.scene
for pb in arm.pose.bones:
    for c in pb.constraints: c.mute=True
arm.animation_data_create(); arm.animation_data.action=bpy.data.actions[a[0]]
try: arm.animation_data.action_slot=arm.animation_data.action.slots[0]
except Exception: pass
cam=bpy.data.objects.new("CamQ",bpy.data.cameras.new("CamQ")); sc.collection.objects.link(cam); sc.camera=cam; cam.data.type="ORTHO"; cam.data.clip_end=500; cam.data.ortho_scale=33
sc.render.engine="BLENDER_WORKBENCH"; sc.display.shading.light="STUDIO"; sc.display.shading.color_type="TEXTURE"; sc.display.shading.show_specular_highlight=False; sc.display.shading.background_type="VIEWPORT"; sc.display.shading.background_color=(.62,.62,.6)
nt=bpy.data.materials["M_Bufalo_Colossal"].node_tree; nt.nodes.active=next(n for n in nt.nodes if n.type=="TEX_IMAGE" and "cor" in n.image.name)
for o in bpy.data.objects:
    if o.type in("EMPTY","ARMATURE"): o.hide_render=True
bpy.ops.mesh.primitive_plane_add(size=200); 
pos,alvo=((V((60,0,9)),V((0,0,7.6))) if (a[5] if len(a)>5 else "lado")=="lado" else (V((36,-50,18)),V((0,-1,7)))); cam.location=pos; cam.rotation_euler=(alvo-pos).to_track_quat("-Z","Y").to_euler()
sc.render.resolution_x,sc.render.resolution_y=420,300; n=int(a[4]); t0,t1=float(a[2]),float(a[3])
for i in range(n): sc.frame_set(1+int(round((t0+(t1-t0)*i/(n-1))*30))); sc.render.filepath=os.path.abspath(a[1].replace(".png","_%02d.png"%i)); bpy.ops.render.render(write_still=True)
