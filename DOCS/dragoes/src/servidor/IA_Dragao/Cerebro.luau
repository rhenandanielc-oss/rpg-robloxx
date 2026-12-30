-- IA_Dragao/Cerebro — maquina de estados com prioridades para o guardiao selvagem (servidor).
-- Cada decisao vira UMA tarefa (coroutine) com geracao propria: uma tarefa de prioridade maior cancela a atual na
-- hora (defesa do ninho cancela qualquer rotina); rotinas trocam entre si so depois de 'tempoMinEstado'.
-- Estados expostos (atributo "EstadoIA" no modelo): Idle, Observation, Wander, Patrol, Fly, Glide, SearchFood, Eat,
-- SearchWater, Drink, Rest, Sleep, ReturnHome, Investigate, Alert, ReturnToNest, DefendNest, ChaseIntruder, Attack,
-- Recover, Incapacitated.
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local pasta = script.Parent
local Config = require(pasta.Config)
local Territorio = require(pasta.Territorio)
local Locomotor = require(pasta.Locomotor)
local EstadosDragao = require(game:GetService("ReplicatedStorage").Comportamento_Dragoes.EstadosDragao)
-- PATCH_IA_SELVAGEM (30/10): investigar, espaco pessoal, LOD, convivencia entre dragoes, zonas seguras, ataque a distancia
local okN, Nucleo = pcall(function() return require(game:GetService("ServerScriptService"):WaitForChild("Dragoes_Combate", 5):WaitForChild("Nucleo", 5)) end)
-- PATCH_IA_AJUSTES: postura de combate sem entrada (o rugido de ameaca fica so na 1a vez do confronto)
EstadosDragao.ESTADOS.PosturaCombate = EstadosDragao.ESTADOS.PosturaCombate or {postura = "pe", loop = {"Preparar_Combate"}}
-- PATCH_IA_DERROTA_AR: derrotavel (Vida/Incapacitado) e combate no ar (decisao do usuario 30/10)
local function zonaSegura(pos) return okN and type(Nucleo) == "table" and Nucleo.emZonaSegura and Nucleo.emZonaSegura(pos) or false end

-- PATCH_ANIM_UNIVERSAL (01/11): foco do olhar, intimidacao, curiosidade, rugido territorial e reacao a dano
local raizDe
local Alvos = require(game:GetService("ServerScriptService"):WaitForChild("Dragoes_Combate"):WaitForChild("Alvos"))      -- 26/12 (rpg)
local C = {}
C.__index = C
local INTERVALO_RUGIDO_TERRITORIAL = 240
local PRIO = {Incapacitated = 100, DefendNest = 90, ReturnToNest = 90, ChaseIntruder = 90, Attack = 90, Alert = 60,
	Investigate = 55, Recover = 50, SearchWater = 40, SearchFood = 40, Sleep = 30, ReturnHome = 22, Observation = 18,
	Rest = 15, Patrol = 15, Wander = 15, Idle = 5}

local function plano(v) return Vector3.new(v.X, 0, v.Z) end

function C.novo(modelo, ninho, pois, cfg)
	local self = setmetatable({}, C)
	self.cfg = cfg or Config
	self.m, self.id = modelo, modelo:GetAttribute("GuardiaoId") or modelo.Name
	self.E = EstadosDragao.novo(modelo)
	self.L = Locomotor.novo(modelo, self.E, self.cfg)
	self.T = Territorio.novo(ninho, self.cfg)
	self.T:atribuir(self.id)
	self.casa = self.T.centro
	if ninho:GetAttribute("Posto") then local p = modelo:GetPivot().Position; local y = self.L:_assentar(p, self.L:frente(), 1); if y then self.L:_aplicar(Vector3.new(p.X, y, p.Z)) end end      -- patas no chao ja no nascimento
	self.postoInicial = modelo:GetPivot().Position; self.postoGiro = { self.L.pitch, self.L.roll }                    -- lugar plano escolhido pelo spawner
	self.entrada = ninho:GetAttribute("Entrada")                    -- ninho em caverna: ponto de chegada externo
	self.pois = pois
	self.fome, self.sede, self.sono = 0.2, 0.2, 0.1
	self.ameacas = {}                                               -- [Model] = {nivel, ultimaPos, t, motivo}
	self.gen, self.tarefa = 0, nil
	self.log = {}
	self.ultimaObs = 0
	self.proximoDesde = {}
	if not modelo:GetAttribute("VidaMax") then modelo:SetAttribute("VidaMax", self.cfg.vidaGuardiao) end
	modelo:SetAttribute("Vida", modelo:GetAttribute("VidaMax")); modelo:SetAttribute("Incapacitado", nil)
	self.cxAlerta = self.T.Alerta.Event:Connect(function(alvo, motivo) self:ameaca(alvo, 2, motivo); self.urgente = true end)
	self.cxAtacado = Territorio.Eventos.GuardiaoAtacado.Event:Connect(function(guardiao, atacante, dono)
		if guardiao ~= modelo or not atacante then return end
		self:ameaca(atacante, 2, "ataque"); if dono then self:ameaca(dono, 2, "ataque") end; self.urgente = true      -- o animal que mordeu e o dono dele
	end)
	-- reacao a dano por cima do estado (peso proporcional ao golpe), nunca no meio de um ataque proprio
	self.vidaAnt = modelo:GetAttribute("Vida")
	self.cxVida = modelo:GetAttributeChangedSignal("Vida"):Connect(function()
		local v, vmax = modelo:GetAttribute("Vida"), modelo:GetAttribute("VidaMax") or 1
		local antes = self.vidaAnt; self.vidaAnt = v
		if not (v and antes) or v >= antes or modelo:GetAttribute("EmAtaque") or modelo:GetAttribute("Incapacitado") then return end
		if os.clock() - (self.ultDano or 0) < 0.7 then return end
		self.ultDano = os.clock()
		local frac = (antes - v) / vmax; local forte = frac >= 0.06
		local nome = (forte and "Dano_Forte" or "Dano_Leve") .. (self.L.noAr and "_Ar" or "")
		self.E:Pontual(nome, math.clamp(0.45 + frac * 6, 0.45, 1))
	end)
	self:registrar("criado; ninho=" .. self.T.id)
	task.spawn(function() self:_laco() end)
	return self
end

-- foco do olhar (MovimentoVivo_Cliente): posicao da cabeca do alvo, ou nil para soltar
-- PATCH_RUGIDOS_FOGO: a forma tem este clipe proprio? (rugidos novos so onde existem; senao o comportamento antigo)
function C:temClipe(nome)
	local E = self.E; return E and E.pasta ~= nil and E.pasta:FindFirstChild((E.prefixo or "") .. nome) ~= nil
end
-- vitoria: SO depois de derrotar um inimigo importante (jogador ou dragao), nunca apos cada inimigo comum; intervalo longo
local INTERVALO_VITORIA = 120
local function eImportante(alvo)                                    -- jogador ou dragao (avaliado com o alvo ainda vivo)
	return alvo ~= nil and (game:GetService("Players"):GetPlayerFromCharacter(alvo) ~= nil or alvo:GetAttribute("FormaRegional") ~= nil)
end
function C:talvezVitoria(alvo, vivo, importante)
	if not (alvo and vivo()) or not self:temClipe("Rugido_Vitoria") then return end
	if os.clock() - (self.ultVitoria or -1e9) < INTERVALO_VITORIA then return end
	if not importante then return end                                 -- o personagem morto ja nao pertence ao jogador
	local h = alvo:FindFirstChildOfClass("Humanoid")
	local derrotado = not Alvos.vivo(alvo)
	if not derrotado then return end
	self.ultVitoria = os.clock(); self:registrar("vitoria sobre " .. alvo.Name)
	self:focar(nil)
	if self.L.noAr then self.L:pousar(vivo, true) end
	self:comportamento("RugidoVitoria", 3.8, vivo)
