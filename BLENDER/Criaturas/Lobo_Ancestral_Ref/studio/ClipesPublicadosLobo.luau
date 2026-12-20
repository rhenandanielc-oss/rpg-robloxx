-- ClipesPublicadosLobo (ModuleScript em ReplicatedStorage.LoboAncestral) - clipes do Lobo Ancestral PUBLICADOS como Animation.
-- Fonte: BLENDER/Criaturas/Lobo_Ancestral_Ref/studio/ClipesPublicadosLobo.luau. Manifesto completo:
-- BLENDER/Criaturas/Lobo_Ancestral_Ref/montaria/clipes_publicados/MANIFESTO.md.
-- 27/11/2026 - PILOTO multiplayer (aprovado pelo usuario): so os clipes do roteiro piloto. Dono: usuario 4975569556 (o mesmo
-- dono do place Testes-loboancestral). Cada asset foi baixado de volta e comparado ao KeyframeSequence do AdaptadorLobo:
-- mesmos keyframes, tempos, pesos, easing, Loop, Priority e marcadores; CFrame difere <= 7,6e-6 (compressao do Roblox).
-- 27/11/2026 - LOTE 2 (montaria completa, aprovado pelo usuario): lado D, passo e curvas, corrida e meia-volta, mesmo metodo
-- e mesma conferencia. Os DEMAIS clipes (vida, combate, kit) continuam com id temporario = so funcionam no Play de 1 jogador.
return {
	-- piloto (27/11)
	Repouso = 81285916238151,
	Trote = 85325246954699,
	Partida = 137447191012783,
	Freada = 97932981271009,
	Salto = 128134664313295,
	Montar_E = 135893334041290,
	Desmontar_E = 106549123197583,
	-- lote 2 da montaria (27/11)
	Montar_D = 80750697931506,
	Desmontar_D = 106885229336655,
	Andar = 113351136422151,
	AndarCurvaE = 104535653660302,
	AndarCurvaD = 74759671914097,
	Corrida = 79361367011748,
	VirarE = 130695715352006,
	VirarD = 120583303975613,
	-- piloto dos golpes basicos em 2 clientes (27/11): inteiros (parado/montado) e parciais sobre a marcha (basico() usa
	-- clipe .. "_Andando" em movimento). Reacoes do alvo, quedas e finalizacao continuam com id temporario (pendentes).
	Mordida = 76871679196914,
	Garra = 109663086323428,
	Mordida_Andando = 110971214412974,
	Garra_Andando = 122702870187471,
	-- reacao do alvo ao acerto r1 (28/11, aprovada no Blender): parciais (cabeca/pescoco/orelhas/juba/cauda), tocadas pelo
	-- servidor so depois de dano aplicado; direcao pela posicao do atacante (frente / lado E / lado D)
	ReacaoFrente = 79832777041667,
	ReacaoE = 82759375293373,
	ReacaoD = 94163353872601,
	-- queda lateral r4 (28/11): tombo, laco caido de lado e levantar, lados E e D. Decisao de queda/lado/duracao continua no
	-- servidor (sem mudanca); estes ids so fazem as faixas carregarem em todos os clientes.
	QuedaLadoE = 127357363074722,
	CaidoLadoE = 138237927398906,
	LevantarLadoE = 126113743990619,
	QuedaLadoD = 75604633705438,
	CaidoLadoD = 104332206316990,
	LevantarLadoD = 77307475186813,
	-- finalizacao/poupar (29/11): rosnado do anuncio (e do poupar da IA) e mordida no flanco (alvo de lado / sobre o peito).
	-- Decisao, condicoes, dano e desfechos continuam no servidor (sem mudanca).
	Rosnar = 137247198513208,
	Hab_MordidaFlanco = 85081981161881,
	Hab_MordidaFlancoLado = 134805745579776,
	-- lote "Lobo companheiro completo" (09/12, publicacao autorizada pelo usuario): poderes, impacto e gestos com o dono parado.
	Hab_SaltoPredatorio = 138473269981250,
	Hab_UivoAncestral = 130523119728820,
	Hab_Investida = 105930387321261,
	Impacto = 117837654220655,
	Observar = 138307352022820,
	Farejar = 121777325138554,
	Bocejar = 71298590906488,
	Sacudir = 131299046855821,
	Espreguicar = 117056302486140,
	-- 09/12: parado vivo (so o lobo a pe com o dono)
	RepousoVivo = 91326868699007,
	-- nado (10/12, lote "Lobo na agua")
	Nadar = 92539407767096,
	Boiar = 97671033922415,
	SacudirAgua = 116723200642974,
	-- lobo selvagem vivo (10/12)
	Beber = 136172529327759,
	LamberPata = 124211007105544,
	Deitar = 80967562165117,
	Deitado = 102561325467065,
	LevantarDeitado = 125925405305621,
	Adormecer = 95343310450958,
	Descanso = 71662811195544,
	Despertar = 107097230447518,
	UivoEmPe = 89476893609021,
	Alerta = 104663778063134,
	RosnadoAmeaca = 89336902012914,
	FarejarAndando = 123531984941479,
	OlharTras = 82279744355151,
	-- alcateia (11/12)
	Comer = 128898441020830,
	-- 20/12 lote "Finalizar o Lobo": vida (aprovados em 11-12/11) e filhote brincalhao
	ConviteBrincar = 80398244851782,
	PulinhoBrincar = 131623517540123,
	PerseguirRabo = 95471264435175,
	RolarBarriga = 78809190797429,
	Saudacao = 90661446344793,
	Cavar = 126099059912966,
	Bote = 93054380632921,
	Espreita = 136290034942357,
	DormirEnrolado = 108429253015369,
	Sentar = 123624732426329,
	Sentado = 98090446739565,
	LevantarSentado = 74474050931619,
	Uivo = 77756401447638,
	UivoSentado = 104744164809758,
	Ganido = 91466805547436,
	LatidoAviso = 122642289410250,
}
