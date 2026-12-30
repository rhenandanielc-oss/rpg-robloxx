-- Dragao_Jogador (cliente, 26/12): roda do dragao do jogador (Montar, Carinho, Descansar, Refugio) e os cartoes na mochila de animais.
-- Usa os modulos comuns MenuRodaAnimal e PainelMeusAnimais. Aqui nada decide regra: cada acao e um pedido, o servidor confere.
local Players, RS, Http = game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("HttpService")
local eu = Players.LocalPlayer
local Comum = RS:WaitForChild("Comum", 60); local RE = RS:WaitForChild("DragaoJogador", 60); if not (Comum and RE) then return end
local Roda = require(Comum:WaitForChild("MenuRodaAnimal")); local Painel = require(Comum:WaitForChild("PainelMeusAnimais"))
local montaria = RS:WaitForChild("Montaria_Dragoes", 30); local Cmd = montaria and montaria:WaitForChild("Comando", 30)
local ICONE = { sela = "rbxassetid://135292919831543", lua = "rbxassetid://128124033890085", fogueira = "rbxassetid://110631144882884", fechar = "rbxassetid://132317256192047", placa = "rbxassetid://70398523089575" }
local PLANO = Vector3.new(1, 0, 1)
local function meu() local m = workspace:FindFirstChild("Dragao_J" .. eu.UserId); return m and m.PrimaryPart and m or nil end
local function dist(m) local h = eu.Character and eu.Character:FindFirstChild("HumanoidRootPart"); return h and ((h.Position - m:GetPivot().Position) * PLANO).Magnitude or math.huge end
local function escala(m) return m:GetAttribute("Escala") or 1 end
local function pedir(acao, x) RE:FireServer(acao, x) end

local gui = Instance.new("ScreenGui"); gui.Name = "RodaDragao"; gui.ResetOnSpawn = false; gui.DisplayOrder = 6; gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.Parent = eu:WaitForChild("PlayerGui")
local aviso = Instance.new("TextLabel"); aviso.Name = "Aviso"; aviso.AnchorPoint = Vector2.new(0.5, 0); aviso.Position = UDim2.new(0.5, 0, 0, 64); aviso.Size = UDim2.fromOffset(420, 24); aviso.BackgroundTransparency = 1
aviso.Font = Enum.Font.Fantasy; aviso.TextSize = 17; aviso.Text = ""; aviso.TextColor3 = Color3.fromRGB(240, 224, 190); aviso.TextStrokeTransparency = 0.35; aviso.Parent = gui
local nAviso = 0
local function avisar(t, seg) nAviso += 1; local n = nAviso; aviso.Text = t; task.delay(seg or 2.5, function() if n == nAviso then aviso.Text = "" end end) end
local function cresceu(m)                                              -- virada de idade: um brilho curto em volta do corpo
	local p = m and m.PrimaryPart; if not p then return end; local cor = ({ Montanhas = Color3.fromRGB(255, 150, 70), Glacial = Color3.fromRGB(150, 220, 255), Sombrio = Color3.fromRGB(170, 110, 255), Wyvern = Color3.fromRGB(206, 240, 232) })[m:GetAttribute("FormaRegional")] or Color3.new(1, 1, 1)
	local s = escala(m); local part = Instance.new("Part"); part.Anchored = true; part.CanCollide = false; part.CanQuery = false; part.Transparency = 1; part.Size = Vector3.new(26, 8, 34) * s; part.CFrame = m:GetPivot().Rotation + m:GetPivot().Position; part.Parent = workspace
	local e = Instance.new("ParticleEmitter"); e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(cor); e.LightEmission = 1; e.Rate = 0; e.Speed = NumberRange.new(4, 10); e.Acceleration = Vector3.new(0, 7, 0); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(1, 2.2)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.2, 0.7 + s), NumberSequenceKeypoint.new(1, 0) }); e.Drag = 2; e.Parent = part; e:Emit(90)
	local l = Instance.new("PointLight"); l.Color = cor; l.Range = 24 + 20 * s; l.Brightness = 5; l.Parent = part; game:GetService("TweenService"):Create(l, TweenInfo.new(2), { Brightness = 0 }):Play(); game:GetService("Debris"):AddItem(part, 3)
