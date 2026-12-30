# ================================================================== LOTE 4 (11/11/2026): realismo + VIVENCIA, por referencias de bisoes reais
# Pedido do usuario: "Revise todas as animacoes e procure por referencias de bufalos reais na natureza ... animacoes de vivencia".
# Carregado por exec() dentro de 60_clipes.py quando BUFALO_L4=1 (sem a variavel, os clipes aprovados saem identicos).
# Fontes (resumo em LEIA-ME, secao "Lote 4"): NPS/DOI (cauda pendurada = calmo; erguida = corrida/carga/ameaca), Canadian Bison
# Association (cauda erguida e rigida no trote/corrida/estouro), NPS Yellowstone (varrer a cabeca de lado; espojar), relatos de
# espojamento (raspa o chao, se joga de lado, chuta, rola em parte de costas, levanta e sacode a poeira), Coppedge & Shaw 1997
# (esfregar/chifrar arvores), estudo de 1967 (lingua junta o capim, puxao para tras e para o lado; alterna ruminar em pe e deitado).
# Os movimentos sao recriados por principio (nao ha copia de video/imagem). Duracoes/amplitudes = [PROPOSTA].
L4_REV = {}                                       # revisoes dos clipes existentes (nome -> funcao nova)
def cauda_nivel(r, nivel, onda_=0.0):
    """cauda: 0 pendurada (calmo), ~0,5 horizontal (alerta/trote), 1 erguida e rigida (corrida/estouro); +X ergue (medido)"""
    if nivel <= 1e-4 and abs(onda_) < 1e-6: return
    for c, a in (("Cauda1", 72), ("Cauda2", 22), ("Cauda3", -6), ("Cauda4", -10)):
        r[c] = r.get(c, []) + [(X, R(a) * nivel)]
def _com_cauda(fn, nivel_fn, amort=True):
    def f(t):
        r, raiz, pes, ext = fn(t); n = nivel_fn(t)
        if amort:                                                       # cauda erguida balanca menos (fica rigida)
            for c in ("Cauda1", "Cauda2", "Cauda3", "Cauda4"):
                if c in r: r[c] = [(e, a * (1 - 0.6 * n)) if e is Z else (e, a) for e, a in r[c]]
        cauda_nivel(r, n); return r, raiz, pes, ext
    return f
# ---- revisoes: cauda por marcha (trote meio erguida, corrida/arrancada erguida, frenagem baixando, susto alerta)
L4_REV["Trote"] = _com_cauda(c_trote, lambda t: 0.40)
L4_REV["Corrida"] = _com_cauda(c_corrida, lambda t: 0.90)
L4_REV["Arrancada"] = _com_cauda(c_arrancada, lambda t: 0.90 * k_arr(t))
_fre_cauda = _com_cauda(c_frenagem, lambda t: 0.90 * k_fre(t))
def c_frenagem_l4(t):
    """frenagem termina no quadro 0 do Repouso (a L2 terminava na pose neutra: 2,1 graus de emenda)"""
    r, raiz, pes, ext = _fre_cauda(t); return r, soma_repouso(r, raiz, suave((t - (DUR_FRE - 0.6)) / 0.6)), pes, ext
L4_REV["Frenagem"] = c_frenagem_l4
L4_REV["Susto"] = _com_cauda(c_susto, lambda t: 0.55 * suave(t / 0.25) * (1 - suave((t - 0.6) / 0.9)))
# ---- Repouso: rumina em pe (mandibula de lado, em surtos) e espanta mosca com a cauda; tudo zero em t = 0 e periodico em 10 s
def _rumina(t, T, ciclos, amp_z, amp_x, surtos=None):
    """mastigacao de ruminacao: lateral (Z) + abre pouco (X); 'ciclos' inteiro por T (loop fechado)"""
    w = 1.0 if surtos is None else surtos(t)
    ph = 2 * math.pi * ciclos * t / T
    return [(Z, R(amp_z) * math.sin(ph) * w), (X, R(amp_x) * (0.5 - 0.5 * math.cos(ph)) * w)]
