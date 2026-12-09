-- testes/sql/ia_fora_do_brasil.sql — O teste da porta da IA (sql/019 e sql/020, DEC-167, DEC-172, DEC-173).
--
-- O que é: pessoas inventadas, numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com ROLLBACK).
--   Cada ASSERT confere o que a toada.pode_ir_a_ia devolve. Se um falhar, o teste para com a mensagem.
-- Nenhum dado de pessoa real: e-mails @exemplo.test, nomes da Ana e do Lucas (jornadas.md).

-- Sem o gatilho do pedido aceito (as pessoas inventadas não têm pedido); o resto, as chaves e os CHECK, valem.
-- Dentro da transação que o testar_sql.mjs volta atrás no fim.
ALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;
-- Este teste confere as autorizações; a chave da segurança infantil de 14 a 17 (sql/030, Q-250) fica ligada aqui e é
-- conferida no testes/sql/ia_claude.sql.
UPDATE toada.admin_chaves SET ligada = true WHERE chave = 'ia_14_a_17';

DO $$
DECLARE
  ana   uuid := gen_random_uuid();
  lucas uuid := gen_random_uuid();
  resp  uuid := gen_random_uuid();
  novo  uuid := gen_random_uuid();
  bia   uuid := gen_random_uuid();
  davi  uuid := gen_random_uuid();
  n     int := 0;
  r jsonb;
  m text;
