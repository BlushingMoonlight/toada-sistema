-- testes/sql/ia_fora_do_brasil.sql — O teste da porta da IA (sql/019, DEC-167, DEC-172).
--
-- O que é: pessoas inventadas, numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com ROLLBACK).
--   Cada ASSERT confere o que a toada.pode_ir_a_ia devolve. Se um falhar, o teste para com a mensagem.
-- Nenhum dado de pessoa real: e-mails @exemplo.test, nomes da Ana e do Lucas (jornadas.md).

-- Sem os gatilhos (o pedido aceito e o resto não importam aqui).
SET LOCAL session_replication_role = replica;

DO $$
DECLARE
  ana   uuid := gen_random_uuid();
  lucas uuid := gen_random_uuid();
  resp  uuid := gen_random_uuid();
  novo  uuid := gen_random_uuid();
  r jsonb;
  m text;
BEGIN
  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado)
  VALUES (ana, 'ana@exemplo.test', 'Ana', (current_date - interval '32 years')::date, 'ativa'),
         (lucas, 'lucas@exemplo.test', 'Lucas', (current_date - interval '15 years')::date, 'ativa');

  -- 18 ou mais
  m := toada.pode_ir_a_ia(ana) ->> 'motivo';
  ASSERT m = 'sem_saude', 'adulto sem nada: esperava sem_saude, veio ' || coalesce(m, 'ok');
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto) VALUES (ana, 'saude', true, 't1');
  m := toada.pode_ir_a_ia(ana) ->> 'motivo';
  ASSERT m = 'sem_ia_fora_do_brasil', 'adulto só com a saúde: a Dani não pode receber nada (veio ' || coalesce(m, 'ok') || ')';
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, registrado_em) VALUES (ana, 'ia_fora_do_brasil', true, 't1', now() - interval '1 minute');
  ASSERT (toada.pode_ir_a_ia(ana) ->> 'ok')::boolean, 'adulto com a saúde e a IA fora do Brasil: devia poder';
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto) VALUES (ana, 'ia_fora_do_brasil', false, 't1');
  m := toada.pode_ir_a_ia(ana) ->> 'motivo';
  ASSERT m = 'sem_ia_fora_do_brasil', 'adulto que retirou a IA fora do Brasil: não pode (veio ' || coalesce(m, 'ok') || ')';
  UPDATE toada.pessoas SET estado = 'pausada' WHERE id = ana;
  ASSERT NOT (toada.pode_ir_a_ia(ana) ->> 'ok')::boolean, 'conta pausada: não pode';

  -- 14 a 17
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, registrado_em)
  VALUES (lucas, 'saude', true, 't1', now() - interval '1 hour'), (lucas, 'ia_fora_do_brasil', true, 't1', now() - interval '1 hour');
  m := toada.pode_ir_a_ia(lucas) ->> 'motivo';
  ASSERT m = 'sem_responsavel', '14 a 17 sem vínculo: não pode, mesmo com a própria autorização (veio ' || coalesce(m, 'ok') || ')';
  INSERT INTO toada.responsaveis (id, email) VALUES (resp, 'mae@exemplo.test'), (novo, 'pai@exemplo.test');
  INSERT INTO toada.vinculos (adolescente_id, email_convidado, responsavel_id, estado, confirmado_em)
  VALUES (lucas, 'mae@exemplo.test', resp, 'confirmado', now() - interval '30 minutes');
  m := toada.pode_ir_a_ia(lucas) ->> 'motivo';
  ASSERT m = 'sem_ia_fora_do_brasil_responsavel', '14 a 17 com o vínculo, sem a autorização do responsável: não pode (veio ' || coalesce(m, 'ok') || ')';
  -- A autorização do adolescente dada "por responsável" não conta como a dele, e vice-versa.
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, responsavel_id, registrado_em)
  VALUES (lucas, 'ia_fora_do_brasil', true, 't1', 'responsavel', resp, now() - interval '20 minutes');
  ASSERT (toada.pode_ir_a_ia(lucas) ->> 'ok')::boolean, '14 a 17 com as duas autorizações: devia poder';
  -- O adolescente retira a dele: para, mesmo com a do responsável.
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, registrado_em) VALUES (lucas, 'ia_fora_do_brasil', false, 't1', now() - interval '10 minutes');
  m := toada.pode_ir_a_ia(lucas) ->> 'motivo';
  ASSERT m = 'sem_ia_fora_do_brasil', '14 a 17, o adolescente retirou: não pode (veio ' || coalesce(m, 'ok') || ')';
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, registrado_em) VALUES (lucas, 'ia_fora_do_brasil', true, 't1', now() - interval '9 minutes');
  ASSERT (toada.pode_ir_a_ia(lucas) ->> 'ok')::boolean, '14 a 17, o adolescente deu de novo: devia poder';
  -- O responsável retira a dele.
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, responsavel_id, registrado_em)
  VALUES (lucas, 'ia_fora_do_brasil', false, 't1', 'responsavel', resp, now() - interval '8 minutes');
  m := toada.pode_ir_a_ia(lucas) ->> 'motivo';
  ASSERT m = 'sem_ia_fora_do_brasil_responsavel', '14 a 17, o responsável retirou: não pode (veio ' || coalesce(m, 'ok') || ')';
  -- Responsável novo: a autorização de antes do vínculo novo não vale.
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, responsavel_id, registrado_em)
  VALUES (lucas, 'ia_fora_do_brasil', true, 't1', 'responsavel', resp, now() - interval '7 minutes');
  UPDATE toada.vinculos SET estado = 'encerrado', encerrado_em = now() - interval '6 minutes' WHERE adolescente_id = lucas;
  INSERT INTO toada.vinculos (adolescente_id, email_convidado, responsavel_id, estado, confirmado_em)
  VALUES (lucas, 'pai@exemplo.test', novo, 'confirmado', now() - interval '5 minutes');
  m := toada.pode_ir_a_ia(lucas) ->> 'motivo';
  ASSERT m = 'sem_ia_fora_do_brasil_responsavel', '14 a 17, responsável novo sem autorizar: não pode (veio ' || coalesce(m, 'ok') || ')';
  -- A conta esperando o responsável não recebe nada.
  UPDATE toada.pessoas SET estado = 'aguardando_responsavel' WHERE id = lucas;
  m := toada.pode_ir_a_ia(lucas) ->> 'motivo';
  ASSERT m = 'conta_aguardando_responsavel', '14 a 17 aguardando o responsável: não pode (veio ' || coalesce(m, 'ok') || ')';
  -- Ninguém
  ASSERT toada.pode_ir_a_ia(gen_random_uuid()) ->> 'motivo' = 'sem_pessoa', 'pessoa que não existe: não pode';
  -- O portão do workflow: com o "não", para com erro; com o "sim", deixa.
  BEGIN
    PERFORM toada.exigir_ia(lucas);
    RAISE EXCEPTION 'exigir_ia deixou passar uma conta aguardando o responsável';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM NOT LIKE 'ia_bloqueada: %' THEN RAISE; END IF;
  END;
  UPDATE toada.pessoas SET estado = 'ativa' WHERE id = ana;
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, registrado_em) VALUES (ana, 'ia_fora_do_brasil', true, 't2', now() + interval '1 second');
  ASSERT toada.exigir_ia(ana), 'exigir_ia devia deixar o adulto com as duas autorizações';
  RAISE NOTICE 'ok: a porta da IA passou nos 17 casos';
END $$;
