# Desempenho do rpg_roblox — 22/12/2026 (chat Lobo Ancestral, autorizado pelo usuário)

Medido no Studio (Play de 1 jogador, tela imitando iPhone 16). Celular real não medido.

| Item | Antes | Depois | Decisão |
|---|---|---|---|
| `Floresta_Vento` (varria ~66 mil plantas a cada 0,6 s) | 214 ms/s; 16 quadros acima de 40 ms em 10 s | 16 ms/s; 0 em 10 s | APLICADO (V4, `Floresta_Vento_V4.luau`) |
| `Proto_VentoCliente`, longe da árvore protótipo | 19,5 ms/s | 7,6 ms/s | APLICADO |
| Sombra de 9.823 capins e cogumelos pequenos | GPU 2,13–2,15 ms; sombra 92 mil tri | GPU 2,13 ms; 89 mil tri | DESCARTADO (sem ganho) |
| `CanTouch` de 13.829 peças ancoradas do cenário | física 0,99 ms | 0,99 ms | DESCARTADO (sem ganho) |

## Proto_VentoCliente (Workspace.Proto_FlorestaAncestral)
Longe e parado, sai antes de checar as peças: antes remontava 20 vezes por segundo as 426 copas ainda não carregadas pelo streaming.
Cópias antigas (desligadas) no ServerStorage: `Backup_Proto_VentoCliente_2212` e `Backup_Floresta_Vento_V3_2212`.
```lua
local first = d.parts[1]
local dist = (d.pos - camPos).Magnitude
if dist >= RANGE_SWAY and not d.moved then
	-- longe e parado = nada a fazer
elseif not first or not first.Parent then
	cache[model] = nil; track(model, d.kind)
else -- (igual ao anterior)
```

## De onde vem o peso da imagem (mata densa 880, 46, -430: 2,27 milhões de triângulos, 737 draw calls)
Medido escondendo cada grupo no cliente:
- copas de freixos e carvalhos: ~842 mil; troncos: ~366 mil (sem o Carvalho_A);
- grama do terreno: ~194 mil; samambaias (3 tipos): ~132 mil;
- lobos selvagens à vista: ~79 mil; fauna da floresta: ~43 mil.
Próximo ganho possível (não aprovado): versão mais simples das árvores ao longe.

**22/12 — APROVADO PELO USUÁRIO** ("Aprovo"): vento da árvore protótipo (`Proto_VentoCliente`), lote "Desempenho 2".
