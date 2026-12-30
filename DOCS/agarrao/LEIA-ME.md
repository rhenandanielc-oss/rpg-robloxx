# Agarrão por tamanho (29/12/2026)
Estado: instalado no rpg_roblox (Edit), testado no Play de 1 jogador, **APROVADO pelo usuário em 29/12/2026 e salvo na v1696** (anterior: v1691), sem commit. Números provisórios.

- Regra: `src/AgarraoPorTamanho.luau`. Quem usa: 13 scripts (lista em `patch_2912.json`) e `PoderesTeste` do Crocodilo.
- Testes (segundos preso): Crocodilo: Lobo Ártico 3,0, Urso 1,8, Cérbero 0. Escorpião: Lobo Ártico 3,4, Leão 2,4, Dragão 0 (lento). Sombrio: Urso 2,5, Leão 1,5. Glacial: Urso 1,4, Leão 0,9. Serpente: Serpente jovem 3,4, Leviatã adulto 0.
- Boca do Crocodilo durante a prisão: maior vão 0,41 stud (Lobo) e 0,08 (Urso). `patch_boca_2912.py`.
- Erros no console: nenhum além dos antigos de som não aprovado.
- Não testado: celular, 2 jogadores, Crocodilo como vítima, Glacial congelando o Búfalo, Pinças acertando o Búfalo.
- Voltar atrás: `ServerStorage.Agarrao_ANTES_2912` e `antes_2912/`; só a boca: `PoderesTeste_antes_boca`.
- Vídeo: `BLENDER/Criaturas/Crocodilo_Primordial_Ref/review/rpg_2112/video/agarra29_2612.mp4`.
