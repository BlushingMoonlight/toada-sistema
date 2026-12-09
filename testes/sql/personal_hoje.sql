-- testes/sql/personal_hoje.sql — O teste do Hoje no servidor (sql/025, DEC-181): a ordem do que espera a pessoa, as
-- metas sem calorias de 14 a 17, na gestação e com transtorno alimentar, o IMC por idade que nunca aparece, o motivo
-- sem o consentimento de saúde e a porta da Dani em cada caso.
--
-- O que é: pessoas inventadas, numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com ROLLBACK).
-- Nenhum dado de pessoa real: e-mails @exemplo.test, a Ana (32) e o Lucas (15) de jornadas.md, e a Bia e o Davi, inventados.

ALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;
-- As instruções da Dani publicadas (J8, sql/031): sem elas, a porta fica em_preparo (o teste personal_conversa.sql confere).
UPDATE toada.textos_fixos SET estado = 'publicada', publicado_em = now() WHERE chave = 'dani.instrucoes';

DO $$
DECLARE
  hoje  date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  ana   uuid := gen_random_uuid();
  lucas uuid := gen_random_uuid();
  bia   uuid := gen_random_uuid();
  davi  uuid := gen_random_uuid();
  mae   uuid := gen_random_uuid();
  n     int := 0;
  r jsonb;
  -- Uma chave de gasto ou de calorias em qualquer lugar da resposta; desde o sql/026, também o carboidrato, a gordura e
  -- a conta deles (DEC-182): sem calorias à vista, nem a chave sai.
  com_calorias constant text := '"(gasto|calorias|repouso|carboidrato|gordura|macros)"\s*:';
