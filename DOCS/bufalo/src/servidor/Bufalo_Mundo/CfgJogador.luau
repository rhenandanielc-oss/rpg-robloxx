-- Bufalo do jogador (27/12). Mesmos tempos dos outros animais: Ovo, Filhote, Jovem, Pre-adulto, Adulto, Anciao; choca nas Planicies do Refugio, o cuidado acelera;
-- cresce tambem offline; montaria so desde o Adulto. S = altura do ombro / 16 (tabela de 16/11: 6, 10, 14, 16, 18 studs). Numeros PROVISORIOS.
local todos = { carga = true, pisoteio = true, guarda = true }
return {
	chocarSeg = 900, cuidarSeg = 60, cuidarEspera = 45,                -- o ovo leva 15 min; cobrir de palha adianta 1 min a cada 45 s
	bonusJunto = 3, perto = 80, paradoAte = 120,                       -- perto do dono (que se mexe): 1 s vale 4
	caidoSeg = 90, chamarEspera = 120, voltaVida = 0.5, regenApos = 18, regenParte = 0.01,
	recem = { k = 0.8, seg = 1800 },
	-- vida, dano (x 20), res, carga e recarga sao os da tabela de 16/11
	estagios = {
		{ chave = "Filhote", rotulo = "Filhote", desde = 0, S = 0.375, vida = 330, dano = 0.3, res = 0.04, carga = 0.85, rec = 1.15, energia = 60, energiaSeg = 2.8, vel = 19, poderes = {} },
		{ chave = "Jovem", rotulo = "Jovem", desde = 14400, S = 0.61, vida = 550, dano = 0.55, res = 0.06, carga = 0.9, rec = 1.1, energia = 75, energiaSeg = 3.4, vel = 21, luta = true, poderes = {} },
		{ chave = "PreAdulto", rotulo = "Pré-adulto", desde = 57600, S = 0.83, vida = 825, dano = 0.8, res = 0.08, carga = 0.95, rec = 1.05, energia = 90, energiaSeg = 3.8, vel = 22, luta = true, poderes = { carga = true } },
		{ chave = "Adulto", rotulo = "Adulto", desde = 172800, S = 0.93, vida = 1100, dano = 1, res = 0.1, carga = 1, rec = 1, energia = 100, energiaSeg = 4, vel = 23, luta = true, poderes = todos, montar = true },
		{ chave = "Anciao", rotulo = "Ancião", desde = 1382400, S = 1.05, vida = 1265, dano = 1.1, res = 0.12, carga = 1, rec = 0.9, energia = 100, energiaSeg = 4, vel = 23, luta = true, poderes = todos, montar = true },
	},
	-- comeca devagar e embala em linha reta (embala = s ate a velocidade cheia); virar forte tira o embalo
	montado = { anda = 9, corre = 15, cheia = 24.5, embala = 3, nada = 10, nadaCorre = 15, assento = { -5, 12.9 }, clipe = 2.2, inicio = 1.5, sobe = { 1.32, 0.88 }, desce = { 1.35, 0.85 } },
}
