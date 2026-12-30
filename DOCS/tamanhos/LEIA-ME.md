# Tamanhos dos animais adultos (medidos no jogo em 29/12/2026)

Pedido do usuário: "pode ajustar o tamanho para equilibrar?". Situação: APLICADO em 29/12/2026 (usuário: "Pode aplicar"); salvo na versão 1691 (29/12, a pedido); nada mudou no jogo. Imagem: `comparacao_2912.jpg`.

| Animal | Hoje (studs) | Oficial | Proposta |
|---|---|---|---|
| Lobo Ancestral | ombro ~6 | 5,5–7 | +15% (~7) |
| Lobo Ártico | ombro ~6,3 | 5,5–7 | +10% (~7) |
| Urso | ombro ~9 | 8–10 | +10% (~10) |
| Leão | ombro ~11,5 | 10–13 | −10% (~10,3) |
| Búfalo | ombro ~16 | 14–18 | −7% (~15) |
| Dragões | ombro ~12, comprimento 37–43 | 18–24 (escala narrativa, não técnica) | +25% (~15) |
| Wyvern | ombro ~9 | 9–13 | +10% (~10) |
| Cérbero, Crocodilo, Basilisco, Escorpião, Lagarto, Serpente, Leviatã | dentro | dentro | sem mudança |

Ombros são aproximados (perfil do dorso). Ao aplicar: conferir sela, cavaleiro, contato, colisão, ninho, clipes e alcance; dano, vida e alcance não mudam por causa do tamanho.

## Todos os 40 (29/12, o usuário avisou "Faltou animais")
Imagens completas: `grandes_2912.jpg` (16 criaturas, hoje x proposta) e `menores_2912.jpg` (24 da fauna). Substituem `comparacao_2912.jpg`, que não tinha a Serpente, o Leviatã nem a fauna.
Fauna (comprimento x altura, studs): besouro luminoso 2,6x1,1; mariposa 1,9x0,8; lebre 2,1x1,8; escaravelho 3x1,8; gaivota 3x2; coruja 1,4x2,9; corvo 3,2x2,1; besouro de cinzas 3,2x1,3; garça 2,7x5; abutre 3,2x3,4; raposa 4,3x2,4; águia 4,1x3,2; caranguejo 3,8x1,6; besouro rochoso 4,2x2; tatu 4,4x1,7; lagarto costeiro 6x1,7; cabra 5,1x3,9; íbex 5,6x4,7; javali 6,4x3,6; javali do brejo 7x4; cervo 4,8x5,9; antílope 5,5x6,2; rato espinhoso 8,4x2,9 (porte de javali: oficial); avestruz 6,9x8. Proposta: sem mudança.
Serpente 38,4 e Leviatã 60,3 de comprimento: dentro do oficial, sem mudança.

## Aplicação e testes (29/12/2026)
Aplicado em 15 scripts (`aplicar_2912.py` lista cada troca; NÃO rodar de novo). Cópias: `antes_2912/` e `ServerStorage.Tamanhos_ANTES_2912`. Vida e dano não mudaram. Foto: `aplicado_2912.jpg`.
- Vale para o animal do jogador e para o selvagem. Filhotes ficam como estavam (cabem no ovo); Jovem e Pré-adulto mudam aos poucos.
- Selvagens maiores que o adulto comum continuam maiores: Urso comum 1,397 (+10%), Búfalo líder 1,004, Leão líder 0,945. O Urso passa um pouco do porte oficial (8 a 10 studs de ombro).
- Dragões: `porte` por forma em `Dragao_Jogador/Config` e `Dragoes_Mundo/Config`; posto de guarda ao lado do ninho refeito com o corpo novo.
- Testado no Play: escala de todos, pés no chão, sela e cavaleiro (9), voo e pouso (4), mordida e garra encostando (4 dragões, medido no cliente), golpes do Leão, Búfalo, Urso, Lobo Ártico e selvagens contra o jogador; 0 erro de script.
- Não testado: celular, 2 jogadores, passagem de uma idade para outra em tempo real. Câmera montada (Glacial, chão e voo) e idades Filhote a Ancião do Sombrio e da Wyvern: conferidas.

## 29/12, depois da v1691
Leao/Bufalo adultos caiam em Porte "medio" por causa da escala nova; limite acertado (Leao 0,85; Bufalo 0,87), testado no Play. Aguarda OK do usuario para salvar. Detalhes em DOCS/criaturas/REGRA-DERRUBAR-E-PRENDER.md
