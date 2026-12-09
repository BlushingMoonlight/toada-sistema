# Testes

Para quem mexe no banco do Toada. Os testes que rodam num Postgres de verdade (Action "Testar o SQL",
`scripts/testar_sql.mjs`): o script aplica todos os `sql/` num banco vazio, como o `toada_n8n`, e roda cada arquivo de
`sql/` desta pasta numa transação que volta atrás no fim. Cada caso é um `ASSERT` com a mensagem do que devia acontecer.

- Só dados inventados (a Ana e o Lucas de `docs/fluxo/jornadas.md`, e-mails `@exemplo.test`).
- Esta pasta fica fora de `sql/`: o `aplicar_sql.mjs` nunca manda um teste ao banco de produção.

| Teste | O que confere |
| --- | --- |
| [sql/codigo_barras.sql](sql/codigo_barras.sql) | O código de barras (`sql/028`, DEC-184): o dígito verificador e o UPC-A, sem consentimento, a base própria antes do Open Food Facts, achou (os números por 100 g, o sódio em mg, a porção do rótulo, o crédito), a energia em kJ e o líquido, os 90 dias e os 7 dias, não achou, sem tabela, fora do ar, o produto de outra fonte intocado, a porção sugerida (a do rótulo, depois a última da pessoa), registrar pela origem codigo, os 14 a 17 anos sem calorias e o teto de 60 por minuto |
| [sql/grupos_semana.sql](sql/grupos_semana.sql) | Os grupos da semana (`sql/029`, DEC-185): sem consentimento, o dia no futuro, sem registro (nunca zero), a janela de 7 dias, o tempero fora, as referências de 18+, nenhum miligrama, a B12 e o pré-natal uma vez, os 14 a 17 sem referência, o transtorno alimentar sem contagem e o sal da semana pela lupa |
| [sql/comida.sql](sql/comida.sql) | A comida e a água (`sql/026` e `sql/027`, DEC-182): a base de novo sem duplicar, os valores conferidos da TACO, a busca sem acento com os frequentes primeiro, registrar pela busca e repetindo, o `id_local`, a hora fora do prazo, os números copiados e a faixa, mudar, apagar e o "Desfazer", a água com o recipiente e a doença renal, o sal pela lupa, as preferências com o histórico, os 14 a 17 anos e o transtorno alimentar sem calorias, a conta à espera do responsável, sem consentimento, o carboidrato e a gordura, o PQ, os meus dados, o apagar e a limpeza |
| [sql/ia_fora_do_brasil.sql](sql/ia_fora_do_brasil.sql) | A porta da IA (`sql/019`, DEC-172): nada vai à IA (a Anthropic, DEC-186) sem o consentimento do art. 33, VIII, e, de 14 a 17, sem as duas autorizações (DEC-167) |
| [sql/ia_fora_do_brasil_gravar.sql](sql/ia_fora_do_brasil_gravar.sql) | A gravação da IA fora do Brasil (`sql/023`, DEC-179): o passo 3b e o "Agora não", dar e retirar em V10 (um registro novo, nada apagado), o começo que sobe depois sem desfazer a retirada, de 14 a 17 com só uma das autorizações e com as duas, a caixa do responsável em R1 e em R3, o responsável que retira, o responsável novo que autoriza de novo e menos de 14 |
| [sql/ia_claude.sql](sql/ia_claude.sql) | A IA pelo Claude (`sql/030`, DEC-186): os preços do Claude com a escrita no cache, nenhum preço do provedor anterior, a anotação com os quatro números do `usage` (negativo vira zero), o custo com a leitura e a escrita, o preço vazio que cai no de entrada, o "Mudar preço" com a escrita, o cache do mês em Custo de IA sem pessoa, os comentários sem o provedor anterior e, de 14 a 17, a Dani fechada até a chave `ia_14_a_17` (com tudo dado; o adulto abre; a tela Chaves não a liga) |
| [sql/metas.sql](sql/metas.sql) | As metas (`sql/021`, DEC-174): a conta da Ana, os limites de "Mudar meta", o histórico, o PQ, os 14 a 17 anos, o transtorno alimentar, a doença renal, sem peso e o apagar |
| [sql/personal_hoje.sql](sql/personal_hoje.sql) | O Hoje (`sql/025`, DEC-181): a ordem do que espera a pessoa (os alertas por gravidade, com o texto da faixa, e depois a conta pausada ou aguardando o responsável), o motivo da pausa que nunca sai, de 14 a 17 nenhuma chave de calorias ou gasto e o IMC por idade que nunca aparece, a gestação sem meta de calorias, o transtorno alimentar, as metas sem o consentimento de saúde com o alerta aparecendo, a conta pausada só vendo e a porta da Dani em cada motivo |
| [sql/personal_seguranca.sql](sql/personal_seguranca.sql) | A conferência de segurança e a base (`sql/024`, DEC-180): as palavras de risco com e sem acento, as frases neutras, a soma com a Dani, a ordem de gravidade, os alertas, os textos por faixa e de uma vez só, as propostas de meta, a tela Segurança sem pessoa, o apagar e a busca só nos protocolos aprovados da faixa |
| [sql/seguranca.sql](sql/seguranca.sql) | A cintura, as lesões, o histórico de peso e o alerta de segurança (`sql/022`, DEC-175): o consentimento, os 14 a 17 anos, o que cada alerta pausa, como sai, os meus dados e o apagar |

Depois dos testes, o `scripts/testar_metas.mjs` confere, no mesmo banco, que a conta das metas do servidor dá o mesmo
número que o motor do app (`app/motor.js` do `toada`) nos cenários de `cenarios/cenarios.json` (DEC-174).
