-- so os movimentos refeitos em 27/12 (velocidades reais, lebre sentada). lune run build/juntar_realidade.luau
local fs, roblox = require("@lune/fs"), require("@lune/roblox"); local P = roblox.Instance.new("Folder"); P.Name = "clipes_realidade"; local n = 0
for _, k in { "lebre_Parado", "lebre_Alerta", "lebre_Comer", "lebre_Andar", "lebre_Correr", "antilope_Correr", "raposa_Correr", "tatu_Correr" } do local x = roblox.deserializeModel(fs.readFile("export/clipes/" .. k .. ".rbxmx"))[1]; x.Name = k; x.Parent = P; n += 1 end
local b = roblox.serializeModel({ P }); fs.writeFile("export/envio/clipes_realidade.rbxm", b); print(n, #b)
