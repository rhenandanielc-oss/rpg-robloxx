-- Perfil_Aviso_Cliente (31/12/2026): enquanto o progresso nao chega, cobre a tela e explica a espera. Some sozinho; nao aparece se o carregamento for rapido.
local plr = game:GetService("Players").LocalPlayer
local TS = game:GetService("TweenService")
local TEXTO = {
	carregando = "Buscando o seu progresso...",
	conexao = "A conexão está demorando. Seguimos tentando buscar o seu progresso.",
	outro = "Seu progresso ainda está sendo guardado em outro servidor. Isso pode levar até dois minutos.",
}
local gui, rotulo
local function criar()
	gui = Instance.new("ScreenGui"); gui.Name = "EsperaPerfil"; gui.IgnoreGuiInset = true; gui.DisplayOrder = 900; gui.ResetOnSpawn = false
	local f = Instance.new("Frame"); f.Name = "Fundo"; f.Size = UDim2.fromScale(1, 1); f.BackgroundColor3 = Color3.fromRGB(14, 18, 16); f.BorderSizePixel = 0; f.Active = true; f.Parent = gui
	rotulo = Instance.new("TextLabel"); rotulo.AnchorPoint = Vector2.new(0.5, 0.5); rotulo.Position = UDim2.fromScale(0.5, 0.5); rotulo.Size = UDim2.new(0.8, 0, 0, 90)
	rotulo.BackgroundTransparency = 1; rotulo.TextColor3 = Color3.fromRGB(236, 228, 206); rotulo.Font = Enum.Font.Merriweather; rotulo.TextSize = 22; rotulo.TextWrapped = true; rotulo.Parent = f
	gui.Parent = plr:WaitForChild("PlayerGui")
end
local entrou = os.clock()
local function ver()
	local e = plr:GetAttribute("PerfilEspera")
	if e and os.clock() - entrou > 1.5 then
		if not gui then criar() end
		rotulo.Text = TEXTO[e] or TEXTO.carregando
	elseif not e and gui then
		local g = gui; gui = nil
		TS:Create(g.Fundo, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play(); TS:Create(rotulo, TweenInfo.new(0.3), { TextTransparency = 1 }):Play()
		task.delay(0.6, g.Destroy, g)
	end
end
plr:GetAttributeChangedSignal("PerfilEspera"):Connect(ver)
task.delay(1.6, ver)
