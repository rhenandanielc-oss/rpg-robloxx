# ================================================================== LOTE 5 (11/11/2026): COMBATE BASICO (independe do kit oficial)
# Pedido do usuario: "Comecar lote 5" (proposta: ameaca, chifrada, investida, reacao a golpe, morte).
# Carregado por exec() dentro de 60_clipes.py quando BUFALO_L5=1 (depois do L4; sem a variavel nada muda).
# Comportamento de bisao real (recriado por principio, sem copia de video/imagem): ameaca = cabeca baixa com a testa/chifres
# apresentados, cauda erguida, bufadas e varrida lateral da cabeca, raspa o chao; ataque = baixa a cabeca e "engancha" para cima
# e para o lado; carga = galope com a cabeca baixa e cauda erguida; morte = cambaleia, ajoelha a frente, cai de lado.
# Duracoes, alcance e velocidades = [PROPOSTA]; dano/alcance de jogo dependem do kit oficial (nao definidos aqui).
def _lerp(a, b, s): return a + (b - a) * s
# ---- AMEACA (3,2 s): cabeca baixa, chifres a frente, cauda erguida, varre a cabeca de lado, duas bufadas, raspa uma vez
DUR_AMEACA = 3.2
def c_ameaca(t):
    r = {}; pes = {}; ext = {"rot_pe": {}, "apoio": {k_: True for k_ in PATAS}}
    k = janela(t, 0.0, DUR_AMEACA, 0.45, 0.6); var = R(8) * math.sin(2 * math.pi * (t - 0.6) / 1.6) * janela(t, 0.6, 2.7, 0.4, 0.5)
    buf = janela(t, 1.15, 1.45, 0.06, 0.18) + janela(t, 2.05, 2.35, 0.06, 0.18)                 # bufadas: torax contrai, focinho solta
    r["Pescoco"] = [(X, R(20) * k), (Z, var)]; r["Pescoco2"] = [(X, R(8) * k)]; r["Cabeca"] = [(X, R(10) * k - R(3) * buf), (Z, var * 0.4)]
    r["Coluna2"] = [(X, R(2.0) * buf)]; r["Corcova"] = [(X, R(-2.0) * k + R(1.5) * buf)]; r["Mandibula"] = [(X, R(4) * buf)]
    r["Barba"] = [(Y, R(6) * math.sin(2 * math.pi * 1.4 * t) * k)]; r["Pelve"] = [(X, R(-1.0) * k)]
    t0, g, per = 0.75, 1, 0.66                                                                  # um golpe de casco (dianteira D)
    d, rot, apo = _raspa(t, t0, g, per); entra = suave((t - (t0 - 0.2)) / 0.2) * (1 - suave((t - (t0 + g * per - 0.02)) / 0.25))
    pes["QuartelaD"] = d * entra; ext["rot_pe"]["QuartelaD"] = rot * entra; ext["apoio"]["QuartelaD"] = apo or entra < 0.02
    cauda_nivel(r, 0.9 * k)
    return r, soma_repouso(r, V((0, -0.15 * k, -0.10 * k)), 1.0), pes, ext
# ---- CHIFRADA (1,5 s): prepara (cabeca baixa e um pouco para a D, peso atras) -> golpe (cabeca sobe e engancha para a E, corpo
# avanca sobre os cascos plantados) -> segura -> volta ao repouso
DUR_CHIFRADA = 1.5
def c_chifrada(t):
    r = {}; a = suave(t / 0.45); s = suave((t - 0.45) / 0.22); rec = suave((t - 0.85) / 0.6); k = 1 - rec
    px = _lerp(R(26) * a, R(-10), s) * k; pz = _lerp(R(-8) * a, R(14), s) * k; cx = _lerp(R(12) * a, R(-10), s) * k
    r["Pescoco"] = [(X, px), (Z, pz)]; r["Pescoco2"] = [(X, px * 0.35)]; r["Cabeca"] = [(X, cx), (Y, _lerp(R(-4) * a, R(10), s) * k)]
    r["Coluna2"] = [(X, _lerp(0.0, R(2.5), s) * k)]; r["Corcova"] = [(X, _lerp(R(-3) * a, R(3), s) * k)]
    r["Pelve"] = [(X, _lerp(R(-2) * a, R(2), s) * k)]; r["Mandibula"] = [(X, R(5) * janela(t, 0.5, 0.95, 0.08, 0.3))]
    r["Barba"] = [(X, _lerp(0, R(-12), s) * k)]
    cauda_nivel(r, 0.7 * janela(t, 0.0, DUR_CHIFRADA, 0.3, 0.6))
    raiz = V((0, _lerp(0.12 * a, -0.35, s) * k, _lerp(-0.18 * a, -0.04, s) * k))
    return r, soma_repouso(r, raiz, 1.0), {}, {"apoio": {k_: True for k_ in PATAS}}
