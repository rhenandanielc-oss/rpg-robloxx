-- Leao do jogador (27/12). Mesmos tempos dos outros animais: Ovo, Filhote, Jovem, Pre-adulto, Adulto, Anciao; choca nas Planicies do Refugio, o cuidado acelera;
-- cresce tambem offline; montaria so desde o Adulto. Vida, dano, resistencia, recarga, esquiva e energia sao da tabela de 16/11.
-- S = tamanho em relacao ao adulto (tabela: 6, 9, 12, 14 e 15 studs, mantida a proporcao no porte aprovado do modelo). Tempos: PROVISORIOS.
local todos = { salto = true, rugido = true, garra = true }
return {
	chocarSeg = 900, cuidarSeg = 60, cuidarEspera = 45,                -- o ovo leva 15 min; aquecer adianta 1 min a cada 45 s
	bonusJunto = 3, perto = 80, paradoAte = 120,                       -- perto do dono (que se mexe): 1 s vale 4
	caidoSeg = 90, chamarEspera = 120, voltaVida = 0.5, regenApos = 18, regenParte = 0.01,
	recem = { k = 0.8, seg = 1800 },
	estagios = {
		{ chave = "Filhote", rotulo = "Filhote", desde = 0, S = 0.42, vida = 225, dano = 0.31, res = 0.04, rec = 1.15, esq = 0.18, energia = 60, energiaSeg = 2.8, vel = 20, poderes = {} },
		{ chave = "Jovem", rotulo = "Jovem", desde = 14400, S = 0.61, vida = 375, dano = 0.56, res = 0.06, rec = 1.1, esq = 0.16, energia = 75, energiaSeg = 3.4, vel = 22, luta = true, poderes = {} },
		{ chave = "PreAdulto", rotulo = "Pré-adulto", desde = 57600, S = 0.79, vida = 562, dano = 0.81, res = 0.08, rec = 1.05, esq = 0.16, energia = 90, energiaSeg = 3.8, vel = 24, luta = true, poderes = { garra = true } },
		{ chave = "Adulto", rotulo = "Adulto", desde = 172800, S = 0.9, vida = 750, dano = 1, res = 0.1, rec = 1, esq = 0.15, energia = 100, energiaSeg = 4, vel = 25, luta = true, poderes = todos, montar = true },
		{ chave = "Anciao", rotulo = "Ancião", desde = 1382400, S = 0.96, vida = 862, dano = 1.12, res = 0.12, rec = 0.9, esq = 0.12, energia = 100, energiaSeg = 4, vel = 25, luta = true, poderes = todos, montar = true },
	},
	-- a corrida ja sai rapida; em campo aberto, correndo reto, vem a Arrancada (gasta energia)
	montado = { anda = 9, corre = 21, embala = 0.8, nada = 9, nadaCorre = 12, assento = { -0.2, 11.9 }, clipe = 1.55, inicio = 0.6, sobe = { 0.55, 0.71 }, desce = { 0.8, 0.45 } },
}
