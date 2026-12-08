# Lote giro parado — VirarEsquerda e VirarDireita (30/11/2026)

Autorizado pelo usuário ("Pode seguir"): publicar SÓ estes 2 clipes (conta 4975569556), ligar e testar com 2 clientes.

| Clipe | Asset | Keyframes | Duração | Laço |
|---|---|---|---|---|
| Crocodilo_VirarEsquerda | **82471416307303** | 46 | 1,50 s | sim |
| Crocodilo_VirarDireita | **97123195839330** | 46 | 1,50 s | sim |

- Estrutura igual aos instalados (`Crocodilo_Corpo` w0 > Raiz > 28 ossos, Action, giro180y). Gerador: cópia de `lote_andar_corrida_3011/gerar_kfs_clipe.py`.
- **Conferência após publicar:** 46/46 keyframes, 1.334 poses cada, 0 só num lado, tempo 0, CFrame ≤ 1,8e-7, pesos/Easing/Loop/Priority iguais.
- **Ligação** (place 132737040932713): TestePlay hash 316231572 (5 ids publicados), pré-carga hash 733329843 (5 clipes). Backup `ServerStorage.Crocodilo_ANTES_Virar`.
- **Teste 2 clientes (A Player1, B Player2):**
  - Montado (atributo de teste, rajadas de direção lateral): em B, VirarE e VirarD carregam com o asset publicado (len 1,50), mas só aparecem por instantes (peso ≤ 0,13) — o controle montado acelera assim que há direção e passa ao Andar (comportamento existente do controle, não do clipe). Repouso/Andar nas trocas, sem salto.
  - Sem cavaleiro, giro parado do `virarPara` (87° para a esquerda e 87° para a direita, 1,9 s cada): em B, VirarE e VirarD com peso 1,00 e len 1,50 durante o giro; Repouso antes e depois.
  - **Artefato do teste (não é defeito do jogo):** para acionar o `virarPara`, a ferramenta fez `require(PoderesTeste)` no servidor, o que criou uma SEGUNDA cópia do módulo (outro contexto do Studio) com faixas próprias; por isso no 1º giro o Repouso do módulo real continuou tocando junto (2 faixas de peso 1). No 2º giro apareceu só o VirarD. Sessão encerrada logo depois. Em todos os testes sem essa injeção houve faixa única.
- Vídeos: `review/virar_publicado_3011/` (1 = montado girando; 2 = giro parado sem cavaleiro; A à esquerda, B à direita).
- Pendente: teste do giro parado sem a injeção (pelo painel "R virar" com presa ao lado), app publicado e celular.

- **30/11:** aprovado pelo usuário; place salvo na nuvem versão 8 (hashes: PoderesTeste 630349150, TestePlay 316231572, pré-carga 733329843).
