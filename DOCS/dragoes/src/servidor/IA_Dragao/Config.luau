-- IA_Dragao/Config — valores de CALIBRACAO para o ambiente de teste (nao sao numeros oficiais aprovados).
-- Distancias em studs, tempos em segundos, taxas por segundo, angulos em graus.
return {
	-- percepcao em torno do NINHO
	vigilancia = 230,          -- nivel 1: presenca registrada se houver linha de visao (ou perto o bastante)
	critica = 75,              -- nivel 2: ameaca confirmada
	furtivoFator = 0.6,        -- jogador furtivo (atributo Furtivo ou andando devagar) reduz o raio de vigilancia
	velocidadeFurtiva = 9,     -- WalkSpeed <= isto conta como furtivo
	lembrarAmeaca = 14,         -- segundos que a ameaca continua valendo depois de sair da vigilancia
	observarDist = 140,        -- jogador perto do DRAGAO (fora do ninho): so observa
	-- defesa
	distGuarda = 26,           -- distancia do ovo onde o dragao se posiciona (entre ovo e invasor)
	distAtaque = 45,           -- invasor nesta distancia do dragao -> solicita ataque ao sistema de combate
	intervaloAtaque = 2.1,
	perseguicaoMax = 460,      -- distancia maxima do NINHO durante uma perseguicao
	territorio = 520,          -- raio do territorio em torno do ninho
	-- locomocao (clipes sao no lugar; velocidades casadas com os clipes)
	andarVel = 3.2, andarRitmo = 1.5,       -- clipe Andar calibrado a 3,2 studs/s -> 4,8 studs/s
	correrVel = 13, correrRitmo = 1.3,      -- clipe Correr calibrado a 13 studs/s -> ~17 studs/s
	vooVel = 34, vooRapidoVel = 55,
	giroAndar = 26, giroCorrer = 38, giroVoo = 42, giroParado = 40,
	alturaCruzeiro = 48, folgaVoo = 34, vSubida = 24,
	inclinacaoMax = 0.6,       -- rampa maxima a pe (dy/dx)
	tetoMinVoo = 140,          -- precisa de ceu livre acima para decolar/voar
	distPreferirVoo = 260,     -- acima disto, ir voando se o caminho a pe for longo
	-- rotina e necessidades (0..1)
	fomeTaxa = 1 / 300, sedeTaxa = 1 / 220, sonoTaxa = 1 / 500,
	limiarNecessidade = 0.7,
	tempoMinEstado = 4,
	-- coleta do ovo
	coletaSegundos = 6, coletaDist = 12,      -- 26/12: 6 s segurando, encostado no ovo; levar golpe solta
	-- frequencia de decisao
	tickCalmo = 1.0, tickAtivo = 0.25, distJogadorAtivo = 600,
	-- LOD comportamental: sem jogador a menos de distJogadorLonge, decide a cada tickDormente e so rotinas paradas
	-- (eventos do ninho/ataque acordam a IA na hora: 'urgente')
	tickDormente = 2.5, distJogadorLonge = 1500,
	-- espaco pessoal (vale fora do ninho): perto e visivel -> alerta; muito perto por toleranciaProximo s -> defesa propria
	espacoPessoal = 75, espacoCritico = 34, toleranciaProximo = 4,
	soNinho = true, pertoNinho = 150,      -- 29/12 (usuario): longe do ninho os dragoes so encaram; atacam perto dele, se apanharem ou se levarem o ovo. O Wyvern ataca quem chega perto dele
	-- investigacao da ultima posicao de uma presenca que sumiu (janela para comecar, tempo farejando/olhando)
	investigarJanela = 40, investigarTempo = 7,
	-- a IA pede ataque ate distAtaqueMax (alem de distAtaque exige linha de visao); o Combate escolhe golpe/habilidade
	distAtaqueMax = 150,
	-- convivencia: distancia minima entre destinos/posicoes de dragoes diferentes (patrulha, poleiros)
	distEntreDragoes = 90,
	-- DERROTAVEL (usuario 30/10): vida, recuperacao apos derrota, regeneracao fora de combate (sem dano ha regenApos s)
	vidaGuardiao = 2800, tempoRecuperacao = 120, regenVida = 40, regenApos = 18,      -- 26/12 (regra 20, PROVISORIO): adulto 2800; quem foge da luta perde o que tirou
	cacaAerea = 70,            -- quem pegou o ovo ou feriu o dragao e se afastou mais que isto e perseguido pelo ar
	-- combate aereo: alvo a mais de alturaAlvoNoAr acima do chao = voando; distancia mantida na perseguicao
	alturaAlvoNoAr = 22, distCombateAr = 38,
	-- LUTA POR FASES (26/12, pedido do usuario: mais dificil; numeros PROVISORIOS). ate = vida; combo = golpes seguidos; pausa = s entre sequencias;
	-- vel = studs/s correndo; giro = graus/s; recarga e dano = multiplicadores
	luta = {
		entre = {0.08, 0.28}, bote = 36,
		fases = {
			{ate = 1.01, combo = {2, 3}, pausa = {0.8, 1.5}, vel = 24, giro = 80, recarga = 0.9, dano = 1},
			{ate = 0.65, combo = {2, 4}, pausa = {0.5, 1.0}, vel = 28, giro = 100, recarga = 0.72, dano = 1.1},
			{ate = 0.35, combo = {3, 5}, pausa = {0.25, 0.65}, vel = 32, giro = 120, recarga = 0.55, dano = 1.2},
		},
	},
	-- CACADA de quem leva o ovo (ou feriu e fugiu): pessoa corre a 20 (com o ovo, 17); vel no chao, velVoo no ar; voarDe = distancia para decolar
	caca = {vel = 30, giro = 110, velVoo = 62, voarDe = 70, rugido = 0.9,
		rasante = {vel = 74, giro = 55, aviso = 0.6, raio = 13, dano = 24, ate = 170, cada = {3.5, 6}}},
	-- 28/12: o que muda em cada forma. Wyvern (oficial): voa mais rapido que os dragoes, corre menos no chao, luta mergulhando. PROVISORIO
	formas = {
		Wyvern = {
			soNinho = false,
			vidaGuardiao = 2500, andarVel = 6.6, vooVel = 38, vooRapidoVel = 62, giroVoo = 54, vSubida = 28, distCombateAr = 25, distGuarda = 22, voaNaLuta = {espera = {11, 18}, longe = 62, alto = 24},
			luta = {entre = {0.08, 0.28}, bote = 34, fases = {
				{ate = 1.01, combo = {2, 3}, pausa = {0.8, 1.5}, vel = 21, giro = 95, recarga = 0.9, dano = 1},
				{ate = 0.65, combo = {2, 4}, pausa = {0.5, 1.0}, vel = 24, giro = 115, recarga = 0.72, dano = 1.1},
				{ate = 0.35, combo = {3, 5}, pausa = {0.25, 0.65}, vel = 27, giro = 135, recarga = 0.55, dano = 1.2},
			}},
			caca = {vel = 25, giro = 125, velVoo = 70, voarDe = 42, rugido = 0.9,
				rasante = {vel = 82, giro = 62, aviso = 0.5, raio = 11, dano = 26, ate = 180, cada = {3, 5.5}}},
		},
	},
}
