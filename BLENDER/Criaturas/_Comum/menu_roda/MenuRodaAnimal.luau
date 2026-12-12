--!strict
-- MenuRodaAnimal (ModuleScript em ReplicatedStorage.Comum) — roda de acoes do animal do jogador.
-- Padrao decidido pelo usuario em 11/12/2026 (lote "Roda comum dos animais", base no Lobo Ancestral):
--   * o dono toca/clica no CORPO do proprio animal (o primeiro objeto do raio da camera precisa ser o animal) e abre uma roda
--     de medalhoes em arco por cima dele, com o nome numa plaquinha; tocar fora fecha; tecla de atalho opcional (PC).
--   * cada animal informa so as suas acoes, os icones e a moldura (tema). A roda nao decide regra de jogo: cada acao chama o
--     codigo do proprio animal, e o servidor do animal valida tudo.
--   * a roda inteira sempre cabe na tela: em tela estreita ela encolhe; nunca chama math.clamp com minimo > maximo.
-- Uso (LocalScript do animal):
--   local Roda = require(ReplicatedStorage.Comum.MenuRodaAnimal)
--   local roda = Roda.novo({ gui = ScreenGui, nome = "MenuLobo", tema = {...}, modelo = fn, estado = fn, podeAbrir = fn,
--                            acoes = { {nome="Btn_Montar", icone="rbxassetid://..", rotulo="Montar" ou fn(m),
--                                       visivel=fn(m, estado), apagado=fn(m)?, manterAberta=bool?, acao=fn(m)} , ... } })
--   apagado = icone cinza que nao reage ao toque (nem afunda, nem chama a acao, nem mostra aviso; a roda fica aberta).
--   roda:abrir(m) / roda:fechar() / roda:aberta()
-- Configuracoes opcionais: teclaAtalho (Enum.KeyCode), atributoAberto (atributo ligado no gui enquanto aberta),
--   aoAbrir(m, estado), porQuadro(m) (chamado a cada quadro, mesmo fechada), ignorar() -> {Instance} (alem do personagem).
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")

local Roda = {}
Roda.__index = Roda

-- medidas base (antes do ajuste a tela) — 11/12: menores que a 1a versao do Lobo (60 px), pedido do usuario
local MEDALHAO, PLACA_L, PLACA_A, TEXTO = 44, 64, 18, 12
local function raioBase(area: Vector2): number return area.Y > 500 and 84 or 70 end
local ARCO_INI, ARCO_FIM = 205, 335                                        -- graus de tela: esquerda -> topo -> direita

local function rotuloDe(ac, m): string
	if type(ac.rotulo) == "function" then return ac.rotulo(m) end
	return ac.rotulo or ""
end

function Roda.novo(cfg)
	local self = setmetatable({}, Roda)
	self.cfg = cfg
	self.eu = Players.LocalPlayer
	local tema = cfg.tema or {}
	self.corNome = tema.corNome or Color3.fromRGB(240, 224, 190)
	self.corApagado = tema.corApagado or Color3.fromRGB(115, 112, 108)
	local mn = Instance.new("Frame"); mn.Name = cfg.nome or "MenuRoda"; mn.Size = UDim2.fromOffset(0, 0); mn.AnchorPoint = Vector2.new(0.5, 0.5)
	mn.BackgroundTransparency = 1; mn.Visible = false; mn.ZIndex = 0; mn.Parent = cfg.gui
	self.frame = mn
	self.escala = Instance.new("UIScale", mn)
	self.ajuste = 1                                                         -- encolhe em tela pequena (aplicado junto da animacao)
	self.botoes = {}
	for _, ac in ipairs(cfg.acoes) do
		local b = Instance.new("ImageButton"); b.Name = ac.nome; b.Size = UDim2.fromOffset(MEDALHAO, MEDALHAO); b.AnchorPoint = Vector2.new(0.5, 0.5)
		b.BackgroundTransparency = 1; b.Image = ac.icone; b.AutoButtonColor = false; b.Visible = false; b.Parent = mn
		local esc = Instance.new("UIScale", b)
		local pl = Instance.new("ImageLabel"); pl.Name = "Placa"; pl.Size = UDim2.fromOffset(PLACA_L, PLACA_A); pl.AnchorPoint = Vector2.new(0.5, 0)
		pl.Position = UDim2.new(0.5, 0, 1, 1); pl.BackgroundTransparency = 1; pl.Image = tema.placa or ""; pl.Parent = b
		local t = Instance.new("TextLabel"); t.Name = "Nome"; t.Size = UDim2.new(1, -10, 1, 0); t.Position = UDim2.fromOffset(5, 0); t.BackgroundTransparency = 1
		t.Font = tema.fonte or Enum.Font.Fantasy; t.TextSize = TEXTO; t.TextColor3 = self.corNome; t.Text = type(ac.rotulo) == "string" and ac.rotulo or ""; t.Parent = pl   -- rotulo-funcao so com o modelo (ao abrir)
		local tr = Instance.new("UIStroke", t); tr.Color = tema.corTraco or Color3.fromRGB(20, 12, 6); tr.Thickness = 1
		local item = {b = b, ac = ac, apagado = nil}
		b.InputBegan:Connect(function(i)                                     -- afunda ao tocar (apagado nao afunda)
			if item.apagado then return end
			if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then esc.Scale = 0.88 end
		end)
		b.InputEnded:Connect(function() esc.Scale = 1 end)
		b.Activated:Connect(function()
			local m = self.alvo; if not m then return end
			if item.apagado then return end                                    -- 12/12 (usuario): apagado nao reage, sem aviso; a roda fica aberta
			if not ac.manterAberta then self:fechar() end
			ac.acao(m)
		end)
		table.insert(self.botoes, item)
	end
	self:_ligarEntrada()
	RunService.RenderStepped:Connect(function() self:_quadro() end)
	return self
