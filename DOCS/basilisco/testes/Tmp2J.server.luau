-- SO TESTE (nao fica no jogo): poe em ServerScriptService com o nome _Tmp2J e chama StudioTestService:ExecuteMultiplayerTestAsync(2, {}).
-- As contas simuladas tem UserId negativo e o DataService recusa: aqui ganham um numero positivo de mentira (o DataStore ja e o falso, em memoria). Tira desta copia os outros biomas (memoria do PC).
if not game:GetService("RunService"):IsStudio() then return end
local DS = require(game.ServerScriptService.Data.DataService); local orig = DS.LoadProfile
DS.LoadProfile = function(self, uid) if type(uid) == "number" and uid < 0 then local ok, h = orig(self, 9e11 - uid); if ok then self.active[uid] = h end; return ok, h end; return orig(self, uid) end
local q = Instance.new("SpawnLocation"); q.Name = "_Nasce"; q.Anchored = true; q.CanCollide = false; q.Transparency = 1; q.Size = Vector3.new(6, 1, 6); q.CFrame = CFrame.new(4756, 19, 1040); q.Duration = 0; q.Neutral = true; q.Parent = workspace
local t0, n = os.clock(), 0
local function tira(x) if x then for _, c in x:GetChildren() do c:Destroy(); n += 1; if n % 300 == 0 then task.wait() end end; x:Destroy() end end
for _, c in { "Montanhas_Altas", "Tundra_Congelada", "Terras_Corrompidas", "Costas_Selvagens", "Deserto_de_Cristal", "Floresta_Blender" } do tira(workspace:FindFirstChild(c)) end
for _, c in game.ServerStorage:GetChildren() do if c.Name:find("_ANTES_") or c.Name:sub(1, 6) == "TESTE_" then tira(c) end end
print("[2J] leve em " .. math.floor(os.clock() - t0) .. " s")
