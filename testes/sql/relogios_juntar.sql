-- testes/sql/relogios_juntar.sql — O teste da regra que junta (sql/049, DEC-302, peça 15 e 16 de motor.md): o treino
-- da Polar que completa a atividade registrada, a dúvida, a atividade nova com a fonte "polar", a registrada depois que
-- junta com a da Polar, a musculação de fora, o gasto combinado e o "apagar" que devolve os números da pessoa.
--
-- O que é: pessoas e treinos inventados, numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com
-- ROLLBACK). Nenhum dado de pessoa real nem token de verdade: e-mails @exemplo.test, a Ana (32) de jornadas.md.

ALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;

DO $$
DECLARE
  hoje  date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  ana   uuid := gen_random_uuid();
  -- Ontem às 7h (Brasília), na hora local do relógio, como a Polar manda.
  ini   timestamptz := ((now() AT TIME ZONE 'America/Sao_Paulo')::date - 1 + time '07:00') AT TIME ZONE 'America/Sao_Paulo';
  loc   text := to_char(((now() AT TIME ZONE 'America/Sao_Paulo')::date - 1 + time '07:00'), 'YYYY-MM-DD"T"HH24:MI:SS');
  loc2  text := to_char(((now() AT TIME ZONE 'America/Sao_Paulo')::date - 2 + time '18:00'), 'YYYY-MM-DD"T"HH24:MI:SS');
  loc3  text := to_char(((now() AT TIME ZONE 'America/Sao_Paulo')::date - 3 + time '06:00'), 'YYYY-MM-DD"T"HH24:MI:SS');
  r jsonb; x text; a toada.atividades; n integer;
