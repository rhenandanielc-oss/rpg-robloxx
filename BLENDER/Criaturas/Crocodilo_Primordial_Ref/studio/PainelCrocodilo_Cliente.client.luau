-- 20/11 PAINEL DE TESTE do Crocodilo Primordial (cliente): botoes + teclas. So pede ao servidor (PainelCrocodilo_Servidor),
-- que continua decidindo/autorizando tudo. 27/11 INTERFACE: virou GAVETA recolhivel (botao pequeno "Testes"), fechada por
-- padrao e fechada sozinha ao montar; aberta tem rolagem e grupos (poderes sem cavaleiro, posicao, presas, diagnostico) e
-- as acoes de remover/recriar o crocodilo ficam separadas em "Avancado". Nao cobre o analogico (canto inferior esquerdo).
-- Respostas tecnicas do servidor aparecem dentro da gaveta; na tela, so com "Diagnostico: respostas tecnicas" ligado.
local RepS, UIS, Players = game:GetService("ReplicatedStorage"), game:GetService("UserInputService"), game:GetService("Players")
local lp = Players.LocalPlayer
local ev = RepS:WaitForChild("PainelCrocodilo")
local COR = {
	fundo = Color3.fromRGB(17, 23, 22), painel = Color3.fromRGB(24, 32, 31), botao = Color3.fromRGB(36, 50, 50),
	poder = Color3.fromRGB(26, 58, 60), osso = Color3.fromRGB(240, 233, 214), sec = Color3.fromRGB(170, 186, 178),
	borda = Color3.fromRGB(92, 120, 104), ambar = Color3.fromRGB(228, 174, 76), ferrugem = Color3.fromRGB(196, 96, 64),
}
local function novo(c, props, pai) local o = Instance.new(c); for k, v in pairs(props) do o[k] = v end; if pai then o.Parent = pai end; return o end
local function cantos(o, r) novo("UICorner", {CornerRadius = UDim.new(0, r)}, o) end
local function contorno(o, cor, esp, tr) return novo("UIStroke", {Color = cor, Thickness = esp, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, o) end

local gui = novo("ScreenGui", {Name = "PainelCrocodilo", ResetOnSpawn = false, ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets, DisplayOrder = 4})
local aba = novo("TextButton", {Name = "Aba", ZIndex = 3, Text = "Testes", Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = COR.osso, AutoButtonColor = true,
	BackgroundColor3 = COR.fundo, BackgroundTransparency = 0.15}, gui)
cantos(aba, 10); contorno(aba, Color3.fromRGB(56, 214, 208), 1.5, 0.35)   -- 28/11: mesma familia do HUD, discreta
aba.BackgroundColor3 = Color3.fromRGB(14, 32, 38); aba.TextColor3 = Color3.fromRGB(176, 236, 232)   -- (gradiente tingia o proprio texto)
aba.TextSize = 12; aba.BackgroundTransparency = 0.35; aba.TextColor3 = COR.sec   -- 28/11 compacto: entrada discreta no alto a direita
local gaveta = novo("Frame", {Name = "Gaveta", BackgroundColor3 = COR.painel, BackgroundTransparency = 0.06, Visible = false}, gui)
cantos(gaveta, 12); contorno(gaveta, COR.borda, 1, 0.2)
novo("UIPadding", {PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 6)}, gaveta)
local topo = novo("TextLabel", {Name = "Titulo", BackgroundTransparency = 1, Text = "Testes do piloto", Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = COR.ambar,
	TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, -4, 0, 20)}, gaveta)
local sub = novo("TextLabel", {Name = "Sub", BackgroundTransparency = 1, Text = "Ferramenta do place de teste (não é habilidade do jogo)", Font = Enum.Font.GothamMedium, TextSize = 12,
	TextColor3 = COR.sec, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, Position = UDim2.fromOffset(0, 22), Size = UDim2.new(1, -4, 0, 30), TextYAlignment = Enum.TextYAlignment.Top}, gaveta)
local lista = novo("ScrollingFrame", {Name = "Lista", BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 56), Size = UDim2.new(1, 0, 1, -122),
	CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 6, ScrollBarImageColor3 = COR.borda, ScrollingDirection = Enum.ScrollingDirection.Y}, gaveta)
novo("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, lista)
novo("UIPadding", {PaddingRight = UDim.new(0, 10)}, lista)
local resultado = novo("TextLabel", {Name = "Resultado", BackgroundColor3 = COR.fundo, BackgroundTransparency = 0.2, Text = "Último resultado aparece aqui",
	Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = COR.sec, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
	AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, -4, 0, 58), TextTruncate = Enum.TextTruncate.AtEnd}, gaveta)
cantos(resultado, 8); novo("UIPadding", {PaddingTop = UDim.new(0, 5), PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7)}, resultado)