def c_repouso_l4(t):
    r, raiz, pes, ext = c_repouso(t)
    bout = lambda x: janela(x, 1.0, 5.6, 0.6, 0.6)                    # um surto de ruminacao por loop
    r["Mandibula"] = r.get("Mandibula", []) + _rumina(t, 10.0, 14, 3.0, 2.0, bout)
    for t0, sg in ((6.6, 1), (8.4, -1)):                              # dois golpes de cauda (moscas), amortecidos
        w = janela(t, t0, t0 + 1.0, 0.08, 0.6)
        for i, c in enumerate(("Cauda1", "Cauda2", "Cauda3", "Cauda4")):
            r[c] = r.get(c, []) + [(Z, sg * R(14 + 6 * i) * math.sin(2 * math.pi * 2.2 * (t - t0 - 0.03 * i)) * w)]
    return r, raiz, pes, ext
L4_REV["Repouso"] = c_repouso_l4
def c_deitado_l4(t):
    """deitado RUMINANDO (bisoes alternam ruminar em pe e deitados): 8 ciclos laterais por loop de 6 s (1,33 Hz)"""
    r, raiz, pes, ext = c_deitado(t)
    r["Mandibula"] = [(e, a) for e, a in r.get("Mandibula", [])] + _rumina(t, 6.0, 8, 3.2, 2.2)
    return r, raiz, pes, ext
L4_REV["Deitado"] = c_deitado_l4
# ------------------------------------------------------------------ VIVENCIA (clipes novos)
def _raspa(t, t0, golpes=3, per=0.62, lado="QuartelaE"):
    """casco dianteiro raspa o chao: sobe para a frente, desce e ARRASTA para tras no chao (cava), repete"""
    u = (t - t0) / per
    if u < 0 or u >= golpes: return V((0, 0, 0)), 0.0, True
    f = u - math.floor(u)
    if f < 0.45:                                                       # vai a frente e sobe
        s = suave(f / 0.45); return V((0, -0.9 * s + 0.6 * (1 - s), 0.75 * math.sin(math.pi * s))), R(30) * math.sin(math.pi * s), False
    s = suave((f - 0.45) / 0.55); return V((0, -0.9 + 1.5 * s, 0.02)), R(-8) * math.sin(math.pi * s), False   # arrasta para tras
def c_raspar(t):
    """RasparCasco (3,4 s): sinal de alerta/irritacao e preparo do espojar; peso nas outras 3 patas, cabeca baixa, cauda meio erguida"""
    r = {}; pes = {}; ext = {"rot_pe": {}, "apoio": {k: True for k in PATAS}}
    k = janela(t, 0.0, 3.4, 0.35, 0.5)
    d, rot, apo = _raspa(t, 0.45, 3, 0.66)
    entra = suave((t - 0.25) / 0.2) * (1 - suave((t - 2.43) / 0.25))   # entra/sai do primeiro/ultimo golpe sem salto
    pes["QuartelaE"] = d * entra; ext["rot_pe"]["QuartelaE"] = rot * entra; ext["apoio"]["QuartelaE"] = apo or entra < 0.02
    r["Raiz"] = [(Y, R(-1.5) * k)]; r["Pelve"] = [(X, R(-1.5) * k)]
    r["Pescoco"] = [(X, R(14) * k), (Z, R(-6) * k)]; r["Pescoco2"] = [(X, R(6) * k)]; r["Cabeca"] = [(X, R(4) * k)]
    r["Barba"] = [(Y, R(6) * math.sin(2 * math.pi * 1.5 * t) * k)]
    cauda_nivel(r, 0.45 * k)
    return r, soma_repouso(r, V((-0.12 * k, 0.15 * k, -0.06 * k)), 1.0), pes, ext
def c_bramido(t):
    """Bramido (3,4 s): inspira (corcova sobe), estica a cabeca para a frente e um pouco para baixo, boca bem aberta com tremor
    e contracao da barriga; cauda erguida em 'ponto de interrogacao' (desafio); volta"""
    r = {}; ins = janela(t, 0.0, 1.0, 0.4, 0.3); b = janela(t, 0.8, 2.8, 0.25, 0.5)
    tre = R(1.2) * math.sin(2 * math.pi * 9 * t) * b
    r["Coluna2"] = [(X, R(-2.5) * ins + R(3.5) * b)]; r["Coluna1"] = [(X, R(2.0) * b)]; r["Corcova"] = [(X, R(-2.0) * ins + R(2.5) * b)]
    r["Pescoco"] = [(X, R(4) * ins + R(-8) * b + tre)]; r["Pescoco2"] = [(X, R(-10) * b)]; r["Cabeca"] = [(X, R(-14) * b + tre)]
    r["Mandibula"] = [(X, R(24) * b + 2 * tre)]; r["Barba"] = [(X, R(-10) * b + 3 * tre)]
    for c, a in (("Cauda1", 60), ("Cauda2", 20), ("Cauda3", -35), ("Cauda4", -40)):   # interrogacao
        r[c] = [(X, R(a) * janela(t, 0.6, 3.1, 0.35, 0.5))]
    return r, soma_repouso(r, V((0, 0.10 * ins - 0.15 * b, 0.06 * ins - 0.10 * b)), 1.0), {}, {"apoio": {k: True for k in PATAS}}
