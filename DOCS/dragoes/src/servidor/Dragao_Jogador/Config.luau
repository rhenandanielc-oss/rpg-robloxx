-- Dragao do jogador (26/12). Oficial: Ovo, Filhote, Jovem, Pre-adulto, Adulto, Anciao; choca no Refugio, o cuidado acelera; cresce tambem offline;
-- montaria so desde o Adulto; voo montado so depois da missao. Numeros PROVISORIOS.
return {
	chocarSeg = 900, cuidarSeg = 60, cuidarEspera = 45,                -- o ovo leva 15 min; aquecer adianta 1 min a cada 45 s
	bonusJunto = 3, perto = 80, paradoAte = 120,                       -- perto do dono (que se mexe): 1 s vale 4
	carinhoBonus = 120, carinhoEspera = 180,
	caidoSeg = 90, chamarEspera = 120, voltaVida = 0.5,                -- derrotado: descansa no Refugio antes de poder voltar
	regenApos = 18, regenParte = 0.01,
	salvoDist = 650,                                                   -- 26/12: longe assim do ninho, o ovo e seu; antes disso o dragao caca, e quem cai perde o ovo
	salvar_cada = 120, salvar_logo = 6,
	recem = { k = 0.8, seg = 1800 },                                  -- 26/12: recem-nascido cabe na casca e chega ao tamanho de Filhote logo
	estagios = {
		{ chave = "Filhote", estagio = "Bebe", rotulo = "Filhote", desde = 0, S = 0.2, vida = 0.10, dano = 0, vel = 19, sempreVoa = true, poderes = "" },
		{ chave = "Jovem", estagio = "Jovem", rotulo = "Jovem", desde = 14400, S = 0.34, vida = 0.32, dano = 0.35, vel = 23, luta = true, voa = true, poderes = "" },
		{ chave = "PreAdulto", estagio = "PreAdulto", rotulo = "Pré-adulto", desde = 57600, S = 0.62, vida = 0.65, dano = 0.65, vel = 27, luta = true, voa = true, poderes = "Sopro" },
		{ chave = "Adulto", estagio = "Adulto", rotulo = "Adulto", desde = 172800, S = 1, vida = 1, dano = 1, vel = 32, luta = true, voa = true, montar = true },
		{ chave = "Anciao", estagio = "Anciao", rotulo = "Ancião", desde = 1382400, S = 1.08, vida = 1.15, dano = 1.1, vel = 31, luta = true, voa = true, montar = true },
	},
	formas = {
		Montanhas = { modelo = "Silverwing", porte = 1.25, nome = "Dragão das Montanhas", vida = 1500 },
		Glacial = { modelo = "Glacial", porte = 1.25, nome = "Dragão Glacial", vida = 1300 },
		Sombrio = { modelo = "Sombrio", porte = 1.25, nome = "Dragão Sombrio", vida = 1200 },
		Wyvern = { modelo = "Wyvern", porte = 1.1, nome = "Wyvern", vida = 1350, raio = 6, altura = 5, corre = 0.82, voo = 1.15 },      -- 28/12: nao e dragao (regra 19); voa mais rapido que eles (oficial; 1,15 PROVISORIO)
	},
	missaoVoo = { dist = 3000, animais = 5, ninhos = 1 },
}
