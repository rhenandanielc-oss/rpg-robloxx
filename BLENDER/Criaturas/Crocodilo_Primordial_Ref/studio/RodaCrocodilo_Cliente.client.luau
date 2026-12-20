-- RodaCrocodilo_Cliente (LocalScript em StarterPlayerScripts) — 12/12/2026 lote "Roda e mochila do Crocodilo" (decisoes do usuario:
-- igual ao Lobo Ancestral). Usa os modulos comuns ReplicatedStorage.Comum.MenuRodaAnimal e .PainelMeusAnimais (sem mudar o codigo deles).
--   * o DONO a pe toca/clica no corpo do proprio crocodilo (ate 12 studs, onde o Montar tambem aceita) e abre a roda:
--       de pe  = Montar / Descansar (Levantar) / Fechar
--       caido  = Refugio (na hora) / Pocao (apagada, sem reacao: ainda nao existe pocao) / Fechar
--       no refugio a roda nao abre (o Chamar fica na mochila).
--   * mochila de animais (pata no canto): o crocodilo e o Guardiao; lugar, estado e Chamar (anel sem texto; 60 s [PROVISORIO]).
--   * na tela do dono saem o aviso "Montar" da sela e o botao DESCANSAR (a tecla H continua no PC, no MontariaCrocodilo_Cliente).
--   * a roda nao decide regra: cada acao manda um pedido; o servidor do crocodilo (PoderesTeste) valida dono, estado e espera.
-- Icones: studio/icones_roda (ASSETS.txt), tema "crocodilo" do gerador comum. RETORNO: apagar este script e a linha "12/12 roda"
-- do MontariaCrocodilo_Cliente.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local eu = Players.LocalPlayer

local ICONE = {sela = "rbxassetid://135292919831543", lua = "rbxassetid://128124033890085", fogueira = "rbxassetid://110631144882884",
	frasco = "rbxassetid://90179128746995", fechar = "rbxassetid://132317256192047", placa = "rbxassetid://70398523089575"}
local MENU_DIST, PERTO_DIST, CHAMAR_SEG = 12, 40, 60                   -- igual ao raio do Montar; "Com voce" ate 40 studs; espera do Chamar [PROVISORIO]

local Comum = RS:WaitForChild("Comum", 60); if not Comum then warn("[RodaCrocodilo] sem ReplicatedStorage.Comum"); return end
local Roda = require(Comum:WaitForChild("MenuRodaAnimal"))
local Painel = require(Comum:WaitForChild("PainelMeusAnimais"))
-- 20/12 um crocodilo por jogador: procura o MEU no mapa (pasta com DonoUserId = eu); sem ele, o de teste, como antes
local function minhaPasta()
	local f = workspace:FindFirstChild("Fauna_CrocodiloPrimordial"); local r = f and f:FindFirstChild("Crocodilo_J" .. eu.UserId)
	if r then return r, r end
	local t = workspace:FindFirstChild("Teste_Crocodilo"); return t, RS
end
local function meuCroc()
	local pasta = minhaPasta(); local m = pasta and pasta:FindFirstChild("Crocodilo_Primordial")
	if m and m:GetAttribute("DonoUserId") == eu.UserId then return m end
	return nil
end
local aoResponder
local ouvindo = {}
local function cmdAtual()                                              -- os pedidos deste crocodilo
	local _, onde = minhaPasta(); local p = onde and onde:FindFirstChild("Crocodilo_Montaria"); local c = p and p:FindFirstChild("Comando")
	if c and not ouvindo[c] then ouvindo[c] = true; c.OnClientEvent:Connect(function(...) aoResponder(...) end) end
	return c
end
local function estadoCroc(m)
	if m:GetAttribute("NoRefugio") then return nil end
	if m:GetAttribute("Incapacitado") then return "caido" end
	return "pe"
end
local function aPe(m) local f = m:GetAttribute("FaseMontaria"); return f == nil or f == "livre" or f == "" end
local function distH(m)
	local hrp = eu.Character and eu.Character:FindFirstChild("HumanoidRootPart"); if not hrp then return math.huge end
	return ((hrp.Position - m:GetPivot().Position) * Vector3.new(1, 0, 1)).Magnitude
end
local function pedir(acao) local c = cmdAtual(); if c then c:FireServer(acao) end end
local function faltaChamar(m) return CHAMAR_SEG - (workspace:GetServerTimeNow() - (m:GetAttribute("RefugioDesde") or 0)) end

local gui = Instance.new("ScreenGui"); gui.Name = "RodaCrocodilo"; gui.ResetOnSpawn = false; gui.DisplayOrder = 6
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.Parent = eu:WaitForChild("PlayerGui")
local aviso = Instance.new("TextLabel"); aviso.Name = "Recusa"; aviso.AnchorPoint = Vector2.new(0.5, 0); aviso.Position = UDim2.new(0.5, 0, 0, 64)
aviso.Size = UDim2.fromOffset(320, 22); aviso.BackgroundTransparency = 1; aviso.Font = Enum.Font.Fantasy; aviso.TextSize = 15; aviso.Text = ""
aviso.TextColor3 = Color3.fromRGB(255, 150, 120); aviso.TextStrokeTransparency = 0.4; aviso.ZIndex = 10; aviso.Parent = gui
local nAviso = 0
aoResponder = function(tipo, r)                -- so recusa da roda aparece (e some em 2 s); sucesso nao mostra nada
	if tipo ~= "refugio" or not tostring(r):find("^recusado") then return end
	nAviso += 1; local meu = nAviso; aviso.Text = tostring(r):gsub("^recusado: ", ""):gsub("^%l", string.upper)
	task.delay(2, function() if nAviso == meu then aviso.Text = "" end end)