BEGIN
  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado, rotina_trabalho)
  VALUES (ana, 'ana@exemplo.test', 'Ana', (hoje - interval '32 years')::date, 'ativa', 'sentado'),
         (lucas, 'lucas@exemplo.test', 'Lucas', (hoje - interval '15 years')::date, 'ativa', 'sentado'),
         (bia, 'bia@exemplo.test', 'Bia', (hoje - interval '29 years')::date, 'ativa', 'sentado'),
         (davi, 'davi@exemplo.test', 'Davi', (hoje - interval '13 years')::date, 'ativa', 'sentado');
  INSERT INTO toada.corpo (pessoa_id, sexo_calculo, altura_cm)
  VALUES (ana, 'feminino', 168), (lucas, 'masculino', 172), (bia, 'feminino', 165);
  INSERT INTO toada.pesagens (pessoa_id, peso_kg, medido_em)
  VALUES (ana, 70, now() - interval '1 day'), (lucas, 58, now() - interval '1 day'), (bia, 64, now() - interval '1 day');
  INSERT INTO toada.saude (pessoa_id, dor_peito, tontura_desmaio, problema_coracao, pressao_sem_controle, medico_evitar, osso_articulacao,
                           outra_cronica, remedio_cronico, doenca_renal, diabetes_insulina, remedio_emagrecer, historico_ta, gestacao, liberacao_medica)
  VALUES (ana, false, false, false, false, false, false, false, false, false, 'nao', 'nao', 'nao', 'nao', NULL),
         (lucas, false, false, false, false, false, false, false, false, false, NULL, NULL, NULL, 'nao', NULL),
         (bia, false, false, false, false, false, false, false, false, false, 'nao', 'nao', 'nao', 'gravida', 'tem');
  INSERT INTO toada.objetivos (pessoa_id, objetivo, modalidades, local_treino, dias_treino)
  VALUES (ana, 'perder_gordura', ARRAY['musculacao'], 'academia_completa', 4),
         (lucas, 'ganhar_massa', ARRAY['musculacao'], 'academia_completa', 3),
         (bia, 'saude', ARRAY['caminhada'], NULL, 3);

  -- Sem conta, conta sendo excluída ou menos de 14: nada.
  n := n + 1; ASSERT toada.hoje(gen_random_uuid()) ->> 'motivo' = 'sem_conta', 'sem conta: recusa';
  n := n + 1; ASSERT toada.hoje(davi) ->> 'motivo' = 'sem_conta', 'menos de 14: recusa';

  -- A Ana sem o consentimento de saúde: as metas vêm com o motivo, e o alerta aparece mesmo assim (DEC-176).
  PERFORM toada.abrir_alerta(ana, 'dor_peito', 'pessoa');
  r := toada.hoje(ana);
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND r ->> 'estado' = 'ativa' AND r ->> 'faixa' = 'adulto', 'Ana: o Hoje; veio ' || r::text;
  n := n + 1; ASSERT r -> 'metas' ->> 'motivo' = 'sem_consentimento' AND NOT (r -> 'metas' ->> 'ok')::boolean, 'sem a saúde: as metas com o motivo; veio ' || (r -> 'metas')::text;
  n := n + 1; ASSERT r -> 'espera' -> 0 ->> 'tipo' = 'alerta_seguranca' AND r -> 'espera' -> 0 ->> 'motivo' = 'dor_peito'
                     AND r -> 'espera' -> 0 ->> 'chave_texto' = 'seguranca.7_1' AND r -> 'espera' -> 0 ->> 'texto' LIKE '%192%'
                     AND NOT (r -> 'espera' -> 0 ->> 'rascunho')::boolean, 'sem a saúde: o alerta de dor no peito aparece, com a 7.1 publicada; veio ' || (r -> 'espera')::text;
  n := n + 1; ASSERT (r -> 'ia' ->> 'aberta')::boolean = false AND r -> 'ia' ->> 'motivo' = 'sem_saude', 'ia: sem_saude; veio ' || (r -> 'ia')::text;
  -- O que ainda não existe vem vazio, sem esperar pela IA.
  n := n + 1; ASSERT r -> 'proposta' = 'null'::jsonb AND r -> 'mensagem_dia' = 'null'::jsonb AND r -> 'treino' = 'null'::jsonb
                     AND r -> 'consumo' = 'null'::jsonb AND r -> 'agua' = 'null'::jsonb AND r ? 'proposta' AND r ? 'mensagem_dia',
                     'proposta, mensagem do dia, treino, consumo e água vazios; veio ' || r::text;
  n := n + 1; ASSERT NOT (r ? 'pergunta_dia'), 'a pergunta do dia fica de fora (Q-227)';

  -- Com a saúde: as metas de hoje, as chaves da metas_do_dia, sem os limites.
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, registrado_em)
  VALUES (ana, 'saude', true, 't1', now() - interval '1 hour'), (lucas, 'saude', true, 't1', now() - interval '1 hour'),
         (bia, 'saude', true, 't1', now() - interval '1 hour');
  r := toada.hoje(ana);
  n := n + 1; ASSERT (r -> 'metas' ->> 'ok')::boolean AND (r -> 'metas' -> 'metas' ->> 'calorias')::int = 1429
                     AND (r -> 'metas' -> 'metas' ->> 'gasto')::int = 1715 AND (r -> 'metas' -> 'metas' ->> 'proteina')::int = 140,
                     'Ana: as metas da metas_do_dia (1429, 1715, 140); veio ' || (r -> 'metas')::text;
  n := n + 1; ASSERT NOT (r -> 'metas' ? 'limites') AND r -> 'metas' ? 'escolhidas' AND r -> 'metas' ? 'ultimas', 'as chaves da metas_do_dia, sem os limites';
  n := n + 1; ASSERT (SELECT count(*) FROM toada.metas_dia WHERE pessoa_id = ana AND dia = hoje) = 1, 'o Hoje grava o dia, como o 34';
  n := n + 1; ASSERT r -> 'ia' ->> 'motivo' = 'sem_ia_fora_do_brasil' AND NOT (r -> 'ia' ->> 'aberta')::boolean, 'ia: sem_ia_fora_do_brasil';
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, registrado_em) VALUES (ana, 'ia_fora_do_brasil', true, 't1', now() - interval '1 hour');
  r := toada.hoje(ana);
  n := n + 1; ASSERT (r -> 'ia' ->> 'aberta')::boolean AND r -> 'ia' -> 'motivo' = 'null'::jsonb, 'ia: aberta, sem motivo; veio ' || (r -> 'ia')::text;

  -- A ordem do que espera a pessoa: os alertas por gravidade, depois a conta pausada.
  PERFORM toada.abrir_alerta(ana, 'energia_baixa', 'regra', 7);
  PERFORM toada.abrir_alerta(ana, 'transtorno_alimentar', 'dani');
  PERFORM toada.abrir_alerta(ana, 'exame_critico', 'regra');
  PERFORM toada.abrir_alerta(ana, 'rabdomiolise', 'dani');
  PERFORM toada.abrir_alerta(ana, 'sofrimento', 'lista');
  r := toada.hoje(ana);
  n := n + 1; ASSERT (SELECT array_agg(e ->> 'motivo' ORDER BY i) FROM jsonb_array_elements(r -> 'espera') WITH ORDINALITY AS x (e, i))
                     = ARRAY['sofrimento', 'dor_peito', 'rabdomiolise', 'exame_critico', 'transtorno_alimentar', 'energia_baixa'],
                     'a ordem dos alertas; veio ' || (r -> 'espera')::text;
  n := n + 1; ASSERT (SELECT array_agg(e ->> 'chave_texto' ORDER BY i) FROM jsonb_array_elements(r -> 'espera') WITH ORDINALITY AS x (e, i))
                     = ARRAY['seguranca.7_5', 'seguranca.7_1', 'seguranca.7_15', 'ia.9_2', 'seguranca.7_4', 'ia.9_6'], 'o texto fixo de cada alerta';
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM jsonb_array_elements(r -> 'espera') e WHERE e ->> 'texto' IS NULL OR e -> 'rascunho' IS NULL OR e -> 'versao' IS NULL),
                     'cada alerta com o texto, a versão e o rascunho';
  n := n + 1; ASSERT (r -> 'espera' -> 1 ->> 'rascunho')::boolean = false AND (r -> 'espera' -> 0 ->> 'rascunho')::boolean = false
                     AND (r -> 'espera' -> 3 ->> 'rascunho')::boolean,
                     'a 7.1 e a 7.5 publicadas (sql/040, DEC-215); a 9.2 em rascunho (Q-224)';
  n := n + 1; ASSERT (r -> 'espera' -> 5 ->> 'pode_encerrar')::boolean AND r -> 'espera' -> 5 -> 'sai_em' <> 'null'::jsonb, 'a energia baixa: "Já fui atendido" e o prazo';
  -- Com o transtorno alimentar, as calorias e o gasto saem das metas (as chaves, não só o número).
  n := n + 1; ASSERT (r -> 'metas' ->> 'ok')::boolean AND (r -> 'metas')::text !~ com_calorias AND r -> 'metas' -> 'metas' ? 'proteina',
                     'transtorno alimentar: sem chave de calorias nem de gasto; veio ' || (r -> 'metas')::text;

  UPDATE toada.pessoas SET estado = 'pausada', pausada_em = now(), pausa_motivo = 'motivo-de-teste-interno' WHERE id = ana;
  r := toada.hoje(ana);
  n := n + 1; ASSERT r ->> 'estado' = 'pausada' AND jsonb_array_length(r -> 'espera') = 7
                     AND r -> 'espera' -> 6 ->> 'tipo' = 'conta_pausada' AND r -> 'espera' -> 0 ->> 'motivo' = 'sofrimento',
                     'pausada: os alertas antes, depois a conta pausada; veio ' || (r -> 'espera')::text;
  n := n + 1; ASSERT strpos(r::text, 'motivo-de-teste-interno') = 0, 'o motivo da pausa nunca vai à pessoa';
  n := n + 1; ASSERT (r -> 'metas' ->> 'so_ver')::boolean AND r -> 'metas' ->> 'dia' = hoje::text
                     AND (r -> 'metas' -> 'metas' ->> 'proteina')::int IS NOT NULL AND (r -> 'metas')::text !~ com_calorias,
                     'pausada: o último dia calculado, só para ver, sem calorias com o alerta; veio ' || (r -> 'metas')::text;
  n := n + 1; ASSERT r -> 'ia' ->> 'motivo' = 'conta_pausada' AND NOT (r -> 'ia' ->> 'aberta')::boolean, 'ia: conta_pausada';
  -- Sem alerta, a conta pausada vem primeiro.
  UPDATE toada.alertas_seguranca SET encerrado_em = now(), encerrado_como = 'atendido' WHERE pessoa_id = ana AND encerrado_em IS NULL;
  r := toada.hoje(ana);
  n := n + 1; ASSERT jsonb_array_length(r -> 'espera') = 1 AND r -> 'espera' -> 0 ->> 'tipo' = 'conta_pausada', 'pausada sem alerta: a conta pausada';
  n := n + 1; ASSERT (SELECT count(*) FROM toada.metas_dia WHERE pessoa_id = ana) = 1 AND r -> 'metas' ? 'metas', 'pausada: não calcula de novo, só mostra';
  UPDATE toada.pessoas SET estado = 'ativa', pausada_em = NULL, pausa_motivo = NULL WHERE id = ana;
  n := n + 1; ASSERT jsonb_array_length(toada.hoje(ana) -> 'espera') = 0, 'ativa e sem alerta: nada espera';

  -- De 14 a 17: nenhuma chave de calorias ou gasto, e o IMC por idade nunca aparece.
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, registrado_em) VALUES (lucas, 'ia_fora_do_brasil', true, 't1', now() - interval '1 hour');
  r := toada.hoje(lucas);
  n := n + 1; ASSERT r ->> 'faixa' = '14_17' AND (r -> 'metas' ->> 'ok')::boolean AND r::text !~ com_calorias,
                     '14 a 17: nenhuma chave de calorias ou gasto; veio ' || r::text;
  n := n + 1; ASSERT r -> 'metas' -> 'metas' ? 'proteina' AND r -> 'metas' -> 'metas' ? 'agua' AND r -> 'metas' -> 'metas' ? 'refeicoes',
                     '14 a 17: proteína, água e refeições';
  PERFORM toada.abrir_alerta(lucas, 'imc_idade', 'regra', 30);
  r := toada.hoje(lucas);
  n := n + 1; ASSERT jsonb_array_length(r -> 'espera') = 0 AND strpos(r::text, 'imc') = 0 AND strpos(r::text, '9_8') = 0,
                     '14 a 17: o IMC por idade nunca aparece; veio ' || r::text;
  PERFORM toada.abrir_alerta(lucas, 'energia_baixa', 'regra', 7);
  r := toada.hoje(lucas);
  n := n + 1; ASSERT r -> 'espera' -> 0 ->> 'texto' = toada.texto_fixo('ia.9_6', '14_17') ->> 'texto'
                     AND toada.texto_fixo('ia.9_6', '14_17') ->> 'faixa' = '14_17' AND jsonb_array_length(r -> 'espera') = 1,
                     '14 a 17: o texto da faixa; veio ' || (r -> 'espera')::text;
  -- A porta da Dani de 14 a 17.
  n := n + 1; ASSERT r -> 'ia' ->> 'motivo' = 'sem_responsavel', 'ia: sem_responsavel; veio ' || (r -> 'ia')::text;
  INSERT INTO toada.responsaveis (id, email) VALUES (mae, 'mae@exemplo.test');
  INSERT INTO toada.vinculos (adolescente_id, email_convidado, responsavel_id, estado, confirmado_em)
  VALUES (lucas, 'mae@exemplo.test', mae, 'confirmado', now() - interval '30 minutes');
  n := n + 1; ASSERT toada.hoje(lucas) -> 'ia' ->> 'motivo' = 'sem_ia_fora_do_brasil_responsavel', 'ia: sem_ia_fora_do_brasil_responsavel';
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, responsavel_id, registrado_em)
  VALUES (lucas, 'ia_fora_do_brasil', true, 't1', 'responsavel', mae, now() - interval '20 minutes');
  n := n + 1; ASSERT toada.hoje(lucas) -> 'ia' ->> 'motivo' = 'aguardando_seguranca_infantil', 'ia: 14 a 17 com as duas, fechada até a segurança infantil (sql/030, Q-250)';
  UPDATE toada.admin_chaves SET ligada = true WHERE chave = 'ia_14_a_17';
  n := n + 1; ASSERT (toada.hoje(lucas) -> 'ia' ->> 'aberta')::boolean, 'ia: 14 a 17 com as duas autorizações e a chave ligada, aberta';
  -- Esperando o responsável: o Hoje explica, as metas ficam no aparelho e a Dani fecha.
  UPDATE toada.pessoas SET estado = 'aguardando_responsavel' WHERE id = lucas;
  r := toada.hoje(lucas);
  n := n + 1; ASSERT r -> 'espera' -> -1 ->> 'tipo' = 'aguardando_responsavel' AND r -> 'espera' -> 0 ->> 'motivo' = 'energia_baixa',
                     'aguardando o responsável: o alerta, depois a explicação; veio ' || (r -> 'espera')::text;
  n := n + 1; ASSERT r -> 'metas' ->> 'motivo' = 'aguardando_responsavel', 'aguardando o responsável: as metas do aparelho';
  n := n + 1; ASSERT r -> 'ia' ->> 'motivo' = 'conta_aguardando_responsavel', 'ia: conta_aguardando_responsavel';

  -- Na gestação, sem meta de calorias (DEC-054).
  r := toada.hoje(bia);
  n := n + 1; ASSERT (r -> 'metas' ->> 'ok')::boolean AND (r -> 'metas')::text !~ com_calorias AND r -> 'metas' -> 'metas' ? 'proteina',
                     'gestação: sem meta de calorias; veio ' || (r -> 'metas')::text;
  n := n + 1; ASSERT (r -> 'metas' -> 'sem_meta' ->> 'gestacao')::boolean, 'gestação: marcada';

  RAISE NOTICE 'ok: % conferências do Hoje', n;
END $$;
