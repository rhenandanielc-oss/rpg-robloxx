-- Missoes_Cliente (24/12/2026): conversas, pistas, enigmas, minijogo, avisos de golpe e a aba "Historias" do Diario. So mostra; quem decide e o servidor.
local Players, TS, CS, RS, RunS, UIS = game:GetService("Players"), game:GetService("TweenService"), game:GetService("CollectionService"), game:GetService("ReplicatedStorage"), game:GetService("RunService"), game:GetService("UserInputService")
local PPS, Lighting = game:GetService("ProximityPromptService"), game:GetService("Lighting")
local plr = Players.LocalPlayer
local remoto = RS:WaitForChild("Remotes"):WaitForChild("Missoes")
local MODELOS = RS:WaitForChild("Missoes_Modelos"); local OBJ, PES = MODELOS:WaitForChild("Objetos"), MODELOS:WaitForChild("Pessoas")
local COURO, BORDA, OURO, CLARO, FRACO, ESCURO = Color3.fromRGB(38, 28, 20), Color3.fromRGB(120, 88, 52), Color3.fromRGB(226, 190, 112), Color3.fromRGB(236, 224, 200), Color3.fromRGB(150, 134, 112), Color3.fromRGB(26, 19, 14)
local FONTE = Enum.Font.Fantasy
local PLANO = Vector3.new(1, 0, 1)
local V3 = function(t) return Vector3.new(t[1], t[2], t[3]) end
local gui = Instance.new("ScreenGui"); gui.Name = "Missoes"; gui.ResetOnSpawn = false; gui.DisplayOrder = 7; gui.Parent = plr:WaitForChild("PlayerGui")
local function novo(cls, pai, p) local o = Instance.new(cls); for k, v in pairs(p) do o[k] = v end; o.Parent = pai; return o end
local function canto(o, r) return novo("UICorner", o, { CornerRadius = r or UDim.new(0, 8) }) end
local function linha(o, cor, e) return novo("UIStroke", o, { Color = cor or BORDA, Thickness = e or 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }) end
local function texto(pai, p) local t = { BackgroundTransparency = 1, Font = FONTE, TextColor3 = CLARO, TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left }; for k, v in pairs(p) do t[k] = v end; return novo("TextLabel", pai, t) end
local function botaoDe(pai, p) local t = { BackgroundColor3 = Color3.fromRGB(58, 43, 30), Font = FONTE, TextColor3 = CLARO, TextSize = 17, AutoButtonColor = true }; for k, v in pairs(p) do t[k] = v end; local b = novo("TextButton", pai, t); canto(b); return b end
local function corpo() local c = plr.Character; return c and c:FindFirstChild("HumanoidRootPart"), c end
local function chao(p) local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.RespectCanCollide = true; rp.FilterDescendantsInstances = { plr.Character }; local a = workspace:Raycast(p + Vector3.new(0, 10, 0), Vector3.new(0, -40, 0), rp); return a and a.Position or p, a and a.Normal or Vector3.yAxis end

local cena                                                                 -- passo atual que o servidor mandou
local pasta = novo("Folder", workspace, { Name = "CenaMissao" })
local G = { alvos = {}, geracao = 0 }                                     -- objetos do passo

-- ------------------------------------------------------------------ conversa em estilo cinema (modulo Dialogo)
local Dlg = require(script:WaitForChild("Dialogo")).montar(gui); local dizer = Dlg.dizer

-- ------------------------------------------------------------------ recado curto no alto e tela escura
local rec = texto(gui, { Name = "Recado", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.2), Size = UDim2.new(0.8, 0, 0, 30), TextSize = 24, TextXAlignment = Enum.TextXAlignment.Center, TextTransparency = 1 })
local recS = novo("UIStroke", rec, { Color = Color3.new(0, 0, 0), Thickness = 2, Transparency = 1 }); local nRec = 0
local grande = texto(gui, { Name = "Titulo", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.11), Size = UDim2.new(0.9, 0, 0, 40), TextSize = 34, TextXAlignment = Enum.TextXAlignment.Center, TextTransparency = 1, TextColor3 = OURO }); local graS = novo("UIStroke", grande, { Color = Color3.new(0, 0, 0), Thickness = 2, Transparency = 1 })
local function recado(t, titulo, dura)
	nRec += 1; local n = nRec; rec.Text = t or ""; grande.Text = titulo or ""
	for _, o in ipairs({ { rec, "TextTransparency", 0 }, { recS, "Transparency", 0.25 }, { grande, "TextTransparency", 0 }, { graS, "Transparency", 0.25 } }) do TS:Create(o[1], TweenInfo.new(0.3), { [o[2]] = o[3] }):Play() end
	task.delay(dura or 2.6, function() if nRec == n then for _, o in ipairs({ { rec, "TextTransparency" }, { recS, "Transparency" }, { grande, "TextTransparency" }, { graS, "Transparency" } }) do TS:Create(o[1], TweenInfo.new(0.5), { [o[2]] = 1 }):Play() end end end)
end
local preto = novo("Frame", gui, { Name = "Escuro", Size = UDim2.new(1, 0, 1, 200), Position = UDim2.fromOffset(0, -100), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, ZIndex = 20, Visible = false }); local pretoT = texto(preto, { Size = UDim2.fromScale(1, 1), TextSize = 24, TextXAlignment = Enum.TextXAlignment.Center, TextTransparency = 1, ZIndex = 21, TextWrapped = true })
local function escuro(t) preto.Visible = true; pretoT.Text = t or ""; TS:Create(preto, TweenInfo.new(0.5), { BackgroundTransparency = 0 }):Play(); TS:Create(pretoT, TweenInfo.new(0.5), { TextTransparency = 0 }):Play(); task.delay(3.2, function() TS:Create(preto, TweenInfo.new(0.8), { BackgroundTransparency = 1 }):Play(); TS:Create(pretoT, TweenInfo.new(0.5), { TextTransparency = 1 }):Play(); task.wait(0.9); preto.Visible = false end) end

-- ------------------------------------------------------------------ objetivo ao lado da bussola + marca no mundo
local quadro = novo("Frame", gui, { Name = "Objetivo", Visible = false, Position = UDim2.fromOffset(58, 52), Size = UDim2.fromOffset(250, 40), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = COURO, BackgroundTransparency = 0.25 }); canto(quadro)
novo("UIListLayout", quadro, { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 1) }); novo("UIPadding", quadro, { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 6) })
local qNome = texto(quadro, { Name = "Missao", LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 17), TextSize = 14, TextColor3 = OURO, TextTruncate = Enum.TextTruncate.AtEnd })
local qObj = texto(quadro, { Name = "Passo", LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextSize = 15, TextWrapped = true })
local qDist = texto(quadro, { Name = "Distancia", LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 16), TextSize = 13, TextColor3 = FRACO })
local qIr = botaoDe(quadro, { Name = "IrJunto", LayoutOrder = 4, Visible = false, Size = UDim2.new(1, 0, 0, 34), Text = "Ir junto", TextSize = 16, TextColor3 = OURO }); linha(qIr, BORDA, 1.5)
qIr.Activated:Connect(function() remoto:FireServer("carona") end)
local ponta = novo("Part", nil, { Name = "MarcaMissao", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one })
local bb = novo("BillboardGui", ponta, { Size = UDim2.fromOffset(20, 20), AlwaysOnTop = true, LightInfluence = 0, StudsOffsetWorldSpace = Vector3.new(0, 7, 0) }); local los = novo("Frame", bb, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.66, 0.66), Rotation = 45, BackgroundColor3 = OURO, BorderSizePixel = 0 }); linha(los, COURO, 2)

