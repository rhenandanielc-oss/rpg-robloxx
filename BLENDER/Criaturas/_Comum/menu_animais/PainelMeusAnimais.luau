--!strict
-- PainelMeusAnimais (ModuleScript em ReplicatedStorage.Comum) — a MOCHILA DE ANIMAIS do jogador.
-- Decisoes do usuario em 12/12/2026 (lotes "Meus animais" e "Mochila de animais", base no Lobo Ancestral):
--   * um icone discreto de pata no canto da tela abre a mochila logo abaixo dele; tocar fora (ou na pata) fecha. Nada de avisos na tela.
--   * em cima, "Ao seu lado": 2 espacos — GUARDIAO (o animal que luta) e AJUDANTE (o de suporte, que nao luta),
--     conforme a regra oficial de 1 criatura de combate + 1 de suporte (RPG_01). Cada espaco mostra retrato, nome e lugar
--     (Com voce / No mundo / No refugio) com o estado (Caido / Descansando). Espaco sem animal = moldura vazia com a pata.
--   * embaixo, "Refugio": grade de quadrados com os animais guardados (provisorio: 8).
--   * o Chamar fica no espaco do animal, so quando ele pode ser chamado; enquanto espera, fica apagado com um anel de contas
--     que vai enchendo, SEM texto; cheio = "Chamar" e aceita o toque.
--   * trocar animais entre os espacos e o Refugio NAO existe ainda (regra oficial pendente; pedido proprio).
-- Um painel por jogador (o modulo guarda a instancia); cada LocalScript de animal se registra:
--   local Painel = require(ReplicatedStorage.Comum.PainelMeusAnimais)
--   local cartao = Painel.registrar({ id = "LoboAncestral", nome = "Lobo Ancestral", espaco = "guardiao" | "ajudante" | "refugio",
--       modelo = fn() -> Model?,                      -- o animal no mundo (nil = nao existe agora)
--       lugar  = fn(m) -> "comigo" | "mundo" | "refugio",
--       estado = fn(m) -> string?,                    -- "Caído", "Descansando" ou nil
--       chamar = { visivel = fn(m) -> boolean, progresso = fn(m) -> number (0..1; 1 = pronto), acao = fn(m) } })
--   cartao:remover()
-- O retrato e uma copia parada do modelo (ViewportFrame), tirada quando o animal esta VISIVEL no mundo; com o animal
-- escondido (ex.: no refugio) fica o ultimo retrato; sem nenhum ainda, aparece a pata.
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Painel = {}

local LUGAR = {comigo = "Com você", mundo = "No mundo", refugio = "No refúgio"}
local ESPACOS = {guardiao = "Guardião", ajudante = "Ajudante"}
local COURO, COURO_ESCURO, MADEIRA = Color3.fromRGB(74, 50, 32), Color3.fromRGB(44, 30, 20), Color3.fromRGB(58, 42, 28)
local FERRO, CREME, CINZA, OURO = Color3.fromRGB(112, 104, 94), Color3.fromRGB(236, 220, 186), Color3.fromRGB(150, 144, 136), Color3.fromRGB(214, 176, 104)
local CONTA_ACESA, CONTA_APAGADA, PRONTO = Color3.fromRGB(150, 226, 140), Color3.fromRGB(78, 74, 66), Color3.fromRGB(58, 112, 56)
-- medidas base (antes do ajuste a tela) [PROVISORIO]
local ICONE, PAD = 40, 10
local ESP_L, ESP_A, ESP_VAO = 138, 120, 8                                  -- espacos Guardiao/Ajudante
local QUAD, QUAD_VAO, COLS, LINHAS = 56, 8, 4, 2                           -- grade do Refugio (8 quadrados)
local CONTAS, CH = 20, 36
local LARG = PAD * 2 + math.max(ESP_L * 2 + ESP_VAO, COLS * QUAD + (COLS - 1) * QUAD_VAO)
local Y_TITULO, Y_SEC1 = 6, 34
local Y_ESP = Y_SEC1 + 18
local Y_SEC2 = Y_ESP + ESP_A + 10
local Y_GRADE = Y_SEC2 + 18
local ALTO = Y_GRADE + LINHAS * QUAD + (LINHAS - 1) * QUAD_VAO + PAD
local PATA_X, PATA_Y = 12, 6                                            -- 12/12: pata no alto (as barras do animal foram para baixo)

