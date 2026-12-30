-- Dragoes_Aparencia (28/12): o que a TELA precisa para a aparencia e a aura da pele lendaria dos tres dragoes e da Wyvern. Lido por Bichos_Aura e Bichos_Aparencia, junto com Bichos_Dados.
-- Regras do usuario (18/12): a lendaria de cada animal tem aura do elemento dele, so visual; suave parado, forte no voo, na corrida e nos poderes. Nomes PROVISORIOS.
local V, C3 = Vector3.new, Color3.fromRGB
local EIXO = { { "Cabeca", 1.6 }, { "Pescoco4", 1.8 }, { "Coluna2", 3 }, { "Quadril", 3 }, { "Cauda3", 2 }, { "tail_5", 1.4 }, { "wing_feather_3_tip_l", 2.4 }, { "wing_feather_3_tip_r", 2.4 } }
return {
	Montanhas = { dragao = true, nome = "Dragão das Montanhas", base = "cobre", lendaria = "Coração de Magma", corpo = V(9, 12, 30), foto = { 58, 11, 0 }, trio = { C3(196, 74, 36), C3(66, 64, 66), C3(74, 96, 48) }, pontas = { "wing_tip_l", "wing_tip_r" },
		aura = { eixo = EIXO, claro = C3(255, 226, 150), meio = C3(255, 140, 50), fundo = C3(190, 50, 16), luz = C3(255, 140, 60), raio = 14, alto = 2, pe = -4.6, sobe = 2.4, nevoa = 0.6, trNevoa = 0.88, faisca = 1.5, tamFaisca = 1.6, veios = 1.1 } },
	Glacial = { dragao = true, nome = "Dragão Glacial", base = "azul", lendaria = "Aurora Eterna", corpo = V(9, 12, 32), foto = { 60, 12, 0.5 }, trio = { C3(134, 180, 226), C3(226, 236, 246), C3(98, 112, 130) }, pontas = { "wing_tip_l", "wing_tip_r" },
		aura = { eixo = EIXO, claro = C3(232, 252, 255), meio = C3(120, 226, 240), fundo = C3(150, 130, 246), luz = C3(140, 220, 255), raio = 14, alto = 2, pe = -4.6, sobe = 0.4, nevoa = 1.1, trNevoa = 0.82, faisca = 1.2, tamFaisca = 1.6, veios = 1 } },
	Sombrio = { dragao = true, nome = "Dragão Sombrio", base = "roxo", lendaria = "Véu do Eclipse", corpo = V(9, 12, 30), foto = { 59, 12, 0.5 }, trio = { C3(92, 54, 140), C3(136, 34, 40), C3(40, 40, 48) }, pontas = { "wing_tip_l", "wing_tip_r" },
		aura = { eixo = EIXO, claro = C3(196, 160, 255), meio = C3(124, 70, 235), fundo = C3(22, 14, 38), luz = C3(136, 80, 250), raio = 14, alto = 2, pe = -4.6, sobe = 0.9, nevoa = 1.2, trNevoa = 0.8, faisca = 1.4, tamFaisca = 1.5, veios = 1.1 } },
	Wyvern = { dragao = true, nome = "Wyvern", base = "musgo", lendaria = "Falcão da Tempestade", corpo = V(8, 16, 30), foto = { 52, 15, 7.5 }, trio = { C3(104, 124, 60), C3(126, 90, 64), C3(120, 122, 126) }, pontas = { "finger_02_L", "finger_02_R" }, estica = 1.2, po = true,
		aura = { eixo = { { "Cabeca", 1.6 }, { "Pescoco4", 1.8 }, { "Coluna2", 2.8 }, { "Quadril", 2.8 }, { "Cauda3", 1.8 }, { "tail_07", 1.3 }, { "forearm_L", 2.2 }, { "forearm_R", 2.2 } }, claro = C3(240, 250, 244), meio = C3(150, 235, 205), fundo = C3(126, 196, 180), luz = C3(150, 235, 205), raio = 13, alto = 8, pe = 0.8, sobe = 1.2, nevoa = 1, trNevoa = 0.84, faisca = 0.9, tamFaisca = 1.3, veios = 1 } },
}