end
RE.OnClientEvent:Connect(function(tipo, x) if tipo == "aviso" then avisar(tostring(x)) elseif tipo == "cresceu" then cresceu(x) end end)
eu:GetAttributeChangedSignal("OvoFuga"):Connect(function() if eu:GetAttribute("OvoFuga") then avisar("Fuja com o ovo!", 4) end end)
eu:GetAttributeChangedSignal("NoRefugioPessoal"):Connect(function()          -- cada ovo so choca na regiao do proprio bioma
	if not (eu:GetAttribute("NoRefugioPessoal") and eu:GetAttribute("OvoDragao")) then return end; task.wait(3)
	local Ch = require(game:GetService("ReplicatedStorage"):WaitForChild("Choco"):WaitForChild("Choco")); local E = Ch.especies[eu:GetAttribute("OvoDragao") or ""]; local B = E and Ch.biomas[E.bioma]; if not B then return end
	avisar(eu:GetAttribute("Regiao_" .. E.bioma) and "O ninho fica nas " .. B.nome or "Este ovo só choca em: " .. B.nome, 5)
end)

local function estado(m) if m:GetAttribute("Cavaleiro") or m:GetAttribute("Controlador") then return nil end; return m:GetAttribute("Incapacitado") and "caido" or "pe" end
local function montar(m)                                                -- anda ate a entrada mais perto (frente ou cauda) e sobe
	local ch = eu.Character; local h, r = ch and ch:FindFirstChildOfClass("Humanoid"), ch and ch:FindFirstChild("HumanoidRootPart"); if not (h and r and Cmd) then return end
	local fim = os.clock() + math.clamp((m:GetPivot().Position - r.Position).Magnitude / math.max(h.WalkSpeed, 6) + 1.5, 3.5, 9)      -- 28/12: da roda, longe, desistia antes de chegar
	while os.clock() < fim and m.Parent and r.Parent and not m:GetAttribute("Controlador") do
		local q, d; for _, n in ipairs({ "Entrada_frenteE", "Entrada_frenteD", "Entrada_tras" }) do local a = m:FindFirstChild(n, true); if a then local x = ((a.WorldPosition - r.Position) * PLANO).Magnitude; if not d or x < d then q, d = a.WorldPosition, x end end end
		if not d or d < 6.5 then break end; h:MoveTo(q); task.wait(0.1)
	end
	h:MoveTo(r.Position); if m.Parent then Cmd:FireServer("montar", m) end
end
local prompts, tP = {}, 0
local roda = Roda.novo({
	gui = gui, nome = "MenuDragao", atributoAberto = "MenuDragaoAberto", tema = { placa = ICONE.placa, corNome = Color3.fromRGB(226, 220, 200) }, modelo = meu, estado = estado,
	podeAbrir = function(m) return estado(m) ~= nil and dist(m) <= 14 + 32 * escala(m) end,
	porQuadro = function(m)                                              -- na tela do dono, Montar fica so na roda
		if not m then return end; if os.clock() - tP > 1 then tP = os.clock(); table.clear(prompts); for _, d in ipairs(m:GetDescendants()) do if d:IsA("ProximityPrompt") then prompts[#prompts + 1] = d end end end
		for _, p in ipairs(prompts) do if p.Enabled then p.Enabled = false end end
	end,
	acoes = {
		{ nome = "Btn_Montar", icone = ICONE.sela, rotulo = "Montar", visivel = function(m, e) return e == "pe" and m:GetAttribute("PodeMontar") == true end, acao = function(m) task.spawn(montar, m) end },
		{ nome = "Btn_Carinho", icone = ICONE.fechar, rotulo = "Carinho", visivel = function(m, e) return e == "pe" and not m:GetAttribute("Defendendo") end, acao = function() pedir("carinho") end },
		{ nome = "Btn_Descansar", icone = ICONE.lua, rotulo = "Descansar", visivel = function(m, e) return e == "pe" and not m:GetAttribute("Defendendo") end, acao = function() pedir("descansar") end },
		{ nome = "Btn_Parar", icone = ICONE.lua, rotulo = "Parar", visivel = function(m, e) return e == "pe" and m:GetAttribute("Defendendo") == true end, acao = function() pedir("parar") end },
		{ nome = "Btn_Aparencia", icone = ICONE.fechar, rotulo = "Aparência", visivel = function(m, e) return e == "pe" and eu:GetAttribute("NoRefugioPessoal") == true end, acao = function(m) eu:SetAttribute("AbrirAparencia" .. tostring(m:GetAttribute("FormaRegional")), true) end },
		{ nome = "Btn_Refugio", icone = ICONE.fogueira, rotulo = "Refúgio", visivel = function() return not eu:GetAttribute("NoRefugioPessoal") end, acao = function() pedir("refugio") end },
		{ nome = "Btn_Fechar", icone = ICONE.fechar, rotulo = "Fechar", visivel = function() return true end, acao = function() end },
	},
})

do                                                                      -- a pata do Carinho e o mesmo desenho da roda do Lobo
	local b = roda.frame:FindFirstChild("Btn_Carinho"); local d = Instance.new("Frame"); d.Name = "Simbolo"; d.AnchorPoint = Vector2.new(0.5, 0.5); d.Position = UDim2.fromScale(0.5, 0.5); d.Size = UDim2.fromScale(0.78, 0.78); d.BackgroundColor3 = Color3.new(1, 1, 1); d.BorderSizePixel = 0; d.ZIndex = 2
	local function redondo(f) local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0.5, 0); c.Parent = f end
	redondo(d); local g = Instance.new("UIGradient"); g.Color = ColorSequence.new(Color3.fromRGB(84, 56, 34), Color3.fromRGB(40, 26, 17)); g.Rotation = 70; g.Parent = d; d.Parent = b
	for _, p in ipairs({ { 0.5, 0.63, 0.4, 0.34, 0 }, { 0.25, 0.45, 0.15, 0.22, -20 }, { 0.41, 0.28, 0.15, 0.23, -6 }, { 0.59, 0.28, 0.15, 0.23, 6 }, { 0.75, 0.45, 0.15, 0.22, 20 } }) do
		local f = Instance.new("Frame"); f.AnchorPoint = Vector2.new(0.5, 0.5); f.Position = UDim2.fromScale(p[1], p[2]); f.Size = UDim2.fromScale(p[3], p[4]); f.Rotation = p[5]; f.BorderSizePixel = 0; f.ZIndex = 3; f.BackgroundColor3 = Color3.fromRGB(222, 196, 150); redondo(f); f.Parent = d
	end
