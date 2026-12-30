-- MiraAnimais (29/12, regra do usuario): "Quando atacar, se o usuario nao usou a mira, o animal ataca a frente; com a mira, os poderes e a mordida seguem a mira."
-- Servidor. O jogador so ESCOLHE o alvo (Mira_Alvo); aqui se confere se ele vale, e cada animal ainda confere com o seu 'pode' (dono, PvP, zona segura, morto).
-- Nao muda alcance, dano, energia nem recarga: so para onde o animal vira e quem o golpe procura. O Lobo Ancestral e os dragoes ja tinham mira propria e nao usam este modulo.
local RS = game:GetService("ReplicatedStorage"); local Players = game:GetService("Players"); local CS = game:GetService("CollectionService"); local XZ = Vector3.new(1, 0, 1)
local ALCANCE = 140                                                          -- [PROVISORIO] acima disso a mira solta sozinha (a tela solta em 130)
local PERTO = 30                                                             -- [PROVISORIO] golpe basico so vira para o alvo da mira ate esta distancia (do adulto)
local RE = RS:FindFirstChild("Mira_Alvo") or Instance.new("RemoteEvent"); RE.Name = "Mira_Alvo"; RE.Parent = RS
local M = {}; local reg, ult = {}, {}
local function raiz(a) return a:FindFirstChild("HumanoidRootPart") or a.PrimaryPart end
local function sumido(a) local ate = a:GetAttribute("PassoInvisivel"); return a:GetAttribute("Invisivel") ~= nil and a:GetAttribute("Invisivel") ~= false or a:GetAttribute("Enterrado") == true or type(ate) == "number" and ate > workspace:GetServerTimeNow() end
local function vale(plr, a)
	if typeof(a) ~= "Instance" or not a:IsA("Model") or not a:IsDescendantOf(workspace) or a == plr.Character or a:GetAttribute("DonoUserId") == plr.UserId then return false end
	local h = a:FindFirstChildOfClass("Humanoid"); if h then if h.Health <= 0 then return false end elseif not CS:HasTag(a, "ArmasCriatura") or a:GetAttribute("Incapacitado") or (a:GetAttribute("Vida") or 1) <= 0 then return false end
	local r, c = raiz(a), plr.Character and plr.Character:FindFirstChild("HumanoidRootPart"); return r ~= nil and c ~= nil and not sumido(a) and (r.Position - c.Position).Magnitude < ALCANCE + 30
end
RE.OnServerEvent:Connect(function(plr, a) if os.clock() - (ult[plr] or 0) < 0.05 and a ~= nil then return end; ult[plr] = os.clock(); reg[plr] = vale(plr, a) and a or nil end)
Players.PlayerRemoving:Connect(function(p) reg[p] = nil; ult[p] = nil end)
function M.de(plr) local a = plr and reg[plr]; if a and not vale(plr, a) then reg[plr] = nil; a = nil end; return a end      -- quem este jogador esta mirando (ou nil)

-- ---- para os animais com 'Companheiro' (s = o animal; s.c = o corpo)
function M.alvo(s) local a = s.montada and M.de(s.plr); return a and s:pode(a) and raiz(a) and a or nil end
local function rumo(s, a) return (raiz(a).Position - s.c.pos) * XZ end
local function angulo(s, v) if v.Magnitude < 0.5 then return 0 end; return math.deg(math.acos(math.clamp(v.Unit:Dot(s.c:frente()), -1, 1))) end
-- pedido de golpe ou poder. Devolve: alvo, espera (true = ainda esta de lado: vira primeiro e o golpe sai quando encarar)
function M.pedir(s, n, basico)
	local a = M.alvo(s); if not a then s.miraFila = nil; return nil end; local v = rumo(s, a); if basico and v.Magnitude > PERTO * s.c.k + 12 then return nil end
	local ang = angulo(s, v); local lim = basico and 38 or 55; local t = os.clock(); s.miraAte = t + 0.9
	if ang > lim and not s.c.parede then s.miraAte = t + 0.5 + math.rad(ang) / 1.2; s.miraFila = { n = n, ang = lim * 0.8, ate = s.miraAte }; return a, true end
	s.miraFila = nil; return a, false
end
-- todo passo, montado: recebe para onde o dono anda e devolve para onde o animal deve ir enquanto o golpe da mira acontece
function M.guiar(s, d)
	local t = os.clock(); if t > (s.miraAte or 0) then s.miraFila = nil; return d end; local a = M.alvo(s); if not a then s.miraAte = nil; s.miraFila = nil; return d end
	local v = rumo(s, a); if v.Magnitude < 1 then return d end; local f = s.miraFila; if f and angulo(s, v) <= f.ang then s.miraFila = nil; s:poder(f.n) end
	if s.abis then return v.Magnitude > 12 * s.c.k and v.Unit or Vector3.zero end                       -- Leviata no fundo (Mergulho Abissal): nada ate embaixo de quem esta na mira
	if d.Magnitude > 0.1 and v.Magnitude > 9 * s.c.k + 3 then return v.Unit * d.Magnitude end; s.viraPara = raiz(a).Position; s.viraAte = t + 0.15; return Vector3.zero
end
return M
