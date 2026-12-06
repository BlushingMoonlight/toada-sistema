# Testes

Para quem mexe no banco do Toada. Os testes que rodam num Postgres de verdade (Action "Testar o SQL",
`scripts/testar_sql.mjs`): o script aplica todos os `sql/` num banco vazio, como o `toada_n8n`, e roda cada arquivo de
`sql/` desta pasta numa transação que volta atrás no fim. Cada caso é um `ASSERT` com a mensagem do que devia acontecer.

- Só dados inventados (a Ana e o Lucas de `docs/fluxo/jornadas.md`, e-mails `@exemplo.test`).
- Esta pasta fica fora de `sql/`: o `aplicar_sql.mjs` nunca manda um teste ao banco de produção.

| Teste | O que confere |
| --- | --- |
| [sql/ia_fora_do_brasil.sql](sql/ia_fora_do_brasil.sql) | A porta da IA (`sql/019`, DEC-172): nada vai à OpenAI sem o consentimento do art. 33, VIII, e, de 14 a 17, sem as duas autorizações (DEC-167) |
