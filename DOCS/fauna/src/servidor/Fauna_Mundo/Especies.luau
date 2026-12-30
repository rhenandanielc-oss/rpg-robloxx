-- Fauna_Mundo/Especies (27/12/2026): as 24 especies de fauna de recurso, 3 por bioma (lista OFICIAL). Como cada uma vive, foge ou se defende.
-- TODOS OS NUMEROS SAO PROVISORIOS, menos o Rato Espinhoso (foge a 16 studs/s, oficial). Vida e dano se acertam depois, com todos os animais juntos.
--   bando = quantos nascem juntos; raio = ate onde passeiam em volta do ponto; ve = de que distancia percebem uma pessoa andando
--   jeito = "corre" | "voa" | "esconde" (enterra) | "enrola" | "agua"      foge = velocidade da fuga; seg = distancia em que se sente seguro
--   golpes = quantos golpes medios de espada aguenta (o dano das armas e refeito aqui; animal de jogador e fera usam a vida direta)
--   briga = { quando = "perto" (territorial) | "ferido" (so se machucado ou encurralado) | "fraco" (pessoa com pouca vida), dano, alc, cad, persegue, bando, investe }
--   da = o que se coleta do corpo: { material, chance, de, ate }; o ultimo e o mais raro
--   carne = carne para o animal do jogador (a mesma do lobo; cervo 3 e javali 4 sao os numeros ja usados)
-- VELOCIDADE REAL (27/12, pedido do usuario): regua = lobo do jogo a 21,4 studs/s = 56 km/h de verdade. Antilope 88 km/h, avestruz 70, cervo 60-70, lebre 60, javali 40-48.
--   Ninguem ficou mais lento que uma pessoa correndo (20) se na vida real foge dela. O cervo ganha do lobo no arranque; o lobo ganha no cansaco, no cerco e nos animais fracos.
--   folego = segundos correndo no maximo antes de cansar; resto = quanto sobra da velocidade cansado; longo = quando esgota de vez (22 s); caca = folego quando uma fera persegue
--   acel = arranque (studs/s2); giro = curva correndo (rad/s); zigue = quebra o rumo quando quem persegue chega perto; mergulho = velocidade do ataque do alto;
--   presa = os dragoes cacam quando tem fome; soFoge = o lobo trata como caca (nao como inimigo); miudo = feras grandes ignoram
local E = {}
-- Pantano Nebuloso
E.garca = { nome = "Garça-do-Pântano", bioma = "pan", voo = "garca_voo", bando = { 1, 2 }, raio = 34, vida = 90, golpes = 3, ve = 40, jeito = "voa", foge = 10, voaVel = 24, alt = 22, seg = 95, aguaMax = 1.15, aguaMin = 0.2, soFoge = true, miudo = true, pesca = true,
	da = { { "pena_garca", 1, 1, 3 } } }
E.javali_brejo = { nome = "Javali-do-Brejo", carne = 4, bioma = "pan", bando = { 1, 3 }, raio = 55, vida = 420, golpes = 9, ve = 34, jeito = "corre", foge = 21, folego = 8, resto = 0.82, seg = 80, aguaMax = 1.8,
	briga = { quando = "perto", perto = 17, dano = 15, alc = 3.4, cad = 1.7, persegue = 46, seg = 16, bando = true, vel = 17, investe = { dano = 22, vel = 27, de = 13, ate = 38, espera = 6.5 } },
	da = { { "couro_javali_brejo", 1, 1, 2 }, { "tendao_javali_brejo", 0.35, 1, 1 } } }
E.besouro_luminoso = { nome = "Besouro Luminoso", bioma = "pan", bando = { 1, 3 }, raio = 22, vida = 70, golpes = 4, ve = 16, jeito = "esconde", foge = 6.5, seg = 40, clarao = true, soFoge = true, miudo = true,
	da = { { "carapaca_translucida", 1, 1, 2 }, { "glandula_luminosa", 0.3, 1, 1 } } }
-- Montanhas Altas
E.ibex = { nome = "Íbex Montanhês", carne = 3, bioma = "mon", bando = { 2, 3 }, raio = 60, vida = 260, golpes = 6, ve = 44, jeito = "corre", foge = 24, folego = 10, resto = 0.82, acel = 32, giro = 4.8, seg = 100, sobe = 1.5, soFoge = true, presa = true,
	briga = { quando = "ferido", dano = 13, alc = 3.2, cad = 1.9, persegue = 20, seg = 5, vel = 15, uma = true },
	da = { { "pele_ibex", 1, 1, 2 }, { "tendao_ibex", 0.6, 1, 1 }, { "chifre_ibex", 0.28, 1, 1 } } }
E.aguia = { nome = "Águia-real", bioma = "mon", voo = "aguia_voo", bando = { 1, 2 }, raio = 40, vida = 200, golpes = 5, ve = 46, jeito = "voa", foge = 11, voaVel = 32, mergulho = 46, alt = 34, seg = 90, miudo = true, voaSempre = 0.55,
	briga = { quando = "ferido", perto = 24, dano = 14, alc = 5.5, cad = 5, persegue = 90, seg = 26, mergulha = true },
	da = { { "pena_aguia", 1, 1, 3 }, { "garra_aguia", 0.3, 1, 1 } } }
