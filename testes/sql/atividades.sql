-- testes/sql/atividades.sql — O teste da corrida, da caminhada e da bike (sql/039, DEC-250, DEC-251): registrar, mudar,
-- apagar e listar; o MET e o gasto; o maior treino dos últimos 30 dias; a semana do cardio com o limite 9 e o limite 14;
-- a corrida de hoje com o preparo; os 14 a 17 anos; a conta à espera do responsável; o alerta que para o treino.
--
-- O que é: pessoas inventadas, numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com ROLLBACK).
--   Nenhum dado de pessoa real: e-mails @exemplo.test, a Ana, a Camila e o Lucas de jornadas.md, e o Caio inventado.

ALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;

DO $$
DECLARE
  hoje   date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  seg    date := hoje - (extract(isodow FROM hoje)::integer - 1);
  ana    uuid := gen_random_uuid();   -- 32 anos, corrida do zero e musculação, 4 dias
  camila uuid := gen_random_uuid();   -- 29 anos, corrida de 10 a 21 km, 4 dias
  lucas  uuid := gen_random_uuid();   -- 15 anos, corrida de 5 a 10 km e bike
  caio   uuid := gen_random_uuid();   -- 15 anos, à espera do responsável
  n      int := 0;
  r      jsonb;
  s      jsonb;
  id1    uuid;
