# Scripts

Scripts de apoio. Cada um explica no topo o que faz e como rodar.

| Script | O que faz | Onde roda |
| --- | --- | --- |
| `conferir_fase2.mjs` | O fechamento da Fase 2: as telas da árvore contra o protótipo, as jornadas clicadas com a conta de toques, as funcionalidades, o dicionário de `voz.md`, os dados das personas de `cenarios.md`, os links e o verificador de design | Action "Conferir a Fase 2", em todo PR (com o `toada` do branch de mesmo nome, ou da main) |
| `verificar_design.mjs` | Cópia do verificador do `toada` (a fonte fica lá): tokens, contraste, alvos, texto, rolagem, um botão principal, datas e palavras | No `toada`, Action "Verificar design" |
| `verificar_conhecimento.mjs` | A base técnica de `conhecimento/`: cabeçalhos, limites fixos, 14 a 17, Modo profissional, assinaturas | Action "Verificar conhecimento" |

Para rodar a conferência no computador, com o `toada` ao lado: `node scripts/conferir_fase2.mjs` (ou `--estatico`, sem
navegador). Cada tela do protótipo declara o seu código da árvore (`<html data-tela="C7" data-estado="normal">`).
