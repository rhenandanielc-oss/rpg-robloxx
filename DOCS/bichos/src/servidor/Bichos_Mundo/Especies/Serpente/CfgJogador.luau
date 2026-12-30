-- Serpente Marinha do jogador (28/12). Mesmos tempos dos outros animais; choca na regiao das Costas do Refugio (quando ela existir); montaria so desde o Adulto: na superficie, no fundo (Espaco sobe, C desce) e na praia.
-- Vida, dano, defesa, esquiva e energia: percentuais da tabela de 16/11 sobre o adulto (650 de vida, 11 de dano). PROVISORIOS.
local todos = { espiral = true, investida = true, correnteza = true }
return {
	chocarSeg = 900, cuidarSeg = 60, cuidarEspera = 45, bonusJunto = 3, perto = 80, paradoAte = 120, caidoSeg = 90, chamarEspera = 120, voltaVida = 0.5, regenApos = 18, regenParte = 0.01, recem = { k = 0.8, seg = 1800 },
	estagios = {
		{ chave = "Filhote", rotulo = "Filhote", desde = 0, S = 0.3, vida = 195, dano = 0.3, res = 0, rec = 1.15, esq = 0.18, energia = 60, energiaSeg = 2.8, vel = 22, poderes = {} },
		{ chave = "Jovem", rotulo = "Jovem", desde = 14400, S = 0.52, vida = 325, dano = 0.55, res = 0, rec = 1.1, esq = 0.165, energia = 75, energiaSeg = 3.4, vel = 26, luta = true, poderes = {} },
		{ chave = "PreAdulto", rotulo = "Pré-adulto", desde = 57600, S = 0.78, vida = 488, dano = 0.8, res = 0, rec = 1.05, esq = 0.158, energia = 90, energiaSeg = 3.8, vel = 29, luta = true, poderes = { investida = true } },
		{ chave = "Adulto", rotulo = "Adulto", desde = 172800, S = 1, vida = 650, dano = 1, res = 0, rec = 1, esq = 0.15, energia = 100, energiaSeg = 4, vel = 31, luta = true, poderes = todos, montar = true },
		{ chave = "Anciao", rotulo = "Ancião", desde = 1382400, S = 1.1, vida = 748, dano = 1.1, res = 0, rec = 0.9, esq = 0.12, energia = 100, energiaSeg = 4, vel = 31, luta = true, poderes = todos, montar = true },
	},
	montado = { anda = 10, corre = 24, embala = 0.5, nada = 18, nadaCorre = 36, assento = { -0.5, 3.45 }, clipe = 1, inicio = 0, sobe = { 0.34, 0.48 }, desce = { 0.16, 0.4 }, saiLado = 5.5, saiAlto = 5 },
}
