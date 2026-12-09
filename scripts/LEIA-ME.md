# Scripts

Scripts de apoio. Cada um explica no topo o que faz e como rodar.

| Script | O que faz | Onde roda |
| --- | --- | --- |
| `conferir_fase2.mjs` | O fechamento da Fase 2: as telas da árvore contra o protótipo, as jornadas clicadas com a conta de toques, as funcionalidades, o dicionário de `voz.md`, os dados das personas de `cenarios.md`, os links e o verificador de design | Action "Conferir a Fase 2", em todo PR (com o `toada` do branch de mesmo nome, ou da main) |
| `indice_decisoes.mjs` | Gera o `docs/decisoes-indice.md`, o índice curto das decisões que valem (sem as substituídas), a partir do `docs/decisoes.md`; com `--conferir`, acusa índice velho (ADR 0017, item 9) | Action "Conferir a Fase 2", em todo PR |
| `verificar_design.mjs` | Cópia do verificador do `toada` (a fonte fica lá): tokens, contraste, alvos, texto, rolagem, um botão principal, datas e palavras | No `toada`, Action "Verificar design" |
| `credenciais.json` | As credenciais do n8n: o nome, o tipo, o id e onde cada uma pode ser usada (nunca o valor), que os workflows citam (DEC-163) | Lido pelo `conferir_n8n.mjs` |
| `verificar_conhecimento.mjs` | A base técnica de `conhecimento/`: cabeçalhos, limites fixos, 14 a 17, Modo profissional, assinaturas | Action "Verificar conhecimento" |
| `conferir_n8n.mjs` | Os arquivos de `n8n/` (nome, "não guardar execuções que dão certo", nunca "Available in MCP", o 01 como workflow de erro, nenhum segredo escrito, nenhuma consulta do Postgres por expressão ou com chaves duplas, o "Criar o aplicador" do 00 com o mesmo texto do 001, o fuso de Brasília, o "Conferir origem" do 04 e do 78 igual ao do 00, nenhum nó da IA (a Anthropic) sem o portão `toada.exigir_ia` e nenhum sinal da OpenAI, pelo `trava_ia.mjs`) e de `sql/` (nome, cabeçalho, os dois `SET LOCAL`, sem `BEGIN`/`COMMIT`, sem `$1`) | Action "Conferir n8n e SQL", em todo PR que mexe neles, e a "Publicar no banco e no n8n" |
| `trava_ia.mjs` | A trava da IA nos workflows (DEC-172, DEC-186): a IA é só o Claude; nenhum nó que fala com a Anthropic é alcançado sem passar antes pelo portão `toada.exigir_ia`; recusa os recursos que a Anthropic guarda até alguém apagar (Files, Message Batches, threads, Managed Agents, Skills) e os `fallbacks`; qualquer sinal da OpenAI é erro; um modelo `claude-` conta como chamada à IA, e a nota (stickyNote) nunca conta; `--testar` roda os 37 casos de exemplo | Usado pelo `conferir_n8n.mjs`; os casos, na Action "Conferir n8n e SQL" |
| `gerar_alimentos.mjs` | Grava o `sql/027_alimentos.sql` a partir de `dados/alimentos/` (a TACO e as medidas do IBGE, com as regras da família e das marcas); `--conferir` acusa o SQL que não bate com os dados; `--extrair` refaz os CSV do texto dos PDFs (DEC-182, `dados/alimentos/LEIA-ME.md`) | Action "Conferir n8n e SQL" (`--conferir`), em todo PR que mexe em `dados/` ou `sql/` |
| `testar_sql.mjs` | Aplica todos os `sql/` num Postgres vazio, como o `toada_n8n`, e roda os testes de `testes/sql/` numa transação que volta atrás (DEC-172). Nunca contra a produção | Action "Testar o SQL", em todo PR que mexe em `sql/` ou `testes/` |
| `publicar_n8n.mjs` | Publica os workflows pela API do n8n (`--infra`: o 00 e o 01; `--resto`: os outros; `--diferentes`: só os que faltam ou estão diferentes no n8n, DEC-108); o workflow de erro e os sub-workflows pelo nome | Action "Publicar no banco e no n8n" |
| `aplicar_sql.mjs` | Manda cada arquivo de `sql/` ao workflow 00, com o resumo (SHA-256); para no primeiro erro | Action "Publicar no banco e no n8n" |
| `publicar_conhecimento.mjs` | Confere `conhecimento/` e manda cada protocolo e o catálogo ao workflow 04, e no fim a lista do que está na pasta (o que saiu fica retirado); `--mostrar` só monta os pedidos (DEC-124) | Action "Publicar no banco e no n8n" (passo 4) e "Verificar conhecimento" (`--mostrar`) |
| `rodar_cenarios.mjs` | Roda o motor do app (`app/motor.js` do `toada`) sobre as personas inventadas de `cenarios/cenarios.json` e confere os testes; `--publicar` manda as amostras ao workflow 78 (DEC-158) | Action "Rodar os cenários" (no PR) e "Publicar no banco e no n8n" (passo 5, no Merge) |
| `n8n_00.mjs` | Fala com o 00, o 04 e o 78: o `DEPLOY_TOKEN` e a prova do GitHub (OIDC), com o destino de cada um | Usado pelo `aplicar_sql.mjs`, pelo `publicar_conhecimento.mjs` e pelo `rodar_cenarios.mjs` |
| `n8n_api.mjs` | A API do n8n (`N8N_URL` e `N8N_API_KEY`), os nomes que viram códigos e a ordem de publicação | Usado pelos de publicação e cópia |
| `backup_n8n.mjs` | Copia todos os workflows do n8n para `n8n/` | Action "Cópia diária do n8n" |
| `conferir_publicacao.mjs` | Antes da cópia: para se uma publicação desde a última cópia não terminou ou ficou vermelha sem uma verde depois que a cubra (DEC-127); `--testar` roda os casos de teste | Action "Cópia diária do n8n" |

Para rodar a conferência no computador, com o `toada` ao lado: `node scripts/conferir_fase2.mjs` (ou `--estatico`, sem
navegador). Cada tela do protótipo declara o seu código da árvore (`<html data-tela="C7" data-estado="normal">`).
