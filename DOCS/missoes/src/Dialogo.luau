-- Dialogo (30/12/2026): conversa em estilo cinema, escolhida pelo usuario. So mostra; quem decide e o servidor.
-- Linhas aceitas: "texto" | { op = {...}, r = {...} } escolha | { per = { { "pergunta", "resposta" }, ... }, sair = "..." } roda de perguntas | { pergunta, op, fn } enigma
-- Com npc: camera no rosto, faixas pretas, controles parados. Sem npc: so a legenda, sem mexer na camera.
-- Desligar a camera: workspace:SetAttribute("Dialogo_Cinema", false)
local Players, TS, CS, RunS, UIS, GS = game:GetService("Players"), game:GetService("TweenService"), game:GetService("CollectionService"), game:GetService("RunService"), game:GetService("UserInputService"), game:GetService("GuiService")
local PPS, SG = game:GetService("ProximityPromptService"), game:GetService("StarterGui")
local plr = Players.LocalPlayer
local PLANO = Vector3.new(1, 0, 1)
local OURO, CLARO, FRACO, PRETO = Color3.fromRGB(226, 186, 104), Color3.fromRGB(246, 239, 224), Color3.fromRGB(172, 160, 138), Color3.new(0, 0, 0)
local LETRA, FORTE = Font.fromEnum(Enum.Font.Merriweather), Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Bold)
local M = {}

