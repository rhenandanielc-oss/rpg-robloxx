-- Basilisco_Mundo/Config (26/12/2026). Basilisco selvagem do Pantano Nebuloso. Vida 600 e mordida 12 sao do kit de 16/11; os demais numeros sao PROVISORIOS
-- ate acertar todos os animais juntos (regra 20: matar um animal deve ser dificil). Poderes: definidos pelo usuario em 16/11 e 26/12 (o selvagem usa os tres desde o inicio; do Olhar so se escapa virando as costas).
return {
	ligado = true, especie = "Basilisco", nome = "Basilisco", pacote = "Basilisco_Pacote", pasta = "Fauna_Basilisco",
	habitat = { "Pantano_Nebuloso", "Habitats", "Basilisco" },
	padroes = { { "Verde Pantanoso", Color3.new(1, 1, 1) }, { "Marrom Lamacento", Color3.fromRGB(238, 200, 166) }, { "Negro Musgo", Color3.fromRGB(128, 134, 132) } },     -- oficiais, so cosmeticos (as cores sao PROPOSTA)
	porTerritorio = 1, dorme = 270, acorda = 225,                -- distancia do jogador mais perto
	corpo = 22, renasce = { 240, 420 }, renasceLonge = 170,       -- s; o corpo fica no chao, depois some
	-- movimento (studs, s, graus)
	andar = 6.3, correr = 25, espreitar = 3.4, velAnda = 6.33, velCorre = 22.4, velEspreita = 3.18, acel = 16, freia = 30,
	giroAnda = 62, giroCorre = 105, giroParado = 46, aguaMax = 3.1, degrau = 4.2, rampa = 0.62,
	-- percepcao
	ve = 72, veCostas = 26, fov = -0.35, bote = 18, avisa = 46, perde = 7, folgaTerritorio = 110, veAnimal = 42,
	-- luta
	vida = 600, mordida = 17, cauda = 15, alcBoca = 4.6, intervalo = { 0.12, 0.35 }, golpes = { 3, 5 }, folego = { 1.1, 2.0 }, fatorBote = 1.25,
	arma = 0.173,                                                  -- 8 golpes de espada viram uns 30 (a mae, uns 40)
	contraAnimal = 1.3,
	regenEspera = 14, regen = 0.03,                               -- fora de briga, por s
	-- poderes (numeros de 16/11): recarga em s, gasto de energia (100, +4 por s)
	energia = 100, energiaSeg = 4, resistencia = 0.05, tetoReducao = 0.65, camuflagem = 1.15,      -- +15% de velocidade na lama e na agua rasa
	toxina = { max = 5, dur = 5, dano = 1, lento = 0.03 },
	olhar = { recarga = 18, gasto = 25, alcance = 20, cone = 0.71, prepara = 0.5, sobe = 1.5, lento = 0.4, pedra = 1.5, imune = 6 },
	espiral = { recarga = 18, gasto = 20, dura = 4, reducao = 0.6, alcance = 6, cada = 1, fator = 0.6 },
	emboscada = { recarga = 16, gasto = 25, dura = 10, some = 0.6, vel = 11, fator = 1.5, atordoa = 1.5 },
	-- roubaram o ovo (pedido do usuario em 27/12): some na hora, corre mais, atravessa rio a nado, corta a frente do ladrao e so desiste se ele escapar
	roubo = { dura = 150, correr = 31, nadar = 22, some = 7, recarga = 6, corta = 0.9, perde = 25 },
	-- ninho
	ninho = { ligado = true, jogadoresPorNinho = 10, volta = { 1800, 3600 }, limpaDist = 420, guarda = 58, ataca = 40, vidaMae = 1.35, danoMae = 1.2, salvo = 270, pegar = 3, alcance = 14 },
}