local GRUPOS = {
	{"Poderes sem cavaleiro", COR.poder, {
		{"agarrao", "Mordida de Agarrão", "1"}, {"emboscada", "Emboscada", "2"}, {"submersao", "Submersão", "3"}, {"cauda", "Cauda de Maré", "4"},
		{"virar", "Virar para a presa", "R"}, {"cancelar", "Cancelar poder", "X"}}},
	{"Posição do crocodilo", COR.botao, {
		{"croc_margem", "Prainha"}, {"croc_agua", "Água (centro do lago)"}, {"croc_encosta", "Encostas"},
		{"croc_presa_terra", "Diante da presa pequena (terra)"}, {"croc_presa_agua", "Diante da presa pequena (água)"},
		{"croc_obstaculo", "Teste de obstáculo (pedra)"}, {"croc_margem_sul", "Teste da margem (presa na praia)"}, {"ir", "Ir até o crocodilo"}}},
	{"Presas e bonecos", COR.botao, {{"bonecos", "Bonecos de pé"}, {"porte", "Porte das presas pequenas"}, {"golpe", "Golpear o crocodilo (Escamas)"},
		{"dono", "Selvagem / com dono"}, {"dono_atacado", "Boneco perto ataca o dono"},
		{"zerar_vida", "Zerar a vida do crocodilo (teste)"}, {"reviver", "Trazer de volta curado (teste)"},   -- 11/12 lote Morte
		{"matar_presa", "Presa morre (corpo largado)"}, {"ladrao", "Soltar o ladrão (teste)"}, {"ladrao_forte", "Ladrão forte (teste)"}}},   -- 11/12 lote Depois do agarrao
}
local TECLA = {[Enum.KeyCode.One] = "agarrao", [Enum.KeyCode.Two] = "emboscada", [Enum.KeyCode.Three] = "submersao", [Enum.KeyCode.Four] = "cauda",
	[Enum.KeyCode.R] = "virar", [Enum.KeyCode.X] = "cancelar"}
local ordem = 0
local function cabecalho(txt, cor)
	ordem += 1
	novo("TextLabel", {BackgroundTransparency = 1, Text = txt, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = cor or COR.sec, TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, 0, 0, 20), LayoutOrder = ordem}, lista)
end
local function botao(acao, txt, cor, tecla)
	ordem += 1
	local b = novo("TextButton", {Name = "B_" .. acao, Text = (tecla and (tecla .. "   ") or "") .. txt, Font = Enum.Font.GothamMedium, TextSize = 14, TextColor3 = COR.osso,
		TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, BackgroundColor3 = cor, AutoButtonColor = true, Size = UDim2.new(1, 0, 0, 44), LayoutOrder = ordem}, lista)
	cantos(b, 8); novo("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 8)}, b)
	b.Activated:Connect(function() ev:FireServer(acao) end)
	return b
end
for _, g in ipairs(GRUPOS) do
	cabecalho(g[1])
	for _, b in ipairs(g[3]) do botao(b[1], b[2], g[2], b[3]) end
end
-- diagnostico: respostas tecnicas na tela (desligado por padrao)
cabecalho("Diagnóstico")
local debugLigado = false
do
	ordem += 1
	local b = novo("TextButton", {Name = "B_debug", Text = "Respostas técnicas na tela: não", Font = Enum.Font.GothamMedium, TextSize = 14, TextColor3 = COR.osso,
		TextXAlignment = Enum.TextXAlignment.Left, BackgroundColor3 = COR.botao, Size = UDim2.new(1, 0, 0, 44), LayoutOrder = ordem}, lista)
	cantos(b, 8); novo("UIPadding", {PaddingLeft = UDim.new(0, 10)}, b)
	b.Activated:Connect(function() debugLigado = not debugLigado; b.Text = "Respostas técnicas na tela: " .. (debugLigado and "sim" or "não") end)   -- local, nao vai ao servidor
end
-- avancado: separado e com contorno de alerta
cabecalho("Avançado — remove ou recria o crocodilo", COR.ferrugem)
for _, a in ipairs({{"remover_croc", "Remover o crocodilo (teste de despawn)"}, {"novo_croc", "Trazer um crocodilo novo"}}) do
	local b = botao(a[1], a[2], Color3.fromRGB(58, 34, 28)); contorno(b, COR.ferrugem, 1.5, 0.1)
end
ordem += 1
novo("TextLabel", {BackgroundTransparency = 1, Text = "Montar: toque no botão Montar perto da sela. Água de verdade: Canal ao sul.", Font = Enum.Font.Gotham, TextSize = 12,
	TextColor3 = COR.sec, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = ordem}, lista)
-- aviso tecnico flutuante (so com diagnostico ligado)
local aviso = novo("TextLabel", {Name = "AvisoTecnico", BackgroundColor3 = COR.fundo, BackgroundTransparency = 0.15, TextColor3 = COR.osso, TextWrapped = true, Font = Enum.Font.Gotham,
	TextSize = 13, Text = "", Visible = false, AnchorPoint = Vector2.new(0.5, 1), AutomaticSize = Enum.AutomaticSize.Y}, gui)
cantos(aviso, 8); novo("UIPadding", {PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)}, aviso)

