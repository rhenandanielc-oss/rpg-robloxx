# Leviatã Jovem — modelo completo (28/12/2026)

Só Meshy + Blender + arquivos. Nada foi enviado ao Roblox por aqui.

- **Desenho que manda:** `ref/leviata_2.png`. Cores: Azul Abissal (a do desenho), Negro Oceânico, Prateado Profundo. Lendária: Água (provisório), abismo do oceano.
- **Convenção:** Blender com a frente em −Y, +X = lado E, 1 unidade = 1 stud, barriga em z = 0, 60 studs de comprimento.
- **Cauda:** nadadeira deitada, como a de baleia, porque o pedido manda a cauda subir e descer (com a nadadeira em pé o movimento ficaria errado).

## Andamento
1. **Vistas (0 crédito, gerador do Codex):** pedidos em `ref/ped/`, imagens em `ref/`. Pose reta, simétrica, 4 nadadeiras abertas e boca entreaberta (para o modelo já sair com a boca por dentro).
2. **Corpo no Meshy (30 créditos, `meshy/m1/`):** 4 nadadeiras, boca aberta com dentes e língua separados. Ficou boa de primeira; metade E usada e espelhada.
3. **Malha alta (`Leviata_alta2.blend`, `build/m2_alta.py`, `m2b_ventre.py`):** sulcos da garganta e do ventre, dentes alongados e desiguais.
4. **Malha de jogo (`Leviata_baixa.blend`, `build/m3_baixa.py`):** 2 malhas, 24.944 triângulos no total (11.840 + 13.104), olho e pálpebras próprios. As duas metades usam a mesma textura.
5. **Texturas (`build/m4_assa.py`, `t0_base.py`, `t1_pinta.py`, `t2_lendaria.py`, `t3_efeitos.py`):** campos assados em 2048 e pintura própria em 1024 por malha.
6. **Montagem (`build/m5_monta.py`):** fecha a boca (17,5°), abaixa os cantos da boca, achata a crista na área do arreio, 32 ossos, pesos e as 4 idades.
7. **Arreio no Meshy (30 créditos, `sela/m/`) + correias, cordas e argolas (`build/s1_sela.py`):** 12.092 triângulos. As correias seguem a pele que está embaixo.
8. **Movimentos (`anim/motor.py`, `clipes.py`, `clipes_terra.py`):** 35 clipes. Além dos pedidos: MontarAreia_E/D e DesmontarAreia_E/D (os da água afundariam a nadadeira na areia).
9. **Exportação (`exporta.sh`) e conferência (`build/c1_confere.py`):** GLB reabertos em Blender vazio, clipes lidos do arquivo final.

## Refazer
`bash tudo.sh` (adulto, dados dos ossos, arreio) e depois `bash exporta.sh`. Texturas: `python build/t1_pinta.py [azul negro prata filhote normal]` e `python build/t2_lendaria.py`. Folhas de quadros: `bash anim/folha.sh saida colunas clipe:vista:tempos[:opcoes]`.

## Créditos do Meshy
60 de 110 (30 corpo + 30 arreio).

## Conferência final (28/12/2026)
- Lendária: as escamas do dorso estavam quase pretas; `t2_lendaria.py` ganhou `azula()` no fim. Vista no Adulto, Jovem e Filhote (mesma UV, serve em todas as idades).
- Emendas da textura: pixels sem dado assado são completados com os vizinhos (`enche` em `t0_base.py`).
- Areia: no Adulto o tronco encosta (cerca de 11 studs apoiados) parado; no arrasto o peito sobe até 0,6 na puxada, de propósito.
- `mov_1.jpg` saiu uma vez com um granulado colorido na malha da frente. O mesmo quadro refeito, sem mudar nada, saiu limpo, e as texturas dos GLB não têm o defeito: foi falha daquele render. A causa exata não foi encontrada.
- Folhas em `review/`: `1_` a `6_` e `mov_1` a `mov_5`. Entrega copiada para `../Envio_2712/Leviata/`.

## Falta ou fraco
- Só visto no Blender; nada testado no Roblox. Lados E e D espelhados. Cracas são pintura simples.
- Cauda deitada: no desenho ela aparece inclinada; confirmar com o usuário. Placas entre a cabeça e o dorso foram baixadas para caber o arreio.
- Provisórios: tamanhos das idades (1 / 0,78 / 0,52 / 0,30), velocidades e raio de giro.