local estado: any = nil                                                    -- a instancia unica (criada no 1o registrar)

local function canto(o: Instance, r: number) local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r); c.Parent = o end
local function circulo(o: Instance) local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1, 0); c.Parent = o end
local function traco(o: Instance, cor: Color3, esp: number) local s = Instance.new("UIStroke"); s.Color = cor; s.Thickness = esp; s.Parent = o; return s end

local function desenharPata(pai: GuiObject, cor: Color3)                   -- pata feita de circulos (sem imagem enviada)
	local function bola(x: number, y: number, w: number, h: number)
		local f = Instance.new("Frame"); f.AnchorPoint = Vector2.new(0.5, 0.5); f.Position = UDim2.fromScale(x, y)
		f.Size = UDim2.fromScale(w, h); f.BackgroundColor3 = cor; f.BorderSizePixel = 0; f.ZIndex = pai.ZIndex; circulo(f); f.Parent = pai
	end
	bola(0.5, 0.64, 0.40, 0.32)
	bola(0.27, 0.42, 0.15, 0.19); bola(0.42, 0.29, 0.15, 0.19); bola(0.58, 0.29, 0.15, 0.19); bola(0.73, 0.42, 0.15, 0.19)
end

local function texto(pai: Instance, nome: string, fonte: Enum.Font, tam: number, cor: Color3, z: number): TextLabel
	local t = Instance.new("TextLabel"); t.Name = nome; t.BackgroundTransparency = 1; t.Font = fonte; t.TextSize = tam; t.TextColor3 = cor
	t.TextXAlignment = Enum.TextXAlignment.Left; t.TextTruncate = Enum.TextTruncate.AtEnd; t.Text = ""; t.ZIndex = z; t.Parent = pai
	return t
end

local function visivelNoMundo(m: Model): boolean                           -- escondido (todas as partes transparentes) nao vira retrato
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("MeshPart") and d.Transparency < 0.95 then return true end
	end
	return false
end

local function copiaRetrato(m: Model): Model?
	if not visivelNoMundo(m) then return nil end
	local arq = m.Archivable; m.Archivable = true
	local ok, c = pcall(function() return m:Clone() end)
	m.Archivable = arq
	if not ok or not c then return nil end
	for _, d in ipairs(c:GetDescendants()) do                              -- so a aparencia: sem scripts, sons, efeitos ou avisos
		if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam")
			or d:IsA("Light") or d:IsA("ProximityPrompt") or d:IsA("BillboardGui") or d:IsA("SurfaceGui") or d:IsA("Highlight") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = true; d.CanCollide = false; d.CanQuery = false; d.CanTouch = false
		end
	end
	return c
end

-- moldura de retrato (ViewportFrame redondo) com a pata apagada enquanto nao ha retrato
local function novoRetrato(pai: GuiObject, tam: number, pos: UDim2, z: number)
	local vp = Instance.new("ViewportFrame"); vp.Name = "Retrato"; vp.Size = UDim2.fromOffset(tam, tam); vp.Position = pos
	vp.BackgroundColor3 = Color3.fromRGB(34, 44, 34); vp.Ambient = Color3.fromRGB(170, 170, 160); vp.LightColor = Color3.fromRGB(255, 244, 220)
	vp.LightDirection = Vector3.new(-1, -1, -0.6); vp.ZIndex = z; circulo(vp); traco(vp, FERRO, 2); vp.Parent = pai
	local mundo = Instance.new("WorldModel"); mundo.Parent = vp
	local cam = Instance.new("Camera"); cam.FieldOfView = 30; cam.Parent = vp; vp.CurrentCamera = cam
	local sem = Instance.new("Frame"); sem.Name = "SemRetrato"; sem.Size = UDim2.fromScale(0.62, 0.62); sem.Position = UDim2.fromScale(0.19, 0.19)
	sem.BackgroundTransparency = 1; sem.ZIndex = z + 1; sem.Parent = vp
	desenharPata(sem, Color3.fromRGB(120, 112, 98))
	return vp, mundo, cam, sem
end

