-- testes/sql/relogios_dados.sql — O teste do que chega da Polar (sql/048, DEC-301): o aviso tratado uma vez só, o token
-- só para o endereço da API da Polar, o treino com as amostras e a rota, os dados do dia, o "apagar" do Desconectar, o
-- webhook e a fila de revogar.
--
-- O que é: pessoas e treinos inventados, numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com
-- ROLLBACK). Nenhum dado de pessoa real nem token de verdade: e-mails @exemplo.test, a Ana (32) de jornadas.md.

ALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;

DO $$
DECLARE
  hoje date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  ana  uuid := gen_random_uuid();
  r jsonb;
  t jsonb := '{"id": "aQlC83", "upload_time": "2026-12-08T10:00:00.000Z", "polar_user": "https://www.polaraccesslink.com/v3/users/475",
               "device": "Polar Pacer Pro", "start_time": "2026-12-08T06:30:00", "start_time_utc_offset": -180, "duration": "PT48M12.5S",
               "calories": 520, "distance": 8012.4, "heart_rate": {"average": 148, "maximum": 171}, "sport": "RUNNING",
               "detailed_sport_info": "RUNNING", "running-index": 51, "training_load_pro": {"cardio-load": 88.1, "user-rpe": "UNKNOWN"},
               "heart_rate_zones": [{"index": 1, "lower-limit": 95, "upper-limit": 114, "in-zone": "PT2M"}],
               "samples": [{"recording-rate": 1, "sample-type": "0", "data": "120,122,125"}, {"recording-rate": 1, "sample-type": "1", "data": "10.1,10.4,10.2"}],
               "route": [{"latitude": -27.0, "longitude": -48.6, "time": "PT0S", "satellites": 9, "fix": 3}]}';
