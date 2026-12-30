-- Config das armas do jogador (25/12/2026). TODOS os numeros sao PROVISORIOS: dano e vida so se acertam com todos os animais prontos.
-- Decisoes do usuario (25/12): arma e item separado da armadura; guardada na cintura ou nas costas; 3 golpes seguidos andando, o 3o mais forte e empurra;
-- arco segura, mira e solta; tambem em cima do animal. Lote 2 (25/12): pecas separadas, principal + secundaria, vaidade, classe com 10%, mira que ganha precisao. Oficial: espada 0,8-1,2 s por golpe, arco 1,5-2,0 s por tiro, duas maos sem escudo ao mesmo tempo.
local V, CF, A, R = Vector3.new, CFrame.new, CFrame.Angles, math.rad
local C = {}

-- cada especie tem a propria escala de vida: o fator acerta quantos golpes ela leva
C.fatorEspecie = { CrocodiloPrimordial = 0.96, LoboAncestral = 0.25, Javali = 0.75, Cervo = 0.6, Dragao = 1, Wyvern = 0.974 }      -- dragao adulto: 2800 de vida, cerca de 120 golpes de espada
-- 29/12/2026 (tabela aprovada): golpes de espada num adulto = Crocodilo 50, Wyvern 110, Dragao 120; os outros usam `arma` no Config de cada um (DOCS/equilibrio)
C.fatorLoboSolto = 0.0588     -- lobo selvagem fora da toca tem 40 de vida (decisao de 23/12, luta entre lobos): a arma pesa menos e ele leva os mesmos 36 golpes dos da toca
function C.fatorDe(m) local e = m:GetAttribute("Especie") or m:GetAttribute("Criatura") or ""; local f = C.fatorEspecie[e]; if e == "LoboAncestral" and (m:GetAttribute("VidaMax") or 400) <= 40 then f = C.fatorLoboSolto end; return f or (m:GetAttribute("VidaMax") or 300) / 187 end   -- outras: uns 8 golpes
C.fatorPvP = 0.33             -- oficial; so com workspace.PvPAtivo
C.alcanceMontado = 5          -- studs a mais em cima do animal (o corpo dele fica entre voce e o alvo)
C.maxAlvos = 3                -- quantos um golpe largo acerta
C.folgaCadencia = 0.82        -- tolerancia da rede no intervalo entre golpes
C.combo = 1.1                 -- tempo sem golpear ate voltar ao primeiro

-- dano por golpe {1o, 2o, 3o}; dur = tempo ate poder dar o proximo; toque = instante em que acerta; alc = alcance em studs; arco = meia abertura (graus)
C.tipos = {
	espada = { nome = "Espada", maos = 1, escudo = true, dano = { 20, 20, 30 }, dur = { 0.82, 0.82, 1.05 }, toque = { 0.27, 0.26, 0.40 }, alc = 8.5, arco = { 65, 65, 45 }, empurra = 24, guarda = "cintura" },
	machado = { nome = "Machado", maos = 2, dano = { 30, 30, 46 }, dur = { 1.12, 1.12, 1.4 }, toque = { 0.44, 0.42, 0.58 }, alc = 8.5, arco = { 70, 80, 50 }, empurra = 34, guarda = "costas" },
	lanca = { nome = "Lança", maos = 2, dano = { 23, 23, 36 }, dur = { 0.92, 0.98, 1.15 }, toque = { 0.28, 0.32, 0.40 }, alc = 12, arco = { 24, 60, 24 }, empurra = 26, guarda = "costas" },
	adagas = { nome = "Adagas", maos = 2, par = true, dano = { 12, 12, 21 }, dur = { 0.5, 0.5, 0.78 }, toque = { 0.17, 0.17, 0.27 }, alc = 6.5, arco = { 60, 60, 60 }, empurra = 14, guarda = "cintura" },
	escudo = { nome = "Escudo", maos = 1, semGolpe = true, guarda = "costas" },
	arco = { nome = "Arco", maos = 2, longe = true, dano = { 14, 40 }, puxar = 0.95, minimo = 0.22, dur = 1.5, vel = { 85, 230 }, mira = 2.2, espalha = { 6.5, 0.2 }, queda = 26, alc = 220, empurra = 12, guarda = "costas" },
}