def c_cocar_chifres(t):
    """CocarChifres (4,6 s): esfrega chifres e testa num tronco ao lado (esfregar/chifrar arvores); cabeca baixa e de lado,
    esfrega para cima/baixo e de lado, o corpo empurra; cascos plantados"""
    r = {}; k = janela(t, 0.0, 4.6, 0.6, 0.7); e = math.sin(2 * math.pi * 1.1 * (t - 0.6)) * janela(t, 0.6, 4.0, 0.3, 0.4)
    r["Pescoco"] = [(X, R(16) * k + R(6) * e), (Z, R(22) * k)]; r["Pescoco2"] = [(X, R(6) * k), (Z, R(10) * k + R(4) * e)]
    r["Cabeca"] = [(X, R(6) * k - R(5) * e), (Y, R(14) * k + R(6) * e)]
    r["Raiz"] = [(Y, R(2.0) * k + R(0.8) * e)]; r["Coluna3"] = [(Z, R(4) * k)]
    r["Corcova"] = [(Y, R(2.5) * e)]; r["Barba"] = [(Y, R(8) * e)]
    for i, c in enumerate(("Cauda1", "Cauda2", "Cauda3", "Cauda4")): r[c] = [(Z, R(4 + 2 * i) * math.sin(2 * math.pi * 0.8 * t) * k)]
    return r, soma_repouso(r, V((0.10 * k + 0.08 * e, -0.10 * k, -0.05 * k)), 1.0), {}, {"apoio": {k_: True for k_ in PATAS}}
T_PA, L_PA, AP_PA, ALT_PA = 2.4, 1.4, 0.76, 0.40
V_PA = L_PA / (AP_PA * T_PA); PERF_PA = Perfil(lambda t: V_PA)
def c_pastar_andando(t):
    """PastarAndando (loop 2,4 s): anda devagar comendo (bisoes andam quilometros por dia pastando): passos curtos, cabeca no
    capim, puxoes para tras e para o lado, varre a cabeca de lado"""
    r, raiz, _p, _e = c_pastar((t / T_PA) * 4.0)                       # um loop de Pastar (4 s) por passada: fecha o loop
    pes = {}; ext = {"rot_pe": {}, "apoio": {}}
    for k_, fase in FASE_ANDAR.items():
        d, uu = passo_var(t, fase, T_PA, AP_PA, ALT_PA, L_PA, PERF_PA); pes[k_] = d
        ext["rot_pe"][k_] = rola_casco(uu, ALT_PA) * 0.7; ext["apoio"][k_] = uu == 0
    u = t / T_PA
    r["Pescoco"] = [(e, a) for e, a in r["Pescoco"] if e is not Z] + [(Z, R(9) * math.sin(2 * math.pi * u))]   # varre de lado
    r["Pelve"] = r.get("Pelve", []) + [(Y, R(1.6) * math.sin(2 * math.pi * u))]
    return r, raiz + V((0.04 * math.sin(2 * math.pi * u), 0, 0.03 * math.cos(4 * math.pi * u))), pes, ext
