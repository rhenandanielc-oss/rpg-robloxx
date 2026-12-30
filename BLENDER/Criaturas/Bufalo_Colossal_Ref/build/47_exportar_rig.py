"""Exporta o Bufalo com rig (adaptado de Urso_Silvestre_Ref/v2/rig/exportar_urso.py): 2 MeshParts skinned
('Bufalo_Colossal' corpo + 'Bufalo_Colossal_Rigidos' chifres/cascos, cada uma <= 20k tris), esqueleto 'Bufalo_Rig'
com nomes do jogo, texturas de jogo 1024 (<dir_tex>), SEM animacoes. Ossos sem peso somem na importacao do Roblox:
cada um recebe um triangulo degenerado (invisivel) na sua cabeca, com 100% de peso, na peca de rigidos.
Depois reimporta e confere ossos, nomes, malhas, tris, grupos, influencias, texturas e caixa.
Uso: blender -b rig/Bufalo_R2_rig.blend -P 47_exportar_rig.py -- <saida.glb> <dir_tex_1024> <relatorio.json>"""
import bpy, bmesh, sys, os, json
A_ = sys.argv[sys.argv.index("--") + 1:]; SAIDA, TEX, JS = [os.path.abspath(a) for a in A_[:3]]; os.makedirs(os.path.dirname(SAIDA), exist_ok=True)
sc = bpy.context.scene; A = bpy.data.objects["Bufalo_Rig"]
MALHAS = [bpy.data.objects[n] for n in ("Bufalo_Colossal", "Bufalo_Colossal_Rigidos")]
for pb in A.pose.bones:
    for c in list(pb.constraints): pb.constraints.remove(c)
    pb.matrix_basis.identity()
if A.animation_data: A.animation_data.action = None
usados = set()
for o in MALHAS:
    nomes = {g.index: g.name for g in o.vertex_groups}
    for v in o.data.vertices:
        for g in v.groups:
            if g.weight > 0.001: usados.add(nomes[g.group])
alvo = bpy.data.objects["Bufalo_Colossal_Rigidos"]; garantidos = []
for bn in A.data.bones:
    if bn.name in usados: continue
    me = alvo.data; bm = bmesh.new(); bm.from_mesh(me)
    p = bn.head_local; vs = [bm.verts.new(p) for _ in range(3)]; bm.faces.new(vs); bm.to_mesh(me); bm.free()
    g = alvo.vertex_groups.get(bn.name) or alvo.vertex_groups.new(name=bn.name); ids = list(range(len(me.vertices) - 3, len(me.vertices)))
    for og in alvo.vertex_groups:
        if og is not g: og.remove(ids)
    g.add(ids, 1.0, "REPLACE"); garantidos.append(bn.name); print("OSSO_GARANTIDO", bn.name, "(triangulo degenerado)")
for o in MALHAS:
    t = sum(len(p.vertices) - 2 for p in o.data.polygons); assert t <= 20000, (o.name, t)
mat = MALHAS[0].data.materials[0]
for nd in mat.node_tree.nodes:                                  # versao de jogo das texturas (1024)
    if nd.type == "TEX_IMAGE" and nd.image:
        base = nd.image.name.replace("Bufalo_Colossal_", "").split(".")[0].split("_")[0]
        f = os.path.join(TEX, "Bufalo_Colossal_%s_1024.png" % base)
        if os.path.exists(f): cs = nd.image.colorspace_settings.name; nd.image = bpy.data.images.load(f, check_existing=True); nd.image.colorspace_settings.name = cs
for im in list(bpy.data.images):
    if im.users == 0 or im.name.startswith("Image_"): bpy.data.images.remove(im)
bpy.ops.object.select_all(action="DESELECT")
for o in [A] + MALHAS: o.select_set(True)
bpy.context.view_layer.objects.active = A
bpy.ops.export_scene.gltf(filepath=SAIDA, export_format="GLB", use_selection=True, export_animations=False, export_yup=True,
                          export_image_format="AUTO", export_skins=True, export_all_influences=False, export_materials="EXPORT")
tam = round(os.path.getsize(SAIDA) / 1e6, 2); print("EXPORT_OK", SAIDA, tam, "MB ossos", len(A.data.bones))
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=SAIDA)
arms = [o for o in bpy.context.scene.objects if o.type == "ARMATURE"]; mal = [o for o in bpy.context.scene.objects if o.type == "MESH" and o.vertex_groups]
a = arms[0]; ossos = [b.name for b in a.data.bones]; grupos = set()
for m in mal: grupos |= {g.name for g in m.vertex_groups}
sem = [b for b in ossos if b not in grupos]
rel = {"glb": SAIDA, "MB": tam, "ossos": len(ossos), "nomes_ossos": ossos, "ossos_sem_grupo": sem, "ossos_garantidos_triangulo": garantidos, "malhas": {}}
for m in mal:
    mi = max(len([g for g in v.groups if g.weight > 0.001]) for v in m.data.vertices)
    imgs = sorted({n.image.name + " %dx%d" % tuple(n.image.size) for mt in m.data.materials if mt and mt.node_tree for n in mt.node_tree.nodes if n.type == "TEX_IMAGE" and n.image})
    rel["malhas"][m.name] = {"tris": sum(len(p.vertices) - 2 for p in m.data.polygons), "grupos": len(m.vertex_groups), "max_influencias": mi,
                             "armature": any(md.type == "ARMATURE" for md in m.modifiers), "imagens": imgs}
pts = [m.matrix_world @ v.co for m in mal for v in m.data.vertices]
rel["caixa"] = {"z": [round(min(p.z for p in pts), 3), round(max(p.z for p in pts), 3)], "y": [round(min(p.y for p in pts), 3), round(max(p.y for p in pts), 3)]}
rel["valido"] = (not sem) and all(v["tris"] <= 20000 and v["max_influencias"] <= 4 for v in rel["malhas"].values())
print("REIMPORT", json.dumps(rel, ensure_ascii=False)); json.dump(rel, open(JS, "w"), indent=1, ensure_ascii=False)
print("VALIDO" if rel["valido"] else "FALHOU")
