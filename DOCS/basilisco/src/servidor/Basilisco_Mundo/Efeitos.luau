-- Basilisco_Mundo/Efeitos (26/12): o que os poderes do Basilisco fazem em quem e atingido. So servidor; a tela so desenha pelos atributos daqui.
-- Toxina: +1 por acerto (ate 5), 5 s; cada uma tira 1 de vida por segundo e 3% da velocidade. Nunca mata sozinha (para em 1 de vida).
-- Olhar: 1,5 s com 60% menos velocidade enquanto a pedra sobe; se a pessoa virar as costas ou sair da vista, acaba na hora. Se nao, 1,5 s de pedra: nao se mexe e nao leva dano;
-- o primeiro golpe quebra a pedra e nao tira vida. Depois, 6 s sem poder ser petrificada. Decisao do usuario (26/12): dash e bloqueio perfeito NAO salvam.
-- Atributos no personagem: Toxina (1..5), PedraDesde (hora em que comecou a subir), Petrificado (hora em que acaba), PedraQuebrou (levou golpe). Etiqueta: EfeitoBasilisco.
local Players = game:GetService("Players"); local CS = game:GetService("CollectionService"); local SS = game:GetService("ServerStorage")
local C = require(script.Parent.Config); local V = Vector3.new; local MORTO = Enum.HumanoidStateType.Dead
local M = {}; local F = {}                                               -- [personagem] = ficha
local function agora() return workspace:GetServerTimeNow() end
local function armas(ch, tipo, valor, m) local p = Players:GetPlayerFromCharacter(ch); local g = p and SS:FindFirstChild("Golpe_Especial"); if g then pcall(g.Invoke, g, p, tipo, m or ch, valor) end end      -- fala com o script das armas: "atordoa" (s), "veneno" (dano que nao e golpe)
local function ficha(ch) local h = ch:FindFirstChildOfClass("Humanoid"); if not h or h.Health <= 0 then return nil end; local f = F[ch]; if not f then f = { ch = ch, h = h, r = ch:FindFirstChild("HumanoidRootPart"), lento = {}, tox = 0 }; F[ch] = f; CS:AddTag(ch, "EfeitoBasilisco") end; return f end
local function passo(f)                                                  -- a velocidade do momento; so mexe na velocidade que ele mesmo pos
	local k = 1 - C.toxina.lento * f.tox; for _, x in pairs(f.lento) do k = math.min(k, x) end; local h = f.h
	if k >= 0.999 then if f.pus and math.abs(h.WalkSpeed - f.pus) < 0.02 then h.WalkSpeed = 16 end; f.pus = nil return end
	if f.pus and math.abs(h.WalkSpeed - f.pus) > 0.02 and h.WalkSpeed < f.pus then f.pus = nil return end      -- outro efeito mais forte (gelo, correntes) esta mandando
	local v = 16 * k; if h.WalkSpeed ~= v then h.WalkSpeed = v end; f.pus = v
end
local function solta(f) for _, a in ipairs({ "PedraDesde", "Petrificado", "PedraQuebrou" }) do f.ch:SetAttribute(a, nil) end; f.lento.olhar = nil; f.olhar = nil end
local function acabou(ch, f) F[ch] = nil; if ch.Parent then ch:SetAttribute("Toxina", nil); solta(f); CS:RemoveTag(ch, "EfeitoBasilisco"); if f.h.Health > 0 then passo(f) end end end

-- ------------------------------------------------------------------ toxina
function M.toxina(a, m, quantas)
	local T = C.toxina; local h = a:FindFirstChildOfClass("Humanoid"); if not h then return M.toxinaAnimal(a, m, quantas) end
	local f = ficha(a); if not f or a:GetAttribute("Petrificado") then return end; f.tox = math.min(T.max, f.tox + (quantas or 1)); f.toxAte = os.clock() + T.dur; f.toxT = f.toxT or os.clock() + 1; a:SetAttribute("Toxina", f.tox); passo(f)
end
local bichos = {}                                                        -- animais envenenados: mesma conta, pelo ReceberDano deles, a cada 2 s
function M.toxinaAnimal(a, m, quantas) local b = bichos[a] or { n = 0, t = os.clock() + 2 }; b.n = math.min(C.toxina.max, b.n + (quantas or 1)); b.ate = os.clock() + C.toxina.dur; b.m = m; bichos[a] = b end

