# Salvamento do progresso — plano do lote (31/12/2026)

**Situação (31/12/2026): lista APROVADA pelo usuário; itens 1 a 5 APROVADOS pelo usuário ("Aprovo, pode salvar") e SALVOS no rpg_roblox v1782 (voltar = v1777). Item 6: LIGADO com autorização do usuário ("Pode ligar", 31/12) e SALVO v1783; só vale depois que o jogo for publicado. Falta conferir no jogo publicado. Desligar = `UseRealDataStore=false` em `GameConfig`.**

## O que existe
| Dado | Onde fica | Volta ao reentrar no jogo? |
|---|---|---|
| Moedas, mochila, equipamento, atributos, descobertas, baús, coletas, missões, nível dos gráficos | perfil único (`DataService` + `Bootstrap`) | NÃO: `UseRealDataStore=false`, tudo em memória |
| Crocodilo, 3 dragões, Basilisco, Búfalo, Leão, Escorpião, `Bichos_Mundo` | uma gaveta por animal (`*_v1`) | o código grava fora do Studio; no Studio usa `_TESTE` |
| Lobo Ancestral | `LoboRefugio_v1` | grava; **no Studio usa a gaveta de verdade**, salvo com `workspace.RefugioGavetaTeste=true` (hoje nil) |

- O perfil já tem: trava contra dois servidores, cópia da última versão boa, repetição em falha, fila única, gravação a cada 30 s e ao sair, limite de tamanho. 47 testes antigos, todos com armazenamento falso.
- Acesso ao DataStore pelo Studio funciona (leitura de `DragaoJogador_v1_TESTE`, 31/12).
- `StoreName` ainda é `RPG_Profiles_DEV`; não há separação Studio/jogo no perfil.

## Lista do lote
1. **Gaveta de teste separada:** no Studio, o perfil e o Lobo usam `_TESTE`. O jogo usa um nome definitivo.
2. **Guardar e devolver tudo:** conferir campo a campo depois de sair e entrar.
3. **Falhas:** internet cai, servidor fecha, sair no meio de entrega/compra, entrar em dois servidores, dado estragado. Nada perdido, nada duplicado; perfil e animal não podem discordar (ex.: ovo).
4. **Aviso ao jogador** quando os dados não carregam, em português correto; nunca entrar com perfil vazio.
5. **Carga:** medir gravações com o servidor cheio (60) contra o limite do Roblox.
6. **Ligar no jogo de verdade:** só depois do resultado dos itens 1–5 e de uma autorização própria.

**Provisório:** volta na Floresta, como hoje; não guarda posição nem vida. Animais continuam nas gavetas deles (juntar tudo seria mudança grande e arriscada).
**Aceite:** entrar de novo e achar tudo igual, em DataStore real de teste; testes de falha sem perda nem duplicação; testes antigos passando.
**Arquivos:** `Bootstrap`, `GameConfig`, `DataService`, `LoboRefugio` (só a escolha da gaveta).

## Resultado (31/12/2026)
**Mudou:** `Bootstrap` (gaveta `_TESTE` no Studio, espera de até 150 s, avisos, gravações espalhadas, falhas de teste por atributos `T_*` só no Studio), `GameConfig` (nomes definitivos), `Perfis` + `Exploracao_Servidor` (`saindo`: quem volta logo não pega a cópia antiga), `Missoes_Servidor` (foto final sem depender do jogador ainda estar na lista; espera 200 s), `Armas_Servidor` e `Graficos_Servidor` (esperam 200 s), `LoboRefugio` (Studio sempre em `_TESTE`), `Perfil_Aviso_Cliente` (novo). Cópias antigas: `ServerStorage.Perfil_ANTES_3112`. Fontes: `DOCS/sistemas/salvamento/`.
**Do zero no Studio:** `workspace.PerfilEmMemoria = true` antes do Play.

| Teste (DataStore real de teste) | Resultado |
|---|---|
| Perfil cheio (104 lugares, 40 baús, mochila, ferramentas, missões, atributos) sai e volta | 0 diferenças; 7 KB de 4 MB |
| Falha antes de gravar; resposta perdida 1x e 3x; 7 s sem conexão | pagou uma vez só em cada |
| Vestir, equipar, ganhar moedas e fechar na hora | tudo guardado; 1,8 s para fechar |
| Servidor caído com trava presa | esperou 28 s e entrou com tudo |
| Dois servidores / servidor antigo tenta gravar | segundo espera; antigo recusado |
| Registro estragado, com e sem cópia boa | recupera a cópia / não apaga nada |
| Queda longa no meio do jogo | jogador retirado com aviso (visto pelo registro; a janela do Roblox não sai na captura) |
| 60 perfis juntos | carregar 5,0 s, gravar 2,8 s, sair 3,6 s; 0 falhas |
| Testes antigos | 47, 51 e 35, 0 falhas |
| Sair e voltar ao mesmo servidor | simulado com gravação lenta: espera e traz o último passo |
| Sair com a conexão fora por 26 s | simulado: insiste e grava os 2 pedidos (antes desistia em 12 s; achado do Codex) |

**Não testado:** jogo publicado, servidores reais diferentes, pessoas de verdade, celular real, 60 pessoas reais com animais ao mesmo tempo.
**Obs.:** o Lobo do Studio do usuário continua guardado em `LoboRefugio_v1`; no Studio ele não aparece mais, porque os testes usam `_TESTE`.

**Consultas ao Codex (1/5):** conferência — parcial: a fila desistia em 12 s ao sair (aceito: agora 75 s, ou 18 s com o servidor fechando) e a cópia do repositório estava atrasada (atualizada).