end
function C:focar(alvo)
	local r = alvo and raizDe and raizDe(alvo)
	self.m:SetAttribute("AlvoOlhar", r and (r.Position + Vector3.new(0, 2, 0)) or nil)
end
function C:registrar(msg)
	table.insert(self.log, string.format("%7.1f %-14s %s", os.clock(), self.estado or "-", msg))
	if #self.log > 300 then table.remove(self.log, 1) end
end
function C:definir(estado, vivo)
	if vivo and not vivo() then return end
	if self.estado ~= estado then self.estadoAnterior = self.estado; self.estado = estado; self.m:SetAttribute("EstadoIA", estado); self:registrar("-> " .. estado) end
end

-- ===== percepcao ==============================================================================================
function raizDe(m) return Alvos.raiz(m) end
local function invisivel(x) local v = x and x:GetAttribute("PassoInvisivel"); return typeof(v) == "number" and v > workspace:GetServerTimeNow() end   -- PATCH_PASSO_SOMBRIO_V2
function C:alvos()
	local l = {}
	for _, p in ipairs(Players:GetPlayers()) do
		local ch = p.Character; local h = ch and ch:FindFirstChildOfClass("Humanoid")
		if ch and h and h.Health > 0 and raizDe(ch) and not invisivel(ch) then table.insert(l, ch) end
	end
	-- 26/12 (regra 19): animais de outra especie e animais de jogador tambem contam; presas ficam com a caca
	for _, m in ipairs(Alvos.lista(self.m, self.cfg.distJogadorAtivo)) do if not m:FindFirstChildOfClass("Humanoid") and not CollectionService:HasTag(m, "Presa") and not m:GetAttribute("Miudo") and not invisivel(m) then table.insert(l, m) end end
	return l
end
function C:ameaca(alvo, nivel, motivo)
	local r = raizDe(alvo); if not r or not Alvos.pode(self.m, alvo) then return end
	local rc = (self.recua or 0) - os.clock(); if rc > 0 and motivo ~= "coletou" and motivo ~= "coleta" and (motivo ~= "ataque" or rc > 10) then return end      -- 29/12: ferido e indo embora; seguido e ferido de novo, volta a lutar
	local a = self.ameacas[alvo] or {}
	local antes, motivoAntes = a.nivel or 0, a.motivo
	a.nivel = math.max(antes, nivel); a.ultimaPos = r.Position; a.t = os.clock()
	a.inicio = a.inicio or os.clock()
	if motivo == "coletou" or motivo == "ataque" or motivo == "invasao" then a.persegue = true end
	-- ameaca PESSOAL (ao dragao, nao ao ninho): o limite da perseguicao passa a ser o territorio inteiro
	if motivo == "ataque" or motivo == "invasao" or motivo == "proximo" then a.pessoal = true end
	if motivo and not (a.motivo == "coletou" or (a.motivo == "coleta" and motivo ~= "coletou")) then a.motivo = motivo end      -- 26/12: quem mexeu no ovo fica marcado
	self.ameacas[alvo] = a
	if a.nivel > antes or a.motivo ~= motivoAntes then
		self:registrar(("AMEACA nivel %d (%s) %s"):format(a.nivel, a.motivo or (a.nivel >= 2 and "zona critica" or "vigilancia"), alvo.Name))
	end
end
function C:perceber()
	local cfg = self.cfg; local agora = os.clock()
	self.L:_filtro()
	local cab = self.m.PrimaryPart:FindFirstChild("Cabeca", true).WorldPosition
	local perto = false; local minDist = math.huge
	for _, alvo in ipairs(self:alvos()) do
		local r = raizDe(alvo); local dN = plano(r.Position - self.casa).Magnitude
		local dD = plano(r.Position - self.L:pos()).Magnitude; minDist = math.min(minDist, dD, dN)
		if (dD < cfg.distJogadorAtivo or dN < cfg.distJogadorAtivo) then perto = true end
		local hum = alvo:FindFirstChildOfClass("Humanoid")
		local furtivo = alvo:GetAttribute("Furtivo") or (hum and hum.MoveDirection.Magnitude > 0 and hum.WalkSpeed <= cfg.velocidadeFurtiva)
		local raioV = cfg.vigilancia * (furtivo and cfg.furtivoFator or 1)
		if dN <= cfg.critica then
			self:ameaca(alvo, 2, nil)
		elseif dN <= raioV then
			local vis = workspace:Raycast(cab, r.Position - cab, self.L.visao)
			if not vis or dN < raioV * 0.5 then self:ameaca(alvo, 1, nil) end
		elseif dD <= cfg.observarDist then
			self.observado = alvo
		end
		local a = self.ameacas[alvo]
		-- ESPACO PESSOAL (tambem longe do ninho): perto do dragao e visivel -> alerta (encara, asas meio abertas);
		-- muito perto por toleranciaProximo s -> defesa propria. Dentro de zona segura: so observa.
		local hab = self.habituado and self.habituado[alvo]
		local habituado = hab and agora - hab < 90 and dD > cfg.espacoCritico and not self.ameacas[alvo]
		if dD <= cfg.espacoPessoal and not habituado and not zonaSegura(r.Position) then
			local vis = dD < cfg.espacoCritico or not workspace:Raycast(cab, r.Position - cab, self.L.visao)
			if vis then
				if dD <= cfg.espacoCritico then
					self.proximoDesde[alvo] = self.proximoDesde[alvo] or agora
					if agora - self.proximoDesde[alvo] >= cfg.toleranciaProximo and (not cfg.soNinho or dN <= cfg.pertoNinho) then self:ameaca(alvo, 2, "invasao")
					else self:ameaca(alvo, 1, (self.ameacas[alvo] and self.ameacas[alvo].motivo) or "proximo") end
				else
					self.proximoDesde[alvo] = nil
					self:ameaca(alvo, 1, (self.ameacas[alvo] and self.ameacas[alvo].motivo) or "proximo")
				end
			end
		else
			self.proximoDesde[alvo] = nil
		end
		a = self.ameacas[alvo]
		local lim = a and a.pessoal and cfg.territorio or cfg.perseguicaoMax
		if a and (dN <= raioV or (a.persegue and dN <= lim) or (a.pessoal and dD <= cfg.espacoPessoal * 1.3)) then a.t = agora; a.ultimaPos = r.Position end
	end
	-- expirar ameacas (fora da vigilancia ha 'lembrarAmeaca' s, alvo sumiu, ou passou do limite da perseguicao)
	-- 26/12: quem leva o ovo e cacado ate escapar: distancia e esconderijo nao fazem o dragao esquecer
	local lad = self.T.ladrao; local chL = lad and lad.Parent and lad.Character
	if chL and self:comOvo(chL) and raizDe(chL) and Alvos.vivo(chL) then self:ameaca(chL, 2, "coletou") end
	for alvo, a in pairs(self.ameacas) do
		if alvo == chL and self:comOvo(alvo) and Alvos.vivo(alvo) then a.t = agora; continue end
		local r = raizDe(alvo)
		local longe = r and plano(r.Position - self.casa).Magnitude > (a.pessoal and cfg.territorio or cfg.perseguicaoMax)
		local cansou = a.motivo == "proximo" and a.nivel < 2 and agora - (a.inicio or agora) > 25     -- parado perto sem avancar
		if not r or not Alvos.vivo(alvo) or agora - a.t > cfg.lembrarAmeaca or (longe and agora - a.t > 1) or (r and zonaSegura(r.Position)) or cansou
			or invisivel(alvo) then                                          -- PATCH_PASSO_SOMBRIO_V2: sumiu em breu
			if a.motivo == "proximo" then self.habituado = self.habituado or {}; self.habituado[alvo] = agora end
			self.ameacas[alvo] = nil; self:registrar("ameaca encerrada: " .. alvo.Name); self.proximoDesde[alvo] = nil
			-- presenca que sumiu sem confronto: vai conferir a ultima posicao conhecida (por tempo limitado)
			if a.nivel < 2 and a.ultimaPos and r and alvo.Parent and not cansou and plano(r.Position - self.L:pos()).Magnitude > cfg.observarDist then
				self.investigar = {pos = a.ultimaPos, t = agora}                -- so se o alvo sumiu de vista
			end
			if a.nivel >= 2 then self.aposConfronto = agora end
		end
	end
	self.longe = minDist > cfg.distJogadorLonge; self.dormente = self.longe
	return perto
