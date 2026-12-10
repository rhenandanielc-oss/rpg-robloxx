# SACUDIR AGUA (10/12/2026, lote "Lobo na agua"): sacudida forte ao sair da agua, da cabeca para a cauda. O "Sacudir" aprovado
# (gesto leve: cabeca +-10 graus) nao muda. Carregado pelo gancho LOBO_SONDA5, como clipes_nado.py.
def _sacudir_agua(t):
    mola = {"MaoE": ((0.28, -0.15, 0), -5, 0), "MaoD": ((-0.28, -0.15, 0), -5, 0), "MetatarsoE": ((0.25, 0.1, 0), -5, 0), "MetatarsoD": ((-0.25, 0.1, 0), -5, 0)}
    firme = P(raiz=(0, 0.0, -0.32, 2.0), ossos={"Pescoco1": {"X": 12}, "Pescoco2": {"X": 8}, "Cabeca": {"X": 4}}, pes=mola)
    passo = {"MaoE": 0.12, "MaoD": 0.12, "MetatarsoE": 0.12, "MetatarsoD": 0.12}
    p = chaves([(0.0, NEUTRO, passo), (0.3, firme, None), (1.7, firme, None), (2.0, NEUTRO, passo)])(t)
    if 0.22 < t < 1.8:
        u = (t - 0.22) / 1.58; e = math.sin(math.pi * u) ** 0.7 * (1.4 - 0.6 * u); w = 2 * math.pi * 4.0
        for nm, atraso, a in [("Cabeca", 0.0, 28), ("Pescoco2", 0.03, 16), ("Pescoco1", 0.05, 13), ("Peito", 0.08, 9), ("Coluna2", 0.11, 10), ("Coluna1", 0.14, 10), ("Pelve", 0.17, 8)]:
            somar_ossos(p["ossos"], {nm: {"Y": a * e * math.sin(w * (t - atraso))}})
        for i, nm in enumerate(CAUDA):
            somar_ossos(p["ossos"], {nm: {"Z": (12 + 4 * i) * e * math.sin(w * (t - 0.2 - 0.035 * i))}})
        for nm in ("OrelhaE", "OrelhaD"): somar_ossos(p["ossos"], {nm: {"X": -24 * e * abs(math.sin(w * t))}})
        for nm in ("JubaE", "JubaD", "JubaPeito"): somar_ossos(p["ossos"], {nm: {"Z": 16 * e * math.sin(w * (t - 0.07))}})
        p["raiz"][4] += 6.0 * e * math.sin(w * (t - 0.10))
    return p
CLIPES["SacudirAgua"] = (_sacudir_agua, 2.0, False, 0.0, {"Inicio": 0.3, "Fim": 1.7})