BEGIN
  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado)
  VALUES (ana, 'ana@exemplo.test', 'Ana', ((now() AT TIME ZONE 'America/Sao_Paulo')::date - interval '32 years')::date, 'ativa'),
         (lucas, 'lucas@exemplo.test', 'Lucas', ((now() AT TIME ZONE 'America/Sao_Paulo')::date - interval '15 years')::date, 'ativa');

  -- 18 ou mais
  m := toada.pode_ir_a_ia(ana) ->> 'motivo';
  n := n + 1; ASSERT m = 'sem_saude', 'adulto sem nada: esperava sem_saude, veio ' || coalesce(m, 'ok');
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto) VALUES (ana, 'saude', true, 't1');
  m := toada.pode_ir_a_ia(ana) ->> 'motivo';
  n := n + 1; ASSERT m = 'sem_ia_fora_do_brasil', 'adulto só com a saúde: a Dani não pode receber nada (veio ' || coalesce(m, 'ok') || ')';
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, registrado_em) VALUES (ana, 'ia_fora_do_brasil', true, 't1', now() - interval '1 minute');
  n := n + 1; ASSERT (toada.pode_ir_a_ia(ana) ->> 'ok')::boolean, 'adulto com a saúde e a IA fora do Brasil: devia poder';
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto) VALUES (ana, 'ia_fora_do_brasil', false, 't1');
  m := toada.pode_ir_a_ia(ana) ->> 'motivo';
  n := n + 1; ASSERT m = 'sem_ia_fora_do_brasil', 'adulto que retirou a IA fora do Brasil: não pode (veio ' || coalesce(m, 'ok') || ')';
  UPDATE toada.pessoas SET estado = 'pausada' WHERE id = ana;
  n := n + 1; ASSERT NOT (toada.pode_ir_a_ia(ana) ->> 'ok')::boolean, 'conta pausada: não pode';

  -- 14 a 17
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, registrado_em)
  VALUES (lucas, 'saude', true, 't1', now() - interval '1 hour'), (lucas, 'ia_fora_do_brasil', true, 't1', now() - interval '1 hour');
  m := toada.pode_ir_a_ia(lucas) ->> 'motivo';
  n := n + 1; ASSERT m = 'sem_responsavel', '14 a 17 sem vínculo: não pode, mesmo com a própria autorização (veio ' || coalesce(m, 'ok') || ')';
  INSERT INTO toada.responsaveis (id, email) VALUES (resp, 'mae@exemplo.test'), (novo, 'pai@exemplo.test');
  INSERT INTO toada.vinculos (adolescente_id, email_convidado, responsavel_id, estado, confirmado_em)
  VALUES (lucas, 'mae@exemplo.test', resp, 'confirmado', now() - interval '30 minutes');
  m := toada.pode_ir_a_ia(lucas) ->> 'motivo';
  n := n + 1; ASSERT m = 'sem_ia_fora_do_brasil_responsavel', '14 a 17 com o vínculo, sem a autorização do responsável: não pode (veio ' || coalesce(m, 'ok') || ')';
  -- Só a do responsável, sem a do adolescente: não pode (a do responsável não conta como a dele).
  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado)
  VALUES (bia, 'bia@exemplo.test', 'Bia', ((now() AT TIME ZONE 'America/Sao_Paulo')::date - interval '16 years')::date, 'ativa'),
         (davi, 'davi@exemplo.test', 'Davi', ((now() AT TIME ZONE 'America/Sao_Paulo')::date - interval '13 years')::date, 'ativa');
  INSERT INTO toada.vinculos (adolescente_id, email_convidado, responsavel_id, estado, confirmado_em)
  VALUES (bia, 'mae@exemplo.test', resp, 'confirmado', now() - interval '30 minutes');
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, responsavel_id, registrado_em)
  VALUES (bia, 'saude', true, 't1', 'pessoa', NULL, now() - interval '40 minutes'),
         (bia, 'ia_fora_do_brasil', true, 't1', 'responsavel', resp, now() - interval '20 minutes');
  m := toada.pode_ir_a_ia(bia) ->> 'motivo';
  n := n + 1; ASSERT m = 'sem_ia_fora_do_brasil', '14 a 17 só com a do responsável: não pode (veio ' || coalesce(m, 'ok') || ')';
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, registrado_em) VALUES (bia, 'ia_fora_do_brasil', true, 't1', now() - interval '15 minutes');
  m := toada.pode_ir_a_ia(bia) ->> 'motivo';
  n := n + 1; ASSERT m IS NULL AND (toada.pode_ir_a_ia(bia) ->> 'ok')::boolean, '14 a 17 com as duas: devia poder (veio ' || coalesce(m, 'ok') || ')';
  n := n + 1; ASSERT toada.exigir_ia(bia), 'o portão devia deixar quem tem de 14 a 17 com as duas autorizações (DEC-173)';
  -- A autorização dada por outro responsável, não o do vínculo, não conta.
  UPDATE toada.consentimentos SET responsavel_id = novo WHERE pessoa_id = bia AND por = 'responsavel';
  m := toada.pode_ir_a_ia(bia) ->> 'motivo';
  n := n + 1; ASSERT m = 'sem_ia_fora_do_brasil_responsavel', '14 a 17, autorização de quem não é o responsável do vínculo: não pode (veio ' || coalesce(m, 'ok') || ')';
  UPDATE toada.consentimentos SET responsavel_id = resp WHERE pessoa_id = bia AND por = 'responsavel';
  -- Com as duas e a saúde retirada: não pode.
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, registrado_em) VALUES (bia, 'saude', false, 't1', now() - interval '5 minutes');
  m := toada.pode_ir_a_ia(bia) ->> 'motivo';
  n := n + 1; ASSERT m = 'sem_saude', '14 a 17 com as duas e a saúde retirada: não pode (veio ' || coalesce(m, 'ok') || ')';
  -- Vínculo encerrado, sem vínculo novo (a conta ainda ativa): não pode.
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, registrado_em) VALUES (bia, 'saude', true, 't1', now() - interval '4 minutes');
  UPDATE toada.vinculos SET estado = 'encerrado', encerrado_em = now() - interval '3 minutes' WHERE adolescente_id = bia;
  m := toada.pode_ir_a_ia(bia) ->> 'motivo';
  n := n + 1; ASSERT m = 'sem_responsavel', '14 a 17 com o vínculo encerrado: não pode (veio ' || coalesce(m, 'ok') || ')';
  -- Fez 18: o responsável deixa de ser exigido; vale a autorização dele mesmo.
  UPDATE toada.pessoas SET data_nascimento = ((now() AT TIME ZONE 'America/Sao_Paulo')::date - interval '18 years')::date WHERE id = bia;
  n := n + 1; ASSERT (toada.pode_ir_a_ia(bia) ->> 'ok')::boolean, 'fez 18 com a própria autorização: devia poder';
  -- Menos de 14, com tudo dado: nunca.
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto) VALUES (davi, 'saude', true, 't1'), (davi, 'ia_fora_do_brasil', true, 't1');
  m := toada.pode_ir_a_ia(davi) ->> 'motivo';
  n := n + 1; ASSERT m = 'menos_de_14', 'menos de 14: nunca (veio ' || coalesce(m, 'ok') || ')';
  -- Conta sendo excluída: não pode.
  UPDATE toada.pessoas SET estado = 'excluindo' WHERE id = bia;
  m := toada.pode_ir_a_ia(bia) ->> 'motivo';
  n := n + 1; ASSERT m = 'conta_excluindo', 'conta sendo excluída: não pode (veio ' || coalesce(m, 'ok') || ')';

  -- A autorização do adolescente dada "por responsável" não conta como a dele, e vice-versa.
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, responsavel_id, registrado_em)
  VALUES (lucas, 'ia_fora_do_brasil', true, 't1', 'responsavel', resp, now() - interval '20 minutes');
  m := toada.pode_ir_a_ia(lucas) ->> 'motivo';
  n := n + 1; ASSERT m IS NULL AND (toada.pode_ir_a_ia(lucas) ->> 'ok')::boolean, '14 a 17 com as duas autorizações: devia poder (DEC-173; veio ' || coalesce(m, 'ok') || ')';
  -- O adolescente retira a dele: para, mesmo com a do responsável.
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, registrado_em) VALUES (lucas, 'ia_fora_do_brasil', false, 't1', now() - interval '10 minutes');
  m := toada.pode_ir_a_ia(lucas) ->> 'motivo';
  n := n + 1; ASSERT m = 'sem_ia_fora_do_brasil', '14 a 17, o adolescente retirou: não pode (veio ' || coalesce(m, 'ok') || ')';
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, registrado_em) VALUES (lucas, 'ia_fora_do_brasil', true, 't1', now() - interval '9 minutes');
  m := toada.pode_ir_a_ia(lucas) ->> 'motivo';
  n := n + 1; ASSERT m IS NULL AND (toada.pode_ir_a_ia(lucas) ->> 'ok')::boolean, '14 a 17, o adolescente deu de novo: devia poder (veio ' || coalesce(m, 'ok') || ')';
  -- O responsável retira a dele.
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, responsavel_id, registrado_em)
  VALUES (lucas, 'ia_fora_do_brasil', false, 't1', 'responsavel', resp, now() - interval '8 minutes');
  m := toada.pode_ir_a_ia(lucas) ->> 'motivo';
  n := n + 1; ASSERT m = 'sem_ia_fora_do_brasil_responsavel', '14 a 17, o responsável retirou: não pode (veio ' || coalesce(m, 'ok') || ')';
  -- Responsável novo: a autorização de antes do vínculo novo não vale.
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, responsavel_id, registrado_em)
  VALUES (lucas, 'ia_fora_do_brasil', true, 't1', 'responsavel', resp, now() - interval '7 minutes');
  UPDATE toada.vinculos SET estado = 'encerrado', encerrado_em = now() - interval '6 minutes' WHERE adolescente_id = lucas;
  INSERT INTO toada.vinculos (adolescente_id, email_convidado, responsavel_id, estado, confirmado_em)
  VALUES (lucas, 'pai@exemplo.test', novo, 'confirmado', now() - interval '5 minutes');
  m := toada.pode_ir_a_ia(lucas) ->> 'motivo';
  n := n + 1; ASSERT m = 'sem_ia_fora_do_brasil_responsavel', '14 a 17, responsável novo sem autorizar: não pode (veio ' || coalesce(m, 'ok') || ')';
  -- A conta esperando o responsável não recebe nada.
  UPDATE toada.pessoas SET estado = 'aguardando_responsavel' WHERE id = lucas;
  m := toada.pode_ir_a_ia(lucas) ->> 'motivo';
  n := n + 1; ASSERT m = 'conta_aguardando_responsavel', '14 a 17 aguardando o responsável: não pode (veio ' || coalesce(m, 'ok') || ')';
  -- Ninguém
  n := n + 1; ASSERT toada.pode_ir_a_ia(gen_random_uuid()) ->> 'motivo' = 'sem_pessoa', 'pessoa que não existe: não pode';
  -- O portão do workflow: com o "não", para com erro; com o "sim", deixa.
  BEGIN
    PERFORM toada.exigir_ia(lucas);
    RAISE EXCEPTION 'exigir_ia deixou passar uma conta aguardando o responsável';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM NOT LIKE 'ia_bloqueada: %' THEN RAISE; END IF;
  END;
  UPDATE toada.pessoas SET estado = 'ativa' WHERE id = ana;
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, registrado_em) VALUES (ana, 'ia_fora_do_brasil', true, 't2', now() + interval '1 second');
  n := n + 1; ASSERT toada.exigir_ia(ana), 'exigir_ia devia deixar o adulto com as duas autorizações';
  n := n + 1;
  RAISE NOTICE 'ok: a porta da IA passou nos % casos', n;
END $$;
