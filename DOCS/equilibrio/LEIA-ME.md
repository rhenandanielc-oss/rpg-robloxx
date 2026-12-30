# Equilibrio: golpes para vencer cada animal (29/12/2026)
Tabela aprovada pelo usuario ("Pode aplicar"): `../criaturas/PROPOSTA-EQUILIBRIO.md`. **Aplicado, conferido e SALVO na v1709 ("Fechei, pode salvar", 30/12). Sem commit.**

## O que mudou (13 scripts)
- `arma` no Config de Leao 0.2027, Bufalo 0.1705, Escorpiao 0.204, Basilisco 0.173, Cerbero 0.147, Lagarto 0.2136, Leviata 0.076, Serpente 0.187, Urso 0.151.
- `armaFilhote` (valor antigo) para papel "filhote", nas IAs de Leao, Bufalo e Bichos.
- `Armas.Config`: Crocodilo 3.2 -> 0.96; Wyvern 0.974 (faltava na lista: caia em 9 golpes); `fatorLoboSolto` 0.0588.
- **Diferente da proposta:** a vida do lobo solto continua 40. E decisao do usuario de 23/12 (o lobo do jogador vence os 3 em ~1 min); subir para 170 quebraria isso. Os 36 golpes vem da arma mais fraca contra ele.
- Vale tambem para animal de jogador no PvP (adultos), porque usa o mesmo numero.

## Contagem no Play depois da mudanca (espada comum, sem errar)
Basilisco 49, Bufalo 60-61, Cerbero 71, Crocodilo 51, Dragao 120, Escorpiao 50-51, Lagarto 50-51, Leao 45, Leviata 118, lobo da toca 40, lobo solto 31 (varia: ele esquiva), Lobo Artico 39, Serpente 50, Urso 64-66, Wyvern 111. Filhotes 36-44, iguais a antes. Cervo e javali 6, iguais.

## Luta com o personagem andando ate o animal, golpeando so ao alcance, sem defesa
Escorpiao: 61 s, 54 golpes, dano recebido 16,2/s (uns 990 no total; a pessoa tem 100 de vida). Sozinho so da para vencer bloqueando, esquivando ou com o proprio animal.

Urso (30/12): 66 s, 72 golpes, dano recebido 11,6/s, maior 42.

## Dano no jogador, por segundo (30/12; medidas curtas, 1 animal, 12 a 24 s, sem defesa)
Serpente 9,4; Wyvern 8,1; Dragao 7,8; Leviata 7,7 (maior golpe 67); Crocodilo 7,1; Bufalo 5,9; lobo da toca 4,0; lobo solto 3,2. As de 29/12 estao na proposta.
Cuidado ao medir: vida de teste 1e6 esconde danos pequenos e continuos (use 5000); mover o personagem por CFrame a cada quadro solta agarroes; golpe de teste fraco (0,5) nao acorda o lobo solto; dragao fica no alto (nao use o chao do raio).

## Falta
Luta com bloqueio e esquiva; celular; 2 jogadores.
## Voltar atras
`ServerStorage.Equilibrio_ANTES_2912` (13 scripts), `antes_2912/`, ou a versao 1706.
