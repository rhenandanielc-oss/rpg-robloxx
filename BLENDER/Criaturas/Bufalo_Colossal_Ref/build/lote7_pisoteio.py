# LOTE 7 (27/12): PISOTEIO SISMICO. Carregado por j5_galope.py (depois de L4 e L5); os clipes aprovados nao mudam.
# Parado (1,7 s): recolhe o peso atras, ergue a frente inteira com as patas dobradas e desce com tudo (golpe em 0,92 s).
DUR_PIS = 1.7; T_PIS = 0.92
def c_pisoteio(t):
    r = {}; pes = {}; ext = {"rot_pe": {}, "apoio": {k_: True for k_ in PATAS}}
    pre = suave(t / 0.34) * (1 - suave((t - 0.34) / 0.22)); sobe = suave((t - 0.26) / 0.42) * (1 - max(0.0, min(1.0, (t - 0.74) / (T_PIS - 0.74))) ** 1.8)
    bate = suave((t - (T_PIS - 0.03)) / 0.07) * (1 - suave((t - T_PIS - 0.10) / 0.55)); tre = math.sin(2 * math.pi * 6.5 * (t - T_PIS)) * bate * math.exp(-3.2 * max(0.0, t - T_PIS))
    r["Pelve"] = [(X, R(-14.5) * sobe + R(2.0) * pre + R(2.2) * bate)]; r["Coluna1"] = [(X, R(-3.5) * sobe + R(1.0) * bate)]; r["Coluna2"] = [(X, R(-3.0) * sobe + R(1.6) * bate)]
    r["Coluna3"] = [(X, R(-1.5) * sobe + R(2.0) * bate)]; r["Corcova"] = [(X, R(-3.0) * sobe + R(5.0) * bate + R(2.5) * tre)]
    r["Pescoco"] = [(X, R(12) * pre + R(7) * sobe + R(15) * bate)]; r["Pescoco2"] = [(X, R(4) * pre + R(4) * sobe + R(5) * bate)]; r["Cabeca"] = [(X, R(5) * pre + R(9) * sobe - R(4) * bate + R(2) * tre)]
    r["Mandibula"] = [(X, R(7) * bate)]; r["Barba"] = [(X, R(-10) * sobe + R(14) * bate + R(6) * tre)]
    for lado, at in (("E", 0.0), ("D", 0.035)):                                      # as duas patas da frente, quase juntas
        k_ = "Quartela" + lado; s = suave((t - 0.28 - at) / 0.36) * (1 - max(0.0, min(1.0, (t - 0.76 - at * 0.4) / (T_PIS - 0.76 - at * 0.4))) ** 1.6)
        pes[k_] = V((0, 0.55 * s, 4.7 * s)); ext["rot_pe"][k_] = R(46) * s; ext["apoio"][k_] = s < 0.004
        r["Escapula" + lado] = [(X, R(-6) * s)]
    cauda_nivel(r, 0.85 * max(pre, sobe) + 0.3 * bate)
    return r, soma_repouso(r, V((0, 0.45 * pre + 0.35 * sobe - 0.25 * bate, -0.40 * pre - 0.10 * sobe - 0.62 * bate)), 1.0), pes, ext
# Em movimento (0,86 s, o modelo segue a 12 studs/s): impulso, salto pesado com as quatro patas recolhidas, frente bate em 0,56 s e a traseira em 0,66 s
DUR_PISM = 0.86; T_PISM = 0.56; V_PISM = 12.0
def c_pisoteio_mov(t):
    r = {}; pes = {}; ext = {"rot_pe": {}, "apoio": {}}
    ar = math.sin(math.pi * max(0.0, min(1.0, (t - 0.10) / 0.52))) ** 0.85; bate = suave((t - T_PISM + 0.03) / 0.07) * (1 - suave((t - T_PISM - 0.08) / 0.24)); nar = 1 - suave((t - 0.10) / 0.46)
    r["Pelve"] = [(X, R(-9) * ar * nar + R(5) * bate)]; r["Coluna1"] = [(X, R(-3) * ar + R(1) * bate)]; r["Coluna2"] = [(X, R(-2) * ar + R(2) * bate)]; r["Corcova"] = [(X, R(-3) * ar + R(6) * bate)]
    r["Pescoco"] = [(X, R(8) + R(4) * ar + R(10) * bate)]; r["Pescoco2"] = [(X, R(3) + R(3) * bate)]; r["Cabeca"] = [(X, R(4) + R(5) * ar - R(3) * bate)]; r["Barba"] = [(X, R(-8) * ar + R(12) * bate)]; r["Mandibula"] = [(X, R(6) * bate)]
    for k_, sai, cai, y0, alt in (("QuartelaE", 0.06, T_PISM, 0.3, 3.3), ("QuartelaD", 0.03, T_PISM + 0.02, 0.0, 3.1), ("QuartelaTrasE", 0.15, 0.67, -0.4, 1.9), ("QuartelaTrasD", 0.13, 0.65, -0.1, 1.8)):
        chega = -1.75                                                                # -Y = frente
        if t < sai: y, z, u, ap = y0 + V_PISM * t, 0.0, 0.0, True
        elif t < cai: u = (t - sai) / (cai - sai); s = suave(u); a = y0 + V_PISM * sai; y, z, ap = a + (chega - a) * s, alt * math.sin(math.pi * min(1, u)) ** 0.8, False
        else: y, z, u, ap = chega + V_PISM * (t - cai), 0.0, 0.0, True
        pes[k_] = V((0, y + CENTRO[k_], z)); ext["rot_pe"][k_] = R(38) * math.sin(math.pi * min(1.0, u * 1.12)) if u > 0 else 0.0; ext["apoio"][k_] = ap
    cauda_nivel(r, 0.8)
    return r, V((0, 0, Z_GAL + 0.95 * ar - 0.35 * bate)), pes, ext
CLIPES.update({"Pisoteio": (c_pisoteio, DUR_PIS, False, 0.0, None, 0.0), "PisoteioMov": (c_pisoteio_mov, DUR_PISM, False, V_PISM, None, 0.0)})
