-- Leviata Jovem do jogador (28/12). Mesmos tempos dos outros animais; choca na regiao das Costas do Refugio (quando ela existir); montaria so desde o Adulto: na superficie e no fundo (Espaco sobe, C desce). Em terra so desliza um pouco, na beira.
-- Vida, dano, defesa e energia: a tabela de 16/11 (adulto 2600 de vida, 38 de dano, 10% de defesa). PROVISORIOS.
local todos = { onda = true, abissal = true, ruptura = true }
return {
	chocarSeg = 900, cuidarSeg = 60, cuidarEspera = 45, bonusJunto = 3, perto = 90, paradoAte = 120, caidoSeg = 90, chamarEspera = 120, voltaVida = 0.5, regenApos = 18, regenParte = 0.01, recem = { k = 0.8, seg = 1800 },
	estagios = {
		{ chave = "Filhote", rotulo = "Filhote", desde = 0, S = 0.3, vida = 780, dano = 0.3, res = 0.04, rec = 1.15, esq = 0, energia = 60, energiaSeg = 2.1, vel = 22, poderes = {} },
		{ chave = "Jovem", rotulo = "Jovem", desde = 14400, S = 0.52, vida = 1300, dano = 0.55, res = 0.06, rec = 1.1, esq = 0, energia = 75, energiaSeg = 2.5, vel = 27, luta = true, poderes = {} },
		{ chave = "PreAdulto", rotulo = "Pré-adulto", desde = 57600, S = 0.78, vida = 1950, dano = 0.8, res = 0.08, rec = 1.05, esq = 0, energia = 90, energiaSeg = 2.8, vel = 31, luta = true, poderes = { onda = true } },
		{ chave = "Adulto", rotulo = "Adulto", desde = 172800, S = 1, vida = 2600, dano = 1, res = 0.1, rec = 1, esq = 0, energia = 100, energiaSeg = 3, vel = 34, luta = true, poderes = todos, montar = true },
		{ chave = "Anciao", rotulo = "Ancião", desde = 1382400, S = 1.1, vida = 2990, dano = 1.1, res = 0.12, rec = 0.9, esq = 0, energia = 100, energiaSeg = 3, vel = 34, luta = true, poderes = todos, montar = true },
	},
	montado = { anda = 34, corre = 34, embala = 0.8, nada = 15, nadaCorre = 34, assento = { 9.35, 9.45 }, clipe = 1, inicio = 0, sobe = { 0.62, 0.93 }, desce = { 0.85, 1.05 }, saiLado = 11, saiAlto = 6 },
}
