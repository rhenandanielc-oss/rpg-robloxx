# Escorpião Colossal — modelo completo (27/12/2026)

Só Meshy + Blender + arquivos. Nada foi enviado ao Roblox por aqui.

- **Cores oficiais (ficha):** Bronze Desértico (a do desenho), Negro Obsidiana, Areia Rochosa. Lendária: obsidiana com veios de cristal/veneno.
- **Convenção:** Blender com a frente em −Y, +X = lado E, 1 unidade = 1 stud.

## Andamento
1. **Vistas (0 crédito, gerador do Codex):** `ref/` (pedidos em `ref/ped/`). Escolhidas: `alto_a` (frente alta), `lado_b`, `tras_a` — 8 pernas, 2 pinças, cauda de 5 segmentos + ferrão nas três. As outras ficaram só de estudo (cauda com 4 ou 7 segmentos, pinça em posição diferente).
2. **Meshy: 60 créditos gastos** (teto 110). Saldo 525 → 465, conferido na API em 27/12. Tarefa 1, modelo (30): `meshy/m1/`. Tarefa 2, sela (30): `sela/m/`. Uma tentativa de cada bastou.
3. **Peças rígidas:** `build/m2_partes.py` corta o modelo por placa/segmento, espelha e fecha as juntas com bolas. `Escorpiao_alta.blend`.
4. **Malha de jogo:** `m3_baixa.py`, `m3_uv.py`, `m4_*.py`. Corpo 13.785 + pinças/quelíceras 6.308 triângulos = 20.093.
5. **Cores 1024:** `t0_campos.py`, `t1_pinta.py`. Bronze (a do desenho), Obsidiana, Areia, Lendária + brilho, Filhote.
6. **Esqueleto:** `m5_monta.py`, 50 ossos, cada placa 100% em um osso.
7. **Sela + arreio:** `s1_sela.py`, 6.037 triângulos, couro e manta do deserto, presa ao osso `Corpo`.
8. **Movimentos:** `anim/motor.py` + `anim/clipes.py` → 37 clipes em `anim/json/`. Conferência: `anim/choques.py` (pinças e cauda), `anim/pernas.py` (pernas vizinhas), `anim/alcance.py` (ponto do impacto).
9. **Exportação:** `build/exporta.sh` → `m8_embutir.py` → `m9_movimentos.py` → `lune run build/m9_juntar.luau` → `anim/alcance.py`. Resultado em `export/envio/` e `export/tex/`.
10. **Conferência final:** `build/c1_confere.py` reabre os 4 GLB num Blender vazio, aplica os clipes já convertidos e mede. Fora os 3 clipes de areia, nada passa de 0,12 stud abaixo do chão nas 4 idades. Folhas em `review/`.

## Para quem for montar no jogo
- As 4 idades estão **no tamanho do adulto** (como as do Búfalo). Fator no jogo: Adulto 1,00; Pré-adulto 0,78; Jovem 0,52; Filhote 0,30 (provisórios).
- Frente +Z no GLB. Medidas, velocidades, impactos e pontos de impacto em `export/envio/clipes.json`.
- Clipes `*Mov` só têm os ossos das pinças/cauda e tocam por cima do andar.
- Brilho da lendária: máscara cinza, usar com a cor (como no Búfalo). A rugosidade dela é `T_lend_rug.png`.

## Limites conhecidos
- `FerraoMov` (sem avançar o corpo) só alcança 5,5 studs à frente e bate a 8 de altura, para a cauda não atravessar o cavaleiro. O `Ferrao` completo chega a 13,2 studs, a 4 de altura.
- No golpe do `Ferrao` a cauda passa a 0,29 stud do cavaleiro. Medido com um boneco de caixas, não com o avatar do jogo.
- Nas pinças fechadas, as pontas se cruzam 0,2 stud. Em `ReacaoGolpe` a pinça raspa 0,2 na perna 1.
- Nada foi visto no Roblox nem aprovado pelo usuário.
- **Uso de internet além do Meshy:** o gerador de imagens do Codex (mesmo método do Basilisco) fez as vistas, o desenho da sela, as 3 texturas-fonte de placa/ferrugem e os ícones dos poderes. Foram enviados só desenhos e pedidos do escorpião.
