-- junta os movimentos num pacote so (.rbxm). lune run build/k5_juntar.luau (na pasta Leao_Solar_Ref)
local fs, roblox, serde = require("@lune/fs"), require("@lune/roblox"), require("@lune/serde")
local C = serde.decode("json", fs.readFile("export/clipes/duracoes.json"))
local P = roblox.Instance.new("Folder"); P.Name = "Leao_Movimentos"; local n = 0; local nomes = {}
for k in C do table.insert(nomes, k) end; table.sort(nomes)
for _, k in nomes do local x = roblox.deserializeModel(fs.readFile("export/clipes/rbxmx/Leao_" .. k .. ".rbxmx"))[1]; x.Name = k; x.Parent = P; n += 1 end
local b = roblox.serializeModel({ P }); fs.writeFile("export/envio/Leao_Movimentos.rbxm", b); print(n, "movimentos", math.floor(#b / 1e4) / 100, "MB")
