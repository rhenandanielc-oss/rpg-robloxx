# Clipes novos para o jogo (27/12), mesmo gerador aprovado (e5_20). Carregado por exec() pelo k5_gerar.py depois do e5_24.
# ATENCAO aos lados: no gerador "D" = x+ do Blender, que e a ESQUERDA de verdade do leao (ele olha para -Y). No jogo os nomes sao trocados para o lado real (k5_assar.py).
# Convencoes: pitch + = nariz desce; pesc - = pescoco desce; cab_pitch - = focinho desce; yaw + = para x+; rumo + = vira para x+ (esquerda real).
def so_cabeca(**k): c = corpo_base(); c.update(**k); return c
# ---------------------------------------------------------------- virar no lugar, em laco (o jogo gira o modelo; o gerador tira o giro da Raiz)
GIRO_J = 50.0
def c_virar_laco(sg):
    def f(t, fase):
        c = c_repouso_vigilante(0.0, fase); p = 2 * math.pi * fase
        c.update(z=-0.22 + 0.05 * math.cos(2 * p), x=0.08 * math.sin(p), roll=R(0.8) * math.sin(p), cab_yaw=sg * R(17), pesc_yaw=sg * R(10), col_yaw=sg * R(5), pesc=R(6), cab_pitch=R(-3),
                 cauda_yaw=-sg * R(12), cauda_amp=R(4), cauda_f=1.25, palp=0.0, orelha=(0.0, 0.0), resp=math.sin(p))
        return c
    return f
_mv = lambda t: dict(MARCHA["andar"], f=1.25, beta=0.55, h=(0.95, 0.75))
# ---------------------------------------------------------------- mordida: avanca o corpo, fecha a boca, sacode e volta ao mesmo lugar (saldo zero)
AG_MORD_J = {"DD": [dict(t0=0.36, t1=0.66, h=0.9), dict(t0=1.17, t1=1.50, h=0.6)], "DE": [dict(t0=0.43, t1=0.72, h=0.9), dict(t0=1.24, t1=1.57, h=0.6)],
             "TD": [dict(t0=0.50, t1=0.80, h=0.7), dict(t0=1.32, t1=1.64, h=0.5)], "TE": [dict(t0=0.55, t1=0.85, h=0.7), dict(t0=1.38, t1=1.68, h=0.5)]}
def c_mord_mov(t, fase):
    ap = janela(t, 0.0, 0.62, 0.26, 0.24); ab = janela(t, 0.04, 0.40, 0.26, 0.04); sac = janela(t, 0.41, 0.80, 0.04, 0.16); c = corpo_base()
    c.update(pesc=R(16) * pulso(t, 0.0, 0.32) - R(34) * janela(t, 0.20, 0.76, 0.18, 0.30), cab_pitch=R(16) * pulso(t, 0.0, 0.40) - R(12) * janela(t, 0.32, 0.8, 0.08, 0.28), mand=R(32) * ab + R(3) * sac, labio=0.30 * max(ab, sac),
             lingua=R(6) * ab, palp=R(-18) * max(ap, sac), orelha=(R(24) * max(ap, sac), R(24) * max(ap, sac)), cab_yaw=R(8) * math.sin(2 * math.pi * 5.5 * (t - 0.41)) * sac, cab_roll=R(6) * math.sin(2 * math.pi * 5.5 * (t - 0.41) + 0.8) * sac)
    return c
# ---------------------------------------------------------------- patada em movimento: so a pata, o pescoco e a cabeca (o corpo continua andando)
T_PM = (0.04, 0.98)
def ag_patada_mov(lado):
    a = ag_patada(lado); x = a["D" + lado][0]; x.update(t0=T_PM[0], t1=T_PM[1], alvo=V((0, 0, 0))); return a
def c_patada_mov(lado):
    sg = 1 if lado == "D" else -1
    def f(t, fase):
        c = corpo_base(); w = janela(t, 0.0, 0.92, 0.20, 0.34); g = pulso(t, 0.44, 0.72)
        c.update(pesc=R(6) * w, pesc_yaw=sg * R(7) * w, cab_yaw=sg * R(4) * w, cab_pitch=R(-3) * w, orelha=(R(22) * w, R(22) * w), palp=R(-14) * w, labio=0.26 * w, mand=R(9) * w + R(9) * g)
        return c
    return f