function M.montar(gui)
	gui.ClipToDeviceSafeArea = false
	local function novo(cls, pai, p) local o = Instance.new(cls); for k, v in pairs(p) do o[k] = v end; o.Parent = pai; return o end
	local function texto(pai, p) local t = { BackgroundTransparency = 1, FontFace = LETRA, TextColor3 = CLARO, TextSize = 24, TextWrapped = true }; for k, v in pairs(p) do t[k] = v end; local l = novo("TextLabel", pai, t); novo("UIStroke", l, { Name = "Contorno", Color = PRETO, Thickness = 1.6, Transparency = 0.35 }); return l end
	-- tela inteira: tocar em qualquer lugar passa a fala
	local fala = novo("TextButton", gui, { Name = "Fala", Visible = false, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, ZIndex = 30, Selectable = false })
	local sombra = novo("Frame", fala, { Name = "Sombra", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0.52), BackgroundColor3 = Color3.fromRGB(8, 6, 4), BorderSizePixel = 0, ZIndex = 30 })
	novo("UIGradient", sombra, { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.45, 0.55), NumberSequenceKeypoint.new(1, 0.12) }) })
	local lado = novo("Frame", fala, { Name = "SombraLado", Size = UDim2.fromScale(0.5, 1), BackgroundColor3 = Color3.fromRGB(8, 6, 4), BorderSizePixel = 0, ZIndex = 30, Visible = false })
	novo("UIGradient", lado, { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 1) }) })
	local faixas = novo("Frame", gui, { Name = "Faixas", BackgroundTransparency = 1, Visible = false, ZIndex = 29 })      -- ficam entre uma pergunta e outra
	local f1 = novo("Frame", faixas, { Name = "FaixaCima", Size = UDim2.fromScale(1, 0), BackgroundColor3 = PRETO, BorderSizePixel = 0, ZIndex = 31 })
	local f2 = novo("Frame", faixas, { Name = "FaixaBaixo", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0), BackgroundColor3 = PRETO, BorderSizePixel = 0, ZIndex = 31 })
	local bloco = novo("Frame", fala, { Name = "Bloco", AnchorPoint = Vector2.new(0.5, 1), BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 32 })
	novo("UIListLayout", bloco, { SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 4) })
	local topo = novo("Frame", bloco, { Name = "Topo", LayoutOrder = 1, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30), ZIndex = 32 })
	novo("UIListLayout", topo, { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 14), SortOrder = Enum.SortOrder.LayoutOrder })
	local function risco(ordem, esq) local q = novo("Frame", topo, { Name = "Risco", LayoutOrder = ordem, BackgroundTransparency = 1, Size = UDim2.fromOffset(150, 10), ZIndex = 32 }); novo("Frame", q, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, esq and 8 or 0, 0.5, 0), Size = UDim2.new(1, -8, 0, 2), BackgroundColor3 = OURO, BorderSizePixel = 0, ZIndex = 32 }); novo("Frame", q, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(esq and 0 or 1, esq and 5 or -5, 0.5, 0), Size = UDim2.fromOffset(7, 7), Rotation = 45, BackgroundColor3 = OURO, BorderSizePixel = 0, ZIndex = 32 }); return q end
	local r1 = risco(1, true); local fNome = texto(topo, { Name = "Nome", LayoutOrder = 2, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0), FontFace = FORTE, TextColor3 = OURO, TextWrapped = false, ZIndex = 32 }); local r2 = risco(3, false)
	local fTexto = texto(bloco, { Name = "Texto", LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 32, LineHeight = 1.12 })
	local fSeta = novo("Frame", bloco, { Name = "Seta", LayoutOrder = 3, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 14), ZIndex = 32 })
	local los = novo("Frame", fSeta, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(8, 8), Rotation = 45, BackgroundColor3 = OURO, BorderSizePixel = 0, ZIndex = 32 }); TS:Create(los, TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { BackgroundTransparency = 0.75 }):Play()
	local fOps = novo("Frame", gui, { Name = "Opcoes", Visible = false, AnchorPoint = Vector2.new(0, 0.5), BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 34 })
	novo("UIListLayout", fOps, { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) })
	local function cantoB(nome, t, x) local b = novo("TextButton", fala, { Name = nome, Text = t, FontFace = LETRA, TextColor3 = FRACO, TextSize = 16, BackgroundTransparency = 1, AnchorPoint = Vector2.new(x, 1), ZIndex = 35, Visible = false, Selectable = false }); return b end
	local bSair, bPular = cantoB("Sair", "Sair", 0), cantoB("Pular", "Pular", 1)

	local fila, aberto = {}, nil
	local cine                                                              -- cena em andamento {npc, m, r, base, ...}
	local letra = 24
	local function medidas()
		local cam = workspace.CurrentCamera; local v = cam and cam.ViewportSize or Vector2.new(1280, 720); local cim, bai = GS:GetGuiInset()
		local folga = 400                                                     -- cobre tambem a borda dos celulares com recorte
		fala.Position = UDim2.fromOffset(-folga, -cim.Y); fala.Size = UDim2.new(1, folga * 2, 1, cim.Y + bai.Y); faixas.Position = fala.Position; faixas.Size = fala.Size
		local u = v.Y / 772; letra = math.clamp(math.floor(27 * u), 16, 38); local faixa = math.clamp(math.floor(v.Y * 0.075), 26, 80)
		local larg = math.min(v.X * 0.8, letra * 34)
		bloco.Size = UDim2.fromOffset(larg, 0); bloco.Position = UDim2.new(0.5, 0, 1, cine and -(faixa + math.floor(6 + 6 * u)) or -math.max(14, faixa * 0.6))
		fTexto.TextSize = letra; fNome.TextSize = letra; topo.Size = UDim2.new(1, 0, 0, letra + 8); for _, r in ipairs({ r1, r2 }) do r.Size = UDim2.fromOffset(math.floor(letra * 5.4), 10) end
		fOps.Position = UDim2.new(0, math.max(14, math.floor(v.X * 0.045)), 0, math.floor(v.Y * (cine and 0.4 or 0.44)) - cim.Y); fOps.Size = UDim2.fromOffset(math.min(v.X * 0.4, letra * 17), 0)
		for i, b in ipairs({ bSair, bPular }) do b.TextSize = math.clamp(math.floor(20 * u), 14, 24); b.Size = UDim2.fromOffset(110, math.max(faixa, 40)); b.Position = UDim2.new(i == 1 and 0 or 1, (i == 1 and 1 or -1) * (folga + 18), 1, 0) end
		return faixa
	end

	-- -------------------------------------------------------------- camera
	local MAPA = { ["á"] = "Á", ["à"] = "À", ["â"] = "Â", ["ã"] = "Ã", ["é"] = "É", ["ê"] = "Ê", ["í"] = "Í", ["ó"] = "Ó", ["ô"] = "Ô", ["õ"] = "Õ", ["ú"] = "Ú", ["ç"] = "Ç" }
	local function maiusc(s) return (s:upper():gsub(utf8.charpattern, function(c) return MAPA[c] end)) end
	local function acha(npc)
		local c = plr.Character; local r = c and c:FindFirstChild("HumanoidRootPart"); if not r then return end; local m, d = nil, 34
		local function ve(x) local p = x.PrimaryPart; if p then local k = (p.Position - r.Position).Magnitude; if k < d then m, d = x, k end end end
		for _, x in ipairs(CS:GetTagged("PessoaMissao")) do if x:GetAttribute("Pessoa") == npc then ve(x) end end
		local cm = workspace:FindFirstChild("CenaMissao"); for _, x in ipairs(cm and cm:GetChildren() or {}) do if x.Name == "Ator_" .. npc then ve(x) end end
		return m, r
	end
	local function controles() local ok, c = pcall(function() return require(plr.PlayerScripts.PlayerModule):GetControls() end); return ok and c or nil end
	local function cruza(x, a, b)                                             -- a linha camera-rosto passa pela caixa da peca?
		local o, d, h = x.CFrame:PointToObjectSpace(a), x.CFrame:VectorToObjectSpace(b - a), x.Size / 2; local t0, t1 = 0, 1
		for _, e in ipairs({ "X", "Y", "Z" }) do local q, v = o[e], d[e]; if math.abs(v) < 1e-4 then if math.abs(q) > h[e] then return false end else local u, w = (-h[e] - q) / v, (h[e] - q) / v; if u > w then u, w = w, u end; t0 = math.max(t0, u); t1 = math.min(t1, w); if t0 > t1 then return false end end end
		return true
	end
	local function lugarDaCamera(m, f, quadro)                                -- escolhe um lado sem nada na frente
		local e = m:GetScale(); local h = m:FindFirstChild("Head"); local p = quadro and m.PrimaryPart.Position + Vector3.new(0, 1.5, 0) or (h and h.Position or m.PrimaryPart.Position + Vector3.new(0, 1.5 * e, 0))
		local fora = { m }; for _, q in ipairs(Players:GetPlayers()) do if q.Character then table.insert(fora, q.Character) end end
		local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = fora; rp.IgnoreWater = false
		local rc; if game:GetService("PhysicsService"):IsCollisionGroupRegistered("ObstaculoCamera") then rc = RaycastParams.new(); rc.FilterType = Enum.RaycastFilterType.Exclude; rc.FilterDescendantsInstances = fora; rc.CollisionGroup = "ObstaculoCamera" end      -- pecas que so a camera enxerga (CameraSemAtravessar)
		local eixo = f:Cross(Vector3.yAxis); local melhor, folga
		local vistos = quadro and { p, p + eixo * 3, p - eixo * 3 } or { p, p + Vector3.new(0, 0.5 * e, 0), p - Vector3.new(0, 1.3 * e, 0), p + eixo * 0.9 * e, p - eixo * 0.9 * e }
		-- enfeites que o raio nao enxerga (CanQuery desligado): varal, corda, lampiao
		local op = OverlapParams.new(); op.FilterDescendantsInstances = fora; op.BruteForceAllSlow = true; local pecas, dentro = {}, {}
		for _, x in ipairs(workspace:GetPartBoundsInRadius(p + f * 3 * e, 6 * e + 2, op)) do if not x.CanQuery and x.Transparency < 0.8 and math.max(x.Size.X, x.Size.Y, x.Size.Z) < 14 then if cruza(x, p, p) then dentro[x] = true else table.insert(pecas, x) end end end      -- dentro: a pessoa esta no meio da peca (varal da Neris), some sempre
		local function tapam(pos) local l, n = table.clone(dentro), 0; for i, q in ipairs(vistos) do if i ~= 3 or quadro then local sim; for _, x in ipairs(pecas) do if cruza(x, pos, q) then sim = true; l[x] = true end end; if not sim then n += 1 end end end; return l, n / (quadro and #vistos or #vistos - 1) end
		for _, k in ipairs(quadro and { 11, 9 } or { 6.8, 5.4, 4.2 }) do for _, g in ipairs(quadro and { 1 } or { 1, 0.45, 1.7 }) do for _, l in ipairs({ -1, 1 }) do
			local alvo = p + eixo * (quadro and 3.4 or l == 1 and 1.6 * e or 1.1 * e) - Vector3.new(0, quadro and 0.6 or 0.7 * e, 0)
			local pos = p + f * k * e + eixo * (quadro and 1.2 * l or l * k * 0.5 * g * e) + Vector3.new(0, quadro and 0.8 or 0.35 * e, 0); local v = pos - p; local a = workspace:Spherecast(p, 0.45, v, rp); local d = a and a.Distance or v.Magnitude
			if a then pos = p + v.Unit * math.max(1.6, d - 0.6) end
			local livres, frente = 0, {}; for _, q in ipairs(vistos) do local b = rc and workspace:Raycast(pos, q - pos, rc); if b and b.Instance ~= workspace.Terrain then local z = b.Instance.Size; if math.max(z.X, z.Y, z.Z) < 14 then frente[b.Instance] = true end end; if not b and not workspace:Raycast(pos, q - pos, rp) then livres += 1 end end      -- e confere de volta: nada pendurado na frente do rosto
			local l, limpo = tapam(pos); for x in pairs(frente) do l[x] = true end; local nota = d / v.Magnitude * 0.45 + livres / #vistos * 0.35 + limpo * 0.2
			if not folga or nota > folga + 0.02 then melhor, folga = { pos, alvo, l }, nota end
			if nota >= 0.999 then return melhor[1], melhor[2], melhor[3] end
		end end end
		return melhor[1], melhor[2], melhor[3]
	end
	local function esconder(sim)                                              -- a tela do jogador some durante a cena e volta igual
		if sim then for _, g in ipairs(plr.PlayerGui:GetChildren()) do if g:IsA("ScreenGui") and g ~= gui and g.Enabled then cine.telas[g] = true; g.Enabled = false end end
		else for g in pairs(cine.telas) do if g.Parent then g.Enabled = true end end end
	end
	local function corpos(c, k) for _, x in ipairs(c.corpos) do if x.Parent then x.LocalTransparencyModifier = k end end end
	local voltando, minha                                                    -- minha = a camera esta com a conversa
	local function largar(ja)                                                 -- fim da cena
		local c = cine; if not c then return end; esconder(false); cine = nil; corpos(c, 0); faixas.Visible = false; f1.Size = UDim2.fromScale(1, 0); f2.Size = UDim2.fromScale(1, 0)
		for _, x in ipairs(c.gui) do x.Visible = true end; pcall(function() SG:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, c.mochila) end)
		GS.TouchControlsEnabled = true; if c.ctl then c.ctl:Enable(true) end; for _, x in ipairs(c.liga) do x:Disconnect() end
		if c.r and c.r.Parent and c.base then TS:Create(c.r, TweenInfo.new(0.5), { CFrame = c.base }):Play() end
		RunS:UnbindFromRenderStep("DialogoCena"); local cam = workspace.CurrentCamera
		local function solta() voltando = nil; RunS:UnbindFromRenderStep("DialogoVolta"); cam.FieldOfView = c.fov; cam.CameraType = Enum.CameraType.Custom; minha = false end
		local eu = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
		if ja or not eu then solta(); return end
		voltando = solta; local de, fov, t0 = cam.CFrame, cam.FieldOfView, os.clock(); local ate = CFrame.new(eu.Position) * c.volta      -- a camera volta para onde estava, atras do jogador
		RunS:BindToRenderStep("DialogoVolta", Enum.RenderPriority.Camera.Value + 6, function() local x = math.min((os.clock() - t0) / 0.32, 1); x = x * x * (3 - 2 * x); cam.CFrame = de:Lerp(ate, x); cam.FieldOfView = fov + (c.fov - fov) * x; if x >= 1 then solta() end end)
	end
	local fechar
	local function filmar(npc)
		if cine and cine.npc == npc and cine.m.Parent then cine.ate = nil; return end
		if not npc then largar(false); return end; largar(true); if voltando then voltando() end; if workspace:GetAttribute("Dialogo_Cinema") == false then return end
		local m, eu = acha(npc); local hum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid"); if not m or not hum or hum.Health <= 0 then return end
		if hum.Sit or hum.PlatformStand or eu.Anchored or eu.AssemblyRootPart ~= eu then return end          -- montado: so a legenda
		local cam = workspace.CurrentCamera; if cam.CameraType ~= Enum.CameraType.Custom then return end
		local r = m.PrimaryPart; local quadro = m:GetAttribute("Quadro") ~= nil; local d = (eu.Position - r.Position) * PLANO; d = d.Magnitude > 0.5 and d.Unit or r.CFrame.LookVector
		local frente = quadro and (function() local a = r.CFrame.LookVector * PLANO; return a:Dot(d) >= 0 and a.Unit or -a.Unit end)() or d
		local pos, alvo, some = lugarDaCamera(m, frente, quadro)
		local c = { npc = npc, m = m, r = not quadro and r or nil, fov = cam.FieldOfView, volta = CFrame.new(eu.Position):Inverse() * cam.CFrame, telas = {}, corpos = {}, gui = {}, liga = {}, vida = hum.Health }; cine = c
		if c.r then c.base = r.CFrame; TS:Create(r, TweenInfo.new(0.35), { CFrame = CFrame.lookAt(r.Position, r.Position + d) }):Play() end
		for _, q in ipairs(Players:GetPlayers()) do local x = q.Character; local h = x and x:FindFirstChild("HumanoidRootPart"); if h and (q == plr or (h.Position - r.Position).Magnitude < 14) then for _, y in ipairs(x:GetDescendants()) do if y:IsA("BasePart") or y:IsA("Decal") then table.insert(c.corpos, y) end end end end
		for x in pairs(some) do table.insert(c.corpos, x) end                    -- sem angulo livre: a peca que tapa o rosto some so nesta tela, so durante a cena
		c.ctl = controles(); if c.ctl then c.ctl:Disable() end; GS.TouchControlsEnabled = false; hum:Move(Vector3.zero); c.mochila = SG:GetCoreGuiEnabled(Enum.CoreGuiType.Backpack); pcall(function() SG:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false) end)
		for _, x in ipairs(gui:GetChildren()) do if x:IsA("GuiObject") and x ~= fala and x ~= fOps and x.Visible and (x.Name == "Objetivo" or x.Name == "Barra") then x.Visible = false; table.insert(c.gui, x) end end
		-- levou golpe ou caiu: devolve a camera na hora e a conversa fecha
		table.insert(c.liga, hum.HealthChanged:Connect(function(v) if v < c.vida - 0.5 then if cine == c then fechar(true) end end; c.vida = v end)); table.insert(c.liga, plr.CharacterRemoving:Connect(function() if cine == c then fechar(true) end end))
		local ini, t0 = cam.CFrame, os.clock(); local quer = CFrame.lookAt(pos, alvo)
		RunS:BindToRenderStep("DialogoCena", Enum.RenderPriority.Last.Value - 5, function()
			if cine ~= c then return end
			if not c.m.Parent or c.ate and os.clock() > c.ate then largar(not c.m.Parent); if not c.m.Parent and aberto then fechar(true) end; return end
			for g in pairs(c.telas) do if g.Enabled then g.Enabled = false end end; corpos(c, 1)
			local t = os.clock() - t0; local x = math.clamp(t / 0.55, 0, 1); x = x * x * (3 - 2 * x); cam.CameraType = Enum.CameraType.Scriptable; minha = true
			local perto = math.min(t, 14) * 0.03; cam.CFrame = ini:Lerp(quer * CFrame.new(math.sin(t * 0.45) * 0.05, math.sin(t * 0.7) * 0.03, -perto), x); cam.FieldOfView = c.fov + ((quadro and 50 or 40) - c.fov) * x; cam.Focus = CFrame.new(alvo)
		end)
		esconder(true)
	end

	-- -------------------------------------------------------------- texto
	local mostrar, escolher, sel
	local function abrirProximo() if not aberto and #fila > 0 then aberto = table.remove(fila, 1); M.aberto = aberto; local c = plr.Character; local r = c and c:FindFirstChild("HumanoidRootPart"); aberto.de = r and r.Position; mostrar() end end
	function fechar(cancelar)
		local a = aberto; aberto = nil; M.aberto = nil; fala.Visible = false; fOps.Visible = false; PPS.Enabled = true
		if cancelar then table.clear(fila); largar(true) elseif cine then cine.ate = os.clock() + ((a and a.segura) and 0.8 or 0.35) end      -- segura a cena um instante: a pergunta seguinte continua nela
		if a and not cancelar and a.aoFim then a.aoFim(a.resp) end
		abrirProximo()
	end
	local digita, desde = 0, 0
	local function escrever(t)
		digita += 1; local d = digita; fTexto.Text = t; fTexto.MaxVisibleGraphemes = 0; los.Visible = false; local n = utf8.len(t) or #t
		task.spawn(function() local t0 = os.clock(); while digita == d and fTexto.MaxVisibleGraphemes < n and fTexto.MaxVisibleGraphemes >= 0 do fTexto.MaxVisibleGraphemes = math.floor((os.clock() - t0) * 52); task.wait() end; if digita == d then fTexto.MaxVisibleGraphemes = -1; los.Visible = not fOps.Visible end end)
	end
	local function acende(k) sel = k; for _, b in ipairs(fOps:GetChildren()) do if b:IsA("TextButton") then local on = b.LayoutOrder == k; b.BackgroundTransparency = on and 0.32 or 0.68; b.T.TextColor3 = on and OURO or b:GetAttribute("Visto") and FRACO or CLARO; b.L.BackgroundColor3 = on and OURO or FRACO; b.L.Size = UDim2.fromOffset(on and 10 or 7, on and 10 or 7) end end end
	local function opcoes(l, fn, visto)
		for _, c in ipairs(fOps:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
		medidas(); escolher = function(k) if not fOps.Visible or not l[k] then return end; fOps.Visible = false; lado.Visible = false; fn(k) end
		for i, t in ipairs(l) do
			local b = novo("TextButton", fOps, { Name = "Op" .. i, LayoutOrder = i, Text = "", AutoButtonColor = false, Size = UDim2.new(1, 0, 0, math.max(40, letra * 1.7)), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = Color3.fromRGB(20, 14, 8), BorderSizePixel = 0, ZIndex = 34, Selectable = false }); novo("UICorner", b, { CornerRadius = UDim.new(0, 5) })
			if visto and visto[i] then b:SetAttribute("Visto", true) end
			novo("Frame", b, { Name = "L", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 18, 0.5, 0), Size = UDim2.fromOffset(7, 7), Rotation = 45, BackgroundColor3 = FRACO, BorderSizePixel = 0, ZIndex = 35 })
			local x = texto(b, { Name = "T", Position = UDim2.fromOffset(34, 0), Size = UDim2.new(1, -44, 1, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = t, TextSize = math.max(15, math.floor(letra * 0.88)), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 35 }); novo("UIPadding", x, { PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5) })
			b.Activated:Connect(function() escolher(i) end); b.MouseEnter:Connect(function() acende(i) end)
		end
		desde = os.clock(); fOps.Visible = true; lado.Visible = true; los.Visible = false; acende(1)
	end
	function mostrar()
		local a = aberto; if not a then return end
		filmar(a.npc); local faixa = medidas(); fala.Visible = true; PPS.Enabled = false; fNome.Text = maiusc(a.nome or ""); topo.Visible = a.nome ~= nil
		faixas.Visible = cine ~= nil; bSair.Visible = cine ~= nil; bPular.Visible = cine ~= nil
		if cine then for _, f in ipairs({ f1, f2 }) do TS:Create(f, TweenInfo.new(0.4, Enum.EasingStyle.Quad), { Size = UDim2.new(1, 0, 0, faixa) }):Play() end end
		local f = a.linhas[a.i]; if f == nil then fechar(); return end
		if type(f) == "string" then fOps.Visible = false; lado.Visible = false; a.ultima = f; escrever(f)
		elseif f.pergunta then escrever(f.pergunta); opcoes(f.op, f.fn)
		elseif f.per then                                                       -- roda de perguntas: volta ate a pessoa encerrar
			a.vistas = a.vistas or {}; local l, v = {}, {}; for i, q in ipairs(f.per) do l[i] = q[1]; v[i] = a.vistas[q[1]] end; table.insert(l, f.sair or "Era só isso.")
			fTexto.Text = a.ultima or ""; digita += 1; fTexto.MaxVisibleGraphemes = -1
			opcoes(l, function(k) local q = f.per[k]; if q then a.vistas[q[1]] = true; a.ultima = q[2]; a.extra = true; escrever(q[2]) else a.i += 1; mostrar() end end, v)
		else
			fTexto.Text = a.ultima or "…"; digita += 1; fTexto.MaxVisibleGraphemes = -1
			opcoes(f.op, function(k) a.resp[tostring(a.i)] = k; a.i += 1; local r = f.r and f.r[k]; if r then a.ultima = r; a.extra = true; escrever(r) else mostrar() end end)
		end
	end
	local function avancar()
		local a = aberto; if not a or fOps.Visible then return end
		if fTexto.MaxVisibleGraphemes ~= -1 then digita += 1; fTexto.MaxVisibleGraphemes = -1; los.Visible = true; return end
		if a.extra then a.extra = nil; mostrar(); return end
		if a.espera then return end
		a.i += 1; mostrar()
	end
	local function pular() local a = aberto; if not a or fOps.Visible or a.espera then return end; a.extra = nil; if type(a.linhas[a.i]) == "string" then repeat if type(a.linhas[a.i]) == "string" then a.ultima = a.linhas[a.i] end; a.i += 1 until type(a.linhas[a.i]) ~= "string" end; mostrar() end      -- ate a proxima escolha
	function M.dizer(d) d.i = 1; d.resp = {}; table.insert(fila, d); abrirProximo() end
	function M.mostrar() mostrar() end
	function M.fechar(c) fechar(c) end
	fala.Activated:Connect(avancar); bPular.Activated:Connect(pular); bSair.Activated:Connect(function() if aberto then fechar(true) end end)
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function() if aberto then medidas() end end)
	local K = Enum.KeyCode; local NUM = { [K.One] = 1, [K.Two] = 2, [K.Three] = 3, [K.Four] = 4, [K.Five] = 5 }
	UIS.InputBegan:Connect(function(i)
		if not aberto then return end; local k = i.KeyCode
		if fOps.Visible then
			local n = 0; for _, b in ipairs(fOps:GetChildren()) do if b:IsA("TextButton") then n += 1 end end
			if NUM[k] then escolher(NUM[k]) elseif k == K.Up or k == K.DPadUp or k == K.W then acende((sel - 2) % n + 1) elseif k == K.Down or k == K.DPadDown or k == K.S then acende(sel % n + 1) elseif k == K.E or k == K.Return or k == K.ButtonA then if os.clock() - desde > 0.35 then escolher(sel) end end
		elseif k == K.E or k == K.Return or k == K.Space or k == K.ButtonA then avancar() elseif k == K.ButtonY then pular() end
		if k == K.ButtonB or k == K.Backspace then fechar(true) end
	end)
	-- garantia: sem cena aberta nem volta em andamento, a camera e sempre do jogador
	RunS.Heartbeat:Connect(function() if minha and not cine and not voltando then minha = false; local cam = workspace.CurrentCamera; if cam.CameraType == Enum.CameraType.Scriptable then cam.CameraType = Enum.CameraType.Custom; gui:SetAttribute("CameraSolta", (gui:GetAttribute("CameraSolta") or 0) + 1) end end end)
	RunS.Heartbeat:Connect(function() local a = aberto; if not a or not a.de then return end; local c = plr.Character; local r = c and c:FindFirstChild("HumanoidRootPart"); if r and (r.Position - a.de).Magnitude > 26 then fechar(true) end end)
	if RunS:IsStudio() then novo("BindableEvent", fala, { Name = "Teste" }).Event:Connect(function(k) if fOps.Visible then escolher(k or 1) else avancar() end end) end      -- so no Studio: testes automaticos
	return M
end
return M
