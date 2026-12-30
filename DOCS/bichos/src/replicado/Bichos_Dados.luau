-- Bichos_Dados (28/12): o que muda de um animal para outro na TELA (roda, cartao, botoes, camera, aura). Regra e numero de luta ficam no servidor (Bichos_Mundo/Especies).
-- lado = distancia do meio do corpo ate quem vai montar; camera = altura do alvo, zoom ao montar, zoom minimo e maximo; foto = distancia, altura e mira do retrato; corpo = tamanho do adulto (k = 1)
local V, C3 = Vector3.new, Color3.fromRGB
local function so(lugar, onde) return function(tem) return tem and "O ninho " .. lugar .. " fica " .. onde or "Este ovo só choca " .. onde end end
return {
	Urso = {
		nome = "Urso Silvestre", ordem = 8, base = "castanho", lendaria = "Obsidiana e Ouro", regiao = "floresta", aviso = function() return "O ninho do urso fica na Floresta" end,
		corpo = V(6.6, 9, 12.4), osso = "Coluna1", lado = 5.4, camera = { 10.5, 30, 15, 50 }, foto = { 40, 11, 4.6 }, brilho = C3(236, 190, 110), trio = { C3(122, 82, 48), C3(52, 44, 40), C3(196, 150, 84) },
		icones = "rbxassetid://114111213824274", poderes = { { id = "basico", l = 0, c = 0 }, { id = "golpe", l = 0, c = 1, tecla = "1" }, { id = "carga", l = 1, c = 0, tecla = "2" }, { id = "rugido", l = 1, c = 1, tecla = "3", livre = true }, { id = "fortaleza", l = 0, c = 0, img = "rbxassetid://87153910556343", tecla = "4", livre = true } },
		-- patas (lado, frente) e tamanho da pegada; po = quanto levanta de poeira
		patas = { { -1.6, -3.6 }, { 1.6, 3.6 }, { 1.6, -3.6 }, { -1.6, 3.6 } }, tamPata = 1.7, pata = "rbxassetid://88743093527381", passada = 3.4, corre = 8,
		-- aura da lendaria: a de TERRA que o usuario aprovou em 18/12 (AuraPelagem_Cliente, tag posta pelo servidor); por isso nao ha "aura" aqui
	},
	LoboArtico = {
		nome = "Lobo Ártico", ordem = 9, base = "polar", lendaria = "Coração do Inverno", regiao = "tundra", aviso = function(tem) return tem and "O ninho do lobo ártico fica na Tundra" or "Este ovo só choca na região da Tundra" end,
		corpo = V(3.6, 7.2, 13.3), osso = "Coluna2", lado = 3.6, camera = { 8, 25, 12, 44 }, foto = { 31, 8.5, 3.8 }, brilho = C3(165, 222, 255), trio = { C3(228, 234, 240), C3(140, 150, 162), C3(196, 206, 216) },
		icones = "rbxassetid://123368496113683", poderes = { { id = "basico", l = 0, c = 0 }, { id = "cometa", l = 0, c = 1, tecla = "1" }, { id = "avalanche", l = 1, c = 0, tecla = "2" }, { id = "uivo", l = 1, c = 1, tecla = "3", livre = true } },
		patas = { { -0.9, -2.6 }, { 0.9, 2.7 }, { 0.9, -2.6 }, { -0.9, 2.7 } }, tamPata = 1.05, pata = "rbxassetid://118047879198964", passada = 2.6, corre = 12,
		-- aura da lendaria (Gelo e Ar): geada rente ao chao, flocos que sobem devagar e riscos de vento
		aura = { eixo = { { "Quadril", 1.6 }, { "Coluna1", 1.6 }, { "Coluna3", 1.6 }, { "Pescoco1", 1.5 }, { "Pescoco2", 1.3 }, { "Cauda2", 0.9 } }, claro = C3(236, 248, 255), meio = C3(150, 214, 255), fundo = C3(96, 160, 226), luz = C3(140, 206, 255), raio = 9, alto = 4.6, sobe = 0.7, nevoa = 1.1, trNevoa = 0.8, faisca = 0.9, tamFaisca = 1.1, veios = 1.1 },
	},
	Cerbero = {
		nome = "Cérbero Sombrio", ordem = 10, base = "carbonizado", lendaria = "Brasa Eterna", regiao = "corrompidas", aviso = so("do cérbero", "nas Terras Corrompidas"),
		corpo = V(8.4, 14.5, 23), osso = "Coluna2", lado = 8.6, camera = { 15.5, 44, 22, 70 }, foto = { 62, 15, 9 }, brilho = C3(255, 150, 60), trio = { C3(38, 34, 34), C3(112, 108, 110), C3(104, 34, 30) },
		icones = "rbxassetid://137905022340151", poderes = { { id = "basico", l = 0, c = 0 }, { id = "sol", l = 0, c = 1, tecla = "1" }, { id = "investida", l = 1, c = 0, tecla = "2" }, { id = "furia", l = 1, c = 1, tecla = "3", livre = true } },
		patas = { { -2.6, -5.4 }, { 2.6, 5.6 }, { 2.6, -5.4 }, { -2.6, 5.6 } }, tamPata = 2.7, pata = "rbxassetid://134569110180687", passada = 5, corre = 12, vista = 240, boca = "MandibulaC",
		-- o fogo da lendaria (e as poucas chamas da comum) fica em Bichos_Visual/Cerbero: a aura A4 aprovada em 24/11
	},
	Serpente = {
		nome = "Serpente Marinha", ordem = 12, base = "azul", lendaria = "Tempestade Marinha", regiao = "costas", aviso = so("da serpente", "nas Costas Selvagens"), mergulha = true,
		corpo = V(4.4, 6.4, 38), osso = "Corpo", lado = 4, camera = { 7.5, 34, 14, 60 }, foto = { 46, 12, 3 }, brilho = C3(120, 220, 255), trio = { C3(46, 92, 134), C3(38, 86, 70), C3(166, 178, 184) },
		tex = { corrente = "rbxassetid://84572488295884", raio = "rbxassetid://99252389437048", espuma = "rbxassetid://123961394839064", rastro = "rbxassetid://112165705434604" },
		icones = "rbxassetid://136136434724116", poderes = { { id = "basico", l = 0, c = 0 }, { id = "espiral", l = 0, c = 1, tecla = "1" }, { id = "investida", l = 1, c = 0, tecla = "2" }, { id = "correnteza", l = 1, c = 1, tecla = "3" } },
		passada = 6, corre = 1e9,
		-- aura da lendaria (Raio): po azul-turquesa e faiscas claras; as descargas ficam em Bichos_Visual/Serpente
		aura = { eixo = { { "Cabeca", 1.3 }, { "Pescoco3", 1.7 }, { "Corpo", 1.8 }, { "Cauda4", 1.8 }, { "Cauda8", 1.6 }, { "Cauda12", 1.3 } }, claro = C3(236, 252, 255), meio = C3(110, 224, 255), fundo = C3(66, 128, 240), luz = C3(120, 216, 255), raio = 10, alto = 3.2, sobe = 0.8, nevoa = 0.8, trNevoa = 0.86, faisca = 1.3, tamFaisca = 1, veios = 1.2 },
	},
	Leviata = {
		nome = "Leviatã Jovem", ordem = 13, base = "azul", lendaria = "Maré Abissal", regiao = "costas", aviso = so("do leviatã", "nas Costas Selvagens"), mergulha = true,
		corpo = V(13, 14.7, 60), osso = "Corpo", lado = 10, camera = { 15, 72, 30, 120 }, foto = { 92, 24, 7 }, brilho = C3(96, 150, 255), trio = { C3(52, 82, 118), C3(34, 40, 50), C3(150, 164, 176) },
		tex = { onda = "rbxassetid://79681130022421", redemoinho = "rbxassetid://134539390266744", espuma = "rbxassetid://82029711465755" },
		icones = "rbxassetid://120213424310210", poderes = { { id = "basico", l = 0, c = 0 }, { id = "onda", l = 0, c = 1, tecla = "1" }, { id = "abissal", l = 1, c = 0, tecla = "2" }, { id = "ruptura", l = 1, c = 1, tecla = "3", livre = true } },
		passada = 9, corre = 1e9, vista = 330,
		-- aura da lendaria (Agua do abismo): po azul e violeta que ondula devagar em volta do corpo; a luz que corre fica em Bichos_Visual/Leviata
		aura = { eixo = { { "Cabeca", 2.2 }, { "Pescoco1", 3.4 }, { "Corpo", 6 }, { "Dorso2", 6.2 }, { "Quadril", 5 }, { "Cauda2", 3.4 }, { "Cauda4", 2.4 } }, claro = C3(216, 232, 255), meio = C3(96, 158, 255), fundo = C3(112, 84, 224), luz = C3(100, 156, 255), raio = 24, alto = 8, sobe = 0.6, nevoa = 1.2, trNevoa = 0.84, faisca = 1.3, tamFaisca = 1.7, veios = 1.3 },
	},
	Lagarto = {
		nome = "Lagarto Cristalino", ordem = 11, base = "quartzo", lendaria = "Prisma da Aurora", regiao = "deserto", aviso = so("do lagarto", "no Deserto de Cristal"),
		corpo = V(6.2, 7.2, 20.5), osso = "Coluna1", lado = 5, camera = { 8, 30, 14, 50 }, foto = { 42, 9, 4.4 }, brilho = C3(190, 236, 255), trio = { C3(232, 226, 218), C3(238, 160, 48), C3(142, 92, 214) },
		icones = "rbxassetid://112038144736808", poderes = { { id = "basico", l = 0, c = 0 }, { id = "cauda", l = 0, c = 1, tecla = "1" }, { id = "prisma", l = 1, c = 0, tecla = "2" }, { id = "escalada", l = 1, c = 1, tecla = "3", livre = true } },
		patas = { { -2.4, -4.6 }, { 2.4, 4.8 }, { 2.4, -4.6 }, { -2.4, 4.8 } }, tamPata = 1.9, pata = "rbxassetid://83271411351942", passada = 3, corre = 10,
		-- aura da lendaria (Luz): po de prisma que flutua e fios de luz das cores do arco-iris claro
		aura = { eixo = { { "Quadril", 2 }, { "Coluna1", 2.2 }, { "Peito", 2.2 }, { "Pescoco1", 1.8 }, { "Cauda2", 1.4 }, { "Cauda5", 1 } }, claro = C3(255, 250, 226), meio = C3(150, 236, 240), fundo = C3(196, 156, 255), luz = C3(206, 240, 255), raio = 11, alto = 5, sobe = 0.9, nevoa = 0.7, trNevoa = 0.88, faisca = 1.2, tamFaisca = 1.2, veios = 1.1 },
	},
}
