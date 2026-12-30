-- Montaria_Cliente (LocalScript, StarterPlayerScripts) — entrada, camera, HUD e visual do cavaleiro.
-- Envia so INTENCAO ao servidor (acelerador/giro/subida, direcao da camera, botoes). Movimento vem do PlayerModule
-- (WASD, analogico do gamepad, joystick de toque); acoes por ContextActionService (teclado, gamepad e botoes de toque).
-- Camera: segue um alvo suavizado no pivo do dragao (nao nos ossos), entao a batida das asas nao sacode a imagem.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CAS = game:GetService("ContextActionService")
local TweenService = game:GetService("TweenService")

local lp = Players.LocalPlayer
local pasta = RS:WaitForChild("Montaria_Dragoes")
local Cfg = require(pasta:WaitForChild("ConfigMontaria"))
local Comando, Entrada, Aviso = pasta:WaitForChild("Comando"), pasta:WaitForChild("Entrada"), pasta:WaitForChild("Aviso")
local Pedido = RS:WaitForChild("Combate_Dragoes"):WaitForChild("Pedido", 30)
local UIS = game:GetService("UserInputService")
local controles                                                   -- PlayerModule (se existir) cobre teclado, gamepad e toque
task.spawn(function()
	local pm = lp:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule", 8)
	if pm then local ok, c = pcall(function() return require(pm):GetControls() end); if ok then controles = c end end
end)
local function vetorMovimento()
	if controles then local ok, v = pcall(function() return controles:GetMoveVector() end); if ok and v then return v end end
	-- reserva: teclado + analogico esquerdo
	local x, z = 0, 0
	if UIS:IsKeyDown(Enum.KeyCode.W) or UIS:IsKeyDown(Enum.KeyCode.Up) then z -= 1 end
	if UIS:IsKeyDown(Enum.KeyCode.S) or UIS:IsKeyDown(Enum.KeyCode.Down) then z += 1 end
	if UIS:IsKeyDown(Enum.KeyCode.A) or UIS:IsKeyDown(Enum.KeyCode.Left) then x -= 1 end
	if UIS:IsKeyDown(Enum.KeyCode.D) or UIS:IsKeyDown(Enum.KeyCode.Right) then x += 1 end
	for _, st in ipairs(UIS:GetGamepadState(Enum.UserInputType.Gamepad1)) do
		if st.KeyCode == Enum.KeyCode.Thumbstick1 and st.Position.Magnitude > 0.15 then x, z = st.Position.X, -st.Position.Y end
	end
	return Vector3.new(x, 0, z)
end
local C = Cfg.controles

-- ===== prompts: so o dono ve o "Montar" ==========================================================================
local function ajustarPrompt(pp)
	if not (pp:IsA("ProximityPrompt") and pp.Name == "Montar") then return end
	local m = pp:FindFirstAncestorWhichIsA("Model")
	local function upd() pp.Enabled = m and m:GetAttribute("DonoUserId") == lp.UserId and not m:GetAttribute("Cavaleiro") or false end
	upd(); if m then m:GetAttributeChangedSignal("Cavaleiro"):Connect(upd); m:GetAttributeChangedSignal("DonoUserId"):Connect(upd) end
	pp:GetPropertyChangedSignal("Enabled"):Connect(function() if pp.Enabled and m and m:GetAttribute("DonoUserId") ~= lp.UserId then pp.Enabled = false end end)
end

-- ===== cavaleiros (todos, inclusive de outros jogadores): seguem o osso do dorso so no visual ======================
local vistos = setmetatable({}, { __mode = "k" }); local seguir = {}                                                   -- [weld] = {root, osso, offset, c0}
local function osso(m, nome) for _, d in ipairs(m:GetDescendants()) do if d:IsA("Bone") and d.Name == nome then return d end end end
local function vincular(w)
	if not (w:IsA("Weld") and w.Name == "SelaWeld") or vistos[w] then return end; vistos[w] = true
	task.defer(function()
		local root, m, b; for _ = 1, 40 do root = w.Part0; m = root and root:FindFirstAncestorWhichIsA("Model"); b = m and osso(m, Cfg.assento.osso); if b or not w.Parent then break end; task.wait(0.15) end      -- a solda pode chegar antes do dragao
		if not b then vistos[w] = nil return end
		local c0 = w.C0
		local cf = b.CFrame; local p = b.Parent                     -- pose de repouso do osso (independe da animacao atual)
		while p and p:IsA("Bone") do cf = p.CFrame * cf; p = p.Parent end
		seguir[w] = {root = root, osso = b, offset = ((p and p:IsA("BasePart") and p.CFrame or CFrame.new()) * cf):ToObjectSpace(root.CFrame * c0), c0 = c0}
		w.AncestryChanged:Connect(function(_, p) if not p then seguir[w] = nil end end)
	end)
end
-- 26/12 (rpg): o mapa tem centenas de milhares de pecas; so os dragoes (filhos diretos do workspace) sao vigiados
local vigiados = {}
local function vigiarDragao(md)
	if vigiados[md] or not md:IsA("Model") then return end
	if not md:GetAttribute("FormaRegional") then return end
	vigiados[md] = md.DescendantAdded:Connect(function(d) ajustarPrompt(d); vincular(d) end)
	for _, d in ipairs(md:GetDescendants()) do ajustarPrompt(d); vincular(d) end
	md.AncestryChanged:Connect(function(_, p) if not p and vigiados[md] then vigiados[md]:Disconnect(); vigiados[md] = nil end end)
end
for _, md in ipairs(workspace:GetChildren()) do vigiarDragao(md) end
workspace.ChildAdded:Connect(function(md) task.defer(vigiarDragao, md) end)
-- 28/12: a solda da sela (SelaWeld) fica no corpo da pessoa, nao no dragao: sem vigiar as pessoas, o cavaleiro parava de acompanhar o dorso (sentava reto e solto da sela)
local pessoas = setmetatable({}, { __mode = "k" }); local function vigiarPessoa(ch) if pessoas[ch] then return end; pessoas[ch] = true; ch.DescendantAdded:Connect(vincular); for _, d in ipairs(ch:GetDescendants()) do vincular(d) end end
local function vigiarJogador(p) p.CharacterAdded:Connect(vigiarPessoa); if p.Character then vigiarPessoa(p.Character) end end
for _, p in ipairs(game:GetService("Players"):GetPlayers()) do vigiarJogador(p) end; game:GetService("Players").PlayerAdded:Connect(vigiarJogador)
RunService.RenderStepped:Connect(function()
	for w, s in pairs(seguir) do
		if w.Parent and s.root.Parent then
			local animado = s.root.CFrame:ToObjectSpace(s.osso.TransformedWorldCFrame * s.offset)
			w.C0 = s.c0:Lerp(animado, Cfg.assento.seguirOsso)
		end
	end
end)