# ---------------------------------------------------------------- Garra Solar: ergue a frente do corpo, arma a pata bem alta e rasga em arco largo para baixo; a onda sai em T_GAR
T_GAR = 0.80; SG_G = -1; P_G, P_A = "DE", "DD"              # pata do golpe = x- = direita de verdade
def c_garra(t, fase):
    sg = SG_G; c = base_foco(t, fase); arma = janela(t, 0.10, 0.80, 0.42, 0.14); g = pulso(t, 0.62, 1.06); imp = janela(t, T_GAR - 0.02, T_GAR + 0.26, 0.04, 0.2); fim = janela(t, 0.82, 1.85, 0.12, 0.7)
    c.update(z=c["z"] - 0.55 * janela(t, 0.0, 0.34, 0.2, 0.14) + 0.25 * arma - 0.55 * imp, y=-0.75 * arma + 1.05 * janela(t, 0.66, 1.5, 0.16, 0.55), x=-0.35 * sg * arma,
             pitch=R(3) * janela(t, 0.0, 0.3, 0.16, 0.14) - R(13) * arma + R(5) * imp, col1=R(-3) * arma + R(3) * imp, col2=R(4) * arma - R(3) * imp,
             roll=-sg * R(3) * arma + sg * R(2) * imp, peito_roll=-sg * R(6) * arma + sg * R(6) * g, col_yaw=sg * R(4) * arma - sg * R(7) * g,
             pesc=R(9) * arma + R(-4) * g + R(3) * fim, pesc_yaw=sg * R(8) * arma - sg * R(8) * g, cab_yaw=sg * R(5) * arma, cab_pitch=R(4) * arma - R(5) * imp, cab_roll=sg * R(5) * arma - sg * R(6) * g,
             orelha=(R(26) * max(arma, fim), R(26) * max(arma, fim)), palp=R(-14) * max(arma, fim), labio=0.30 * max(arma, fim * 0.8), mand=R(14) * arma + R(26) * g + R(6) * fim, lingua=R(8) * g,
             cauda_base=R(14) * arma + R(8) * fim, cauda_yaw=-sg * R(14) * arma + sg * R(18) * g, cauda_amp=R(6), cauda_f=1.2)
    return c
def ag_garra():
    sg = SG_G; k = lambda x, y, z: V((x * sg, y, z))
    via = [(0.12, k(0.35, 0.2, 2.2)), (0.26, k(1.9, -2.0, 7.6)), (0.40, k(2.7, -4.0, 11.2), True), (0.50, k(1.7, -6.0, 7.6)), (0.56, k(-0.2, -6.0, 3.9)), (0.64, k(-1.9, -4.9, 1.7)), (0.72, k(-2.1, -3.9, 1.0), True), (0.87, k(-0.9, -2.4, 0.9))]
    punho = [(0.0, 20), (0.12, 38), (0.28, 38), (0.40, 30), (0.49, 6), (0.56, -8), (0.66, 10), (0.80, 24), (0.93, 8), (1.0, 0)]; dedos = [(0.0, 0), (0.14, 6), (0.36, -6), (0.46, -22), (0.64, -24), (0.74, 2), (0.86, 5), (1.0, 0)]
    apoio = [(0.20, V((0, -0.3, 1.5))), (0.50, V((0, -0.9, 2.7))), (0.80, V((0, -1.3, 1.4)))]
    return {P_G: [dict(t0=0.20, t1=1.36, alvo=V((0, -1.0, 0)), rel=dict(via=via, punho=punho, dedos=dedos, escapula=0.45)), dict(t0=1.50, t1=1.82, h=0.5)],
            P_A: [dict(t0=0.27, t1=0.79, alvo=V((0, -1.0, 0)), rel=dict(via=apoio, punho=[(0.0, 20), (0.3, 34), (0.65, 14), (1.0, 0)], dedos=[(0.0, 0), (0.35, 10), (0.8, -4), (1.0, 0)], escapula=0.35)), dict(t0=1.62, t1=1.94, h=0.5)]}
