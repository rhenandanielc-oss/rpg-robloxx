# NADO (10/12/2026, lote "Lobo na agua"): Nadar (remada de cachorro, para a frente) e Boiar (parado na agua, remada lenta).
# Carregado pelo gancho LOBO_SONDA5 de clipes_vida_l5.py (nao altera os arquivos aprovados):
#   LOBO_VIDA=5 LOBO_SONDA5=<este arquivo> LOBO_ANIM_SAIDA=<.blend descartavel> blender -b rig18/_rigreto.blend -P anim_lobo.py
#   -- comportamento/clipes_nado Nadar,Boiar
# O kit poe o lobo na altura da agua (superficie ~ meio das costas); aqui so o corpo: focinho para cima, patas soltas remando.
def _nado(T, forca, pitch, sobe_cab):
    fases = {"MaoE": 0.0, "MetatarsoD": 0.08, "MaoD": 0.5, "MetatarsoE": 0.58}
    S, C_ = math.sin, math.cos
    def f(t):
        u = (t % T) / T; w = 2 * math.pi * u; p = pose_base()
        p["raiz"] = [0, 0, 0.07 * forca * S(2 * w), pitch + 0.8 * forca * S(2 * w - 0.8), 1.8 * forca * S(w), 1.2 * forca * S(w - 0.6)]
        p["eixo_perna"] = True
        for k in PES:
            a = w - 2 * math.pi * fases[k]; dian = k.startswith("Mao")
            # a = 0: pata a frente; desce, puxa a agua para tras por baixo e volta recolhida por cima
            av = -C_(a); bx = -S(a)                                   # av -1 frente / +1 tras; bx -1 embaixo / +1 em cima (volta)
            if dian: dy, dz, incl = -0.55 + 0.80 * forca * av, 1.05 + 0.60 * forca * bx, 22 + 34 * forca * max(0.0, bx)
            else:    dy, dz, incl = 0.60 + 0.75 * forca * av, 0.30 + 0.32 * forca * bx, 24 + 22 * forca * max(0.0, bx)
            p["pes"][k] = (B0[k] + V((0.06 * (1 if k.endswith("E") else -1), dy, dz)), incl, 10 * max(0.0, bx))
        o = p["ossos"]; lat = 2.6 * forca * S(w)
        somar_ossos(o, {
            "Pelve": {"Z": -lat * 0.7}, "Coluna1": {"Z": lat * 0.5}, "Coluna2": {"Z": lat * 0.5}, "Peito": {"Z": lat * 0.4, "X": -1.0},
            "Pescoco1": {"X": sobe_cab * 0.6 - 0.6 * forca * S(2 * w - 0.4), "Z": -lat * 0.5},
            "Pescoco2": {"X": sobe_cab * 0.4}, "Cabeca": {"X": -sobe_cab * 0.9 + 0.8 * forca * S(2 * w), "Z": -lat * 0.4},
            "Mandibula": {"X": 5.0 + 1.5 * S(2 * w)}, "OrelhaE": {"X": -8.0}, "OrelhaD": {"X": -8.0}})
        for i, nm in enumerate(CAUDA):                                   # cauda solta na linha da agua, de leme
            k = (i + 1) / NC
            somar_ossos(o, {nm: {"Z": 8.0 * forca * k * S(w - 1.6 * k), "X": 18.0 if i < 2 else 3.0}})
        return p
    return f
CLIPES["Nadar"] = (_nado(0.9, 1.0, -4.0, 12.0), 0.9, True, 0.0, {})
CLIPES["Boiar"] = (_nado(1.6, 0.6, -5.0, 9.0), 1.6, True, 0.0, {})
