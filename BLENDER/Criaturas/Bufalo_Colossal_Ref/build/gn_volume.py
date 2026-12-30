"""Funcao auxiliar: fecha uma 'sopa' de cascas abertas (Meshy) numa pele unica via Geometry Nodes
Mesh to Points -> Points to Volume (esferas de raio 'banda' nos vertices fundem as folhas) -> Volume to Mesh; depois remove as cavidades internas
(ilhas cujo ponto testado fica dentro da maior ilha, por paridade de raios) e as ilhas soltas pequenas.
Usado pelo 19_retopo.py."""
import bpy, bmesh
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
def _desloca(m, eixo, s):
    r = np.zeros_like(m)
    if s > 0:
        sl_d = [slice(None)] * 3; sl_o = [slice(None)] * 3; sl_d[eixo] = slice(1, None); sl_o[eixo] = slice(None, -1)
    else:
        sl_d = [slice(None)] * 3; sl_o = [slice(None)] * 3; sl_d[eixo] = slice(None, -1); sl_o[eixo] = slice(1, None)
    r[tuple(sl_d)] = m[tuple(sl_o)]; return r
def _dilata(m, k=1):
    for _ in range(k):
        r = m.copy()
        for e in range(3):
            for s in (1, -1): r |= _desloca(m, e, s)
        m = r
    return m
def _erode(m, k=1): return ~_dilata(~m, k)
def _dilata_cubo(m, k=1):
    """Dilatacao por cubo (3x3x3 repetido k vezes; separavel por eixo). O octaedro (vizinhanca de 6) nao serve para o
    fechamento: nao tapa furo de 1 voxel numa casca fina, a erosao o reabre."""
    for _ in range(k):
        for e in range(3): m = m | _desloca(m, e, 1) | _desloca(m, e, -1)
    return m
def _erode_cubo(m, k=1): return ~_dilata_cubo(~m, k)
def amostrar_superficie(obj, esp):
    """Pontos sobre todos os triangulos, ~1 a cada esp^2 de area (minimo os 3 vertices), em numpy."""
    me = obj.data; me.calc_loop_triangles(); nt = len(me.loop_triangles)
    tv = np.empty(nt * 3, np.int32); me.loop_triangles.foreach_get("vertices", tv); tv = tv.reshape(-1, 3)
    n = len(me.vertices); V = np.empty(n * 3, np.float32); me.vertices.foreach_get("co", V); V = V.reshape(-1, 3)
    a, b, c = V[tv[:, 0]], V[tv[:, 1]], V[tv[:, 2]]
    area = 0.5 * np.linalg.norm(np.cross(b - a, c - a), axis=1); k = np.ceil(area / (esp * esp)).astype(np.int64)
    idx = np.repeat(np.arange(nt), k); rng = np.random.default_rng(0)
    u = rng.random(len(idx), np.float32); v = rng.random(len(idx), np.float32); f = u + v > 1; u[f] = 1 - u[f]; v[f] = 1 - v[f]
    P = a[idx] + (b[idx] - a[idx]) * u[:, None] + (c[idx] - a[idx]) * v[:, None]
    return np.concatenate([V, P])