-- ===== HUD =======================================================================================================
local gui = Instance.new("ScreenGui"); gui.Name = "MontariaHUD"; gui.ResetOnSpawn = false; gui.Enabled = false; gui.Parent = lp:WaitForChild("PlayerGui")
local function rotulo(pai, props)
	local t = Instance.new("TextLabel"); t.BackgroundTransparency = 1; t.Font = Enum.Font.GothamMedium; t.TextColor3 = Color3.fromRGB(245, 235, 220)
	t.TextStrokeTransparency = 0.6; t.TextXAlignment = Enum.TextXAlignment.Left; t.TextScaled = false; t.TextSize = 15
	for k, v in pairs(props) do t[k] = v end; t.Parent = pai; return t
end
-- 26/12: HUD no estilo das telas do jogo (couro e desenho), no lugar da barra rapida, que some montado. So o que se usa: vida, energia, golpes e poderes.
local K = { couro = Color3.fromRGB(38, 28, 20), borda = Color3.fromRGB(120, 88, 52), ouro = Color3.fromRGB(226, 190, 112), claro = Color3.fromRGB(236, 224, 200), fraco = Color3.fromRGB(178, 160, 132) }
local FOLHA_PODER = "rbxassetid://76401667951441"                                 -- folha 4 x 4 (DOCS/dragoes/arte_poderes.png): fogo, gelo, sombra, comuns
local LINHA_FORMA = { Montanhas = 0, Glacial = 1, Sombrio = 2 }; local ICONES_FORMA = { Wyvern = { folha = "rbxassetid://88370247224060", tam = 384, Sopro = { 0, 0 }, Arremetida = { 0, 1 }, Tempestade = { 1, 0 }, Garra = { 1, 1 } } }      -- 28/12: folha propria quando enviada; ate la, os desenhos comuns
local COL = { Sopro = 0, Arremetida = 1, Tempestade = 2, Coracao = 3 }
local toque = UIS.TouchEnabled and not UIS.MouseEnabled
gui.DisplayOrder = 4; gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local function peca(classe, pai, props) local x = Instance.new(classe); if x:IsA("GuiObject") then x.BorderSizePixel = 0 end; for k, v in pairs(props) do x[k] = v end; x.Parent = pai; return x end
local function desenho(im, l, c, folha, tam) local z = tam or 200; im.Image = folha or FOLHA_PODER; im.ImageRectSize = Vector2.new(z, z); im.ImageRectOffset = Vector2.new(c * z, l * z) end
local slots, fns = {}, {}
local function botao(pai, id, tam, x, y, tecla, l, c)                 -- quadro de couro com o desenho; escurece de cima para baixo na recarga
	local b = peca("ImageButton", pai, { Name = id, Size = UDim2.fromOffset(tam, tam), Position = UDim2.fromOffset(x, y), BackgroundColor3 = K.couro, BackgroundTransparency = 0.2, AutoButtonColor = false, Image = "", ClipsDescendants = true })
	peca("UICorner", b, { CornerRadius = toque and UDim.new(0.5, 0) or UDim.new(0, 10) }); local tr = peca("UIStroke", b, { Color = K.borda, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
	local im = peca("ImageLabel", b, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.84, 0.84), BackgroundTransparency = 1 }); desenho(im, l, c)
	local cob = peca("Frame", b, { BackgroundColor3 = Color3.fromRGB(12, 8, 5), BackgroundTransparency = 0.3, Size = UDim2.fromScale(1, 0), ZIndex = 2 })
	local tx = rotulo(b, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.Fantasy, TextSize = math.floor(tam * 0.34), Text = "", ZIndex = 3 })
	if tecla and not toque then rotulo(b, { Position = UDim2.fromOffset(6, 1), Size = UDim2.fromOffset(tam, 16), Font = Enum.Font.Fantasy, TextSize = 13, TextColor3 = K.fraco, Text = tecla, ZIndex = 3 }) end
	local s = { b = b, im = im, cob = cob, txt = tx, tr = tr }; slots[id] = s; return s
end
local T1 = toque and 50 or 58; local linha = peca("Frame", gui, { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -12), Size = UDim2.fromOffset(7 * 66, 58) })
if toque then linha.AnchorPoint = Vector2.new(1, 1); linha.Position = UDim2.new(1, -14, 1, -10); linha.Size = UDim2.fromOffset(250, 176) end
if toque then                                                         -- celular: mordida grande no canto, poderes em arco, voo ao lado
	botao(linha, "MordidaAerea", 72, 178, 104, nil, 3, 0); botao(linha, "Garra", 46, 124, 130, nil, 3, 1)
	for i, q in ipairs({ { 200, 48 }, { 144, 72 }, { 200, -8 }, { 144, 14 } }) do local h = C.habilidades[i]; botao(linha, h[1], T1, q[1], q[2], nil, 0, COL[h[1]]) end
	botao(linha, "Voo", 46, 82, 86, nil, 3, 3); botao(linha, "Rugido", 40, 78, 136, nil, 3, 2)
else
	botao(linha, "MordidaAerea", 58, 0, 0, "", 3, 0); botao(linha, "Garra", 58, 66, 0, "R", 3, 1)
	for i, h in ipairs(C.habilidades) do botao(linha, h[1], 58, 66 + i * 66, 0, tostring(i), 0, COL[h[1]]) end
	botao(linha, "Voo", 58, 6 * 66, 0, "", 3, 3)