end
function C:maiorAmeaca()
	-- PATCH_IA_AMEACA_LONGE (11/11): pior comecava em -1 e a nota desconta a distancia ao NINHO -> ameaca de nivel 1 a
	-- mais de 1000 studs do ninho (dragao bebendo/cacando longe) ficava com nota negativa e era IGNORADA (sem Alerta)
	local melhor, pior = nil, -math.huge
	for alvo, a in pairs(self.ameacas) do
		-- prioridade: quem coleta/coletou > nivel > mais perto do ovo
		local r = raizDe(alvo)
		local score = a.nivel * 1000 + ((a.motivo == "coleta" or a.motivo == "coletou") and 5000 or 0) - (r and (r.Position - self.casa).Magnitude or 999)
		if score > pior then pior, melhor = score, alvo end
	end
	return melhor, melhor and self.ameacas[melhor]
end

-- ===== decisao ================================================================================================
function C:desejo()
	if self.m:GetAttribute("Incapacitado") then return "Incapacitated" end
	local alvo, a = self:maiorAmeaca()
	if alvo and a.nivel >= 2 then return "DefendNest" end
	if alvo and a.nivel == 1 then return "Alert" end
	if self.investigar and os.clock() - self.investigar.t < self.cfg.investigarJanela then return "Investigate" end
	-- PATCH_IA_SONO_RITUAL: dormindo, so ameaca/estimulo acorda; sede, fome e rondas esperam o despertar natural
	if self.tarefa and self.tarefa.nome == "Sleep" and self.estado == "Sleep" then return nil end
	if self.aposConfronto and os.clock() - self.aposConfronto < 60 and not self.recuperado then return "Recover" end
	if self.sede > self.cfg.limiarNecessidade and self:poi("Agua") then return "SearchWater" end
	if self.fome > self.cfg.limiarNecessidade and (self:presaPerto() or self:poi("Comida")) then return "SearchFood" end
	if self.sono > 0.85 then return "Sleep" end
	if self.observado and os.clock() - self.ultimaObs > 25 then return "Observation" end
	if plano(self.L:pos() - self.casa).Magnitude > self.cfg.territorio * 0.85 then return "ReturnHome" end
	return nil                                                      -- rotina livre: escolhida quando a tarefa acaba
end
function C:rotina()
	-- LOD: longe de todos os jogadores so rotinas paradas (sem locomocao por quadro); perto, rotina completa
	local teste = self.m:GetAttribute("IA_RotinaTeste"); if teste and self["_" .. teste] then return teste end   -- so ensaio (Play)
	local opcoes = self.dormente and {{"Rest", 2}, {"Idle", 1}} or {{"Wander", 4}, {"Patrol", 3}, {"Rest", 2}, {"Idle", 1}}
	local soma = 0; for _, o in ipairs(opcoes) do soma += o[2] end
	local r = math.random() * soma
	for _, o in ipairs(opcoes) do r -= o[2]; if r <= 0 then return o[1] end end
	return "Idle"
