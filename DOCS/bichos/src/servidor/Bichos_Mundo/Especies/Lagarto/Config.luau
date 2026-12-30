-- Lagarto Cristalino do Deserto de Cristal (28/12). Territorial e defensivo: avisa, protege-se com o escudo de cristal, atira de longe e sobe a parede atras de quem se esconde no alto.
-- Kit definido pelo usuario em 16/11: Golpe de Cauda, Disparo Prismatico, Escalada; passivas Escamas Cristalinas e Escudo de Cristal. Elemento LUZ e nome da lendaria: PROVISORIOS. Numeros PROVISORIOS (regra 20).
-- k = tamanho em relacao ao adulto (1 = 22 studs do focinho a cauda; oficial: 18 a 26).
return {
	ligado = true, especie = "Lagarto_Cristalino", nome = "Lagarto Cristalino", pacote = "Lagarto_Pacote", pasta = "Fauna_Lagarto", malha = "Lagarto_Corpo", sela = "Lagarto_Sela", semPele = {}, choco = "lagarto", elemento = "Luz", refugio = "deserto", cuidar = "Virar o ovo ao sol",
	txt = { nome = "Lagarto", um = "um lagarto", do_ = "do lagarto", seu = "Seu lagarto" },
	padroes = { { "Quartzo Claro", "quartzo", 4 }, { "Âmbar Dourado", "ambar", 3 }, { "Ametista Rochosa", "ametista", 2 } },
	corpos = { Filhote = 1, Jovem = 1, PreAdulto = 1, Adulto = 1 },
	corpo = {
		comprimento = 22.1, raio = 3.7, meia = 3.4, pega = 10.2, dentro = 0.05, boca = { 10.7, 3.4 }, sobe = 7, frente = 10.9, tras = -9.6, calado = 4, circ = { { 7.6, 2.5 }, { 4, 3.1 }, { 0, 3.3 }, { -3.8, 2.9 }, { -7.4, 1.8 } },
		esferas = { { 4, 2.8, 4.2 }, { 8.6, 2.1, 4 }, { -4, 2.6, 4 } }, ff = 4.6, ft = -4.6, lado = 2.4, comp = 0.85, alto = 0.55, larg = 0.8,
	},
	clipes = { nado = "Nado", nadoParado = "NadoParado", carinho = "LamberCristal", primeiro = "Ameaca", alerta = "RepousoAlerta" },
	passos = { { clipe = "Andar", v = 7.59, entra = 0.3, sai = 0.22, min = 0.45, max = 1.65 }, { clipe = "Corrida", v = 20.19, entra = 11.8, sai = 10, min = 0.56, max = 1.5 } },
	posturas = { Deitado = { desce = "Deitar", fica = "Deitado", sobe = "Levantar" } }, manias = { "LamberCristal" }, avisos = { "Ameaca" }, morte = { clipe = "Morte", fica = "Morto" },
	basicos = { parado = { "Mordida" }, mov = { "MordidaMov" } },
	grupo = { { corpo = "Adulto", k = 1.06, papel = "mae", vida = 580, dano = 1.04, res = 0.16 }, { corpo = "Adulto", k = 0.96, papel = "macho", vida = 540, dano = 1, res = 0.15 }, { corpo = "Jovem", k = 0.5, papel = "filhote", vida = 275, dano = 0.55, res = 0.1 } },
	luta = 0.7, esquiva = 0.2, tetoEsquiva = 0.2, dorme = 300, acorda = 255, corpo_s = 24, renasce = { 240, 420 }, renasceLonge = 170,
	-- movimento (studs, s, graus)
	andar = 6.4, trotar = 11, correr = 22, espreitar = 5, velAnda = 7.59, velFurtivo = 3, velNada = 13, velVira = 55, velRonda = 11, acel = 26, freia = 34,
	giroAnda = 110, giroTrota = 130, giroCorre = 110, giroParado = 100, aguaMax = 2.6, degrau = 4.4,
	escala = { vel = 9, clipe = 4.08 },
	-- percepcao (distancia ate ele)
	soNinho = true, ve = 90, avisa = 48, insiste = 34, ataca = 22, calma = 72, espera = 6, veAnimal = 42, folga = 110,
	-- luta
	golpe = 10, intervalo = { 0.04, 0.24 }, perde = 10, corridaMax = 15, emenda = 4, arma = 0.2136, armaFilhote = 0.24, contraAnimal = 1.3, regenEspera = 16, regen = 0.025, energia = 100, energiaSeg = 4, tetoReducao = 0.6,
	golpes = { Mordida = { 0.3667, 11.4, 3.2, vel = 1.15 }, MordidaMov = { 0.3667, 11.6, 3.2, vel = 1.15 } },
	poderes = {
		cauda = { recarga = 7, gasto = 18, fator = 1.2, raio = 12.7, empurra = { pequeno = 10, medio = 6, grande = 2 } },
		prisma = { recarga = 10, gasto = 25, fator = 0.6, alc = 30, vel = 130, giro = 90, leque = 12, cega = 2, erra = 0.15, de = 13, ate = 30 },
		escalada = { recarga = 12, gasto = 15, dura = 6, vel = 0.25, alto = 0.15 },
	},
	escamas = { chance = 0.15, raio = 0.4 }, escudo = { parte = 0.25, reflete = 0.3, volta = 20, minimo = 4, teto = 1.5 },
	idadeCristal = { Filhote = 0.6, Jovem = 0.8, PreAdulto = 0.9, Adulto = 1, Anciao = 1.3 },
	roubo = { dura = 150, correr = 24, nadar = 13, corta = 0.8, perde = 25 },
	miudas = { raposa = true, escaravelho = true },                -- fauna pequena do bioma que ele come (nao e "Presa" para os outros)
	caca = { acha = 80, dispara = 20, corre = 6, longe = 66, come = { 18, 30 }, vel = 25, fome = { 240, 480 } },
	rotina = { longe = { 45, 160 }, olha = { 8, 20 }, espaco = 44, costas = 5, sonoForte = 0.55, sonoFraco = 0.1, cenas = {
		{ clipe = "TomarSol", peso = 4, hora = "dia", laco = true, dura = { 18, 40 } }, { clipe = "Escalar", faz = "escala", peso = 4, em = "parede", alcance = 170 }, { clipe = "LamberCristal", peso = 2 }, { clipe = "Beber", peso = 1, em = "agua", laco = true, dura = { 6, 12 } }, { clipe = "CocarPedra", peso = 1.5, em = "arvore" },
	} },
	sono = { 50, 110 }, mapaMin = 40,
	tema = { Grossos = Color3.fromRGB(148, 122, 92), Finos = Color3.fromRGB(172, 146, 108), palha = Color3.fromRGB(198, 172, 122), Forro = Color3.fromRGB(206, 184, 142), Monte = Color3.fromRGB(176, 148, 106), cinza = Color3.fromRGB(190, 166, 130) },      -- areia e galhos secos do deserto
	ninho = { ligado = true, jogadoresPorNinho = 10, volta = { 1800, 3600 }, limpaDist = 440, guarda = 52, ataca = 32, salvo = 250, pegar = 3, alcance = 14 },
}
