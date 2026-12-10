# Som de passo por tipo de solo (para todas as criaturas)

Pedido do usuário (10/12/2026): "passe essa função a todos os outros chats, dou permissão; deve ter som de passo a cada tipo de solo". Aprovado por ele no Lobo Ancestral. Estilo aprovado: **baixo, calmo, simples, nada escandaloso**.

## Modelo pronto
- `BLENDER/Criaturas/Lobo_Ancestral_Ref/studio/kit/SonsLobo.luau`: `S.passo`, `S.solo` (sons), `S.material` e `S.materialTerreno` (material → solo), `S.soloPadrao`.
- `BLENDER/Criaturas/Lobo_Ancestral_Ref/studio/kit/LoboSons_Cliente.luau`: `novo`, `nivel`, `soloDe`, `pisar`, `passos`.

## Como funciona
1. Só no cliente. Nada passa pelo servidor nem muda regra de jogo.
2. A pata "bate" quando desce até perto da altura de apoio depois de ter subido. Meça `pataSobe`, `pataBate` e `pataAr` na sua criatura: os números do lobo não servem para outro porte.
3. Nesse instante, um raio curto para baixo lê o material do chão, ignorando criaturas e jogadores, e contando a água.
4. Cada pata guarda um `Sound` por solo, criado no primeiro uso e destruído quando a criatura sai.

## Solos e sons (biblioteca gratuita do Roblox, Pro Sound Effects; só para uso dentro do Roblox)
| Solo | Materiais | Áudios (início–fim em s) |
|---|---|---|
| grama | Grass, LeafyGrass; terreno CrackedLava (Costas) | 9120062559 (0–0,35), 9120063194 (0–0,4), 9120062817 (0–0,4) |
| terra (padrão) | Ground | 9118616114 (0,06–0,3), 9118597103 (0–0,3), 9114109300 (0,03–0,35) |
| areia | Sand; terreno Pavement (Costas) | 9114166137 (0,22–0,5) |
| pedra | Rock, Slate, Basalt, Concrete, Metal... | 9114523345, 9114523161, 9114523629 (0–0,25) |
| madeira | Wood, WoodPlanks | 9120880575 (0–0,35), 9120880810 (0–0,4), 9120880067 (0–0,3) |
| neve | Snow, Glacier, Ice, Salt (Tundra) | 9119310905, 9119310649 (0–0,3), 9119310368 (0–0,25) |
| água / lama | Water / Mud (mais grave e abafado) | 9117943083 (0–0,4), 9117943121 (0–0,3), 9117943465 (0–0,35) |

## Cuidados
- Adapte ao porte: criatura pesada = tom mais grave e um pouco mais alto, sem exagero. Voadora: só no chão. Nadadora: só fora da água.
- `EqualizerSoundEffect` não tem `MidRange` (dá erro e derruba o script).
- A água já foi testada (10/12). Para o efeito visual da pisada, veja `S.rastro` e `rastro`.
- Dois chats abrindo teste de 2 jogadores ao mesmo tempo podem receber o mapa um do outro: confira a sua pasta no `workspace` antes de agir.
- Esta nota não libera salvar place, publicar nem mexer em arquivo compartilhado: valem as regras 16–18 do `CLAUDE.md`.
