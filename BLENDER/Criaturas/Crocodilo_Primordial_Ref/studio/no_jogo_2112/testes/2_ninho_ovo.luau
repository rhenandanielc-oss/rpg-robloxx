-- Servidor, Play: leva o jogador ao ninho e diz se a guarda esta perto. O ovo e pego pelo prompt no cliente (tecla E, 1,5 s).
local plr = game.Players:GetPlayers()[1]; local p = workspace:GetAttribute("NinhoCrocodiloPos"); assert(p, "sem ninho")
plr:RequestStreamAroundAsync(p); plr.Character:PivotTo(CFrame.new(p + Vector3.new(7, 5, 0))); task.wait(2)
local n = workspace.Ninho_CrocodiloPrimordial; local r = {("guardado=%s"):format(tostring(n:GetAttribute("Guardado")))}
for _, m in ipairs(game:GetService("CollectionService"):GetTagged("CrocodiloPrimordial")) do if m:IsDescendantOf(workspace) then local d = (m:GetPivot().Position - p).Magnitude; if d < 120 then table.insert(r, ("%s a %.0f"):format(m.Parent.Name, d)) end end end
return table.concat(r, " | ")