T_GM = (0.04, 1.10)
def ag_garra_mov():
    x = dict(ag_garra()[P_G][0]); x.update(t0=T_GM[0], t1=T_GM[1], alvo=V((0, 0, 0))); r = dict(x["rel"]); r["via"] = [(u, V((v.x, v.y * 0.92, v.z * 0.84)), *z) for u, v, *z in r["via"]]; x["rel"] = r; return {P_G: [x]}
def c_garra_mov(t, fase):
    sg = SG_G; c = corpo_base(); w = janela(t, 0.0, 1.05, 0.26, 0.4); g = pulso(t, 0.46, 0.86)
    c.update(pesc=R(8) * w - R(5) * g, pesc_yaw=sg * R(8) * w - sg * R(6) * g, cab_yaw=sg * R(4) * w, cab_pitch=R(3) * w - R(5) * g, cab_roll=sg * R(4) * w - sg * R(5) * g, orelha=(R(26) * w, R(26) * w), palp=R(-14) * w, labio=0.30 * w, mand=R(12) * w + R(22) * g, lingua=R(8) * g)
    return c
# ---------------------------------------------------------------- rugido andando (so pescoco e cabeca)
def c_rugido_mov(t, fase):
    c = corpo_base(); ins = janela(t, 0.0, 0.55, 0.34, 0.2); rug = janela(t, 0.42, 1.95, 0.18, 0.35); gr = janela(t, 1.95, 2.35, 0.08, 0.22) * 0.5; vib = math.sin(2 * math.pi * 7 * t) * (rug + gr)
    c.update(pesc=R(8) * ins + R(5) * rug + R(4) * gr, cab_pitch=R(10) * ins + R(12) * rug + R(4) * gr + R(0.8) * vib, mand=R(32) * rug + R(20) * gr + R(0.8) * vib, lingua=R(14) * rug + R(8) * gr, labio=0.24 * rug + 0.12 * gr,
             palp=R(-20) * (rug + 0.6 * gr), orelha=(R(22) * (rug + gr), R(22) * (rug + gr)), cab_roll=R(1.2) * vib)
    return c
# ---------------------------------------------------------------- reacao de frente (curta), parada e em movimento
def c_reac_frente(t, fase):
    c = base_foco(t, fase); g = janela(t, 0.02, 0.98, 0.07, 0.55); s_ = janela(t, 0.02, 0.40, 0.05, 0.22)
    c.update(z=c["z"] - 0.45 * g, y=-0.55 * g, pitch=R(2.0) * s_, col1=R(3) * s_, col2=R(-3) * s_, pesc=R(10) * s_ - R(4) * g, cab_pitch=R(-9) * s_, cab_yaw=R(12) * g, cab_roll=R(9) * s_, palp=R(-42) * s_ - R(8) * g * (1 - s_), orelha=(R(28) * g, R(28) * g),
             labio=0.28 * g, mand=R(14) * s_ + R(4) * g, cauda_base=R(9) * g, cauda_yaw=R(14) * s_, cauda_amp=R(6) * g, cauda_f=1.6, roll=R(2.0) * s_)
    return c
def c_reac_mov(t, fase):
    c = corpo_base(); g = janela(t, 0.0, 0.8, 0.07, 0.45); s_ = janela(t, 0.0, 0.36, 0.05, 0.2)
    c.update(pesc=R(9) * s_, pesc_yaw=R(7) * s_, cab_pitch=R(-9) * s_, cab_yaw=R(10) * g, cab_roll=R(10) * s_, palp=R(-42) * s_, orelha=(R(28) * g, R(28) * g), labio=0.28 * g, mand=R(14) * s_ + R(4) * g)
    return c