-- posicao, tamanho (antes da escala) e escala da mochila para uma area de tela (sem efeito; usado nos testes)
function Painel._medir(area: Vector2, limiteY: number?): (Vector2, Vector2, number)
	-- 12/12 (decisoes do usuario): a mochila fica no ALTO da tela, logo abaixo da pata, nunca ao lado, e nao cobre o
	-- controle de andar (limiteY = topo do analogico); encolhe para caber
	local pos = Vector2.new(PATA_X, PATA_Y + ICONE + 6)
	local fundo = math.min(area.Y, limiteY or area.Y)
	local ajuste = math.min(1, (area.X - pos.X - 8) / LARG, (fundo - pos.Y - 8) / ALTO)
	return pos, Vector2.new(LARG, ALTO), math.max(0.05, ajuste)               -- tela minuscula: fica pequena, mas nunca sai da tela
end

local function criar()
	local eu = Players.LocalPlayer
	local gui = Instance.new("ScreenGui"); gui.Name = "MeusAnimais"; gui.ResetOnSpawn = false; gui.DisplayOrder = 4
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.Parent = eu:WaitForChild("PlayerGui")
	local E: any = {gui = gui, cartoes = {}, aberto = false, laco = 0}

	local fora = Instance.new("TextButton"); fora.Name = "ToqueFora"; fora.Size = UDim2.fromScale(1, 1); fora.BackgroundTransparency = 1
	fora.Text = ""; fora.AutoButtonColor = false; fora.Visible = false; fora.ZIndex = 1; fora.Parent = gui

	local pata = Instance.new("TextButton"); pata.Name = "Btn_MeusAnimais"; pata.Size = UDim2.fromOffset(ICONE, ICONE)
	pata.Position = UDim2.fromOffset(PATA_X, PATA_Y); pata.BackgroundColor3 = COURO_ESCURO; pata.BackgroundTransparency = 0.1; pata.Text = ""
	pata.AutoButtonColor = false; pata.ZIndex = 3; pata.Visible = false; circulo(pata); traco(pata, FERRO, 2); pata.Parent = gui
	local miolo = Instance.new("Frame"); miolo.Size = UDim2.fromScale(0.78, 0.78); miolo.Position = UDim2.fromScale(0.11, 0.11)
	miolo.BackgroundTransparency = 1; miolo.ZIndex = 4; miolo.Parent = pata
	desenharPata(miolo, CREME)
	local pataEsc = Instance.new("UIScale"); pataEsc.Parent = pata

	-- a mochila: couro com costura (traco claro por dentro)
	local quadro = Instance.new("TextButton"); quadro.Name = "PainelMeusAnimais"; quadro.Text = ""; quadro.AutoButtonColor = false
	quadro.Size = UDim2.fromOffset(LARG, ALTO); quadro.BackgroundColor3 = COURO; quadro.Visible = false; quadro.ZIndex = 5
	canto(quadro, 12); traco(quadro, COURO_ESCURO, 3); quadro.Parent = gui                -- TextButton: tocar dentro nao "vaza" para o fundo
	local costura = Instance.new("Frame"); costura.Size = UDim2.new(1, -10, 1, -10); costura.Position = UDim2.fromOffset(5, 5)
	costura.BackgroundTransparency = 1; costura.ZIndex = 5; canto(costura, 9); costura.Parent = quadro
	local ct = traco(costura, Color3.fromRGB(150, 116, 78), 1); ct.Transparency = 0.35
	local qEsc = Instance.new("UIScale"); qEsc.Parent = quadro
	local titulo = texto(quadro, "Titulo", Enum.Font.Fantasy, 18, CREME, 7); titulo.Size = UDim2.new(1, -2 * PAD, 0, 24)
	titulo.Position = UDim2.fromOffset(PAD, Y_TITULO); titulo.Text = "Mochila"; titulo.TextXAlignment = Enum.TextXAlignment.Center
	traco(titulo, Color3.fromRGB(20, 12, 6), 1)
	local function secao(nome: string, txt: string, y: number)
		local t = texto(quadro, nome, Enum.Font.Fantasy, 13, OURO, 7); t.Size = UDim2.new(1, -2 * PAD, 0, 16); t.Position = UDim2.fromOffset(PAD + 2, y)
		t.Text = txt; traco(t, Color3.fromRGB(20, 12, 6), 1)
		local linha = Instance.new("Frame"); linha.Size = UDim2.new(1, -2 * PAD - 90, 0, 1); linha.Position = UDim2.fromOffset(PAD + 90, y + 8)
		linha.BackgroundColor3 = Color3.fromRGB(150, 116, 78); linha.BackgroundTransparency = 0.4; linha.BorderSizePixel = 0; linha.ZIndex = 6; linha.Parent = quadro
	end
	secao("SecaoAoSeuLado", "Ao seu lado", Y_SEC1)
	secao("SecaoRefugio", "Refúgio", Y_SEC2)

	-- os 2 espacos (molduras fixas; o animal registrado ocupa a sua)
	E.espacos = {}
	for i, chave in ipairs({"guardiao", "ajudante"}) do
		local f = Instance.new("Frame"); f.Name = "Espaco_" .. ESPACOS[chave]; f.Size = UDim2.fromOffset(ESP_L, ESP_A)
		f.Position = UDim2.fromOffset(PAD + (i - 1) * (ESP_L + ESP_VAO), Y_ESP); f.BackgroundColor3 = MADEIRA; f.ZIndex = 6
		canto(f, 8); traco(f, Color3.fromRGB(110, 84, 56), 1.5); f.Parent = quadro
		local tag = texto(f, "Etiqueta", Enum.Font.Fantasy, 12, OURO, 7); tag.Size = UDim2.new(1, -12, 0, 16); tag.Position = UDim2.fromOffset(7, 3)
		tag.Text = ESPACOS[chave]
		local vazio = Instance.new("Frame"); vazio.Name = "Vazio"; vazio.Size = UDim2.fromOffset(46, 46); vazio.Position = UDim2.new(0.5, -23, 0, 40)
		vazio.BackgroundColor3 = COURO_ESCURO; vazio.BackgroundTransparency = 0.2; vazio.ZIndex = 7; circulo(vazio); vazio.Parent = f
		local vt = traco(vazio, FERRO, 1); vt.Transparency = 0.5
		local vm = Instance.new("Frame"); vm.Size = UDim2.fromScale(0.62, 0.62); vm.Position = UDim2.fromScale(0.19, 0.19); vm.BackgroundTransparency = 1
		vm.ZIndex = 8; vm.Parent = vazio; desenharPata(vm, Color3.fromRGB(96, 86, 72))
		E.espacos[chave] = {frame = f, vazio = vazio, dono = nil}
	end
	-- a grade do Refugio
	E.quadrados = {}
	for k = 0, COLS * LINHAS - 1 do
		local c, l = k % COLS, k // COLS
		local q = Instance.new("Frame"); q.Name = "Quadrado_" .. (k + 1); q.Size = UDim2.fromOffset(QUAD, QUAD)
		q.Position = UDim2.fromOffset(PAD + c * (QUAD + QUAD_VAO), Y_GRADE + l * (QUAD + QUAD_VAO)); q.BackgroundColor3 = COURO_ESCURO
		q.ZIndex = 6; canto(q, 8); local qt = traco(q, Color3.fromRGB(110, 84, 56), 1); qt.Transparency = 0.3; q.Parent = quadro
		E.quadrados[k + 1] = {frame = q, dono = nil}
	end
	E.pata, E.quadro, E.fora, E.qEsc = pata, quadro, fora, qEsc

	function E.dimensionar()                                               -- cabe na tela (tela estreita/baixa encolhe)
		local limite = nil                                                 -- topo do controle de andar do celular (analogico), se houver
		local tg = Players.LocalPlayer and Players.LocalPlayer:FindFirstChild("PlayerGui") and Players.LocalPlayer.PlayerGui:FindFirstChild("TouchGui")
		if tg then
			for _, d in tg:GetDescendants() do
				if (d.Name == "ThumbstickStart" or d.Name == "ThumbstickFrame") and d:IsA("GuiObject") and d.AbsoluteSize.X > 0 then
					limite = math.min(limite or math.huge, d.AbsolutePosition.Y)
				end
			end
		end
		local pos, _, ajuste = Painel._medir(gui.AbsoluteSize, limite)
		quadro.Position = UDim2.fromOffset(pos.X, pos.Y)
		E.ajuste = ajuste
		return ajuste
	end
	function E.abrir()
		if E.aberto then return end
		E.aberto = true; fora.Visible = true; quadro.Visible = true
		E.atualizar(true)
		E.laco += 1; local id = E.laco                                     -- um laco so, e so com a mochila aberta
		task.spawn(function()
			while E.aberto and E.laco == id and gui.Parent do
				task.wait(0.1)
				if E.aberto and E.laco == id then E.atualizar(false) end
			end
		end)
		local aj = E.dimensionar()
		qEsc.Scale = aj * 0.85
		TweenService:Create(qEsc, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = aj}):Play()
		gui:SetAttribute("Aberto", true)
	end
	function E.fechar()
		if not E.aberto then return end
		E.aberto = false; fora.Visible = false; quadro.Visible = false; gui:SetAttribute("Aberto", false)
	end
	pata.Activated:Connect(function() if E.aberto then E.fechar() else E.abrir() end end)
	pata.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then pataEsc.Scale = 0.9 end
	end)
	pata.InputEnded:Connect(function() pataEsc.Scale = 1 end)
	fora.Activated:Connect(E.fechar)
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() if E.aberto then qEsc.Scale = E.dimensionar() end end)
	function E.atualizar(abrindo: boolean?)
		for _, c in pairs(E.cartoes) do pcall(c.atualizar, abrindo) end
	end
	return E
