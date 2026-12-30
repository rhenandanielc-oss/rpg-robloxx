-- NinhoRefugio (26/12): o ninho do dragao no Refugio de cada jogador. Cada dragao so choca na regiao do proprio bioma (pedido do usuario): o das
-- Montanhas, nas Montanhas do Refugio, depois de abertas. O Glacial e o Sombrio esperam a Tundra e as Terras Corrompidas (fora do lancamento).
-- O dono coloca o ovo, aquece (cuidado acelera) e ve o filhote nascer. O ovo e o nascimento sao do Refugio_Biomas/Ovo.
local Players = game:GetService("Players"); local Bi = require(game:GetService("ServerScriptService"):WaitForChild("Refugio_Biomas"))
local Ch = require(game:GetService("ReplicatedStorage"):WaitForChild("Choco"):WaitForChild("Choco"))
local M = {}; local areas = {}                                          -- [uid] = {R, m, centro, ovo, forma, id}
local REGIOES = { montanhas = "Montanhas" }                             -- regiao -> tema do ninho
local H
local function pedido(p, nome, texto, seg) local pr = Instance.new("ProximityPrompt"); pr.Name = nome; pr.ObjectText = "Ninho de dragão"; pr.ActionText = texto; pr.HoldDuration = seg; pr.MaxActivationDistance = 18; pr.RequiresLineOfSight = false; pr.KeyboardKeyCode = Enum.KeyCode.E; pr.Enabled = false; pr.Parent = p; return pr end
local function atualizar(uid)
	local a = areas[uid]; if not a or not a.m.Parent then return end; local o = H.estado(uid); if o and Ch.especies[o.forma].bioma ~= a.id then o = nil end
	a.colocar.Enabled = o ~= nil and not o.fim; local forma = o and o.fim and o.forma or nil
	if forma ~= a.forma then if a.ovo then a.ovo:Destroy(); a.ovo = nil end; a.forma = forma; if forma then a.ovo = Bi.Ovo.novo(a.m, a.centro, forma, uid, 0.4); task.spawn(function(e) local c = H.filhote(uid); if c then if e.Parent then Bi.Ovo.amostra(e, c) end; c:Destroy() end end, a.ovo) end end
	if a.ovo and forma then Bi.Ovo.tempo(a.ovo, o.fim, H.total) end
	a.cuidar.Enabled = forma ~= nil and not a.nascendo and os.time() >= H.espera(uid) and os.time() < o.fim
end
local function montar(R)
	local uid = tonumber(R.Name:match("^Refugio_(%d+)$")); if not uid then return end
	for id, tema in pairs(REGIOES) do
		local p; repeat task.wait(1); p = Bi.lugar(R, id) until p or not R.Parent; if not p or R:FindFirstChild("NinhoDoDragao") then return end
		local m, c = Bi.Ninhos.brasa(R, p, tema); m.Name = "NinhoDoDragao"; local s = m.PrimaryPart; if Bi.recem(R, id) then Bi.Ninhos.crescer(m) end
		local a = { R = R, m = m, id = id, centro = c, chao = p, colocar = pedido(s, "Colocar", "Colocar o ovo", 1), cuidar = pedido(s, "Cuidar", "Aquecer o ovo", 1.5) }; areas[uid] = a
		a.colocar.Triggered:Connect(function(plr) if plr.UserId == uid and a.colocar.Enabled and H.colocar(plr) then atualizar(uid) end end)
		a.cuidar.Triggered:Connect(function(plr) if plr.UserId == uid and H.cuidar(plr) then atualizar(uid); if a.ovo then a.ovo:SetAttribute("Aquecido", workspace:GetServerTimeNow()) end end end)
		atualizar(uid)
	end
end
local function nascer(uid, a, plr, hrp)
	a.nascendo = true; a.cuidar.Enabled = false; local o = a.ovo; local forma = a.forma
	Bi.Ovo.nascer(o, function() if H.nascer(plr, a.centro, hrp.Position - a.centro) then print("[DragaoJogador] nasceu: " .. tostring(forma)) end end)
	a.ovo = nil; a.forma = nil; a.nascendo = nil; atualizar(uid)
end
function M.iniciar(h)
	H = h
	local function pasta(p) p.ChildAdded:Connect(function(R) task.spawn(montar, R) end); for _, R in ipairs(p:GetChildren()) do task.spawn(montar, R) end end
	local p = workspace:FindFirstChild("Refugios"); if p then pasta(p) else local c; c = workspace.ChildAdded:Connect(function(o) if o.Name == "Refugios" then c:Disconnect(); pasta(o) end end) end
	task.spawn(function()
		while true do
			task.wait(1)
			for uid, a in pairs(areas) do
				if not a.m.Parent then areas[uid] = nil
				elseif not a.nascendo then
					atualizar(uid); local o = H.estado(uid); local plr = Players:GetPlayerByUserId(uid); local hrp = plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
					if a.ovo and o and o.fim and os.time() >= o.fim and hrp and (hrp.Position - a.centro).Magnitude < 45 and H.pode(plr) then task.spawn(nascer, uid, a, plr, hrp) end
				end
			end
		end
	end)
end
return M