-- barra (chefe, defesa)
local barra = novo("Frame", gui, { Name = "Barra", Visible = false, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 14), Size = UDim2.new(0.42, 0, 0, 34), BackgroundTransparency = 1 }); novo("UISizeConstraint", barra, { MaxSize = Vector2.new(380, 34) })
local bT = texto(barra, { Size = UDim2.new(1, 0, 0, 20), TextSize = 18, TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = OURO, TextStrokeTransparency = 0.4 }); local bF = novo("Frame", barra, { Position = UDim2.fromOffset(0, 22), Size = UDim2.new(1, 0, 0, 10), BackgroundColor3 = ESCURO, BackgroundTransparency = 0.2, BorderSizePixel = 0 }); canto(bF, UDim.new(0, 4)); linha(bF, BORDA, 1.5); local bG = novo("Frame", bF, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(186, 62, 44), BorderSizePixel = 0 }); canto(bG, UDim.new(0, 4))

-- ------------------------------------------------------------------ minijogo "na hora certa"
local mini = novo("TextButton", gui, { Name = "Mini", Visible = false, Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -36), Size = UDim2.new(0.8, 0, 0, 112), BackgroundColor3 = COURO, BackgroundTransparency = 0.05 }); canto(mini, UDim.new(0, 12)); linha(mini, BORDA, 3); novo("UISizeConstraint", mini, { MaxSize = Vector2.new(440, 112) })
local mT = texto(mini, { Position = UDim2.fromOffset(0, 8), Size = UDim2.new(1, 0, 0, 24), TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = OURO, TextSize = 20 }); local mP = texto(mini, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -6), Size = UDim2.new(1, 0, 0, 20), TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = FRACO, TextSize = 15 })
local mB = novo("Frame", mini, { Position = UDim2.new(0, 24, 0, 42), Size = UDim2.new(1, -48, 0, 26), BackgroundColor3 = ESCURO, BorderSizePixel = 0 }); canto(mB, UDim.new(0, 6)); local mZ = novo("Frame", mB, { Name = "Zona", BackgroundColor3 = OURO, BackgroundTransparency = 0.25, BorderSizePixel = 0, Size = UDim2.fromScale(0.2, 1) }); canto(mZ, UDim.new(0, 5)); local mA = novo("Frame", mB, { Name = "Ponteiro", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(0, 5, 1, 10), BackgroundColor3 = CLARO, BorderSizePixel = 0 }); canto(mA, UDim.new(0, 3))
local jogo
local function zona(j) j.w = math.max(0.13, 0.25 - j.n * 0.028); j.z = 0.08 + math.random() * (0.84 - j.w); mZ.Size = UDim2.fromScale(j.w, 1); mZ.Position = UDim2.fromScale(j.z, 0) end
local function pararMini() jogo = nil; mini.Visible = false; if not Dlg.aberto then PPS.Enabled = true end end
local function minijogo(i) if jogo then return end; jogo = { i = i, n = 0, alvo = cena.vezes or 3, t0 = os.clock(), v = 0.62, bloq = os.clock() + 0.25 }; mT.Text = cena.nome or "Na hora certa"; mP.Text = "Toque quando o ponteiro entrar no dourado"; zona(jogo); mini.Visible = true; PPS.Enabled = false; remoto:FireServer("tocar", i) end
local function bater()
	local j = jogo; if not j or os.clock() < j.bloq then return end; j.bloq = os.clock() + 0.28
	local x = j.x or 0
	local bom = x >= j.z - 0.012 and x <= j.z + j.w + 0.012; mini:SetAttribute("Bateu", (math.abs(mini:GetAttribute("Bateu") or 0) + 1) * (bom and 1 or -1))      -- som do minijogo (Missoes_Sons)
	if bom then
		j.n += 1; mZ.BackgroundColor3 = Color3.fromRGB(150, 200, 110); task.delay(0.15, function() mZ.BackgroundColor3 = OURO end); j.v += 0.07
		if j.n >= j.alvo then local i = j.i; mP.Text = "Pronto!"; j.bloq = os.clock() + 9; task.delay(0.25, function() remoto:FireServer("tocar", i, "feito"); pararMini() end) else mP.Text = j.n .. " de " .. j.alvo; zona(j) end
	else j.n = math.max(0, j.n - 1); mZ.BackgroundColor3 = Color3.fromRGB(190, 80, 60); task.delay(0.15, function() mZ.BackgroundColor3 = OURO end); mP.Text = "Quase. " .. j.n .. " de " .. j.alvo; zona(j) end
end
if RunS:IsStudio() then novo("BindableEvent", mini, { Name = "Teste" }).Event:Connect(bater); end      -- so no Studio: testes automaticos
mini.MouseButton1Down:Connect(bater); UIS.InputBegan:Connect(function(i) if jogo and (i.KeyCode == Enum.KeyCode.E or i.KeyCode == Enum.KeyCode.Space or i.KeyCode == Enum.KeyCode.ButtonA) then bater() end end)

-- ------------------------------------------------------------------ objetos e pessoas do passo (so nesta tela)
local SIMB = { pedra = CFrame.new(0, 1.35, -0.62), caixote = CFrame.new(0, 1.15, -1.18), toco = CFrame.new(0, 0.95, -1.12), saco = CFrame.new(0, 0.62, -0.9) }
local function fazer(nome, cf, simb)
	if nome == "fogo" then
		local m = novo("Model", nil, { Name = "fogo" }); local p = novo("Part", m, { Name = "Raiz", Size = Vector3.new(3, 1, 3), Transparency = 1, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CFrame = cf + Vector3.new(0, 0.6, 0) }); m.PrimaryPart = p; novo("Fire", p, { Size = 9, Heat = 9 }); novo("PointLight", p, { Color = Color3.fromRGB(255, 140, 50), Range = 16, Brightness = 2 }); return m
	end
	local b = OBJ:FindFirstChild(nome); if not b then return nil end
	local m = b:Clone(); m:PivotTo(cf)
	local ex = nome == "alavanca" and "alavanca_braco" or nome == "comporta" and "comporta_folha" or nil
	if ex then local e = OBJ[ex]:Clone(); e.Name = "Movel"; e:PivotTo(cf * (nome == "alavanca" and CFrame.new(0, 0.7, 0) * CFrame.Angles(math.rad(-35), 0, 0) or CFrame.new())); e.Parent = m; m:SetAttribute("Base", cf) end
	if simb then local e = OBJ:FindFirstChild("simb_" .. simb); if e then e = e:Clone(); e.Name = "Simbolo"; if nome == "saco" or nome == "toco" then e:ScaleTo(0.8) end; e:PivotTo(cf * (SIMB[nome] or CFrame.new(0, 1.2, -1))); e.Parent = m end end
	if nome == "poste" then local l = m:FindFirstChild("luz"); if l then novo("PointLight", l, { Color = Color3.fromRGB(255, 180, 90), Range = 16, Brightness = 1.4 }) end end
	return m