end

-- lugar onde o animal aparece: o espaco pedido (se livre) ou o 1o quadrado livre do Refugio
local function ocupar(E: any, C: any, espaco: string?)
	local esp = espaco and E.espacos[espaco]
	if esp and not esp.dono then esp.dono = C; esp.vazio.Visible = false; return esp.frame, "espaco" end
	for _, q in ipairs(E.quadrados) do
		if not q.dono then q.dono = C; return q.frame, "quadrado" end
	end
	return nil, nil
end

local function liberar(E: any, C: any)
	for _, esp in pairs(E.espacos) do if esp.dono == C then esp.dono = nil; esp.vazio.Visible = true end end
	for _, q in ipairs(E.quadrados) do if q.dono == C then q.dono = nil end end
end

local function novoCartao(E: any, def: any)
	local C: any = {def = def, pronto = false, modeloRetrato = nil}
	local casa, tipo = ocupar(E, C, def.espaco)
	if not casa then return nil end
	local f = Instance.new("Frame"); f.Name = "Cartao_" .. tostring(def.id); f.BackgroundTransparency = 1; f.Size = UDim2.fromScale(1, 1)
	f.ZIndex = 7; f.Parent = casa
	C.frame = f
	local mundo, cam, semRetrato
	local onde, ch, chTr, chEsc
	local contas = {}
	if tipo == "espaco" then
		_, mundo, cam, semRetrato = novoRetrato(f, 48, UDim2.fromOffset(10, 24), 8)
		local nome = texto(f, "Nome", Enum.Font.Fantasy, 14, CREME, 8); nome.Size = UDim2.new(1, -14, 0, 18); nome.Position = UDim2.fromOffset(8, 78)
		nome.Text = def.nome or "Animal"
		onde = texto(f, "Lugar", Enum.Font.GothamMedium, 11, CINZA, 8); onde.Size = UDim2.new(1, -14, 0, 16); onde.Position = UDim2.fromOffset(8, 97)
		ch = Instance.new("TextButton"); ch.Name = "Btn_Chamar"; ch.Size = UDim2.fromOffset(CH, CH); ch.AnchorPoint = Vector2.new(0.5, 0.5)
		ch.Position = UDim2.fromOffset(ESP_L - 34, 48); ch.BackgroundColor3 = COURO_ESCURO; ch.AutoButtonColor = false; ch.Font = Enum.Font.Fantasy
		ch.TextSize = 11; ch.Text = ""; ch.TextColor3 = CREME; ch.ZIndex = 9; ch.Visible = false; circulo(ch)
		chTr = traco(ch, FERRO, 1.5); ch.Parent = f
		chEsc = Instance.new("UIScale"); chEsc.Parent = ch
		for i = 1, CONTAS do                                               -- anel de contas em volta do Chamar (enche no sentido horario)
			local a = math.rad(-90 + (i - 1) * 360 / CONTAS)
			local d = Instance.new("Frame"); d.Size = UDim2.fromOffset(4, 4); d.AnchorPoint = Vector2.new(0.5, 0.5)
			d.Position = UDim2.new(0.5, math.cos(a) * (CH / 2 + 5), 0.5, math.sin(a) * (CH / 2 + 5)); d.BorderSizePixel = 0
			d.BackgroundColor3 = CONTA_APAGADA; d.ZIndex = 9; circulo(d); d.Parent = ch
			contas[i] = d
		end
		ch.InputBegan:Connect(function(i)
			if not C.pronto then return end
			if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then chEsc.Scale = 0.9 end
		end)
		ch.InputEnded:Connect(function() chEsc.Scale = 1 end)
		ch.Activated:Connect(function()
			if not C.pronto then return end                                -- ainda esperando: nao reage, sem aviso
			local m = def.modelo(); if not m then return end
			def.chamar.acao(m)
			E.fechar()
		end)
	else                                                                   -- quadrado do Refugio: so o retrato
		_, mundo, cam, semRetrato = novoRetrato(f, QUAD - 10, UDim2.fromOffset(5, 5), 8)
	end

	local function retrato(m: Model?)
		if not m or m == C.modeloRetrato then return end                   -- mesmo animal: mantem o retrato
		local c = copiaRetrato(m); if not c then return end                -- escondido: tenta de novo depois
		C.modeloRetrato = m
		mundo:ClearAllChildren()
		semRetrato.Visible = false
		c.Parent = mundo
		local cf, tam = c:GetBoundingBox()
		local r = math.max(tam.X, tam.Y, tam.Z) * 0.5
		local frente = cf.LookVector; if frente.Magnitude < 0.5 then frente = Vector3.new(0, 0, -1) end
		local olho = cf.Position + (frente * 0.8 + cf.RightVector * 0.6 + Vector3.new(0, 0.35, 0)).Unit * r * 3.6
		cam.CFrame = CFrame.lookAt(olho, cf.Position)
	end

	function C.atualizar(abrindo: boolean?)
		local m = def.modelo()
		if m and C.modeloRetrato ~= m and (abrindo or os.clock() >= (C.proxTentativa or 0)) then   -- sem retrato: tenta 1x/s
			C.proxTentativa = os.clock() + 1; retrato(m)
		end
		if not onde then return end                                        -- quadrado do Refugio: so o retrato
		if not m then onde.Text = "Longe"; ch.Visible = false; C.pronto = false; return end
		local l = LUGAR[def.lugar(m)] or ""
		local e = def.estado and def.estado(m)
		onde.Text = (e and e ~= "") and (l .. " • " .. e) or l
		local podeVer = def.chamar and def.chamar.visivel(m) or false
		ch.Visible = podeVer
		if not podeVer then C.pronto = false; return end
		local p = math.clamp(def.chamar.progresso(m) or 1, 0, 1)
		local pronto = p >= 1
		C.pronto = pronto
		local acesas = math.floor(p * CONTAS + 1e-6)
		for i, d in ipairs(contas) do d.BackgroundColor3 = (i <= acesas) and CONTA_ACESA or CONTA_APAGADA end
		ch.BackgroundColor3 = pronto and PRONTO or COURO_ESCURO
		ch.Text = pronto and "Chamar" or ""                                -- esperando: so o anel, sem texto
		chTr.Color = pronto and CONTA_ACESA or FERRO
		ch:SetAttribute("Estado", pronto and "pronto" or "esperando")
	end

	function C:remover()
		if E.cartoes[def.id] ~= C then f:Destroy(); liberar(E, C); return end   -- cartao antigo (ja substituido): nao mexe no atual
		E.cartoes[def.id] = nil; f:Destroy(); liberar(E, C)
		local n = 0; for _ in pairs(E.cartoes) do n += 1 end
		E.pata.Visible = n > 0; if n == 0 then E.fechar() end
	end
	return C
