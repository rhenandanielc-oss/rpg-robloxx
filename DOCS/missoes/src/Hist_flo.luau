-- Floresta Ancestral: "Rastros na Mata" (6 missoes) + 2 secundarias. Titulos e estrutura OFICIAIS (RPG_01 26.8/26.9); textos e valores PROVISORIOS (24/12/2026).
-- SEGREDO: nada aqui sugere o que a entidade foi. Fale so de testes, bichos e papeis que nao batem.
return {
{ id = "flo", nome = "Rastros na Mata", bioma = "flo", npc = "maera", pista = "A marca do ritual",
missoes = {
{ id = "flo1", nome = "Os animais sumidos", passos = {
	{ t = "falar", npc = "maera", obj = "Fale com Maera, na vila da Floresta", f = {
		"Pise leve, viajante. A mata está em silêncio… e a mata nunca se cala sem motivo.",
		"Há três noites, sumiram os cervos do vale. Ontem, as corças do nosso cercado. Nem sangue, nem osso. Nada.",
		{ op = { "Foram lobos?", "Alguém as levou." }, r = { "O lobo mata por fome e deixa rastro. Isto não deixou nem um fio de pelo.", "É o que me rouba o sono. Que mão leva trinta animais sem acordar ninguém?" } },
		"Eu creio em rastros, não em boatos. E hoje só me restam boatos.",
		{ per = { { "Há quanto tempo você guarda a mata?", "Desde que tive força para segurar uma tocha. Minha avó dizia: a mata não é nossa. Nós é que somos dela." }, { "O que você teme?", "Que os animais não tenham fugido de nós… mas de algo que caminha entre nós." } }, sair = "Diga por onde começo." },
		"Bento, Isolde e o pequeno Nico. Cada um jura ter visto uma coisa. Ouça os três, e deixe o chão dizer quem erra." } },
	{ t = "varios", obj = "Ouça os moradores", npcs = {
		{ "bento", { "Foram os guardiões! Sempre disseram que fera nenhuma devia viver atrás de cerca.", "Vi a porteira escancarada com estes olhos. Em pleno dia, sol alto!" } },
		{ "isolde", { "Bento fere a mata até o anoitecer, e a culpa recai sobre nós.", "A última ronda foi minha. Deixei a porteira trancada. Ao amanhecer, estava aberta. Aconteceu no escuro." } },
		{ "nico", { "Eu ouvi um sino! De noite! Tim… tim… tim…", "E uma voz, bem baixinha. Folha, lua, gota, sol. Folha, lua, gota, sol…", "Minha mãe disse que foi sonho. Mas sonho não deixa pegada… deixa?" } } } },
	{ t = "achar", onde = "vila", r = { 34, 80 }, obj = "Examine o cercado vazio", itens = {
		{ "cocho", "O cocho está cheio. Quem levou os bichos não esperou a hora da comida." },
		{ "corda", "Corda nova, de trançado fino. Ninguém da vila trança assim." },
		{ "pegada_bota", "Bota pesada, salto de ferro. A marca está seca por cima e úmida por baixo: foi feita antes do orvalho." },
		{ "cerca", "A tranca foi erguida por fora, sem força. Os bichos saíram andando, em fila." } } },
	{ t = "escolha", npc = "maera", obj = "Conte a Maera o que o chão mostrou", f = { "Todos falaram. Agora me diga: quem o chão desmente?" }, perguntas = {
		{ q = "Qual depoimento não combina com a pegada?", op = { "Isolde: foi de noite", "Bento: foi de dia, sol alto", "Nico: ouviu um sininho" }, certa = 2, erro = "Volte à pegada: seca por cima, úmida por baixo. Que hora do dia faz isso?", ok = "Isso. Orvalho não mente." },
		{ q = "Então por que o Bento disse aquilo?", op = { "Está mentindo para culpar alguém", "Ele achou a porteira já aberta, horas depois", "Ele sonhou" }, certa = 2, erro = "Bento é teimoso, mas não mente. Pense no que ele viu de verdade.", ok = "Ele não mentiu, só chegou tarde. É assim que nasce um boato." } } },
	{ t = "procurar", onde = "vila", r = { 90, 150 }, obj = "Uma corça escapou. Encontre-a perto da vila", itens = { { "filhote", "Avelã treme atrás do mato, com um pedaço de corda fina no pescoço." } }, acao = "Chegar perto" },
	{ t = "habilidade", mesmo = 5, obj = "Acalme a corça Avelã", itens = { { "filhote", "Ela encosta o focinho na sua mão. A corda cai." } }, vezes = 3, acao = "Acalmar", nome = "Respire com ela" },
	{ t = "falar", npc = "maera", obj = "Leve a notícia a Maera", f = {
		"Avelã… Venha cá, pequena. Acabou. Você está em casa.",
		"Corda fina. Bota de ferro. Um sino na noite. Isto não é briga de vizinhos.",
		"Avelã correu em círculos, tomada de medo. As outras não. As pegadas delas deixam a vila retas como flecha.",
		"Nenhuma fera anda em linha reta. A não ser que alguém a espere no fim do caminho." } } } },
{ id = "flo2", nome = "Pegadas interrompidas", passos = {
	{ t = "rastro", de = "vila", ate = "Tronco_Oco", frac = 0.32, passo = 46, m = "pegada_casco", obj = "Siga as pegadas para fora da vila" },
	{ t = "escolha", fim = 1, m = "pegada_bota", acao = "Comparar as trilhas", obj = "A trilha se divide. Descubra o caminho", perguntas = {
		{ q = "Três trilhas saem daqui. Por qual foram os animais?", op = { "A rasa, com folhas viradas", "A funda, como se alguém empurrasse peso", "A de bota, que volta para a vila" }, certa = 2, erro = "Trinta animais mansos, em fila, no mesmo chão. A marca deles seria rasa?", ok = "A trilha funda segue para o leste, na direção do Tronco Oco." } } },
	{ t = "rastro", de = { "Tronco_Oco", 230 }, ate = "Tronco_Oco", passo = 40, m = "rastro_roda", carona = "Maera conhece um atalho até lá.", obj = "Siga as marcas de roda até o Tronco Oco" },
	{ t = "achar", onde = "Tronco_Oco", r = { 8, 34 }, obj = "Descubra onde as pegadas acabam", itens = {
		{ "rastro_roda", "As marcas de casco param aqui. Começam as de roda. Os cervos não sumiram: subiram numa carroça." },
		{ "sino", "Um sino pequeno. Três notas, bem baixinho. O Nico não sonhou." },
		{ "saco", "Ração doce, com cheiro de erva de sono. Por isso saíram todos mansos." },
		{ "caixote", "Um caixote vazio. O selo de cera azul foi raspado às pressas." } } },
	{ t = "habilidade", onde = "Tronco_Oco", r = { 14, 44 }, obj = "Desarme os laços antes que peguem mais um bicho", itens = { { "corda", "O laço solta com um estalo." }, { "corda", "Este estava armado na altura de um filhote." }, { "corda", "Último laço. Agora a trilha está limpa." } }, vezes = 2, acao = "Desarmar", nome = "Mão firme" },
	{ t = "falar", npc = "maera", onde = "Tronco_Oco", r = { 10, 26 }, obj = "Maera chegou ao Tronco Oco. Fale com ela", f = {
		"Vim pelo alto. Você desarmou cada laço. Meu avô fazia o mesmo… até o dia em que um deles o pegou.",
		"Então não é maldição, nem espírito. É carroça, erva de sono e homens pagos.",
		{ op = { "A vila precisa saber.", "Esperemos ter prova." }, r = { "Conte. Mas não aponte ninguém. A vila já tem culpados demais.", "Sábio. Boato corre mais que cervo." }, guarda = "flo_conta" },
		"Agora veja este toco. Três pontas, marcadas a ferro. Lenhador nenhum assina a árvore que derruba.",
		"O velho Tomé vive junto ao Barraco do Lenhador. É amargo como casca, mas conhece cada machado desta mata." } } } },
{ id = "flo3", nome = "A madeira marcada", passos = {
	{ t = "falar", npc = "tome", onde = "Barraco_do_Lenhador", r = { 12, 26 }, carona = "Bento vai entregar lenha por lá e leva você.", obj = "Fale com o velho Tomé, no Barraco do Lenhador", f = {
		"Se veio me mandar largar o machado, viajante, muitos vieram antes de você.",
		"Cinquenta anos nesta mata. Corto a árvore velha, a que já se despede. Estas que tombaram eram jovens.",
		"Serra longa, de dois homens. E eu vivo só. Tire a sua conclusão.",
		"Dizem que a marca nos tocos é minha. Olhe esta mão. Ela treme há dez invernos. Agora olhe os tocos." } },
	{ t = "identificar", onde = "Barraco_do_Lenhador", r = { 14, 58 }, obj = "Marque só os tocos com a marca dos intrusos", certos = 3, dica = "A marca dos intrusos é funda e sempre igual. A do Tomé treme.", itens = {
		{ "toco", "Três pontas. Corte fundo e igual, feito com ferro quente.", "tri", true },
		{ "toco", "Dois riscos tortos. A mão que fez isto treme: é do Tomé.", "risco" },
		{ "toco", "Três pontas de novo, na mesma medida exata da outra.", "tri", true },
		{ "toco", "Uma folha entalhada com capricho. Marca dos guardiões: árvore protegida.", "folha" },
		{ "toco", "Dois riscos, um por cima do outro. O Tomé errou e fez de novo.", "risco" },
		{ "toco", "Três pontas. Ainda tem serragem fresca em volta.", "tri", true } } },
	{ t = "entregar", npc = "tome", onde = 1, obj = "Leve 3 Madeiras Ancestrais ao Tomé", itens = { { "madeira_ancestral", 3 } },
		falta = { "Levaram até as vigas do meu trenó. Traga 3 Madeiras Ancestrais, e ele volta a andar.", "O ferreiro da vila vende o machado. A boa madeira espera nas clareiras." },
		f = { "Madeira honesta. Ainda guarda o cheiro da chuva.", "Está feito. Agora vamos atrás dessa serra e…", "Silêncio. Não se vire. Há alguém atrás do barraco." } },
	{ t = "perseguir", de = "Barraco_do_Lenhador", ate = "Clareira_da_Fogueira", frac = 0.34, passo = 42, npc = "capanga", folga = 1.5, obj = "Não deixe o mascarado escapar!" },
	{ t = "habilidade", fim = 4, obj = "Ele largou a bolsa. Abra o fecho", itens = { { "bolsa", "Dentro: moedas novas, um apito e um bilhete dobrado." } }, vezes = 4, acao = "Abrir o fecho", nome = "Gire na hora certa" },
	{ t = "ordem", fim = 4, r = { 6, 20 }, obj = "Toque as pedras na ordem do bilhete", dica = "O bilhete diz: \"Primeiro o que cai do céu. Depois o que nasce dela. Depois o que o dia acende. Por fim, o que a noite acende.\"", itens = {
		{ "pedra", "Sol", "sol" }, { "pedra", "Gota", "gota" }, { "pedra", "Lua", "lua" }, { "pedra", "Folha", "folha" } }, certa = { 2, 4, 1, 3 }, ok = "A última pedra afunda. Embaixo dela há um mapa da mata, com um acampamento que não existe em mapa nenhum." },
	{ t = "falar", npc = "maera", obj = "Mostre o mapa a Maera", f = {
		"Um acampamento no bosque interditado? Fui eu que mandei fincar aquela placa. Uma única placa.",
		"Neste mapa há doze.",
		"Usaram o meu próprio aviso para manter todos longe. Transformaram a minha palavra em muralha deles.",
		"Procure Isolde. Ela vigia aquele lado da mata… e vai querer ouvir isto de pé." } } } },
{ id = "flo4", nome = "O bosque interditado", passos = {
	{ t = "falar", npc = "isolde", obj = "Combine o plano com Isolde", f = {
		"Doze placas. Passei por elas todas as noites, e obedeci. Carregarei essa vergonha.",
		"Eles têm vigias. O que a luz deles toca, eles veem. Fora dela, você é só mais uma sombra.",
		{ op = { "Entrarei como sombra.", "Entrarei pela frente." }, r = { "Então espere que virem as costas. E não se deixe atrair pelo primeiro brilho.", "Que seja. Leve a espada que deixei no toco, e nunca deixe que cerquem você." }, guarda = "flo_plano" },
		"Pela sombra ou pela lâmina… traga-os de volta." } },
	{ t = "achar", onde = "Acampamento_Clandestino", r = { 44, 72 }, olhar = true, acao = "Observar", obj = "Observe o acampamento de três pontos", itens = {
		{ "pegada_bota", "Quatro vigias. Sempre a mesma volta. O cansaço deles é a sua porta." },
		{ "corda", "As jaulas ficam do outro lado das barracas. Tem bicho vivo lá dentro." },
		{ "bandeira", "Uma bandeira enrolada e escondida atrás das caixas. Azul. Por que esconder uma bandeira?" } } },
	{ t = "furtivo", onde = "Acampamento_Clandestino", r = { 5, 30 }, guardas = { "capanga", "capanga", "besteiro", "capanga" }, obj = "Pegue as chaves e os papéis. Escondido ou lutando", acao = "Pegar", itens = {
		{ "ferramentas", "Um molho de chaves de jaula." }, { "livro", "Uma lista de pedidos, com letra bonita." }, { "mapa", "Um roteiro de carroça, só com viagens de noite." } } },
	{ t = "habilidade", onde = "Acampamento_Clandestino", r = { 10, 36 }, obj = "Abra as jaulas", itens = { { "jaula", "Duas corças disparam para o mato. Uma para, olha para trás e some." }, { "jaula", "Um javali sai bufando, encara você um instante e desaparece na mata." }, { "jaula", "Os últimos cervos do vale. Nenhum está ferido." } }, vezes = 3, acao = "Destrancar", nome = "Vire a chave" },
	{ t = "proteger", onde = "Acampamento_Clandestino", r = { 4, 16 }, npc = "isolde", tempo = 42, obj = "Segure os mascarados enquanto os bichos fogem", ondas = { { "capanga", "capanga" }, { "capanga", "besteiro" }, { "bruto" } }, barra = "Isolde guia os animais" },
	{ t = "falar", npc = "maera", onde = "Acampamento_Clandestino", r = { 6, 22 }, obj = "Fale com Maera, no acampamento", f = {
		"Vi passar um rio de cervos entre as árvores. Há anos eu não chorava, viajante. Hoje chorei.",
		"Esta lista… vinte corças, seis javalis, dois filhotes de lobo. \"Entregar vivos.\" Vivos… para quê?",
		"Repare na letra. Firme, elegante. Quem escreveu isto nunca segurou um machado.",
		"Chegou à vila um agente da Guilda do Horizonte, oferecendo ajuda. Muito gentil.",
		"Gentil demais, para quem chegou justo nesta manhã." } } } },
{ id = "flo5", nome = "Registros da expedição", passos = {
	{ t = "falar", npc = "livio", obj = "Fale com o agente Lívio, na vila", f = {
		"Agente Lívio, da Guilda do Horizonte, ao seu dispor! Que tempos sombrios. Roubar criaturas indefesas…",
		"A Guilda registra tudo o que transporta. Cada caixote, cada grama. É a nossa honra.",
		{ op = { "Posso ver o registro deste mês?", "O que a Guilda faz nesta mata?" }, r = { "Mas é claro! Quem nada deve, nada teme.", "Estudos. Plantas, solo… ofício de gente paciente. Veja você mesmo o registro." } },
		"Eis a cópia: três caixotes, doze quilos, partida no dia dez. Pode ficar com ela.",
		"Se encontrar os culpados, procure a mim primeiro. Para evitar… o pânico." } },
	{ t = "ir", onde = "Esconderijo_dos_Cacadores", raio = 34, carona = "Isolde segue a trilha das carroças com você.", obj = "Siga o roteiro até o Esconderijo dos Caçadores", chegou = "Barracas vazias, fogo ainda quente. Eles voltam logo." },
	{ t = "luzes", onde = "Esconderijo_dos_Cacadores", r = { 8, 26 }, n = 5, obj = "Acenda todos os lampiões para achar o esconderijo dos papéis", dica = "Um aviso no poste: \"Mexeu num, mexeu nos vizinhos.\"", ok = "Com tudo aceso, dá para ver: uma das barracas não faz sombra de barraca. Faz sombra de alçapão." },
	{ t = "achar", onde = "Esconderijo_dos_Cacadores", r = { 5, 26 }, obj = "Leia os papéis escondidos", itens = {
		{ "livro", "Manifesto original: nove caixotes, noventa quilos, saída no dia três." },
		{ "folha", "Recibo de ração de sono. Pago com moeda nova, adiantado." },
		{ "mapa", "O desenho de uma raiz, com um círculo em volta. Ao lado: \"responde melhor à noite\"." },
		{ "folha", "Uma carta: \"Se a guardiã das trilhas perguntar, mostre a cópia.\"" } } },
	{ t = "luta", onde = "Esconderijo_dos_Cacadores", r = { 6, 24 }, obj = "Eles voltaram! Defenda os papéis", ondas = { { "capanga", "capanga" }, { "besteiro", "capanga", "capanga" } } },
	{ t = "escolha", npc = "livio", obj = "Confronte Lívio com os papéis", f = { "Você… voltou. Com vida. Quer dizer, que alívio! Encontrou alguma coisa?" }, perguntas = {
		{ q = "O que não bate entre a cópia e o original?", op = { "A cor da cera", "O número de caixotes: três e nove", "O nome da floresta" }, certa = 2, erro = "Ele sorri, aliviado. Não era isso. Olhe os números.", ok = "O sorriso dele vacila." },
		{ q = "E a data?", op = { "A cópia diz dia dez, o original dia três", "As duas dizem dia dez", "Não há data nenhuma" }, certa = 1, erro = "Ele ajeita a boina. Não, a data está lá. Compare.", ok = "O sorriso some." },
		{ q = "Quem devia receber a cópia falsa, segundo a carta?", op = { "O ferreiro", "O velho Tomé", "A guardiã das trilhas" }, certa = 3, erro = "\"O ferreiro?\", ele ri. Pense em quem anda fazendo perguntas.", ok = "\"Um erro do escrivão! Vou apurar pessoalmente!\" Ele sai andando rápido demais." } } },
	{ t = "falar", npc = "maera", obj = "Conte tudo a Maera", f = {
		"Ele suou? Homem honesto não teme tinta no papel.",
		"Não acuso a Guilda inteira. Mas alguém dentro dela escreve a mesma página duas vezes.",
		"Mostre esse desenho… Eu conheço esta raiz.",
		"É da clareira onde minha avó me proibia de acender fogo. Nunca disse o porquê. Só dizia: ali, não." } } } },
{ id = "flo6", nome = "A marca nas raízes", passos = {
	{ t = "falar", npc = "maera", obj = "Prepare-se com Maera", f = {
		"Esta noite eles acendem velas na clareira. Vi a fumaça subir entre as copas.",
		{ op = { "Apago as velas sem que me vejam.", "Eu os atraio. Você olha a raiz." }, r = { "Quatro velas, quatro vigias. Um sopro de cada vez.", "Que assim seja. Lute com a cabeça, não com a raiva." }, guarda = "flo_final" },
		"Se tudo ruir, corra para a trilha antiga. Eu estarei lá. Sempre estive." } },
	{ t = "furtivo", onde = "Clareira_da_Fogueira", r = { 9, 30 }, carona = "Maera leva você pela trilha antiga.", guardas = { "capanga", "besteiro", "capanga", "bruto" }, obj = "Apague as quatro velas. Escondido ou lutando", acao = "Apagar", itens = { { "velas", "A chama morre. O ar fica mais leve." }, { "velas", "Cheiro de resina e ferro." }, { "velas", "Alguém tosse atrás da barraca." }, { "velas", "A última. A clareira escurece." } } },
	{ t = "ordem", onde = "Clareira_da_Fogueira", r = { 8, 22 }, obj = "As pedras têm desenhos. Toque na ordem certa", dica = "Você já ouviu esta ordem. Um menino da vila cantava.", itens = { { "pedra", "Lua", "lua" }, { "pedra", "Sol", "sol" }, { "pedra", "Folha", "folha" }, { "pedra", "Gota", "gota" } }, certa = { 3, 1, 4, 2 }, ok = "As pedras descem. Uma voz grossa atrás de você: \"Essa música é minha.\"" },
	{ t = "chefe", onde = "Clareira_da_Fogueira", r = { 6, 20 }, nome = "Garra, o Caçador-Mor", vida = 420, ajuda = { "capanga", "capanga" }, obj = "Derrote Garra, o Caçador-Mor" },
	{ t = "achar", onde = "Clareira_da_Fogueira", r = { 5, 20 }, obj = "Examine o que eles faziam aqui", itens = {
		{ "marca", "Um círculo riscado nas raízes, com terra queimada dentro. A casca em volta secou. Isto não é reza. É teste." },
		{ "frasco", "Um frasco com resina e algo amargo. A etiqueta diz: \"Amostra 2 de 8\"." },
		{ "livro", "Um caderno: \"Os bichos se acalmam perto da marca. Depois adoecem. Repetir nos outros pontos.\"" } } },
	{ t = "falar", npc = "maera", onde = "Clareira_da_Fogueira", r = { 6, 18 }, obj = "Mostre a marca a Maera", f = {
		"Então era isto. Minha avó não temia o fogo. Temia o que os homens um dia fariam aqui.",
		"Escute… uma coruja. Fazia dias que nenhuma cantava. Os animais estão voltando para casa.",
		{ per = { { "O que é esta marca?", "Não sei dar nome a ela. Sei o que ela faz: a raiz seca, os animais adoecem. E alguém anota tudo, com letra bonita." }, { "A mata vai se curar?", "A mata sempre se cura. É a nossa memória que demora." } }, sair = "Diga o que faço agora." },
		{ op = { "Quero o projeto de uma arma.", "Quero o projeto de uma armadura.", "Quero o projeto de um escudo." }, r = { "Uma escolha digna. Guarde o projeto. Chegará o dia em que o ferreiro saberá usá-lo.", "Sensatez rara. Leve o projeto ao ferreiro quando a hora chegar.", "Quem protege volta para casa. Guarde bem este projeto." }, guarda = "receita_flo" },
		"\"Amostra 2 de 8.\" Oito lugares. Oito marcas como esta, abertas na carne do mundo.",
		"As Montanhas, o Pântano, as Planícies… Se lá também some o que devia ficar, vá. E pise leve, viajante." } } } },
} },
{ id = "flo_s1", nome = "Resgatar o filhote", bioma = "flo", npc = "nico", sec = true, depois = { "flo", 2 }, missoes = {
{ id = "flo_s1", nome = "Resgatar o filhote", passos = {
	{ t = "falar", npc = "nico", obj = "Fale com Nico, na vila", f = {
		"Você salvou a Avelã! Então pode salvar o Pingo também… não pode?",
		"É o irmão dela. É pequeno, e tem medo de tudo. E agora está sozinho no escuro.",
		{ op = { "Eu acho o Pingo.", "E se ele não quiser voltar?" }, r = { "Eu sabia! Eu disse a todos que você vinha!", "Então cante para ele. Folha, lua, gota, sol. É a única coisa que o acalma." } } } },
	{ t = "rastro", de = "vila", ate = "Clareira_da_Fogueira", frac = 0.42, passo = 40, m = "pegada_casco", obj = "Siga as pegadas pequenas do Pingo" },
	{ t = "habilidade", fim = 2, obj = "Ganhe a confiança do Pingo", itens = { { "filhote", "O Pingo cheira sua mão, espirra, leva um susto com o próprio espirro e fica." } }, vezes = 4, acao = "Cantar baixinho", nome = "Devagar… no ritmo" },
	{ t = "rastro", de = { fim = 2 }, ate = "vila", passo = 60, obj = "Traga o Pingo para casa", seguidor = "filhote", m = false },
	{ t = "falar", npc = "nico", obj = "Entregue o Pingo a Nico", f = { "PINGO! Você voltou! Eu sabia que você voltava!", "Um dia eu também vou guardar as trilhas. A Maera disse. Já estou aprendendo a pisar leve." } } } } } },
{ id = "flo_s2", nome = "O acordo dos lenhadores", bioma = "flo", npc = "bento", sec = true, depois = { "flo", 4 }, missoes = {
{ id = "flo_s2", nome = "O acordo dos lenhadores", passos = {
	{ t = "falar", npc = "bento", obj = "Fale com Bento, na vila", f = {
		"Eu disse palavras que não devia, sobre os guardiões. Agora há um muro entre nós, e o inverno se aproxima.",
		"A vila precisa de lenha. A vila também precisa da mata. Alguém tem de traçar a linha, e não pode ser eu." } },
	{ t = "falar", npc = "isolde", obj = "Ouça o lado de Isolde", f = { "Bento… pediu perdão? Então o inverno será mesmo duro.", "Aceito uma linha. Mas ela passará onde a mata aguenta, não onde é mais cômodo.", "Nossos avós ergueram três marcos. Encontre-os e me diga o que restou em volta." } },
	{ t = "achar", onde = "vila", r = { 70, 140 }, obj = "Encontre os três marcos antigos", itens = {
		{ "pedra", "Marco coberto de musgo. Do lado de cá, mudas novas. Aqui a mata está voltando.", "folha" }, { "pedra", "Marco rachado. Em volta, só tocos velhos. Daqui já tiraram demais.", "risco" }, { "pedra", "Marco inteiro, de pé. Árvores velhas e tortas, boas para lenha.", "monte" } } },
	{ t = "entregar", npc = "isolde", obj = "Leve 4 Madeiras Ancestrais para os novos marcos", itens = { { "madeira_ancestral", 4 } }, falta = { "Traga 4 Madeiras Ancestrais. Marco novo se faz com madeira caída. Assim foi, assim será." }, f = { "Quatro estacas. Agora decida você, que não é de nenhum dos lados: qual será a lei?" } },
	{ t = "falar", npc = "bento", obj = "Anuncie a decisão a Bento", f = {
		{ op = { "Corta-se só nas árvores velhas e tortas.", "Corta-se de um lado este ano, do outro no próximo.", "Quem corta uma, planta duas." }, r = { "Justo. O velho Tomé vai resmungar… e já vive assim há cinquenta anos.", "A mata descansa, e ninguém passa frio. É uma boa lei.", "Duas por uma. Minhas costas vão sofrer. Meus netos vão agradecer." }, guarda = "acordo_flo" },
		"Isolde! Venha cá! Trouxe pão… e um pedido de desculpas." } } } } } },
}
