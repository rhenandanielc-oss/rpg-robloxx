"""Lote P1 (07/12): exporta os GLB da anatomia nova sem refazer bake. Corpo: igual ao exportar_croc.py (mesmo
procedimento, chamado direto). Sela: do CR_Crocodilo_Sela_Atlas_P1.blend (atlas ja assado, so a forma mudou):
esqueleto + malha da sela, sem animacao; reimporta e confere ossos/tris/medidas.
Uso: blender -b CR_Crocodilo_Sela_Atlas_P1.blend -P exportar_p1.py -- <saida_sela.glb>"""
import bpy, sys, os
SAIDA = os.path.abspath(sys.argv[sys.argv.index("--") + 1])
sc = bpy.context.scene; arm = bpy.data.objects["CR_Croc_Rig"]; sela = bpy.data.objects["CR_Croc_Sela"]
for pb in arm.pose.bones:
    for c in list(pb.constraints): pb.constraints.remove(c)
    pb.matrix_basis.identity()
if arm.animation_data: arm.animation_data.action = None
sela.name = "Crocodilo_Sela"; arm.name = "Crocodilo_Rig"
for o in sc.objects: o.select_set(False)
arm.select_set(True); sela.select_set(True); bpy.context.view_layer.objects.active = arm
tris = sum(len(p.vertices) - 2 for p in sela.data.polygons)
bpy.ops.export_scene.gltf(filepath=SAIDA, export_format="GLB", use_selection=True, export_animations=False,
                          export_image_format="AUTO", export_skins=True, export_all_influences=False)
print("EXPORT_OK", SAIDA, round(os.path.getsize(SAIDA) / 1e6, 2), "MB tris", tris)
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=SAIDA)
a = [o for o in bpy.context.scene.objects if o.type == "ARMATURE"][0]; ms = [o for o in bpy.context.scene.objects if o.type == "MESH" and o.data.polygons and len(o.data.polygons) > 100]
m = ms[0]; vs = [m.matrix_world @ v.co for v in m.data.vertices]
print("REIMPORT ossos", len(a.data.bones), "malha", m.name, "tris", sum(len(p.vertices) - 2 for p in m.data.polygons),
      "x %.2f..%.2f y %.2f..%.2f z %.2f..%.2f" % (min(v.x for v in vs), max(v.x for v in vs), min(v.y for v in vs), max(v.y for v in vs), min(v.z for v in vs), max(v.z for v in vs)))
