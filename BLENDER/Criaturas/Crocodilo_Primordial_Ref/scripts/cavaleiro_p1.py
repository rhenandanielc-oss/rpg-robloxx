"""08/12/2026 - Montaria P1 (usuario: "faltou arrumar a montaria ... e a animacao de subida e descida").
O caminho do cavaleiro (CavaleiroCrocodilo: centro do LowerTorso por quadro, aprovado no Lote 5) foi feito para o corpo
ANTIGO. O lote P1 deformou o corpo (tronco mais longo/largo, patas dianteiras 2,16 a frente, sela 1,26 a frente e mais alta).
Aqui o caminho passa pelo MESMO campo do P1 (scripts/proporcoes_p1.py), sem mexer nas rotacoes das partes:
  - comprimento: y -> remap_y(y) (tronco x1,361 a partir do quadril; pescoco/cabeca como no P1);
  - largura: sobre o flanco (|x| <= HW) o ponto se afasta como o corpo (x * GX); longe do corpo, anda so o que a pata andou;
  - altura: acima do dorso (z > Z_DORSO) sobe como a sela (Z_DORSO + (z - Z_DORSO) * GZ); no chao fica no chao.
Espaco: local do pivo do crocodilo no Roblox (x, y, z) <-> Blender (-x, z, y + 2.89) (conferido pela sela 07/12).
Uso: python cavaleiro_p1.py <CavaleiroCrocodilo.luau antigo> <saida.luau> [relatorio.txt]"""
import re, sys

Y_DOB = -10.25537300109862
Y_OMBRO, Y_QUADRIL, K_TRONCO, K_PESCOCO, S_CAB = -7.22, -1.18, 1.361, 0.85, 0.70
GX = [(-10.3, 1.00), (-8.5, 1.10), (-6.0, 1.26), (-4.0, 1.32), (-2.0, 1.28), (0.0, 1.38), (2.0, 1.65), (4.0, 1.60),
      (7.0, 1.40), (10.0, 1.20), (13.0, 1.07), (16.1, 1.00)]
GZ = [(-10.3, 1.00), (-8.0, 1.04), (-5.0, 1.09), (-2.0, 1.08), (-1.0, 1.08), (1.0, 1.25), (2.5, 1.38), (4.5, 1.35),
      (7.0, 1.25), (10.0, 1.12), (13.0, 1.04), (16.1, 1.00)]
Z_DORSO = 5.0
ALT_PIVO = 2.89
HW = 2.8            # meia largura do tronco (sem patas) na regiao da sela, corpo antigo (secoes de medidas_Sela.json)
FAIXA = 2.0         # de HW ate HW+FAIXA o deslocamento lateral passa do flanco para o da pata
DZ_MAX = 0.06       # assento da sela P1 subiu 0,053 (medido no Studio 07/12)
PATA_X = 0.27      # quanto as raizes das patas andaram para fora (media de D_PATA do P1)


def interp(x, pts):
    if x <= pts[0][0]: return pts[0][1]
    for (x0, a), (x1, b) in zip(pts, pts[1:]):
        if x <= x1:
            u = (x - x0) / (x1 - x0); u = u * u * (3 - 2 * u)
            return a + (b - a) * u
    return pts[-1][1]


def remap_y(y):
    if y >= Y_QUADRIL: return y
    y_omb = Y_QUADRIL + (Y_OMBRO - Y_QUADRIL) * K_TRONCO
    if y >= Y_OMBRO: return Y_QUADRIL + (y - Y_QUADRIL) * K_TRONCO
    y_dob = y_omb + (Y_DOB - Y_OMBRO) * K_PESCOCO
    if y >= Y_DOB: return y_omb + (y - Y_OMBRO) * K_PESCOCO
    return y_dob + (y - Y_DOB) * S_CAB


def campo(bx, by, bz):
    gx = interp(by, GX); gz = interp(by, GZ)
    ax = abs(bx); s = 1 if bx >= 0 else -1
    dflanco = min(ax, HW) * (gx - 1)
    u = min(1.0, max(0.0, (ax - HW) / FAIXA)); u = u * u * (3 - 2 * u)
    dx = s * (dflanco * (1 - u) + PATA_X * u)
    dz = min(DZ_MAX, max(0.0, bz - Z_DORSO) * (gz - 1))   # o dorso fica na mesma altura; so a sela subiu (assento +0,053)
    return bx + dx, remap_y(by), bz + dz


def local_para_blender(x, y, z): return -x, z, y + ALT_PIVO
def blender_para_local(x, y, z): return -x, z - ALT_PIVO, y


def main():
    ent, sai = sys.argv[1], sys.argv[2]
    rel = sys.argv[3] if len(sys.argv) > 3 else None
    txt = open(ent, encoding="utf-8").read()
    linhas = []

    def troca(m):
        nome, nums = m.group(1), [float(v) for v in m.group(3).split(",")]
        out = []
        for i in range(0, len(nums), 3):
            b = local_para_blender(*nums[i:i + 3]); nb = campo(*b); l = blender_para_local(*nb)
            out += [round(v, 3) for v in l]
        ini, fim = nums[0:3], nums[-3:]
        linhas.append("%-17s n=%3d  inicio %s -> %s   fim %s -> %s" % (nome, len(nums) // 3, ini, out[0:3], fim, out[-3:]))
        return m.group(1) + m.group(2) + ",".join(("%g" % v) for v in out) + "}"

    novo, k = re.subn(r"(\w+)( = \{dur = [0-9.]+, n = [0-9]+, lt = \{)([-0-9.,e]+)\}", troca, txt)
    assert k >= 5, "acoes encontradas: %d" % k
    cab = ("-- 08/12 P1: caminho (lt) deformado pelo campo do corpo P1 (scripts/cavaleiro_p1.py); rotacoes iguais ao Lote 5.\n"
           "-- RETORNO: ServerStorage.Crocodilo_ANTES_MontariaP1_0812.CavaleiroCrocodilo (ou studio/versao_antes_MontariaP1_0712).\n")
    open(sai, "w", encoding="utf-8", newline="\n").write(cab + novo)
    r = "\n".join(linhas); print(r)
    if rel: open(rel, "w", encoding="utf-8").write(r + "\n")


if __name__ == "__main__":
    main()