end
local PARADO, CORRE = "rbxassetid://507766388", "rbxassetid://913376220"
local function tocarAnim(m, id, vel) local a = m:FindFirstChildWhichIsA("Animator", true); if not a then return end; local x = Instance.new("Animation"); x.AnimationId = id; local ok, t = pcall(function() return a:LoadAnimation(x) end); if ok and t then t.Looped = true; t:Play(0.2); if vel then t:AdjustSpeed(vel) end; return t end end
local function pessoa(id, p, base, anim) local b = PES:FindFirstChild(base or id); if not b then return nil end; local m = b:Clone(); m.Name = "Ator_" .. id; m:PivotTo(CFrame.new(p[1], p[2] + 3.2 * m:GetScale(), p[3]) * CFrame.Angles(0, p[4] or 0, 0)); m.Parent = pasta; tocarAnim(m, anim or PARADO); return m end
local function aviso(pai, t, seg, obj) return novo("ProximityPrompt", pai, { Name = "Agir", ActionText = t, ObjectText = obj or "", HoldDuration = seg or 0, MaxActivationDistance = 10, RequiresLineOfSight = false, KeyboardKeyCode = Enum.KeyCode.E }) end
local function luz(m, on)
	local l = m:FindFirstChild("luz"); if l then l.Color = on and Color3.fromRGB(255, 190, 90) or Color3.fromRGB(44, 38, 34); l.Material = on and Enum.Material.Neon or Enum.Material.SmoothPlastic; local p = l:FindFirstChildOfClass("PointLight"); if p then p.Enabled = on end end
	local mv = m:FindFirstChild("Movel"); if mv and m.Name == "comporta" then mv:PivotTo(m:GetAttribute("Base") * CFrame.new(0, on and 1.9 or 0, 0)) end
end
local function brilho(m) local h = novo("Highlight", m, { FillColor = OURO, FillTransparency = 0.45, OutlineColor = OURO, OutlineTransparency = 0.1, DepthMode = Enum.HighlightDepthMode.Occluded }); TS:Create(h, TweenInfo.new(0.7), { FillTransparency = 1, OutlineTransparency = 1 }):Play(); task.delay(0.75, function() h:Destroy() end) end
local function sumir(m, t) for _, x in ipairs(m:GetDescendants()) do if x:IsA("BasePart") then TS:Create(x, TweenInfo.new(t or 0.5), { Transparency = 1 }):Play(); x.CanCollide = false elseif x:IsA("Fire") or x:IsA("PointLight") then x.Enabled = false end end; task.delay((t or 0.5) + 0.1, function() m:Destroy() end) end

local PEQUENO = { corda = 1.5, pegada_bota = 2, pegada_casco = 2, rastro_roda = 1.3, folha = 1.7, mapa = 1.6, livro = 1.5, bolsa = 1.5, frasco = 1.5, sino = 1.15, pedra = 1.25, saco = 1.25, ferramentas = 1.3, cesto = 1.2, erva = 1.3, pilao = 1.3, velas = 1.25 }
local function faisca(pai, taxa) return novo("ParticleEmitter", pai, { Name = "Faisca", Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(OURO), LightEmission = 0.7, Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.3, 0.32), NumberSequenceKeypoint.new(1, 0) }), Transparency = NumberSequence.new(0.15), Lifetime = NumberRange.new(1, 1.6), Rate = taxa or 4, Speed = NumberRange.new(0.8, 1.6), SpreadAngle = Vector2.new(25, 25), Acceleration = Vector3.new(0, 0.4, 0), Rotation = NumberRange.new(0, 360) }) end   -- brilho discreto: a pista aparece no capim alto
local SOME = { ["Pegar"] = true, ["Colher"] = true, ["Recolher"] = true, ["Soltar"] = true, ["Desarmar"] = true }
local function feito(i, animar)                                            -- alvo i resolvido
	local a = G.alvos[i]; if not a or a.ok then return end; a.ok = true
	if a.pr then a.pr:Destroy(); a.pr = nil end; if a.br then a.br.Enabled = false end; if not a.m then return end
	if animar then brilho(a.m) end
	local ac, n = cena and cena.acao, a.m.Name
	if n == "velas" and ac == "Apagar" then for _, x in ipairs(a.m:GetDescendants()) do if x.Name == "chama" then x.Transparency = 1 end end
	elseif n == "poste" then luz(a.m, true)
	elseif n == "jaula" and animar then                                       -- o bicho sai correndo
		local b = OBJ.filhote:Clone(); b:ScaleTo(0.62); for _, x in ipairs(b:GetDescendants()) do if x:IsA("BasePart") then x.CanCollide = false end end; b.Parent = pasta; local dir = CFrame.Angles(0, (cena.alvos[i][1][4] or 0) + math.random() - 0.5, 0) * Vector3.new(0, 0, -1)
		task.spawn(function() local t0 = os.clock(); while os.clock() - t0 < 2.6 and b.Parent do local f = os.clock() - t0; local p = a.p + dir * (f * 19); local c = chao(p + Vector3.new(0, 3, 0)); local at = c + Vector3.new(0, 1.9 + math.abs(math.sin(f * 11)) * 1.1, 0); b:PivotTo(CFrame.lookAt(at, at + dir)); RunS.Heartbeat:Wait() end; if b.Parent then sumir(b, 0.4) end end)
	elseif n == "alavanca" then local mv = a.m:FindFirstChild("Movel"); if mv then mv:PivotTo(a.m:GetAttribute("Base") * CFrame.new(0, 0.7, 0) * CFrame.Angles(math.rad(40), 0, 0)) end
	elseif SOME[ac or ""] or n == "fogo" or (cena and cena.t == "habilidade" and (n == "entulho" or n == "corda")) or (cena and cena.t == "corrida") then local m = a.m; a.m = nil; task.delay(animar and 0.25 or 0, function() sumir(m, 0.4) end) end
end