end

function Roda:aberta(): boolean return self.frame.Visible end

function Roda:_atualizarBotoes(m, estado): boolean
	local mudou = false
	for _, it in ipairs(self.botoes) do
		local v = it.ac.visivel(m, estado) and true or false
		if it.b.Visible ~= v then it.b.Visible = v; mudou = true end
		local txt = rotuloDe(it.ac, m); if it.b.Placa.Nome.Text ~= txt then it.b.Placa.Nome.Text = txt end
		local ap = it.ac.apagado and it.ac.apagado(m) or false
		if ap ~= it.apagado then
			it.apagado = ap
			it.b.ImageColor3 = ap and self.corApagado or Color3.new(1, 1, 1)
			it.b.Placa.ImageColor3 = ap and self.corApagado or Color3.new(1, 1, 1)
			it.b.Placa.Nome.TextColor3 = ap and Color3.fromRGB(190, 184, 176) or self.corNome
		end
	end
	return mudou
end

function Roda:_dispor()
	local vis = {}
	for _, it in ipairs(self.botoes) do if it.b.Visible then table.insert(vis, it.b) end end
	local R = raioBase(self.cfg.gui.AbsoluteSize); self.raio = R
	for k, b in ipairs(vis) do
		local a = math.rad(#vis == 1 and 270 or (ARCO_INI + (ARCO_FIM - ARCO_INI) * (k - 1) / (#vis - 1)))
		b.Position = UDim2.fromOffset(math.cos(a) * R, math.sin(a) * R)
	end
end

-- quanto a roda ocupa em volta do centro (px, antes do ajuste): lados, topo e baixo (com as placas)
local function extensoes(R: number): (number, number, number)
	local lado = R * math.cos(math.rad(180 - ARCO_INI)) + PLACA_L / 2
	local topo = R + MEDALHAO / 2
	local baixo = R * math.sin(math.rad(ARCO_INI - 180)) + MEDALHAO / 2 + 1 + PLACA_A
	return lado, topo, baixo
end

function Roda:_calcAjuste(area: Vector2): number
	local lado, topo, baixo = extensoes(raioBase(area))
	local M = 8
	return math.min(1, (area.X - 2 * M) / (2 * lado), (area.Y - 2 * M) / (topo + baixo))
end

function Roda:abrir(m)
	local estado = self.cfg.estado(m); if not estado then return end
	self.alvo = m; self.estadoAberto = estado
	self:_atualizarBotoes(m, estado); self:_dispor()
	self.ajuste = self:_calcAjuste(self.cfg.gui.AbsoluteSize)
	self.frame.Visible = true
	if self.cfg.atributoAberto then self.cfg.gui:SetAttribute(self.cfg.atributoAberto, true) end
	self.escala.Scale = 0.55 * self.ajuste                                   -- abre crescendo
	TweenService:Create(self.escala, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = self.ajuste}):Play()
	if self.cfg.aoAbrir then self.cfg.aoAbrir(m, estado) end