end
local barras = peca("Frame", gui, { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, toque and -10 or -82), Size = UDim2.fromOffset(toque and 220 or 7 * 66 - 8, 22) })
local function barraDe(y, a, cor) local f = peca("Frame", barras, { Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, a), BackgroundColor3 = K.couro, BackgroundTransparency = 0.25 }); peca("UICorner", f, { CornerRadius = UDim.new(0, 4) }); peca("UIStroke", f, { Color = K.borda, Thickness = 1.5 }); local c = peca("Frame", f, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = cor }); peca("UICorner", c, { CornerRadius = UDim.new(0, 4) }); return c end
local vidaB = barraDe(0, 10, Color3.fromRGB(168, 48, 40)); local energia = barraDe(14, 7, Color3.fromRGB(255, 150, 60))
local ajuda = rotulo(gui, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, toque and -40 or -112), Size = UDim2.fromOffset(620, 22), TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.Fantasy, TextSize = 16, TextColor3 = K.claro, Text = "" })
local vistas, nAjuda = {}, 0
local function ajudar(id, txt)                                        -- as teclas aparecem so nas duas primeiras vezes, por poucos segundos
	if toque or (vistas[id] or 0) >= 2 then return end; vistas[id] = (vistas[id] or 0) + 1; nAjuda += 1; local n = nAjuda; ajuda.Text = txt; task.delay(7, function() if n == nAjuda then ajuda.Text = "" end end)
end
-- avisos ficam numa tela SEMPRE ligada: recusas de montaria (longe, nao e seu...) chegam antes de montar
local guiAviso = Instance.new("ScreenGui"); guiAviso.Name = "MontariaAvisos"; guiAviso.ResetOnSpawn = false; guiAviso.Parent = lp.PlayerGui
local toast = rotulo(guiAviso, {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 90), Size = UDim2.fromOffset(520, 30), TextXAlignment = Enum.TextXAlignment.Center,
	TextSize = 18, Font = Enum.Font.Fantasy, TextColor3 = Color3.fromRGB(240, 224, 190), TextTransparency = 1, TextStrokeTransparency = 1})
Aviso.OnClientEvent:Connect(function(txt)
	toast.Text = tostring(txt); toast.TextTransparency = 0; toast.TextStrokeTransparency = 0.5
	TweenService:Create(toast, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 2.2), {TextTransparency = 1, TextStrokeTransparency = 1}):Play()
end)
-- ===== estado montado ============================================================================================
local m = nil                                                        -- dragao montado
local trava, travar, soltarTrava, avisoTrava, travaAtual             -- PATCH_TRAVA_ALVO: definidos no bloco da trava (mais abaixo)
-- PATCH_HUD_FORMA (01/11): habilidades que ESTE dragao tem (atributo HabilidadesForma; sem ele = todas, como antes)
local function habPermitida(nome)
	local lista = m and m:GetAttribute("HabilidadesForma")
	if lista == nil then return true end
	return table.find(string.split(lista, ","), nome) ~= nil
end
local seg = {subir = false, descer = false, correr = false}
local alvoCam, camAntes
local soproSegurado = false                                           -- sopro com a tecla segurada (mira viva)
local miraAte = 0                                                      -- PATCH_KIT_GELO: habilidade com mira viva (Rajadas)
local function cyCp()
	-- a camera fica acima do dragao olhando um pouco para baixo: esse angulo (pitchNeutro) conta como voo horizontal
	local lv = workspace.CurrentCamera.CFrame.LookVector
	return math.atan2(lv.X, lv.Z), math.asin(math.clamp(lv.Y, -1, 1)) + (Cfg.camera.pitchNeutro or 0)
end
local function juntar(a, b) local t = table.clone(a or {}); for _, x in ipairs(b or {}) do table.insert(t, x) end; return t end
local function acao(nome, fn, teclas, titulo)
	fns[nome] = fn; CAS:BindActionAtPriority(nome, function(_, st, obj) return fn(st, obj) end, false, Enum.ContextActionPriority.High.Value + 10, table.unpack(teclas))