end

do                                                                      -- 28/12: Aparencia: tres cores, como na roda dos outros animais
	local b = roda.frame:FindFirstChild("Btn_Aparencia"); local function novo(c, pai, t) local x = Instance.new(c); for k, v in pairs(t) do x[k] = v end; x.Parent = pai; return x end
	for _, n in ipairs({ "Btn_Aparencia", "Btn_Refugio" }) do local q = roda.frame:FindFirstChild(n); if q then q.ZIndex = 3 end end
	if b then
		local d = novo("Frame", b, { Name = "Simbolo", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.78, 0.78), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 2 }); novo("UICorner", d, { CornerRadius = UDim.new(0.5, 0) }); novo("UIGradient", d, { Color = ColorSequence.new(Color3.fromRGB(84, 56, 34), Color3.fromRGB(40, 26, 17)), Rotation = 70 })
		for _, p in ipairs({ { 0.34, 0.4, Color3.fromRGB(176, 76, 44) }, { 0.66, 0.4, Color3.fromRGB(128, 170, 210) }, { 0.5, 0.64, Color3.fromRGB(96, 116, 62) } }) do local q = novo("Frame", d, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(p[1], p[2]), Size = UDim2.fromScale(0.36, 0.36), Rotation = 45, BorderSizePixel = 0, ZIndex = 3, BackgroundColor3 = p[3] }); novo("UICorner", q, { CornerRadius = UDim.new(0.28, 0) }); novo("UIStroke", q, { Color = Color3.fromRGB(34, 23, 15), Thickness = 1.5 }) end
	end
end

-- mochila: um cartao por dragao; o que esta fora ocupa o lugar do Guardiao, os outros ficam no Refugio (tocar chama)
local function retrato(f, i) local r = RS:FindFirstChild(f .. "_Retrato"); return r and (i and i.pele == "lendario" and r:FindFirstChild("lendario") or r:FindFirstChild(r:GetAttribute((tostring(i and i.pad):gsub("[^%w]", ""))) or "") or r:FindFirstChildOfClass("Model")) end; local cartoes, info = {}, {}
local function def(f)
	local function I() return info[f] end
	return {
		id = "Dragao_" .. f, nome = I().n, ordem = 3, espaco = "guardiao",
		modelo = function() return I() and I().fora and meu() or retrato(f, I()) end,
		lugar = function(m) if not (I() and I().fora) then return "refugio" end; return dist(m) <= 60 and "comigo" or "mundo" end,
		estado = function(m) if I() and I().fora and m:GetAttribute("Incapacitado") then return "Caído" end; return I() and I().i end,
		chamar = {
			visivel = function() return I() ~= nil and not I().fora end,
			progresso = function() local e = (I() and I().espera or 0) - workspace:GetServerTimeNow(); return e <= 0 and 1 or math.clamp(1 - e / 120, 0, 0.99) end,
			acao = function() pedir("chamar", f) end,
		},
	}