BEGIN
  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado, rotina_trabalho)
  VALUES (ana, 'ana@exemplo.test', 'Ana', (hoje - interval '32 years')::date, 'ativa', 'sentado');
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por) VALUES (ana, 'saude', true, 'saude-1', 'pessoa');
  PERFORM toada.relogio_definir_cliente('polar', '1a2b3c4d-0000-4000-8000-aaaabbbbcccc', 'https://exemplo.test/webhook/polar');

  -- Sem conexão, o aviso não busca nada.
  r := toada.relogio_polar_aviso('EXERCISE', 475, 'aQlC83', 'https://www.polaraccesslink.com/v3/exercises/aQlC83', NULL, '2026-12-08T10:00:00Z');
  ASSERT NOT (r ->> 'novo')::boolean AND r ->> 'motivo' = 'sem_conexao', 'sem conexão: ' || r;

  r := toada.relogio_polar_conectar(ana, 'relogio-polar-1');
  PERFORM toada.relogio_polar_volta(ana, substring(r ->> 'url' FROM 'state=([0-9a-f]{64})$'));
  PERFORM toada.relogio_polar_gravar(ana, 475, 'token-inventado-de-teste-0123456789', 31535999);

  -- O aviso: uma vez só; o endereço do treino montado pelo id; o token só para a API da Polar.
  r := toada.relogio_polar_aviso('EXERCISE', 475, 'aQlC84', 'https://outro.exemplo.test/roubar', NULL, '2026-12-08T10:00:00Z');
  ASSERT (r ->> 'novo')::boolean AND r ->> 'url' = 'https://www.polaraccesslink.com/v3/exercises/aQlC84?samples=true&zones=true&route=true'
         AND r ->> 'token' = 'token-inventado-de-teste-0123456789' AND (r ->> 'pessoa_id')::uuid = ana, 'o treino: ' || (r - 'token');
  ASSERT NOT (toada.relogio_polar_aviso('EXERCISE', 475, 'aQlC84', 'https://outro.exemplo.test/roubar', NULL, '2026-12-08T10:00:00Z') ->> 'novo')::boolean, 'o mesmo aviso não vale duas vezes';
  ASSERT toada.relogio_polar_aviso('SLEEP', 475, NULL, 'https://evil.exemplo.test/v3/users/sleep/2026-12-08', '2026-12-08', '2026-12-08T10:00:00Z') ->> 'motivo' = 'aviso_desconhecido', 'endereço fora da Polar: nada';
  ASSERT toada.relogio_polar_aviso('SLEEP', 475, NULL, 'https://www.polaraccesslink.com/v3/../x', '2026-12-08', '2026-12-08T10:00:00Z') ->> 'motivo' = 'aviso_desconhecido', 'sem ..';
  r := toada.relogio_polar_aviso('SLEEP', 475, NULL, 'https://www.polaraccesslink.com/v3/users/sleep/2026-12-08', '2026-12-08', '2026-12-08T10:00:00Z');
  ASSERT (r ->> 'novo')::boolean AND r ->> 'tipo' = 'sono' AND r ->> 'dia' = '2026-12-08', 'o sono: ' || (r - 'token');
  ASSERT NOT (toada.relogio_polar_aviso('SLEEP', 475, NULL, 'https://www.polaraccesslink.com/v3/users/sleep/2026-12-08', '2026-12-08', '2026-12-08T10:00:00Z') ->> 'novo')::boolean, 'o mesmo sono, o mesmo momento: nada';
  ASSERT (toada.relogio_polar_aviso('SLEEP', 475, NULL, 'https://www.polaraccesslink.com/v3/users/sleep/2026-12-08', '2026-12-08', '2026-12-08T14:00:00Z') ->> 'novo')::boolean, 'o sono do mesmo dia que mudou (outro momento) passa';
  ASSERT NOT (toada.relogio_polar_aviso('EXERCISE', 999, 'zzz', NULL, NULL, '2026-12-08T10:00:00Z') ->> 'novo')::boolean, 'outra conta da Polar: nada';
  RAISE NOTICE 'ok: o aviso uma vez só e o token só para a API da Polar';

  -- O treino.
  ASSERT toada.relogio_duracao_s('PT48M12.5S') = 2893 AND toada.relogio_duracao_s('PT1H2M3S') = 3723 AND toada.relogio_duracao_s('x') IS NULL, 'a duração';
  r := toada.relogio_polar_gravar_treino(ana, t);
  ASSERT (r ->> 'ok')::boolean AND (r ->> 'novo')::boolean, 'gravou: ' || r;
  ASSERT (SELECT inicio = '2026-12-08 09:30:00+00' AND duracao_s = 2893 AND distancia_m = 8012.4 AND calorias = 520 AND fc_media = 148
                 AND running_index = 51 AND fonte = 'polar' AND NOT dados ? 'samples' AND NOT dados ? 'route'
            FROM toada.treinos_importados WHERE pessoa_id = ana), 'o resumo do treino';
  ASSERT (SELECT count(*) FROM toada.amostras_treino a JOIN toada.treinos_importados ti ON ti.id = a.treino_id WHERE ti.pessoa_id = ana) = 2, 'as amostras';
  ASSERT EXISTS (SELECT 1 FROM toada.rotas_treino ro JOIN toada.treinos_importados ti ON ti.id = ro.treino_id WHERE ti.pessoa_id = ana), 'a rota';
  ASSERT NOT (toada.relogio_polar_gravar_treino(ana, t) ->> 'novo')::boolean, 'o mesmo treino não duplica';
  ASSERT toada.relogio_polar_gravar_treino(ana, '{"id": "x y"}') ->> 'motivo' = 'treino_invalido', 'treino inválido';
  ASSERT (SELECT ultima_sincronizacao_em IS NOT NULL FROM toada.conexoes_relogio WHERE pessoa_id = ana), 'a última sincronização';
  RAISE NOTICE 'ok: o treino com as amostras e a rota';

  -- Os dados do dia.
  ASSERT (toada.relogio_polar_gravar_dia(ana, 'sono', '2026-12-08', '{"sleep_score": 80}') ->> 'ok')::boolean, 'o sono';
  ASSERT (toada.relogio_polar_gravar_dia(ana, 'sono', '2026-12-08', '{"sleep_score": 82}') ->> 'ok')::boolean, 'o sono de novo';
  ASSERT (SELECT count(*) FROM toada.dados_dia_relogio WHERE pessoa_id = ana) = 1 AND (SELECT dados ->> 'sleep_score' FROM toada.dados_dia_relogio WHERE pessoa_id = ana) = '82', 'o mais novo por dia';
  ASSERT toada.relogio_polar_gravar_dia(ana, 'pressao', NULL, '{}') ->> 'motivo' = 'dado_invalido', 'tipo desconhecido';
  RAISE NOTICE 'ok: os dados do dia';

  -- A conferência diária: as conexões vivas e os treinos que faltam.
  ASSERT (SELECT count(*) FROM toada.relogio_polar_conexoes_vivas() x WHERE (x ->> 'pessoa_id')::uuid = ana) = 1, 'a conexão viva';
  -- A Polar recusou o token (401): a conexão vence, sai das vivas, e V9 mostra "venceu".
  ASSERT (toada.relogio_polar_autorizacao_caiu(ana) ->> 'mudou')::boolean, 'a autorização caiu';
  ASSERT (SELECT count(*) FROM toada.relogio_polar_conexoes_vivas() x WHERE (x ->> 'pessoa_id')::uuid = ana) = 0, 'vencida não é viva';
  ASSERT toada.relogio_estado(ana) #>> '{relogios,0,estado}' = 'venceu', 'V9 vê venceu';
  ASSERT NOT (toada.relogio_polar_autorizacao_caiu(ana) ->> 'mudou')::boolean, 'cair de novo não muda nada';
  UPDATE toada.conexoes_relogio SET vence_em = NULL WHERE pessoa_id = ana;
  ASSERT toada.relogio_polar_treinos_faltando(ana, '["aQlC83", "novo1", "novo1", "x y"]') = '["novo1"]'::jsonb, 'os que faltam';
  RAISE NOTICE 'ok: a conferência dos treinos';

  -- O webhook.
  ASSERT NOT (toada.relogio_polar_chave_webhook() ->> 'tem')::boolean, 'sem webhook';
  ASSERT (toada.relogio_polar_webhook_estado() ->> 'url') = 'https://exemplo.test/webhook/polar', 'o endereço';
  ASSERT (toada.relogio_polar_webhook_gravar('wh-1', 'chave-inventada-de-teste-abcdef') ->> 'ok')::boolean, 'grava o webhook';
  ASSERT toada.relogio_polar_chave_webhook() ->> 'chave' = 'chave-inventada-de-teste-abcdef', 'a chave decifrada';
  ASSERT (SELECT position('chave-inventada' IN chave_cifrada) = 0 FROM toada.relogio_webhook), 'a chave cifrada';
  RAISE NOTICE 'ok: o webhook';

  -- Desconectar e apagar: tudo o que veio sai.
  PERFORM toada.relogio_polar_desconectado(ana, true, true);
  ASSERT NOT EXISTS (SELECT 1 FROM toada.treinos_importados WHERE pessoa_id = ana) AND NOT EXISTS (SELECT 1 FROM toada.dados_dia_relogio WHERE pessoa_id = ana)
         AND NOT EXISTS (SELECT 1 FROM toada.amostras_treino) AND NOT EXISTS (SELECT 1 FROM toada.rotas_treino), 'apagou tudo';
  ASSERT (SELECT count(*) FROM toada.relogio_polar_conexoes_vivas()) = 0, 'sem conexão viva';
  RAISE NOTICE 'ok: o apagar do Desconectar';

  -- A fila de revogar: 7 tentativas e desiste, com a falha ao administrador.
  INSERT INTO toada.relogio_revogar (fabricante, usuario_fabricante, token_cifrado) VALUES ('polar', 475, toada.relogio_cifrar('token-inventado-de-teste-0123456789'));
  ASSERT (SELECT x ->> 'token' FROM toada.relogio_revogar_pendentes() x LIMIT 1) = 'token-inventado-de-teste-0123456789', 'a fila decifrada';
  FOR i IN 1..6 LOOP PERFORM toada.relogio_revogar_resultado((SELECT id FROM toada.relogio_revogar LIMIT 1), false); END LOOP;
  ASSERT (toada.relogio_revogar_resultado((SELECT id FROM toada.relogio_revogar LIMIT 1), false) ->> 'desistiu')::boolean, 'desiste na 7ª';
  ASSERT EXISTS (SELECT 1 FROM toada.falhas WHERE tipo = 'polar_revogar_7_tentativas'), 'a falha ao administrador';
  RAISE NOTICE 'ok: a fila de revogar';
END
$$;

ALTER TABLE toada.pessoas ENABLE TRIGGER pessoa_aceita;