end
local function ligarAcoes()
	acao("Mont_Subir", function(st)
		seg.subir = st == Enum.UserInputState.Begin
		if st == Enum.UserInputState.Begin and m and m:GetAttribute("MontariaModo") == "chao" then Comando:FireServer("decolar") end
		return Enum.ContextActionResult.Sink                                         -- engole o pulo do personagem
	end, juntar(C.decolar, C.subirAr), "Voar")
	acao("Mont_Descer", function(st) seg.descer = st == Enum.UserInputState.Begin; return (m and m:GetAttribute("MontariaModo") == "chao") and Enum.ContextActionResult.Pass or Enum.ContextActionResult.Sink end, juntar(C.descer, C.descerAr), "Descer")
	acao("Mont_Correr", function(st) seg.correr = st == Enum.UserInputState.Begin; return Enum.ContextActionResult.Sink end, C.correr, "Correr")
	acao("Mont_Planar", function(st) if st == Enum.UserInputState.Begin then Comando:FireServer("planar") end; return Enum.ContextActionResult.Sink end, C.planar, "Planar")
	if m and m:GetAttribute("VooLivre") and C.mordida then
		acao("Mont_Mordida", function(st)
			if lp.Character and lp.Character:GetAttribute("Arma_Sacada") and not toque then return Enum.ContextActionResult.Pass end      -- arma na mao: o clique e do cavaleiro
			if st == Enum.UserInputState.Begin and m then
				if m:GetAttribute("MontariaModo") == "voo" then Comando:FireServer("mordida")
				elseif m:GetAttribute("MontariaModo") == "chao" and Pedido then Pedido:FireServer(m, "usar", "Mordida", dirMira(), trava and trava.alvo) end
			end
			return (m and m:GetAttribute("MontariaModo") == "voo") and Enum.ContextActionResult.Sink or Enum.ContextActionResult.Pass
		end, C.mordida, "Mordida")
		if C.garra then
			acao("Mont_Garra", function(st)
				if st == Enum.UserInputState.Begin and m and m:GetAttribute("MontariaModo") == "chao" and Pedido then
					Pedido:FireServer(m, "usar", "Garra", dirMira(), trava and trava.alvo)
				end
				return Enum.ContextActionResult.Sink
			end, C.garra, "Garra")
		end
	end
	if C.rugido then                                                       -- PATCH_RUGIDOS_FOGO: so pede; o servidor valida (recarga, ocupado)
		acao("Mont_Rugido", function(st)
			if st == Enum.UserInputState.Begin and m and Pedido then Pedido:FireServer(m, "usar", "Rugido", dirMira()) end
			return Enum.ContextActionResult.Sink
		end, C.rugido, "Rugir")
	end
	-- PATCH_MERGULHO_PICADO: V (e botao de toque) pede o mergulho de bico; de novo cancela (o servidor valida tudo)
	local MPc = Cfg.mergulhoPicado
	if C.mergulho and MPc and m and MPc.formas[m:GetAttribute("FormaRegional") or ""] then
		acao("Mont_Mergulho", function(st)
			if st == Enum.UserInputState.Begin and m and m:GetAttribute("MontariaModo") == "voo" then Comando:FireServer("mergulho") end
			return Enum.ContextActionResult.Sink
		end, C.mergulho, "Mergulho")
	end
	acao("Mont_Pousar", function(st) if st == Enum.UserInputState.Begin then Comando:FireServer("pousar") end; return Enum.ContextActionResult.Sink end, C.pousar, "Pousar")
	if C.travar then acao("Mont_Trava", function(st) if st == Enum.UserInputState.Begin then if trava then soltarTrava(); avisoTrava("Alvo solto") else travar() end end; return Enum.ContextActionResult.Sink end, C.travar, "Alvo") end   -- PATCH_TRAVA_ALVO
	acao("Mont_Desmontar", function(st) if st == Enum.UserInputState.Begin then Comando:FireServer("desmontar") end; return Enum.ContextActionResult.Sink end, C.desmontar, "Sair")
	-- troca de elemento: so em forma com MAIS de um elemento (oficial 30/10: o Montanhas e so Fogo, sem troca)
	local varios = #string.split(m and m:GetAttribute("ElementosValidos") or "", ",") > 1
	if varios then acao("Mont_Elemento", function(st)
		if st == Enum.UserInputState.Begin and m and Pedido then
			local lista = string.split(m:GetAttribute("ElementosValidos") or "", ","); local at = m:GetAttribute("ElementoAtivo")
			local i = table.find(lista, at) or 0; local prox = lista[i % #lista + 1]
			if prox and prox ~= "" then Pedido:FireServer(m, "elemento", prox) end
		end
		return Enum.ContextActionResult.Sink
	end, C.elemento, "Elem.") end
	for _, h in ipairs(C.habilidades) do
		if not habPermitida(h[1]) then continue end
		acao("Mont_" .. h[1], function(st)
			if not (m and Pedido) then return Enum.ContextActionResult.Sink end
			if st == Enum.UserInputState.Begin then
				Pedido:FireServer(m, "usar", h[1], dirMira(), travaAtual() and trava.alvo or nil)   -- direcao da BOCA ate o cursor/alvo travado
				if h[1] == "Sopro" then soproSegurado = true end
				local mv = C.miraVivaForma and C.miraVivaForma[m:GetAttribute("FormaRegional") or ""]
				if mv and mv[h[1]] then miraAte = os.clock() + mv[h[1]] end
			elseif st == Enum.UserInputState.End and h[1] == "Sopro" and soproSegurado then
				soproSegurado = false; Pedido:FireServer(m, "soltar")
			end
			return Enum.ContextActionResult.Sink
		end, {h[2], h[3]}, h[1])
	end
end
local function desligarAcoes()
	for _, n in ipairs({"Mont_Subir", "Mont_Descer", "Mont_Correr", "Mont_Planar", "Mont_Pousar", "Mont_Desmontar", "Mont_Elemento", "Mont_Mordida", "Mont_Garra", "Mont_Rugido", "Mont_Trava", "Mont_Mergulho"}) do CAS:UnbindAction(n) end
	soltarTrava()                                                       -- PATCH_TRAVA_ALVO
	for _, h in ipairs(C.habilidades) do CAS:UnbindAction("Mont_" .. h[1]) end
end

-- ===== camera orbital da montaria ================================================================================
-- Rotacao: imediata (mouse/analogico direito) => resposta instantanea ao apontar. Posicao: alvo suavizado no pivo
-- (nao nos ossos) => batidas de asa nao sacodem a imagem. Distancia cresce com a velocidade. Colisao: raio do alvo
-- ate a camera; se bater (montanha, arvore), a camera entra antes do obstaculo. O dragao segue para onde ela olha.
local orbita, mouseLivre = false, false
-- ===== mira pelo cursor (mouse livre) =============================================================================
-- O cursor NAO fica preso: aponta os poderes. Raio da camera pelo ponto do cursor (ignora o proprio dragao, o
-- cavaleiro e os efeitos); a direcao final sai da BOCA ate esse ponto (o servidor valida o cone do pescoco).
local rpMira = RaycastParams.new(); rpMira.FilterType = Enum.RaycastFilterType.Exclude
function pontoMira()
	local cam = workspace.CurrentCamera
	local p = UIS:GetMouseLocation()
	local raio = cam:ViewportPointToRay(p.X, p.Y)
	local ex = {}
	if m then table.insert(ex, m) end
	if lp.Character then table.insert(ex, lp.Character) end
	if alvoCam then table.insert(ex, alvoCam) end
	local fx = workspace:FindFirstChild("VFX_Temporarios"); if fx then table.insert(ex, fx) end
	rpMira.FilterDescendantsInstances = ex
	local h = workspace:Raycast(raio.Origin, raio.Direction * 700, rpMira)
	return h and h.Position or (raio.Origin + raio.Direction * 400), h
end
local function bocaPos()
	if not m then return Vector3.zero end
	for _, d in ipairs(m:GetDescendants()) do if d:IsA("Bone") and d.Name == "mouth_upper_tip" then return d.TransformedWorldCFrame.Position end end
	return m:GetPivot().Position
end
-- ===== PATCH_TRAVA_ALVO (04/11): ALVO DINAMICO (C / clique do meio / R3) =========================================
-- Trava no jogador/criatura mais perto do cursor (ou do centro da tela sem mouse). Com alvo travado, dirMira aponta
-- da boca ao alvo, e o pedido leva o alvo (o servidor valida). Solta: mesma tecla, alvo morto/sumiu/longe, desmontar.
local TRAVA = {alcance = 320, quebra = 400, raioTela = 0.35, cor = Color3.fromRGB(255, 95, 95)}
trava = nil                                                          -- {alvo, raiz, hl, bb, txt} (declarado no topo)
local function raizAlvo(md) return md and (md:FindFirstChild("HumanoidRootPart") or md.PrimaryPart) end
local function alvoVivo(md)
	if not (md and md.Parent and md:IsDescendantOf(workspace)) then return false end
	local h = md:FindFirstChildOfClass("Humanoid"); if h then return h.Health > 0 end
	return not md:GetAttribute("Incapacitado")
end
avisoTrava = function(txt)
	toast.Text = txt; toast.TextTransparency = 0; toast.TextStrokeTransparency = 0.5
	TweenService:Create(toast, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 1.2), {TextTransparency = 1, TextStrokeTransparency = 1}):Play()
