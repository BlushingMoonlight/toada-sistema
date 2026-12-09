-- testes/sql/publicar_instrucoes_adulto.sql — O teste do sql/036 (DEC-197): as instruções de adulto da Dani e do resumo
-- publicadas, com o registro de quem aprovou, valendo sem ensaio; as de 14 a 17 e as da foto seguem em rascunho; rodar
-- de novo não faz nada; com o rascunho mudado, o arquivo falha e nada é publicado.
--
-- O que é: numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com ROLLBACK). O arquivo sql/036 é lido
-- de novo (pelo psql, da raiz do repositório) para rodar outra vez. Sem pessoa nenhuma.

DO $$
DECLARE
  n int := 0;
  k text;
  i jsonb;
BEGIN
  FOREACH k IN ARRAY ARRAY['dani.instrucoes', 'dani.resumo'] LOOP
    n := n + 1; ASSERT (SELECT count(*) FROM toada.textos_fixos WHERE chave = k AND faixa = 'adulto' AND estado = 'publicada') = 1, k || ': a de adulto publicada uma vez';
    n := n + 1; ASSERT (SELECT count(*) FROM toada.textos_fixos WHERE chave = k AND faixa = 'adulto' AND estado = 'rascunho') = 0, k || ': sem rascunho de adulto sobrando';
    n := n + 1; ASSERT (SELECT publicado_em IS NOT NULL FROM toada.textos_fixos WHERE chave = k AND faixa = 'adulto' AND estado = 'publicada'), k || ': com a data da publicação';
    n := n + 1; ASSERT (SELECT count(*) FROM toada.textos_fixos WHERE chave = k AND faixa = '14_17' AND estado = 'rascunho') = 1
                   AND NOT EXISTS (SELECT 1 FROM toada.textos_fixos WHERE chave = k AND faixa = '14_17' AND estado = 'publicada'), k || ': a de 14 a 17 segue em rascunho';
    n := n + 1; ASSERT toada.instrucoes_dani(k, '14_17') IS NULL, k || ': de 14 a 17, nada publicado vale';
    n := n + 1; ASSERT (SELECT count(*) FROM toada.admin_registro WHERE evento = 'texto_publicado' AND detalhe ->> 'chave' = k
                          AND detalhe ->> 'faixa' = 'adulto' AND detalhe ->> 'aprovado_por' = 'Jean' AND detalhe ->> 'aprovado_em' = '2026-12-09'
                          AND detalhe ->> 'por' = 'sql/036 (DEC-197)') = 1, k || ': o registro da aprovação, uma vez';
  END LOOP;
  -- Sem ensaio, vale a publicada: o texto aprovado (o do sql/031 com a troca do sql/035).
  i := toada.instrucoes_dani('dani.instrucoes', 'adulto');
  n := n + 1; ASSERT i IS NOT NULL AND NOT (i ->> 'rascunho')::boolean, 'adulto: a publicada vale; veio ' || coalesce(left(i::text, 120), 'nada');
  n := n + 1; ASSERT md5(i ->> 'texto') = '557e0ba30d0dbc320bf07452fd660cd0', 'adulto: o texto aprovado';
  n := n + 1; ASSERT i ->> 'texto' LIKE '%campo ve_calorias do bloco <pessoa> é false (na gestação%', 'adulto: com a regra das calorias do sql/035';
  i := toada.instrucoes_dani('dani.resumo', 'adulto');
  n := n + 1; ASSERT i IS NOT NULL AND NOT (i ->> 'rascunho')::boolean AND md5(i ->> 'texto') = 'c573e1516da2fb65bec2fc86010135d1', 'resumo de adulto: o publicado';
  -- O ensaio de adulto, sem rascunho, lê a publicada.
  n := n + 1; ASSERT md5(toada.instrucoes_dani('dani.instrucoes', 'adulto', true) ->> 'texto') = '557e0ba30d0dbc320bf07452fd660cd0', 'o ensaio de adulto lê a publicada';
  -- A foto fica para o passo 8.
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.textos_fixos WHERE chave = 'foto.instrucoes' AND estado = 'publicada'), 'as instruções da foto seguem em rascunho';
  RAISE NOTICE 'ok: % conferências da publicação das instruções de adulto', n;
END $$;

-- De 14 a 17, com tudo dado e a chave ia_14_a_17 ligada, a Dani segue em preparo: a de adulto não vale para ele.
ALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;
UPDATE toada.admin_chaves SET ligada = true WHERE chave = 'ia_14_a_17';

DO $$
DECLARE
  hoje  date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  lucas uuid := gen_random_uuid();
  mae   uuid := gen_random_uuid();
  n     int := 0;
  i     int;
  r     jsonb;
