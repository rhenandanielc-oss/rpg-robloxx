"""QA de contatos por regiao anatomica e por quadro (lote 3 revisado). Regioes: peito, ventre/bacia, coxas/ombros,
pernas (pele abaixo do joelho/cotovelo), cabeca, cauda (pele) e cascos/chifres (peca rigida). Para cada clipe: z minimo
por regiao, quadro, e quantos vertices ficam abaixo de -0,05 (penetracao) e -0,25 (penetracao grave). Tolerancias = criterio
tecnico [PROPOSTA]: o pelo do peito/ventre pode comprimir ate -0,25 (pontas da capa), cascos ate -0,05.
Uso: blender -b <clipes.blend> -P 66_contatos.py -- <saida.json> <clipe> [...]"""
import bpy, sys, json, numpy as np
A = sys.argv[sys.argv.index("--") + 1:]; OUT = A[0]; sc = bpy.context.scene; arm = bpy.data.objects["Bufalo_Rig"]
P = bpy.data.objects["Bufalo_Colossal"]; RG = bpy.data.objects["Bufalo_Colossal_Rigidos"]
def dom(o):
    g = {x.index: x.name for x in o.vertex_groups}; return np.array([(g[max(v.groups, key=lambda q: q.weight).group] if v.groups else "") for v in o.data.vertices])
DP, DR = dom(P), dom(RG); C0 = np.array([v.co[:] for v in P.data.vertices])
perna_alta = ("Braco", "Coxa", "Escapula"); perna_baixa = ("Antebraco", "Canela", "Quartela", "Perna")
REG = {"peito": np.where(~np.isin(DP, [n for n in set(DP) if any(s in n for s in perna_alta + perna_baixa + ("Cauda", "Cabeca", "Mandibula", "Barba"))]) & (C0[:, 1] < -3))[0],
       "ventre_bacia": np.where(~np.isin(DP, [n for n in set(DP) if any(s in n for s in perna_alta + perna_baixa + ("Cauda", "Cabeca", "Mandibula", "Barba"))]) & (C0[:, 1] >= -3))[0],
       "coxas_ombros": np.where(np.array([any(s in n for s in perna_alta) for n in DP]))[0],
       "pernas_pele": np.where(np.array([any(s in n for s in perna_baixa) for n in DP]))[0],
       "cabeca": np.where(np.isin(DP, ["Cabeca", "Mandibula", "Barba"]))[0], "cauda": np.where(np.array(["Cauda" in n for n in DP]))[0]}
REGR = {"cascos": np.where(np.array(["Quartela" in n for n in DR]))[0], "chifres": np.where(DR == "Cabeca")[0]}
def malha(o):
    dg = bpy.context.evaluated_depsgraph_get(); ev = o.evaluated_get(dg); m = ev.to_mesh(); c = np.empty(len(m.vertices) * 3); m.vertices.foreach_get("co", c); ev.to_mesh_clear(); return c.reshape(-1, 3)
arm.animation_data_create(); res = {}
for cl in A[1:]:
    act = bpy.data.actions["Bufalo_" + cl]; arm.animation_data.action = act; r = {}
    for f in range(int(act.frame_range[0]), int(act.frame_range[1]) + 1):
        sc.frame_set(f); cp, cr = malha(P), malha(RG)
        for nome, idx, c in [(n, i, cp) for n, i in REG.items()] + [(n, i, cr) for n, i in REGR.items()]:
            z = c[idx, 2]; e = r.setdefault(nome, {"z_min": 99.0, "osso": "", "quadro": 0, "verts_<-0.05_max": 0, "verts_<-0.25_max": 0})
            if z.min() < e["z_min"]: e["z_min"] = round(float(z.min()), 3); e["quadro"] = f - int(act.frame_range[0]); e["osso"] = str((DP if c is cp else DR)[idx[int(np.argmin(z))]])
            e["verts_<-0.05_max"] = max(e["verts_<-0.05_max"], int((z < -0.05).sum())); e["verts_<-0.25_max"] = max(e["verts_<-0.25_max"], int((z < -0.25).sum()))
    res[cl] = r; print("CONTATO", cl, {k: (v["z_min"], v["osso"], v["quadro"], v["verts_<-0.25_max"]) for k, v in r.items()})
json.dump(res, open(OUT, "w", encoding="utf-8"), indent=1)