local function limparCena() G.geracao += 1; G.mostrando = nil; for _, c in ipairs(pasta:GetChildren()) do c:Destroy() end; G.alvos = {}; G.ator = nil; G.corredor = nil; G.seguidor = nil; G.fim = nil; if jogo then pararMini() end; barra.Visible = false; ponta.Parent = nil; if G.cor then G.cor:Destroy(); G.cor = nil end end
local function pegadas(i)                                                  -- desenha o trecho que leva ao alvo i
	local a, b = G.alvos[i - 1], G.alvos[i]; if not b or not cena.alvos[i][2] or b.pg then return end; b.pg = true
	local nome = cena.alvos[i][2]; if nome == "poste" then return end
	local p0 = a and a.p or (b.p + CFrame.Angles(0, cena.alvos[i][1][4], 0) * Vector3.new(0, 0, 26)); local d = (b.p - p0) * PLANO; local n = math.floor(d.Magnitude / (nome == "rastro_roda" and 5 or 6.5)); local gz = G.geracao
	task.spawn(function() for k = 1, n do if G.geracao ~= gz then return end
		local s = p0 + (b.p - p0) * (k / n) + (nome == "rastro_roda" and Vector3.zero or d.Unit:Cross(Vector3.yAxis) * ((k % 2 == 0 and 1 or -1) * 0.7)); local c, no = chao(s); local m = OBJ[nome]:Clone(); if nome ~= "rastro_roda" then m:ScaleTo(1.9) end
		local fr = (d - no * d:Dot(no)).Unit; m:PivotTo(CFrame.lookAt(c + no * 0.06, c + no * 0.06 + fr, no)); m.Parent = pasta; if k % 2 == 0 then faisca(m.PrimaryPart, 1.6) end; if k % 6 == 0 then task.wait() end end end)
end

local ROT = { achar = "Examinar", identificar = "Examinar", procurar = "Pegar", habilidade = "Mexer", furtivo = "Pegar", ordem = "Tocar", luzes = "Mexer", escolha = "Examinar" }
local PASSA = { corrida = true, rastro = true, perseguir = true, ir = true }
local function montar(d)
	limparCena(); cena = d; quadro.Visible = d ~= nil; if not d then return end
	local o = d.obj or ""
	if d.itens then for _, q in ipairs(d.itens) do o ..= "\n" .. q.nome .. ": " .. math.min(q.tenho, q.n) .. "/" .. q.n end end
	qNome.Text = d.mis; qObj.Text = o; qDist.Text = ""
	G.fim = d.resta and os.clock() + d.resta or nil
	if d.ator then G.ator = pessoa(d.ator[1], d.ator[2], d.ator[4]); if G.ator and d.t ~= "proteger" then local pr = aviso(G.ator.HumanoidRootPart, "Falar", 0, d.ator[3]); local id = d.ator[1]; pr.Triggered:Connect(function() remoto:FireServer("falar", id) end) end end
	if d.alvos then
		local iguais = true; for i = 2, #d.alvos do if d.alvos[i][4] ~= d.alvos[1][4] then iguais = false end end
		for i, a in ipairs(d.alvos) do
			local p = V3(a[1]); local cf = CFrame.new(p) * CFrame.Angles(0, a[1][4] or 0, 0); local q = { p = p }
			if a[2] and (not (d.t == "rastro" or d.t == "perseguir" or d.t == "ir") or a[2] == "poste") then q.m = fazer(a[2], cf, a[5] or nil); if q.m then if PEQUENO[a[2]] then q.m:ScaleTo(PEQUENO[a[2]]) end; q.m.Parent = pasta end end
			if q.m and a[2] == "poste" then luz(q.m, d.t == "ordem") end
			if d.t == "luzes" and q.m then luz(q.m, d.luz[i]) end
			G.alvos[i] = q
			if a[3] then feito(i, false)
			elseif q.m and not PASSA[d.t] then
				local t = d.t == "ordem" and not iguais and a[4] or d.acao or ROT[d.t] or "Usar"
				local alvo = q.m.PrimaryPart or q.m:FindFirstChildWhichIsA("BasePart"); local at = novo("Attachment", alvo, { Name = "P", CFrame = CFrame.new(0, 1.4, 0) }); q.pr = aviso(at, t, d.t == "furtivo" and 1 or (d.t == "ordem" or d.t == "luzes") and 0 or 0.35)
				q.pr.MaxActivationDistance = d.t == "furtivo" and 8 or 10; if PEQUENO[a[2]] and d.t ~= "ordem" then q.br = faisca(at) end
				q.pr.Triggered:Connect(function() if d.t == "habilidade" then minijogo(i) else remoto:FireServer("tocar", i) end end)
			end
		end
		if d.t == "rastro" then local n = 1; for i in ipairs(G.alvos) do if G.alvos[i].ok then n = i + 1 end end; pegadas(n); pegadas(n + 1) end
	end
	if d.corredor and d.alvos[1] then G.corredor = pessoa(d.corredor, d.alvos[1][1], nil, CORRE) end
	if d.seguidor then local r = corpo(); G.seguidor = fazer(d.seguidor, r and r.CFrame * CFrame.new(3, -1, 6) or CFrame.new()); if G.seguidor then G.seguidor:ScaleTo(0.5); G.seguidor.Parent = pasta end end
	for _, q in ipairs(G.alvos) do if q.m and q.m.Name == "filhote" then q.m:ScaleTo(0.5); q.m:PivotTo(CFrame.new(q.p + Vector3.new(0, 1.55, 0)) * CFrame.Angles(0, math.random() * 6, 0)) end end
	local gz = G.geracao
	if d.mostra then task.delay(1.2, function() G.mostrar(gz) end) end
	if d.dica and (d.t == "ordem" or d.t == "luzes" or d.t == "identificar") then task.spawn(function() while G.geracao == gz do local r = corpo(); if r and d.area and ((r.Position - V3(d.area)) * PLANO).Magnitude < d.area[4] + 16 then dizer({ linhas = { d.dica } }); break end; task.wait(0.3) end end) end
end
function G.piscar(i, cor)
	local a = G.alvos[i]; if not a or not a.m then return end; local h = novo("Highlight", a.m, { FillColor = cor or OURO, FillTransparency = 0.25, OutlineColor = cor or OURO, DepthMode = Enum.HighlightDepthMode.Occluded }); TS:Create(h, TweenInfo.new(0.55), { FillTransparency = 1, OutlineTransparency = 1 }):Play(); task.delay(0.6, function() h:Destroy() end)
	if a.m.Name == "sino" then local s = a.m:FindFirstChild("latao"); if s then a.cs = a.cs or s.CFrame; for _, g in ipairs({ 16, -12, 7, 0 }) do s.CFrame = a.cs * CFrame.new(0, 0.7, 0) * CFrame.Angles(math.rad(g), 0, 0) * CFrame.new(0, -0.7, 0); task.wait(0.09) end end end
end
function G.mostrar(gz)                                                     -- toca a sequencia para o jogador repetir
	while G.geracao == gz do local r = corpo(); if r and cena.area and ((r.Position - V3(cena.area)) * PLANO).Magnitude < cena.area[4] + 14 and not Dlg.aberto then break end; task.wait(0.3) end
	if G.geracao ~= gz or G.mostrando then return end; G.mostrando = true; recado("Observe a ordem"); task.wait(0.9)
	for _, i in ipairs(cena and cena.mostra or {}) do if G.geracao ~= gz then break end; task.spawn(G.piscar, i); task.wait(0.85) end
	if G.geracao == gz then G.mostrando = nil; recado("Agora repita") end