E.besouro_rochoso = { nome = "Besouro Rochoso", bioma = "mon", bando = { 1, 2 }, raio = 20, vida = 340, golpes = 9, ve = 14, jeito = "esconde", foge = 5, seg = 30, frente = 0.5, camufla = true, miudo = true,
	briga = { quando = "ferido", perto = 7, dano = 11, alc = 2.8, cad = 1.8, persegue = 16, seg = 14, vel = 6 },
	da = { { "carapaca_rochosa", 1, 1, 2 }, { "mandibula_rochosa", 0.32, 1, 1 } } }
-- Floresta Ancestral
E.cervo = { nome = "Cervo-do-Bosque", carne = 3, especie = "CervoDoBosque", bioma = "flo", bando = { 2, 3 }, raio = 60, vida = 220, golpes = 5, ve = 46, jeito = "corre", foge = 28, folego = 9, resto = 0.8, caca = 5, acel = 34, giro = 4.6, seg = 120, soFoge = true, presa = true,
	da = { { "pele_cervo", 1, 1, 2 }, { "tendao_cervo", 0.6, 1, 1 }, { "galhada_cervo", 0.28, 1, 1 } } }
E.javali = { nome = "Javali Silvestre", carne = 4, especie = "JavaliSilvestre", bioma = "flo", bando = { 2, 3 }, raio = 50, vida = 300, golpes = 6, ve = 34, jeito = "corre", foge = 21, folego = 8, resto = 0.82, caca = 5, acel = 28, seg = 90, soFoge = true, presa = true,
	da = { { "couro_javali", 1, 1, 2 }, { "cerdas_javali", 0.6, 1, 2 }, { "presa_javali", 0.28, 1, 1 } } }
E.coruja = { nome = "Coruja-da-Floresta", bioma = "flo", voo = "coruja_voo", bando = { 1, 1 }, raio = 40, vida = 70, golpes = 2, ve = 30, jeito = "voa", foge = 6, voaVel = 20, alt = 17, seg = 80, soFoge = true, miudo = true, galho = true, voaSempre = 0.3,
	da = { { "pena_coruja", 1, 1, 2 }, { "garra_coruja", 0.3, 1, 1 } } }
-- Planicies Douradas
E.antilope = { nome = "Antílope-das-Planícies", carne = 3, caca = 6, bioma = "pla", bando = { 3, 5 }, raio = 75, vida = 200, golpes = 5, ve = 60, jeito = "corre", foge = 36, folego = 12, resto = 0.8, acel = 36, giro = 4.6, seg = 150, soFoge = true, presa = true,
	da = { { "pele_antilope", 1, 1, 2 }, { "tendao_antilope", 0.6, 1, 1 }, { "chifre_antilope", 0.28, 1, 1 } } }
E.avestruz = { nome = "Avestruz Selvagem", carne = 3, caca = 6, bioma = "pla", bando = { 2, 3 }, raio = 80, vida = 320, golpes = 7, ve = 52, jeito = "corre", foge = 30, folego = 25, resto = 0.9, longo = 45, acel = 26, giro = 3.6, seg = 140, soFoge = true,
	briga = { quando = "ferido", dano = 17, alc = 4, cad = 1.6, persegue = 24, seg = 6, vel = 20, uma = true },
	da = { { "pena_avestruz", 1, 1, 3 }, { "couro_avestruz", 0.45, 1, 1 } } }
E.tatu = { nome = "Tatu Rochoso", bioma = "pla", bando = { 1, 2 }, raio = 30, vida = 180, golpes = 5, ve = 18, jeito = "enrola", foge = 13, folego = 5, acel = 24, seg = 45, casco = 0.2, soFoge = true, miudo = true,
	da = { { "placa_tatu", 1, 1, 2 }, { "garra_tatu", 0.32, 1, 1 } } }
-- Tundra Congelada
E.lebre = { nome = "Lebre Ártica", carne = 1, especie = "Lebre", bioma = "tun", bando = { 2, 3 }, raio = 45, vida = 60, golpes = 2, ve = 34, jeito = "corre", foge = 25, folego = 8, resto = 0.8, caca = 5, acel = 48, giro = 6.5, seg = 95, zigue = true, soFoge = true, presa = true,
	da = { { "pele_lebre", 1, 1, 1 }, { "tendao_lebre", 0.35, 1, 1 } } }
E.cabra_neves = { nome = "Cabra-das-Neves", carne = 3, bioma = "tun", bando = { 3, 4 }, raio = 55, vida = 300, golpes = 7, ve = 36, jeito = "corre", foge = 22, folego = 9, resto = 0.82, acel = 30, giro = 4.8, seg = 80, sobe = 1.5,
	briga = { quando = "ferido", perto = 9, dano = 12, alc = 3.3, cad = 1.9, persegue = 34, seg = 13, bando = true, vel = 15, investe = { dano = 18, vel = 24, de = 12, ate = 30, espera = 7 } },
	da = { { "la_cabra", 1, 1, 2 }, { "pele_cabra", 0.7, 1, 1 }, { "tendao_cabra", 0.5, 1, 1 }, { "chifre_cabra", 0.26, 1, 1 } } }
