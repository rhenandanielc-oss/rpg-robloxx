-- Missoes_Sons (30/12/2026): sons discretos das missoes, no mesmo instante do que acontece. So escuta os recados do servidor; nao decide nada. Sons da biblioteca do Roblox. Volumes PROVISORIOS.
-- Desligar: workspace:SetAttribute("Missoes_Sons", false)
local Players, RS, Debris, SS = game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("Debris"), game:GetService("SoundService")
local plr = Players.LocalPlayer
local remoto = RS:WaitForChild("Remotes"):WaitForChild("Missoes")
local gui = plr:WaitForChild("PlayerGui"):WaitForChild("Missoes")
local mini, fala = gui:WaitForChild("Mini"), gui:WaitForChild("Fala")
local S = {                                                               -- id, volume, velocidade, comeco, fim (segundos)
	papel = { 5168055564, 0.35, 1 }, folhear = { 9118835637, 0.3, 1.05 }, madeira = { 9125573844, 0.45, 1, 0, 0.6 }, moedas = { 9121189379, 0.32, 1 },
	chama = { 4510176414, 0.32, 1 }, corte = { 9114164480, 0.4, 0.85 }, aco = { 9119747138, 0.28, 1, 0, 0.7 }, pancada = { 9125573844, 0.5, 0.55, 0, 0.6 },
	alerta = { 9120675904, 0.5, 1 }, feito = { 9040482556, 0.34, 1 }, fim = { 1848307375, 0.36, 1 }, carroca = { 9112778661, 0.4, 1 },
}
local pasta = Instance.new("Folder"); pasta.Name = "Sons_Missoes"; pasta.Parent = SS
for n, d in pairs(S) do local x = Instance.new("Sound"); x.Name = n; x.SoundId = "rbxassetid://" .. d[1]; x.Volume = d[2]; x.PlaybackSpeed = d[3]; if d[5] then x.PlaybackRegionsEnabled = true; x.PlaybackRegion = NumberRange.new(d[4], d[5]) end; x.Parent = pasta end
task.spawn(function() game:GetService("ContentProvider"):PreloadAsync(pasta:GetChildren()) end)
local function tocar(n, onde, vol, vel)
	if workspace:GetAttribute("Missoes_Sons") == false then return end
	local b = pasta:FindFirstChild(n); if not b then return end
	local x = b:Clone(); x.Volume *= vol or 1; x.PlaybackSpeed *= (vel or 1) * (0.96 + math.random() * 0.08)
	if n == "feito" or n == "fim" then x.PlaybackSpeed = b.PlaybackSpeed end
	local pai = pasta; local ponto
	if onde then if typeof(onde) == "Vector3" then ponto = Instance.new("Attachment"); ponto.WorldPosition = onde; ponto.Parent = workspace.Terrain; pai = ponto else pai = onde end; x.RollOffMode = Enum.RollOffMode.InverseTapered; x.RollOffMinDistance = 14; x.RollOffMaxDistance = 130 end
	x.Parent = pai; x:Play(); Debris:AddItem(ponto or x, 9)
end
local PAPEL = { folha = true, livro = true, mapa = true }
local CHAMA = { poste = true, velas = true }
local MACIO = { bolsa = true, saco = true, cesto = true, corda = true, erva = true, filhote = true, frasco = true }
local cena
local function lugar(i) local a = cena and cena.alvos and cena.alvos[i]; return a and Vector3.new(a[1][1], a[1][2] + 1.5, a[1][3]) end
local function toque(i, vol, vel)
	local a = cena and cena.alvos and cena.alvos[i]; if not a then return end; local n = a[2] or ""
	if cena.t == "rastro" or cena.t == "ir" or cena.t == "perseguir" then return end
	tocar(PAPEL[n] and "folhear" or CHAMA[n] and "chama" or MACIO[n] and "papel" or "madeira", lugar(i), vol, vel)
end
local E = {}
function E.cena(d) cena = d end
function E.fala() tocar("papel", nil, 0.45, 1.1) end
function E.examinar() tocar("folhear", nil, 0.8) end
function E.alvo(i) if cena and cena.t == "habilidade" then return end; toque(i) end                  -- no minijogo o som ja veio das batidas
function E.ordem(_, i, ok) if ok then toque(i) else tocar("pancada", lugar(i), 0.7) end end
function E.luzes() if cena and cena.t == "luzes" then local n = cena.alvos[1] and cena.alvos[1][2]; tocar(n == "comporta" and "madeira" or "chama", nil, 0.8) end end
function E.resposta() tocar("papel", nil, 0.5, 1.15) end
function E.feita(d) tocar(d.fim and "fim" or d.rep and "moedas" or "feito"); if not d.rep then task.delay(0.35, tocar, "moedas") end end
function E.recado(t) if t == "Viram você!" or (type(t) == "string" and t:sub(1, 9) == "Emboscada") then tocar("alerta") end end
function E.golpe(m) local r = m and m.Parent and m:FindFirstChild("HumanoidRootPart"); if r then tocar("aco", r) end end
function E.ferido() tocar("pancada", nil, 0.8) end
function E.escuro(t) if type(t) == "string" and t:find("carro") then local x = pasta.carroca:Clone(); x.Volume = 0; x.Parent = pasta; x:Play(); game:GetService("TweenService"):Create(x, TweenInfo.new(0.6), { Volume = 0.3 }):Play(); task.delay(2.8, function() game:GetService("TweenService"):Create(x, TweenInfo.new(0.8), { Volume = 0 }):Play(); Debris:AddItem(x, 1) end) end end
remoto.OnClientEvent:Connect(function(q, ...) local f = E[q]; if f then f(...) end end)
mini:GetAttributeChangedSignal("Bateu"):Connect(function() local v = mini:GetAttribute("Bateu"); tocar(v > 0 and "madeira" or "pancada", nil, v > 0 and 1 or 0.55) end)
fala:GetPropertyChangedSignal("Visible"):Connect(function() if not fala.Visible then tocar("papel", nil, 0.2, 0.9) end end)

-- espada simples: corta o ar no gesto
local function personagem(c) c.ChildAdded:Connect(function(t) if t:IsA("Tool") and t.Name == "Espada Simples" and not t:GetAttribute("ComSom") then t:SetAttribute("ComSom", true); t.Activated:Connect(function() tocar("corte") end) end end) end
plr.CharacterAdded:Connect(personagem); if plr.Character then personagem(plr.Character) end

-- carroca da escolta: range enquanto anda
local inim = workspace:WaitForChild("Missoes_Inimigos")
local function carro(m)
	task.wait(0.2); if not (m.Parent and m:GetAttribute("Escolta")) then return end
	local p = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart", true); if not p then return end
	local x = pasta.carroca:Clone(); x.Looped = true; x.Volume = 0; x.RollOffMode = Enum.RollOffMode.InverseTapered; x.RollOffMinDistance = 14; x.RollOffMaxDistance = 120; x.Parent = p; x:Play()
	local ant = m:GetPivot().Position
	while m.Parent and x.Parent do task.wait(0.15); local q = m:GetPivot().Position; local anda = (q - ant).Magnitude > 0.15 and workspace:GetAttribute("Missoes_Sons") ~= false; ant = q; x.Volume += ((anda and 0.42 or 0) - x.Volume) * 0.35 end
end
inim.ChildAdded:Connect(carro); for _, m in ipairs(inim:GetChildren()) do task.spawn(carro, m) end