BEGIN
  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado, rotina_trabalho)
  VALUES (ana, 'ana@exemplo.test', 'Ana', (hoje - interval '32 years')::date, 'ativa', 'sentado');
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por) VALUES (ana, 'saude', true, 'saude-1', 'pessoa');
  INSERT INTO toada.pesagens (pessoa_id, peso_kg) VALUES (ana, 64);
  PERFORM toada.relogio_definir_cliente('polar', '1a2b3c4d-0000-4000-8000-aaaabbbbcccc', 'https://exemplo.test/webhook/polar');
  r := toada.relogio_polar_conectar(ana, 'relogio-polar-1');
  PERFORM toada.relogio_polar_volta(ana, substring(r ->> 'url' FROM 'state=([0-9a-f]{64})$'));
  PERFORM toada.relogio_polar_gravar(ana, 475, 'token-inventado-de-teste-0123456789', 31535999);

  -- As regras fixas.
  ASSERT toada.relogio_modalidade('RUNNING', 'TREADMILL_RUNNING') = 'corrida' AND toada.relogio_modalidade('CYCLING', 'INDOOR_CYCLING') = 'bike'
     AND toada.relogio_modalidade('OTHER', 'HIKING') = 'caminhada' AND toada.relogio_modalidade('OTHER', 'STRENGTH_TRAINING') IS NULL
     AND toada.relogio_modalidade('OTHER', 'SWIMMING') = 'outra', 'a modalidade';
  ASSERT toada.relogio_tipo_bike('INDOOR_CYCLING') = 'ergometrica' AND toada.relogio_tipo_bike('MOUNTAIN_BIKING') = 'trilha', 'o tipo da bike';
  ASSERT toada.gasto_atividade(400, 450) = 425 AND toada.gasto_atividade(400, 700) = 400 AND toada.gasto_atividade(NULL, 300) = 300
     AND toada.gasto_atividade(300, NULL) = 300 AND toada.gasto_atividade(NULL, NULL) IS NULL, 'o gasto combinado (peça 16)';
  ASSERT toada.relogio_cruzamento('corrida', ini, 40, 'caminhada', ini + interval '10 minutes', 60) = 0.75, 'corrida e caminhada cruzam';
  ASSERT toada.relogio_cruzamento('corrida', ini, 40, 'bike', ini, 40) = 0, 'modalidades diferentes não cruzam';
  RAISE NOTICE 'ok: as regras fixas';

  -- 1. A Ana registrou a corrida; a Polar manda a mesma: junta, a dela fica com os números do relógio.
  r := toada.registrar_atividade(ana, jsonb_build_object('id_local', 'local-corrida-1', 'modalidade', 'corrida', 'tipo', 'leve',
         'iniciada_em', ini + interval '2 minutes', 'distancia_km', 8, 'duracao_min', 50, 'esforco', 6, 'observacao', 'calor'));
  ASSERT (r ->> 'ok')::boolean, 'registrou: ' || r;
  r := toada.relogio_polar_gravar_treino(ana, jsonb_build_object('id', 'polarA1', 'start_time', loc, 'start_time_utc_offset', -180,
         'duration', 'PT48M12S', 'distance', 8012.4, 'calories', 520, 'heart_rate', '{"average": 148, "maximum": 171}'::jsonb,
         'sport', 'RUNNING', 'detailed_sport_info', 'RUNNING'));
  ASSERT (r ->> 'ok')::boolean, 'gravou o treino: ' || r;
  SELECT * INTO a FROM toada.atividades WHERE pessoa_id = ana AND id_local = 'local-corrida-1';
  ASSERT a.fonte = 'polar' AND a.duracao_min = 48.2 AND a.distancia_km = 8.01 AND a.fc_media = 148 AND a.gasto_relogio = 520
     AND a.esforco = 6 AND a.tipo = 'leve' AND a.observacao = 'calor' AND a.iniciada_em = ini AND a.gasto_toada IS NOT NULL,
     'o relógio vale para o que mede; a Ana, para o que diz: ' || to_jsonb(a);
  ASSERT (SELECT count(*) FROM toada.atividades WHERE pessoa_id = ana) = 1, 'nunca duas vezes';
  ASSERT (SELECT juntado FROM toada.treinos_importados WHERE pessoa_id = ana AND id_fonte = 'polarA1') = 'juntou', 'juntou';
  RAISE NOTICE 'ok: o treino da Polar completa a atividade registrada';

  -- 2. Sem nada registrado: uma atividade nova, com a fonte polar.
  PERFORM toada.relogio_polar_gravar_treino(ana, jsonb_build_object('id', 'polarB2', 'start_time', loc2, 'start_time_utc_offset', -180,
         'duration', 'PT1H10M', 'distance', 30500, 'calories', 800, 'sport', 'CYCLING', 'detailed_sport_info', 'ROAD_BIKING'));
  SELECT * INTO a FROM toada.atividades WHERE pessoa_id = ana AND id_local = 'polar-t' || (SELECT id FROM toada.treinos_importados WHERE pessoa_id = ana AND id_fonte = 'polarB2');
  ASSERT a.id IS NOT NULL AND a.fonte = 'polar' AND a.modalidade = 'bike' AND a.tipo = 'estrada' AND a.duracao_min = 70 AND a.distancia_km = 30.5
     AND a.gasto_relogio = 800, 'a atividade nova da Polar: ' || to_jsonb(a);
  RAISE NOTICE 'ok: o treino sem registro vira uma atividade da Polar';

  -- 3. A Ana registra depois o mesmo pedal: a dela fica, a da Polar sai, e o app continua com o id_local dela.
  r := toada.registrar_atividade(ana, jsonb_build_object('id_local', 'local-bike-2', 'modalidade', 'bike', 'tipo', 'rua',
         'iniciada_em', (loc2::timestamp AT TIME ZONE 'America/Sao_Paulo') + interval '5 minutes', 'distancia_km', 30, 'duracao_min', 60, 'esforco', 7));
  ASSERT (r ->> 'ok')::boolean, 'registrou o pedal: ' || r;
  ASSERT NOT EXISTS (SELECT 1 FROM toada.atividades WHERE pessoa_id = ana AND id_local = 'polar-t' || (SELECT id FROM toada.treinos_importados WHERE pessoa_id = ana AND id_fonte = 'polarB2')), 'a da Polar saiu';
  SELECT * INTO a FROM toada.atividades WHERE pessoa_id = ana AND id_local = 'local-bike-2';
  ASSERT a.fonte = 'polar' AND a.duracao_min = 70 AND a.esforco = 7 AND a.tipo = 'rua' AND a.gasto_relogio = 800, 'a dela com os números do relógio: ' || to_jsonb(a);
  RAISE NOTICE 'ok: a registrada depois junta com a da Polar';

  -- 4. Cruzam pouco: dúvida, conta só a dela.
  r := toada.registrar_atividade(ana, jsonb_build_object('id_local', 'local-caminhada-3', 'modalidade', 'caminhada',
         'iniciada_em', (loc3::timestamp AT TIME ZONE 'America/Sao_Paulo'), 'distancia_km', 3, 'duracao_min', 40));
  PERFORM toada.relogio_polar_gravar_treino(ana, jsonb_build_object('id', 'polarC3', 'start_time', to_char(loc3::timestamp + interval '28 minutes', 'YYYY-MM-DD"T"HH24:MI:SS'),
         'start_time_utc_offset', -180, 'duration', 'PT40M', 'distance', 3100, 'sport', 'WALKING'));
  ASSERT (SELECT juntado FROM toada.treinos_importados WHERE pessoa_id = ana AND id_fonte = 'polarC3') = 'duvida', 'cruzam 30%: dúvida';
  ASSERT (SELECT count(*) FROM toada.atividades WHERE pessoa_id = ana AND dia = (loc3::timestamp)::date) = 1, 'na dúvida, só a dela';
  -- Musculação fica de fora.
  PERFORM toada.relogio_polar_gravar_treino(ana, jsonb_build_object('id', 'polarD4', 'start_time', loc3, 'start_time_utc_offset', -180,
         'duration', 'PT50M', 'sport', 'OTHER', 'detailed_sport_info', 'STRENGTH_TRAINING'));
  ASSERT (SELECT juntado FROM toada.treinos_importados WHERE pessoa_id = ana AND id_fonte = 'polarD4') = 'fora', 'musculação de fora';
  ASSERT (SELECT count(*) FROM toada.atividades WHERE pessoa_id = ana) = 3, 'três atividades: ' || (SELECT count(*) FROM toada.atividades WHERE pessoa_id = ana);
  RAISE NOTICE 'ok: a dúvida e a musculação';

  -- A Ana corrigiu a corrida depois de juntar (47 min, caminhada): o apagar não desfaz a correção dela.
  r := toada.mudar_atividade(ana, jsonb_build_object('id', (SELECT id FROM toada.atividades WHERE pessoa_id = ana AND id_local = 'local-corrida-1'),
         'modalidade', 'caminhada', 'duracao_min', 47));
  ASSERT (r ->> 'ok')::boolean, 'mudou: ' || r;

  -- 5. Apagar os dados da Polar: a dela volta ao que ela tinha; nada da Polar fica.
  n := toada.relogio_apagar_importados(ana, 'polar');
  SELECT * INTO a FROM toada.atividades WHERE pessoa_id = ana AND id_local = 'local-corrida-1';
  ASSERT a.duracao_min = 47 AND a.modalidade = 'caminhada' AND a.distancia_km = 8 AND a.fc_media IS NULL
     AND a.gasto_relogio IS NULL AND a.iniciada_em = ini + interval '2 minutes' AND a.met = toada.met_atividade('caminhada', 'leve', 8 / (47 / 60.0), 6),
     'a correção da Ana fica, o resto volta, e o MET é o da caminhada: ' || to_jsonb(a);
  SELECT * INTO a FROM toada.atividades WHERE pessoa_id = ana AND id_local = 'local-bike-2';
  ASSERT a.fonte = 'pessoa' AND a.duracao_min = 60 AND a.distancia_km = 30, 'o pedal voltou: ' || to_jsonb(a);
  ASSERT NOT EXISTS (SELECT 1 FROM toada.atividades WHERE pessoa_id = ana AND fonte = 'polar'), 'nada com a fonte polar';
  ASSERT NOT EXISTS (SELECT 1 FROM toada.treinos_importados WHERE pessoa_id = ana), 'os treinos saíram';
  RAISE NOTICE 'ok: o apagar devolve os números da pessoa';

  -- 6. De 14 a 17: nenhuma caloria na atividade (DEC-063); o número cru fica no treino importado.
  UPDATE toada.pessoas SET data_nascimento = (hoje - interval '15 years')::date WHERE id = ana;
  PERFORM toada.relogio_polar_gravar_treino(ana, jsonb_build_object('id', 'polarE5', 'start_time', loc, 'start_time_utc_offset', -180,
         'duration', 'PT30M', 'distance', 5000, 'calories', 300, 'sport', 'RUNNING'));
  SELECT a2.* INTO a FROM toada.atividades a2 JOIN toada.treinos_importados t ON t.atividade_id = a2.id WHERE t.id_fonte = 'polarE5';
  ASSERT a.id IS NOT NULL AND a.gasto_relogio IS NULL AND a.gasto_toada IS NULL, 'de 14 a 17, sem calorias: ' || to_jsonb(a);
  ASSERT (SELECT calorias FROM toada.treinos_importados WHERE id_fonte = 'polarE5') = 300, 'o cru fica';
  -- Os pendentes: um treino sem juntar volta a passar pela regra.
  UPDATE toada.treinos_importados SET juntado = NULL, atividade_id = NULL WHERE id_fonte = 'polarE5';
  DELETE FROM toada.atividades WHERE id = a.id;
  ASSERT toada.relogio_juntar_pendentes() = 1, 'juntou o pendente';
  ASSERT (SELECT juntado FROM toada.treinos_importados WHERE id_fonte = 'polarE5') = 'nova', 'virou atividade';
  RAISE NOTICE 'ok: de 14 a 17 e os pendentes';
END
$$;

ALTER TABLE toada.pessoas ENABLE TRIGGER pessoa_aceita;
