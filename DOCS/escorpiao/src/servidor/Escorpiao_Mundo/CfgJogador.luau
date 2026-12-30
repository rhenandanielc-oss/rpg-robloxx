-- Escorpiao do jogador (27/12). Mesmos tempos dos outros animais: Ovo, Filhote, Jovem, Pre-adulto, Adulto, Anciao; choca na regiao do Deserto do Refugio, o cuidado acelera;
-- cresce tambem offline; montaria so desde o Adulto. Vida, dano, resistencia, recarga e energia sao da tabela de 16/11.
-- S = tamanho em relacao ao adulto (tabela: 8, 13, 17, 20 e 22 studs; o Anciao para em 24, o maximo oficial). Tempos: PROVISORIOS.
local todos = { ferrao = true, pincas = true, cava = true }
return {
	chocarSeg = 900, cuidarSeg = 60, cuidarEspera = 45,                -- o ovo leva 15 min; aquecer adianta 1 min a cada 45 s
	bonusJunto = 3, perto = 80, paradoAte = 120,                       -- perto do dono (que se mexe): 1 s vale 4
	caidoSeg = 90, chamarEspera = 120, voltaVida = 0.5, regenApos = 18, regenParte = 0.01,
	recem = { k = 0.8, seg = 1800 },
	estagios = {
		{ chave = "Filhote", rotulo = "Filhote", desde = 0, S = 0.4, vida = 210, dano = 0.27, res = 0.04, rec = 1.15, energia = 60, energiaSeg = 2.8, vel = 19, poderes = {} },
		{ chave = "Jovem", rotulo = "Jovem", desde = 14400, S = 0.65, vida = 350, dano = 0.53, res = 0.06, rec = 1.1, energia = 75, energiaSeg = 3.4, vel = 20.5, luta = true, poderes = {} },
		{ chave = "PreAdulto", rotulo = "Pré-adulto", desde = 57600, S = 0.85, vida = 525, dano = 0.8, res = 0.08, rec = 1.05, energia = 90, energiaSeg = 3.8, vel = 22, luta = true, poderes = { ferrao = true } },
		{ chave = "Adulto", rotulo = "Adulto", desde = 172800, S = 1, vida = 700, dano = 1, res = 0.1, rec = 1, energia = 100, energiaSeg = 4, vel = 23, luta = true, poderes = todos, montar = true },
		{ chave = "Anciao", rotulo = "Ancião", desde = 1382400, S = 1.04, vida = 805, dano = 1.07, res = 0.12, rec = 0.9, energia = 100, energiaSeg = 4, vel = 23, luta = true, poderes = todos, montar = true },
	},
	-- montado: anda, corre, vai de lado e de costas sem virar
	montado = { anda = 9.5, tras = 6.5, lado = 9, corre = 21.5, embala = 0.8, assento = { 0.55, 6.65 }, clipe = 1.25, inicio = 0.1, sobe = { 0.5, 0.62 }, desce = { 0.35, 0.5 } },
}
