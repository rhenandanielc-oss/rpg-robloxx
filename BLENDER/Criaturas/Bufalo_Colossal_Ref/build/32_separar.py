"""Orcamento (decisao do usuario 09/11: separar chifres/cascos): a malha de jogo aprovada (E3) vira 2 pecas com o mesmo
material e as mesmas texturas (aparencia identica):
- 'Bufalo_Colossal'        = corpo (maior ilha) -> recebera a boca no rig;
- 'Bufalo_Colossal_Rigidos' = chifres (2) + cascos (4 com 2 dedos cada): pecas rigidas (osso da cabeca / das patas).
Uso: blender -b Bufalo_Colossal_E3_jogo.blend -P 32_separar.py -- <saida.blend>"""
import bpy, bmesh, sys, os
import numpy as np
SAIDA = os.path.abspath(sys.argv[sys.argv.index("--") + 1])
sc = bpy.context.scene; lo = bpy.data.objects["Bufalo_Colossal"]; me = lo.data
bm = bmesh.new(); bm.from_mesh(me); bm.faces.ensure_lookup_table(); comp = [-1] * len(bm.faces); k = 0
for f in bm.faces:
    if comp[f.index] >= 0: continue
    pilha = [f]; comp[f.index] = k
    while pilha:
        g = pilha.pop()
        for e in g.edges:
            for h in e.link_faces:
                if comp[h.index] < 0: comp[h.index] = k; pilha.append(h)
    k += 1
cy = np.array([f.calc_center_median().y for f in bm.faces]); cz = np.array([f.calc_center_median().z for f in bm.faces])
bm.free(); comp = np.array(comp); maior = np.bincount(comp).argmax()
nk = comp.max() + 1; my = np.bincount(comp, weights=cy, minlength=nk) / np.bincount(comp, minlength=nk); mz = np.bincount(comp, weights=cz, minlength=nk) / np.bincount(comp, minlength=nk)
# ilhas do CORPO (deformam): a maior + a cauda (centro atras, y > 9 e acima dos cascos); o resto (chifres, cascos) e rigido
corpo_ilha = np.array([(i == maior) or (my[i] > 9.0 and mz[i] > 2.0) for i in range(nk)]); eh_corpo = corpo_ilha[comp]
print("ILHAS", nk, "do corpo", int(corpo_ilha.sum()))
# duplica e apaga, em cada copia, as faces da outra peca (a selecao por face nao passa para o modo de edicao)
rig = lo.copy(); rig.data = me.copy(); rig.name = "Bufalo_Colossal_Rigidos"; rig.data.name = "Bufalo_Colossal_Rigidos"; sc.collection.objects.link(rig)
for o, apagar in ((lo, ~eh_corpo), (rig, eh_corpo)):
    b_ = bmesh.new(); b_.from_mesh(o.data); b_.faces.ensure_lookup_table()
    bmesh.ops.delete(b_, geom=[b_.faces[i] for i in np.nonzero(apagar)[0]], context="FACES")
    bmesh.ops.delete(b_, geom=[v for v in b_.verts if not v.link_faces], context="VERTS"); b_.to_mesh(o.data); b_.free()
def tris(o): return sum(len(p.vertices) - 2 for p in o.data.polygons)
for o in (lo, rig):
    print("PECA", o.name, "tris", tris(o), "verts", len(o.data.vertices), "material", [m.name for m in o.data.materials], "uv", [u.name for u in o.data.uv_layers])
bpy.ops.wm.save_as_mainfile(filepath=SAIDA, relative_remap=True); print("SEPARAR_OK", SAIDA, "ilhas", k)