# ---- REACAO A GOLPE (0,9 s): tranco rapido (cabeca sobe e afasta, corpo recua e inclina), cauda chicoteia, volta
DUR_REACAO = 0.9
def c_reacao_golpe(t):
    r = {}; i = suave(t / 0.08) * (1 - suave((t - 0.15) / 0.65)); tre = math.sin(2 * math.pi * 7 * t) * i
    r["Pescoco"] = [(X, R(-12) * i), (Z, R(10) * i)]; r["Pescoco2"] = [(X, R(-5) * i)]; r["Cabeca"] = [(X, R(-8) * i + R(2) * tre), (Z, R(5) * i)]
    r["Coluna2"] = [(X, R(-3) * i)]; r["Corcova"] = [(Y, R(2) * tre)]; r["Raiz"] = [(Y, R(3) * i)]
    r["Mandibula"] = [(X, R(7) * i)]; r["Barba"] = [(Y, R(10) * tre)]
    for n_, c in enumerate(("Cauda1", "Cauda2", "Cauda3", "Cauda4")): r[c] = [(Z, R(10 + 5 * n_) * math.sin(2 * math.pi * 3 * (t - 0.04 * n_)) * i)]
    return r, soma_repouso(r, V((0.05 * i, 0.35 * i, -0.12 * i)), 1.0), {}, {"apoio": {k_: True for k_ in PATAS}}
# ---- INVESTIDA (loop T_GAL): galope da Corrida (L4: cauda erguida) com a cabeca bem baixa e os chifres apontados
def c_investida(t):
    r, raiz, pes, ext = L4_REV["Corrida"](t)
    r["Pescoco"] = r["Pescoco"] + [(X, R(8))]; r["Pescoco2"] = r["Pescoco2"] + [(X, R(6))]; r["Cabeca"] = r["Cabeca"] + [(X, R(8))]
    for c in ("Cauda1",): r[c] = r[c] + [(X, R(72) * 0.1)]
    return r, raiz, pes, ext
# ---- IMPACTO DA INVESTIDA (1,4 s): comeca no quadro 0 da Investida; para em ~0,55 s (bate), a cabeca afunda e da o tranco para
# cima no choque, o peso senta nas traseiras e volta ao repouso
DUR_IMP = 1.4
def k_imp(t): return 1 - suave(t / 0.55)
PERF_IMP = Perfil(lambda t: V_GAL * k_imp(t))
def c_impacto_investida(t):
    r = {}; pes = {}; ext = {"rot_pe": {}, "apoio": {}}; k = k_imp(t); s = janela(t, 0.15, DUR_IMP, 0.15, 0.6)
    pernas(t, FASE_GALOPE, T_GAL, AP_GAL, ALT_GAL, lambda x: L_GAL * k_imp(x), PERF_IMP, ext, pes, k_alt=max(k, 0.0) ** 0.7, kc=k_imp)
    corpo_galope(r, t / T_GAL, k)
    gol = janela(t, 0.25, 0.75, 0.08, 0.3)                                                      # choque: cabeca afunda e sobe
    baixa = R(8) * k + R(10) * janela(t, 0.10, 0.34, 0.1, 0.1)
    r["Pescoco"] = r["Pescoco"] + [(X, baixa - R(18) * gol - R(6) * s)]; r["Pescoco2"] = r["Pescoco2"] + [(X, R(6) * k - R(6) * gol)]
    r["Cabeca"] = r["Cabeca"] + [(X, R(8) * k - R(12) * gol)]
    r["Pelve"] = r["Pelve"] + [(X, R(-7) * s)]; r["Coluna1"] = r["Coluna1"] + [(X, R(6) * s)]; r["Corcova"] = r["Corcova"] + [(X, R(4) * gol)]
    nc = 1 - suave((t - 0.3) / 0.8); n_ = 0.90 * nc                    # cauda igual a da Investida no quadro 0 (amortecida e erguida), baixando
    for c in ("Cauda1", "Cauda2", "Cauda3", "Cauda4"): r[c] = [(e, a_ * (1 - 0.6 * n_)) if e is Z else (e, a_) for e, a_ in r[c]]
    cauda_nivel(r, n_); r["Cauda1"] = r["Cauda1"] + [(X, R(72) * 0.1 * nc)]
    kz = 1 - suave((t - 0.25) / 0.8)
    z = Z_GAL * kz + 0.22 * k * math.sin(2 * math.pi * (t / T_GAL - 0.05)) - 0.25 * s
    return r, soma_repouso(r, V((0, 0.14 * s + 0.12 * gol, z)), suave((t - (DUR_IMP - 0.6)) / 0.6)), pes, ext
