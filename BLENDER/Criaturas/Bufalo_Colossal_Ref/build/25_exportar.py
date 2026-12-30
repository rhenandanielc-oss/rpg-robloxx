"""Exporta a malha de jogo ('Bufalo_Colossal' e, se existir, 'Bufalo_Colossal_Rigidos') em GLB (texturas de jogo 1024
embutidas), so elas, e valida reimportando:
triangulos, vertices, materiais, imagens (tamanho), UV, caixa (1 unidade = 1 stud; frente -Y no Blender, Y para cima
no glTF), faces degeneradas, bordas abertas, normais coerentes. Nao e importacao no Roblox.
Uso: blender -b <jogo.blend> -P 25_exportar.py -- <saida.glb> <dir_tex_1024> <relatorio.json>"""
import bpy, bmesh, sys, os, json
import numpy as np
A = sys.argv[sys.argv.index("--") + 1:]; GLB, TEX, JS = [os.path.abspath(a) for a in A[:3]]
os.makedirs(os.path.dirname(GLB), exist_ok=True); sc = bpy.context.scene
lo = bpy.data.objects["Bufalo_Colossal"]
# troca as imagens do material pelas de 1024 (versao de jogo)
mat = lo.data.materials[0]
for nd in mat.node_tree.nodes:
    if nd.type == "TEX_IMAGE" and nd.image:
        base = nd.image.name.replace("Bufalo_Colossal_", "")
        f = os.path.join(TEX, "Bufalo_Colossal_%s_1024.png" % base.split(".")[0])
        if os.path.exists(f):
            im = bpy.data.images.load(f, check_existing=True); im.colorspace_settings.name = nd.image.colorspace_settings.name; nd.image = im
pecas = [o for o in sc.objects if o.type == "MESH" and o.name in ("Bufalo_Colossal", "Bufalo_Colossal_Rigidos")]
for o in sc.objects: o.select_set(o in pecas)
bpy.context.view_layer.objects.active = lo
bpy.ops.export_scene.gltf(filepath=GLB, export_format="GLB", use_selection=True, export_apply=True, export_yup=True,
                          export_texcoords=True, export_normals=True, export_materials="EXPORT", export_image_format="AUTO",
                          export_animations=False, export_skins=False, export_morph=False)
tam = os.path.getsize(GLB)
# reimporta num arquivo limpo
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=GLB)
obs = [o for o in bpy.context.scene.objects if o.type == "MESH"]
rel = {"glb": GLB, "tamanho_MB": round(tam / 1e6, 2), "objetos_malha": [o.name for o in obs]}
for o in obs:
    me = o.data; bm = bmesh.new(); bm.from_mesh(me); bm.transform(o.matrix_world)
    nv_import = len(bm.verts)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)   # o importador glTF separa vertices nas costuras de UV
    tris = sum(len(f.verts) - 2 for f in bm.faces)
    degen = sum(1 for f in bm.faces if f.calc_area() < 1e-8)
    bordas = sum(1 for e in bm.edges if e.is_boundary); nm = sum(1 for e in bm.edges if not e.is_manifold)
    # normais coerentes: cada aresta interna deve ser percorrida em sentidos opostos pelas duas faces
    incoer = 0
    for e in bm.edges:
        if len(e.link_faces) == 2:
            a, b = e.link_loops[0], e.link_loops[1]
            if a.vert == b.vert: incoer += 1
    co = np.array([tuple(v.co) for v in bm.verts]); nv_sold = len(bm.verts); bm.free()
    rel[o.name] = {"tris": tris, "verts_com_costuras_uv": nv_import, "verts_soldados": nv_sold, "uv_layers": [u.name for u in me.uv_layers],
                   "materiais": [m.name for m in me.materials], "faces_degeneradas": degen, "bordas_abertas": bordas,
                   "arestas_nao_manifold": nm, "arestas_normais_incoerentes": incoer,
                   "caixa_min": co.min(0).round(3).tolist(), "caixa_max": co.max(0).round(3).tolist()}
rel["imagens"] = [(i.name, list(i.size)) for i in bpy.data.images]
print("VALIDACAO", json.dumps(rel, ensure_ascii=False)); json.dump(rel, open(JS, "w"), indent=1, ensure_ascii=False)
