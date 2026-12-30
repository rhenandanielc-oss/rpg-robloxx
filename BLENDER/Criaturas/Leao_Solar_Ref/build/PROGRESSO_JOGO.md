# Leao Solar no jogo (27/12/2026) - andamento do pacote (so Blender e arquivos; Studio nao foi aberto)
Receita: a do Bufalo (build/j*.py). Aqui os scripts sao build/k*.py. Nenhum .blend antigo foi alterado; o novo e `Leao_Solar_Ref_J_clipes_jogo.blend`.

| Etapa | Script | Resultado |
|---|---|---|
| k0 inspecao | k0_inspecao.py | adulto 17.602 tris (1 peca, boca dentro), 63 ossos, 1 unidade = 1 stud, frente = -Y |
| k1/k2 corpos | `bash build/k_montar.sh Adulto PreAdulto Jovem Filhote` (k2_idades.py + k6_embutir.py) | export/envio/Leao_*.glb |
| k3 cores | `python build/k3_cores.py` (3 a 5 min; `... filhote` so o filhote) | export/tex/T_*_cor, T_lend_brilho, T_*_filhote_* |
| k4 efeitos | `python build/k4_efeitos.py` | T_meialua, T_raios, T_pata |
| k5 movimentos | `NOVOS=1 MORTE=1 bash build/k5_tudo.sh` (k5_gerar, k5_morte, k5_assar, k5_filhote, k5_rbxmx, k5_juntar) | export/envio/Leao_Movimentos.rbxm |
| k7 icones | k7_icones_render.py (Blender) + `python build/k7_icones.py` | T_leao_poderes.png |
| k8 medidas | `python build/k8_medidas.py` (depois de `bash build/k9_medir.sh Adulto`) | export/envio/clipes.json |
| k9 conferencia | k9_final.py, k9_medir.sh, `bash build/k9_folhas.sh` | review/jogo/*.jpg |

## Regras que nao podem ser esquecidas
- Lados: no Blender o sufixo D/X+ e a ESQUERDA de verdade do leao. Nos nomes que vao para o jogo, E = esquerda dele e D = direita dele (como o Bufalo). Nos OSSOS o sufixo D continua sendo x+.
- Movimentos no lugar: o osso Raiz so sobe e desce; quem anda e gira e o jogo. `Mordida` tem um avanco proprio de 4,6 studs que volta a zero.
- O filhote tem textura propria (sem juba): as cores do adulto nao servem nele. PreAdulto e Jovem usam as do adulto.
- O tronco do filhote e mais curto: sentado e deitado usam as versoes `<Nome>_Filhote`.
- Cor por vertice (CorBoca) foi tirada na exportacao: mancharia a textura no Roblox.

## Estado
- [x] k0, k1, k2, k3, k4, k5, k6, k7, k8 prontos
- [x] k9 conferido em Blender vazio (ver review/jogo)
- [ ] nada foi enviado ao Roblox nem testado no Studio
