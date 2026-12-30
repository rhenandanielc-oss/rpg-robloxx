-- Leao_Mundo/Efeitos (27/12): o que os poderes do Leao fazem em quem e atingido ou ajudado. So servidor; a tela desenha pelos atributos daqui.
-- Salto Solar: ofusca 1 s (pessoa: clarao na tela; animal: 25% mais devagar). Garra Solar: queimadura leve de luz por 3 s. Rugido de Comando: aliados +15% de velocidade e +10% de
-- dano, inimigos -10% de dano, 8 s. Atributos (hora em que acaba): OfuscadoAte, QueimaLuzAte, RugidoAte (ajudado), AcuadoAte (enfraquecido).
local Players = game:GetService("Players"); local SS = game:GetService("ServerStorage"); local M = {}; local F, Q = {}, {}
local function agora() return workspace:GetServerTimeNow() end
local function vivo(a) local h = a:FindFirstChildOfClass("Humanoid"); if h then return h.Health > 0 end; return a.Parent ~= nil and not a:GetAttribute("Incapacitado") and a:GetAttribute("Estado") ~= "Morto" and (a:GetAttribute("Vida") or 1) > 0 end
function M.ofuscar(a, seg)
	if a:FindFirstChildOfClass("Humanoid") then a:SetAttribute("OfuscadoAte", agora() + seg) return end; a:SetAttribute("OfuscadoAte", agora() + seg); a:SetAttribute("LentidaoControle", 0.25); a:SetAttribute("LentidaoAte", agora() + seg)
end
function M.queimar(a, dano, seg, de, contra)                                  -- dano por segundo; nao gasta a guarda de ninguem e nao soma com outra queimadura igual
	local x = Q[a]; if x then x.n = seg; x.dano = math.max(x.dano, dano); x.de = de; a:SetAttribute("QueimaLuzAte", agora() + seg) return end
	x = { n = seg, dano = dano, de = de }; Q[a] = x; a:SetAttribute("QueimaLuzAte", agora() + seg)
	task.spawn(function()
		while x.n > 0 do
			task.wait(1); x.n -= 1; if not a.Parent or not vivo(a) then break end; local h = a:FindFirstChildOfClass("Humanoid")
			if h then local plr = Players:GetPlayerFromCharacter(a); local g = plr and SS:FindFirstChild("Golpe_Especial"); if g then pcall(g.Invoke, g, plr, "veneno", x.de, x.dano) end; h:TakeDamage(x.dano)
			else local f = a:FindFirstChild("ReceberDano"); if f then pcall(f.Invoke, f, x.dano * contra, "luz", x.de) end end
		end; Q[a] = nil; if a.Parent then a:SetAttribute("QueimaLuzAte", nil) end
	end)
end
function M.acuar(a, seg) a:SetAttribute("AcuadoAte", agora() + seg) end
local BASE = { [16] = true, [20] = true, [14] = true, [17] = true }           -- so os passos normais da pessoa; gelo, correntes e guarda continuam mandando
function M.animar(ch, seg, vel) local h = ch and ch:FindFirstChildOfClass("Humanoid"); if not h or h.Health <= 0 then return end; ch:SetAttribute("RugidoAte", agora() + seg); local f = F[ch]; if f and f.h == h then f.ate = os.clock() + seg; return end; F[ch] = { h = h, ate = os.clock() + seg, k = 1 + vel } end
task.spawn(function()
	while true do
		task.wait(0.1); local t = os.clock()
		for ch, f in pairs(F) do local h = f.h
			if not ch.Parent or h.Health <= 0 then F[ch] = nil elseif t > f.ate or h.Sit then if f.pus and math.abs(h.WalkSpeed - f.pus) < 0.02 then h.WalkSpeed = f.era end; F[ch] = nil; ch:SetAttribute("RugidoAte", nil)
			elseif BASE[h.WalkSpeed] then f.era = h.WalkSpeed; f.pus = f.era * f.k; h.WalkSpeed = f.pus elseif f.pus and math.abs(h.WalkSpeed - f.pus) > 0.02 then f.pus = nil end end
	end
end)
return M
