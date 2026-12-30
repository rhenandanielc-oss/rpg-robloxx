-- Bufalo_Mundo/Efeitos (27/12): o que os poderes do Bufalo fazem em quem e atingido ou protegido. So servidor; a tela desenha pelos atributos daqui.
-- Pisoteio: 30% mais devagar por 3 s. Guarda da Manada: 8 s com 20% menos dano (devolve 20% do que a vida perdeu; nunca salva de um golpe que mataria).
-- Atributos: GuardaBufalo (hora em que acaba), LentoBufalo (hora em que acaba). Derrubar quem leva a carga e do script das armas (atributo EmAtaque = CargaDeChifres).
local Players = game:GetService("Players"); local M = {}; local F, G = {}, {}
local function agora() return workspace:GetServerTimeNow() end
local function solta(h, f) if f.pus and h.Parent and math.abs(h.WalkSpeed - f.pus) < 0.02 then h.WalkSpeed = 16 end; f.pus = nil end
function M.lento(a, parte, seg)
	local h = a:FindFirstChildOfClass("Humanoid"); if not h then a:SetAttribute("LentidaoControle", parte); a:SetAttribute("LentidaoAte", agora() + seg); a:SetAttribute("LentoBufalo", agora() + seg) return end
	if h.Health <= 0 or h.Sit then return end; a:SetAttribute("LentoBufalo", agora() + seg); local f = F[a] or { h = h }; f.k = 1 - parte; f.ate = os.clock() + seg; F[a] = f
end
function M.guarda(ch, seg, parte)                                             -- pessoa protegida
	local h = ch and ch:FindFirstChildOfClass("Humanoid"); if not h or h.Health <= 0 then return end; ch:SetAttribute("GuardaBufalo", agora() + seg); local g = G[ch]; if g then g.ate = os.clock() + seg return end
	g = { ate = os.clock() + seg, vida = h.Health }; G[ch] = g
	g.c = h.HealthChanged:Connect(function(v) local q = g.vida - v; if q > 0.05 and v > 0 and os.clock() < g.ate and not g.meu then g.meu = true; h.Health = math.min(g.vida, v + q * parte); g.meu = nil; g.vida = h.Health else g.vida = v end end)
end
task.spawn(function()
	while true do
		task.wait(0.1); local t = os.clock()
		for a, f in pairs(F) do local h = f.h; if not a.Parent or h.Health <= 0 then F[a] = nil elseif t > f.ate or h.Sit then solta(h, f); a:SetAttribute("LentoBufalo", nil); F[a] = nil
			elseif f.pus and math.abs(h.WalkSpeed - f.pus) > 0.02 and h.WalkSpeed < f.pus then f.pus = nil      -- outro efeito mais forte esta mandando
			elseif h.WalkSpeed > 16 * f.k then h.WalkSpeed = 16 * f.k; f.pus = 16 * f.k end end
		for ch, g in pairs(G) do if not ch.Parent or t > g.ate then g.c:Disconnect(); G[ch] = nil; if ch.Parent then ch:SetAttribute("GuardaBufalo", nil) end end end
	end
end)
return M
