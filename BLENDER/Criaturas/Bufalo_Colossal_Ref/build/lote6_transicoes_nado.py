# ================================================================== LOTE 6 (12/11/2026): TRANSICOES DE MARCHA + NADO
# Pedido do usuario: "Adicione transicoes de marcha e nado." Carregado por exec() em 60_clipes.py com BUFALO_L6=1 (depois do L4).
# Nada aqui altera os clipes aprovados; so acrescenta clipes novos. Duracoes, velocidades e linha d'agua = [PROPOSTA].
# ---------------------------------------------------------------- TRANSICOES
# Passada generalizada: fase acumulada PHI(t) = integral de 1/T(t); cada pata tem fase p_k = PHI + f_k(t) (f_k vai da marcha A para a B).
# Apoio amarrado ao deslocamento S(t) (como passo_var): no apoio o casco fica parado no MUNDO. O ponto de pouso de cada passada usa o
# comprimento L do momento em que a pata SAI do chao (o pouso de um ciclo e o fim do balanco anterior: sem salto). Com parametros
# constantes reproduz exatamente passo_var + CENTRO (as marchas aprovadas). Inicio = quadro 0 da marcha A; fim = quadro 0 da marcha B
# (a fase termina num ciclo inteiro e a marcha B fica constante no ultimo (2 - apoio) ciclo, o que alcanca o historico de todas as patas).
GAITS = {"Repouso": dict(T=T_AND, ap=AP_AND, alt=0.0, v=0.0, fase=FASE_ANDAR, C=0.0, body=lambda ph: L4_REV["Repouso"](0.0)),
         "Andar": dict(T=T_AND, ap=AP_AND, alt=ALT_AND, v=V_AND, fase=FASE_ANDAR, C=0.0, body=lambda ph: c_andar(ph * T_AND)),
         "Trote": dict(T=T_TRO, ap=AP_TRO, alt=ALT_TRO, v=V_TRO, fase=FASE_TROTE, C=1.0, body=lambda ph: L4_REV["Trote"](ph * T_TRO)),
         "Corrida": dict(T=T_GAL, ap=AP_GAL, alt=ALT_GAL, v=V_GAL, fase=FASE_GALOPE, C=1.0, body=lambda ph: L4_REV["Corrida"](ph * T_GAL))}
