# fotos do GLB final num Blender vazio: blender -b --factory-startup -P build/k9_ver_glb.py -- <arq.glb> <prefixo> <vistas> [largura] [cor.png|-] [-] [brilho.png|-]
import bpy,sys,os
_arg=sys.argv[sys.argv.index("--")+1:]
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
bpy.ops.import_scene.gltf(filepath=os.path.abspath(_arg[0]),bone_heuristic="BLENDER")
for o in list(bpy.data.objects):
    if o.name.startswith("Icosphere"): bpy.data.objects.remove(o)
sys.argv=["x","--"]+_arg[1:]; exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),"k_ver.py"),encoding="utf-8").read())