end
function C:poi(tipo)
	local l = {}
	if self.pois then for _, p in ipairs(self.pois:GetChildren()) do if p:GetAttribute("Tipo") == tipo then table.insert(l, p) end end end
	if #l == 0 then return nil end
	return l[math.random(#l)], l
end

function C:iniciar(nome)
	self.gen += 1; local g = self.gen
	self.tarefa = {nome = nome, prio = PRIO[nome] or 10, t = os.clock(), gen = g}
	local vivo = function() return self.gen == g and self.m.Parent ~= nil end
	self:definir(nome); self.L.calmo = self.tarefa.prio < 80      -- fora da luta o corpo inteiro respeita a beira do ninho
	task.spawn(function()
		local t0 = os.clock()
		local ok, err = pcall(self["_" .. nome], self, vivo)
		if not ok then self:registrar("ERRO " .. nome .. ": " .. tostring(err)) end
		if vivo() and os.clock() - t0 < self.cfg.tempoMinEstado and nome ~= "Idle" then
			self:registrar(nome .. " terminou cedo; pausa"); self:definir("Idle", vivo)
			self:comportamento("Idle", self.cfg.tempoMinEstado + math.random() * 3, vivo)
		end
		if self.gen == g then self.tarefa = nil end
	end)
end

function C:_laco()
	local ultimo = os.clock()
	while self.m.Parent do
		if self.m:GetAttribute("Controlador") then self.L:soltar(); task.wait(0.5); continue end   -- montado: nunca disputa o controle
		local perto = self:perceber()
		local agora = os.clock(); local dt = agora - ultimo; ultimo = agora
		self.sede = math.min(1, self.sede + self.cfg.sedeTaxa * dt)
		self.fome = math.min(1, self.fome + self.cfg.fomeTaxa * dt)
		if self.estado ~= "Sleep" then self.sono = math.min(1, self.sono + self.cfg.sonoTaxa * dt * (C.eNoite() and 2 or 1)) end   -- noite: cansa 2x
		-- vida: regenera fora de combate; a barra so aparece em combate/derrotado
		local vmax, vida = self.m:GetAttribute("VidaMax"), self.m:GetAttribute("Vida")
		local ud = self.m:GetAttribute("UltimoDano")
		if vmax and vida and vida < vmax and not self.m:GetAttribute("Incapacitado") and (not ud or workspace:GetServerTimeNow() - ud > self.cfg.regenApos) then
			self.m:SetAttribute("Vida", math.min(vmax, vida + self.cfg.regenVida * dt))
		end
		self:barraVida()
		local d = self:desejo()
		local atual = self.tarefa
		if d then
			local p = PRIO[d]
			local podeTrocar = not atual or (p > atual.prio and (p >= 80 or agora - atual.t >= self.cfg.tempoMinEstado))
			if podeTrocar and (not atual or atual.nome ~= d) then self:iniciar(d) end
		elseif not atual then
			self:iniciar(self:rotina())
		end
		-- LOD comportamental + reacao imediata a eventos (Alerta do ninho / ataque marcam 'urgente')
		local espera = perto and self.cfg.tickAtivo or (self.longe and self.cfg.tickDormente or self.cfg.tickCalmo)
		local fimE = os.clock() + espera
		while os.clock() < fimE and not self.urgente and self.m.Parent do task.wait(0.1) end
		self.urgente = false
	end
	self.T:liberar(self.id)
	if self.cxAlerta then self.cxAlerta:Disconnect() end; if self.cxAtacado then self.cxAtacado:Disconnect() end
	if self.cxVida then self.cxVida:Disconnect() end
	self.ameacas, self.proximoDesde = {}, {}
end

-- ===== auxiliares de tarefa ===================================================================================
function C:comportamento(estado, segundos, vivo)
	if not vivo() then return false end
	self.L:soltar(); self.E:Mudar(estado)
	local fim = os.clock() + segundos
	while os.clock() < fim do if not vivo() then return false end; task.wait(0.1) end
	return true
end
function C:emPe(vivo)
	if self.E.postura == "pe" then return true end
	self.L:soltar(); self.E:Mudar("Idle")
	local lim = os.clock() + 8
	while self.E.postura ~= "pe" and os.clock() < lim do if not vivo() then return false end; task.wait(0.1) end
	return true
end
-- 26/12: preso longe do ninho e ninguem por perto para ver: volta direto (nunca fica perdido no mapa)
function C:semTestemunha()
	for _, p in ipairs(game:GetService("Players"):GetPlayers()) do local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		if r and ((r.Position - self.L:pos()).Magnitude < 260 or (r.Position - self.casa).Magnitude < 200) then return false end end
	return true
end
-- alguem com o corpo do dragao a vista (ate 260 studs)?
function C:alguemVe()
	local c = self.L:pos() + Vector3.new(0, 10, 0)
	for _, p in ipairs(game:GetService("Players"):GetPlayers()) do local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		if r and (r.Position - c).Magnitude < 260 and (((r.Position - c).Magnitude < 40) or workspace:Raycast(r.Position + Vector3.new(0, 2, 0), c - r.Position, self.L.visao) == nil) then return true end end
	return false
end
function C:paraCasa()
	if not self.postoInicial then return end
	self.L:soltar(); self.L.noAr = false; self.m:SetAttribute("NoAr", false); self.L.psi = 0; self.L.pitch, self.L.roll = self.postoGiro[1], self.postoGiro[2]; self.L:_aplicar(self.postoInicial); self:registrar("voltou ao posto (sem testemunha)")
end
-- 26/12: posto de descanso. O dragao fica DE GUARDA fora do ninho, de costas para os ovos e virado para a saida, numa distancia em que
-- pode girar sem passar asa, cauda ou cabeca por cima do ninho
function C:irAoPosto(vivo)
	local n = self.T.ninho; local P, dir = n:GetAttribute("Posto"), n:GetAttribute("PostoDir"); local L = self.L
	if not P or not vivo() then return false end
	if plano(L:pos() - P).Magnitude < 5 and L:frente():Dot(dir) > 0.9 then return true end
	if not self:emPe(vivo) then return false end
	local function ate(lim) local t = os.clock(); return function() return vivo() and os.clock() - t < lim end end
	local longe = L.noAr or plano(L:pos() - P).Magnitude > self.cfg.distPreferirVoo
	local ok = not longe and (plano(L:pos() - P).Magnitude < 5 or L:irAPe(P, false, ate(35), 3.5))
	local pouso = not ok and vivo() and L:ceuLivre() and L:ceuLivre(P) and P
	if pouso == false and not ok and vivo() and L:ceuLivre() then for i = 1, 12 do                 -- posto debaixo de rocha: pousa em frente, do lado da saida, e termina a pe
		local q = P + dir * (15 * i); local g = L:chaoLocal(q); if not g or math.abs(g - P.Y) > 14 then break end
		if L:ceuLivre(q) then local q2 = q + dir * 25; local g2 = L:chaoLocal(q2); pouso = g2 and math.abs(g2 - g) < 8 and q2 or q; break end
	end end
	if pouso then                 -- sem volta a pe (cume, crista): voa ate o posto
		ok = L:voarAte(pouso, false, ate(60), 7) and L:pousar(vivo); if ok and plano(L:pos() - P).Magnitude > 5 then ok = L:irAPe(P, false, ate(35), 3.5) or plano(L:pos() - P).Magnitude < 10 end
		if vivo() and L.noAr then L:pousar(vivo) end
	end
	if not ok and longe and vivo() and not L.noAr then ok = L:irAPe(P, false, ate(60), 3.5) end
	if ok and vivo() then L:virarPara(L:pos() + dir * 60, ate(8)); L:firmar(vivo) end
	if not ok and vivo() then self:registrar("posto: nao chegou"); if self:semTestemunha() then self:paraCasa(); ok = true end end
	return ok
end
function C:irAoNinho(urgente, vivo, tol)
	local P = not urgente and self.L.calmo and self.T.ninho:GetAttribute("Posto"); local ok, m
	if P and not (self.entrada and not self.L:ceuLivre(self.casa)) then return self:irAoPosto(vivo)      -- ninho a ceu aberto: anda ou pousa direto no posto (antes pousava em cima da coroa)
	else ok, m = self:_chegarNinho(urgente, vivo, tol) end
	if ok and not urgente and self.L.calmo and vivo() then self:irAoPosto(vivo) end
	return ok, m
end
function C:_chegarNinho(urgente, vivo, tol)
	tol = math.max(tol or 30, self.cfg.distGuarda + 4)                 -- 26/12: para na beira do ninho, nunca dentro dos galhos
	if not urgente and self.L.calmo then tol = math.max(tol, (self.T.ninho:GetAttribute("Beira") or 19) + 38) end      -- calmo: para mais longe e o resto e com o posto
	if self.entrada and not self.L:ceuLivre(self.casa) then          -- caverna: pousa/chega na entrada e entra a pe
		local dentro = plano(self.L:pos() - self.casa).Magnitude < plano(self.entrada - self.casa).Magnitude
		if not dentro then
			local ok, m = self.L:irPara(self.entrada, urgente, vivo, 12); if not ok then return false, m end
		end
		return self.L:irAPe(self.casa, urgente, vivo, tol or 30)
	end
	return self.L:irPara(self.casa, urgente, vivo, tol or 30)
end
-- deslocamento geral: dentro de lugar fechado (caverna) e destino fora -> sai a pe pela entrada primeiro
function C:ir(destino, urgente, vivo, tol)
	if self.entrada and not self.L.noAr and not self.L:ceuLivre() and self.L:ceuLivre(destino) then
		local ok, m = self.L:irAPe(self.entrada, urgente, vivo, 14); if not ok then return false, m end
	end
	return self.L:irPara(destino, urgente, vivo, tol)
end
local function _pontoSorteado(self)
	local a = math.random() * 2 * math.pi; local r = self.cfg.territorio * (0.3 + 0.5 * math.random())
	return self.casa + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
end

-- convivencia entre dragoes: ponto livre = longe da posicao e do destino atual dos outros guardioes
function C:pontoLivre(p)
	for m, outro in pairs(_G.IA_DRAGOES or {}) do
		if outro ~= self and m.Parent and outro.L then
			if plano(outro.L:pos() - p).Magnitude < self.cfg.distEntreDragoes then return false end
			if outro.destino and plano(outro.destino - p).Magnitude < self.cfg.distEntreDragoes then return false end
		end
	end
	return true
end
function C:poleiroLivre()
	local _, ps = self:poi("Poleiro"); if not ps then return nil end
	local livres = {}
	for _, p in ipairs(ps) do if self:pontoLivre(p.Position) then table.insert(livres, p.Position) end end
	return #livres > 0 and livres[math.random(#livres)] or nil
end
local function aleatorioNoTerritorio(self)
	local p
	for _ = 1, 6 do p = _pontoSorteado(self); if self:pontoLivre(p) then return p end end
	return p
end
-- ataque: perto sempre; a distancia (sopro/arremetida) so com linha de visao; nunca em zona segura
function C:podeAtacar(alvo)
	local r = raizDe(alvo); if not r or zonaSegura(r.Position) or invisivel(alvo) then return false end
	local d = plano(self.L:pos() - r.Position).Magnitude
	local dy = math.abs(r.Position.Y - (self.L:pos().Y - self.L.alturaPivo))
	if d <= self.cfg.distAtaque and dy < 25 then return true end           -- perto e no mesmo nivel
	if d > self.cfg.distAtaqueMax then return false end
	local cab = self.m.PrimaryPart:FindFirstChild("Cabeca", true).WorldPosition
	return workspace:Raycast(cab, r.Position - cab, self.L.visao) == nil
end
-- encara so se estiver bem fora (evita girar no lugar a toa e reiniciar o clipe de alerta)
function C:encarar(pos, vivo)
	local d = plano(pos - self.L:pos())
	if d.Magnitude > 1 and self.L:frente():Dot(d.Unit) < 0.9 and not self.L.noAr then self.L:virarPara(pos, vivo) end
end
function C:barraVida()
	local b = self.barra
	if not b then
		b = Instance.new("BillboardGui"); b.Name = "BarraVida"; b.Size = UDim2.fromOffset(170, 12); b.StudsOffset = Vector3.new(0, 16, 0)
		b.MaxDistance = 320; b.Enabled = false
		local fundo = Instance.new("Frame"); fundo.Name = "Fundo"; fundo.Size = UDim2.fromScale(1, 1); fundo.BorderSizePixel = 0
		fundo.BackgroundColor3 = Color3.fromRGB(25, 20, 20); fundo.BackgroundTransparency = 0.2; fundo.Parent = b
		local v = Instance.new("Frame"); v.Name = "V"; v.Size = UDim2.fromScale(1, 1); v.BorderSizePixel = 0; v.BackgroundColor3 = Color3.fromRGB(185, 45, 35); v.Parent = fundo
		b.Adornee = self.m.PrimaryPart; b.Parent = self.m.PrimaryPart; self.barra = b
	end
	local max = self.m:GetAttribute("VidaMax") or 1; local v = self.m:GetAttribute("Vida") or max
	local ud = self.m:GetAttribute("UltimoDano")
	b.Enabled = (ud ~= nil and workspace:GetServerTimeNow() - ud < 20) or self.m:GetAttribute("Incapacitado") == true
	b.Fundo.V.Size = UDim2.fromScale(math.clamp(v / max, 0, 1), 1)
end
function C:alvoNoAr(alvo)
	local r = raizDe(alvo); if not r then return false end
	local g = self.L:chaoEm(r.Position)
	return g ~= nil and r.Position.Y - g > self.cfg.alturaAlvoNoAr
end
function C:_Investigate(vivo)
	local inv = self.investigar; self.investigar = nil
	if not inv or not self:emPe(vivo) then return end
	local d = plano(inv.pos - self.L:pos())
	if d.Magnitude > 30 and plano(inv.pos - self.casa).Magnitude <= self.cfg.territorio then
		self.destino = inv.pos
		local ok = self:ir(inv.pos - d.Unit * 28, false, vivo, 14)
		if not ok or not vivo() then return end
	end
	self:encarar(inv.pos, vivo)
	self:definir("Investigate"); self:comportamento("Curiosidade", self.cfg.investigarTempo, vivo)   -- fareja, inclina a cabeca
end

-- ===== tarefas ================================================================================================
function C:_Idle(vivo)
	self:emPe(vivo)
	local semAmeaca = not self:maiorAmeaca()
	if semAmeaca and not self.dormente and self.observado and os.clock() - (self.ultRugidoT or -1e9) > INTERVALO_RUGIDO_TERRITORIAL
		and plano(self.L:pos() - self.casa).Magnitude < self.cfg.territorio * 0.6 then
		self.ultRugidoT = os.clock(); self:comportamento("RugidoTerritorial", 4.6, vivo); return     -- alguem observa de longe
	end
	self:comportamento("Idle", 6 + math.random() * 6, vivo)
end
function C:_Rest(vivo)
	if not self:emPe(vivo) then return end
	if self.T:ovoPresente() then
		local ok = self:irAoNinho(false, vivo, 40); if not ok or not vivo() then return end
		self:definir("Rest"); self:comportamento("ProtecaoNinho", 25 + math.random() * 15, vivo)
	else
		-- descanso acordado: senta (nobre, atento) ou deita, alternando para nao repetir sempre o mesmo
		self:comportamento(math.random() < 0.5 and "Sentado" or "Descanso", 20 + math.random() * 10, vivo)
	end
end
-- PATCH_IA_SONO_RITUAL (12/11, vida selvagem — lote 5): sono de animal do bioma. No ninho/toca: fareja o chao, da uma
-- volta no lugar (como animais antes de deitar), deita de frente para a saida (entrada da caverna ou fora do ninho),
-- fica alguns segundos deitado de olhos abertos e so entao adormece. A noite (HoraDoMundo < 6 ou > 19) dorme mais.
-- Ao acordar sozinho: Acordar -> Espreguicar. O despertar por ameaca (sono leve) fica no _Alert.
local Hora = require(game:GetService("ReplicatedStorage"):WaitForChild("HoraDoMundo")); local function eNoite() local h = Hora(); return h < 6 or h > 19 end
C.eNoite = eNoite
function C:_Sleep(vivo)
	local noNinho = plano(self.L:pos() - self.casa).Magnitude < 60
	if not (self.E.postura == "deitado" and noNinho) then
		if not self:emPe(vivo) then return end
		self:irAoNinho(false, vivo, 45); if not vivo() then return end
		self:definir("Sleep")
		local P = self.T.ninho:GetAttribute("Posto"); local noPosto = P ~= nil and plano(self.L:pos() - P).Magnitude < 8
		self.m:SetAttribute("AlvoOlhar", noPosto and self.casa or nil)                          -- no posto: olha para os ovos antes de deitar
		self:comportamento("InspecaoNinho", 2.5, vivo); self.m:SetAttribute("AlvoOlhar", nil); if not vivo() then return end           -- fareja o lugar
		local f = self.L:frente(); local p = self.L:pos()
		if noPosto then self:registrar("sono: deita no posto, ao lado do ninho") else
		local lado = math.random() < 0.5 and 1 or -1                                            -- uma volta no lugar, sempre no mesmo sentido
		for k = 1, 3 do
			local a = math.rad(120 * k) * lado
			self.L:virarPara(p + CFrame.Angles(0, a, 0):VectorToWorldSpace(f) * 20, vivo); if not vivo() then return end
		end
		local fora = plano(p - self.casa); local saida = self.entrada or (p + (fora.Magnitude > 1 and fora.Unit or f) * 30)
		if plano(saida - p).Magnitude > 2 then self:encarar(saida, vivo) end                    -- de frente para a saida
		self:registrar("sono: farejou, deu a volta, deita de frente para a saida")
		end
		self:comportamento("Descanso", 4 + math.random() * 2, vivo); if not vivo() then return end   -- deitado, olhos abertos
	end
	self:definir("Sleep")
	local dur = eNoite() and 90 or 45
	if self:comportamento("Sono", dur, vivo) then
		self.sono = 0
		self:comportamento("Despertar", 2.5, vivo); if not vivo() then return end
		self:comportamento("Espreguicar", 4, vivo)
	end
end
function C:_Sleep_antigo(vivo)
	if self.E.postura == "deitado" and plano(self.L:pos() - self.casa).Magnitude < 60 then
		self:definir("Sleep"); if self:comportamento("Sono", 45, vivo) then self.sono = 0; self:comportamento("Despertar", 5, vivo) end
		return
	end
	if not self:emPe(vivo) then return end
	self:irAoNinho(false, vivo, 45); if not vivo() then return end
	self:definir("Sleep"); if self:comportamento("Sono", 45, vivo) then self.sono = 0; self:comportamento("Despertar", 5, vivo) end
end
function C:_Wander(vivo)
	if not self:emPe(vivo) then return end
	local poi = self:poi("Observacao"); local alvo = (poi and self:pontoLivre(poi.Position)) and poi.Position or aleatorioNoTerritorio(self)
	self.destino = alvo
	local ok = self:ir(alvo, false, vivo, 14)
	if not ok or not vivo() then return end
	self:definir("Observation"); self:comportamento("Observacao", 6 + math.random() * 4, vivo)
end
function C:_Observation(vivo)
	self.ultimaObs = os.clock()
	local alvo = self.observado; self.observado = nil
	local r = raizDe(alvo); if not r then return end
	if not self:emPe(vivo) then return end
	if not self.L.noAr then self.L:virarPara(r.Position, vivo) end
	self:focar(alvo)
	self.nObs = (self.nObs or 0) + 1
	self:comportamento(self.nObs % 2 == 0 and "Curiosidade" or "Observacao", 6, vivo)
	self:focar(nil)
end
-- PATCH_IA_PATRULHA_MIRANTES (11/11, vida selvagem): patrulha entre pontos do HABITAT (Observacao/Poleiro dentro do
-- territorio, completados por pontos altos do relevo), sem repetir os ultimos; em cada ponto PARA num mirante: vira para
-- fora do ninho, fareja/observa e varre o entorno com a cabeca (AlvoOlhar esquerda/frente/direita). Pausa varia com o
-- contexto (poleiro/ponto alto = mais longa). Ponto ocupado, sem espaco para asas/cauda ou inalcancavel -> o proximo
-- (caminho alternativo). Chegada voando desacelera antes do pouso (Locomotor.chegadaSuave).
function C:espacoPouso(p)
	local op = OverlapParams.new(); op.FilterType = Enum.RaycastFilterType.Exclude; op.FilterDescendantsInstances = {self.m, workspace.Terrain}
	local g = self.L:chaoEm(p) or p.Y                              -- so o volume ACIMA do chao (asas/cauda), nao o proprio piso
	for _, parte in ipairs(workspace:GetPartBoundsInBox(CFrame.new(p.X, g + 13, p.Z), Vector3.new(28, 18, 28), op)) do
		if parte.CanCollide and parte.Transparency < 1 then return false end
	end
	return true
end
function C:pontosPatrulha()
	local l, terr = {}, self.cfg.territorio * 0.8                  -- dentro da borda (alem de 0,85 a IA ja pede ReturnHome)
	for _, tipo in ipairs({"Observacao", "Poleiro"}) do
		local _, ps = self:poi(tipo)
		for _, p in ipairs(ps or {}) do
			if plano(p.Position - self.casa).Magnitude <= terr then table.insert(l, {pos = p.Position, alto = tipo == "Poleiro", nome = p.Name}) end
		end
	end
	local gCasa = self.L:chaoEm(self.casa) or self.casa.Y
	local tent = 0
	while #l < 4 and tent < 4 do                                   -- completa com pontos altos do relevo (mirantes naturais)
		tent += 1
		local melhor, hm
		for _ = 1, 6 do
			local q = _pontoSorteado(self); local g = self.L:chaoEm(q)
			if g and (not hm or g > hm) then melhor, hm = Vector3.new(q.X, g, q.Z), g end
		end
		if melhor then table.insert(l, {pos = melhor, alto = hm > gCasa + 12, nome = "relevo"}) end
	end
	return l
end
function C:mirante(ponto, vivo)
	if not vivo() then return false end
	local fora = plano(self.L:pos() - self.casa); if fora.Magnitude < 5 then fora = self.L:frente() end
	self:encarar(self.L:pos() + fora.Unit * 40, vivo); if not vivo() then return false end
	self:definir("Patrol")
	self.L:soltar(); self.E:Mudar("Observacao")                    -- entrada Observar_Farejar -> laco Observar
	local dur = (ponto.alto and 9 or 5) + math.random() * 4
	if self.sono > 0.6 then dur *= 0.6 end                         -- cansado: pausas mais curtas
	local f = self.L:frente(); local olhar = {}
	for _, ang in ipairs(math.random() < 0.5 and {-50, 0, 50} or {50, 0, -50}) do
		table.insert(olhar, CFrame.Angles(0, math.rad(ang), 0):VectorToWorldSpace(f))
	end
	local cab = self.L:pos() + Vector3.new(0, 10, 0); local fim = os.clock() + dur; local i = 0
	while os.clock() < fim do
		if not vivo() then self.m:SetAttribute("AlvoOlhar", nil); return false end
		local k = math.min(#olhar, 1 + math.floor((1 - (fim - os.clock()) / dur) * #olhar))
		if k ~= i then i = k; self.m:SetAttribute("AlvoOlhar", cab + olhar[k] * 60 + Vector3.new(0, -4, 0)) end
		task.wait(0.1)
	end
	self.m:SetAttribute("AlvoOlhar", nil)
	return true
end
function C:_Patrol(vivo)
	if not self:emPe(vivo) then return end
	if not self.L:ceuLivre() then
		if not (self.entrada and self.L:irAPe(self.entrada, false, vivo, 14)) then self:_Wander(vivo); return end
	end
	local cand = self:pontosPatrulha(); self.ultimosMirantes = self.ultimosMirantes or {}
	local function recente(p) for _, q in ipairs(self.ultimosMirantes) do if plano(q - p).Magnitude < 30 then return true end end return false end
	local novos, velhos = {}, {}
	for _, c in ipairs(cand) do table.insert(recente(c.pos) and velhos or novos, c) end
	for i = #novos, 2, -1 do local j = math.random(i); novos[i], novos[j] = novos[j], novos[i] end
	for _, c in ipairs(velhos) do table.insert(novos, c) end      -- repetidos so no fim (alternativas)
	local alvoN, feitos = math.random(2, 3), 0
	for _, ponto in ipairs(novos) do
		if feitos >= alvoN or not vivo() then break end
		if not self:pontoLivre(ponto.pos) or not self:espacoPouso(ponto.pos) then
			self:registrar("patrulha: " .. ponto.nome .. " ocupado/sem espaco -> proximo ponto")
		else
			self:definir("Patrol"); self.destino = ponto.pos; self.L.chegadaSuave = true
			local ok, motivo = self:ir(ponto.pos, false, vivo, 12)
			self.L.chegadaSuave = false
			if not vivo() then return end
			if ok then
				feitos += 1; table.insert(self.ultimosMirantes, 1, ponto.pos); self.ultimosMirantes[5] = nil
				self:registrar(("patrulha: mirante %d (%s) em %s"):format(feitos, ponto.nome, tostring(Vector3.new(math.floor(ponto.pos.X), math.floor(ponto.pos.Y), math.floor(ponto.pos.Z)))))
				if not self:mirante(ponto, vivo) then return end
			else
				self:registrar("patrulha: " .. ponto.nome .. " inalcancavel (" .. tostring(motivo) .. ") -> proximo ponto")
			end
		end
	end
	if self.T:ovoPresente() and vivo() then self.L.chegadaSuave = true; self:irAoNinho(false, vivo, 40); self.L.chegadaSuave = false end
end
function C:_Patrol_antigo(vivo)          -- substituida (PATCH_IA_PATRULHA_MIRANTES)
	if not self:emPe(vivo) then return end
	if not self.L:ceuLivre() then
		if not (self.entrada and self.L:irAPe(self.entrada, false, vivo, 14)) then self:_Wander(vivo); return end
	end
	-- rota aerea: 3 pontos do territorio (preferindo poleiros) com trechos de planeio
	local rota = {}
	for i = 1, 3 do local pl = math.random() < 0.4 and self:poleiroLivre(); table.insert(rota, pl or aleatorioNoTerritorio(self)) end
	for i, ponto in ipairs(rota) do
		self:definir(i == 2 and "Glide" or "Fly"); self.L.planar = (i == 2); self.destino = ponto
		local ok = self.L:voarAte(ponto, false, vivo, 40)
		self.L.planar = false
		if not ok or not vivo() then return end
	end
	self:definir("Fly")
	local _, ps = self:poi("Poleiro")
	local pl = math.random() < 0.5 and self:poleiroLivre()
	local pouso = pl or (self.T:ovoPresente() and self.casa or aleatorioNoTerritorio(self)); self.destino = pouso
	if pouso == self.casa then self:irAoNinho(false, vivo, 40) else self:ir(pouso, false, vivo, 12) end
end
function C:_ReturnHome(vivo) if self:emPe(vivo) then self:irAoNinho(false, vivo, 60) end end
function C:_SearchWater_antigo(vivo)          -- substituida (PATCH_IA_MARGEM)
	if not self:emPe(vivo) then return end
	local poi = self:poi("Agua"); if not poi then return end
	local f = plano(poi.Position - self.L:pos()).Unit
	local ok = self:ir(poi.Position - f * self.L.distBoca, false, vivo, 8); if not ok or not vivo() then return end
	self.L:virarPara(poi.Position, vivo)
	self:definir("Drink"); if self:comportamento("BeberAgua", 9.5, vivo) then self.sede = 0 end
end
-- PATCH_IA_MARGEM: BEBER NA MARGEM — acha a agua real (voxels Water) perto do ponto, fica em terra firme de FRENTE
-- para a agua, boca na beira (antes parava no ponto vindo do lado do lago: cauda na agua, de costas para ela).
-- Sem agua perto do ponto: fonte inacessivel, registra e desiste (sem ficar tentando).
function C:margem(poi)
	self.margens = self.margens or {}
	if self.margens[poi] ~= nil then return self.margens[poi] or nil end
	local T = workspace.Terrain; local c = poi.Position; local achou
	for r = 4, 96, 6 do
		for k = 0, 23 do
			local a = k / 24 * 2 * math.pi
			local p = c + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
			local m = T:ReadVoxels(Region3.new(p - Vector3.new(2, 6, 2), p + Vector3.new(2, 14, 2)):ExpandToGrid(4), 4)
			for y = 1, m.Size.Y do if m[1][y][1] == Enum.Material.Water then achou = p; break end end
			if achou then break end
		end
		if achou then break end
	end
	self.margens[poi] = achou or false
	return achou
end
function C:_SearchWater(vivo)
	if not self:emPe(vivo) then return end
	local poi = self:poi("Agua"); if not poi then return end
	local agua = self:margem(poi)
	if not agua then self:registrar("agua inacessivel perto de " .. poi.Name); self.sede = 0.5; return end
	local w = plano(agua - poi.Position); w = w.Magnitude > 0.5 and w.Unit or plano(agua - self.L:pos()).Unit
	local beira = agua - w * 3                                         -- ultimo trecho seco antes da agua
	local destino = beira - w * (self.L.distBoca - 4)                  -- corpo em terra, boca na beira
	self.destino = destino
	local ok = self:ir(destino, false, vivo, 6); if not ok or not vivo() then return end
	self.L:virarPara(agua + w * 20, vivo)
	self:definir("Drink"); if self:comportamento("BeberAgua", 9.5, vivo) then self.sede = 0 end
end

-- PATCH_IA_CACA (12/11, vida selvagem — lote 6): CACA de animal do bioma. Presa = qualquer modelo com a tag "Presa" (a
-- especie/dieta do Sombrio NAO e oficial: o lote so cria o comportamento; quem e presa e decisao do usuario). Sem dano nem
-- loot: a presa recebe os atributos Abatida/Consumida e o sistema dela decide o resto. Etapas: chega a ~110 (pousa longe,
-- sem cair em cima), avista e congela olhando, ESPREITA em passo lento (clipe no mesmo ritmo), bote em corrida quando
-- chega a 40 ou a presa foge, mordida, come no lugar. Presa escapa (longe ou 7 s de corrida) -> desiste, pausa ofegante e
-- nao tenta caca por 60 s (vai a carcaca, se houver).
local function posPresa(m) local r = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart"); return r and r.Position end
function C:presaPerto()
	if os.clock() - (self.cacaFalhouT or -1e9) < 60 then return nil end
	local melhor, dm
	for _, m in ipairs(CollectionService:GetTagged("Presa")) do
		local p = m.Parent and not m:GetAttribute("Abatida") and posPresa(m)
		if p and plano(p - self.casa).Magnitude < self.cfg.territorio * 0.9 then
			local d = plano(p - self.L:pos()).Magnitude
			if not dm or d < dm then melhor, dm = m, d end
		end
	end
	return melhor
end
-- PATCH_IA_CACA_DESVIO: ponto de desvio ~24 studs a 50/75/100 graus da linha da presa, no lado preferido primeiro
function C:_desvioEspreita(p, ladoPref)
	local base = plano(p - self.L:pos()); if base.Magnitude < 1 then return nil end
	base = base.Unit; local direita = base:Cross(Vector3.yAxis).Unit
	local lados = ladoPref and { ladoPref, -ladoPref } or (math.random() < 0.5 and { 1, -1 } or { -1, 1 })
	for _, lado in ipairs(lados) do
		for _, ang in ipairs({ 50, 75, 100 }) do
			local a = math.rad(ang); local dir = base * math.cos(a) + direita * lado * math.sin(a)
			if self.L:podePassar(dir) then return { pos = self.L:pos() + dir * 24, lado = lado } end
		end
	end
	return nil
end
function C:_cacar(presa, vivo)
	self:definir("Hunt"); self:registrar("caca: presa " .. presa.Name)
	local function olhar() local p = posPresa(presa); self.m:SetAttribute("AlvoOlhar", p and p + Vector3.new(0, 1, 0) or nil); return p end
	local function fim(ok) self.L.fatorPasso = nil; self.m:SetAttribute("AlvoOlhar", nil); return ok end
	local p = olhar(); if not p then return fim(false) end
	-- 1) aproxima ate ~110 sem ser visto de cima (pousa/para longe)
	if plano(p - self.L:pos()).Magnitude > 130 then
		local d = plano(self.L:pos() - p).Unit
		local ok = self:ir(p + d * 110, false, vivo, 12); if not ok or not vivo() then return fim(false) end
	end
	if not self:emPe(vivo) then return fim(false) end
	-- 2) avista: encara e congela, olhando
	p = olhar(); if not p then return fim(false) end
	self:encarar(p, vivo); self:comportamento("Observacao", 1.8, vivo); olhar()
	-- 3) espreita: passo lento ate 40 (ou ate a presa fugir)
	p = olhar(); if not p then return fim(false) end
	local ultimaD = plano(p - self.L:pos()).Magnitude
	self.L.fatorPasso = 0.45; self:registrar("caca: espreita")
	local pAnt, tAnt = p, os.clock() - 0.3
	local desvios, ladoD = 0, nil
	while vivo() and presa.Parent do
		p = olhar(); if not p then break end
		local d = plano(p - self.L:pos()).Magnitude
		local velP = plano(p - pAnt).Magnitude / math.max(os.clock() - tAnt, 0.05); pAnt, tAnt = p, os.clock()
		if d <= 40 or presa:GetAttribute("Fugindo") or velP > 5 or d > ultimaD + 8 then break end     -- perto ou ela disparou
		ultimaD = math.min(ultimaD, d)
		local t0 = os.clock(); local seg = function() return vivo() and os.clock() - t0 < 0.3 end
		local ok, motivo = self.L:passoChao(p, false, seg, 39)
		if not ok and motivo ~= "cancelado" then
			-- PATCH_IA_CACA_DESVIO (12/11): arvore/rocha/rampa no caminho -> contorna pelo lado livre em passo lento (ate 4
			-- desvios, mantendo o mesmo lado para nao oscilar); so desiste se os dois lados estiverem fechados
			local alvoD = (motivo == "parede" or motivo == "rampa") and desvios < 4 and self:_desvioEspreita(p, ladoD)
			if not alvoD then
				self.cacaFalhouT = os.clock(); self:registrar("caca: espreita bloqueada (" .. tostring(motivo) .. ") -> desiste"); return fim(false)
			end
			desvios += 1; ladoD = alvoD.lado
			self:registrar(("caca: espreita contorna obstaculo (%s, lado %s)"):format(tostring(motivo), ladoD > 0 and "direito" or "esquerdo"))
			local segD = function() return vivo() and presa.Parent ~= nil and not presa:GetAttribute("Fugindo") end
			self.L:virarPara(alvoD.pos, segD)                              -- encara o lado livre antes (o teste de parede usa a frente)
			local okD, mD = self.L:passoChao(alvoD.pos, false, segD, 4)
			if not okD and mD ~= "cancelado" then
				self.cacaFalhouT = os.clock(); self:registrar("caca: desvio bloqueado (" .. tostring(mD) .. ") -> desiste"); return fim(false)
			end
			p = olhar(); if p then ultimaD = plano(p - self.L:pos()).Magnitude; pAnt, tAnt = p, os.clock() - 0.3 end
		end
	end
	self.L.fatorPasso = nil
	if not vivo() then return fim(false) end
	-- 4) bote: corrida curta acompanhando a presa
	self:definir("Hunt"); self:registrar("caca: bote"); local tB = os.clock(); local pegou = false; local desviosB = 0
	while vivo() and presa.Parent and os.clock() - tB < 7 do
		p = olhar(); if not p then break end
		local d = plano(p - self.L:pos()).Magnitude
		if d <= self.L.distBoca then pegou = true; break end                -- boca na presa (antes +4: mordia o ar)
		if d > 110 then break end
		local t0 = os.clock(); local seg = function() return vivo() and os.clock() - t0 < 0.25 end
		local ok, motivo = self.L:passoChao(p, true, seg, self.L.distBoca - 2)
		if not ok and motivo ~= "cancelado" then
			-- PATCH_IA_CACA_DESVIO: no bote contorna correndo (ate 2 vezes, mesmo lado da espreita), sem parar o relogio de 7 s
			local alvoD = (motivo == "parede" or motivo == "rampa") and desviosB < 2 and self:_desvioEspreita(p, ladoD)
			if not alvoD then self:registrar("caca: bote bloqueado (" .. tostring(motivo) .. ")"); break end
			desviosB += 1; ladoD = alvoD.lado
			self:registrar(("caca: bote contorna obstaculo (%s, lado %s)"):format(tostring(motivo), ladoD > 0 and "direito" or "esquerdo"))
			local segB = function() return vivo() and os.clock() - tB < 7 end
			self.L:virarPara(alvoD.pos, segB)
			local okD, mD = self.L:passoChao(alvoD.pos, true, segB, 6)
			if not okD and mD ~= "cancelado" then self:registrar("caca: bote bloqueado no desvio (" .. tostring(mD) .. ")"); break end
		end
	end
	if not vivo() then return fim(false) end
	if not pegou then
		self.cacaFalhouT = os.clock(); self:registrar("caca: presa escapou -> desiste")
		self.L:clipe("Parada", false); task.wait(0.6)
		self:comportamento("Observacao", 3, vivo)                     -- para, olha para onde ela foi
		return fim(false)
	end
	-- 5) mordida e refeicao no lugar
	self.L:clipe("Ataque_Mordida", false); presa:SetAttribute("Abatida", true); self:registrar("caca: mordida -> presa abatida")
	local tM = os.clock() + 1.3; while os.clock() < tM do if not vivo() then return fim(false) end; task.wait(0.1) end
	p = posPresa(presa); if p then self.L:virarPara(p, vivo) end
	self.m:SetAttribute("AlvoOlhar", nil)
	self:definir("Eat"); if self:comportamento("Alimentacao", 8.5, vivo) then self.fome = 0; presa:SetAttribute("Consumida", true) end
	return fim(true)
