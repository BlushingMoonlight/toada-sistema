# Testes

Para quem mexe no banco do Toada. Os testes que rodam num Postgres de verdade (Action "Testar o SQL",
`scripts/testar_sql.mjs`): o script aplica todos os `sql/` num banco vazio, como o `toada_n8n`, e roda cada arquivo de
`sql/` desta pasta numa transação que volta atrás no fim. Cada caso é um `ASSERT` com a mensagem do que devia acontecer.

- Só dados inventados (a Ana e o Lucas de `docs/fluxo/jornadas.md`, e-mails `@exemplo.test`).
- Esta pasta fica fora de `sql/`: o `aplicar_sql.mjs` nunca manda um teste ao banco de produção.

| Teste | O que confere |
| --- | --- |
| [sql/ia_fora_do_brasil.sql](sql/ia_fora_do_brasil.sql) | A porta da IA (`sql/019`, DEC-172): nada vai à OpenAI sem o consentimento do art. 33, VIII, e, de 14 a 17, sem as duas autorizações (DEC-167) |
| [sql/metas.sql](sql/metas.sql) | As metas (`sql/021`, DEC-174): a conta da Ana, os limites de "Mudar meta", o histórico, o PQ, os 14 a 17 anos, o transtorno alimentar, a doença renal, sem peso e o apagar |
| [sql/seguranca.sql](sql/seguranca.sql) | A cintura, as lesões, o histórico de peso e o alerta de segurança (`sql/022`, DEC-175): o consentimento, os 14 a 17 anos, o que cada alerta pausa, como sai, os meus dados e o apagar |

Depois dos testes, o `scripts/testar_metas.mjs` confere, no mesmo banco, que a conta das metas do servidor dá o mesmo
número que o motor do app (`app/motor.js` do `toada`) nos cenários de `cenarios/cenarios.json` (DEC-174).
