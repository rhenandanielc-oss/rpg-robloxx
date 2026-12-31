-- Comeco do jogo: "Primeiros Passos" (30/12/2026). Aldren, Elyra, Tavian e Mirela sao OFICIAIS (RPG_01 26.17); textos, lugar (Pouso dos Viajantes) e valores PROVISORIOS.
-- A Guilda aqui ainda e respeitada e ajuda. SEGREDO: nada sugere o que esta por tras.
return {
{ id = "pro", nome = "Primeiros Passos", bioma = "flo", base = "pro", npc = "aldren", central = true,
missoes = {
{ id = "pro1", nome = "Um rosto novo", passos = {
	{ t = "falar", npc = "aldren", obj = "Fale com Aldren, no Pouso dos Viajantes", f = {
		"Mais um rosto que a estrada me traz. Aproxime-se do fogo, viajante. A noite aqui cobra caro de quem fica longe da luz.",
		"Sou Aldren. Trinta anos guio quem chega por esta trilha. Perdi dois mapas… e nenhum viajante. O que traz você aqui?",
		{ op = { "Vim conhecer o mundo.", "Vim atrás das feras." }, r = { "O mundo é vasto, e não pede licença a ninguém. Quem o respeita volta para contar.", "Então ouça um velho: elas não são prêmio. São donas desta terra há mais tempo do que nós." }, guarda = "pro_vim" },
		"Este é o Pouso dos Viajantes. Enquanto este fogo arder, ninguém aqui está sozinho.",
		{ per = { { "Que lugar é este?", "O último abrigo antes da mata fechada. Reis passaram por aqui. Ladrões também. O fogo tratou todos igual." }, { "Quem é você, de verdade?", "Um homem que aprendeu cada pedra desta estrada com os próprios pés. O resto são histórias, e a noite é longa." }, { "O que há além da mata?", "Montanhas que respiram, um pântano que guarda segredos e planícies onde o vento manda. Um passo de cada vez." } }, sair = "Estou pronto para começar." },
		"Três amigos dividem este fogo comigo. Elyra lê o que os mortos escreveram. Tavian anda onde não há caminho. Mirela entende as feras. Vá até eles." } },
	{ t = "varios", obj = "Conheça os amigos de Aldren", npcs = {
		{ "elyra", { "Nem mais um passo! Sob a sua bota há uma inscrição de seiscentos anos. …Pronto. Agora respire.", "Elyra Voss, cronista. As ruínas falam, mas falam baixo. Se encontrar algo escrito, por menor que seja, traga a mim." } },
		{ "tavian", { "Tavian. Nove atalhos levam daqui ao mar. Oito já tentaram me matar.", "O nono é seguro. Por isso ninguém fala dele." } },
		{ "mirela", { "Silêncio. Há um cervo atrás de você. Não se vire… Pronto. Ele já decidiu que você não é ameaça.", "Sou Mirela. Fera nenhuma tem dono. Tem confiança, e confiança se ganha devagar." } } } },
	{ t = "achar", onde = "vila", r = { 24, 62 }, obj = "Sua bagagem caiu no caminho. Recolha as três coisas", acao = "Pegar", itens = {
		{ "bolsa", "Sua bolsa. Alguém pequeno e faminto chegou antes de você." },
		{ "mapa", "Seu mapa. Metade dele diz \"aqui não sei\"." },
		{ "ferramentas", "Suas ferramentas, molhadas de orvalho, mas inteiras." } } },
	{ t = "falar", npc = "aldren", obj = "Volte a Aldren", f = {
		"Recuperou o que era seu. Bom. Na estrada, quem não cuida do pouco perde o muito.",
		"Leve esta bússola. Ela aponta para o que você busca. Toque nela e o Diário se abre: lugares, histórias e pistas vivem ali.",
		"Junto ao fogo há um quadro de pedidos. Gente simples, com problemas de verdade. Eles pagam o que podem.",
		"A Guilda do Horizonte guarda estas estradas há gerações. Bruna, a agente dela, procura braços fortes. Fale com ela." } } } },
{ id = "pro2", nome = "Um favor para a Guilda", passos = {
	{ t = "falar", npc = "bruna", obj = "Fale com Bruna, da Guilda do Horizonte", f = {
		"Que o horizonte guie os seus passos! É a saudação da Guilda. Confesso que ensaiei.",
		"Nossa carroça tombou na subida. Cobertores, farinha, remédio… tudo ladeira abaixo. Há vilas inteiras esperando por isso.",
		{ op = { "Eu recolho.", "A Guilda não tem gente para isso?" }, r = { "Então a estrada ainda tem gente boa. São três volumes. Procure encosta abaixo.", "Tem. Neste posto, tem a mim. Uma agente e uma estrada inteira." } },
		"Confie nos seus sentidos. Quanto mais perto, mais forte você vai sentir.",
		{ per = { { "O que é a Guilda do Horizonte?", "Construtores de pontes, guardiões de estradas. Onde há uma placa azul, há alguém disposto a ajudar. Foi por isso que entrei." }, { "Por que essa carga importa?", "O inverno do norte não espera. Um cobertor atrasado é uma criança com frio." } }, sair = "Vou buscar a carga." } } },
	{ t = "procurar", onde = "vila", r = { 60, 135 }, n = 3, obj = "Encontre a carga que rolou", acao = "Recolher", itens = {
		{ "caixote", "Cobertores para as vilas do norte. Um deles está bordado: \"volte logo\"." },
		{ "saco", "Farinha. O saco rasgou na queda, mas ainda há pão para uma vila inteira aqui." },
		{ "caixote", "Este não tem etiqueta. Só um pingo de cera azul." } } },
	{ t = "habilidade", onde = "vila", r = { 14, 34 }, obj = "Conserte a roda da carroça", itens = { { "roda", "A roda gira firme, sem um gemido." } }, vezes = 3, acao = "Consertar", nome = "Bata na hora certa" },
	{ t = "falar", npc = "bruna", obj = "Avise Bruna que está tudo pronto", f = {
		"Tudo de volta. Hoje, em algum lugar do norte, alguém vai dormir aquecido por sua causa.",
		"O volume sem marca? Vem do arquivo central. Sempre aparece um. Nunca me dizem o que há dentro… e eu nunca insisti.",
		"Tome. A Guilda honra as suas dívidas. Sempre honrou." } } } },
{ id = "pro3", nome = "A confiança demora", passos = {
	{ t = "falar", npc = "mirela", obj = "Fale com Mirela", f = {
		"Você ficou. A maioria corre atrás do primeiro lobo que vê… e não volta.",
		"Um filhote passou de madrugada, mancando. Está sozinho, e o medo dele cheira de longe.",
		"Siga as marcas. Sem pressa. Se ele fugir, você perdeu. Se ele olhar nos seus olhos, espere." } },
	{ t = "rastro", de = "vila", ate = "Poco_Esquecido", frac = 0.42, passo = 30, m = "pegada_casco", obj = "Siga as marcas do filhote" },
	{ t = "habilidade", fim = 2, obj = "Tire o espinho sem assustar o filhote", itens = { { "filhote", "Ele pisa. Pisa de novo. Então ergue os olhos, e por um instante conhece você." } }, vezes = 4, acao = "Acalmar", nome = "Respire com ele" },
	{ t = "escolha", npc = "mirela", obj = "Conte a Mirela como foi", f = { "A mãe o encontrou. Eu vi daqui. Agora escute, porque isto vale mais do que ouro." }, perguntas = {
		{ q = "Como alguém ganha um companheiro de verdade?", op = { "Comprando na vila", "Trazendo um ovo do ninho e cuidando dele", "Domando um adulto à força" }, certa = 2, erro = "Adulto nenhum aceita coleira. Pense em quem ainda não nasceu.", ok = "Isso. Do ovo. Mas todo ovo tem mãe e pai… e os dois têm dentes." },
		{ q = "E onde esse ovo nasce?", op = { "No Refúgio, na região dele", "Na mochila", "Em qualquer fogueira" }, certa = 1, erro = "Ovo precisa da terra dele. Existe um lugar só seu onde essa terra cresce.", ok = "No Refúgio. Cada terra que você conhece de verdade cresce lá dentro também." } } },
	{ t = "falar", npc = "mirela", obj = "Ouça o último conselho de Mirela", f = {
		"Guarde este aviso. Uma fera adulta não é um treino. É uma montanha com fome.",
		"Vá com preparo, vá em companhia, ou não vá. E se ela avisar antes de atacar… acredite.",
		"Tavian parte hoje para a mata. Siga com ele. E tragam-se vivos, os dois." } } } },
{ id = "pro4", nome = "A estrada da mata", passos = {
	{ t = "falar", npc = "tavian", obj = "Fale com Tavian", f = {
		"A vila da Floresta? Eu levo. Mas a mata não espera por pés lentos. Mostre-me os seus.",
		{ op = { "Aposto que chego antes.", "Isso é mesmo necessário?" }, r = { "Ha! Coragem você tem. Siga os postes.", "Lá dentro, quem não corre não volta. Siga os postes." } } } },
	{ t = "corrida", de = "vila", ate = "Refugio_do_Vale", frac = 0.27, passo = 34, m = "poste", obj = "Corra pelos postes antes de Tavian!", fim_txt = "Você chega primeiro. Tavian inclina a cabeça, em respeito." },
	{ t = "luta", fim = 2, r = { 6, 22 }, obj = "Mascarados na estrada! Defenda-se", ondas = { { "capanga" }, { "capanga", "capanga" } } },
	{ t = "achar", fim = 2, r = { 5, 24 }, obj = "Veja o que eles deixaram cair", itens = {
		{ "corda", "Corda fina, de trançado apertado. Serve para bicho, não para fardo." },
		{ "bolsa", "Moedas novas demais para o bolso de ladrão de estrada." } } },
	{ t = "falar", npc = "tavian", fim = 2, r = { 5, 18 }, obj = "Fale com Tavian na estrada", f = {
		"Quinze anos nesta estrada. Conheço cada ladrão pelo nome. Estes… eu nunca vi.",
		"Rosto coberto. Corda de caçador. Moeda recém-cunhada. Alguém paga por isso, e paga bem.",
		"Guarde isso com você. A vila fica longe, mas conheço um caminho que os mapas esqueceram." } },
	{ t = "falar", npc = "maera", carona = "Tavian leva você pelo oitavo atalho até a vila da Floresta.", obj = "Vá à vila da Floresta e apresente-se a Maera", f = {
		"Tavian trouxe você pela trilha velha… e você chegou de pé. A mata deixou. Isso quer dizer alguma coisa.",
		"Sou Maera. Guardo estas trilhas, como minha mãe guardou, e a mãe dela.",
		"Descanse. Depois me procure. Há algo errado nesta mata, e preciso de olhos que venham de fora." } } } },
} } }
