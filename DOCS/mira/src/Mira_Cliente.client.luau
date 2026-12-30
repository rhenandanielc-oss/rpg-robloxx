-- Mira_Cliente (29/12): a mira travada dos animais montados, com o mesmo desenho da mira do Lobo Ancestral (anel branco no peito, sem texto nem contorno).
-- PC: T (ou botao do meio) trava em quem esta mais perto do cursor; T de novo solta. Controle: R3. Celular: tocar no corpo trava; tocar no vazio solta.
-- So escolhe e mostra: quem decide e o servidor (ServerScriptService.MiraAnimais). Lobo Ancestral e dragoes tem a mira deles: aqui ficam de fora.
local RS = game:GetService("ReplicatedStorage"); local Players = game:GetService("Players"); local UIS = game:GetService("UserInputService"); local CAS = game:GetService("ContextActionService"); local Run = game:GetService("RunService"); local CS = game:GetService("CollectionService")
local eu = Players.LocalPlayer; local RE = RS:WaitForChild("Mira_Alvo"); local pg = eu:WaitForChild("PlayerGui")
local ALCANCE, SOLTA, TELA = 90, 130, 0.35                                   -- [PROVISORIO] trava ate / solta em / distancia maxima do cursor (parte da tela)
local gui = Instance.new("ScreenGui"); gui.Name = "MiraAnimais"; gui.ResetOnSpawn = false; gui.DisplayOrder = 6; gui.Parent = pg
local anel = Instance.new("Frame"); anel.Name = "Anel"; anel.AnchorPoint = Vector2.new(0.5, 0.5); anel.Size = UDim2.fromOffset(28, 28); anel.BackgroundTransparency = 1; anel.Visible = false; anel.Parent = gui
local function redondo(f) local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0.5, 0); c.Parent = f end
redondo(anel); local tr = Instance.new("UIStroke"); tr.Thickness = 2; tr.Color = Color3.fromRGB(250, 250, 245); tr.Parent = anel
local pt = Instance.new("Frame"); pt.AnchorPoint = Vector2.new(0.5, 0.5); pt.Position = UDim2.fromScale(0.5, 0.5); pt.Size = UDim2.fromOffset(4, 4); pt.BorderSizePixel = 0; pt.BackgroundColor3 = tr.Color; pt.Parent = anel; redondo(pt)

local animal, alvo, ancora, nome = nil, nil, nil, nil
local function raiz(a) return a:FindFirstChild("HumanoidRootPart") or a.PrimaryPart end
local function montaria()                                                    -- o animal em que eu estou montado (menos Lobo Ancestral e dragoes)
	local c = eu.Character and eu.Character:FindFirstChild("HumanoidRootPart"); if not c then return nil end; local sim = false
	for k, v in pairs(eu:GetAttributes()) do if v == "montado" and k:sub(1, 2) == "No" then sim = true break end end; local mel, md
	for _, m in ipairs(CS:GetTagged("ArmasCriatura")) do if m.PrimaryPart and not m:GetAttribute("FormaRegional") and (sim and m:GetAttribute("DonoUserId") == eu.UserId or m:GetAttribute("CavaleiroUserId") == eu.UserId and m:GetAttribute("FaseMontaria") == "montado" and not m:FindFirstAncestor("Fauna_LoboAncestral")) then
		local d = (m.PrimaryPart.Position - c.Position).Magnitude; if d < 40 and (not md or d < md) then mel, md = m, d end end end; return mel
end
local function sumido(a) local ate = a:GetAttribute("PassoInvisivel"); return a:GetAttribute("Invisivel") ~= nil and a:GetAttribute("Invisivel") ~= false or a:GetAttribute("Enterrado") == true or type(ate) == "number" and ate > workspace:GetServerTimeNow() end
local function vale(a)
	if not a or not a:IsDescendantOf(workspace) or a == eu.Character or a:GetAttribute("DonoUserId") == eu.UserId or not raiz(a) or sumido(a) then return false end
	local h = a:FindFirstChildOfClass("Humanoid"); if h then return h.Health > 0 end; return CS:HasTag(a, "ArmasCriatura") and not a:GetAttribute("Incapacitado") and (a:GetAttribute("Vida") or 1) > 0
end
local function lista()
	local L = {}; for _, p in ipairs(Players:GetPlayers()) do if p ~= eu and vale(p.Character) then table.insert(L, p.Character) end end
	for _, a in ipairs(CS:GetTagged("ArmasCriatura")) do if vale(a) then table.insert(L, a) end end
	local ini = workspace:FindFirstChild("Missoes_Inimigos"); if ini then for _, h in ipairs(ini:GetDescendants()) do if h:IsA("Humanoid") and vale(h.Parent) then table.insert(L, h.Parent) end end end; return L