end
soltarTrava = function()
	if not trava then return end
	if trava.hl then trava.hl:Destroy() end; if trava.bb then trava.bb:Destroy() end
	trava = nil
end
local function invisivel(x) local v = x and x:GetAttribute("PassoInvisivel"); return typeof(v) == "number" and v > workspace:GetServerTimeNow() end   -- PATCH_PASSO_SOMBRIO_V2
local function candidatosTrava()
	local l, vistos = {}, {}
	local function por(md)
		if vistos[md] or md == m or md == lp.Character or not md:IsA("Model") then return end
		vistos[md] = true
		if md:GetAttribute("DonoUserId") == lp.UserId then return end           -- nunca os proprios dragoes
		if raizAlvo(md) and alvoVivo(md) and not invisivel(md) then table.insert(l, md) end
	end
	for _, p in ipairs(game:GetService("Players"):GetPlayers()) do if p.Character then por(p.Character) end end
	for _, md in ipairs(game:GetService("CollectionService"):GetTagged("ArmasCriatura")) do por(md) end
	local ini = workspace:FindFirstChild("Missoes_Inimigos"); if ini then for _, h in ipairs(ini:GetDescendants()) do if h:IsA("Humanoid") and h.Parent then por(h.Parent) end end end
	for _, md in ipairs(workspace:GetChildren()) do if md:IsA("Model") and (md:GetAttribute("FormaRegional") or md:GetAttribute("GuardiaoNinho")) then por(md) end end
	return l
end
travar = function()
	local cam = workspace.CurrentCamera; local vp = cam.ViewportSize
	local ml = UIS:GetMouseLocation()                                  -- cursor fora da tela (ou sem mouse): centro da tela
	local foco = (UIS.MouseEnabled and ml.X >= 0 and ml.Y >= 0 and ml.X <= vp.X and ml.Y <= vp.Y) and ml or Vector2.new(vp.X / 2, vp.Y / 2)
	local origem = m and m:GetPivot().Position or cam.CFrame.Position
	local melhor, nota = nil, math.huge
	for _, md in ipairs(candidatosTrava()) do
		local r = raizAlvo(md)
		if (r.Position - origem).Magnitude <= TRAVA.alcance then
			local p, naTela = cam:WorldToViewportPoint(r.Position)
			if naTela and p.Z > 0 then
				local d = (Vector2.new(p.X, p.Y) - foco).Magnitude / math.min(vp.X, vp.Y)
				if d <= TRAVA.raioTela and d < nota then melhor, nota = md, d end
			end
		end
	end
	if not melhor then avisoTrava("Nenhum alvo perto da mira"); return end
	soltarTrava()
	local r = raizAlvo(melhor)
	local hl = Instance.new("Highlight"); hl.Name = "TravaAlvo"; hl.Adornee = melhor; hl.FillTransparency = 1; hl.OutlineColor = TRAVA.cor
	hl.OutlineTransparency = 0.15; hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop; hl.Parent = lp.PlayerGui
	local bb = Instance.new("BillboardGui"); bb.Name = "TravaAlvo"; bb.Adornee = r; bb.AlwaysOnTop = true; bb.Size = UDim2.fromOffset(60, 78)
	bb.StudsOffsetWorldSpace = Vector3.new(0, 0, 0); bb.LightInfluence = 0; bb.Parent = lp.PlayerGui
	local anel = Instance.new("Frame"); anel.AnchorPoint = Vector2.new(0.5, 0); anel.Position = UDim2.new(0.5, 0, 0, 0); anel.Size = UDim2.fromOffset(46, 46)
	anel.BackgroundTransparency = 1; anel.Parent = bb
	local cr = Instance.new("UICorner"); cr.CornerRadius = UDim.new(0.5, 0); cr.Parent = anel
	local st = Instance.new("UIStroke"); st.Color = TRAVA.cor; st.Thickness = 3; st.Parent = anel
	local txt = Instance.new("TextLabel"); txt.BackgroundTransparency = 1; txt.Position = UDim2.new(0, 0, 0, 50); txt.Size = UDim2.new(1, 0, 0, 22)
	txt.Font = Enum.Font.GothamBold; txt.TextSize = 14; txt.TextColor3 = TRAVA.cor; txt.TextStrokeTransparency = 0.4; txt.Text = ""; txt.Parent = bb
	trava = {alvo = melhor, raiz = r, hl = hl, bb = bb, txt = txt, anel = anel}
	avisoTrava("Alvo travado: " .. melhor.Name)
end
travaAtual = function()                                              -- alvo travado ainda valido? (solta sozinho se nao)
	if not trava then return nil end
	local r = raizAlvo(trava.alvo)
	if not (m and r and alvoVivo(trava.alvo)) or invisivel(trava.alvo) or (r.Position - m:GetPivot().Position).Magnitude > TRAVA.quebra then soltarTrava(); return nil end
	trava.raiz = r; return trava
end
RunService.RenderStepped:Connect(function()
	local t = travaAtual(); if not t then return end
	local d = (t.raiz.Position - m:GetPivot().Position).Magnitude
	t.txt.Text = ("%d m"):format(math.floor(d + 0.5)); t.anel.Rotation = (os.clock() * 90) % 360
end)
function dirMira()
	local t = travaAtual()                                             -- PATCH_TRAVA_ALVO: alvo travado comanda a mira
	if t then local v = t.raiz.Position - bocaPos(); if v.Magnitude > 1 then return v.Unit end end
	-- 29/12 (regra do usuario): sem alvo travado o ataque sai para a FRENTE do corpo; o cursor so escolhe quem travar.
	-- No chao a boca fica alta: aponta para o chao a frente, para pegar quem esta diante dele.
	local pv = m:GetPivot(); local f = pv.LookVector
	if m:GetAttribute("MontariaModo") ~= "chao" then return f end
	f = Vector3.new(f.X, 0, f.Z); f = f.Magnitude > 0.01 and f.Unit or Vector3.zAxis
	local p = pv.Position + f * 60; rpMira.FilterDescendantsInstances = { workspace.Terrain }; rpMira.FilterType = Enum.RaycastFilterType.Include
	local h = workspace:Raycast(p + Vector3.new(0, 30, 0), Vector3.new(0, -90, 0), rpMira); rpMira.FilterType = Enum.RaycastFilterType.Exclude
	local v = (h and h.Position or p) + Vector3.new(0, 4, 0) - bocaPos()
	return v.Magnitude > 1 and v.Unit or f