end
local function atualizar()
	local ok, L = pcall(Http.JSONDecode, Http, eu:GetAttribute("MeusDragoes") or "[]"); if not ok or type(L) ~= "table" then return end
	local novo = {}; for _, x in ipairs(L) do novo[x.f] = x end; local antes = info; info = novo
	local ordem = {}; for f in pairs(novo) do table.insert(ordem, f) end; table.sort(ordem, function(a, b) return (novo[a].fora and 1 or 0) > (novo[b].fora and 1 or 0) end)
	for f, c in pairs(cartoes) do if not novo[f] or not antes[f] or antes[f].fora ~= novo[f].fora or antes[f].i ~= novo[f].i or antes[f].pad ~= novo[f].pad or antes[f].pele ~= novo[f].pele then pcall(function() c:remover() end); cartoes[f] = nil end end
	for _, f in ipairs(ordem) do if not cartoes[f] then cartoes[f] = Painel.registrar(def(f)) end end
end
eu:GetAttributeChangedSignal("MeusDragoes"):Connect(atualizar); atualizar()

-- 26/12: dragao na frente da camera fica translucido so nesta tela. O proprio: qualquer parte entre a camera e a pessoa. Os outros
-- (selvagens): so quando a asa ou o corpo esta colado na lente, para a tela nao ficar toda tapada durante a luta.
do
	local D, ult = {}, 0
	local function por(d) for _, x in ipairs(d.partes) do if x.Parent then x.LocalTransparencyModifier = d.k end end end
	local function achar()
		local h = eu.Character and eu.Character:FindFirstChild("Head"); local perto = {}
		if h then for _, m in ipairs(workspace:GetChildren()) do if m:IsA("Model") and m:FindFirstChild("MapaTrilhas") and (m:GetPivot().Position - h.Position).Magnitude < 130 then perto[m] = true end end end
		for m, d in pairs(D) do if not perto[m] then d.k = 0; por(d); D[m] = nil end end
		for m in pairs(perto) do if not D[m] or #D[m].partes == 0 then
			local d = { ossos = {}, partes = {}, k = 0, quer = 0 }; D[m] = d
			for _, x in ipairs(m:GetDescendants()) do if x:IsA("Bone") and not x.Name:find("tip") and not x.Name:find("toes") and not x.Name:find("root") then d.ossos[#d.ossos + 1] = x elseif x:IsA("MeshPart") then d.partes[#d.partes + 1] = x end end
		end end
	end
	task.spawn(function()
		while true do
			task.wait(0.1); if os.clock() - ult > 1.5 then ult = os.clock(); achar() end
			local h = eu.Character and eu.Character:FindFirstChild("Head"); if not h then continue end
			local b = workspace.CurrentCamera.CFrame.Position; local v = h.Position - b; local L = v.Magnitude; local u = L > 0.1 and v / L or Vector3.zAxis
			for m, d in pairs(D) do
				d.quer = 0; local proprio = m.Name == "Dragao_J" .. eu.UserId
				if m.Parent and L > 4 and not (proprio and (m:GetAttribute("Controlador") or m:GetAttribute("Cavaleiro"))) then
					local ate = proprio and L - 3 or math.min(7, L - 3); local s = m:GetScale() / (m:GetAttribute("EscalaBase") or 17.5)
					for _, o in ipairs(d.ossos) do
						local p = o.TransformedWorldCFrame.Position; local t = math.clamp((p - b):Dot(u), 0, ate)
						if (b + u * t - p).Magnitude < (o.Name:find("wing") and 3.8 or 3.2) * s then d.quer = proprio and 0.8 or 0.72; break end
					end
				end
			end
		end
	end)
	game:GetService("RunService").RenderStepped:Connect(function(dt)
		for _, d in pairs(D) do if d.k ~= d.quer then d.k = d.quer > d.k and math.min(d.quer, d.k + dt * 5) or math.max(d.quer, d.k - dt * 3); por(d) end end
	end)
end
