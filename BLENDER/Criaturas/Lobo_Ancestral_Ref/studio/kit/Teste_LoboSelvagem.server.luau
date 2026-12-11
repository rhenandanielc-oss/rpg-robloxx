-- Teste do usuario (20/11/2026, place isolado): alcateia de 3 Lobos Ancestrais SELVAGENS (sem dono, IA LoboIA; 11/12: antes era 1).
-- O morto some 15 s depois; quando nao sobra nenhum, nasce outra alcateia. Apagar este Script remove o teste.
local POSTO = CFrame.lookAt(Vector3.new(650, 0, 430), Vector3.new(608, 0, 476))
local NOME = "Lobo_Selvagem"
local bf = game:GetService("ServerStorage"):WaitForChild("LoboKitTeste", 30)
if not bf then warn("[Teste_LoboSelvagem] LoboKitTeste nao apareceu") return end
local AREA = script.Parent
task.wait(3)
while true do
	local n = 0
	for k = 1, 3 do
		local m = AREA:FindFirstChild(NOME .. k)
		if m then
			n += 1
			if (m:GetAttribute("Vida") or 1) <= 0 then
				local t = m:GetAttribute("MortoEm")
				if not t then m:SetAttribute("MortoEm", os.clock()) elseif os.clock() - t > 15 then m:Destroy() end
			end
		end
	end
	if n == 0 then
		local ok, r = pcall(function() return bf:Invoke("alcateia", POSTO, NOME) end)
		if ok and r then for _, m in ipairs(r) do m:SetAttribute("Criatura", true) end; print("[Teste_LoboSelvagem] alcateia criada em", POSTO.Position)
		elseif not ok then warn("[Teste_LoboSelvagem] falhou:", r) end
	end
	task.wait(2)
end
