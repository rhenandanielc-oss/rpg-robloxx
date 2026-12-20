-- SkinsCrocodilo_Servidor (ServerScriptService) — 17/12/2026 lote "Skins do Crocodilo" [PROVISORIO]
-- Aparencias do crocodilo DO JOGADOR. So visual, sem vantagem: troca so a SurfaceAppearance do Crocodilo_Corpo.
--   * Banca "Aparencias do Crocodilo" (montada aqui) -> segurar E abre o painel (RemoteEvent Abrir).
--   * Pedido (RemoteFunction): "estado" | "comprar" | "usar". O servidor confere tudo: skin existe, jogador perto da banca,
--     posse antes de usar e intervalo entre pedidos. O cliente so mostra.
--   * 20/12: "comprar" = liberar SEM a missao, so com CFG.compraTeste E no place de teste (CFG.placeTeste); no jogo o servidor recusa.
--   * A banca nasce no marcador (peca CFG.banca.marcador no workspace). Sem marcador nem pos: sem banca, o resto funciona.
--   * Posse, escolha e progresso das missoes: dados do jogador (CrocodiloJogador/CrocodiloDados).
--   * Vale para o crocodilo cujo DonoUserId = jogador (o mesmo modelo volta do Refugio/Chamar, entao a skin continua).
--     Selvagens (DonoUserId 0 ou sem dono) ficam sempre na aparencia original.
-- RETORNO: apagar este script, ReplicatedStorage.SkinsCrocodilo, ServerStorage.SkinsCrocodilo_Aparencias,
--          StarterPlayerScripts.SkinsCrocodilo_Cliente e workspace.Banca_AparenciasCrocodilo.

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")

local pasta = RS:WaitForChild("SkinsCrocodilo")
local CFG = require(pasta:WaitForChild("Config"))
local APAR = SS:WaitForChild("SkinsCrocodilo_Aparencias")
local Pedido = pasta:WaitForChild("Pedido")
local Abrir = pasta:WaitForChild("Abrir")

local porId = {}
for _, s in ipairs(CFG.skins) do porId[s.id] = s end
local COMPRA = (CFG.compraTeste == true and game.PlaceId == CFG.placeTeste) and "teste" or "em_breve"
local function log(f, ...) print("[SkinsCrocodilo] " .. string.format(f, ...)) end

local ultPedido = {}                               -- [userId]
-- 20/12 lote "Crocodilo completo" (decisao do usuario): as aparencias saem por MISSAO. Posse, escolha e progresso ficam nos dados do
-- jogador (ServerStorage.CrocodiloJogador), que seguem com ele; a compra (459) saiu. compraTeste = botao "Liberar (teste)" SO no place de teste.
local J = require(SS:WaitForChild("CrocodiloJogador"))
local function posseDe(uid) local d = J.dados(uid); return d and d.skins or {base = true} end
local function escolhaDe(uid) local d = J.dados(uid); return d and d.skins[d.escolha] and porId[d.escolha] and d.escolha or "base" end
local crocs = {}                                  -- [Model] = true (modelos com Crocodilo_Corpo)

do local c = APAR:Clone(); c.Name = "Aparencias"; c.Parent = pasta end   -- 18/12: copia para os clientes aquecerem as texturas perto da banca

-- ---------- aplicar no modelo ----------
local function skinDoModelo(m)
	local uid = m:GetAttribute("DonoUserId")
	if typeof(uid) ~= "number" or uid == 0 then return "base" end   -- 0 = selvagem (no teste local os jogadores tem id negativo)
	return escolhaDe(uid)
end

