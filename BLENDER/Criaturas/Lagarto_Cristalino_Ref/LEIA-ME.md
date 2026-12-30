# Lagarto Cristalino — modelo completo (28/12/2026)

Só Meshy + Blender + arquivos. Nada foi enviado ao Roblox por aqui.

- **Forma:** `ref/escolhida.png` (desenho 2). Cores da ficha: Quartzo Claro (a do desenho), Âmbar Dourado, Ametista Rochosa. Lendária: Luz.
- **Convenção:** Blender com a frente em −Y, +X = lado E, 1 unidade = 1 stud, 22 studs com a cauda.
- **Ideia:** o Meshy faz só o corpo SEM cristais; os cristais são prismas de 6 lados feitos no Blender, lidos do desenho de lado (`build/cristais_lista.py`). Assim cada idade tem o seu tamanho de cristal e nada sai mole.

## Andamento
1. **Vistas (0 crédito, gerador do Codex):** `ref/` (pedidos em `ref/ped/`).
2. **Meshy (60 créditos no total, teto 110):** corpo sem cristais (30, bom de primeira) e sela em `sela/m/` (30).
3. **Corpo:** forma acertada pelas vistas (`m2_*`), malha leve espelhada (`m3_low.py`), normal/AO/curvatura assados (`m4_assa.py` → `Lagarto_assado.blend`), boca aberta por dentro, língua, dentes, olhos, pálpebras e pesos (`m5_corpo.py`).
4. **Cristais:** `cristais_lista.py` + `cristais.py`; prismas de 6 lados com base enterrada, 100% em um osso só, material próprio (`M_Lagarto_Cristal_*`), mesma textura do corpo (faixa de baixo).
5. **Idades:** `m6_monta.py` (`IDADES`): mesmo esqueleto de 38 ossos; mudam cabeça, patas, cauda, barriga, dentes, placas (mais lisas no jovem e no filhote) e tamanho dos cristais. Fator no jogo: 1 / 0,78 / 0,52 / 0,30.
6. **Texturas:** `t0_campos.py` + `t1_pinta.py` → `tex/` (1024). Efeitos: `f1_estilhaco.py` e `f2_efeitos.py`.
7. **Sela:** `s1_sela.py` → `sela/Lagarto_Sela.blend` (7.757 triângulos, só no adulto). Boneco de teste em `cavaleiro.py`.
8. **Movimentos (34):** `anim/motor.py` + `anim/clipes.py` → `anim/json/`.
9. **Exportar tudo:** para cada idade, `bash b.sh --factory-startup -P build/m7_exporta.py -- <Idade>`; depois `bash build/tudo.sh` (texturas, GLB, movimentos, conferência e folhas). Conferência sozinha: `c1_confere.py` (resultado em `build/c1.log`).

## Entrega
- `../Envio_2712/Lagarto/envio/`: 4 GLB, `Lagarto_Movimentos.rbxm`, `clipes.json`.
- `../Envio_2712/Lagarto/tex/`: cores, lendária, normais, rugosidades, efeitos, folha de poderes.
- Folhas para olhar: `review/01` a `06`.

## Para lembrar ao montar no jogo
- **Material:** o corpo e os cristais usam a mesma imagem; trocar a cor = trocar `T_<cor>_cor` nas duas malhas. Cristal comum não acende.
- **Lendária:** `T_lend_cor` + `T_lend_brilho` (máscara cinza). As cores do prisma já estão na `T_lend_cor`. Serve em todas as idades (o UV é igual).
- **Escalar:** o "chão" do clipe é a parede; o jogo gira o corpo.
- **GolpeCauda:** o giro de 360° está dentro do clipe; o jogo não gira a raiz. O impacto da frente é em 0,73 s e a janela em volta vai de 0,47 a 0,97 s.
- **Cavaleiro:** joelho para a frente (ver `notas` em `clipes.json`), senão a coxa do bicho encosta na canela na corrida.

## Pontos fracos conhecidos
- No filhote, a boca entra um pouco no chão ao comer e beber (menos de 0,15 stud no tamanho do jogo).
- O corpo é espelhado: esquerda e direita têm o mesmo desenho de pedra.
- Cristais são opacos (a transparência é só pintada), para não pesar no celular.
- Movimentos conferidos em quadros parados e por medida; falta ver em vídeo dentro do jogo.
