-- Obstaculos_Mapa (servidor, 27/12): os colisores de arvore, cerca e poste que nao aparecem nas consultas do Roblox (CanQuery desligado por desempenho).
-- Sem isto um animal ancorado passa por dentro do tronco. Cada colisor tem a etiqueta "ColisorEscondido"; quem criar arvore nova com colisor assim, poe a etiqueta.
local CS = game:GetService("CollectionService"); local V = Vector3.new
local M = {}; local G = {}; local LADO = 64
local function chave(x, z) return x * 65536 + z end
local function por(p)
	if not p:IsA("BasePart") or not p:IsDescendantOf(workspace) then return end; local cf, h = p.CFrame, p.Size / 2; local cil = p:IsA("Part") and p.Shape == Enum.PartType.Cylinder; local r = h.Magnitude
	if math.abs(cf.RightVector.Y) > 0.9 and cil then r = h.Y elseif math.abs(cf.UpVector.Y) > 0.9 then r = math.sqrt(h.X * h.X + h.Z * h.Z) end
	local e = { p = p, inv = cf:Inverse(), cf = cf, h = h, cil = cil }; local c = cf.Position
	for x = math.floor((c.X - r) / LADO), math.floor((c.X + r) / LADO) do for z = math.floor((c.Z - r) / LADO), math.floor((c.Z + r) / LADO) do local k = chave(x, z); local L = G[k]; if not L then L = {}; G[k] = L end; table.insert(L, e) end end
end
for _, p in ipairs(CS:GetTagged("ColisorEscondido")) do por(p) end; CS:GetInstanceAddedSignal("ColisorEscondido"):Connect(por)
local function dist(e, q)                                                    -- distancia de q ate a casca (negativa: dentro) e a direcao de saida
	local l = e.inv * q; local h = e.h
	if e.cil then                                                              -- cilindro do Roblox: deitado no X; a raiz da arvore e mais larga que o colisor
		local R = h.Y * 1.15 + 0.4; local ex = math.abs(l.X) - h.X; local rad = math.sqrt(l.Y * l.Y + l.Z * l.Z); local dr = rad - R; if ex > 0 then return math.sqrt(ex * ex + math.max(0, dr) ^ 2), e.cf:VectorToWorldSpace(V(0, l.Y, l.Z)) end
		return dr, e.cf:VectorToWorldSpace(V(0, l.Y, l.Z))
	end
	local c = V(math.clamp(l.X, -h.X, h.X), math.clamp(l.Y, -h.Y, h.Y), math.clamp(l.Z, -h.Z, h.Z)); local d = l - c; if d.Magnitude > 1e-3 then return d.Magnitude, e.cf:VectorToWorldSpace(d) end
	local dx, dz = h.X - math.abs(l.X), h.Z - math.abs(l.Z); if dx < dz then return -dx, e.cf:VectorToWorldSpace(V(math.sign(l.X), 0, 0)) end; return -dz, e.cf:VectorToWorldSpace(V(0, 0, math.sign(l.Z)))
end
local function lista(q) return G[chave(math.floor(q.X / LADO), math.floor(q.Z / LADO))] end
local function toca(q, r) local L = lista(q); local mel, n, x; for _, e in ipairs(L or {}) do if e.p.Parent and e.p.CanCollide then local d, s = dist(e, q); d -= r; if d < 0 and (not mel or d < mel) then mel, n, x = d, s, e.p end end end; return mel, n, x end
function M.livre(q, r) return toca(q, r) == nil end
function M.varre(a, b, r)                                                    -- esfera de a ate b; quem ja esta encostado pode sair, nao entrar mais
	local v = b - a; local L = v.Magnitude; local n = math.max(1, math.ceil(L / math.max(1, r))); local d0 = toca(a, r)
	for i = 1, n do local q = a + v * (i / n); local d, s, x = toca(q, r); if d and (not d0 or d < d0 - 1e-3) then s *= V(1, 0, 1); return { Normal = s.Magnitude > 1e-3 and s.Unit or -v.Unit, Position = q, Instance = x, Distance = L * (i - 1) / n } end end; return nil
end
return M