class Transicao:
    def __init__(s, A, B, Db, dip=0.0):
        s.dip = dip
        s.A, s.B = GAITS[A], GAITS[B]; gA, gB = s.A, s.B; s.rep_ini = A == "Repouso"; s.rep_fim = B == "Repouso"
        if s.rep_fim:                                                   # parar: a altura do passo cai DEPOIS do comprimento (ultimos
            s.Db = Db; s.Dalt = 1.6 * Db; s.D = s.Dalt + (1 - gA["ap"]) * gA["T"] + 0.25   # passos corretivos ainda levantam o casco)
        else:
            s.Db = Db; s.Dalt = 0.6 * Db if s.rep_ini else Db           # partir: a pata ja levanta antes de alongar
            hB = (2 - gB["ap"]) * gB["T"]; ss_ = np.linspace(0, 1, 2001)
            M = float(np.mean(1.0 / (gA["T"] + (gB["T"] - gA["T"]) * np.array([suave(x) for x in ss_]))))
            N = math.ceil(Db * M + hB / gB["T"]); TB = gB["T"]
            if abs(M - 1 / TB) < 1e-9: s.Db = Db; s.D = N * TB                 # mesmo periodo: duracao = N ciclos (quadros inteiros)
            else:                                                              # duracao em quadros inteiros e fase final inteira:
                D0 = (N - hB / TB) / M + hB                                     # Db*M + (D - Db)/TB = N; arredonda D para o quadro na
                for D_ in (math.floor(D0 * FPS) / FPS, math.ceil(D0 * FPS) / FPS):   # direcao que mantem o ultimo trecho >= hB
                    Db_ = (N - D_ / TB) / (M - 1 / TB)
                    if Db_ > 0.3 and D_ - Db_ >= hB - 1e-6: s.D, s.Db = D_, Db_; break
            assert s.D - s.Db >= hB - 1e-6, (A, B, s.D, s.Db, hB)
            s.Dalt = 0.6 * s.Db if s.rep_ini else s.Db
        s.fB = {k: gB["fase"][k] + round(gA["fase"][k] - gB["fase"][k]) for k in PATAS}
        dt = 1 / 600; s.ts = np.arange(-4.0, s.D + 4.0, dt); w = np.array([s.w(t) for t in s.ts])
        T = gA["T"] + (gB["T"] - gA["T"]) * w; v = gA["v"] + (gB["v"] - gA["v"]) * w
        i0 = int(round(4.0 / dt)); phi = np.concatenate([[0.0], np.cumsum(dt / T[:-1])]); s.phi = phi - phi[i0]
        S = np.concatenate([[0.0], np.cumsum(v[:-1] * dt)]); s.S = S - S[i0]
        if not s.rep_fim:                                               # fase final EXATAMENTE inteira (a integracao numerica deixava
            pD = float(np.interp(s.D, s.ts, s.phi)); s.phi = s.phi * (round(pD) / pD)   # 0,0004 ciclo: a dianteira esticada mudava 3,5 graus)
        s.pk = {k: s.phi + gA["fase"][k] + (s.fB[k] - gA["fase"][k]) * w for k in PATAS}
    def w(s, t): return suave(t / s.Db)
    def wa(s, t): return suave(t / s.Dalt)
    def par(s, nome, t, wf=None):
        ww = (wf or s.w)(t)
        if nome == "ap" and not (s.rep_ini or s.rep_fim):              # comprimento de passada interpolado (L = v*ap*T interpolado
            LA = s.A["v"] * s.A["ap"] * s.A["T"]; LB = s.B["v"] * s.B["ap"] * s.B["T"]   # termo a termo passava dos dois extremos:
            return (LA + (LB - LA) * ww) / (s.par("v", t) * s.par("T", t))              # a dianteira saia do alcance)
        return s.A[nome] + (s.B[nome] - s.A[nome]) * ww
    def v(s, t): return s.par("v", t)
    def L(s, t): return s.par("v", t) * s.par("ap", t) * s.par("T", t)
    def C(s, k, t): return CENTRO[k] * s.par("C", t)
    def Sx(s, t): return float(np.interp(t, s.ts, s.S))
    def pouso(s, k, tof, n):
        """posicao de pouso (no corpo) do ciclo n: centra o APOIO que vem (meio deslocamento de S durante o apoio para cada lado),
        mais o CENTRO do momento em que a pata saiu do chao no ciclo anterior. Em regime = -L/2 + CENTRO (passo_var)."""
        t_td = tof(n); t_lo = tof(n + s.par("ap", t_td)); tp = tof(n - 1); t_lp = tof(n - 1 + s.par("ap", tp))
        if t_lp < 0:                                                    # pouso decidido antes do quadro 0: o da marcha A (o quadro 0
            return -s.A["v"] * s.A["ap"] * s.A["T"] / 2 + CENTRO[k] * s.A["C"], t_td, t_lo   # fica igual ao quadro 0 da marcha A)
        return -(s.Sx(t_lo) - s.Sx(t_td)) / 2 + s.C(k, t_lp), t_td, t_lo
    def pernas(s, t, pes, ext):
        for k in PATAS:
            pk = s.pk[k]; tof = lambda q: float(np.interp(q, pk, s.ts)); p = float(np.interp(t, s.ts, pk)); n = math.floor(p); fr = p - n
            y_land, t_td, t_lo = s.pouso(k, tof, n); apc = s.par("ap", t_td)
            if fr < apc:
                pes[k] = V((0, y_land + s.Sx(t) - s.Sx(t_td), 0)); ext["rot_pe"][k] = 0.0; ext["apoio"][k] = True
            else:
                y0 = y_land + s.Sx(t_lo) - s.Sx(t_td); y1 = s.pouso(k, tof, n + 1)[0]
                u = (fr - apc) / (1 - apc); alt = s.par("alt", t_lo, s.wa)
                pes[k] = V((0, y0 + (y1 - y0) * suave(u), alt * math.sin(math.pi * u) ** 0.8))
                ext["rot_pe"][k] = rola_casco(u, alt) * min(1.0, alt / 0.35); ext["apoio"][k] = u < 1e-3   # u = 0: ainda no chao (como passo_var)
    def __call__(s, t):
        pes = {}; ext = {"rot_pe": {}, "apoio": {}}; s.pernas(t, pes, ext); ph = float(np.interp(t, s.ts, s.phi)); w = s.w(t)
        rA, zA, _p, _e = s.A["body"](ph); rB, zB, _p, _e = s.B["body"](ph); r = {}
        for n_ in set(rA) | set(rB):
            r[n_] = [(e, a * (1 - w)) for e, a in rA.get(n_, [])] + [(e, a * w) for e, a in rB.get(n_, [])]
        return r, zA.lerp(zB, w) + V((0, 0, -s.dip * 4 * w * (1 - w))), pes, ext   # no meio da troca o corpo baixa um pouco (alcance)