-- guarda (pedido do usuario, 25/12): segurar para bloquear, so de frente e andando devagar; levantar na hora exata = bloqueio perfeito (sem dano, inimigo aberto).
-- passa = parte do dano que ainda entra; gasta = quanto cada ponto de dano tira da barra. O escudo segura mais (oficial). PROVISORIO
C.guarda = { cheia = 100, perfeita = 0.22, repete = 0.5, espera = 1.1, volta = 26, voltaErguida = 7, aberto = 1.0, frente = 80, anda = 0.5, base = 8, ganha = 20, minimo = 0.24, alcAnimal = 12 }
C.guardaDe = { espada = { passa = 0.25, gasta = 1.5 }, machado = { passa = 0.25, gasta = 1.35 }, lanca = { passa = 0.30, gasta = 1.6 }, adagas = { passa = 0.40, gasta = 1.9 }, arco = { passa = 0.60, gasta = 2.4 }, escudo = { passa = 0, gasta = 0.8 } }

-- corpo a corpo: a menos disto (studs, centro a centro) uma pessoa empurra a outra em vez de entrar nela
C.corpo = 3

-- ------------------------------------------------------------------ queda e dash (lote 4, 25/12). Regra do usuario; numeros PROVISORIOS
-- queda: investida de animal derruba. sem = segundos sem armadura; cada uma das 5 pecas tira "peca" (as cinco: 3 s); imune = segundos sem cair de novo depois de levantar
C.queda = { sem = 5, peca = 0.4, com = 3, imune = 4, tras = 40, cima = 26, alcance = 6 }
-- dash: gasta stamina e desvia por um instante (livre). Agilidade: a cada 10 pontos a recarga cai 6% (aprovado 24/12) e a distancia cresce 4%. Conjunto pesado recarrega 10% mais devagar (aprovado 24/12)
C.dash = { cheia = 100, custo = 30, volta = 20, espera = 0.8, recarga = 1.1, alcance = 13, dura = 0.30, livre = 0.30, agilRecarga = 0.06, agilAlcance = 0.04, pesado = 1.10, maxAgil = 80 }
function C.dashDe(agil, pesado) local D = C.dash; local k = math.clamp(tonumber(agil) or 0, 0, D.maxAgil) / 10; return D.recarga * (1 - D.agilRecarga * k) * (pesado and D.pesado or 1), D.alcance * (1 + D.agilAlcance * k) end
function C.stamina(v, desde) return math.min(C.dash.cheia, v + math.max(0, desde - C.dash.espera) * C.dash.volta) end      -- v = quanto sobrou no ultimo gasto; desde = segundos desde ele

-- elemento de cada conjunto (aprovado 24/12); nil = arma fisica
C.elementos = {
	bosque = { "Natureza", Color3.fromRGB(132, 214, 104) }, ventos = { "Ar", Color3.fromRGB(206, 232, 255) }, geada = { "Gelo", Color3.fromRGB(140, 214, 255) },
	mares = { "Água", Color3.fromRGB(84, 196, 220) }, cristal = { "Luz", Color3.fromRGB(214, 170, 255) }, sombra = { "Sombra", Color3.fromRGB(162, 92, 236) },
}
C.conjuntos = {
	{ "soldado", "Soldado", "Comum" }, { "cacador", "Caçador", "Comum" }, { "batedor", "Batedor", "Comum" },
	{ "bosque", "Guarda do Bosque", "Incomum" }, { "vigia", "Vigia das Planícies", "Incomum" }, { "duelista", "Duelista dos Campos", "Incomum" },
	{ "escarpas", "Cavaleiro das Escarpas", "Raro" }, { "ventos", "Patrulheiro dos Ventos", "Raro" }, { "nevoa", "Passo da Névoa", "Raro" },
	{ "geada", "Sentinela da Geada", "Épico" }, { "mares", "Sentinela das Marés", "Épico" }, { "cristal", "Andarilho do Cristal", "Épico" },
	{ "bastiao", "Bastião", "Lendário" }, { "olho", "Olho dos Oito Horizontes", "Lendário" }, { "sombra", "Sombra dos Oito Caminhos", "Lendário" },
}
C.cores = { Comum = Color3.fromRGB(176, 166, 150), Incomum = Color3.fromRGB(126, 186, 108), Raro = Color3.fromRGB(98, 158, 220), ["Épico"] = Color3.fromRGB(176, 116, 224), ["Lendário"] = Color3.fromRGB(232, 178, 84) }
local CLASSE = { soldado = "g", bosque = "g", escarpas = "g", geada = "g", bastiao = "g", cacador = "a", vigia = "a", ventos = "a", mares = "a", olho = "a", batedor = "f", duelista = "f", nevoa = "f", cristal = "f", sombra = "f" }
C.classe = CLASSE
local DO = { soldado = "do Soldado", cacador = "do Caçador", batedor = "do Batedor", bosque = "do Bosque", vigia = "do Vigia", duelista = "do Duelista", escarpas = "das Escarpas", ventos = "dos Ventos", nevoa = "da Névoa", geada = "da Geada", mares = "das Marés", cristal = "do Cristal", bastiao = "do Bastião", olho = "dos Oito Horizontes", sombra = "dos Oito Caminhos" }
-- itens de arma: id = conjunto_tipo. pecas = { nome do modelo em ConjuntosJogador.armas_<conj>, papel }
C.armas, C.ordemArmas, C.nomeArmadura, C.raridade = {}, {}, {}, {}
for _, c in ipairs(C.conjuntos) do
	local id, k = c[1], CLASSE[c[1]]; C.nomeArmadura[id] = c[2]; C.raridade[id] = c[3]
	local function por(tipo, nome) local a = id .. "_" .. tipo; C.armas[a] = { id = a, tipo = tipo, conj = id, nome = nome .. " " .. DO[id], raridade = c[3], elemento = C.elementos[id] and C.elementos[id][1], cor = C.elementos[id] and C.elementos[id][2] }; table.insert(C.ordemArmas, a) end
	if k == "g" then por("espada", "Espada"); por("machado", "Machado"); por("escudo", "Escudo")
	elseif k == "a" then por("arco", "Arco"); por("lanca", "Lança")
	else por("adagas", "Adagas") end
