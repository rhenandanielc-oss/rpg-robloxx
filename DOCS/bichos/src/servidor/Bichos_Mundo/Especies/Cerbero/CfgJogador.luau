-- Cerbero do jogador (28/12). Mesmos tempos dos outros animais; choca na regiao das Terras Corrompidas do Refugio (quando ela existir); montaria so desde o Adulto, com a sela reforcada por cima da armadura do dorso.
-- Conta como UM animal: vida, energia e recargas sao das tres cabecas juntas. Vida, dano, defesa, esquiva e energia: percentuais da tabela de 16/11 sobre o adulto (950 de vida, 17 de dano). PROVISORIOS.
local todos = { sol = true, investida = true, furia = true }
return {
	chocarSeg = 900, cuidarSeg = 60, cuidarEspera = 45, bonusJunto = 3, perto = 80, paradoAte = 120, caidoSeg = 90, chamarEspera = 120, voltaVida = 0.5, regenApos = 18, regenParte = 0.01, recem = { k = 0.8, seg = 1800 },
	estagios = {
		{ chave = "Filhote", rotulo = "Filhote", desde = 0, S = 0.34, vida = 285, dano = 0.3, res = 0.04, rec = 1.15, esq = 0.06, energia = 60, energiaSeg = 2.8, vel = 18, poderes = {} },
		{ chave = "Jovem", rotulo = "Jovem", desde = 14400, S = 0.6, vida = 475, dano = 0.55, res = 0.065, rec = 1.1, esq = 0.055, energia = 75, energiaSeg = 3.4, vel = 20, luta = true, poderes = {} },
		{ chave = "PreAdulto", rotulo = "Pré-adulto", desde = 57600, S = 0.82, vida = 713, dano = 0.8, res = 0.085, rec = 1.05, esq = 0.053, energia = 90, energiaSeg = 3.8, vel = 22, luta = true, poderes = { investida = true } },
		{ chave = "Adulto", rotulo = "Adulto", desde = 172800, S = 1, vida = 950, dano = 1, res = 0.1, rec = 1, esq = 0.05, energia = 100, energiaSeg = 4, vel = 24, luta = true, poderes = todos, montar = true },
		{ chave = "Anciao", rotulo = "Ancião", desde = 1382400, S = 1.08, vida = 1092, dano = 1.1, res = 0.12, rec = 0.9, esq = 0.04, energia = 100, energiaSeg = 4, vel = 24, luta = true, poderes = todos, montar = true },
	},
	montado = { anda = 11.8, corre = 24, embala = 0.8, nada = 8, nadaCorre = 11, assento = { 0.97, 15.45 }, clipe = 1.5, inicio = 0.4, sobe = { 0.6, 0.85 }, desce = { 0.8, 0.5 } },
}
