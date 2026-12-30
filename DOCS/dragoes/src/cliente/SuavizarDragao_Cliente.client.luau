-- SuavizarDragao_Cliente (26/12): o servidor move os dragoes em ~25-30 passos por segundo; na tela a 60 quadros isso aparece "picado".
-- Aqui o dragao que acompanha o jogador e desenhado entre os dois ultimos passos recebidos (atraso curto). So a imagem: acerto, distancia e
-- colisao continuam do servidor. Ficam de fora o dragao montado (o comando nao pode atrasar) e quem esta lutando (os efeitos saem do corpo).
local Run = game:GetService("RunService")
local vivos = {}; local DIST = 320; local suave = {}; _G.DragaoSuave = suave      -- [modelo] = pivo desenhado (o MovimentoVivo mede a velocidade por ele)
local function passos(S, agora, novo)                                     -- guarda o passo recebido e mede o intervalo entre eles
	local L = S.L; local u = L[#L]; if u then S.meio += (math.clamp(agora - u.t, 0.012, 0.12) - S.meio) * 0.12 end
	if u and (u.cf.Position - novo.Position).Magnitude > 28 then table.clear(L) end; table.insert(L, { t = agora, cf = novo }); if #L > 8 then table.remove(L, 1) end
end
local function medir(S)
	table.clear(S.of); S.lista = {}; for _, p in ipairs(S.m:GetChildren()) do if p:IsA("BasePart") and p ~= S.raiz and p.Anchored then table.insert(S.lista, p); S.of[#S.lista] = S.raiz.CFrame:ToObjectSpace(p.CFrame) end end; S.tam = S.raiz.Size
end
local function registrar(m)
	if vivos[m] or not m:IsA("Model") or not m.Name:find("^Dragao_J") then return end
	local r = m.PrimaryPart or m:WaitForChild("RootPart", 10); if not (r and m.Parent) or vivos[m] then return end
	vivos[m] = { m = m, raiz = r, L = {}, of = {}, lista = {}, meio = 0.035 }
end
for _, m in ipairs(workspace:GetChildren()) do task.spawn(registrar, m) end
workspace.ChildAdded:Connect(function(m) task.defer(registrar, m) end)
local partes, cfs = {}, {}
Run.PreRender:Connect(function()
	local agora = os.clock(); local cp = workspace.CurrentCamera.CFrame.Position; table.clear(partes); table.clear(cfs)
	for m, S in pairs(vivos) do
		local r = S.raiz; if not (m.Parent and r.Parent) then vivos[m] = nil; suave[m] = nil; continue end
		if not r.Anchored or (r.Position - cp).Magnitude > DIST or m:GetAttribute("Cavaleiro") or m:GetAttribute("Controlador") or m:GetAttribute("EmAtaque") or m:GetAttribute("Defendendo") then if S.posto then S.posto = nil; suave[m] = nil; table.clear(S.L) end; continue end
		local cf = r.CFrame; if cf ~= S.posto then
			if #S.lista == 0 or S.tam ~= r.Size or S.n ~= #m:GetChildren() or S.escala ~= m:GetScale() then S.n = #m:GetChildren(); S.escala = m:GetScale(); medir(S) end      -- mudou de tamanho: mede de novo com o que veio do servidor
			passos(S, agora, cf)
		end
		local L = S.L; local n = #L; if n < 2 then S.posto = cf; continue end
		local t = agora - math.clamp(S.meio * 1.7, 0.03, 0.13); local alvo = L[n].cf
		if t <= L[1].t then alvo = L[1].cf else for i = 1, n - 1 do local a, b = L[i], L[i + 1]; if t >= a.t and t < b.t then alvo = a.cf:Lerp(b.cf, (t - a.t) / math.max(1e-3, b.t - a.t)); break end end end
		if alvo ~= r.CFrame then
			table.insert(partes, r); table.insert(cfs, alvo); for i, p in ipairs(S.lista) do if p.Parent then table.insert(partes, p); table.insert(cfs, alvo * S.of[i]) end end
		end
		S.alvo = alvo
	end
	if #partes > 0 then workspace:BulkMoveTo(partes, cfs, Enum.BulkMoveMode.FireCFrameChanged) end
	for _, S in pairs(vivos) do if S.alvo then S.posto = S.raiz.CFrame; S.alvo = nil; suave[S.m] = S.m:GetPivot() end end      -- o que esta na tela agora: so um passo novo do servidor muda isto
end)