-- ------------------------------------------------------------------ olhar
function M.imune(ch) local f = F[ch]; return ch:GetAttribute("Petrificado") ~= nil or f ~= nil and (f.olhar ~= nil or os.clock() < (f.imune or 0)) end
local rChao = RaycastParams.new(); rChao.FilterType = Enum.RaycastFilterType.Exclude; rChao.RespectCanCollide = true; rChao.IgnoreWater = true
local function noChao(f) rChao.FilterDescendantsInstances = { f.ch }; return workspace:Raycast(f.r.Position, V(0, -4.4, 0), rChao) ~= nil end
function M.petrificar(f, seg, m)
	local ch, h, r = f.ch, f.h, f.r; local fim = os.clock() + seg; ch:SetAttribute("PedraQuebrou", nil); ch:SetAttribute("Petrificado", agora() + seg); f.lento.olhar = 0; passo(f); armas(ch, "atordoa", seg + 0.15, m); h:SetStateEnabled(MORTO, false); local vida = h.Health
	local jp, jh = h.JumpPower, h.JumpHeight; h.JumpPower = 0; h.JumpHeight = 0; local preso = false
	while os.clock() < fim and ch.Parent and r.Parent and not ch:GetAttribute("PedraQuebrou") do if not preso and not r.Anchored and noChao(f) then r.Anchored = true; preso = true end; if h.Health < vida - 0.01 then h.Health = vida; ch:SetAttribute("PedraQuebrou", true) end; task.wait(0.03) end      -- no ar, so prende quando tocar o chao
	if preso and r.Parent then r.Anchored = false end; h.JumpPower = jp; h.JumpHeight = jh; if h.Health < vida then h.Health = vida end; h:SetStateEnabled(MORTO, true); local q = ch:GetAttribute("PedraQuebrou"); if q then task.wait(0.05) end; return q
end
-- vale() = ainda esta olhando e a vista esta livre
function M.olhar(ch, m, vale)
	local f = ficha(ch); if not f or M.imune(ch) or not f.r or f.h.Sit or f.r.Anchored then return false end; local O = C.olhar; f.olhar = true; ch:SetAttribute("PedraDesde", agora()); f.lento.olhar = O.lento; passo(f)
	task.spawn(function()
		local t0 = os.clock(); while os.clock() - t0 < O.sobe do task.wait(0.05); if F[ch] ~= f or f.h.Health <= 0 then return end; if f.h.Sit or not vale() then solta(f); passo(f); f.imune = os.clock() + 1.5; return end end
		M.petrificar(f, O.pedra, m); if F[ch] ~= f then return end; f.imune = os.clock() + O.imune; solta(f); passo(f)
	end); return true
end
-- animais sem Humanoid (27/12, olhar do Basilisco do jogador): a mesma conta. Quem respeita Petrificado no proprio corpo fica parado; o golpe quebra a pedra
local olhados = {}
function M.olharAnimal(a, m, vale)
	local t = os.clock(); if olhados[a] and t < olhados[a] or a:GetAttribute("Petrificado") then return false end; local O = C.olhar; olhados[a] = t + O.sobe + O.pedra + O.imune; a:SetAttribute("PedraDesde", agora()); CS:AddTag(a, "EfeitoBasiliscoAnimal")
	task.spawn(function()
		local ok = true; while ok and os.clock() - t < O.sobe do task.wait(0.05); ok = a.Parent ~= nil and vale() end; if not a.Parent then olhados[a] = nil return end
		if ok then a:SetAttribute("Petrificado", agora() + O.pedra); local f = os.clock() + O.pedra; while os.clock() < f and a.Parent and a:GetAttribute("Petrificado") do task.wait(0.05) end end
		if a.Parent then a:SetAttribute("Petrificado", nil); a:SetAttribute("PedraDesde", nil); CS:RemoveTag(a, "EfeitoBasiliscoAnimal") end; task.delay(O.imune, function() olhados[a] = nil end)
	end); return true
end
-- ------------------------------------------------------------------ atordoado (primeiro golpe da emboscada)
function M.atordoar(ch, seg, m) local f = ficha(ch); if not f or ch:GetAttribute("Petrificado") then return end; f.lento.tonto = 0.12; f.tontoAte = os.clock() + seg; passo(f); armas(ch, "atordoa", seg, m) end

task.spawn(function()
	while true do
		task.wait(0.1); local t = os.clock()
		for ch, f in pairs(F) do
			if not ch.Parent or f.h.Health <= 0 then acabou(ch, f) continue end
			if f.tontoAte and t > f.tontoAte then f.tontoAte = nil; f.lento.tonto = nil; passo(f) end
			if f.tox > 0 then
				if t > f.toxAte then f.tox = 0; f.toxT = nil; ch:SetAttribute("Toxina", nil); passo(f)
				elseif t >= f.toxT then f.toxT += 1; local d = math.min(f.tox * C.toxina.dano, f.h.Health - 1); if d > 0 and not ch:GetAttribute("Petrificado") then armas(ch, "veneno", d); f.h:TakeDamage(d) end end
			end
			if f.pus then passo(f) end; if f.tox == 0 and not f.olhar and not f.tontoAte and t > (f.imune or 0) then acabou(ch, f) end
		end
		for a, b in pairs(bichos) do
			if not a.Parent or t > b.ate or a:GetAttribute("Estado") == "Morto" or a:GetAttribute("Incapacitado") then bichos[a] = nil
			elseif t >= b.t then b.t = t + 2; local v = a:GetAttribute("Vida") or 0; local d = math.min(b.n * C.toxina.dano * 2, v - 1); local fn = a:FindFirstChild("ReceberDano"); if d > 0.5 and fn then task.spawn(pcall, fn.Invoke, fn, d, "veneno", b.m) end end
		end
	end
end)
return M