end
function C:_SearchFood(vivo)
	if not self:emPe(vivo) then return end
	local presa = self:presaPerto()
	if presa then self:_cacar(presa, vivo); return end
	local poi = self:poi("Comida"); if not poi then return end
	local f = plano(poi.Position - self.L:pos()).Unit
	local ok = self:ir(poi.Position - f * self.L.distBoca, false, vivo, 8); if not ok or not vivo() then return end
	self.L:virarPara(poi.Position, vivo)
	self:comportamento("Observacao", 2, vivo)                        -- avalia o ambiente antes de comer
	self:definir("Eat"); if self:comportamento("Alimentacao", 8.5, vivo) then self.fome = 0 end
end
function C:_Alert(vivo)
	local alvo, a = self:maiorAmeaca(); if not alvo then return end
	-- PATCH_IA_SONO_RITUAL: sono leve -> primeiro ERGUE a cabeca deitado (Deitado_Acordado) e olha o estimulo; so depois levanta
	if self.estadoAnterior == "Sleep" and self.E.postura == "deitado" then
		self:registrar("acordou com estimulo: ergue a cabeca deitado antes de levantar")
		self.L:soltar(); self.E:Mudar("Descanso"); self:focar(alvo)
		local fim = os.clock() + 1.5
		while os.clock() < fim do if not vivo() then return end; task.wait(0.1) end
	end
	if not self:emPe(vivo) then return end
	-- PATCH_IA_BEBER_INTERROMPE (11/11, vida selvagem): estava bebendo -> primeiro ERGUE a cabeca e firma os apoios no
	-- lugar (Reagir_Estimulo do estado Alerta, sem andar/girar) e so depois gira para a ameaca (antes: Beber -> Giro direto)
	if self.estadoAnterior == "Drink" and not self.L.noAr then
		self:registrar("interrompe o gole: ergue a cabeca e firma os apoios antes de girar")
		self.L:soltar(); self.E:Mudar("Alerta"); self:focar(alvo)
		local fim = os.clock() + 1.0
		while os.clock() < fim do if not vivo() then return end; task.wait(0.1) end
	end
	if self.L.noAr then
		if a.pessoal then self.L:pousar(vivo)                              -- alerta pessoal: pousa ali e encara
		else self:irAoNinho(false, vivo, 60); return end
	end
	self.L:virarPara(a.ultimaPos, vivo)
	self:focar(alvo)
	local estadoAlerta = a.pessoal and "Intimidacao" or "Alerta"
	self:comportamento(estadoAlerta, a.pessoal and 3.6 or 3, vivo)
	-- longe do ninho: aproxima-se andando para estar pronto (sem abandonar o alerta)
	-- alerta PESSOAL (alguem perto do dragao, fora do ninho): fica onde esta, encarando
	if not a.pessoal and plano(self.L:pos() - self.casa).Magnitude > self.cfg.vigilancia then
		if vivo() then self:definir("ReturnHome"); self:irAoNinho(false, vivo, 60) end
	end
	while vivo() and self:maiorAmeaca() do
		local alvo2, a2 = self:maiorAmeaca(); if a2 and a2.ultimaPos then self:encarar(a2.ultimaPos, vivo); self:focar(alvo2) end
		self:comportamento((a2 and a2.pessoal) and "Intimidacao" or "Alerta", 2, vivo)
	end
	self:focar(nil)
