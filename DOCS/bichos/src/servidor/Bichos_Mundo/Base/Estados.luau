-- Bichos_Mundo/Base/Estados (28/12): tudo que os poderes dos animais desta base deixam em quem e atingido ou ajudado. So servidor; a tela desenha pelos atributos daqui.
-- Um so controle da velocidade da pessoa: vale a lentidao mais forte vezes o maior impulso; se outro sistema (gelo, corrente, guarda) puser uma velocidade menor, ele manda.
-- Atributos (hora em que acaba): Lento_<chave>, Impulso_<chave>, Mal_<tipo> (queima, sangra, choque...) e Pilha_<tipo>, OfuscadoAte, FracoAte/FracoParte, ErraAte/ErraChance, GuardaAte/GuardaParte, EscudoVivo.
local Players = game:GetService("Players"); local SS = game:GetService("ServerStorage"); local RS = game:GetService("ReplicatedStorage"); local CS = game:GetService("CollectionService"); local V = Vector3.new
local Com = require(script.Parent.Comum); local M = {}; local F, Q, G = {}, {}, {}      -- fichas de velocidade, males, protegidos
local agora, vivo = Com.agora, Com.vivo
local RE = RS:FindFirstChild("BichosEfeito") or Instance.new("RemoteEvent"); RE.Name = "BichosEfeito"; RE.Parent = RS
local function humano(a) return a:FindFirstChildOfClass("Humanoid") end
local function armas(ch, tipo, valor, m) local p = Players:GetPlayerFromCharacter(ch); local g = p and SS:FindFirstChild("Golpe_Especial"); if g then pcall(g.Invoke, g, p, tipo, m or ch, valor) end end      -- "atordoa" (s), "veneno" (dano que nao e golpe)

-- ------------------------------------------------------------------ velocidade da pessoa
local function ficha(ch) local h = humano(ch); if not h or h.Health <= 0 then return nil end; local f = F[ch]; if not f then f = { ch = ch, h = h, lento = {}, rapido = {} }; F[ch] = f end; return f end
local function passo(f)
	local lento, rapido = 1, 1; for _, x in pairs(f.lento) do lento = math.min(lento, x[1]) end; for _, x in pairs(f.rapido) do rapido = math.max(rapido, x[1]) end; local k = lento * rapido; local h = f.h; if h.Sit then k = 1 end
	if math.abs(k - 1) < 0.001 then if f.pus and math.abs(h.WalkSpeed - f.pus) < 0.02 then h.WalkSpeed = f.era or 16 end; f.pus = nil return end
	if f.pus and math.abs(h.WalkSpeed - f.pus) > 0.02 then if h.WalkSpeed < f.pus then f.pus = nil return end; f.era = nil end; if h.WalkSpeed < 5 then return end      -- preso ou congelado por outro poder
	f.era = f.era or h.WalkSpeed; local v = f.era * k; if h.WalkSpeed ~= v then h.WalkSpeed = v end; f.pus = v
end
function M.devagar(a, chave, parte, seg)                                     -- parte = quanto perde (0,3 = 30% mais devagar)
	if a:GetAttribute("Imune_" .. chave) then return end; a:SetAttribute("Lento_" .. chave, agora() + seg); if humano(a) then local f = ficha(a); if f then f.lento[chave] = { 1 - parte, os.clock() + seg }; passo(f) end return end
	local ate = a:GetAttribute("LentidaoAte"); local tem = ate and ate > agora() and a:GetAttribute("LentidaoControle") or 0; if parte >= tem then a:SetAttribute("LentidaoControle", parte); a:SetAttribute("LentidaoAte", agora() + seg) end
end
function M.animar(a, chave, parte, seg)                                     -- mais rapido: pessoa pela velocidade dela; animal desta base pelo animo do corpo
	a:SetAttribute("Impulso_" .. chave, agora() + seg); if humano(a) then local f = ficha(a); if f then f.rapido[chave] = { 1 + parte, os.clock() + seg }; passo(f) end return end
	local s = Com.fichas[a]; if s then s:impulsionar(chave, 1 + parte, seg) end
end
function M.tonto(a, seg, m)
	seg *= 1 - (a:GetAttribute("ResisteTonto") or 0); if humano(a) then M.devagar(a, "tonto", 0.88, seg); armas(a, "atordoa", seg, m) return end; M.devagar(a, "tonto", 0.88, seg); local s = Com.fichas[a]; if s and s.est ~= "morto" then s.tonto = os.clock() + seg; a:SetAttribute("Tonto", agora() + seg) end
end
function M.empurra(a, v)                                                      -- a tela da pessoa move o proprio corpo; animal desta base escorrega
	local p = Players:GetPlayerFromCharacter(a); if p then if not humano(a).Sit then RE:FireClient(p, "empurra", v) end return end; local c = Com.corpos[a]; if c and not c.salto and not a:GetAttribute("ImuneEmpurrao") then c.leva = { v = v * V(1, 0, 1), t = 0.28 } end
end
function M.tela(a, tipo, x) local p = Players:GetPlayerFromCharacter(a); if p then RE:FireClient(p, tipo, x) end end

