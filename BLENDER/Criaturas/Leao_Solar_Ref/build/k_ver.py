"""Fotos rapidas do Leao (EEVEE, mesma luz da E2). blender -b <arq.blend> -P build/k_ver.py -- <saida_prefixo> <vistas: lado,frente,tras,tq,esq,rosto,cima,trasq> [largura] [cor.png|-] [acao:quadro,quadro|-] [brilho.png|-]"""
import bpy,sys,os,math
from mathutils import Vector as V
a=sys.argv[sys.argv.index("--")+1:]; pre=os.path.abspath(a[0]); vis=a[1].split(","); W=int(a[2]) if len(a)>2 else 560; cor=a[3] if len(a)>3 else "-"; ac=a[4] if len(a)>4 else "-"; bri=a[5] if len(a)>5 else "-"
sc=bpy.context.scene; ESC=float(os.environ.get("ESC","1")); CZ=float(os.environ.get("CZ","0"))
def cena(chao=True,fundo=(.66,.65,.63)):
    for o in list(bpy.data.objects):
        if o.type in("LIGHT","CAMERA"): bpy.data.objects.remove(o)
    w=bpy.data.worlds.new("K"); sc.world=w; w.use_nodes=True; w.node_tree.nodes["Background"].inputs[0].default_value=(*fundo,1); w.node_tree.nodes["Background"].inputs[1].default_value=.8
    s=bpy.data.lights.new("K","SUN"); s.energy=2.7; s.angle=.15; o=bpy.data.objects.new("K",s); sc.collection.objects.link(o); o.rotation_euler=(math.radians(48),0,math.radians(-140 if os.environ.get("SOL")=="frente" else 35))
    if chao:
        bpy.ops.mesh.primitive_plane_add(size=600); p=bpy.context.object; p.name="_chaoK"; m=bpy.data.materials.new("_chaoK"); m.use_nodes=True; b=m.node_tree.nodes["Principled BSDF"]; b.inputs["Base Color"].default_value=(.40,.38,.34,1); b.inputs["Roughness"].default_value=1; b.inputs["Specular IOR Level"].default_value=0; p.data.materials.append(m)
    sc.render.engine="BLENDER_EEVEE"; sc.eevee.taa_render_samples=16; sc.view_settings.view_transform="Standard"; sc.render.image_settings.file_format="PNG"; sc.render.film_transparent=False
cena(os.environ.get("CHAO","1")=="1")
cam=bpy.data.objects.new("CamK",bpy.data.cameras.new("CamK")); sc.collection.objects.link(cam); sc.camera=cam; cam.data.lens=50; cam.data.clip_end=900
arm=next(o for o in bpy.data.objects if o.type=="ARMATURE"); arm.hide_render=True
for o in bpy.data.objects:
    if o.type=="EMPTY": o.hide_render=True
    if os.environ.get("SEMSELA") and "Sela" in o.name: o.hide_render=True
if cor!="-":
    for m in bpy.data.materials:
        if m.name.startswith("M_Leao") and m.use_nodes and "Sela" not in m.name:
            n=m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].links[0].from_node; n.image=bpy.data.images.load(os.path.abspath(cor))
            if bri!="-":
                nt=m.node_tree; b=nt.nodes["Principled BSDF"]; t=nt.nodes.new("ShaderNodeTexImage"); t.image=bpy.data.images.load(os.path.abspath(bri)); t.image.colorspace_settings.name="Non-Color"
                mx=nt.nodes.new("ShaderNodeMix"); mx.data_type="RGBA"; mx.inputs[6].default_value=(0,0,0,1); mx.inputs[7].default_value=(1.0,.62,.16,1); nt.links.new(t.outputs["Color"],mx.inputs[0]); nt.links.new(mx.outputs[2],b.inputs["Emission Color"]); b.inputs["Emission Strength"].default_value=2.2
VIS={"lado":(-90,4,62,(0,1.2,8.6)),"esq":(90,4,62,(0,1.2,8.6)),"frente":(0,4,50,(0,-4,9)),"tras":(180,6,50,(0,4,9)),"tq":(-38,14,58,(0,0,8.6)),"tqe":(38,14,58,(0,0,8.6)),"trasq":(-145,16,58,(0,1,8.6)),"cima":(-90,85,66,(0,1,8)),"rosto":(0,2,17,(-.2,-13,13.2)),"rosto3":(-42,6,18,(-.2,-13,13.2)),"rostol":(-90,2,18,(-.2,-12.5,13.2)),"boca":(-30,-6,11,(-.2,-14,12.8)),"meio":(28,7,46,(0,-9.5,9)),"meiol":(-80,5,44,(0,-7,9)),"baixo":(-60,-14,40,(0,-4,6))}
quad=[None]
if ac!="-":
    n,q=ac.split(":"); act=bpy.data.actions[n if n in bpy.data.actions else "Leao_"+n]; arm.animation_data_create(); arm.animation_data.action=act
    try: arm.animation_data.action_slot=act.slots[0]
    except Exception: pass
    quad=[int(x) for x in q.split(",")]
else:
    arm.animation_data_clear()
    for p in arm.pose.bones: p.matrix_basis.identity()
H=int(W*.72); sc.render.resolution_x,sc.render.resolution_y=W,H; sc.render.resolution_percentage=100
for f in quad:
    if f: sc.frame_set(f)
    r=V((0,0,0))
    if f and os.environ.get("SEGUE","1")=="1": m=arm.matrix_world@arm.pose.bones["Raiz"].matrix; r=V((m.translation.x,m.translation.y,0))
    for v in vis:
        az,el,d,al=VIS[v]; az,el=math.radians(az),math.radians(el); al=V(al)+r+V((0,0,CZ))+((arm.data.bones['Cabeca'].head_local-V((-.1,-12,13.3))) if v.startswith(('rosto','boca')) else V()); 
        if v.startswith(("rosto","boca")) and f: al=arm.matrix_world@((arm.pose.bones["Cabeca"].head+arm.pose.bones["Cabeca"].tail)*.5+V((0,-.4,-.6)))
        cam.location=al+V((-math.sin(az)*math.cos(el),-math.cos(az)*math.cos(el),math.sin(el)))*d*ESC; cam.rotation_euler=(al-cam.location).to_track_quat("-Z","Y").to_euler()
        sc.render.resolution_x=int(W*.72) if v in("frente","tras") else W
        sc.render.filepath=pre+"_"+v+("_%03d"%f if f else "")+".png"; bpy.ops.render.render(write_still=True)
print("FOTOS_OK")