BEGIN
  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado, rotina_trabalho)
  VALUES (lucas, 'lucas@exemplo.test', 'Lucas', (hoje - interval '15 years')::date, 'ativa', 'sentado');
  INSERT INTO toada.corpo (pessoa_id, sexo_calculo, altura_cm) VALUES (lucas, 'masculino', 172);
  INSERT INTO toada.pesagens (pessoa_id, peso_kg, medido_em) VALUES (lucas, 58, now() - interval '1 day');
  INSERT INTO toada.saude (pessoa_id, dor_peito, tontura_desmaio, problema_coracao, pressao_sem_controle, medico_evitar, osso_articulacao,
                           outra_cronica, remedio_cronico, doenca_renal, diabetes_insulina, remedio_emagrecer, historico_ta, gestacao, liberacao_medica)
  VALUES (lucas, false, false, false, false, false, false, false, false, false, NULL, NULL, NULL, 'nao', NULL);
  INSERT INTO toada.objetivos (pessoa_id, objetivo, modalidades, local_treino, dias_treino)
  VALUES (lucas, 'ganhar_massa', ARRAY['musculacao'], 'academia_completa', 3);
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, registrado_em)
  SELECT lucas, t, true, 't1', now() - interval '1 hour' FROM unnest(ARRAY['saude', 'ia_fora_do_brasil']) t;
  INSERT INTO toada.responsaveis (id, email) VALUES (mae, 'mae@exemplo.test');
  INSERT INTO toada.vinculos (adolescente_id, email_convidado, responsavel_id, estado, confirmado_em)
  VALUES (lucas, 'mae@exemplo.test', mae, 'confirmado', now() - interval '30 minutes');
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, responsavel_id, registrado_em)
  VALUES (lucas, 'ia_fora_do_brasil', true, 't1', 'responsavel', mae, now() - interval '20 minutes');

  r := toada.pode_ir_a_ia(lucas);
  n := n + 1; ASSERT (r ->> 'ok')::boolean, '14 a 17 com tudo dado: a porta da IA deixa; veio ' || r::text;
  r := toada.porta_dani(lucas);
  n := n + 1; ASSERT NOT (r ->> 'aberta')::boolean AND r ->> 'motivo' = 'em_preparo' AND r ->> 'faixa' = '14_17', '14 a 17: a Dani em preparo; veio ' || r::text;
  r := toada.pedido_dani(lucas, '{"texto": "Oi"}', '{}');
  n := n + 1; ASSERT NOT (r ->> 'ok')::boolean AND r ->> 'motivo' = 'em_preparo', '14 a 17: o pedido da conversa não sai; veio ' || r::text;
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.mensagens WHERE pessoa_id = lucas), '14 a 17: nenhuma mensagem gravada';
  FOR i IN 1..20 LOOP
    INSERT INTO toada.mensagens (pessoa_id, papel, texto, origem)
    VALUES (lucas, CASE WHEN i % 2 = 1 THEN 'pessoa' ELSE 'dani' END, 'mensagem ' || i, CASE WHEN i % 2 = 1 THEN 'pessoa' ELSE 'ia' END);
  END LOOP;
  n := n + 1; ASSERT toada.precisa_resumo(lucas), '14 a 17: 20 mensagens, precisaria do resumo';
  r := toada.pedido_resumo(lucas);
  n := n + 1; ASSERT NOT (r ->> 'ok')::boolean AND r ->> 'motivo' = 'em_preparo', '14 a 17: o pedido do resumo não sai; veio ' || r::text;
  RAISE NOTICE 'ok: % conferências de 14 a 17 em preparo com a de adulto publicada', n;
END $$;

-- O sql/036 de novo, lido do arquivo.
\set sql036 `cat sql/036_publicar_instrucoes_adulto.sql`
SELECT set_config('teste.sql036', :'sql036', true) AS sql036 \gset

DO $$
DECLARE
  n int := 0;
BEGIN
  -- Rodar de novo não faz nada.
  EXECUTE current_setting('teste.sql036');
  n := n + 1; ASSERT (SELECT count(*) FROM toada.textos_fixos WHERE chave IN ('dani.instrucoes', 'dani.resumo') AND faixa = 'adulto' AND estado = 'publicada') = 2, 'de novo: as mesmas duas publicadas';
  n := n + 1; ASSERT (SELECT count(*) FROM toada.admin_registro WHERE detalhe ->> 'por' = 'sql/036 (DEC-197)') = 2, 'de novo: nenhum registro a mais';

  -- Com o rascunho mudado depois da aprovação, o arquivo falha e nada é publicado.
  UPDATE toada.textos_fixos SET estado = 'rascunho', publicado_em = NULL, texto = texto || E'\n- Uma linha que o Jean não aprovou.'
   WHERE chave = 'dani.instrucoes' AND faixa = 'adulto';
  BEGIN
    EXECUTE current_setting('teste.sql036');
    RAISE EXCEPTION 'o sql/036 publicou um rascunho mudado';
  EXCEPTION WHEN raise_exception THEN
    n := n + 1; ASSERT SQLERRM LIKE 'publicar_instrucoes_adulto: o rascunho de dani.instrucoes de adulto mudou%', 'rascunho mudado: falha; veio ' || SQLERRM;
  END;
  n := n + 1; ASSERT toada.instrucoes_dani('dani.instrucoes', 'adulto') IS NULL, 'rascunho mudado: nada publicado';
  n := n + 1; ASSERT (SELECT count(*) FROM toada.admin_registro WHERE detalhe ->> 'por' = 'sql/036 (DEC-197)') = 2, 'rascunho mudado: nenhum registro a mais';

  -- Sem rascunho nem publicada de adulto, o arquivo também falha.
  DELETE FROM toada.textos_fixos WHERE chave = 'dani.instrucoes' AND faixa = 'adulto';
  BEGIN
    EXECUTE current_setting('teste.sql036');
    RAISE EXCEPTION 'o sql/036 passou sem rascunho';
  EXCEPTION WHEN raise_exception THEN
    n := n + 1; ASSERT SQLERRM LIKE 'publicar_instrucoes_adulto: dani.instrucoes de adulto sem rascunho%', 'sem rascunho: falha; veio ' || SQLERRM;
  END;
  RAISE NOTICE 'ok: % conferências do sql/036 rodando de novo', n;
END $$;
