-- Lobo Artico do jogador (28/12). Mesmos tempos dos outros animais; choca na regiao da Tundra do Refugio (quando ela existir); montaria so desde o Adulto, com sela leve. Vida, dano, defesa, esquiva e energia:
-- percentuais da tabela de 16/11 sobre o adulto (400 de vida, 10 de dano). PROVISORIOS.
local todos = { cometa = true, uivo = true, avalanche = true }
return {
	chocarSeg = 900, cuidarSeg = 60, cuidarEspera = 45, bonusJunto = 3, perto = 80, paradoAte = 120, caidoSeg = 90, chamarEspera = 120, voltaVida = 0.5, regenApos = 18, regenParte = 0.01, recem = { k = 0.8, seg = 1800 },
	estagios = {
		{ chave = "Filhote", rotulo = "Filhote", desde = 0, S = 0.4, vida = 120, dano = 0.3, res = 0.02, rec = 1.15, esq = 0.06, energia = 60, energiaSeg = 3.5, vel = 18, poderes = {} },
		{ chave = "Jovem", rotulo = "Jovem", desde = 14400, S = 0.68, vida = 200, dano = 0.55, res = 0.03, rec = 1.1, esq = 0.055, energia = 75, energiaSeg = 4.2, vel = 21, luta = true, poderes = {} },
		{ chave = "PreAdulto", rotulo = "Pré-adulto", desde = 57600, S = 0.92, vida = 300, dano = 0.8, res = 0.043, rec = 1.05, esq = 0.053, energia = 90, energiaSeg = 4.8, vel = 23, luta = true, poderes = { avalanche = true } },
		{ chave = "Adulto", rotulo = "Adulto", desde = 172800, S = 1.1, vida = 400, dano = 1, res = 0.05, rec = 1, esq = 0.05, energia = 100, energiaSeg = 5, vel = 25, luta = true, poderes = todos, montar = true },
		{ chave = "Anciao", rotulo = "Ancião", desde = 1382400, S = 1.17, vida = 460, dano = 1.1, res = 0.06, rec = 0.9, esq = 0.04, energia = 100, energiaSeg = 5, vel = 25, luta = true, poderes = todos, montar = true },
	},
	montado = { anda = 8, corre = 25, embala = 0.6, nada = 7, nadaCorre = 10, assento = { -0.1, 5.95 }, clipe = 1.5, inicio = 0.4, sobe = { 0.6, 0.7 }, desce = { 0.8, 0.45 } },
}
