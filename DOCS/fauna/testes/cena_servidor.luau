-- teste (Play, Server): _G.CENA(bioma, k) poe as 3 especies vivendo num habitat e o jogador longe; workspace.Alvo = 1..3 escolhe quem a camera segue
workspace:SetAttribute("Hora_Fixa", 10); workspace:SetAttribute("Clima_Fixo", "limpo"); workspace:SetAttribute("Fauna", false); workspace:SetAttribute("Alvo", nil)
local f = game.ServerStorage:WaitForChild("Fauna_Teste", 40); local plr = game.Players:GetPlayers()[1]; local F = require(game.ServerScriptService.Fauna_Mundo.Fichas:Clone())
_G.BIO = { pan = { "garca", "javali_brejo", "besouro_luminoso" }, mon = { "ibex", "aguia", "besouro_rochoso" }, flo = { "cervo", "javali", "coruja" }, pla = { "antilope", "avestruz", "tatu" }, tun = { "cabra_neves", "lebre", "mariposa" }, des = { "raposa", "abutre", "escaravelho" }, cos = { "gaivota", "caranguejo", "lagarto" }, cor = { "rato_espinhoso", "corvo", "besouro_cinzas" } }
local V = Vector3.new; _G.LUG = { flo = V(-575, 18, 50), pan = V(7600, 7, -625), mon = V(-3725, 207, 125), pla = V(-950, 17, 5825), tun = V(-1625, 107, -4900), des = V(7600, 154, 4850), cos = V(11800, 11, 5525), cor = V(175, 21, 11450) }
local function chao(p) local rp = RaycastParams.new(); rp.IgnoreWater = true; rp.RespectCanCollide = true; rp.FilterDescendantsInstances = { workspace.Fauna_Mundo }; local g = workspace:Raycast(p + V(0, 70, 0), V(0, -160, 0), rp); return g and g.Position or p end
function _G.CENA(b, q, espera, lista)
	workspace:SetAttribute("Alvo", nil); f:Invoke("limpar"); q = q or _G.LUG[b]; local ids = lista or _G.BIO[b]
	plr:RequestStreamAroundAsync(q); local j = chao(q + V(44, 0, 44)); plr.Character.HumanoidRootPart.Anchored = true; plr.Character:PivotTo(CFrame.new(j + V(0, 4, 0)))
	local o = {}; for i, id in ipairs(ids) do local L = f:Invoke("criar", id, q + ({ V(0, 0, 0), V(16, 0, -6), V(-12, 0, 12) })[i], i == 1 and 2 or 1); for z, m in ipairs(L) do if z == 1 then m:SetAttribute("Cena", i); local z2 = F[id]; m:SetAttribute("CamD", math.max(z2.co, z2.al, z2.la) * 1.45 + 2.6); m:SetAttribute("CamH", math.max(1.4, z2.al)) end end; table.insert(o, id .. " " .. #L) end
	workspace:SetAttribute("Alvo", 1); task.wait(espera or 9); return b .. " " .. table.concat(o, ", ")
end