end

-- onde a arma fica guardada: quadro da arma (origem = punho, Y = ponta, -X = fio) no membro. S = superficie da roupa: lado (cintura) e costas, em studs
local function quadro(p, y, z) y = y.Unit; z = (z - y * z:Dot(y)).Unit; return CFrame.fromMatrix(p, y:Cross(z), y, z) end
function C.guardada(k, S)
	local l, c = S.lado, S.costas
	if k == "espada" then return "LowerTorso", quadro(V(-(l + 0.12), 0.30, -0.42), V(-0.10, -0.52, 0.85), V(1, 0, 0))
	elseif k == "adaga_d" then return "LowerTorso", quadro(V(l + 0.12, 0.34, -0.30), V(0.10, -0.76, 0.64), V(-1, 0, 0))
	elseif k == "adaga_e" then return "LowerTorso", quadro(V(-(l + 0.12), 0.34, -0.30), V(-0.10, -0.76, 0.64), V(1, 0, 0))
	elseif k == "machado" then return "UpperTorso", quadro(V(-0.42, -0.72, c + 0.20), V(0.42, 0.90, 0), V(0, 0, 1))
	elseif k == "lanca" then return "UpperTorso", quadro(V(-0.10, -0.20, c + 0.16), V(0.34, 0.94, 0), V(0, 0, 1))
	elseif k == "arco" then return "UpperTorso", quadro(V(0.42, 0.05, c + 0.20), V(-0.36, 0.93, 0), V(0, 0, 1))
	else return "UpperTorso", CF(0, -0.10, c + 0.10) * A(0, math.pi, 0) end                      -- escudo: a frente para fora
end
-- ponto da haste em que a mao direita pega (studs ao longo do eixo, a partir do punho do modelo)
C.pega = { lanca = -0.75, machado = 0.25 }
C.escudoNoBraco = A(0, R(90), 0) * CF(0, 0, -0.50)

