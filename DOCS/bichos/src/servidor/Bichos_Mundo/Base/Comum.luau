-- Bichos_Mundo/Base/Comum (28/12): o que as especies desta base dividem: quem e corpo de quem, os avisos de "atacaram o dono" e as contas pequenas de alvo.
local Players = game:GetService("Players"); local CS = game:GetService("CollectionService"); local SS = game:GetService("ServerStorage"); local V = Vector3.new; local XZ = V(1, 0, 1)
local M = { corpos = setmetatable({}, { __mode = "k" }), fichas = setmetatable({}, { __mode = "k" }) }      -- [modelo] = Corpo; [modelo] = IA
-- quem avisa "atacaram o seu dono" (um evento por especie do jogo). Cada especie nova entra aqui
M.AVISOS = { "Lobo_DonoAtacado", "Dragao_DonoAtacado", "Crocodilo_DonoAtacado", "Basilisco_DonoAtacado", "Bufalo_DonoAtacado", "Leao_DonoAtacado", "Escorpiao_DonoAtacado" }
function M.avisarDono(plr, m) for _, n in ipairs(M.AVISOS) do local ev = SS:FindFirstChild(n); if ev and ev:IsA("BindableEvent") then ev:Fire(plr, m) end end end
function M.agora() return workspace:GetServerTimeNow() end
function M.dono(m) local d = m:GetAttribute("DonoUserId"); return type(d) == "number" and d ~= 0 and d or nil end
function M.raizDe(a) return a and (a:FindFirstChild("HumanoidRootPart") or a.PrimaryPart) end
function M.vivo(a)
	if not (a and a.Parent) then return false end; local h = a:FindFirstChildOfClass("Humanoid"); if h then return h.Health > 0 end
	return not a:GetAttribute("Incapacitado") and a:GetAttribute("Estado") ~= "Morto" and not a:GetAttribute("Abatida") and (a:GetAttribute("Vida") or 1) > 0
end
function M.segura(p) for _, z in ipairs(CS:GetTagged("ZonaSegura")) do if z:IsA("BasePart") then local q, s = z.CFrame:PointToObjectSpace(p), z.Size / 2; if math.abs(q.X) <= s.X and math.abs(q.Y) <= s.Y and math.abs(q.Z) <= s.Z then return true end end end return false end
function M.raioDe(a) if a:FindFirstChildOfClass("Humanoid") then return 1.2 end; local e = a:GetExtentsSize(); return math.clamp(math.min(e.X, e.Z) / 2, 1, 6) end
-- parte do corpo do bicho mais perto de p (animal comprido: focinho e quadril contam, nao so o meio)
function M.ponto(a, p) local r = M.raizDe(a); if a:FindFirstChildOfClass("Humanoid") then return r.Position end; local e = a:GetExtentsSize(); local L = math.max(0, e.Z / 2 - math.clamp(math.min(e.X, e.Z) / 2, 1, 6)) * 0.85; local f = r.CFrame.LookVector * XZ; if f.Magnitude < 0.1 then return r.Position end; f = f.Unit; return r.Position + f * math.clamp((p - r.Position):Dot(f), -L, L) end
function M.desviou(a) local e = a:GetAttribute("EsquivaAte"); return e ~= nil and e > M.agora() end
function M.velDe(a) local r = M.raizDe(a); return r and r.AssemblyLinearVelocity * XZ or V() end
function M.alguem(p, d) for _, q in ipairs(Players:GetPlayers()) do local r = q.Character and q.Character:FindFirstChild("HumanoidRootPart"); if r and (r.Position - p).Magnitude < d then return true end end return false end
-- porte do alvo em relacao a quem bate: pessoa, pequeno, medio (ate 1x), grande (ate 2,5x), colossal
function M.porte(a, comprimento) if a:FindFirstChildOfClass("Humanoid") then return "pessoa" end; local e = a:GetExtentsSize(); local r = math.max(e.X, e.Z) / comprimento; return r <= 0.45 and "pequeno" or r <= 1 and "medio" or r <= 2.5 and "grande" or "colossal" end
local rVe = RaycastParams.new(); rVe.FilterType = Enum.RaycastFilterType.Exclude; rVe.IgnoreWater = true; rVe.RespectCanCollide = true
function M.enxerga(m, de, a) local r = M.raizDe(a); local f = { m, a }; for _, x in ipairs(workspace:GetChildren()) do if x:IsA("Folder") and x.Name:sub(1, 6) == "Fauna_" then table.insert(f, x) end end; rVe.FilterDescendantsInstances = f; local h = workspace:Raycast(de, r.Position + V(0, 0.6, 0) - de, rVe); return h == nil or h.Instance.Transparency > 0.6 end
return M