end

function Roda:fechar()
	self.frame.Visible = false; self.alvo = nil; self.estadoAberto = nil
	if self.cfg.atributoAberto then self.cfg.gui:SetAttribute(self.cfg.atributoAberto, nil) end
end

-- toque/clique NO animal: o PRIMEIRO objeto que o raio da camera atinge precisa ser o corpo do animal;
-- parede, chao, arvore ou outro jogador na frente = nao abre. So o proprio personagem (e o que o animal pedir) e ignorado.
function Roda:_tocouNoAnimal(m, pos: Vector2): boolean
	local cam = workspace.CurrentCamera; local r = cam:ViewportPointToRay(pos.X, pos.Y)
	local ign = {self.eu.Character}
	if self.cfg.ignorar then for _, x in ipairs(self.cfg.ignorar()) do table.insert(ign, x) end end
	local pr = RaycastParams.new(); pr.FilterType = Enum.RaycastFilterType.Exclude; pr.FilterDescendantsInstances = ign
	local hit = workspace:Raycast(r.Origin, r.Direction * 200, pr)
	return hit ~= nil and hit.Instance:IsDescendantOf(m)
end

function Roda:_ligarEntrada()
	UIS.InputBegan:Connect(function(inp, gp)
		if gp then return end
		local m = self.cfg.modelo()
		if self.cfg.teclaAtalho and inp.KeyCode == self.cfg.teclaAtalho then
			if self:aberta() then self:fechar() elseif m and self.cfg.podeAbrir(m) then self:abrir(m) end
			return
		end
		if inp.UserInputType ~= Enum.UserInputType.MouseButton1 and inp.UserInputType ~= Enum.UserInputType.Touch then return end
		local pos = Vector2.new(inp.Position.X, inp.Position.Y) + GuiService:GetGuiInset()   -- toque vem sem a barra do topo
		if m and self.cfg.podeAbrir(m) and self:_tocouNoAnimal(m, pos) then self:abrir(m) elseif self:aberta() then self:fechar() end   -- tocar fora fecha
	end)
end

function Roda:_quadro()
	local m = self.cfg.modelo()
	if self.cfg.porQuadro then self.cfg.porQuadro(m) end
	if not self:aberta() then return end
	local estado = m and self.cfg.estado(m)
	if not m or m ~= self.alvo or not self.cfg.podeAbrir(m) or estado ~= self.estadoAberto then self:fechar(); return end
	local gui = self.cfg.gui; local area = gui.AbsoluteSize
	if self:_atualizarBotoes(m, estado) or raioBase(area) ~= self.raio then self:_dispor() end   -- botoes mudaram ou a tela mudou de altura
	local aj = self:_calcAjuste(area)
	if math.abs(aj - self.ajuste) > 0.01 then self.ajuste = aj; self.escala.Scale = aj end   -- tela mudou de tamanho
	local cam = workspace.CurrentCamera; local cf = m:GetBoundingBox()
	local p, vis = cam:WorldToViewportPoint(cf.Position)
	local cx, cy
	if not vis or p.Z <= 0 then cx, cy = area.X / 2, area.Y * 0.6               -- animal fora da tela: roda no meio
	else                                                                       -- ponto da tela -> coordenadas do gui (ScreenGui ou um Frame dentro dele)
		local sg = gui:IsA("ScreenGui") and gui or gui:FindFirstAncestorOfClass("ScreenGui")
		local off = gui:IsA("ScreenGui") and Vector2.zero or gui.AbsolutePosition
		cx, cy = p.X - off.X, p.Y - ((sg and sg.IgnoreGuiInset) and 0 or GuiService:GetGuiInset().Y) - off.Y
	end
	local lado, topo, baixo = extensoes(raioBase(area))
	lado, topo, baixo = lado * self.ajuste + 8, topo * self.ajuste + 8, baixo * self.ajuste + 8
	cx = (lado <= area.X - lado) and math.clamp(cx, lado, area.X - lado) or area.X / 2   -- a roda inteira (com as placas) cabe na tela
	cy = (topo <= area.Y - baixo) and math.clamp(cy, topo, area.Y - baixo) or area.Y / 2
	self.frame.Position = UDim2.fromOffset(cx, cy)
end

return Roda
