-- Lagarto Cristalino do jogador (28/12). Mesmos tempos dos outros animais; choca na regiao do Deserto do Refugio (quando ela existir); montaria so desde o Adulto, com a sela encaixada entre os cristais.
-- Vida, dano, defesa, esquiva e energia: percentuais da tabela de 16/11 sobre o adulto (550 de vida, 10 de dano). PROVISORIOS.
local todos = { cauda = true, prisma = true, escalada = true }
return {
	chocarSeg = 900, cuidarSeg = 60, cuidarEspera = 45, bonusJunto = 3, perto = 80, paradoAte = 120, caidoSeg = 90, chamarEspera = 120, voltaVida = 0.5, regenApos = 18, regenParte = 0.01, recem = { k = 0.8, seg = 1800 },
	estagios = {
		{ chave = "Filhote", rotulo = "Filhote", desde = 0, S = 0.3, vida = 165, dano = 0.3, res = 0.06, rec = 1.15, esq = 0.24, energia = 60, energiaSeg = 2.8, vel = 18, poderes = {} },
		{ chave = "Jovem", rotulo = "Jovem", desde = 14400, S = 0.52, vida = 275, dano = 0.55, res = 0.098, rec = 1.1, esq = 0.22, energia = 75, energiaSeg = 3.4, vel = 20, luta = true, poderes = {} },
		{ chave = "PreAdulto", rotulo = "Pré-adulto", desde = 57600, S = 0.78, vida = 413, dano = 0.8, res = 0.128, rec = 1.05, esq = 0.21, energia = 90, energiaSeg = 3.8, vel = 22, luta = true, poderes = { cauda = true } },
		{ chave = "Adulto", rotulo = "Adulto", desde = 172800, S = 1, vida = 550, dano = 1, res = 0.15, rec = 1, esq = 0.2, energia = 100, energiaSeg = 4, vel = 23, luta = true, poderes = todos, montar = true },
		{ chave = "Anciao", rotulo = "Ancião", desde = 1382400, S = 1.1, vida = 633, dano = 1.1, res = 0.18, rec = 0.9, esq = 0.16, energia = 100, energiaSeg = 4, vel = 23, luta = true, poderes = todos, montar = true },
	},
	montado = { anda = 11, corre = 23, embala = 0.7, nada = 9, nadaCorre = 13, assento = { 0.45, 6.26 }, clipe = 1, inicio = 0, sobe = { 0.35, 0.4 }, desce = { 0.18, 0.4 } },
}
