-- IACrocodilo (ModuleScript em ServerStorage.Crocodilo_Piloto) - 10/12 lote "Mordida justa e crocodilo vivo".
-- IA do crocodilo SEM cavaleiro, so no servidor e so contra BONECOS (trava SoBonecos do ConfigPoderes). Decisoes do usuario
-- (10/12): em terra avisa e so ataca quem insistir; na agua embosca sem avisar; perseguicao curta perto da agua; com pouca
-- vida foge para a agua; com dono so se defende. 17/11: depois de vencer, inimigo perto = leva o corpo; senao come.
-- Percebe so quem SE MOVE (como o Sentido de Vibracao): boneco parado nao e cacado.
-- Modo: atributo workspace.Teste_Crocodilo.IA = "selvagem" (padrao) | "dono" | "desligada". Montar, painel ou remover
-- interrompe na hora; volta `retoma` s depois. RETORNO: IA="desligada" (ou apagar este modulo). Numeros [PROVISORIO].
local RS = game:GetService("RunService")
return function(M, I)
	local CFG, T, C_, E, est = I.CFG, I.T, I.C_, I.E, I.est
	local MC = CFG.Montaria
	local K = {
		centro = Vector3.new(-300, 0, -300), raio = 46,        -- territorio (lago + margem)
		agua = Vector3.new(-300, 0, -306),                     -- meio do lago (refugio)
		vel_andar = 2.4, vel_nado = 6.8, vel_corrida = 8.75, vel_ataque_agua = 10.5,   -- 15/12 usuario: +50% na agua (era 4,5 / 7) [PROVISORIO]
		giro_terra = 40, giro_agua = 45, giro_acel = 110,
		pausa_min = 11, pausa_max = 18, retoma = 10,
		ve_terra = 40, ve_agua = 60, move_min = 1.5, memoria = 4,   -- 15/12 usuario: rastreia de mais longe (era 24 / 34) [PROVISORIO]
		insiste = 6, avanco = 3, recuo = 4, aviso_s = 2.6,
		persegue_s = 4.5, persegue_dist = 24, calma = 6, vida_baixa = 0.25,   -- 15/12 usuario: desiste menos (calma era 15); foge ferido abaixo de 25% (era 0,30) [PROVISORIO]
		inimigo_perto = 25, golpes_max = 8,                     -- 15/12 usuario: morde mais (era 3, depois 5) [PROVISORIO]
		respira = {0.15, 0.25},                                 -- 15/12 usuario: mordidas mais seguidas; pausa = [1] + aleatorio*[2] s (era 0,8 + 0,6) [PROVISORIO]
		ve_parado = true,                                       -- 15/12 usuario: ve quem esta PARADO na agua. RETORNO: false
		so_fuga = true,                                         -- 15/12 usuario: so desiste da perseguicao se o alvo FUGIR. RETORNO: false
	}
	-- 20/12 lote "Idades no jogo": S_ = tamanho (Adulto 1); velocidades da idade; as patas menores dao mais passos (ver anim)
	-- 21/12 lote "Crocodilo mais perigoso" (usuario: "o crocodilo selvagem deve usar os poderes"; "Todos, mais vezes"): os 4 poderes
	-- aparecem mais na briga (selvagem e defesa do dono). Submersao a partir de sub_dist (era 10) e, de perto, as vezes (mergulha
	-- e volta no bote); Cauda de Mare de perto em parte dos golpes, em terra e na agua (antes so com o alvo atras, em terra; a onda
	-- alcanca 20); Emboscada tambem na agua rasa, onde nao da para submergir. Intervalo minimo por poder (cd, s); chance por golpe.
	-- Agarrao continua sendo a mordida (prende o que cabe). Numeros [PROVISORIO]. RETORNO: POD.ligado = false.
	local POD = {ligado = true, sub_dist = 7, sub_cd = 5, sub_perto = 0.3, sub_perto_cd = 8, cauda_dist = 10, cauda_cd = 5, cauda_chance = 0.4, emb_agua = {7, 15}, emb_cd = 6,
		sub_falhou_dist = 15, sub_falhou_cd = 8}   -- 22/12: Submersao de longe que nao chegou ao alvo espera 8 s (repetia a cada ~3 s no rpg_roblox)
	local podT = {}
	local function podPronto(n, cd) return POD.ligado and os.clock() - (podT[n] or -99) >= cd end
	local function podUsou(n) podT[n] = os.clock() end
	-- 21/12 mesmo lote (usuario: ovo "muito mais dificil"; "Guarda e ninho perigoso"): quem pega o ovo e perseguido por todos os
	-- crocodilos perto do ninho, sem limite de golpes, tempo ou "vez", ate se afastar do ninho (raio) ou acabar o tempo. Ver M.IA.alarme.
	local ALARME = {raio = 260, seg = 90, terra = 24, agua = 22, ninho = 34}       -- ninho: a guarda ataca quem chega a isto do ninho, mesmo parado. 26/12 "Ninhos dificeis": persegue mais longe e em disparada (era 130 studs, 8,75 e 10,5) [PROVISORIO]
	local ID = CFG.Idade; local S_ = ID and ID.S or 1
	if ID then for _, k in ipairs({"vel_andar", "vel_nado", "vel_corrida", "vel_ataque_agua"}) do K[k] *= ID.vel end end
	-- 20/12 usuario: "ele deve andar mais, devagar porem ir andando pelo rio". Passeio na agua do SELVAGEM: lento, trecho atras de trecho,
	-- quase sempre para a frente; para pouco e so descansa a cada `trechos`. Ataque/fuga/defesa usam as velocidades de sempre.
	-- A guarda do ninho fica como estava. Numeros [PROVISORIO]. RETORNO: PASSEIO.ligado = false.
	local PASSEIO = {ligado = true, vel = 4, pausa = {1.5, 4}, trechos = {4, 6}, descanso = {8, 14}, toca_s = {14, 24}, travessia_s = {12, 20}, frente = 65, tempo = 70, margem = 0.12}
	local pas = {n = math.random(PASSEIO.trechos[1], PASSEIO.trechos[2])}
	local function passeia() return PASSEIO.ligado and not K.guarda end
	local function sorteia(t) return t[1] + math.random() * (t[2] - t[1]) end
	local ia = {tok = 0, ate = os.clock() + 12, estado = "inicio", pausaAte = 0, calma = setmetatable({}, {__mode = "k"}), tentou = setmetatable({}, {__mode = "k"}), recolhido = false, n = 0}
	if ID and not ID.montar then ia.ate = os.clock() + 1.5; K.retoma = 2 end   -- 20/12 Idades: ninguem monta, entao nao espera para seguir o dono
	local liv = {v = 0, w = 0, pitch = 0, roll = 0}
	-- 14/12 usuario: "quero que os crocodilos fiquem alternando entre ficar no fundo e boiando, predominando ficar no fundo da
	-- agua, para ser discreto". Decisoes (14/12): ~75% no fundo (fundo 25-45 s, boia 8-15 s) [PROVISORIO]; patrulha na agua por
	-- baixo se estava no fundo; com ameaca sobe e embosca (regras de hoje); SO o selvagem. Atributo NoFundo no modelo.
	-- RETORNO: FUNDO.ligado = false (ou studio/versao_antes_fundo_1412).
	local FUNDO = {ligado = true, fundo_min = 25, fundo_max = 45, boia_min = 8, boia_max = 15, descida = 1.6, subida = 0.8,
		max = 10}                                               -- 20/12 lote Completo: rio fundo do mapa (ate 40 studs) = fica no maximo isto abaixo da superficie
	local fnd = {em = false, ate = 0, boiaAte = os.clock() + math.random(3, 8)}
	local function yFundo(p)                                     -- pivo deitado no fundo; nil se a agua nao cobre o corpo todo
		local s, f = I.medirAgua(p); if not s or s - f < I.profMinSub() then return nil, s end
		local y = f + C_.pivo + CFG.Submersao.folga_fundo
		if y > I.ySubmerso(s) then return nil, s end
		return math.max(y, s - FUNDO.max), s
	end
	local function poseFundo()                                   -- 20/12: apoiado no fundo = deitado; suspenso na agua funda = pose de nado
		local p = I.modelo():GetPivot().Position; local _, f = I.medirAgua(p)
		return p.Y - f > C_.pivo + 3 and "Espreita" or "Repouso"
	end
	local function limparFundo()
		fnd.em = false
		local m = I.modelo(); if m then m:SetAttribute("NoFundo", nil); if not est.poder then m:SetAttribute("Submerso", false) end end
	end
	local vistos = setmetatable({}, {__mode = "k"})
	M.IA = {K = K, ia = ia, POD = POD}                         -- 21/12: POD exposto para o teste antes/depois
	local XZ = Vector3.new(1, 0, 1)
	-- ------------------------------------------------------------ 10/12 QUEM ATACA QUEM (regra 19 do usuario; lote "Quem ataca quem")
	-- Selvagem: nao ataca crocodilo selvagem; ataca as outras especies, ate animal de jogador. Com dono: nao comeca briga; defende o
	-- dono (M.IA.donoAtacado) sem desistir por tempo nem distancia, ate vencer, morrer ou o dono mandar DESCANSAR (M.IA.descansar).
	-- Atributos comuns aos animais: Especie, DonoUserId (0/nil = selvagem). Bonecos no papel de jogador: JogadorTeste = id.
	-- Outras criaturas avisam: ServerStorage.Crocodilo_DonoAtacado:Fire(jogador, modeloQueBateu). Modo sem IA definida (ou "auto") =
	-- pelo DonoUserId. RETORNO: studio/versao_antes_briga_1012.
	local ESPECIE = "CrocodiloPrimordial"
	local D = {pausa = 3, dist = 21, vel = 8.75}                 -- [PROVISORIO] pausa da defesa apos o comando; distancia do dono ao voltar
	local def = {inimigos = {}, pausaAte = 0}
	M.IA.def = def
	local function donoId() return I.modelo():GetAttribute("DonoUserId") or 0 end
	local function modo()
		local q = I.raiz:GetAttribute("IA")
		if q == "selvagem" or q == "dono" or q == "desligada" then return q end
		return donoId() ~= 0 and "dono" or "selvagem"
	end
	local function donoDe(a) return a:GetAttribute("DonoUserId") or 0 end
	local function jogadorDe(a) local p = game:GetService("Players"):GetPlayerFromCharacter(a); return p and p.UserId or a:GetAttribute("JogadorTeste") or 0 end
	local function mesmaEspecie(a) return a:GetAttribute("Especie") == ESPECIE end
	local function doMeuDono(a) local id = donoId(); return modo() == "dono" and id ~= 0 and (donoDe(a) == id or jogadorDe(a) == id) end
	local function revida(a)                                     -- bateu nele: revida? (selvagens da mesma especie nao brigam)
		if modo() == "selvagem" then return not (mesmaEspecie(a) and donoDe(a) == 0) end
		return not doMeuDono(a)
	end
	est.iaFiltro = function(a)                                   -- golpe comecado pela IA so fere quem pode ser atacado (tambem os de area)
		if not ia.meuPoder then return true end
		if modo() == "dono" then return not doMeuDono(a) and (def.inimigos[a] or a == est.agressor or (ia.ladrao and (ia.ladrao[a] or 0) > os.clock())) and true or false end   -- 11/12: + quem rouba a comida (lote aprovado)
		return not mesmaEspecie(a) or (a == est.agressor and revida(a))
	end
	local function estado(s) if ia.estado ~= s then ia.estado = s; I.modelo():SetAttribute("IAEstado", s); I.log("IA: %s", s) end end
	local function vidaFrac() return (I.modelo():GetAttribute("VidaTeste") or CFG.Escamas.vida) / CFG.Escamas.vida end
	local function pode()
		local m = I.modelo()
		if not m or not m:IsDescendantOf(workspace) or modo() == "desligada" or m:GetAttribute("Incapacitado") then return false end   -- 11/12 lote Morte
		if est.montadoFase then ia.ate = os.clock() + K.retoma; return false end
		if est.poder and not ia.meuPoder then ia.ate = os.clock() + K.retoma; return false end
		return os.clock() >= ia.ate
	end
	local function vivo(tok) return ia.tok == tok and I.modelo() == ia.m and pode() end
	function M.IA.suspender(s, motivo)                           -- painel/teste: para na hora
		ia.tok += 1; ia.ate = os.clock() + (s or K.retoma); est.virar = (est.virar or 0) + 1
		if ia.meuPoder and est.poder then M.cancelar(motivo or "painel") end
		ia.meuPoder = false
	end
	function M.IA.retomar() ia.ate = 0; ia.pausaAte = 0 end
	M.IA.modo = modo                                            -- 11/12 lote Morte: selvagem ou do jogador
	-- chamada por montar(): o poder comecado pela IA cede ao cavaleiro
	function M.IA.ceder() if ia.meuPoder and est.poder then M.cancelar("cavaleiro_montou"); ia.meuPoder = false end end

	-- ------------------------------------------------------------ andar/nadar (mesmo apoio no terreno da montaria)
	local function dif(a, b) local d = (b - a) % (2 * math.pi); if d > math.pi then d -= 2 * math.pi end; return d end
	local function anim(nome, vel)
		vel = vel or 1
		if liv.nome ~= nome then
			liv.nome = nome; liv.va = vel
			liv.f = liv.loco and T.tocarLoco("Crocodilo_" .. nome, 0.3, vel) or T.tocar("Crocodilo_" .. nome, 0.3, vel, 0.3)
		elseif liv.f and math.abs(vel - liv.va) > 0.08 then liv.va = vel; liv.f:AdjustSpeed(vel) end
	end
	local function novoMover()
		local px, _, pz = I.modelo():GetPivot():ToOrientation()
		liv.v = 0; liv.w = 0; liv.pitch = px; liv.roll = pz; liv.nome = nil; liv.naAgua = nil; liv.transAte = 0; liv.curva = nil
	end
	-- 14/12 usuario: "um crocodilo nao deve subir em cima do outro". Andando/nadando pela IA, os corpos nao se sobrepoem: cada
	-- corpo = 2 circulos (peito e quadril, raio 3,5); encostou = desliza para longe do vizinho. [PROVISORIO] RETORNO: SEP.r = 0.
	local SEP = {r = 3.5, pontos = {-2, 8}, vel = 8}              -- 20/12 Idades: medidas do Adulto; cada corpo usa o proprio tamanho (atributo Escala)
	-- 21/12 lote "Colisao e chacoalhao": o corpo inteiro conta (antes so peito e quadril, e as caudas se cruzavam). Circulos ao longo
	-- do corpo do Adulto {deslocamento para a frente, raio}, medidos na malha (com as patas); multiplicados pela Escala.
	SEP.corpo = {{14, 0.8}, {11, 2.2}, {8, 3.6}, {4.5, 3.5}, {1, 3.8}, {-3, 2.6}, {-7, 1.4}, {-11, 0.9}, {-14, 0.5}}
	local CSv = game:GetService("CollectionService")
	local function vizinhos()
		local l, eu = {}, I.modelo()
		for _, x in ipairs(CSv:GetTagged(ESPECIE)) do if x ~= eu and x:IsDescendantOf(workspace) then table.insert(l, x) end end
		local t = workspace:FindFirstChild("Teste_Crocodilo"); local tm = t and t:FindFirstChild("Crocodilo_Primordial")
		if tm and tm ~= eu then table.insert(l, tm) end
		return l
	end
	-- 21/12 lote "Colisao e chacoalhao" (usuario: "nenhum animal entra dentro do outro, ou de qualquer objeto ou obstaculo; tudo
	-- tem seu espaco"): alem dos outros crocodilos, o corpo desvia de outros animais (Model com Criatura/GuardiaoNinho), de jogadores
	-- e nao avanca contra obstaculo solido (arvore, pedra, objeto) na altura do corpo. Quem esta preso na boca ou e carregado
	-- nao conta. [PROVISORIO] RETORNO: COL.ligado = false.
	local COL = {ligado = true, jog_r = 1.6, folga = 0.4, obst_alt = 2.2, obst_r = 2.2, obst_frente = 1.0}
	local extCache = setmetatable({}, {__mode = "k"})
	local PlayersC = game:GetService("Players")
	local function medidas(o)
		local sc = o:GetScale(); local c = extCache[o]
		if not c or c.sc ~= sc then local ok, v = pcall(o.GetExtentsSize, o); c = {sc = sc, e = ok and v or Vector3.new(3, 3, 6)}; extCache[o] = c end
		return c.e
	end
	local function ignorado(o)
		if o:GetAttribute("CarregadoPor") or o:GetAttribute("Agarrado") or o:GetAttribute("Incapacitado") then return true end
		local h = o:FindFirstChild("HumanoidRootPart"); return h ~= nil and (h:GetAttribute("PresoPorCroc") or 0) > 0
	end
	local function outrosCorpos(perto)                            -- {pontos = {Vector3...}, r = raio} de animais e jogadores perto
		local l, eu = {}, I.modelo()
		if not COL.ligado then return l end
		for _, p in ipairs(PlayersC:GetPlayers()) do
			local ch = p.Character; local h = ch and ch:FindFirstChild("HumanoidRootPart")
			if h and not ignorado(ch) and ((h.Position - perto) * XZ).Magnitude < 30 and not (eu:GetAttribute("Montado") and ch:FindFirstChildOfClass("Humanoid") and ch:FindFirstChildOfClass("Humanoid").SeatPart) then
				table.insert(l, {pontos = {h.Position}, r = COL.jog_r, jog = true})
			end
		end
		for _, pasta in ipairs(workspace:GetChildren()) do
			if pasta:IsA("Folder") and string.sub(pasta.Name, 1, 6) == "Fauna_" and pasta.Name ~= "Fauna_CrocodiloPrimordial" then
				for _, o in ipairs(pasta:GetChildren()) do
					if o:IsA("Model") and (o:GetAttribute("Criatura") == true or o:GetAttribute("GuardiaoNinho") == true) and not ignorado(o) then
						local cf = o:GetPivot()
						if ((cf.Position - perto) * XZ).Magnitude < 40 then
							local e = medidas(o); local L, W = math.max(e.X, e.Z), math.min(e.X, e.Z)
							local meio = math.max(0, L / 2 - W / 2) * 0.8; local lk = (cf.LookVector * XZ); lk = lk.Magnitude > 0.01 and lk.Unit or Vector3.zAxis
							table.insert(l, {pontos = {cf.Position + lk * meio, cf.Position - lk * meio}, r = W / 2, jog = o:GetAttribute("CavaleiroUserId") ~= nil})
						end
					end
				end
			end
		end
		return l
	end
	local obstP = RaycastParams.new(); obstP.FilterType = Enum.RaycastFilterType.Exclude; obstP.RespectCanCollide = true
	local function obstaculo(pos, novo, look)                    -- algo solido (nao terreno, nao corpo) na frente do peito
		if not COL.ligado then return false end
		local mv = (novo - pos) * XZ; if mv.Magnitude < 0.001 then return false end
		local ex = {I.modelo(), workspace.Terrain}
		for _, x in ipairs(CSv:GetTagged(ESPECIE)) do table.insert(ex, x) end
		for _, p in ipairs(PlayersC:GetPlayers()) do if p.Character then table.insert(ex, p.Character) end end
		for _, pasta in ipairs(workspace:GetChildren()) do if pasta:IsA("Folder") and string.sub(pasta.Name, 1, 6) == "Fauna_" then table.insert(ex, pasta) end end
		obstP.FilterDescendantsInstances = ex
		local o = pos + Vector3.new(0, COL.obst_alt * S_, 0) + look * (SEP.pontos[2] * S_)
		local r = workspace:Spherecast(o, COL.obst_r * S_, mv.Unit * (mv.Magnitude + COL.obst_frente), obstP)
		return r ~= nil and r.Instance and not r.Instance:IsA("Terrain") and r.Instance.CanCollide
	end
	-- 21/12 (pilares de teste): a esfera do peito nao via o focinho, a cauda nem o giro. Agora vale o corpo real: depois de cada passo,
	-- se a malha do corpo ficar dentro de algo solido (nao terreno, nao corpo), o passo e desfeito (tenta so andar, depois so girar).
	local solidP = OverlapParams.new(); solidP.FilterType = Enum.RaycastFilterType.Exclude; solidP.RespectCanCollide = true
	local solidEx, solidExT = nil, 0
	local function filtroSolido()
		if not solidEx or os.clock() - solidExT > 1 then
			solidEx = {I.modelo(), workspace.Terrain}
			for _, x in ipairs(CSv:GetTagged(ESPECIE)) do table.insert(solidEx, x) end
			for _, p in ipairs(PlayersC:GetPlayers()) do if p.Character then table.insert(solidEx, p.Character) end end
			for _, pasta in ipairs(workspace:GetChildren()) do if pasta:IsA("Folder") and string.sub(pasta.Name, 1, 6) == "Fauna_" then table.insert(solidEx, pasta) end end
			solidP.FilterDescendantsInstances = solidEx; solidExT = os.clock()
		end
	end
	local function dentroSolido()                                -- o corpo, onde esta agora, encosta em algo solido?
		local corpo = I.modelo():FindFirstChild("Crocodilo_Corpo"); if not corpo then return false end
		return #workspace:GetPartsInPart(corpo, solidP) > 0
	end
	local function moverSeguro(cf)                               -- true = andou; false = ficou (algo solido no caminho)
		if not COL.ligado then I.mover(cf); return true end
		local m = I.modelo(); local old = m:GetPivot(); filtroSolido()
		if #workspace:GetPartBoundsInRadius(cf.Position, 20 * S_, solidP) == 0 then I.mover(cf); return true end
		local antes = dentroSolido()
		I.mover(cf); if antes or not dentroSolido() then return true end
		local rotOld = old - old.Position
		I.mover(CFrame.new(cf.Position) * rotOld); if not dentroSolido() then return false end
		I.mover(CFrame.new(old.Position) * (cf - cf.Position)); if not dentroSolido() then return false end
		I.mover(old); return false
	end
	-- 26/12 lote "Pedras novas e ninhos certos": CALMO (patrulha, pausa) o corpo nao entra na coroa do ninho; na briga a guarda alcanca quem esta nele
	COL.ninhoC = {t = -math.huge}
	COL.ninho = function()
		local c = COL.ninhoC
		if os.clock() - c.t > 5 then c.t = os.clock(); local n = workspace:FindFirstChild("Ninho_CrocodiloPrimordial"); c.p = nil; if n then local cf, s = n:GetBoundingBox(); c.p = cf.Position; c.r = math.max(s.X, s.Z) / 2 end end
		return c.p, c.r
	end
	local function afastar(novo, look, dt)
		if SEP.r <= 0 then return novo end
		local base = I.modelo():GetPivot().Position
		local np, nr = COL.ninho()
		if COL.ligado and np and not ia.ovo and (ia.estado == "patrulha" or ia.estado == "pausa") and ((novo - np) * XZ).Magnitude < nr + 24 * S_ then
			local mv, pen = nil, 0
			for _, a in ipairs(SEP.corpo) do local v = ((novo + look * a[1] * S_) - np) * XZ; local p_ = a[2] * S_ + nr + 0.2 - v.Magnitude; if p_ > pen then pen, mv = p_, v end end
			if pen > 0 and mv.Magnitude > 0.05 then novo += mv.Unit * math.min(pen, SEP.vel * dt) end
		end
		for _, c in ipairs(outrosCorpos(novo)) do                   -- 21/12: outros animais e jogadores
			if c.jog then                                             -- 30/12 (usuario): jogador, ou o animal que ele monta, nao empurra o crocodilo: ele so nao avanca para dentro da pessoa
				for _, a in ipairs(SEP.corpo) do for _, b in ipairs(c.pontos) do
					local v = ((novo + look * a[1] * S_) - b) * XZ
					if v.Magnitude > 0.05 and a[2] * S_ + c.r + COL.folga > v.Magnitude then local u = v.Unit; local entra = ((novo - base) * XZ):Dot(u); if entra < 0 then novo -= u * entra end end
				end end
				continue
			end
			local mv, pen = nil, 0
			for _, a in ipairs(SEP.corpo) do for _, b in ipairs(c.pontos) do
				local v = ((novo + look * a[1] * S_) - b) * XZ; local p_ = a[2] * S_ + c.r + COL.folga - v.Magnitude
				if p_ > pen then pen, mv = p_, v end
			end end
			if pen > 0 then
				local dirA = mv.Magnitude > 0.05 and mv.Unit or (look:Cross(Vector3.yAxis) * XZ).Unit
				novo += dirA * math.min(pen, SEP.vel * dt)
			end
		end
		for _, o in ipairs(vizinhos()) do
			local ocf = o:GetPivot(); local ol = ocf.LookVector; local So = o:GetAttribute("Escala") or 1
			if ((ocf.Position - novo) * XZ).Magnitude < 36 * math.max(S_, So) then   -- 21/12: corpo inteiro (era 24, so peito/quadril)
				local mv, pen = nil, 0
				for _, a in ipairs(SEP.corpo) do for _, b in ipairs(SEP.corpo) do
					local v = ((novo + look * a[1] * S_) - (ocf.Position + ol * b[1] * So)) * XZ; local p_ = a[2] * S_ + b[2] * So - v.Magnitude
					if p_ > pen then pen, mv = p_, v end
				end end
				if pen > 0 then
					local dirA = mv.Magnitude > 0.05 and mv.Unit or (look:Cross(Vector3.yAxis) * XZ).Unit
					novo += dirA * math.min(pen, SEP.vel * dt)
				end
			end
		end
		return novo
	end
	-- 21/12 lote "Colisao e chacoalhao": parado (esperando a vez, olhando, descansando) o corpo tambem nao fica dentro de outro:
	-- a cada 0,1 s, se nao andou pelo mover, desliza para fora de vizinhos/animais/jogadores (sem entrar em obstaculo).
	task.spawn(function()
		while true do
			task.wait(0.1)
			local m = I.modelo(); if not m or not m:IsDescendantOf(game) then break end
			if COL.ligado and m:IsDescendantOf(workspace) and pode() and not est.poder and not est.caido and (os.clock() - (liv.ultMover or 0) > 0.3 or ia.estado == "espera a vez") then   -- esperando a vez gira no lugar: separa sempre
				local cf = m:GetPivot(); local pos = cf.Position; local look = (cf.LookVector * XZ); look = look.Magnitude > 0.01 and look.Unit or Vector3.zAxis
				local novo = afastar(pos, look, 0.1)
				if ((novo - pos) * XZ).Magnitude > 0.01 and not obstaculo(pos, novo, look) then
					est.mov = (est.mov or 0) + 1; moverSeguro(cf + (novo - pos) * XZ)
				end
			end
		end
	end)
	local function mover(dt, dir, velT, velA)
		dt = math.min(dt, 0.1)
		liv.ultMover = os.clock()                                   -- 21/12: andou agora (a separacao parada espera)
		local m = I.modelo(); local cf = m:GetPivot(); local pos = cf.Position
		local sup, fundo = I.medirAgua(pos); local prof = sup and sup - fundo or -1
		local agua = prof >= (liv.naAgua and (C_.olhos - 0.6) or C_.olhos)
		if liv.naAgua == nil then liv.naAgua = agua end
		if agua ~= liv.naAgua then
			liv.naAgua = agua
			anim(agua and "EntradaAgua" or "SaidaAgua")
			if not agua and liv.f then liv.f.TimePosition = 0.5 end
			liv.transAte = os.clock() + (agua and 1.1 or 0.9)
		end
		est.naAgua = agua
		local _, yaw = cf:ToOrientation(); local d = dir and dif(yaw, math.atan2(-dir.X, -dir.Z)) or 0
		local taxa = math.rad(agua and K.giro_agua or K.giro_terra) * (ia.ovo and 2 or ia.cola or 1)   -- 30/12 ia.cola: alguem encostado nele em terra; 26/12: atras do ladrao vira e arranca mais rapido
		local wAlvo = dir and math.clamp(d * (ia.cola and 7 or 2.5), -taxa, taxa) or 0
		local ga = math.rad(K.giro_acel) * (ia.cola or 1) * dt; liv.w += math.clamp(wAlvo - liv.w, -ga, ga)
		local giro = liv.w * dt
		local alvoV = 0
		if dir then
			alvoV = agua and velA or velT
			if math.abs(d) > math.rad(50) then alvoV = agua and alvoV * 0.35 or 0 end   -- em terra vira no lugar
		end
		if liv.re and not ia.cola then alvoV = -liv.re end             -- 30/12: re para sair de arvore/pedra
		if ia.cola and not agua then alvoV = ia.colaRe or 0 end         -- 30/12: passo para tras, para trazer a pessoa a frente da boca
		local ac = (alvoV > liv.v and (agua and MC.acel_nado or MC.acel) or MC.frear * 0.7) * (ia.ovo and 2.5 or ia.cola and 4 or 1)
		liv.v += math.clamp(alvoV - liv.v, -ac * dt, ac * dt); yaw += giro
		local rot = CFrame.Angles(0, yaw, 0); local novo = pos + rot.LookVector * liv.v * dt
		novo = afastar(novo, rot.LookVector, dt)                     -- 14/12: nao entra no corpo do vizinho
		local obst = obstaculo(pos, novo, rot.LookVector)           -- 21/12: nao entra em arvore/pedra/objeto
		if obst then novo = pos; liv.v = 0 end
		local y; local pA, rA = 0, 0; local k = math.min(1, dt * MC.incl_suave); local parede = obst
		if agua then
			y = I.yEspreita((I.medirAgua(novo)) or sup); local subir = MC.subida_agua
			if fnd.em then local yf = yFundo(novo); if yf then y = yf else limparFundo(); fnd.boiaAte = os.clock() + (passeia() and 3 or FUNDO.boia_min) end end   -- 14/12 por baixo
			local ya, pt, _, h = I.apoioTerreno(novo, yaw)
			if ya and h then local piso = I.alturaPivo(h, liv.pitch); if piso > y then y = piso; pA = pt or 0; subir = math.max(subir, MC.subida_s) end end
			liv.pitch += (pA - liv.pitch) * k
			y = pos.Y + math.clamp(y - pos.Y, -MC.subida_agua * dt, subir * dt)
		else
			local ya, pt, rl, h, bN = I.apoioTerreno(novo, yaw); local _, _, _, _, bA = I.apoioTerreno(pos, yaw)
			if bN and bA then for i = 1, 2 do if bN[i] - bA[i] > MC.degrau_passo then parede = true end end end
			if parede or not ya then novo = pos; liv.v = 0; ya, pt, rl, h = I.apoioTerreno(pos, yaw); parede = true end
			pA, rA = pt or 0, rl or 0; liv.pitch += (pA - liv.pitch) * k
			y = h and I.alturaPivo(h, liv.pitch) or pos.Y
			y = pos.Y + math.clamp(y - pos.Y, -MC.desce_s * dt, MC.subida_s * dt)
		end
		liv.roll += (rA - liv.roll) * k
		m:SetAttribute("EstadoChao", agua and "agua" or "terra")
		est.mov = (est.mov or 0) + 1                                -- uma volta suave pendente nao disputa o corpo
		if not moverSeguro(CFrame.new(novo.X, y, novo.Z) * CFrame.fromOrientation(liv.pitch, yaw, liv.roll)) then liv.v = 0; parede = true end   -- 21/12: corpo real
		if os.clock() < liv.transAte then return parede end
		local wg = math.deg(liv.w)
		if agua and fnd.em then                                   -- 14/12: no fundo, deitado parado ou nadando submerso
			anim(liv.v < 0.8 and poseFundo() or "AproximacaoSubmersa", liv.v < 0.8 and 1 or math.clamp(liv.v / MC.vel_nado, 0.6, 1.2))
		elseif agua then
			if liv.v < 0.8 then anim("NadoParado")
			elseif liv.curva and os.clock() - liv.curvaEm < 0.9 then anim("CurvaLenta" .. liv.curva, 1)
			elseif math.abs(wg) > (liv.curva and 4 or 12) and liv.v < 6 then liv.curva = wg > 0 and "Esquerda" or "Direita"; liv.curvaEm = os.clock(); anim("CurvaLenta" .. liv.curva, 1)
			else liv.curva = nil; anim("Nado", math.clamp(liv.v / MC.vel_nado, 0.6, 1.3) * (S_ < 1 and 1.3 or 1)) end
		else
			if liv.v < 0.3 then
				if math.abs(wg) > 6 or liv.v < -0.5 then anim(wg > 0 and "VirarEsquerda" or "VirarDireita", math.clamp(math.max(math.abs(wg) / 45, -liv.v / 3), 0.6, ia.cola and 2 or 1)) else anim("Repouso") end
			elseif liv.v <= 3.8 * S_ then anim("Andar", math.max(0.5, liv.v / MC.vel_andar_clipe))
			else anim("Corrida", math.clamp(liv.v / MC.vel_corrida_clipe, 0.55, S_ < 1 and math.min(2.4, 1.1 / S_) or ia.ovo and 2.4 or 1.1)) end
		end
		return parede
	end
	local function parar(tok)                                    -- desacelera e assenta no repouso (sem estalo)
		local t0 = os.clock()
		while vivo(tok) and os.clock() - t0 < 1.5 and (liv.v > 0.05 or math.abs(liv.w) > 0.03 or os.clock() < (liv.transAte or 0)) do mover(RS.Heartbeat:Wait(), nil, 0, 0) end
		if not vivo(tok) then return false end
		T.tocar((est.naAgua and not fnd.em) and "Crocodilo_Espreita" or ("Crocodilo_" .. (fnd.em and poseFundo() or "Repouso")), 0.4, nil, 0.4); liv.nome = nil; est.iaAnda = false   -- 14/12: no fundo, deitado
		return true
	end
	-- 30/12 (arvores solidas): focinho encostado em algo solido nao virava nem andava mais. Preso 0,6 s = da re e contorna pelo lado livre.
	local DESV = {ligado = true, preso = 0.6, re_s = 0.9, re_v = 7, lado_s = 2.2, volta_s = 4.5, folga = 9, ang = {40, -40, 70, -70, 100, -100, 135, -135}}
	local function ladoLivre(v, evita)                           -- direcao mais perto do alvo com espaco para o corpo
		local cf = I.modelo():GetPivot(); local o = cf.Position + Vector3.new(0, (COL.obst_alt + 1) * S_, 0); local melhor, dm
		for i, g in ipairs(DESV.ang) do
			local d = CFrame.Angles(0, math.rad(g), 0):VectorToWorldSpace(v)
			local r = workspace:Spherecast(o, 3 * S_, d * 34 * S_, obstP); local livre = r and r.Distance or 34 * S_
			local nota = livre - i * 1.5 - (evita and evita:Dot(d) > 0.8 and 15 or 0)
			if not dm or nota > dm then melhor, dm = d, nota end
		end
		return melhor
	end
	local function pontoVolta(alvo)                              -- ponto ao lado do que esta na frente, para dar a volta inteira
		local pos = I.modelo():GetPivot().Position; local v = (alvo - pos) * XZ; if v.Magnitude < 1 then return nil end
		filtroSolido(); obstP.FilterDescendantsInstances = solidEx; local o = pos + Vector3.new(0, (COL.obst_alt + 1) * S_, 0); local u = v.Unit
		local r = workspace:Spherecast(o, 4 * S_, u * math.min(v.Magnitude + 12 * S_, 60), obstP); if not r then return nil end
		local s = r.Instance.Size; local grande = math.max(s.X, s.Z) > 40; local c = grande and r.Position or r.Instance.Position
		local raio = grande and 6 or math.min(math.max(s.X, s.Z) / 2, 10); local melhor, dm, lado
		for _, l in ipairs({1, -1}) do
			local w = c + Vector3.new(-u.Z, 0, u.X) * l * (raio + DESV.folga * S_); local d = (w - pos) * XZ
			local q = d.Magnitude > 1 and workspace:Spherecast(o, 3 * S_, d, obstP); local nota = (q and q.Distance or d.Magnitude + 20) - d.Magnitude * 0.3
			if liv.volta and os.clock() - liv.volta.t < 12 and liv.volta.l == l then nota += liv.volta.ruim and -60 or 60 end
			if not dm or nota > dm then melhor, dm, lado = w, nota, l end
		end
		liv.volta = {l = lado, t = os.clock()}; return melhor, c + u * (raio + 8 * S_) + Vector3.new(-u.Z, 0, u.X) * lado * (raio + DESV.folga * 0.7 * S_)
	end
	local function espremido()                                   -- entalado (nem re): para qual lado o corpo inteiro cabe?
		local m = I.modelo(); local old = m:GetPivot(); filtroSolido(); local melhor, dm
		for g = 0, 315, 45 do
			local d = CFrame.Angles(0, math.rad(g), 0):VectorToWorldSpace((old.LookVector * XZ).Unit); local n = 0
			for i, p in ipairs({0.5, 1.2, 2.2, 3.4}) do I.mover(old + d * p * S_); if dentroSolido() then break end; n = i end
			if n > 0 and (not dm or n > dm) then melhor, dm = d, n end
		end
		I.mover(old); return melhor
	end
	local function irPara(tok, alvo, velT, velA, tol, maxS, chk)  -- alvo: Vector3 ou funcao
		est.iaAnda = true; M.pararVida(0.3, "IA anda"); if not liv.nome then novoMover() end
		local t0, tp = os.clock(), os.clock(); local pAnt, yAnt = I.modelo():GetPivot().Position, select(2, I.modelo():GetPivot():ToOrientation())
		local dv = liv.desv; liv.re = nil; local td, pD, yD, bateu = os.clock(), pAnt, yAnt, 0
		while true do
			local dt = RS.Heartbeat:Wait()
			if not vivo(tok) then return "interrompido" end
			local p = alvo; if typeof(alvo) == "function" then p = alvo() end
			if not p then return "sem_alvo" end
			local v = (p - I.modelo():GetPivot().Position) * XZ
			if v.Magnitude <= tol then return "chegou" end
			local dirV, ag = v.Unit, os.clock()
			if dv and ag > dv.ate then
				local lat = dv.re and ((I.modelo():GetPivot().Position - dv.p) * XZ).Magnitude < 1 and espremido()
				if lat then dv = {lat = lat, ate = ag + 1, evita = dv.evita}
				elseif dv.re or dv.lat then
					local w, w2 = pontoVolta(p)
					if w then dv = {ate = ag + DESV.volta_s, w = w, w2 = w2} else dv = {ate = ag + DESV.lado_s, dir = ladoLivre(dirV, dv.evita)} end
				else dv = nil end
				liv.desv = dv; td, bateu = ag, 0
			end
			if dv and dv.w then
				local e = (dv.w - I.modelo():GetPivot().Position) * XZ
				if e.Magnitude < 5 * S_ then if dv.w2 then dv.w, dv.w2 = dv.w2, nil; dv.ate = ag + 2.5 else dv.ate = 0 end end
				if e.Magnitude > 0.5 then dv.dir = e.Unit end
			end
			liv.re = dv and dv.re and DESV.re_v * S_ or nil
			local par
			if dv and dv.lat then liv.v = 0; liv.w = 0; liv.ultMover = ag; est.mov = (est.mov or 0) + 1; moverSeguro(I.modelo():GetPivot() + dv.lat * 3 * S_ * math.min(dt, 0.1))
			else par = mover(dt, dv and (dv.dir or I.modelo():GetPivot().LookVector) or dirV, velT, velA) end
			liv.re = nil
			if par then bateu += dt end
			if DESV.ligado and not ia.cola and not (dv and (dv.re or dv.lat)) and ag - td > DESV.preso then
				local cf = I.modelo():GetPivot(); local _, yw = cf:ToOrientation()
				if bateu > DESV.preso * 0.5 and ((cf.Position - pD) * XZ).Magnitude < 0.8 and math.abs(dif(yw, yD)) < 0.3 then
					if dv and dv.w and liv.volta then liv.volta.ruim = true end
					dv = {re = true, p = cf.Position, ate = ag + DESV.re_s * (dv and 1.7 or 1), evita = dv and dv.dir}; liv.desv = dv
				end
				td, pD, yD, bateu = ag, cf.Position, yw, 0
			end
			if chk then local r = chk(); if r then return r end end
			if os.clock() - t0 > maxS then return "tempo" end
			if os.clock() - tp > 3 then                            -- travou: em 3 s nem andou nem girou
				local cf = I.modelo():GetPivot(); local _, yw = cf:ToOrientation()
				if ((cf.Position - pAnt) * XZ).Magnitude < 1 and math.abs(dif(yw, yAnt)) < 0.3 then return "travou" end
				pAnt, yAnt, tp = cf.Position, yw, os.clock()
			end
		end
	end
	local function aguardarPoder(tok, maxS)                       -- espera o poder comecado pela IA
		local t0, livres = os.clock(), 0
		while livres < 3 do
			RS.Heartbeat:Wait()
			if ia.tok ~= tok or I.modelo() ~= ia.m or est.montadoFase then break end
			if not est.poder then livres += 1 else livres = 0 end
			if est.poder and modo() == "selvagem" and not ia.recolhido and vidaFrac() < K.vida_baixa then M.cancelar("pouca_vida"); break end
			if os.clock() - t0 > (maxS or 25) then M.cancelar("ia_tempo"); break end
		end
		ia.meuPoder = false; novoMover()
	end
	local function usar(tok, fn, maxS)
		est.iaAnda = false; ia.meuPoder = true
		local r = fn(); aguardarPoder(tok, maxS); return r
	end

	-- ------------------------------------------------------------ percepcao
	local tVisto = 0
	local function perceber()
		local t = os.clock(); local dt = t - tVisto; if dt < 0.25 then return end; tVisto = t
		for _, a in ipairs(M.alvos()) do
			local c = I.alvoValido(a) and I.centro(a)
			if c then
				local s = vistos[a] or {moveu = -99}; vistos[a] = s
				local meu = a:GetAttribute("Agarrado") or a:GetAttribute("Caido") or a:GetAttribute("Fugindo") or est.alvo == a
				if s.p and not meu and dt < 1 then local v = ((c - s.p) * XZ).Magnitude / dt; if v > K.move_min and v < 60 then s.moveu = t end end
				s.p = c
			end
		end
	end
	local function distCorpo(p)                                   -- do segmento pivo -> cabeca ao ponto (plano)
		local cf = I.modelo():GetPivot(); local a, b = cf.Position * XZ, (cf.Position + cf.LookVector * C_.cabeca) * XZ; p = p * XZ
		local ab = b - a; local t = math.clamp((p - a):Dot(ab) / ab:Dot(ab), 0, 1); return (p - (a + ab * t)).Magnitude
	end
	local function distCabeca(p) local cf = I.modelo():GetPivot(); return ((p - (cf.Position + cf.LookVector * C_.cabeca)) * XZ).Magnitude end
	local function angulo(p) local l = I.modelo():GetPivot():PointToObjectSpace(p); return math.deg(math.atan2(-l.X, -l.Z)) end
	local function naAgua(p) local s, f = I.medirAgua(p); return s ~= nil and s - f > 2 and p.Y < s + 3 end
	local function alvoAFrente()
		local melhor, dm; local t = os.clock(); local agua = est.naAgua; local solto = modo() == "selvagem"; local nin = K.guarda and workspace:GetAttribute("NinhoCrocodiloPos")
		for a, s in pairs(vistos) do
			local c = I.alvoValido(a) and ((I.raiz:FindFirstChild("Arena") and a:IsDescendantOf(I.raiz.Arena)) or game:GetService("Players"):GetPlayerFromCharacter(a) ~= nil or K.mapa) and I.centro(a)
			local recente = c and (t - s.moveu < K.memoria or (K.ve_parado and agua and naAgua(c)))   -- 15/12: parado na agua tambem conta
			local invade = nin and c and (c - nin).Magnitude < ALARME.ninho and (game:GetService("Players"):GetPlayerFromCharacter(a) ~= nil or M.ehAnimal(a))   -- 26/12: chegou ao ninho
			if c and (recente or invade) and (t > (ia.calma[a] or 0) or (agua and solto and distCorpo(c) < 9 * S_)) and ((c - K.centro) * XZ).Magnitude < K.raio + 10 then
				local d = distCorpo(c)
				if mesmaEspecie(a) then d = math.huge end                -- 10/12: nunca comeca briga com crocodilo
				local serve = d <= (agua and K.ve_agua or K.ve_terra)   -- na agua: so quem esta nela ou na beirada (12 studs)
				if agua and not naAgua(c) then local q = c + ((K.agua - c) * XZ).Unit * 12; local s2, f2 = I.medirAgua(q); serve = serve and s2 ~= nil and s2 - f2 > 2 end
				if invade and d < 1000 then serve = true end
				if serve and (not dm or d < dm) then melhor, dm = a, d end
			end
		end
		return melhor, dm
	end
	local function invasor(a)                                    -- 26/12: esta em cima do ninho = a guarda nao desiste (golpes, tempo)
		local nin = K.guarda and modo() == "selvagem" and workspace:GetAttribute("NinhoCrocodiloPos"); local c = nin and I.alvoValido(a) and I.centro(a)
		return c and (c - nin).Magnitude < ALARME.ninho or false
	end
	local function agressor()
		local a = est.agressor
		if a and os.clock() - (est.agressorEm or -99) < 8 and I.alvoValido(a) and revida(a) then return a end
	end
	local function ladraoOvo(a)                                   -- 21/12: o ladrao do ovo, enquanto o alarme vale (perto do ninho e no tempo)
		local o = ia.ovo; if not o then return nil end
		local c = I.alvoValido(o.a) and I.centro(o.a)
		if not c or os.clock() > o.ate or ((c - o.ninho) * XZ).Magnitude > ALARME.raio then ia.ovo = nil; I.log("IA: alarme do ovo acabou"); return nil end
		if a and a ~= o.a then return nil end
		return o.a
	end
	local function inimigoDoDono()                                -- o mais perto dos que atacaram o dono (os mortos/removidos saem da lista)
		if not next(def.inimigos) then return nil end
		local motivo = modo() ~= "dono" and "sem dono" or (vidaFrac() <= 0 and "sem vida") or nil
		local melhor, dm
		for a in pairs(def.inimigos) do
			local c = not motivo and I.alvoValido(a) and I.centro(a)
			if not c then def.inimigos[a] = nil else local d = distCorpo(c); if not dm or d < dm then melhor, dm = a, d end end
		end
		if not melhor then I.log("IA: DEFESA do dono encerrada (%s)", motivo or "inimigos fora de combate") end
		I.modelo():SetAttribute("Defendendo", melhor and true or nil)
		return melhor
	end
	local function ameaca()                                       -- algo mais urgente que a patrulha
		perceber()
		if inimigoDoDono() then return "defesa" end
		if modo() == "selvagem" and not ia.recolhido and vidaFrac() < K.vida_baixa then return "vida" end
		if modo() == "selvagem" and ladraoOvo() then return "ovo" end   -- 21/12 alarme do ninho
		if agressor() and not ia.recolhido then return "agressor" end
		if modo() == "selvagem" and not ia.recolhido and alvoAFrente() then return "alvo" end
	end

	-- ------------------------------------------------------------ depois de vencer (17/11)
	local function inimigoPerto(exceto)
		local pos = I.modelo():GetPivot().Position; local t = os.clock()
		for _, o in ipairs(M.alvos()) do
			if o ~= exceto and I.alvoValido(o) then
				local s = vistos[o]
				if (o:GetAttribute("Inimigo") or (s and t - s.moveu < 6)) and (I.centro(o) - pos).Magnitude < K.inimigo_perto then return o end
			end
		end
	end
	local function sumirCorpo(a)
		a:SetAttribute("Comido", true); a:SetAttribute("SendoComida", nil)
		for _, d in ipairs(a:GetDescendants()) do
			if d:IsA("BasePart") or d:IsA("Decal") then d.Transparency = 1 end
			if d:IsA("BillboardGui") then d.Enabled = false end
		end
	end
	-- ------------------------------------------------------------ 11/12 lote "Depois do agarrao" (decisoes do usuario 11/12)
	-- Corpo largado: fica CORPO.fica s no chao e qualquer animal pode come-lo; o crocodilo volta para ele; depois some devagar.
	-- Roubo: animal que come carne (atributo ComeCarne) perto do corpo = ladrao; o crocodilo larga o corpo, briga e volta a comer;
	-- perdendo (pouca vida), desiste e o ladrao leva. Com dono andando sozinho = igual ao selvagem. Montado: o jogador escolhe
	-- (M.IA.comida: comer, levar, soltar). Numeros [PROVISORIO]. RETORNO: studio/versao_antes_agarrao_1112.
	local CORPO = {fica = 60, some = 3, volta = 25, ladrao = 12, boca = 12}
	M.IA.CORPO = CORPO
	local function arena() return I.raiz:FindFirstChild("Arena") end   -- 14/12 lote mapa
	local function agora() return workspace:GetServerTimeNow() end
	local function corpoLivre(a)                                -- morto, nao comido, nao e de jogador
		if not a:IsA("Model") or not a.Parent or a:GetAttribute("Comido") or a:GetAttribute("PvP") or a:GetAttribute("RetiradaDeCombate") then return false end
		if a:GetAttribute("JogadorTeste") or donoDe(a) ~= 0 then return false end
		if game:GetService("Players"):GetPlayerFromCharacter(a) then return false end   -- 14/12 lote mapa: jogador nunca vira comida
		local h = a:FindFirstChildOfClass("Humanoid"); return h ~= nil and h.Health <= 0
	end
	local function corpoDisponivel(a)
		return corpoLivre(a) and not a:GetAttribute("Sumindo") and not a:GetAttribute("SendoComida") and not a:GetAttribute("CarregadoPor") and not a:GetAttribute("Agarrado")
	end
	M.IA.corpoDisponivel = corpoDisponivel
	local function podeSerLadrao(o)                              -- vivo e atacavel neste place (o filtro da regra 19 so vale para golpes)
		if o:GetAttribute("Incapacitado") or (CFG.SoBonecos and not o:GetAttribute("BonecoTeste")) then return false end
		local h = o:FindFirstChildOfClass("Humanoid"); return h ~= nil and h.Health > 0
	end
	local function ladraoDe(a)                                  -- quem come carne e esta junto do corpo (ou o carrega)
		local c = I.centro(a); local ar = arena(); if not c or not ar then return nil end
		for _, o in ipairs(ar:GetChildren()) do
			if o ~= a and o:IsA("Model") and o:GetAttribute("ComeCarne") and not mesmaEspecie(o) and not doMeuDono(o) and podeSerLadrao(o) then
				local q = I.centro(o)
				if a:GetAttribute("CarregadoPor") == o.Name or (q and (q - c).Magnitude < CORPO.ladrao) then return o end
			end
		end
	end
	local function sumirDevagar(a)
		local ps = {}
		for _, d in ipairs(a:GetDescendants()) do if (d:IsA("BasePart") or d:IsA("Decal")) and d.Transparency < 1 then ps[d] = d.Transparency end end
		local t0 = os.clock()
		while os.clock() - t0 < CORPO.some and a.Parent do
			local u = (os.clock() - t0) / CORPO.some
			for d, t in pairs(ps) do d.Transparency = t + (1 - t) * u end
			RS.Heartbeat:Wait()
		end
		if a.Parent then
			a:SetAttribute("Comido", true); a:SetAttribute("CorpoSumiu", true)
			for _, d in ipairs(a:GetDescendants()) do if d:IsA("BasePart") or d:IsA("Decal") then d.Transparency = 1 elseif d:IsA("BillboardGui") then d.Enabled = false end end
			I.log("CORPO: %s sumiu (%d s largado)", a.Name, CORPO.fica)
		end
	end
	task.spawn(function()                                       -- relogio dos corpos largados
		while true do
			task.wait(0.5)
			local ar = arena()
			if ar then
				for _, a in ipairs(ar:GetChildren()) do
					if corpoLivre(a) and not a:GetAttribute("Sumindo") then
						if a:GetAttribute("SendoComida") or a:GetAttribute("CarregadoPor") or a:GetAttribute("Agarrado") then
							if a:GetAttribute("CorpoAte") then a:SetAttribute("CorpoAte", nil) end
						elseif not a:GetAttribute("CorpoAte") then
							a:SetAttribute("CorpoAte", agora() + CORPO.fica); I.log("CORPO: %s largado no chao (fica %d s)", a.Name, CORPO.fica)
						elseif agora() >= a:GetAttribute("CorpoAte") then
							a:SetAttribute("Sumindo", true); task.spawn(sumirDevagar, a)
						end
					end
				end
			end
		end
	end)
	local function corpoPerto()                                 -- corpo livre perto, sem ladrao junto, que ele ainda nao tentou agora
		local ar = arena(); if not ar then return nil end
		local pos = I.modelo():GetPivot().Position; local melhor, dm
		for _, o in ipairs(ar:GetChildren()) do
			if corpoDisponivel(o) and (ia.tentou[o] or 0) < os.clock() and not ladraoDe(o) then
				local c = I.centro(o); local d = c and ((c - pos) * XZ).Magnitude
				if d and d < CORPO.volta and (not dm or d < dm) then melhor, dm = o, d end
			end
		end
		return melhor
	end
	local function comidaAmeacada()                             -- ladrao num corpo perto do crocodilo (ou levando um corpo)
		local ar = arena(); if not ar then return nil end
		local pos = I.modelo():GetPivot().Position
		for _, o in ipairs(ar:GetChildren()) do
			if corpoLivre(o) and not o:GetAttribute("Sumindo") then
				local c = I.centro(o)
				if c and ((c - pos) * XZ).Magnitude < CORPO.volta + 10 then
					local l = ladraoDe(o); if l and (ia.calma[l] or 0) < os.clock() then return l, o end
				end
			end
		end
	end
	local function prenderNaBoca(a, ativo)                      -- o corpo segue a boca, deitado atravessado (igual ao levar da IA)
		for _, d in ipairs(a:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true; d.CanCollide = false end end
		local cB, tam = a:GetBoundingBox(); local meio = a:GetPivot():ToObjectSpace(cB):Inverse()
		local deita = CFrame.Angles(tam.Y > tam.Z and math.pi / 2 or 0, 0, 0)
		local pIni, tIni = a:GetPivot(), os.clock()
		return RS.Heartbeat:Connect(function()
			if not ativo() then return end
			local b = E.boca(I.modelo()); local u = math.min(1, (os.clock() - tIni) / 0.35); u = u * u * (3 - 2 * u)
			local lado = b.R * XZ; lado = lado.Magnitude > 0.1 and lado.Unit or Vector3.xAxis
			a:PivotTo(pIni:Lerp((CFrame.lookAt(Vector3.zero, lado) + E.pontoBoca(b, 2.9, 12)):ToWorldSpace(deita * meio), u))
		end)
	end
	local function poeNoChao(a)                                 -- larga o corpo onde esta: no chao (ou boiando na agua)
		local cB, tam = a:GetBoundingBox()
		local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.RespectCanCollide = true; rp.FilterDescendantsInstances = {a, I.modelo(), arena()}; rp.IgnoreWater = true
		local r = workspace:Raycast(cB.Position + Vector3.new(0, 6, 0), Vector3.new(0, -40, 0), rp)
		local chao = r and r.Position.Y or (cB.Y - tam.Y / 2)
		local s, f = I.medirAgua(cB.Position)
		local base = (s and s - f > 1) and (s - tam.Y * 0.6) or chao
		a:PivotTo(a:GetPivot() + Vector3.new(0, base - (cB.Y - tam.Y / 2), 0))
	end
	local function posVitoria(tok, a)
		local t0 = os.clock(); while os.clock() - t0 < 1.0 do RS.Heartbeat:Wait(); perceber(); if not vivo(tok) then return end end
		if not a.Parent or a:GetAttribute("Comido") or a:GetAttribute("PvP") then return end   -- criatura de jogador nunca e comida
		perceber(); local rival = inimigoPerto(a)
		a:SetAttribute("SendoComida", true)
		for _, d in ipairs(a:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true; d.CanCollide = false end end
		estado(rival and "leva o corpo" or "come")
		I.log("IA: venceu %s -> %s", a.Name, rival and ("inimigo perto (" .. rival.Name .. "): leva o corpo") or "ninguem perto: come")
		local function boca() return I.modelo():GetPivot() * E.CENTRO_LOCAL end
		local function falta() local c = I.centro(a); return c and ((c - boca()) * XZ).Magnitude or math.huge end
		if falta() > 2 then                                        -- encosta a boca no corpo (ou fica virado para ele, se ja esta perto)
			irPara(tok, function() return I.centro(a) end, K.vel_andar, K.vel_nado, 1, 9, function()
				local c = I.centro(a); if not c then return "sem_alvo" end
				if falta() <= 2 then return "boca" end
				if math.abs(angulo(c)) < 6 and ((c - I.modelo():GetPivot().Position) * XZ).Magnitude < 15 then return "boca" end
			end)
		end
		if vivo(tok) then parar(tok) end
		if not vivo(tok) or falta() > 8 then a:SetAttribute("SendoComida", nil); I.log("IA: corpo deixado (boca a %.1f)", falta()); est.iaAnda = false; return end
		est.iaAnda = false; ia.meuPoder = true
		local g = I.iniciar(rival and "LevarPresa" or "Comer", true); if not g then ia.meuPoder = false; a:SetAttribute("SendoComida", nil); return end
		local engoliu = false                                      -- 11/12: depois de engolir o corpo some (e a presa de teste renasce): so termina o clipe
		local function segue() return est.gen == g and ia.tok == tok and I.modelo() == ia.m and not est.montadoFase and (engoliu or (a.Parent ~= nil and (rival or not ladraoDe(a)))) end   -- 11/12: ladrao chegou = larga para brigar
		local preso, pIni, tIni = false, nil, 0
		-- o corpo fica deitado ATRAVESSADO na boca: o lado mais comprido cruza a mandibula, pelo centro
		local cB, tam = a:GetBoundingBox(); local meio = a:GetPivot():ToObjectSpace(cB):Inverse()
		local deita = CFrame.Angles(tam.Y > tam.Z and math.pi / 2 or 0, 0, 0)
		local con = RS.Heartbeat:Connect(function()                 -- o corpo segue a boca
			if not preso or not segue() then return end
			local b = E.boca(I.modelo()); local u = math.min(1, (os.clock() - tIni) / 0.35); u = u * u * (3 - 2 * u)
			local lado = b.R * XZ; lado = lado.Magnitude > 0.1 and lado.Unit or Vector3.xAxis
			a:PivotTo(pIni:Lerp((CFrame.lookAt(Vector3.zero, lado) + E.pontoBoca(b, 2.9, 12)):ToWorldSpace(deita * meio), u))
		end)
		local function prender() if not preso then preso = true; pIni = a:GetPivot(); tIni = os.clock() end end
		local function espera(s) local t = os.clock(); while os.clock() - t < s do RS.Heartbeat:Wait(); if not segue() then return false end end return true end
		local function ate(f, x)                                    -- espera o clipe chegar a x s (nil = 0,35 antes do fim)
			local t = os.clock()
			while os.clock() - t < 6 do
				if f.Length > 0 and f.TimePosition >= (x or f.Length - 0.35) then break end
				RS.Heartbeat:Wait(); if not segue() then return false end
			end
			return true
		end
		local ok, raso = true, false
		if rival then
			T.parcial = true; liv.loco = true; novoMover(); anim("Repouso"); I.tocarPar("Crocodilo_SegurarPresa", 0.6, 0.35); prender()
			ok = espera(0.5)
			local longe = (K.agua - I.centro(rival)) * XZ; longe = longe.Magnitude > 1 and longe.Unit or Vector3.xAxis
			local ini = I.modelo():GetPivot().Position
			local function fundo() local s, f = I.medirAgua(I.modelo():GetPivot().Position); return s ~= nil and s - f >= I.profMinSub() end
			-- 10/12 lote Sons e acertos: parou no raso = segue ate o meio do lago; se nem la der para mergulhar, engole (o corpo nao some mais
			-- a vista na agua rasa).
			for _, destino in ipairs({K.agua + longe * 10, K.agua}) do
				local t1 = os.clock()
				while ok and segue() and os.clock() - t1 < 22 do
					local v = (destino - I.modelo():GetPivot().Position) * XZ; if v.Magnitude < 5 then break end
					mover(RS.Heartbeat:Wait(), v.Unit, 3.4, K.vel_nado)
				end
				if not ok or not segue() or fundo() then break end
			end
			while ok and segue() and liv.v > 0.1 do mover(RS.Heartbeat:Wait(), nil, 0, 0) end
			ok = ok and segue()
			if ok then
				I.log("IA: levou o corpo por %.0f studs", ((I.modelo():GetPivot().Position - ini) * XZ).Magnitude)
				local cf = I.modelo():GetPivot(); local s, f = I.medirAgua(cf.Position)
				if s and s - f >= I.profMinSub() then                -- mergulha com a presa
					I.fx("ondulacao", Vector3.new(cf.X, s, cf.Z) + cf.LookVector * 12, 1.2)
					I.moverPivo(I.naAltura(cf, I.ySubmerso(s)), 1.4); I.modelo():SetAttribute("Superficie", s); ok = espera(1.2)
					if ok then I.modelo():SetAttribute("Submerso", true); ok = espera(2.5) end
					if ok then
						sumirCorpo(a); preso = false; engoliu = true; I.modelo():SetAttribute("Submerso", false)
						I.moverPivo(I.naAltura(cf, I.yEspreita(s)), 1.2); ok = espera(1.3)
					end
				else raso = true end
			end
			liv.loco = nil; T.parcial = false; T.pararLoco(0.35)
		else
			for _ = 1, 2 do
				local f = T.tocar("Crocodilo_Comer", 0.3, nil, 0.3); if f.TimePosition > 1 then f.TimePosition = 0 end
				ok = ate(f, 0.62); if not ok then break end
				prender(); ok = ate(f); if not ok then break end
			end
		end
		if not rival or raso then
			if ok then
				local f = T.tocar("Crocodilo_Engolir", 0.3, nil, 0.3); ok = ate(f, 1.2)
				if ok then sumirCorpo(a); preso = false; engoliu = true; ate(f) end
			end
		end
		con:Disconnect()
		if not ok and a.Parent and not a:GetAttribute("Comido") then   -- interrompido: o corpo desce ao chao
			a:SetAttribute("SendoComida", nil)
			local lk = I.modelo():IsDescendantOf(workspace) and I.modelo():GetPivot().LookVector * XZ or Vector3.xAxis
			if ladraoDe(a) then poeNoChao(a) else M.fugir(a, lk.Unit, 0.5, 0.35) end   -- 11/12: largou para brigar = fica ali
		end
		if est.gen == g then M.cancelar(ok and "fim_presa" or "presa_interrompida") end
		ia.meuPoder = false; liv.loco = nil; novoMover()
		ia.pausaAte = os.clock() + K.pausa_min
		if not ok and not rival and a.Parent then local l = ladraoDe(a); if l then I.log("IA: ladrao %s junto da comida -> larga o corpo e briga", l.Name); return l end end   -- 11/12
	end

	-- ------------------------------------------------------------ ataque, perseguicao, desistencia e fuga
	local function voltarAgua(tok)
		estado("volta para a agua")
		irPara(tok, K.agua, K.vel_andar, K.vel_nado, 12, 30, function()
			if liv.naAgua and ((I.modelo():GetPivot().Position - K.agua) * XZ).Magnitude < 16 then return "chegou" end
			if agressor() and not ia.recolhido then return "agressor" end
			if modo() == "selvagem" and not ia.recolhido and vidaFrac() < K.vida_baixa then return "vida" end
			if modo() == "selvagem" and not ia.recolhido and est.naAgua then perceber(); local _, d = alvoAFrente(); if d and d < 9 * S_ then return "encostou" end end      -- 30/12: alguem encostado nele
		end)
		if vivo(tok) then parar(tok) end
		ia.pausaAte = os.clock() + math.random(6, 10)
	end
	local function desistir(tok, a, motivo)
		ia.calma[a] = os.clock() + K.calma; if est.agressor == a then est.agressor = nil end
		I.olharPara(nil); estado("desistiu"); I.log("IA: desistiu de %s (%s)", a.Name, motivo)
		if modo() == "selvagem" then voltarAgua(tok) elseif vivo(tok) then novoMover(); parar(tok) end
	end
	local function girar(tok, a, tol, maxS, sai)                 -- 30/12 sai(c) = para de girar devagar (a pessoa encostou)
		return irPara(tok, function() local c = I.centro(a); local pv = I.modelo():GetPivot().Position; return c and pv + ((c - pv) * XZ).Unit * 40 end, 0, 1.2, 1, maxS,
			function() local c = I.centro(a); if not c or not I.alvoValido(a) then return "sem_alvo" end if math.abs(angulo(c)) <= tol then return "virado" end if sai and sai(c) then return "encostou" end end)
	end
	local function morder(tok, a)                                -- alinha com as patas e morde (ajuste final igual ao do painel)
		if not I.alvoValido(a) or distCabeca(I.centro(a)) > 9 or not parar(tok) then return false end
		if M.prefJogador and M.prefJogador(a) then                 -- 15/12 usuario "mira o pe ou a mao": vira o corpo para a parte fina que cabe
			local pP, tP = nil, -1
			local function ponto()
				if os.clock() - tP > 0.3 then tP = os.clock(); local r = E.escolher(I.modelo(), a, 40, M.prefJogador(a)); pP = r and r.p end
				return pP
			end
			local p0 = ponto()
			if p0 and math.abs(angulo(p0)) > 6 then
				irPara(tok, function() local q = ponto() or I.centro(a); local pv = I.modelo():GetPivot().Position; local v = q and (q - pv) * XZ
					return v and v.Magnitude > 0.1 and pv + v.Unit * 40 or nil end, 0, 1.2, 1, 1.5,
					function() local q = ponto(); if not q or not I.alvoValido(a) then return "sem_alvo" end if math.abs(angulo(q)) <= 6 then return "virado" end end)
				if not vivo(tok) then return false end
			end
		end
		ia.virando = true; M.aproximarPara(a, 3); ia.virando = nil; liv.nome = nil
		if not vivo(tok) or not I.alvoValido(a) or distCabeca(I.centro(a)) > 9 then return false end
		local cena = est.naAgua and "agua" or "terra"
		if est.naAgua and not naAgua(I.centro(a)) then              -- beira rasa, patas no fundo: morde como em terra (na agua o corpo nao avanca)
			local s, f = I.medirAgua(I.modelo():GetPivot().Position); if s and s - f < C_.olhos + 2 then cena = "terra" end
		end
		usar(tok, function() return M.agarrao(a, cena) end); return true
	end
	-- 30/12 usuario ("pode corrigir"): na agua, quem ficava colado ao lado do corpo nao levava nada (ele mergulhava reto sem estar
	-- virado e recuava devagar demais). Colado = rabada; senao recua girando rapido e morde. Mesmos golpes e mesmo dano.
	-- [PROVISORIO] dist = do corpo ao alvo; cauda_cd = s entre rabadas; recuo studs/s; giro graus/s. RETORNO: COLA.ligado = false.
	local COLA = {ligado = true, dist = 9, atras = 16, ang = 25, cauda_cd = 3, recuo = 9, giro = 150, dur = 3.5, mira_sub = 20, morde_cd = 1.3, cauda_ang = 110, giro_terra = 3.75, recuo_terra = 13}
	local function colado(c)                                      -- encostado no corpo ou na cauda, fora da frente da boca
		if not COLA.ligado or math.abs(angulo(c)) < COLA.ang then return false end
		return distCorpo(c) < COLA.dist * S_ or (math.abs(angulo(c)) > 90 and ((c - I.modelo():GetPivot().Position) * XZ).Magnitude < COLA.atras * S_)
	end
	local function bocaPega(a) return I.alvoValido(a) and M.mordidaEncosta(a) or false end      -- os dentes encostam de verdade no corpo
	local function mexe(a) return a.PrimaryPart ~= nil and (a.PrimaryPart.AssemblyLinearVelocity * XZ).Magnitude > 7 end      -- quem se mexe leva a mordida rapida; parado = agarrao
	local function recuarGirando(tok, a)
		if not parar(tok) then return end
		ia.brigou = ia.brigou or setmetatable({}, {__mode = "k"}); ia.brigou[a] = os.clock()
		est.iaAnda = true; T.tocar("Crocodilo_Nado", 0.2, 1.3, 0.2); liv.nome = nil
		local t0, vel, w = os.clock(), 0, 0
		while vivo(tok) and I.alvoValido(a) and os.clock() - t0 < COLA.dur do
			local dt = math.min(RS.Heartbeat:Wait(), 0.1); local cf = I.modelo():GetPivot(); local q = I.centro(a); if not q then break end
			local l = cf:PointToObjectSpace(q); local ang = math.rad(angulo(q))
			-- mordida so da cabeca, sem parar de nadar (a mesma de quem corre atras do ladrao do ovo; mesmo dano de contato)
			if os.clock() > (ia.mordeEm or 0) and math.abs(ang) < math.rad(40) and distCabeca(q) < 6 * S_ and M.bocaNoCorpo(a) < 2 * S_ then ia.mordeEm = os.clock() + COLA.morde_cd; M.mordidaCorrendo(a, function() return bocaPega(a) end) end
			if math.abs(ang) < math.rad(8) and l.Z <= E.CENTRO_LOCAL.Z - 0.6 and os.clock() - t0 > 0.6 and not mexe(a) then break end
			vel = math.min(COLA.recuo, vel + 30 * dt); w = math.min(math.rad(COLA.giro), w + math.rad(600) * dt)
			local fr = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z).Unit; local novo = cf.Position
			if l.Z > E.CENTRO_LOCAL.Z - 0.6 then local n = novo - fr * vel * dt; local s, f = I.medirAgua(n); if s and s - f >= C_.olhos then novo = n end end      -- atras raso ou margem: so gira
			local px, y0, pz = cf:ToOrientation(); est.mov = (est.mov or 0) + 1
			local giro = math.clamp(ang, -w * dt, w * dt)
			if not moverSeguro(CFrame.new(novo.X, cf.Y, novo.Z) * CFrame.fromOrientation(px, y0 + giro, pz)) and not moverSeguro(CFrame.new(cf.Position) * CFrame.fromOrientation(px, y0 + giro, pz)) then break end
		end
		est.iaAnda = false
	end
	-- 30/12 usuario ("pode corrigir", na margem): o mesmo em terra, com as patas: vira no lugar, da passos para tras e morde quem encostou
	local function virarTerra(tok, a)
		ia.brigou = ia.brigou or setmetatable({}, {__mode = "k"}); ia.brigou[a] = os.clock()
		local t0 = os.clock(); ia.cola = COLA.giro_terra; ia.colaRe = 0; local yR, pR, tR, sai, sg = nil, nil, 0, 0, 1
		irPara(tok, function() return I.centro(a) end, 0, K.vel_nado, 0.05, COLA.dur, function()
			local q = I.centro(a); if not q or not I.alvoValido(a) then return "sem_alvo" end
			if distCorpo(q) > COLA.atras * S_ then return "longe" end
			local ang = math.abs(angulo(q)); local z = I.modelo():GetPivot():PointToObjectSpace(q).Z; local atras = z > E.CENTRO_LOCAL.Z - 0.6
			-- poste, pedra ou tronco no focinho/cauda desfaz o giro (nada entra em nada): travou 0,5 s = anda para o lado livre e tenta de novo
			local cfR = I.modelo():GetPivot(); local _, yN = cfR:ToOrientation(); local agT = os.clock()
			if not yR or math.abs(dif(yN, yR)) > 0.09 or ((cfR.Position - pR) * XZ).Magnitude > 0.6 then yR, pR, tR = yN, cfR.Position, agT
			elseif agT - tR > 0.5 and ang > 15 then sai = agT + 0.8; sg = -sg; yR = nil end
			ia.colaRe = agT < sai and sg * -COLA.recuo_terra * S_ or atras and -COLA.recuo_terra * S_ or 0
			if os.clock() > (ia.mordeEm or 0) and ang < 40 and distCabeca(q) < 6 * S_ and M.bocaNoCorpo(a) < 2 * S_ then ia.mordeEm = os.clock() + COLA.morde_cd; M.mordidaCorrendo(a, function() return bocaPega(a) end) end
			if ang < 8 and not atras and os.clock() - t0 > 0.6 and not mexe(a) then return "virado" end
		end)
		ia.cola = nil; ia.colaRe = nil
	end
	-- 11/12 lote "Acertos pendentes": na agua o corpo fica parado ao morder; presa debaixo do queixo (atras do centro da boca)
	-- nunca era alcancada e a IA mordia o ar sem fim. Recua nadando devagar ate a presa ficar a frente da boca. RETORNO: apagar.
	local function mergulhar(tok, a)                             -- 30/12: a presa ficou ao lado durante o mergulho = sobe logo, em vez de ir embora reto
		return usar(tok, function()
			local r = M.submersao(); local g = est.gen
			if COLA.ligado and est.poder == "Submersao" then task.spawn(function()
				while est.gen == g and I.alvoValido(a) do
					local q = I.centro(a); if q and math.abs(angulo(q)) > 50 and distCorpo(q) < COLA.atras * S_ then est.sobeJa = g; return end
					task.wait(0.1)
				end
			end) end
			return r
		end, 25)
	end
	local function recuarAgua(tok, a)
		local c = I.centro(a); if not c then return end
		local function atras() local q = I.centro(a); return q and I.modelo():GetPivot():PointToObjectSpace(q).Z > E.CENTRO_LOCAL.Z - 0.6 end
		if not atras() then return end
		I.log("IA: presa debaixo do queixo na agua -> recua nadando"); est.iaAnda = true; T.tocar("Crocodilo_Espreita", 0.3, nil, 0.3); liv.nome = nil
		local t0, rec = os.clock(), 0
		while vivo(tok) and I.alvoValido(a) and atras() and os.clock() - t0 < 4 do
			local dt = math.min(RS.Heartbeat:Wait(), 0.1)
			local cf = I.modelo():GetPivot(); local q = I.centro(a); if not q then break end
			local fr = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z).Unit
			local passo = 1.6 * dt; local novo = cf.Position - fr * passo
			local s, f = I.medirAgua(novo); if not s or s - f < C_.olhos then break end      -- atras ja e raso ou margem: para
			local alvo = (q - novo) * XZ; local yaw = alvo.Magnitude > 0.5 and math.atan2(-alvo.X, -alvo.Z) or select(2, cf:ToOrientation())
			local _, y0 = cf:ToOrientation(); local dy = math.atan2(math.sin(yaw - y0), math.cos(yaw - y0))
			local px, _, pz = cf:ToOrientation()
			est.mov = (est.mov or 0) + 1                                -- 21/12: recuar tambem nao entra em obstaculo solido
			if not moverSeguro(CFrame.new(novo.X, cf.Y, novo.Z) * CFrame.fromOrientation(px, y0 + math.clamp(dy, -math.rad(30) * dt, math.rad(30) * dt), pz)) then break end
			rec += passo
		end
		est.iaAnda = false; I.log("IA: recuou %.1f studs", rec)
		-- 21/12: colado na presa e com raso/margem atras nao recuava e mordia o ar sem fim (visto contra outro crocodilo no rpg_roblox).
		-- Da a volta nadando ate um ponto fundo a 16-24 studs da presa e entra de novo de frente. RETORNO: apagar este bloco.
		if not vivo(tok) or not I.alvoValido(a) or not atras() then return end
		c = I.centro(a); local eu, melhor, dm = I.modelo():GetPivot().Position, nil, nil
		for _, r in ipairs({16, 20, 24}) do
			for k = 0, 15 do
				local p = c + Vector3.new(math.cos(k * math.pi / 8), 0, math.sin(k * math.pi / 8)) * r
				local s, f = I.medirAgua(p); local d = ((p - eu) * XZ).Magnitude
				if s and s - f >= C_.olhos and (not dm or d < dm) then melhor, dm = p, d end
			end
			if melhor then break end
		end
		if melhor then
			I.log("IA: sem espaco para recuar -> da a volta (%.0f studs)", dm)
			irPara(tok, melhor, K.vel_andar, K.vel_nado, 3, 8); return true
		end
	end
	-- 15/12 usuario: dois crocodilos selvagens no mesmo alvo atacam "um de cada vez" (os corpos se atravessavam no bote). Quem
	-- comecou primeiro (IAAlvoDesde) ataca; o outro espera a VEZ.dist do alvo, de frente, e ataca quando o primeiro termina,
	-- desiste ou cai. Defesa do dono e disputa de comida ficam como antes. [PROVISORIO] RETORNO: VEZ.ligado = false.
	local VEZ = {ligado = true, dist = 12}
	local function vezDeOutro(a)
		if not VEZ.ligado then return nil end
		local eu = I.modelo(); local meu = eu:GetAttribute("IAAlvoDesde") or math.huge; local id = a:GetFullName(); local ca = I.centro(a)
		for _, o in ipairs(vizinhos()) do
			if o:GetAttribute("IAAlvo") == id and not o:GetAttribute("Incapacitado") and o:GetAttribute("IA") ~= "desligada" and not o:GetAttribute("Dormindo")   -- 15/12: parado/dormindo nao guarda a vez
				and (o:GetAttribute("IAAlvoDesde") or math.huge) < meu and (not ca or ((o:GetPivot().Position - ca) * XZ).Magnitude < 60) then return o end   -- 30/12: longe da presa nao guarda a vez
		end
	end
	local atacar
	local function atacarCorpo(tok, a, defesa, comida)            -- defesa (do dono): sem limite de tempo, distancia, territorio nem golpes
		-- 11/12 comida (ladrao) = o corpo disputado: sem limite de golpes, tempo e territorio; desiste com pouca vida (o ladrao leva)
		-- ou quando a comida acabou
		estado(defesa and "defende o dono" or "ataca"); local ini = I.modelo():GetPivot().Position; local t0, golpes, corrida, gAnt = os.clock(), 0, 0, 0
		if comida then ia.ladrao = ia.ladrao or setmetatable({}, {__mode = "k"}); ia.ladrao[a] = os.clock() + 60 end   -- 11/12: com dono, o ladrao pode ser mordido
		I.log("IA: ataca %s (%s)", a.Name, est.naAgua and "emboscada na agua" or "terra")
		local function longe() return ((I.modelo():GetPivot().Position - ini) * XZ).Magnitude end
		local afast = 0                                            -- 15/12: quanto o alvo ganhou de distancia (fugindo) na perseguicao
		local function fugiuLonge() if K.so_fuga then return afast end return longe() end
		local function levaComida() return typeof(comida) == "Instance" and comida:GetAttribute("CarregadoPor") == a.Name end   -- 11/12: fugindo com o corpo = segue
		local ovo = modo() == "selvagem" and ladraoOvo(a) ~= nil          -- 21/12: ladrao do ovo = sem limite de golpes, tempo, territorio nem vez
		while vivo(tok) do
			if ovo and not ladraoOvo(a) then return desistir(tok, a, "o ladrao do ovo se afastou") end
			if not I.alvoValido(a) then
				local h = a.Parent and a:FindFirstChildOfClass("Humanoid")
				if h and h.Health <= 0 then local l = posVitoria(tok, a); if l and vivo(tok) then return atacar(tok, l, false, a) end end   -- 11/12: com dono tambem (andando sozinho = igual ao selvagem)
				return
			end
			if defesa and not def.inimigos[a] then return end
			if defesa then                                              -- 21/12: com outro inimigo do dono bem mais perto, troca (corria atras de um longe enquanto o lobo mordia o dono)
				local da = distCorpo(I.centro(a))
				if da > 40 then for x in pairs(def.inimigos) do local cx = x ~= a and I.alvoValido(x) and I.centro(x); if cx and distCorpo(cx) < da - 20 then I.log("IA: DEFESA troca para %s (mais perto)", x.Name); return end end end
			end
			if typeof(comida) == "Instance" and (not comida.Parent or comida:GetAttribute("Comido")) then return desistir(tok, a, "a comida acabou") end   -- 11/12
			if (modo() == "selvagem" or comida) and vidaFrac() < K.vida_baixa then
				if comida then ia.calma[a] = os.clock() + 2 * K.calma; I.log("IA: perdendo para o ladrao %s (vida %.0f%%) -> desiste da comida", a.Name, vidaFrac() * 100) end
				return
			end
			if not defesa and not comida and not ovo then               -- 15/12: um de cada vez no mesmo alvo (21/12: alarme do ovo = todos)
				local o = vezDeOutro(a); local cv = o and I.centro(a)
				if o and not (cv and colado(cv)) then           -- 30/12: encostou nele = nao espera a vez
					if ia.estado ~= "espera a vez" then estado("espera a vez"); I.log("IA: espera a vez (%s ataca %s)", o.Parent and o.Parent.Name or "?", a.Name) end
					local c = I.centro(a)
					if c then
						local v = (I.modelo():GetPivot().Position - c) * XZ
						-- 21/12 lote "Colisao e chacoalhao": quem espera escolhe um lugar livre em volta do alvo (antes iam todos para o
						-- mesmo ponto, na mesma direcao, e ficavam um dentro do outro)
						local dir = v.Magnitude > 0.1 and v.Unit or Vector3.xAxis; local lugar = c + dir * VEZ.dist
						if COL.ligado then
							local achou = false
							for _, raio in ipairs({VEZ.dist, VEZ.dist + 12, VEZ.dist + 24}) do
								for k = 0, 6 do
									for _, sg in ipairs(k == 0 and {1} or {1, -1}) do
										local p = c + CFrame.Angles(0, sg * k * math.rad(30), 0):VectorToWorldSpace(dir) * raio; local livre = true
										local lk = ((c - p) * XZ).Unit                -- parado ali olhando o alvo: corpo inteiro com 1,5 de folga
										for _, o2 in ipairs(vizinhos()) do
											local ocf = o2:GetPivot(); local So = o2:GetAttribute("Escala") or 1
											if ((ocf.Position - p) * XZ).Magnitude < 36 * math.max(S_, So) then
												for _, A in ipairs(SEP.corpo) do for _, B in ipairs(SEP.corpo) do
													if (((p + lk * A[1] * S_) - (ocf.Position + ocf.LookVector * B[1] * So)) * XZ).Magnitude < A[2] * S_ + B[2] * So + 1.5 then livre = false; break end
												end; if not livre then break end end
											end
											if not livre then break end
										end
										if livre then lugar = p; achou = true; break end
									end
									if achou then break end
								end
								if achou then break end
							end
							if not achou then lugar = I.modelo():GetPivot().Position end   -- sem lugar livre: fica onde esta (antes iam todos ao mesmo ponto)
						end
						if ((I.modelo():GetPivot().Position - lugar) * XZ).Magnitude > 3 then
							irPara(tok, lugar, K.vel_andar, K.vel_nado, 2, 4, function() if not vezDeOutro(a) then return "vez" end end)
						else I.olharPara(c); RS.Heartbeat:Wait() end
					else RS.Heartbeat:Wait() end
					continue
				end
			end
			local c = I.centro(a); local dC, ang = distCabeca(c), angulo(c)
			I.olharPara(c)
			if golpes > gAnt then                                       -- respira entre um golpe e outro
				gAnt = golpes; local tp = os.clock(); local pausa = K.respira[1] + math.random() * K.respira[2]   -- 15/12
				while vivo(tok) and os.clock() - tp < pausa do RS.Heartbeat:Wait(); perceber() end
				if not vivo(tok) then return end
				c = I.alvoValido(a) and I.centro(a) or c; dC, ang = distCabeca(c), angulo(c)
			end
			local grude = colado(c)                    -- 30/12: com a pessoa encostada nele, nao desiste (so desiste se ela fugir)
			if not defesa and not comida and not ovo and golpes >= K.golpes_max and not grude and not invasor(a) then return desistir(tok, a, "ja atacou " .. golpes .. " vezes") end
			if not defesa and not comida and not ovo and os.clock() - t0 > 40 and not grude and not invasor(a) then return desistir(tok, a, "tempo") end
			if modo() == "selvagem" and not defesa and not comida and not ovo and ((c - K.centro) * XZ).Magnitude > K.raio + 12 then return desistir(tok, a, "saiu do territorio") end   -- 21/12: com dono nao tem territorio (revidava e desistia na hora longe do lago de teste)
			local h = M.humDe(a)
			if a:GetAttribute("Caido") and not M.ehAnimal(a) and modo() == "selvagem" and h.Health / h.MaxHealth <= CFG.Finalizacao.vidaAlvoMax and dC < 12 then
				golpes += 1; usar(tok, function() return M.finalizar(a) end, 15)
			elseif est.naAgua then
				if colado(c) then                                         -- 30/12: grudado no lado, atras ou embaixo do queixo
					estado("ataca")
					if math.abs(angulo(c)) > COLA.cauda_ang and M.podeIdade("cauda") and podPronto("cauda", COLA.cauda_cd) then
						golpes += 1; podUsou("cauda"); I.log("IA: colado -> rabada"); usar(tok, function() return M.caudaDeMare() end, 8)
					else
						I.log("IA: colado -> recua girando"); recuarGirando(tok, a); if not vivo(tok) then return end
						c = I.alvoValido(a) and I.centro(a)
						if c and math.abs(angulo(c)) < COLA.ang and distCabeca(c) <= 9 and not mexe(a) then golpes += 1; morder(tok, a) end
					end
				elseif naAgua(c) then
					local s, f = I.medirAgua(I.modelo():GetPivot().Position)
					if math.abs(ang) > 12 then local gr = girar(tok, a, 8, 6, colado); if not vivo(tok) then return end; if gr == "encostou" then continue end end
					c = I.centro(a); dC = c and distCabeca(c) or 99
					local fundaOk = s and s - f >= I.profMinSub()
					if COLA.ligado and c and math.abs(angulo(c)) > COLA.mira_sub then fundaOk = false end      -- 30/12: nao mergulha reto sem estar virado para ele: persegue e morde
					if dC > (POD.ligado and POD.sub_dist or 10) and fundaOk and M.podeIdade("submersao") and (not POD.ligado or podPronto("subFalhou", POD.sub_falhou_cd)) then   -- 21/12: sem pausa propria (a pausa cortava mergulhos que ele ja fazia antes; revisao do Codex)
						local pIni = I.modelo():GetPivot().Position
						golpes += 1; estado("emboscada"); podUsou("sub"); mergulhar(tok, a)
						local q = vivo(tok) and I.alvoValido(a) and I.centro(a)                 -- 22/12: terminou longe do alvo (alvo fora da agua) ou nem saiu do lugar (obstaculo a frente) = espera
						local andou = ((I.modelo():GetPivot().Position - pIni) * XZ).Magnitude
						if q and (distCorpo(q) > POD.sub_falhou_dist or andou < 4) then podUsou("subFalhou"); I.log("IA: submersao nao chegou (%.0f studs, andou %.0f): espera %d s", distCorpo(q), andou, POD.sub_falhou_cd) end
					elseif POD.ligado and fundaOk and M.podeIdade("submersao") and podPronto("sub", POD.sub_perto_cd) and math.random() < POD.sub_perto then
						golpes += 1; estado("emboscada"); podUsou("sub"); mergulhar(tok, a)   -- 21/12: mergulha de perto e volta no bote
					elseif POD.ligado and distCorpo(c) < POD.cauda_dist and M.podeIdade("cauda") and podPronto("cauda", POD.cauda_cd) and math.random() < POD.cauda_chance then
						golpes += 1; podUsou("cauda"); usar(tok, function() return M.caudaDeMare() end, 8)                    -- 21/12: rabada na agua
					elseif not fundaOk and dC >= POD.emb_agua[1] and dC <= POD.emb_agua[2] and math.abs(ang) < 15 and M.podeIdade("emboscada") and podPronto("emb", POD.emb_cd) then
						golpes += 1; estado("emboscada"); podUsou("emb")      -- 21/12: agua rasa = salta da agua (sem submergir)
						local r = usar(tok, function() return M.emboscada() end, 12); if r ~= "iniciado" then golpes -= 1; I.log("IA: emboscada na agua rasa nao saiu (%s)", tostring(r)) end
					else
						if dC > 5 then irPara(tok, function() return I.centro(a) end, K.vel_andar, ovo and ALARME.agua or K.vel_ataque_agua, 1, 5, function() local q = I.centro(a); if not q or distCabeca(q) < 4 then return "perto" end end) end
						local volta = recuarAgua(tok, a); if not vivo(tok) then return end   -- 11/12
						if volta then continue end                             -- 21/12: deu a volta = mede tudo de novo
						golpes += 1; morder(tok, a)
					end
				elseif ovo and dC > 6 then                               -- 26/12: ladrao em terra: sai da agua em disparada, sem preparar o salto
					estado("persegue"); irPara(tok, function() return I.centro(a) end, ALARME.terra * S_, ALARME.agua, 1, 8, function() local q = I.centro(a); if not q or not I.alvoValido(a) or distCabeca(q) <= 4.5 or not est.naAgua or naAgua(q) then return "perto" end end)
					if not vivo(tok) then return end
				else                                                      -- presa na margem: chega nadando e salta
					estado("emboscada")
					if dC > 9 then
						irPara(tok, function() return I.centro(a) end, K.vel_andar, ovo and ALARME.agua or K.vel_ataque_agua, 1, 8, function() local q = I.centro(a); if not q or not I.alvoValido(a) or distCabeca(q) <= 8 or not liv.naAgua then return "perto" end end)
						if not vivo(tok) then return end
					end
					c = I.centro(a)
					if c and math.abs(angulo(c)) > 4 then girar(tok, a, 3, 4); if not vivo(tok) then return end end
					golpes += 1; local r = usar(tok, function() return M.emboscada() end, 12)
					if r ~= "iniciado" then
						golpes -= 1
						I.log("IA: emboscada nao saiu (%s)", tostring(r))
						if vivo(tok) and I.alvoValido(a) and (defesa or ovo or distCabeca(I.centro(a)) < (K.guarda and 60 or 16)) then   -- sobe a beira e morde (26/12: a guarda do ninho vai mais longe)
							irPara(tok, function() return I.centro(a) end, K.vel_andar, K.vel_nado, 1, 4, function() local q = I.centro(a); if not q or distCabeca(q) < 1.5 then return "perto" end end)
							golpes += 1; morder(tok, a)
						elseif defesa or ovo then RS.Heartbeat:Wait()
						elseif invasor(a) then RS.Heartbeat:Wait()
						else return desistir(tok, a, "fora de alcance") end
					end
				end
			elseif M.podeIdade("cauda") and ((math.abs(ang) > 115 and distCorpo(c) < 9 and (not COLA.ligado or podPronto("cauda", COLA.cauda_cd))) or (POD.ligado and distCorpo(c) < POD.cauda_dist
				and podPronto("cauda", POD.cauda_cd) and math.random() < POD.cauda_chance)) then          -- atras: rabada (21/12: de perto, parte dos golpes)
				golpes += 1; podUsou("cauda"); usar(tok, function() return M.caudaDeMare() end, 8)
			elseif colado(c) then                                         -- 30/12: encostado nele em terra, fora da frente da boca
				estado("ataca"); I.log("IA: colado em terra -> vira e morde"); virarTerra(tok, a); if not vivo(tok) then return end
				c = I.alvoValido(a) and I.centro(a)
				if c and math.abs(angulo(c)) > 70 and distCorpo(c) < 9 and M.podeIdade("cauda") and podPronto("cauda", POD.cauda_cd) then golpes += 1; podUsou("cauda"); usar(tok, function() return M.caudaDeMare() end, 8); if not vivo(tok) then return end; continue end
				if c and math.abs(angulo(c)) < COLA.ang and distCabeca(c) <= 9 and not mexe(a) then golpes += 0.5; if morder(tok, a) then golpes += 0.5 end end
			elseif dC <= 6 or distCorpo(c) < 6 then
				if math.abs(ang) > 4 then girar(tok, a, 4, 3); if not vivo(tok) then return end end
				golpes += 0.5; if morder(tok, a) then golpes += 0.5 end
			else                                                          -- arrancada curta
				-- 15/12 usuario: "so desiste se a pessoa fugir". Com K.so_fuga o tempo (persegue_s) e a distancia (persegue_dist) so contam
				-- enquanto o alvo se AFASTA da boca; alvo parado ou sendo alcancado = continua. Territorio igual. RETORNO: K.so_fuga = false.
				estado("persegue"); local tc = os.clock(); local dAnt, tAnt = nil, os.clock()
				irPara(tok, function() return I.centro(a) end, ovo and ALARME.terra * S_ or K.vel_corrida, ovo and ALARME.agua or K.vel_ataque_agua, 1, (defesa or ovo) and 8 or math.max(0.2, K.persegue_s - corrida), function()
					local q = I.centro(a); if not q or not I.alvoValido(a) then return "sem_alvo" end
					local dq, agora_ = distCabeca(q), os.clock()
					if K.so_fuga and dAnt and dq > dAnt + 0.01 then corrida += agora_ - tAnt; afast += dq - dAnt end
					dAnt, tAnt = dq, agora_
					if ovo and dq <= 7.5 then                          -- 26/12: quem corre leva a mordida sem ele parar; parado = golpe de sempre
						local vA = a.PrimaryPart and (a.PrimaryPart.AssemblyLinearVelocity * XZ).Magnitude or 0
						if vA > 7 then
							if agora_ > (ia.mordeEm or 0) and math.abs(angulo(q)) < 40 then ia.mordeEm = agora_ + 1.3; golpes += 0.5; M.mordidaCorrendo(a, function() local z = I.alvoValido(a) and I.centro(a); return z and distCabeca(z) < 8.5 end) end
							return
						end
					end
					if dq <= 5 then return "perto" end
					if not defesa and not ovo and not levaComida() and fugiuLonge() > K.persegue_dist then return "longe" end
					if vidaFrac() < K.vida_baixa and modo() == "selvagem" then return "vida" end
				end)
				if not K.so_fuga then corrida += os.clock() - tc end
				if not vivo(tok) then return end
				if not defesa and not ovo and not levaComida() and I.alvoValido(a) and distCabeca(I.centro(a)) > 6 and (corrida >= K.persegue_s or fugiuLonge() > K.persegue_dist) then
					return desistir(tok, a, string.format("fugiu: correu %.1f s / %.0f studs", corrida, fugiuLonge()))
				end
			end
			RS.Heartbeat:Wait()
		end
	end
	atacar = function(tok, a, defesa, comida)                   -- 15/12: marca o alvo (IAAlvo/IAAlvoDesde) enquanto ataca
		local m = I.modelo(); local ant, antD = m:GetAttribute("IAAlvo"), m:GetAttribute("IAAlvoDesde")
		if not defesa and typeof(a) == "Instance" then
			local id = a:GetFullName(); m:SetAttribute("IAAlvo", id); if ant ~= id then m:SetAttribute("IAAlvoDesde", os.clock()) end
		end
		local r = table.pack(pcall(atacarCorpo, tok, a, defesa, comida))
		m:SetAttribute("IAAlvo", ant); m:SetAttribute("IAAlvoDesde", antD)
		if not r[1] then error(r[2], 0) end
		return table.unpack(r, 2, r.n)
	end
	local function acalmar(a, s)
		T.tocar("Crocodilo_Repouso", 0.4, nil, 0.4); est.iaAnda = false; I.olharPara(nil)
		ia.calma[a] = os.clock() + K.calma; ia.pausaAte = os.clock() + s; estado("calmo")
	end
	local function avisar(tok, a)
		estado("avisa"); est.iaAnda = true; M.pararVida(0.2, "IA avisa")
		local d0 = distCorpo(I.centro(a)); I.log("IA: avisa %s (a %.0f)", a.Name, d0)
		if math.abs(angulo(I.centro(a))) > 20 then girar(tok, a, 12, 4) end
		if not parar(tok) then return end
		est.iaAnda = true
		d0 = distCorpo(I.centro(a) or I.modelo():GetPivot().Position); local dMin = d0
		for rep = 1, 2 do                                             -- 1o aviso: da tempo de parar; 2o: quem ainda avanca (ou ficou colado) e atacado
			local f = T.tocar("Crocodilo_AmeacaInflada", 0.25, nil, 0.25); if f.TimePosition > 0.5 then f.TimePosition = 0 end
			local t0 = os.clock()
			while os.clock() - t0 < K.aviso_s - 0.35 do
				RS.Heartbeat:Wait(); if not vivo(tok) then return end
				perceber(); if agressor() then return atacar(tok, agressor()) end
				if vidaFrac() < K.vida_baixa then return end
				local c = I.alvoValido(a) and I.centro(a); if not c then break end
				I.olharPara(c); local d = distCorpo(c); dMin = math.min(dMin, d)
				if d > dMin + K.recuo or d > K.ve_terra + 2 then
					I.log("IA: %s recuou (%.0f -> %.0f): nao ataca", a.Name, d0, d); return acalmar(a, 6)
				end
				if d < 4 and (rep == 2 or os.clock() - t0 > 1.9) then return atacar(tok, a) end
			end
			local c = I.alvoValido(a) and I.centro(a); if not c then break end
			local d = distCorpo(c)
			if d <= K.insiste or (COLA.ligado and d < COLA.dist * S_ and math.abs(angulo(c)) > 90) or (rep == 2 and d < d0 - K.avanco) then I.log("IA: %s insistiu (%.0f -> %.0f)", a.Name, d0, d); return atacar(tok, a) end
			d0 = d
		end
		if vivo(tok) then acalmar(a, 4) end
	end
	local function fugir(tok)
		ia.recolhido = true; estado("foge para a agua")
		I.log("IA: pouca vida (%.0f%%) -> foge para a agua", vidaFrac() * 100)
		local ag = est.agressor; local destino = K.agua
		if ag and ag.Parent and I.centro(ag) then local v = (K.agua - I.centro(ag)) * XZ; if v.Magnitude > 1 then destino = K.agua + v.Unit * 6 end end
		est.agressor = nil; est.semBote = true
		irPara(tok, destino, K.vel_corrida, K.vel_ataque_agua, 3, 20, function()
			local p = I.modelo():GetPivot().Position
			if liv.naAgua then local s, f = I.medirAgua(p); if s and s - f >= I.profMinSub() + 0.3 and ((destino - p) * XZ).Magnitude < 14 then return "fundo" end end
		end)
		if vivo(tok) and est.naAgua then parar(tok); if vivo(tok) then usar(tok, function() return M.submersao() end, 15) end end
		est.semBote = nil
		if vivo(tok) then parar(tok) end
		ia.pausaAte = os.clock() + 15; estado("recolhido")
	end

	-- ------------------------------------------------------------ patrulha
	local function planoEm(p)
		local s, f = I.medirAgua(p); if s and s - f >= C_.olhos + 1 then return "agua" end
		if K.mapa then                                             -- 20/12 lote Completo: no mapa, terra = margem ate 14 acima da agua
			if f == -math.huge or f > K.superficie + 14 then return nil end
		elseif f < 6 then return nil end                           -- pe do barranco de fora: fora do territorio
		for _, d in ipairs({{7, 0}, {-7, 0}, {0, 7}, {0, -7}}) do local _, f2 = I.medirAgua(p + Vector3.new(d[1], 0, d[2])); if math.abs(f2 - f) > 5 then return nil end end
		return "terra"
	end
	-- 20/12 lote "Crocodilo completo para o jogo": no mapa do jogo ele usa o territorio TODO (trechos de ate 110 studs, um depois do
	-- outro), descansa nas margens marcadas, dorme nas tocas e espera nas travessias. K.mapa/superficie/descanso/tocas/travessias vem do
	-- CrocodiloMapa_Servidor. Numeros [PROVISORIO]. RETORNO: K.mapa = nil (ou studio/versao_antes_completo_2012).
	local MAPA = {trecho = 110, marca = 150, chance = 0.6, toca_s = {40, 70}, travessia_s = {30, 55}}
	local function caminhoLivre(a, b, quer)                      -- na agua: so agua que o cobre; em terra: sem degrau maior que 5
		local v = (b - a) * XZ; local n = math.max(1, math.ceil(v.Magnitude / 8)); local ant
		for i = 0, n do
			local s, f = I.medirAgua(a + v * (i / n)); local fundoOk = s ~= nil and s - f >= C_.olhos
			if quer == "agua" then if not fundoOk then return false end
			else
				local h = fundoOk and s - C_.olhos or f; if h == -math.huge or (ant and math.abs(h - ant) > 5) then return false end
				ant = h
			end
		end
		return true
	end
	local function noTerritorio(p) return ((p - K.centro) * XZ).Magnitude <= K.raio end
	local function pontoMapa(tok, quer)
		local pos = I.modelo():GetPivot().Position
		-- meta = um marcador do territorio: os trechos vao chegando perto dele; chegou (ou 8 trechos sem conseguir) = escolhe outra
		if (ia.metaN or 0) <= 0 or (not ia.meta and not passeia()) then
			local l = {}; for uso, t in pairs({descanso = K.descanso, toca = K.tocas, travessia = K.travessias}) do for _, c in ipairs(t) do if ((c - pos) * XZ).Magnitude < 450 then table.insert(l, {uso, c}) end end end
			ia.meta = #l > 0 and l[math.random(#l)] or nil; ia.metaN = 8
			if passeia() and ia.meta and ia.meta[1] == "descanso" and math.random() > PASSEIO.margem then ia.meta = nil; ia.metaN = 3 end   -- 20/12 passeio: so segue o rio
			local nin = workspace:GetAttribute("NinhoCrocodiloPos")      -- 20/12: o ninho no territorio dele e guardado (metade das vezes descansa la)
			if nin and ((nin - K.centro) * XZ).Magnitude < K.raio + 40 and math.random() < (K.guarda and 0.75 or 0.5) then ia.meta = {"descanso", nin} end
			if nin and K.mae then ia.meta = {"descanso", nin} end         -- 21/12: a mae do ninho sempre volta para o ovo
		end
		ia.metaN -= 1
		if ia.meta and ((ia.meta[2] - pos) * XZ).Magnitude < MAPA.marca then
			local uso, c = ia.meta[1], ia.meta[2]; quer = uso == "descanso" and not fnd.em and "terra" or "agua"
			if uso == "descanso" and fnd.em then c = nil end
			for i = 1, c and 16 or 0 do
				local ang, r = math.random() * 2 * math.pi, uso == "travessia" and 6 + math.random() * 26 or (i - 1)
				local np, nr = COL.ninho(); if uso == "descanso" and np and ((np - c) * XZ).Magnitude < 4 then r = nr + 12 * S_ + (i - 1) * 0.6 end   -- 26/12: descansa AO LADO do ninho, nao em cima
				local p = Vector3.new(c.X + math.cos(ang) * r, pos.Y, c.Z + math.sin(ang) * r)
				if planoEm(p) == quer and (not fnd.em or yFundo(p)) and caminhoLivre(pos, p, quer) then ia.meta = nil; return p, quer, uso, c end
				if i % 8 == 0 then RS.Heartbeat:Wait(); if not vivo(tok) then return end end
			end
			if quer == "terra" then quer = "agua" end               -- margem sem subida por aqui: chega mais perto pela agua
		end
		local melhor, dM, nV = nil, nil, 0
		for i = 1, 48 do
			local ang, r = math.random() * 2 * math.pi, 15 + math.random() * ((quer == "agua" and MAPA.trecho or 60) - 15)
			if quer == "agua" and passeia() and i <= 32 then         -- 20/12 passeio: segue rio adiante; so volta se a frente estiver fechada
				local lv = I.modelo():GetPivot().LookVector; ang = math.atan2(lv.Z, lv.X) + math.rad((math.random() * 2 - 1) * PASSEIO.frente)
				r = (i <= 16 and 45 or 20) + math.random() * (MAPA.trecho - 45)
			end
			local p = Vector3.new(pos.X + math.cos(ang) * r, pos.Y, pos.Z + math.sin(ang) * r)
			if noTerritorio(p) and planoEm(p) == quer and (not fnd.em or yFundo(p)) and caminhoLivre(pos, p, quer) then
				if not ia.meta then return p, quer end
				local d = ((ia.meta[2] - p) * XZ).Magnitude; nV += 1
				if not dM or d < dM then melhor, dM = p, d end
				if nV >= 5 then break end
			end
			if i % 8 == 0 then RS.Heartbeat:Wait(); if not vivo(tok) then return end end
		end
		if melhor then return melhor, quer end
	end
	local function pontoPatrulha(tok)
		ia.n += 1; local quer = (ia.n % (passeia() and 6 or 3) == 0 and not fnd.em) and "terra" or "agua"   -- 14/12: no fundo, patrulha so na agua (por baixo)
		if K.mapa then
			if not est.naAgua then quer = "agua" end                -- saiu para descansar: o proximo trecho volta para a agua
			if K.mae and workspace:GetAttribute("NinhoCrocodiloPos") then quer = "terra" end   -- 21/12: a mae fica no ninho (vai a agua so se o caminho nao der)
			local p, tipo, uso, foco = pontoMapa(tok, quer)
			if not p and vivo(tok) and not est.naAgua then p, tipo = K.agua, "agua" end   -- sem caminho livre: volta por onde veio
			return p, tipo, uso, foco
		end
		local lagoTeste = ((K.centro - Vector3.new(-300, 0, -300)) * XZ).Magnitude < 1   -- 14/12 lote mapa: prainha fixa so no lago de teste
		local pos = I.modelo():GetPivot().Position
		for i = 1, 60 do
			local ang, r = math.random() * 2 * math.pi, math.sqrt(math.random()) * (quer == "agua" and 26 or K.raio)
			local p = K.centro + Vector3.new(math.cos(ang) * r, pos.Y, math.sin(ang) * r)
			if quer == "terra" and i < 30 and lagoTeste then p = Vector3.new(-300 + (math.random() - 0.5) * 24, pos.Y, -264 + math.random() * 8) end   -- prainha (subida suave)
			if planoEm(p) == quer and ((p - pos) * XZ).Magnitude > 14 and (not fnd.em or yFundo(p)) then return p, quer end   -- 14/12: no fundo, so ponto fundo
		end
	end
	local function esperaViva(tok, s) local t = os.clock() + s; while os.clock() < t do RS.Heartbeat:Wait(); if not vivo(tok) then return false end end; return true end
	local function descerFundo(tok)                              -- 14/12: deita no fundo (Mergulho -> Repouso), so com agua funda
		local m = I.modelo(); local cf = m:GetPivot(); local y, s = yFundo(cf.Position); if not y then return false end
		estado("fundo"); M.pararVida(0.3, "fundo")
		T.tocar("Crocodilo_Mergulho", 0.2, nil, 0.2); I.fx("ondulacao", Vector3.new(cf.X, s, cf.Z), 0.6)
		I.moverPivo(I.naAltura(cf, y), FUNDO.descida); m:SetAttribute("NoFundo", true); fnd.em = true
		fnd.ate = os.clock() + math.random(FUNDO.fundo_min * 10, FUNDO.fundo_max * 10) / 10
		if not esperaViva(tok, FUNDO.descida * 0.6) then return true end
		m:SetAttribute("Superficie", s); m:SetAttribute("Submerso", true)
		if not esperaViva(tok, FUNDO.descida * 0.5) then return true end
		T.tocar("Crocodilo_" .. poseFundo(), 0.6, nil, 0.6); liv.nome = nil
		ia.pausaAte = math.max(K.mapa and ia.pausaAte or 0, os.clock()) + (passeia() and sorteia(PASSEIO.pausa) or math.random(K.pausa_min * 10, K.pausa_max * 10) / 10)
		I.log("IA: deitou no fundo (%.1f abaixo da superficie, fica %.0f s)", s - y, fnd.ate - os.clock())
		return true
	end
	local function afundarNadando()                              -- 20/12 passeio: vai para o fundo sem parar de nadar (mover desce aos poucos)
		local m = I.modelo(); local s = I.medirAgua(m:GetPivot().Position); fnd.em = true; m:SetAttribute("NoFundo", true)
		fnd.ate = os.clock() + math.random(FUNDO.fundo_min * 10, FUNDO.fundo_max * 10) / 10
		if s then m:SetAttribute("Superficie", s); I.fx("ondulacao", m:GetPivot().Position * XZ + Vector3.yAxis * s, 0.6) end
		task.delay(1, function() if fnd.em and not M.fim and m.Parent then m:SetAttribute("Submerso", true) end end)
		I.log("IA: afunda nadando (fica %.0f s)", fnd.ate - os.clock())
	end
	local function subirFundo(tok, motivo, rapido)               -- 14/12: sobe a boiar (Emersao -> Espreita); rapido = vai atacar
		if not fnd.em then return end
		local m = I.modelo(); local cf = m:GetPivot(); local s = I.medirAgua(cf.Position)
		local d = rapido and 0.5 or FUNDO.subida
		fnd.em = false; m:SetAttribute("NoFundo", nil)
		estado(rapido and "sobe do fundo" or "boiando"); T.tocar("Crocodilo_Emersao", 0.2, nil, 0.2)
		if s then I.moverPivo(I.naAltura(cf, I.yEspreita(s)), d) end
		esperaViva(tok, d * 0.5); m:SetAttribute("Submerso", false)
		if rapido then est.emergiuEm = os.clock() end              -- a Emboscada so sai logo depois de emergir (regra de hoje)
		esperaViva(tok, d * 0.5)
		if not rapido then T.tocar("Crocodilo_Espreita", 0.3, nil, 0.3); liv.nome = nil end
		fnd.boiaAte = os.clock() + math.random(FUNDO.boia_min * 10, FUNDO.boia_max * 10) / 10
		I.log("IA: subiu do fundo (%s)", motivo)
	end
	M.IA.fundo = function() return fnd.em end
	local function patrulhar(tok)
		if fnd.em and ia.meta and ia.meta[1] == "descanso" and ((ia.meta[2] - I.modelo():GetPivot().Position) * XZ).Magnitude < 90 then
			subirFundo(tok, "vai descansar na margem"); if not vivo(tok) then return end; fnd.boiaAte = os.clock() + 20
		end
		local p, tipo, uso, foco = pontoPatrulha(tok); if not vivo(tok) then return end
		if not p then ia.pausaAte = os.clock() + 3; return end
		estado("patrulha"); I.log("IA: patrulha ate %s (%.0f, %.0f)%s", tipo, p.X, p.Z, uso and " [" .. uso .. "]" or "")
		local r = irPara(tok, p, K.vel_andar, passeia() and PASSEIO.vel or K.vel_nado, 5, passeia() and PASSEIO.tempo or K.mapa and 60 or 35, function()   -- 14/12: acabou o tempo de boiar no meio da patrulha = para e desce
			local am = ameaca(); if am then return am end
			if FUNDO.ligado and not fnd.em and est.naAgua and modo() == "selvagem" and os.clock() >= fnd.boiaAte and tipo == "agua" and yFundo(I.modelo():GetPivot().Position) then
				if not passeia() then return "fundo" end
				afundarNadando()
			end
			if fnd.em and not passeia() then local cf = I.modelo():GetPivot(); if not yFundo(cf.Position + cf.LookVector * 6) then return "raso" end end   -- 14/12: raso a frente = para e fica no fundo
		end)
		if not vivo(tok) then return end
		I.log("IA: patrulha -> %s", r)
		if r == "fundo" then parar(tok); return end
		if r == "chegou" or r == "travou" or r == "tempo" or r == "raso" then
			parar(tok); estado("pausa"); ia.pausaAte = os.clock() + math.random(K.pausa_min * 10, K.pausa_max * 10) / 10
			local curta = false
			if passeia() and est.naAgua then                        -- 20/12 passeio: parada curta; descanso maior so a cada tantos trechos
				pas.n -= 1; curta = pas.n > 0
				ia.pausaAte = os.clock() + sorteia(curta and PASSEIO.pausa or PASSEIO.descanso)
				if not curta then pas.n = math.random(PASSEIO.trechos[1], PASSEIO.trechos[2]) end
			end
			M.vidaEstado().desde = os.clock(); M.vidaEstado().prox = curta and 60 or math.random(30, 60) / 10
			if r == "chegou" and uso then                           -- 20/12: o que ele faz no marcador
				I.modelo():SetAttribute("UsoMarcador", uso); I.log("IA: no marcador de %s", uso)
				if uso == "descanso" then ia.pausaAte = os.clock() + 30; M.vidaTeste("Descanso")
				else
					if uso == "travessia" and foco then           -- vira para a passagem e espera por baixo
						irPara(tok, function() return foco end, 0, 1.2, 1, 8, function() if ameaca() then return "ameaca" end if math.abs(angulo(foco)) <= 15 then return "virado" end end)
						if not vivo(tok) then return end; parar(tok); estado("espera na travessia")
					else estado("na toca") end
					local tb = passeia() and PASSEIO or MAPA; local t = uso == "toca" and tb.toca_s or tb.travessia_s
					ia.pausaAte = os.clock() + t[1] + math.random() * (t[2] - t[1]); if not fnd.em then fnd.boiaAte = 0 end
				end
			else I.modelo():SetAttribute("UsoMarcador", nil) end
		end
	end
	-- ------------------------------------------------------------ 10/12 defesa do dono e DESCANSAR (tecla H / botao do celular)
	local seguirDono
	local function voltarDono(tok)
		local p = game:GetService("Players"):GetPlayerByUserId(donoId())
		local function pos() local h = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart"); return h and h.Position end
		estado("volta ao dono"); I.log("IA: larga a briga e volta ao dono")
		local r = pos() and irPara(tok, pos, D.vel, K.vel_ataque_agua, D.dist, 25, function() if inimigoDoDono() or agressor() then return "ameaca" end end)
		if vivo(tok) then def.voltar = nil; if r ~= "ameaca" then parar(tok) end end
	end
	-- 20/12 lote "Idades no jogo" [PROVISORIO]: antes do Adulto ele nao pode ser montado, entao SEGUE o dono a pe ou nadando. Longe demais
	-- (o dono corre mais) aparece perto dele. DESCANSAR = fica onde esta. Defesa do dono vem antes (pensar). RETORNO: SEGUIR.ligado = false.
	local SEGUIR = {ligado = true, para = 6 + 13 * S_, anda = 12 + 16 * S_, sumiu = 80}
	M.IA.escala = function(s) S_ = s; SEGUIR.para = 6 + 13 * s; SEGUIR.anda = 12 + 16 * s end   -- 20/12 lote "Crescer devagar": o tamanho muda aos poucos
	function seguirDono(tok)
		if not SEGUIR.ligado or est.carregando or I.modelo():GetAttribute("AcaoVida") == "Descansando" then return false end
		local p = game:GetService("Players"):GetPlayerByUserId(donoId())
		local function pos() local h = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart"); return h and h.Position end
		local q = pos(); if not q then return false end
		local d = ((q - I.modelo():GetPivot().Position) * XZ).Magnitude
		if d <= SEGUIR.anda then return false end
		if d > SEGUIR.sumiu then
			local h = p.Character.HumanoidRootPart; local atras = h.Position - h.CFrame.LookVector * XZ * SEGUIR.para
			M.posicionar(CFrame.lookAt(atras, Vector3.new(h.Position.X, atras.Y, h.Position.Z))); I.log("IA: o dono sumiu de vista -> aparece perto dele"); return true
		end
		estado("segue o dono")
		irPara(tok, pos, K.vel_corrida, K.vel_ataque_agua, SEGUIR.para, 30, function()
			if inimigoDoDono() or agressor() then return "ameaca" end
			local o = pos(); if o and ((o - I.modelo():GetPivot().Position) * XZ).Magnitude > SEGUIR.sumiu then return "longe" end
		end)
		if vivo(tok) then parar(tok) end
		return true
	end
	-- jogador = quem apanhou; ag = modelo que bateu nele. Entram na briga: quem bateu, o jogador por tras dele e os animais desse jogador.
	function M.IA.alarme(alvo, ninho, seg)                       -- 21/12: chamado pelo CrocodiloMapa quando alguem pega o ovo do ninho
		if modo() ~= "selvagem" or typeof(alvo) ~= "Instance" or not I.alvoValido(alvo) then return "nao" end
		ia.ovo = {a = alvo, ninho = ninho, ate = os.clock() + (seg or ALARME.seg)}
		ia.calma[alvo] = nil; ia.ate = 0; ia.pausaAte = 0; I.log("IA: ALARME do ovo -> persegue %s", alvo.Name); return "ok"
	end
	function M.IA.donoAtacado(jogador, ag)
		if typeof(ag) ~= "Instance" or not ag:IsA("Model") or typeof(jogador) ~= "Instance" or not jogador:IsA("Player") then return "invalido" end
		local m = I.modelo()
		if not m or not m:IsDescendantOf(workspace) or modo() ~= "dono" or jogador.UserId ~= donoId() then return "nao e o dono" end
		if m:GetAttribute("Incapacitado") then if M.combate then M.combate("dono atacado") end; return "incapacitado: nao defende" end   -- 11/12 lote Morte
		if est.montadoFase then return "montado: o jogador comanda" end
		if os.clock() < def.pausaAte then return "descansando a pedido do dono" end
		if vidaFrac() <= 0 then return "sem vida" end
		local n = 0
		local function marca(x) if x ~= m and I.alvoValido(x) and not doMeuDono(x) and not def.inimigos[x] then def.inimigos[x] = true; n += 1; I.log("IA: DEFESA do dono contra %s", x.Name) end end
		marca(ag)
		local id = jogadorDe(ag); if id == 0 then id = donoDe(ag) end
		if id ~= 0 then
			for _, x in ipairs(M.alvos()) do if x:IsA("Model") and (donoDe(x) == id or jogadorDe(x) == id) then marca(x) end end
		end
		if n > 0 then def.voltar = nil; m:SetAttribute("Defendendo", true); if not est.poder then ia.ate = 0 end end
		return n > 0 and "defende" or "ja defendendo ou alvo invalido"
	end
	function M.IA.descansar(jogador)
		local m = I.modelo()
		if not m or not m:IsDescendantOf(workspace) or modo() ~= "dono" or jogador.UserId ~= donoId() then return "recusado: nao e o dono" end
		if est.montadoFase then return "recusado: montado" end
		if next(def.inimigos) or agressor() or def.voltar then      -- em briga: larga, recua e vai com o dono
			def.inimigos = {}; est.agressor = nil; def.pausaAte = os.clock() + D.pausa; def.voltar = true
			m:SetAttribute("Defendendo", nil); M.IA.suspender(0, "dono_mandou"); I.olharPara(nil)
			return "volta ao dono"
		end
		if m:GetAttribute("AcaoVida") == "Descansando" then M.levantar(); return "levanta" end
		if est.poder or est.iaAnda or m:GetAttribute("Virando") then return "recusado: ocupado" end
		local s, f = I.medirAgua(m:GetPivot().Position); if s and s - f > 1 then return "recusado: na água ele não deita" end
		M.deitar(); return "deita"
	end
	do
		local SS = game:GetService("ServerStorage"); local ev = SS:FindFirstChild("Crocodilo_DonoAtacado") or Instance.new("BindableEvent")
		ev.Name = "Crocodilo_DonoAtacado"; ev.Parent = SS
		table.insert(M.cons, ev.Event:Connect(function(j, ag) M.IA.donoAtacado(j, ag) end))
	end
	local tAgua = 0
	local function pensar(tok)
		if (K.mapa and est.naAgua or modo() == "dono") and os.clock() - tAgua > 2 then    -- 20/12: refugio = a ultima agua funda onde esteve (o territorio do mapa e grande)
			tAgua = os.clock(); local p = I.modelo():GetPivot().Position
			if est.naAgua and yFundo(p) then K.agua = p * XZ
			elseif modo() == "dono" and ((p - K.agua) * XZ).Magnitude > 120 then K.agua = p * XZ end   -- 21/12: com dono e agua longe = fica onde esta (ia para o lago de teste)
		end
		if vidaFrac() >= K.vida_baixa then ia.recolhido = false end
		local am = ameaca()
		if am then M.pararVida(0.2, "IA") end
		if am and fnd.em then subirFundo(tok, "ameaca: " .. tostring(am), true); if not vivo(tok) then return end end   -- 14/12
		if am == "vida" then return fugir(tok) end
		if am == "defesa" then return atacar(tok, inimigoDoDono(), true) end
		if def.voltar then return voltarDono(tok) end
		if am == "ovo" then estado("persegue o ladrao do ovo"); return atacar(tok, ladraoOvo()) end
		if am == "agressor" then return atacar(tok, agressor()) end
		if am == "alvo" then local a = alvoAFrente(); if est.naAgua or (a and ia.brigou and os.clock() - (ia.brigou[a] or -99) < 15) then      --[[ 30/12: acabou de brigar com ela na agua = nao avisa de novo ]] return atacar(tok, a) else return avisar(tok, a) end end
		do                                                          -- 11/12 lote "Depois do agarrao": defende a comida e volta para ela
			local l, o = comidaAmeacada()
			if l then estado("defende a comida"); I.log("IA: ladrao %s no corpo %s -> briga", l.Name, o.Name); return atacar(tok, l, false, o) end
			local cp = corpoPerto()
			if cp then
				ia.tentou[cp] = os.clock() + 8; estado("volta para a comida"); I.log("IA: volta para o corpo %s", cp.Name)
				local l2 = posVitoria(tok, cp); if l2 and vivo(tok) then return atacar(tok, l2, false, cp) end
				return
			end
		end
		if fnd.em and (modo() ~= "selvagem" or not est.naAgua) then limparFundo() end   -- 14/12: com dono ou fora da agua nao fica no fundo
		if modo() ~= "selvagem" then
			if ID and not ID.montar and seguirDono(tok) then return end   -- 20/12 Idades
			estado("com dono: parado"); return
		end
		if FUNDO.ligado and est.naAgua and not est.carregando and not M.vidaEstado().tocando then   -- 14/12 fundo e boiando
			if fnd.em then
				if os.clock() >= fnd.ate then return subirFundo(tok, "tempo no fundo") end
			elseif os.clock() >= fnd.boiaAte then
				if descerFundo(tok) then return end
				fnd.boiaAte = os.clock() + 5                        -- raso aqui: tenta de novo depois
			end
		end
		if os.clock() < ia.pausaAte then return end
		if M.vidaEstado().tocando then return end                  -- deixa a acao de parado terminar
		patrulhar(tok)
	end
	local erroAnt
	task.spawn(function()
		while true do
			RS.Heartbeat:Wait(); if M.fim then break end            -- 20/12
			do local m = I.modelo()                                  -- 10/12: especie e modo visiveis (o cliente mostra o botao Descansar)
				if m and m:GetAttribute("Especie") ~= ESPECIE then m:SetAttribute("Especie", ESPECIE) end
				if m and m:GetAttribute("ModoIA") ~= modo() then m:SetAttribute("ModoIA", modo()) end
				if m and est.montadoFase and next(def.inimigos) then def.inimigos = {}; m:SetAttribute("Defendendo", nil) end   -- montado: o jogador comanda
				if est.montadoFase then def.voltar = nil end
			end
			if not pode() then
				if fnd.em and (I.modelo():GetAttribute("Incapacitado") or est.montadoFase) then limparFundo() end   -- 14/12
				est.iaAnda = false; liv.nome = nil; liv.loco = nil
				if ia.estado ~= "suspensa" then ia.estado = "suspensa"; pcall(function() I.modelo():SetAttribute("IAEstado", "suspensa") end) end
			else
				ia.tok += 1; ia.m = I.modelo(); est.semBote = nil
				do local s, f = I.medirAgua(ia.m:GetPivot().Position); est.naAgua = s ~= nil and s - f >= C_.olhos end
				local okP, e = pcall(pensar, ia.tok)
				ia.meuPoder = false
				if est.iaAnda and pode() and not est.poder then ia.tok += 1; if not liv.nome then novoMover() end; pcall(parar, ia.tok) end
				est.iaAnda = false; liv.nome = nil
				if not est.poder and I.modelo():GetAttribute("AlvoOlhar") then I.olharPara(nil) end
				if not okP and e ~= erroAnt then erroAnt = e; warn("[IACrocodilo] " .. tostring(e)) end
			end
		end
	end)
	-- ------------------------------------------------------------ 11/12 lote "Depois do agarrao": MONTADO, o jogador escolhe
	-- Corpo perto da boca: COMER (para e come) ou LEVAR (segura na boca andando e nadando; a cabeca na pose de segurar, a locomocao
	-- continua). Levando: COMER ou SOLTAR. Desmontar/cair/poder = solta. Atributos para o cliente: CorpoPerto, Carregando.
	local carga = {}
	local function bocaPos() return I.modelo():GetPivot() * E.CENTRO_LOCAL end
	local function corpoNaBoca()
		local ar = arena(); if not ar then return nil end
		local b = bocaPos(); local melhor, dm
		for _, o in ipairs(ar:GetChildren()) do
			if corpoDisponivel(o) then
				local c = I.centro(o); local d = c and (c - b).Magnitude
				if d and d < CORPO.boca and (not dm or d < dm) then melhor, dm = o, d end
			end
		end
		return melhor
	end
	local function soltarCarregado(motivo)
		local a = est.carregando; if not a then return "nao esta levando nada" end
		est.carregando = nil
		if carga.con then carga.con:Disconnect(); carga.con = nil end
		if est.par and not est.poder then for i = 1, 2 do pcall(function() est.par[i]:Stop(0.3) end) end; est.par = nil end
		if a.Parent and not a:GetAttribute("Comido") then
			poeNoChao(a); a:SetAttribute("CarregadoPor", nil); a:SetAttribute("SendoComida", nil)
		end
		I.log("MONTADO: soltou o corpo %s (%s)", a.Name, motivo or "?")
		return "Soltou o corpo"
	end
	M.IA.soltarCarregado = soltarCarregado
	local function comerMontado(a, mt)
		I.travarMont()
		local g = I.iniciar("Comer", true); if not g then return "recusado: ocupado" end
		local levando = est.carregando == a
		if levando then
			est.carregando = nil; if carga.con then carga.con:Disconnect(); carga.con = nil end
			if est.par then for i = 1, 2 do pcall(function() est.par[i]:Stop(0.3) end) end; est.par = nil end
		end
		a:SetAttribute("SendoComida", true); a:SetAttribute("CarregadoPor", nil)
		task.spawn(function()
			local engoliu = false                                 -- depois de engolir o corpo some (Comido): so termina o clipe
			local function segue() return est.gen == g and mt.fase == "montado" and (engoliu or (a.Parent ~= nil and not a:GetAttribute("Comido"))) end
			local preso, con = false, nil
			local function prender() if not preso then preso = true; con = prenderNaBoca(a, function() return preso and segue() end) end end
			if levando then prender() end
			local function ate(f, x)
				local t = os.clock()
				while os.clock() - t < 6 do
					if f.Length > 0 and f.TimePosition >= (x or f.Length - 0.35) then break end
					RS.Heartbeat:Wait(); if not segue() then return false end
				end
				return true
			end
			local ok = true
			for _ = 1, 2 do
				local f = T.tocar("Crocodilo_Comer", 0.3, nil, 0.3); if f.TimePosition > 1 then f.TimePosition = 0 end
				ok = ate(f, 0.62); if not ok then break end
				prender(); ok = ate(f); if not ok then break end
			end
			if ok then local f = T.tocar("Crocodilo_Engolir", 0.3, nil, 0.3); ok = ate(f, 1.2); if ok then sumirCorpo(a); preso = false; engoliu = true; ate(f) end end
			if con then con:Disconnect() end
			if not ok and a.Parent and not a:GetAttribute("Comido") then poeNoChao(a); a:SetAttribute("SendoComida", nil) end
			I.log("MONTADO: %s %s", ok and "comeu" or "parou de comer", a.Name)
			if est.gen == g then M.cancelar(ok and "fim_presa" or "presa_interrompida") end
		end)
		return "Comendo o corpo"
	end
	function M.IA.comida(plr, acao)
		local mt = I.mont()
		if plr ~= mt.plr or mt.fase ~= "montado" then return "recusado: so o cavaleiro montado" end
		if acao == "soltar" then return soltarCarregado("o jogador soltou") end
		if acao ~= "comer" and acao ~= "levar" then return "recusado" end
		if est.poder then return "ocupado: " .. est.poder end
		local a = est.carregando or corpoNaBoca(); if not a then return "nenhum corpo perto da boca" end
		if acao == "comer" then I.log("MONTADO: %s manda comer %s", plr.Name, a.Name); return comerMontado(a, mt) end
		if est.carregando then return "ja esta levando" end
		est.carregando = a; a:SetAttribute("CarregadoPor", I.modelo().Name); a:SetAttribute("SendoComida", true)
		carga.con = prenderNaBoca(a, function()
			if est.carregando ~= a or not a.Parent or mt.fase ~= "montado" then
				if est.carregando == a then task.defer(soltarCarregado, "fim da montaria") end
				return false
			end
			return true
		end)
		I.tocarPar("Crocodilo_SegurarPresa", 0.6, 0.35)
		I.log("MONTADO: %s leva o corpo %s na boca", plr.Name, a.Name)
		return "Levando o corpo"
	end
	task.spawn(function()                                       -- botoes do cliente
		while not M.fim do
			task.wait(0.2)
			local m = I.modelo()
			if m and m.Parent then
				local mt = I.mont()
				local perto = mt.fase == "montado" and not est.poder and not est.carregando and corpoNaBoca() ~= nil
				if m:GetAttribute("CorpoPerto") ~= perto then m:SetAttribute("CorpoPerto", perto) end
				local lev = est.carregando ~= nil
				if m:GetAttribute("Carregando") ~= lev then m:SetAttribute("Carregando", lev) end
			end
		end
	end)
	I.log("IA ligada (modo %s)", modo())
end
