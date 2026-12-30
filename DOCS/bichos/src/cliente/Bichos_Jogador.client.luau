-- Bichos_Jogador (cliente, 28/12): roda e cartao do animal do jogador (todos os da base Bichos_Mundo; o que muda de um para outro esta em Bichos_Dados), a pessoa em cima dele (todos veem), a camera e os botoes de quem esta montado.
-- Aqui nada decide regra: cada acao e um pedido e o servidor confere. Usa os modulos comuns MenuRodaAnimal e PainelMeusAnimais.
local Players, RS, Http, Run, UIS, CAS, CS, PPS = game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("HttpService"), game:GetService("RunService"), game:GetService("UserInputService"), game:GetService("ContextActionService"), game:GetService("CollectionService"), game:GetService("ProximityPromptService")
local eu = Players.LocalPlayer; local V = Vector3.new; local XZ = V(1, 0, 1)
local Comum = RS:WaitForChild("Comum", 60); if not Comum then return end; local Dados = require(RS:WaitForChild("Bichos_Dados"))
local Roda = require(Comum:WaitForChild("MenuRodaAnimal")); local Painel = require(Comum:WaitForChild("PainelMeusAnimais"))
local function escala(m) return m:GetAttribute("Escala") or 1 end
local function peca(classe, pai, props) local x = Instance.new(classe); if x:IsA("GuiObject") then x.BorderSizePixel = 0 end; for k, v in pairs(props) do x[k] = v end; x.Parent = pai; return x end
local pg = eu:WaitForChild("PlayerGui")

-- ------------------------------------------------------------------ a pessoa em cima dele: sobe, segue o osso do dorso e desce (em todas as telas)
local seguir = {}; local function suave(k) k = math.clamp(k, 0, 1); return k * k * (3 - 2 * k) end; local TEMPOS = { 0, 0.30, 0.52, 0.78, 1.02, 1.25 }
local function vincular(w)
	local root = w.Part0; local m = root and root:FindFirstAncestorWhichIsA("Model"); local ID = m and m.Name:match("^(.-)_J%d+$"); local b; for _, x in ipairs(m and m:GetDescendants() or {}) do if x:IsA("Bone") and x.Name == (Dados[ID] and Dados[ID].osso or "Coluna1") then b = x end end; if not b then return end
	local cf = b.CFrame; local p = b.Parent; while p and p:IsA("Bone") do cf = p.CFrame * cf; p = p.Parent end; local base = p and p:IsA("BasePart") and root.CFrame:ToObjectSpace(p.CFrame) or CFrame.identity; local c0 = w.C0; seguir[w] = { root = root, osso = b, m = m, c0 = c0, lado = (Dados[ID] and Dados[ID].lado or 6.6) - 1, off = (base * cf):ToObjectSpace(c0) }
end
local function vigiar(plr)
	local function corpo(ch) local r = ch:WaitForChild("HumanoidRootPart", 15); if not r then return end; r.ChildAdded:Connect(function(w) if w.Name == "SelaBicho" then task.defer(vincular, w) end end); local w = r:FindFirstChild("SelaBicho"); if w then vincular(w) end end
	plr.CharacterAdded:Connect(corpo); if plr.Character then task.spawn(corpo, plr.Character) end
