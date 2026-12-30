-- junta os movimentos num pacote so (.rbxm). lune run build/m9_juntar.luau (na pasta Serpente_Marinha_Ref)
local fs, roblox, serde = require("@lune/fs"), require("@lune/roblox"), require("@lune/serde")
local C = serde.decode("json", fs.readFile("export/clipes/duracoes.json"))
local P = roblox.Instance.new("Folder"); P.Name = "Serpente_Movimentos"; local n = 0; local nomes = {}
for k in C do table.insert(nomes, k) end; table.sort(nomes)
for _, k in nomes do local x = roblox.deserializeModel(fs.readFile("export/clipes/Serpente_" .. k .. ".rbxmx"))[1]; x.Name = k; x.Parent = P; n += 1 end
local b = roblox.serializeModel({ P }); fs.writeFile("export/envio/Serpente_Movimentos.rbxm", b); print(n, "movimentos", math.floor(#b / 1e4) / 100, "MB")
local V = roblox.deserializeModel(fs.readFile("export/envio/Serpente_Movimentos.rbxm"))[1]; local a = V:FindFirstChild("Deslizar"); local k = a:GetChildren(); print(V.Name, #V:GetChildren(), a.ClassName, a.Loop, #k, k[1]:GetChildren()[1].Name, k[1]:GetChildren()[1]:GetChildren()[1].Name, k[#k].Time)