end
local orb = {yaw = 0, pitch = -0.28, dist = 70, zoom = nil}
local orbAtivo = false           -- zoom: escolhido pela roda do mouse (entre distMin e distMax)
local rpCam = RaycastParams.new(); rpCam.FilterType = Enum.RaycastFilterType.Exclude; rpCam.RespectCanCollide = true; rpCam.IgnoreWater = true
-- camera por dragao: atributo Camera_<campo> no modelo sobrepoe ConfigMontaria.camera (dragoes de portes diferentes)
local function camCfg(campo) return (m and m:GetAttribute("Camera_" .. campo)) or Cfg.camera[campo] end
UIS.InputChanged:Connect(function(inp, processado)
	if processado or not (m and orbita) or inp.UserInputType ~= Enum.UserInputType.MouseWheel then return end
	orb.zoom = math.clamp((orb.zoom or camCfg("distancia")) * (1 - inp.Position.Z * 0.12), camCfg("distMin"), camCfg("distMax"))
end)
local function cameraOrbital(dt)
	if not m or not m.Parent or not alvoCam then return end
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Scriptable
	-- MOUSE LIVRE (oficial 29/10): o cursor fica solto para mirar; a camera so gira com o BOTAO DIREITO segurado.
	-- Sem girar, a camera volta suave para tras do dragao (nada de curva involuntaria a cada movimento do mouse).
	local orbitando = UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
	UIS.MouseBehavior = orbitando and Enum.MouseBehavior.LockCurrentPosition or Enum.MouseBehavior.Default
	UIS.MouseIconEnabled = false                                              -- a reticula pequena faz o papel do cursor
	if orbitando then
		local d = UIS:GetMouseDelta()
		local sens = 0.0042 * UserSettings():GetService("UserGameSettings").MouseSensitivity
		orb.yaw -= d.X * sens; orb.pitch -= d.Y * sens
	elseif m:GetAttribute("MergulhoFase") and m:GetAttribute("MergulhoFase") ~= "recuperacao" then
		-- PATCH_MERGULHO_PICADO: de bico para baixo o LookVector quase nao tem componente horizontal (o rumo "pularia");
		-- a camera mantem o rumo e inclina para ver o chao chegando; devolve a inclinacao anterior no fim
		orb.pitchAntes = orb.pitchAntes or orb.pitch
		local fase = m:GetAttribute("MergulhoFase")
		local alvoP = fase == "queda" and -0.85 or fase == "freio" and -0.6 or orb.pitch
		orb.pitch += (alvoP - orb.pitch) * math.min(1, 2.5 * dt)
	elseif (m:GetAttribute("Velocidade") or 0) > 2 or m:GetAttribute("NoAr") then
		if orb.pitchAntes then orb.pitch += (orb.pitchAntes - orb.pitch) * math.min(1, 2 * dt); if math.abs(orb.pitch - orb.pitchAntes) < 0.02 then orb.pitchAntes = nil end end
		local lv = m:GetPivot().LookVector
		local alvoYaw = math.atan2(-lv.X, -lv.Z)
		local dif = (alvoYaw - orb.yaw + math.pi) % (2 * math.pi) - math.pi
		orb.yaw += dif * math.min(1, 2.2 * dt)
	end
	orbAtivo = orbitando
	for _, st in ipairs(UIS:GetGamepadState(Enum.UserInputType.Gamepad1)) do
		if st.KeyCode == Enum.KeyCode.Thumbstick2 and st.Position.Magnitude > 0.15 then
			orb.yaw -= st.Position.X * 2.6 * dt; orb.pitch += st.Position.Y * 1.8 * dt
		end
	end
	orb.pitch = math.clamp(orb.pitch, -1.25, 1.05)
	local v = m:GetAttribute("Velocidade") or 0
	-- distancia: zoom do jogador (padrao = distancia) + um pouco com a velocidade, sempre dentro de [distMin, distMax]
	local alvoD = math.clamp((orb.zoom or camCfg("distancia")) + v * (camCfg("porVel") or 0.45), camCfg("distMin"), camCfg("distMax"))
	orb.dist += (alvoD - orb.dist) * math.min(1, 4 * dt)
	local alvo = alvoCam.Position
	local rot = CFrame.fromEulerAnglesYXZ(orb.pitch, orb.yaw, 0)
	local desejado = alvo + rot:VectorToWorldSpace(Vector3.new(0, 0, orb.dist))
	local ex = {m, alvoCam}; if lp.Character then table.insert(ex, lp.Character) end
	local fx = workspace:FindFirstChild("VFX_Temporarios"); if fx then table.insert(ex, fx) end
	rpCam.FilterDescendantsInstances = ex
	local h = workspace:Raycast(alvo, desejado - alvo, rpCam)
	local pos = h and (h.Position + (alvo - h.Position).Unit * 2) or desejado
	-- tranco curto quando a mordida acerta (amortece em 0,25 s; sem tremor continuo)
	local hit = m:GetAttribute("MordidaAcertou")
	local k = hit and math.clamp(1 - (workspace:GetServerTimeNow() - hit) / 0.25, 0, 1) or 0
	local tranco = k > 0 and Vector3.new(math.sin(os.clock() * 70), math.cos(os.clock() * 55), 0) * 0.6 * k or Vector3.zero
	cam.CFrame = CFrame.lookAt(pos, alvo) * CFrame.new(tranco)
end