end

-- ------------------------------------------------------------------ moradores fixos
local marcasNpc = {}
local function marcaNpc(m)
	local id = m:GetAttribute("Pessoa"); local h = m:FindFirstChild("Head"); if not h then return end; local e = marcasNpc[id]; local b = h:FindFirstChild("MarcaHist"); if not e then if b then b:Destroy() end return end
	if not b then b = novo("BillboardGui", h, { Name = "MarcaHist", Size = UDim2.fromScale(1.6, 1.6), StudsOffset = Vector3.new(0, 2.9, 0), MaxDistance = 130, LightInfluence = 0 }); texto(b, { Name = "T", Size = UDim2.fromScale(1, 1), TextScaled = true, TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.2 }) end
	b.T.Text = e == "nova" and "!" or "…"; b.T.TextColor3 = e == "nova" and OURO or CLARO
end
local function morador(m)
	task.spawn(function()
		local r = m:WaitForChild("HumanoidRootPart", 20); if not r or r:FindFirstChild("Falar") then return end; m:WaitForChild("Head", 10); tocarAnim(m, PARADO)
		local qd = m:GetAttribute("Quadro"); local pr = aviso(r, qd and "Ler" or "Falar", 0, m:GetAttribute("Nome")); pr.Name = "Falar"; local id = m:GetAttribute("Pessoa")
		pr.Triggered:Connect(function() remoto:FireServer("falar", id) end); marcaNpc(m)
	end)
end
for _, m in ipairs(CS:GetTagged("PessoaMissao")) do morador(m) end; CS:GetInstanceAddedSignal("PessoaMissao"):Connect(morador)

-- ------------------------------------------------------------------ inimigos: braco, queda, luz do vigia
local poses, cones = {}, {}
local function semCone(m) if cones[m] then for _, x in pairs(cones[m]) do x:Destroy() end; cones[m] = nil end end
local function inimigo(m)
	if not m:IsA("Model") or m:GetAttribute("Escolta") then return end
	task.spawn(function() local r = m:WaitForChild("HumanoidRootPart", 10); if not r then return end; m:WaitForChild("RightUpperArm", 5); m:WaitForChild("LowerTorso", 5)
		local q = { om = m:FindFirstChild("RightShoulder", true), raiz = m:FindFirstChild("Root", true), be = m.Name == "besteiro" }; poses[m] = q
		local function prep() local v = m:GetAttribute("Prep"); if v then q.t0 = os.clock(); q.dur = math.max((v % 1) * 10, 0.2); q.golpe = nil elseif q.t0 then q.t0 = nil; q.golpe = os.clock() end end
		m:GetAttributeChangedSignal("Prep"):Connect(prep)
		local function some(caiu) if caiu then q.caiu = os.clock() end; task.delay(caiu and 1.3 or 0, function() for _, x in ipairs(m:GetDescendants()) do if x:IsA("BasePart") or x:IsA("Decal") then TS:Create(x, TweenInfo.new(1), { Transparency = 1 }):Play() end end end) end
		m:GetAttributeChangedSignal("Caiu"):Connect(function() some(true) end); m:GetAttributeChangedSignal("Some"):Connect(function() some(false) end)
		local function vigia() if m:GetAttribute("Vigia") then if cones[m] then return end; local c = {}; for _, s in ipairs({ 1, -1 }) do c[s] = novo("WedgePart", workspace, { Name = "LuzVigia", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Material = Enum.Material.Neon, Color = Color3.fromRGB(255, 214, 130), Transparency = 0.82, Size = Vector3.new(0.12, 19, 13) }) end; cones[m] = c else semCone(m) end end
		m:GetAttributeChangedSignal("Vigia"):Connect(vigia); vigia(); m:GetAttributeChangedSignal("Susto"):Connect(function() local c = cones[m]; if c then local s = m:GetAttribute("Susto") or 0; for _, x in pairs(c) do x.Color = Color3.fromRGB(255, 214, 130):Lerp(Color3.fromRGB(255, 60, 40), s); x.Transparency = 0.82 - s * 0.25 end end end)
	end)
end
task.spawn(function() local f = workspace:WaitForChild("Missoes_Inimigos", 60); if not f then return end; for _, m in ipairs(f:GetChildren()) do inimigo(m) end; f.ChildAdded:Connect(inimigo); f.ChildRemoved:Connect(function(m) poses[m] = nil; semCone(m) end) end)
RunS.PreSimulation:Connect(function()
	local t = os.clock()
	for m, q in pairs(poses) do
		if q.om then
			if q.t0 then local f = math.min((t - q.t0) / (q.dur * 0.55), 1); q.om.Transform = CFrame.Angles(math.rad(q.be and 88 * f or 165 * f), 0, 0)
			elseif q.golpe then local f = (t - q.golpe) / 0.22; if f > 1.6 then q.golpe = nil else q.om.Transform = CFrame.Angles(math.rad(q.be and 88 or 165 - 145 * math.min(f, 1)), 0, 0) end end
		end
		if q.caiu and q.raiz then local f = math.min((t - q.caiu) / 0.45, 1); q.raiz.Transform = CFrame.new(0, -2.1 * f, 0) * CFrame.Angles(math.rad(88 * f * f), 0, 0) end
	end
end)

local function efeito(d)
	local tipo = d[1]
	local function chapa() return novo("Part", workspace, { Name = "AvisoGolpe", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Material = Enum.Material.Neon, Color = Color3.fromRGB(230, 70, 44), Transparency = 0.72 }) end
	if tipo == "circulo" then local a = chapa(); a.Shape = Enum.PartType.Cylinder; a.Size = Vector3.new(0.15, d[3] * 2, d[3] * 2); a.CFrame = CFrame.new(d[2] + Vector3.new(0, 0.2, 0)) * CFrame.Angles(0, 0, math.pi / 2); local b = a:Clone(); b.Transparency = 0.5; b.Size = Vector3.new(0.2, 0.5, 0.5); b.Parent = workspace; TS:Create(b, TweenInfo.new(d[4], Enum.EasingStyle.Linear), { Size = Vector3.new(0.2, d[3] * 2, d[3] * 2) }):Play(); task.delay(d[4], function() a:Destroy(); b:Destroy() end)
	elseif tipo == "linha" then local a, b = d[2], d[3]; local x = chapa(); x.Size = Vector3.new(d[4], 0.15, (b - a).Magnitude); x.CFrame = CFrame.lookAt((a + b) / 2, b) + Vector3.new(0, d[4] > 3 and 0.3 or 0, 0); task.delay(d[5], function() x:Destroy() end)
	elseif tipo == "virote" then local m = OBJ.virote:Clone(); m:PivotTo(CFrame.lookAt(d[2], d[3])); m.Parent = workspace; task.spawn(function() local t0, T = os.clock(), (d[3] - d[2]).Magnitude / 170; while os.clock() - t0 < T do m:PivotTo(CFrame.lookAt(d[2]:Lerp(d[3], (os.clock() - t0) / T), d[3] + (d[3] - d[2]).Unit)); RunS.Heartbeat:Wait() end; task.wait(0.8); m:Destroy() end)
	elseif tipo == "impacto" then local p = novo("Part", workspace, { Anchored = true, CanCollide = false, CanQuery = false, Transparency = 1, Size = Vector3.new(d[3] * 1.4, 0.2, d[3] * 1.4), CFrame = CFrame.new(d[2]) }); local e = novo("ParticleEmitter", p, { Enabled = false, Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(150, 134, 112)), Size = NumberSequence.new(1.5, 4), Transparency = NumberSequence.new(0.4, 1), Lifetime = NumberRange.new(0.5, 0.9), Speed = NumberRange.new(4, 9) }); e:Emit(26); G.tremor = os.clock() + 0.3; task.delay(1.2, function() p:Destroy() end)
	elseif tipo == "grito" then recado("\"Ajudem aqui, seus inúteis!\"") end