-- pontas da corda no modelo de cada arco (topo, base, x da corda parada); medidas no Blender
C.cordas = {
	cacador = { V(-1.352, 2.041, 0), V(-1.352, -2.041, 0), -1.352 },
	vigia = { V(-1.179, 1.689, 0), V(-1.179, -1.689, 0), -1.179 },
	ventos = { V(-1.658, 1.863, 0), V(-1.658, -1.874, 0), -1.658 },
	mares = { V(-1.453, 1.9, 0), V(-1.453, -1.774, 0), -1.453 },
	olho = { V(-1.661, 2.011, 0), V(-1.661, -2.005, 0), -1.661 },
}
-- bolsa de flechas (25/12/2026, regra do usuario): feita antes no ferreiro, vestida nas costas; as flechas aparecem na quantidade, ate 12.
-- sai = quanto cada flecha aparece para fora da boca (studs). Os 12 lugares de cada bolsa ficam em Aljavas.
C.bolsa = { visiveis = 12, sai = 0.60 }
-- icones: { imagem, x, y, tamanho } nas folhas armas.png e armaduras.png (BLENDER/Equipamentos/Conjuntos_Base/export/folhas_icones)
C.icones = { bolsa = { "rbxassetid://119795209385729", 0, 0, 256 }, flechas = { "rbxassetid://119795209385729", 256, 0, 256 } }
do
	local ARM, SET = "rbxassetid://118186468133300", "rbxassetid://107224849824005"
	local ord = {}; for _, k in ipairs({ { "g", { "espada", "machado", "escudo" } }, { "a", { "arco", "lanca" } }, { "f", { "adagas" } } }) do for _, c in ipairs(C.conjuntos) do if CLASSE[c[1]] == k[1] then for _, t in ipairs(k[2]) do table.insert(ord, c[1] .. "_" .. t) end end end end
	for i, id in ipairs(ord) do C.icones[id] = { ARM, ((i - 1) % 6) * 170, ((i - 1) // 6) * 170, 170 } end
	local n = 0; for _, k in ipairs({ "g", "a", "f" }) do for _, c in ipairs(C.conjuntos) do if CLASSE[c[1]] == k then C.icones[c[1]] = { SET, (n % 4) * 256, (n // 4) * 256, 256 }; n += 1 end end end
end

-- ------------------------------------------------------------------ arco: quanto mais tempo mira, mais reta e mais rapida (pedido do usuario, 25/12)
-- t = segundos com a corda puxada -> forca do puxar (0..1, dano), firmeza (0..1), velocidade (studs/s), abertura do erro (graus)
function C.miraArco(t)
	local T = C.tipos.arco; local f = math.clamp(t / T.puxar, 0, 1); local m = math.clamp((t - T.minimo) / (T.mira - T.minimo), 0, 1); local k = 1 - (1 - m) ^ 1.7
	return f, m, T.vel[1] + (T.vel[2] - T.vel[1]) * k, T.espalha[1] + (T.espalha[2] - T.espalha[1]) * k
end
-- desvia a direcao dentro do cone do erro; a e b vem do servidor (0..1)
function C.desvio(dir, graus, a, b)
	local cf = CFrame.lookAt(Vector3.zero, dir); local r = math.rad(graus) * math.sqrt(b); return (cf * A(0, 0, a * 2 * math.pi) * A(r, 0, 0)).LookVector
end

-- ------------------------------------------------------------------ principal e secundaria (decisao do usuario, 25/12)
-- duas armas no maximo. Espada + escudo ficam juntos nas maos; qualquer outra dupla alterna. A principal nunca e o escudo.
function C.podePor(lugar, id, outra) local a = C.armas[id or ""]; return a ~= nil and id ~= outra and not (lugar == 1 and a.tipo == "escudo") end
function C.juntos(p, s) local a, b = C.armas[p or ""], C.armas[s or ""]; return a ~= nil and b ~= nil and C.tipos[a.tipo].escudo == true and b.tipo == "escudo" end
-- na mao, escudo junto, guardada
function C.maos(p, s, q)
	if C.juntos(p, s) then return p, s, nil end
	if not C.armas[p or ""] then return s, nil, nil elseif not C.armas[s or ""] then return p, nil, nil end
	if q == 2 then return s, nil, p end; return p, nil, s
end

-- ------------------------------------------------------------------ pecas de armadura separadas: id = conjunto_espaco
C.espacos = { { "capacete", "Capacete", "Capacetes" }, { "peitoral", "Peitoral", "Peitorais" }, { "luvas", "Luvas", "Luvas" }, { "calcas", "Calças", "Calças" }, { "botas", "Botas", "Botas" } }
local DO_MEMBRO = { Head = "capacete", UpperTorso = "peitoral", UpperArm = "peitoral", LowerArm = "luvas", Hand = "luvas", LowerTorso = "calcas", UpperLeg = "calcas", LowerLeg = "botas", Foot = "botas" }
function C.espacoDe(peca, membro) if peca:sub(1, 6) == "poncho" then return "peitoral" end; return DO_MEMBRO[(membro:gsub("^Left", ""):gsub("^Right", ""))] end
C.pecas, C.ordemPecas = {}, {}
do
	local F = { "rbxassetid://84489059576793", "rbxassetid://80413643911251" }; local n = 0
	for _, c in ipairs(C.conjuntos) do for _, e in ipairs(C.espacos) do
		local id = c[1] .. "_" .. e[1]; C.pecas[id] = { id = id, espaco = e[1], conj = c[1], nome = e[2] .. " " .. DO[c[1]], raridade = c[3] }; table.insert(C.ordemPecas, id)
		local k = n % 64; C.icones[id] = { F[n // 64 + 1], (k % 8) * 128, (k // 8) * 128, 128 }; n += 1
	end end
end

-- ------------------------------------------------------------------ classe do jogador (decisao do usuario): define o jeito de andar e da um bonus com as armas dela. Nenhuma arma e proibida.
C.classes = {
	{ id = "g", nome = "Guerreiro", armas = { espada = true, machado = true, escudo = true }, leva = "Espada, machado e escudo", jeito = "Anda pesado e firme" },
	{ id = "a", nome = "Arqueiro", armas = { arco = true, lanca = true }, leva = "Arco e lança", jeito = "Anda leve e atento" },
	{ id = "f", nome = "Combatente Ágil", armas = { adagas = true, lanca = true }, leva = "Adagas e lança", jeito = "Anda baixo e rápido no passo" },
}
C.classeDe = {}; for _, c in ipairs(C.classes) do C.classeDe[c.id] = c end
C.bonusClasse = 0.10          -- PROVISORIO: dano a mais com arma da classe (com o escudo: a guarda gasta menos)
C.trocaClasse = 2000          -- PROVISORIO: moedas da 1a troca; da 2a em diante e com Robux (produto ainda nao criado)
function C.bonusDe(classe, tipo) local c = C.classeDe[classe or ""]; return c ~= nil and c.armas[tipo] and 1 + C.bonusClasse or 1 end

-- ------------------------------------------------------------------ ferreiro: receitas das pecas e armas Comuns (RPG_01 25.24, materiais trocados pelos que existem no mapa). PROVISORIO
C.materiais = { ferro_montanhes = "Ferro Montanhês", madeira_ancestral = "Madeira Ancestral", couro_planicies = "Couro das Planícies", fibra_mangue = "Fibra de Mangue" }
C.receitas, C.ordemReceitas = {}, {}
do
	local FE, MD, CO, FI = "ferro_montanhes", "madeira_ancestral", "couro_planicies", "fibra_mangue"; local PRECO = { capacete = 240, peitoral = 560, luvas = 160, calcas = 400, botas = 240 }
	local function r(id, preco, ...) local L = {}; for _, x in ipairs({ ... }) do if x[2] > 0 then table.insert(L, x) end end; C.receitas[id] = { preco = preco, custo = L }; table.insert(C.ordemReceitas, id) end
	for _, c in ipairs({ { "soldado", { FE, MD, CO }, { capacete = { 4, 1, 1 }, peitoral = { 10, 3, 2 }, luvas = { 3, 1, 1 }, calcas = { 7, 3, 2 }, botas = { 3, 2, 1 } } }, { "cacador", { CO, FI }, { capacete = { 5, 1 }, peitoral = { 11, 3 }, luvas = { 3, 1 }, calcas = { 8, 2 }, botas = { 4, 1 } } }, { "batedor", { CO, FI }, { capacete = { 2, 4 }, peitoral = { 5, 9 }, luvas = { 1, 3 }, calcas = { 4, 7 }, botas = { 2, 3 } } } }) do
		for _, e in ipairs(C.espacos) do local q = {}; for i, m in ipairs(c[2]) do q[i] = { m, c[3][e[1]][i] } end; r(c[1] .. "_" .. e[1], PRECO[e[1]], table.unpack(q)) end
	end
	r("soldado_espada", 300, { FE, 8 }, { MD, 2 }, { CO, 2 }); r("soldado_machado", 350, { FE, 8 }, { MD, 3 }, { CO, 2 }); r("soldado_escudo", 300, { MD, 7 }, { FE, 5 })
	r("cacador_arco", 250, { MD, 8 }, { CO, 2 }, { FI, 2 }); r("cacador_lanca", 275, { MD, 7 }, { FE, 4 }); r("batedor_adagas", 300, { FE, 6 }, { CO, 6 })
end
function C.nomeDe(id) local x = C.pecas[id] or C.armas[id]; return x and x.nome or id end
return C