# ---------------------------------------------------------------- sacudir a juba (cabeca primeiro, o tronco acompanha com atraso)
def c_sacudir(t, fase):
    c = base_foco(t, fase); k = janela(t, 0.25, 1.55, 0.25, 0.55); f_ = 4.2; o = lambda a: math.sin(2 * math.pi * f_ * (t - 0.25) - a)
    c.update(z=c["z"] - 0.35 * k, pesc=R(-12) * k, cab_pitch=R(-14) * k, cab_roll=R(24) * k * o(0), cab_yaw=R(9) * k * o(0.8), pesc_yaw=R(8) * k * o(0.5), peito_roll=R(6) * k * o(1.1), roll=R(3.5) * k * o(1.9), palp=R(-42) * k, orelha=(R(24) * k * o(0.6), R(-24) * k * o(0.6)),
             cauda_base=R(8) * k, cauda_amp=R(14) * k, cauda_f=2.1, piscar_auto=False)
    c.pop("piscar_auto"); return c
# ---------------------------------------------------------------- olhar em volta (cabeca alta, para um lado e para o outro, fareja)
def c_olhar_volta(t, fase):
    c = base_foco(t, fase); al = janela(t, 0.2, 5.6, 0.7, 0.9); e = janela(t, 0.5, 2.7, 0.8, 0.7); d = janela(t, 2.6, 5.1, 0.9, 0.8); fa = sum(janela(t, a, a + 0.22, 0.07, 0.1) for a in (1.5, 1.85, 3.9, 4.25))
    c.update(z=c["z"] + 0.06 * al, pesc=R(7) * al, cab_pitch=R(5) * al + R(-4) * fa, pesc_yaw=R(15) * e - R(15) * d, cab_yaw=R(25) * e - R(25) * d, col_yaw=R(2.5) * e - R(2.5) * d, orelha=(R(-15) * al, R(-15) * al), palp=R(5) * al, cauda_amp=R(3) + R(7) * d, cauda_f=0.55)
    return c
_PR = dict(marcha=_P, vel=_0, rumo=_0)
CLIPES.update({
    "J_VirarX+": dict(dur=0.8, loop=True, marcha=_mv, vel=_0, rumo=lambda t: R(GIRO_J), corpo=c_virar_laco(1), piscar_auto=False),
    "J_VirarX-": dict(dur=0.8, loop=True, marcha=_mv, vel=_0, rumo=lambda t: -R(GIRO_J), corpo=c_virar_laco(-1), piscar_auto=False),
    "J_Mordida": dict(dur=1.9, loop=False, inicio_repouso=True, agenda=AG_MORD_J, marcha=_P, vel=lambda t: vel_pulso(t, 0.34, 0.80, 4.6) - vel_pulso(t, 1.12, 1.50, 4.6), rumo=_0, corpo=c_mordida),
    "J_MordidaMov": dict(dur=0.85, loop=False, pose_repouso=True, piscar_auto=False, corpo=c_mord_mov, **_PR),
    "J_PatadaMovX+": dict(dur=1.0, loop=False, inicio_repouso=True, piscar_auto=False, agenda=ag_patada_mov("D"), corpo=c_patada_mov("D"), **_PR),
    "J_PatadaMovX-": dict(dur=1.0, loop=False, inicio_repouso=True, piscar_auto=False, agenda=ag_patada_mov("E"), corpo=c_patada_mov("E"), **_PR),
    "J_GarraSolar": dict(dur=2.1, loop=False, inicio_repouso=True, piscar_auto=False, agenda=ag_garra(), corpo=c_garra, **_PR),
    "J_GarraSolarMov": dict(dur=1.13333, loop=False, inicio_repouso=True, piscar_auto=False, agenda=ag_garra_mov(), corpo=c_garra_mov, **_PR),
    "J_RugidoMov": dict(dur=2.5, loop=False, pose_repouso=True, piscar_auto=False, corpo=c_rugido_mov, **_PR),
    "J_ReacaoGolpe": dict(dur=1.0, loop=False, pose_repouso=True, piscar_auto=False, corpo=c_reac_frente, **_PR),
    "J_ReacaoGolpeMov": dict(dur=0.8, loop=False, pose_repouso=True, piscar_auto=False, corpo=c_reac_mov, **_PR),
    "J_Sacudir": dict(dur=1.8, loop=False, pose_repouso=True, piscar_auto=False, corpo=c_sacudir, **_PR),
    "J_OlharEmVolta": dict(dur=5.8, loop=False, pose_repouso=True, corpo=c_olhar_volta, **_PR),
})
