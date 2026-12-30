-- teste (Play, Client): esconde a tela do jogador e segue o animal escolhido em workspace.Alvo
local L, W, plr = game.Lighting, workspace, game.Players.LocalPlayer; if _G.CON then _G.CON:Disconnect() end
for _, g in ipairs(plr.PlayerGui:GetChildren()) do if g:IsA("ScreenGui") and g.Enabled then g:SetAttribute("EraLigada", true); g.Enabled = false end end
local cam = W.CurrentCamera; local cur, ang, pos = nil, 0, nil
local function melhor(m, d, h)
	local c = m.PrimaryPart.Position + Vector3.new(0, h * 0.5, 0); local sol = L:GetSunDirection() * Vector3.new(1, 0, 1); sol = sol.Magnitude > 0.05 and sol.Unit or Vector3.new(1, 0, 0); local rp = RaycastParams.new(); rp.FilterDescendantsInstances = { m, plr.Character }; local bm, ba = -1e9, 0
	for a = 0, 350, 24 do local v = CFrame.Angles(0, math.rad(a), 0) * Vector3.new(0, 0, -1); local s = v:Dot(sol) * 0.8; local para = v * d + Vector3.new(0, h * 0.75, 0); if W:Raycast(c, para * 1.15, rp) then s -= 3 end; if #W:GetPartBoundsInRadius(c + para, 1.6) > 0 then s -= 0.6 end
		s += math.abs(v:Dot(m.PrimaryPart.CFrame.RightVector)) * 0.7 + math.max(0, v:Dot(m.PrimaryPart.CFrame.LookVector)) * 0.6; if s > bm then bm, ba = s, a end end; return ba
end
_G.CON = game:GetService("RunService").RenderStepped:Connect(function(dt)
	local n = W:GetAttribute("Alvo"); if not n then return end; cam.CameraType = Enum.CameraType.Scriptable
	local m; for _, x in ipairs(W.Fauna_Mundo:GetChildren()) do if x:GetAttribute("Cena") == n and x.PrimaryPart then m = x end end; if not m then return end
	local d, h = (m:GetAttribute("CamD") or 10) * (W:GetAttribute("Zoom") or 1), m:GetAttribute("CamH") or 3
	if cur ~= m then cur = m; ang = melhor(m, d, h); pos = m.PrimaryPart.Position end
	local q = m.PrimaryPart.Position; pos = (pos - q).Magnitude > 30 and q or pos:Lerp(q, math.min(1, dt * 5)); ang += dt * (W:GetAttribute("Gira") or 3)
	local c = pos + Vector3.new(0, h * 0.5, 0); local p = c + (CFrame.Angles(0, math.rad(ang), 0) * Vector3.new(0, 0, -1)) * d + Vector3.new(0, math.max(h * 0.55, d * 0.3), 0)
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Include; rp.FilterDescendantsInstances = { W.Terrain }; local g = W:Raycast(p + Vector3.new(0, 14, 0), Vector3.new(0, -30, 0), rp); local mi = W:GetAttribute("CamMin") or 3.6; if g and p.Y < g.Position.Y + mi then p = Vector3.new(p.X, g.Position.Y + mi, p.Z) end
	cam.CFrame = CFrame.lookAt(p, c); cam.FieldOfView = 55
end)
return "camera pronta"
