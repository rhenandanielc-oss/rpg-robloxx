# Lote água — Nado, NadoParado, EntradaAgua, SaidaAgua (30/11–01/12/2026)

Autorizado pelo usuário ("Pode seguir"): publicar SÓ estes 4 clipes (conta 4975569556), ligar e testar com 2 clientes.

| Clipe | Asset | Keyframes | Duração | Laço |
|---|---|---|---|---|
| Crocodilo_Nado | **98374193582785** | 61 | 2,0 s | sim |
| Crocodilo_NadoParado | **139656538196694** | 91 | 3,0 s | sim |
| Crocodilo_EntradaAgua | **82314102290960** | 67 | 2,2 s | não |
| Crocodilo_SaidaAgua | **72402530505858** | 73 | 2,4 s | não |

- Estrutura igual aos instalados (`Crocodilo_Corpo` w0 > Raiz > 28 ossos, Action, giro180y, sem eventos/marcadores). Gerador: cópia de `lote_andar_corrida_3011/gerar_kfs_clipe.py`.
- **Conferência após publicar:** keyframes/poses iguais, 0 só num lado, tempo 0, CFrame ≤ 4e-7, pesos/Easing/Loop/Priority iguais.
- **Ligação** (place 132737040932713): TestePlay hash 460645599 (9 ids publicados), pré-carga hash 222745629 (9 clipes). Backup `ServerStorage.Crocodilo_ANTES_Agua`.
- **Teste 2 clientes (01/12; A Player1 controla, B Player2 observa; movimento por atributo de teste):** em B, Repouso → Andar → Corrida → EntradaAgua (2,20) → Nado (2,00) → NadoParado (3,00) → Nado → SaidaAgua (2,40) → Andar, todos com o asset publicado, peso 1 e transições suaves; nenhum clipe temporário na sequência. (No fim o rumo de volta beirou a margem e o crocodilo entrou na água outra vez — trajeto do teste.)
- Vídeo: `review/agua_publicada_0112/Crocodilo_Agua_2clientes_0112_A-esq_B-dir.mp4` (22 s, velocidade normal).
- Ainda temporários: montar/descer, poderes, #cabeca. App publicado e celular não testados.

## Margem terra–água–terra — 01/12/2026
- **Avaliação do usuário: lote NÃO aprovado** (pendente). O texto acima não indica aprovação.
- Correção de contato na margem instalada (`PoderesTeste` 133363751; backup `ServerStorage.Crocodilo_ANTES_Margem`); place salvo na nuvem versão 11 (01/12, autorizado; salvar ≠ aprovar).
- Evidência e medições: `../../../review/margem_terra_agua_terra_0112/` e a ficha `DOCS/criaturas/crocodilo-primordial.md` (seção "Contato na margem").

## Saída com apoio — 01–02/12/2026
- Lote continua **sem aprovação do usuário**. Asset SaidaAgua 72402530505858 NÃO foi alterado nem republicado; a correção é só no controle (`PoderesTeste` 175861205: SaidaAgua começa em 0,5 s ao sair da água). Detalhes: ficha `DOCS/criaturas/crocodilo-primordial.md` e `review/saida_apoio_0112/`.