-- reticula pequena e discreta no cursor: branca; vermelha sobre um alvo com Humanoid (nao garante acerto)
local reticula = Instance.new("Frame"); reticula.Name = "Reticula"; reticula.Size = UDim2.fromOffset(14, 14); reticula.AnchorPoint = Vector2.new(0.5, 0.5)
reticula.BackgroundTransparency = 1; reticula.Visible = false; reticula.ZIndex = 50; reticula.Parent = gui
local anelR = Instance.new("UIStroke"); anelR.Thickness = 1.6; anelR.Color = Color3.fromRGB(240, 240, 240); anelR.Transparency = 0.15; anelR.Parent = reticula
Instance.new("UICorner", reticula).CornerRadius = UDim.new(1, 0)
local pontoR = Instance.new("Frame"); pontoR.Size = UDim2.fromOffset(2, 2); pontoR.AnchorPoint = Vector2.new(0.5, 0.5); pontoR.Position = UDim2.fromScale(0.5, 0.5)
pontoR.BackgroundColor3 = Color3.fromRGB(240, 240, 240); pontoR.BorderSizePixel = 0; pontoR.Parent = reticula
RunService.RenderStepped:Connect(function()
	if not (m and reticula.Visible) then return end
	local p = UIS:GetMouseLocation(); local ins = game:GetService("GuiService"):GetGuiInset()
	reticula.Position = UDim2.fromOffset(p.X - ins.X, p.Y - ins.Y)
	local _, h = pontoMira()
	local alvo = h and h.Instance and h.Instance:FindFirstAncestorWhichIsA("Model")
	local valido = alvo and alvo:FindFirstChildOfClass("Humanoid") ~= nil
	anelR.Color = valido and Color3.fromRGB(255, 90, 80) or Color3.fromRGB(240, 240, 240); pontoR.BackgroundColor3 = anelR.Color
end)
local function entrar(dragao)
	m = dragao
	local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, false) end
	local cam = workspace.CurrentCamera
	camAntes = {subj = cam.CameraSubject, min = lp.CameraMinZoomDistance, max = lp.CameraMaxZoomDistance, fov = cam.FieldOfView}
	alvoCam = Instance.new("Part"); alvoCam.Name = "AlvoCameraMontaria"; alvoCam.Anchored = true; alvoCam.CanCollide = false; alvoCam.CanQuery = false
	alvoCam.Transparency = 1; alvoCam.Size = Vector3.one; alvoCam.CFrame = m:GetPivot() + Vector3.yAxis * camCfg("alturaAlvo"); alvoCam.Parent = workspace
	-- mouse/gamepad: camera orbital propria (mouse preso no centro, sem segurar botao); toque: camera padrao do Roblox
	orbita = UIS.MouseEnabled or UIS.GamepadEnabled
	if orbita then
		cam.CameraType = Enum.CameraType.Scriptable
		local lv = m:GetPivot().LookVector; orb.yaw = math.atan2(-lv.X, -lv.Z); orb.pitch = -0.28; orb.dist = camCfg("distancia"); orb.zoom = camCfg("distancia")
		mouseLivre = false
		CAS:BindActionAtPriority("Mont_Mouse", function(_, st)
			if st == Enum.UserInputState.Begin then mouseLivre = not mouseLivre end
			return Enum.ContextActionResult.Sink
		end, false, Enum.ContextActionPriority.High.Value + 10, Enum.KeyCode.LeftAlt)
		RunService:BindToRenderStep("CameraMontaria", Enum.RenderPriority.Camera.Value + 1, cameraOrbital)
	else
		cam.CameraSubject = alvoCam
		lp.CameraMinZoomDistance = camCfg("distancia"); lp.CameraMaxZoomDistance = camCfg("distancia")                 -- abre na distancia certa
		task.delay(0.2, function() lp.CameraMinZoomDistance = camCfg("distMin"); lp.CameraMaxZoomDistance = camCfg("distMax") end)
	end
	local fr = m:GetAttribute("FormaRegional") or ""; local lf = LINHA_FORMA[fr] or 0
	for _, h in ipairs(C.habilidades) do slots[h[1]].b.Visible = habPermitida(h[1]); desenho(slots[h[1]].im, lf, COL[h[1]]) end
	local IF = ICONES_FORMA[fr]; desenho(slots.Garra.im, 3, 1)
	if IF then for id, q in pairs(IF) do if type(q) == "table" and slots[id] then desenho(slots[id].im, q[1], q[2], IF.folha, IF.tam) end end end
	ajudar("chao", "X  desce   ·   Shift  corre   ·   T  ruge   ·   C  mira num alvo")
	energia.BackgroundColor3 = (C.corEnergiaForma and C.corEnergiaForma[fr]) or Color3.fromRGB(255, 150, 60)
	gui.Enabled = true; if reticula then reticula.Visible = UIS.MouseEnabled end
	ligarAcoes()
end
local function sair()
	desligarAcoes()
	local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true) end
	local cam = workspace.CurrentCamera
	if orbita then
		RunService:UnbindFromRenderStep("CameraMontaria"); CAS:UnbindAction("Mont_Mouse")
		cam.CameraType = Enum.CameraType.Custom; UIS.MouseBehavior = Enum.MouseBehavior.Default; UIS.MouseIconEnabled = true
		orbita = false
	end
	if camAntes then
		cam.CameraSubject = hum or camAntes.subj; lp.CameraMinZoomDistance = camAntes.min; lp.CameraMaxZoomDistance = camAntes.max; cam.FieldOfView = camAntes.fov
	end
	if alvoCam then alvoCam:Destroy(); alvoCam = nil end
	gui.Enabled = false; if reticula then reticula.Visible = false end; soproSegurado = false; m = nil
end
local function observarMontaria(ov)
	if not (ov:IsA("ObjectValue") and ov.Name == "MontariaAtual") then return end
	if ov.Value then entrar(ov.Value) end
	ov.AncestryChanged:Connect(function(_, p) if not p then sair() end end)
end
for _, c in ipairs(lp:GetChildren()) do observarMontaria(c) end
lp.ChildAdded:Connect(observarMontaria)

