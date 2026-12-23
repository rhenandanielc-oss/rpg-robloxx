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

## Lote "Árvores leves" (lista e resultado aprovados pelo usuário)
Freixos e carvalhos da Floresta além de 600 studs (PC) ou 400 (celular) usam a versão simples L2 que já estava no jogo (102–136 triângulos por peça; as atuais têm 460–4.200 por árvore). Só no cliente. Nada foi enviado à conta.
- Código: bloco no fim de `StarterPlayerScripts.LOD_Distancia` (fonte `LOD_Distancia_arvores_longe.luau`); moldes em `ReplicatedStorage.ArvoresLonge` (12 peças, cor da copa a 70% para igualar o tom ao longe).
- Desligar: atributo `LOD_ArvoreLonge=0` no Workspace. Mudar a distância: o mesmo atributo. Cópia antiga: `ServerStorage.Backup_LOD_Distancia_2212`.

| Voo de câmera de 12 s | Triângulos | Placa de vídeo |
|---|---|---|
| PC, no chão | 1,83 → 1,34 M (−27%) | 2,98 → 2,42 ms |
| PC, do alto | 2,77 → 1,52 M (−45%) | 3,67 → 2,25 ms |
| Perfil celular, no chão (400) | 1,82 → 1,14 M (−37%) | 3,00 → 2,21 ms |
| Perfil celular, do alto (400) | 2,55 → 1,23 M (−52%) | 3,17 → 1,97 ms |
| Clareira parada (600) | 2,57 → 2,20 M (−14%) | 2,47 → 2,07 ms |
| Mata densa parada (600) | 2,16 → 1,46 M (−32%) | 3,25 → 2,48 ms |

- Quadros acima de 40 ms no voo do PC: 8 → 0 no chão, 0 → 0 do alto (a troca não trava: 12 árvores por quadro, 0,07–0,2 ms cada).
- Integridade no perfil final: 444 normais, 3.580 simples, nenhuma simples a menos de 500 studs, nenhuma duplicada; ao desligar, todas voltam.
- Cor do verde ao longe: diferença média de 3,9 → 0,2 (escala 0–255).
- "Troncos somem ao longe" não foi preciso: o tronco simples entra junto com a copa.
- Medido no Studio com placa de vídeo de PC; celular real não medido.
- Troca filmada na mesma árvore (560 studs): na visão normal não se nota; com zoom de 5x as folhas mudam de forma.
- Versão do mapa antes do lote: v990 (o Team Create salvou sozinho até pelo menos a v993).
- **22/12 — APROVADO PELO USUÁRIO** ("aprovo"): lote "Árvores leves" (commit 9da0136).
