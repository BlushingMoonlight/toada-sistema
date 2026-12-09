-- testes/sql/ia_claude.sql — O teste do custo da IA no jeito da Anthropic (sql/030, DEC-186).
--
-- O que é: chamadas inventadas à IA, numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com
--   ROLLBACK). Cada ASSERT confere uma regra: de 14 a 17, a Dani fechada até a chave da segurança infantil (Q-250); os preços do Sonnet 5.5 e do Haiku 5.5, nenhum preço do provedor anterior, as
--   colunas novas, a anotação com as quatro contas (entrada, leitura e escrita no cache, saída), a conta do custo, o
--   preço vazio que vale o da entrada, a tela Custo de IA com a escrita no cache e o "Mudar preço" com ela.
-- Nenhum dado de pessoa real: o e-mail é @exemplo.test, e a Ana é a de jornadas.md.

ALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;

DO $$
DECLARE
  hoje date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  ana  uuid := gen_random_uuid();
  lia  uuid := gen_random_uuid();
  mae  uuid := gen_random_uuid();
  m    text;
  n    int := 0;
  r    jsonb;
  c    numeric;
  p    jsonb;
BEGIN
  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado, rotina_trabalho)
  VALUES (ana, 'ana-ia@exemplo.test', 'Ana', (hoje - interval '32 years')::date, 'ativa', 'sentado');

  -- Os preços (o guia da API da Anthropic, 09/12/2026).
  n := n + 1; ASSERT (SELECT entrada_por_milhao = 2.00 AND saida_por_milhao = 10.00 AND cache_por_milhao = 0.10 AND cache_escrita_por_milhao = 2.50
                        FROM toada.precos_ia WHERE modelo = 'claude-sonnet-5-5'), 'o Sonnet 5.5 com 2,00, 10,00, 0,10 e 2,50';
  n := n + 1; ASSERT (SELECT entrada_por_milhao = 0.10 AND saida_por_milhao = 0.50 AND cache_por_milhao = 0.01 AND cache_escrita_por_milhao = 0.125
                        FROM toada.precos_ia WHERE modelo = 'claude-haiku-5-5'), 'o Haiku 5.5 com 0,10, 0,50, 0,01 e 0,125';
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.precos_ia WHERE modelo LIKE 'gpt-%'), 'nenhum preço do provedor anterior (gpt-*)';

  -- As colunas: a leitura e a escrita no cache à parte da entrada (a coluna antiga saiu).
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'toada' AND table_name = 'uso_ia' AND column_name = 'tokens_cache'),
                     'a tokens_cache virou tokens_cache_leitura';
  n := n + 1; ASSERT (SELECT count(*) FROM information_schema.columns WHERE table_schema = 'toada' AND table_name = 'uso_ia'
                       AND column_name IN ('tokens_cache_leitura', 'tokens_cache_escrita')) = 2, 'as duas colunas do cache existem';
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM pg_proc WHERE proname = 'anotar_uso_ia' AND pronargs = 6), 'a anotação de 6 argumentos saiu';

  -- A anotação: o cache pode passar da entrada (na Anthropic, a entrada é só o que não veio do cache).
  PERFORM toada.anotar_uso_ia(ana, 'conversa', 'claude-sonnet-5-5', 300, 2000, 0, 150);
  PERFORM toada.anotar_uso_ia(ana, 'conversa', 'Claude-Sonnet-5-5', 300, 0, 2000, 150);
  PERFORM toada.anotar_uso_ia(ana, 'outra', 'claude-haiku-5-5', 1000, 0, 0, 200);
  PERFORM toada.anotar_uso_ia(NULL, 'foto', 'claude-sonnet-5-5', -5, NULL, -1, NULL);
  n := n + 1; ASSERT (SELECT count(*) FROM toada.uso_ia WHERE pessoa_id = ana AND tokens_cache_leitura = 2000 AND tokens_entrada = 300) = 1,
                     'a leitura do cache maior que a entrada é aceita';
  n := n + 1; ASSERT (SELECT count(*) FROM toada.uso_ia WHERE modelo = 'claude-sonnet-5-5' AND tokens_cache_escrita = 2000) = 1,
                     'a escrita no cache entra, e o nome do modelo fica em minúsculas';
  n := n + 1; ASSERT (SELECT tokens_entrada = 0 AND tokens_cache_leitura = 0 AND tokens_cache_escrita = 0 AND tokens_saida = 0
                        FROM toada.uso_ia WHERE pessoa_id IS NULL AND funcao = 'foto'), 'número negativo ou vazio vira zero';

  -- A conta: entrada × preço + leitura × preço da leitura + escrita × preço da escrita + saída × preço.
  r := toada.calcular_custo_ia();
  n := n + 1; ASSERT (r ->> 'calculadas')::int = 4 AND (r ->> 'sem_preco')::int = 0, 'as 4 chamadas calculadas: ' || r::text;
  SELECT custo_usd INTO c FROM toada.uso_ia WHERE pessoa_id = ana AND tokens_cache_leitura = 2000;
  n := n + 1; ASSERT c = round((300 * 2.00 + 2000 * 0.10 + 150 * 10.00) / 1000000.0, 6), 'a conversa lida do cache: ' || c;
  SELECT custo_usd INTO c FROM toada.uso_ia WHERE pessoa_id = ana AND tokens_cache_escrita = 2000;
  n := n + 1; ASSERT c = round((300 * 2.00 + 2000 * 2.50 + 150 * 10.00) / 1000000.0, 6), 'a conversa que escreveu no cache: ' || c;
  SELECT custo_usd INTO c FROM toada.uso_ia WHERE funcao = 'outra';
  n := n + 1; ASSERT c = round((1000 * 0.10 + 200 * 0.50) / 1000000.0, 6), 'o resumo pelo Haiku: ' || c;

  -- O preço vazio da leitura e da escrita vale o da entrada.
  r := toada.admin_acao('mudar_preco', '{"modelo": "claude-teste-1", "entrada": "1", "saida": "4", "cache": "", "cache_escrita": ""}');
  n := n + 1; ASSERT (r ->> 'ok')::boolean, 'o "Mudar preço" aceita a leitura e a escrita vazias';
  PERFORM toada.anotar_uso_ia(ana, 'outra', 'claude-teste-1', 100, 100, 100, 100);
  PERFORM toada.calcular_custo_ia();
  SELECT custo_usd INTO c FROM toada.uso_ia WHERE modelo = 'claude-teste-1';
  n := n + 1; ASSERT c = round((300 * 1 + 100 * 4) / 1000000.0, 6), 'sem o preço do cache, vale o da entrada: ' || c;

  -- O "Mudar preço" com a escrita no cache, e a recusa do que não é número.
  r := toada.admin_acao('mudar_preco', '{"modelo": "claude-sonnet-5-5", "entrada": "2", "saida": "10", "cache": "0.1", "cache_escrita": "4"}');
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND (SELECT cache_escrita_por_milhao FROM toada.precos_ia WHERE modelo = 'claude-sonnet-5-5') = 4,
                     'o "Mudar preço" grava a escrita no cache';
  n := n + 1; ASSERT toada.admin_acao('mudar_preco', '{"modelo": "claude-sonnet-5-5", "entrada": "2", "saida": "10", "cache": "0.1", "cache_escrita": "x"}') ->> 'motivo' = 'preco_invalido',
                     'a escrita que não é número é recusada';
  n := n + 1; ASSERT toada.admin_acao('mudar_preco', '{"modelo": "Claude Sonnet", "entrada": "2", "saida": "10"}') ->> 'motivo' = 'preco_invalido',
                     'o nome do modelo fora do padrão é recusado';
  n := n + 1; ASSERT (SELECT count(*) FROM toada.admin_registro WHERE evento = 'preco_ia_mudado') >= 2, 'cada mudança de preço fica no registro';

  -- A tela Custo de IA: os preços com a escrita no cache e o cache do mês, só números.
  r := toada.admin_tela('custo', '{}');
  SELECT x INTO p FROM jsonb_array_elements(r -> 'precos') x WHERE x ->> 'modelo' = 'claude-haiku-5-5';
  n := n + 1; ASSERT (p ->> 'cache_escrita')::numeric = 0.125 AND (p ->> 'cache')::numeric = 0.01, 'a tela mostra a leitura e a escrita no cache: ' || p::text;
  n := n + 1; ASSERT (r -> 'cache_mes' ->> 'leitura')::int = 2100 AND (r -> 'cache_mes' ->> 'escrita')::int = 2100
                     AND (r -> 'cache_mes' ->> 'entrada')::int = 1700, 'o cache do mês somado: ' || (r -> 'cache_mes')::text;
  n := n + 1; ASSERT (r -> 'por_modelo') ? 'claude-sonnet-5-5' AND (r -> 'por_modelo') ? 'claude-haiku-5-5', 'o custo por modelo';
  n := n + 1; ASSERT position('ana-ia' IN r::text) = 0, 'a tela Custo de IA não mostra ninguém';
  n := n + 1; ASSERT (toada.admin_tela('custo_pessoas', '{}') -> 'pessoas' -> 0 ->> 'mensagens')::int = 2, 'o custo por pessoa conta as mensagens';

  -- Os comentários dizem Anthropic, e não o provedor anterior.
  n := n + 1; ASSERT obj_description('toada.precos_ia'::regclass, 'pg_class') NOT ILIKE '%openai%'
                     AND obj_description('toada.uso_ia'::regclass, 'pg_class') NOT ILIKE '%openai%'
                     AND obj_description('toada.pode_ir_a_ia(uuid)'::regprocedure, 'pg_proc') ILIKE '%anthropic%'
                     AND obj_description('toada.exigir_ia(uuid)'::regprocedure, 'pg_proc') ILIKE '%anthropic%',
                     'os comentários da IA dizem Anthropic';


  -- De 14 a 17, fechada até a segurança infantil da Anthropic (Q-250): com tudo dado, o motivo diz o que falta.
  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado)
  VALUES (lia, 'lia-ia@exemplo.test', 'Lia', (hoje - interval '15 years')::date, 'ativa');
  INSERT INTO toada.responsaveis (id, email) VALUES (mae, 'mae-ia@exemplo.test');
  INSERT INTO toada.vinculos (adolescente_id, email_convidado, responsavel_id, estado, confirmado_em)
  VALUES (lia, 'mae-ia@exemplo.test', mae, 'confirmado', now() - interval '30 minutes');
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, responsavel_id, registrado_em)
  VALUES (lia, 'saude', true, 't1', 'pessoa', NULL, now() - interval '40 minutes'),
         (lia, 'ia_fora_do_brasil', true, 't1', 'pessoa', NULL, now() - interval '20 minutes'),
         (lia, 'ia_fora_do_brasil', true, 't1', 'responsavel', mae, now() - interval '20 minutes');
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, registrado_em)
  VALUES (ana, 'saude', true, 't1', now() - interval '1 hour'), (ana, 'ia_fora_do_brasil', true, 't1', now() - interval '1 hour');
  n := n + 1; ASSERT (SELECT NOT ligada FROM toada.admin_chaves WHERE chave = 'ia_14_a_17'), 'a chave ia_14_a_17 começa desligada';
  m := toada.pode_ir_a_ia(lia) ->> 'motivo';
  n := n + 1; ASSERT m = 'aguardando_seguranca_infantil', '14 a 17 com tudo dado, sem a chave: fechada (veio ' || coalesce(m, 'ok') || ')';
  n := n + 1; ASSERT (toada.pode_ir_a_ia(ana) ->> 'ok')::boolean, 'adulto com tudo dado: a Dani abre, com a chave desligada';
  BEGIN
    PERFORM toada.exigir_ia(lia);
    n := n + 1; ASSERT false, 'o portão devia parar quem tem de 14 a 17 sem a chave';
  EXCEPTION WHEN raise_exception THEN n := n + 1;
  END;
  r := toada.admin_acao('mudar_chave', '{"chave": "ia_14_a_17", "ligar": true}'::jsonb);
  n := n + 1; ASSERT r ->> 'motivo' = 'chave_invalida' AND (SELECT NOT ligada FROM toada.admin_chaves WHERE chave = 'ia_14_a_17'),
                     'a chave ia_14_a_17 não liga pela tela Chaves (só por SQL, no PR da segurança infantil)';
  UPDATE toada.admin_chaves SET ligada = true WHERE chave = 'ia_14_a_17';
  n := n + 1; ASSERT (toada.pode_ir_a_ia(lia) ->> 'ok')::boolean, '14 a 17 com tudo dado e a chave ligada: a Dani abre';
  UPDATE toada.admin_chaves SET ligada = false WHERE chave = 'ia_14_a_17';

  RAISE NOTICE 'ok: % conferências da IA no jeito da Anthropic', n;
END $$;
