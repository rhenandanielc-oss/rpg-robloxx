# Serpente Marinha (Costas Selvagens) - arquivos de trabalho

Referência que manda: `../Quatro_Criaturas_Ref/imagem/serpente_1.png`. Pedido: `../scripts/ROTEIRO_ANIMAL_2712.md`.
Nada foi aberto no Roblox Studio, nada enviado, sem commit. Entrega em `../Envio_2712/Serpente/`.

## Etapas
1. **Desenhos de apoio** (`ref/`, pedidos em `ref/ped/`): 4 vistas da cabeça, escamas, ventre, leques, arreio, ícones, tempestade, espuma, corrente e rastro.
2. **Meshy**: 60 créditos (30 a cabeça, 30 o arreio), do teto de 110. O corpo não veio do Meshy.
3. **Modelo**: a cabeça do Meshy foi reduzida e pintada de novo; corpo em tubo liso com escamas; leques recortados do desenho, com duas faces. Tudo montado por `build/monta.py`.
4. **Texturas**: um atlas de 1024 para corpo e leques. A faixa do corpo repete na horizontal (precisa de `Repeat`, que é o padrão).
5. **Arreio** (`sela/Serpente_Sela.blend`): assento baixo, tiras em volta do corpo, alças, couro e corda.
6. **Movimentos** (`anim/clipes.py`, motor em `anim/motor.py`): 33. `anim/roda.sh` recalcula e mede chão, corpo contra corpo e cavaleiro.
7. **Exportar e conferir**: `exp.sh`. Refazer tudo do zero: `tudo.sh`. Folhas: `folhas.sh`.

## Regras do modelo
- 1 unidade = 1 stud. Frente em -Y no Blender e em +Z no GLB. Raiz no chão, embaixo do assento. Barriga no zero.
- 45 ossos: 6 de pescoço, 15 de cauda e os de balanço dos leques. As 4 idades têm os mesmos nomes e saem no tamanho do adulto.
- Idades: 1,0 / 0,78 / 0,52 / 0,30. A cabeça das novas cresce a partir do queixo, para não entrar no chão.
- Linha d'água na superfície: 2,40 studs acima da Raiz.
- Espiral: alvo 11 studs à frente da Raiz, raio de 1,5; a Raiz fica parada.
- Ninho em `Enrolada`: centro 6,06 studs para o lado D da Raiz, raio livre de 4,4.
- `MordidaMov` e `ReacaoGolpeMov` só mexem pescoço, cabeça e leques da cabeça.

## Pontos fracos conhecidos
- Na espiral as voltas se encostam (até 0,11 stud).
- A crista da nuca passa perto dos braços do cavaleiro (folga de 0,6 stud em terra parada; 0,2 em `Ameaca` e na espiral).
- Ao morrer de arreio, o assento entra 0,39 stud no chão, do lado em que ela cai.
- Filhote e Jovem: o queixo entra até 0,16 stud no chão (já no tamanho do jogo) em `Atordoado` e `EspiralEntra`.
- Falta ver tudo no Roblox: luz, brilho da lendária e os encaixes com água de verdade.
