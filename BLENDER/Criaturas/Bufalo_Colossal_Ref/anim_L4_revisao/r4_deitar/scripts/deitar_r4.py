# ================================================================== DEITAR r4 (11/11/2026): DESCANSA ANTES DE DEITAR
# Pedido do usuario: "Ao deitar, ele deve descansar antes." Carregado por exec() em 60_clipes.py com BUFALO_DEITAR_R4=1.
# So troca o clipe "Deitar" (CLIPES); c_deitar continua igual, entao Espojar, Morte e montaria (que chamam c_deitar) nao mudam.
# Bovino/bisao antes de deitar: fica parado e relaxado (peso numa traseira, respiracao lenta com suspiro), baixa a cabeca devagar,
# fareja o chao onde vai deitar, ajeita uma dianteira e entao ajoelha (Deitar aprovado). Duracoes = [PROPOSTA].
T_PRE = float(os.environ.get("BUFALO_T_PRE", "3.0"))
DUR_DEITAR_R4 = T_PRE + DUR_DEITAR
def _pre_overlay(r, t):
    """camada do descanso: zero em t = 0 (emenda com o Repouso) e a cabeca baixa passa para o farejar do Deitar"""
    sus = janela(t, 0.3, 1.9, 0.6, 0.8)                                 # suspiro: torax enche e esvazia devagar
    cab = suave((t - 0.9) / 1.2) * (1 - suave((t - T_PRE - 0.05) / 0.55))   # cabeca desce e fareja; entrega ao 'fa' do Deitar
    fare = math.sin(2 * math.pi * 1.7 * t) * janela(t, 1.8, T_PRE + 0.3, 0.3, 0.4)   # fungadas curtas
    peso = janela(t, 0.2, T_PRE + 0.2, 0.7, 0.7)                        # descansa o peso na traseira D (garupa inclina de leve)
    r["Coluna2"] = r.get("Coluna2", []) + [(X, R(-1.8) * sus)]; r["Corcova"] = r.get("Corcova", []) + [(X, R(-1.5) * sus)]
    r["Pescoco"] = r.get("Pescoco", []) + [(X, R(20) * cab), (Z, R(5) * cab * math.sin(2 * math.pi * (t - 1.2) / 2.6))]
    r["Pescoco2"] = r.get("Pescoco2", []) + [(X, R(6) * cab)]; r["Cabeca"] = r.get("Cabeca", []) + [(X, R(4) * cab + R(1.2) * fare)]
    r["Barba"] = r.get("Barba", []) + [(X, R(3) * fare)]
    r["Pelve"] = r.get("Pelve", []) + [(Y, R(-1.8) * peso)]
    for c in ("Cauda1", "Cauda2"): r[c] = r.get(c, []) + [(Z, R(4) * math.sin(2 * math.pi * t / 2.3) * peso)]
    return V((-0.04 * peso, 0.04 * sus, -0.04 * sus))
def c_deitar_r4(t):
    if t < T_PRE:
        r = {}; pes = {}; ext = {"rot_pe": {}, "apoio": {k_: True for k_ in PATAS}}
        u = (t - 1.9) / 0.7                                             # ajeita a dianteira D (passo curto no lugar, com arco)
        if 0 < u < 1:
            pes["QuartelaD"] = V((0, -0.30 * math.sin(math.pi * u), 0.30 * math.sin(math.pi * u))); ext["apoio"]["QuartelaD"] = False
            ext["rot_pe"]["QuartelaD"] = R(12) * math.sin(math.pi * u)
        dr = _pre_overlay(r, t); return r, soma_repouso(r, dr, 1.0), pes, ext
    r, raiz, pes, ext = c_deitar(t - T_PRE); dr = _pre_overlay(r, t); return r, raiz + dr, pes, ext
CLIPES["Deitar"] = (c_deitar_r4, DUR_DEITAR_R4, False, 0.0, None, 0.0)