-- botoes: toque no celular; no PC tambem aceitam clique
do
	local ACAO = { MordidaAerea = "Mont_Mordida", Garra = "Mont_Garra", Voo = "Mont_Subir", Rugido = "Mont_Rugido" }
	for id, s in pairs(slots) do
		local nome = ACAO[id] or ("Mont_" .. id); local function vai(st) local f = fns[nome]; if m and f then f(st) end end
		s.b.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch then s.b.BackgroundTransparency = 0; vai(Enum.UserInputState.Begin) end end)
		s.b.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch then s.b.BackgroundTransparency = 0.2; vai(Enum.UserInputState.End) end end)
	end
	if toque then                                                      -- descer do dragao, baixar no ar e pousar
		local function extra(id, txt, x, y, w, fn) local b = peca("TextButton", linha, { Name = id, Size = UDim2.fromOffset(w, 28), Position = UDim2.fromOffset(x, y), BackgroundColor3 = K.couro, BackgroundTransparency = 0.25, AutoButtonColor = false, Font = Enum.Font.Fantasy, TextSize = 14, TextColor3 = K.claro, Text = txt }); peca("UICorner", b, { CornerRadius = UDim.new(0, 8) }); peca("UIStroke", b, { Color = K.borda, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
			b.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch then fn(true) end end); b.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch then fn(false) end end); return b end
		extra("Sair", "Descer", 0, 148, 66, function(b) if b and m then Comando:FireServer("desmontar") end end)
		local ba = extra("Baixar", "Baixar", 0, 114, 66, function(b) seg.descer = b end); local po = extra("Pousar", "Pousar", 0, 80, 66, function(b) if b and m then Comando:FireServer("pousar") end end)
		RunService.Heartbeat:Connect(function() local v = m ~= nil and m:GetAttribute("MontariaModo") == "voo"; ba.Visible = v; po.Visible = v; if m and toque then seg.correr = vetorMovimento().Magnitude > 0.92 end end)
	end
end

-- ===== laco: entrada (15 Hz), camera e HUD =======================================================================
local acum, modoAntes = 0, nil
RunService.RenderStepped:Connect(function(dt)
	if not m or not m.Parent then return end
	-- entrada
	acum += dt
	if acum >= 1 / Cfg.entradaHz then
		acum = 0
		local mv = vetorMovimento()
		local cy, cp = cyCp()
		-- a camera so comanda o rumo/pitch do voo enquanto o jogador a GIRA (botao direito ou analogico direito);
		-- fora disso o dragao segue reto/A-D e o cursor serve so para mirar
		local stick = false
		for _, st in ipairs(UIS:GetGamepadState(Enum.UserInputType.Gamepad1)) do if st.KeyCode == Enum.KeyCode.Thumbstick2 and st.Position.Magnitude > 0.15 then stick = true end end
		if not (orbAtivo or stick or not UIS.MouseEnabled) then cy, cp = nil, 0 end
		local fAv = -mv.Z
		local tA = travaAtual()                                         -- PATCH_TRAVA_ARREMETIDA: a investida persegue o alvo travado
		if tA and m:GetAttribute("EmAtaque") == "Arremetida" then
			local v = tA.raiz.Position - m:GetPivot().Position
			if v.Magnitude > 2 then v = v.Unit; cy = math.atan2(v.X, v.Z); cp = math.asin(math.clamp(v.Y, -1, 1)); fAv = math.max(fAv, 0.3) end
		end
		Entrada:FireServer({f = fAv, t = mv.X, up = (seg.subir and 1 or 0) - (seg.descer and 1 or 0), c = seg.correr, cy = cy, cp = cp})
		local dm = dirMira(); m:SetAttribute("MiraLocal", dm)                   -- cabeca do dragao olha a mira (MovimentoVivo)
		if (soproSegurado or os.clock() < miraAte) and Pedido then Pedido:FireServer(m, "mira", nil, dm) end
	end
	-- camera: alvo suavizado no pivo (sem tremer com as asas); FOV abre um pouco com a velocidade
	local alvo = m:GetPivot().Position + Vector3.yAxis * (camCfg("alturaAlvo") + (m:GetAttribute("NoAr") and camCfg("alturaVoo") or 0))
	-- PATCH_MERGULHO_PICADO: na queda (ate 110 studs/s) o alvo suave ficaria ~18 studs atras e o dragao sairia do quadro
	local fasePic = m:GetAttribute("MergulhoFase")
	local suav = (fasePic == "queda" or fasePic == "freio") and Cfg.camera.suav * 3 or Cfg.camera.suav
	alvoCam.CFrame = CFrame.new(alvoCam.Position:Lerp(alvo, math.min(1, suav * dt)))
	local v = m:GetAttribute("Velocidade") or 0
	local cam = workspace.CurrentCamera
	cam.FieldOfView += ((Cfg.camera.fovBase + Cfg.camera.fovVel * math.clamp(v / Cfg.vooRapidoVel, 0, 1)) - cam.FieldOfView) * math.min(1, 2 * dt)
	-- HUD
	local modo = m:GetAttribute("MontariaModo") or "transicao"
	vidaB.Size = UDim2.fromScale(math.clamp((m:GetAttribute("Vida") or 1) / math.max(1, m:GetAttribute("VidaMax") or 1), 0.01, 1), 1)
	energia.Size = UDim2.fromScale(math.clamp((m:GetAttribute("Energia") or 0) / 100, 0.01, 1), 1)
	local voa = m:GetAttribute("VooDesbloqueado") == true or m:GetAttribute("VooDev") == true; slots.Voo.im.ImageTransparency = voa and 0 or 0.72; slots.Voo.tr.Color = (modo == "voo" or modo == "decolando") and K.ouro or K.borda
	if modo == "voo" and modoAntes ~= "voo" then ajudar("voo", "E  sobe   ·   Q  desce   ·   G  plana   ·   F  pousa   ·   botão direito  vira") end; modoAntes = modo
	local agora = workspace:GetServerTimeNow()
	for hab, s in pairs(slots) do
		local ch = hab == "MordidaAerea" and modo ~= "voo" and "Mordida" or hab; local fim = m:GetAttribute("RecargaFim_" .. ch); local dur = m:GetAttribute("RecargaDur_" .. ch)
		local resta = fim and math.max(0, fim - agora) or 0
		s.cob.Size = UDim2.fromScale(1, (resta > 0 and dur) and resta / dur or 0)
		s.txt.Text = resta > 0.05 and (resta >= 1 and tostring(math.ceil(resta)) or ("%.1f"):format(resta)) or ""
	end
end)