E.mariposa = { nome = "Mariposa Glacial", bioma = "tun", bando = { 2, 4 }, raio = 26, vida = 40, golpes = 2, ve = 15, jeito = "voa", foge = 9, voaVel = 6.5, voaFoge = 15, alt = 4.5, altFoge = 15, seg = 40, soVoa = true, frio = true, soFoge = true, miudo = true,
	da = { { "po_geada", 1, 1, 2 }, { "asa_cristalizada", 0.35, 1, 1 } } }
-- Deserto de Cristal
E.raposa = { nome = "Raposa-do-Deserto", bioma = "des", bando = { 1, 2 }, raio = 50, vida = 120, golpes = 3, ve = 40, jeito = "corre", foge = 22.5, folego = 9, resto = 0.8, acel = 44, giro = 6, seg = 90, zigue = true, soFoge = true, miudo = true,
	da = { { "pele_raposa", 1, 1, 2 }, { "tendao_raposa", 0.35, 1, 1 } } }
E.abutre = { nome = "Abutre Desértico", bioma = "des", voo = "abutre_voo", bando = { 1, 3 }, raio = 48, vida = 160, golpes = 4, ve = 30, jeito = "voa", foge = 10, voaVel = 22, alt = 44, seg = 80, miudo = true, voaSempre = 0.8,
	briga = { quando = "fraco", perto = 60, dano = 10, alc = 5.5, cad = 6, persegue = 90, seg = 24, mergulha = true },
	da = { { "pena_abutre", 1, 1, 3 }, { "garra_abutre", 0.3, 1, 1 } } }
E.escaravelho = { nome = "Escaravelho Cristalino", bioma = "des", bando = { 1, 3 }, raio = 22, vida = 160, golpes = 5, ve = 16, jeito = "esconde", foge = 6, seg = 40, brilho = true, soFoge = true, miudo = true,
	da = { { "carapaca_prismatica", 1, 1, 2 }, { "antena_cristalina", 0.3, 1, 1 } } }
-- Costas Selvagens
E.gaivota = { nome = "Gaivota Costeira", bioma = "cos", voo = "gaivota_voo", bando = { 3, 5 }, raio = 40, vida = 45, golpes = 2, ve = 26, jeito = "voa", foge = 6, voaVel = 22, alt = 18, seg = 65, aguaMax = 0.6, soFoge = true, miudo = true, voaSempre = 0.35,
	da = { { "pena_gaivota", 1, 1, 2 }, { "bico_gaivota", 0.3, 1, 1 } } }
E.caranguejo = { nome = "Caranguejo-de-Recife", bioma = "cos", bando = { 1, 3 }, raio = 26, vida = 320, golpes = 8, ve = 22, jeito = "corre", foge = 10, seg = 40, aguaMax = 5, deLado = true, miudo = true,
	briga = { quando = "perto", perto = 12, dano = 10, alc = 3.4, cad = 1.6, persegue = 24, seg = 12, vel = 9.5 },
	da = { { "carapaca_recife", 1, 1, 2 }, { "pinca_recife", 0.35, 1, 1 } } }
E.lagarto = { nome = "Lagarto Costeiro", bioma = "cos", bando = { 1, 3 }, raio = 32, vida = 140, golpes = 4, ve = 28, jeito = "agua", foge = 13, seg = 60, aguaMax = 1.2, soFoge = true, miudo = true,
	da = { { "escama_salina", 1, 1, 2 }, { "membrana_lagarto", 0.35, 1, 1 } } }
-- Terras Corrompidas
E.corvo = { nome = "Corvo Sombrio", bioma = "cor", voo = "corvo_voo", bando = { 2, 4 }, raio = 42, vida = 55, golpes = 2, ve = 24, jeito = "voa", foge = 8, voaVel = 23, alt = 17, seg = 70, observa = true, soFoge = true, miudo = true, voaSempre = 0.3,
	da = { { "pena_corvo", 1, 1, 2 }, { "garra_corvo", 0.3, 1, 1 } } }
E.rato_espinhoso = { nome = "Rato Espinhoso", bioma = "cor", bando = { 2, 3 }, raio = 42, vida = 240, golpes = 6, ve = 32, jeito = "corre", foge = 16, seg = 80, espinho = { dano = 7, raio = 6.5 }, soFoge = true, presa = true,
	da = { { "pele_rato", 1, 1, 2 }, { "espinho_rato", 0.7, 1, 2 }, { "tendao_rato", 0.35, 1, 1 } } }
E.besouro_cinzas = { nome = "Besouro-de-Cinzas", bioma = "cor", bando = { 1, 3 }, raio = 24, vida = 120, golpes = 4, ve = 18, jeito = "esconde", foge = 9, seg = 45, poeira = true, soFoge = true, miudo = true,
	da = { { "carapaca_cinerea", 1, 1, 2 }, { "po_opaco", 0.4, 1, 1 } } }
return E