local function aplicar(m)
	local corpo = m:FindFirstChild("Crocodilo_Corpo"); if not corpo then return end
	local id = skinDoModelo(m)
	local velha = corpo:FindFirstChildOfClass("SurfaceAppearance")
	if velha and (velha:GetAttribute("Skin") or "base") == id then m:SetAttribute("Skin", id); return end
	local molde = APAR:FindFirstChild(id)
	if id == "base" and (m:GetAttribute("CorpoIdade") or "Adulto") ~= "Adulto" then   -- 20/12 lote "Idades no jogo": a cor natural e a da propria idade (Crescer devagar: o Adulto crescido tem Escala e continua Adulto)
		local f = SS:FindFirstChild("CrocodiloIdades"); f = f and f:FindFirstChild(m:GetAttribute("CorpoIdade") or ""); molde = f and f.Crocodilo_Primordial.Crocodilo_Corpo:FindFirstChildOfClass("SurfaceAppearance") or molde
	end
	if not molde then log("sem molde %s", id); return end
	local nova = molde:Clone(); nova.Name = "SurfaceAppearance"; nova:SetAttribute("Skin", id)
	nova.Parent = corpo
	if velha then velha:Destroy() end
	m:SetAttribute("Skin", id)
	log("%s -> %s", m:GetFullName(), id)
end

local function registrar(m)
	if crocs[m] or not m:IsA("Model") or not m:FindFirstChild("Crocodilo_Corpo") then return end
	crocs[m] = true
	if not pasta:FindFirstChild("CorpoAmostra") then            -- 18/12: malha para o aquecimento das texturas (o cliente nao procura no mapa todo)
		local a = m.Crocodilo_Corpo:Clone(); a:ClearAllChildren(); a.Name = "CorpoAmostra"; a.Anchored = true; a.Parent = pasta
	end
	m:GetAttributeChangedSignal("DonoUserId"):Connect(function() aplicar(m) end)
	m.AncestryChanged:Connect(function() if not m:IsDescendantOf(game) then crocs[m] = nil end end)
	aplicar(m)
end

for _, d in ipairs(workspace:GetDescendants()) do if d.Name == "Crocodilo_Corpo" and d.Parent then registrar(d.Parent) end end
workspace.DescendantAdded:Connect(function(d) if d.Name == "Crocodilo_Corpo" and d.Parent then task.defer(registrar, d.Parent) end end)

local function aplicarDoJogador(uid)
	local n = 0
	for m in pairs(crocs) do if m:GetAttribute("DonoUserId") == uid then aplicar(m); n += 1 end end
	return n
end

-- ---------- banca ----------
local rpChao = RaycastParams.new(); rpChao.FilterType = Enum.RaycastFilterType.Exclude
local marcador
local function chaoEm(x, z, deY, fundo)
	local ex = {}; for _, p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(ex, p.Character) end end
	for m in pairs(crocs) do table.insert(ex, m) end
	if marcador then table.insert(ex, marcador) end
	rpChao.FilterDescendantsInstances = ex
	local r = workspace:Raycast(Vector3.new(x, deY or 200, z), Vector3.new(0, -(fundo or 400), 0), rpChao)
	return r and r.Position.Y
end

local banca, centroBanca
local function parte(nome, tam, cf, cor, mat, forma)
	local p = Instance.new(forma == "cunha" and "WedgePart" or "Part"); p.Name = nome; p.Size = tam; p.CFrame = cf
	if forma == "cilindro" then p.Shape = Enum.PartType.Cylinder end
	p.Color = cor; p.Material = mat or Enum.Material.Wood; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth; p.Parent = banca
	return p
end

local function lugarDaBanca()
	local b = CFG.banca
	if marcador then
		local cf = marcador.CFrame; local f = cf.LookVector * Vector3.new(1, 0, 1)
		f = f.Magnitude > 0.05 and f.Unit or Vector3.new(0, 0, -1)          -- marcador deitado: frente padrao
		-- o chao logo abaixo do marcador (nao a copa ou o telhado por cima); sem chao ate 30 studs, a base do proprio marcador
		local y = chaoEm(cf.X, cf.Z, cf.Y + 1, 31) or cf.Y - marcador.Size.Y / 2
		local p = Vector3.new(cf.X, y, cf.Z); return CFrame.lookAt(p, p + f)
	elseif b.pos and b.olhar then
		local y = chaoEm(b.pos.X, b.pos.Z) or 0
		return CFrame.lookAt(Vector3.new(b.pos.X, y, b.pos.Z), Vector3.new(b.olhar.X, y, b.olhar.Z))
	end