end

function Painel.registrar(def: any)
	assert(def and def.id and type(def.modelo) == "function" and type(def.lugar) == "function", "PainelMeusAnimais: id, modelo e lugar")
	if not estado then estado = criar() end
	local E = estado
	local antigo = E.cartoes[def.id]
	if antigo then antigo:remover() end
	local C = novoCartao(E, def)
	if not C then warn("PainelMeusAnimais: mochila cheia, " .. tostring(def.id) .. " ficou de fora"); return nil end
	E.cartoes[def.id] = C
	E.pata.Visible = true
	task.spawn(function()                                                  -- retrato logo que o animal existir e estiver visivel
		for _ = 1, 30 do
			if E.cartoes[def.id] ~= C or C.modeloRetrato then return end
			pcall(C.atualizar, true); task.wait(1)
		end
	end)
	if E.aberto then C.atualizar(true) end
	return C
end

function Painel.aberto(): boolean return estado ~= nil and estado.aberto end
function Painel.abrir() if estado then estado.abrir() end end
function Painel.fechar() if estado then estado.fechar() end end

UIS.InputBegan:Connect(function(i, gp)                                     -- PC: Esc fecha a mochila aberta
	if not gp and estado and estado.aberto and i.KeyCode == Enum.KeyCode.Escape then estado.fechar() end
end)

return Painel