DUR_BEBER = 6.0
def c_beber(t):
    """Beber (6 s): abre um pouco as dianteiras, desce o focinho ate a agua (nivel do chao), suga em goles (mandibula curta e
    garganta) e volta ao repouso"""
    k = suave((t - 0.2) / 1.1) * (1 - suave((t - 4.6) / 1.2)); a = janela(t, 0.25, 1.05, 0.2, 0.2); b = janela(t, 4.7, 5.5, 0.2, 0.2)
    r, raiz, _p, _e = escala_pose(c_pastar(0.0), k)
    r["Raiz"] = [(X, PASTA_PITCH * k + R(1.6) * k)]
    pes = {}; ext = {"rot_pe": {}, "apoio": {k_: True for k_ in PATAS}}
    for k_, sx, ti, tf in (("QuartelaE", 1, 0.25, 1.05), ("QuartelaD", -1, 0.55, 1.35)):   # dianteiras abrem em passos, com arco
        ui = min(1, max(0, (t - ti) / (tf - ti))); uo = min(1, max(0, (t - 4.7 - (ti - 0.25)) / (tf - ti)))
        s = suave(ui) * (1 - suave(uo)); h = 0.35 * (math.sin(math.pi * ui) if 0 < ui < 1 else 0) + 0.35 * (math.sin(math.pi * uo) if 0 < uo < 1 else 0)
        pes[k_] = V((0.55 * sx, -0.25, 0)) * s + V((0, 0, h)); ext["apoio"][k_] = h <= 1e-4
    gole = max(0.0, math.sin(2 * math.pi * 1.6 * t)) ** 2 * janela(t, 1.4, 4.6, 0.3, 0.3)
    r["Mandibula"] = [(X, R(3) * gole)]; r["Pescoco2"] = r.get("Pescoco2", []) + [(X, R(-1.5) * gole)]
    r["Cabeca"] = r.get("Cabeca", []) + [(X, R(3) * k)]
    return r, soma_repouso(r, raiz + V((0, 0, -0.12 * k)), 1 - k), pes, ext
# ---- ESPOJAR: raspa, deita, rola de lado e chuta, rola em parte de costas, volta, levanta e sacode a poeira
# ---- ESPOJAR r3 (11/11, "deixe mais realista"): raspa o chao -> SE JOGA (a descida acelera no fim e o corpo assenta com impacto) ->
# de lado, balanca de um lado para o outro de forma irregular, esfregando ombro/corcova/pescoco/cabeca na terra, com pausa no meio;
# as patas de CIMA pedalam no ar, as de baixo quase paradas -> levanta com vigor (traseiras primeiro) -> sacode a poeira.
# Rolagem limitada (decisao do usuario: reduzir; 90/116 esticava o ventre 2x): base de lado 66, balanca +-12 (54-78).
E_RASPA, E_DEITA, E_ROLA0, E_ROLA1, E_VOLTA, E_LEV, E_SAC = 0.0, 2.2, 4.8, 5.6, 9.8, 10.6, 13.8
DUR_ESPOJAR = E_SAC + 1.8
KICK = float(os.environ.get("BUFALO_KICK", "1.0"))
ROLA_LADO, ROLA_BALANCO = R(66), R(12)
def _esfrega(t):                                                       # surtos de esfregar (com pausa entre 7,0 e 7,8)
    return janela(t, E_ROLA1, 7.1, 0.4, 0.5) + janela(t, 7.7, E_VOLTA, 0.5, 0.5)
