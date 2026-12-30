# Montaria M2 (10/11/2026): clipes do BUFALO para montar/desmontar (so movimento). Pedido do usuario: "Montaria, sela, descida".
# Proposta: o bufalo DEITA (Deitar/Deitado/Levantar do L3 revisado, aprovado) para o cavaleiro subir pela traseira dobrada e
# levanta com ele; dois lados. Carregado por exec() dentro de 60_clipes.py quando BUFALO_MONTARIA=1 (os clipes aprovados e a
# execucao padrao nao mudam). Lado E = x+ (patas *E), lado D = x-. Pescoco/cabeca giram em Z positivo para olhar para x+.
# Tempos alinhados com o cavaleiro de teste (build/montaria/m2_demo_montaria.py). Duracoes = [PROPOSTA].
#   Montar (10,8 s): 0,3-4,3 deita (Deitar); 4,3-7,0 deitado enquanto o cavaleiro sobe (absorve o peso, olha para ele);
#   7,0-10,8 levanta com ele (Levantar) e termina no repouso.
#   Desmontar (10,8 s): 0,3-4,3 deita com o cavaleiro; 4,3-7,0 ele desce pelo mesmo caminho; 7,0-10,8 levanta.
T_DEITA0, T_SOBE0, T_SOBE1 = 0.30, 4.30, 7.00
DUR_MONT = T_SOBE1 + DUR_LEVANTAR
def _base_montaria(t):
    if t < T_DEITA0: return c_deitar(0.0)
    if t < T_DEITA0 + DUR_DEITAR: return c_deitar(t - T_DEITA0)
    if t < T_SOBE1: return c_deitado(0.0)                                   # deitado parado (o mesmo quadro de emenda do Levantar)
    return c_levantar(min(DUR_LEVANTAR, t - T_SOBE1))
def c_montar(sg):
    def f(t):
        rots, raiz, pes, ext = _base_montaria(t)
        olha = janela(t, 3.6, 7.6, 0.6, 0.8); peso = janela(t, 4.7, 6.6, 0.3, 0.5); senta = janela(t, 6.2, 7.2, 0.15, 0.5)
        rots["Pescoco"] = rots.get("Pescoco", []) + [(Z, sg * R(18) * olha)]; rots["Cabeca"] = rots.get("Cabeca", []) + [(Z, sg * R(14) * olha)]
        rots["Coluna1"] = rots.get("Coluna1", []) + [(Y, -sg * R(1.2) * peso)]          # cede um pouco para o lado do peso
        return rots, raiz + V((0, 0, -0.04 * peso - 0.05 * senta)), pes, ext
    return f
def c_desmontar(sg):
    def f(t):
        rots, raiz, pes, ext = _base_montaria(t)
        olha = janela(t, 4.4, 7.6, 0.6, 0.8); peso = janela(t, 4.4, 6.4, 0.3, 0.5)
        rots["Pescoco"] = rots.get("Pescoco", []) + [(Z, sg * R(16) * olha)]; rots["Cabeca"] = rots.get("Cabeca", []) + [(Z, sg * R(12) * olha)]
        rots["Coluna1"] = rots.get("Coluna1", []) + [(Y, -sg * R(1.2) * peso)]
        return rots, raiz + V((0, 0, -0.04 * peso)), pes, ext
    return f
CLIPES.update({
    "Montar_E": (c_montar(1), DUR_MONT, False, 0.0, None, 0.0), "Montar_D": (c_montar(-1), DUR_MONT, False, 0.0, None, 0.0),
    "Desmontar_E": (c_desmontar(1), DUR_MONT, False, 0.0, None, 0.0), "Desmontar_D": (c_desmontar(-1), DUR_MONT, False, 0.0, None, 0.0),
})
