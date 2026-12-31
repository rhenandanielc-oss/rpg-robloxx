-- Historia central, primeira parte: "Contas que Não Fecham" (30/12/2026). Base: RPG_01 26.17 (C1 e C2; suspeita nao e prova; so nomeia os tres oficiais, sem enfrenta-los). Textos e valores PROVISORIOS.
-- Comeca com 2 pistas (PROVISORIO: o numero esta em aberto no documento). SEGREDO: nada sugere o que a criatura antiga foi; nem se fala dela.
return {
{ id = "gui", nome = "Contas que Não Fecham", bioma = "flo", base = "pro", npc = "elyra", central = true, pistas = 2,
missoes = {
{ id = "gui1", nome = "O primeiro desacordo", passos = {
	{ t = "falar", npc = "elyra", obj = "Leve suas pistas a Elyra, no Pouso dos Viajantes", f = {
		"Deixe-me ver… Duas terras distantes. O mesmo círculo. Os mesmos frascos numerados. Isto não é acaso. É método.",
		"E há mais. Em cada vila surge um agente da Guilda, com o relatório pronto, jurando que tudo está em ordem.",
		{ per = { { "O que significa o círculo?", "Já o procurei em todos os livros que tenho. Não está em nenhum. Alguém o criou… ou arrancou as páginas." }, { "Por que você se importa tanto?", "Porque estudei entre eles. A Guilda me ensinou a ler o passado. Se ela estiver doente, quero ser eu a escrever a verdade." } }, sair = "O que fazemos agora?" },
		{ op = { "A Guilda está mentindo.", "Eles podem estar enganados." }, r = { "Cuidado. A raiva lê o que quer. Eu preciso ler o que está escrito.", "Podem. Por isso perguntamos antes de acusar." }, guarda = "gui_acha" },
		"Procure os agentes. Faça a todos a mesma pergunta: em que dia receberam o relatório?" } },
	{ t = "falar", npc = "livio", carona = "Tavian leva você até a vila da Floresta.", obj = "Pergunte ao Agente Lívio, na vila da Floresta", f = {
		"O relatório dos cervos? Chegou na véspera. A Guilda é sempre eficiente.",
		"Na véspera de… do sumiço. Mas como poderiam… Eu nunca tinha dito isso em voz alta." } },
	{ t = "falar", npc = "salvia", carona = "Tavian conhece a trilha das Alturas.", obj = "Pergunte à Agente Sálvia, na vila das Montanhas", f = {
		"Meus registros são impecáveis. O das minas chegou três dias antes do… Não. Isto não pode estar certo.",
		"Eu carimbei. Sem ler a data. Sete homens debaixo da terra… e eu carimbei." } },
	{ t = "falar", npc = "celso", carona = "Tavian corta caminho até as Planícies.", obj = "Pergunte ao Agente Celso, na vila das Planícies", f = {
		"Tudo em ordem, como sempre! O relatório chegou junto com a caravana desaparecida.",
		"Mas se ela desapareceu, como poderia… Pelos céus. O que foi que eu assinei?" } },
	{ t = "escolha", npc = "elyra", carona = "Tavian leva você de volta ao Pouso.", obj = "Leve as respostas a Elyra", f = { "Três agentes, três datas. Vamos pôr a verdade em ordem." }, perguntas = {
		{ q = "O que as três respostas têm em comum?", op = { "Os agentes combinaram a mentira", "O relatório chegou antes do problema", "Os agentes perderam os papéis" }, certa = 2, erro = "Eles pareciam ensaiados? Ou pareciam assustados com a própria resposta?", ok = "Antes. Alguém escreveu que estava tudo bem antes de alguma coisa dar errado." },
		{ q = "Então quem sabia antes?", op = { "Os três agentes das vilas", "Os moradores", "Quem escreveu os relatórios" }, certa = 3, erro = "Os agentes só leram. Os moradores só sofreram. Sobra quem?", ok = "Quem escreveu. E ninguém assinou. A Guilda assina até o recibo de uma vela." } } } } },
{ id = "gui2", nome = "Documentos em conflito", passos = {
	{ t = "achar", onde = "vila", r = { 14, 46 }, obj = "O vento levou os papéis de Elyra. Recolha todos", acao = "Pegar", itens = {
		{ "folha", "Uma ordem de compra: \"corda fina, quarenta rolos\". Sem nome." },
		{ "folha", "Um recibo de ração doce. \"Entregar à noite.\"" },
		{ "livro", "Um livro de viagens. As páginas de oito dias foram cortadas a faca." },
		{ "folha", "Uma carta: \"O povo confia no azul. Usem o azul.\"" } } },
	{ t = "identificar", onde = "vila", r = { 12, 34 }, obj = "Marque só os documentos com o selo verdadeiro da Guilda", certos = 3, dica = "Elyra: o selo verdadeiro tem o sol inteiro sobre a linha. No falso, o sol está cortado.", itens = {
		{ "livro", "Cera azul funda. O sol inteiro sobre a linha do horizonte.", false, true },
		{ "mapa", "Cera azul clara. O sol cortado ao meio. Feito às pressas.", false },
		{ "folha", "O sol inteiro, a linha reta. Papel caro, daqueles do arquivo.", false, true },
		{ "livro", "Um borrão azul. Alguém apertou tinta com o dedo.", false },
		{ "folha", "O sol inteiro, a linha reta. Embaixo, um número: 5 de 8.", false, true } } },
	{ t = "falar", npc = "vasco", carona = "Jonas espera você na beira do pântano.", obj = "Mostre o selo ao Agente Vasco, na vila do Pântano", f = {
		"Este selo é do arquivo central. Só três pessoas têm a chave daquela gaveta. Eu não sou uma delas.",
		"Eu assinava as folhas em branco. Eram as ordens. \"Poupa tempo\", diziam.",
		{ op = { "Você podia ter perguntado.", "Obrigado por contar agora." }, r = { "Podia. E uma vila inteira adoeceu porque eu me calei.", "Não me agradeça. Encontre quem escreveu por cima do meu nome." }, guarda = "gui_vasco" } } },
	{ t = "ordem", onde = "vila", r = { 9, 24 }, obj = "Ponha os documentos na ordem das datas", dica = "Elyra: primeiro alguém manda. Depois a carga viaja. Depois escrevem que está tudo bem. Só no fim a vila descobre.", itens = {
		{ "livro", "O relatório" }, { "livro", "O sumiço" }, { "livro", "A ordem" }, { "livro", "A remessa" } }, certa = { 3, 4, 1, 2 }, ok = "Ordem, remessa, relatório, sumiço. O papel que dizia \"tudo calmo\" foi escrito quando a carroça já estava na estrada." },
	{ t = "falar", npc = "elyra", carona = "Tavian leva você de volta ao Pouso.", obj = "Fale com Elyra sobre a ordem dos papéis", f = {
		"Siga a rota da remessa. Todas param no mesmo lugar: a Torre do Vigia. Vazia há dez anos, diz a Guilda.",
		"Vazia… e com quatro entregas por semana.",
		"Isto não prova quem deu a ordem. Prova que houve uma. Tavian sabe chegar lá sem ser visto." } } } },
{ id = "gui3", nome = "A torre que não existe", passos = {
	{ t = "falar", npc = "tavian", obj = "Combine a ida com Tavian", f = {
		"O sexto atalho. Espinhos, abismo e nenhuma segunda chance.",
		{ op = { "Entramos sem barulho.", "Entramos e pronto." }, r = { "Sábio. Copie os registros e suma. Que nunca saibam que estivemos lá.", "Então que saibam o nosso nome." }, guarda = "gui_torre" },
		"Elyra irá conosco. Eu disse que não. Ela já afiava a pena." } },
	{ t = "ir", onde = "Torre_do_Vigia", raio = 34, carona = "Tavian leva você pelo atalho número seis.", obj = "Chegue à Torre do Vigia", chegou = "Luz de lampião numa torre morta. Marcas de roda, ainda frescas, na lama." },
	{ t = "furtivo", onde = "Torre_do_Vigia", r = { 9, 34 }, guardas = { "capanga", "besteiro", "capanga", "bruto" }, obj = "Copie os três registros. Escondido ou lutando", acao = "Copiar", itens = {
		{ "livro", "Entradas e saídas. Bicho, pedra, água, terra. Tudo pesado e numerado." },
		{ "livro", "Pagamentos aos mascarados. Em dia. Com moeda nova." },
		{ "mapa", "As rotas de novo. Quatro você já conhece. Quatro ainda não." } } },
	{ t = "luzes", onde = "Torre_do_Vigia", r = { 10, 30 }, n = 5, obj = "Acenda os lampiões para chamar Elyra", dica = "Os lampiões dividem a mesma corrente. Mexer num mexe nos vizinhos.", ok = "Cinco luzes na torre. Lá embaixo, uma lanterna responde. Elyra está subindo." },
	{ t = "proteger", onde = "Torre_do_Vigia", r = { 6, 18 }, npc = "elyra", tempo = 50, obj = "Proteja Elyra enquanto ela compara as assinaturas", barra = "Elyra compara as assinaturas", ondas = { { "capanga", "capanga" }, { "besteiro", "capanga", "capanga" }, { "bruto", "besteiro" } } },
	{ t = "chefe", onde = "Torre_do_Vigia", r = { 6, 22 }, nome = "Capitão Ferrolho", vida = 480, ajuda = { "capanga", "besteiro" }, obj = "Derrote o Capitão Ferrolho" },
	{ t = "achar", onde = "Torre_do_Vigia", r = { 5, 26 }, obj = "Reviste a mesa do capitão", itens = {
		{ "folha", "Uma ordem sobre amostras e frascos. No fim, duas letras: S. C." },
		{ "folha", "Uma ordem sobre carroças e estradas. No fim, duas letras: B. H." },
		{ "folha", "Uma ordem curta: \"Quem viu, não viu.\" No fim, duas letras: V. D." } } },
	{ t = "falar", npc = "elyra", onde = "Torre_do_Vigia", r = { 6, 20 }, obj = "Mostre as três folhas a Elyra", f = {
		"Três letras. Três mãos. Não é um ladrão com um carimbo roubado.",
		"Eu conheço a primeira. Eu… aprendi a escrever com essa letra.",
		"Vamos voltar. Aldren precisa ver isto. E vai doer." } } } },
{ id = "gui4", nome = "Três assinaturas", passos = {
	{ t = "falar", npc = "aldren", carona = "Tavian leva você de volta ao Pouso.", obj = "Mostre as assinaturas a Aldren", f = {
		"S. C. … B. H. … V. D. … Dê-me um momento.",
		"Serena Corval, senhora dos arquivos e das pesquisas. Brennar Harth, das expedições. Varric Durn, da segurança.",
		"Marchei com os três. Brennar me carregou nas costas quando a neve quase me levou. Isto dói mais do que qualquer ferida.",
		{ per = { { "Como era Serena Corval?", "Brilhante. Queria entender tudo, até o fim. Eu devia ter perguntado o que ela faria ao chegar lá." }, { "E Varric Durn?", "Um homem de ordem. Dizia que a paz se constrói com silêncio. Só agora entendo o silêncio de quem." } }, sair = "Sinto muito, Aldren." },
		"Ouça os outros. Eu preciso conversar com o fogo." } },
	{ t = "varios", obj = "Ouça o que os amigos sabem", npcs = {
		{ "mirela", { "Serena me pediu, certa vez, uma lista: quais feras adoecem mais devagar.", "Pensei que fosse para curá-las. Fui eu que escrevi a lista, viajante." } },
		{ "tavian", { "Brennar comprou os meus mapas. Todos. Disse que protegeria os viajantes.", "Nunca me perguntou onde havia água. Só onde a estrada não tinha olhos." } },
		{ "bruna", { "Varric esteve aqui há poucos dias. Cortês. Queria saber quem anda fazendo perguntas.", "Respondi que ninguém. Foi a primeira mentira que escrevi num relatório. E eu a escreveria de novo." } } } },
	{ t = "escolha", npc = "aldren", obj = "Junte as peças com Aldren", f = { "Está bem. O fogo já me disse o que eu não queria ouvir. Vamos dar nome às coisas." }, perguntas = {
		{ q = "Quem precisava dos frascos numerados?", op = { "Brennar, das expedições", "Varric, da segurança", "Serena, das pesquisas" }, certa = 3, erro = "Lembre da lista da Mirela. Para quem ela fez?", ok = "Serena. Ela sempre quis saber até onde uma vida aguenta." },
		{ q = "Quem abriu as estradas para as carroças?", op = { "Brennar, com os mapas do Tavian", "Serena, com os livros", "Varric, com os guardas" }, certa = 1, erro = "Quem comprou todos os mapas?", ok = "Brennar. Estrada, para ele, é estrada. Ele não olha o que vai em cima." },
		{ q = "E quem calou as vilas?", op = { "Os agentes", "Varric", "Os mascarados, sozinhos" }, certa = 2, erro = "\"Quem viu, não viu.\" De quem são essas duas letras?", ok = "Varric. Ele chama isso de ordem." } } },
	{ t = "falar", npc = "elyra", obj = "Decida com Elyra o próximo passo", f = {
		"Temos três nomes, quatro terras e uma pilha de papéis. Só não temos o que importa: prova.",
		"Duas letras se apagam com uma gota de tinta. Eles são amados pelo povo. Nós somos quatro vozes ao redor de uma fogueira.",
		{ op = { "Então buscaremos o resto.", "Alguém precisa ser avisado." }, r = { "Buscaremos. Com paciência, e com cópia de tudo.", "Ainda não. Quem avisa cedo demais avisa o inimigo." }, guarda = "gui_fim" },
		"Os frascos vão até oito. Restam quatro terras. As estradas ainda estão fechadas… mas nenhuma estrada se fecha para sempre.",
		"Guarde tudo no Diário. E durma com a mão na espada, viajante." } } } },
} } }