end
for _, p in ipairs(Players:GetPlayers()) do vigiar(p) end; Players.PlayerAdded:Connect(vigiar)
Run.PreRender:Connect(function()
	local agora = workspace:GetServerTimeNow()
	for w, s in pairs(seguir) do
		if not w.Parent or not s.root.Parent then seguir[w] = nil; continue end
		local sela = s.root.CFrame:ToObjectSpace(s.osso.TransformedWorldCFrame * s.off); local de, t = w:GetAttribute("De"), agora - (w:GetAttribute("T0") or 0); local ate = w:GetAttribute("Ate")
		if ate then local k = suave((agora - (w:GetAttribute("T1") or 0)) / (w:GetAttribute("DurD") or 0.7)); w.C0 = sela:Lerp(ate, k) + V(0, math.sin(k * math.pi) * 1.2, 0)
		elseif de and t < (w:GetAttribute("Ini") or 0) + (w:GetAttribute("Sobe") or 1) then
			local ini, sobe = w:GetAttribute("Ini") or 0, w:GetAttribute("Sobe") or 1; local K = s.m:GetAttribute("Escala") or 1; local lado = V(w:GetAttribute("Lado") or 1, 0, 0); local olha = CFrame.lookAt(Vector3.zero, -lado); local pe = V(lado.X * s.lado * K, 3.05, sela.Position.Z + 0.4)      -- ao lado da sela, no chao
			if t < ini then                                                    -- ele deita; a pessoa chega ao lado
				local d = (pe - de.Position) * XZ; local dur = math.min(ini, 0.15 + d.Magnitude / 11); local k = suave(t / dur); local anda = d.Magnitude > 0.6 and CFrame.lookAt(Vector3.zero, d) or olha; w.C0 = CFrame.new(de.Position:Lerp(pe, k)) * (k < 0.5 and de.Rotation:Lerp(anda, math.min(1, k * 4)) or anda:Lerp(olha, (k - 0.5) * 2)); continue
			end
			t = (t - ini) * 1.25 / sobe; local f = sela.Position + lado * 2.6 - V(0, 1.4, 0)
			local P = { pe, pe, pe:Lerp(f, 0.6) + V(0, 0.7, 0), f, sela.Position + lado * 1.1 + V(0, 0.8, 0), sela.Position }; local R = { olha, olha, olha, olha, olha:Lerp(sela.Rotation, 0.6), sela.Rotation }; local i = 1; while i < 5 and t > TEMPOS[i + 1] do i += 1 end
			local k = suave((t - TEMPOS[i]) / (TEMPOS[i + 1] - TEMPOS[i])); w.C0 = CFrame.new(P[i]:Lerp(P[i + 1], k)) * R[i]:Lerp(R[i + 1], k)
		else w.C0 = sela end
	end
end)

