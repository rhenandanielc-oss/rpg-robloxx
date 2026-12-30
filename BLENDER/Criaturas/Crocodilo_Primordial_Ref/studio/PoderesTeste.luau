-- PoderesTeste (ModuleScript em ServerStorage.Crocodilo_Piloto) - PROTOTIPOS [PROPOSTA] dos 4 poderes historicos do
-- Crocodilo Primordial (Mordida de Agarrao, Giro Predatorio, Submersao, Cauda de Mare), SO NA ARENA DE TESTE.
-- Kit oficial, elemento, passiva e regra do agarrao PvP: PENDENTES. Tudo roda no SERVIDOR (alvo, alcance, estado,
-- efeitos e cancelamento); o agarrao so aceita bonecos com o atributo BonecoTeste. Um poder por vez (estado unico).
-- Saida limpa em: fim normal, cancelar(), alvo removido/morto, crocodilo removido. M.log guarda os eventos (evidencia).
local RS = game:GetService("RunService")
local PASTA = game.ServerStorage.Crocodilo_Piloto
-- 14/12 lote "Crocodilo no mapa": cada crocodilo do mapa usa a PROPRIA copia destes modulos (pasta com ObjectValue "Raiz" =
-- pasta do crocodilo no workspace, com Crocodilo_Primordial e Arena). Sem "Raiz" = o crocodilo de teste (Teste_Crocodilo), como antes.
-- Os dados (Animacoes, Adaptador) continuam em Crocodilo_Piloto. RETORNO: studio/versao_antes_mapa_1412/.
local MODS = script.Parent:FindFirstChild("Raiz") and script.Parent or PASTA
local RAIZ = MODS ~= PASTA and MODS.Raiz.Value or workspace.Teste_Crocodilo
local CFG = require(MODS.ConfigPoderes_Teste)
-- 20/11 KIT OFICIAL (usuario): elemento unico AGUA. Dano das 4 ativas = dano de Agua (marcado no alvo para o sistema de
-- vantagem/fraqueza elemental, que ainda nao existe: so registra). Finalizacao e ataques basicos continuam fisicos.
local M = {log = {}}
local function ferir(alvo, valor, poder)
	local h = alvo and M.humDe(alvo); if not h then return end
	alvo:SetAttribute("UltimoDanoElemento", CFG.Elemento or "Fisico"); alvo:SetAttribute("UltimoDanoPoder", poder)
	local antes = h.Health
	if CFG.Guarda then valor *= CFG.Guarda end              -- 26/12: guarda do ninho bate mais forte
	if CFG.Idade then valor *= CFG.Idade.dano end            -- 20/12 lote "Idades no jogo": forca da idade
	h:TakeDamage(valor)
	M.aposFerir(alvo, antes, h, poder)                        -- 20/12 lote Completo: avisos (dono atacado, quem foi derrotado)
end
local T = require(MODS.TestePlayCrocodilo)
local modelo = RAIZ.Crocodilo_Primordial
if MODS ~= PASTA then modelo.AncestryChanged:Connect(function() if not modelo:IsDescendantOf(game) and M.encerrar then M.encerrar() end end) end   -- 20/12: selvagem ou do jogador apagado no meio de uma acao = tudo para
-- 14/12 lote mapa: alvos = os da Arena; com o atributo AlvoJogadores na raiz, tambem os jogadores (selvagem no mapa)
local Players_A = game:GetService("Players")
local function alvosDe()
	local ar = RAIZ:FindFirstChild("Arena"); local l = ar and ar:GetChildren() or {}
	local pvp = MODS ~= PASTA and (modelo:GetAttribute("DonoUserId") or 0) ~= 0 and workspace:GetAttribute("PvPAtivo") == true
	if RAIZ:GetAttribute("AlvoJogadores") or pvp then
		for _, p in ipairs(Players_A:GetPlayers()) do local c = p.Character; if c and c.Parent and (not pvp or M.podeAtacar(c)) then table.insert(l, c) end end
	end
	if MODS ~= PASTA then for _, a in ipairs(M.animaisPerto()) do if a.Parent and M.podeAtacar(a) then table.insert(l, a) end end end
	return l
end
M.alvos = alvosDe
M.raiz = RAIZ
-- ================================================================ 20/12 lote "Crocodilo completo": ANIMAIS DE OUTROS SISTEMAS (regra 19)
-- Contrato comum (o mesmo do kit do Lobo): Model sem Humanoid com Criatura = true (ou GuardiaoNinho), Vida/VidaMax, Especie, DonoUserId
-- e, se tiver, BindableFunction ReceberDano(valor, elemento, modeloQueBateu). O corpo desses animais e do script deles: o crocodilo so
-- causa dano (nao prende na boca, nao empurra, nao derruba, nao come). Vale so no mapa (pasta com "Raiz"); no teste nada muda.
-- Quem pode ser atacado: M.podeAtacar. Quem foi derrotado por crocodilo de jogador: ServerStorage.Crocodilo_Derrotou:Fire(userId, modelo, info).
do
	local CSa = game:GetService("CollectionService"); local SSa = game:GetService("ServerStorage")
	function M.ehAnimal(a)
		return typeof(a) == "Instance" and a:IsA("Model") and not a:FindFirstChildOfClass("Humanoid") and (a:GetAttribute("Criatura") == true or a:GetAttribute("GuardiaoNinho") == true)
	end
	local function num(a, k) local v = a:GetAttribute(k); return type(v) == "number" and v or nil end
	local Nucleo
	local function danoAnimal(a, v)
		local fn = a:FindFirstChild("ReceberDano")
		if fn and fn:IsA("BindableFunction") then local ok, e = pcall(fn.Invoke, fn, v, CFG.Elemento, modelo); if not ok then warn("[PoderesTeste] ReceberDano de " .. a.Name .. ": " .. tostring(e)) end; return end
		if Nucleo == nil then                                     -- nucleo de combate do jogo (dragoes/guardioes), se existir no place
			local cd = game:GetService("ServerScriptService"):FindFirstChild("Combate_Dragao"); local md = cd and cd:FindFirstChild("Nucleo")
			local ok, n = pcall(function() return md and require(md) end); Nucleo = ok and type(n) == "table" and n or false
		end
		if Nucleo and Nucleo.ferir then pcall(Nucleo.ferir, modelo, a, v, nil, "Crocodilo", "moderado"); return end
		if a:GetAttribute("Criatura") then a:SetAttribute("Vida", math.max(0, (num(a, "Vida") or num(a, "VidaMax") or 1) - v)) end
	end
	local proxy = setmetatable({}, {__mode = "k"})
	function M.humDe(a)                                         -- Humanoid do alvo, ou um equivalente de vida para os animais sem Humanoid
		if not a then return nil end
		local h = a:FindFirstChildOfClass("Humanoid"); if h then return h end
		if not M.ehAnimal(a) then return nil end
		local p = proxy[a]
		if not p then
			p = setmetatable({}, {__newindex = function() end, __index = function(_, k)
				if k == "Health" then return (a:GetAttribute("Incapacitado") or a:GetAttribute("Estado") == "Morto") and 0 or num(a, "Vida") or num(a, "VidaMax") or 1
				elseif k == "MaxHealth" then return math.max(num(a, "VidaMax") or num(a, "Vida") or 1, 1)
				elseif k == "TakeDamage" then return function(_, v) danoAnimal(a, v) end
				elseif k == "WalkSpeed" then return 0 end
			end})
			proxy[a] = p
		end
		return p
	end
	local function zonaSegura(pos)
		for _, z in ipairs(CSa:GetTagged("ZonaSegura")) do
			if z:IsA("BasePart") then local p, s = z.CFrame:PointToObjectSpace(pos), z.Size / 2; if math.abs(p.X) <= s.X and math.abs(p.Y) <= s.Y and math.abs(p.Z) <= s.Z then return true end end
		end
		return false
	end
	M.emZonaSegura = zonaSegura
	function M.podeAtacar(a)
		if a == modelo then return false end
		local dono, dA = modelo:GetAttribute("DonoUserId") or 0, num(a, "DonoUserId") or 0
		local plr = Players_A:GetPlayerFromCharacter(a)
		if dono == 0 then if a:GetAttribute("Especie") == "CrocodiloPrimordial" and dA == 0 then return false end   -- selvagens da mesma especie
		else
			if dA == dono or a:GetAttribute("AliadoDe") == dono or (plr and plr.UserId == dono) then return false end
			if (plr or dA ~= 0) and workspace:GetAttribute("PvPAtivo") ~= true then return false end
		end
		return not zonaSegura(a:GetPivot().Position)
	end
	local lista, tLista = {}, -9
	function M.animaisPerto()
		if os.clock() - tLista < 0.6 then return lista end
		tLista = os.clock(); lista = {}; local visto = {[modelo] = true}; local pos = modelo:GetPivot().Position
		for _, x in ipairs(CSa:GetTagged("CrocodiloPrimordial")) do
			if not visto[x] and x:IsDescendantOf(workspace) and (x:GetPivot().Position - pos).Magnitude < 130 then visto[x] = true; table.insert(lista, x) end
		end
		local op = OverlapParams.new(); op.FilterType = Enum.RaycastFilterType.Exclude; op.FilterDescendantsInstances = {RAIZ, workspace.Terrain}
		for _, pt in ipairs(workspace:GetPartBoundsInRadius(pos, 75, op)) do
			local m = pt:FindFirstAncestorOfClass("Model")
			while m and not visto[m] do
				if M.ehAnimal(m) or (m:GetAttribute("Especie") and m:FindFirstChildOfClass("Humanoid")) then visto[m] = true; table.insert(lista, m); break end
				m = m:FindFirstAncestorOfClass("Model")
			end
		end
		return lista
	end
	local function evento(nome) local e = SSa:FindFirstChild(nome) or Instance.new("BindableEvent"); e.Name = nome; e.Parent = SSa; return e end
	local tAviso, embosc = {}, setmetatable({}, {__mode = "k"})
	function M.aposFerir(a, antes, h, poder)
		if MODS == PASTA then return end
		local plr = Players_A:GetPlayerFromCharacter(a); local t = os.clock()
		if plr and t - (tAviso[plr] or -9) > 1 then                 -- o animal deste jogador defende o dono (regra 19)
			tAviso[plr] = t; evento("Crocodilo_DonoAtacado"):Fire(plr, modelo)
			local lo = SSa:FindFirstChild("Lobo_DonoAtacado"); if lo then lo:Fire(plr, modelo) end
		end
		local dono = modelo:GetAttribute("DonoUserId") or 0; if dono == 0 then return end
		if poder == "Emboscada" or (M.emergiuHa and M.emergiuHa() < 6) then      -- emboscada: golpe saindo da agua; vale por 15 s
			local s = M.medirAgua and M.medirAgua(a:GetPivot().Position); if s or M.estado().naAgua then embosc[a] = t end
		end
		if antes > 0 and h.Health <= 0 then
			evento("Crocodilo_Derrotou"):Fire(dono, a, {especie = a:GetAttribute("Especie"), selvagem = (num(a, "DonoUserId") or 0) == 0, jogador = plr ~= nil,
				emboscada = embosc[a] ~= nil and t - embosc[a] <= 15})
		end
	end
	function M.contrato()                                       -- o que o crocodilo mostra aos outros animais (pedido pelo mapa e pelo crocodilo de jogador)
		local m = modelo; if m:FindFirstChild("ReceberDano") then return end
		m:SetAttribute("Criatura", true); m:SetAttribute("VidaMax", CFG.Escamas.vida)
		local function esp() m:SetAttribute("Vida", math.max(0, m:GetAttribute("VidaTeste") or CFG.Escamas.vida)) end
		m:GetAttributeChangedSignal("VidaTeste"):Connect(esp); esp()
		local fn = Instance.new("BindableFunction"); fn.Name = "ReceberDano"
		fn.OnInvoke = function(valor, _, fonte)
			if type(valor) ~= "number" or valor ~= valor or valor <= 0 or m:GetAttribute("Incapacitado") then return 0, "invalido" end
			if M.emZonaSegura(m:GetPivot().Position) then return 0, "zona segura" end
			local q = typeof(fonte) == "Instance" and fonte:IsA("Model") and fonte or nil
			if q then local dono = num(m, "DonoUserId") or 0; local dq = num(q, "DonoUserId") or 0; local pq = Players_A:GetPlayerFromCharacter(q); if pq then dq = pq.UserId end
				if dono ~= 0 and (dq == dono or (dq ~= 0 and workspace:GetAttribute("PvPAtivo") ~= true)) then return 0, "PvP desligado" end end
			evento("Crocodilo_Ferido"):Fire(m, q)                     -- quem bateu (credito da pele: PelesArmaduras)
			local f = M.receberGolpe(valor, q and q:GetPivot().Position or (m:GetPivot() * CFrame.new(0, 0, -8)).Position, true, {agressor = q, de = q and q.Name or nil})
			return f, "acertou"
		end
		fn.Parent = m
	end
end
local PIVO0 = modelo:GetPivot()
local BASE = PIVO0                     -- P4: posicao/altura de repouso atual (M.posicionar e o fim da Submersao mudam)
local RepS = game:GetService("ReplicatedStorage")
local PAI_FX = MODS ~= PASTA and RAIZ or RepS             -- 14/12 lote mapa: crocodilo do mapa tem o seu Crocodilo_FX na propria pasta (o cliente sabe de quem e)
local FX = PAI_FX:FindFirstChild("Crocodilo_FX") or Instance.new("RemoteEvent")      -- efeitos SO visuais no cliente
FX.Name = "Crocodilo_FX"; FX.Parent = PAI_FX
local AVISO = RepS:FindFirstChild("Crocodilo_SoltarAliado") or Instance.new("RemoteEvent")   -- 19/11: opcao "Soltar aliado" (cliente mostra o botao)
AVISO.Name = "Crocodilo_SoltarAliado"; AVISO.Parent = RepS
local function fx(tipo, ...) if tipo == "recusa" and M.IA and M.IA.ia.meuPoder then return end FX:FireAllClients(tipo, ...) end   -- 21/12: o aviso vermelho e so para quem comanda (a IA tentando sozinha nao avisa)
local est = {poder = nil, alvo = nil, cons = {}, gen = 0, t0 = 0}
local avisarAliados                                          -- (definida na secao Soltar aliado)

-- 21/12 lote rpg_roblox: no jogo nao escreve no registro (so no place de teste ou com workspace.CrocodiloLog = true); M.log guarda os ultimos 400
local function mostrar(s) if workspace:GetAttribute("CrocodiloLog") or workspace:FindFirstChild("Teste_Crocodilo") then print("[PoderesTeste] " .. s) end end
local function log(...)
	local s = string.format("%.2f ", os.clock() - est.t0) .. string.format(...)
	table.insert(M.log, s); if #M.log > 400 then table.remove(M.log, 1) end; mostrar(s)
end
local function osso(n) return modelo:FindFirstChild(n, true) end
local function limparCons() for _, c in ipairs(est.cons) do c:Disconnect() end; est.cons = {} end
local function alvoValido(a)
	if not a or not a.Parent or not a:IsDescendantOf(workspace) then return false end
	if a:GetAttribute("Incapacitado") then return false end   -- 11/12 lote Morte: caido sem vida, ninguem ataca
	if CFG.SoBonecos and not a:GetAttribute("BonecoTeste") then return false end
	if est.iaFiltro and not est.iaFiltro(a) then return false end  -- 10/12 regra 19: golpe da IA so em quem ela pode atacar
	local h = M.humDe(a); return h ~= nil and h.Health > 0
end
-- 16/11 (P3): o pivo do crocodilo muda de altura sempre por transicao suave (antes: PivotTo direto = salto de 2,4)
local function moverPivo(destino, dur)
	est.mov = (est.mov or 0) + 1; local tok = est.mov
	if dur <= 0 or not modelo:IsDescendantOf(workspace) then modelo:PivotTo(destino); return end
	local ini = modelo:GetPivot(); local t0 = os.clock()
	task.spawn(function()
		while est.mov == tok do
			local u = math.min(1, (os.clock() - t0) / dur); u = u * u * (3 - 2 * u)
			modelo:PivotTo(ini:Lerp(destino, u))
			if u >= 1 then break end
			RS.Heartbeat:Wait()
		end
	end)
end
-- 21/12 lote "Colisao e chacoalhao": os poderes que levam o corpo para a frente (ajuste do Agarrao, nadar depois do bote, travessia
-- da Submersao) tambem nao entram em arvore/pedra/objeto solido. Chamado logo depois do passo: se a malha do corpo ficou dentro de
-- algo solido (nao terreno, nao animal, nao pessoa), o passo e desfeito. RETORNO: SOLIDO.ligado = false.
local SOLIDO = {ligado = true}
local solidoP = OverlapParams.new(); solidoP.FilterType = Enum.RaycastFilterType.Exclude; solidoP.RespectCanCollide = true
local function entrouSolido(cfAntes)                   -- true = desfez o passo (voltou para cfAntes)
	if not SOLIDO.ligado or not cfAntes then return false end
	local corpo = modelo:FindFirstChild("Crocodilo_Corpo"); if not corpo then return false end
	solidoP.FilterDescendantsInstances = {modelo, workspace.Terrain}
	local cf = modelo:GetPivot()
	local temSolido = #workspace:GetPartBoundsInRadius(cf.Position, 20 * (modelo:GetAttribute("Escala") or 1), solidoP) > 0
	for _, x in ipairs(temSolido and workspace:GetPartsInPart(corpo, solidoP) or {}) do
		local mo = x:FindFirstAncestorOfClass("Model")
		local vivo = mo and (mo:GetAttribute("Criatura") ~= nil or mo:FindFirstChildOfClass("Humanoid") ~= nil or mo:FindFirstAncestorOfClass("Model") and mo:FindFirstAncestorOfClass("Model"):GetAttribute("Criatura") ~= nil)
		if not vivo and not (x.Parent and x.Parent:IsA("Folder") and string.sub(x.Parent.Name, 1, 6) == "Fauna_") then
			modelo:PivotTo(cfAntes); return true
		end
	end
	-- outros crocodilos tambem sao corpo solido para o poder (menos o alvo do golpe); quem ja estava encostado pode sair
	local pasta = modelo.Parent and modelo.Parent.Parent
	if pasta and pasta.Name == "Fauna_CrocodiloPrimordial" then
		local alvoM = est.alvo or est.presa; local lst = {}
		for _, r in ipairs(pasta:GetChildren()) do
			local m = r:FindFirstChild("Crocodilo_Primordial"); local c = m and m ~= modelo and m:FindFirstChild("Crocodilo_Corpo")
			if c and m ~= alvoM and r ~= alvoM and not m:GetAttribute("Incapacitado") and ((m:GetPivot().Position - cf.Position) * Vector3.new(1, 0, 1)).Magnitude < 40 then table.insert(lst, c) end
		end
		if #lst > 0 then
			local op = OverlapParams.new(); op.FilterType = Enum.RaycastFilterType.Include; op.FilterDescendantsInstances = lst
			if #workspace:GetPartsInPart(corpo, op) > 0 then
				modelo:PivotTo(cfAntes); local antes = #workspace:GetPartsInPart(corpo, op) > 0
				if antes then modelo:PivotTo(cf); return false end
				return true
			end
		end
	end
	return false
end
-- ================================================================ P4: agua REAL (Terrain Water) medida no servidor
-- superficie = 1o impacto com agua; fundo = 1o solido ignorando a agua. A placa Agua_Teste (vidro) nao conta como agua.
-- 26/11: medicoes de agua/chao ignoram o proprio crocodilo, as presas de teste, a SELA e TODOS os personagens de jogador
-- (o raio da agua batia no chapeu do cavaleiro, 4-5 studs a frente do pivo: Emboscada recusada como "margem ingreme" e
-- Submersao montada parando cedo por "fundo acaba a frente")
-- 14/12 usuario: "um crocodilo nao deve subir em cima do outro": os raios de chao/agua acertavam as costas do VIZINHO (outro
-- crocodilo) e ele virava "chao". Agora as medicoes ignoram todos os outros crocodilos (etiqueta + o de teste).
local CS_COL = game:GetService("CollectionService")
local function outrosCrocs(l)
	for _, x in ipairs(CS_COL:GetTagged("CrocodiloPrimordial")) do if x ~= modelo then table.insert(l, x) end end
	local t = workspace:FindFirstChild("Teste_Crocodilo"); local tm = t and t:FindFirstChild("Crocodilo_Primordial")
	if tm and tm ~= modelo then table.insert(l, tm) end
	return l
end
local function ignorarMedicao(...)
	local l = outrosCrocs({modelo, RAIZ:FindFirstChild("Arena"), RAIZ:FindFirstChild("Crocodilo_Sela"), RAIZ:FindFirstChild("Cavaleiro_Teste")})
	for _, pl in ipairs(game:GetService("Players"):GetPlayers()) do if pl.Character then table.insert(l, pl.Character) end end
	for _, x in ipairs({...}) do table.insert(l, x) end
	if MODS ~= PASTA then for _, x in ipairs(M.animaisPerto()) do table.insert(l, x) end end   -- 20/12: costas de animal nao sao chao
	return l
end
local function medirAgua(pos)
	local p = RaycastParams.new(); p.FilterType = Enum.RaycastFilterType.Exclude; p.RespectCanCollide = true   -- 21/12: peca sem colisao (galho, raiz e copa das arvores do Pantano) nao e chao nem esconde a agua: o crocodilo subia na copa ao atacar
	p.FilterDescendantsInstances = ignorarMedicao()
	local o = Vector3.new(pos.X, pos.Y + 60, pos.Z); local d = Vector3.new(0, -240, 0)
	local r1 = workspace:Raycast(o, d, p); p.IgnoreWater = true; local r2 = workspace:Raycast(o, d, p)
	if MODS ~= PASTA and r2 and r2.Instance ~= workspace.Terrain and r2.Position.Y > pos.Y + 6 then
		-- 20/12 lote Completo: copa de arvore, raiz ou telhado por cima nao e chao nem esconde a agua: mede de novo logo acima do terreno
		local q = RaycastParams.new(); q.FilterType = Enum.RaycastFilterType.Include; q.FilterDescendantsInstances = {workspace.Terrain}
		local t = workspace:Raycast(o, d, q)
		if t then
			o = Vector3.new(pos.X, math.min(math.max(pos.Y, t.Position.Y) + 8, o.Y), pos.Z)
			r2 = workspace:Raycast(o, d, p); p.IgnoreWater = false; r1 = workspace:Raycast(o, d, p)
		end
	end
	local fundo = r2 and r2.Position.Y or -math.huge
	if r1 and r1.Material == Enum.Material.Water then return r1.Position.Y, fundo end
	return nil, fundo
end
M.medirAgua = medirAgua
local C_ = CFG.Corpo
local ESC = 1                                                  -- 20/12 lote "Crescer devagar": Adulto (sem CFG.Idade) crescido = medidas de base x ESC
local function montado() return modelo:GetAttribute("Montado") == true end      -- P4b: com cavaleiro afunda mais
local function extraMont() return 0 end                      -- 23/11: montado = mergulho RASO (ySubmerso), nao afunda mais
local function profMin() return C_.topo + CFG.Submersao.folga_topo + extraMont() + CFG.Submersao.folga_fundo end
-- 28/11 usuario "reduzir": a Submersao RASA montada so afunda 0,8 abaixo do nado -> precisa da altura dos olhos - nado +
-- 0,8 + folga do fundo (5,0 - 0,4 + 0,8 + 1,0 = 6,4), nao dos 10,7 do mergulho completo. A Emboscada continua com profMin().
local function profMinSub()
	if montado() then return C_.olhos - CFG.Montaria.nado_extra + CFG.Submersao.raso_montado + CFG.Submersao.folga_fundo end
	return profMin()
end
local function yEspreita(sup) return sup - C_.olhos + C_.pivo end            -- olhos/narinas na superficie
-- 10/12 usuario ("no fim da Emboscada ele fica nadando fora da agua"): so NADA onde a agua cobre ate os olhos (mesmo criterio
-- do pouso e da montaria); no raso o corpo esta apoiado no chao = Repouso. RETORNO: CFG.GiroEmboscada.pose_terra = false.
local function nadaEm(pos) local s, f = medirAgua(pos); return s ~= nil and (s - f) >= C_.olhos end
function M.clipeLivre()                                      -- 10/12: repouso sem cavaleiro = pose de nado so onde ele nada (so o visual; est.naAgua segue nas regras)
	local nada = est.naAgua; if CFG.GiroEmboscada.pose_terra ~= false then nada = nadaEm(BASE.Position) end
	return nada and "Crocodilo_Espreita" or "Crocodilo_Repouso"
end
function M.apoiado(cf)                                       -- 10/12: o mesmo lugar e rumo, com as 4 patas no chao
	if not (M.apoioTerreno and M.alturaPivo) then return cf end
	local _, yw = cf:ToOrientation(); local _, pt, rl, h = M.apoioTerreno(cf.Position, yw)
	return h and CFrame.new(cf.X, M.alturaPivo(h, pt), cf.Z) * CFrame.fromOrientation(pt, yw, rl) or cf
end
local function ySubmerso(sup)
	-- 23/11 usuario "mergulho raso": com cavaleiro, afunda so ate olhos/costas na linha da agua (cavaleiro com tronco e cabeca fora)
	if montado() then
		-- 10/12 (usuario: jogador escondido na Submersao): afunda `fundo_montado`; onde o fundo nao deixa, o quanto couber (a
		-- profundidade minima para usar o poder continua a mesma). RETORNO: CFG.Submersao.fundo_montado = nil
		local y0 = yEspreita(sup) + CFG.Montaria.nado_extra; local y = y0 - CFG.Submersao.raso_montado
		local fm = CFG.Submersao.fundo_montado
		if fm then local s, f = medirAgua(modelo:GetPivot().Position)
			if s then y = math.min(y, math.max(y0 - fm, f + C_.pivo + CFG.Submersao.folga_fundo)) end end
		return y
	end
	return sup - CFG.Submersao.folga_topo - extraMont() - C_.topo + C_.pivo
end
-- P4b: presa a frente (so bonecos de teste): distancia da cabeca e angulo com a direcao do crocodilo
local function presaAFrente(cf)
	if est.semBote then return nil, CFG.Submersao.deteccao end    -- 10/12 IA: fugindo para a agua nao da o bote
	local cab = cf.Position + cf.LookVector * C_.cabeca
	local melhor, dm = nil, CFG.Submersao.deteccao; local T0 = M.alvoDaMira and M.alvoDaMira()   -- 29/12
	for _, a in ipairs(alvosDe()) do
		if (a:GetAttribute("BonecoTeste") or (MODS ~= PASTA and (M.ehAnimal(a) or (modelo:GetAttribute("DonoUserId") or 0) ~= 0))) and a.Parent and M.humDe(a) and M.humDe(a).Health > 0 and (not est.iaFiltro or est.iaFiltro(a)) then
			local c = (a:FindFirstChild("HumanoidRootPart") or a.PrimaryPart); local v = c and (c.Position - cab)
			if v then
				local plano = Vector3.new(v.X, 0, v.Z)
				local ang = plano.Magnitude > 0.1 and math.deg(math.acos(math.clamp(plano.Unit:Dot(Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z).Unit), -1, 1))) or 0
				if a == T0 and plano.Magnitude <= CFG.Submersao.deteccao and ang <= CFG.Submersao.cone then return a, plano.Magnitude end
				if plano.Magnitude <= dm and ang <= CFG.Submersao.cone then melhor, dm = a, plano.Magnitude end
			end
		end
	end
	return melhor, dm
end
local function naAltura(cf, y) return CFrame.new(cf.X, y, cf.Z) * cf.Rotation end
local function centro(a) local r = a:FindFirstChild("HumanoidRootPart") or a.PrimaryPart; return r and r.Position or (M.ehAnimal(a) and a:GetPivot().Position or nil) end

-- O2 (19/11): o SERVIDOR diz para onde os olhos olham (atributo AlvoOlhar, Vector3; nil = o cliente escolhe sozinho).
-- So visual: o OlhosCrocodilo_Cliente gira os globos. Atualiza a 10 Hz (nao a cada quadro) para poupar rede.
-- Emboscada = presa detectada; Agarrao = alvo ate o contato e o alvo preso; Giro = alvo preso; Giro de Emboscada = pouso.
local function olharPara(p) modelo:SetAttribute("AlvoOlhar", p) end
local function seguirOlhar(g, fonte)                   -- fonte() -> Vector3 ou nil; para sozinho no fim do poder
	local acum = 1
	olharPara(fonte())
	table.insert(est.cons, RS.Heartbeat:Connect(function(dt)
		if est.gen ~= g then return end
		acum += dt; if acum < 0.1 then return end; acum = 0
		olharPara(fonte())
	end))
end
local function olharAlvo(a) return function() local p = a and a.Parent and centro(a); return p and p + Vector3.new(0, 1, 0) end end

-- 20/11 HITBOX DE CONTATO (regra passada ao Lobo, adotada aqui): corpo do alvo = capsulas osso->pai (sem cauda/olhos/raiz);
-- sem ossos = caixa das partes visiveis. A distancia de um golpe e da PONTA DOS DENTES (ou da cauda) ate a SUPERFICIE.
local HB = CFG.Hitbox
local cacheCorpo = setmetatable({}, {__mode = "k"})
local function ignorarOsso(n) for _, k in ipairs(HB.ignorarOssos) do if n:find(k) then return true end end return false end
local function corpoDe(m)
	local c = cacheCorpo[m]; if c ~= nil then return c or nil end
	local segs, tem = {}, false
	local _, sz = m:GetBoundingBox(); local r = math.min(sz.X, sz.Y, sz.Z) * HB.raioGenerico
	for _, b in ipairs(m:GetDescendants()) do
		if b:IsA("Bone") then tem = true
			local pai = b.Parent
			if pai and pai:IsA("Bone") and not ignorarOsso(b.Name) and not ignorarOsso(pai.Name) then table.insert(segs, {pai, b, r}) end
		end
	end
	if not tem or #segs == 0 then cacheCorpo[m] = false; return nil end
	cacheCorpo[m] = segs; return segs
end
local function pontoSegm(p, a, b) local ab = b - a; local t = math.clamp((p - a):Dot(ab) / math.max(ab:Dot(ab), 1e-6), 0, 1); return a + ab * t end
local function contatoCorpo(alvo, p)                       -- distancia do ponto p a superficie do corpo do alvo
	local segs = corpoDe(alvo); local md = math.huge
	if segs then
		for _, sg in ipairs(segs) do
			local q = pontoSegm(p, sg[1].TransformedWorldCFrame.Position, sg[2].TransformedWorldCFrame.Position)
			md = math.min(md, (p - q).Magnitude - sg[3])
		end
		return math.max(0, md)
	end
	for _, pt in ipairs(alvo:GetDescendants()) do
		if pt:IsA("BasePart") and pt.Transparency < 1 then
			local l = pt.CFrame:PointToObjectSpace(p); local h = pt.Size / 2
			local q = pt.CFrame:PointToWorldSpace(Vector3.new(math.clamp(l.X, -h.X, h.X), math.clamp(l.Y, -h.Y, h.Y), math.clamp(l.Z, -h.Z, h.Z)))
			md = math.min(md, (p - q).Magnitude)
		end
	end
	return md
end
M.contatoCorpo = contatoCorpo

-- Agarrao PvP (19/11, numeros APROVADOS, A TESTAR). Boneco com atributo PvP=true simula a criatura de um jogador;
-- atributo Porte = pequeno/medio/grande/colossal. Imunidade e reducao de controle ficam em atributos do alvo (tempo do servidor).
local function agora() return workspace:GetServerTimeNow() end
local function ehPvP(a) return a ~= nil and a:GetAttribute("PvP") == true end
local function forcaIdade() return CFG.AgarraoPvP.forca_idade[modelo:GetAttribute("Idade") or "Adulto"] or 1 end
local function fatorControle(a) local t = a:GetAttribute("ControleReduzidoAte"); return (t and agora() < t) and CFG.AgarraoPvP.reduz or 1 end
-- Vitima montada (usuario 19/11): antes da mordida o CAVALEIRO PULA rapidamente e nao e agarrado; depois conta como aliado.
-- Convencao de teste: ObjectValue "Cavaleiro" dentro da montaria aponta o cavaleiro. Destino (usuario 19/11, "pular mais perto"):
-- AO LADO da cabeca do crocodilo, do lado em que o cavaleiro esta, para ja cair no alcance de bater (aliado).
local function pularCavaleiro(g, montaria, cav)
	local P = CFG.AgarraoPvP
	task.delay(P.pulo_atraso, function()
		if est.gen ~= g or not cav.Parent then return end
		local ov = montaria:FindFirstChild("Cavaleiro"); if ov then ov:Destroy() end
		est.cavaleiro = cav                                   -- o cavaleiro que pulou e aliado da montaria
		for _, w in ipairs(cav:GetDescendants()) do if w:IsA("WeldConstraint") and w.Name == "SelaTeste" then w:Destroy() end end
		cav:SetAttribute("Montado", false)
		local ini = cav:GetPivot(); local cf = modelo:GetPivot()
		local cab = osso("Cabeca"); local hp = cab and cab.TransformedWorldCFrame.Position or (cf.Position + cf.LookVector * C_.cabeca)
		local lado = cf.RightVector * (((ini.Position - cf.Position):Dot(cf.RightVector) >= 0) and 1 or -1)
		local fimXZ = hp + lado * P.pulo_lado - cf.LookVector * P.pulo_recuo
		local _, fundo = medirAgua(fimXZ); local fim = Vector3.new(fimXZ.X, math.max(fundo, -1000) + 2.5, fimXZ.Z)
		log("MONTADA: cavaleiro %s pula da %s antes da mordida, para o lado da cabeca do crocodilo (%.1f de lado)", cav.Name, montaria.Name, P.pulo_lado)
		local t = 0
		while t < P.pulo_dur do
			local dt = RS.Heartbeat:Wait(); if not cav.Parent then return end; t = math.min(P.pulo_dur, t + dt); local u = t / P.pulo_dur
			cav:PivotTo(CFrame.new(ini.Position:Lerp(fim, u) + Vector3.new(0, 4 * P.pulo_altura * u * (1 - u), 0)) * ini.Rotation)
		end
		cav:SetAttribute("Pulou", true)
		local hum, raiz = cav:FindFirstChildOfClass("Humanoid"), cav:FindFirstChild("HumanoidRootPart")   -- jogador: volta a andar
		if hum then hum.Sit = false end; if raiz and raiz.Anchored then raiz.Anchored = false end
	end)
end
local function marcarSoltoPvP(a)
	local P = CFG.AgarraoPvP
	a:SetAttribute("ImuneAgarraoAte", agora() + P.imune); a:SetAttribute("ControleReduzidoAte", agora() + P.reduz_janela)
	log("PvP: %s imune a agarrao por %.0f s; controle nos %.0f s seguintes dura %.0f%%", a.Name, P.imune, P.reduz_janela, P.reduz * 100)
end

-- solta o alvo (sempre seguro de chamar): volta ao chao no ponto atual, marca liberado
local function soltar(motivo)
	if M.soltarCorpo then M.soltarCorpo() end                    -- 20/12: devolve a fisica da pessoa presa
	local a = est.alvo; est.alvo = nil
	for _, pl in ipairs(est.avisados or {}) do AVISO:FireClient(pl, "esconder") end; est.avisados = nil   -- some o botao Soltar aliado
	if a and a.Parent then
		local p = centro(a)
		if p and not est.ponto and not est.pegada then   -- 26/11: chao REAL sob a presa (antes y fixo 2,5 = dentro do fundo do lago)
			local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.RespectCanCollide = true; rp.FilterDescendantsInstances = ignorarMedicao(a); rp.IgnoreWater = true
			local hit = workspace:Raycast(p + Vector3.new(0, 6, 0), Vector3.new(0, -60, 0), rp)
			local cfA, tam = a:GetBoundingBox(); local meia = p.Y - (cfA.Position.Y - tam.Y / 2)
			if hit then local cf = a:GetPivot(); a:PivotTo(cf + Vector3.new(0, hit.Position.Y + meia - p.Y, 0)) end
		end
		do local s2, f2 = medirAgua(p or a:GetPivot().Position)     -- 26/11: solto na agua funda = volta a BOIAR (centro na superficie)
			if p and s2 and (s2 - f2) > 2 and math.abs(p.Y - s2) < 3 then local cf = a:GetPivot(); a:PivotTo(cf + Vector3.new(0, s2 + 0.1 - p.Y, 0)) end end
		a:SetAttribute("Agarrado", false); if M.travarJogador then M.travarJogador(a, false) end   -- 15/12
		log("alvo %s solto (%s)", a.Name, motivo)
		-- 27/11 robustez: pegada cortada sem arremesso/fuga (X, crocodilo removido, alvo derrotado, aliado...) deixava a presa
		-- PENDURADA onde estava a boca; agora ela desce ao chao/superficie com afastamento curto, sem teleporte
		local m_ = tostring(motivo)
		if est.pegada and m_ ~= "arremesso" and m_ ~= "marcador_solta" and not m_:find("^escapou") and M.fugir then
			local okP, pv = pcall(function() return modelo:GetPivot() end)
			local c0 = centro(a) or a:GetPivot().Position
			local dir = okP and (c0 - pv.Position) * Vector3.new(1, 0, 1) or Vector3.zero
			if dir.Magnitude < 0.1 then dir = Vector3.new(1, 0, 0) end
			M.fugir(a, dir.Unit, 0.8, 0.35)
		end
		if ehPvP(a) then
			marcarSoltoPvP(a)
			local h = a:FindFirstChildOfClass("Humanoid")
			if h and h.Health <= 0 then a:SetAttribute("Refugio", true); log("PvP: %s derrotado -> sai da luta e vai ao refugio (simulado; nao e comido nem levado)", a.Name) end
		end
	end
end

function M.fugir(a, dir, distO, tempoO)
	if not (a and a.Parent) or M.ehAnimal(a) then return end
	local L = CFG.Agarrao.luta
	local fugaDist, fugaS = distO or L.fuga_dist, tempoO or L.fuga_s
	task.spawn(function()
		local ini = a:GetPivot(); local _, ry = ini:ToOrientation()
		local alvoP = ini.Position + dir * fugaDist
		local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.RespectCanCollide = true; rp.FilterDescendantsInstances = ignorarMedicao(a); rp.IgnoreWater = true
		local cfA, tam = a:GetBoundingBox(); local meia = ini.Position.Y - (cfA.Position.Y - tam.Y / 2)
		local hit = workspace:Raycast(alvoP + Vector3.new(0, 8, 0), Vector3.new(0, -60, 0), rp)
		local y = hit and (hit.Position.Y + meia) or ini.Position.Y
		local s2, f2 = medirAgua(alvoP); if s2 and (s2 - f2) > 2 then y = s2 + 0.1 end      -- agua funda: boia
		local fim = CFrame.new(alvoP.X, y, alvoP.Z) * CFrame.Angles(0, math.atan2(-dir.X, -dir.Z), 0)
		a:SetAttribute("Fugindo", true)
		local t0 = os.clock()
		while a.Parent and os.clock() - t0 < fugaS do
			local u = (os.clock() - t0) / fugaS; u = 1 - (1 - u) * (1 - u)
			a:PivotTo(ini:Lerp(fim, u) + Vector3.new(0, 0.8 * math.sin(math.pi * u), 0)); RS.Heartbeat:Wait()
		end
		if a.Parent then a:PivotTo(fim); local rz = a:FindFirstChild("HumanoidRootPart"); if rz then rz.AssemblyLinearVelocity = Vector3.zero; rz.AssemblyAngularVelocity = Vector3.zero end end   -- 20/12: sem a queda acumulada (pousava e tombava)
		a:SetAttribute("Fugindo", nil)
		log("FUGA/QUEDA: %s foi a %.1f studs em %.2f s, apoiada no chao/superficie (sem teleporte)", a.Name, fugaDist, fugaS)
	end)
end

-- P4: coloca o crocodilo num ponto (cf = posicao e direcao); na agua flutua na altura de espreita (se couber), senao apoia no fundo
function M.posicionar(cf)
	if est.poder then M.cancelar("reposicionado") end
	local sup, fundo = medirAgua(cf.Position)
	local y = fundo + C_.pivo
	if sup and sup - fundo >= C_.olhos then y = yEspreita(sup) end
	est.naAgua = sup ~= nil and (sup - fundo) > 1
	BASE = naAltura(cf, y)
	-- 02/12 CHAO SEM CAVALEIRO (usuario: "na subida/descida ele fica dentro da areia e, quando monta, volta ao chao normal"):
	-- em terra o corpo usava so o chao sob o CENTRO e ficava reto; agora usa o mesmo apoio da montaria (chao sob as 4 patas:
	-- altura + arfagem/rolagem). RETORNO: apagar este bloco.
	if not est.naAgua and M.apoioTerreno and M.alturaPivo then
		local _, yw = cf:ToOrientation()
		local _, pt, rl, h = M.apoioTerreno(Vector3.new(cf.X, y, cf.Z), yw)
		if h then BASE = CFrame.new(cf.X, M.alturaPivo(h, pt), cf.Z) * CFrame.fromOrientation(pt, yw, rl) end
	end
	modelo:PivotTo(BASE)
	T.tocar(M.clipeLivre(), 0.2)
	return string.format("%s prof %.1f", est.naAgua and "agua" or "terra", sup and (sup - fundo) or 0)
end
function M.medir(pos) return medirAgua(pos or modelo:GetPivot().Position) end

function M.cancelar(motivo)
	motivo = motivo or "cancelado"
	if not est.poder then return "nada ativo" end
	log("FIM %s: %s", est.poder, motivo)
	local emTerra = false                                   -- 10/12: fim da Emboscada fora da agua funda (vale tambem cancelada no ar)
	if est.poder == "Emboscada" and CFG.GiroEmboscada.pose_terra ~= false then
		est.naAgua = nadaEm((est.montadoFase == "montado" and modelo:GetPivot() or BASE).Position); emTerra = not est.naAgua
		if est.montadoFase == "montado" then est.fimEmb = true else modelo:SetAttribute("EstadoChao", est.naAgua and "agua" or "terra") end
	end
	est.gen += 1; limparCons(); soltar(motivo)
	est.pvp = nil; est.limite = nil; est.cavaleiro = nil  -- PvP: fim da pegada
	if M._patasNoLugar then M._patasNoLugar() end; est.esforco = nil; est.escapeEm = nil; est.tPega = nil
	if est.baseLuta and est.montadoFase ~= "montado" then BASE = est.baseLuta end; est.baseLuta = nil
	est.ponto = nil; est.yFix = nil; est.pegada = nil; est.par = nil; est.debatendo = nil; est.arrAgua = nil; est.arrAndou = nil; est.arrastando = nil; est.arrPar = nil
	-- 02/12: mantem o repouso que ja entrou (Cauda sem cavaleiro em terra) e, ao interromper, o clipe do poder SAI em 0,2 s
	-- enquanto o repouso entra (antes: cortado na hora; B com peso 0,31 ao cancelar a Cauda). RETORNO: T.parar().
	if est.restoJa and not T.faixa(est.restoJa).IsPlaying then est.restoJa = nil end   -- 09/12: o repouso ja tinha saido = volta a tocar
	T.parar(0.2, est.restoJa and T.faixa(est.restoJa) or nil); est.pegandoAgora = nil
	if est.montadoFase == "montado" then BASE = modelo:GetPivot()   -- 23/11 montado: a locomocao montada assume (sobe/desce suave)
	else
		do local s2, f2 = medirAgua(BASE.Position)              -- 26/11: na agua funda volta a ESPREITA (o bote subia ate 5 e ficava boiando alto)
			if s2 and (s2 - f2) >= C_.olhos and not modelo:GetAttribute("NoAr") then   -- 27/11: nivela (a Emboscada pousa arfada e ficava de focinho para cima)
				local _, yw = BASE:ToOrientation(); BASE = naAltura(CFrame.new(BASE.Position) * CFrame.Angles(0, yw, 0), yEspreita(s2)) end end
		if emTerra then BASE = M.apoiado(BASE) end              -- 10/12: apoia nas 4 patas (pousa arfado)
		-- 15/12 usuario ("inclinado assim fica meio bugado voando"): o fim de QUALQUER poder em terra (mordida, Agarrao) tambem
		-- apoia nas 4 patas; antes so a Emboscada, e o corpo arfado/deslocado no ajuste da boca ficava no ar. RETORNO: apagar a linha.
		if not emTerra and not modelo:GetAttribute("NoAr") and not nadaEm(BASE.Position) then BASE = M.apoiado(BASE) end
		do local atual = modelo:GetPivot(); modelo:PivotTo(BASE)       -- 22/12 lote "Acertos": o apoio no chao inclinado nao tomba o corpo para dentro de obstaculo
			if entrouSolido(atual) then BASE = atual; log("FIM: apoio no chao entraria em obstaculo, fica como esta") else modelo:PivotTo(atual) end end
		local dy = (modelo:GetPivot().Position - BASE.Position).Magnitude
		moverPivo(BASE, dy > 0.05 and 0.4 or 0)               -- volta a altura normal sem salto
	end
	--                                   -- profundidade/posicao de teste voltam ao normal
	est.poder = nil; est.fase = nil
	modelo:SetAttribute("Submerso", false); modelo:SetAttribute("Movendo", false); modelo:SetAttribute("Giro", false); modelo:SetAttribute("NoAr", false); modelo:SetAttribute("CaudaVarre", nil)
	olharPara(nil)                                        -- O2: devolve o olhar ao cliente
	-- 02/12: montado a locomocao montada assume no proximo passo (passoMont); o repouso SEM cavaleiro (Espreita/Repouso, Action)
	-- tocava 1 quadro concorrente no servidor e era parado em seguida. RETORNO: tirar `and est.montadoFase ~= "montado"`.
	if modelo:IsDescendantOf(workspace) and est.montadoFase ~= "montado" then
		if not est.restoJa then T.tocar(M.clipeLivre(), 0.2) end   -- 02/12: ja entrou = nao reinicia
		T.pararLoco(0.3)                                    -- 02/12: tira o NadoParado de baixo (Cauda sem cavaleiro na agua) depois que a Espreita entra
	end
	est.restoJa = nil
	return motivo
end

-- 20/12 lote "Idades no jogo": poderes desta idade (Adulto = CFG.Idade nil = todos). Sem o agarrao, a boca so morde.
local function podeIdade(p) return CFG.Idade == nil or CFG.Idade.poderes[p] == true end
M.podeIdade = podeIdade
local function iniciar(poder, manterPivo)
	if est.poder then return false end
	if est.caido then log("%s recusado: crocodilo sem vida", poder); return false end   -- 11/12 lote Morte
	if not modelo:IsDescendantOf(workspace) then log("%s recusado: crocodilo removido", poder); return false end   -- 09/12: nenhum poder comeca sem corpo no mundo
	if est.montadoFase and est.montadoFase ~= "montado" then log("%s recusado: cavaleiro subindo/descendo (%s)", poder, est.montadoFase); return false end   -- 23/11: montado usa os poderes
	if poder == "Agarrao" and est.bocaAbertaAte and os.clock() < est.bocaAbertaAte then   -- PvP: soltou por aliado = 0,6 s sem nova pegada
		log("Agarrao recusado: boca aberta (faltam %.2f s)", est.bocaAbertaAte - os.clock()); return false
	end
	if est.mov then est.mov += 1 end                         -- para uma volta suave pendente
	if not manterPivo and (modelo:GetPivot().Position - BASE.Position).Magnitude > 0.001 then modelo:PivotTo(BASE) end
	est.poder = poder; est.fase = nil; est.gen += 1
	if M.pararVida then M.pararVida(0.15, "poder") end          -- 10/12: reacao/vida cede na hora
	if not manterPivo then est.t0 = os.clock(); M.log = {} end     -- encadeado: o log continua
	log("INICIO %s", poder)
	-- crocodilo removido: solta tudo
	table.insert(est.cons, modelo.AncestryChanged:Connect(function()
		if not modelo:IsDescendantOf(workspace) then M.cancelar("crocodilo_removido") end
	end))
	return est.gen
end
-- ================================================================ PEGADA REAL (20/11) [PROPOSTA]
-- Pedido do usuario: "agarre o alvo na boca, simetricamente na boca, o corpo encaixe certinho; se nao couber, so morde".
-- 1) escolhe a regiao mordivel (EncaixeBoca: secao por raios na colisao da presa); 2) poe a boca na pose da pegada, aberta
-- (regiao baixa = MORDIDA DE LADO, cabeca baixa e girada; senao a normal; na agua a de agua); 3) ajusta o corpo para o
-- CENTRO do vao ficar na regiao (lateral = plano mediano); 4) mede de novo no referencial real; 5) cabe -> fecha ate a
-- espessura (pesos do par _Boca0/_Boca1) e prende a presa ao referencial da boca; nao cabe -> so mordida; fora -> erra.
-- Enquanto segura, revalida (espessura x vao) e registra penetracao (espessura - vao na abertura medida) e deriva.
local E = require(MODS.EncaixeBoca)
if CFG.Idade then E.ajustar(CFG.Idade) end                   -- 20/12 Idades
-- 15/12 usuario ("use o agarrao" no jogador; "mira o pe ou a mao"): o avatar e mais grosso que a boca (vao max 1,06); contra
-- JOGADOR a pegada e a aproximacao preferem as partes finas que cabem (pe, mao, antebraco), sem afrouxar o encaixe; preso, o
-- jogador segue a regra da presa pequena (fica a sustentacao inteira, 3,5 s). So jogadores. [PROVISORIO] RETORNO: JOGADOR_PEGA.ligado = false.
local JOGADOR_PEGA = {ligado = true, preferir = {"Foot", "Hand", "LowerArm"}, como_pequeno = true, alcance_agua = 2.5}   -- 15/12 usuario: alcance no plano contra jogador na agua ate 2,5 (era 1,5)
local function prefJogador(a)
	if JOGADOR_PEGA.ligado and typeof(a) == "Instance" and Players_A:GetPlayerFromCharacter(a) then return JOGADOR_PEGA.preferir end
	return nil
end
M.prefJogador = prefJogador
-- 15/12 usuario: jogador preso nao anda (nem nada/pula) enquanto preso; volta ao valor de antes ao soltar (qualquer motivo)
function M.travarJogador(a, on)
	if not prefJogador(a) then return end
	local h = a:FindFirstChildOfClass("Humanoid"); if not h then return end
	if on then
		if a:GetAttribute("WsAntesPegada") == nil then a:SetAttribute("WsAntesPegada", h.WalkSpeed); a:SetAttribute("JhAntesPegada", h.JumpHeight); a:SetAttribute("JpAntesPegada", h.JumpPower) end
		h.WalkSpeed = 0; h.JumpHeight = 0; h.JumpPower = 0
	elseif a:GetAttribute("WsAntesPegada") ~= nil then
		h.WalkSpeed = a:GetAttribute("WsAntesPegada"); h.JumpHeight = a:GetAttribute("JhAntesPegada") or h.JumpHeight; h.JumpPower = a:GetAttribute("JpAntesPegada") or h.JumpPower
		a:SetAttribute("WsAntesPegada", nil); a:SetAttribute("JhAntesPegada", nil); a:SetAttribute("JpAntesPegada", nil)
	end
end
local vigiaAlvo                                            -- (definida logo abaixo)
local OFS_ALFA = 8.01                                      -- calibrado no Studio: par em _Boca0 = -8,01 graus mandibula/cranio
local function alfaAtual()
	local cab = osso("Cabeca").TransformedWorldCFrame; local J = osso("Mandibula").TransformedWorldCFrame.UpVector
	local F, U = cab.UpVector, ((modelo:GetAttribute("Convencao") == "bruta") and cab.LookVector or -cab.LookVector)   -- 07/12 P1: convencao bruta inverte o LookVector do osso
	return math.deg(math.atan2(-J:Dot(U), J:Dot(F))) + OFS_ALFA
end
local function cfBoca(b, d, alfa) return CFrame.fromMatrix(E.pontoBoca(b, d, alfa), b.R, b.U, -b.F) end
local function tocarPar(base, w, fade)
	-- 02/12 lote Mordida/agarrao: o clipe anterior SAI no mesmo tempo em que o par entra (antes: cortado na hora; servidor e
	-- observador com peso 0 por alguns quadros). RETORNO: T.parar().
	T.parar(fade or 0.2); local f0, f1 = T.faixa(base .. "_Boca0"), T.faixa(base .. "_Boca1")
	f0:Play(fade or 0.2, math.max(0.001, 1 - w)); f1:Play(fade or 0.2, math.max(0.001, w)); est.par = {f0, f1, base}
	return f1, f0
end
local function pesoPar(w, fade)
	if not est.par then return end
	est.par[1]:AdjustWeight(math.max(0.001, 1 - w), fade or 0.15); est.par[2]:AdjustWeight(math.max(0.001, w), fade or 0.15)
end
-- 10/12 lote "Acabamento na pratica": "regiao baixa" (mordida de lado) medida no corpo INCLINADO (plano das patas), nao na altura do
-- mundo: descendo a ladeira toda presa parecia baixa e subindo nenhuma. No plano e igual. RETORNO: return p.Y - (cf.Y - C_.pivo)
function M.altPata(cf, p) return cf:PointToObjectSpace(p).Y + C_.pivo end
local function poseDe(p, agua)
	if agua then return "Crocodilo_SegurarPresaAgua", "Crocodilo_MordidaEsmagadora", "agua" end
	if M.altPata(modelo:GetPivot(), p) <= CFG.Agarrao.altura_lado then
		local lado = (modelo:GetPivot():PointToObjectSpace(p).X > 0) and "E" or "D"   -- medido em Play: LadoE leva a boca a +X local (convencao giro180y)
		return "Crocodilo_SegurarLado" .. lado, "Crocodilo_EsmagarLado" .. lado, "lado" .. lado
	end
	return "Crocodilo_SegurarPresa", "Crocodilo_MordidaEsmagadora", "normal"
end
-- tenta prender a presa; devolve r com r.modo = "captura" | "mordida" | "erro" e as medidas (para log e teste)
-- 09/12 refacao "angulos e robustez": a colocacao e escolhida entre TODOS os pontos da regiao (mesmo nome) e todas as
-- profundidades que cabem, com os MESMOS limites. Antes so o ponto escolhido pela proximidade era tentado, e a 2a tentativa
-- excluia a regiao pelo NOME (os 3 pontos da cabeca da presa saiam juntos): medido em 270 graus, o ponto tentado pedia 2,47
-- (max 2,40) e o ponto vizinho da mesma cabeca, 1,94-2,35. Ordem: 1) o ponto de sempre (nada muda onde ja pegava);
-- 2) os outros pontos, do mais perto do 1o ao mais longe; 3) todos sem a margem opcional.
-- medir(q, r) -> distancia exigida (math.huge = fora); limite = maximo oficial; folga = reserva da previsao (terra).
-- RETORNO: trocar a chamada por E.avaliar(alvo, pR, b, CFG.Agarrao.cravar, <aceitar antigo>).
-- a pegada precisa caber tambem 0,12 para cada lado (eixo R): na divisa com o tronco (0,02) cabia e soltava em seguida
local function pegadaFirme(alvo, q, rr, b)
	for _, lado in ipairs({-1, 1}) do
		local pf = E.perfil(alvo, q + b.R * (0.12 * lado), b.F, b.U)
		if pf and E.violacao(pf, rr.dPega, E.ALFA_MAX - 1.5) < 0 then return false end
	end
	return true
end
local function melhorColocacao(alvo, alvoR, pR, b, limite, folga, medir, centrar, maisPerto)
	local pts = {{p = pR, i = 1}}
	local extra, ant = {}, nil
	local function junta(q) table.insert(extra, {p = centrar and centrar(q) or q, d = (q - alvoR.p).Magnitude}) end
	for _, c in ipairs(E.candidatos(alvo)) do                    -- pontos da regiao + 2 entre cada par vizinho (3 pontos deixavam passar a faixa boa)
		if c.nome == alvoR.nome then
			if ant and (ant - c.p).Magnitude < 2 then junta(ant:Lerp(c.p, 1 / 3)); junta(ant:Lerp(c.p, 2 / 3)) end
			junta(c.p); ant = c.p
		end
	end
	local function firme(q, rr) return pegadaFirme(alvo, q, rr, b) end
	table.sort(extra, function(x, y) return x.d < y.d end)
	for _, c in ipairs(extra) do if (c.p - pR).Magnitude > 0.05 then table.insert(pts, {p = c.p, i = #pts + 1}) end end
	if maisPerto then                                             -- reescolha durante o ajuste: a colocacao que pede MENOS deslocamento
		local dm, im, rm = limite, nil, nil
		for i, pt in ipairs(pts) do
			E.avaliar(alvo, pt.p, b, CFG.Agarrao.cravar, function(rr)
				local q = rr.pNovo or pt.p; local d = medir(q, rr)
				if d < dm and firme(q, rr) then dm, im, rm = d, i, rr end
				return false
			end)
		end
		if not rm then return {cabe = false} end
		rm.aceita = true; rm.pPonto = pts[im].p
		log("PEGADA: colocacao mais perto no ponto %d de %d da regiao %s (%.2f, max %.2f)", im, #pts, tostring(alvoR.nome), dm, limite)
		return rm
	end
	local primeiro
	for _, passo in ipairs({{de = 1, ate = 1, folga = folga}, {de = 2, ate = #pts, folga = folga}, {de = 1, ate = #pts, folga = 0, sem = true}}) do
		for i = passo.de, passo.ate do
			local p = pts[i].p
			local r = E.avaliar(alvo, p, b, CFG.Agarrao.cravar, function(rr)
				local q = rr.pNovo or p; return medir(q, rr) <= limite - passo.folga and firme(q, rr)
			end, passo.sem)
			r.pPonto = p; r.semMargem = passo.sem
			if not primeiro then primeiro = r end
			if r.cabe and r.aceita then
				if i > 1 or passo.sem then log("PEGADA: colocacao ao alcance no ponto %d de %d da regiao %s%s (%.2f, max %.2f)", i, #pts, tostring(alvoR.nome), passo.sem and ", sem a margem opcional" or "", medir(r.pNovo or p, r), limite) end
				return r
			end
		end
	end
	return primeiro
end
local function pegarEm(g, alvo, agua, maxCorr, alvoR, sim)
	local baseSeg, baseEsm, pose = poseDe(alvoR.p, agua)
	tocarPar(baseSeg, 1, 0.2)                                   -- boca aberta no maximo, cabeca na pose da pegada
	local t = 0; while t < 0.3 do t += RS.Heartbeat:Wait(); if est.gen ~= g then return {modo = "erro", motivo = "cancelado"} end end
	local dEst = sim and sim.dPega or 3.36 * (CFG.Idade and CFG.Idade.boca or ESC);   -- 07/12 P1: 4,8 x 0,70 (cabeca menor; RETORNO 4.8)
	 local andou = 0; local p0 = modelo:GetPivot().Position
	local pR = alvoR.p
	if agua then
		-- 03/12 DECISAO DO USUARIO (agarrar na agua): o corpo fica PARADO na altura em que esta (sem subir nem escorregar);
		-- a PRESA vem ate a boca ao fechar (fixarPegada a leva ao centro do vao em 0,25 s). Alcance igual ao de antes (o
		-- quanto o corpo podia se ajustar: `maxCorr` no plano e `subir_agua` na vertical), agora percorrido pela presa.
		-- RETORNO: apagar este bloco (volta a subir/escorregar o corpo).
		local b = E.boca(modelo); local Mp = E.pontoBoca(b, dEst, E.ALFA_MAX)
		local function centrar(p) local s0 = E.secao(alvo, p + b.R * (Mp - p):Dot(b.R), b.F, b.U); return s0 and s0.centro or p end
		pR = centrar(pR)
		-- 08/12: entre as colocacoes que cabem, a mais funda que fica ao alcance do corpo parado (mesmos limites de antes)
		local function medir(q, rr)
			local dv0 = q - E.pontoBoca(b, rr.dPega, E.ALFA_MAX)
			if math.abs(dv0.Y) > CFG.Agarrao.subir_agua then return math.huge end
			return (dv0 * Vector3.new(1, 0, 1)).Magnitude
		end
		local r
		if sim then r = melhorColocacao(alvo, alvoR, pR, b, maxCorr, 0, medir, centrar); pR = r.pPonto or pR
		else r = E.avaliar(alvo, pR, b, CFG.Agarrao.cravar, function(rr) return medir(rr.pNovo or pR, rr) <= maxCorr end) end
		pR = r.pNovo or pR                                       -- 08/12: pegada no centro do corpo entre as arcadas (perfil)
		r.p, r.nome, r.pose, r.baseSeg, r.baseEsm, r.andou, r.subiu = pR, alvoR.nome, pose, baseSeg, baseEsm, 0, 0
		local dv = pR - E.pontoBoca(b, r.dPega or dEst, E.ALFA_MAX)
		r.lateral, r.altura, r.prof = dv:Dot(b.R), dv:Dot(b.U), dv:Dot(b.F)
		local horiz, vert = (dv * Vector3.new(1, 0, 1)).Magnitude, math.abs(dv.Y)
		if horiz > maxCorr or vert > CFG.Agarrao.subir_agua then
			r.modo = "erro"; r.motivo = string.format("fora de alcance parado (presa a %.2f no plano / %.2f na vertical da boca)", horiz, vert); return r
		end
		if r.cabe and not pegadaFirme(alvo, pR, r, b) then r.cabe = false; log("PEGADA: cabe no meio, mas nao 0,12 para os lados -> so mordida") end   -- 09/12: folga lateral obrigatoria
		if not r.cabe then r.modo = "mordida"; return r end
		pesoPar(r.w, 0.12); r.modo = "captura"; r.puxar = true
		return r
	end
	-- 08/12 lote "Encaixe estavel": entre as colocacoes que cabem, a mais funda que o corpo alcanca (mesmo limite maxCorr).
	-- 09/12 refacao: vale para todos os pontos da regiao, com a boca JA abaixada (o ajuste abaixo arfa o corpo ate a presa) e
	-- contando o que o corpo ja andou. RETORNO: ver melhorColocacao.
	local semMargem; local arfou = 0
	local function escolherColocacao(maisPerto)
		local b0 = E.boca(modelo); local pv0, th = modelo:GetPivot(), 0
		local lim = math.rad(CFG.Agarrao.arfar_max)
		for _ = 1, 4 do
			local dy = (pR - E.pontoBoca(b0, dEst, E.ALFA_MAX)).Y
			th = math.clamp(th + math.atan(dy / 15), -lim - arfou, lim - arfou)
			local giro = pv0 * CFrame.Angles(th, 0, 0) * pv0:Inverse(); local bA = E.boca(modelo)
			b0 = {O = giro * bA.O, F = giro:VectorToWorldSpace(bA.F), U = giro:VectorToWorldSpace(bA.U), R = giro:VectorToWorldSpace(bA.R)}
		end
		local desl = (modelo:GetPivot().Position - p0) * Vector3.new(1, 0, 1)   -- o que o corpo ja andou desde p0 (mesma conta de `liq`)
		local rr = melhorColocacao(alvo, alvoR, alvoR.p, b0, maxCorr, 0.05, function(q, r2)
			return (desl + (q - E.pontoBoca(b0, r2.dPega, E.ALFA_MAX)) * Vector3.new(1, 0, 1)).Magnitude
		end, nil, maisPerto)
		if rr.cabe then pR = rr.pNovo or rr.pPonto or pR; dEst = rr.dPega; semMargem = rr.semMargem end
		return rr.cabe and rr.aceita or false
	end
	if sim then escolherColocacao() end
	local reescolhas = 0
	local subiu = 0                                             -- 20/11: na agua o corpo tambem SOBE ate a presa (bote vindo do fundo)
	for volta = 1, 2 do
		for _ = 1, 15 do                                        -- leva o centro do vao (abertura maxima) ate a regiao
			local Mp = E.pontoBoca(E.boca(modelo), dEst, E.ALFA_MAX); local hz = (pR - Mp) * Vector3.new(1, 0, 1)
			local dy = 0
			if agua then dy = math.clamp((pR - Mp).Y, -1.0, CFG.Agarrao.subir_agua - subiu); dy = math.clamp(dy, -1.0, 1.2) end   -- passos curtos (sem salto)
			local dyT = (not agua) and (pR - Mp).Y or 0                 -- 27/11: em terra a ALTURA da boca e corrigida arfando o corpo
			if math.abs(dyT) > 0.03 then                                -- em torno das patas (encosta inclina o corpo; os pes ficam no chao)
				local dth = math.clamp(math.atan(dyT / 15), -0.04, 0.04)
				if math.abs(arfou + dth) <= math.rad(CFG.Agarrao.arfar_max) then arfou += dth; BASE = modelo:GetPivot() * CFrame.Angles(dth, 0, 0)
					local px, yw = BASE:ToOrientation(); local _, _, _, hT = M.apoioTerreno(BASE.Position, yw)   -- 15/12: arfa sem tirar as patas do chao (nenhuma enterra, o outro par so ergue)
					if hT then BASE = BASE + Vector3.new(0, M.alturaPivo(hT, px) - BASE.Y, 0) end
					modelo:PivotTo(BASE) else dyT = 0 end
			end
			if hz.Magnitude < 0.03 and math.abs(dy) < 0.03 and math.abs(dyT) < 0.03 then break end
			if dy ~= 0 then subiu += dy; BASE = modelo:GetPivot() + Vector3.new(0, dy, 0); modelo:PivotTo(BASE); est.yBote = BASE.Y end
			local liq = ((modelo:GetPivot().Position + hz - p0) * Vector3.new(1, 0, 1)).Magnitude   -- deslocamento liquido do corpo
			if liq > maxCorr and sim and reescolhas < 3 then          -- 09/12: passou do limite = reescolhe com a boca REAL (o pescoco acompanha o
				reescolhas += 1                                          -- alvo e muda a distancia enquanto o corpo anda); so falha se nada couber
				if escolherColocacao(true) then RS.Heartbeat:Wait(); if est.gen ~= g then return {modo = "erro", motivo = "cancelado"} end; continue end
			end
			if liq > maxCorr then
				return {modo = "erro", motivo = string.format("fora de alcance: o corpo precisaria se ajustar %.2f (max %.1f)", liq, maxCorr), p = pR, nome = alvoR.nome, pose = pose}
			end
			local cfAntesS = modelo:GetPivot()
			andou = liq; BASE = modelo:GetPivot() + hz
			if not agua and M.apoioTerreno then                       -- 15/12: em terra o ajuste segue o chao (ladeira: antes andava reto e ficava no ar)
				local px, yw = BASE:ToOrientation(); local _, _, _, hT = M.apoioTerreno(BASE.Position, yw)
				if hT then BASE = BASE + Vector3.new(0, M.alturaPivo(hT, px) - BASE.Y, 0) end
			end
			modelo:PivotTo(BASE)
			if entrouSolido(cfAntesS) then BASE = cfAntesS; return {modo = "erro", motivo = "obstaculo solido no caminho"} end   -- 21/12
			RS.Heartbeat:Wait()
			if est.gen ~= g then return {modo = "erro", motivo = "cancelado"} end   -- 09/12: cancelado/removido durante o ajuste (antes seguia mexendo no modelo)
		end
		if volta == 2 then break end
		-- morde o corpo ONDE a boca chega: desliza no plano mediano da boca (eixo R) e centra no corpo ao longo de U
		local b0 = E.boca(modelo); local Mp = E.pontoBoca(b0, dEst, E.ALFA_MAX)
		local pM = pR + b0.R * (Mp - pR):Dot(b0.R)
		local s0 = E.secao(alvo, pM, b0.F, b0.U)
		if s0 then pR = s0.centro end
	end
	local b = E.boca(modelo)
	-- 09/12: mantem a profundidade para onde o corpo foi levado (antes voltava a mais funda e a presa era puxada ao longo da boca)
	local r = E.avaliar(alvo, pR, b, CFG.Agarrao.cravar, sim and function(rr)
		return math.abs(((rr.pNovo or pR) - E.pontoBoca(b, rr.dPega, E.ALFA_MAX)):Dot(b.F)) <= 0.15
	end or nil, semMargem)        -- medida no referencial REAL da boca (pose tocada); r2: dentes cravados
	pR = r.pNovo or pR                                          -- 08/12: pegada no centro do corpo entre as arcadas (perfil)
	r.p, r.nome, r.pose, r.baseSeg, r.baseEsm, r.andou, r.subiu = pR, alvoR.nome, pose, baseSeg, baseEsm, andou, subiu
	local dv = pR - E.pontoBoca(b, r.dPega or dEst, E.ALFA_MAX)
	r.lateral, r.altura, r.prof = dv:Dot(b.R), dv:Dot(b.U), dv:Dot(b.F)
	if math.abs(r.lateral) > E.TOL.lateral or math.abs(r.altura) > E.TOL.contato then
		r.modo = "erro"; r.motivo = string.format("a boca nao alcanca a regiao (fora do plano mediano %.2f, fora do vao %.2f)", r.lateral, r.altura); return r
	end
	if r.cabe and not pegadaFirme(alvo, pR, r, b) then r.cabe = false; log("PEGADA: cabe no meio, mas nao 0,12 para os lados -> so mordida") end   -- 09/12: folga lateral obrigatoria
	if not r.cabe then r.modo = "mordida"; return r end
	pesoPar(r.w, 0.12)                                          -- fecha ate os dentes cravarem (espessura - cravar)
	r.modo = "captura"
	return r
end
-- tenta a regiao que cabe; se a boca nao chega nela, tenta a regiao mais perto (que nao cabe = so mordida)
local function pegar(g, alvo, agua, maxCorr, preferir)
	local sim, nao = E.escolher(modelo, alvo, 40, preferir, nil, not agua and (modelo:GetPivot().Y - C_.pivo + CFG.Agarrao.altura_lado) or nil,
		not agua and CFG.Agarrao.peso_alto or nil)                -- 20/11: alvo em pe = morde a parte BAIXA ao alcance (perna/pata) e puxa
	if not podeIdade("agarrao") then nao = sim or nao; sim = nil end   -- 20/12 Idades: ainda nao segura, so a mordida comum
	if not (sim or nao) then return {modo = "erro", motivo = "nenhuma regiao ao alcance"} end
	local base0 = modelo:GetPivot()
	local r = sim and pegarEm(g, alvo, agua, maxCorr, sim, sim)
	if sim and r and r.modo == "erro" and est.gen == g then   -- 26/11: tenta a 2a melhor regiao que CABE antes de desistir da captura
		local yL = not agua and (base0.Y - C_.pivo + CFG.Agarrao.altura_lado) or nil
		local sim2 = E.escolher(modelo, alvo, 40, preferir, nil, yL, not agua and CFG.Agarrao.peso_alto or nil, {[sim.nome] = true})
		if sim2 then
			log("PEGADA: regiao que cabe (%s) fora: %s -> tenta a 2a que cabe (%s)", tostring(sim.nome), r.motivo, sim2.nome)
			BASE = base0; modelo:PivotTo(base0)
			local r2 = pegarEm(g, alvo, agua, maxCorr, sim2, sim2); if r2.modo ~= "erro" then return r2 end
		end
	end
	if (not r or r.modo == "erro") and nao and est.gen == g then
		if r then log("PEGADA: regiao que cabe (%s) fora: %s -> tenta a mais perto (%s)", tostring(sim.nome), r.motivo, nao.nome) end
		BASE = base0; modelo:PivotTo(base0)
		local r2 = pegarEm(g, alvo, agua, maxCorr, nao, nil)
		log("PEGADA (mais perto, %s): %s - %s", nao.nome, r2.modo, r2.motivo or "")
		if r2.modo ~= "erro" or not r then r = r2 end
	end
	return r
end
-- prende a presa no referencial da boca (centro do vao, na abertura de contato) e vigia a pegada
local function fixarPegada(g, alvo, r, pessoa)
	local b = E.boca(modelo); local cfB = cfBoca(b, r.dPega, r.alfa)
	local tam = alvo:GetExtentsSize(); local grande = math.max(tam.X, tam.Y, tam.Z) > CFG.Agarrao.rigido_max
	if pessoa and M.ehPessoa(alvo) then grande = false end                 -- 20/12: pessoa com chapeu/espada tambem vai inteira com a boca
	est.pegada = {d = r.dPega, alfa = r.alfa, rel = cfB:Inverse() * alvo:GetPivot(), grande = grande, local_ = alvo:GetPivot():PointToObjectSpace(r.p),
		pontoLocal = alvo:GetPivot():PointToObjectSpace(r.p), penMax = -math.huge, derMax = 0, tU = r.tU, d0 = r.d0, d1 = r.d1, base = r.baseSeg, w = r.w,
		pose = r.pose, crava = r.crava, alfaContato = r.alfaContato}
	do                                                             -- r2 arremesso: altura do pivo sobre o chao e rumo da presa em pe
		local pv = alvo:GetPivot(); local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.RespectCanCollide = true
		rp.FilterDescendantsInstances = ignorarMedicao(alvo)
		local hit = workspace:Raycast(pv.Position + Vector3.new(0, 4, 0), Vector3.new(0, -40, 0), rp)
		est.pegada.altChao = pv.Y - (hit and hit.Position.Y or (modelo:GetPivot().Y - C_.pivo))
		local _, ry = pv:ToOrientation(); est.pegada.ry0 = ry
	end
	-- corrige o resto: o ponto agarrado vai exatamente ao centro do vao (sem atravessar: so o desvio residual medido)
	est.pegada.rel0 = est.pegada.rel
	if not grande then est.pegada.rel = cfB:Inverse() * (alvo:GetPivot() + (cfB.Position - r.p)) end
	if not grande and r.puxar then                                -- 03/12 agua: a presa DESLIZA ate a boca (0,25 s), sem salto
		est.pegada.relF = est.pegada.rel; est.pegada.rel0 = cfB:Inverse() * alvo:GetPivot(); est.pegada.rel = est.pegada.rel0; est.pegada.tPuxar = os.clock()
	end
	local acum = 0
	table.insert(est.cons, RS.Heartbeat:Connect(function(dt)
		local pg = est.pegada; if est.gen ~= g or not pg or est.alvo ~= alvo or est.fase == "soltando" then return end
		local b2 = E.boca(modelo); local M2 = E.pontoBoca(b2, pg.d, pg.alfa)
		local pw = pg.pontoPreso and pg.pontoPreso() or alvo:GetPivot() * pg.pontoLocal   -- 20/12: pessoa = ponto no membro mordido
		if not est.esforco then pg.derMax = math.max(pg.derMax, (pw - M2).Magnitude) end   -- deriva do ponto agarrado no vao (fora do esforco final do escape)
		acum += dt; if acum < CFG.Agarrao.revalidar then return end; acum = 0
		local s = E.secao(alvo, pw, b2.F, b2.U); local aMed = alfaAtual()
		if s then
			local fmin = math.huge                                                       -- vao mais apertado na faixa ocupada pelo corpo
			for d = pg.d0 or pg.d, pg.d1 or pg.d, 0.1 do fmin = math.min(fmin, E.folga(aMed, d)) end
			local pen = s.tU - fmin; pg.penMax = math.max(pg.penMax, pen)               -- >0: arcadas apertam o corpo; <0 = folga
			-- 08/12 lote "Encaixe estavel": a soltura por tamanho usa o MESMO perfil da entrada (faixa inteira dentro da boca, na
			-- pose atual) contra o vao na abertura maxima + 0,15 (tolerancia ja existente). Antes: 1 ponto, linha que podia somar
			-- outra parte da presa. RETORNO: a linha comentada abaixo no lugar do bloco `do ... end`.
			-- if s.tU > E.folga(E.ALFA_MAX, pg.d) + 0.15 then log("PEGADA: secao %.2f nao cabe mais no vao -> solta", s.tU); M.cancelar("pegada_nao_cabe") end
		end
		do
			local v, kV, tV, t0, pf = E.revalidar(alvo, pw, b2, pg.d, 0.15)
			if v then pg.vMin = math.min(pg.vMin or math.huge, v); pg.nRev = (pg.nRev or 0) + 1
				local vA = E.violacao(pf, pg.d, alfaAtual()); pg.penPerfil = math.max(pg.penPerfil or -math.huge, -vA) end   -- aperto real das arcadas no perfil (>0 = dentes no corpo)
			if v and v < 0 then log("PEGADA: perfil nao cabe mais no vao (corpo %.2f a %.2f do ponto; ponto %.2f; falta %.2f) -> solta", tV, kV, t0, -v); if M.depurarPegada then M.depurarPegada(alvo, b2, pw, pg) end; M.cancelar("pegada_nao_cabe") end
		end
	end))
	vigiaAlvo(g)
end
local ACP_ = game:GetService("AnimationClipProvider")
local function tocarNaPresa(a, nome, loop, congelarFim)      -- pose da PRESA com os clipes dela (mesmo esqueleto de crocodilo)
	local ac = a:FindFirstChildOfClass("AnimationController"); if not ac then return nil end
	local kfs = PASTA.Animacoes:FindFirstChild(nome); if not kfs then return nil end
	local an = ac:FindFirstChildOfClass("Animator") or Instance.new("Animator", ac)
	for _, tr in ipairs(an:GetPlayingAnimationTracks()) do tr:Stop(0.25) end
	est.idsPresa = est.idsPresa or {}; est.idsPresa[nome] = est.idsPresa[nome] or T.PUBLICADOS[nome] or ACP_:RegisterAnimationClip(kfs)   -- 09/12: publicado = todos os jogadores veem
	local anim = Instance.new("Animation"); anim.AnimationId = est.idsPresa[nome]
	local tr = an:LoadAnimation(anim); tr.Looped = loop and true or false; tr:Play(0.25)
	if congelarFim then task.delay(math.max(0, kfs:GetKeyframes()[#kfs:GetKeyframes()].Time - 0.05), function() if tr.IsPlaying then tr:AdjustSpeed(0) end end) end
	return tr
end
M.tocarNaPresa = tocarNaPresa
-- 27/11 revisao aprovada (luta visivel): patas da presa giram no quadril; o corpo torce em torno do PONTO AGARRADO (a
-- pegada continua centrada no vao); pequena = balanco com peso amortecido; quem vai escapar = debate-se e, nos ultimos
-- `esforco_s`, torce e puxa para longe da boca (esforco final). Valores visuais [PROVISORIOS] em CFG.Agarrao.luta.
local function patasDe(a)
	local raiz = a.PrimaryPart; local t = {}
	if not raiz then return t end
	for _, p in ipairs(a:GetChildren()) do
		if p:IsA("BasePart") and p.Name:match("^Pata%d") then table.insert(t, {p = p, rel = raiz.CFrame:ToObjectSpace(p.CFrame), fase = #t * 1.7}) end
	end
	return t
end
local function mexerPatas(a, amp, freq)
	local raiz = a.PrimaryPart; if not (raiz and est.patas) then return end
	local tt = os.clock()
	for _, pt in ipairs(est.patas) do
		if pt.p.Parent then
			local meia = pt.p.Size.Y / 2
			local ang = amp * math.sin(tt * freq + pt.fase)
			pt.p.CFrame = raiz.CFrame * pt.rel * CFrame.new(0, meia, 0) * CFrame.Angles(ang, 0, ang * 0.4) * CFrame.new(0, -meia, 0)
		end
	end
end
local function patasNoLugar()
	local a = est.alvoPatas; local raiz = a and a.PrimaryPart
	if raiz and est.patas then for _, pt in ipairs(est.patas) do if pt.p.Parent then pt.p.CFrame = raiz.CFrame * pt.rel end end end
	est.patas = nil; est.alvoPatas = nil
end
M._patasNoLugar = patasNoLugar
local function lutaW(pg)                                      -- rotacao/puxao da presa no referencial dela, em torno do ponto agarrado
	local L = CFG.Agarrao.luta; local tp = os.clock() - (est.tPega or os.clock())
	local rot, puxa
	if est.debatendo then
		local fim = est.escapeEm and tp > est.escapeEm - L.esforco_s
		local a = fim and L.esforco_amp or 1.0
		rot = CFrame.Angles(L.debate_rad * a * math.sin(tp * 19), L.debate_rad * 1.2 * a * math.sin(tp * 13), L.debate_rad * a * math.sin(tp * 23))
		est.esforco = fim or nil
		if fim then
			local u = math.clamp((tp - (est.escapeEm - L.esforco_s)) / L.esforco_s, 0, 1)
			local fora = -pg.pontoLocal; puxa = fora.Magnitude > 0.05 and fora.Unit * L.esforco_puxa * u * u or Vector3.zero
		end
	elseif est.arrastando then                                 -- 14/12 usuario ("se tremendo"): arrastada, a presa so balanca de leve (sem o tremor)
		rot = CFrame.Angles(0.5 * L.balanco_rad * math.sin(4.2 * tp) * math.exp(-0.45 * tp), 0, 0)
	else                                                       -- pequena: balanco com peso (pendulo amortecido) + tremor
		rot = CFrame.Angles(L.balanco_rad * math.sin(4.2 * tp) * math.exp(-0.45 * tp) + 0.02 * math.sin(11 * tp), 0, 0.6 * L.balanco_rad * math.sin(3.1 * tp + 0.8))
	end
	local pl = pg.pontoLocal
	return CFrame.new(puxa or Vector3.zero) * CFrame.new(pl) * rot * CFrame.new(-pl)
end
-- 20/12 usuario ("agarra, vira a cabeca, mas o boneco fica no mesmo lugar, meio travado"): PESSOA (avatar) presa. Antes o corpo
-- ficava em pe, com a fisica do Humanoid brigando com a boca a cada quadro. Agora, presa, a fisica dela para (raiz ancorada pelo
-- servidor); o MEMBRO mordido fica firme nos dentes (so gira no eixo em que as arcadas fecham: a espessura no vao e a validacao da
-- pegada nao mudam) e o corpo dobra no quadril/ombro: cai deitado para longe do crocodilo, vai junto com a cabeca e se debate.
-- So visual: dano, tempo, alcance e quem e preso nao mudam. [PROVISORIO] numeros. RETORNO: M.PESSOA.ativo = false.
M.PESSOA = {ativo = true, tomba = 0.45, sobe = 14, lado = 9, freq = 6.5, membro = 0.5, passo = 0.04, vira = 50}
local JUNTAS = {"LeftHip", "RightHip", "LeftShoulder", "RightShoulder", "Neck", "Left Hip", "Right Hip", "Left Shoulder", "Right Shoulder"}
function M.ehPessoa(a) return M.PESSOA.ativo ~= false and a:FindFirstChildOfClass("Humanoid") ~= nil and a:FindFirstChild("HumanoidRootPart") ~= nil and (a:FindFirstChild("UpperTorso") or a:FindFirstChild("Torso")) ~= nil end   -- so corpo de jogador (R15/R6)
-- junta do avatar: Motor6D (antigo) ou AnimationConstraint (avatar novo: o "C0" e o Attachment0)
local function juntaDe(d)
	if d:IsA("Motor6D") and d.Part0 and d.Part1 then return {i = d, Part0 = d.Part0, Part1 = d.Part1, C1 = d.C1, c0 = d.C0, por = function(x) d.C0 = x end} end
	if d:IsA("AnimationConstraint") and d.Attachment0 and d.Attachment1 then
		local a0, a1 = d.Attachment0, d.Attachment1; local p0, p1 = a0:FindFirstAncestorWhichIsA("BasePart"), a1:FindFirstAncestorWhichIsA("BasePart")
		if p0 and p1 then return {i = d, Part0 = p0, Part1 = p1, C1 = p1.CFrame:ToObjectSpace(a1.WorldCFrame), c0 = a0.CFrame, por = function(x) if a0.Parent then a0.CFrame = x end end} end
	end
	return nil
end
-- 20/12 lote "Gravacao e acertos": junta entre a parte mordida e o corpo (mordido na mao: punho e cotovelo; no pe: tornozelo e joelho)
local function quadrilDe(n) return n:find("Knee") ~= nil or n:find("Ankle") ~= nil end
local function entre(n, parte) local ponta = parte:find("Hand") or parte:find("Foot"); return (n:find("Elbow") or n:find("Knee")) and (ponta or parte:find("Lower")) ~= nil or (n:find("Wrist") or n:find("Ankle")) and ponta ~= nil or false end
-- 21/12 lote "Acabamento e sons": parte do MESMO membro que esta de verdade no ponto mordido. Antes valia o nome da regiao escolhida (pe,
-- mao), mas a boca desliza ate 0,6 e podia fechar no joelho/punho: o membro esticava e o que estava entre os dentes engrossava = soltava
-- aos 0,5 s. RETORNO: return nome.
function M.parteNaBoca(a, nome, p)
	local lado = nome:match("^Left") or nome:match("^Right"); if not lado then return nome end
	local perna = nome:find("Foot") ~= nil or nome:find("Leg") ~= nil; local melhor, dm = nome, math.huge
	for _, n in ipairs(perna and {"Foot", "LowerLeg", "UpperLeg"} or {"Hand", "LowerArm", "UpperArm"}) do
		local q = a:FindFirstChild(lado .. n)
		if q and q:IsA("BasePart") then
			local l, m = q.CFrame:PointToObjectSpace(p), q.Size / 2
			local d = Vector3.new(math.max(0, math.abs(l.X) - m.X), math.max(0, math.abs(l.Y) - m.Y), math.max(0, math.abs(l.Z) - m.Z)).Magnitude
			if q.Name == nome then d -= 0.02 end
			if d < dm then melhor, dm = q.Name, d end
		end
	end
	return melhor
end
function M.prenderCorpo(a, pg, nome)
	local h, r = a:FindFirstChildOfClass("Humanoid"), a:FindFirstChild("HumanoidRootPart")
	if not (h and r and M.ehPessoa(a)) then return end
	nome = M.parteNaBoca(a, tostring(nome), a:GetPivot() * pg.pontoLocal)   -- 21/12: o ponto pode ter deslizado do pe/mao para a canela/braco
	-- 21/12 lote "Crocodilo mais perigoso": com o alarme do ovo dois crocodilos podem prender o mesmo jogador; o segundo guardava
	-- "ja travado" e, ao soltar, travava o jogador de novo (ficou ancorado no teste). Guarda o estado original so no primeiro.
	local presos = r:GetAttribute("PresoPorCroc") or 0
	if presos == 0 then r:SetAttribute("AncOriginalCroc", r.Anchored) end
	r:SetAttribute("PresoPorCroc", presos + 1)
	local c = {r = r, a = a, anc = r:GetAttribute("AncOriginalCroc") == true, t0 = os.clock(), tA = 0, juntas = {}, fixas = {}, tJ = 0, ang = 0}
	local lado = nome:match("^Left") or nome:match("^Right"); local perna = nome:find("Foot") ~= nil or nome:find("Leg") ~= nil
	local parte = a:FindFirstChild(nome); local pv = a:GetPivot(); local bocaCF = pv * pg.rel0:Inverse()
	for _, d in ipairs(a:GetDescendants()) do
		local jt = juntaDe(d)
		if jt then
			local l = d.Name:match("^Left") or d.Name:match("^Right"); local quadril, joelho = d.Name:find("Hip") ~= nil, d.Name:find("Knee") ~= nil
			local j
			if table.find(JUNTAS, d.Name) then
				if lado and parte and l == lado and quadril == perna then   -- o membro na boca: o corpo dobra nesta junta
					c.m, c.c0, c.p0 = jt, jt.c0, pv:ToObjectSpace(jt.Part0.CFrame); c.parte = parte; c.membro = bocaCF:ToObjectSpace(parte.CFrame); c.relM = parte.CFrame:ToObjectSpace(jt.Part1.CFrame); local pt = a:FindFirstChild(lado .. (perna and "Foot" or "Hand")); c.ponta = pt and jt.Part1.CFrame:PointToObjectSpace(pt.Position); c.ponto = parte.CFrame:PointToObjectSpace(pv * pg.pontoLocal)
				else j = {m = jt, c0 = jt.c0, f = #c.juntas * 1.7, k = d.Name == "Neck" and 0.35 or 1}; if l then j.op = quadril and {0, 0.6, -0.6, 1.2, -1.2, 1.8, -1.8} or perna and {3, 2.4, 1.8, 3.8} or {0, 0.6, -0.6, 1.2, -1.2, 1.8, -1.8, 2.4, 3} end end   -- presa pela perna: os bracos vao para longe da boca
			elseif joelho and l == lado and nome:find("UpperLeg") then j = {m = jt, c0 = jt.c0, f = 0, k = 0, op = {0, -0.5, -1, -1.5}}
			elseif l and l == lado and quadrilDe(d.Name) == perna and entre(d.Name, nome) then table.insert(c.fixas, {m = jt, c0 = jt.c0, t0 = jt.i.Transform}) end   -- joelho/cotovelo entre a boca e o corpo: a animacao nao dobra mais
			if j then
				local pe = j.op and a:FindFirstChild(l .. ((quadril or joelho) and "Foot" or "Hand")); if pe then j.pe = CFrame.new(jt.C1:PointToObjectSpace(jt.Part1.CFrame:PointToObjectSpace(pe.Position))); j.dobra = 0; j.abre = 0; j.joelho = joelho; j.k *= (quadril or joelho) and 0.3 or 0.6 else j.op = nil end
				table.insert(c.juntas, j)
			end
		end
	end
	table.sort(c.fixas, function(x, y) return (x.m.i.Name:find("Elbow") or x.m.i.Name:find("Knee")) ~= nil and (y.m.i.Name:find("Elbow") or y.m.i.Name:find("Knee")) == nil end)   -- do corpo para a ponta
	if c.m then pg.pontoPreso = function() return c.parte.CFrame * c.ponto end end   -- o ponto mordido agora vai com o membro
	r.Anchored = true; pg.pessoa = c; est.corpo = c
end
function M.soltarCorpo()
	local c = est.corpo; est.corpo = nil; if not c then return end
	for _, j in ipairs(c.juntas) do j.m.por(j.c0) end
	for _, j in ipairs(c.fixas) do j.m.por(j.c0) end
	if c.m then c.m.por(c.c0) end
	if not c.r.Parent then return end
	local n = math.max(0, (c.r:GetAttribute("PresoPorCroc") or 1) - 1)   -- 21/12: outro crocodilo ainda segura = nao mexe na trava
	c.r:SetAttribute("PresoPorCroc", n > 0 and n or nil); if n > 0 then return end
	c.r:SetAttribute("AncOriginalCroc", nil)
	if c.anc then local cf = c.a:GetPivot(); local _, ry = cf:ToOrientation(); c.a:PivotTo(CFrame.new(cf.Position) * CFrame.Angles(0, ry, 0)) end
	c.r.Anchored = c.anc; c.r.AssemblyLinearVelocity = Vector3.zero; c.r.AssemblyAngularVelocity = Vector3.zero
end
function M.corpoNaBoca(pg, cfB)
	local c, P = pg.pessoa, M.PESSOA; local tp = os.clock() - c.t0; local dt = math.min(0.1, tp - c.tA); c.tA = tp
	local u = math.clamp(tp / P.tomba, 0, 1); u = u * u * (3 - 2 * u); local forte = est.esforco and 1.5 or 1
	local giro = CFrame.Angles(0, math.rad(P.lado) * forte * u * math.sin(P.freq * tp), 0)
	local mesmo = cfB                                            -- a parte mordida NAO balanca de lado (engrossaria no vao); so o corpo
	if not c.chao then                                          -- uma vez: altura do chao (ou da superficie)
		local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.RespectCanCollide = true; rp.FilterDescendantsInstances = ignorarMedicao(c.a); rp.IgnoreWater = true
		local hit = workspace:Raycast(cfB.Position + Vector3.new(0, 4, 0), Vector3.new(0, -40, 0), rp); local s2 = medirAgua(cfB.Position)
		c.chao = math.max(hit and hit.Position.Y or -math.huge, s2 and s2 - 1.2 or -math.huge)
	end
	local final                                                  -- para onde vai a parte de que saem bracos e pernas
	if not c.m then c.a:PivotTo(cfB * giro * pg.rel)             -- presa pelo tronco/cabeca: vai inteira com a boca (21/12: pernas e bracos tambem saem do chao)
	else
	-- 1) o membro na boca: do lugar do contato ate o ponto mordido no centro do vao; gira so no eixo das arcadas, ate o quadril
	-- (ou ombro) ficar baixo e para longe do crocodilo, sem entrar no chao
	if #c.fixas > 0 then                                         -- o membro preso estica (cotovelo/joelho retos), como quem e puxado
		local rel = CFrame.identity
		for _, j in ipairs(c.fixas) do local T = j.t0:Lerp(CFrame.identity, u); j.m.por(j.c0 * T * j.m.i.Transform:Inverse()); rel = rel * j.c0 * T * j.m.C1:Inverse() end
		c.relM = rel:Inverse()
	end
	local fora = ((cfB.Position - modelo:GetPivot().Position) * Vector3.new(1, 0, 1)).Unit
	local folga = c.membro * c.ponto; local base = CFrame.new(-folga) * c.membro * c.relM; local junta = base * c.m.C1.Position
	local function custo(th)
		local v = cfB:VectorToWorldSpace(CFrame.Angles(0, th, 0) * junta); local y = cfB.Position.Y + v.Y - c.chao
		local vp = c.ponta and cfB:VectorToWorldSpace(CFrame.Angles(0, th, 0) * (base * c.ponta)).Y + cfB.Position.Y - c.chao or 1   -- 20/12: o pe da perna mordida tambem
		if c.m.i.Name:find("Shoulder") then local d = v * Vector3.new(1, 0, 1); return 5 * math.max(0, 0.6 - y) + 4 * (1 - (d.Magnitude > 0.05 and d.Unit:Dot(fora) or 1)) + 0.3 * math.abs(th) end   -- presa pela mao: o braco sai para a frente da boca (a cabeca nao cai nos dentes)
		return 5 * math.max(0, 0.6 - y) + 10 * math.max(0, 0.6 - vp) + 2 * math.abs(th)       -- atravessado na boca, como foi mordido; gira so se a junta entraria no chao
	end
	local de, ate, passo = -24, 24, 5; if c.escolheu then de, ate, passo = -3, 3, 4 end
	local melhor, ma = nil, c.ang
	for k = de, ate do local th = (c.escolheu and c.ang or 0) + math.rad(k * passo); local x = custo(th) + math.abs(k) * 0.005; if not melhor or x < melhor then melhor = x; ma = th end end
	if c.escolheu then c.ang += math.clamp(ma - c.ang, -2.5 * dt, 2.5 * dt) else c.ang = ma; c.escolheu = true; log("CORPO PRESO: membro gira %.0f graus nos dentes", math.deg(ma)) end
	local W = mesmo * CFrame.new(folga * (1 - u)) * CFrame.Angles(0, c.ang * u, 0) * base
	-- 2) o corpo, deitado a partir da junta: a ponta comprida cai ate o chao e sobe/desce se debatendo
	local H = W * c.m.C1.Position; local praFora = (H - cfB.Position) * Vector3.new(1, 0, 1); praFora = (praFora.Magnitude > 0.05 and praFora.Unit or fora) + 1.5 * fora; praFora = praFora.Magnitude > 0.1 and praFora.Unit or fora
	local ombro = c.m.i.Name:find("Shoulder") ~= nil; local Y = ombro and -praFora or praFora
	local pe0 = c.a:GetPivot() * c.p0; c.zs = c.zs or ((W * c.m.C1 * c.c0:Inverse()).ZVector.Y >= 0 and 1 or -1)
	local Z = Vector3.new(0, c.zs, 0); local comp = ombro and 4.6 or 3.2
	local luta = math.rad(P.sobe) * forte * (0.5 - 0.5 * math.cos(P.freq * math.max(0, tp - P.tomba))) - math.asin(math.clamp((H.Y - c.chao - 1.15) / comp, -0.45, 0.6))
	local deitado = giro * CFrame.fromAxisAngle(Y:Cross(Vector3.yAxis), (ombro and -1 or 1) * luta) * CFrame.fromMatrix(Vector3.zero, Y:Cross(Z), Y, Z)
	-- presa pela perna: meio de lado, com a perna livre para CIMA (longe dos dentes e do chao)
	if not ombro then local direita = c.m.i.Name:find("Right") ~= nil; local R0 = deitado.RightVector.Unit; local alvoX = direita and -1 or 1
		c.vira = c.vira or (function() local g = math.rad(P.vira); local y1 = (CFrame.fromAxisAngle(deitado.UpVector, g) * R0).Y * alvoX; return y1 >= 0 and g or -g end)()
		deitado = CFrame.fromAxisAngle(deitado.UpVector, c.vira) * deitado end
	c.r0 = c.r0 or pe0.Rotation; local rot = c.r0:Lerp(deitado, u)
	local p0 = rot + (H - rot * c.c0.Position)
	c.a:PivotTo(p0 * c.p0:Inverse()); c.m.por(p0:Inverse() * W * c.m.C1 * c.m.i.Transform:Inverse())
	final = deitado + (H - deitado * c.c0.Position)
	end
	-- 3) braco, perna livre e cabeca balancam; a perna livre e o joelho dobram (e os bracos) para nada entrar no chao
	if tp - c.tJ >= P.passo then
		c.tJ = tp; local agora0 = final and c.a:GetPivot() * c.p0   -- escolhe olhando para onde o corpo vai parar
		for _, j in ipairs(c.juntas) do
			if j.op then
				local bom, qx, qz = nil, 0, 0; local O0 = j.m.Part0.CFrame * j.c0; local O = (j.joelho or not final) and O0 or final * agora0:ToObjectSpace(j.m.Part0.CFrame) * j.c0; local pe = j.m.i.Transform * j.pe; local o1 = mesmo:PointToObjectSpace(O.Position)
				for _, x in ipairs(j.op) do for _, z in ipairs(j.joelho and {0} or {0, 0.6, -0.6}) do
					local tip = (O * CFrame.Angles(x, 0, z) * pe).Position; local yJa = u < 1 and (O0 * CFrame.Angles(x, 0, z) * pe).Position.Y or tip.Y   -- 21/12: na queda, o pe/mao tambem nao entra no chao no caminho
					local t1 = mesmo:PointToObjectSpace(tip); local perto = math.huge
					for t = j.joelho and 0.5 or 0.25, 1, 0.25 do local q = o1:Lerp(t1, t); local fz = math.max(0, math.abs(q.Z) - 1.6); perto = math.min(perto, math.sqrt(q.X * q.X + fz * fz)) end   -- fora da boca (nao encosta no membro mordido)
					local k = 8 * math.max(0, 0.9 + c.chao - math.min(tip.Y, yJa)) + 25 * math.max(0, (j.joelho and 0.9 or 1.25) - perto) + 0.25 * (math.abs(x) + math.abs(z)) + 0.15 * (math.abs(x - j.dobra) + math.abs(z - j.abre))
					if not bom or k < bom then bom = k; qx = x; qz = z end
				end end
				j.dobra += math.clamp(qx - j.dobra, -0.5, 0.5); j.abre += math.clamp(qz - j.abre, -0.4, 0.4)
			end
			local bx, bz = u * P.membro * forte * j.k * math.sin(tp * 9 + j.f), 0.3 * u * P.membro * j.k * math.sin(tp * 7 + j.f)
			if j.op and (j.m.Part0.CFrame * j.c0 * CFrame.Angles(j.dobra + bx, 0, j.abre + bz) * j.m.i.Transform * j.pe).Position.Y < c.chao + 0.7 then bx = 0; bz = 0 end   -- o balanco nao enfia mao nem pe no chao
			local X, Z = (j.dobra or 0) + bx, (j.abre or 0) + bz
			if j.op then                                         -- 21/12: ultima conferencia: mao ou pe abaixo do chao agora = dobra o minimo que o tira de la
				local b0 = j.m.Part0.CFrame * j.c0; local pe = j.m.i.Transform * j.pe; local function y(x) return (b0 * CFrame.Angles(x, 0, Z) * pe).Position.Y - c.chao end
				local yb = y(X); if yb < 0.5 then local x0 = X
					for k = 1, 9 do for _, sg in ipairs(j.joelho and {-1} or {1, -1}) do local x = x0 + sg * k * 0.35; if (not j.joelho or x > -2) and yb < 0.6 then local yx = y(x); if yx > yb then X = x; yb = yx end end end end
					j.dobra = X - bx end
			end
			j.m.por(j.c0 * CFrame.Angles(X, 0, Z))
		end
	end
end
vigiaAlvo = function(g)
	table.insert(est.cons, RS.Heartbeat:Connect(function(dt)
		if est.gen ~= g or not est.alvo then return end
		if not alvoValido(est.alvo) then M.cancelar("alvo_removido_ou_derrotado"); return end
		local mand = osso("Mandibula").TransformedWorldCFrame
		if est.pegada then                                         -- 20/11 PEGADA REAL: preso ao referencial da BOCA (centro do vao)
			local pg = est.pegada; local b = E.boca(modelo); local cfB = cfBoca(b, pg.d, pg.alfa)
			if not pg.grande then
				if pg.relF then                                    -- 03/12 agua: presa vindo ate a boca (suave)
					local u = math.min(1, (os.clock() - pg.tPuxar) / 0.25); u = u * u * (3 - 2 * u)
					pg.rel = pg.rel0:Lerp(pg.relF, u); if u >= 1 then pg.rel = pg.relF; pg.relF = nil end
				end
				local w = (est.fase == "segurando") and lutaW(pg) or CFrame.identity
				if pg.pessoa then return M.corpoNaBoca(pg, cfB) end   -- 20/12: pessoa presa acompanha a boca
				est.alvo:PivotTo(cfB * pg.rel * w)
				if est.fase == "segurando" then local L = CFG.Agarrao.luta; mexerPatas(est.alvo, est.debatendo and L.patas_forte or L.patas_rad, est.debatendo and 17 or 12) end
				return end
			-- presa grande: o ponto agarrado fica no centro da boca; o corpo fica no chao e vira para tras (arrastado)
			local cf = est.alvo:GetPivot(); local _, ry = cf:ToOrientation(); local rot = CFrame.Angles(0, ry, 0)
			local loc = -pg.local_ * Vector3.new(1, 0, 1); local atras = (cf.Position - cfB.Position) * Vector3.new(1, 0, 1)
			if loc.Magnitude > 0.5 and atras.Magnitude > 0.5 then
				local w, t = rot:VectorToWorldSpace(loc).Unit, atras.Unit
				local dd = math.atan2(w:Cross(t).Y, w:Dot(t)); local passo = CFG.Agarrao.giro_corpo * dt
				rot = CFrame.Angles(0, math.clamp(dd, -passo, passo), 0) * rot
			end
			est.alvo:PivotTo(CFrame.new(cfB.Position - rot:VectorToWorldSpace(pg.local_)) * rot)
			return
		end
		if not est.ponto then
			-- alvo pequeno: acompanha a mandibula no encaixe medido no contato (gira junto no Giro)
			est.alvo:PivotTo(mand * est.rel); return
		end
		-- 19/11 PONTO DE MORDIDA (alvo grande): so o ponto mordido segue os dentes; o corpo fica em pe, na altura do contato,
		-- e vira aos poucos para ficar ATRAS da mordida (arrastado), em vez de girar inteiro com a mandibula
		local ponta = mand * Vector3.new(0, CFG.Agarrao.ponta, 0)
		local cf = est.alvo:GetPivot(); local _, ry = cf:ToOrientation(); local rot = CFrame.Angles(0, ry, 0)
		local loc = -est.ponto * Vector3.new(1, 0, 1)                -- do ponto mordido ao centro do corpo (local)
		local atras = (cf.Position - ponta) * Vector3.new(1, 0, 1)
		if loc.Magnitude > 0.5 and atras.Magnitude > 0.5 then
			local w, t = rot:VectorToWorldSpace(loc).Unit, atras.Unit
			local d = math.atan2(w:Cross(t).Y, w:Dot(t)); local passo = CFG.Agarrao.giro_corpo * dt
			rot = CFrame.Angles(0, math.clamp(d, -passo, passo), 0) * rot
		end
		local pos = ponta - rot:VectorToWorldSpace(est.ponto)
		est.alvo:PivotTo(CFrame.new(pos.X, est.yFix, pos.Z) * rot)
	end))
end

-- ================================================================ ARREMESSO (20/11 r2) [PROPOSTA]
-- Usuario: "ele deve jogar a criatura presa mais pra longe". Fim da pegada: o crocodilo da uma sacudida DE LADO (corpo e
-- cabeca giram `giro` graus acelerando, a presa ainda presa no vao), solta no pico e a presa voa em arco ~8 studs para
-- o lado/frente, cai (PvE: Caido 1,5 s e levanta; sem dano na queda). PvP: metade da distancia e sem queda.
-- Presa ancorada (bonecos) = arco por script; presa com fisica = velocidade balistica no servidor.
local aplicarQueda                                         -- (definida mais abaixo, no controle por porte)
local function chaoEm(p, ignorar)
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.RespectCanCollide = true; rp.FilterDescendantsInstances = ignorarMedicao(table.unpack(ignorar or {}))
	local hit = workspace:Raycast(p + Vector3.new(0, 15, 0), Vector3.new(0, -60, 0), rp)
	return hit and hit.Position.Y or (modelo:GetPivot().Y - C_.pivo)
end
local function lancar(a, pg, lado, pvp)
	local A = CFG.Arremesso; local fator = pvp and A.pvp_fator or 1
	local cfC = modelo:GetPivot()
	local dir = ((cfC.RightVector * lado * A.lateral + cfC.LookVector * A.frente) * Vector3.new(1, 0, 1)).Unit
	local ini = a:GetPivot(); local dist, alt, T = A.distancia * fator, A.altura * fator, A.voo * math.sqrt(fator)
	local alvoXZ = ini.Position + dir * dist
	local yFim = chaoEm(alvoXZ, {modelo, a}) + (pg.altChao or 0)
	local fim = CFrame.new(alvoXZ.X, yFim, alvoXZ.Z) * CFrame.Angles(0, (pg.ry0 or 0) - lado * math.rad(35), 0)
	log("ARREMESSO: %s para o lado %s, %.1f studs (arco %.1f, %.2f s)%s", a.Name, lado > 0 and "E" or "D", dist, alt, T, pvp and " [PvP: metade, sem queda]" or "")
	local raiz = a:FindFirstChild("HumanoidRootPart") or a.PrimaryPart
	if raiz and not raiz.Anchored then                         -- presa com fisica: velocidade balistica (servidor e dono da rede no lance)
		local g = workspace.Gravity; local dy = yFim - ini.Y
		pcall(function() raiz:SetNetworkOwner(nil) end)
		raiz.AssemblyLinearVelocity = dir * (dist / T) + Vector3.new(0, (dy + 0.5 * g * T * T) / T, 0)
		task.delay(T, function() if a.Parent and (not pvp or A.pvp_queda) then aplicarQueda(a, A.queda) end end)
		return
	end
	local eixo = dir:Cross(Vector3.yAxis); local cambalhota = pvp and 0 or (math.pi * 2 * lado)
	local rot0 = ini - ini.Position; local rot1 = fim - fim.Position
	task.spawn(function()
		local t = 0
		while t < T do
			t += RS.Heartbeat:Wait(); if not a.Parent then return end
			local u = math.min(1, t / T)
			local p = ini.Position:Lerp(fim.Position, u) + Vector3.new(0, 4 * alt * u * (1 - u), 0)
			a:PivotTo(CFrame.new(p) * CFrame.fromAxisAngle(eixo, cambalhota * u) * rot0:Lerp(rot1, u))
		end
		a:PivotTo(fim)
		log("ARREMESSO: %s caiu a %.1f studs da soltura", a.Name, ((fim.Position - ini.Position) * Vector3.new(1, 0, 1)).Magnitude)
		if not pvp or A.pvp_queda then aplicarQueda(a, A.queda) end
	end)
end
-- r3 (usuario "Fazer os clipes"): clipe ArremessarPresaE/D (par _Boca0/_Boca1 na abertura da pegada) arma e chicoteia a
-- cabeca; o corpo gira so `giro_clipe` graus junto da chicotada; o evento "solta" do clipe solta e lanca a presa.
-- 02/12 lote Mordida/agarrao: SEM cavaleiro, o repouso (Espreita na agua) entra 0,35 s antes do fim de um clipe nao laco
-- que termina o poder (mordida sem pegar, arremesso, SoltarPresa), como no fim da Cauda: no observador o fim do clipe e local
-- e o repouso chega pela rede (lacuna com pose de bind). M.cancelar mantem esse repouso (est.restoJa). RETORNO: nao chamar.
local function restoAoFim(g, f, cond)
	if est.montadoFase == "montado" or not f then return end
	table.insert(est.cons, RS.Heartbeat:Connect(function()
		if est.gen ~= g or est.restoJa or not f.IsPlaying or f.Length <= 0 then return end
		if cond and not cond() then return end
		if f.TimePosition >= f.Length - 0.35 then
			est.restoJa = M.clipeLivre(); T.faixa(est.restoJa):Play(0.3)
		end
	end))
end
local function temClipeArr(lado)
	local n = "Crocodilo_ArremessarPresa" .. (lado > 0 and "E" or "D")
	return PASTA.Animacoes:FindFirstChild(n .. "_Boca0") and PASTA.Animacoes:FindFirstChild(n .. "_Boca1") and n
end
local function antecedenciaArr() return temClipeArr(1) and CFG.Arremesso.solta_clipe or CFG.Arremesso.giro_dur end
-- 22/12 lote "Acertos do Crocodilo": giros no lugar (Cauda de Mare, sacudida/arremesso do Agarrao, luta na pegada, chacoalhao)
-- tambem nao entram em obstaculo solido. Tenta o novo giro; se a malha entrar em algo solido, fica na ultima pose boa (o giro
-- volta a andar quando sair do obstaculo). RETORNO: GIRO_SOLIDO = false.
local GIRO_SOLIDO = true
local function girarSeguro(cfNovo)
	local antes = modelo:GetPivot(); modelo:PivotTo(cfNovo)
	if GIRO_SOLIDO and entrouSolido(antes) then return false end
	return true
end
-- sacudida + soltura + lancamento; devolve true se arremessou (ja soltou a presa), false se so deve soltar como antes;
-- 2o retorno = faixa do clipe de arremesso (quem chama espera ela terminar em vez de tocar SoltarPresa)
local function arremessar(g, cena)
	local A = CFG.Arremesso; local a, pg, pvp = est.alvo, est.pegada, est.pvp
	if not a or not pg or (cena == "agua" and not A.agua) then return false end
	local lado = (pg.pose == "ladoE" and 1) or (pg.pose == "ladoD" and -1) or (math.random() < 0.5 and 1 or -1)
	local clipe = temClipeArr(lado)
	if clipe then
		local f1 = tocarPar(clipe, pg.w or 0.5, 0.15)
		local solto = false
		local con = f1:GetMarkerReachedSignal("solta"):Connect(function() solto = true end)
		est.mov = (est.mov or 0) + 1; local tok = est.mov
		local base = modelo:GetPivot(); local ang = math.rad(A.giro_clipe)
		log("ARREMESSO: clipe %s (arma e chicoteia), corpo gira %.0f graus", clipe, A.giro_clipe)
		local t = 0
		while not solto and t < 1.5 do                         -- corpo acompanha a chicotada (0,30 -> evento solta)
			t += RS.Heartbeat:Wait()
			if est.gen ~= g or est.mov ~= tok or est.alvo ~= a then con:Disconnect(); return est.alvo ~= a end
			local u = math.clamp((f1.TimePosition - 0.30) / math.max(0.05, A.solta_clipe - 0.30), 0, 1)
			girarSeguro(base * CFrame.Angles(0, -lado * ang * u * u, 0))   -- 22/12: era PivotTo
		end
		con:Disconnect()
		soltar("arremesso"); lancar(a, pg, lado, pvp)
		moverPivo(base, A.volta_dur)
		return true, f1
	end
	est.mov = (est.mov or 0) + 1; local tok = est.mov
	local base = modelo:GetPivot(); local ang = math.rad(A.giro); local t = 0
	while t < A.giro_dur do                                    -- acelera (u^2): a velocidade maxima e no instante da soltura
		t += RS.Heartbeat:Wait()
		if est.gen ~= g or est.mov ~= tok or est.alvo ~= a then return est.alvo ~= a end
		local u = math.min(1, t / A.giro_dur)
		girarSeguro(base * CFrame.Angles(0, -lado * ang * u * u, 0))   -- 22/12: era PivotTo
	end
	soltar("arremesso")
	lancar(a, pg, lado, pvp)
	moverPivo(base, A.volta_dur)                               -- volta ao rumo enquanto a presa voa
	return true
end

-- ================================================================ Mordida de Agarrao
-- aproximacao (terra: MordidaLateral do lado do alvo; agua: desce a profundidade de teste e da o BoteAquatico; a Mordida
-- basica fica separada) -> contato no evento fecha_boca (alcance medido no servidor da PONTA DOS DENTES ao centro do
-- alvo) -> sustentacao (SegurarPresa / SegurarPresaAgua) -> SoltarPresa (marcador solta libera; cancelamento/remocao soltam na hora)
local function nadarAdiante(g, v0, dur, motivo)       -- P4b: errou o bote = continua nadando e desacelera, sem travar
	local atual
	local function tocarSe(nome) if atual ~= nome then atual = nome; T.tocar(nome, 0.3, nil, 0.3) end end   -- 09/12 troca cruzada
	-- 09/12 lote "visivel para todos" (medido no observador): o repouso que entrou por baixo do bote sai quando o nado entra;
	-- sem apagar est.restoJa, M.cancelar achava que ele ainda tocava e o corpo ficava SEM animacao ate a proxima acao
	est.restoJa = nil
	tocarSe("Crocodilo_Nado")
	local t = 0
	local curva, livre, naCurva = nil, 0, 0                   -- lado da curva, tempo com a frente livre, tempo na curva
	while est.gen == g and t < dur do
		local dt = RS.Heartbeat:Wait(); if est.gen ~= g then return end; t += dt
		local cf = modelo:GetPivot()
		local function fundoOk(dir) local s2, f2 = medirAgua(cf.Position + dir * CFG.Submersao.olhar_frente); return s2 and s2 - f2 >= C_.olhos, s2 end
		local okF, s2 = fundoOk(cf.LookVector)
		local v = v0 * math.max(0, 1 - t / dur) ^ 1.5                    -- max(0): base negativa ^1,5 = NaN (jogava o modelo no infinito)
		if not okF then                                                       -- beira a frente: vira para o lado com agua
			if not curva then curva = fundoOk((cf * CFrame.Angles(0, math.rad(60), 0)).LookVector) and "E" or "D"; naCurva = 0 end
			local okE = curva == "E"; livre = 0                    -- 09/12: o lado escolhido vale a curva inteira
			cf = cf * CFrame.Angles(0, math.rad((okE and 1 or -1) * 75) * dt, 0); v = v * 0.35
			tocarSe(okE and "Crocodilo_CurvaAquaticaEsquerda" or "Crocodilo_CurvaAquaticaDireita")
		else
			-- 09/12: a beira "aparece e some" quadro a quadro; trocar Nado/Curva a cada vez recomecava o clipe (tranco de 24 graus)
			livre += dt
			if not curva or (livre >= 1.2 and naCurva >= 0.8) then curva = nil; tocarSe("Crocodilo_Nado") end
		end
		naCurva += dt
		local sAqui = medirAgua(cf.Position) or s2 or cf.Y
		local alvoY = yEspreita(sAqui); local yy = cf.Y + (alvoY - cf.Y) * math.min(1, dt * 3)      -- assenta na espreita sem salto
		local cfAntesS = cf
		cf = naAltura(cf + cf.LookVector * v * require(game:GetService("ServerScriptService"):WaitForChild("AgarraoPorTamanho")).fator(modelo) * dt, yy); modelo:PivotTo(cf)
		if entrouSolido(cfAntesS) then cf = cfAntesS; v = 0 end           -- 21/12: para no obstaculo solido
		BASE = naAltura(cf, alvoY)
	end
	if est.gen == g then M.cancelar(motivo) end
end
-- 26/11 CONTATO DOS DENTES (correcao "nenhum poder funciona"): mede nos OSSOS REAIS da boca (Cabeca/Mandibula deformadas)
-- se a superficie do corpo do alvo esta DENTRO do vao entre as arcadas abertas, ao longo da boca (d = 2,5 ... ponta).
-- 0 = os dentes encostam/entram no corpo. Antes era a distancia do meio da boca a caixa do alvo (dava dano a 2-4 studs).
local D_BOCA = {1.75, 2.45, 3.15, 3.85}   -- 07/12 P1: x 0,70 (antes 2,5/3,5/4,5/5,5)
if CFG.Idade then for i, v in ipairs(D_BOCA) do D_BOCA[i] = v * CFG.Idade.boca end end   -- 20/12 Idades: pontos da boca no tamanho dela
local function bocaNoCorpo(alvo)
	local b = E.boca(modelo); local melhor, mp = math.huge, nil
	for _, d in ipairs(D_BOCA) do
		local p = E.pontoBoca(b, d, E.ALFA_MAX)
		local dd = contatoCorpo(alvo, p) - math.max(0, E.folga(E.ALFA_MAX, d)) / 2
		if dd < melhor then melhor, mp = dd, p end
	end
	return math.max(0, melhor), mp
end
M.bocaNoCorpo = bocaNoCorpo
-- 10/12 lote "Movimento vivo": a mordida de quem NAO cabe na boca (so dano, sem prender) tambem exige os dentes no corpo. Na
-- agua o corpo fica parado (decisao 03/12) e ninguem conferia: dava dano com a boca a ate 3 studs. RETORNO: apagar as chamadas.
local function mordidaEncosta(alvo)
	local dd = bocaNoCorpo(alvo); return dd <= CFG.Agarrao.contato_raio, dd
end
M.mordidaEncosta = mordidaEncosta
-- leva a boca ate encostar no corpo com passos curtos do corpo (sem estalo), no maximo `maxCorr` no plano (e `subir`
-- na vertical, so na agua); para se um obstaculo de terreno estiver entre a boca e o alvo. Devolve a distancia final.
local function encostarBoca(g, alvo, agua, maxCorr)
	if agua then                                                  -- 03/12 decisao do usuario: na agua o corpo nao se mexe
		local dd = bocaNoCorpo(alvo); return dd, dd <= CFG.Agarrao.contato_raio and "encostou" or "longe (corpo parado na agua)"
	end
	local p0 = modelo:GetPivot().Position; local subiu = 0
	for _ = 1, 16 do
		local dd, mp = bocaNoCorpo(alvo)
		if dd <= CFG.Agarrao.contato_raio then return dd, "encostou" end
		local c = centro(alvo); if not c then return dd, "sem_alvo" end
		local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Include; rp.FilterDescendantsInstances = {workspace.Terrain}; rp.IgnoreWater = true
		local ob = workspace:Raycast(mp, c - mp, rp)
		if ob and M.ehAnimal(alvo) and (ob.Position - c).Magnitude < 2 then ob = nil end   -- 21/12: o centro do lobo fica nos pes: o chao embaixo dele nao e obstaculo (a mordida era anulada sem fim)
		if ob then return dd, "obstaculo" end
		local v = c - mp; if not agua then v = v * Vector3.new(1, 0, 1) end
		if v.Magnitude < 0.05 then return dd, "sem_direcao" end
		local passo = v.Unit * math.min(dd + 0.05, 0.35)
		if agua then local py = math.clamp(passo.Y, -0.35, math.max(0, CFG.Agarrao.subir_agua - subiu)); passo = Vector3.new(passo.X, py, passo.Z); subiu += math.max(0, py) end
		local novo = modelo:GetPivot().Position + passo
		if ((novo - p0) * Vector3.new(1, 0, 1)).Magnitude > maxCorr then return dd, "longe" end
		local cfAntesS = modelo:GetPivot()
		BASE = modelo:GetPivot() + passo; modelo:PivotTo(BASE)
		if entrouSolido(cfAntesS) then BASE = cfAntesS; return dd, "obstaculo" end   -- 21/12: corpo nao entra em solido
		RS.Heartbeat:Wait()
		if est.gen ~= g then return math.huge, "cancelado" end
	end
	local dd = bocaNoCorpo(alvo); return dd, dd <= CFG.Agarrao.contato_raio and "encostou" or "longe"
end
-- 14/12 decisao do usuario: ARRASTO durante o agarrao. Segurando a presa viva EM TERRA (so PvE: jogador nao e arrastado), o
-- crocodilo anda de RE puxando a presa pela boca: selvagem/sozinho = para a agua mais perto; montado = quando o cavaleiro puxa
-- para tras. Para ao chegar na agua ou depois de `max` studs. Clipe ArrastarPresa (ja publicado, boca travada como a do par) no
-- lugar do par de sustentacao; parado, o par volta com o mesmo peso da pegada. Numeros PROVISORIOS.
-- RETORNO: CFG.Agarrao.arrasto.ativo = false (ou apagar esta funcao e a chamada "arrastar(dt, cena)").
local function aguaPerto(pos, raio)
	for r = 4, raio, 4 do
		local melhor, dm = nil, math.huge
		for i = 0, 15 do
			local a = i * math.pi / 8; local p = pos + Vector3.new(math.cos(a), 0, math.sin(a)) * r
			if medirAgua(p) then local d = (p - pos).Magnitude; if d < dm then melhor, dm = p, d end end
		end
		if melhor then return melhor end
	end
	return nil
end
local function pararArrasto(fade)
	if not est.arrastando then return end
	est.arrastando = false
	local f = est.arrSom; est.arrSom = nil; if f and f.IsPlaying then f:Stop(fade or 0.25) end   -- so a faixa que o arrasto tocou
	if est.arrPar then for _, x in ipairs(est.arrPar) do if x.IsPlaying then x:Stop(fade or 0.25) end end; est.arrPar = nil end
	if est.pegada and est.pegada.w then pesoPar(est.pegada.w, fade or 0.25) end
end
local function arrastar(dt, cena)
	local A = CFG.Agarrao.arrasto
	if not A or A.ativo == false or est.pvp or cena == "agua" or est.naAgua or not est.alvo or ehPvP(est.alvo) then return end
	est.baseLuta = est.baseLuta or modelo:GetPivot()
	local b = est.baseLuta
	local tras = -Vector3.new(b.LookVector.X, 0, b.LookVector.Z).Unit
	local quer
	if montado() then
		local md = est.tRumo and os.clock() - est.tRumo < 0.5 and est.dirMont; local d = md and Vector3.new(md.X, 0, md.Z)
		if d and d.Magnitude > 0.1 and d.Unit:Dot(tras) > A.cos_re then quer = d.Unit end
	else
		if est.arrAgua == nil then est.arrAgua = aguaPerto(b.Position, A.raio_agua) or false
			log("ARRASTO: %s", est.arrAgua and string.format("agua a %.1f studs", (est.arrAgua - b.Position).Magnitude) or "sem agua perto (nao arrasta)") end
		if est.arrAgua then local v = (est.arrAgua - b.Position) * Vector3.new(1, 0, 1); if v.Magnitude > 0.5 then quer = v.Unit end end
	end
	local andou = est.arrAndou or 0
	if not quer or andou >= A.max or medirAgua(b.Position) then
		if est.arrastando then log("ARRASTO parou: %.1f studs (%s)", andou, andou >= A.max and "limite" or (medirAgua(b.Position) and "chegou na agua" or "sem comando")) end
		pararArrasto(); return
	end
	local ang = math.atan2(tras:Cross(quer).Y, tras:Dot(quer)); local passo = math.rad(A.giro) * dt
	local rot = CFrame.Angles(0, math.clamp(ang, -passo, passo), 0) * b.Rotation
	local v = A.vel * math.max(0, math.cos(ang))
	local re = -Vector3.new(rot.LookVector.X, 0, rot.LookVector.Z).Unit
	local nb = M.noChao(CFrame.new(b.Position + re * v * dt) * rot, dt)
	est.baseLuta = nb; BASE = nb; est.arrAndou = andou + v * dt
	if not est.arrastando then
		est.arrastando = true; log("ARRASTO comeca (%s)", montado() and "cavaleiro puxou para tras" or "para a agua")
		-- 14/12 medido: com o ArrastarPresa puro a boca fechava mais que a da pegada (dentes 1,19 dentro da presa; parado 0,27).
		-- Agora toca o PAR "Arrastar<base>_Boca0/1" (patas/corpo/cauda do ArrastarPresa + pescoco/cabeca/mandibula do par da
		-- pegada) com o mesmo peso da pegada; o ArrastarPresa fica por baixo com peso minimo so para o som de arrasto.
		local sp = A.vel / A.vel_clipe; local nb0 = est.par and est.par[3] and ("Crocodilo_Arrastar" .. est.par[3]:sub(11))
		if est.par then est.par[1]:AdjustWeight(0.001, 0.25); est.par[2]:AdjustWeight(0.001, 0.25) end
		if nb0 and PASTA.Animacoes:FindFirstChild(nb0 .. "_Boca0") then
			local w = est.pegada and est.pegada.w or 0.5
			local a0, a1 = T.faixa(nb0 .. "_Boca0"), T.faixa(nb0 .. "_Boca1")
			a0:Play(0.25, math.max(0.001, 1 - w), sp); a1:Play(0.25, math.max(0.001, w), sp); est.arrPar = {a0, a1}
		end
		-- montado (T.parcial) as patas ja tocam o ArrastarPresa inteiro na locomocao (som incluso): sem a copia #cabeca dele
		if not (est.arrPar and T.parcial) then est.arrSom = T.faixa("Crocodilo_ArrastarPresa"); est.arrSom:Play(0.25, est.arrPar and 0.001 or 1, sp) end
	end
end
-- 18/12: so aviso visual de que os dentes fecharam na presa (o cliente desenha apenas na skin lendaria)
-- 25/12 (regra do usuario): so bloqueio perfeito ou dash livram o jogador do Agarrao; quem decide e ServerStorage.Golpe_Especial (Armas_Servidor).
-- Aparado na hora exata, o crocodilo fica de boca aberta e nao agarra de novo por 1,5 s [PROVISORIO]. Sem o Golpe_Especial no lugar = como antes.
function M.desviou(a, desde)
	local f = game:GetService("ServerStorage"):FindFirstChild("Golpe_Especial"); if not f or not M.ehPessoa(a) then return false end
	local ok, r = pcall(f.Invoke, f, a, "prende", modelo, desde); if not ok or not r then return false end
	if r == "perfeito" then est.bocaAbertaAte = os.clock() + 1.5 end
	log("AGARRAO EVITADO por %s: %s", a.Name, r); M.ultimoDesvio = r; return true
end
-- 26/12 "Ninhos dificeis": mordida SEM parar de correr (so a cabeca, por cima da corrida), atras do ladrao do ovo. Um acerto por mordida.
function M.mordidaCorrendo(a, naBoca)
	if est.poder or est.montadoFase then return false end
	local p0 = T.parcial; T.parcial = true; local ok, f = pcall(T.faixa, "Crocodilo_Mordida"); T.parcial = p0; if not ok then return false end
	f:Play(0.08, 1, 1.5)
	task.delay(0.28, function()
		local h = M.humDe(a); if not h or h.Health <= 0 or not naBoca() or (a:GetAttribute("EsquivaAte") or 0) > workspace:GetServerTimeNow() then return end
		ferir(a, CFG.Agarrao.dano_contato, "Mordida"); M.avisoPega()
	end)
	return true
end
-- 29/12 regra unica de tamanho: os outros animais ficam presos na mordida, no proprio lugar (menor o tempo todo, parecido escapa antes); maior so fica lento e colossal so leva a mordida
function M.segurarPorTamanho(g, alvo, cena)
	local im = alvo:GetAttribute("ImuneAgarraoAte"); if im and agora() < im then return false end
	local AG = require(game:GetService("ServerScriptService"):WaitForChild("AgarraoPorTamanho")); local c, dur = AG.prender(modelo, alvo, "crocodilo", CFG.Agarrao.animal_seg or 3); if c == "colossal" or c == "maior" then return false end
	est.prendeAnimal = g; est.fase = "segurando_animal"; local base = modelo:GetPivot()
	tocarPar(cena == "agua" and "Crocodilo_SegurarPresaAgua" or "Crocodilo_SegurarPresa", 0.5, 0.15); log("PRENDEU %s (%s) por %.1f s", alvo.Name, c, dur)
	task.spawn(function()
		local t, tk, tb, andou = 0, 0, 0, 0
		while est.gen == g and t < dur and alvo.Parent and alvoValido(alvo) do
			local dt = RS.Heartbeat:Wait(); if est.gen ~= g or not alvo.Parent then break end
			t += dt; tk += dt; if tk >= 0.5 then tk -= 0.5; ferir(alvo, CFG.Agarrao.dano_por_segundo * 0.5, "MordidaAgarrao") end
			tb += dt; if tb >= 0.06 and cena ~= "agua" and andou < 4 then tb = 0   -- 29/12: o animal preso ainda vira o corpo; a boca vai junto para nao abrir vao
				local dd, mp = bocaNoCorpo(alvo); local c = centro(alvo); local v = mp and c and (c - mp) * Vector3.new(1, 0, 1)
				if v and dd > CFG.Agarrao.contato_raio and v.Magnitude > 0.05 then
					local passo = math.min(dd, 0.35, 4 - andou); local novo = base + v.Unit * passo; andou += passo
					if girarSeguro(novo) then base = novo; BASE = novo else andou = 4 end
				end
			end
			girarSeguro(base * CFrame.Angles(0, math.rad(CFG.Agarrao.luta.croc_forte_graus * 0.5) * math.sin(t * 6.5), 0))
		end
		AG.soltar(alvo, "crocodilo"); if alvo.Parent then alvo:SetAttribute("ImuneAgarraoAte", agora() + 8) end
		if est.gen == g then est.prendeAnimal = nil; modelo:PivotTo(base); M.cancelar("soltou_animal") end
	end)
	return true
end
-- 26/12 (decisao do usuario de 21/12, "So lobos pequenos"): animal de outro sistema que expoe SerPreso (Filhote e Jovem do lobo) fica preso
-- na boca por `animal_seg`. O script dele para o corpo; aqui o corpo so acompanha a boca: pequeno pelo meio do corpo, maior pela perna.
function M.segurarAnimal(g, alvo, cena)
	local fn = alvo:FindFirstChild("SerPreso"); if CFG.Idade and not CFG.Idade.poderes.Agarrao then return false end
	if not (fn and fn:IsA("BindableFunction")) then return M.segurarPorTamanho(g, alvo, cena) end
	local im = alvo:GetAttribute("ImuneAgarraoAte"); if im and agora() < im then return false end
	local ok, ossos, esp = pcall(fn.Invoke, fn, modelo, "pode"); if not ok or type(ossos) ~= "table" then return false end
	local d = E.DS[6]; local b = E.boca(modelo); local meio = E.pontoBoca(b, d, E.ALFA_MAX); local os_, md = nil, 5
	for _, n in ipairs(ossos) do
		local o = alvo:FindFirstChild(n, true); local q = o and o:IsA("Bone") and (o.TransformedWorldCFrame.Position - meio).Magnitude
		if q and q < md then os_, md = o, q end
	end
	if not os_ then return false end
	local alfa = E.ALFA_MAX; for a = 0, E.ALFA_MAX, 1 do if E.folga(a, d) >= esp - CFG.Agarrao.cravar then alfa = a; break end end
	local dur = CFG.Agarrao.animal_seg or 3; local okP, foi = pcall(fn.Invoke, fn, modelo, dur); if not okP or not foi then return false end
	est.prendeAnimal = g; est.fase = "segurando_animal"; local base = modelo:GetPivot(); local piv0 = alvo:GetPivot(); local esc = alvo:GetScale()
	tocarPar(cena == "agua" and "Crocodilo_SegurarPresaAgua" or "Crocodilo_SegurarPresa", alfa / E.ALFA_MAX, 0.15)
	log("PRENDEU %s pequeno pelo osso %s (a %.2f da boca, espessura %.2f, abertura %.0f) por %.1f s", alvo.Name, os_.Name, md, esp, alfa, dur)
	local perna, tras = #ossos > 1, os_.Name:find("Canela") ~= nil
	task.spawn(function()
		local t, tk = 0, 0
		while est.gen == g and t < dur and alvo.Parent and alvoValido(alvo) do
			local dt = RS.Heartbeat:Wait(); if est.gen ~= g or not alvo.Parent then break end
			t += dt; tk += dt; if tk >= 0.5 then tk -= 0.5; ferir(alvo, CFG.Agarrao.dano_por_segundo * 0.5, "MordidaAgarrao") end
			girarSeguro(base * CFrame.Angles(0, math.rad(CFG.Agarrao.luta.croc_forte_graus) * math.sin(t * 6.5), 0))
			local b2 = E.boca(modelo); local P = E.pontoBoca(b2, d, alfa); local pv = alvo:GetPivot(); local rot
			if perna then                                          -- pela perna: o corpo fica para a frente da boca e desce ate o chao
				local f = (b2.F * Vector3.new(1, 0, 1)); f = f.Magnitude > 0.05 and f.Unit or Vector3.zAxis
				local ang = cena == "agua" and 0 or math.asin(math.clamp((P.Y - piv0.Y - 0.9 * esc) / (4.6 * esc), 0, 0.9))
				rot = CFrame.lookAlong(Vector3.zero, tras and f or -f) * CFrame.Angles(tras and -ang or ang, 0, 0)
			else rot = CFrame.lookAlong(Vector3.zero, b2.R * (piv0.LookVector:Dot(b2.R) >= 0 and 1 or -1)) end
			local cf = CFrame.new(P) * rot * CFrame.new(-pv:PointToObjectSpace(os_.TransformedWorldCFrame.Position))
			alvo:PivotTo(t < 0.25 and piv0:Lerp(cf, t / 0.25) or cf)
		end
		if alvo.Parent then pcall(fn.Invoke, fn, modelo, 0); alvo:SetAttribute("ImuneAgarraoAte", agora() + 8) end
		if est.gen == g then est.prendeAnimal = nil; modelo:PivotTo(base); M.cancelar("soltou_animal") end
	end)
	return true
end
function M.avisoPega() fx("agarrao_pega", E.pontoBoca(E.boca(modelo), 3, E.ALFA_MAX)) end
function M.agarrao(alvo, cena, opcoes)
	opcoes = opcoes or {}
	local g = iniciar("Agarrao", opcoes.emboscada); if not g then return "ocupado" end
	if not alvoValido(alvo) then M.cancelar("alvo_invalido"); return "alvo_invalido" end
	seguirOlhar(g, function() return olharAlvo(est.alvo or alvo)() end)   -- O2: olha o alvo do bote e, depois, o preso
	local ov = ehPvP(alvo) and alvo:FindFirstChild("Cavaleiro")
	if ov and ov:IsA("ObjectValue") and ov.Value and ov.Value.Parent then pularCavaleiro(g, alvo, ov.Value) end   -- 19/11: montada
	local clipe, frontal
	if cena == "agua" and opcoes.emboscada then
		-- P4b: vem SUBMERSO da Submersao: sobe rapido ate a espreita e continua avancando (impulso que se apaga no bote)
		local cf = modelo:GetPivot(); local sup = medirAgua(cf.Position) or cf.Y
		-- 07/12 lote Emboscada (medido): com o corpo PARADO na pegada (decisao 03/12) o bote termina NA ESPREITA, a mesma altura
		-- do agarrao direto; antes parava `bote_abaixo` (2,0) mais fundo e a presa ficava 4,1 acima da boca (so mordida).
		-- RETORNO: yEspreita(sup) - CFG.Submersao.bote_abaixo
		local yBote = math.max(yEspreita(sup), (select(2, medirAgua(cf.Position)) or -math.huge) + C_.pivo)
		BASE = naAltura(cf, yBote); moverPivo(BASE, CFG.Submersao.subida_bote); clipe = "Crocodilo_BoteAquatico"
		fx("ondulacao", Vector3.new(cf.X, sup, cf.Z) + cf.LookVector * C_.cabeca, 1.3)
		-- investida: avanca ate parar a ~3 da presa (max 9), desacelerando ate o fecha_boca (0,62 s); sobe com o fundo na beira
		-- 07/12 lote Emboscada (medido): presa a 9 graus (lateral 4) = boca passava 4 ao lado (o bote ia reto). A investida
		-- agora MIRA a presa detectada: o corpo gira ate ela durante o bote (limitado ao cone de deteccao) e avanca nessa direcao.
		-- RETORNO: dirB = look0 e giro = 0 (bote reto pelo LookVector)
		local ini = modelo:GetPivot()
		local dP = (centro(alvo) - ini.Position) * Vector3.new(1, 0, 1)
		local look0 = Vector3.new(ini.LookVector.X, 0, ini.LookVector.Z).Unit
		local giro = 0
		if dP.Magnitude > 0.1 then
			local cone = math.rad(CFG.Submersao.cone)
			giro = math.clamp(math.atan2(look0:Cross(dP.Unit).Y, look0:Dot(dP.Unit)), -cone, cone)
		end
		local dirB = CFrame.Angles(0, giro, 0):VectorToWorldSpace(look0)
		-- 07/12 lote Emboscada (medido): para com o PONTO DE PEGADA da boca (par SegurarPresaAgua, d 4,8) no centro da presa;
		-- antes: ponta dos dentes (13,8) a 0,5 do CENTRO = a boca passava ~1 do alvo. RETORNO: frente - C_.ponta_bote - CFG.Submersao.parar_antes
		local L = math.clamp(dP:Dot(dirB) - CFG.Submersao.pega_frente, 0, CFG.Submersao.investida_max)
		log("BOTE da emboscada: mira %.1f graus, investida %.1f", math.deg(giro), L)
		task.spawn(function()
			local t, D = 0, 0.6
			while est.gen == g and t < D do
				local dt = RS.Heartbeat:Wait(); if est.gen ~= g then return end; t = math.min(D, t + dt)
				local u = 1 - (1 - t / D) ^ 2                                 -- ease-out
				local alvoXZ = ini.Position + dirB * (L * u)
				local rot = CFrame.Angles(0, giro * u, 0) * ini.Rotation
				local s2, f2 = medirAgua(alvoXZ); s2 = s2 or sup
				local yy = math.max(modelo:GetPivot().Y, f2 + C_.pivo)          -- nunca abaixo do fundo
				local cfAntesS = modelo:GetPivot()
				modelo:PivotTo(naAltura(rot + alvoXZ, yy)); BASE = naAltura(rot + alvoXZ, math.max(yEspreita(s2), f2 + C_.pivo))
				if entrouSolido(cfAntesS) then BASE = naAltura(cfAntesS, math.max(yEspreita(s2), f2 + C_.pivo)); log("BOTE: obstaculo solido, para antes"); break end   -- 21/12
				est.yBote = yy
			end
		end)
	elseif cena == "agua" then
		-- espreita: so olhos/narinas/cristas fora (0,85 abaixo do nado de teste), afunda na antecipacao do bote
		moverPivo(BASE * CFrame.new(0, -(est.naAgua and 0 or CFG.Agarrao.profundidade_agua), 0), 0.3); clipe = "Crocodilo_BoteAquatico"
	else
		-- 20/11 "movimento mais natural": presa A FRENTE (cone_frontal) = bote frontal curto (clipe Mordida: abre, a cabeca
		-- avanca reto e o corpo da um pequeno impulso); presa ao lado = varrida lateral (so ela gira a cabeca para o lado)
		local l = BASE:PointToObjectSpace(centro(alvo)); local ang = math.deg(math.atan2(-l.X, -l.Z))
		if math.abs(ang) <= CFG.Agarrao.cone_frontal and PASTA.Animacoes:FindFirstChild("Crocodilo_Mordida") then
			clipe = "Crocodilo_Mordida"; frontal = true
		else
			clipe = (l.X < 0) and "Crocodilo_MordidaLateralEsquerda" or "Crocodilo_MordidaLateralDireita"
		end
		log("presa a %.0f graus da frente -> %s", ang, frontal and "BOTE FRONTAL" or "varrida lateral")
	end
	log("aproximacao: %s (%s)", clipe:sub(11), cena or "terra")
	local f = T.tocar(clipe, 0.1, nil, 0.1)                     -- 02/12: troca cruzada (RETORNO: tirar o 4o argumento)
	local resultado = "andamento"
	local pegando = false
	local aposFeito = false                                    -- 02/12: aposBote uma vez so (Stopped + chamada direta)
	local function aposBote()
		if est.gen ~= g or aposFeito or est.prendeAnimal == g then return end      -- 26/12: segurando um lobo pequeno (termina no M.segurarAnimal)
		aposFeito = true
		if est.pvp and not est.alvo then return end           -- PvP: ja soltou no prazo durante a mordida
		if resultado ~= "acerto" then
			if opcoes.emboscada and resultado:sub(1, 4) == "erro" then log("errou: segue nadando"); nadarAdiante(g, CFG.Submersao.velocidade * 0.7, CFG.Submersao.deriva, resultado .. "_seguiu_nadando"); return end
			M.cancelar(resultado); return
		end
		-- 20/11: sustentacao = o PAR da pose da pegada (normal / de lado / agua) ja tocando na abertura de contato
		est.fase = "segurando"
		log("SUSTENTACAO: %s (abertura %.1f graus, peso %.2f)", est.pegada and est.pegada.base:sub(11) or "?", est.pegada and est.pegada.alfa or -1, est.pegada and est.pegada.w or -1)
		local t = 0
		-- 27/11 decisao do usuario: no PvE a presa ESCAPA por TEMPO conforme o porte dela (sem sorteio); PvP segue o contrato 19/11
		local escapeEm, porteP = nil, nil
		if not est.pvp and est.alvo then porteP = M.classePorte(est.alvo); escapeEm = CFG.Agarrao.escape_porte[porteP.nome] end
		if escapeEm and JOGADOR_PEGA.como_pequeno and prefJogador(est.alvo) then escapeEm = nil end   -- 15/12: jogador = regra da presa pequena
		est.debatendo = escapeEm ~= nil; est.escapeEm = escapeEm
		log("PEGADA: presa %s porte %s (%.1f, %s) -> %s", est.alvo and est.alvo.Name or "?", porteP and porteP.nome or "PvP", porteP and porteP.medida or 0, porteP and porteP.fonte or "", escapeEm and string.format("se debate e ESCAPA aos %.1f s", escapeEm) or "fica presa a sustentacao inteira")
		table.insert(est.cons, RS.Heartbeat:Connect(function(dt)
			if est.gen ~= g or not est.alvo or est.fase ~= "segurando" then return end
			if not alvoValido(est.alvo) then M.cancelar("alvo_removido_ou_derrotado"); return end
			t += dt; ferir(est.alvo, CFG.Agarrao.dano_por_segundo * dt, "MordidaAgarrao")
			arrastar(dt, cena)                                     -- 14/12 usuario: anda de re puxando a presa (so PvE, em terra)
			do local L = CFG.Agarrao.luta                          -- 27/11 revisao: o crocodilo segura contra a luta (corpo sacode de leve)
				local amp = math.rad(est.debatendo and L.croc_forte_graus or L.croc_graus)
				est.baseLuta = est.baseLuta or modelo:GetPivot()
				if est.arrastando then amp = 0 end                 -- 14/12 usuario ("esta se tremendo"): arrastando, o corpo fica firme
				girarSeguro(est.baseLuta * CFrame.Angles(0, amp * math.sin(t * 6.5), amp * 0.4 * math.sin(t * 9.1))) end   -- 22/12: era PivotTo
			if escapeEm and t >= escapeEm then
				local a = est.alvo; log("PRESA ESCAPOU: %s (porte %s) se soltou aos %.2f s da captura (esforco final nos ultimos %.1f s)", a.Name, porteP.nome, t, CFG.Agarrao.luta.esforco_s)
				a:SetAttribute("EscapouEm", agora())
				local pc = centro(a); local bo = E.boca(modelo).O
				local fora = ((pc or bo) - bo) * Vector3.new(1, 0, 1); if fora.Magnitude < 0.1 then fora = -modelo:GetPivot().LookVector * Vector3.new(1, 0, 1) end
				if est.baseLuta then modelo:PivotTo(est.baseLuta) end
				M.cancelar("escapou_porte_" .. porteP.nome)
				M.fugir(a, fora.Unit)
				return
			end
			if est.limite or est.pvpFim then return end           -- PvP: quem solta e o vigia do prazo (desde o contato)
			-- r2: a sacudida do arremesso comeca `giro_dur` antes do fim, para soltar exatamente na sustentacao
			local arr = est.pegada and (cena ~= "agua" or CFG.Arremesso.agua)
			if t < CFG.Agarrao.sustentacao - (arr and antecedenciaArr() or 0) then return end
			-- fim normal: o dano para; sacudida + arremesso (terra) ou SoltarPresa com o marcador "solta" (agua)
			est.fase = "soltando"
			if est.baseLuta then modelo:PivotTo(est.baseLuta); est.baseLuta = nil end   -- 27/11: o corpo volta ao lugar antes da sacudida/arremesso
			local pg = est.pegada
			if pg then log("FIM DA PEGADA: penetracao max %.2f (cravar %.2f), deriva max %.3f (espessura %.2f, abertura %.1f, contato %.1f) | revalidacoes %d, menor folga do perfil %.2f, aperto max do perfil %.2f", pg.penMax, pg.crava or 0, pg.derMax, pg.tU, pg.alfa, pg.alfaContato or pg.alfa, pg.nRev or 0, pg.vMin or 0, pg.penPerfil or 0) end
			log("FIM DA SUSTENTACAO (%.2f s): %s", t, arr and "sacudida + arremesso" or "SoltarPresa")
			task.spawn(function()
				local jogou, fimClipe = false, nil
				if arr then jogou, fimClipe = arremessar(g, cena) end
				if est.gen ~= g then return end
				if fimClipe then                                   -- r3: o proprio clipe volta ao Repouso
					est.fase = "solto"; restoAoFim(g, fimClipe)        -- 02/12
					if fimClipe.IsPlaying then table.insert(est.cons, fimClipe.Stopped:Connect(function() if est.gen == g then M.cancelar("fim_agarrao") end end))
					else M.cancelar("fim_agarrao") end
					return
				end
				local fs = T.tocar("Crocodilo_SoltarPresa", 0.15, nil, 0.15)   -- 02/12: troca cruzada
				restoAoFim(g, fs)
				if cena == "agua" then moverPivo(BASE, 0.8) end    -- sobe a superficie enquanto solta
				if jogou then est.fase = "solto" else
					table.insert(est.cons, fs:GetMarkerReachedSignal("solta"):Connect(function()
						if est.gen ~= g then return end
						soltar("marcador_solta"); est.fase = "solto"
					end))
				end
				table.insert(est.cons, fs.Stopped:Connect(function()
					if est.gen == g then M.cancelar("fim_agarrao") end
				end))
			end)
		end))
	end
	local fechou = false
	local function aoFechar()
		if est.gen ~= g or fechou then return end
		fechou = true; local tFecha = os.clock()
		if not alvoValido(alvo) then resultado = "alvo_invalido"; return end
		local P = CFG.AgarraoPvP
		-- 10/12 lote "Mordida justa": alvo imune e colossal tambem so levam dano com os dentes no corpo (mesmo ajuste e contato
		-- da mordida simples). RETORNO: CFG.Agarrao.contato_sempre = false
		local function encosta()
			if CFG.Agarrao.contato_sempre == false then return true end
			pegando = true; est.pegandoAgora = true
			local dd, pq = encostarBoca(g, alvo, cena == "agua", CFG.Agarrao.corrigir_agarrao + (frontal and CFG.Agarrao.bote_frontal or 0))
			pegando = false; est.pegandoAgora = nil
			if est.gen ~= g then return nil end
			if dd <= CFG.Agarrao.contato_raio then return true end
			log("ERRO: dentes a %.2f do corpo de %s (%s) - sem dano", dd, alvo.Name, tostring(pq)); resultado = "erro_alcance"
			return false
		end
		local imune = alvo:GetAttribute("ImuneAgarraoAte")
		if (imune and agora() < imune) or M.ehAnimal(alvo) then   -- 20/12: animal de outro sistema = so a mordida (o corpo e do script dele)   -- PvP: resistencia a repeticao (8 s depois de solto)
			local enc = encosta(); if enc == nil then return end
			if M.ehAnimal(alvo) and (enc or bocaNoCorpo(alvo) <= E.TOL.contato) and M.segurarAnimal(g, alvo, cena) then      -- 26/12: mesmo alcance da pegada comum
				resultado = "andamento"; ferir(alvo, CFG.Agarrao.dano_contato, "MordidaAgarrao"); M.avisoPega(); return
			end
			if not enc then if not f.IsPlaying then aposBote() end return end
			ferir(alvo, CFG.Agarrao.dano_contato, "MordidaAgarrao"); M.avisoPega()
			log("PvP: %s IMUNE ao agarrao (faltam %.1f s): so a mordida, dano %d", alvo.Name, (imune or agora()) - agora(), CFG.Agarrao.dano_contato)
			resultado = "imune"; if not f.IsPlaying then aposBote() end return
		end
		if ehPvP(alvo) and alvo:GetAttribute("Porte") == "colossal" then   -- PvP colossal: morde um membro, nao prende
			local enc = encosta(); if enc == nil then return end   -- 10/12
			if not enc then if not f.IsPlaying then aposBote() end return end
			local h = alvo:FindFirstChildOfClass("Humanoid"); ferir(alvo, CFG.Agarrao.dano_contato, "MordidaAgarrao"); M.avisoPega()
			local dur = P.colossal_dur * forcaIdade() * fatorControle(alvo)
			local ws0 = h.WalkSpeed; h.WalkSpeed = ws0 * (1 - P.colossal_lentidao)
			alvo:SetAttribute("Lentidao", P.colossal_lentidao); alvo:SetAttribute("SemSaltoVoo", true)
			task.delay(dur, function() if alvo.Parent then h.WalkSpeed = ws0; alvo:SetAttribute("Lentidao", nil); alvo:SetAttribute("SemSaltoVoo", nil) end end)
			log("PvP: %s COLOSSAL -> mordeu um membro: %.0f%% de lentidao por %.2f s, sem saltar/decolar (nao prende)", alvo.Name, P.colossal_lentidao * 100, dur)
			resultado = "membro_colossal"; if not f.IsPlaying then aposBote() end return
		end
		-- 20/11 PEGADA REAL: regiao que cabe, boca centralizada, fecha ate a espessura; nao cabe = so mordida
		pegando = true; est.pegandoAgora = true                -- 23/11 montado: a locomocao segura o corpo so durante a pegada
		local mcPega = CFG.Agarrao.corrigir_agarrao + (frontal and CFG.Agarrao.bote_frontal or 0)
		if cena == "agua" and prefJogador(alvo) then mcPega = math.max(mcPega, JOGADOR_PEGA.alcance_agua) end   -- 15/12: jogador na agua alcanca o pe/mao ate 2,5
		local r = pegar(g, alvo, cena == "agua", mcPega, prefJogador(alvo))   -- bote frontal: o corpo ja avanca no impulso; 15/12: jogador = pe/mao
		pegando = false; est.pegandoAgora = nil; M.ultimaPegada = r
		if est.gen ~= g then return end
		log("PEGADA %s: regiao %s, pose %s; %s%s", string.upper(r.modo), tostring(r.nome), tostring(r.pose), r.motivo or "",
			r.lateral and string.format(" | desvio lateral %.2f, vao %.2f, corrigiu %.2f, subiu %.2f", r.lateral, r.altura, r.andou or 0, r.subiu or 0) or "")
		local dB, porque = math.huge, nil
		if r.modo == "erro" then
			-- 26/11: a pegada completa nao encaixou (alvo colado no focinho, alto, de lado): o corpo se ajusta em passos curtos
			-- ate os DENTES encostarem no corpo (medido nos ossos da boca); encostou = mordida simples (dano, sem prender)
			pegando = true; est.pegandoAgora = true
			dB, porque = encostarBoca(g, alvo, cena == "agua", CFG.Agarrao.corrigir_agarrao + (frontal and CFG.Agarrao.bote_frontal or 0))
			pegando = false; est.pegandoAgora = nil
			if est.gen ~= g then return end
		end
		if r.modo == "erro" and dB <= CFG.Agarrao.contato_raio then
			ferir(alvo, CFG.Agarrao.dano_contato, "MordidaAgarrao"); M.avisoPega()
			log("MORDIDA SIMPLES (dentes encostaram, %.2f): %s - pegada nao encaixou (%s); dano %d, sem prender", dB, alvo.Name, r.motivo or "", CFG.Agarrao.dano_contato); resultado = "so_mordida"
		elseif r.modo == "erro" then
			log("ERRO: dentes a %.2f do corpo de %s (%s) - sem dano", dB, alvo.Name, porque or r.motivo or ""); resultado = "erro_alcance"
		elseif r.modo == "mordida" and cena == "agua" and not select(1, mordidaEncosta(alvo)) then   -- 10/12: na agua o corpo fica parado; sem encostar = sem dano
			log("ERRO: %s nao cabe na boca e os dentes ficaram a %.2f do corpo - sem dano", alvo.Name, (bocaNoCorpo(alvo))); resultado = "erro_alcance"
		elseif r.modo == "mordida" and cena ~= "agua" and not encosta() then   -- 10/12: em terra tambem (alvo fugindo): sem encostar = sem dano (encosta() ja registra)
			if est.gen ~= g then return end
		elseif r.modo ~= "mordida" and M.desviou(alvo, os.clock() - tFecha) then resultado = "erro_desviou"   -- 25/12 usuario: so bloqueio perfeito ou dash evitam o Agarrao
		elseif r.modo == "mordida" then
			ferir(alvo, CFG.Agarrao.dano_contato, "MordidaAgarrao"); M.avisoPega()
			log("SO MORDIDA: %s nao cabe na boca (dano %d, sem prender)", alvo.Name, CFG.Agarrao.dano_contato); resultado = "so_mordida"
		else
			if ehPvP(alvo) then
				est.pvp = true; est.danoPegada = 0; est.cortado = 0; est.pvpFim = nil
				local dur = P.duracao * forcaIdade() * fatorControle(alvo)
				est.limite = dur                                 -- segundos que restam, contados pelo dt da simulacao (= tempo das animacoes)
				log("PvP: pegada de %.2f s a partir do contato (agarrao + giro somados; idade %s)", dur, modelo:GetAttribute("Idade") or "Adulto")
				table.insert(est.cons, RS.Heartbeat:Connect(function(dt)   -- solta NO prazo (nao espera o clipe terminar)
					if est.gen ~= g or not est.alvo or not est.limite then return end
					local arr = est.pegada and (cena ~= "agua" or CFG.Arremesso.agua)
					est.limite -= dt; if est.limite > (arr and antecedenciaArr() or 0) then return end
					est.limite = nil; est.pvpFim = true; est.fase = "soltando"
					log("PvP: prazo da pegada -> %s", arr and "sacudida + arremesso curto" or "solta")
					task.spawn(function()
						local jogou, fimClipe = false, nil
						if arr then jogou, fimClipe = arremessar(g, cena) end
						if not jogou and est.gen == g then soltar("pvp_prazo") end
						if est.gen ~= g then return end
						est.fase = "solto"
						if fimClipe then
							restoAoFim(g, fimClipe)                         -- 02/12
							if fimClipe.IsPlaying then table.insert(est.cons, fimClipe.Stopped:Connect(function() if est.gen == g then M.cancelar("fim_agarrao") end end))
							else M.cancelar("fim_agarrao") end
							return
						end
						local fs = T.tocar("Crocodilo_SoltarPresa", 0.15, nil, 0.15)   -- 02/12: troca cruzada
						restoAoFim(g, fs)
						table.insert(est.cons, fs.Stopped:Connect(function() if est.gen == g then M.cancelar("fim_agarrao") end end))
					end)
				end))
			else est.pvp = nil; est.limite = nil; est.pvpFim = nil end
			est.alvo = alvo; alvo:SetAttribute("Agarrado", true); M.travarJogador(alvo, true)   -- 15/12: jogador preso nao anda
			if est.pvp then avisarAliados(alvo) end                -- 19/11: aparece "Soltar aliado" para os aliados
			fixarPegada(g, alvo, r, true); M.prenderCorpo(alvo, est.pegada, r.nome)   -- 20/12
			local h = alvo:FindFirstChildOfClass("Humanoid"); ferir(alvo, CFG.Agarrao.dano_contato, "MordidaAgarrao"); M.avisoPega()
			log("CONTATO: prendeu %s pela %s (espessura %.2f, abertura %.1f graus, d %.2f)", alvo.Name, r.nome, r.tU, r.alfa, r.dPega)
			est.tPega = os.clock(); est.patas = patasDe(alvo); est.alvoPatas = alvo
			resultado = "acerto"
		end
		if not f.IsPlaying then aposBote() end                  -- o par da pose ja parou o clipe do bote
	end
	restoAoFim(g, f, function() return not pegando and resultado ~= "andamento" and resultado ~= "acerto" end)   -- 02/12
	table.insert(est.cons, f:GetMarkerReachedSignal("fecha_boca"):Connect(aoFechar))
	if frontal then task.delay(CFG.Agarrao.estalo_frontal, function() if est.gen == g then aoFechar() end end) end   -- estalo do clipe Mordida (0,30-0,42 s)
	table.insert(est.cons, f.Stopped:Connect(function()
		if pegando then return end                            -- a pegada em curso chama aposBote ao terminar
		aposBote()
	end))
	return "iniciado"
end

-- ================================================================ Giro Predatorio
-- RolarDaMorte em laco; cada volta (DidLoop) = efeito de teste (anel de agua) + dano no alvo preso, se houver
local function anelAgua(pos, cor)
	local p = Instance.new("Part"); p.Name = "Efeito_Teste_Croc"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Shape = Enum.PartType.Cylinder; p.Material = Enum.Material.Neon; p.Color = cor or Color3.fromRGB(150, 210, 230)
	p.Transparency = 0.35; p.Size = Vector3.new(0.2, 3, 3)
	p.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90)); p.Parent = RAIZ
	local ts = game:GetService("TweenService")
	ts:Create(p, TweenInfo.new(0.8), {Size = Vector3.new(0.2, 16, 16), Transparency = 1}):Play()
	game:GetService("Debris"):AddItem(p, 0.9)
end
function M.giro()
	if not CFG.Giro.ativo then log("Rolar da Morte: removido do kit (usuario 19/11)"); return "removido" end
	local preso = est.poder == "Agarrao" and est.fase == "segurando" and est.alvo or nil
	if est.poder and not preso then return "ocupado" end
	local alvoAntes = preso
	if preso then est.gen += 1; limparCons(); est.poder = nil end   -- encadeia: o alvo continua preso
	local g = iniciar("Giro", preso ~= nil); if not g then return "ocupado" end   -- encadeado: fica na altura da pegada
	est.alvo = alvoAntes; if est.alvo then vigiaAlvo(g); seguirOlhar(g, function() return olharAlvo(est.alvo)() end) end   -- O2
	if est.alvo and est.limite then                         -- PvP: o giro nao renova a pegada (agarrao + giro <= duracao)
		table.insert(est.cons, RS.Heartbeat:Connect(function(dt)
			if est.gen ~= g or not est.limite then return end
			est.limite -= dt
			if est.limite <= 0 then log("PvP: fim do prazo da pegada durante o giro"); M.cancelar("pvp_prazo") end
		end))
	end
	local f = T.tocar("Crocodilo_RolarDaMorte", 0.15); local voltas = 0
	log("GIRO comeca (alvo preso: %s)", est.alvo and est.alvo.Name or "nenhum")
	table.insert(est.cons, f.DidLoop:Connect(function()
		if est.gen ~= g then return end
		voltas += 1
		local c = osso("Coluna1").TransformedWorldCFrame.Position
		anelAgua(Vector3.new(c.X, (medirAgua(c)) or CFG.AlturaAgua, c.Z))   -- 20/12: altura da agua deste lugar
		if est.alvo and alvoValido(est.alvo) then ferir(est.alvo, CFG.Giro.dano_por_volta, "Giro") end
		log("volta %d completa (efeito sincronizado no DidLoop)", voltas)
		if voltas >= CFG.Giro.voltas then M.cancelar("fim_giro") end
	end))
	return "iniciado"
end

-- ================================================================ Submersao (P4, 16/11)
-- AGUA REAL (servidor mede superficie e fundo): espreita com olhos/narinas na superficie -> Mergulho (afunda em 0,5 s ate
-- o topo do corpo ficar abaixo da superficie) -> AproximacaoSubmersa deslocando o crocodilo no MUNDO (velocidade de teste,
-- energia por segundo), sempre conferindo a profundidade a frente -> Emersao adiante, de volta a espreita.
-- Raso demais (prof < topo do corpo + folgas): RECUSA clara (nao afunda atravessando o fundo); fica em espreita de
-- superficie. Sem agua real: recusa. TERRA: variante separada de postura baixa (Deitar -> DescansoDeitado -> Levantar).
-- Efeitos (ondulacao, rastro, bolhas) sao so visuais, no cliente (Crocodilo_FX / atributos Submerso e Movendo).
function M.submersao(meio)
	if not podeIdade("submersao") then return "idade" end
	local g = iniciar("Submersao"); if not g then return "ocupado" end
	local C = CFG.Submersao
	local function seq(passos)
		task.spawn(function()
			for _, p in ipairs(passos) do
				if est.gen ~= g then return end
				p()
			end
			if est.gen == g then M.cancelar("fim_submersao") end
		end)
	end
	if meio == "terra" then
		-- 09/12: trocas cruzadas 0,25 s antes do fim de cada clipe (antes: fim do clipe -> peso 0 no observador). RETORNO: f.Stopped:Wait()
		local function quaseFim(f, ant)
			local t0 = os.clock()
			while est.gen == g and os.clock() - t0 < 6 do
				if f.Length > 0 and (not f.IsPlaying or f.TimePosition >= f.Length - ant) then break end
				RS.Heartbeat:Wait()
			end
		end
		seq({function() local f = T.tocar("Crocodilo_Deitar", 0.2, nil, 0.2); log("TERRA: deitar (postura baixa)"); fx("camuflagem", "entra"); quaseFim(f, 0.25) end,   -- 12/12 pistas: capim e lama ao se mexer
			function() T.tocar("Crocodilo_DescansoDeitado", 0.25, nil, 0.25); log("escondido em cobertura (visivel)"); task.wait(C.tempo_terra) end,
			function() if est.gen ~= g then return end local f = T.tocar("Crocodilo_Levantar", 0.25, nil, 0.25); log("levanta"); fx("camuflagem", "sai")
				if est.montadoFase == "montado" then T.tocarLoco("Crocodilo_Repouso", 0.25) else restoAoFim(g, f) end
				quaseFim(f, 0.02) end})
		return "iniciado"
	end
	local cf0 = modelo:GetPivot()
	local sup, fundo = medirAgua(cf0.Position)
	if not sup then log("RECUSADA: sem agua real aqui"); fx("recusa", cf0.Position, "Sem água"); M.cancelar("sem_agua"); return "sem_agua" end
	local prof = sup - fundo
	if prof < profMinSub() then
		log("RECUSADA: raso (profundidade %.1f < %.1f necessaria)", prof, profMinSub())
		fx("recusa", cf0.Position, string.format("Raso demais: %.1f de %.1f", prof, profMinSub()))
		seq({function() T.tocar("Crocodilo_Espreita", 0.3); task.wait(1.5) end})     -- provisorio: espreita de superficie
		return "raso_insuficiente"
	end
	local energia = C.energia_teste
	seq({
		function()                                                   -- espreita: olhos e narinas na superficie
			T.tocar("Crocodilo_Espreita", 0.3, nil, 0.3); moverPivo(naAltura(cf0, yEspreita(sup)), 0.4)   -- 07/12 troca cruzada (RETORNO: tirar o 4o argumento nas 4 linhas da Submersao)
			log("ESPREITA (prof %.1f; superficie %.2f, fundo %.2f)", prof, sup, fundo); task.wait(C.espreita)
		end,
		function()                                                   -- mergulho real
			T.tocar("Crocodilo_Mergulho", 0.2, nil, 0.2); fx("ondulacao", Vector3.new(cf0.X, sup, cf0.Z), 1.0)
			moverPivo(naAltura(modelo:GetPivot(), ySubmerso(sup)), C.descida)
			task.wait(C.descida * 0.6); modelo:SetAttribute("Superficie", sup); modelo:SetAttribute("Submerso", true)
			log("MERGULHO: topo do corpo %.1f abaixo da superficie", C.folga_topo); task.wait(C.descida * 0.6)
		end,
		function()                                                   -- deslocamento submerso no mundo
			local trSub = T.tocar("Crocodilo_AproximacaoSubmersa", 0.3, C.vel_clipe, 0.3); modelo:SetAttribute("Movendo", true)
			local andou, t = 0, 0; local motivo = "distancia"
			while est.gen == g do
				local dt = RS.Heartbeat:Wait(); if est.gen ~= g then break end; t += dt   -- cancelado durante a espera: nao move mais
				local cf = modelo:GetPivot(); local frente = cf.Position + cf.LookVector * C.olhar_frente
				local s2, f2 = medirAgua(frente)
				local mont_ = montado()
				-- 27/11 revisao aprovada (usuario "aceito"): MONTADO a Submersao e um MODO de aproximacao dirigido. O corpo so
				-- anda com tecla de direcao (sem tecla fica parado submerso, gastando energia), nao entra no raso, nao tem
				-- bote automatico; 1 = mordida na presa ao alcance, 2 = Emboscada daqui, 3 = emergir. Sem cavaleiro: igual.
				if not mont_ and (not s2 or s2 - f2 < profMinSub()) then motivo = "fundo_acaba_a_frente"; break end
				energia -= C.energia_s * dt
				if energia <= 0 then motivo = "sem_energia"; break end
				local presa, dPresa = presaAFrente(cf)
				if mont_ then
					modelo:SetAttribute("PresaAoAlcance", presa and presa.Name or nil)        -- indicador (so informativo)
					modelo:SetAttribute("EnergiaSubmersao", math.floor(energia))
					local cmd = est.cmdSub; est.cmdSub = nil
					if cmd and cmd.g == g and cmd.tipo == "emergir" then motivo = "cavaleiro_emergiu"; break end
					if cmd and cmd.g == g and cmd.tipo == "mordida" then
						if presa then motivo = "presa_detectada"; est.presa = presa; est.presaDist = dPresa; olharPara(olharAlvo(presa)()); break end
						fx("recusa", cf.Position, "Mordida: nenhuma presa ao alcance"); log("MODO SUBMERSO: mordida sem presa ao alcance")
					end
				elseif presa then motivo = "presa_detectada"; est.presa = presa; est.presaDist = dPresa; olharPara(olharAlvo(presa)()); break   -- O2: fixa a presa
				elseif est.sobeJa == g then motivo = "presa_ao_lado"; break end      -- 30/12: a IA pediu para subir
				-- 28/11 usuario: "camera livre na submersao para direcionar o crocodilo": montado, o rumo segue o cavaleiro
				-- (WASD relativo a camera; sem tecla = para onde a camera olha), girando a `giro_nado` graus/s (sem estalo)
				local anda = true
				if mont_ then                                            -- 27/11: so anda com tecla; agua rasa a frente = nao avanca
					anda = est.tRumo ~= nil and os.clock() - est.tRumo < 0.5 and est.dirMont ~= nil
					if anda and (not s2 or s2 - f2 < profMinSub()) then
						anda = false
						if not est.avisoRaso or os.clock() - est.avisoRaso > 1.5 then est.avisoRaso = os.clock(); fx("recusa", cf.Position, "Raso à frente: aperte 3 para emergir") end
					end
				end
				if mont_ and est.tRumo and os.clock() - est.tRumo < 0.5 and est.dirMont then
					local d = est.dirMont
					if d then
						local _, yaw = cf:ToOrientation(); local alvoYaw = math.atan2(-d.X, -d.Z)
						local dif = (alvoYaw - yaw + math.pi) % (2 * math.pi) - math.pi
						local taxa = math.rad(CFG.Montaria.giro_nado) * dt
						cf = CFrame.new(cf.Position) * CFrame.Angles(0, yaw + math.clamp(dif, -taxa, taxa), 0)
					end
				end
				local passo = anda and (mont_ and C.velocidade * dt or math.min(C.velocidade * dt, C.distancia - andou)) or 0
				local sAqui = mont_ and (medirAgua(cf.Position)) or s2
				local cfAntesS = cf
				cf = naAltura(cf + cf.LookVector * passo, ySubmerso(sAqui or s2 or sup)); modelo:PivotTo(cf); andou += passo
				if entrouSolido(cfAntesS) then cf = cfAntesS end              -- 21/12: nao atravessa obstaculo solido
				BASE = naAltura(cf, yEspreita(sAqui or s2 or sup))  -- cancelar aqui = sobe no lugar, sem voltar
				if mont_ and trSub then trSub:AdjustSpeed(anda and C.vel_clipe or 0.25) end
				-- 12/12 pistas: parado submerso (montado sem tecla) = sem esteira, so bolhas raras; so conta parado depois de 0,6 s sem andar
				if passo > 0 then est.tAndouSub = os.clock() end
				local mv = passo > 0 or (est.tAndouSub ~= nil and os.clock() - est.tAndouSub < 0.6)
				if modelo:GetAttribute("Movendo") ~= mv then modelo:SetAttribute("Movendo", mv) end
				if not mont_ and andou >= C.distancia then break end
			end
			modelo:SetAttribute("PresaAoAlcance", nil); modelo:SetAttribute("EnergiaSubmersao", nil)
			if est.gen ~= g then return end
			modelo:SetAttribute("Movendo", false)
			log("DESLOCAMENTO: %.1f studs em %.2f s (%.1f studs/s), energia %.0f -> %.0f, parou por %s%s", andou, t, andou / math.max(t, 0.01), C.energia_teste, energia, motivo, montado() and " (MONTADO: mergulho raso, -" .. C.raso_montado .. ")" or "")
			if motivo == "presa_detectada" then                   -- emboscada: sobe rapido e da o bote (encadeia o Agarrao)
				local presa = est.presa; est.presa = nil
				modelo:SetAttribute("Submerso", false)
				est.gen += 1; limparCons(); est.poder = nil; est.fase = nil
				if est.embPedida == g then                           -- 27/11 "tecla 2 vence": Emboscada no lugar do bote
					est.embPedida = nil; est.emergiuEm = os.clock()
					log("EMBOSCADA (tecla guardada): %s a frente -> Emboscada no lugar do bote automatico", presa.Name)
					local r = M.giroEmboscada()
					if r == "iniciado" then return end
					log("EMBOSCADA nao saiu (%s) -> bote automatico", tostring(r)); est.emergiuEm = nil
				end
				log("EMBOSCADA: %s a frente -> bote", presa.Name)
				M.agarrao(presa, "agua", {emboscada = true, vel = C.velocidade, dist = est.presaDist})
				return
			end
		end,
		function()                                                   -- emersao adiante
			local cf = modelo:GetPivot(); local s3 = medirAgua(cf.Position) or sup
			T.tocar("Crocodilo_Emersao", 0.2, nil, 0.2); moverPivo(naAltura(cf, yEspreita(s3)), C.subida)
			task.wait(C.subida * 0.5); modelo:SetAttribute("Submerso", false)
			est.emergiuEm = os.clock(); est.emergindo = est.gen      -- 26/11: a janela da Emboscada abre JA na emersao visivel (antes so 0,9 s depois, com o poder ainda "ocupado")
			fx("ondulacao", Vector3.new(cf.X, s3, cf.Z) + cf.LookVector * 10, 1.0)
			BASE = naAltura(cf, yEspreita(s3))
			log("EMERSAO adiante (%.1f studs do inicio)", (Vector3.new(cf.X, 0, cf.Z) - Vector3.new(cf0.X, 0, cf0.Z)).Magnitude)
			if est.embPedida == g then est.embPedida = nil; log("EMBOSCADA (tecla guardada) na emersao"); task.spawn(M.giroEmboscada); return end
			task.wait(C.subida * 0.5 + 0.6)
			if est.gen == g then est.emergiuEm = os.clock() end   -- abre a janela do Giro de Emboscada
		end})
	return "iniciado"
end

-- ================================================================ EMBOSCADA (antigo Giro de Emboscada) [OFICIAL 20/11]
-- 20/11 usuario: "tire o giro, deixe somente emboscada, nao quero que o crocodilo gire" -> BOTE SALTANDO: explode para fora
-- da agua com o corpo RETO e a boca aberta, salto curto e baixo, cai com peso e a boca fecha de estalo = MORDIDA em quem
-- estiver na frente da boca (raio a partir da ponta do focinho); derruba pelo contrato de porte. Janela: ate 1,5 s depois
-- de emergir da Submersao (dano cheio + bonus em alvo distraido); em agua rasa sem Submersao: 1,2x sem bonus; fora disso:
-- recusa. Clipes: EmboscadaSaida (impulso) -> EmboscadaVoo (laco, no ar) -> EmboscadaPouso (morde). Servidor decide janela,
-- trajetoria, mordida, dano (Agua), derrubada e limpeza; o cliente so desenha (agua explodindo, escorrendo, respingo).
-- (chaves internas continuam "GiroEmboscada" na config e no contrato de porte, so por compatibilidade)
local function chaoEm(pos)
	local p = RaycastParams.new(); p.FilterType = Enum.RaycastFilterType.Exclude; p.RespectCanCollide = true; p.IgnoreWater = true
	p.FilterDescendantsInstances = ignorarMedicao()
	local r = workspace:Raycast(Vector3.new(pos.X, pos.Y + 80, pos.Z), Vector3.new(0, -300, 0), p)
	return r and r.Position.Y or 0
end
-- 30/12: empurrao que nao atravessa barranco, pedra nem o fundo (a rabada, a onda e o chacoalhao empurravam sem conferir e a pessoa caia para
-- fora do mapa). Devolve o deslocamento que cabe: para antes do obstaculo e sobe se o chao do destino for mais alto.
function M.empurraLivre(a, d)
	local h = a:FindFirstChild("HumanoidRootPart") or a.PrimaryPart; if not h or d.Magnitude < 0.05 then return d end
	local p = RaycastParams.new(); p.FilterType = Enum.RaycastFilterType.Exclude; p.RespectCanCollide = true; p.IgnoreWater = true
	p.FilterDescendantsInstances = ignorarMedicao(a)
	local r = workspace:Raycast(h.Position, d + d.Unit * 1.5, p) or workspace:Spherecast(h.Position, 1.2, d, p)
	if r then d = d.Unit * math.clamp(r.Distance - 1.5, 0, d.Magnitude) end
	local c = workspace:Raycast(h.Position + d, Vector3.new(0, -3, 0), p)
	return c and d + Vector3.new(0, 3 - c.Distance, 0) or d
end
-- solas das 4 patas no pivo (20/12 Idades: medidas de cada idade)
M.SOLAS = {Vector3.new(-4.0, -2.89, -9.6), Vector3.new(3.7, -2.89, -9.6), Vector3.new(-3.3, -2.89, -0.9), Vector3.new(3.3, -2.89, -0.9)}
if CFG.Idade then for i, p in ipairs(CFG.Idade.patas) do M.SOLAS[i] = Vector3.new(p[1], -C_.pivo, p[2]) end end
function M.giroEmboscada(opts)
	if not podeIdade("emboscada") then return "idade" end
	-- 27/11 revisao aprovada: MONTADO, o 2 no modo submerso e um bote proprio a partir dali (sem janela de emersao)
	local doModo = opts and opts.doModo and est.poder == "Submersao" and est.emergindo ~= est.gen and montado()
	-- 27/11 usuario ("tecla 2 vence"; agora so SEM cavaleiro): apertada durante a Submersao (antes de emergir), a Emboscada
	-- fica GUARDADA e sai no lugar do bote automatico quando a presa entra no alcance, ou na emersao.
	if not doModo and est.poder == "Submersao" and est.emergindo ~= est.gen then
		est.embPedida = est.gen; log("EMBOSCADA GUARDADA (tecla apertada na Submersao): sai na presa ou na emersao"); return "guardada"
	end
	if est.poder == "Submersao" and est.emergindo == est.gen and not modelo:GetAttribute("Submerso") then
		local e = est.emergiuEm; M.cancelar("emboscada_na_emersao"); est.emergiuEm = e    -- 26/11: sai da emersao direto para o bote
	end
	if est.poder and not doModo then return "ocupado" end
	-- 10/12 lote Sons e acertos: o Bramido (so visual) ergue a cabeca e a conta saia da boca erguida. O gesto para e a cabeca
	-- volta antes da medida (0,25 s). RETORNO: apagar este bloco.
	if not doModo and M.vidaEstado and M.vidaEstado().tocando then
		M.pararVida(0.15, "emboscada"); task.wait(0.25)
		if est.poder then return "ocupado" end
	end
	local G = CFG.GiroEmboscada
	local cf0 = modelo:GetPivot(); local sup, fundo = medirAgua(cf0.Position)
	local janela = doModo or (est.emergiuEm and (os.clock() - est.emergiuEm) <= G.janela)
	local modo, mult, bonus
	if janela then modo, mult, bonus = "emboscada", G.mult, G.bonus_distraido
	elseif sup and (sup - fundo) < profMin() then modo, mult, bonus = "raso", G.mult_raso, 1.0
	else
		local motivo = sup and "fora_da_janela" or "fora_da_agua"
		if not (M.IA and M.IA.ia.meuPoder) then fx("recusa", cf0.Position, sup and "Emboscada: só até 1,5 s após emergir (ou no raso)" or "Emboscada: precisa sair da água") end   -- 21/12: a IA tentando sozinha nao mostra aviso
		log("EMBOSCADA RECUSADA: %s", motivo); return motivo
	end
	-- 26/11: valida ALVO e POUSO antes de iniciar. Alvo = presa mais perto num cone a frente da ponta do focinho, cuja
	-- superficie esteja a ate `distancia` do focinho; o salto tem o comprimento que leva os dentes ate ela. Pouso: agua
	-- funda = na superficie (nadando; antes ia ao FUNDO do lago), terra = chao. Margem ingreme / terreno no caminho
	-- encurtam o salto; se assim os dentes nao chegam, recusa.
	local frente = Vector3.new(cf0.LookVector.X, 0, cf0.LookVector.Z).Unit
	local bb = E.boca(modelo); local ponta = bb.O + bb.F * E.PONTA_D
	local alvoE, dAlvo; local T0 = M.alvoDaMira and M.alvoDaMira()   -- 29/12
	for _, a in ipairs(alvosDe()) do
		if alvoValido(a) and not a:GetAttribute("Agarrado") then
			local c = centro(a); local v = (c - ponta) * Vector3.new(1, 0, 1)
			local ang = v.Magnitude > 0.1 and math.deg(math.acos(math.clamp(v.Unit:Dot(frente), -1, 1))) or 0
			local d = contatoCorpo(a, Vector3.new(ponta.X, c.Y, ponta.Z))
			if ang <= G.cone and d <= G.distancia and (a == T0 or alvoE ~= T0 or not alvoE) and (a == T0 or not dAlvo or d < dAlvo) then alvoE, dAlvo = a, d end
		end
	end
	if not alvoE then
		if not (M.IA and M.IA.ia.meuPoder) then fx("recusa", cf0.Position, string.format("Emboscada: nenhuma presa à frente (até %d studs)", G.distancia)) end   -- 10/12: a IA tentando sozinha nao mostra aviso
		log("EMBOSCADA RECUSADA: sem_alvo (cone %d graus, %d studs do focinho)", G.cone, G.distancia); return "sem_alvo"
	end
	local function pousoEm(p)                                  -- altura do pivo ao pousar em p (agua funda = superficie)
		local s2, f2 = medirAgua(p)
		if s2 and (s2 - f2) >= C_.olhos then return yEspreita(s2) + (montado() and CFG.Montaria.nado_extra or 0), true end
		return chaoEm(p) + C_.pivo, false
	end
	local L = math.clamp(dAlvo - G.encostar, 0.5, G.distancia); local yAnt = pousoEm(cf0.Position); local motivoCurto
	local rpT = RaycastParams.new(); rpT.FilterType = Enum.RaycastFilterType.Include; rpT.FilterDescendantsInstances = {workspace.Terrain}; rpT.IgnoreWater = true
	for x = 1, math.ceil(L) do                                 -- percorre o caminho: degrau alto ou parede de terreno param o salto
		local px = cf0.Position + frente * math.min(x, L); local y = pousoEm(px)
		if y - yAnt > G.degrau then L = x - 1; motivoCurto = "margem ingreme"; break end
		local o = Vector3.new(px.X, math.max(y, yAnt) + 1.5, px.Z) - frente
		if workspace:Raycast(o, frente * 1.2, rpT) then L = x - 1; motivoCurto = "obstaculo"; break end
		yAnt = y
	end
	if L < 0.5 or (motivoCurto and dAlvo - L > G.encostar + 1.0) then
		fx("recusa", cf0.Position, "Emboscada: " .. (motivoCurto or "sem espaço") .. " à frente")
		log("EMBOSCADA RECUSADA: %s (salto possivel %.1f de %.1f ate %s)", motivoCurto or "sem_espaco", L, dAlvo, alvoE.Name); return "bloqueada"
	end
	-- 27/11 auditoria ("salto termina baixo contra a presa na praia", dentes a 2,97): o pouso escolhe a ARFAGEM (0 a
	-- arfar_margem) que leva a ponta do focinho mais perto do corpo, com as patas da frente sobre o barranco (sem entrar
	-- no chao), e compensa o avanco que o focinho perde ao arfar. Mede ANTES do salto onde os dentes vao ficar; longe
	-- demais = recusa (sem salto, sem dano). Sem teleporte: o voo interpola posicao e arfagem ate esse pouso.
	local _, yaw0 = cf0:ToOrientation(); local pontaL = cf0:PointToObjectSpace(ponta)
	local function poseEm(Lx, th)
		local xz = cf0.Position + frente * Lx; local yP, agua = pousoEm(xz)
		return CFrame.new(xz.X, yP, xz.Z) * CFrame.Angles(0, yaw0, 0) * CFrame.Angles(th, 0, 0), agua
	end
	local melhor
	-- 09/12 lote Acabamento: o salto parava a `encostar` (0,6) do corpo e a mordida so vale ate `contato_boca` (0,5): previa
	-- 0,51, pousava a 0,55 e errava. Se os dentes previstos ficam fora do contato, o MESMO salto vai ate 0,4 mais a frente
	-- (nunca entra no corpo: 0,4 < 0,6; nunca passa de `distancia`). Alcance, cone e contato sem mudanca. RETORNO: tirar o for `extra`.
	local L0 = L
	for extra = 0, 4 do
	if extra > 0 and (motivoCurto or (melhor and melhor.d <= G.contato_boca - 0.1)) then break end
	local L = math.min(G.distancia, L0 + extra * 0.1)
	for grau = 0, G.arfar_margem do
		local th = math.rad(grau); local Lx = L
		if not motivoCurto then                               -- focinho arfado avanca menos: compensa (ate o alcance)
			local p0 = poseEm(L, 0); local p1 = poseEm(L, th)
			Lx = math.min(G.distancia, L + (p0 * pontaL - p1 * pontaL):Dot(frente))
		end
		local pose, agua = poseEm(Lx, th); local sobe = 0
		for _, sp in ipairs(M.SOLAS) do   -- 07/12 P1 (antes x 3,6/3,2, z -7,7/-0,8, sola -2,87)
			local sola = pose * sp                               -- solas das 4 patas: nenhuma dentro do barranco (o corpo sobe na margem)
			sobe = math.max(sobe, chaoEm(sola) - sola.Y)
		end
		local pesOk = sobe <= G.degrau                          -- subir mais que o degrau = margem alta demais para este salto
		if sobe > 0 then pose = pose + Vector3.new(0, sobe, 0) end
		local tip = pose * pontaL
		local d = contatoCorpo(alvoE, tip)
		if pesOk and (not melhor or d < melhor.d - 0.05) then melhor = {d = d, th = th, L = Lx, pose = pose, agua = agua} end
	end
	end
	if melhor then                                              -- 27/11 revisao: obstaculo no caminho da CABECA (antes so o do pivo era olhado;
		local rpC = RaycastParams.new(); rpC.FilterType = Enum.RaycastFilterType.Include   -- a pedra entre o focinho e a presa era atravessada)
		rpC.FilterDescendantsInstances = {workspace.Terrain}; rpC.IgnoreWater = true
		local a0 = ponta + Vector3.new(0, 0.5, 0); local a1 = melhor.pose * pontaL + Vector3.new(0, 0.5, 0)
		local hitC = workspace:Raycast(a0, a1 - a0, rpC)
		if hitC then
			fx("recusa", cf0.Position, "Emboscada: obstáculo à frente")
			log("EMBOSCADA RECUSADA: obstaculo no caminho da cabeca (terreno a %.1f do focinho, %s)", (hitC.Position - ponta).Magnitude, hitC.Material.Name)
			return "bloqueada"
		end
	end
	if not melhor or melhor.d > G.alcance_previsto then
		fx("recusa", cf0.Position, "Emboscada: a boca não alcança a presa daqui")
		log("EMBOSCADA RECUSADA: fora_do_alcance_da_boca (dentes ficariam a %.2f de %s, arfando ate %d graus)", melhor and melhor.d or -1, alvoE.Name, G.arfar_margem)
		return "fora_do_alcance"
	end
	if doModo then                                              -- valeu: encerra o modo submerso sem emergir; o bote sai de dentro d'agua
		modelo:SetAttribute("Submerso", false); modelo:SetAttribute("PresaAoAlcance", nil); modelo:SetAttribute("Movendo", false)
		est.gen += 1; limparCons(); est.poder = nil; est.fase = nil
		log("EMBOSCADA a partir do MODO SUBMERSO (comando do cavaleiro)")
	end
	local g = iniciar("Emboscada", true)
	if not janela then est.t0 = os.clock(); M.log = {}; log("INICIO Emboscada (raso)") end
	est.emergiuEm = nil
	L = melhor.L
	local yPouso, pousoAgua = melhor.pose.Y, melhor.agua
	local destino = melhor.pose
	local dist = L
	log("EMBOSCADA: pouso arfado %.0f graus; dentes previstos a %.2f do corpo de %s", math.deg(melhor.th), melhor.d, alvoE.Name)
	log("EMBOSCADA: alvo %s a %.1f do focinho -> salto %.1f, pouso %s", alvoE.Name, dAlvo, L, pousoAgua and "na SUPERFICIE da agua" or "no chao")
	do local cen = destino.Position + destino.LookVector * G.centro_frente; olharPara(Vector3.new(cen.X, chaoEm(cen) + 1, cen.Z)) end   -- O2: olha o pouso
	log("EMBOSCADA %s (x%.1f%s): de y %.2f ate (%.1f, %.2f, %.1f), %.0f studs", modo, mult, bonus > 1 and ", +50% em distraido" or "", cf0.Y, destino.X, destino.Y, destino.Z, dist)
	task.spawn(function()
		-- antes: agua ondula e escurece, bolhas sobem (silencioso)
		fx("giro_antes", Vector3.new(cf0.X, sup or cf0.Y, cf0.Z), cf0.LookVector)
		local fs = T.tocar("Crocodilo_EmboscadaSaida", 0.15, nil, 0.15)          -- 20/11: sai RETO (sem giro), boca abrindo
		local tImp = 0; local c1 = fs:GetMarkerReachedSignal("impulso"):Connect(function() tImp = os.clock() end)
		local t0 = os.clock(); while est.gen == g and tImp == 0 and os.clock() - t0 < 1 do RS.Heartbeat:Wait() end
		c1:Disconnect(); if est.gen ~= g then return end
		-- 20/11 usuario: SEM GIRO. Voo reto (EmboscadaVoo: corpo reto, boca aberta), arco curto e baixo ate o destino
		modelo:SetAttribute("NoAr", true); modelo:SetAttribute("Submerso", false)
		fx("emb_saida", Vector3.new(cf0.X, sup or cf0.Y, cf0.Z) + cf0.LookVector * C_.cabeca * 0.5, cf0.LookVector, sup ~= nil)
		BASE = destino                                        -- cancelado no ar = termina no pouso, nao volta para a agua
		T.tocar("Crocodilo_EmboscadaVoo", 0.08, nil, 0.08)
		local ini = modelo:GetPivot(); local t = 0
		while est.gen == g and t < G.voo do
			local dt = RS.Heartbeat:Wait(); if est.gen ~= g then return end; t = math.min(G.voo, t + dt)
			local u = t / G.voo
			local pos = ini.Position:Lerp(destino.Position, u) + Vector3.new(0, 4 * G.altura * u * (1 - u), 0)
			local cfAntesS = modelo:GetPivot()
			modelo:PivotTo(ini.Rotation:Lerp(destino.Rotation, u) + pos)   -- 27/11: arfa junto (pouso no barranco)
			if entrouSolido(cfAntesS) then                       -- 21/12: bateu em obstaculo solido no salto = cai ali mesmo
				destino = CFrame.new(cfAntesS.X, destino.Y, cfAntesS.Z) * destino.Rotation; BASE = destino
				local cfQ = modelo:GetPivot(); modelo:PivotTo(destino); if entrouSolido(cfQ) then destino = cfQ; BASE = cfQ end
				log("EMBOSCADA: obstaculo solido no salto, pousa antes"); break
			end
		end
		if est.gen ~= g then return end
		-- pouso com peso: impacto em area (servidor), derruba; o cliente mostra o impacto
		BASE = destino; local respinga = medirAgua(destino.Position) ~= nil
		if CFG.GiroEmboscada.pose_terra == false then est.naAgua = respinga else est.naAgua = nadaEm(destino.Position) end   -- 10/12
		local fp = T.tocar("Crocodilo_EmboscadaPouso", 0.05, nil, 0.05)   -- 09/12 trocas cruzadas (RETORNO: tirar o 4o argumento nas 3)
		-- 09/12: o repouso ja esta por baixo quando o pouso acaba (no observador o fim do clipe e local e o proximo chega pela rede)
		if est.montadoFase == "montado" then T.tocarLoco(est.naAgua and "Crocodilo_NadoParado" or "Crocodilo_Repouso", 0.15) else restoAoFim(g, fp) end
		-- boca fecha de estalo no impacto (a mordida)
		local cen = destino.Position + destino.LookVector * G.centro_frente
		fx("giro_pouso", Vector3.new(cen.X, pousoAgua and destino.Y or chaoEm(cen), cen.Z), G.raio, respinga)
		do local t1 = os.clock(); local mordeu = false; local cm = fp:GetMarkerReachedSignal("morde"):Connect(function() mordeu = true end)
			while est.gen == g and not mordeu and os.clock() - t1 < 0.3 do RS.Heartbeat:Wait() end; cm:Disconnect() end
		if est.gen ~= g then return end
		do local dd = bocaNoCorpo(alvoE)                        -- 27/11: pousou a <1,5 do corpo (raso x presa boiando): o corpo se ajusta e encosta
			-- 10/12 lote Sons e acertos: o ajuste nunca agia (o 3o argumento dizia "agua", onde o corpo fica parado desde 03/12). Com as
			-- patas no chao ele vale so para o erro MINIMO (ate 0,3 alem do contato; anda no maximo 0,4). RETORNO: `true` e 1.2 no lugar.
			if dd > G.contato_boca and dd <= G.contato_boca + 0.3 then local d2 = encostarBoca(g, alvoE, est.naAgua, 0.4); log("EMBOSCADA: encostou a boca (%.2f -> %.2f)", dd, d2) end end
		if est.gen ~= g then return end
		local acertos, derrubados = 0, {}
		for _, a in ipairs(alvosDe()) do
			if alvoValido(a) and not a:GetAttribute("Agarrado") then
				local d = bocaNoCorpo(a)                               -- 26/11: DENTES no corpo (ossos da boca no estalo)
				if d <= G.contato_boca then
					local b = a:GetAttribute("Distraido") and bonus or 1.0
					local dano = G.dano_base * mult * b
					ferir(a, dano, "Emboscada"); acertos += 1
					log("MORDIDA DA EMBOSCADA: dentes em %s (%.2f) -> dano %.0f%s", a.Name, d, dano, b > 1 and " (distraido +50%)" or "")
					local r = M.rolarControle(a, "GiroEmboscada")             -- 20/11: queda pelo contrato de porte (Caido/CaidoAte)
					if r.efeito == "queda" then table.insert(derrubados, a) end
				end
			end
		end
		if acertos == 0 then log("EMBOSCADA: dentes nao encostaram em ninguem (alvo %s a %.2f da boca)", alvoE.Name, bocaNoCorpo(alvoE)) end
		if not est.naAgua and CFG.GiroEmboscada.pose_terra ~= false then   -- 10/12: mordida resolvida = o corpo desce e apoia (antes ficava suspenso ate o fim do clipe)
			BASE = M.apoiado(BASE); moverPivo(BASE, 0.25); modelo:SetAttribute("EstadoChao", "terra")
		end
		task.delay(0.6, function() modelo:SetAttribute("NoAr", false) end)
		fp.Stopped:Wait()
		if est.gen == g then M.cancelar("fim_giro_emboscada") end
		-- 20/11: IA decide FINALIZAR / POUPAR / APROVEITAR cada alvo derrubado (uma decisao por queda)
		for _, a in ipairs(derrubados) do
			if M.decidirQueda(a) == "FINALIZAR" then M.finalizar(a); break end
		end
	end)
	return "iniciado"
end

M.emboscada = M.giroEmboscada                                -- 20/11: nome oficial "Emboscada" (sem giro)

-- ================================================================ Cauda de Mare (P4, 16/11) [PROPOSTA]
-- Agua (CaudaDeMare, boiando) ou terra (CaudaDeMareTerra, patas plantadas). O ACERTO segue a TRAJETORIA REAL da cauda:
-- durante a varredura (0,42-0,75 s do clipe) o servidor amostra os ossos Cauda3..Cauda8 a cada quadro e atinge quem
-- estiver a ate `largura` da linha da cauda (cada boneco uma vez), empurrando no sentido da varredura. Nada e atingido
-- atras/fora do arco percorrido. A cobertura medida (graus do arco da ponta) e comparada com os 360 propostos (ref. 4).
local OSSOS_CAUDA = {"Cauda3", "Cauda4", "Cauda5", "Cauda6", "Cauda7", "Cauda8"}
local function distSeg(p, a, b)
	local ab = b - a; local t = ab.Magnitude > 1e-4 and math.clamp((p - a):Dot(ab) / ab:Dot(ab), 0, 1) or 0
	return (p - (a + ab * t)).Magnitude
end
-- 20/11 ONDA REAL (usuario: "as ondas tem como objetivo causar dano e empurrar"; "Onda real que avanca"): no impacto da
-- cauda sai uma onda em anel a partir da ponta da cauda; a FRENTE da onda cresce ate `onda_agua` (terra: onda de LAMA
-- menor, `onda_terra`) em `onda_dur_*` s. Cada alvo que a frente alcanca (superficie do corpo) e atingido UMA vez: dano
-- de Agua e empurrao para fora do centro, deslizando (nao teletransporta). Quem a cauda ja acertou direto nao leva a onda.
local function empurrarSuave(a, delta, dur)
	if M.ehAnimal(a) then return end                            -- 20/12
	local raiz = a:FindFirstChild("HumanoidRootPart") or a.PrimaryPart
	if raiz and not raiz.Anchored then                         -- com fisica: impulso horizontal + um pouco para cima
		raiz.AssemblyLinearVelocity += delta / dur + Vector3.new(0, 6, 0); return
	end
	local ini = a:GetPivot(); local t = 0
	task.spawn(function()
		while t < dur and a.Parent do
			t += RS.Heartbeat:Wait(); local u = math.min(1, t / dur); u = 1 - (1 - u) * (1 - u)   -- desacelera (agua freia)
			if a:GetAttribute("Agarrado") then return end
			a:PivotTo(ini + delta * u)
		end
	end)
end
local function ondaReal(c0, naAgua, jaAtingidos, dirOnda)
	local K = CFG.Cauda
	local meio = dirOnda and math.rad(K.onda_meio_graus) or nil       -- 27/11: setor na direcao da varredura (nil = anel antigo)
	local R = naAgua and K.onda_agua or K.onda_terra
	local dur = naAgua and K.onda_dur_agua or K.onda_dur_terra
	local dano = naAgua and K.onda_dano_agua or K.onda_dano_terra
	local emp = naAgua and K.onda_empurrao_agua or K.onda_empurrao_terra
	fx("onda", c0, R, dur, naAgua, dirOnda, meio)
	log("ONDA %s: raio %.0f em %.2f s, dano %d, empurra %.0f%s", naAgua and "DE AGUA" or "DE LAMA", R, dur, dano, emp, meio and string.format(", setor de %.0f graus na direcao da varredura", 2 * math.deg(meio)) or "")
	local t, n = 0, 0
	local dono = modelo                                       -- 27/11 robustez: crocodilo removido = a onda dele para (sem dano atrasado)
	local con; con = RS.Heartbeat:Connect(function(dt)
		if dono ~= modelo or not dono:IsDescendantOf(workspace) then con:Disconnect(); log("ONDA interrompida: crocodilo removido (%d atingido(s) antes)", n); return end
		t += dt; local u = math.min(1, t / dur); local r = R * (1 - (1 - u) * (1 - u))   -- rapida no inicio, perde forca
		for _, a in ipairs(alvosDe()) do
			if not jaAtingidos[a] and alvoValido(a) and not a:GetAttribute("Agarrado") then
				local ca = centro(a)
				local noSetor = true
				if ca and meio then
					local v = (ca - c0) * Vector3.new(1, 0, 1)
					noSetor = v.Magnitude < 1.5 or math.acos(math.clamp(v.Unit:Dot(dirOnda), -1, 1)) <= meio
				end
				if ca and noSetor then
					local d = contatoCorpo(a, Vector3.new(c0.X, ca.Y, c0.Z))
					if d <= r then
						jaAtingidos[a] = true; n += 1
						local dir = (ca - c0) * Vector3.new(1, 0, 1); dir = dir.Magnitude > 0.05 and dir.Unit or Vector3.new(1, 0, 0)
						local e = emp * (1 - 0.4 * u)                       -- quem e pego mais longe e empurrado menos
						ferir(a, dano, "CaudaDeMare_Onda"); empurrarSuave(a, dir * e, 0.45)
						log("ONDA alcancou %s a %.1f do centro (t=%.2f): dano %d, empurrado %.1f", a.Name, d, t, dano, e)
					end
				end
			end
		end
		if u >= 1 then con:Disconnect(); log("ONDA terminou: %d atingido(s) pela onda", n) end
	end)
end

function M.caudaDeMare()
	if not podeIdade("cauda") then return "idade" end
	local g = iniciar("CaudaDeMare"); if not g then return "ocupado" end
	local K = CFG.Cauda
	local cf0 = modelo:GetPivot(); local sup, fundo = medirAgua(cf0.Position)
	local naAgua = sup ~= nil and (sup - fundo) > 1
	local nivel = naAgua and sup or chaoEm(cf0.Position)
	-- 02/12 lote continuidade: o clipe anterior (repouso sem cavaleiro) sai em 0,1 s enquanto a Cauda entra (antes: parado na
	-- hora). RETORNO: tirar o 4o argumento.
	local f = T.tocar(naAgua and "Crocodilo_CaudaDeMare" or "Crocodilo_CaudaDeMareTerra", 0.1, nil, 0.1)
	-- 02/12 RETORNO SEM CAVALEIRO NA AGUA: a Espreita so entrava no FIM (M.cancelar); no observador o fim da Cauda e local e o
	-- Play chega pela rede (medido em B: peso total 0,01-0,22 por ~0,15 s). Fica por baixo o NadoParado (camada Movement,
	-- invisivel sob o clipe Action de corpo inteiro); M.cancelar o retira quando a Espreita entra. NUNCA o mesmo clipe nas
	-- duas camadas: no cliente as duas faixas viram uma e parar a de baixo apaga a de cima (medido: B ficou sem faixa).
	-- Terra sem cavaleiro: sem camada de baixo (o Repouso final e o mesmo clipe). Montado: ver poder montado.
	-- RETORNO: apagar esta linha e o pararLoco em M.cancelar.
	if est.montadoFase ~= "montado" and est.naAgua then T.tocarLoco("Crocodilo_NadoParado", 0) end
	-- 02/12 FIM SEM CAVALEIRO EM TERRA: o Repouso so entrava depois do fim (local no observador) -> peso 0 por ~0,13 s. A 0,35 s
	-- do fim o Repouso (a MESMA faixa Action que M.cancelar usaria; nada em outra camada) entra em 0,3 s enquanto a Cauda
	-- termina sozinha (o giro do corpo segue a Cauda ate o fim); M.cancelar mantem essa faixa em vez de reinicia-la.
	-- RETORNO: apagar este bloco e o uso de est.restoJa em M.cancelar.
	if est.montadoFase ~= "montado" and not est.naAgua then
		table.insert(est.cons, RS.Heartbeat:Connect(function()
			if est.gen ~= g or est.restoJa or not f.IsPlaying or f.Length <= 0 then return end
			if f.TimePosition >= f.Length - 0.35 then est.restoJa = "Crocodilo_Repouso"; T.faixa("Crocodilo_Repouso"):Play(0.3) end
		end))
	end
	log("CAUDA DE MARE em %s", naAgua and "AGUA (onda maior, empurra mais)" or "TERRA (lama, empurra menos)")
	modelo:SetAttribute("Nivel", nivel); modelo:SetAttribute("CaudaVarre", naAgua and "agua" or "terra")
	local atingidos, angs = {}, {}
	local antPonta, dirOnda
	-- 27/11 revisao aprovada: o corpo sustenta a torcao girando em torno da linha das patas da frente (a garupa e a cauda
	-- varrem juntas): prepara para o lado oposto, varre, recupera ao rumo inicial sem estalo. A cauda do clipe varre de +X
	-- para -X (cauda para a esquerda do corpo); yaw negativo leva a garupa para o mesmo lado.
	local _, yaw0 = cf0:ToOrientation(); local Pf = cf0.Position + Vector3.new(cf0.LookVector.X, 0, cf0.LookVector.Z).Unit * K.giro_frente
	local function suave(u) u = math.clamp(u, 0, 1); return u * u * (3 - 2 * u) end
	local function yawEm(tp)
		local dur = f.Length > 0 and f.Length or 1.5
		if tp < 0.42 then return math.rad(K.torcao_prep) * suave(tp / 0.42) end
		if tp < 0.75 then return math.rad(K.torcao_prep) + (math.rad(-K.torcao_varre) - math.rad(K.torcao_prep)) * suave((tp - 0.42) / 0.33) end
		return math.rad(-K.torcao_varre) * (1 - suave((tp - 0.75) / math.max(0.2, dur - 0.85)))
	end
	table.insert(est.cons, RS.Heartbeat:Connect(function()
		if est.gen ~= g or not f.IsPlaying then return end
		local y = yawEm(f.TimePosition)
		girarSeguro(CFrame.new(Pf) * CFrame.Angles(0, y, 0) * CFrame.new(-Pf) * cf0)   -- 22/12: era PivotTo
	end))
	table.insert(est.cons, RS.Heartbeat:Connect(function()
		if est.gen ~= g then return end
		local tp = f.TimePosition
		if tp < 0.42 or tp > 0.75 then return end
		local pts = {}; for _, n in ipairs(OSSOS_CAUDA) do local b = osso(n); if b then table.insert(pts, b.TransformedWorldCFrame.Position) end end
		local ponta = pts[#pts]; local l = cf0:PointToObjectSpace(ponta)      -- 27/11: arco medido no RUMO INICIAL (inclui a torcao)
		table.insert(angs, math.deg(math.atan2(l.X, l.Z)))                   -- 0 = cauda reta para tras
		local dirV = antPonta and (ponta - antPonta) * Vector3.new(1, 0, 1) or Vector3.zero; antPonta = ponta
		if dirV.Magnitude > 0.05 then dirOnda = dirV.Unit end
		for _, a in ipairs(alvosDe()) do
			if not atingidos[a] and alvoValido(a) and not a:GetAttribute("Agarrado") then
				local c = centro(a); local c2 = Vector3.new(c.X, 0, c.Z); local d = math.huge
				for i = 1, #pts - 1 do                              -- 20/11: a cauda precisa TOCAR a superficie do corpo
					for k = 0, 3 do d = math.min(d, contatoCorpo(a, pts[i]:Lerp(pts[i + 1], k / 3))) end
				end
				if d <= HB.contatoCauda then
					atingidos[a] = true
					local emp = naAgua and K.empurrao_agua or K.empurrao_terra
					local dir = dirV.Magnitude > 0.01 and dirV.Unit or (c2 - Vector3.new(cf0.X, 0, cf0.Z)).Unit
					if not M.ehAnimal(a) then a:PivotTo(a:GetPivot() + M.empurraLivre(a, dir * emp)) end
					ferir(a, K.dano, "CaudaDeMare")
					log("ACERTO na trajetoria: %s, cauda a %.2f da superficie (t=%.2f), dano %d, empurrado %.0f", a.Name, d, tp, K.dano, emp)
					M.rolarControle(a, "CaudaDeMare")
				end
			end
		end
	end))
	table.insert(est.cons, f:GetMarkerReachedSignal("impacto_cauda"):Connect(function()
		if est.gen ~= g then return end
		local p = osso("Cauda7").TransformedWorldCFrame.Position
		ondaReal(Vector3.new(p.X, nivel, p.Z), naAgua, atingidos, dirOnda)   -- 27/11: onda nasce na ponta e corre na direcao da varredura
	end))
	table.insert(est.cons, f.Stopped:Connect(function()
		if est.gen ~= g then return end
		local a0, a1 = angs[1] or 0, angs[#angs] or 0
		local n = 0; for a in pairs(atingidos) do n += 1 end
		local amin, amax = math.huge, -math.huge; for _, a in ipairs(angs) do amin = math.min(amin, a); amax = math.max(amax, a) end
		log("COBERTURA REAL (rumo inicial): ponta de %.0f a %.0f graus = arco de %.0f graus (antes ~74; varredura direcional, nao 360); atingidos %d", a0, a1, (amax > amin) and (amax - amin) or 0, n)
		local _, yF = modelo:GetPivot():ToOrientation(); log("CAUDA: rumo final %.1f graus do inicial (recupera sem estalo)", math.deg(yF - yaw0))
		M.cancelar("fim_cauda")
	end))
	return "iniciado"
end

-- ================================================================ Escamas Grossas (passiva, P4) [PROPOSTA]
-- Ref. secao 4: -15% de dano fisico. Teste: dois golpes fisicos equivalentes, com e sem a passiva, em terra e na agua.
-- O recuo (empurrao do golpe) e o mesmo com e sem a passiva; muda so com o meio (agua empurra mais). Pulso curto nas
-- escamas no ponto do impacto (cliente), sem escudo permanente.
-- PvP (19/11): opcoes.deVitima = golpe da propria presa na cabeca (encurta a pegada); opcoes.pesado = golpe que atordoa/derruba.
-- Golpe de aliado durante a pegada PvP soma dano; >= 8% da vida (ou pesado) solta na hora e deixa a boca aberta 0,6 s.
function M.receberGolpe(dano, ponto, passiva, opcoes)
	opcoes = opcoes or {}
	if est.caido then est.caido.ult = os.clock(); log("GOLPE ignorado: crocodilo caido sem vida (o combate continua)"); return 0, 0 end   -- 11/12 lote Morte
	if est.poder == "Finalizacao" and dano > 0 then est.feridoFinal = true end   -- 20/11: ferido durante a finalizacao = solta
	local E = CFG.Escamas
	local final = passiva and dano * (1 - E.reducao) or dano
	if est.alvo and est.pvp and est.limite then
		local P = CFG.AgarraoPvP
		if opcoes.deVitima then
			local corte = math.min(P.golpe_vitima, P.golpe_vitima_max - est.cortado)
			if corte > 0 then est.cortado += corte; est.limite -= corte end
			log("PvP: a presa golpeou a cabeca -> pegada -%.1f s (total -%.1f de %.1f)", corte, est.cortado, P.golpe_vitima_max)
		else
			est.danoPegada += final
			local limiar = P.soltar_pct * E.vida
			if opcoes.pesado or est.danoPegada >= limiar then
				log("PvP: ALIADO%s SOLTOU a presa (%s; dano somado %.0f de %.0f) -> boca aberta %.1f s", opcoes.de and (" " .. opcoes.de) or "", opcoes.pesado and "golpe pesado" or "dano", est.danoPegada, limiar, P.boca_aberta)
				est.bocaAbertaAte = os.clock() + P.boca_aberta
				M.cancelar("aliado_soltou")
				fx("escamas_pulso", ponto)
			else
				log("PvP: aliado%s golpeou (dano somado %.0f de %.0f)", opcoes.de and (" " .. opcoes.de) or "", est.danoPegada, limiar)
			end
		end
	end
	local cf = modelo:GetPivot(); local sup, fundo = medirAgua(cf.Position); local naAgua = sup ~= nil and (sup - fundo) > 1
	local recuo = naAgua and E.recuo_agua or E.recuo_terra
	local dir = (cf.Position - ponto) * Vector3.new(1, 0, 1); dir = dir.Magnitude > 0.1 and dir.Unit or -cf.LookVector
	local novo = cf + dir * recuo
	if opcoes.agressor and opcoes.agressor:IsA("Model") then est.agressor = opcoes.agressor; est.agressorEm = os.clock() end   -- 10/12 IA: quem bateu
	if not est.poder and not est.montadoFase and not est.iaAnda then BASE = novo; moverPivo(novo, 0.22) end   -- 26/11: montado nao recua (brigava com a locomocao)
	local vida = (modelo:GetAttribute("VidaTeste") or E.vida) - final; modelo:SetAttribute("VidaTeste", vida)
	if passiva then fx("escamas_pulso", ponto) end
	if vida > 0 and final > 0 and M.reagirGolpe then M.reagirGolpe() end    -- 10/12: so visual (11/12 lote Morte: nao com vida zerada)
	table.insert(M.log, string.format("GOLPE %s em %s: %.0f -> %.0f de dano (%s), recuo %.1f, vida %.0f", passiva and "COM Escamas" or "SEM Escamas", naAgua and "agua" or "terra", dano, final, passiva and "-15%" or "cheio", recuo, vida))
	mostrar(M.log[#M.log])
	if vida <= 0 and M.cair then M.cair(opcoes.de or "golpe") end   -- 11/12 lote Morte: vida zerada = cai incapacitado
	return final, recuo
end

-- ================================================================ Soltar aliado (usuario 19/11) [PROPOSTA]
-- Quando o crocodilo agarra a criatura de um jogador (PvP), os aliados dela (o cavaleiro que pulou e quem estiver no
-- atributo "Aliados" da criatura, lista de UserIds) a ate `aviso_raio` recebem a opcao "Soltar aliado" (botao + tecla E).
-- Ao escolher, o SERVIDOR valida (e aliado, a pegada continua) e leva o personagem ate a cabeca do crocodilo andando de
-- verdade (Humanoid:MoveTo); perto, ele vira para a cabeca e golpeia; cada golpe so conta se estiver a ate `soco_alcance`
-- da cabeca no instante do impacto. Os golpes somam como os de qualquer aliado (8% da vida solta). Para quando a criatura
-- e solta, a pegada termina, o jogador morre ou passam `ir_max` s.
local ACP = game:GetService("AnimationClipProvider")
local function animSoco()                                   -- golpe R15 de TESTE (KFS registrado so no Studio)
	if est.animSoco then return est.animSoco end
	local kfs = Instance.new("KeyframeSequence"); kfs.Loop = false; kfs.Priority = Enum.AnimationPriority.Action
	for _, q in ipairs({{0, 0, 0, 0}, {0.14, -35, 75, -12}, {0.24, 100, 5, 20}, {0.36, 90, 10, 15}, {0.55, 0, 0, 0}}) do
		local kf = Instance.new("Keyframe"); kf.Time = q[1]
		local hrp = Instance.new("Pose"); hrp.Name = "HumanoidRootPart"; hrp.Weight = 0; hrp.Parent = kf
		local lt = Instance.new("Pose"); lt.Name = "LowerTorso"; lt.Weight = 0; lt.Parent = hrp
		local ut = Instance.new("Pose"); ut.Name = "UpperTorso"; ut.CFrame = CFrame.Angles(0, math.rad(q[4]), 0); ut.Parent = lt
		local ua = Instance.new("Pose"); ua.Name = "RightUpperArm"; ua.CFrame = CFrame.Angles(math.rad(q[2]), 0, 0); ua.Parent = ut
		local la = Instance.new("Pose"); la.Name = "RightLowerArm"; la.CFrame = CFrame.Angles(math.rad(q[3]), 0, 0); la.Parent = ua
		kf.Parent = kfs
	end
	est.animSoco = Instance.new("Animation"); est.animSoco.AnimationId = ACP:RegisterAnimationClip(kfs)
	return est.animSoco
end
avisarAliados = function(vit)                              -- chamada no contato do agarrao PvP
	local P = CFG.AgarraoPvP; est.avisados = {}
	local ids = "," .. tostring(vit:GetAttribute("Aliados") or "") .. ","
	for _, pl in ipairs(game.Players:GetPlayers()) do
		local ch = pl.Character; local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		local aliado = (est.cavaleiro ~= nil and ch == est.cavaleiro) or ids:find("," .. pl.UserId .. ",", 1, true) ~= nil
		if hrp and aliado and (hrp.Position - (centro(vit) or hrp.Position)).Magnitude <= P.aviso_raio then
			table.insert(est.avisados, pl); AVISO:FireClient(pl, "mostrar", vit.Name)
			log("SOLTAR ALIADO: opcao mostrada a %s", pl.Name)
		end
	end
end
local function irBater(pl, vit)
	local P = CFG.AgarraoPvP
	local ch = pl.Character; local h = ch and ch:FindFirstChildOfClass("Humanoid"); local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
	if not (h and hrp) then return end
	if hrp.Anchored then hrp.Anchored = false end; h.Sit = false
	local cab = osso("Cabeca"); local tr = h:FindFirstChildOfClass("Animator"):LoadAnimation(animSoco())
	log("SOLTAR ALIADO: %s vai ate a cabeca do crocodilo (%.1f studs)", pl.Name, (hrp.Position - cab.TransformedWorldCFrame.Position).Magnitude)
	local t0, prox = os.clock(), 0
	while est.alvo == vit and h.Health > 0 and os.clock() - t0 < P.ir_max do
		local hp = cab.TransformedWorldCFrame.Position; local plano = Vector3.new(hp.X, hrp.Position.Y, hp.Z)
		if (hrp.Position - hp).Magnitude > P.soco_alcance - 1.5 then
			local lado = hrp.Position - plano; lado = lado.Magnitude > 0.1 and lado.Unit or modelo:GetPivot().RightVector
			h:MoveTo(plano + lado * P.soco_parar)
		elseif os.clock() >= prox then
			prox = os.clock() + P.soco_intervalo
			h:MoveTo(hrp.Position); hrp.CFrame = CFrame.lookAt(hrp.Position, plano)
			tr:Play(0.05, 1, 1.1)
			task.delay(0.22, function()                         -- impacto: o servidor confere o alcance agora
				if est.alvo ~= vit then return end
				local p2 = cab.TransformedWorldCFrame.Position; local d = (hrp.Position - p2).Magnitude
				if d <= P.soco_alcance then log("SOLTAR ALIADO: golpe de %s ACERTOU a %.1f studs", pl.Name, d); M.receberGolpe(P.soco_dano, p2, true, {de = pl.Name})
				else log("SOLTAR ALIADO: golpe de %s fora do alcance (%.1f > %.1f)", pl.Name, d, P.soco_alcance) end
			end)
		end
		task.wait(0.1)
	end
	h:MoveTo(hrp.Position)
	log("SOLTAR ALIADO: %s terminou (%s)", pl.Name, est.alvo == vit and "tempo/queda" or "aliado solto ou pegada acabou")
end
M.cons = {}                                                   -- 20/12: ligacoes que M.encerrar solta (crocodilo de jogador que saiu)
table.insert(M.cons, AVISO.OnServerEvent:Connect(function(pl, acao)
	if acao ~= "ir" then return end
	if MODS ~= PASTA and not est.alvo then return end
	local vit = est.alvo; local ok = false
	for _, p in ipairs(est.avisados or {}) do if p == pl then ok = true end end
	if not (vit and est.pvp and ok) then log("SOLTAR ALIADO recusado para %s (sem pegada PvP ativa ou nao e aliado)", pl.Name); return end
	est.indo = est.indo or {}; if est.indo[pl] then return end
	est.indo[pl] = true
	task.spawn(function() irBater(pl, vit); est.indo[pl] = nil end)
end))

-- ================================================================ Sentido de Vibracao (passiva, usuario 19/11) [PROPOSTA]
-- Na agua (raio 40) ou em terra a ate 10 studs da agua (raio 20), o crocodilo percebe criaturas que SE MOVEM por perto,
-- mesmo sem ve-las (sem cone de visao). So informacao: nao causa dano nem muda os poderes. Parado nao vibra. O terreno
-- solido entre os dois bloqueia (agua nao). O SERVIDOR decide quem foi percebido e manda so ao dono (atributo DonoUserId
-- do crocodilo) as posicoes, para o cliente desenhar uma ondulacao discreta. M.vibracao = ultima leitura (teste/log).
local VIB = RepS:FindFirstChild("Crocodilo_Vibracao") or Instance.new("RemoteEvent"); VIB.Name = "Crocodilo_Vibracao"; VIB.Parent = RepS
M.vibracao = {meio = "fora", n = 0, nomes = {}}
local ultimaPos = {}
local function ondeEsta()                                    -- "agua", "margem" ou "fora" (servidor mede a agua real)
	local p = modelo:GetPivot().Position
	local sup, fundo = medirAgua(p)
	if sup and sup - fundo > 1 then return "agua", sup end
	local V = CFG.Vibracao
	for i = 0, 7 do
		local a = i * math.pi / 4; local s2, f2 = medirAgua(p + Vector3.new(math.cos(a), 0, math.sin(a)) * V.margem)
		if s2 and s2 - f2 > 0.5 then return "margem", s2 end
	end
	return "fora", nil
end
local rpTerreno = RaycastParams.new(); rpTerreno.FilterType = Enum.RaycastFilterType.Include; rpTerreno.IgnoreWater = true
rpTerreno.FilterDescendantsInstances = {workspace.Terrain}
task.spawn(function()
	while modelo.Parent do
		local V = CFG.Vibracao; task.wait(V.intervalo)
		local meio = ondeEsta(); local raio = meio == "agua" and V.raio_agua or (meio == "margem" and V.raio_margem or 0)
		local cab = (osso("Cabeca") and osso("Cabeca").TransformedWorldCFrame.Position) or modelo:GetPivot().Position
		local achados, nomes = {}, {}
		local cands = {}
		for _, a in ipairs(alvosDe()) do if a:IsA("Model") then table.insert(cands, a) end end
		for _, pl in ipairs(game.Players:GetPlayers()) do if pl.Character and pl.UserId ~= modelo:GetAttribute("CavaleiroUserId") then table.insert(cands, pl.Character) end end   -- 20/11: o proprio cavaleiro nao conta
		local vistos = {}
		for _, m in ipairs(cands) do
			local h = M.humDe(m); local c = centro(m)
			if h and h.Health > 0 and c and m ~= modelo then
				vistos[m] = true
				local antes = ultimaPos[m]; ultimaPos[m] = c
				local vel = antes and ((c - antes) * Vector3.new(1, 0, 1)).Magnitude / V.intervalo or 0
				local d = (c - cab).Magnitude
				if raio > 0 and d <= raio and vel >= V.vel_min and vel <= V.vel_max then
					local r = workspace:Raycast(cab, c - cab, rpTerreno)
					if not r then table.insert(achados, c); table.insert(nomes, string.format("%s (%.0f studs, %.1f/s)", m.Name, d, vel)) end
				end
			end
		end
		for m in pairs(ultimaPos) do if not vistos[m] then ultimaPos[m] = nil end end
		local mudou = #nomes ~= M.vibracao.n or meio ~= M.vibracao.meio
		M.vibracao = {meio = meio, n = #nomes, nomes = nomes, raio = raio}
		modelo:SetAttribute("Vibracao", #nomes)
		if mudou and #nomes > 0 then log("VIBRACAO (%s, raio %d): %s", meio, raio, table.concat(nomes, "; ")) end
		local dono = game.Players:GetPlayerByUserId(modelo:GetAttribute("DonoUserId") or 0)
		if dono and #achados > 0 then VIB:FireClient(dono, achados) end
	end
end)

-- ================================================================ Controle por porte + Finalizacao (20/11) [PROPOSTA]/[A TESTAR]
-- Regras passadas ao Lobo Ancestral (contrato CONTRATO-CONTROLE-PORTE.md), adotadas no crocodilo:
-- * depois de um acerto valido com dano, UMA rolagem no servidor: chance = base x impacto x porte relativo x Forca relativa;
--   lentidao/claudicacao/queda (Caido/CaidoAte, nunca Incapacitado numa queda recuperavel); colossal metade; teto 60%;
--   >= 4 s DE PE entre quedas (do fim do levantar); PvP (criatura de jogador): duracao x0,5, cai pela metade a cada repeticao
--   em 12 s, depois de 2 seguidas imune por duracao + 8 s. O Giro de Emboscada derruba sempre (v6.2), com a duracao do contrato.
-- * finalizacao PROPRIA do crocodilo = MORDIDA ESMAGADORA (usuario 20/11): sibilo anunciado, aproxima andando, prende a
--   cabeca/pescoco do caido e MEXE A BOCA cravando os dentes (sem girar o corpo); interrompivel o tempo todo (alvo levanta/protegido/removido/ferido = solta,
--   sem dano). Desfecho: selvagem morre; criatura de jogador e RETIRADA (refugio simulado, Vida mantida); humano nunca.
-- * IA: uma decisao por queda (FINALIZAR / POUPAR / APROVEITA), com motivo; crocodilo de dono nao finaliza sozinho.
local CT = CFG.Controle
local function deJogador(m) return (m:GetAttribute("DonoUserId") or 0) ~= 0 or m:GetAttribute("PvP") == true end
local function classePorte(m)
	local ombro, comp, idade, forca
	if m == modelo then comp, idade, forca = CT.porte.comprimento, m:GetAttribute("Idade") or "Adulto", CT.porte.forca
	else ombro, comp, idade, forca = m:GetAttribute("PorteOmbro"), m:GetAttribute("PorteComprimento"), m:GetAttribute("Idade") or "Adulto", m:GetAttribute("Forca") end
	local medida, fonte = ombro, "ombro"
	if not medida and comp then medida, fonte = comp / 2.5, "comprimento/2,5" end
	if not medida then
		local _, sz = m:GetBoundingBox(); medida, fonte = math.max(sz.Y, math.max(sz.X, sz.Z) / 2.5), "estimado pela caixa"
	else medida *= (m == modelo and (CFG.Idade and CFG.Idade.S or ESC) or CT.tamanhoIdade[idade] or 1) end   -- 20/12: o proprio tamanho real
	local nome, idx = "colossal", 4
	for i, c in ipairs(CT.classes) do if medida < c[2] then nome, idx = c[1], i; break end end
	return {nome = nome, idx = idx, medida = medida, fonte = fonte, forca = (forca or 20) * (CT.forcaIdade[idade] or 1), idade = idade}
end
M.classePorte = classePorte
local function levantar(a)
	if not a.Parent or not a:GetAttribute("Caido") then return end
	local orig = est.origQueda and est.origQueda[a]
	if orig and a:FindFirstChildOfClass("Humanoid") and not a:GetAttribute("Agarrado") then a:PivotTo(orig) end
	a:SetAttribute("Caido", false); a:SetAttribute("CaidoAte", nil); a:SetAttribute("Derrubado", false)
	a:SetAttribute("LevantouEm", agora())
	if est.origQueda then est.origQueda[a] = nil end
	if not a:GetAttribute("Incapacitado") then
		local tl = tocarNaPresa(a, "Crocodilo_Levantar", false)
		if tl then tl.Stopped:Once(function() if a.Parent and not a:GetAttribute("Caido") and not a:GetAttribute("Incapacitado") then tocarNaPresa(a, "Crocodilo_Repouso", true) end end) end
	end
	log("CONTROLE: %s levantou", a.Name)
end
M.levantar = levantar
aplicarQueda = function(a, dur)                          -- (declarada no ARREMESSO)
	est.origQueda = est.origQueda or {}
	local orig = a:GetPivot(); est.origQueda[a] = orig
	a:SetAttribute("Caido", true); a:SetAttribute("CaidoAte", agora() + dur); a:SetAttribute("Derrubado", true)
	local _, sz = a:GetBoundingBox()
	-- 20/11 encaixe: presa com esqueleto proprio fica CAIDA com o clipe dela (deitada); boneco em pe sem clipes: tomba
	if not tocarNaPresa(a, "Crocodilo_DescansoDeitado", true) and sz.Y > math.max(sz.X, sz.Z) then a:PivotTo(orig * CFrame.Angles(math.rad(80), 0, 0) - Vector3.new(0, 1.5, 0)) end
	task.delay(dur, function() if a.Parent and a:GetAttribute("Caido") and (a:GetAttribute("CaidoAte") or 0) <= agora() + 0.05 then levantar(a) end end)
end
function M.rolarControle(a, tipo, forcar)
	local g = CT.golpes[tipo]
	if not g or not a or not a.Parent then return {efeito = "nenhum", motivo = "golpe sem controle"} end
	if game.Players:GetPlayerFromCharacter(a) then return {efeito = "nenhum", motivo = "humano: regra so de criatura"} end
	if M.ehAnimal(a) then return {efeito = "nenhum", motivo = "animal de outro sistema"} end   -- 20/12
	local A, B = classePorte(modelo), classePorte(a)
	local dif = math.clamp(A.idx - B.idx, -3, 3)
	local fP = CT.porteRelativo[dif]; local fF = math.clamp(A.forca / math.max(B.forca, 1), CT.forcaMinMax[1], CT.forcaMinMax[2])
	local base = g.impacto * fP * fF
	local cQ = (g.impacto >= CT.queda.impactoMin) and math.min(1, CT.queda.chance * base) or 0
	local cM = (g.impacto >= CT.manca.impactoMin) and math.min(1, CT.manca.chance * base) or 0
	local cL = math.min(1, CT.lento.chance * base)
	local efeito, motivo = "nenhum", "sorteio"
	local r = math.random()
	if g.derrubaSempre or forcar == "queda" or r < cQ then efeito = "queda"
	elseif forcar == "manca" or r < cQ + cM then efeito = "manca"
	elseif forcar == "lento" or r < cQ + cM + cL then efeito = "lento" end
	if efeito == "queda" then                                   -- anti-repeticao: >= 4 s de pe desde o fim do levantar
		local lev = a:GetAttribute("LevantouEm")
		if a:GetAttribute("Caido") then efeito, motivo = "manca", "ja caido"
		elseif lev and agora() - lev < CT.queda.intervaloMin then efeito, motivo = "manca", string.format("so %.1f s de pe (< %.0f)", agora() - lev, CT.queda.intervaloMin) end
	end
	local dur
	if efeito == "queda" then
		dur = (tipo == "GiroEmboscada" and CFG.GiroEmboscada.derruba or 3.0) * (CT.duracaoPorte[B.nome] or 1)
		if deJogador(a) then                                      -- PvP: curto e com resistencia a repeticao
			local P = CT.pvp; local hist = a:GetAttribute("PvPQuedas") or ""; local n, ult = 0, 0
			for t in hist:gmatch("[^,]+") do local x = tonumber(t); if x and agora() - x <= P.janela then n += 1; ult = math.max(ult, x) end end
			local imune = a:GetAttribute("PvPImuneAte")
			if imune and agora() < imune then efeito, motivo, dur = "nenhum", "PvP: imune a queda", nil
			else
				dur = dur * P.fatorDur * (0.5 ^ n)
				a:SetAttribute("PvPQuedas", hist .. "," .. string.format("%.2f", agora()))
				if n + 1 >= P.maxSeguidos then a:SetAttribute("PvPImuneAte", agora() + dur + P.imuneSeg) end
			end
		end
		if dur then aplicarQueda(a, dur) end
	elseif efeito == "manca" or efeito == "lento" then
		local e = CT[efeito]; dur = e.dur * (CT.duracaoPorte[B.nome] or 1)
		a:SetAttribute("LentidaoControle", math.min(0.6, e.fracao)); a:SetAttribute("LentidaoAte", agora() + dur)
		if efeito == "manca" then a:SetAttribute("Mancando", true) end
		task.delay(dur, function() if a.Parent and (a:GetAttribute("LentidaoAte") or 0) <= agora() + 0.05 then
			a:SetAttribute("LentidaoControle", nil); a:SetAttribute("LentidaoAte", nil); a:SetAttribute("Mancando", nil) end end)
	end
	log("CONTROLE %s -> %s: croc %s %.1f (F%.0f) x alvo %s %.1f (%s, F%.0f), dif %+d; chances Q%.0f%% M%.0f%% L%.0f%% -> %s%s%s",
		tipo, a.Name, A.nome, A.medida, A.forca, B.nome, B.medida, B.fonte, B.forca, dif, cQ * 100, cM * 100, cL * 100, efeito,
		dur and string.format(" %.2f s", dur) or "", motivo ~= "sorteio" and (" (" .. motivo .. ")") or "")
	return {efeito = efeito, dur = dur, motivo = motivo}
end

-- IA: uma decisao por queda
function M.decidirQueda(a)
	local F = CFG.Finalizacao; local h = a:FindFirstChildOfClass("Humanoid")
	local dec, motivo = "FINALIZAR", "condicoes ok"
	local vidaCroc = (modelo:GetAttribute("VidaTeste") or CFG.Escamas.vida) / CFG.Escamas.vida
	if (modelo:GetAttribute("DonoUserId") or 0) ~= 0 then dec, motivo = "POUPAR", "crocodilo de dono nao finaliza sozinho"
	elseif game.Players:GetPlayerFromCharacter(a) then dec, motivo = "POUPAR", "humano nunca"
	elseif not h or h.Health / h.MaxHealth > F.vidaAlvoMax then dec, motivo = "APROVEITA", string.format("alvo ainda forte (%.0f%% > %.0f%%)", h and h.Health / h.MaxHealth * 100 or 0, F.vidaAlvoMax * 100)
	elseif vidaCroc < F.vidaPropriaMin then dec, motivo = "POUPAR", string.format("propria vida baixa (%.0f%%)", vidaCroc * 100)
	elseif (centro(a) - modelo:GetPivot().Position).Magnitude > F.abordarAte + C_.cabeca then dec, motivo = "POUPAR", "alvo longe demais"
	else
		for _, o in ipairs(alvosDe()) do
			if o ~= a and o:GetAttribute("Inimigo") and alvoValido(o) and not o:GetAttribute("Caido") and (centro(o) - modelo:GetPivot().Position).Magnitude < F.ameacaRaio then
				dec, motivo = "POUPAR", "outro inimigo a menos de " .. F.ameacaRaio .. " studs (" .. o.Name .. ")"; break
			end
		end
	end
	a:SetAttribute("DecisaoQueda", dec .. ": " .. motivo)
	log("DECISAO sobre %s caido: %s (%s)", a.Name, dec, motivo)
	return dec, motivo
end

-- MORDIDA ESMAGADORA
local function pontoFinal(a)                               -- osso de cabeca/pescoco do alvo; sem ossos, topo do corpo
	local melhor, nome = nil, nil
	for _, b in ipairs(a:GetDescendants()) do
		if b:IsA("Bone") then for _, k in ipairs(CFG.Finalizacao.ossosAlvo) do if b.Name:find(k) and not b.Name:find("Olho") then melhor, nome = b, b.Name; break end end end
		if melhor then break end
	end
	if melhor then return function() return melhor.TransformedWorldCFrame.Position end, nome end
	return function() local c = centro(a); return c and Vector3.new(c.X, c.Y, c.Z) end, "corpo"
end
function M.finalizar(a, forcar)
	local F = CFG.Finalizacao
	if game.Players:GetPlayerFromCharacter(a) then log("FINALIZACAO recusada: humano nunca"); return "humano" end
	if not alvoValido(a) then return "alvo_invalido" end
	if M.ehAnimal(a) then return "animal de outro sistema" end   -- 20/12
	if not a:GetAttribute("Caido") then log("FINALIZACAO recusada: %s de pe", a.Name); return "alvo_de_pe" end
	local h = a:FindFirstChildOfClass("Humanoid")
	if not forcar and h.Health / h.MaxHealth > F.vidaAlvoMax then log("FINALIZACAO recusada: %s ainda forte", a.Name); return "alvo_forte" end
	local g = iniciar("Finalizacao", true); if not g then return "ocupado" end
	est.feridoFinal = false
	local pto, nomePto = pontoFinal(a)
	a:SetAttribute("FinalizacaoDe", modelo.Name); modelo:SetAttribute("EmAtaque", "Finalizacao")
	olharPara(pto())
	local function limpa() if a.Parent then a:SetAttribute("FinalizacaoDe", nil) end; modelo:SetAttribute("EmAtaque", nil) end
	local function cancelar(m) if est.gen == g then log("FINALIZACAO CANCELADA (%s), sem dano", m); limpa(); M.cancelar("finalizacao_" .. m) end end
	local function valida()
		if est.gen ~= g then return false end
		if not alvoValido(a) then cancelar("alvo removido ou morto"); return false end
		if not a:GetAttribute("Caido") then cancelar("alvo levantou"); return false end
		if est.feridoFinal then cancelar("crocodilo ferido"); return false end
		return true
	end
	log("FINALIZACAO: sibilo %.1f s -> Mordida esmagadora em %s (%s)", F.anuncio, a.Name, nomePto)
	local fa = T.tocar("Crocodilo_AmeacaInflada", 0.15, nil, 0.15)   -- 09/12 trocas cruzadas na finalizacao (sem pose vazia)
	task.spawn(function()
		local t = 0
		while t < F.anuncio do t += RS.Heartbeat:Wait(); if not valida() then return end end
		-- 20/11 ENCAIXE (usuario): escolhe a regiao do caido que CABE (prefere pescoco/cabeca), aproxima ate a boca ficar perto
		-- dela, poe a boca centralizada (de lado se a regiao estiver baixa) e fecha ate a espessura; nao cabe = so mordida
		local sim, nao = E.escolher(modelo, a, 40, F.ossosAlvo, nil, not est.naAgua and (modelo:GetPivot().Y - C_.pivo + CFG.Agarrao.altura_lado) or nil)
		local reg = sim or nao
		if not reg then cancelar("nenhuma regiao mordivel"); return end
		log("FINALIZACAO: regiao %s (%s)", reg.nome, sim and "cabe" or "NAO cabe")
		local yL = not est.naAgua and (modelo:GetPivot().Y - C_.pivo + CFG.Agarrao.altura_lado) or nil
		local offL = E.CENTRO_LOCAL                                -- onde fica o centro do vao na pose que vai usar (normal / de lado)
		if yL and M.altPata(modelo:GetPivot(), reg.p) <= CFG.Agarrao.altura_lado then offL = (modelo:GetPivot():PointToObjectSpace(reg.p).X > 0) and E.CENTRO_LADO_E or E.CENTRO_LADO_D end
		local phi = math.atan2(offL.X, -offL.Z)
		local andando
		local function marcha(nome) if andando ~= nome then andando = nome; T.tocar(nome, 0.2, nil, 0.2) end end
		local tAp = 0
		while true do
			local dt = RS.Heartbeat:Wait(); tAp += dt; if not valida() then return end
			local cf = modelo:GetPivot(); local Mp = cf * offL
			local dir = (reg.p - cf.Position) * Vector3.new(1, 0, 1)
			local look = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z).Unit
			local alvoDir = dir.Magnitude > 0.1 and CFrame.Angles(0, phi, 0):VectorToWorldSpace(dir.Unit) or look
			local ang = math.atan2(look:Cross(alvoDir).Y, look:Dot(alvoDir))
			local falta = (reg.p - Mp) * Vector3.new(1, 0, 1)
			if falta.Magnitude <= F.encostar + 0.6 and math.abs(ang) < math.rad(8) then break end   -- o resto o pegar corrige
			if tAp > F.abordarMax then cancelar("nao alcancou a tempo"); return end
			local nr = CFrame.Angles(0, math.clamp(ang, -F.giro * dt, F.giro * dt), 0) * cf.Rotation
			local desejado = reg.p - nr:VectorToWorldSpace(offL)
			local fp = (desejado - cf.Position) * Vector3.new(1, 0, 1)
			marcha((fp.Magnitude > 0.05 and fp:Dot(look) < 0) and "Crocodilo_ArrastarPresa" or "Crocodilo_Andar")   -- de re ou para a frente
			local np = cf.Position + (fp.Magnitude > 0.01 and fp.Unit * math.min(F.vel * dt, fp.Magnitude) or Vector3.zero)
			BASE = CFrame.new(np) * nr
			do local s3, f3 = medirAgua(BASE.Position); if not (s3 and s3 - f3 >= C_.olhos) then BASE = M.noChao(BASE, dt) end end   -- 10/12: em ladeira as patas seguem o chao (antes so andava na horizontal)
			modelo:PivotTo(BASE)
		end
		-- preso na boca nao consegue levantar: a queda dura ate o desfecho (se a finalizacao for interrompida, levanta depois)
		a:SetAttribute("CaidoAte", agora() + F.aperto + 1.4)
		task.delay(F.aperto + 1.4, function() if a.Parent and a:GetAttribute("Caido") and not a:GetAttribute("Incapacitado") and (a:GetAttribute("CaidoAte") or 0) <= agora() + 0.05 then levantar(a) end end)
		local r = pegar(g, a, est.naAgua, CFG.Agarrao.corrigir_final, F.ossosAlvo); M.ultimaPegada = r
		if est.gen ~= g then return end
		log("PEGADA %s (finalizacao): regiao %s, pose %s; %s%s", string.upper(r.modo), tostring(r.nome), tostring(r.pose), r.motivo or "",
			r.lateral and string.format(" | desvio lateral %.2f, vao %.2f, corrigiu %.2f, subiu %.2f", r.lateral, r.altura, r.andou or 0, r.subiu or 0) or "")
		if r.modo == "erro" then cancelar(r.motivo or "erro"); return end
		if not valida() then return end
		if r.modo == "mordida" then                                -- nao cabe: so a mordida de contato, sem esmagar
			if est.naAgua then local enc, dd = mordidaEncosta(a); if not enc then cancelar(string.format("dentes a %.2f do corpo", dd)); return end end   -- 10/12
			h:TakeDamage(CFG.Agarrao.dano_contato)
			log("FINALIZACAO: %s nao cabe na boca -> SO MORDIDA (dano %d, sem prender nem esmagar)", r.nome, CFG.Agarrao.dano_contato)
			limpa(); local fs = T.tocar("Crocodilo_SoltarPresa", 0.15, nil, 0.15); restoAoFim(g, fs); fs.Stopped:Wait()
			if est.gen == g then M.cancelar("finalizacao_so_mordida") end
			return
		end
		est.alvo = a; fixarPegada(g, a, r)
		log("FINALIZACAO: prendeu %s pela %s (espessura %.2f, abertura %.1f graus); crava", a.Name, r.nome, r.tU, r.alfa)
		local t1 = 0; while t1 < 0.15 do t1 += RS.Heartbeat:Wait(); if not valida() then return end end
		-- MORDIDA ESMAGADORA no par da pose (mesma abertura de contato): o corpo fica firme; so a boca/cabeca trabalham
		local fm = tocarPar(r.baseEsm, r.w, 0.12); est.pegada.base = r.baseEsm
		for _, mk in ipairs({"crava1", "crava2"}) do
			table.insert(est.cons, fm:GetMarkerReachedSignal(mk):Connect(function()
				if est.gen ~= g or not est.pegada then return end
				local pg = est.pegada; local b2 = E.boca(modelo); local pw = a:GetPivot() * pg.pontoLocal
				local s = E.secao(a, pw, b2.F, b2.U); local aMed = alfaAtual()
				if s then                                            -- dano so com o corpo de verdade entre as arcadas
					h:TakeDamage(F.danoCrava)
					log("FINALIZACAO: %s - dentes cravam (dano %d; espessura %.2f x vao %.2f a %.1f graus)", mk, F.danoCrava, s.tU, E.folga(aMed, pg.d), aMed)
				else log("FINALIZACAO: %s sem corpo entre as arcadas (sem dano)", mk) end
			end))
		end
		local t2 = 0
		while t2 < F.aperto and fm.IsPlaying do t2 += RS.Heartbeat:Wait(); if not valida() then return end end
		local pg = est.pegada
		if pg then log("FIM DA PEGADA: penetracao max %.2f, deriva max %.3f (espessura %.2f, abertura %.1f)", pg.penMax, pg.derMax, pg.tU, pg.alfa) end
		-- desfecho (para de segurar antes: o corpo fica onde caiu)
		est.alvo = nil; est.ponto = nil; est.pegada = nil
		if deJogador(a) then
			a:SetAttribute("RetiradaDeCombate", true); a:SetAttribute("Incapacitado", true)
			log("FINALIZACAO: %s (criatura de jogador) RETIRADA da luta -> refugio (simulado; Vida %.0f mantida, sem morte)", a.Name, h.Health)
		else
			h.Health = 0; a:SetAttribute("Estado", "Morto"); a:SetAttribute("Incapacitado", true)
			tocarNaPresa(a, "Crocodilo_Morte", false, true)
			log("FINALIZACAO: %s (selvagem) morreu (prototipo: sem loot/respawn)", a.Name)
		end
		limpa()
		local fs = T.tocar("Crocodilo_SoltarPresa", 0.15, nil, 0.15); restoAoFim(g, fs)
		fs.Stopped:Wait()
		if est.gen == g then M.cancelar("fim_finalizacao") end
	end)
	return "iniciado"
end

-- ================================================================ MONTARIA (20/11, 1a entrega) [PROPOSTA de numeros]
-- Usuario 20/11: botao "Montar [E]" perto da sela (sobe pelo lado em que esta, clipe daquele lado; a mesma tecla desce);
-- controle pela DIRECAO DA CAMERA (WASD/analogico; Shift corre) com o crocodilo virando com peso; na agua NADA NA
-- SUPERFICIE (Submersao montada bloqueada ate decidir o mergulho com cavaleiro); poderes montado ficam para depois.
-- AUTORIDADE DO SERVIDOR: o cliente so manda a intencao (direcao no plano + correr, ~15 Hz); o servidor valida (cavaleiro
-- certo, fase, vetor finito, pacote velho), integra velocidade/giro, acha chao/agua e move o modelo por PivotTo.
-- Cavaleiro: Seat invisivel soldado ao corpo (Assento_Sela, criado na instalacao); subir/descer = clipe do crocodilo +
-- trajetoria do jogador conduzida pelo servidor (HRP ancorada so durante a subida/descida). Um cavaleiro por vez.
local Players_ = game:GetService("Players")
local RepS_ = game:GetService("ReplicatedStorage")
local MC = CFG.Montaria
local mont = {fase = "livre"}                               -- livre | subindo | montado | descendo
local function remotoMont(nome, classe)
	local pai = MODS ~= PASTA and RAIZ or RepS_                 -- 20/12 um crocodilo por jogador: cada um tem os proprios pedidos, na pasta dele
	local p = pai:FindFirstChild("Crocodilo_Montaria") or Instance.new("Folder"); p.Name = "Crocodilo_Montaria"; p.Parent = pai
	local r = p:FindFirstChild(nome) or Instance.new(classe); r.Name = nome; r.Parent = p; return r
end
local function faseMont(f)
	mont.fase = f; est.montadoFase = (f ~= "livre") and f or nil
	T.parcial = (f == "montado") and not mont.corpo
	if f ~= "montado" then T.pararLoco(0.2); mont.corpo = false; mont.tr = nil; mont.alvoN = nil; mont.wGiro = 0 end
	modelo:SetAttribute("FaseMontaria", f); modelo:SetAttribute("Montado", f == "montado" or f == "subindo" or f == "descendo")
end
local function chaoMont(pos, yMax)
	local p = RaycastParams.new(); p.FilterType = Enum.RaycastFilterType.Exclude; p.RespectCanCollide = true; p.IgnoreWater = true
	local ign = outrosCrocs({modelo, RAIZ:FindFirstChild("Arena"), RAIZ:FindFirstChild("Crocodilo_Sela")})   -- 14/12: + outros crocodilos
	for _, pl in ipairs(Players_:GetPlayers()) do if pl.Character then table.insert(ign, pl.Character) end end
	p.FilterDescendantsInstances = ign
	local r = workspace:Raycast(Vector3.new(pos.X, pos.Y + 12, pos.Z), Vector3.new(0, -80, 0), p)
	local yBruto = r and r.Position.Y                                    -- 22/12: o teste de parede da montaria continua com o 1o toque
	-- 22/12 lote "Acertos do Crocodilo": topo de objeto (nao terreno) mais alto que o crocodilo sobe num passo nao e chao para a
	-- pata (o raio da pata batia no topo de um tronco ao lado e o corpo tombava ~11 graus para dentro dele). RETORNO: yMax = nil.
	local n = 0
	while yMax and r and r.Instance ~= workspace.Terrain and r.Position.Y > yMax and n < 3 do
		n += 1; table.insert(ign, r.Instance); p.FilterDescendantsInstances = ign
		r = workspace:Raycast(Vector3.new(pos.X, pos.Y + 12, pos.Z), Vector3.new(0, -80, 0), p)
	end
	return r and r.Position.Y, yBruto
end
-- 27/11 APOIO NO TERRENO (usuario: "ao descer montanhas o crocodilo flutua"): antes, um raio so no centro e o corpo
-- sempre na horizontal -> na descida as patas da frente ficavam no ar e as de tras dentro do chao. Agora o chao e
-- amostrado sob as 4 patas (posicoes medidas no rig, no referencial do pivo) e o corpo assume a altura e a inclinacao
-- (arfagem/rolagem) do plano das patas. Sem apoio sob as patas = queda com gravidade (nao "puxa" para o chao).
local PATAS = {{3.67, -9.6}, {-4.04, -9.6}, {3.34, -0.9}, {-3.34, -0.9}}   -- MaoD, MaoE, PeD, PeE (x, z no pivo) -- 07/12 P1: medido no Repouso P1 (antes {3.5,-7.7},{-3.7,-7.7},{3.4,-0.8},{-3.0,-0.8})
local PIVO_BITOLA = 7.2
if CFG.Idade then PATAS = CFG.Idade.patas; PIVO_BITOLA = CFG.Idade.bitola end   -- 20/12 Idades
local Z_FRENTE, Z_TRAS = PATAS[1][2], PATAS[3][2]   -- 07/12 P1 (antes -7,7 / -0,8)
local function apoioTerreno(pos, yaw)
	local ry = CFrame.Angles(0, yaw, 0); local h, hb = {}, {}
	for i, p in ipairs(PATAS) do
		local w = pos + ry:VectorToWorldSpace(Vector3.new(p[1], 0, p[2]))
		h[i], hb[i] = chaoMont(Vector3.new(w.X, pos.Y + 8, w.Z), pos.Y + 3)   -- 22/12: + yMax (pivo + 3); hb = 1o toque (parede)
		if not h[i] then return nil end
	end
	local bruto = {hb[1], hb[2], hb[3], hb[4]}                              -- (o teste de parede usa o chao real de cada pata)
	-- precipicio: chao muito abaixo sob um par de patas = sem apoio ali; o corpo fica pelo par apoiado (nao "espia" 35 graus)
	if (h[1] + h[2]) / 2 < (h[3] + h[4]) / 2 - MC.precipicio then h[1], h[2] = h[3], h[4]
	elseif (h[3] + h[4]) / 2 < (h[1] + h[2]) / 2 - MC.precipicio then h[3], h[4] = h[1], h[2] end
	local hF, hB = (h[1] + h[2]) / 2, (h[3] + h[4]) / 2
	local hR, hL = (h[1] + h[3]) / 2, (h[2] + h[4]) / 2
	local pitch = math.atan((hF - hB) / (Z_TRAS - Z_FRENTE))
	local roll = math.atan((hR - hL) / PIVO_BITOLA)   -- 07/12 P1: bitola media 7,2 (antes 6,8)
	local h0 = hB + (hF - hB) * (0 - Z_TRAS) / (Z_FRENTE - Z_TRAS)       -- chao do plano das patas sob o pivo
	return h0 + C_.pivo, math.clamp(pitch, -math.rad(MC.incl_max), math.rad(MC.incl_max)), math.clamp(roll, -math.rad(MC.rolag_max), math.rad(MC.rolag_max)), h, bruto
end
M.apoioTerreno = apoioTerreno
-- altura do pivo para a inclinacao APLICADA (suavizada): nenhuma pata (frente/tras) abaixo do chao. Sola no rig = -pivo.
local function alturaPivo(h, pitch)
	local cp, sp = math.cos(pitch), math.sin(pitch)
	local hF, hB = (h[1] + h[2]) / 2, (h[3] + h[4]) / 2
	return math.max(hF + C_.pivo * cp + Z_FRENTE * sp, hB + C_.pivo * cp + Z_TRAS * sp)
end
-- 10/12 lote "Acabamento na pratica": o mesmo lugar e rumo, com altura e inclinacao do chao sob as patas (suave; igual ao de andar).
function M.noChao(cf, dt)
	local px, yw, pz = cf:ToOrientation()
	local _, pt, rl, h = apoioTerreno(cf.Position, yw); if not h then return cf end
	local k = math.min(1, dt * MC.incl_suave); px += (pt - px) * k; pz += (rl - pz) * k
	local y = cf.Y + math.clamp(alturaPivo(h, px) - cf.Y, -MC.desce_s * dt, MC.subida_s * dt)
	return CFrame.new(cf.X, y, cf.Z) * CFrame.fromOrientation(px, yw, pz)
end
M.alturaPivo = alturaPivo                                   -- 02/12: usado pelo posicionar (apoio sem cavaleiro)
local function hrpDe(plr) local c = plr and plr.Character; return c and c:FindFirstChild("HumanoidRootPart"), c and c:FindFirstChildOfClass("Humanoid") end
-- conduz a HRP (ancorada) por uma curva ate o destino, acompanhando o crocodilo (destino em coordenadas do crocodilo)
-- r2 20/11 (usuario: "quero a montaria igual haviamos montado no blender"): o cavaleiro segue o movimento do cavaleiro de
-- TESTE aprovado no Lote 5 (CavaleiroCrocodilo, exportado do Blender): subir/descer = o centro do LowerTorso percorre o
-- caminho do Blender (espaco do pivo do crocodilo), sincronizado com o clipe do crocodilo; o cliente dobra as juntas R15
-- (pe no cotovelo, perna pela garupa, montado de pernas abertas, desce pelo flanco) e, montado, o quadril segue a Coluna2.
local CAV = require(RepS_:WaitForChild("CavaleiroCrocodilo"))
-- 20/12 Idades: o caminho do cavaleiro foi feito para o Adulto; no Anciao (CavEscala no modelo) acompanha o corpo mais largo e mais alto.
-- Pes no chao = nivel do chao deste corpo; na sela = altura do dorso dele. Mesma conta no MontariaCrocodilo_Cliente (cavP).
local function cavP(v)
	local e = modelo:GetAttribute("CavEscala"); if typeof(e) ~= "Vector3" then return v end
	local u = math.clamp((v.Y + 0.69) / 4.36, 0, 1); local chao = -2.89 * (e.Z - 1)
	return Vector3.new(v.X * e.X, v.Y + chao + (e.Y - chao) * u, v.Z * e.Z)
end
local function cavQuadro(acao, t)                          -- CFrame local (pivo) do LowerTorso no tempo t (interpolado)
	local a = CAV.acoes[acao]; local n = a.n
	local x = math.clamp(t * CAV.fps, 0, n - 1); local i = math.floor(x); local u = x - i; local j = math.min(i + 1, n - 1)
	local function p(k) return Vector3.new(a.lt[3 * k + 1], a.lt[3 * k + 2], a.lt[3 * k + 3]) end
	local r = a.r.LowerTorso
	local function q(k) return CFrame.new(0, 0, 0, r[4 * k + 1], r[4 * k + 2], r[4 * k + 3], r[4 * k + 4]) end
	-- 07/12 P1: a sela P1 andou para a frente; CavDesvio (atributo do modelo, espaco do pivo) leva o caminho do Blender junto
	local d = modelo:GetAttribute("CavDesvio"); d = typeof(d) == "Vector3" and d or Vector3.zero
	return CFrame.new(cavP(d + p(i):Lerp(p(j), u))) * q(i):Lerp(q(j), u)
end
local function hrpParaLT(plr, ltWorld)                      -- HRP tal que o LowerTorso (Root sem Transform) caia em ltWorld
	local c = plr.Character; local root = c and c:FindFirstChild("LowerTorso") and c.LowerTorso:FindFirstChild("Root")
	if root and root:IsA("Motor6D") then return ltWorld * root.C1 * root.C0:Inverse() end
	if root and root.ClassName == "AnimationConstraint" and root.Attachment0 and root.Attachment1 then   -- avatar novo (juntas fisicas)
		return ltWorld * root.Attachment1.CFrame * root.Attachment0.CFrame:Inverse()
	end
	return ltWorld * CFrame.new(0, 0.8, 0)                     -- (sem R15: aproximado)
end
-- 08/12 lote "Montar e descer com realismo": AJUSTE AO CHAO REAL. A coreografia do Blender supoe chao plano no y do pivo
-- (eixos do crocodilo). Com o crocodilo inclinado (duna: 20 graus, terreno 0,45 acima) o cavaleiro em pe ficava inclinado
-- junto, com os pes na areia, e era endireitado de uma vez ao soltar. Nas fases com os pes no chao a HRP vai ao terreno
-- real (peso wT) e gira em torno do ponto dos pes para a vertical do mundo (peso wR); sobre o crocodilo, pesos 0. O
-- cliente (MontariaCrocodilo_Cliente: giroChao) aplica o MESMO giro ao corpo. RETORNO: apagar este bloco e as linhas
-- marcadas "ajusteChaoSrv" (copia em ServerStorage.Crocodilo_ANTES_Realismo_0812.PoderesTeste).
local CHAO_Y = -2.89
-- 08/12 refacao r2: chao FIRME para o ajuste (o raio do chaoMont acertava a Presa_Viva/bonecos, que nascem em lugar
-- aleatorio: o cavaleiro subia 2,9 no meio da subida pela esquerda). Ignora modelos com Humanoid e pecas sem colisao.
local function chaoFirme(pos)
	local p = RaycastParams.new(); p.FilterType = Enum.RaycastFilterType.Exclude; p.RespectCanCollide = true; p.IgnoreWater = true
	local ign = outrosCrocs({modelo, RAIZ:FindFirstChild("Arena"), RAIZ:FindFirstChild("Crocodilo_Sela")})   -- 14/12: + outros crocodilos
	for _, pl in ipairs(Players_:GetPlayers()) do if pl.Character then table.insert(ign, pl.Character) end end
	for _ = 1, 8 do
		p.FilterDescendantsInstances = ign
		local r = workspace:Raycast(Vector3.new(pos.X, pos.Y + 12, pos.Z), Vector3.new(0, -80, 0), p)
		if not r then return nil end
		local m = r.Instance:FindFirstAncestorOfClass("Model")
		if m and m:FindFirstChildOfClass("Humanoid") then table.insert(ign, m)
		elseif r.Instance ~= workspace.Terrain and not r.Instance.CanCollide then table.insert(ign, r.Instance)
		else return r.Position.Y end
	end
	return nil
end
local function suaveC(a, b, t) local u = math.clamp((t - a) / (b - a), 0, 1); return u * u * (3 - 2 * u) end
local function ajusteChaoSrv(acao, t)
	local montar = (acao == "Montar" or acao == "MontarDireita"); local desce = (acao == "Desmontar" or acao == "DesmontarDireita")
	if not (montar or desce) then return nil end
	local wR, wT
	if montar then wR = 1 - suaveC(0.05, 0.38, t); wT = 1 - suaveC(1.10, 1.70, t)   -- r2: junto com a subida do quadril (sem afundar)
	else wT = suaveC(2.30, 2.62, t); wR = suaveC(2.85, 3.45, t) end
	if wR <= 0 and wT <= 0 then return nil end
	local a = CAV.acoes[acao]; local k = montar and 0 or (a.n - 1)
	local d = modelo:GetAttribute("CavDesvio"); d = typeof(d) == "Vector3" and d or Vector3.zero
	local piv = modelo:GetPivot(); local Pw = piv * cavP(d + Vector3.new(a.lt[3 * k + 1], CHAO_Y, a.lt[3 * k + 3]))
	local y = chaoFirme(Pw); local Tw = (y and math.abs(y - Pw.Y) < 6) and Vector3.new(Pw.X, y, Pw.Z) or Pw
	local Qc = CFrame.fromRotationBetweenVectors(piv.UpVector, Vector3.yAxis)
	return CFrame.new(Pw:Lerp(Tw, wT)) * CFrame.identity:Lerp(Qc, wR) * CFrame.new(-Pw)
end
local function marcarAcao(acao) modelo:SetAttribute("CavAcao", acao); modelo:SetAttribute("CavT0", workspace:GetServerTimeNow()) end
-- conduz a HRP (ancorada) pelo caminho do Blender; nos primeiros `junta` s mistura a partir de onde o jogador estava
local function seguirCaminho(plr, hrp, acao, tok, junta)
	local dur = CAV.acoes[acao].dur; local t = 0; local de = hrp.CFrame
	while t < dur do
		t += RS.Heartbeat:Wait(); if mont.tok ~= tok or not hrp.Parent then return false end
		local alvo = hrpParaLT(plr, modelo:GetPivot() * cavQuadro(acao, t))
		local G = ajusteChaoSrv(acao, t); if G then alvo = G * alvo end   -- 08/12 ajusteChaoSrv
		if junta and t < junta then local u = t / junta; u = u * u * (3 - 2 * u); alvo = de:Lerp(alvo, u) end
		hrp.CFrame = alvo
	end
	return true
end
local function sentarComoBlender(plr, hum, seat)            -- ajusta a solda do assento para a pose sentada do Blender
	local w = seat:FindFirstChild("SeatWeld"); local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
	if not (w and hrp) then return end
	local desejado = hrpParaLT(plr, modelo:GetPivot() * cavQuadro("Sentado", 0))
	w.C1 = CFrame.identity; w.C0 = seat.CFrame:ToObjectSpace(desejado)
end

local function liberarMont(seat)
	mont.plr = nil; mont.dir = nil; faseMont("livre"); modelo:SetAttribute("CavaleiroUserId", nil); modelo:SetAttribute("CavAcao", nil)
	if seat and seat:FindFirstChildOfClass("ProximityPrompt") then seat:FindFirstChildOfClass("ProximityPrompt").Enabled = true end
end
-- 09/12 decisao do usuario: descer DENTRO da agua termina na pose de agua (Espreita), na altura de espreita; em terra, Repouso.
-- RETORNO: T.tocar("Crocodilo_Repouso", fade, nil, fade) nos 2 usos.
local function repousoLivre(fade)
	local sup, fundo = medirAgua(modelo:GetPivot().Position)
	local agua = sup ~= nil and (sup - fundo) >= C_.olhos
	est.naAgua = agua
	T.tocar(agua and "Crocodilo_Espreita" or "Crocodilo_Repouso", fade, nil, fade)
	if agua then                                             -- montado nadava `nado_extra` acima da espreita: assenta (so essa diferenca; na beira rasa fica)
		local cf = modelo:GetPivot(); local y = yEspreita(sup)
		if math.abs(cf.Y - y) <= MC.nado_extra + 0.1 then BASE = naAltura(cf, y); moverPivo(BASE, 0.6) end
	end
end
local function desmontar(motivo, imediato)
	if mont.fase ~= "montado" and mont.fase ~= "subindo" then return end
	mont.tok = (mont.tok or 0) + 1; local tok = mont.tok
	local plr, lado = mont.plr, mont.lado or "E"
	local hrp, hum = hrpDe(plr)
	local seat = modelo:FindFirstChild("Assento_Sela")
	if est.carregando and M.IA and M.IA.soltarCarregado then pcall(M.IA.soltarCarregado, "desmontou") end   -- 11/12 lote "Depois do agarrao"
	local w = seat and seat:FindFirstChild("SeatWeld"); if w then w:Destroy() end
	if hum then hum.Sit = false end
	if (mont.prof or 0) > 0 then log("DESMONTAR no fundo (%.1f abaixo do nado): o cavaleiro sai nadando", mont.prof) end
	M.fundoZerar(plr)                                          -- 22/12 lote "Mergulho fundo": capacete sai, ar e profundidade zeram
	log("DESMONTAR (%s): %s pelo lado %s", motivo, plr and plr.Name or "?", lado)
	-- 09/12 lote "visivel para todos": sair da sela com o crocodilo DEITADO encerra a Submersao em terra (o corpo ja se levanta para
	-- a descida; antes o poder seguia e tocava Levantar ~3 s depois, com o corpo em pe). RETORNO: apagar a linha abaixo.
	if est.poder == "Submersao" and not mont.naAgua then M.cancelar("desmontar") end
	if imediato or not (hrp and hum and hum.Health > 0) then
		if hrp then hrp.Anchored = false end
		-- 02/12: cavaleiro morto na SUBIDA: o Montar era cortado na hora e o Repouso subia de 0 (B: peso 0,25). Troca cruzada
		-- em 0,2 s. RETORNO: tirar o 4o argumento.
		liberarMont(seat)
		-- 02/12 lote Mordida/agarrao: cavaleiro saiu A FORCA com o AGARRAO SEGURANDO a presa (o servidor segue segurando ate o
		-- fim normal): o Repouso de corpo inteiro parava o par da cabeca e a boca fechava dentro da presa (penetracao 2,09).
		-- Agora o par "so cabeca" troca (cruzado) para o MESMO par de corpo inteiro (T.parcial ja e falso) e a locomocao sai;
		-- sem o mesmo clipe em duas camadas (deixar o Repouso da locomocao por baixo apagava as faixas no observador no fim).
		-- Outras fases e poderes: como antes. RETORNO: so a linha do else.
		if est.poder == "Agarrao" and est.fase == "segurando" and est.par then
			tocarPar(est.par[3], (est.pegada and est.pegada.w) or 0.5, 0.2); T.pararLoco(0.25)
		else repousoLivre(0.2) end
		return
	end
	-- 02/12: descer DURANTE a Cauda: o Desmontar parava a Cauda, cujo fim (M.cancelar) parava o Desmontar e tocava o Repouso
	-- (medido no servidor: fase descendo com Repouso Action). Encerra a Cauda antes. So a Cauda (outros poderes: sem mudanca).
	-- RETORNO: apagar a linha abaixo.
	if est.poder == "CaudaDeMare" then M.cancelar("desmontar") end
	faseMont("descendo"); mont.v = 0
	local acao = (lado == "E") and "Desmontar" or "DesmontarDireita"
	T.tocar("Crocodilo_" .. acao, 0.15, nil, 0.15); marcarAcao(acao)   -- 09/12 troca cruzada (RETORNO: tirar o 4o argumento)
	hrp.Anchored = true
	task.spawn(function()
		seguirCaminho(plr, hrp, acao, tok, 0.15)
		if mont.tok ~= tok then return end
		if hrp.Parent then
			-- 08/12 lote "Montar e descer com realismo": solta no MESMO ponto do chao que o cliente usa (ajusteChao em
			-- MontariaCrocodilo_Cliente): sob o fim do caminho do Blender, em pe na vertical do mundo. Antes: x,z da HRP inclinada
			-- com o crocodilo (na duna de 20 graus = ~1 stud fora) e giro tirado da HRP inclinada. RETORNO: as 3 linhas antigas
			-- (ServerStorage.Crocodilo_ANTES_Realismo_0812.PoderesTeste).
			local p = hrp.CFrame
			local a_ = CAV.acoes[acao]; local k_ = a_.n - 1
			local d_ = modelo:GetAttribute("CavDesvio"); d_ = typeof(d_) == "Vector3" and d_ or Vector3.zero
			local pv_ = modelo:GetPivot(); local Pw = pv_ * cavP(d_ + Vector3.new(a_.lt[3 * k_ + 1], -2.89, a_.lt[3 * k_ + 3]))
			local y = chaoFirme(Pw); if y and math.abs(y - Pw.Y) >= 6 then y = nil end
			local Qc = CFrame.fromRotationBetweenVectors(pv_.UpVector, Vector3.yAxis)
			local look = (Qc * (p - p.Position)).LookVector; local ry = math.atan2(-look.X, -look.Z)
			hrp.CFrame = CFrame.new(Pw.X, (y or Pw.Y) + 3.0, Pw.Z) * CFrame.Angles(0, ry, 0)   -- em pe no chao real
			hrp.Anchored = false
		end
		-- 02/12 FIM DA DESCIDA: T.tocar parava o Desmontar NA HORA e o Repouso subia de 0 em 0,25 s sem nada por baixo (medido em
		-- B: peso 0,20 -> 1,00 em ~0,2 s = pose de bind). Agora troca cruzada: o Desmontar sai em 0,25 s enquanto o Repouso entra.
		-- RETORNO: tirar o 4o argumento (0.25).
		liberarMont(seat); repousoLivre(0.25)
		log("DESMONTADO: %s no chao do lado %s (caminho do Blender)", plr.Name, lado)
	end)
end

local function montar(plr)
	if CFG.Idade and not CFG.Idade.montar then log("MONTAR recusado (%s): ainda novo (%s)", plr.Name, CFG.Idade.chave); return end   -- 20/12 (oficial: so desde o Adulto)
	if mont.fase ~= "livre" then log("MONTAR recusado (%s): ja ha cavaleiro/fase %s", plr.Name, mont.fase); return end
	if est.caido then log("MONTAR recusado (%s): crocodilo sem vida", plr.Name); return end   -- 11/12 lote Morte
	if est.poder and M.IA and M.IA.ia.meuPoder and not modelo:GetAttribute("Submerso") then   -- 10/12 IA: ataque comecado por ele mesmo cede ao cavaleiro (mesma distancia)
		local h0, s0 = hrpDe(plr), modelo:FindFirstChild("Assento_Sela")
		if h0 and s0 and (h0.Position - s0.Position).Magnitude <= MC.raio + 2 then M.IA.ceder() end
	end
	if est.poder then log("MONTAR recusado (%s): crocodilo usando %s", plr.Name, est.poder); return end
	if modelo:GetAttribute("Submerso") then log("MONTAR recusado (%s): crocodilo submerso", plr.Name); return end
	local hrp, hum = hrpDe(plr); local seat = modelo:FindFirstChild("Assento_Sela")
	if not (hrp and hum and hum.Health > 0 and seat) then return end
	local d = (hrp.Position - seat.Position).Magnitude
	if d > MC.raio + 2 then log("MONTAR recusado (%s): longe (%.1f)", plr.Name, d); return end
	if hum.Sit or hum.SeatPart then log("MONTAR recusado (%s): ja sentado em outra coisa", plr.Name); return end
	local xl = modelo:GetPivot():PointToObjectSpace(hrp.Position).X
	local lado = (xl < 0) and "E" or "D"                                        -- E = -X local (convencao giro180y medida)
	mont.plr = plr; mont.lado = lado; mont.v = 0; mont.dir = nil; mont.correr = false; mont.tIn = 0
	-- 02/12: a inclinacao da montaria parte da pose ATUAL do corpo (antes guardava a da montaria anterior e o corpo
	-- "pulava" ao montar). RETORNO: apagar a linha abaixo.
	do local px, _, rz = modelo:GetPivot():ToOrientation(); mont.pitch, mont.roll = px, rz end
	do local sp, fp = medirAgua(modelo:GetPivot().Position); mont.naAgua = sp ~= nil and (sp - fp) >= C_.olhos end   -- estado inicial (nao toca SaidaAgua ao montar)
	mont.tok = (mont.tok or 0) + 1; local tok = mont.tok
	seat:FindFirstChildOfClass("ProximityPrompt").Enabled = false
	faseMont("subindo"); modelo:SetAttribute("CavaleiroUserId", plr.UserId)
	local acao = (lado == "E") and "Montar" or "MontarDireita"
	log("MONTAR: %s pelo lado %s (x local %.1f, a %.1f da sela) - caminho do Blender %s", plr.Name, lado, xl, d, acao)
	-- 02/12 ENTRADA DO MONTAR: o repouso sem cavaleiro (Action) parava na hora e o Montar subia de 0 (B: peso 0,44). Troca
	-- cruzada: o repouso sai em 0,15 s enquanto o Montar entra. RETORNO: tirar o 4o argumento.
	-- 08/12 refacao r2 (APROXIMACAO ANDANDO, decisao do usuario): antes o servidor ancorava a HRP e a arrastava de pe ate o
	-- comeco do caminho do Blender em 0,35 s (deslize). Agora o cliente do cavaleiro ANDA ate o ponto de partida (Animate
	-- de andar), vira no lugar e avisa "pronto_montar"; so entao o Montar (4,0 s) comeca. Sem aviso em 2,4 s: comeca de
	-- onde estiver (a juncao de 0,35 s cobre o resto). RETORNO: as 3 linhas antigas (T.tocar/marcarAcao/Anchored antes do
	-- task.spawn) e apagar o bloco "aproximacao" (copia em studio/versao_antes_Refacao_r2_0812).
	-- 08/12 refacao r2: cavaleiro MORTO no meio da subida so era solto no FIM do caminho (medido: morte em t=1,5 s, DESMONTAR
	-- em t=4,0 s; HRP ancorada e fase "subindo" por 2,5 s). Agora solta na hora (mesmo desmontar imediato de antes).
	-- RETORNO: apagar as 2 linhas abaixo.
	local cMorte = hum.Died:Connect(function() if mont.tok == tok and mont.fase == "subindo" then desmontar("morreu_subindo", true) end end)
	task.delay(12, function() cMorte:Disconnect() end)
	task.spawn(function()
		do                                                                      -- aproximacao
			local alvo0 = hrpParaLT(plr, modelo:GetPivot() * cavQuadro(acao, 0))
			local G0 = ajusteChaoSrv(acao, 0); if G0 then alvo0 = G0 * alvo0 end
			mont.prontoTok = nil
			remotoMont("Comando", "RemoteEvent"):FireClient(plr, "aproximar", alvo0.Position, alvo0.LookVector)
			local t0 = os.clock()
			while os.clock() - t0 < 2.4 and mont.prontoTok ~= tok do
				task.wait(); if mont.tok ~= tok or not modelo.Parent then return end
				if not (hrp.Parent and hum.Parent and hum.Health > 0) then break end
			end
			if mont.tok ~= tok then return end
			if not (hrp.Parent and hum.Parent and hum.Health > 0) then desmontar("morreu_subindo", true); return end
			local chegou = mont.prontoTok == tok                           -- 09/12: avisou dentro dos 2,4 s
			-- a posicao do personagem chega ao servidor ~0,1 s atrasada (andando a 16 = 1,2-1,6 studs): espera (ate 0,4 s) a
			-- posicao vista aqui alcancar a posicao final que o cliente mandou, SEM teleportar (teleportar = salto no observador)
			local cf = mont.prontoTok == tok and mont.prontoCF
			if cf and cf == cf and (cf.Position - hrp.Position).Magnitude < 4 then
				local te = os.clock()
				while os.clock() - te < 0.4 and (cf.Position - hrp.Position).Magnitude > 0.1 do task.wait(); if mont.tok ~= tok then return end end
			end
			-- pes plantados 0,2 s: os OUTROS clientes veem o cavaleiro ~0,1 s atrasado; comecar na hora cortava os ultimos passos
			-- no observador (B: salto de 0,43-0,57 no 1o quadro da subida)
			task.wait(0.2); if mont.tok ~= tok then return end
			log("APROXIMACAO: %.2f s andando, resto %.2f do ponto de partida (%s)", os.clock() - t0,
				((hrp.Position - alvo0.Position) * Vector3.new(1, 0, 1)).Magnitude, mont.prontoTok == tok and "pronto" or "tempo esgotado")
			-- 09/12 decisao do usuario (lote "Crocodilo visivel para todos"): nao chegou ao ponto de partida em 2,4 s = a subida e
			-- cancelada (antes comecava de onde estivesse = deslize). RETORNO: apagar este bloco.
			if not chegou then
				mont.tok += 1; mont.descerPedido = nil
				remotoMont("Comando", "RemoteEvent"):FireClient(plr, "cancelar_aproximacao")
				liberarMont(seat); log("MONTAR cancelado: %s nao chegou ao ponto de subida", plr.Name); return
			end
		end
		T.tocar("Crocodilo_" .. acao, 0.15, nil, 0.15); marcarAcao(acao)
		hrp.Anchored = true
		local ok = seguirCaminho(plr, hrp, acao, tok, MC.junta_inicio)
		if mont.tok ~= tok or not ok then return end
		hrp.Anchored = false
		if not (hum.Parent and hum.Health > 0) then desmontar("morreu_subindo", true); return end
		seat:Sit(hum); mont.sentouEm = os.clock()
		task.wait(); sentarComoBlender(plr, hum, seat)
		-- 29/11: montado PARADO logo apos montar ficava sem faixa (T.tocar ignora repouso no modo parcial e mont.anim ja dizia
		-- "Repouso", entao a camada de locomocao nao o iniciava). Agora: para o clipe de Montar e deixa mont.anim vazio; o
		-- proximo passoMont escolhe o estado REAL (terra parado = Repouso pela camada Movement; agua = NadoParado).
		-- 02/12 FIM DO MONTAR: T.parar() cortava o Montar na hora e a locomocao montada entrava de 0 em 0,35 s (servidor e B:
		-- peso 0,05-0,19). Agora o Montar sai em 0,35 s enquanto a locomocao entra. RETORNO: voltar para T.parar().
		faseMont("montado"); marcarAcao("Sentado"); T.parar(0.35); mont.anim = nil
		log("MONTADO: %s na sela (lado %s), pose sentada do Blender", plr.Name, lado)
		if mont.descerPedido == tok then mont.descerPedido = nil; task.wait(0.3); if mont.tok == tok and mont.fase == "montado" then desmontar("pedido_na_subida", false) end end   -- 08/12 (ver Comando)
	end)
end

-- integra a locomocao montada (so com cavaleiro sentado)
local function animMont(nome, vel, fade)                    -- 23/11: camada de locomocao (os poderes de cabeca tocam por cima)
	if mont.anim ~= nome then mont.anim = nome; mont.track = T.tocarLoco("Crocodilo_" .. nome, fade or 0.25, vel or 1)
	elseif mont.track and vel then mont.track:AdjustSpeed(vel) end
end
local function difAngM(a, b) local d = (b - a) % (2 * math.pi); if d > math.pi then d -= 2 * math.pi end; return d end
-- 10/12 lote "Movimento vivo": PASSAGENS curtas entre parado/andar/correr (clipes aprovados do Lote 2, nunca ligados). So
-- visual: nao mudam velocidade, aceleracao nem o comando; qualquer troca de comando corta a passagem na hora. O ritmo do clipe
-- segue a velocidade real do corpo (perfil v0 -> v1 entre t0 e t1 do gerador) para as patas nao escorregarem.
-- RETORNO: MC.passagens = false (ou apagar este bloco e as linhas "10/12").
local PASSAGENS = {
	RepousoParaAndar = {v0 = 0, v1 = 1.85, t0 = 0.1, t1 = 1.0, ini = 0.12, para = "Andar", fase = 1.02},
	Arrancada = {v0 = 0, v1 = 8.75, t0 = 0.15, t1 = 1.15, ini = 0.12, para = "Corrida", fase = 0.12},
	AndarParaCorrida = {v0 = 1.85, v1 = 8.75, t0 = 0, t1 = 0.8, para = "Corrida", fase = 0.05},
	CorridaParaAndar = {v0 = 8.75, v1 = 1.85, t0 = 0, t1 = 0.8, para = "Andar", fase = 0.32},
	AndarParaRepouso = {v0 = 1.85, v1 = 0, t0 = 0, t1 = 1.0, para = "Repouso"},
	Frenagem = {v0 = 8.75, v1 = 0, t0 = 0, t1 = 0.9, para = "Repouso"},
}
if CFG.Idade then for _, p in pairs(PASSAGENS) do p.v0 *= CFG.Idade.S; p.v1 *= CFG.Idade.S end end   -- 20/12 Idades: passada do tamanho do corpo
local function velPassagem(p, t)
	local x = math.clamp((t - p.t0) / (p.t1 - p.t0), 0, 1); return p.v0 + (p.v1 - p.v0) * x * x * (3 - 2 * x)
end
local function comecarPassagem(nome)
	local p = PASSAGENS[nome]; if MC.passagens == false then return end
	local ini = p.ini or 0
	if p.v1 == 0 then                                            -- parar: comeca no ponto do clipe que ainda anda o que o corpo vai andar
		local falta, t, soma = mont.v * mont.v / (2 * MC.frear), p.t1, 0
		while t > 0 and soma < falta do t -= 0.02; soma += velPassagem(p, t) * 0.02 end
		ini = math.max(0, t)
	end
	mont.anim = nome; mont.track = T.tocarLoco("Crocodilo_" .. nome, 0.2, 1); mont.track.TimePosition = ini
	mont.tr = {nome = nome, p = p, em = os.clock(), r = 1, tu = 0}
end
local function soltarPassagem() if mont.tr then mont.tr = nil; mont.anim = nil end end
-- troca de comando em terra: 0 = parado, 1 = andar, 2 = correr
local function escolherPassagem(de, para)
	soltarPassagem()
	local v = mont.v
	if para == 0 then
		if v >= 5 then comecarPassagem("Frenagem") elseif v >= 1.5 then comecarPassagem("AndarParaRepouso") end
	elseif v < 1 then comecarPassagem(para == 2 and "Arrancada" or "RepousoParaAndar")
	elseif para == 2 and v < 4.5 then comecarPassagem("AndarParaCorrida")
	elseif para == 1 and v > 5 then comecarPassagem("CorridaParaAndar") end
end
-- devolve true enquanto a passagem manda na camada de locomocao
local function passoPassagem()
	local tr = mont.tr; if not tr then return false end
	local f, p = mont.track, tr.p
	if (f.Length > 0 and (not f.IsPlaying or f.TimePosition >= f.Length - 0.25)) or os.clock() - tr.em > 3 then
		mont.tr = nil; mont.anim = nil; tr.fim = true
		if p.fase then                                          -- entra no laco na fase em que o clipe termina
			local casa = (p.para == "Andar" and mont.v > 0.25 and mont.v <= MC.vel_andar * 1.3) or (p.para == "Corrida" and mont.v > MC.vel_andar * 1.3)
			if casa then animMont(p.para, mont.v / (p.para == "Andar" and MC.vel_andar_clipe or MC.vel_corrida_clipe), 0.25); mont.track.TimePosition = p.fase end
		end
		return mont.anim ~= nil
	end
	local vc = velPassagem(p, f.TimePosition)
	local r = (p.v1 == 0 and mont.v < 0.2) and 1 or (vc > 0.15 and math.clamp(mont.v / vc, 0.5, 2) or 1.4)
	if math.abs(r - tr.r) > 0.15 and os.clock() - tr.tu > 0.1 then tr.r = r; tr.tu = os.clock(); f:AdjustSpeed(r) end
	return true
end
local function passoMont(dt)
	if mont.fase ~= "montado" then return end
	local plr = mont.plr; local hrp, hum = hrpDe(plr)
	local seat = modelo:FindFirstChild("Assento_Sela")
	if not (hrp and hum and hum.Health > 0) then desmontar("cavaleiro_invalido", true); return end
	if seat and seat.Occupant ~= hum and os.clock() - (mont.sentouEm or 0) > 0.6 then desmontar("saiu_da_sela", false); return end
	-- 23/11 poderes montado: Emboscada/Cauda/Submersao assumem o corpo (o controle volta no fim); a Mordida anda junto,
	-- so segurando o corpo durante a pegada (o encaixe da boca mede o vao com o corpo parado)
	if mont.corpo then
		if est.poder then mont.v = 0; return end
		mont.corpo = false; T.parcial = true; T.parar(); mont.anim = nil; mont.tr = nil; BASE = modelo:GetPivot()
		if est.fimEmb then est.fimEmb = nil                     -- 10/12: pousou fora da agua funda = ja esta em terra (sem o clipe de sair nadando)
			if mont.naAgua and not est.naAgua then mont.naAgua = false; mont.transAte = nil; mont.tr = nil; mont.curva = nil; mont.wGiro = 0 end
			do local px, _, rz = BASE:ToOrientation(); mont.pitch, mont.roll = px, rz end   -- a inclinacao parte da pose do pouso
		end
		log("MONTADO: poder terminou -> controle de volta ao cavaleiro")
	end
	if est.pegandoAgora or (est.poder == "Agarrao" and (est.fase == "soltando" or est.fase == "solto")) then if mont.tr then soltarPassagem(); animMont("Repouso", 1, 0.25) end return end   -- pegada e sacudida/arremesso: corpo fica com o poder
	-- 14/12 arrasto montado: segurando a presa em terra o corpo fica com o agarrao (antes a locomocao virava o crocodilo para o
	-- comando enquanto a luta prendia o corpo no lugar). Com o arrasto, as patas tocam o ArrastarPresa na camada de locomocao
	-- (montado os clipes do poder sao so da cabeca). RETORNO: apagar este bloco.
	if est.poder == "Agarrao" and est.fase == "segurando" and not est.naAgua and not mont.naAgua then
		if mont.tr then soltarPassagem() end
		local A = CFG.Agarrao.arrasto
		if est.arrastando and A then animMont("ArrastarPresa", A.vel / A.vel_clipe, 0.25) else animMont("Repouso", 1, 0.25) end
		mont.v = 0; return
	end
	local dir = mont.dir; if mont.miraGiro and mont.miraGiro.Parent then local v = (mont.miraGiro:GetPivot().Position - modelo:GetPivot().Position) * Vector3.new(1, 0, 1); if v.Magnitude > 1 then dir = v.Unit * (mont.miraCauda and -1 or 1); mont.miraPara = mont.miraCauda or v.Magnitude < 24 end else mont.miraPara = nil end   -- 29/12 mira travada: vira no lugar quando o alvo esta perto
	if os.clock() - (mont.tIn or 0) > MC.timeout then dir = nil end            -- pacote velho = solta o comando
	local cf = modelo:GetPivot(); local pos = cf.Position
	local sup, fundo = medirAgua(pos)
	-- 01/12 HISTERESE na margem: saindo na diagonal por barranco irregular o estado alternava agua/terra/agua (clipes de
	-- entrada/saida em sequencia). Entra com profundidade >= olhos; so sai abaixo de olhos - 0,6 [PROVISORIO].
	local prof = sup ~= nil and (sup - fundo) or -1
	local naAgua = prof >= (mont.naAgua and (C_.olhos - 0.6) or C_.olhos)
	if naAgua ~= mont.naAgua then
		mont.naAgua = naAgua; est.naAgua = naAgua
		log("MONTADO: %s", naAgua and "ENTROU NA AGUA -> nada na superficie" or "SAIU DA AGUA -> anda em terra")
		mont.tr = nil; mont.wGiro = 0; mont.curva = nil
		mont.anim = nil; mont.track = T.tocarLoco(naAgua and "Crocodilo_EntradaAgua" or "Crocodilo_SaidaAgua", 0.2); mont.transAte = os.clock() + (naAgua and 1.2 or 1.4)
		-- 01/12 SAIDA COM APOIO: SaidaAgua 0-0,6 s repete as patas recolhidas do nado (pe 2,0-2,2 acima da sola no rig) e so
		-- desce as patas em 0,6-1,2 s; aqui o corpo ja esta apoiado no chao ao virar "terra" -> ~0,7 s de 4 patas no ar
		-- (medido em B: sola +1,0 a +1,7 por 0,6-0,8 s). Comeca em 0,5 s, onde a pose ainda e a do nado e a descida do proprio
		-- clipe comeca (testado 1,0 s: a mistura Nado->pata apoiada passa por baixo do chao, -1,1 em B, e a transicao curta
		-- piscava a Corrida). O fim continua em 1,4 s do clipe (0,9 s de transicao).
		-- RETORNO: MC.saida_inicio = 0 (ou apagar estas linhas). [PROVISORIO]
		if not naAgua then local ini = MC.saida_inicio or 0.5; if ini > 0 then mont.track.TimePosition = ini; mont.transAte = os.clock() + math.max(0.3, 1.4 - ini) end end
	end
	local alvoV = 0
	if dir and not mont.miraPara then alvoV = naAgua and (mont.correr and MC.vel_nado * MC.nado_rapido or MC.vel_nado) or (mont.correr and MC.vel_corrida or MC.vel_andar) end
	local ac = (alvoV > mont.v) and (naAgua and MC.acel_nado or MC.acel) or MC.frear
	mont.v = mont.v + math.clamp(alvoV - mont.v, -ac * dt, ac * dt)
	-- giro com peso
	local _, yaw = cf:ToOrientation(); local giro = 0
	if dir then
		local yawAlvo = math.atan2(-dir.X, -dir.Z)                                 -- LookVector = -Z local
		local d = difAngM(yaw, yawAlvo)
		local taxa = math.rad(naAgua and MC.giro_nado or (mont.v > MC.vel_andar * 1.3 and MC.giro_corrida or (mont.v > 0.3 and MC.giro_andar or MC.giro_parado)))
		giro = math.clamp(d, -taxa * dt, taxa * dt); yaw += giro
	end
	local rot = CFrame.Angles(0, yaw, 0)
	do local fs = require(game:GetService("ServerScriptService"):WaitForChild("AgarraoPorTamanho")).fator(modelo); if fs < 1 then mont.v *= fs end end      -- 29/12: preso por outro animal
	local novo = pos + rot.LookVector * mont.v * dt
	local y; local pAlvo, rAlvo = 0, 0
	if naAgua then
		local s2 = select(1, medirAgua(novo)) or sup
		y = yEspreita(s2) + MC.nado_extra
		y, pAlvo = M.fundoPasso(dt, plr, novo, s2, y)               -- 22/12 lote "Mergulho fundo" (sem capacete: prof 0 = como antes)
		-- 01/12 BEIRA DO LAGO: na agua rasa o fundo sobe acima da altura de flutuacao e as patas atravessavam o barranco
		-- (medido: ate 3,4 studs). So quando o PISO das patas passa da flutuacao o corpo apoia nele (e inclina como em terra);
		-- em agua funda o piso fica abaixo e nada muda (sem grudar no fundo).
		local subir = MC.subida_agua
		do local ya2, pt2, _, h2 = apoioTerreno(novo, yaw)
			if ya2 and h2 then local piso = alturaPivo(h2, mont.pitch or 0); if piso > y then y = piso; pAlvo = pt2 or 0; subir = math.max(MC.subida_agua, MC.subida_s) end end end
		local vz = M.fundoVel()                                    -- 22/12: Descer/Subir mais rapido que a volta da submersao rasa
		y = pos.Y + math.clamp(y - pos.Y, -math.max(MC.subida_agua, vz) * dt, math.max(subir, vz) * dt)   -- 23/11: volta da submersao rasa sem salto
		mont.vy = 0; mont.caindo = false
	else
		if (mont.prof or 0) > 0 or mont.semAr then M.fundoZerar(plr) end   -- 22/12: saiu da agua = sem fundo
		-- 27/11: altura e inclinacao pelo chao sob as 4 patas; parede/degrau alto a frente = para; sem apoio = queda
		local ya, pt, rl, _, bN = apoioTerreno(novo, yaw)
		local _, _, _, _, bA = apoioTerreno(pos, yaw)
		local parede = false                                                   -- parede/degrau alto: o chao sob uma pata da FRENTE salta de um passo para o outro
		if bN and bA then for i = 1, 2 do if bN[i] - bA[i] > MC.degrau_passo then parede = true end end end
		if parede then novo = pos; mont.v = 0; ya, pt, rl = apoioTerreno(pos, yaw) end
		pAlvo, rAlvo = pt or 0, rl or 0
		do local k0 = math.min(1, dt * MC.incl_suave)                   -- inclinacao primeiro; a altura usa a inclinacao aplicada
			mont.pitch = (mont.pitch or 0) + (pAlvo - (mont.pitch or 0)) * k0
			local _, _, _, hU = apoioTerreno(novo, yaw); if hU then ya = alturaPivo(hU, mont.pitch) end end
		if not ya then ya = pos.Y - 200 end
		local vao = pos.Y - ya
		if vao > MC.queda_vao or (mont.caindo and vao > 0.05) then           -- sem apoio sob as patas: cai com gravidade
			mont.vy = (mont.vy or 0) - MC.gravidade * dt; mont.caindo = true
			y = math.max(ya, pos.Y + mont.vy * dt)
			if y <= ya + 0.01 then mont.caindo = false; mont.vy = 0; log("MONTADO: pousou depois de cair %.1f", mont.alturaQueda or 0) end
		else
			if mont.caindo then mont.caindo = false end
			mont.vy = 0; y = pos.Y + math.clamp(ya - pos.Y, -MC.desce_s * dt, MC.subida_s * dt)
		end
		if mont.caindo and not mont.alturaQueda then mont.alturaQueda = vao elseif not mont.caindo then mont.alturaQueda = nil end
	end
	local k = math.min(1, dt * MC.incl_suave)                                -- inclinacao suave (sem estalo)
	if naAgua then mont.pitch = (mont.pitch or 0) + (pAlvo - (mont.pitch or 0)) * k end
	mont.roll = (mont.roll or 0) + (rAlvo - (mont.roll or 0)) * k
	modelo:SetAttribute("EstadoChao", naAgua and "agua" or (mont.caindo and "queda" or "terra"))
	BASE = CFrame.new(novo.X, y, novo.Z) * CFrame.fromOrientation(mont.pitch, yaw, mont.roll); modelo:PivotTo(BASE)
	-- animacao (patas casadas com a velocidade do clipe)
	local alvoN = dir and (mont.correr and 2 or 1) or 0         -- 10/12: comando atual (passagens)
	local alvoAnt = mont.alvoN; mont.alvoN = alvoN
	mont.wGiro = (mont.wGiro or 0) + (math.deg(giro) / math.max(dt, 1 / 240) - (mont.wGiro or 0)) * math.min(1, dt * 8)   -- graus/s suavizados
	if mont.transAte and os.clock() < mont.transAte then mont.tr = nil; return end
	if naAgua or mont.caindo then mont.tr = nil end
	if naAgua then
		-- 10/12 CURVA LENTA nadando: entra acima de 10 graus/s, sai abaixo de 4 e dura ao menos 0,9 s (nao alterna). Nado rapido
		-- (Shift) segue no Nado. [PROVISORIO] RETORNO: MC.curva_nado = false
		local w = mont.wGiro; local lado = w > 0 and "Esquerda" or "Direita"
		if mont.v < 0.6 or mont.correr or not dir or MC.curva_nado == false then mont.curva = nil
		elseif mont.curva then
			if os.clock() - mont.curvaEm > 0.9 and (math.abs(w) < 4 or lado ~= mont.curva) then
				-- 12/12 lote "Finalizar": virou direto para o outro lado -> troca de lado sem passar 1 quadro pelo Nado (o Nado
				-- apagava a curva em 0,25 s e a nova entrava em 0,4 s: peso somado caia a 0,60 por 0,3 s em cada troca da curva em S)
				if lado ~= mont.curva and math.abs(w) > 10 then mont.curva = lado; mont.curvaEm = os.clock() else mont.curva = nil end
			end
		elseif math.abs(w) > 10 then mont.curva = lado; mont.curvaEm = os.clock() end
		if mont.v < 0.6 then animMont("NadoParado", 1)
		elseif mont.curva then
			-- 14/12 usuario ("na curva em S nao teve animacao nenhuma"): nadando, a curva toca o CurvaAquatica (bate a cauda como o
			-- Nado e dobra o corpo para o lado); o CurvaLenta (cauda quase parada) fica so para virar devagar. RETORNO: MC.curva_nadando_v = math.huge
			if mont.v >= (MC.curva_nadando_v or 3) then animMont("CurvaAquatica" .. mont.curva, math.clamp(mont.v / MC.vel_nado, 0.6, 1.6), 0.4)
			else animMont("CurvaLenta" .. mont.curva, math.clamp(mont.v / MC.vel_nado * 1.4, 0.8, 1.5), 0.4) end
		else animMont("Nado", math.clamp(mont.v / MC.vel_nado, 0.6, 1.6), string.find(mont.anim or "", "^Curva") and 0.4 or nil) end   -- 12/12: sai da curva no mesmo tempo em que ela entrou
	else
		if alvoAnt and alvoN ~= alvoAnt and not mont.caindo then escolherPassagem(alvoAnt, alvoN) end
		if passoPassagem() then return end
		if mont.v < 0.25 then
			if math.abs(giro) > 0.0005 then animMont(giro > 0 and "VirarEsquerda" or "VirarDireita", 1) else animMont("Repouso", 1, 0.35) end
		elseif mont.v <= MC.vel_andar * 1.3 then animMont("Andar", mont.v / MC.vel_andar_clipe)
		else animMont("Corrida", mont.v / MC.vel_corrida_clipe) end
	end
end

-- 27/11 ROBUSTEZ: crocodilo REMOVIDO (destruido / fora do workspace) ou SUBSTITUIDO. Vigia permanente (antes so havia
-- um vigia durante o poder): cancela o poder (solta a presa pelo caminho normal), libera o cavaleiro (sem sela, sem ancora,
-- pulo de volta pelo cliente) e zera a posse; tarefas atrasadas morrem pela geracao (est.gen) e pelo token da montaria.
local ligado = setmetatable({}, {__mode = "k"})
local function aoSairModelo(m)
	if m ~= modelo or est.removidoTratado == m then return end
	est.removidoTratado = m
	log("CROCODILO REMOVIDO (fase %s, poder %s, cavaleiro %s)", tostring(mont.fase), tostring(est.poder), mont.plr and mont.plr.Name or "-")
	if est.poder then local ok, e = pcall(M.cancelar, "crocodilo_removido"); if not ok then log("cancelar falhou: %s", tostring(e)) end end
	mont.tok = (mont.tok or 0) + 1
	if mont.plr then
		local hrp, hum = hrpDe(mont.plr)
		if hum then hum.Sit = false end
		if hrp then hrp.Anchored = false end
		log("CAVALEIRO %s liberado: crocodilo removido", mont.plr.Name)
	end
	mont.plr = nil; mont.corpo = false; mont.v = 0; mont.anim = nil; mont.dir = nil; mont.fase = "livre"; est.montadoFase = nil
	est.gen += 1; limparCons()
	est.virar = (est.virar or 0) + 1; est.mov = (est.mov or 0) + 1   -- 09/12: giro/aproximacao e volta suave pendentes morrem junto
end
local function ligarModelo(m)
	if ligado[m] then return end
	ligado[m] = true
	local seat = m:FindFirstChild("Assento_Sela"); local pr = seat and seat:FindFirstChildOfClass("ProximityPrompt")
	if pr then pr.Triggered:Connect(function(plr) if m == modelo and m:IsDescendantOf(workspace) then montar(plr) end end) end
	m.AncestryChanged:Connect(function() if not m:IsDescendantOf(workspace) then aoSairModelo(m) end end)
	m.Destroying:Connect(function() aoSairModelo(m) end)
end
function M.modelo() return modelo end
function M.vincular(novo)                                   -- crocodilo NOVO (painel de teste / respawn): sem reiniciar o servidor
	if novo == modelo then return "mesmo" end
	if modelo and modelo:IsDescendantOf(workspace) then aoSairModelo(modelo) end
	est.gen += 1; limparCons()
	est.virar = (est.virar or 0) + 1; est.mov = (est.mov or 0) + 1   -- 09/12: nada do crocodilo anterior mexe no novo
	est.pegandoAgora = nil
	est.poder = nil; est.fase = nil; est.alvo = nil; est.pegada = nil; est.ponto = nil; est.emergiuEm = nil; est.emergindo = nil
	est.embPedida = nil; est.cmdSub = nil; est.baseLuta = nil; est.removidoTratado = nil; est.fimEmb = nil
	modelo = novo; BASE = novo:GetPivot()
	do local s, f = medirAgua(BASE.Position); est.naAgua = s ~= nil and (s - f) > 1 end
	T.vincular(novo)
	ligarModelo(novo)
	if mont.ligada then faseMont("livre") end
	log("CROCODILO VINCULADO: %s", novo:GetFullName())
	return "ok"
end
-- 22/12/2026 lote "Mergulho fundo e capacete aquatico" (decisoes do usuario): so com o Capacete Aquatico (feito na bancada do
-- Pantano; atributo CapaceteAquatico no jogador, posto pelo servidor das peles) o cavaleiro afunda o crocodilo inteiro com
-- Descer/Subir (segurando; C/Espaco ou botoes). Barra de ar ~60 s com a cabeca do cavaleiro debaixo d'agua; acabou = sobe
-- sozinho; na superficie o ar volta. NoFundo (no jogador) = o capacete troca o Capuz enquanto estiver no fundo.
-- Sem capacete: Descer so avisa e o nado fica como antes. Tudo [PROVISORIO]. RETORNO: MC.fundo = false.
local FUNDO_PADRAO = {vel = 4, ar = 60, recarga = 20, capacete_em = 0.3, incl = 12}
local function Fcfg() local f = MC.fundo; if f == false then return nil end return f or FUNDO_PADRAO end
function M.fundoAviso(txt)
	if mont.avisoFundo == txt and os.clock() - (mont.tAvisoFundo or -9) < 2 then return end
	mont.avisoFundo, mont.tAvisoFundo = txt, os.clock(); mont.nAviso = (mont.nAviso or 0) + 1
	modelo:SetAttribute("AvisoFundo", txt .. "|" .. mont.nAviso); log("FUNDO: %s", txt)
end
function M.fundoCmd(plr, n)
	if plr ~= mont.plr or mont.fase ~= "montado" then return end
	if n ~= -1 and n ~= 0 and n ~= 1 then return end
	mont.fundoCmd = n; mont.tFundo = os.clock()
end
function M.lanternaCmd(plr)                                     -- 22/12 botao da lanterna: so o cavaleiro, no fundo, com o capacete
	if plr ~= mont.plr or mont.fase ~= "montado" or plr:GetAttribute("NoFundo") ~= true or plr:GetAttribute("CapaceteAquatico") ~= true then return end
	if os.clock() - (mont.tLanterna or -9) < 0.25 then return end; mont.tLanterna = os.clock()
	plr:SetAttribute("LanternaAcesa", plr:GetAttribute("LanternaAcesa") ~= true or nil)
end
function M.fundoVel() local F = Fcfg(); return (F and ((mont.prof or 0) > 0 or (mont.profAntes or 0) > 0)) and F.vel + 1 or 0 end
function M.fundoZerar(plr)
	mont.prof = 0; mont.profAntes = 0; mont.semAr = false; mont.fundoCmd = nil; mont.ar = nil
	if plr and plr.Parent then plr:SetAttribute("NoFundo", nil); plr:SetAttribute("LanternaAcesa", nil) end
	modelo:SetAttribute("ArCavaleiro", nil); modelo:SetAttribute("NoFundo", nil)
end
function M.fundoPasso(dt, plr, novo, s2, yNado)
	local F = Fcfg(); if not F then return yNado, 0 end
	local cmd = (mont.fundoCmd and os.clock() - (mont.tFundo or 0) < 0.6) and mont.fundoCmd or 0
	if mont.semAr then cmd = 1 end
	if cmd < 0 and not (plr and plr:GetAttribute("CapaceteAquatico") == true) then
		cmd = 0; M.fundoAviso("Precisa do Capacete Aquático (bancada do Pântano)")
	end
	if est.poder then cmd = 0 end
	local _, fu = medirAgua(novo)
	local maxP = math.max(0, yNado - (fu + C_.pivo + CFG.Submersao.folga_fundo))
	if cmd < 0 and (mont.prof or 0) >= maxP - 0.05 and maxP > 0.5 then M.fundoAviso("Fundo do lago") end
	mont.profAntes = mont.prof or 0
	mont.prof = math.clamp(mont.profAntes - cmd * F.vel * dt, 0, maxP)
	-- ar: conta so com a cabeca do cavaleiro debaixo d'agua
	local cab = plr and plr.Character and plr.Character:FindFirstChild("Head")
	local sob = cab ~= nil and s2 ~= nil and cab.Position.Y + 0.3 < s2
	local ar = mont.ar or F.ar
	if sob then ar = math.max(0, ar - dt) else ar = math.min(F.ar, ar + F.recarga * dt) end
	mont.ar = ar
	if ar <= 0 and not mont.semAr then mont.semAr = true; M.fundoAviso("Sem ar: subindo"); log("FUNDO: ar acabou a %.1f abaixo do nado -> sobe", mont.prof) end
	if mont.semAr and mont.prof <= 0 then mont.semAr = false end
	local fundo = mont.prof > F.capacete_em
	if plr and plr:GetAttribute("NoFundo") ~= (fundo or nil) then plr:SetAttribute("NoFundo", fundo or nil); if not fundo then plr:SetAttribute("LanternaAcesa", nil) end end
	if modelo:GetAttribute("NoFundo") ~= (fundo or nil) then modelo:SetAttribute("NoFundo", fundo or nil) end
	local arR = math.floor(ar * 10 + 0.5) / 10
	if ar >= F.ar and not fundo then arR = nil end
	if modelo:GetAttribute("ArCavaleiro") ~= arR then modelo:SetAttribute("ArCavaleiro", arR); modelo:SetAttribute("ArMax", F.ar) end
	local mexeu = math.abs(mont.prof - mont.profAntes) > 1e-3
	return yNado - mont.prof, mexeu and cmd * math.rad(F.incl) or 0   -- descendo = focinho para baixo
end
function M.montariaIniciar()
	if mont.ligada then return "ja ligada" end
	local seat = modelo:FindFirstChild("Assento_Sela"); if not seat then return "sem Assento_Sela (rodar a instalacao)" end
	mont.ligada = true; faseMont("livre")
	local Cmd, Ent = remotoMont("Comando", "RemoteEvent"), remotoMont("Entrada", "UnreliableRemoteEvent")
	ligarModelo(modelo)                                       -- 27/11: botao da sela + vigia de remocao, por modelo
	Cmd.OnServerEvent:Connect(function(plr, acao, nome)
		if acao == "lanterna" then M.lanternaCmd(plr); return end   -- 22/12 botao da lanterna do capacete
		if acao == "fundo" then M.fundoCmd(plr, nome); return end   -- 22/12 lote "Mergulho fundo": Descer/Subir (segurando)
		if acao == "poder" then                                    -- 23/11 poderes montado (o servidor valida tudo)
			local ok, r = pcall(M.poderMontado, plr, nome)
			r = ok and tostring(r) or ("erro: " .. tostring(r)); log("PODER MONTADO (%s): %s", plr.Name, r)
			Cmd:FireClient(plr, "msg", r); return
		end
		if acao == "comida" then                                   -- 11/12 lote "Depois do agarrao": comer / levar / soltar (o servidor valida)
			if os.clock() - (est.tComida or -9) < 0.4 then return end; est.tComida = os.clock()
			local ok, r = pcall(function() return M.IA and M.IA.comida(plr, nome) or "recusado" end)
			r = ok and tostring(r) or ("erro: " .. tostring(r)); log("COMIDA (%s, %s): %s", plr.Name, tostring(nome), r); Cmd:FireClient(plr, "comida", r); return
		end
		if acao == "descansar" then                                -- 10/12 tecla H / botao Descansar (o servidor valida o dono)
			if os.clock() - (est.tDescansar or -9) < 0.4 then return end; est.tDescansar = os.clock()
			local r = M.IA and M.IA.descansar(plr) or "recusado"; log("DESCANSAR (%s): %s", plr.Name, r); Cmd:FireClient(plr, "descanso", r); return
		end
		if acao == "montar" then                                   -- 12/12 lote "Roda e mochila": Montar pela roda = mesmas checagens do aviso da sela
			if os.clock() - (est.tMontarRoda or -9) < 0.6 then return end; est.tMontarRoda = os.clock()
			montar(plr); return
		end
		if acao == "refugio" or acao == "chamar" then             -- 12/12 lote "Roda e mochila": o servidor valida dono, estado e espera
			if os.clock() - (est.tRefugio or -9) < 0.4 then return end; est.tRefugio = os.clock()
			local ok, r = pcall(acao == "refugio" and M.refugioJa or M.chamar, plr)
			r = ok and tostring(r) or ("erro: " .. tostring(r)); log("%s (%s): %s", acao == "refugio" and "REFUGIO" or "CHAMAR", plr.Name, r)
			Cmd:FireClient(plr, acao, r); return                   -- a tela so mostra recusa do Refugio; a do Chamar fica so no servidor
		end
		if acao == "pronto_montar" then                                                   -- 08/12 refacao r2 (aproximacao)
			if plr == mont.plr and mont.fase == "subindo" then mont.prontoTok = mont.tok; mont.prontoCF = (typeof(nome) == "CFrame") and nome or nil end
			return
		end
		if acao == "desmontar" then
			if plr ~= mont.plr then log("DESMONTAR recusado: %s nao e o cavaleiro", plr.Name); return end
			-- 08/12 lote realismo: pedido de descer NO MEIO DA SUBIDA comecava o Desmontar (que parte sentado) a partir da pose da
			-- subida: o corpo saltava (B: quadril 3,1, pes ate 5,6 num quadro). Agora o pedido fica guardado e a descida comeca
			-- logo apos sentar. Morte/saida forcada seguem imediatas. RETORNO: apagar a linha abaixo.
			if mont.fase == "subindo" then mont.descerPedido = mont.tok; log("DESMONTAR pedido na subida: desce ao sentar"); return end
			desmontar("pedido", false)
		end
	end)
	Ent.OnServerEvent:Connect(function(plr, dir, correr, cam)
		if plr ~= mont.plr or mont.fase ~= "montado" then mont.recusados = (mont.recusados or 0) + 1; return end
		if typeof(dir) ~= "Vector3" or dir ~= dir or dir.Magnitude > 1.05 or math.abs(dir.X) == math.huge then mont.recusados = (mont.recusados or 0) + 1; return end
		local p = Vector3.new(dir.X, 0, dir.Z)
		mont.dir = (p.Magnitude > 0.1) and p.Unit or nil; mont.correr = (correr == true); mont.tIn = os.clock()
		-- 28/11: rumo do cavaleiro para a Submersao guiada (WASD relativo a camera; sem tecla = para onde a camera olha)
		est.dirMont = mont.dir
		if typeof(cam) == "Vector3" and cam == cam and cam.Magnitude <= 1.05 and Vector3.new(cam.X, 0, cam.Z).Magnitude > 0.1 then
			est.camMont = Vector3.new(cam.X, 0, cam.Z).Unit
		end
		est.tRumo = os.clock()
	end)
	table.insert(M.cons, Players_.PlayerRemoving:Connect(function(plr) if plr == mont.plr then desmontar("jogador_saiu", true) end end))
	table.insert(M.cons, RS.Heartbeat:Connect(function(dt)
		if mont.fase == "montado" then passoMont(dt) end
		-- 27/11 interface: publica o poder em andamento (so informativo; a validacao continua aqui no servidor)
		if modelo and modelo.Parent and modelo:GetAttribute("PoderAtivo") ~= est.poder then modelo:SetAttribute("PoderAtivo", est.poder) end
	end))
	M.ligarVida()                                             -- 10/12 lote "Movimento vivo"
	M.ligarIA()                                               -- 10/12 lote "Mordida justa e crocodilo vivo"
	log("MONTARIA ligada (botao Montar na sela, raio %d)", MC.raio)
	return "ok"
end
-- 23/11 PODERES MONTADO (decisoes do usuario): teclas 1-4 / botoes so montado; alvo = presa mais perto no cone a frente
-- do corpo; Mordida andando (camada de cabeca); Emboscada, Cauda e Submersao (rasa) assumem o corpo e devolvem no fim.
local NOMES_PODER = {agarrao = true, emboscada = true, submersao = true, cauda = true}
local MiraAn = game:GetService("ServerScriptService"):FindFirstChild("MiraAnimais"); MiraAn = MiraAn and require(MiraAn)
local function alvoDaMira() local a = MiraAn and mont.plr and mont.fase == "montado" and MiraAn.de(mont.plr); return a and alvoValido(a) and centro(a) and a or nil end   -- 29/12 regra do usuario: com a mira travada os golpes seguem a mira; sem ela, a frente
M.alvoDaMira = alvoDaMira
local function presaNoCone()
	local cf = modelo:GetPivot(); local cab = cf.Position + cf.LookVector * C_.cabeca
	local frente = (cf.LookVector * Vector3.new(1, 0, 1)).Unit; local melhor, dm = nil, nil
	local T0 = alvoDaMira(); local ori = cab - frente * MC.poder_recuo                          -- vertice do cone um pouco atras da cabeca (presa colada na boca conta)
	for _, a in ipairs(alvosDe()) do
		local c = alvoValido(a) and centro(a)
		if c then
			local v = (c - ori) * Vector3.new(1, 0, 1); local d = math.max(0, v.Magnitude - MC.poder_recuo)   -- d = da cabeca
			local ang = v.Magnitude > 0.1 and math.deg(math.acos(math.clamp(v.Unit:Dot(frente), -1, 1))) or 0
			if d <= MC.poder_alcance and ang <= MC.poder_cone and (not dm or d < dm) then melhor, dm = a, d end
			if a == T0 and d <= MC.poder_alcance and ang <= MC.poder_cone then return a, d end
		end
	end
	return melhor, dm
end
function M.poderMontado(plr, nome)
	if type(nome) ~= "string" or not NOMES_PODER[nome] then return "poder desconhecido" end
	if plr ~= mont.plr or mont.fase ~= "montado" then return "recusado: so o cavaleiro montado" end
	if est.carregando then return "recusado: solte o corpo primeiro" end   -- 11/12 lote "Depois do agarrao"
	if (mont.prof or 0) > 0.5 then M.fundoAviso("No fundo: suba para usar os poderes"); return "recusado: no fundo" end   -- 22/12 [PROVISORIO]
	local modoSub = est.poder == "Submersao" and est.emergindo ~= est.gen
	if est.poder and not modoSub then return "ocupado: " .. est.poder end
	if mont.ultimoPoder and os.clock() - mont.ultimoPoder < 0.3 then return "aguarde" end
	mont.ultimoPoder = os.clock()
	if modoSub then                                             -- 27/11 revisao aprovada: comandos dentro do modo submerso
		if nome == "submersao" then est.cmdSub = {tipo = "emergir", g = est.gen}; return "Submersao: emergindo" end
		if nome == "agarrao" then
			local pr = presaAFrente(modelo:GetPivot())
			if not pr then return string.format("Mordida submersa: nenhuma presa ao alcance (%d da cabeca)", CFG.Submersao.deteccao) end
			est.cmdSub = {tipo = "mordida", g = est.gen}; return "Mordida submersa: bote em " .. pr.Name
		end
		if nome == "emboscada" then return "Emboscada: " .. tostring(M.giroEmboscada({doModo = true})) end
		return "ocupado: Submersao (3 = emergir)"
	end
	do local T0 = nome ~= "submersao" and alvoDaMira()                    -- 29/12: de lado para o alvo da mira = vira primeiro (o controle montado gira o corpo) e o golpe sai quando encarar
		local function fora() local l = modelo:GetPivot():PointToObjectSpace(centro(T0)); local a = math.deg(math.abs(math.atan2(-l.X, -l.Z))); return nome == "cauda" and 180 - a or a, math.sqrt(l.X * l.X + l.Z * l.Z) end   -- a cauda bate atras: ele vira ate o alvo ficar no arco dela
		if T0 then local ang, d = fora(); if d < 60 and ang > (nome == "cauda" and 40 or 6) then local lim = os.clock() + 3.2; mont.miraGiro = T0; mont.miraCauda = nome == "cauda"
			while os.clock() < lim do RS.Heartbeat:Wait(); if mont.fase ~= "montado" or est.poder or alvoDaMira() ~= T0 then mont.miraGiro = nil; return "cancelado" end; if fora() <= (nome == "cauda" and 40 or 5) then break end end; mont.miraGiro = nil end end end
	local cena = mont.naAgua and "agua" or "terra"
	if nome == "agarrao" then
		-- a boca so alcanca ~`mordida_alcance` a frente da cabeca: com a presa no cone (ate poder_alcance), o bote sai quando
		-- ela entra no alcance (o crocodilo segue andando) dentro de `mordida_janela`; senao morde o vazio
		-- 27/11 auditoria: presa que CABE = o bote sai quando a regiao da pegada chega ao centro da boca da pose (mesmo
		-- criterio da aproximacao do painel); antes saia a 3 da boca e o corpo precisava se ajustar >2,4 (so mordida simples).
		-- Presa que nao cabe: continua saindo a `mordida_alcance` da boca.
		local function pronto(a, d)
			if not a then return false end
			local cf = modelo:GetPivot(); local s0, f0 = medirAgua(cf.Position); local agua = s0 ~= nil and (s0 - f0) >= C_.olhos
			local sim = E.escolher(modelo, a, 40, nil, nil, not agua and (cf.Y - C_.pivo + CFG.Agarrao.altura_lado) or nil, not agua and CFG.Agarrao.peso_alto or nil)
			if sim and d <= MC.mordida_alcance + 4 then
				local loc = cf:PointToObjectSpace(sim.p); local baixo = not agua and M.altPata(cf, sim.p) <= CFG.Agarrao.altura_lado
				local ref = baixo and ((loc.X > 0) and E.CENTRO_LADO_E or E.CENTRO_LADO_D) or E.CENTRO_LOCAL
				return loc.Z - ref.Z >= -CFG.Agarrao.alcance_aprox, true
			end
			return d <= MC.mordida_alcance, false
		end
		local t0 = os.clock(); local a, d = presaNoCone(); local ok, cabe = pronto(a, d)
		while a and not ok and os.clock() - t0 < MC.mordida_janela do
			RS.Heartbeat:Wait(); if mont.fase ~= "montado" or est.poder then return "cancelado" end
			a, d = presaNoCone(); ok, cabe = pronto(a, d)
		end
		if not a or not (ok or (cabe and d <= MC.mordida_alcance)) then
			T.tocar("Crocodilo_Mordida", 0.1)                                    -- (modo parcial: so a cabeca, andando)
			return a and string.format("Mordida no vazio: %s a %.1f da boca (alcance %.1f)", a.Name, d, MC.mordida_alcance)
				or string.format("Mordida no vazio: nenhuma presa no cone a frente (%d graus, %d studs)", MC.poder_cone, MC.poder_alcance)
		end
		BASE = modelo:GetPivot()
		return string.format("Mordida andando em %s a %.0f studs (%s): %s", a.Name, d, cena, tostring(M.agarrao(a, cena)))
	end
	-- 02/12 RETORNO DA CAUDA: a locomocao montada so voltava DEPOIS do fim do clipe; no cliente observador o fim da Cauda e
	-- local e o Play da locomocao chega pela rede -> lacuna (medido em B, terra + comando de movimento: peso total 0,07 por
	-- ~0,27 s). Na Cauda a camada de locomocao fica no REPOUSO do meio (Movement, por baixo do clipe Action de corpo inteiro:
	-- invisivel durante o golpe) e aparece por baixo quando a Cauda some. Outros poderes de corpo: sem mudanca.
	-- RETORNO: voltar para T.pararLoco(0.15) tambem na Cauda.
	if nome == "cauda" then animMont(mont.naAgua and "NadoParado" or "Repouso", 1, 0.15) else T.pararLoco(0.35) end   -- 09/12: 0,35 (antes 0,15: o clipe novo entra em 0,2-0,3 s e o peso caia a 0,5 no observador)
	mont.corpo = true; T.parcial = false; mont.v = 0; mont.anim = nil; BASE = modelo:GetPivot()
	local r
	if nome == "emboscada" then r = "Emboscada: " .. tostring(M.emboscada())
	elseif nome == "submersao" then r = (mont.naAgua and "Submersao rasa: " or "Submersao (camuflagem): ") .. tostring(M.submersao(not mont.naAgua and "terra" or nil))
	else local rc = tostring(M.caudaDeMare()); r = "Cauda de Mare (" .. tostring(modelo:GetAttribute("CaudaVarre") or cena) .. "): " .. rc end   -- 27/11: rotulo pela classificacao EFETIVA do poder (antes dizia "terra" em agua rasa)
	if not est.poder then mont.corpo = false; T.parcial = true; mont.anim = nil end   -- recusado: o controle continua
	return r
end

function M.montariaEstado() return {fase = mont.fase, cavaleiro = mont.plr and mont.plr.Name, lado = mont.lado, v = mont.v, naAgua = mont.naAgua, recusados = mont.recusados or 0} end

-- 20/11 "gira devagar com as patas": vira o corpo ate a presa ficar a `tol` graus da frente, a `virar_vel` graus/s, com
-- os clipes VirarEsquerda/VirarDireita (os mesmos do giro parado da montaria, aprovada). Nada de girar de uma vez.
-- Rende (yield) ate terminar; quem chama (painel/IA) usa o poder depois. Nao ocupa est.poder.
function M.virarPara(alvo, tol, maxS)
	if est.poder then return "ocupado" end
	if est.montadoFase then return "montado" end
	local m0 = modelo                                              -- 09/12: este pedido e DESTE crocodilo (removido/trocado no meio = para, sem tocar em nada)
	if not m0:IsDescendantOf(workspace) then return "crocodilo_removido" end
	local function ponto() if typeof(alvo) == "Vector3" then return alvo end return alvo and alvo.Parent and centro(alvo) end
	if not ponto() then return "sem_alvo" end
	tol = math.rad(tol or 3); est.virar = (est.virar or 0) + 1; local tok = est.virar
	local taxa = math.rad(CFG.Agarrao.virar_vel); local t, tocando, total = 0, nil, 0
	modelo:SetAttribute("Virando", true)                          -- (painel: segura a presa firme enquanto o corpo gira perto dela)
	while true do
		if modelo ~= m0 or not m0:IsDescendantOf(workspace) then log("GIRO interrompido: crocodilo removido"); return "crocodilo_removido" end
		if est.virar ~= tok or est.poder or est.montadoFase then if est.virar == tok then modelo:SetAttribute("Virando", false) end return "interrompido" end
		local p = ponto(); if not p then break end
		local cf = modelo:GetPivot(); local l = cf:PointToObjectSpace(p)
		local d = math.atan2(-l.X, -l.Z)                           -- >0 = presa a esquerda (giro anti-horario)
		if math.abs(d) <= tol then break end
		local nome = d > 0 and "Crocodilo_VirarEsquerda" or "Crocodilo_VirarDireita"
		if tocando ~= nome then T.tocar(nome, 0.2, nil, 0.2); tocando = nome end   -- 02/12: troca cruzada
		local dt = RS.Heartbeat:Wait(); t += dt
		if modelo ~= m0 or not m0:IsDescendantOf(workspace) then log("GIRO interrompido: crocodilo removido"); return "crocodilo_removido" end   -- 09/12: idem aproximarPara
		if est.virar ~= tok or est.poder or est.montadoFase then if est.virar == tok then modelo:SetAttribute("Virando", false) end return "interrompido" end
		local passo = math.clamp(d, -taxa * dt, taxa * dt); total += passo
		BASE = CFrame.new(cf.Position) * CFrame.Angles(0, passo, 0) * cf.Rotation
		do local s3, f3 = medirAgua(cf.Position); if not (s3 and s3 - f3 >= C_.olhos) then BASE = M.noChao(BASE, dt) end end   -- 10/12: girando em ladeira
		modelo:PivotTo(BASE)
		if entrouSolido(cf) then BASE = cf; log("VIRAR: obstaculo solido no giro, para"); break end   -- 22/12: nao gira para dentro de obstaculo
		if t > (maxS or 6) then break end
	end
	modelo:SetAttribute("Virando", false)
	if tocando then T.tocar(M.clipeLivre(), 0.25, nil, 0.25) end   -- 02/12
	log("VIROU %.0f graus em %.2f s (com as patas)", math.deg(total), t)
	return string.format("virou %.0f graus em %.1f s", math.deg(total), t)
end

-- 26/11 (modo de teste sem cavaleiro): anda com as patas (Andar/Nado) em frente ate os dentes ficarem a `alcance_aprox`
-- do corpo do alvo, no maximo `maxDist` studs; segue o chao/superficie real. Nao ocupa est.poder (o poder vem depois).
function M.aproximarPara(alvo, maxDist)
	if est.poder then return "ocupado" end
	if est.montadoFase then return "montado" end
	local m0 = modelo                                              -- 09/12: ver M.virarPara
	if not m0:IsDescendantOf(workspace) then return "crocodilo_removido" end
	maxDist = maxDist or 12; est.virar = (est.virar or 0) + 1; local tok = est.virar
	local MCf = CFG.Montaria; local andou, tocou = 0, nil
	modelo:SetAttribute("Virando", true)
	while andou < maxDist do
		if modelo ~= m0 or not m0:IsDescendantOf(workspace) then log("APROXIMACAO interrompida: crocodilo removido"); return "crocodilo_removido" end
		if est.virar ~= tok or est.poder or est.montadoFase or not alvoValido(alvo) then break end
		local cf = modelo:GetPivot(); local s0, f0 = medirAgua(cf.Position); local agua = s0 ~= nil and (s0 - f0) >= C_.olhos
		do   -- para quando a regiao que a PEGADA escolheria estiver a `alcance_aprox` do centro da boca da pose de segurar
			local sim, nao = E.escolher(modelo, alvo, 40, prefJogador(alvo), nil, not agua and (cf.Y - C_.pivo + CFG.Agarrao.altura_lado) or nil, not agua and CFG.Agarrao.peso_alto or nil)   -- 15/12: jogador = pe/mao
			local r = sim or nao
			if r then   -- distancia PARA A FRENTE entre a regiao e o centro da boca da pose que a pegada vai usar (altura e lado o corpo corrige)
				local loc = cf:PointToObjectSpace(r.p); local baixo = not agua and M.altPata(cf, r.p) <= CFG.Agarrao.altura_lado
				local ref = baixo and ((loc.X > 0) and E.CENTRO_LADO_E or E.CENTRO_LADO_D) or E.CENTRO_LOCAL
				if loc.Z - ref.Z >= -CFG.Agarrao.alcance_aprox then break end
			end
		end
		do local c = centro(alvo)                                                  -- presa ja atras do centro da boca: andar so afastaria
			if c and cf:PointToObjectSpace(c).Z > E.CENTRO_LOCAL.Z then break end end
		local clipe = agua and "Crocodilo_Nado" or "Crocodilo_Andar"
		local v = agua and MCf.vel_nado * 0.6 or MCf.vel_andar
		if tocou ~= clipe then T.tocar(clipe, 0.2, agua and 0.8 or v / MCf.vel_andar_clipe, 0.2); tocou = clipe end   -- 02/12
		local dt = RS.Heartbeat:Wait()
		-- 09/12: removido/trocado/cancelado DURANTE a espera deste quadro (antes o passo seguinte movia o crocodilo novo)
		if modelo ~= m0 or not m0:IsDescendantOf(workspace) then log("APROXIMACAO interrompida: crocodilo removido"); return "crocodilo_removido" end
		if est.virar ~= tok or est.poder or est.montadoFase then break end
		local passo = math.min(v * dt, maxDist - andou) * require(game:GetService("ServerScriptService"):WaitForChild("AgarraoPorTamanho")).fator(modelo)
		local novo = cf.Position + Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z).Unit * passo
		local s2, f2 = medirAgua(novo); local y; local _, yawA = cf:ToOrientation(); local pt, rl = 0, 0
		if s2 and (s2 - f2) >= C_.olhos then y = yEspreita(s2) else
			local ya, p2, r2, hN, bN = apoioTerreno(novo, yawA); local _, _, _, _, bA = apoioTerreno(cf.Position, yawA)
			if not ya or not bA or bN[1] - bA[1] > MCf.degrau_passo or bN[2] - bA[2] > MCf.degrau_passo then break end   -- parede / sem chao: para
			pt, rl = p2, r2
			local px0 = cf:ToOrientation(); y = alturaPivo(hN, px0 + (pt - px0) * math.min(1, dt * MCf.incl_suave)) end
		y = cf.Y + math.clamp(y - cf.Y, -MCf.desce_s * dt, MCf.subida_s * dt)
		local px, _, pz = cf:ToOrientation(); local kk = math.min(1, dt * MCf.incl_suave)
		BASE = CFrame.new(novo.X, y, novo.Z) * CFrame.fromOrientation(px + (pt - px) * kk, yawA, pz + (rl - pz) * kk); modelo:PivotTo(BASE)
		if entrouSolido(cf) then BASE = cf; log("APROXIMACAO: obstaculo solido a frente, para"); break end   -- 22/12: nao entra em obstaculo
		andou += passo
		est.naAgua = s2 ~= nil and (s2 - f2) > 1
	end
	if est.virar == tok then modelo:SetAttribute("Virando", false) end
	if tocou then T.tocar(M.clipeLivre(), 0.25, nil, 0.25) end   -- 02/12
	log("APROXIMOU %.1f studs com as patas (dentes a %.2f de %s)", andou, alvo.Parent and bocaNoCorpo(alvo) or -1, alvo.Name)
	return string.format("andou %.1f", andou)
end

-- ================================================================ 10/12 lote "Movimento vivo": REACAO A GOLPE e VIDA PARADO
-- So visual (camada T.tocarVida). Reacao: em terra, parado, sem poder (com ou sem cavaleiro); no maximo 1 a cada 1,2 s.
-- Vida SEM cavaleiro: terra = Observar / descansar de boca aberta / Alerta quando um jogador chega perto; agua = Bramido.
-- Para na hora ao montar, andar, virar ou atacar. Nao muda posicao, dano nem estado. [PROVISORIO: tempos em VIDA]
-- RETORNO: nao chamar M.ligarVida (e apagar as linhas "10/12" de receberGolpe/iniciar).
local VIDA = {espera_min = 6, espera_max = 12, deitado = 6, boca = 12, perto = 22, alerta_cada = 20, reacao_cada = 1.2, agua_min = 10, agua_max = 18}
M.VIDA = VIDA
-- 10/12 pedido do usuario (bramido natural e junto da boca): o clipe publicado abre a boca so 1 s; o trecho da boca aberta toca mais
-- devagar, e a boca fecha enquanto o som morre. {segundo do clipe, velocidade}. RETORNO: RITMO.Bramido = nil.
local RITMO = {}                                                -- 11/12: o bramido novo (5,6 s) toca no ritmo normal
local vida = {gen = 0, desde = 0, prox = 8, vez = 0, ultReacao = -99, ultAlerta = -99, cf = nil, modelo = nil}
M.vidaEstado = function() return vida end
local function vidaLivre()                                      -- ninguem montado, sem poder, sem andar/virar
	return modelo and modelo:IsDescendantOf(workspace) and not est.caido and not est.poder and not est.montadoFase and not modelo:GetAttribute("Virando") and not est.iaAnda
		and not modelo:GetAttribute("NoFundo")                     -- 14/12: deitado no fundo nao faz gesto de parado
end
function M.pararVida(fade, motivo)
	vida.gen += 1; vida.desde = os.clock(); vida.prox = math.random(VIDA.espera_min * 10, VIDA.espera_max * 10) / 10
	if vida.tocando then
		log("VIDA: %s parou (%s)", vida.tocando, motivo or "fim"); vida.tocando = nil; modelo:SetAttribute("AcaoVida", nil)
		T.pararVida(fade or 0.2)
	end
end
local function vidaSeq(nome, passos)                            -- passos = {{clipe, fade, duracao ou nil = ate quase o fim}}
	M.pararVida(0.2, "troca"); local g = vida.gen; vida.tocando = nome; vida.cf = modelo:GetPivot(); vida.modelo = modelo; modelo:SetAttribute("AcaoVida", nome)   -- 20/12: "Vida" agora e o numero do contrato dos animais
	
	log("VIDA: %s", nome)
	task.spawn(function()
		for _, p in ipairs(passos) do
			local f = T.tocarVida("Crocodilo_" .. p[1], p[2]); local t0 = os.clock()
			local ritmo, ri = RITMO[p[1]], 1
			while true do
				RS.Heartbeat:Wait(); if vida.gen ~= g then return end
				local t = os.clock() - t0
				while ritmo and ritmo[ri] and f.TimePosition >= ritmo[ri][1] do f:AdjustSpeed(ritmo[ri][2]); ri += 1 end
				if p[3] then if t >= p[3] then break end
				elseif (f.Length > 0 and (not f.IsPlaying or f.TimePosition >= f.Length - 0.35)) or t > 8 then break end
			end
		end
		M.pararVida(0.35, "fim")
	end)
end
M.vidaTeste = function(nome)                                    -- (teste/video) forca uma acao
	if nome == "Descanso" then vidaSeq("Descanso", {{"Deitar", 0.3}, {"DescansoDeitado", 0.3, VIDA.deitado}, {"DeitadoBocaAberta", 0.6, VIDA.boca}, {"DescansoDeitado", 0.6, 2}, {"Levantar", 0.3}})
	else vidaSeq(nome, {{nome, 0.35}}) end
end
-- 10/12 DESCANSAR (ordem do dono): deita e fica ate mandarem levantar, montarem, golpearem ou a IA precisar. So visual.
function M.deitar()
	local ja = vida.tocando == "Descanso"                        -- ja deitado por conta propria: so continua deitado
	vidaSeq("Descansando", ja and {{"DescansoDeitado", 0.5, 3600}} or {{"Deitar", 0.3}, {"DescansoDeitado", 0.3, 3600}})
end
function M.levantar() vidaSeq("Levantando", {{"Levantar", 0.3}}) end
function M.reagirGolpe()
	if est.caido or est.poder or est.iaAnda or not modelo:IsDescendantOf(workspace) or modelo:GetAttribute("Virando") or os.clock() - vida.ultReacao < VIDA.reacao_cada then return false end
	if est.montadoFase and (est.montadoFase ~= "montado" or mont.naAgua or mont.caindo or mont.v > 0.25 or mont.dir) then return false end
	local s, f = medirAgua(modelo:GetPivot().Position); if s and s - f > 1 then return false end   -- so em terra
	vida.ultReacao = os.clock()
	vidaSeq("ReacaoGolpe", {{"ReacaoGolpe", 0.08}}); vida.cf = nil   -- (o recuo do golpe move o corpo: nao cancela)
	return true
end
local FILHOTE = CFG.Idade ~= nil and CFG.Idade.filhote and PASTA.Animacoes:FindFirstChild("Crocodilo_FilhoteRabo") ~= nil   -- 20/12 Idades
local function passoVida()
	if vida.tocando then
		local motivo
		if vida.modelo ~= modelo or not modelo:IsDescendantOf(workspace) then motivo = "crocodilo trocado"
		elseif vida.tocando == "ReacaoGolpe" then
			if est.poder or est.iaAnda or modelo:GetAttribute("Virando") or (est.montadoFase and (est.montadoFase ~= "montado" or mont.dir or mont.v > 0.25)) then motivo = "moveu/atacou" end
		elseif not vidaLivre() then motivo = est.poder and "poder" or (est.montadoFase and "montou" or "andou/virou")
		elseif vida.cf and (modelo:GetPivot().Position - vida.cf.Position).Magnitude > 0.3 then motivo = "corpo movido" end
		if motivo then M.pararVida(0.2, motivo) end
		return
	end
	if not vidaLivre() then
		vida.desde = os.clock()
		if est.montadoFase then vida.perto = true; vida.ultAlerta = os.clock() end   -- quem acabou de descer nao e "alguem chegando"
		return
	end
	local agora_ = os.clock()
	if agora_ - (vida.visto or 0) < 0.5 then return end        -- confere 2x por segundo
	vida.visto = agora_
	local pos = modelo:GetPivot().Position; local s, f = medirAgua(pos)
	if s and s - f > 1 then
		if s - f >= C_.olhos and agora_ - vida.desde >= vida.prox + VIDA.agua_min - VIDA.espera_min then
			if FILHOTE then M.vidaTeste("FilhoteBrincar") else vidaSeq("Bramido", {{"Bramido", 0.5}}) end   -- 20/12: o filhote brinca na agua
		end
		return
	end
	local perto = false
	for _, pl in ipairs(game.Players:GetPlayers()) do
		local h = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
		if h and (h.Position - pos).Magnitude < VIDA.perto then perto = true end
	end
	if perto and not vida.perto and agora_ - vida.ultAlerta > VIDA.alerta_cada then
		vida.perto = true; vida.ultAlerta = agora_; vidaSeq("Alerta", {{"Alerta", 0.25}}); return
	end
	vida.perto = perto
	if agora_ - vida.desde >= vida.prox then
		vida.vez += 1
		if FILHOTE then                                       -- 20/12 vida do filhote: rabo, barriga, chamar o dono (se ele estiver por perto) e descanso
			local dono = game.Players:GetPlayerByUserId(modelo:GetAttribute("DonoUserId") or 0); local h = dono and dono.Character and dono.Character:FindFirstChild("HumanoidRootPart")
			local lista = {"FilhoteRabo", h and (h.Position - pos).Magnitude < 40 and "FilhoteChamar" or "Observar", "FilhoteRolar", "Observar", "Descanso"}
			M.vidaTeste(lista[(vida.vez - 1) % #lista + 1]); return
		end
		M.vidaTeste(vida.vez % 2 == 1 and "Observar" or "Descanso")
	end
end
function M.ligarVida()
	if vida.ligada then return end
	vida.ligada = true; vida.desde = os.clock()
	table.insert(M.cons, RS.Heartbeat:Connect(function() local ok, e = pcall(passoVida); if not ok and vida.erro ~= e then vida.erro = e; warn("[PoderesTeste] vida: " .. tostring(e)) end end))
	log("VIDA ligada (reacao a golpe e acoes de parado)")
end

-- ================================================================ 11/12 lote "Morte do crocodilo" (decisoes do usuario 11/12)
-- RPG_01 [OFICIAL]: vida zerada = incapacitado, volta ao refugio apos o combate. DO JOGADOR: cai, fica caido (ninguem ataca) ate
-- `fim_combate` s sem golpes nele nem no dono e some (volta ao refugio). MONTADO: o cavaleiro desce na hora, em pe ao lado. SELVAGEM:
-- o corpo fica `corpo_selvagem` s e some devagar. Na agua o corpo afunda. Sem loot (nao decidido). Teste: painel "Trazer de volta
-- curado". [PROVISORIO: tempos]. RETORNO: apagar este bloco e as linhas "11/12 lote Morte" (aqui e no IACrocodilo).
local MORTE = {fim_combate = 8, corpo_selvagem = 20, some_s = 3, afunda_s = 0.3, refugio = CFrame.new(-700, -150, -640),
	chamar_s = 60, vida_volta = 0.25, regen_s = 2, regen_espera = 5}   -- 12/12 lote "Roda e mochila": Chamar igual ao Lobo [PROVISORIO]
M.MORTE = MORTE
local function aguaFunda(pos) local s, f = medirAgua(pos); return s ~= nil and (s - f) >= C_.olhos, s, f end
local function partesVisiveis()
	local t = {}
	local sela = RAIZ:FindFirstChild("Crocodilo_Sela")
	for _, raiz in ipairs({modelo, sela}) do
		if raiz then for _, d in ipairs(raiz:GetDescendants()) do if d:IsA("BasePart") and d.Transparency < 1 then t[d] = d.Transparency end end end
	end
	return t
end
function M.combate(motivo)                                    -- golpe no crocodilo caido ou no dono: o combate continua
	if est.caido then est.caido.ult = os.clock() end
end
local function soltarCavaleiro()                              -- desce na hora, em pe ao lado (na agua: na superficie, nadando)
	local plr, lado = mont.plr, mont.lado or "E"
	local hrp = hrpDe(plr)
	desmontar("sem_vida", true)
	if not (hrp and hrp.Parent) then return end
	local cf = modelo:GetPivot(); local lx = modelo:GetExtentsSize().X / 2 + 2.5
	local p = cf.Position + cf.RightVector * (lado == "E" and -lx or lx)
	local _, s = aguaFunda(p); local g = chaoFirme(p); local y
	if s and (not g or s - g > 4) then y = s + 1 else y = (g or cf.Y) + 3 end
	-- o personagem e do cliente: so o servidor nao o move (teste 11/12: o cliente o devolvia ao lombo, mesmo ancorado). O servidor poe e
	-- avisa o cliente do cavaleiro, que se poe no mesmo ponto (MontariaCrocodilo_Cliente, "descer_ja")
	local alvo = CFrame.lookAt(Vector3.new(p.X, y, p.Z), Vector3.new(cf.X, y, cf.Z))
	hrp.Anchored = false; hrp.AssemblyLinearVelocity = Vector3.zero; hrp.CFrame = alvo
	if plr then remotoMont("Comando", "RemoteEvent"):FireClient(plr, "descer_ja", alvo) end
	log("SEM VIDA: %s desceu na hora pelo lado %s (%s)", plr and plr.Name or "?", lado, (s and (not g or s - g > 4)) and "na agua" or "no chao")
end
function M.cair(motivo)
	if est.caido or not modelo:IsDescendantOf(workspace) then return "ja caido" end
	local q = M.IA and M.IA.modo and M.IA.modo()
	local selv = q == "selvagem" or (q == nil and (modelo:GetAttribute("DonoUserId") or 0) == 0)
	local m0 = modelo
	local c = {em = os.clock(), ult = os.clock(), selvagem = selv, cf0 = modelo:GetPivot()}
	est.caido = c
	modelo:SetAttribute("Incapacitado", true); modelo:SetAttribute("VidaTeste", 0); modelo:SetAttribute("Defendendo", nil)
	log("SEM VIDA (%s): crocodilo %s cai incapacitado", tostring(motivo), selv and "SELVAGEM" or "do jogador")
	if M.IA then M.IA.suspender(36000, "sem_vida"); if M.IA.def then M.IA.def.inimigos = {}; M.IA.def.voltar = nil end end
	if est.poder then M.cancelar("sem_vida") end
	M.pararVida(0.2, "sem vida")
	if mont.fase == "montado" or mont.fase == "subindo" then soltarCavaleiro() end
	for _, d in ipairs(modelo:GetDescendants()) do if d:IsA("ProximityPrompt") then d.Enabled = false end end
	local agua = aguaFunda(modelo:GetPivot().Position); c.agua = agua; est.naAgua = agua
	modelo:SetAttribute("Queda", agua and "agua" or "terra")
	T.pararLoco(0.2)
	local f = T.tocar(agua and "Crocodilo_MorteAgua" or "Crocodilo_MorteTerra", 0.25, nil, 0.25); c.faixa = f
	task.spawn(function()                                     -- fica no ultimo quadro (o clipe nao volta a pose de pe)
		local t0 = os.clock()
		while est.caido == c and f.IsPlaying and (f.Length <= 0 or f.TimePosition < f.Length - 0.07) and os.clock() - t0 < 6 do RS.Heartbeat:Wait() end
		if est.caido == c and f.IsPlaying then f:AdjustSpeed(0) end
	end)
	task.spawn(function()
		local fadeEm, sumiu
		while est.caido == c do
			local dt = math.min(RS.Heartbeat:Wait(), 0.1); local agora_ = os.clock()
			if modelo ~= m0 then est.caido = nil; break end    -- crocodilo trocado pelo painel
			if c.agua and not sumiu and agora_ - c.em > 0.6 then   -- afunda devagar ate o fundo
				local cf = modelo:GetPivot(); local _, fu = medirAgua(cf.Position); local yMin = fu + C_.pivo * 0.5
				if cf.Y > yMin then est.mov = (est.mov or 0) + 1; BASE = cf - Vector3.new(0, math.min(MORTE.afunda_s * dt, cf.Y - yMin), 0); modelo:PivotTo(BASE) end
			end
			if not fadeEm then
				if (c.selvagem and agora_ - c.em >= MORTE.corpo_selvagem) or (not c.selvagem and (agora_ - c.ult >= MORTE.fim_combate or c.pedidoRefugio)) then   -- 12/12: Refugio na hora (roda)
					fadeEm = (c.pedidoRefugio and not c.selvagem) and (agora_ - MORTE.some_s) or agora_; c.partes = partesVisiveis()   -- pedido pela roda: some na hora (igual ao Lobo)
					log("SEM VIDA: %s -> some devagar (%.1f s caido)", c.selvagem and "corpo do selvagem" or "fim do combate", agora_ - c.em)
				end
			elseif not sumiu then
				local k = math.min(1, (agora_ - fadeEm) / MORTE.some_s)
				for p, t in pairs(c.partes) do if p.Parent then p.Transparency = t + (1 - t) * k end end
				if k >= 1 then
					sumiu = true; est.mov = (est.mov or 0) + 1; BASE = MORTE.refugio; modelo:PivotTo(MORTE.refugio)
					modelo:SetAttribute(c.selvagem and "Morto" or "NoRefugio", true)
					if not c.selvagem then modelo:SetAttribute("RefugioDesde", workspace:GetServerTimeNow()) end   -- 12/12: o cliente mostra a espera do Chamar
					log("SEM VIDA: %s", c.selvagem and "selvagem sumiu (corpo removido)" or "voltou ao refugio")
				end
			end
		end
	end)
	return "caiu"
end
function M.reviver(motivo, destino, fracVida)                -- (teste) traz de volta curado no lugar onde caiu; 12/12: Chamar passa destino e vida
	local c = est.caido; if not c then return "nao esta caido" end
	est.caido = nil
	if c.partes then for p, t in pairs(c.partes) do if p.Parent then p.Transparency = t end end end
	local base0 = destino or c.cf0
	local _, yw = base0:ToOrientation(); local cf = CFrame.new(base0.Position) * CFrame.Angles(0, yw, 0)
	local deep, s = aguaFunda(cf.Position)
	cf = deep and naAltura(cf, yEspreita(s)) or M.apoiado(cf)
	est.mov = (est.mov or 0) + 1; BASE = cf; modelo:PivotTo(cf); est.naAgua = deep
	for _, a in ipairs({"Incapacitado", "NoRefugio", "Morto", "Queda", "RefugioDesde"}) do modelo:SetAttribute(a, nil) end
	modelo:SetAttribute("VidaTeste", CFG.Escamas.vida * (fracVida or 1))
	for _, d in ipairs(modelo:GetDescendants()) do if d:IsA("ProximityPrompt") then d.Enabled = not CFG.Idade or CFG.Idade.montar end end
	T.tocar(M.clipeLivre(), 0.3, nil, 0.3)
	if M.IA then M.IA.retomar() end
	log("CURADO (%s): crocodilo de volta com %d%% da vida", motivo or "teste", math.floor((fracVida or 1) * 100 + 0.5))
	return "curado"
end

-- 12/12 lote "Roda e mochila do Crocodilo" (decisoes do usuario: igual ao Lobo). Refugio na hora: o dono manda o crocodilo CAIDO
-- (de jogador) para o refugio sem esperar os 8 s. Chamar: no refugio ha chamar_s s, volta ao lado do dono com vida_volta da vida,
-- que sobe regen_s/s depois de regen_espera s sem levar golpe. [PROVISORIO: tempos]. RETORNO: apagar este bloco e as linhas "12/12".
local function ehDono(plr) return plr and (modelo:GetAttribute("DonoUserId") or 0) == plr.UserId end
function M.refugioJa(plr)
	if not ehDono(plr) then return "recusado: nao e o dono" end
	local c = est.caido
	if not c or c.selvagem or modelo:GetAttribute("NoRefugio") then return "recusado: nao esta caido" end
	if c.pedidoRefugio then return "ja indo" end
	c.pedidoRefugio = true; return "vai ao refugio"
end
function M.chamar(plr)
	if not ehDono(plr) then return "recusado: nao e o dono" end
	if not modelo:GetAttribute("NoRefugio") then return "recusado: nao esta no refugio" end
	local desde = modelo:GetAttribute("RefugioDesde") or 0
	local falta = MORTE.chamar_s - (workspace:GetServerTimeNow() - desde)
	if falta > 0.05 then return string.format("recusado: espera (%.0f s)", falta) end
	local hrp, hum = hrpDe(plr); if not (hrp and hum and hum.Health > 0) then return "recusado: dono sem personagem" end
	local lado = hrp.CFrame.RightVector * (modelo:GetExtentsSize().X / 2 + 4)
	local p = hrp.Position + lado
	local r = M.reviver("chamado", CFrame.lookAt(p, p + hrp.CFrame.LookVector * Vector3.new(1, 0, 1)), est.caido and est.caido.vidaVolta or MORTE.vida_volta)
	if r ~= "curado" then return "recusado: " .. tostring(r) end
	M.regenerar(); return "voltou"
end
function M.regenerar()                                       -- 20/12: separado do Chamar (o crocodilo do jogador que volta ferido tambem recupera)
	local tok = {}; est.regen = tok
	task.spawn(function()                                     -- a vida sobe devagar; golpe recebido (vida caiu) reinicia a espera
		local ult, calmoDesde = modelo:GetAttribute("VidaTeste") or 0, os.clock()
		while est.regen == tok and modelo.Parent and not est.caido do
			local dt = math.min(RS.Heartbeat:Wait(), 0.2); local v = modelo:GetAttribute("VidaTeste") or 0
			if v < ult - 0.01 then calmoDesde = os.clock() end
			if os.clock() - calmoDesde >= MORTE.regen_espera and v < CFG.Escamas.vida then v = math.min(CFG.Escamas.vida, v + MORTE.regen_s * dt); modelo:SetAttribute("VidaTeste", v) end
			if v >= CFG.Escamas.vida then break end
			ult = v
		end
	end)
end

-- 10/12 lote "Mordida justa e crocodilo vivo": IA do crocodilo sem cavaleiro (modulo IACrocodilo). RETORNO: apagar este bloco.
function M.ligarIA()
	local mod = MODS:FindFirstChild("IACrocodilo"); if not mod or M.IA then return end
	local ok, e = pcall(function()
		require(mod)(M, {CFG = CFG, T = T, C_ = C_, E = E, est = est, log = log, fx = fx, medirAgua = medirAgua, yEspreita = yEspreita, ySubmerso = ySubmerso,
			profMinSub = profMinSub, naAltura = naAltura, centro = centro, alvoValido = alvoValido, olharPara = olharPara, apoioTerreno = apoioTerreno,
			alturaPivo = alturaPivo, iniciar = iniciar, tocarPar = tocarPar, raiz = RAIZ, moverPivo = function(cf, d) BASE = cf; moverPivo(cf, d) end,
			mover = function(cf) BASE = cf; modelo:PivotTo(cf) end, modelo = function() return modelo end,
			-- 11/12 lote "Depois do agarrao": montado, comer trava a locomocao como um poder de corpo (volta sozinha no fim)
			mont = function() return mont end, travarMont = function() T.pararLoco(0.35); mont.corpo = true; T.parcial = false; mont.v = 0; mont.anim = nil; BASE = modelo:GetPivot() end})
	end)
	if not ok then warn("[PoderesTeste] IA: " .. tostring(e)) end
end

-- 21/12 lote "Colisao e chacoalhao" (usuario: "caso o player suba em cima do crocodilo, adicione um extra onde ele chacoalha seu
-- corpo e o player cai"; "Selvagem e do jogador"; "Movimento por script"; "Cai com dano leve"): quem fica em pe sobre o corpo
-- (sem montar) por CHAC.espera s e derrubado: o corpo sacode de lado (giro no proprio eixo, sem clipe novo) e a pessoa cai para o
-- lado com dano leve (de crocodilo de jogador, so com PvP ligado). O dono nao e derrubado (pode montar). [PROVISORIO]
-- RETORNO: CHAC.ligado = false.
local CHAC = {ligado = true, espera = 1.2, dur = 0.9, giro = 24, voltas = 3, dano = 8, empurra = 3}
do
	local emCima = {}; local chacoalhando = false
	local raioP = RaycastParams.new(); raioP.FilterType = Enum.RaycastFilterType.Include
	local function derrubar(ch, cf0)
		local h = ch:FindFirstChild("HumanoidRootPart"); local hum = ch:FindFirstChildOfClass("Humanoid"); if not h or not hum then return end
		local lado = (h.Position - cf0.Position):Dot(cf0.RightVector) >= 0 and 1 or -1
		local ok, e = pcall(modelo.GetExtentsSize, modelo); local meia = ok and math.min(e.X, e.Z) / 2 or 3
		local destino = h.Position + M.empurraLivre(ch, cf0.RightVector * lado * (meia + CHAC.empurra) * 0.9)      -- 30/12
		ch:PivotTo(CFrame.new(destino) * (h.CFrame - h.CFrame.Position)); hum.Sit = false
		local dono = modelo:GetAttribute("DonoUserId") or 0
		if dono == 0 or workspace:GetAttribute("PvPAtivo") == true then ferir(ch, CHAC.dano, "Chacoalhao") end
		log("CHACOALHAO: %s caiu para o lado (dano %s)", ch.Name, (dono == 0 or workspace:GetAttribute("PvPAtivo") == true) and tostring(CHAC.dano) or "0, PvP desligado")
	end
	local function chacoalhar(lista)
		chacoalhando = true
		if M.IA then M.IA.suspender(CHAC.dur + 1.5, "chacoalhao") end
		local cf0 = modelo:GetPivot(); est.mov = (est.mov or 0) + 1
		local t0 = os.clock(); local jogou = false
		log("CHACOALHAO: sacode o corpo (%d em cima)", #lista)
		while os.clock() - t0 < CHAC.dur and modelo:IsDescendantOf(workspace) do
			local u = (os.clock() - t0) / CHAC.dur
			girarSeguro(cf0 * CFrame.Angles(0, 0, math.sin(u * math.pi * 2 * CHAC.voltas) * math.rad(CHAC.giro) * (1 - u * 0.6)))   -- 22/12: era PivotTo
			if not jogou and u > 0.3 then jogou = true; for _, ch in ipairs(lista) do if ch.Parent then derrubar(ch, cf0) end end end
			RS.Heartbeat:Wait()
		end
		if modelo:IsDescendantOf(workspace) then modelo:PivotTo(cf0); BASE = cf0 end
		chacoalhando = false
	end
	task.spawn(function()
		while true do
			task.wait(0.2)
			if not modelo:IsDescendantOf(game) then break end
			if not CHAC.ligado or chacoalhando or est.caido or est.poder or montado() or modelo:GetAttribute("Incapacitado") or not modelo:IsDescendantOf(workspace) then table.clear(emCima); continue end
			raioP.FilterDescendantsInstances = {modelo}
			local agora_ = os.clock(); local prontos = {}; local dono = modelo:GetAttribute("DonoUserId") or 0; local pc = modelo:GetPivot().Position
			for _, p in ipairs(Players_A:GetPlayers()) do
				local ch = p.Character; local h = ch and ch:FindFirstChild("HumanoidRootPart"); local hum = ch and ch:FindFirstChildOfClass("Humanoid")
				local sobre = false
				if h and hum and hum.Health > 0 and not hum.SeatPart and p.UserId ~= dono and ((h.Position - pc) * Vector3.new(1, 0, 1)).Magnitude < 25 then
					sobre = workspace:Raycast(h.Position, Vector3.new(0, -(hum.HipHeight + h.Size.Y / 2 + 1.5), 0), raioP) ~= nil
				end
				if sobre then emCima[ch] = emCima[ch] or agora_; if agora_ - emCima[ch] >= CHAC.espera then table.insert(prontos, ch) end
				elseif ch then emCima[ch] = nil end
			end
			if #prontos > 0 then table.clear(emCima); chacoalhar(prontos) end
		end
	end)
end

-- 20/12 lote "Crocodilo completo": crocodilo de jogador que sai e volta. noRefugio = ja nasce guardado (o Chamar traz); encerrar = para tudo.
function M.noRefugio(desde, vidaVolta)
	if est.caido then return end
	est.caido = {em = os.clock(), ult = os.clock(), selvagem = false, cf0 = modelo:GetPivot(), vidaVolta = vidaVolta}
	modelo:SetAttribute("Incapacitado", true); modelo:SetAttribute("VidaTeste", 0)
	if M.IA then M.IA.suspender(36000, "refugio") end
	for _, d in ipairs(modelo:GetDescendants()) do if d:IsA("ProximityPrompt") then d.Enabled = false end end
	est.mov = (est.mov or 0) + 1; BASE = MORTE.refugio; modelo:PivotTo(MORTE.refugio)
	modelo:SetAttribute("NoRefugio", true); modelo:SetAttribute("RefugioDesde", desde or workspace:GetServerTimeNow())
end
function M.emergiuHa() return est.emergiuEm and os.clock() - est.emergiuEm or math.huge end
function M.encerrar()
	if M.fim then return end
	if est.poder then pcall(M.cancelar, "encerrado") end
	if M.IA then pcall(M.IA.suspender, 1e6, "encerrado") end
	M.fim = true; est.caido = nil; est.regen = nil; est.gen += 1; limparCons()
	for _, c in ipairs(M.cons) do c:Disconnect() end; table.clear(M.cons)
end

-- 20/12 lote "Crescer devagar" (usuario: "quero que em todas as fases ele va crescendo devagar"): muda o tamanho do corpo sem
-- trocar de corpo. novo = tamanho real (Adulto 1). Corpo e sela crescem em volta do pivo, as patas continuam no chao, e as medidas do
-- corpo que a idade pos (IdadeCrocodilo.ajustar, boca, patas, passadas) acompanham por k. Tempos, alcances, dano e velocidades de
-- jogo nao mudam aqui (mudam na troca de idade). Quem chama confere se ele esta tranquilo. RETORNO: nao chamar (CrocodiloJogador).
M.escala = CFG.Idade and CFG.Idade.S or 1
function M.reescalar(novo)
	local k = novo / M.escala
	if math.abs(k - 1) < 1e-5 or not modelo.Parent then return false end
	local piv = modelo:GetPivot(); local pivoAntes = C_.pivo
	local sela = RAIZ:FindFirstChild("Crocodilo_Sela"); local rel, juntas = nil, {}
	if sela then
		rel = piv:ToObjectSpace(sela:GetPivot())
		for _, w in ipairs(RAIZ:GetDescendants()) do if w:IsA("WeldConstraint") and w.Enabled and (w:IsDescendantOf(sela) or (w.Part1 and w.Part1:IsDescendantOf(sela))) then w.Enabled = false; table.insert(juntas, w) end end
	end
	modelo:ScaleTo(modelo:GetScale() * k)
	local novoPiv = piv + piv.UpVector * (pivoAntes * (k - 1))   -- as patas ficam onde estavam
	modelo:PivotTo(novoPiv)
	BASE = BASE + BASE.UpVector * (pivoAntes * (k - 1))         -- o repouso guardado tambem (o fim de um golpe volta a ele)
	if sela then sela:ScaleTo(sela:GetScale() * k); sela:PivotTo(novoPiv * CFrame.new(rel.Position * k) * rel.Rotation) end
	for _, w in ipairs(juntas) do w.Enabled = true end
	local function mul(t, ks) if t then for _, x in ipairs(ks) do if type(t[x]) == "number" then t[x] *= k end end end end
	mul(C_, {"pivo", "olhos", "topo", "cabeca", "ponta_bote"})
	local A = CFG.Agarrao; mul(A, {"ponta", "altura_lado", "profundidade_agua"}); mul(A.arrasto, {"vel_clipe"})
	mul(CFG.Submersao, {"pega_frente", "olhar_frente"}); mul(CFG.GiroEmboscada, {"centro_frente"})
	mul(CFG.Cauda, {"giro_frente", "raio", "largura", "empurrao", "empurrao_agua", "empurrao_terra", "onda_agua", "onda_terra", "onda_empurrao_agua", "onda_empurrao_terra"})
	mul(MC, {"vel_andar_clipe", "vel_corrida_clipe"})
	local ID = CFG.Idade
	if ID then mul(ID, {"S", "boca", "bitola", "mand", "focinho"}) else ESC *= k end
	for _, p in ipairs(PATAS) do p[1] *= k; p[2] *= k end   -- (na idade, PATAS e a propria tabela CFG.Idade.patas)
	if ID and ID.patas ~= PATAS then for _, p in ipairs(ID.patas) do p[1] *= k; p[2] *= k end end
	Z_FRENTE, Z_TRAS = PATAS[1][2], PATAS[3][2]; PIVO_BITOLA *= k
	for i, v in ipairs(D_BOCA) do D_BOCA[i] = v * k end
	for i, v in ipairs(M.SOLAS) do M.SOLAS[i] = v * k end
	for _, p in pairs(PASSAGENS) do p.v0 *= k; p.v1 *= k end
	E.reescalar(k)
	M.escala = novo
	modelo:SetAttribute("Escala", math.abs(novo - 1) > 1e-4 and novo or nil)
	if not ID or ID.montar then                                -- caminho do cavaleiro (so quem monta): dorso a 3,67 do pivo
		local e = modelo:GetAttribute("CavEscala"); if typeof(e) ~= "Vector3" then e = Vector3.new(1, 0, 1) end
		local ce = Vector3.new(e.X * k, (3.67 + e.Y) * k - 3.67, e.Z * k)
		modelo:SetAttribute("CavEscala", (math.abs(ce.X - 1) > 1e-4 or math.abs(ce.Y) > 1e-4) and ce or nil)
	end
	if M.IA and M.IA.escala then M.IA.escala(M.escala) end
	return true
end

function M.estado() return {poder = est.poder, fase = est.fase, alvo = est.alvo and est.alvo.Name or nil, naAgua = est.naAgua} end
return M