def pontos_interiores(obj, passo=0.1, fecho=3, margem=3, modo="inundar"):
    """Pontos no interior do animal a partir da ocupacao pelos vertices: modo 'inundar' (exterior por inundacao sobre a
    ocupacao fechada) ou 'eixos'; interior erodido em 'margem' voxels (nao infla a silhueta)."""
    C = amostrar_superficie(obj, passo * 0.5)        # vertices sozinhos deixam vaos nas areas lisas (triangulos grandes)
    mn = C.min(0) - passo * (fecho + 2); mx = C.max(0) + passo * (fecho + 2)
    dim = np.ceil((mx - mn) / passo).astype(int) + 1; occ = np.zeros(dim, bool)
    ij = ((C - mn) / passo).astype(int); occ[ij[:, 0], ij[:, 1], ij[:, 2]] = True
    if modo == "eixos":
        # interior = voxel livre cercado de pele nas 6 direcoes dos eixos (preenche concavidades: so para pecas convexas)
        occf = _dilata(occ, 1)
        def acum(eixo, rev):
            m = np.flip(occf, eixo) if rev else occf
            r = np.logical_or.accumulate(m, axis=eixo); return np.flip(r, eixo) if rev else r
        cerc = np.ones(dim, bool)
        for e in range(3):
            for rv in (False, True): cerc &= acum(e, rv)
        ext = ~cerc
    else:
        # inundacao do exterior a partir da borda, sobre a ocupacao fechada (tapa furos ate ~2*fecho*passo)
        occf = _erode_cubo(_dilata_cubo(occ, fecho), fecho) | occ
        ext = np.zeros(dim, bool); ext[0, :, :] = ext[-1, :, :] = ext[:, 0, :] = ext[:, -1, :] = ext[:, :, 0] = ext[:, :, -1] = True; ext &= ~occf
        while True:                                        # 1 voxel por passo e mascara a cada passo (senao atravessa paredes finas)
            novo = ext
            for _ in range(8): novo = _dilata(novo, 1) & ~occf
            if novo.sum() == ext.sum(): break
            ext = novo
    inter = _erode(~ext, margem) & ~occ
    P = np.argwhere(inter).astype(np.float32) * passo + mn
    return P, {"grade": dim.tolist(), "interior_voxels": int(inter.sum())}
def fechar(obj, voxel, banda, limiar=0.5, minimo=400, preencher=False, so_maior=False, fecho=3, barreira=None, excluir=None):
    info0 = {}
    S = amostrar_superficie(obj, banda * 0.5)        # pontos densos na superficie original (antes de somar o interior)
    if preencher:
        P, info0 = pontos_interiores(barreira or obj, fecho=fecho)       # barreira: objeto mais completo para a ocupacao
        if excluir is not None: P = P[~excluir(P)]                       # ex.: interior dos cascos (pecas proprias)
        S = np.concatenate([S, P])
    # a malha vira so uma nuvem de pontos (vertices soltos): superficie amostrada + interior
    me = obj.data; me.clear_geometry(); me.vertices.add(len(S)); me.vertices.foreach_set("co", S.astype(np.float32).ravel()); me.update()
    info0["pontos_volume"] = int(len(S))
    ng = bpy.data.node_groups.new("_mesh_volume", "GeometryNodeTree")
    ng.interface.new_socket("Geometry", in_out="INPUT", socket_type="NodeSocketGeometry")
    ng.interface.new_socket("Geometry", in_out="OUTPUT", socket_type="NodeSocketGeometry")
    N = ng.nodes; L = ng.links; gi = N.new("NodeGroupInput"); go = N.new("NodeGroupOutput")
    # Mesh to Volume nao preenche folhas abertas (precisa de malha fechada). Pontos -> esferas de raio 'banda' -> volume.
    mp = N.new("GeometryNodeMeshToPoints"); pv = N.new("GeometryNodePointsToVolume"); vm = N.new("GeometryNodeVolumeToMesh")
    mp.mode = "VERTICES"
    pv.inputs["Resolution Mode"].default_value = "Size"; pv.inputs["Voxel Size"].default_value = voxel
    pv.inputs["Radius"].default_value = banda; pv.inputs["Density"].default_value = 1.0
    vm.inputs["Resolution Mode"].default_value = "Grid"; vm.inputs["Threshold"].default_value = limiar; vm.inputs["Adaptivity"].default_value = 0.0
    L.new(gi.outputs[0], mp.inputs["Mesh"]); L.new(mp.outputs[0], pv.inputs["Points"]); L.new(pv.outputs[0], vm.inputs[0]); L.new(vm.outputs[0], go.inputs[0])
    md = obj.modifiers.new("_vol", "NODES"); md.node_group = ng
    for x in bpy.context.scene.objects: x.select_set(False)
    obj.select_set(True); bpy.context.view_layer.objects.active = obj; bpy.ops.object.modifier_apply(modifier=md.name)
    bpy.data.node_groups.remove(ng)
    # ilhas
    bm = bmesh.new(); bm.from_mesh(obj.data); bm.verts.ensure_lookup_table(); vis = set(); ilhas = []
    for v in bm.verts:
        if v in vis: continue
        pilha = [v]; vis.add(v); comp = []
        while pilha:
            x = pilha.pop(); comp.append(x)
            for e in x.link_edges:
                y = e.other_vert(x)
                if y not in vis: vis.add(y); pilha.append(y)
        ilhas.append(comp)
    ilhas.sort(key=len, reverse=True)
    maior = set(f for v in ilhas[0] for f in v.link_faces)
    bvh = BVHTree.FromPolygons([v.co for v in bm.verts], [[v.index for v in f.verts] for f in maior])
    def dentro(p):
        n = 0; o = Vector(p); d = Vector((0.0123, 0.0071, 1.0)).normalized()
        for _ in range(64):
            r = bvh.ray_cast(o, d)
            if r[0] is None: break
            n += 1; o = r[0] + d * 1e-4
        return n % 2 == 1
    fora = []; info = dict(info0); info.update({"ilhas": len(ilhas), "maior": len(ilhas[0]), "internas": 0, "pequenas": 0, "mantidas_extra": 0})
    for i in ilhas[1:]:
        if len(i) < minimo: fora += i; info["pequenas"] += 1
        elif so_maior or dentro(i[0].co): fora += i; info["internas"] += 1
        else: info["mantidas_extra"] += 1
    bmesh.ops.delete(bm, geom=fora, context="VERTS"); bm.to_mesh(obj.data); bm.free()
    return info
