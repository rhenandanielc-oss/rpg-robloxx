---
chat: Pântano — Crocodilo Primordial
usa_studio: sim
place: "Yxx_Winner's Place: 11292026_2"
despacho: entregue em 12/12/2026 16:11
---

# Crocodilo Primordial: roda de ações ao tocar no animal (padrão comum)

O usuário decidiu em 11/12/2026, no chat "Floresta — Lobo Ancestral", que **todos os animais do jogador** terão a roda de ações que o Lobo Ancestral já tem, **mudando conforme o animal** (moldura e ícones). Este pedido não é aprovação de execução. No seu chat:
- faça a M0 somente leitura;
- pergunte o que estiver em aberto (regra 16);
- mostre a lista curta do lote;
- só construa depois do "pode seguir" do usuário ali.

**Place de testes:** `Yxx_Winner's Place: 11292026_2` (placeId 132737040932713).

**Leia primeiro:**
- `DOCS/MENU-RODA-ANIMAIS.md` (o padrão, o módulo, os temas e os cuidados);
- o módulo `BLENDER/Criaturas/_Comum/menu_roda/MenuRodaAnimal.luau`;
- o exemplo do Lobo (bloco da roda em `BLENDER/Criaturas/Lobo_Ancestral_Ref/studio/kit/LoboKit_Cliente.luau`);
- o vídeo `BLENDER/Criaturas/Lobo_Ancestral_Ref/review/roda_comum_11-12.mp4`.

**Proposta de lote (ajuste com o usuário):**
1. **Ações do Crocodilo Primordial.** Levante o que esse animal já faz pelo HUD ou pelo aviso da sela (montar, descansar, chamar etc.) e proponha as ações da roda por estado (de pé, caído, longe ou guardado). Não invente regra: o que não existe no servidor fica de fora ou apagado até o usuário decidir.
2. **Tema.** A sugestão é o tema `crocodilo` do gerador. Veja `BLENDER/Criaturas/_Comum/menu_roda/previa/folha_temas.png`. Confirme com o usuário e gere/desenhe os ícones **na pasta da criatura** (rode `desenhar_roda.py <tema> <pasta da criatura>`; símbolos novos numa cópia do gerador dentro da pasta da criatura). Mudar o gerador comum `_Comum/menu_roda/desenhar_roda.py` (inclusive acrescentar tema) é arquivo compartilhado: só com autorização do usuário. Publicar as imagens exige a autorização da lista.
3. **Ligar o módulo.** Copie `MenuRodaAnimal` para `ReplicatedStorage.Comum` do place de testes, se ainda não estiver lá, sem alterar o código. Crie a roda no cliente desta criatura com `Roda.novo{...}` e desligue o aviso/HUD antigo que ela substitui, só na tela do dono.
4. **Testes.**
   - Celular emulado e PC.
   - Toque no corpo abre; toque fora fecha.
   - Cada ação funciona e o servidor recusa o que deve recusar.
   - Um outro jogador não abre a roda no seu animal.
   - Tela estreita sem erro.
5. **Vídeo com capítulos** e, se o usuário autorizar, salvar o place de testes desta criatura.

**Limites.**
- Não mude `MenuRodaAnimal.luau` nem `desenhar_roda.py` (pasta `_Comum`): são arquivos compartilhados; combine com o usuário antes.
- Não mexa em outras criaturas nem no `src/`.
- Respeite `DOCS/estado/studio-em-uso.md`.
- Sem commit ou push sem o pedido do usuário.
- Siga `CLAUDE.md` (regras 16, 17 e 19).

## Atualização de 12/12/2026: mochila de animais, poção apagada e ícones (decisões do usuário no chat do Lobo)
O usuário aprovou mais três decisões, que valem para todos os animais. Inclua-as no lote desta criatura e confirme na M0 o que ainda estiver em aberto:
- **Nada de botão de chamar nem avisos na tela.** Um ícone discreto de pata no canto abre a **mochila de animais** (módulo comum `BLENDER/Criaturas/_Comum/menu_animais/PainelMeusAnimais.luau`, que vai em `ReplicatedStorage.Comum.PainelMeusAnimais`).
  - Em cima fica **"Ao seu lado"**, com os espaços **Guardião** (o animal que luta) e **Ajudante** (o de suporte, que não luta), conforme a regra oficial de 1 + 1 (RPG_01).
  - Embaixo fica a grade do **Refúgio**, com os animais guardados.
  - Registre esta criatura com `Painel.registrar{ id, nome, espaco, modelo, lugar, estado, chamar }`. O espaço normal de um animal de combate é `"guardiao"`; se a ficha ou o usuário disser que é de suporte, use `"ajudante"`. Não invente.
  - O Chamar, quando existir para este animal, fica no espaço dele: apagado, com um anel que enche **sem texto**; cheio, mostra "Chamar". O servidor continua decidindo.
  - Tire da tela do dono o botão de chamar, a contagem e os avisos que a mochila substitui.
- **Ação indisponível na roda** (por exemplo, poção sem estoque) aparece apagada e **não reage**: não afunda, não age e não mostra aviso. Já está no `MenuRodaAnimal.luau` (`apagado = true`).
- **Ícones.** Os do Lobo (`BLENDER/Criaturas/Lobo_Ancestral_Ref/studio/kit/icones_menu/`, com `desenhar_icones.py` e `ASSETS.txt`) são **só exemplo**: têm a cara do Lobo e não devem ser reaproveitados. Gere os desta criatura na pasta dela, com o tema dela (`_Comum/menu_roda/desenhar_roda.py`). Publique só com a autorização do usuário neste chat.
- **Trocar animais** entre os espaços e o Refúgio ainda **não existe**: é regra oficial pendente e fica para um pedido próprio.
- **Referências:** o padrão completo está em `DOCS/MENU-RODA-ANIMAIS.md`. O exemplo ligado está no bloco `PainelAnimais.registrar` de `LoboKit_Cliente.luau`. O vídeo é `BLENDER/Criaturas/Lobo_Ancestral_Ref/review/mochila_animais_12-12.mp4`. Commit `aa2e53e`.
- **Testes a mais:**
  - a pata abre a mochila, e tocar fora ou na pata fecha;
  - o espaço mostra o lugar certo;
  - o Chamar não reage durante a espera;
  - a mochila cabe em tela estreita.
