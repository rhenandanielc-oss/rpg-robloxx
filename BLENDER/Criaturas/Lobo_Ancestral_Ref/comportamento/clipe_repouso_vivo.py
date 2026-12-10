# REPOUSO VIVO (09/12/2026, pedido do usuario: parado "meio se mexendo, sem ficar totalmente estatico, energetico";
# patas no lugar). Clipe NOVO: o Repouso aprovado fica intacto. So toca no lobo a pe com o dono.
# Carregado pelo gancho LOBO_SONDA5 de clipes_vida_l5.py (nao altera os arquivos aprovados):
#   LOBO_VIDA=5 LOBO_SONDA5=<este arquivo> blender -b rig18/_rigreto.blend -P anim_lobo.py -- comportamento/clipes_rv RepousoVivo
# Laco de 8 s; todas as frequencias com numero inteiro de ciclos (fecha sem salto). FORCA escala o movimento do corpo.
RV_T = 8.0; RV_F = float(os.environ.get("LOBO_RV_FORCA", "1.7"))
def _olhar_rv(t):
    """rumo da cabeca (graus): olha para um lado, segura, passa para o outro; chega rapido, como um lobo atento"""
    ks = [(0.0, 0), (0.7, 0), (1.15, 15), (2.3, 13), (2.8, 3), (3.5, 2), (3.95, -16), (5.3, -13), (5.8, 5), (6.6, 6), (7.4, 0), (8.0, 0)]
    for i in range(len(ks) - 1):
        if ks[i][0] <= t <= ks[i + 1][0]: return lerp(ks[i][1], ks[i + 1][1], suave((t - ks[i][0]) / (ks[i + 1][0] - ks[i][0])))
    return 0.0
def clipe_repouso_vivo(t):
    t = t % RV_T; p = pose_base(); w = 2 * math.pi * t / RV_T; F = RV_F; S = math.sin
    resp = S(4 * w)                                                       # respiracao: 4 ciclos (2 s)
    peso = 0.80 * S(2 * w) + 0.35 * S(3 * w + 0.7)                        # peso de um lado para o outro (4 s), sem ficar mecanico
    frente = S(w + 0.5) + 0.5 * S(3 * w)                                  # corpo vai e volta de leve
    p["raiz"] = [0.17 * F * peso, 0.07 * F * frente, -0.10 * F + 0.045 * F * resp - 0.05 * F * peso * peso,
                 -0.9 * F * resp + 0.5 * F * frente, 2.4 * F * peso, 1.6 * F * S(2 * w - 0.6)]
    o = p["ossos"]; yaw = _olhar_rv(t)
    somar_ossos(o, {
        "Pelve": {"Z": 2.6 * F * S(2 * w - 0.9), "Y": 2.2 * F * peso}, "Coluna1": {"Z": -1.4 * F * S(2 * w - 0.5)}, "Coluna2": {"X": 1.4 * F * resp, "Z": -1.2 * F * S(2 * w - 0.2)},
        "Peito": {"X": -2.4 * F * resp, "Y": -1.6 * F * peso},
        "Pescoco1": {"X": 2.0 * S(4 * w - 0.6), "Z": yaw * 0.38, "Y": -1.2 * F * peso},
        "Pescoco2": {"X": 1.2 * S(4 * w - 1.0) + 1.6 * S(3 * w), "Z": yaw * 0.34},
        "Cabeca": {"X": -1.8 * S(4 * w - 1.2) + 1.8 * S(w - 0.4), "Z": yaw * 0.34, "Y": 2.6 * S(2 * w + 0.4)},
        "JubaPeito": {"X": 3.0 * S(4 * w - 1.0)}, "JubaE": {"X": 2.2 * S(4 * w - 1.2), "Z": 1.5 * S(2 * w - 1.2)}, "JubaD": {"X": 2.2 * S(4 * w - 1.2), "Z": 1.5 * S(2 * w - 1.2)},
        "PeloBarriga": {"X": 2.5 * S(4 * w - 0.8)}})
    ab = 0.72 + 0.28 * S(w - 0.8)                                         # cauda: 6 balancos em 8 s, ora mais forte, ora mais leve
    for i, nm in enumerate(CAUDA):
        k = (i + 1) / NC
        somar_ossos(o, {nm: {"Z": ab * (2.0 + 9.0 * k) * S(6 * w - 1.9 * k), "X": 1.2 * k * S(4 * w - 1.0 - k)}})
    oe = _orelha(t, 0.95) + 0.7 * _orelha(t, 5.1) + _orelha(t, 6.9); od = _orelha(t, 2.9) + _orelha(t, 3.75) + 0.7 * _orelha(t, 6.0)
    of = _jan5(t, 1.0, 1.3, 2.4) + _jan5(t, 3.8, 4.1, 5.4)                # as duas para a frente quando fixa o olhar
    somar_ossos(o, {"OrelhaE": {"Z": 20 * oe, "X": 3 * oe + 5 * of}, "OrelhaD": {"Z": -20 * od, "X": 3 * od + 5 * of}})
    fu = _fungadas(t, 4.2, 5.0); ar = _jan5(t, 4.0, 4.4, 5.3)
    somar_ossos(o, {"Cabeca": {"X": -4 * ar - 1.2 * fu}, "Mandibula": {"X": 1.0 * fu}})
    olhos(p, _pisca(t, (0.75, 2.45, 3.55, 5.45, 7.2)))
    return p
CLIPES["RepousoVivo"] = (clipe_repouso_vivo, RV_T, True, 0.0, {})