end
local function peito(a)                                                      -- ponto do peito preso a parte principal (nao treme com os ossos)
	local r = raiz(a); if a:FindFirstChildOfClass("Humanoid") then return { r, Vector3.new(0, 0.6, 0) } end; local corpo
	for _, p in ipairs(a:GetDescendants()) do if p:IsA("MeshPart") and p.Transparency < 0.95 and (p.Position - r.Position).Magnitude < 60 and (not corpo or p.Size.Magnitude > corpo.Size.Magnitude) then corpo = p end end
	if not corpo then return { r, Vector3.zero } end; local f = a:GetPivot().LookVector; local comp = math.abs(corpo.CFrame.LookVector:Dot(f)) > 0.7 and corpo.Size.Z or corpo.Size.X; return { r, r.CFrame:PointToObjectSpace(corpo.Position + f * comp * 0.18) }
end
local function soltar() if nome and nome[1].Parent then nome[1].DisplayDistanceType = nome[2] end; nome = nil; if alvo then alvo = nil; ancora = nil; anel.Visible = false; RE:FireServer(nil) end end
local function travar(a) soltar(); alvo = a; ancora = peito(a); local h = a:FindFirstChildOfClass("Humanoid"); if h then nome = { h, h.DisplayDistanceType }; h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end; RE:FireServer(a) end
local function perto(p, lim)                                                 -- quem esta mais perto deste ponto da tela
	local cam = workspace.CurrentCamera; local o = animal and animal:GetPivot().Position; if not o then return nil end; local mel, nota
	for _, a in ipairs(lista()) do local w = raiz(a).Position; if (w - o).Magnitude <= ALCANCE then local v, na = cam:WorldToViewportPoint(w); if na then local d = (Vector2.new(v.X, v.Y) - p).Magnitude; if d <= lim and (not nota or d < nota) then mel, nota = a, d end end end end; return mel
end
local function escolher()
	if alvo then soltar() return end; local t = workspace.CurrentCamera.ViewportSize; local p = t / 2
	if UIS.MouseEnabled and UIS:GetLastInputType() ~= Enum.UserInputType.Gamepad1 then local q = UIS:GetMouseLocation(); if q.X >= 0 and q.Y >= 0 and q.X <= t.X and q.Y <= t.Y then p = q end end; local a = perto(p, math.min(t.X, t.Y) * TELA); if a then travar(a) end
end
local function comando(_, st) if st == Enum.UserInputState.Begin and animal then escolher() end; return Enum.ContextActionResult.Sink end
UIS.TouchTapInWorld:Connect(function(pos, usado)
	if usado or not animal then return end; local cam = workspace.CurrentCamera; local q = cam:ViewportPointToRay(pos.X, pos.Y); local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = { animal, eu.Character }
	local h = workspace:Raycast(q.Origin, q.Direction * 300, rp); local m = h and h.Instance:FindFirstAncestorOfClass("Model"); while m and not vale(m) do m = m:FindFirstAncestorOfClass("Model") end; m = m or perto(pos, 46); if m then if m ~= alvo then travar(m) end else soltar() end
end)
task.spawn(function()
	while true do task.wait(0.2); local m = montaria()
		if m ~= animal then soltar(); animal = m; if m then CAS:BindActionAtPriority("MiraAnimais", comando, false, Enum.ContextActionPriority.High.Value + 12, Enum.KeyCode.T, Enum.UserInputType.MouseButton3, Enum.KeyCode.ButtonR3) else CAS:UnbindAction("MiraAnimais") end end
		if alvo and (not animal or not vale(alvo) or (raiz(alvo).Position - animal:GetPivot().Position).Magnitude > SOLTA) then soltar() end end
end)
local ve, tVe, tela = false, 0, nil
Run:BindToRenderStep("MiraAnimais", Enum.RenderPriority.Camera.Value + 5, function()
	if not alvo or not ancora or not ancora[1].Parent then if anel.Visible then anel.Visible = false end; tela = nil return end; local cam = workspace.CurrentCamera; local w = ancora[1].CFrame:PointToWorldSpace(ancora[2])
	if os.clock() - tVe > 0.1 then tVe = os.clock(); local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.RespectCanCollide = true; local ex = { alvo, animal }; for _, p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(ex, p.Character) end end; rp.FilterDescendantsInstances = ex; ve = workspace:Raycast(cam.CFrame.Position, w - cam.CFrame.Position, rp) == nil end      -- atras de parede o anel some: nao entrega a posicao
	local v, na = cam:WorldToScreenPoint(w); if na and ve then local p = Vector2.new(v.X, v.Y); tela = tela and (tela - p).Magnitude < 60 and tela:Lerp(p, 0.6) or p; anel.Position = UDim2.fromOffset(tela.X, tela.Y); anel.Visible = true else anel.Visible = false; tela = nil end
end)
