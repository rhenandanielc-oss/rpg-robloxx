-- ConfigKitLobo (ModuleScript em ReplicatedStorage.LoboAncestral) - parametros do kit do Lobo Ancestral.
-- TODOS OS NUMEROS SAO [PROPOSTA] para prototipo no place isolado; nao sao regra oficial. Ajustar aqui.
-- 16/11/2026: alinhado a REFERENCIAS_PODERES_E_EFEITOS.md v6.2 §2 (Documents\RPG_Roblox): elementos Natureza e Ar (decisao
-- do usuario), Uivo +20% vel/+25% esquiva 8 s, Salto 8-50 sem alvo + planeio + encadeavel, Instinto raio 80 + marca da presa.
-- Mordida e garra basicas NAO ocupam slots. 2 passivas + 3 ativas (decisao do usuario 10/11).
return {
	PROPOSTA = true,
	Versao = "v6.2",
	Elementos = {"Natureza", "Ar"},
	Energia = {max = 100, regenPorS = 5},
	Vida = 400,
	VidaLoboSelvagem = 40,  -- 23/12 r2: 35 -> 40 (luta com mais movimento ficou 37-57 s; alvo 45-75 s). 23/12 [PROVISORIO] lobo SEM dono (alcateia): decisao do usuario = luta de ~1 min contra os 3, so a vida dos selvagens muda (dano e PvP iguais)
	Basico = {               -- fora dos slots (alcance >= ombro ~6, regra §0d)
		Mordida = {dano = 10, alcance = 7, cone = 70, recarga = 1.0, clipe = "Mordida", marcador = "Contato"},
		Garra   = {dano = 8,  alcance = 5.3, cone = 80, recarga = 0.9, clipe = "Garra",   marcador = "Contato"},
	},
	Esquiva = {chanceBase = 0.05},
	-- 20/12 IDADES [PROVISORIO]: tamanho/vida/dano/forca/esquiva = ESTATISTICAS_POR_IDADE.md [PROPOSTA]. vel = velocidade final em relacao
	-- ao Adulto (o documento propoe 115% para o Filhote; com a perna 0,40 daria 3 passos por segundo a mais: fica para o usuario decidir).
	-- tamanho do Filhote: 0,40 -> 0,33 -> 0,27 a pedido do usuario em 20/12 ("menor ainda").
	-- 20/12 lote "Cuidar do lobo" (modulo CuidadoLobo; decisoes do usuario: fome leve e nunca morre, comida da caca, gestos e bonus pequeno fora
	-- do PvP). Todos os numeros [PROVISORIO]. fome: cheio -> vazio em duraSeg de jogo; vinculo: ganho por fonte e teto por dia
	-- (car = carinho, com = comida, pas = a cada passeioStuds juntos, ven = vencer juntos).
	Cuidado = {ligado = true, passo = 5, alcance = 12, semCombate = 8,
		nome = {min = 2, max = 16, espera = 3, verDe = 40, altura = 8.6},
		fome = {inicio = 80, pede = 45, faminto = 15, duraSeg = 5400, vel = -0.08, dano = -0.10, gravaSeg = 300},
		comer = {enche = 35, cheio = 95, espera = 6, seg = 4.2, frente = 6.9},
		-- carinho (20/12, pedido do usuario: colado no lobo, mao no pelo): contato = lateral do ombro, por unidade de tamanho (meia = meia largura
		-- medida na malha; sobe = altura acima do meio Peito-Pescoco1); corpo = distancia do pelo ao centro do jogador; mao = tolerancia do servidor.
		carinho = {espera = 8, seg = 3.4, mao = 2.6, corpo = 1.0, ombro = 0.9, ajoelha = 0.5, contato = {Filhote = {meia = 0.95, sobe = 0.55, corpo = 1.15}, Jovem = {meia = 0.95, sobe = 0.15},
			PreAdulto = {meia = 1.12, sobe = -0.35}, Adulto = {meia = 1.4, sobe = -0.7}, Anciao = {meia = 1.56, sobe = -0.82}}, desconfiado = {nome = "Observar", dur = 4}, reacao = {Filhote = {nome = "RolarBarriga", dur = 6.5},
			Jovem = {nome = "PulinhoBrincar", dur = 1.9}, PreAdulto = {nome = "ConviteBrincar", dur = 3}, Adulto = {nome = "Saudacao", dur = 3.6}, Anciao = {nome = "Sentar", senta = 4}}},
		vinculo = {max = 1000, passeioStuds = 500, ganho = {car = 5, com = 10, pas = 5, ven = 5}, teto = {car = 30, com = 40, pas = 60, ven = 60},
			niveis = {{nome = "Novo amigo", desde = 0}, {nome = "Companheiro", desde = 100, libera = "Sentar junto"},
				{nome = "Leal", desde = 300, libera = "Uivar junto", dano = 0.03}, {nome = "Inseparável", desde = 700, dano = 0.05}}},
		gestos = {SentarJunto = {nivel = 2, nome = "Sentar", senta = 600}, UivarJunto = {nivel = 3, nome = "Uivo", dur = 4}},
		jeito = {inicio = 40, max = 200, passo = 1, abandonoSeg = 600, puxa = {car = "Calmo", com = "Calmo", pas = "Brincalhao", ven = "Corajoso"},
			ritmo = {Brincalhao = 0.7, Calmo = 1.3, Corajoso = 1, Desconfiado = 1},
			gestos = {Brincalhao = {{nome = "ConviteBrincar", dur = 3}, {nome = "PulinhoBrincar", dur = 1.9}, {nome = "PerseguirRabo", dur = 3.6}},
				Calmo = {{nome = "Sentar", senta = 12}, {nome = "Bocejar", dur = 2.4}, {nome = "Espreguicar", dur = 4}},
				Corajoso = {{nome = "Uivo", dur = 4}, {nome = "Cavar", dur = 4}, {nome = "Sacudir", dur = 1.8}},
				Desconfiado = {{nome = "Observar", dur = 4.5}, {nome = "Farejar", dur = 4}, {nome = "OlharTras", dur = 4}}}},
		caca = {pasta = {"Fauna_Floresta_Piloto"}, corpoSeg = 90, corpoSemDono = 40, volta = 120, folga = 2, especies = {
			Cervo = {nome = "Cervo-do-Bosque", vida = 60, carne = 3, cai = "Derrota", caido = "Caido", caiSeg = 1.2},
			Javali = {nome = "Javali Silvestre", vida = 90, carne = 4, cai = "Derrota", caido = "Derrotado", caiSeg = 1.2}}}},
	-- 20/12 lote "Lobo companheiro" (decisao do usuario: "tem uma hora exata e longa, porem determinadas acoes podem antecipar"): desde =
	-- segundos exatos de idade (conta offline): Jovem 6 h, Pre-adulto 24 h, Adulto 72 h, Anciao 15 dias. acoes do lobo com o dono adiantam
	-- (segundos por acao; passear = a cada passeioStuds andados juntos), ate tetoDia por dia. Ficar perto parado nao adianta mais. [PROVISORIO]
	-- medo (Filhote): nao luta; foge para tras do dono. seg = dura apos o ultimo golpe; dist = atras do dono; raio = agressor longe: passa.
	-- acoes (nos estagios) = habilidades liberadas [A CONFIRMAR].
	Idade = {ligado = true, perto = 60, adianta = {vencer = 600, missao = 3600, passear = 600, comer = 300}, passeioStuds = 500, tetoDia = 43200, passoTamanho = 0.004, passoSeg = 0.12, recem = {k = 0.8, seg = 1800},   -- passo: cresce no maximo 0,4% a cada 0,12 s
		medo = {seg = 8, dist = 4, raio = 45, seguir = 2.5, parar = 1, ganido = 6},
		ativas = {SaltoPredatorio = true, Investida = true, UivoAncestral = true},
		estagios = {
			{nome = "Filhote", chave = "Filhote", rotulo = "Filhote", desde = 0, tamanho = 0.27, vida = 0.30, dano = 0.30, forca = 0.30, vel = 0.82, esquiva = 1.20, montar = false, medo = true, acoes = {}},
			{nome = "Jovem", chave = "Jovem", rotulo = "Jovem", desde = 21600, tamanho = 0.71, vida = 0.50, dano = 0.55, forca = 0.55, vel = 0.90, esquiva = 1.10, montar = false, acoes = {SaltoPredatorio = true}},
			{nome = "PreAdulto", chave = "Pre-adulto", rotulo = "Pré-adulto", desde = 86400, tamanho = 0.95, vida = 0.75, dano = 0.80, forca = 0.80, vel = 0.96, esquiva = 1.05, montar = false, acoes = {SaltoPredatorio = true, Investida = true}},
			{nome = "Adulto", chave = "Adulto", rotulo = "Adulto", desde = 259200, tamanho = 1.15, vida = 1.0, dano = 1.0, forca = 1.0, vel = 1.0, esquiva = 1.0, montar = true, acoes = {SaltoPredatorio = true, Investida = true, UivoAncestral = true}},
			{nome = "Anciao", chave = "Anciao", rotulo = "Ancião", desde = 1296000, tamanho = 1.265, vida = 1.15, dano = 1.10, forca = 1.10, vel = 0.95, esquiva = 0.80, montar = true, acoes = {SaltoPredatorio = true, Investida = true, UivoAncestral = true}},
		},
		padroes = {{nome = "CinzaFloresta", rotulo = "Cinza da Floresta", peso = 50}, {nome = "MarromSelvagem", rotulo = "Marrom Selvagem", peso = 35}, {nome = "AreiaBosque", rotulo = "Areia do Bosque", peso = 15}}},
	-- 20/11 HITBOX DE CONTATO [A TESTAR]: corpo do alvo = capsulas nos OSSOS (acompanham a animacao; cauda e pelos fora) e o golpe
	-- conta da BOCA (Mandibula) / PATA (Mao) do lobo. Antes: caixa fixa da malha (3,7 x 8,5 x 13,4, com cauda) medida da anca.
	Hitbox = {
		capsulasLobo = {{"Pelve", "Peito", 1.3}, {"Peito", "Pescoco1", 1.1}, {"Pescoco1", "Cabeca", 0.8}, {"Cabeca", "Mandibula", 0.6},
			{"EscapulaD", "MaoD", 0.45}, {"EscapulaE", "MaoE", 0.45}, {"CoxaD", "PeD", 0.5}, {"CoxaE", "PeE", 0.5}},
		ignorarOssos = {"Cauda", "Tail", "Pelo", "Juba", "Orelha", "Palpebra", "Ear", "Fur", "Hair", "Raiz", "Root"},
		raioGenerico = 0.22,          -- outras criaturas com ossos: raio = menor lado da caixa x 0,22 (cada especie pode publicar o seu)
		boca = 0.9,                   -- ponta do focinho = Mandibula + 0,9 na direcao pescoco->mandibula
		contatoMordida = 1.0, contatoGarra = 1.0, contatoSalto = 1.5, corpoInvestida = 0.6,
		preverMordida = 1.6, preverGarra = 1.5, tContato = 0.45,   -- IA: so ataca se a boca/pata vai tocar (bote ~0,6 + velocidade x tempo ate o contato)
	},
	-- 19/11 GOLPES POR PORTE, QUEDA E FINALIZACAO (contrato geral das domesticaveis; prototipo no Lobo) [PROPOSTA]/[A TESTAR]
	-- Regras oficiais usadas (REFERENCIAS_PODERES_E_EFEITOS v6.2 §0b-0d): porte = ombro (ou comprimento / 2,5) x tamanho da idade;
	-- pequeno < 3, medio 3-8, grande 8-16, colossal >= 16; teto de lentidao 60%; >= 4 s entre atordoamentos (queda conta como
	-- atordoamento); colossal sofre metade da duracao; Forca (indice §0c) resiste a derrubada. O resto e proposta deste prototipo.
	Controle = {
		porte = {ombro = 6.2, idade = "Adulto", forca = 20},              -- Lobo Ancestral Adulto (§0c): ombro 6,2 / medio / Forca 20
		tamanhoIdade = {Filhote = 0.40, Jovem = 0.65, ["Pre-adulto"] = 0.85, Adulto = 1.0, Anciao = 1.10},
		forcaIdade = {Filhote = 0.30, Jovem = 0.55, ["Pre-adulto"] = 0.80, Adulto = 1.0, Anciao = 1.10},
		classes = {{"pequeno", 3}, {"medio", 8}, {"grande", 16}, {"colossal", math.huge}},
		golpes = {Mordida = {impacto = 1.0}, Garra = {impacto = 0.8}, SaltoPredatorio = {impacto = 1.6}, Investida = {impacto = 2.0}},
		-- chance final = base x impacto x fatorPorte(atacante - alvo, em classes) x fatorForca (forca do atacante / forca do alvo)
		porteRelativo = {[-3] = 0.05, [-2] = 0.2, [-1] = 0.55, [0] = 1.0, [1] = 1.3, [2] = 1.6, [3] = 1.8},
		forcaMinMax = {0.35, 1.5},
		lento = {chance = 0.30, fracao = 0.25, dur = 1.5},                 -- golpe comum: passo mais curto por um instante
		manca = {chance = 0.14, fracao = 0.45, dur = 2.0, impactoMin = 1.0}, -- pata falha: claudica
		queda = {chance = 0.16, dur = 3.0, extraEnfraquecido = 2.5,   -- r2 20/11: alvo ja enfraquecido (Vida <= finalizar.vidaAlvoMax) demora mais a levantar [A TESTAR]
			 impactoMin = 1.6, intervaloMin = 4.0, levantarVel = 1.5, -- derruba (Vida > 0)
			 -- r3 20/11: queda LATERAL propria (o caido fica de lado, barriga exposta). Lado de baixo: cai para LONGE do atacante
			 -- (barriga voltada para quem bateu); parede/corpo/sem chao/desnivel do lado das pernas ou das costas: tenta o outro;
			 -- nenhum livre: o de mais espaco (limitacao registrada no log). Medidas x escala do modelo [A TESTAR]
			 lateral = {clipeQueda = "QuedaLado", clipeCaido = "CaidoLado", clipeLevantar = "LevantarLado",
				pernas = 4.0, costas = 1.8, alturaSonda = 1.2, desnivelMax = 1.6,
				barrigaE = 1,      -- caido sobre o lado E: a barriga aponta para +RightVector do modelo (medido no Studio 20/11)
				-- 29/11 (so visual; durações do controle intactas): com controle mais curto que o tombo + caidoMinVisivel, o tombo
				-- acelera para durar dur - caidoMinVisivel (nunca menos que tomboMin) e o lobo fica caido um instante antes de levantar
				caidoMinVisivel = 0.18, tomboMin = 0.5}},
		tetoLentidao = 0.60,
		duracaoPorte = {pequeno = 1.15, medio = 1.0, grande = 0.8, colossal = 0.5},
		pvp = {fatorDur = 0.5, janela = 12, maxSeguidos = 2, imuneSeg = 8},   -- criatura de jogador: controle curto e com resistencia a repeticao
		-- 20/11 finalizacao PROPRIA DO LOBO (outras especies terao a sua): morde o pescoco do caido, PUXA ate a boca e ESTRANGULA
		-- (segura sacudindo) antes do desfecho; interrompivel o tempo todo; se o lobo for ferido durante o estrangulamento, solta
		-- r2 (20/11, correcao do usuario): o lobo vai ao MEIO do corpo do caido, no FLANCO/barriga, morde e sacode a PROPRIA
		-- cabeca (clipe proprio Hab_MordidaFlanco); nao puxa, nao estrangula, nao mexe no corpo do alvo. Outras especies: a sua.
		estilo = {nome = "Lobo: mordida no flanco + sacudidas da cabeca", clipe = "Hab_MordidaFlanco",
			raioTronco = 1.3,        -- capsula Pelve-Peito do lobo deitado (superficie do flanco)
			frenteBoca = 5.06,       -- medido no Studio 20/11: pivo -> focinho no Contato (altura 0,74; deriva <= 0,1 nas sacudidas)
			contato = 0.9,           -- boca -> superficie do TRONCO no Contato (senao cancela: sem encaixe)
			contatoSegurar = 1.3,    -- durante as sacudidas (senao cancela: perdeu contato)
			ajusteMax = 1.5, giroMax = 135,  -- encaixe durante o rosnado (studs / graus); r9: chega de lado e orbitava; gira no lugar rosnando (patas deslizam: falta clipe de giro curto)
			preparo = 4.0,           -- r7: ponto de preparacao 4 studs para fora do flanco (entra perpendicular ao corpo)
			arcoFolga = 3.0,         -- contorna o corpo por esta distancia alem da cabeca/cauda quando esta do outro lado
			-- 30/11 (opcao (c) do usuario): a decisao estima o caminho real ate o flanco; nao cabendo, poupa logo
			caminhoPoupa = true, caminhoTolAng = 45, caminhoFolga = 0.3, caminhoMargem = 1.8, caminhoMargemOrdem = 2.3, caminhoMargemOrdemMin = 3.0,   -- 02/12 (b): so a ORDEM do dono; calibrado em Play (golpe de frente: >=4,1 s restantes termina; menos recusa no pedido)   -- calibrado 30/11: 20 ensaios (abandonadas >= +1,98 s; sucessos <= +1,67 s)
			cancelaDano = 1,
			-- r3 20/11: alvo deitado DE LADO (CaidoLado). A barriga lateral fica 0,43 x (Peito-Pelve) a frente da coluna, na
			-- altura do tronco; clipe proprio com a boca no meio da barriga (Blender: boca 0,14-0,34 do tronco, 0,49-0,54 entre
			-- peito e pelve). Medidas como fracao do comprimento Peito-Pelve, entao valem para qualquer escala.
			clipeLado = "Hab_MordidaFlancoLado",
			ladoDesloc = 0.156,      -- centro real do tronco deitado de lado: deslocado da coluna para a barriga
			ladoRaio = 0.272,        -- meia largura do tronco deitado (centro -> superficie da barriga)
			frenteBocaLado = 5.46},  -- pivo -> focinho no Contato do clipe lateral (Blender 5,73 x 0,953 do clipe aprovado) [A TESTAR]
		finalizar = {anuncio = 0.9, alcance = 7.5, cone = 120, vidaMin = 0.30, ameacaRaio = 25, folgaTempo = 0.8, clipeAnuncio = "Rosnar",
			abordarAte = 14, vigiarDist = 8, energiaMin = 10,
			vidaAlvoMax = 0.35, ordemAlcance = 10},   -- 01/12: ordem do dono ate 10 studs da superficie do caido [PROVISORIO];  -- IA: so finaliza alvo enfraquecido (acima disso aproveita a queda com golpes normais) e que chega antes de levantar
	},
	-- 19/11: esquiva VISIVEL (ativa da IA e passiva sorteada): pequeno "teleporte" lateral validado no servidor [A TESTAR]
	EsquivaVisual = {dist = 5, dur = 0.12, intervalo = 0.7, desnivel = 2.5, largura = 3.2, comprimento = 10,
		diagonal = 0.8, distCurta = 3.5},   -- 19/11: diagonais afastando do atacante e lateral curta antes de desistir [A TESTAR]
	Movimento = {vizinhoDesde = 3, vizinhoPeso = 1.1, vizinhoVel = 6,   -- 22/12 [PROVISORIO] dois companheiros juntos: abre para o lado e desencosta (nada entra em nada)
		andar = 3.02, trote = 7.67, corrida = 21.43, distSeguir = 9, distParar = 6, -- velocidades = as dos clipes (sem patinar)
		-- 08/12 [PROVISORIO] lote "lobo acompanha o dono em curvas": marcha escolhida pela folga (com histerese) e pelo angulo
		-- ate o dono; Trote/Corrida andam so para a frente com giro limitado (mesmos tetos da IA: 110 e 75 graus/s), passada no
		-- ritmo da velocidade real (sem patinar). Andar -> Trote: folga > troteDesde, ou dono a mais de troteAng graus com folga
		-- > troteAngFolga (vira trotando, o Andar so gira 30/s). Trote -> Corrida: folga > corridaDesde e angulo <= corridaAngEntra.
		-- Corrida -> Trote: folga < corridaAte ou angulo > corridaAngMax. Trote -> Andar: folga < troteAte e angulo < troteAng.
		-- Corrida acompanha o dono: v = vDono + ganhoAlcance x (folga - folgaCorrida), entre corridaMin x corrida e corrida
		-- (com o dono correndo a 16 o lobo galopa atras dele a ~folgaCorrida, sem alternar galope/trote). Trote com o dono andando
		-- (vDono > 1,3 x andar): v = vDono + ganhoAlcance x (folga - folgaTrote), entre troteMin x trote e trote; nesse caso
		-- Trote -> Andar so com o dono abaixo de 1,3 x andar (sem alternar andar/trotar com o dono devagar).
		-- Chegada: v <= vDono + raiz(2 x frear x (folga - folgaParar)) (para na folga de parada sem passar; vDono negativo
		-- = dono vindo de encontro). Corrida so enquanto esse teto >= corridaMin x corrida (senao galope em camera lenta: trota).
		-- acel/frear em studs/s2; frearForte = freada quando a velocidade passa do teto de chegada (dono parou de repente
		-- ou vem de encontro correndo). margemEncontro: com o dono vindo de encontro a folga de parada cresce
		-- margemEncontro x velocidade de aproximacao (s x studs/s); dono parado/se afastando = folgaParar sem mudanca.
		giroTrote = 110, giroCorrida = 75, troteDesde = 7, troteAte = 4, troteAng = 45, troteAngFolga = 3.5,
		corridaDesde = 12, corridaAte = 6, corridaAngEntra = 45, corridaAngMax = 60, corridaMin = 0.74, ganhoAlcance = 1.5, folgaCorrida = 8, folgaTrote = 4.5, troteMin = 0.55,
		acel = 16, frear = 14, frearForte = 28, margemEncontro = 0.4,
		-- 08/12 [PROVISORIO]: o lobo do dono segue/para pela folga = distancia horizontal do dono ate a pegada do lobo (caixa visivel: focinho -7,02, cauda +6,37, lados +-1,85; corretivo 08/12: antes era radial menos a frente, real so com o dono a frente;
		-- antes: centro a 9/6 = cabeca do lobo sobre o jogador). distSeguir/distParar ficam so como registro; a mesma diferenca de 3 entre seguir e parar foi mantida.
		folgaSeguir = 5.5, folgaParar = 2.5,
		-- 09/12 [PROVISORIO] lote "Lobo companheiro completo". Freada: chegando na folga de parada ainda correndo, freia entre
		-- frearForte e frearMax (studs/s2) mirando freadaFolga e nunca abaixo de freadaMin; com o dono vindo de encontro acima de
		-- encontroVel (studs/s), a ate encontroAng graus e folga < encontroDesde, o lobo abre para o lado.
		frearMax = 45, freadaFolga = 1.5, freadaMin = 0.8, encontroVel = 8, encontroAng = 40, encontroDesde = 14, encontroPassa = 2.8, virarDonoAte = 8,
		-- dono parado dentro do corpo (folga < licencaEm) por licencaEspera s: o lobo anda ate folga licencaAte, a licencaVel studs/s
		licencaEm = 0.1, licencaEspera = 0.5, licencaAte = 1.2, licencaVel = 4.5,
		-- Chao: sobe ate degrau (studs) por vez; nao desce borda maior que bordaMax; patasDesnivel = diferenca maxima entre patas
		-- de tras e da frente para inclinar; sobe_s/desce_s = velocidade maxima da correcao de altura.
		assentaChao = true,                                               -- patas no chao (rampas e degraus)
		-- correndo, a pata alcanca alem do ponto de apoio: tras/frente em studs (cresce com a velocidade, s); parado = 0
		alcanceTras = 2.8, alcanceFrente = 2.8, alcanceMin = 0.8, alcanceS = 0.13, inclinaRapido = 28,
		degrau = 2.5, bordaMax = 5, patasDesnivel = 3.4, sobe_s = 24, desce_s = 20,
		-- Obstaculo: para a livreMin do focinho; encostado gira giroBarrado graus/s; rota (PathfindingService) com rotaRaio de
		-- folga do corpo, avanca de ponto a rotaPerto studs.
		livreMin = 0.8, giroBarrado = 70, rotaRaio = 2.5, rotaPerto = 3, esperaBarrado = 4, esperaAndou = 3,
		ritmoPasso = 0.06},   -- so manda ritmo novo do clipe pela rede se mudar mais que isto
	-- 09/12 [PROVISORIO]: gestos do lobo com o dono parado (espera s sem mover; depois um a cada min..max s). Clipes ja aprovados.
	-- 09/12 [PROVISORIO] pedido do usuario: parado, o corpo nao fica estatico (clipe RepousoVivo). So o lobo a pe com o dono.
	RepousoVivo = {ligado = true, fade = 0.5},
	-- 10/12 [PROVISORIO] lote "Lobo na agua" (decisoes do usuario): raso = pisa no fundo; funda = nada com a cabeca fora; montado nao
	-- entra na funda; nadando so a Mordida. calado = quanto do corpo fica dentro da agua (studs; agua mais funda que isso = nada).
	Nado = {ligado = true, calado = 5.2, vel = 7, margemSai = 1.8, sacodeApos = 1, sacodeDur = 2, degrauMargem = 2.5},
	Gestos = {ligado = true, espera = 8, min = 12, max = 25, semCombate = 10, lista = {
		{nome = "Observar", dur = 4.5}, {nome = "Farejar", dur = 4}, {nome = "Bocejar", dur = 2.4}, {nome = "Sacudir", dur = 1.8}, {nome = "Espreguicar", dur = 4}, {nome = "Sentar", senta = {8, 16}}, {nome = "Cavar", dur = 4}, {nome = "Uivo", dur = 4}},
		-- 20/12 [PROVISORIO]: o filhote brinca (4 clipes proprios) e para menos tempo; o jovem mistura; ferido, choraminga; reencontro = saudacao
		saudarDist = 45, ferido = 0.35,
		ritmo = {Filhote = {espera = 4, min = 5, max = 11}, Jovem = {espera = 6, min = 8, max = 16}},
		porIdade = {
			Filhote = {{nome = "ConviteBrincar", dur = 3}, {nome = "PulinhoBrincar", dur = 1.9}, {nome = "PerseguirRabo", dur = 3.6}, {nome = "RolarBarriga", dur = 6.5}, {nome = "Observar", dur = 4.5}, {nome = "Bocejar", dur = 2.4}, {nome = "Sentar", senta = {4, 7}}},
			Jovem = {{nome = "ConviteBrincar", dur = 3}, {nome = "PulinhoBrincar", dur = 1.9}, {nome = "PerseguirRabo", dur = 3.6}, {nome = "Farejar", dur = 4}, {nome = "Cavar", dur = 4}, {nome = "Sacudir", dur = 1.8}, {nome = "Sentar", senta = {5, 10}}}}},
	-- 20/11 MONTARIA (decisoes do usuario: igual ao Crocodilo, poderes montado, cavaleiro igual ao Blender, Espaco pula) [PROPOSTA]
	-- raiz = osso Raiz (repouso) no espaco do pivo do modelo, MEDIDO no Studio (base do caminho do cavaleiro exportado do Blender).
	Montaria = {
		raio = 10, junta_inicio = 0.35, timeout = 0.6,
		vel_trote = 7.67, vel_corrida = 21.43,           -- = clipes Trote/Corrida (sem patinar); WASD = trote, Shift = corrida
		-- r4 (26/11, "menos duro"): resposta mais rapida, velocidades iguais. Antes: acel 9, frear 14, giro 90/110/75. [PROPOSTA]
		acel = 16, frear = 22, giro_parado = 150, giro_trote = 180, giro_corrida = 140,   -- graus/s (teto do giro)
		giro_ganho = 6, giro_alfa = 720,               -- giro = erro x ganho (ate o teto), com aceleracao angular maxima (graus/s2)
		vel_andar = 3.02, giro_andar = 45,             -- PASSO montado (Ctrl): velocidade do clipe Andar; curva AndarCurvaE/D (a pe: 30)
		virar_ang = 110, virar_vel = 2.2,              -- parado e direcao para tras: VirarE/D no lugar, clipe 2,2x
		partida_vel = 1.6, freada_vel = 2.0,           -- Partida/Freada aceleradas (rampa de velocidade casada ao clipe)
		inclina_max = 9, inclina_fator = 0.6, inclina_altura = 3,   -- corpo inclina para dentro da curva (graus; fracao da fisica)
		degrau_max = 2.5, subida_s = 12, pulo_clipe = "Salto",
		-- r5 (27/11) pulo comum montado em fases [PROPOSTA]: arco real do pivo (somado ao do clipe), clipe a 0,9x, preparo mais
		-- curto correndo, freio no preparo e no pouso, avanco no ar, saida (tempo do clipe) por comando
		pulo_altura = 2.6, pulo_vel = 0.9, pulo_preparo_corrida = 0.2, pulo_freio = 0.3, pulo_avanco = 0.85, pulo_vmin = 4,
		pulo_pouso = 0.3, pulo_giro = 60, pulo_saida_corrida = 1.08, pulo_saida_marcha = 1.3, pulo_saida_fade = 0.25, pulo_queda_s = 30, pulo_fade_mov = 0.25, pulo_folga_clipe = 2.4,   -- folga: pes sobem ~2,4 no apice do clipe (medido)
		-- r6 [PROPOSTA]: gravidade da queda apos bater no ar (= a do proprio arco: 2,6 no meio de 0,53 s de voo); pulinho no lugar
		-- quando a parede ja esta no focinho antes da decolagem; prazo maximo de recuperacao antes de aceitar novo pulo
		pulo_gravidade = 73, pulo_parede_escala = 0.35, pulo_recupera_max = 1.5,
		-- 24/11 (usuario: "faltou a mordida", "boneco sentado no ar"): montado, V/B com alvo a frente (cone/alcance) = BOTE:
		-- o lobo vira e avanca ate a boca/pata encostar (o dano continua so com CONTATO real, validado pelo kit).
		assist_extra = 3, assist_cone = 80, assist_tempo = 0.5, assist_vel = 24, assist_giro = 540,
		desnivel_lado = 1.6,                             -- r3: chao do ponto de apoio (subir/descer) no maximo 1,6 acima/abaixo do lobo
		cavaleiro_dy = -0.55,                            -- 24/11 medido: base do quadril a 6,62 do pivo; sela 6,07 -> desce 0,55
		raiz = Vector3.new(0, 0, -1.3503),             -- medido 23/11: Raiz a (0, 0, -1,35) do pivo = RAIZ_B do Blender (escala 1:1)
	},
	-- bonus aditivos somados numa tabela unica, com teto. Esquiva total = base 5% + bonus (teto 30%) = 35% no maximo (decisao do
	-- usuario: teto de esquiva 35%; noite 10% + Uivo 25% = 35% de bonus -> 30%). Velocidade: noite 12% + Uivo 20% = 32% cabe.
	Acumulo = {tetoVelocidade = 0.35, tetoEsquiva = 0.30, tetoDano = 0.25},
	-- vantagem ambiental oficial da Floresta (10-15%) NAO entra nesta tabela e nao e reaplicada pelo kit
	CacadorNoturno = {
		noiteInicio = 18.5, noiteFim = 5.5, histerese = 0.1, intervalo = 1.0,      -- Lighting.ClockTime lido so no servidor
		velocidade = 0.12, esquiva = 0.10, danoFisico = 0.12,                     -- so mordida/garra e golpes fisicos do kit
	},
	InstintoCaca = {
		raio = 80, intervalo = 1.0, rastroSeg = 8, atrasoMin = 1.0,              -- pegadas de inimigos vistos (com linha de visao), sempre atrasadas
		ninhoRaio = 150, ninhoIntervalo = 30, ninhoErroGraus = 30,                -- pista de ninho: so direcao aproximada, sem posicao
		marcaSeg = 8, marcaDano = 0.10,                                           -- presa marcada (alvo do Salto ou quem o lobo acerta): +10% so nela
		-- "revela inimigos escondidos em vegetacao": [PENDENTE] - nao ha sistema de esconderijo no place de teste
	},
	SaltoPredatorio = {
		alcanceMin = 8, alcanceMax = 50, voo = 0.44, planeio = 0.6, raioAcerto = 6, multDano = 1.2,
		folgaPouso = 5.8, raioAcertoSuperficie = 8.5,                -- r5 18/11: pouso/acerto medidos a SUPERFICIE do alvo [A TESTAR]
		recarga = 8, energia = 20, energiaSemAlvo = 12,
		cadeiaJanela = 2.0, cadeiaFatorEnergia = 0.5,            -- 2o salto em ate 2 s apos pousar: sem recarga, metade da energia
		clipe = "Hab_SaltoPredatorio", decolagem = 0.42, golpe = 0.86, alturaArco = 0.18,      -- altura = 18% da distancia
		apiceClipe = 0.64,                                       -- o clipe congela aqui durante o planeio (meio do voo)
		desnivelMax = 8,                                         -- 17/11: pouso no chao real; desnivel maximo (studs) [A TESTAR]
		anteciparMax = 10,                                       -- 17/11: alvo em movimento: correcao maxima do ponto de pouso [A TESTAR]
	},
	UivoAncestral = {
		duracao = 8, velocidade = 0.20, esquiva = 0.25, recarga = 20, energia = 20,
		clipe = "Hab_UivoAncestral", buffInicio = 0.6, fadeVisual = 1.5,
	},
	-- 17/11: IA de DEFESA do guardiao de TESTE (sem dono). Nao e IA do jogo principal. Todos [PROPOSTA]/[A TESTAR].
	IA_Guardiao = {
		intervalo = 0.2, raioAmeaca = 22, raioAlerta = 45, aproximacao = 3,   -- ameaca: perto, ou chegando >= 3 studs/s ate 45
		calmaSeg = 5, coleira = 25, voltaPostoDist = 3, giroGrausS = 180,      -- sem ameaca 5 s -> calmo e volta ao posto
		uivoAte = 30, investidaAte = 17, saltoDesde = 18,                       -- escolha: Uivo -> Mordida (<=8) -> Investida (<=17) -> Salto (18-50)
	},
	-- 19/11: IA ESTRATEGICA do lobo sem dono (modulo LoboIA, prototipo no place isolado; nao integrada). Gatilhos de ameaca e
	-- coleira continuam os do IA_Guardiao acima. Todos [PROPOSTA]/[A TESTAR].
	-- 10/12 [PROVISORIO] lote "Lobo selvagem vivo" (decisoes do usuario): so o lobo SEM dono. Dorme de dia; de noite patrulha mais e
	-- uiva; avisa ~3 s antes de atacar (golpe = reage na hora; quem recua e deixado em paz). ligado/aviso = false: como antes.
	VidaSelvagem = {
		ligado = true, aviso = false,                      -- 14/12: sem rosnar antes de atacar (decisao do usuario)
		pausa = {3, 8}, patrulhaRaio = {9, 20}, patrulhaPontos = {2, 3}, andarMax = 30,   -- s entre atividades; studs em volta do posto
		dormirSeg = {40, 80}, acordaRaio = 24, aguaRaio = 24, focinho = 6.2, beberDesnivel = 0.6, deitaBaixa = 0.35,              -- focinho: pivo ate a boca bebendo
		dia = {patrulha = 4, dormir = 4, beber = 2, lamber = 2, olhar = 3, viajar = 4, sentar = 2, cavar = 1, espreitar = 1.5},   -- 14/12: viajar = passeio entre tocas               -- peso de cada atividade
		noite = {patrulha = 6, uivo = 3, beber = 2, lamber = 1, olhar = 2, viajar = 5, sentar = 1.5, espreitar = 1.5},
		sentarSeg = {5, 10}, espera = {dormir = 60, beber = 60, uivo = 45, lamber = 40, viajar = 40, sentar = 40, cavar = 70, espreitar = 60},                       -- s ate poder repetir
		avisoSeg = 3, avisoMax = 6, avisoAvanca = 10, avisoPerto = 9, avisoFolga = 2,
	},
	-- 11/12 [PROVISORIO] lote "Alcateia e caca" (decisoes do usuario): 3 lobos sem dono; na briga cercam e so maxMordendo mordem por vez;
	-- com fome cacam (cervo, lebre, Javali Silvestre), comem alguns segundos e saem. ligado = false: cada lobo por si, sem caca.
	-- 11/12 [PROVISORIO] lote "Desempenho no celular" (decisoes do usuario): lobo sem dono a mais de pausaDist de todos os jogadores
	-- pausa (IA, passos e animacoes congeladas). No celular (toque sem teclado), passos/rastro/brilho so ate celularPerto da camera.
	Desempenho = {pausaLigada = true, pausaDist = 300, celularPerto = 60},
	-- 11/12 [PROVISORIO] lote "Refugio da retirada" (decisoes do usuario; piloto so no Lobo): lobo de jogador incapacitado cai e fica
	-- deitado; dono semCombateSeg sem combate -> vai ao refugio; Chamar so depois de chamarSeg, com vidaVolta da vida, que sobe
	-- regenVidaPorS por segundo (parando regenEsperaSeg depois de cada golpe) ate encher.
	Refugio = {semCombateSeg = 10, chamarSeg = 60, vidaVolta = 0.25, regenVidaPorS = 2, regenEsperaSeg = 5,
		-- 11/12 lote "Menu do lobo caido" [PROVISORIO]: menu so perto (menuDist studs); pocao de reviver levanta com reviverVida
		-- da vida, so com o dono reviverSemCombateSeg sem combate (pocoes ainda nao existem: o botao fica apagado "sem poção").
		menuDist = 12, reviverVida = 0.5, reviverSemCombateSeg = 5},
	Alcateia = {
		ligado = true, casa = 8, atras = 7, lado = 11, folga = 9, separacao = 11, folgaCalma = 1.0, trote = 14,             -- formacao atras do lider (studs)
		maxMordendo = 2, vagaSeg = {7, 11}, vagaPausa = 2.5, cercoDist = 16, rosnaSeg = 6,
		cercoAfasta = 100,   -- 23/12 [PROVISORIO] contra pessoa: quem roda foge do companheiro a menos desse angulo (graus)
		leque = {vel = 6, lado = 9, frente2 = 4, corte = 10, tMax = 2.5, perto = 9, fixa = 3},   -- 23/12 [PROVISORIO] alvo correndo (> vel studs/s): o 2o e o 3o miram o ponto de encontro (ate tMax s a frente) mais lado/frente em studs
		separaVel = 5,   -- 23/12 [PROVISORIO] enroscado com o companheiro na briga: desliza para fora a essa velocidade (studs/s)
		corredorLado = 3.2,   -- 23/12 [PROVISORIO] companheiro a menos disso do corredor do bote: nao salta nem investe junto
		cercoPasso = {22, 2.2, 1.2},   -- 23/12 [PROVISORIO] esperando a vez: anda {graus no cerco, segundos andando, sobra aleatoria parado}
		fomeSeg = {120, 240}, falhouSeg = 60, cacaRaio = 70, bote = 24, fugaVel = 6, farejaSeg = 2.5, rastrearSeg = 25,
		perseguirSeg = 25, perdeDist = 45, longe = 250, comerDist = 6.9, giroCaca = 140, tolPresa = 2.5,
	},
	-- 10/12 [PROVISORIO] lote "Lobo defende o dono" (decisoes do usuario): H / botao DESCANSAR deita o lobo do dono e recupera energia mais
	-- rapido; em combate ele larga a briga e volta ao dono. regen = vezes a recuperacao normal; dist = dono longe: levanta e segue.
	Descanso = {regen = 2, dist = 30, pausaDefesa = 3, combateSeg = 6, largarSeg = 8},   -- largarSeg (20/12): ignora os inimigos desta briga ate ficarem esse tempo sem bater; inimigo novo: defende
	-- 14/12 [PROVISORIO] lote "Lobos vivos na floresta e ovo" (decisoes do usuario 14/12):
	-- Defesa: o lobo do dono so luta com quem esta ate raio studs do dono (nao persegue longe; regra 19).
	Defesa = {raio = 35},
	-- Selvagem: ao ver um JOGADOR ate ataqueRaio, corre e morde, sem rosnar antes; morde PARADO (sem rodear). ligado = false: como antes.
	Selvagem = {ligado = true, ataqueRaio = 45, mordeParado = true, rodaPessoa = true},   -- 22/12: perto (duelo.raio) roda, entra e sai como na briga entre lobos
	-- Passeio: lider da alcateia e solitarios viajam entre pontos de lobo do mapa (nomes abaixo) e voltam a toca para dormir.
	Passeio = {ligado = true, nomes = {"Territorio_Lobos_", "Toca_Lobo_", "Ninho_Elevado_", "TerritorioLobo", "LoboSolitario"},
		distMin = 60, distMax = 320, perna = 80, alcateiaMax = 350, voltarDist = 30},
	-- Ninho: na toca da alcateia (ou na parte "NinhoLoboAncestral"; "NinhoLobo" ja e de outro sistema no rpg_roblox); cada jogador pega 1 ovo e o ninho volta para ele em voltaSeg (oficial 30-60 min).
	-- Guardado: com lobo selvagem vivo ate guardaRaio do ninho, nao deixa pegar. O ovo choca em chocarSeg e nasce o lobo adulto do jogador.
	Preso = {                                                               -- 26/12: preso na boca do crocodilo (so os pequenos); espessura no adulto, em studs
		Filhote = {ossos = {"Coluna2"}, espessura = 3.0},
		Jovem = {ossos = {"CanelaE", "CanelaD", "AntebracoE", "AntebracoD"}, espessura = 1.1},
	},
	Ninho = {ligado = true, marcador = "NinhoLoboAncestral", voltaSeg = {1800, 3600}, guardaRaio = 40, chocarSeg = 10, pegarDist = 10,
		-- 26/12 lote "Ninhos dificeis" [PROVISORIO] (pedido do usuario; regra 20): a alcateia do ninho aguenta mais; pegar o ovo da o alarme:
		-- todos os lobos ate alarmeRaio cacam o ladrao por alarmeSeg, ate alarmeLim studs do ninho; sobrou menos de reforcoMin, a alcateia volta da
		-- caca (chega correndo de reforcoDist). O ovo so e do jogador depois de salvoDist do ninho (ou no Refugio): quem cai antes, perde.
		guardaVida = 170, guardaDano = 1.7, alarmeRaio = 130, alarmeSeg = 75, alarmeLim = 330, alarmeVel = 0.35, reforcoMin = 2, reforcoDist = 48, salvoDist = 340},
	-- 14/12 lote "Refugio com portal" [PROVISORIO]: o ovo vai ao Refugio e choca la; arvore-portal na parte "PortalRefugio"
	-- (sem ela, semMarcador a partir do SpawnLocation); clareiras de cada jogador a partir de origem, uma a cada passo studs.
	RefugioPortal = {ligado = true, marcador = "PortalRefugio", semMarcador = Vector3.new(-30, 0, -20),
		origem = Vector3.new(300, 901.5, -1200), passo = 700, passoZ = 620, colunas = 6,   -- 26/12: mais espaco entre os Refugios: cada regiao aberta vira um lugar depois da passagem (Refugio_Biomas)
		 raio = 160, chocarSeg = 180,
		pedraRecargaSeg = 180, pedraPortalSeg = 12, semCombateSeg = 8, dataStore = "LoboRefugio_v1",
		-- 14/12 lote "Refugio no rpg_roblox" (decisoes do usuario): as clareiras ficam no alto, ACIMA da Floresta (a luz do mapa e
		-- escolhida por X/Z), em grade de colunas x linhas; a area so existe com o dono dentro (apagarSeg depois de sair).
		apagarSeg = 20,
		-- portal no oco da arvore que ja existe no mapa (sem ela: arvore de pecas no marcador ou perto do SpawnLocation)
		arvoreMapa = {"Floresta_Blender", "Arvore_Ancestral"}, ocoParte = "Oco_LOD0", troncoParte = "Colisor_Tronco",
		-- 15/12: copia da Arvore Ancestral como saida do Refugio (escala, folga do pe ao oco, raio de chao plano e livre de mata)
		arvoreRefugio = {escala = 0.3, peFolga = 11, raioLivre = 72, afundar = 0.4, spawnDist = 46}, arvoreDistMin = 17, semPedras = true,
		-- 15/12 lote 2 "missoes e desbloqueios" [PROVISORIO] (decisao do usuario 15/12: missao possivel hoje): a Floresta do Refugio comeca
		-- trancada (a cerca fecha so a clareira da arvore e do ninho) e abre ao colocar o primeiro ovo de lobo no ninho. Moedas e abates
		-- ja sao conferidos, mas valem 0 ate existir economia/arma. As outras regioes ficam nas passagens (L=1, S=2, O=3), sem missao ainda.
		regioes = {
			-- 15/12 lote 3 (decisao do usuario): todas as missoes, em qualquer ordem; a lista aparece na placa do ninho
			floresta = {nome = "Floresta Ancestral", missao = {"explorar", "ovoLimpo", "coleta", "armadura", "ovoNoNinho"}, custoMoedas = 0, abatesLobo = 0},
			-- 26/12: cada regiao abre quando a historia do bioma termina (DOCS/missoes)
			pantano = {nome = "Pântano Nebuloso", passagem = 1, historia = "pan", historiaNome = "Águas Alteradas"},
			planicies = {nome = "Planícies Douradas", passagem = 2, historia = "pla", historiaNome = "A Rota Interrompida"},
			montanhas = {nome = "Montanhas Altas", passagem = 3, historia = "mon", historiaNome = "As Minas Silenciosas"},
		},
		clareira = {de = {0, -106}, ate = {-26, -18}, raio = 30, passo = 12, abrirSeg = 2.5},   -- capsula (x, z do centro) fechada pela cerca
		-- 15/12 lote 3 "missoes da Floresta" [PROVISORIO]: explorar (perto da Arvore Ancestral, na agua do rio, perto de uma toca de lobos),
		-- pegar o ovo sem ser pego (chegar ao ovo do ninho selvagem sem lobo guardando nem perseguindo), coletar ervas e penas perto da
		-- Arvore Ancestral, armadura de pele (a pele so cai de animal derrotado: a missao fica DESLIGADA ate existir arma do jogador)
		missoesFloresta = {
			explorar = {raio = 30, lugares = {"arvore", "rio", "toca"}, tocaNomes = {"^Toca_Lobo_", "^Territorio_Lobos_", "^TerritorioLobo$"}},
			coleta = {erva = 5, pena = 3, nErvas = 12, nPenas = 8, raioMin = 35, raioSpawn = 240, voltaSeg = 90, pegarDist = 9},
			armaduraLigada = true, peleDoAbate = true,      -- 26/12: as armas existem; a missao da armadura vale (decisao do usuario de 15/12)
		},
		-- pecas de cada armadura (material provisorio); fabricadas na bancada do Refugio; nada muda no combate por enquanto
		armaduras = {
			lobo = {nome = "Pele de Lobo", pecas = {capuz = {peleLobo = 2, erva = 1}, peitoral = {peleLobo = 4, pena = 2}, botas = {peleLobo = 2, erva = 2}}},
			urso = {nome = "Pele de Urso", pecas = {capuz = {peleUrso = 1, erva = 1}, peitoral = {peleUrso = 3, pena = 2}, botas = {peleUrso = 2, erva = 2}}},
		},
		bancada = {x = 16, z = -90},
		-- 18/12 lote "Conquistar as skins do lobo" [PROVISORIO] (decisoes do usuario 18/12); quantidades para ajustar nos testes
		pelagens = {x = -26, z = -70, passo = 9, arco = 2.5, escala = 0.6, giro = 55, ordem = {"cinza", "lendario", "neve"},
			raizTerritorios = {"Tundra_Congelada", "Habitats", "Ecologia_Fauna", "Lobo_Artico"}, territorios = {"Alcateia_Floresta", "Alcateia_Macico", "Alcateia_Campos"},
			raioTerritorio = 130, loboPerto = 45,
			skins = {
				cinza = {nome = "Cinza-escuro", lobos = 25, texto = "Derrote lobos selvagens com o seu lobo"},
				neve = {nome = "Branco da neve", tundra = true, articos = 10, texto = "Cruze a Tundra com o seu lobo"},
				lendario = {nome = "Lobo de Vento", breve = true, texto = "Vença as dungeons da Floresta e ganhe do chefe a Essência do Vento"},
			}},
		quadro = {x = -12, z = -30},                -- 15/12 lote 3 r2: quadro fisico das missoes (papeis com desenhos, selo quando feito)
		-- veu: posicao medida no oco da Arvore_Ancestral do rpg_roblox (a abertura fica ~65 studs acima do chao, virada a 62 graus);
		-- o botao fica no pe da arvore, no primeiro chao de terreno fora do colisor do tronco, nessa direcao (+peMargem)
		veu = {centro = Vector3.new(1450.8, 85, 11.3), olharGraus = 62, largura = 24, altura = 36, transparencia = 0.6}, peDist = {0, 70}, peMargem = 4,
		-- o jogador comeca so com o ninho vazio; o ovo pego no ninho selvagem fica com ele ate colocar no ninho do Refugio
		colocarOvo = true,
		-- clareira montada com pecas do proprio mapa (arvores e plantas de Floresta_Blender, pedras da Biblioteca); sem elas: demonstracao
		pecasMapa = true,
		-- 14/12 lote "Refugio da Floresta r160" (decisoes do usuario: maior, campo aberto, rio, arvores nas bordas) [PROVISORIO]:
		-- raio 160 (acima); o chao fica 1,5 acima da agua do rio (origem.Y = 901,5; a agua do terreno so assenta em multiplos de 4)
		-- rio: a agua do terreno so existe em blocos de 4 studs; raso = calha de 4,5 (agua ~3, o lobo atravessa: calado 5,2), fundo = 8,5 (nada)
		rio = {amplitude = 22, onda = 48, fase = 0.6, desvio = 18, rasoMeia = 11, rasoFundo = 4.5, fundoMeia = 14, fundoFundo = 8.5, fundoX = {20, 70}, beira = 4},   -- beira: terra sem capim alto
		passagens = 3,                          -- espaco reservado na borda para as regioes futuras (fechado por pedras e mata)
		-- vida do lobo guardado no Refugio: mesma vida calma do selvagem, no campo (raioCampo do centro); vem ao dono quando ele entra
		vida = {pesos = {passear = 5, beber = 2, lamber = 2, dormir = 1, olhar = 3, sentar = 2, cavar = 1, espreitar = 1.5, brincar = 4, uivo = 0.8}, espera = {uivo = 120, beber = 45, dormir = 70, lamber = 40, sentar = 40, cavar = 60, espreitar = 50, brincar = 12},
			passo = {12, 32}, pontos = {2, 3}, receberApos = 1.2, junto = 7, juntoSeg = {4, 8}}},
	-- lobo de graca ao entrar: false = so pelo ovo (regra de 14/12: jogador sem animal inicial)
	LoboInicial = false,
	IA_Lobo = {
		tickCombate = 0.2, tickCalmo = 0.5, tickLonge = 1.5, raioJogadorPerto = 200,   -- decisao mais rara sem jogador por perto
		velocidades = {Espreita = 0.86, FarejarAndando = 1.61, Andar = 3.02, Trote = 7.67, Corrida = 21.43},   -- = clipes (sem patinar)
		giro = {Andar = 30, FarejarAndando = 30, Espreita = 25, Trote = 110, Corrida = 75},   -- graus/s andando para a frente
		virarParado = 60,                       -- calmo/alerta: acima disso, parado, usa VirarE/D
		sonda = 10, degrauMax = 2.5, separacao = 7,  -- obstaculo a frente (do pivo), degrau maximo por passo, distancia entre lobos
		distMin = 6.3,                          -- superficie do alvo a partir do pivo (focinho ~6,5): nao avanca alem (nao atravessa)
		pressaoAte = 14, perseguirDesde = 16, corridaDesde = 18, corridaFreia = 8, previsaoMax = 0.8,
		lembrarSeg = 8, investigarJanela = 20, farejarSeg = 4,
		planoMin = 1.2, intervaloGolpes = 0.35, reTentar = 2.0, repeticao = 14, variacao = 8, reservaEnergia = 15,
		investida = {min = 9, max = 17, maxSelvagem = 34, maxDono = 25, cone = 12}, salto = {cone = 25},   -- 22/12 investida: corrida 2,5x (selvagem) e 1,75x (dono) [PROVISORIO]
		uivo = {vida = 0.6, distMin = 14, distSegura = 14, sobra = 15, fugaDist = 16, avancoMax = 2},   -- 19/11: so com espaco e rival sem avancar
		flanco = {encarado = 35, aposGolpes = 2, intervalo = 6, angulo = 70, duracao = 3.5},
		esquiva = {frente = 0.6, dist = 12, duracao = 1.5, intervalo = 4, salto = 14, angulo = 45},
		recuo = {vida = 0.35, energia = 18, dist = 16, recuperarAte = 55, defenderDentro = 8, maxSeg = 4, minSeg = 2.5},
		desistirVida = 0.12, recuperacaoApos = 6, avisoIntervalo = 8, idleIntervalo = 12,
		reposDist = 7.5, reposAngulo = 55, reposRaio = 10, reposSeg = 2.5,   -- colado e fora do cone: arco de reposicionamento
		capsula = {tras = 0.3, frente = 5.6, raio = 1.0}, folgaCorpo = 0.0, folgaTol = 0.03, folgaPiso = 0.15, virarContatoIntervalo = 3.0,   -- 19/11 silhueta anca->focinho (ponta ~6,6 do pivo) [A TESTAR]
		estiloVar = 0.15,                       -- variacao do estilo sorteado por lobo (arco/saida) [A TESTAR]
		corpoMin = 4.5,                         -- (fora de uso desde 19/11: substituido pela capsula/folgaCorpo acima)
		sondaAlvo = 5,                          -- sonda contra o corpo do proprio alvo (< distMin)
		-- 19/11 pressao em ciclos (duelo v48 "parado"): entrar em arco curto mordendo andando, abrir espaco e reentrar
		pressao = {arco = 35, andarAte = 9, golpesPorEntrada = 2, esperaContato = 0.55, coladoMax = 0.7,   -- r7: arcos maiores (giro/variacao)
			abrirAng = 90, abrirRaio = 11, abrirSeg = 1.8, reentrarMin = 8, retaAte = 11, antecipa = 0.6, retaLado = 0},   -- retaLado 30 testado (r5) e descartado: precisao caiu
		-- 23/12 lote "Lobo contra alcateia" [PROVISORIO] (decisoes do usuario: vence por pouco; alvo = quem ataca o dono; recua e volta): so o
		-- lobo do dono contra 2+ lobos SELVAGENS ate raio studs. intervalo = s entre ataques dele; mordeuSeg = s que "mordeu o dono" vale;
		-- pesoDono/pesoMesmo = prioridade do alvo; seguraSeg = tempo minimo no alvo; revide = morde quem encostar (s entre revides);
		-- intervaloSelvagem = s entre ataques de cada selvagem no lobo do dono (contra um so: duelo.intervalo);
		-- recuoDist = studs do dono ao recuar; recuoCada = s entre recuos por vida baixa; folegoMax = s de folego
		multi = {ligado = true, raio = 26, intervalo = 1.8, intervaloSelvagem = 2.4, mordeuSeg = 4, pesoDono = 200, pesoMesmo = 40, seguraSeg = 2.5, revide = 1.3, recuoDist = 13, recuoCada = 20, folegoMax = 3, semMorder = 2.5},
		ritmoGolpes = 3,                      -- golpes basicos seguidos antes de rodear e voltar
		-- 21/12 lote "Briga entre lobos" r2 [PROVISORIO]: lobo x lobo a pe, em rodadas: os dois trotam em volta um do outro, um entra correndo e
		-- morde, as vezes o outro responde na hora, e voltam a rodear. estuda = segundos rodeando; vezMax/contraMax = desiste do ataque; contra =
		-- chance da resposta; raioRoda/passoRoda = circulo; folgaSai = colado, sai recuando; intervalo = rival que olha para outro lado;
		-- alinha = graus para correr; esquiva = segundos entre esquivas; certeza = so morde com a boca este tanto mais perto; bote = folga do focinho
		duelo = {raio = 16, raioSai = 26, estuda = {1, 1.8}, vezMax = 3, contraMax = 1.6, contra = 0.35, aposGolpe = 0.6, sai = 0.5, raioRoda = 9.5, passoRoda = 55, folgaSai = 1.5, prende = 0.4,
			velRecuo = 6, velDefesa = 2.5, intervalo = 3, giro = 140, giroAtaque = 260, alinha = 45, encara = 12, esquiva = 20, certeza = 0.5, bote = 0.9, veloBote = 11, rodaPessoa = 1.15},
	},
	Investida = {
		largura = 5, multDano = 1.2, recarga = 6, energia = 15, alcanceMordida = 1.5,   -- 15/11: 4 mordia alvo a 10 studs (focinho ~6,5 do pivo)
		clipe = "Hab_Investida", contato = 0.86,
		alonga = {selvagem = 2.5, dono = 1.75},   -- 22/12 (decisao do usuario) [PROVISORIO]: distancia da corrida x clipe (12,4 studs); galope extra com a Corrida
		persegue = {giro = 90, cone = 100},   -- 22/12 [PROVISORIO] so SELVAGEM: vira ate giro graus/s atras do alvo (alvo dentro de cone graus a frente)
		-- avanco = curva de velocidade do proprio clipe (clipes_kit30/Investida_velocidade.json): parado ate 0,22 s, rampa ate 0,36,
		-- galope 21,43 studs/s ate 0,78, desacelera ate 0,96 -> ~12,4 studs. A proposta antiga de 30 studs exigiria um clipe
		-- mais longo (com 30 studs neste clipe as patas patinariam 2,4x).
	},
}