BEGIN
  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado, rotina_trabalho)
  VALUES (ana, 'ana@exemplo.test', 'Ana', (hoje - interval '32 years')::date, 'ativa', 'sentado'),
         (camila, 'camila@exemplo.test', 'Camila', (hoje - interval '29 years')::date, 'ativa', 'sentado'),
         (lucas, 'lucas@exemplo.test', 'Lucas', (hoje - interval '15 years')::date, 'ativa', 'sentado'),
         (caio, 'caio@exemplo.test', NULL, (hoje - interval '15 years')::date, 'aguardando_responsavel', NULL);
  INSERT INTO toada.pesagens (pessoa_id, peso_kg, medido_em) VALUES (ana, 70, now() - interval '1 day'), (camila, 60, now() - interval '1 day'),
         (lucas, 58, now() - interval '1 day');
  INSERT INTO toada.saude (pessoa_id, dor_peito, tontura_desmaio, problema_coracao, pressao_sem_controle, medico_evitar, osso_articulacao,
                           outra_cronica, remedio_cronico, doenca_renal, diabetes_insulina, remedio_emagrecer, historico_ta, liberacao_medica)
  VALUES (ana, false, false, false, false, false, false, false, false, false, 'nao', 'nao', 'nao', NULL),
         (camila, false, false, false, false, false, false, false, false, false, 'nao', 'nao', 'nao', NULL),
         (lucas, false, false, false, false, false, false, false, false, false, NULL, NULL, NULL, NULL);
  INSERT INTO toada.objetivos (pessoa_id, objetivo, modalidades, local_treino, dias_treino)
  VALUES (ana, 'saude', ARRAY['musculacao', 'corrida'], 'academia_completa', 4),
         (camila, 'corrida_bike', ARRAY['corrida'], NULL, 4),
         (lucas, 'corrida_bike', ARRAY['corrida', 'bike'], NULL, 4);
  INSERT INTO toada.experiencias (pessoa_id, modalidade, experiencia, maior_treino_recente)
  VALUES (ana, 'musculacao', 'comecando', NULL), (ana, 'corrida', 'comecando', 'nenhum'),
         (camila, 'corrida', 'ja_treina', '10_21km'),
         (lucas, 'corrida', 'ja_treina', '5_10km'), (lucas, 'bike', 'voltando', '1_2h');

  -- Sem o consentimento de saúde, nada (DEC-135); à espera do responsável, nada.
  n := n + 1; ASSERT toada.registrar_atividade(ana, '{"id_local": "ana-ativ-01", "modalidade": "corrida", "duracao_min": 30, "distancia_km": 4}') ->> 'motivo' = 'sem_consentimento', 'sem consentimento: não grava';
  n := n + 1; ASSERT toada.cardio_de_hoje(ana, '{}') ->> 'motivo' = 'sem_consentimento', 'sem consentimento: T5 não abre';
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto)
  VALUES (ana, 'saude', true, 't1'), (camila, 'saude', true, 't1'), (lucas, 'saude', true, 't1'), (caio, 'saude', true, 't1');
  n := n + 1; ASSERT toada.registrar_atividade(caio, '{"id_local": "caio-ativ-01", "modalidade": "caminhada", "duracao_min": 30, "distancia_km": 2}') ->> 'motivo' = 'sem_conta', 'à espera do responsável: não grava';

  -- O MET (Compendium 2024) e o gasto: Ana, 5 km em 30 min (10 km/h, MET 9,8): (9,8 − 1) × 70 × 0,5 = 308 kcal.
  n := n + 1; ASSERT toada.met_atividade('corrida', NULL, 10, NULL) = 9.8, 'corrida a 10 km/h: MET 9,8';
  n := n + 1; ASSERT toada.met_atividade('bike', 'ergometrica', 30, 3) = 4.8, 'ergométrica: pelo esforço, não pela velocidade';
  r := toada.registrar_atividade(ana, jsonb_build_object('id_local', 'ana-ativ-01', 'modalidade', 'corrida', 'tipo', 'leve',
         'duracao_min', 30, 'distancia_km', 5, 'esforco', 4, 'iniciada_em', (now() - interval '2 hours')::text));
  n := n + 1; ASSERT r ->> 'ok' = 'true', 'Ana registra a corrida: ' || r::text;
  n := n + 1; ASSERT (r -> 'atividade' ->> 'gasto_toada')::int = 308, 'o gasto do Toada: (MET − 1) × peso × horas';
  n := n + 1; ASSERT (r -> 'atividade' ->> 'ritmo_min_km')::numeric = 6, 'o ritmo: 6 min/km';
  n := n + 1; ASSERT (r -> 'atividade' ->> 'carga_sessao')::int = 120, 'a carga da sessão: esforço × minutos';
  id1 := (r -> 'atividade' ->> 'id')::uuid;
  -- O mesmo id_local não grava duas vezes.
  r := toada.registrar_atividade(ana, jsonb_build_object('id_local', 'ana-ativ-01', 'modalidade', 'corrida', 'duracao_min', 30, 'distancia_km', 5));
  n := n + 1; ASSERT (r -> 'atividade' ->> 'id')::uuid = id1 AND (SELECT count(*) FROM toada.atividades WHERE pessoa_id = ana) = 1, 'o mesmo id_local não duplica';
  -- As recusas: sem distância na corrida, ritmo impossível, esforço fora de 1 a 10, hora no futuro.
  n := n + 1; ASSERT toada.registrar_atividade(ana, '{"id_local": "ana-ativ-02", "modalidade": "corrida", "duracao_min": 30}') ->> 'motivo' = 'falta_distancia', 'corrida sem distância';
  n := n + 1; ASSERT toada.registrar_atividade(ana, '{"id_local": "ana-ativ-02", "modalidade": "corrida", "duracao_min": 10, "distancia_km": 10}') ->> 'motivo' = 'ritmo_impossivel', 'ritmo impossível';
  n := n + 1; ASSERT toada.registrar_atividade(ana, '{"id_local": "ana-ativ-02", "modalidade": "corrida", "duracao_min": 30, "distancia_km": 4, "esforco": 11}') ->> 'motivo' = 'esforco_invalido', 'esforço 11';
  n := n + 1; ASSERT toada.registrar_atividade(ana, jsonb_build_object('id_local', 'ana-ativ-02', 'modalidade', 'corrida', 'duracao_min', 30, 'distancia_km', 4, 'iniciada_em', (now() + interval '1 day')::text)) ->> 'motivo' = 'hora_invalida', 'hora no futuro';
  n := n + 1; ASSERT toada.registrar_atividade(ana, '{"id_local": "ana-ativ-02", "modalidade": "bike", "tipo": "leve", "duracao_min": 30}') ->> 'motivo' = 'tipo_invalido', 'tipo de corrida na bike';
  -- A bike ergométrica não pede distância.
  n := n + 1; ASSERT toada.registrar_atividade(ana, '{"id_local": "ana-ativ-03", "modalidade": "bike", "tipo": "ergometrica", "duracao_min": 40, "esforco": 5}') ->> 'ok' = 'true', 'ergométrica sem distância';

  -- Mudar: o que a pessoa corrige passa a valer, e o gasto é recalculado.
  r := toada.mudar_atividade(ana, jsonb_build_object('id', id1, 'distancia_km', 6));
  n := n + 1; ASSERT (r -> 'atividade' ->> 'distancia_km')::numeric = 6 AND (r -> 'atividade' ->> 'duracao_min')::numeric = 30, 'mudar só a distância';
  n := n + 1; ASSERT (r -> 'atividade' ->> 'gasto_toada')::int = 350, 'o gasto recalculado (12 km/h, MET 11)';
  n := n + 1; ASSERT toada.mudar_atividade(camila, jsonb_build_object('id', id1, 'distancia_km', 3)) ->> 'motivo' = 'registro_invalido', 'ninguém muda a atividade de outra pessoa';

  -- Listar: da mais nova para a mais antiga.
  r := toada.listar_atividades(ana, '{}');
  n := n + 1; ASSERT jsonb_array_length(r -> 'atividades') = 2 AND r -> 'atividades' -> 0 ->> 'modalidade' = 'bike', 'a lista, da mais nova';

  -- Apagar, com a cópia para o "Desfazer".
  r := toada.apagar_atividade(ana, id1);
  n := n + 1; ASSERT r ->> 'ok' = 'true' AND (r -> 'desfazer' ->> 'distancia_km')::numeric = 6 AND NOT (r -> 'desfazer' ? 'gasto_toada'), 'apagar devolve o desfazer, sem o gasto';
  n := n + 1; ASSERT toada.apagar_atividade(ana, id1) ->> 'motivo' = 'registro_invalido', 'apagar de novo não acha';

  -- A semana: a Ana (musculação e corrida do zero, 4 dias) tem 1 corrida do Couch to 5K (o mesmo número do app/motor.js).
  r := toada.cardio_semana(ana);
  n := n + 1; ASSERT (r -> 'corrida' ->> 'total')::int = 1 AND r -> 'corrida' ->> 'modelo' = 'zero_5km', 'Ana: 1 corrida do zero aos 5 km: ' || r::text;
  n := n + 1; ASSERT r -> 'corrida' -> 'sessoes' -> 0 ->> 'titulo' = 'Caminhada e corrida alternadas', 'semana 1 do Couch to 5K';
  n := n + 1; ASSERT (SELECT inicio FROM toada.planos_cardio WHERE pessoa_id = ana AND modalidade = 'corrida') = seg, 'o plano começa na segunda-feira';

  -- Camila (10 a 21 km, sem registros): o longão da primeira semana é o começo da faixa + 10% = 11 km (DEC-068).
  r := toada.cardio_semana(camila);
  n := n + 1; ASSERT (r -> 'corrida' ->> 'total')::int = 4 AND r -> 'corrida' ->> 'modelo' = '10_21km', 'Camila: 4 corridas, de 10 a 21 km';
  s := (SELECT x FROM jsonb_array_elements(r -> 'corrida' -> 'sessoes') x WHERE (x ->> 'longo')::boolean);
  n := n + 1; ASSERT (s ->> 'alvo_km')::numeric = 11, 'o longão: 11 km (10 + 10%): ' || s::text;
  -- Com um longão de 15 km registrado ontem, o limite 9 passa a ser 16,5 km.
  PERFORM toada.registrar_atividade(camila, jsonb_build_object('id_local', 'camila-ativ-01', 'modalidade', 'corrida', 'tipo', 'longo',
            'duracao_min', 90, 'distancia_km', 15, 'iniciada_em', (now() - interval '1 day')::text));
  r := toada.cardio_semana(camila);
  s := (SELECT x FROM jsonb_array_elements(r -> 'corrida' -> 'sessoes') x WHERE (x ->> 'longo')::boolean);
  n := n + 1; ASSERT (s ->> 'alvo_km')::numeric = 16.5, 'o longão: 16,5 km (15 + 10%): ' || s::text;
  -- Uma corrida que caiu nesta semana conta como feita (só se ontem estiver nesta semana).
  IF hoje > seg THEN
    n := n + 1; ASSERT (r -> 'corrida' ->> 'feitas')::int = 1, 'a corrida de ontem conta na semana';
  END IF;

  -- Lucas (15 anos, 5 a 10 km): o limite 14, 5% e no máximo 10 km; sem tiros; nenhuma caloria.
  r := toada.cardio_semana(lucas);
  s := (SELECT x FROM jsonb_array_elements(r -> 'corrida' -> 'sessoes') x WHERE (x ->> 'longo')::boolean);
  n := n + 1; ASSERT (s ->> 'alvo_km')::numeric = 5.2, 'de 14 a 17: o longão é 5 km + 5% = 5,25, para baixo: ' || s::text;
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM jsonb_array_elements(r -> 'corrida' -> 'sessoes') x WHERE x ->> 'zona' <> 'leve'), 'de 14 a 17: tudo leve';
  n := n + 1; ASSERT (r -> 'bike' ->> 'total')::int = 2, 'Lucas: 2 pedais';
  r := toada.registrar_atividade(lucas, '{"id_local": "lucas-ativ-01", "modalidade": "corrida", "duracao_min": 30, "distancia_km": 5}');
  n := n + 1; ASSERT NOT (r -> 'atividade' ? 'gasto_toada') AND (SELECT gasto_toada FROM toada.atividades WHERE pessoa_id = lucas) IS NULL, 'de 14 a 17: nenhuma caloria, nem no banco';
  UPDATE toada.atividades SET distancia_km = 30 WHERE pessoa_id = lucas;
  r := toada.cardio_semana(lucas, hoje + 1);
  s := (SELECT x FROM jsonb_array_elements(r -> 'corrida' -> 'sessoes') x WHERE (x ->> 'longo')::boolean);
  n := n + 1; ASSERT (s ->> 'alvo_km')::numeric <= 10, 'de 14 a 17: nunca mais de 10 km';

  -- T5: a próxima sessão e o preparo. Sal nunca de 14 a 17, nem enquanto as condições de saúde não são perguntadas.
  r := toada.cardio_de_hoje(camila, '{"modalidade": "corrida"}');
  n := n + 1; ASSERT r ->> 'ok' = 'true' AND r -> 'sessao' IS NOT NULL AND r -> 'preparo' -> 0 ->> 'chave' = 'agua', 'T5 com a sessão e a água: ' || r::text;
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM jsonb_array_elements(toada.preparo_do_dia(lucas, 180, 35)) x WHERE x ->> 'chave' = 'sal'), 'de 14 a 17: nunca sal';
  n := n + 1; ASSERT EXISTS (SELECT 1 FROM jsonb_array_elements(toada.preparo_do_dia(camila, 100, NULL)) x WHERE x ->> 'chave' = 'comida'), 'treino longo: o que comer antes';
  n := n + 1; ASSERT toada.cardio_de_hoje(camila, '{"modalidade": "natacao"}') ->> 'motivo' = 'modalidade_invalida', 'modalidade fora da lista';

  -- O alerta que para o treino: T5 só diz que está parado.
  INSERT INTO toada.alertas_seguranca (pessoa_id, motivo, origem) VALUES (camila, 'dor_peito', 'dani');
  n := n + 1; ASSERT toada.cardio_de_hoje(camila, '{}') ->> 'bloqueado' = 'true', 'dor no peito: o treino para';

  -- O modo cuidado (triagem sem liberação): nada acima do maior dos 30 dias.
  UPDATE toada.saude SET dor_peito = true WHERE pessoa_id = ana;
  r := toada.cardio_semana(ana);
  n := n + 1; ASSERT r -> 'corrida' IS NOT NULL, 'modo cuidado: a semana continua';

  -- A água do treino e do calor (para o 34): 90 min = 0,75 L, + 0,5 L com 30 °C.
  n := n + 1; ASSERT toada.agua_treino_calor(camila, hoje - 1, 31) = 1.3, 'água: 0,8 L do treino e 0,5 L do calor (com uma casa)';

  -- A revisão do PR E3-2: o texto do km, os números absurdos e o piso que nunca passa do longão.
  n := n + 1; ASSERT toada.km_texto_cardio(2) = '2' AND toada.km_texto_cardio(10) = '10' AND toada.km_texto_cardio(5.58) = '5,5', 'km sem vírgula sobrando';
  n := n + 1; ASSERT toada.registrar_atividade(camila, '{"id_local": "cam-ativ-x1", "modalidade": "corrida", "duracao_min": 30, "distancia_km": 4, "esforco": 1e20}') ->> 'motivo' = 'esforco_invalido', 'esforço absurdo vira motivo, não erro';
  n := n + 1; ASSERT toada.registrar_atividade(camila, '{"id_local": "cam-ativ-x2", "modalidade": "corrida", "duracao_min": 30, "distancia_km": 0.001}') ->> 'motivo' = 'distancia_invalida', 'distância que vira zero';
  n := n + 1; ASSERT toada.mudar_atividade(camila, '{"id": "------------------------------------", "duracao_min": 30}') ->> 'motivo' = 'registro_invalido', 'id que não é uuid';
  DELETE FROM toada.atividades WHERE pessoa_id = lucas;
  INSERT INTO toada.atividades (pessoa_id, id_local, modalidade, iniciada_em, dia, distancia_km, duracao_min)
    VALUES (lucas, 'lucas-curta', 'corrida', now() - interval '2 days', hoje - 2, 1, 8);
  r := toada.cardio_semana(lucas, hoje + 7);
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM jsonb_array_elements(r -> 'corrida' -> 'sessoes') x WHERE (x ->> 'alvo_km')::numeric > 1.05),
    'nenhuma sessão passa do limite 9, nem pelo piso de 2 km: ' || r::text;
  n := n + 1; ASSERT toada.cardio_semana(caio) = '{}', 'sem conta: nenhum plano';

  RAISE NOTICE 'ok: % conferências das atividades', n;
END
$$;

ALTER TABLE toada.pessoas ENABLE TRIGGER pessoa_aceita;
