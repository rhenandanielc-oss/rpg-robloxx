# as 4 idades lado a lado na escala dos arquivos, com uma pessoa de 5 studs. blender -b --factory-startup -P build/k9_idades_lado.py -- <saida.png> [escala do filhote] [escala do jovem] [escala do pre]
import bpy,sys,os,math
from mathutils import Vector as V
_a=sys.argv[sys.argv.index("--")+1:]; saida=os.path.abspath(_a[0]); E_=[1.0]+[float(x) for x in _a[1:]]; E_+= [1.0]*(4-len(E_)); E_=dict(zip(("Adulto","Filhote","Jovem","PreAdulto"),E_))
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
y=0
for ID in("Adulto","PreAdulto","Jovem","Filhote"):
    an=set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=os.path.abspath("export/envio/Leao_%s.glb"%ID),bone_heuristic="BLENDER"); n=[o for o in bpy.data.objects if o not in an]
    for o in n:
        if o.name.startswith("Icosphere"): bpy.data.objects.remove(o)
    n=[o for o in bpy.data.objects if o not in an]; k=E_[ID]; e=bpy.data.objects.new("P_"+ID,None); bpy.context.scene.collection.objects.link(e)
    for o in n:
        if o.parent is None: o.parent=e
    y+=16*k; e.location=(0,y,0); e.scale=(k,k,k); y+=19*k+1.5
total=y
bpy.ops.mesh.primitive_cube_add(size=1,location=(6,-3.5,2.5)); p=bpy.context.object; p.scale=(1,2,5)
sys.argv=["x","--",saida,"lado","1800"]; _k=open("build/k_ver.py",encoding="utf-8").read(); exec(_k[:_k.index("quad=[None]")])
for o in bpy.data.objects:
    if o.type=="ARMATURE": o.hide_render=True
sc.render.resolution_x,sc.render.resolution_y=1800,520; al=V((0,total/2-3,7.5)); cam.data.lens=60; d=(total+10)*60/36; cam.location=al+V((d*math.cos(math.radians(6)),0,d*math.sin(math.radians(6)))); cam.data.clip_end=2000; cam.rotation_euler=(al-cam.location).to_track_quat("-Z","Y").to_euler(); sc.render.filepath=saida; sc.render.image_settings.file_format="JPEG"; bpy.ops.render.render(write_still=True); print("LADO_OK")