TRANS = {"RepousoParaAndar": Transicao("Repouso", "Andar", 1.6), "AndarParaRepouso": Transicao("Andar", "Repouso", 1.6),
         "AndarParaTrote": Transicao("Andar", "Trote", 1.6, 0.2), "TroteParaAndar": Transicao("Trote", "Andar", 1.6, 0.2),
         "TroteParaCorrida": Transicao("Trote", "Corrida", 1.2, float(os.environ.get("BUFALO_DIP", "0.2"))), "CorridaParaTrote": Transicao("Corrida", "Trote", 1.2, 0.2)}
for nm_, tr_ in TRANS.items():
    print("TRANSICAO", nm_, "duracao", round(tr_.D, 3), "fase_fim", round(float(np.interp(tr_.D, tr_.ts, tr_.phi)), 4))
    CLIPES[nm_] = (tr_, round(tr_.D * FPS) / FPS, False, 0.0, tr_.v, 0.0)   # D ja em quadros inteiros (exceto parar: livre)
# ---------------------------------------------------------------- NADO
# Bisao nada bem: corpo quase todo submerso, so a corcova, o alto do dorso e a cabeca (focinho erguido) fora d'agua; as patas remam
# em diagonal (como um trote) sem tocar o fundo: dianteira vai a frente dobrada e empurra para tras esticada; cauda boia para tras.
# LINHA D'AGUA [PROPOSTA]: Z_AGUA studs acima do "chao" do clipe (o chao do clipe nao existe na agua: o jogo segura o bufalo de modo
# que a superficie fique a Z_AGUA acima da base do modelo). Sem translacao de raiz (o jogo controla a profundidade).
NADO_SOBE = 1.0                                                     # corpo boia 1 stud acima da pose em pe (patas livres)
Z_AGUA = float(os.environ.get("BUFALO_Z_AGUA", "11.5"))
T_NADO, V_NADO = 1.3, 3.0
T_NPAR = 1.8
FASE_NADO = {"QuartelaTrasE": 0.0, "QuartelaD": 0.0, "QuartelaTrasD": 0.5, "QuartelaE": 0.5}     # diagonais, como o trote
def _remada(k_, u, amp=1.0):
    """pata remando: u 0 = a frente; 0..0,55 empurra para tras (baixa, esticada); 0,55..1 recolhe dobrada e volta a frente"""
    dian = PATAS[k_][0] == "dian"; A_, H_, z0 = (1.35, 1.5, 0.9) if dian else (1.1, 1.1, 0.8); cen = -0.45 if dian else 0.2
    if u < 0.55:
        s_ = suave(u / 0.55); y = -A_ + 2 * A_ * s_; z = z0 - 0.35 * math.sin(math.pi * s_); rot = R(-8) * math.sin(math.pi * s_)
    else:
        s_ = (u - 0.55) / 0.45; y = A_ - 2 * A_ * suave(s_); z = z0 + H_ * math.sin(math.pi * s_) ** 0.9; rot = R(55) * math.sin(math.pi * s_)
    return V((0, cen + y * amp, z0 + (z - z0) * amp)), rot * amp
