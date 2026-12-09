-- testes/sql/clima.sql — O teste do clima do dia (sql/054, DEC-252): a cidade (salvar, mudar, apagar, fora do Brasil),
-- as cidades para o 63, gravar o clima, o clima de hoje e o "Antes de sair" de T5 com o calor (a água, o sal do limite 8,
-- nunca de 14 a 17) e sem a cidade (o convite).
--
-- O que é: pessoas inventadas, numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com ROLLBACK).
--   Nenhum dado de pessoa real: e-mails @exemplo.test, a Camila e o Lucas de jornadas.md e o Caio inventado. As
--   coordenadas são as de uma cidade qualquer, com duas casas.

ALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;

DO $$
DECLARE
  hoje   date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  camila uuid := gen_random_uuid();   -- 29 anos, corrida de 10 a 21 km
  lucas  uuid := gen_random_uuid();   -- 15 anos, corrida de 5 a 10 km
  caio   uuid := gen_random_uuid();   -- 15 anos, à espera do responsável
  n      int := 0;
  r      jsonb;
  p      jsonb;
BEGIN
  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado, rotina_trabalho)
  VALUES (camila, 'camila@exemplo.test', 'Camila', (hoje - interval '29 years')::date, 'ativa', 'sentado'),
         (lucas, 'lucas@exemplo.test', 'Lucas', (hoje - interval '15 years')::date, 'ativa', 'sentado'),
         (caio, 'caio@exemplo.test', NULL, (hoje - interval '15 years')::date, 'aguardando_responsavel', NULL);
  INSERT INTO toada.pesagens (pessoa_id, peso_kg, medido_em) VALUES (camila, 60, now() - interval '1 day'), (lucas, 58, now() - interval '1 day');
  INSERT INTO toada.saude (pessoa_id, dor_peito, tontura_desmaio, problema_coracao, pressao_sem_controle, medico_evitar, osso_articulacao,
                           outra_cronica, remedio_cronico, doenca_renal, diabetes_insulina, remedio_emagrecer, historico_ta, liberacao_medica)
  VALUES (camila, false, false, false, false, false, false, false, false, false, 'nao', 'nao', 'nao', NULL),
         (lucas, false, false, false, false, false, false, false, false, false, NULL, NULL, NULL, NULL);
  INSERT INTO toada.objetivos (pessoa_id, objetivo, modalidades, local_treino, dias_treino)
  VALUES (camila, 'corrida_bike', ARRAY['corrida'], NULL, 4), (lucas, 'corrida_bike', ARRAY['corrida'], NULL, 4);
  INSERT INTO toada.experiencias (pessoa_id, modalidade, experiencia, maior_treino_recente)
  VALUES (camila, 'corrida', 'ja_treina', '10_21km'), (lucas, 'corrida', 'ja_treina', '5_10km');

  -- Sem consentimento ou à espera do responsável: a cidade não se grava.
  n := n + 1; ASSERT toada.salvar_cidade(camila, '{"nome": "Cidade A", "latitude": -27.6, "longitude": -48.5}') ->> 'motivo' = 'sem_consentimento', 'sem consentimento: não grava';
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto)
  VALUES (camila, 'saude', true, 't1'), (lucas, 'saude', true, 't1'), (caio, 'saude', true, 't1');
  n := n + 1; ASSERT toada.salvar_cidade(caio, '{"nome": "Cidade A", "latitude": -27.6, "longitude": -48.5}') ->> 'motivo' = 'sem_conta', 'à espera do responsável: não grava';

  -- Sem cidade: T5 convida a dizer, e nada mais muda.
  r := toada.cardio_de_hoje(camila, '{}');
  n := n + 1; ASSERT EXISTS (SELECT 1 FROM jsonb_array_elements(r -> 'preparo') x WHERE x ->> 'chave' = 'cidade'), 'sem cidade: o convite: ' || r::text;
  n := n + 1; ASSERT toada.ver_cidade(camila) -> 'cidade' = 'null'::jsonb, 'sem cidade: null';

  -- Salvar: as coordenadas com duas casas, só no Brasil; as coordenadas não saem.
  r := toada.salvar_cidade(camila, '{"nome": "Cidade A", "estado": "Estado A", "latitude": -27.5954, "longitude": -48.548}');
  n := n + 1; ASSERT r ->> 'ok' = 'true' AND r -> 'cidade' = '{"nome": "Cidade A", "estado": "Estado A"}', 'salvar: ' || r::text;
  n := n + 1; ASSERT (SELECT latitude FROM toada.cidades_pessoa WHERE pessoa_id = camila) = -27.60, 'duas casas';
  n := n + 1; ASSERT toada.salvar_cidade(camila, '{"nome": "Lisboa", "latitude": 38.7, "longitude": -9.1}') ->> 'motivo' = 'cidade_nao_achada', 'fora do Brasil';
  n := n + 1; ASSERT toada.salvar_cidade(camila, '{"nao_achou": true}') ->> 'motivo' = 'cidade_nao_achada', 'o 63 não achou';
  n := n + 1; ASSERT toada.salvar_cidade(camila, '{"nome": "Cidade A", "latitude": "x", "longitude": -48.5}') ->> 'motivo' = 'cidade_nao_achada', 'coordenada que não é número';
  PERFORM toada.salvar_cidade(lucas, '{"nome": "Cidade A", "latitude": -27.6, "longitude": -48.55}');

  -- Com cidade e sem a previsão ainda.
  PERFORM toada.cardio_semana(camila); PERFORM toada.cardio_semana(lucas);
  r := toada.cardio_de_hoje(camila, '{}');
  n := n + 1; ASSERT EXISTS (SELECT 1 FROM jsonb_array_elements(r -> 'preparo') x WHERE x ->> 'texto' LIKE '%ainda não chegou%'), 'previsão que não chegou: ' || r::text;

  -- O 63: uma cidade só para as duas pessoas; grava e tira o velho.
  n := n + 1; ASSERT (SELECT count(*) FROM toada.cidades_para_clima()) = 1, 'uma cidade para as duas pessoas';
  INSERT INTO toada.clima_dia (latitude, longitude, dia, temp_max) VALUES (-27.60, -48.55, hoje - 10, 20);
  r := toada.gravar_clima(jsonb_build_array(
         jsonb_build_object('latitude', -27.6, 'longitude', -48.55, 'dia', hoje, 'temp_max', 32.4, 'temp_min', 22, 'umidade_max', 85, 'chuva_prob', 70),
         jsonb_build_object('latitude', -27.6, 'longitude', -48.55, 'dia', 'ontem', 'temp_max', 30),
         jsonb_build_object('latitude', -27.6, 'longitude', -48.55, 'dia', hoje, 'temp_max', 99),
         jsonb_build_object('latitude', -27.6, 'longitude', -48.55, 'dia', '2026-02-31', 'temp_max', 25),
         jsonb_build_object('latitude', 1000, 'longitude', -48.55, 'dia', hoje, 'temp_max', 25)));
  n := n + 1; ASSERT r ->> 'gravados' = '1', 'só o que vale entra: ' || r::text;
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.clima_dia WHERE dia = hoje - 10), 'o velho sai';
  n := n + 1; ASSERT (SELECT count(*) FROM toada.cidades_para_clima()) = 0, 'com o clima de hoje, nada a buscar';
  n := n + 1; ASSERT toada.gravar_clima('{}') ->> 'motivo' = 'pedido_invalido', 'pedido que não é lista';

  -- O "Antes de sair" com calor: a linha do clima; o sal só para adulto, em treino de mais de 1 hora com calor.
  r := toada.cardio_de_hoje(camila, '{}');
  p := r -> 'preparo';
  n := n + 1; ASSERT EXISTS (SELECT 1 FROM jsonb_array_elements(p) x WHERE x ->> 'texto' = 'Clima em Cidade A: máxima de 32 °C, com calor: prefira o começo da manhã ou o fim da tarde; chance de chuva de 70%'), 'a linha do clima: ' || p::text;
  n := n + 1; ASSERT r -> 'cidade' ->> 'nome' = 'Cidade A', 'a cidade vai junto';
  n := n + 1; ASSERT EXISTS (SELECT 1 FROM jsonb_array_elements(toada.preparo_do_dia(camila, 90, 32.4)) x WHERE x ->> 'chave' = 'sal') IS NOT DISTINCT FROM
                     NOT (toada.restricoes(camila) ->> 'sem_sal')::boolean, 'adulto: o sal pela regra do limite 8';
  r := toada.cardio_de_hoje(lucas, '{}');
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM jsonb_array_elements(r -> 'preparo') x WHERE x ->> 'chave' = 'sal')
              AND NOT EXISTS (SELECT 1 FROM jsonb_array_elements(toada.preparo_do_dia(lucas, 150, 35)) x WHERE x ->> 'chave' = 'sal'), 'de 14 a 17: nunca sal, nem no calor';
  n := n + 1; ASSERT toada.clima_texto('{"cidade": {"nome": "Cidade B"}, "temp_max": 9}') = 'Clima em Cidade B: máxima de 9 °C, frio: aqueça mais antes de começar', 'frio';

  -- Apagar a cidade: o convite volta.
  r := toada.salvar_cidade(camila, '{"apagar": true}');
  n := n + 1; ASSERT r ->> 'ok' = 'true' AND NOT EXISTS (SELECT 1 FROM toada.cidades_pessoa WHERE pessoa_id = camila), 'apagar';
  r := toada.cardio_de_hoje(camila, '{}');
  n := n + 1; ASSERT EXISTS (SELECT 1 FROM jsonb_array_elements(r -> 'preparo') x WHERE x ->> 'chave' = 'cidade'), 'depois de apagar: o convite';

  RAISE NOTICE 'ok: % conferências do clima', n;
END
$$;

ALTER TABLE toada.pessoas ENABLE TRIGGER pessoa_aceita;