-- ------------------------------------------------------------------ males que tiram vida aos poucos: nao gastam a guarda, nao somam com outro igual (so as pilhas) e nunca matam sozinhos quando 'leve'
-- op: tipo, dano (por s, por pilha), seg, pilhas, max, de, el (elemento), contra, leve, junto (outro atributo a acender)
function M.mal(a, op)
	if not vivo(a) or a:GetAttribute("Imune_" .. op.tipo) then return end; local L = Q[a]; if not L then L = {}; Q[a] = L end; local x = L[op.tipo]; local max = op.max or 1
	if x then x.n = math.min(max, x.n + (op.pilhas or 1)); x.ate = os.clock() + op.seg; x.dano = math.max(x.dano, op.dano); x.de = op.de else x = { n = math.min(max, op.pilhas or 1), ate = os.clock() + op.seg, dano = op.dano, de = op.de, el = op.el or "fisico", contra = op.contra or 1, leve = op.leve, prox = os.clock() + 1 }; L[op.tipo] = x end
	a:SetAttribute("Mal_" .. op.tipo, agora() + op.seg); a:SetAttribute("Pilha_" .. op.tipo, x.n); CS:AddTag(a, "MalDeBicho")
end
function M.pilhas(a, tipo) local x = Q[a] and Q[a][tipo]; return x and x.n or 0 end
function M.ofuscar(a, seg, erra) a:SetAttribute("OfuscadoAte", agora() + seg); if erra then a:SetAttribute("ErraAte", agora() + seg); a:SetAttribute("ErraChance", erra) end; if not humano(a) then M.devagar(a, "luz", 0.25, seg) end end
function M.fraco(a, seg, parte) a:SetAttribute("FracoAte", agora() + seg); a:SetAttribute("FracoParte", parte) end      -- bate mais fraco contra os animais desta base
-- quem bate esta fraco ou ofuscado? devolve quanto do golpe vale (0 = errou)
function M.valeGolpe(fonte)
	local t = agora(); if (fonte:GetAttribute("ErraAte") or 0) > t and math.random() < (fonte:GetAttribute("ErraChance") or 0) then return 0 end; return (fonte:GetAttribute("FracoAte") or 0) > t and 1 - (fonte:GetAttribute("FracoParte") or 0) or 1
end

-- ------------------------------------------------------------------ protecao da pessoa: devolve parte do que a vida perdeu (nunca salva de um golpe que mataria). E = escudo com reserva dividida
function M.proteger(ch, chave, seg, parte, escudo)
	local h = ch and humano(ch); if not h or h.Health <= 0 then return end; ch:SetAttribute("Guarda_" .. chave, agora() + seg); local g = G[ch]
	if not g then
		g = { L = {}, vida = h.Health, h = h }; G[ch] = g
		g.c = h.HealthChanged:Connect(function(v)
			local q = g.vida - v; if q <= 0.05 or v <= 0 or g.meu then g.vida = v return end; local t, volta = os.clock(), 0
			for _, x in pairs(g.L) do if t < x.ate then if x.e then local d = math.min(q - volta, x.e.v); if d > 0 and t < x.e.ate then x.e.v -= d; volta += d; if x.e.mudou then x.e.mudou(d) end end else volta += (q - volta) * x.parte end end end
			if volta > 0.02 then g.meu = true; h.Health = math.min(g.vida, v + volta); g.meu = nil end; g.vida = h.Health
		end)
	end; g.L[chave] = { ate = os.clock() + seg, parte = parte or 0, e = escudo }
end
function M.desproteger(ch, chave) local g = G[ch]; if g then g.L[chave] = nil end; if ch.Parent then ch:SetAttribute("Guarda_" .. chave, nil) end end

task.spawn(function()
	while true do
		task.wait(0.1); local t = os.clock()
		for ch, f in pairs(F) do
			if not ch.Parent or f.h.Health <= 0 then F[ch] = nil continue end; local tem = false; for _, L in ipairs({ f.lento, f.rapido }) do for n, x in pairs(L) do if t > x[2] then L[n] = nil else tem = true end end end; passo(f); if not tem then F[ch] = nil end
		end
		for a, L in pairs(Q) do
			local tem = false; local ok = a.Parent and vivo(a)
			for tipo, x in pairs(L) do
				if not ok or t > x.ate + 0.05 then L[tipo] = nil; if a.Parent then a:SetAttribute("Mal_" .. tipo, nil); a:SetAttribute("Pilha_" .. tipo, nil) end
				else tem = true; if t >= x.prox then x.prox += 1; local d = x.dano * x.n; local h = humano(a)
					if h then if x.leve then d = math.min(d, h.Health - 1) end; if d > 0 and not a:GetAttribute("Petrificado") then armas(a, "veneno", d, x.de); h:TakeDamage(d) end
					else local fn = a:FindFirstChild("ReceberDano"); d *= x.contra; if x.leve then d = math.min(d, (a:GetAttribute("Vida") or 0) - 1) end; if fn and d > 0 then task.spawn(pcall, fn.Invoke, fn, d, x.el, x.de) end end end end
			end; if not tem then Q[a] = nil; if a.Parent then CS:RemoveTag(a, "MalDeBicho") end end
		end
		for ch, g in pairs(G) do local tem = false; for n, x in pairs(g.L) do if t > x.ate then g.L[n] = nil; if ch.Parent then ch:SetAttribute("Guarda_" .. n, nil) end else tem = true end end; if not ch.Parent or not tem or g.h.Health <= 0 then g.c:Disconnect(); G[ch] = nil end end
	end
end)
return M