end

local function montarBanca()
	if banca then return end
	local b = CFG.banca; local base = lugarDaBanca()
	if not base then log("sem marcador %s: sem banca", tostring(b.marcador)); return end
	banca = Instance.new("Model"); banca.Name = "Banca_AparenciasCrocodilo"
	local madeira, escura = Color3.fromRGB(92, 70, 46), Color3.fromRGB(52, 40, 28)
	local tampo = parte("Tampo", Vector3.new(6.4, 0.35, 2.4), base * CFrame.new(0, 3.1, 0), madeira, Enum.Material.WoodPlanks)
	tampo.CanCollide = true; tampo.CanQuery = true
	parte("Frente", Vector3.new(6.2, 2.9, 0.25), base * CFrame.new(0, 1.5, -1.05), escura, Enum.Material.WoodPlanks).CanCollide = true
	for _, sx in ipairs({-1, 1}) do
		parte("Poste", Vector3.new(0.4, 7.6, 0.4), base * CFrame.new(sx * 3.0, 3.8, 1.0), escura)
	end
	parte("Trave", Vector3.new(6.6, 0.35, 0.35), base * CFrame.new(0, 7.4, 1.0), escura)
	-- tecidos pendurados, cada um com as cores de uma aparencia (o jogador ve as opcoes de longe)
	for i, s in ipairs(CFG.skins) do
		local x = (i - (#CFG.skins + 1) / 2) * 6 / #CFG.skins; local lg = 4.8 / #CFG.skins
		local matF = s.lendaria and Enum.Material.Neon or Enum.Material.Fabric      -- 18/12: faixas da lendaria brilham
		parte("Tecido_" .. s.id, Vector3.new(lg, 2.6, 0.08), base * CFrame.new(x, 5.9, 1.0), s.cores[1], Enum.Material.Fabric)
		parte("Faixa_" .. s.id, Vector3.new(lg + 0.02, 0.35, 0.1), base * CFrame.new(x, 5.2, 1.0), s.cores[2], matF)
		parte("Faixa2_" .. s.id, Vector3.new(lg + 0.02, 0.25, 0.1), base * CFrame.new(x, 6.4, 1.0), s.cores[2], matF)
	end
	-- placa com a silhueta de um focinho (cunhas), em cima
	parte("Placa", Vector3.new(3.4, 1.1, 0.2), base * CFrame.new(0, 8.15, 1.0), madeira, Enum.Material.WoodPlanks)
	parte("Focinho", Vector3.new(0.12, 0.45, 1.6), base * CFrame.new(0, 8.15, 0.86) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(58, 52, 28), Enum.Material.SmoothPlastic, "cunha")
	centroBanca = base * CFrame.new(0, 3.3, 0)
	banca.PrimaryPart = tampo
	local pp = Instance.new("ProximityPrompt"); pp.Name = "VerAparencias"; pp.ActionText = "Ver aparências"
	pp.ObjectText = "Aparências do Crocodilo"; pp.HoldDuration = b.segurar; pp.MaxActivationDistance = b.dist
	pp.RequiresLineOfSight = false; pp.Parent = tampo
	pp.Triggered:Connect(function(plr) Abrir:FireClient(plr) end)
	banca.Parent = workspace
	log("banca em %s", tostring(base.Position))
end

local function perto(plr)
	local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
	return hrp and centroBanca and (hrp.Position - centroBanca.Position).Magnitude <= CFG.banca.dist + 6
end

-- ---------- pedidos ----------
local function estado(plr, msg, ok)
	local uid = plr.UserId; local p = posseDe(uid); local prog = {}
	for _, s in ipairs(CFG.skins) do if not p[s.id] then prog[s.id] = J.progresso(uid, s.id) end end
	local temCroc = false
	for m in pairs(crocs) do if m:GetAttribute("DonoUserId") == uid then temCroc = true end end
	return {ok = ok ~= false, msg = msg, posse = table.clone(p), compra = COMPRA, progresso = prog, uso = escolhaDe(uid), temCroc = temCroc}
end

Pedido.OnServerInvoke = function(plr, acao, id)
	local uid = plr.UserId
	local agora = os.clock()
	if agora - (ultPedido[uid] or -9) < 0.25 then return estado(plr, "Espere um pouco.", false) end
	ultPedido[uid] = agora
	local d = J.dados(uid); if not d then return estado(plr, "Seus dados ainda não carregaram.", false) end
	if acao == "estado" then return estado(plr) end
	if typeof(acao) ~= "string" or typeof(id) ~= "string" or not porId[id] then
		log("RECUSADO %s: pedido invalido (%s, %s)", plr.Name, tostring(acao), tostring(id)); return estado(plr, "Pedido inválido.", false)
	end
	if not perto(plr) then log("RECUSADO %s: %s %s longe da banca", plr.Name, acao, id); return estado(plr, "Chegue perto da banca.", false) end
	if acao == "comprar" then
		if d.skins[id] then return estado(plr, "Você já tem essa aparência.", false) end
		if COMPRA ~= "teste" then log("RECUSADO %s: %s sem a missao", plr.Name, id); return estado(plr, "Complete a missão para liberar esta aparência.", false) end
		d.skins[id] = true; J.mudou(uid)             -- liberada SO no place de teste, sem fazer a missao
		log("LIBERADA NO TESTE %s: %s", plr.Name, id)
		return estado(plr, porId[id].nome .. " liberada (teste).")
	elseif acao == "usar" then
		if not d.skins[id] then log("RECUSADO %s: usar %s sem ter", plr.Name, id); return estado(plr, "Você ainda não tem essa aparência.", false) end
		d.escolha = id; J.mudou(uid)
		local n = aplicarDoJogador(uid)
		log("USAR %s: %s (%d crocodilo(s))", plr.Name, id, n)
		return estado(plr, n > 0 and (porId[id].nome .. " no seu crocodilo.") or (porId[id].nome .. " escolhida: aparece quando você tiver um crocodilo."))
	end
	log("RECUSADO %s: acao %s", plr.Name, tostring(acao)); return estado(plr, "Pedido inválido.", false)
end

Players.PlayerRemoving:Connect(function(plr)
	ultPedido[plr.UserId] = nil
end)
J.Mudou.Event:Connect(aplicarDoJogador)           -- dados carregaram, aparencia trocada ou crocodilo novo no mundo

local function usarMarcador(d)
	if banca or marcador or not d:IsA("BasePart") then return end
	marcador = d; d.Transparency = 1; d.CanCollide = false; d.CanQuery = false; d.CanTouch = false; d.Anchored = true
	montarBanca()
end
if CFG.banca.marcador then
	local l = {}
	for _, d in ipairs(workspace:GetDescendants()) do if d.Name == CFG.banca.marcador and d:IsA("BasePart") then table.insert(l, d) end end
	if #l > 1 then warn("[SkinsCrocodilo] " .. #l .. " marcadores; so o primeiro vira banca") end
	if l[1] then usarMarcador(l[1]) end
end
if not banca then
	montarBanca()
	if not banca and CFG.banca.marcador then                  -- mapa montado depois do inicio: a banca nasce quando o marcador chegar
		workspace.DescendantAdded:Connect(function(d) if d.Name == CFG.banca.marcador then task.defer(usarMarcador, d) end end)
	end
end
log("pronto: %d aparencias, compra %s", #CFG.skins, COMPRA)