end

-- ------------------------------------------------------------------ Diario: aba Historias
local tabH, desenharH
task.spawn(function()
	local ex = plr.PlayerGui:WaitForChild("Exploracao", 60); local painel = ex and ex:WaitForChild("Diario", 30); if not painel then return end
	local bio, fol = painel:WaitForChild("Biomas"), painel:WaitForChild("Folha"); for _, c in ipairs(painel:GetChildren()) do if c:IsA("TextLabel") and c.Text:find("Diário") then c.Visible = false end end
	local quadroH = novo("Frame", painel, { Name = "Historias", Visible = false, Position = UDim2.fromOffset(12, 48), Size = UDim2.new(1, -24, 1, -60), BackgroundTransparency = 1 })
	local li = novo("ScrollingFrame", quadroH, { Name = "Lista", Size = UDim2.new(0.42, -4, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4, ScrollBarImageColor3 = BORDA, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new() }); novo("UIListLayout", li, { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder })
	local fo = novo("ScrollingFrame", quadroH, { Name = "Texto", Position = UDim2.new(0.42, 4, 0, 0), Size = UDim2.new(0.58, -4, 1, 0), BackgroundColor3 = ESCURO, BackgroundTransparency = 0.2, BorderSizePixel = 0, ScrollBarThickness = 4, ScrollBarImageColor3 = BORDA, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new() }); canto(fo); novo("UIListLayout", fo, { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }); novo("UIPadding", fo, { PaddingLeft = UDim.new(0, 12), PaddingTop = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) })
	local abas = {}; local sel
	local function mostrar(q) for k, b in pairs(abas) do b.BackgroundColor3 = k == q and BORDA or Color3.fromRGB(58, 43, 30) end; quadroH.Visible = q == "h"; bio.Visible = q == "l"; fol.Visible = q == "l"; if q == "h" then desenharH() end end
	abas.l = botaoDe(painel, { Name = "AbaLugares", Position = UDim2.fromOffset(14, 8), Size = UDim2.fromOffset(92, 32), Text = "Lugares" }); abas.h = botaoDe(painel, { Name = "AbaHistorias", Position = UDim2.fromOffset(112, 8), Size = UDim2.fromOffset(100, 32), Text = "Histórias" })
	abas.l.Activated:Connect(function() mostrar("l") end); abas.h.Activated:Connect(function() mostrar("h") end)
	local function lin(n, t, cor, tam) return texto(fo, { LayoutOrder = n, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = t, TextColor3 = cor or CLARO, TextSize = tam or 16, TextWrapped = true }) end
	local REC = { "arma", "armadura", "escudo" }
	function desenharH()
		if not tabH or not quadroH.Visible then return end
		for _, f in ipairs({ li, fo }) do for _, c in ipairs(f:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end end
		if not sel then sel = tabH.seg ~= "" and tabH.seg or tabH.hist[1].id end; local H
		for i, h in ipairs(tabH.hist) do
			if h.id == sel then H = h end; local on = h.id == sel
			local b = botaoDe(li, { Name = h.id, LayoutOrder = i, Size = UDim2.new(1, -8, 0, 40), Text = "", BackgroundColor3 = on and BORDA or Color3.fromRGB(58, 43, 30) })
			texto(b, { Position = UDim2.fromOffset(h.sec and 20 or 10, 0), Size = UDim2.new(1, h.sec and -58 or -50, 1, 0), Text = h.nome, TextSize = h.sec and 14 or 16, TextTruncate = Enum.TextTruncate.AtEnd })
			texto(b, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 0), Size = UDim2.new(0, 40, 1, 0), TextXAlignment = Enum.TextXAlignment.Right, TextSize = 15, TextColor3 = (h.estado == "feita" or h.estado == "nova") and OURO or FRACO, Text = h.estado == "nova" and "!" or #h.feitas .. "/" .. h.total }); b.Activated:Connect(function() sel = h.id; desenharH() end)
		end
		if not H then return end
		lin(1, H.nome, OURO, 21); lin(2, H.bioma .. (H.sec and "  •  história da vila" or H.rep and "  •  pedido do quadro" or ""), FRACO, 14)
		if H.estado == "nova" then lin(3, "Procure " .. H.npc .. " para começar.")
		elseif H.estado == "andando" then lin(3, H.missao, OURO, 17); lin(4, H.obj or ""); local on = tabH.seg == H.id; local b = botaoDe(fo, { Name = "Seguir", LayoutOrder = 5, Size = UDim2.new(1, 0, 0, 34), Text = on and "Parar de seguir" or "Seguir esta história", TextColor3 = OURO, BackgroundColor3 = on and BORDA or Color3.fromRGB(58, 43, 30) }); b.Activated:Connect(function() remoto:FireServer("seguir", on and "" or H.id) end)
		elseif H.estado == "feita" then lin(3, "História concluída.") elseif H.pistas then lin(3, "Junte pelo menos " .. H.pistas .. " pistas nos biomas e procure " .. H.npc .. ".") end
		if #H.feitas > 0 then lin(6, "Missões concluídas", OURO, 16); for i, f in ipairs(H.feitas) do lin(6 + i, "✓  " .. f) end end
		if H.pista then lin(30, "Pista", OURO, 16); lin(31, H.pista) end
		if H.receita then lin(32, "Projeto guardado: " .. (REC[H.receita] or "")) end
	end
	quadroH:GetPropertyChangedSignal("Visible"):Connect(function() if quadroH.Visible then desenharH() end end)
	mostrar("l"); ex:WaitForChild("Bussola").Activated:Connect(function() if quadroH.Visible then desenharH() end end)
end)

-- so UMA missao fixada na tela: seguir uma historia tira a da pata; fixar uma na pata para de seguir a historia
local RP, fixada
local function soltarPata() if RP and fixada and fixada ~= "" then RP:FireServer("fixar", "") end end
local function ligarPata(r) RP = r; r.OnClientEvent:Connect(function(a, d) if a ~= "lista" or type(d) ~= "table" then return end; local f = d.fixada or ""; local antes = fixada; fixada = f; if f ~= "" and tabH and tabH.seg ~= "" then if antes == "" then remoto:FireServer("seguir", "") else soltarPata() end end end); r:FireServer("pedir") end
task.spawn(function() local r = RS:WaitForChild("MissoesJogador", 120); if r then ligarPata(r) end end)

-- ------------------------------------------------------------------ recados do servidor
local E = {}
function E.cena(d) montar(d) end
function E.diario(d) local antes = tabH and tabH.seg or ""; tabH = d; marcasNpc = d.marcas or {}; for _, m in ipairs(CS:GetTagged("PessoaMissao")) do marcaNpc(m) end; if d.seg ~= "" and d.seg ~= antes then soltarPata() end; if desenharH then desenharH() end end
function E.fala(d) dizer({ npc = d.npc, nome = not (type(d.npc) == "string" and d.npc:sub(1, 7) == "quadro_") and d.nome or nil, linhas = d.f, segura = d.mais, aoFim = function(resp) remoto:FireServer("fim", d.tok, resp) end }) end
function E.nota(t) dizer({ linhas = { t } }) end
function E.pergunta(d) dizer({ npc = d.npc, nome = d.nome, linhas = { { pergunta = d.q, op = d.op, fn = function(k) if Dlg.aberto then Dlg.aberto.espera = true end; remoto:FireServer("responder", d.i, k) end } } }) end
function E.resposta(t) local a = Dlg.aberto; if a and a.espera then a.espera = nil; a.linhas = { t or "" }; a.i = 1; a.segura = true; a.aoFim = function() remoto:FireServer("seguiu") end; Dlg.mostrar() else dizer({ linhas = { t or "" }, aoFim = function() remoto:FireServer("seguiu") end }) end end
function E.examinar(d) dizer({ linhas = { { pergunta = d.texto, op = { "Marcar este", "Deixar" }, fn = function(k) if k == 1 then remoto:FireServer("tocar", d.i, "marcar") end; Dlg.fechar() end } } }) end
function E.alvo(i) feito(i, true); if cena and cena.t == "rastro" then pegadas(i + 1); pegadas(i + 2) end end
function E.ordem(n, i, ok, dica) task.spawn(G.piscar, i, ok and Color3.fromRGB(160, 210, 120) or Color3.fromRGB(210, 80, 60)); if not ok then recado("A ordem não era essa"); if dica then dizer({ linhas = { dica } }) end; if cena and cena.mostra then local gz = G.geracao; task.delay(1.4, function() G.mostrar(gz) end) end end; if cena then G.seq = n end end
function E.luzes(l) for i, v in ipairs(l) do local a = G.alvos[i]; if a and a.m then luz(a.m, v) end end end
function E.recado(t) recado(t) end
function E.relogio(s) G.fim = os.clock() + s end
function E.feita(d) recado("+" .. d.moedas .. " moedas" .. (d.bonus and "   +" .. d.bonus .. " pela história completa" or ""), d.fim and d.hist .. ": concluída" or d.nome, 4.2); if d.pista then task.delay(4.6, function() recado("Está no seu Diário", "Pista: " .. d.pista, 3.6) end) end end
function E.escuro(t) escuro(t) end
function E.progresso(p, amea) barra.Visible = true; bT.Text = amea and "Afaste os mascarados!" or (cena and cena.barra or ""); bG.Size = UDim2.fromScale(p, 1); bG.BackgroundColor3 = amea and Color3.fromRGB(196, 74, 52) or OURO end
function E.aviso(d) efeito(d) end
function E.golpe(m) if m and m.Parent then local h = novo("Highlight", m, { FillColor = Color3.fromRGB(255, 240, 220), FillTransparency = 0.6, OutlineTransparency = 1, DepthMode = Enum.HighlightDepthMode.Occluded }); task.delay(0.1, function() h:Destroy() end) end end
local dor = novo("ColorCorrectionEffect", Lighting, { Name = "DorMissao", TintColor = Color3.new(1, 1, 1) })
function E.ferido() dor.TintColor = Color3.fromRGB(255, 170, 160); TS:Create(dor, TweenInfo.new(0.35), { TintColor = Color3.new(1, 1, 1) }):Play(); G.tremor = os.clock() + 0.15 end
remoto.OnClientEvent:Connect(function(q, ...) local f = E[q]; if f then f(...) end end)

-- ------------------------------------------------------------------ a cada quadro
local tTo, tFx = 0, 0
local function agulhas() local ex = plr.PlayerGui:FindFirstChild("Exploracao"); local b = ex and ex:FindFirstChild("Bussola"); if not b then return end; return b:FindFirstChild("Agulha1"), b:FindFirstChild("Agulha2") end
RunS.RenderStepped:Connect(function(dt)
	local r = corpo(); local t = os.clock(); local cam = workspace.CurrentCamera
	if jogo then local j = jogo; local x = ((t - j.t0) * j.v) % 2; j.x = x > 1 and 2 - x or x; mA.Position = UDim2.fromScale(j.x, 0.5); local a = G.alvos[j.i]; if r and a and (r.Position - a.p).Magnitude > 18 then pararMini() end end
	for m, c in pairs(cones) do local h = m:FindFirstChild("HumanoidRootPart"); if h then local b = CFrame.lookAt(h.Position, h.Position + h.CFrame.LookVector * PLANO); for s, x in pairs(c) do x.CFrame = b * CFrame.fromMatrix(Vector3.new(s * 6.5, -2.7, -9.5), Vector3.new(0, s, 0), Vector3.new(0, 0, -1), Vector3.new(-s, 0, 0)) end end end
	if not r or not cena then return end
	-- alvo mais proximo
	local alvo; local melhor = 1e9; local dentro
	if cena.alvos then
		if cena.fila then for _, a in ipairs(G.alvos) do if not a.ok then alvo = a.p; melhor = ((r.Position - a.p) * PLANO).Magnitude; break end end
		else
			local ar = cena.area; dentro = ar and ((r.Position - V3(ar)) * PLANO).Magnitude < ar[4] + 12
			if dentro then if cena.t == "corrida" or cena.t == "furtivo" then for _, a in ipairs(G.alvos) do if not a.ok then local d = ((r.Position - a.p) * PLANO).Magnitude; if d < melhor then alvo, melhor = a.p, d end end end end
			elseif ar then alvo = V3(ar); melhor = ((r.Position - alvo) * PLANO).Magnitude
			else for _, a in ipairs(G.alvos) do if not a.ok then alvo = a.p; melhor = ((r.Position - a.p) * PLANO).Magnitude end end end
		end
	elseif cena.marca then
		if cena.t == "escolta" then local f = workspace:FindFirstChild("Missoes_Inimigos"); for _, m in ipairs(f and f:GetChildren() or {}) do if m:GetAttribute("Escolta") then alvo = m:GetPivot().Position; melhor = ((r.Position - alvo) * PLANO).Magnitude end end end
		if not alvo then for _, p in ipairs(cena.marca) do local q = V3(p); local d = ((r.Position - q) * PLANO).Magnitude; if d < melhor then alvo, melhor = q, d end end end
	end
	if alvo then ponta.CFrame = CFrame.new(alvo); ponta.Parent = melhor > 12 and workspace or nil else ponta.Parent = nil end
	local a1, a2 = agulhas(); if a1 and a2 then local dir = alvo and cam.CFrame:VectorToObjectSpace((alvo - cam.CFrame.Position) * PLANO); local ang = dir and math.deg(math.atan2(dir.X, -dir.Z)) or 35; a1.Rotation = ang; a2.Rotation = ang + 180 end
	if G.fim then local s = math.max(0, G.fim - t); qDist.Text = ("Tempo: %d s"):format(math.ceil(s)); qDist.TextColor3 = s < 8 and Color3.fromRGB(230, 90, 60) or FRACO
	elseif cena.t == "procurar" and dentro then
		local d = 1e9; for _, a in ipairs(G.alvos) do if not a.ok then d = math.min(d, ((r.Position - a.p) * PLANO).Magnitude) end end; local n = d < 14 and 5 or d < 26 and 4 or d < 44 and 3 or d < 70 and 2 or 1; qDist.Text = ({ "Gelado…", "Frio", "Morno", "Quente!", "É aqui!" })[n]; qDist.TextColor3 = Color3.fromRGB(150, 170, 200):Lerp(Color3.fromRGB(240, 120, 60), (n - 1) / 4)
	else
		qDist.TextColor3 = FRACO
		if alvo and melhor > 12 then qDist.Text = math.floor(melhor / 3) .. " passos"
		elseif cena.alvos and not cena.fila and cena.t ~= "luzes" and cena.t ~= "ordem" and #G.alvos > 1 then local k = 0; for _, a in ipairs(G.alvos) do if a.ok then k += 1 end end; qDist.Text = k .. " de " .. (cena.total or #G.alvos)
		else qDist.Text = "" end
	end
	qIr.Visible = cena.carona ~= nil and melhor > 200 and melhor < 1e8
	-- toque por proximidade
	if t - tTo > 0.12 and PASSA[cena.t] then
		tTo = t; local raio = cena.t == "ir" and 34 or (cena.t == "corrida" and not cena.fila) and 10 or 14; local n = 0
		for i, a in ipairs(G.alvos) do if not a.ok then n += 1; if ((r.Position - a.p) * PLANO).Magnitude < raio then remoto:FireServer("tocar", i) end; if cena.fila and n >= (cena.t == "rastro" and 2 or 1) then break end end end
	end
	-- corredor que foge
	if G.corredor and G.corredor.PrimaryPart then
		local k = 0; for i, a in ipairs(G.alvos) do if a.ok then k = i end end; local pr = G.corredor.PrimaryPart; local lim = math.min(k + 3, #G.alvos); if G.cg ~= G.geracao then G.cg = G.geracao; G.ci = 1 end
		local d = (G.alvos[G.ci].p + Vector3.new(0, 3.2, 0)) - pr.Position; local v = math.clamp(62 - ((r.Position - pr.Position) * PLANO).Magnitude * 0.45, 20, 60)
		if d.Magnitude < v * dt + 0.6 then if G.ci < lim then G.ci += 1 end else local p = pr.Position + d.Unit * v * dt; local f = d * PLANO; G.corredor:PivotTo(f.Magnitude > 0.1 and CFrame.lookAt(p, p + f) or CFrame.new(p)) end
	end
	if G.seguidor then local q = G.seguidor:GetPivot().Position; local d = (r.Position - q) * PLANO; if d.Magnitude > 7 then local p = q + d.Unit * math.min(d.Magnitude - 6.5, dt * math.max(18, d.Magnitude * 1.6)); local c = chao(Vector3.new(p.X, r.Position.Y + 2, p.Z)); G.seguidor:PivotTo(CFrame.lookAt(Vector3.new(p.X, c.Y + 1.55 + math.abs(math.sin(t * 9)) * 0.25, p.Z), Vector3.new(r.Position.X, c.Y + 1.55, r.Position.Z))) end end
	-- clima do passo
	if cena.fx and G.fim then
		if not G.cor then G.cor = novo("ColorCorrectionEffect", Lighting, { Name = "ClimaMissao" }) end
		G.cor.TintColor = cena.fx == "gas" and Color3.fromRGB(205, 235, 190) or cena.fx == "fogo" and Color3.fromRGB(255, 226, 200) or Color3.fromRGB(236, 230, 222)
		if cena.fx == "queda" and t - tFx > 0.3 then tFx = t; G.tremor = t + 0.2; local p = r.Position + Vector3.new(math.random(-26, 26), 0, math.random(-26, 26)) + r.CFrame.LookVector * 16; local c = chao(p); local m = OBJ.entulho:Clone(); m:ScaleTo(0.35 + math.random() * 0.4); for _, x in ipairs(m:GetDescendants()) do if x:IsA("BasePart") then x.CanCollide = false end end; m.Parent = pasta; task.spawn(function() local t0 = os.clock(); local gi = CFrame.Angles(math.random() * 6, math.random() * 6, 0); while os.clock() - t0 < 0.8 and m.Parent do local f = (os.clock() - t0) / 0.8; m:PivotTo(CFrame.new(c + Vector3.new(0, 34 * (1 - f * f), 0)) * gi * CFrame.Angles(f * 5, 0, 0)); RunS.Heartbeat:Wait() end; if m.Parent then m:PivotTo(CFrame.new(c)); efeito({ "impacto", c, 2.5 }); task.wait(5); if m.Parent then sumir(m, 0.6) end end end) end
	end
	-- barra do chefe
	if cena.t == "chefe" then local f = workspace:FindFirstChild("Missoes_Inimigos"); local a; for _, m in ipairs(f and f:GetChildren() or {}) do if m:GetAttribute("Chefe") and not m:GetAttribute("Caiu") then a = m end end; local h = a and a:FindFirstChildOfClass("Humanoid"); barra.Visible = h ~= nil; if h then bT.Text = a:GetAttribute("Chefe"); bG.Size = UDim2.fromScale(math.clamp(h.Health / h.MaxHealth, 0, 1), 1); bG.BackgroundColor3 = Color3.fromRGB(186, 62, 44) end end
end)
RunS:BindToRenderStep("TremorMissao", Enum.RenderPriority.Camera.Value + 5, function() if G.tremor and G.tremor > os.clock() then local f = 0.18; workspace.CurrentCamera.CFrame *= CFrame.new((math.random() - 0.5) * f, (math.random() - 0.5) * f, 0) end end)
remoto:FireServer("pedir")