def c_espojar(t):
    if t < E_DEITA:                                                    # raspa o chao (3 golpes rapidos) com a cabeca baixa
        r, raiz, pes, ext = c_raspar(min(t * 3.4 / E_DEITA, 3.4)); return r, raiz, pes, ext
    if t < E_ROLA0:                                                    # SE JOGA: a descida acelera no fim (tempo do Deitar em u^1,35)
        u = (t - E_DEITA) / (E_ROLA0 - E_DEITA); r, raiz, pes, ext = c_deitar(DUR_DEITAR * u ** 1.35)
        return r, raiz + V((0, 0, -0.07 * janela(t, E_ROLA0 - 0.25, E_ROLA0 + 0.05, 0.12, 0.2))), pes, ext   # impacto
    if t >= E_SAC: return c_sacudir(t - E_SAC)
    if t >= E_LEV: return c_levantar(min(DUR_LEVANTAR, (t - E_LEV) * DUR_LEVANTAR / (E_SAC - E_LEV)))   # levanta mais rapido (3,2 s)
    r = {}; pes = {}; ext = {"rot_pe": {}, "apoio": {}, "polo": {}}; pose_deitado_final(r, pes, ext)
    va = suave((t - E_ROLA0) / (E_ROLA1 - E_ROLA0)) * (1 - suave((t - E_VOLTA) / (E_LEV - E_VOLTA)))
    es = _esfrega(t)
    bal = (0.62 * math.sin(2 * math.pi * (t - E_ROLA1) / 1.55) + 0.38 * math.sin(2 * math.pi * (t - E_ROLA1) / 0.93 + 1.3)) * es   # irregular
    roll = DEIT_ROLL + (ROLA_LADO - DEIT_ROLL) * va + ROLA_BALANCO * bal
    r["Raiz"] = [(X, DEIT_PITCH * (1 - 0.6 * va)), (Y, roll), (Z, R(3) * bal)]          # gira um pouco no chao ao esfregar
    # patas: as de CIMA (D) pedalam no ar, fora de fase; as de baixo (E) quase paradas; pausa junto com o esfregar
    ab = va * janela(t, E_ROLA0, E_VOLTA + 0.4, 0.4, 0.6)
    for k_ in PATAS:
        fase = {"QuartelaE": 0.0, "QuartelaD": 0.30, "QuartelaTrasE": 0.5, "QuartelaTrasD": 0.80}[k_]
        cima = k_.endswith("D"); per = 0.78 if cima else 1.1
        ch = math.sin(2 * math.pi * ((t - E_ROLA0) / per + fase)) * janela(t, E_ROLA0 + 0.3, E_VOLTA, 0.3, 0.4) * (0.35 + 0.65 * es)
        amp = (1.45 if cima else 0.40) * KICK
        for i, b_ in enumerate(CADEIA[k_]):
            base = FK_DOBRA.get(b_, 0.0) * (1 - (0.45 if cima else 0.30) * ab)
            ext["fk_rot"][b_] = base + amp * R((14, 12, 9, 6)[i]) * ch * (1 if PATAS[k_][0] == "dian" else -1)
    # ombro, corcova e pescoco esfregam na terra (torcao curta e rapida); cabeca: contra-giro longitudinal (versao C: 0,78 + 0,2),
    # que afrouxa um pouco nos surtos para a cara e o pescoco descerem rente ao chao
    tor = math.sin(2 * math.pi * 2.1 * t) * es
    r["Coluna3"] = r.get("Coluna3", []) + [(Y, R(4) * tor)]; r["Corcova"] = r.get("Corcova", []) + [(Y, R(5) * tor), (X, R(2) * bal)]
    giro = float(os.environ.get("BUFALO_PESC_GIRO", "0.78")) - 0.05 * es        # 0,10 encostava a cara -0,32 no chao
    r["Pescoco"] = r.get("Pescoco", []) + [(Y, -giro * (roll - DEIT_ROLL)), (Z, R(12) * bal + R(5) * tor)]
    r["Pescoco2"] = r.get("Pescoco2", []) + [(Y, -0.2 * (roll - DEIT_ROLL))]
    r["Cabeca"] = r.get("Cabeca", []) + [(Y, -0.3 * (roll - DEIT_ROLL)), (Z, R(6) * tor)]
    for i, c in enumerate(("Cauda1", "Cauda2", "Cauda3", "Cauda4")): r[c] = r.get(c, []) + [(Z, R(14 + 6 * i) * math.sin(2 * math.pi * (t / 0.7 - 0.08 * i)) * (0.4 + 0.6 * es))]
    ext["assentar"] = (-0.15, min(1.0, 5.0 * va), "tronco")
    return r, V((0, 0, DEIT_DZ)), pes, ext
CLIPES.update({"Repouso": (L4_REV["Repouso"], 10.0, True, 0.0, None, 0.0), "Deitado": (L4_REV["Deitado"], 6.0, True, 0.0, None, 0.0),
               "Trote": (L4_REV["Trote"], T_TRO, True, V_TRO, None, 0.0), "Corrida": (L4_REV["Corrida"], T_GAL, True, V_GAL, None, 0.0),
               "Arrancada": (L4_REV["Arrancada"], DUR_ARR, False, 0.0, lambda t: V_GAL * k_arr(t), 0.0),
               "Frenagem": (L4_REV["Frenagem"], DUR_FRE, False, 0.0, lambda t: V_GAL * k_fre(t), 0.0),
               "Susto": (L4_REV["Susto"], 1.6, False, 0.0, None, 0.0),
               "RasparCasco": (c_raspar, 3.4, False, 0.0, None, 0.0), "Bramido": (c_bramido, 3.4, False, 0.0, None, 0.0),
               "CocarChifres": (c_cocar_chifres, 4.6, False, 0.0, None, 0.0), "PastarAndando": (c_pastar_andando, T_PA, True, V_PA, None, 0.0),
               "Beber": (c_beber, DUR_BEBER, False, 0.0, None, 0.0), "Espojar": (c_espojar, DUR_ESPOJAR, False, 0.0, None, 0.0)})