local function ligar(ID, D)
	local RE = RS:WaitForChild(ID .. "Jogador", 90); local DIR = RS:WaitForChild(ID .. "Jogador_Dir", 90); if not (RE and DIR) then return end
	local ICONE = { sela = "rbxassetid://96244341557107", lua = "rbxassetid://106640856805354", fogueira = "rbxassetid://76678839457807", fechar = "rbxassetid://135508056567540", placa = "rbxassetid://130519625903218", descer = "rbxassetid://108718570240126", correr = "rbxassetid://106439300482766", poderes = D.icones }
	local function meu() local m = workspace:FindFirstChild(ID .. "_J" .. eu.UserId); return m and m.PrimaryPart and m or nil end
	local function dist(m) local h = eu.Character and eu.Character:FindFirstChild("HumanoidRootPart"); return h and ((h.Position - m:GetPivot().Position) * XZ).Magnitude or math.huge end
	local function pedir(acao) RE:FireServer(acao) end

	-- ------------------------------------------------------------------ avisos, roda e cartao
	local gui = peca("ScreenGui", pg, { Name = "Roda" .. ID, ResetOnSpawn = false, DisplayOrder = 6, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
	local aviso = peca("TextLabel", gui, { Name = "Aviso", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 64), Size = UDim2.fromOffset(420, 24), BackgroundTransparency = 1, Font = Enum.Font.Fantasy, TextSize = 17, Text = "", TextColor3 = Color3.fromRGB(240, 224, 190), TextStrokeTransparency = 0.35 })
	local nAviso = 0; local function avisar(t, seg) nAviso += 1; local n = nAviso; aviso.Text = t; task.delay(seg or 2.5, function() if n == nAviso then aviso.Text = "" end end) end
	local function cresceu(m)                                                    -- virada de idade: um brilho curto em volta do corpo
		local p = m and m.PrimaryPart; if not p then return end; local cor = D.brilho; local s = escala(m); local q = peca("Part", workspace, { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = D.corpo * s, CFrame = p.CFrame + V(0, D.corpo.Y * 0.54 * s, 0) })
		local e = peca("ParticleEmitter", q, { Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(cor), LightEmission = 1, Rate = 0, Speed = NumberRange.new(4, 9), Acceleration = V(0, 6, 0), SpreadAngle = Vector2.new(180, 180), Lifetime = NumberRange.new(1, 2.2), Drag = 2, Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.2, 0.6 + s * 0.6), NumberSequenceKeypoint.new(1, 0) }) }); e:Emit(80); game:GetService("Debris"):AddItem(q, 3)
	end
	RE.OnClientEvent:Connect(function(tipo, x) if tipo == "aviso" then avisar(tostring(x)) elseif tipo == "cresceu" then cresceu(x) end end)
	eu:GetAttributeChangedSignal("NoRefugioPessoal"):Connect(function() if not (eu:GetAttribute("NoRefugioPessoal") and eu:GetAttribute("Ovo" .. ID)) then return end; task.wait(3); avisar(D.aviso(eu:GetAttribute("Regiao_" .. D.regiao)), 5) end)
	local function estado(m) if m:GetAttribute("CavaleiroUserId") then return nil end; return m:GetAttribute("Incapacitado") and "caido" or "pe" end
	local function montar(m)                                                     -- anda ate o lado da sela e sobe
		local h, r = eu.Character and eu.Character:FindFirstChildOfClass("Humanoid"), eu.Character and eu.Character:FindFirstChild("HumanoidRootPart"); if not (h and r) then return end; local fim = os.clock() + 3
		while os.clock() < fim and m.Parent and r.Parent do
			local cf, k = m.PrimaryPart.CFrame, escala(m); local q, d; for _, s in ipairs({ -1, 1 }) do local p = (cf * CFrame.new(D.lado * k * s, 0, 0.4 * k)).Position; local x = ((p - r.Position) * XZ).Magnitude; if not d or x < d then q, d = p, x end end; if d < 3 then break end; h:MoveTo(q); task.wait(0.1)
		end; h:MoveTo(r.Position); if m.Parent then pedir("montar") end
	end
	local pe = function(_, e) return e == "pe" end
	local roda = Roda.novo({
		gui = gui, nome = "Menu" .. ID, atributoAberto = "Menu" .. ID .. "Aberto", tema = { placa = ICONE.placa, corNome = Color3.fromRGB(236, 214, 166) }, modelo = meu, estado = estado,
		podeAbrir = function(m) return estado(m) ~= nil and dist(m) <= 14 + D.corpo.Z * 0.55 * escala(m) end,
		acoes = {
			{ nome = "Btn_Montar", icone = ICONE.sela, rotulo = "Montar", visivel = function(m, e) return e == "pe" and m:GetAttribute("PodeMontar") == true end, acao = function(m) task.spawn(montar, m) end },
			{ nome = "Btn_Carinho", icone = ICONE.fechar, rotulo = "Carinho", visivel = function(m, e) return e == "pe" and not m:GetAttribute("Defendendo") end, acao = function() pedir("carinho") end },
			{ nome = "Btn_Descansar", icone = ICONE.lua, rotulo = "Descansar", visivel = function(m, e) return e == "pe" and not m:GetAttribute("Defendendo") end, acao = function() pedir("descansar") end },
			{ nome = "Btn_Parar", icone = ICONE.lua, rotulo = "Parar", visivel = function(m, e) return pe(m, e) and m:GetAttribute("Defendendo") == true end, acao = function() pedir("parar") end },
			{ nome = "Btn_Aparencia", icone = ICONE.fechar, rotulo = "Aparência", visivel = function(m, e) return e == "pe" and eu:GetAttribute("NoRefugioPessoal") == true end, acao = function() eu:SetAttribute("AbrirAparencia" .. ID, true) end },
			{ nome = "Btn_Refugio", icone = ICONE.fogueira, rotulo = "Refúgio", visivel = function() return not eu:GetAttribute("NoRefugioPessoal") end, acao = function() pedir("refugio") end },
			{ nome = "Btn_Fechar", icone = ICONE.fechar, rotulo = "Fechar", visivel = function() return true end, acao = function() end },
		},
	})
	do                                                                           -- a pata do Carinho e o mesmo desenho da roda dos outros animais
		local b = roda.frame:FindFirstChild("Btn_Carinho"); local function redondo(f) peca("UICorner", f, { CornerRadius = UDim.new(0.5, 0) }) end
		if b then local d = peca("Frame", b, { Name = "Simbolo", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.78, 0.78), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 2 }); redondo(d); peca("UIGradient", d, { Color = ColorSequence.new(Color3.fromRGB(84, 56, 34), Color3.fromRGB(40, 26, 17)), Rotation = 70 })
			for _, p in ipairs({ { 0.5, 0.63, 0.4, 0.34, 0 }, { 0.25, 0.45, 0.15, 0.22, -20 }, { 0.41, 0.28, 0.15, 0.23, -6 }, { 0.59, 0.28, 0.15, 0.23, 6 }, { 0.75, 0.45, 0.15, 0.22, 20 } }) do redondo(peca("Frame", d, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(p[1], p[2]), Size = UDim2.fromScale(p[3], p[4]), Rotation = p[5], ZIndex = 3, BackgroundColor3 = Color3.fromRGB(222, 196, 150) })) end end
		for _, n in ipairs({ "Btn_Aparencia", "Btn_Refugio" }) do local q = roda.frame:FindFirstChild(n); if q then q.ZIndex = 3 end end      -- o rotulo fica por cima do X vizinho
		b = roda.frame:FindFirstChild("Btn_Aparencia")                             -- tres pelagens de cores diferentes
		if b then local d = peca("Frame", b, { Name = "Simbolo", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.78, 0.78), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 2 }); redondo(d); peca("UIGradient", d, { Color = ColorSequence.new(Color3.fromRGB(84, 56, 34), Color3.fromRGB(40, 26, 17)), Rotation = 70 })
			for _, p in ipairs({ { 0.34, 0.4, D.trio[1] }, { 0.66, 0.4, D.trio[2] }, { 0.5, 0.64, D.trio[3] } }) do local q = peca("Frame", d, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(p[1], p[2]), Size = UDim2.fromScale(0.36, 0.36), Rotation = 45, ZIndex = 3, BackgroundColor3 = p[3] }); peca("UICorner", q, { CornerRadius = UDim.new(0.28, 0) }); peca("UIStroke", q, { Color = Color3.fromRGB(34, 23, 15), Thickness = 1.5 }) end end
	end
	local retrato = RS:WaitForChild(ID .. "_Retrato", 60); local cartao, info
	local function atualizar()
		local t = eu:GetAttribute("Meu" .. ID); local ok, x = pcall(function() return t and Http:JSONDecode(t) or nil end); x = ok and x or nil; local muda = (x == nil) ~= (info == nil) or x and info and (x.fora ~= info.fora or x.i ~= info.i or x.pele ~= info.pele); info = x; if not muda then return end
		if cartao then pcall(function() cartao:remover() end); cartao = nil end; if not x then return end
		cartao = Painel.registrar({ id = ID, nome = D.nome, ordem = D.ordem, espaco = "guardiao", modelo = function() return info and info.fora and meu() or (retrato and retrato:FindFirstChild(info and info.pele == "lendario" and "lendario" or info and retrato:GetAttribute((tostring(info.pad):gsub("[^%w]", ""))) or D.base)) end,
			lugar = function(m) if not (info and info.fora) then return "refugio" end; return dist(m) <= 65 and "comigo" or "mundo" end, estado = function(m) if info and info.fora and m:GetAttribute("Incapacitado") then return "Caído" end; return info and info.i end,
			chamar = { visivel = function() return info ~= nil and not info.fora end, progresso = function() local e = (info and info.espera or 0) - workspace:GetServerTimeNow(); return e <= 0 and 1 or math.clamp(1 - e / 120, 0, 0.99) end, acao = function() pedir("chamar") end } })
	end
	eu:GetAttributeChangedSignal("Meu" .. ID):Connect(atualizar); atualizar()

	-- ------------------------------------------------------------------ botoes de quem esta montado (couro, como nos dragoes)
	local K = { couro = Color3.fromRGB(38, 28, 20), borda = Color3.fromRGB(120, 88, 52), claro = Color3.fromRGB(236, 224, 200), fraco = Color3.fromRGB(178, 160, 132) }
	local toque = UIS.TouchEnabled and (not UIS.MouseEnabled or workspace:GetAttribute("TesteCelular") == true); local hud = peca("ScreenGui", pg, { Name = ID .. "HUD", ResetOnSpawn = false, Enabled = false, DisplayOrder = 4, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }); local slots = {}; local corre = false
	local PODER = D.poderes; local N = #PODER; local RECARGA = {}
	local function botao(pai, id, tam, x, y, tecla, img, l, c)
		local b = peca("ImageButton", pai, { Name = id, Size = UDim2.fromOffset(tam, tam), Position = UDim2.fromOffset(x, y), BackgroundColor3 = K.couro, BackgroundTransparency = 0.2, AutoButtonColor = false, Image = "", ClipsDescendants = true }); peca("UICorner", b, { CornerRadius = toque and UDim.new(0.5, 0) or UDim.new(0, 10) }); local tr = peca("UIStroke", b, { Color = K.borda, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
		local im = peca("ImageLabel", b, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.86, 0.86), BackgroundTransparency = 1, Image = img }); if l then local z = D.celula or 256; im.ImageRectSize = Vector2.new(z, z); im.ImageRectOffset = Vector2.new(c * z, l * z) end
		local cob = peca("Frame", b, { BackgroundColor3 = Color3.fromRGB(12, 8, 5), BackgroundTransparency = 0.3, Size = UDim2.fromScale(1, 0), ZIndex = 2 }); local tx = peca("TextLabel", b, { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Font = Enum.Font.Fantasy, TextSize = math.floor(tam * 0.34), TextColor3 = K.claro, Text = "", ZIndex = 3 })
		if tecla and not toque then peca("TextLabel", b, { BackgroundTransparency = 1, Position = UDim2.fromOffset(6, 1), Size = UDim2.fromOffset(tam, 16), TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.Fantasy, TextSize = 13, TextColor3 = K.fraco, Text = tecla, ZIndex = 3 }) end
		local s = { b = b, im = im, cob = cob, tx = tx, tr = tr }; slots[id] = s; return s
	end
	local linha = peca("Frame", hud, { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -12), Size = UDim2.fromOffset((N + 1) * 66 - 8, 58) })
	if toque then linha.AnchorPoint = Vector2.new(1, 1); linha.Position = UDim2.new(1, -14, 1, -10); linha.Size = UDim2.fromOffset(250, 176)
		for i, q in ipairs({ { 74, 176, 102 }, { 54, 116, 118 }, { 54, 134, 56 }, { 54, 194, 38 }, { 54, 74, 6 } }) do local p = PODER[i]; if p then botao(linha, p.id, q[1], q[2], q[3], nil, p.img or ICONE.poderes, p.l, p.c) end end; botao(linha, "correr", 46, 64, 128, nil, ICONE.correr); botao(linha, "descer", 42, N > 4 and 14 or 76, N > 4 and 92 or 74, nil, ICONE.descer); if D.mergulha then botao(linha, "sobe", 46, 8, 34, nil, nil); botao(linha, "desce", 46, 8, 126, nil, nil) end
	else for i, p in ipairs(PODER) do botao(linha, p.id, 58, (i - 1) * 66, 0, p.tecla, p.img or ICONE.poderes, p.l, p.c) end; botao(linha, "descer", 58, N * 66, 0, "E", ICONE.descer) end
	for _, id in ipairs({ "correr", "descer" }) do if slots[id] then slots[id].im.ImageColor3 = K.claro; slots[id].im.Size = UDim2.fromScale(0.6, 0.6) end end
	local barras = peca("Frame", hud, { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, toque and -10 or -82), Size = UDim2.fromOffset(toque and 200 or (N + 1) * 66 - 8, 22) })
	local function barra(y, a, cor) local f = peca("Frame", barras, { Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, a), BackgroundColor3 = K.couro, BackgroundTransparency = 0.25 }); peca("UICorner", f, { CornerRadius = UDim.new(0, 4) }); peca("UIStroke", f, { Color = K.borda, Thickness = 1.5 }); local c = peca("Frame", f, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = cor }); peca("UICorner", c, { CornerRadius = UDim.new(0, 4) }); return c end
	local bVida, bEn = barra(0, 10, Color3.fromRGB(168, 48, 40)), barra(14, 7, Color3.fromRGB(190, 142, 62)); local ajuda = peca("TextLabel", hud, { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -112), Size = UDim2.fromOffset(520, 22), Font = Enum.Font.Fantasy, TextSize = 16, TextColor3 = K.claro, TextStrokeTransparency = 0.6, Text = "" })

	-- ------------------------------------------------------------------ montado: camera, direcao e teclas
	local M = nil; local vistas = 0; local vert = 0; local CLIPE = { Montar = "rbxassetid://101434558892025", Montado = "rbxassetid://101220621613642" }; local anims = {}; for n, id in pairs(CLIPE) do local a = Instance.new("Animation"); a.Name = "Cavaleiro_" .. n; a.AnimationId = id; anims[n] = a end
	task.spawn(function() game:GetService("ContentProvider"):PreloadAsync({ anims.Montar, anims.Montado }) end)
	local function tocar(nome, mist) local h = eu.Character and eu.Character:FindFirstChildOfClass("Humanoid"); local an = h and h:FindFirstChildOfClass("Animator"); if not an then return nil end; local t = an:LoadAnimation(anims[nome]); t.Priority = Enum.AnimationPriority.Action4; t.Looped = nome == "Montado"; t:Play(mist or 0.15); return t end
	local function usar(id) if M and M.pronto then pedir(id) end end      -- 29/12: sem mira travada o animal ataca a frente; com ela (Mira_Cliente) o servidor sabe o alvo
	local function sair()
		local x = M; if not x then return end; M = nil; hud.Enabled = false; local lk = pg:FindFirstChild("LoboKitHUD"); if lk then lk.Enabled = true end; corre = false; Run:UnbindFromRenderStep(ID .. "Camera"); for _, n in ipairs({ "1", "2", "3", "4", "Morder", "Correr", "Descer", "Sobe", "Desce" }) do CAS:UnbindAction(ID .. "_" .. n) end; for _, t in ipairs(x.tr) do t:Stop(0.25) end
		local cam = workspace.CurrentCamera; local h = eu.Character and eu.Character:FindFirstChildOfClass("Humanoid"); if cam.CameraSubject == x.alvo and h then cam.CameraSubject = h end; eu.CameraMinZoomDistance = x.min; eu.CameraMaxZoomDistance = x.max; x.alvo:Destroy(); PPS.Enabled = true
	end
	local function entrar(m)
		if M then return end; local cam = workspace.CurrentCamera; local r = m.PrimaryPart; local k = escala(m); M = { m = m, tr = {}, min = eu.CameraMinZoomDistance, max = eu.CameraMaxZoomDistance, tD = 0 }; local x = M; PPS.Enabled = false
		x.alvo = peca("Part", workspace, { Name = "AlvoCameraMontaria", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one, CFrame = r.CFrame + V(0, D.camera[1] * k, 0) }); cam.CameraSubject = x.alvo; eu.CameraMinZoomDistance = D.camera[2]; eu.CameraMaxZoomDistance = D.camera[2]; task.delay(0.25, function() if M == x then eu.CameraMinZoomDistance = D.camera[3]; eu.CameraMaxZoomDistance = D.camera[4] end end)
		task.spawn(function()                                                  -- anda ate o lado, espera ele deitar, sobe e senta
			local h = eu.Character and eu.Character:FindFirstChildOfClass("Humanoid"); local an = h and h:FindFirstChildOfClass("Animator"); local w; for _ = 1, 40 do w = eu.Character and eu.Character:FindFirstChild("HumanoidRootPart") and eu.Character.HumanoidRootPart:FindFirstChild("SelaBicho"); if w then break end; task.wait(0.03) end; if not (w and an) or M ~= x then return end
			local ini, sobe = w:GetAttribute("Ini") or 0.1, w:GetAttribute("Sobe") or 1; local A = eu.Character:FindFirstChild("Animate"); local function padrao(n) local p = A and A:FindFirstChild(n); return p and p:FindFirstChildOfClass("Animation") end; local pe = {}
			for _, n in ipairs({ "idle", "walk" }) do local a = padrao(n); if a then local t = an:LoadAnimation(a); t.Priority = Enum.AnimationPriority.Action4; t.Looped = true; pe[n] = t; table.insert(x.tr, t) end end
			local de = w:GetAttribute("De"); local longe = de and ((de.Position - V((w:GetAttribute("Lado") or 1) * (D.lado - 1) * k, 0, 0.6 * k)) * XZ).Magnitude or 0; local anda = math.min(ini, 0.15 + longe / 11); if pe.idle then pe.idle:Play(0.1) end; if pe.walk and longe > 1 then pe.walk:Play(0.1, 1, 0.9); task.delay(anda, function() pe.walk:Stop(0.15) end) end
			task.wait(math.max(0, ini - 0.05)); if M ~= x then return end; local t = tocar("Montar"); if t then t:AdjustSpeed(1.25 / sobe); table.insert(x.tr, t) end; for _, q in pairs(pe) do q:Stop(0.15) end
			task.wait(sobe * 0.92); if M ~= x then return end; local g = tocar("Montado", 0.2); if g then table.insert(x.tr, g) end; if t then t:Stop(0.25) end
		end)
		Run:BindToRenderStep(ID .. "Camera", Enum.RenderPriority.Camera.Value - 1, function(dt)
			if not (m.Parent and r.Parent) then sair() return end; local q = r.Position + V(0, D.camera[1] * k, 0); local a = x.alvo.Position; local d = q - a; x.alvo.CFrame = CFrame.new(d.Magnitude > 40 and q or a + d * (1 - math.exp(-dt * 12)))
			if not x.pronto then return end; x.tD += dt; if x.tD >= 1 / 15 then x.tD = 0; local h = eu.Character and eu.Character:FindFirstChildOfClass("Humanoid"); local v = h and h.MoveDirection or Vector3.zero; DIR:FireServer(math.round(v.X * 100) / 100, math.round(v.Z * 100) / 100, corre, D.mergulha and vert or nil) end
		end)
	end
	local function pronto()
		local x = M; if not x or x.pronto then return end; x.pronto = true; hud.Enabled = true; local lk = pg:FindFirstChild("LoboKitHUD"); if lk then lk.Enabled = false end; local I = Enum.UserInputState.Begin; local alto = Enum.ContextActionPriority.High.Value + 10; local function acao(n, f, ...) CAS:BindActionAtPriority(n, f, false, alto, ...) end
		for i = 1, N - 1 do local id = PODER[i + 1].id; acao(ID .. "_" .. i, function(_, st) if st == I then usar(id) end return Enum.ContextActionResult.Sink end, ({ Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four })[i], ({ Enum.KeyCode.ButtonX, Enum.KeyCode.ButtonY, Enum.KeyCode.ButtonB, Enum.KeyCode.ButtonR1 })[i]) end
		acao(ID .. "_Morder", function(_, st) if eu.Character and eu.Character:GetAttribute("Arma_Sacada") then return Enum.ContextActionResult.Pass end; if st == I then usar("basico") end return Enum.ContextActionResult.Pass end, Enum.UserInputType.MouseButton1, Enum.KeyCode.ButtonR2)
		if D.mergulha then acao(ID .. "_Sobe", function(_, st) vert = st == I and 1 or vert == 1 and 0 or vert return Enum.ContextActionResult.Sink end, Enum.KeyCode.Space, Enum.KeyCode.ButtonA); acao(ID .. "_Desce", function(_, st) vert = st == I and -1 or vert == -1 and 0 or vert return Enum.ContextActionResult.Sink end, Enum.KeyCode.C, Enum.KeyCode.ButtonL2) end
		acao(ID .. "_Correr", function(_, st) corre = st == I return Enum.ContextActionResult.Sink end, Enum.KeyCode.LeftShift, Enum.KeyCode.ButtonL3); acao(ID .. "_Descer", function(_, st) if st == I then pedir("descer") end return Enum.ContextActionResult.Sink end, Enum.KeyCode.E, Enum.KeyCode.X, Enum.KeyCode.ButtonL1)
		if not toque and vistas < 2 then vistas += 1; ajuda.Text = "Clique ataca   ·   " .. (N > 4 and "1  2  3  4" or "1  2  3") .. "  poderes   ·   Shift corre   ·   E desce"; task.delay(7, function() ajuda.Text = "" end) end
	end
	for id, s in pairs(slots) do s.b.Activated:Connect(function() if id == "correr" then corre = not corre; s.tr.Color = corre and Color3.fromRGB(226, 190, 112) or K.borda elseif id == "descer" then pedir("descer") elseif id ~= "sobe" and id ~= "desce" then usar(id) end end) end
	if D.mergulha then                                                           -- na agua: Espaco sobe, C desce (no toque, dois botoes)
		for _, q in ipairs({ { "sobe", 1, "▲" }, { "desce", -1, "▼" } }) do local s = slots[q[1]]; if s then s.tx.Text = q[3]; s.b.Visible = false; s.b.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then vert = q[2] end end); s.b.InputEnded:Connect(function() if vert == q[2] then vert = 0 end end) end end
	end
	local function mudou() local e = eu:GetAttribute("No" .. ID); if not e then sair() return end; local m = meu(); if not m then return end; entrar(m); if e == "montado" then pronto() end end
	eu:GetAttributeChangedSignal("No" .. ID):Connect(mudou); mudou()
	task.spawn(function()
		while true do task.wait(0.1); local m = M and M.m; if m and hud.Enabled then
			bVida.Size = UDim2.fromScale(math.clamp((m:GetAttribute("Vida") or 0) / math.max(1, m:GetAttribute("VidaMax") or 1), 0, 1), 1); bEn.Size = UDim2.fromScale(math.clamp((m:GetAttribute("Energia") or 100) / math.max(1, m:GetAttribute("EnergiaMax") or 100), 0, 1), 1); local t = workspace:GetServerTimeNow(); if D.mergulha and slots.sobe then local na = m:GetAttribute("Nadando") == true; slots.sobe.b.Visible = na; slots.desce.b.Visible = na end
			for _, p in ipairs(PODER) do local s = slots[p.id]; local ate = m:GetAttribute("Pronto_" .. p.id); local f = ate and ate - t or 0; if f > 0.05 then RECARGA[p.id] = math.max(RECARGA[p.id] or 0, f); s.cob.Size = UDim2.fromScale(1, math.clamp(f / RECARGA[p.id], 0, 1)); s.tx.Text = tostring(math.ceil(f)) else RECARGA[p.id] = nil; s.cob.Size = UDim2.fromScale(1, 0); s.tx.Text = "" end; s.im.ImageTransparency = f > 0.05 and 0.45 or 0 end
		end end
	end)
end
for ID, D in pairs(Dados) do if D.jogador ~= false then task.spawn(ligar, ID, D) end end