end

Roda.novo({
	gui = gui, nome = "MenuCrocodilo", atributoAberto = "MenuCrocodiloAberto",
	tema = {placa = ICONE.placa, corNome = Color3.fromRGB(226, 220, 168)},
	modelo = meuCroc,
	estado = estadoCroc,
	podeAbrir = function(m) return aPe(m) and distH(m) <= MENU_DIST and estadoCroc(m) ~= nil end,
	porQuadro = function(m)                                              -- o aviso "Montar" da sela fica desligado na tela do dono
		local sela = m and m:FindFirstChild("Assento_Sela"); local sp = sela and sela:FindFirstChildOfClass("ProximityPrompt")
		if sp and sp.Enabled then sp.Enabled = false end
	end,
	acoes = {
		{nome = "Btn_Montar", icone = ICONE.sela, rotulo = "Montar",
			visivel = function(m, e) return e == "pe" and not m:GetAttribute("Submerso") and m:GetAttribute("PodeMontar") ~= false end,
			acao = function() pedir("montar") end},
		{nome = "Btn_Descansar", icone = ICONE.lua, rotulo = function(m) return m and m:GetAttribute("AcaoVida") == "Descansando" and "Levantar" or "Descansar" end,
			visivel = function(_, e) return e == "pe" end,
			acao = function() pedir("descansar") end},
		{nome = "Btn_Refugio", icone = ICONE.fogueira, rotulo = "Refúgio",
			visivel = function(_, e) return e == "caido" end,
			acao = function() pedir("refugio") end},
		{nome = "Btn_Pocao", icone = ICONE.frasco, rotulo = "Poção", manterAberta = true,
			visivel = function(_, e) return e == "caido" end, apagado = function() return true end,   -- apagada e sem reacao ate existir pocao
			acao = function() end},
		{nome = "Btn_Fechar", icone = ICONE.fechar, rotulo = "Fechar",
			visivel = function() return true end, acao = function() end},
	},
})

local function textoIdade(m)                                           -- 20/12 lote "Idades no jogo": igual ao Lobo ("Filhote (2h)")
	local n = m:GetAttribute("IdadeNome"); if not n then return nil end
	local p = m:GetAttribute("ProximaIdadeEm"); if not p or n == "Adulto" then return n end
	local s = math.max(0, p - os.time()); local h, mi = s // 3600, math.ceil(s % 3600 / 60)
	return (n == "Pré-adulto" and "Pré-ad." or n) .. " (" .. (h >= 1 and string.format("%dh", h) or string.format("%dmin", mi)) .. ")"
end
local DEF_MOCHILA = {
	id = "CrocodiloPrimordial", nome = "Crocodilo Primordial", ordem = 2,
	espaco = "guardiao",                                             -- animal de combate (decisao do lote)
	modelo = meuCroc,
	lugar = function(m)
		if m:GetAttribute("NoRefugio") then return "refugio" end
		if not aPe(m) then return "comigo" end
		return distH(m) <= PERTO_DIST and "comigo" or "mundo"         -- 40 studs [PROVISORIO], igual ao Lobo
	end,
	estado = function(m)
		if m:GetAttribute("NoRefugio") then return textoIdade(m) end
		if m:GetAttribute("Incapacitado") then return "Caído" end
		if m:GetAttribute("AcaoVida") == "Descansando" then return "Descansando" end
		return textoIdade(m)
	end,
	chamar = {
		visivel = function(m) return m:GetAttribute("NoRefugio") == true end,
		progresso = function(m) return math.clamp(1 - math.max(0, faltaChamar(m)) / CHAMAR_SEG, 0, 1) end,
		acao = function() pedir("chamar") end,
	},
}
-- o cartao so existe para o DONO (neste place ha um crocodilo so): entra quando o crocodilo vira seu e sai se deixar de ser.
-- Crocodilo fora do alcance (streaming) = nao sabe; o cartao fica como esta.
local cartao = nil
local function ehDono()
	local pasta = minhaPasta(); if not pasta then return false end   -- 20/12: sem pasta minha = nao tenho crocodilo
	local m = pasta:FindFirstChild("Crocodilo_Primordial"); if not m then return nil end
	return m:GetAttribute("DonoUserId") == eu.UserId
end
task.spawn(function()
	while gui.Parent do
		local d = ehDono()
		if d == true and not cartao then cartao = Painel.registrar(DEF_MOCHILA)
		elseif d == false and cartao then cartao:remover(); cartao = nil end
		task.wait(1)
	end
end)