def limpar_interior(obj, n_dir=42, afasta=0.02, alcance=60.0):
    """Remove faces que nao enxergam o exterior: de cada face (centro afastado pela normal) lanca raios em n_dir
    direcoes (esfera de Fibonacci); se nenhum sai sem bater na malha, a face e interna (cavidade presa por furos).
    Depois tapa os buracos deixados (holes_fill) e triangula. Devolve contagens."""
    import math
    me = obj.data; me.calc_loop_triangles()
    bvh = BVHTree.FromPolygons([v.co for v in me.vertices], [list(p.vertices) for p in me.polygons])
    dirs = []
    for i in range(n_dir):
        z = 1 - 2 * (i + 0.5) / n_dir; r = math.sqrt(max(0.0, 1 - z * z)); t = math.pi * (3 - math.sqrt(5)) * i
        dirs.append(Vector((r * math.cos(t), r * math.sin(t), z)))
    internas = []
    for p in me.polygons:
        o = p.center + p.normal * afasta; vis = False
        for d in dirs:
            if bvh.ray_cast(o, d, alcance)[0] is None: vis = True; break
        if not vis: internas.append(p.index)
    bm = bmesh.new(); bm.from_mesh(me); bm.faces.ensure_lookup_table()
    bmesh.ops.delete(bm, geom=[bm.faces[i] for i in internas], context="FACES")
    soltos = [v for v in bm.verts if not v.link_faces]; bmesh.ops.delete(bm, geom=soltos, context="VERTS")
    bordas = [e for e in bm.edges if e.is_boundary]
    r = bmesh.ops.holes_fill(bm, edges=bordas, sides=0)
    bmesh.ops.triangulate(bm, faces=r["faces"])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    nb = sum(1 for e in bm.edges if e.is_boundary)
    bm.to_mesh(me); bm.free()
    return {"faces_internas_removidas": len(internas), "bordas_tapadas": len(bordas), "bordas_restantes": nb}
def encolher(obj, alvo, limite=0.45):
    """Traz a pele inflada de volta a superficie EXTERNA da fonte: Shrinkwrap por projecao ao longo da normal, so para
    dentro (o primeiro acerto vindo de fora e a camada mais externa da fonte). Vertices sem acerto ficam onde estao."""
    for x in bpy.context.scene.objects: x.select_set(False)
    obj.select_set(True); bpy.context.view_layer.objects.active = obj
    sw = obj.modifiers.new("_encolhe", "SHRINKWRAP"); sw.target = alvo; sw.wrap_method = "PROJECT"; sw.use_project_z = False
    sw.use_negative_direction = True; sw.use_positive_direction = False; sw.project_limit = limite;   # sem eixo marcado = projeta pela normal do vertice
    bpy.ops.object.modifier_apply(modifier=sw.name)