local function crocodilo() local T = workspace:FindFirstChild("Teste_Crocodilo"); return T and T:FindFirstChild("Crocodilo_Primordial") end
local function souCavaleiro() local c = crocodilo(); return c ~= nil and c:GetAttribute("CavaleiroUserId") == lp.UserId end
local function abrir(v)
	gaveta.Visible = v
	aba.Text = v and "Fechar" or "Testes"
end
aba.Activated:Connect(function() abrir(not gaveta.Visible) end)
-- 28/11 (usuario): na tela fica SO o HUD do jogador. A entrada "Testes" nasce escondida; F2 (PC) mostra/esconde
-- para quem esta testando. Escondida = gaveta fechada (o servidor continua autorizando os comandos de teste).
local mostrarTestes = false
local function aplicarTestes()
	aba.Visible = mostrarTestes
	if not mostrarTestes then abrir(false) end
end
aplicarTestes()

local function dispor()
	local A = gui.AbsoluteSize; local W, H = A.X, A.Y
	if W < 50 then return end
	local s = math.clamp(math.min(W, H) / 390, 0.95, 1.3)
	local M = math.floor((math.min(W, H) <= 420 and 14 or 24) * s)
	-- zonas iguais as do HUD da montaria: analogico no canto inferior esquerdo, status no alto a esquerda, poderes a direita
	local analogH, analogW = math.min(H * 0.5, 240 * s), math.min(W * 0.42, 250 * s)
	local poderes = math.floor(200 * s)                               -- largura reservada ao canto dos poderes (o Correr se esconde com a gaveta aberta)
	local abaW, abaH = math.floor(64 * s), math.max(44, math.floor(36 * s))
	local gx, gy, gw, gh
	if W >= H then                                                     -- paisagem: coluna do meio, altura toda
		gx = math.floor(analogW + 10 * s); gy = math.floor(M * 0.6)
		gw = math.floor(math.clamp(W - poderes - gx - 10 * s, 200, 300)); gh = math.floor(H - gy - M * 0.6)
	else                                                               -- retrato: abaixo do status, acima do analogico
		gx = M; gy = math.floor(M * 0.6 + 120 * s)
		gw = W - 2 * M; gh = math.floor(math.max(200, H - gy - analogH - 10 * s))
	end
	gaveta.Size = UDim2.fromOffset(gw, gh); gaveta.Position = UDim2.fromOffset(gx, gy)
	aba.Size = UDim2.fromOffset(abaW, abaH)
	-- aberta: "Fechar" no canto do cabecalho da gaveta
	aba.Text = gaveta.Visible and "Fechar" or "Testes"
	-- fechada (28/11 compacto): no alto a direita, ao lado do "?" do HUD (mesmas medidas do HUD), longe dos ataques e do analogico
	local Mh = math.floor((math.min(W, H) <= 420 and 12 or 22) * s); local gaph = math.floor(6 * s)
	local dW, dH, q = math.floor(100 * s), math.max(48, math.floor(44 * s)), math.max(48, math.floor(44 * s))
	local yDir = math.floor(Mh * 0.6); if H >= 600 then yDir += math.floor(84 * s) end
	local xAba = W - Mh - dW - gaph - q - gaph - abaW
	aba.Position = gaveta.Visible and UDim2.fromOffset(gx + gw - abaW - 6, gy + 6) or UDim2.fromOffset(xAba, yDir + (dH - abaH) / 2)
	topo.Size = UDim2.new(1, -(abaW + 10), 0, 20); sub.Size = UDim2.new(1, -(abaW + 10), 0, 30)
	local estreita = gw - abaW - 30 < 150
	topo.Text = estreita and "Testes" or "Testes do piloto"
	sub.Text = estreita and "Só do place de teste" or "Ferramenta do place de teste (não é habilidade do jogo)"
	local analog = analogH
	aviso.Size = UDim2.fromOffset(math.min(520, W - 2 * M), 0); aviso.Position = UDim2.new(0.5, 0, 1, -analog - 8)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(dispor)
gaveta:GetPropertyChangedSignal("Visible"):Connect(dispor)
gui.Parent = lp:WaitForChild("PlayerGui")
dispor()

-- ao montar a gaveta fecha sozinha (o jogador reabre se quiser)
local estavaMontado = false
game:GetService("RunService").Heartbeat:Connect(function()
	local m = souCavaleiro()
	if m and not estavaMontado then abrir(false) end
	estavaMontado = m
end)

local n = 0
ev.OnClientEvent:Connect(function(tipo, txt)
	if tipo ~= "msg" then return end
	resultado.Text = tostring(txt); resultado.TextColor3 = COR.osso
	if not debugLigado then return end
	n += 1; local meu = n; aviso.Text = tostring(txt); aviso.Visible = true
	task.delay(4, function() if n == meu then aviso.Visible = false end end)
end)
UIS.InputBegan:Connect(function(inp, proc)
	if proc then return end
	if inp.KeyCode == Enum.KeyCode.F2 then mostrarTestes = not mostrarTestes; aplicarTestes(); return end
	if souCavaleiro() then return end   -- montado: as teclas sao da montaria
	local a = TECLA[inp.KeyCode]; if a then ev:FireServer(a) end
end)