_e = lambda n, d: float(os.environ.get(n, d))                      # cabeca fora d'agua (pedido 12/11): pescoco/cabeca/inclinacao
NADO_PESC, NADO_P2, NADO_CAB, NADO_PITCH = _e("BUFALO_NADO_PESC", "-45"), _e("BUFALO_NADO_P2", "-14"), _e("BUFALO_NADO_CAB", "32"), _e("BUFALO_NADO_PITCH", "-13")
def _nado(t, T, amp, pitch, pesc):
    r = {}; pes = {}; ext = {"rot_pe": {}, "apoio": {k_: False for k_ in PATAS}}; u = t / T
    b2 = math.cos(4 * math.pi * u); sw = math.sin(2 * math.pi * u); th = R(pitch) + R(1.2) * b2; sob = V((0, 0, NADO_SOBE + 0.08 * b2))
    piv = PIVO + sob + V((0, 0, BASE_Z)); rx = Matrix.Rotation(th, 3, X)   # aplicar() soma BASE_Z a raiz
    for k_, f in FASE_NADO.items():                                     # remada no referencial do CORPO (inclinado e elevado):
        d_, rot_ = _remada(k_, (u + f) % 1.0, amp)                      # sem isso a frente erguida deixava a dianteira sem alcance
        alvo = piv + rx @ (REP[k_] + d_ - PIVO); pes[k_] = alvo - REP[k_]; ext["rot_pe"][k_] = rot_ + th
    r["Raiz"] = [(X, th), (Y, R(1.5) * sw)]
    r["Pelve"] = [(Y, R(2.0) * sw)]; r["Coluna3"] = [(Y, R(-1.5) * sw)]; r["Corcova"] = [(X, R(1.5) * math.cos(4 * math.pi * (u - 0.1)))]
    r["Pescoco"] = [(X, R(pesc) + R(1.5) * math.cos(4 * math.pi * (u - 0.15)))]; r["Pescoco2"] = [(X, R(NADO_P2))]
    r["Cabeca"] = [(X, R(NADO_CAB) - R(1.0) * b2)]
    r["Mandibula"] = [(X, R(2.5) * max(0.0, math.sin(2 * math.pi * u)))]                    # respira pela boca no esforco
    r["Barba"] = [(X, R(-10) + R(4) * math.cos(4 * math.pi * (u - 0.3)))]                  # barba molhada boiando para tras
    for i, c in enumerate(("Cauda1", "Cauda2", "Cauda3", "Cauda4")): r[c] = [(Z, R(5 + 3 * i) * math.sin(2 * math.pi * (u - 0.12 * (i + 1))))]
    cauda_nivel(r, 0.45)
    for lado in "ED": r["Escapula" + lado] = [(X, R(7) * math.cos(2 * math.pi * ((u + FASE_NADO["Quartela" + lado]) % 1.0)))]
    return r, sob, pes, ext
def c_nado(t): return _nado(t, T_NADO, 1.0, NADO_PITCH, NADO_PESC)
def c_nado_parado(t): return _nado(t, T_NPAR, 0.55, NADO_PITCH - 4.0, NADO_PESC - 1.0)
# Entrada/Saida: a marcha do Andar passa para a remada (as patas perdem o fundo); no jogo a profundidade vem do terreno/fisica
DUR_ENTRA = DUR_SAI = 2.0
def _mistura(fa, fb, w, apoio_de_a):
    rA, zA, pA, eA = fa; rB, zB, pB, eB = fb; r = {}
    for n_ in set(rA) | set(rB): r[n_] = [(e, a * (1 - w)) for e, a in rA.get(n_, [])] + [(e, a * w) for e, a in rB.get(n_, [])]
    pes = {k_: pA.get(k_, V((0, 0, 0))).lerp(pB.get(k_, V((0, 0, 0))), w) for k_ in PATAS}
    ext = {"rot_pe": {k_: eA["rot_pe"].get(k_, 0.0) * (1 - w) + eB["rot_pe"].get(k_, 0.0) * w for k_ in PATAS},
           "apoio": {k_: bool(eA["apoio"].get(k_, False)) and apoio_de_a for k_ in PATAS}}
    return r, zA.lerp(zB, w), pes, ext
def c_entrada_agua(t):
    w = suave(t / DUR_ENTRA); return _mistura(c_andar(t), c_nado(t - DUR_ENTRA), w, w < 0.02)
def c_saida_agua(t):
    w = suave(t / DUR_SAI); return _mistura(c_nado(t), c_andar(t - DUR_SAI), w, w > 0.98)
CLIPES.update({"Nado": (c_nado, T_NADO, True, V_NADO, None, 0.0), "NadoParado": (c_nado_parado, T_NPAR, True, 0.0, None, 0.0),
               "EntradaAgua": (c_entrada_agua, DUR_ENTRA, False, 0.0, lambda t: V_AND + (V_NADO - V_AND) * suave(t / DUR_ENTRA), 0.0),
               "SaidaAgua": (c_saida_agua, DUR_SAI, False, 0.0, lambda t: V_NADO + (V_AND - V_NADO) * suave(t / DUR_SAI), 0.0)})
