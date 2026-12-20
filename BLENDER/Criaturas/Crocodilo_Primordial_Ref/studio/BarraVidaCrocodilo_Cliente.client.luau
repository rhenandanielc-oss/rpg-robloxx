-- BarraVidaCrocodilo_Cliente (StarterPlayerScripts) — 15/12/2026 lote "Jogador fere o crocodilo" [PROVISORIO]
-- Decisao do usuario: barra de vida pequena sobre o crocodilo SO enquanto ele esta em luta (aparece no golpe e some
-- `mostra_s` depois do ultimo). So visual, no cliente; a vida vem do atributo VidaTeste do servidor.
-- RETORNO: apagar este script.

local CS = game:GetService("CollectionService")
local RS = game:GetService("RunService")
local eu = game:GetService("Players").LocalPlayer
local pg = eu:WaitForChild("PlayerGui")

local B = {mostra_s = 8, vida_max = 950, largura = 6, altura = 0.55, acima = 4, longe = 90}
local barras = {}                                            -- [modelo] = {gui, cheio, ate, v0}

local function criar(m)
	local cab = m:FindFirstChild("Cabeca", true)
	if not cab then return nil end
	local g = Instance.new("BillboardGui"); g.Name = "BarraVidaCroc"; g.Adornee = cab
	g.Size = UDim2.new(B.largura, 0, B.altura, 0); g.StudsOffsetWorldSpace = Vector3.new(0, B.acima, 0)
	local function porTamanho()                              -- 20/12 lote "Idades no jogo": perto da cabeca dos pequenos (Crescer devagar: acompanha)
		local S = math.min(1, m:GetAttribute("Escala") or 1)
		g.StudsOffsetWorldSpace = Vector3.new(0, B.acima * math.max(0.35, S), 0); g.Size = UDim2.new(B.largura * math.max(0.5, S), 0, B.altura * math.max(0.6, S), 0)
	end
	porTamanho(); m:GetAttributeChangedSignal("Escala"):Connect(porTamanho)
	g.MaxDistance = B.longe; g.LightInfluence = 0; g.ResetOnSpawn = false; g.Enabled = false
	g.AlwaysOnTop = true                                     -- escamas e agua escondiam a barra (teste 15/12); so aparece em luta e a ate `longe`
	local fundo = Instance.new("Frame"); fundo.Size = UDim2.fromScale(1, 1); fundo.BackgroundColor3 = Color3.fromRGB(20, 22, 18)
	fundo.BackgroundTransparency = 0.25; fundo.BorderSizePixel = 0; fundo.Parent = g
	Instance.new("UICorner", fundo).CornerRadius = UDim.new(0.5, 0)
	local borda = Instance.new("UIStroke"); borda.Color = Color3.fromRGB(0, 0, 0); borda.Transparency = 0.4; borda.Thickness = 1; borda.Parent = fundo
	local cheio = Instance.new("Frame"); cheio.Size = UDim2.fromScale(1, 1); cheio.BorderSizePixel = 0; cheio.Parent = fundo
	Instance.new("UICorner", cheio).CornerRadius = UDim.new(0.5, 0)
	g.Parent = pg
	return {gui = g, cheio = cheio, ate = 0}
end

local function cor(f)                                        -- verde -> amarelo -> vermelho
	if f > 0.5 then return Color3.fromRGB(110, 190, 70):Lerp(Color3.fromRGB(220, 200, 60), (1 - f) * 2) end
	return Color3.fromRGB(220, 200, 60):Lerp(Color3.fromRGB(205, 55, 45), (0.5 - f) * 2)
end

local function seguir(m)
	if barras[m] or not m:IsA("Model") then return end
	local b = {v0 = m:GetAttribute("VidaTeste"), ate = 0}; barras[m] = b
	m:GetAttributeChangedSignal("VidaTeste"):Connect(function()
		local v = m:GetAttribute("VidaTeste")
		if b.v0 and v and v < b.v0 - 1 then b.ate = os.clock() + B.mostra_s end   -- levou golpe: em luta
		b.v0 = v
	end)
	m.AncestryChanged:Connect(function()
		if not m:IsDescendantOf(game) then if b.gui then b.gui:Destroy() end; barras[m] = nil end
	end)
end
for _, m in ipairs(CS:GetTagged("CrocodiloPrimordial")) do seguir(m) end
CS:GetInstanceAddedSignal("CrocodiloPrimordial"):Connect(seguir)
-- 16/12 lote "Peles e armaduras": outros animais com vida (etiqueta BarraVidaAlvo; vida maxima no atributo VidaMax)
for _, m in ipairs(CS:GetTagged("BarraVidaAlvo")) do seguir(m) end
CS:GetInstanceAddedSignal("BarraVidaAlvo"):Connect(seguir)

local t = 0
RS.Heartbeat:Connect(function(dt)
	t += dt; if t < 0.1 then return end; t = 0
	local agora = os.clock()
	for m, b in pairs(barras) do
		local mostra = agora < b.ate and m:IsDescendantOf(workspace) and not m:GetAttribute("Incapacitado")
		if mostra and not b.gui then local x = criar(m); if x then b.gui, b.cheio = x.gui, x.cheio end end
		if b.gui then
			b.gui.Enabled = mostra and true or false
			if mostra then
				local mx = m:GetAttribute("VidaMax") or B.vida_max
				local f = math.clamp((m:GetAttribute("VidaTeste") or mx) / mx, 0, 1)
				b.cheio.Size = UDim2.fromScale(f, 1); b.cheio.BackgroundColor3 = cor(f)
			end
		end
	end
end)
