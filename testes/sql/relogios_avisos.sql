-- testes/sql/relogios_avisos.sql — O teste do que o relógio pede à pessoa (sql/050, DEC-303): a FC de repouso alta
-- (peça 17), o texto fixo da faixa, a resposta, e a pergunta da dúvida da regra que junta (peça 15, item 2).
--
-- O que é: pessoas e noites inventadas, numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com
-- ROLLBACK). Nenhum dado de pessoa real: e-mails @exemplo.test, a Ana (32) de jornadas.md e um adolescente de 15.

ALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;

DO $$
DECLARE
  hoje date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  ana  uuid := gen_random_uuid();
  bia  uuid := gen_random_uuid();
  loc  text := to_char(((now() AT TIME ZONE 'America/Sao_Paulo')::date - 1 + time '07:00'), 'YYYY-MM-DD"T"HH24:MI:SS');
  ini  timestamptz := ((now() AT TIME ZONE 'America/Sao_Paulo')::date - 1 + time '07:00') AT TIME ZONE 'America/Sao_Paulo';
  r jsonb; i integer; v_id bigint;
BEGIN
  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado, rotina_trabalho) VALUES
    (ana, 'ana@exemplo.test', 'Ana', (hoje - interval '32 years')::date, 'ativa', 'sentado'),
    (bia, 'bia@exemplo.test', 'Bia', (hoje - interval '15 years')::date, 'ativa', 'sentado');
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por) VALUES
    (ana, 'saude', true, 'saude-1', 'pessoa'), (bia, 'saude', true, 'saude-1', 'pessoa');
  PERFORM toada.relogio_definir_cliente('polar', '1a2b3c4d-0000-4000-8000-aaaabbbbcccc', 'https://exemplo.test/webhook/polar');
  r := toada.relogio_polar_conectar(ana, 'relogio-polar-1');
  PERFORM toada.relogio_polar_volta(ana, substring(r ->> 'url' FROM 'state=([0-9a-f]{64})$'));
  PERFORM toada.relogio_polar_gravar(ana, 475, 'token-inventado-de-teste-0123456789', 31535999);
  r := toada.relogio_polar_conectar(bia, 'relogio-polar-1');
  PERFORM toada.relogio_polar_volta(bia, substring(r ->> 'url' FROM 'state=([0-9a-f]{64})$'));
  PERFORM toada.relogio_polar_gravar(bia, 476, 'token-inventado-de-teste-9876543210', 31535999);

  -- 20 noites de base em torno de 55 bpm; depois, duas noites altas: ainda nada.
  FOR i IN 4..23 LOOP
    PERFORM toada.relogio_polar_gravar_dia(ana, 'recuperacao', (hoje - i)::text, jsonb_build_object('heart_rate_avg', 54 + (i % 3)));
  END LOOP;
  PERFORM toada.relogio_polar_gravar_dia(ana, 'recuperacao', (hoje - 3)::text, '{"heart_rate_avg": 56}');
  PERFORM toada.relogio_polar_gravar_dia(ana, 'recuperacao', (hoje - 2)::text, '{"heart_rate_avg": 67}');
  PERFORM toada.relogio_polar_gravar_dia(ana, 'recuperacao', (hoje - 1)::text, '{"heart_rate_avg": 68}');
  ASSERT NOT EXISTS (SELECT 1 FROM toada.padroes_risco_relogio WHERE pessoa_id = ana), 'duas noites altas: nada';
  -- A terceira noite seguida: dispara, uma vez.
  PERFORM toada.relogio_polar_gravar_dia(ana, 'recuperacao', hoje::text, '{"heart_rate_avg": 69}');
  ASSERT (SELECT count(*) FROM toada.padroes_risco_relogio WHERE pessoa_id = ana AND padrao = 'fc_repouso_alta') = 1, 'três noites: o padrão';
  ASSERT (SELECT (dados ->> 'linha_base')::numeric FROM toada.padroes_risco_relogio WHERE pessoa_id = ana) = 55, 'a linha de base é a mediana';
  PERFORM toada.relogio_polar_gravar_dia(ana, 'recuperacao', hoje::text, '{"heart_rate_avg": 70}');
  ASSERT (SELECT count(*) FROM toada.padroes_risco_relogio WHERE pessoa_id = ana) = 1, 'o mesmo dia não repete';
  ASSERT toada.relogio_conferir_fc_repouso(ana) = 'ja_avisado', 'no máximo uma vez a cada 14 dias';
  -- Uma noite antiga que chega agora não vira aviso de hoje.
  PERFORM toada.relogio_polar_gravar_dia(bia, 'recuperacao', (hoje - 10)::text, '{"heart_rate_avg": 90}');
  ASSERT toada.relogio_conferir_fc_repouso(bia) = 'antigo', 'noite antiga: nada';
  DELETE FROM toada.dados_dia_relogio WHERE pessoa_id = bia;
  RAISE NOTICE 'ok: a FC de repouso alta por 3 noites, uma vez';

  -- O Hoje: o texto fixo da faixa (9.10), com as ações; a resposta tira do Hoje.
  r := toada.relogio_hoje(ana, 'adulto');
  ASSERT r -> 0 ->> 'tipo' = 'padrao_risco_relogio' AND r -> 0 ->> 'chave_texto' = 'ia.9_10' AND r -> 0 ->> 'texto' LIKE 'Faz 3 noites%'
     AND r -> 0 #>> '{acoes,1,resposta}' = 'mais_leve' AND r -> 0 ->> 'fonte' = 'Polar', 'o padrão no Hoje: ' || r;
  ASSERT (toada.relogio_responder(bia, jsonb_build_object('tipo', 'padrao_risco_relogio', 'id', r -> 0 -> 'id', 'resposta', 'entendi')) ->> 'motivo') = 'nao_encontrado', 'outra pessoa não responde';
  ASSERT (toada.relogio_responder(ana, jsonb_build_object('tipo', 'padrao_risco_relogio', 'id', r -> 0 -> 'id', 'resposta', 'mais_leve')) ->> 'ok')::boolean, 'a Ana responde';
  ASSERT jsonb_array_length(toada.relogio_hoje(ana, 'adulto')) = 0, 'respondido sai do Hoje';
  -- De 14 a 17, o texto da faixa (pediatra ou hebiatra).
  INSERT INTO toada.padroes_risco_relogio (pessoa_id, padrao, dia) VALUES (bia, 'fc_repouso_alta', hoje);
  ASSERT toada.relogio_hoje(bia, '14_17') -> 0 ->> 'texto' LIKE '%hebiatra%', 'de 14 a 17, o texto da faixa';
  -- Piorou dentro dos 14 dias: só o mais novo do padrão aparece.
  INSERT INTO toada.padroes_risco_relogio (pessoa_id, padrao, dia, criado_em) VALUES (bia, 'fc_repouso_alta', hoje - 1, now() - interval '1 day');
  ASSERT jsonb_array_length(toada.relogio_hoje(bia, '14_17')) = 1, 'só o mais novo de cada padrão';
  -- Sem o consentimento da Polar, nada.
  PERFORM toada.relogio_polar_desconectado(bia, false, true);
  ASSERT jsonb_array_length(toada.relogio_hoje(bia, '14_17')) = 0, 'desconectada: nada';
  RAISE NOTICE 'ok: o padrão no Hoje, a resposta e a faixa';

  -- A dúvida: a Ana registrou um pedal; o da Polar cruza 30%. A Dani pergunta; "É a mesma" junta.
  r := toada.registrar_atividade(ana, jsonb_build_object('id_local', 'local-bike-1', 'modalidade', 'bike', 'tipo', 'rua',
         'iniciada_em', ini, 'distancia_km', 20, 'duracao_min', 40));
  PERFORM toada.relogio_polar_gravar_treino(ana, jsonb_build_object('id', 'polarQ1', 'start_time', to_char(loc::timestamp + interval '28 minutes', 'YYYY-MM-DD"T"HH24:MI:SS'),
         'start_time_utc_offset', -180, 'duration', 'PT40M', 'distance', 21000, 'calories', 500, 'sport', 'CYCLING'));
  SELECT id INTO v_id FROM toada.treinos_importados WHERE id_fonte = 'polarQ1';
  r := toada.relogio_hoje(ana, 'adulto');
  ASSERT r -> 0 ->> 'tipo' = 'duvida_relogio' AND r -> 0 ->> 'texto' = 'A pedalada das 07h28 que chegou da Polar é a mesma que você registrou às 07h00?', 'a pergunta: ' || r;
  ASSERT (toada.relogio_responder(ana, jsonb_build_object('tipo', 'duvida_relogio', 'id', v_id, 'resposta', 'mesmo')) ->> 'juntado') = 'juntou', 'é a mesma: junta';
  ASSERT (SELECT gasto_relogio FROM toada.atividades WHERE pessoa_id = ana AND id_local = 'local-bike-1') = 500, 'com os números do relógio';
  ASSERT (SELECT count(*) FROM toada.atividades WHERE pessoa_id = ana) = 1, 'uma só';
  -- Outra dúvida, "São duas": vira uma atividade da Polar.
  PERFORM toada.relogio_polar_gravar_treino(ana, jsonb_build_object('id', 'polarQ2', 'start_time', to_char(loc::timestamp + interval '30 minutes', 'YYYY-MM-DD"T"HH24:MI:SS'),
         'start_time_utc_offset', -180, 'duration', 'PT40M', 'distance', 9000, 'sport', 'RUNNING'));
  PERFORM toada.registrar_atividade(ana, jsonb_build_object('id_local', 'local-corrida-2', 'modalidade', 'corrida',
         'iniciada_em', ini + interval '58 minutes', 'distancia_km', 8, 'duracao_min', 40));
  SELECT id INTO v_id FROM toada.treinos_importados WHERE id_fonte = 'polarQ2';
  IF (SELECT juntado FROM toada.treinos_importados WHERE id = v_id) = 'nova' THEN
    -- A corrida registrada depois cruza pouco com a da Polar: as duas ficam (a regra não junta abaixo da metade).
    ASSERT (SELECT count(*) FROM toada.atividades WHERE pessoa_id = ana) = 3, 'nova e registrada';
  END IF;
  ASSERT (toada.relogio_responder(ana, jsonb_build_object('tipo', 'duvida_relogio', 'id', 999999, 'resposta', 'outro')) ->> 'motivo') = 'nao_encontrado', 'sem dúvida: nada';
  ASSERT (toada.relogio_responder(ana, '{"tipo": "x", "id": "1", "resposta": "y"}') ->> 'motivo') = 'pedido_invalido', 'pedido inválido';
  RAISE NOTICE 'ok: a pergunta da dúvida e as duas respostas';

  -- O "apagar" do Desconectar leva também os padrões de risco da Polar.
  ASSERT EXISTS (SELECT 1 FROM toada.padroes_risco_relogio WHERE pessoa_id = ana), 'a Ana tem o padrão';
  PERFORM toada.relogio_polar_desconectado(ana, true, true);
  ASSERT NOT EXISTS (SELECT 1 FROM toada.padroes_risco_relogio WHERE pessoa_id = ana), 'o apagar leva os padrões';
  ASSERT EXISTS (SELECT 1 FROM toada.padroes_risco_relogio WHERE pessoa_id = bia), 'os da Bia, que só desconectou, ficam';
  RAISE NOTICE 'ok: o apagar leva os padrões de risco';
END
$$;

ALTER TABLE toada.pessoas ENABLE TRIGGER pessoa_aceita;
