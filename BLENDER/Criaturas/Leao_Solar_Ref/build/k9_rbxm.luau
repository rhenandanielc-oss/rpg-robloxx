-- reabre o pacote e confere: nomes, raiz RootPart, 63 ossos, tempos. lune run build/k9_rbxm.luau
local fs, roblox = require("@lune/fs"), require("@lune/roblox")
local P = roblox.deserializeModel(fs.readFile("export/envio/Leao_Movimentos.rbxm"))[1]; local n, ruim = 0, 0
for _, s in P:GetChildren() do
	n += 1; local ult, ossos = 0, {}
	for _, k in s:GetChildren() do ult = math.max(ult, k.Time); local r = k:GetChildren()[1]; if r.Name ~= "RootPart" then ruim += 1 end; if k.Time == 0 then for _, d in r:GetDescendants() do if d.Weight > 0 then table.insert(ossos, d.Name) end end end end
	print(string.format("%-26s %5.2fs laco=%s prioridade=%s quadros=%d ossos=%d", s.Name, ult, tostring(s.Loop), tostring(s.Priority.Name or s.Priority), #s:GetChildren(), #ossos))
end
print(P.Name, n, "movimentos; raiz errada:", ruim)