end
function C:_Recover(vivo)
	self.recuperado = true
	if not self:emPe(vivo) then return end
	self:irAoNinho(false, vivo, 40); if not vivo() then return end
	if self.T:ovoPresente() then self.m:SetAttribute("AlvoOlhar", self.casa); self:comportamento("InspecaoNinho", 6.5, vivo); self.m:SetAttribute("AlvoOlhar", nil)
	else self:comportamento("Observacao", 6, vivo) end              -- ovo coletado: nao finge que continua la
	self:comportamento("Alerta", 4, vivo)
	self:comportamento("RugidoTerritorial", 4.6, vivo); self.ultRugidoT = os.clock()      -- reafirma o territorio
	self:comportamento("Espreguicar", 5, vivo)
	self.aposConfronto = nil; self.recuperado = false
end
function C:_Incapacitated(vivo)
	if self.L.noAr then self.L:pousar(vivo, true) end
	self.L:soltar(); self.E:Mudar("Descanso")
	self.ameacas = {}                                                  -- derrotado: esquece o confronto
	local fimInc = os.clock() + self.cfg.tempoRecuperacao
	while vivo() and self.m:GetAttribute("Incapacitado") and os.clock() < fimInc do if self.m:GetAttribute("EstadoIA") ~= "Incapacitated" then self:definir("Incapacitated"); self.L:soltar(); self.E:Mudar("Descanso") end; task.wait(0.5) end
	if vivo() and self.m:GetAttribute("Incapacitado") then              -- recupera sozinho (metade da vida)
		self.m:SetAttribute("Incapacitado", nil); self.m:SetAttribute("Vida", math.floor((self.m:GetAttribute("VidaMax") or 600) * 0.5))
		self:registrar("recuperado da derrota")
	end
	if vivo() then self.aposConfronto = os.clock(); self.recuperado = false end
end

-- defesa do ninho, luta e cacada: modulo proprio (refeito em 26/12)
require(pasta:WaitForChild("Luta"))(C, {raizDe = raizDe, plano = plano, zonaSegura = zonaSegura, eImportante = eImportante, Alvos = Alvos, Territorio = Territorio, Estados = EstadosDragao,
	Nucleo = okN and type(Nucleo) == "table" and Nucleo or nil})
return C