# ---- MORTE (5,0 s): cambaleia (balanco lateral, cabeca cai) -> ajoelha a frente e desaba (Deitar acelerado) -> tomba de lado
# (cai acelerando, assenta com impacto) -> ultimo suspiro -> imovel (o jogo segura o ultimo quadro)
M_CAI, M_DEIT, M_TOMBA = 1.0, 2.4, 0.55
M_ROLA0 = M_CAI + M_DEIT; DUR_MORTE = 5.0
MORTE_LADO = R(float(os.environ.get("BUFALO_MORTE_LADO", "70")))
MORTE_GIRO = float(os.environ.get("BUFALO_MORTE_GIRO", "0.69"))
MORTE_ABRE = float(os.environ.get("BUFALO_MORTE_ABRE", "0.25"))
MORTE_NEUT = float(os.environ.get("BUFALO_MORTE_NEUT", "0.62"))   # desfaz a cabeca erguida do Deitado (morto: cabeca solta)
def _cabeca_solta(r, kc):
    r["Pescoco"] = r.get("Pescoco", []) + [(X, R(20) * kc * MORTE_NEUT)]; r["Pescoco2"] = r.get("Pescoco2", []) + [(X, R(8) * kc * MORTE_NEUT)]
    r["Cabeca"] = r.get("Cabeca", []) + [(X, R(-12) * kc * MORTE_NEUT)]
def c_morte(t):
    if t < M_CAI:                                                      # cambaleia sobre os cascos plantados; a cabeca cai e fica baixa
        r = {}; ks = janela(t, 0.0, M_CAI, 0.25, 0.35); kh = suave(t / 0.5); bl_ = math.sin(2 * math.pi * t / 0.9)
        r["Raiz"] = [(Y, R(4) * bl_ * ks)]; r["Pescoco"] = [(X, R(14) * kh), (Z, R(6) * math.sin(2 * math.pi * t / 0.9 - 0.6) * ks)]
        r["Cabeca"] = [(X, R(4) * kh)]; r["Mandibula"] = [(X, R(4) * kh)]
        return r, soma_repouso(r, V((0.05 * bl_ * ks, 0, -0.10 * kh)), 1.0), {}, {"apoio": {k_: True for k_ in PATAS}}
    if t < M_ROLA0:                                                    # desaba: Deitar (4 s) em 2,4 s, cabeca baixa e sem erguer
        tt = DUR_DEITAR * (t - M_CAI) / M_DEIT; r, raiz, pes, ext = c_deitar(tt); hk = 1 - suave(tt / 0.6)
        r["Pescoco"] = r["Pescoco"] + [(X, R(14) * hk)]; r["Cabeca"] = r["Cabeca"] + [(X, R(4) * hk)]; r["Mandibula"] = r.get("Mandibula", []) + [(X, R(4) * hk)]
        _cabeca_solta(r, suave((tt - 2.7) / 1.0)); return r, raiz + V((0, 0, -0.10 * hk)), pes, ext
    r = {}; pes = {}; ext = {"rot_pe": {}, "apoio": {}, "polo": {}}; pose_deitado_final(r, pes, ext); _cabeca_solta(r, 1.0)
    u = min(1.0, (t - M_ROLA0) / M_TOMBA); va = u * u                  # tomba acelerando (gravidade) e para no chao
    imp = janela(t, M_ROLA0 + M_TOMBA - 0.05, M_ROLA0 + M_TOMBA + 0.35, 0.06, 0.28)
    roll = DEIT_ROLL + (MORTE_LADO - DEIT_ROLL) * va
    r["Raiz"] = [(X, DEIT_PITCH * (1 - 0.6 * va)), (Y, roll)]
    for k_ in PATAS:                                                   # patas soltam da dobra (as de cima abrem mais)
        cima = k_.endswith("D")
        for b_ in CADEIA[k_]: ext["fk_rot"][b_] = FK_DOBRA.get(b_, 0.0) * (1 - (MORTE_ABRE if cima else 0.6 * MORTE_ABRE) * va)
    sus = janela(t, 4.0, 4.7, 0.25, 0.4)                               # ultimo suspiro
    r["Coluna1"] = r.get("Coluna1", []) + [(X, R(1.2) * sus)]; r["Coluna2"] = r.get("Coluna2", []) + [(X, R(-1.5) * sus)]
    r["Pescoco"] = r["Pescoco"] + [(Y, -MORTE_GIRO * (roll - DEIT_ROLL))]
    r["Pescoco2"] = r.get("Pescoco2", []) + [(Y, -0.1 * (roll - DEIT_ROLL))]; r["Cabeca"] = r["Cabeca"] + [(Y, -0.15 * (roll - DEIT_ROLL))]
    r["Mandibula"] = [(X, R(5) * va)]
    ext["assentar"] = (-0.15, min(1.0, 5.0 * va), "tronco")
    return r, V((0, 0, DEIT_DZ - 0.06 * imp)), pes, ext
CLIPES.update({"Ameaca": (c_ameaca, DUR_AMEACA, False, 0.0, None, 0.0), "Chifrada": (c_chifrada, DUR_CHIFRADA, False, 0.0, None, 0.0),
               "ReacaoGolpe": (c_reacao_golpe, DUR_REACAO, False, 0.0, None, 0.0), "Investida": (c_investida, T_GAL, True, V_GAL, None, 0.0),
               "ImpactoInvestida": (c_impacto_investida, DUR_IMP, False, 0.0, lambda t: V_GAL * k_imp(t), 0.0),
               "Morte": (c_morte, DUR_MORTE, False, 0.0, None, 0.0)})
