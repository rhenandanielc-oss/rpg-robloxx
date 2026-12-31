-- Pedidos do quadro: tarefas comuns que se repetem (30/12/2026). Base OFICIAL: RPG_01 26.18 1D ("atividades repetiveis podem oferecer pequenas recompensas comuns"). Textos, tipos e valores PROVISORIOS.
-- Cada pedido tem 3 jogos de lugares (Pontos: "id.passo", "id.passo~2", "id.passo~3"). q = quadro onde aparece.
local function C(id, q, nome, papel, paga, passos) return { id = id, q = q, nome = nome, papel = papel, paga = paga, bioma = q == "pro" and "flo" or q, base = q, rep = true, missoes = { { id = id, nome = nome, passos = passos } } } end
local function fim(npc, obj, ...) return { t = "falar", npc = npc, obj = obj, f = { ... } } end
return {
-- Pouso dos Viajantes
C("c_pro1", "pro", "Carga perdida", "Carga perdida da Guilda", 45, {
	{ t = "procurar", onde = "vila", r = { 60, 140 }, n = 2, obj = "Encontre a carga perdida da Guilda", acao = "Recolher", itens = { { "caixote", "Inteiro. Alguém escreveu \"frágil\" e desistiu." }, { "saco", "Um saco de sal, ainda seco por dentro." } } },
	fim("bruna", "Avise Bruna", "A mesma subida, sempre. Um dia haverá uma ponte ali. Até lá, há você.") }),
C("c_pro2", "pro", "A ronda dos postes", "Tavian procura alguém que corra", 45, {
	{ t = "corrida", de = "vila", ate = "Oratorio_da_Mata", ates = { "Oratorio_da_Mata", "Guincho_de_Carga", "Refugio_do_Vale" }, comp = 300, passo = 34, m = "poste", obj = "Faça a ronda dos postes correndo", fim_txt = "O último poste. Todos de pé, todos acesos." },
	fim("tavian", "Conte a Tavian", "Todos os postes de pé? Então esta noite ninguém se perde. Bom trabalho.") }),
C("c_pro3", "pro", "Patas presas", "Mirela precisa de mãos calmas", 45, {
	{ t = "habilidade", onde = "vila", r = { 50, 125 }, obj = "Solte os bichos dos laços", itens = { { "filhote", "Solto. Ele leva um segundo para acreditar." }, { "filhote", "Solto. Este já sai pulando." } }, vezes = 3, acao = "Soltar", nome = "Com calma" },
	fim("mirela", "Avise Mirela", "Eles se lembram de quem os solta. Um dia, isso vai salvar a sua vida.") }),
C("c_pro4", "pro", "Barulho na estrada", "Aldren pede ajuda com mascarados", 60, {
	{ t = "luta", onde = "vila", r = { 90, 150 }, obj = "Afaste os mascarados da estrada", ondas = { { "capanga", "capanga" }, { "besteiro", "capanga" } } },
	fim("aldren", "Avise Aldren", "A estrada respira outra vez. Sente-se. Quem protege os outros também precisa de fogo.") }),
-- Floresta
C("c_flo1", "flo", "Lenha para a vila", "Bento precisa de madeira", 60, {
	{ t = "entregar", npc = "bento", obj = "Leve 2 Madeiras Ancestrais a Bento", itens = { { "madeira_ancestral", 2 } }, falta = { "Duas Madeiras Ancestrais. Da caída. Dei a minha palavra a Isolde." }, f = { "Boa madeira, e seca. Esta noite ninguém passa frio.", "Isolde me viu trabalhar… e inclinou a cabeça. Há anos eu esperava por isso." } } }),
C("c_flo2", "flo", "A porteira de novo", "Fugiram do cercado outra vez", 45, {
	{ t = "procurar", onde = "vila", r = { 60, 150 }, n = 2, obj = "Encontre as corças que fugiram", acao = "Chegar perto", itens = { { "filhote", "Esta pastava entre as flores, sem medo nenhum." }, { "filhote", "Esta olhava para a mata aberta. Demora, mas volta com você." } } },
	fim("isolde", "Avise Isolde", "As duas, sãs e salvas. A mata agradece, e eu também.") }),
C("c_flo3", "flo", "Laços na trilha", "Maera achou laços armados", 45, {
	{ t = "habilidade", onde = "vila", r = { 45, 120 }, obj = "Desarme os laços da trilha", itens = { { "corda", "Um a menos." }, { "corda", "Este estava bem escondido." }, { "corda", "Trilha limpa." } }, vezes = 2, acao = "Desarmar", nome = "Mão firme" },
	fim("maera", "Avise Maera", "Quem arma um laço não tem coragem de olhar a presa nos olhos. Você teve.") }),
C("c_flo4", "flo", "Mascarados na mata", "Mascarados rondam a vila", 60, {
	{ t = "luta", onde = "vila", r = { 90, 150 }, obj = "Afaste os mascarados da mata", ondas = { { "capanga", "besteiro" }, { "capanga", "capanga" } } },
	fim("maera", "Avise Maera", "Ouvi as lâminas daqui. Eles pensarão duas vezes antes de voltar.") }),
C("c_flo5", "flo", "Luz na trilha", "Nico quer as lanternas acesas", 45, {
	{ t = "habilidade", onde = "vila", r = { 34, 90 }, obj = "Acenda as lanternas da trilha", itens = { { "poste", "Acesa." }, { "poste", "Acesa. As sombras recuam um passo." }, { "poste", "Acesa. Dá para ver a vila daqui." } }, vezes = 2, acao = "Acender", nome = "Sem apagar a faísca" },
	fim("nico", "Conte a Nico", "O escuro foi embora! Agora quem estiver perdido vai saber para onde vir.") }),
-- Montanhas
C("c_mon1", "mon", "Ferro para a forja", "Torven precisa de ferro", 60, {
	{ t = "entregar", npc = "torven", obj = "Leve 2 Ferros a Torven", itens = { { "ferro_montanhes", 2 } }, falta = { "DOIS FERROS! A forja não pode apagar!" }, f = { "BOM FERRO! Ouça como canta! Isto vai segurar um teto sobre a cabeça de alguém!" } } }),
C("c_mon2", "mon", "Pão para os turnos", "Ilma tem pão quente", 45, {
	{ t = "corrida", onde = "vila", r = { 24, 80 }, n = 5, solto = true, m = "cesto", obj = "Entregue o pão antes que esfrie!", fim_txt = "Cinco pães. Cinco portas que se abrem sorrindo." },
	fim("ilma", "Avise Ilma", "Todos quentes? Então este último é seu. Coma. Ninguém protege esta montanha de estômago vazio.") }),
C("c_mon3", "mon", "Escoras frouxas", "Ruy ouviu um estalo", 45, {
	{ t = "habilidade", onde = "vila", r = { 30, 100 }, obj = "Firme as escoras da encosta", itens = { { "escora", "Firme." }, { "escora", "Firme. A pedra se cala." }, { "escora", "Firme. A encosta dorme." } }, vezes = 3, acao = "Firmar", nome = "Bata na hora certa" },
	fim("ruy", "Avise Ruy", "Escute… Nada. Não há som mais bonito para um mineiro.") }),
C("c_mon4", "mon", "Gente na encosta", "Mascarados perto da mina", 60, {
	{ t = "luta", onde = "vila", r = { 90, 150 }, obj = "Afaste os mascarados da encosta", ondas = { { "capanga", "capanga" }, { "besteiro", "capanga" } } },
	fim("torven", "Avise Torven", "EU TERIA IDO COM VOCÊ! Estas pernas é que já não obedecem ao coração!") }),
C("c_mon5", "mon", "Cling, clang", "Cadu perdeu outra coisa", 45, {
	{ t = "procurar", onde = "vila", r = { 60, 150 }, n = 2, obj = "Encontre as ferramentas de Cadu", acao = "Pegar", itens = { { "ferramentas", "A lima. Estava quase na neve." }, { "ferramentas", "O alicate, gasto por três gerações de mãos." } } },
	fim("cadu", "Devolva a Cadu", "Desta vez eu contei a verdade ao Torven antes. Ele só pôs a mão no meu ombro.") }),
-- Pantano
C("c_pan1", "pan", "Fibra para as redes", "Neris precisa de fibra", 60, {
	{ t = "entregar", npc = "neris", obj = "Leve 2 Fibras de Mangue a Neris", itens = { { "fibra_mangue", 2 } }, falta = { "Duas fibras, das compridas. Delas depende a rede… e a atadura." }, f = { "Perfeitas. Metade vira rede, metade vira atadura. As duas seguram vidas." } } }),
C("c_pan2", "pan", "Ervas amargas", "Acabou a raiz amarga", 45, {
	{ t = "achar", onde = "Passagem_das_Raizes", r = { 14, 60 }, carona = "Jonas leva você de canoa até as raízes.", obj = "Colha raiz amarga na Passagem das Raízes", acao = "Colher", itens = { { "erva", "Amarga só de cheirar." }, { "erva", "Um sapo observa enquanto você colhe esta." }, { "erva", "Amarga como poucas. É a melhor." } } },
	{ t = "falar", npc = "neris", carona = "Jonas espera com a canoa.", obj = "Leve as ervas a Neris", f = { "O cheiro da cura nunca foi doce. Bom trabalho." } } }),
C("c_pan3", "pan", "O varal da Marta", "O vento levou a roupa", 45, {
	{ t = "achar", onde = "vila", r = { 12, 60 }, tabua = { 3, 13, 10, 70 }, obj = "Recolha o que o vento levou", acao = "Pegar", itens = { { "saco", "Uma trouxa de roupas, presa num galho." }, { "cesto", "O cesto de prender roupa." }, { "saco", "Um lençol. Um caranguejo o defendia." } } },
	fim("marta", "Leve a roupa a Marta", "O vento leva, e você traz de volta. Que alguém faça o mesmo por você, viajante.") }),
C("c_pan4", "pan", "Vultos nas raízes", "Mascarados perto da água", 60, {
	{ t = "luta", onde = "Passagem_das_Raizes", r = { 8, 30 }, carona = "Jonas leva você de canoa até as raízes.", obj = "Afaste os mascarados das raízes", ondas = { { "capanga", "besteiro" }, { "capanga", "capanga" } } },
	{ t = "falar", npc = "jonas", carona = "A canoa está no mesmo lugar.", obj = "Avise Jonas", f = { "…", "Obrigado. A água ficou em paz." } } }),
C("c_pan5", "pan", "Remédio quente", "Neris tem casas a visitar", 45, {
	{ t = "corrida", onde = "vila", r = { 14, 60 }, n = 4, tabua = { 4, 13, 12, 80 }, solto = true, m = "cesto", obj = "Entregue o remédio antes que esfrie!", fim_txt = "Quatro casas. Quatro mãos que apertam a sua." },
	fim("neris", "Avise Neris", "Tomaram tudo? Então veremos o sol nascer com todos de pé.") }),
-- Planicies
C("c_pla1", "pla", "Couro para os arreios", "Duarte compra couro", 60, {
	{ t = "entregar", npc = "duarte", obj = "Leve 2 Couros a Duarte", itens = { { "couro_planicies", 2 } }, falta = { "Dois couros. Pago preço justo, em moeda, na sua mão." }, f = { "Macio e inteiro. Aqui está. Um mercador vale o que vale a sua palavra." } } }),
C("c_pla2", "pla", "Maçãs na estrada", "A carroça do Tino virou", 45, {
	{ t = "procurar", onde = "vila", r = { 60, 150 }, n = 3, obj = "Recolha as maçãs do Tino", acao = "Pegar", itens = { { "cesto", "Um cesto. As marcas de dente são de cavalo." }, { "cesto", "Outro cesto, quase cheio." }, { "saco", "O saco de reserva, intacto." } } },
	fim("tino", "Leve as maçãs a Tino", "A Estrela agradece. Quem alimenta um cavalo ganha um amigo que não esquece.") }),
C("c_pla3", "pla", "Fogo no capim", "Fumaça perto da vila", 60, {
	{ t = "corrida", onde = "vila", r = { 60, 130 }, n = 5, solto = true, fx = "fogo", m = "fogo", obj = "Apague os focos antes que se espalhem!", fim_txt = "Só fumaça agora. O capim cresce de novo em uma semana." },
	fim("heitor", "Avise Heitor", "Cinco focos, nenhuma casa perdida. Vou escrever o seu nome no livro da guarda.") }),
C("c_pla4", "pla", "Cobrança na estrada", "Mascarados pedem pedágio", 60, {
	{ t = "luta", onde = "vila", r = { 90, 150 }, obj = "Acabe com o pedágio dos mascarados", ondas = { { "capanga", "capanga" }, { "besteiro", "capanga" } } },
	fim("heitor", "Avise Heitor", "A estrada é livre outra vez. Foi por isto que jurei. Hoje, você cumpriu o juramento comigo.") }),
C("c_pla5", "pla", "Cerca caída", "O vento derrubou a cerca", 45, {
	{ t = "habilidade", onde = "vila", r = { 34, 100 }, obj = "Levante a cerca da Rosa", itens = { { "cerca", "De pé." }, { "cerca", "De pé. Uma galinha observa, imóvel." }, { "cerca", "De pé. A cerca aguenta mais um inverno." } }, vezes = 3, acao = "Levantar", nome = "Martelo no prego" },
	fim("rosa", "Avise Rosa", "Do alto do moinho eu vi tudo. Trabalho honesto se reconhece de longe.") }),
}
