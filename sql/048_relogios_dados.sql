-- 048_relogios_dados.sql — O que chega da Polar: o treino importado, as amostras, a rota e os dados do dia (DEC-301).
--
-- O que é: as tabelas do que a Polar manda (dados.md; arquitetura.md, "Relógios"), sempre com a fonte (o fabricante,
--   DEC-085), e as funções do webhook 45 (conferir a assinatura, anotar o aviso uma vez só, gravar o treino e os dados do
--   dia) e da conferência diária 49 (cadastrar e religar o webhook na Polar, buscar o treino que o webhook perdeu e
--   revogar os tokens da fila). A rota nunca vai à IA. O que a pessoa registrou à mão e a regra que junta entram no
--   sql/049 (o 47).
-- Quem usa: os workflows 45 e 49; o 43 (o "apagar" do Desconectar) pela toada.relogio_apagar_importados.
-- Pode rodar de novo: sim (IF NOT EXISTS, CREATE OR REPLACE).
-- Esquema: toada. Dono: toada_n8n. Dados de saúde (LGPD, art. 11): só com o consentimento relogio_polar e o de saúde;
--   apagam em cascata na exclusão da conta.
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. As tabelas
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.relogio_eventos_vistos (
  chave     text PRIMARY KEY CHECK (chave ~ '^[0-9a-f]{64}$'),
  visto_em  timestamptz NOT NULL DEFAULT now()
);
COMMENT ON TABLE  toada.relogio_eventos_vistos IS 'Cada aviso do webhook da Polar tratado uma vez só (arquitetura.md, 45). Só o resumo; sai depois de 30 dias.';
COMMENT ON COLUMN toada.relogio_eventos_vistos.chave IS 'O SHA-256 do evento, do id da pessoa na Polar, da entidade e da data.';
COMMENT ON COLUMN toada.relogio_eventos_vistos.visto_em IS 'Quando chegou.';

CREATE TABLE IF NOT EXISTS toada.treinos_importados (
  id               bigserial PRIMARY KEY,
  pessoa_id        uuid NOT NULL REFERENCES toada.pessoas(id) ON DELETE CASCADE,
  fonte            text NOT NULL DEFAULT 'polar' CHECK (fonte IN ('polar')),
  id_fonte         text NOT NULL CHECK (id_fonte ~ '^[A-Za-z0-9_-]{1,64}$'),
  esporte          text,
  esporte_detalhe  text,
  inicio           timestamptz NOT NULL,
  fuso_min         smallint,
  duracao_s        integer CHECK (duracao_s >= 0),
  distancia_m      numeric(10,1) CHECK (distancia_m >= 0),
  calorias         integer CHECK (calorias >= 0),
  fc_media         smallint,
  fc_max           smallint,
  running_index    smallint,
  carga            jsonb,
  zonas            jsonb,
  aparelho         text,
  dados            jsonb NOT NULL DEFAULT '{}'::jsonb,
  recebido_em      timestamptz NOT NULL DEFAULT now(),
  UNIQUE (pessoa_id, fonte, id_fonte)
);
COMMENT ON TABLE  toada.treinos_importados IS 'Cada treino que chegou do relógio, cru (DEC-082, DEC-301). O que a pessoa vê passa pela regra que junta (sql/049, o 47); de 14 a 17, as calorias ficam guardadas e nunca aparecem (DEC-083).';
COMMENT ON COLUMN toada.treinos_importados.id IS 'O número do treino no Toada.';
COMMENT ON COLUMN toada.treinos_importados.pessoa_id IS 'A pessoa. Apaga em cascata.';
COMMENT ON COLUMN toada.treinos_importados.fonte IS 'De onde veio: polar (DEC-085: todo número daqui aparece com "Polar").';
COMMENT ON COLUMN toada.treinos_importados.id_fonte IS 'O id do treino na Polar (o exerciseHashId).';
COMMENT ON COLUMN toada.treinos_importados.esporte IS 'O esporte da Polar (sport), em maiúsculas, como veio (RUNNING, CYCLING...).';
COMMENT ON COLUMN toada.treinos_importados.esporte_detalhe IS 'O esporte detalhado da Polar (detailed_sport_info).';
COMMENT ON COLUMN toada.treinos_importados.inicio IS 'O início, em UTC (start_time com o start_time_utc_offset).';
COMMENT ON COLUMN toada.treinos_importados.fuso_min IS 'O fuso do relógio no treino, em minutos (start_time_utc_offset).';
COMMENT ON COLUMN toada.treinos_importados.duracao_s IS 'A duração, em segundos (duration, ISO 8601).';
COMMENT ON COLUMN toada.treinos_importados.distancia_m IS 'A distância, em metros.';
COMMENT ON COLUMN toada.treinos_importados.calorias IS 'As calorias do relógio (kcal). O número do Toada é calculado pelo 47 (DEC-081).';
COMMENT ON COLUMN toada.treinos_importados.fc_media IS 'A FC média (bpm).';
COMMENT ON COLUMN toada.treinos_importados.fc_max IS 'A FC máxima (bpm).';
COMMENT ON COLUMN toada.treinos_importados.running_index IS 'O Running Index da Polar, quando vem (olhar a tendência de 4 semanas, não a corrida isolada).';
COMMENT ON COLUMN toada.treinos_importados.carga IS 'training_load e training_load_pro da Polar (carga cardio, muscular, percebida e o esforço que a pessoa deu no relógio).';
COMMENT ON COLUMN toada.treinos_importados.zonas IS 'O tempo em cada zona de FC, com os limites (heart_rate_zones).';
COMMENT ON COLUMN toada.treinos_importados.aparelho IS 'O relógio usado (device).';
COMMENT ON COLUMN toada.treinos_importados.dados IS 'O resto do que veio (as fontes de energia, o clube...), sem as amostras e sem a rota.';
COMMENT ON COLUMN toada.treinos_importados.recebido_em IS 'Quando chegou ao Toada.';
CREATE INDEX IF NOT EXISTS treinos_importados_pessoa ON toada.treinos_importados (pessoa_id, inicio DESC);

CREATE TABLE IF NOT EXISTS toada.amostras_treino (
  treino_id    bigint NOT NULL REFERENCES toada.treinos_importados(id) ON DELETE CASCADE,
  tipo         smallint NOT NULL CHECK (tipo BETWEEN 0 AND 30),
  intervalo_s  integer CHECK (intervalo_s >= 0),
  valores      text NOT NULL CHECK (valores ~ '^[0-9.,eE+-]*$' AND length(valores) <= 2000000),
  PRIMARY KEY (treino_id, tipo)
);
COMMENT ON TABLE  toada.amostras_treino IS 'As amostras de um treino, uma linha por tipo (DEC-082): 0 FC, 1 velocidade, 2 cadência da bike, 3 altitude, 4 potência, 5 índice de pedalada, 6 equilíbrio, 7 pressão do ar, 8 cadência de corrida, 9 temperatura, 10 distância, 11 intervalo RR.';
COMMENT ON COLUMN toada.amostras_treino.treino_id IS 'O treino (apaga em cascata).';
COMMENT ON COLUMN toada.amostras_treino.tipo IS 'O sample-type da Polar (a lista no comentário da tabela).';
COMMENT ON COLUMN toada.amostras_treino.intervalo_s IS 'De quantos em quantos segundos (recording-rate; o RR vem por batimento, 0).';
COMMENT ON COLUMN toada.amostras_treino.valores IS 'Os valores como a Polar manda: números separados por vírgula, na ordem.';

CREATE TABLE IF NOT EXISTS toada.rotas_treino (
  treino_id  bigint PRIMARY KEY REFERENCES toada.treinos_importados(id) ON DELETE CASCADE,
  pontos     jsonb NOT NULL
);
COMMENT ON TABLE  toada.rotas_treino IS 'O percurso (GPS) de um treino. Nunca vai à IA nem a outra pessoa (DEC-082, DEC-086).';
COMMENT ON COLUMN toada.rotas_treino.treino_id IS 'O treino (apaga em cascata).';
COMMENT ON COLUMN toada.rotas_treino.pontos IS 'Os pontos como a Polar manda (latitude, longitude, tempo, satélites).';

CREATE TABLE IF NOT EXISTS toada.dados_dia_relogio (
  pessoa_id    uuid NOT NULL REFERENCES toada.pessoas(id) ON DELETE CASCADE,
  fonte        text NOT NULL DEFAULT 'polar' CHECK (fonte IN ('polar')),
  tipo         text NOT NULL CHECK (tipo IN ('sono', 'recuperacao', 'atividade', 'fc_continua', 'fisico', 'sleepwise')),
  dia          date NOT NULL,
  dados        jsonb NOT NULL,
  recebido_em  timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (pessoa_id, fonte, tipo, dia)
);
COMMENT ON TABLE  toada.dados_dia_relogio IS 'O que o relógio dá por dia, cru (DEC-082): o sono, a recuperação da noite (Nightly Recharge), a atividade, a FC contínua, os dados físicos e o SleepWise. A Dani associa e explica, nunca diagnostica.';
COMMENT ON COLUMN toada.dados_dia_relogio.pessoa_id IS 'A pessoa. Apaga em cascata.';
COMMENT ON COLUMN toada.dados_dia_relogio.fonte IS 'polar (DEC-085).';
COMMENT ON COLUMN toada.dados_dia_relogio.tipo IS 'sono (SLEEP), recuperacao (NIGHTLY_RECHARGE), atividade (ACTIVITY_SUMMARY), fc_continua (CONTINUOUS_HEART_RATE), fisico (PHYSICAL_INFORMATION) ou sleepwise.';
COMMENT ON COLUMN toada.dados_dia_relogio.dia IS 'O dia a que o dado se refere (a data do aviso ou do próprio dado).';
COMMENT ON COLUMN toada.dados_dia_relogio.dados IS 'O JSON da Polar, como veio.';
COMMENT ON COLUMN toada.dados_dia_relogio.recebido_em IS 'A última vez que chegou (a Polar manda de novo quando muda).';

REVOKE ALL ON TABLE toada.relogio_eventos_vistos, toada.treinos_importados, toada.amostras_treino, toada.rotas_treino,
  toada.dados_dia_relogio FROM PUBLIC;

-- ---------------------------------------------------------------------------------------------------------------
-- 2. O webhook 45
-- ---------------------------------------------------------------------------------------------------------------

-- A chave de assinatura do webhook, decifrada, só para o 45 conferir o HMAC.
CREATE OR REPLACE FUNCTION toada.relogio_polar_chave_webhook()
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT coalesce((SELECT jsonb_build_object('tem', true, 'chave', toada.relogio_decifrar(w.chave_cifrada)) FROM toada.relogio_webhook w WHERE w.fabricante = 'polar'),
                  jsonb_build_object('tem', false));
$fn$;
COMMENT ON FUNCTION toada.relogio_polar_chave_webhook() IS 'Workflow 45: a chave de assinatura do webhook da Polar, decifrada, para conferir o HMAC SHA-256 de cada aviso (DEC-301).';

-- O endereço do dado que o aviso aponta, só na API da Polar (o token nunca vai a outro lugar).
CREATE OR REPLACE FUNCTION toada.relogio_polar_endereco(p_evento text, p_entidade text, p_url text)
RETURNS text
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE
    WHEN p_evento = 'EXERCISE' AND p_entidade ~ '^[A-Za-z0-9_-]{1,64}$'
      THEN 'https://www.polaraccesslink.com/v3/exercises/' || p_entidade || '?samples=true&zones=true&route=true'
    WHEN p_url ~ '^https://www\.polaraccesslink\.com/v3/[A-Za-z0-9/_.-]{1,200}(\?[A-Za-z0-9=&_.-]{0,200})?$' AND p_url !~ '\.\.'
      THEN p_url
  END;
$fn$;
COMMENT ON FUNCTION toada.relogio_polar_endereco(text, text, text) IS 'O endereço do dado de um aviso: o treino montado pelo id; os outros, só se o endereço do aviso é da API da Polar (o token da pessoa não vai a outro lugar, DEC-301).';

-- Anota o aviso (uma vez só: o mesmo evento, a mesma entidade e o mesmo momento do aviso; o dado do dia que muda
-- chega de novo com outro momento e passa) e devolve o que o 45 busca: a pessoa, o token decifrado e o endereço. Sem conexão viva, sem
-- consentimento ou já visto: novo = false, e o 45 não busca nada.
CREATE OR REPLACE FUNCTION toada.relogio_polar_aviso(p_evento text, p_usuario bigint, p_entidade text, p_url text, p_dia text, p_momento text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_tipo  text := CASE p_evento WHEN 'EXERCISE' THEN 'treino' WHEN 'SLEEP' THEN 'sono' WHEN 'NIGHTLY_RECHARGE' THEN 'recuperacao'
                    WHEN 'ACTIVITY_SUMMARY' THEN 'atividade' WHEN 'CONTINUOUS_HEART_RATE' THEN 'fc_continua'
                    WHEN 'PHYSICAL_INFORMATION' THEN 'fisico' WHEN 'SLEEP_WISE_CIRCADIAN_BEDTIME' THEN 'sleepwise'
                    WHEN 'SLEEP_WISE_ALERTNESS' THEN 'sleepwise' END;
  v_url   text := toada.relogio_polar_endereco(p_evento, p_entidade, p_url);
  v_chave text := toada.hash_hex('polar-aviso:' || coalesce(p_evento, '') || '|' || coalesce(p_usuario::text, '') || '|'
                                 || coalesce(p_entidade, '') || '|' || coalesce(p_dia, '') || '|' || coalesce(p_url, '') || '|'
                                 || coalesce(p_momento, ''));
  v_c     record;
BEGIN
  IF v_tipo IS NULL OR v_url IS NULL OR p_usuario IS NULL THEN RETURN jsonb_build_object('ok', true, 'novo', false, 'motivo', 'aviso_desconhecido'); END IF;
  DELETE FROM toada.relogio_eventos_vistos e WHERE e.visto_em < now() - interval '30 days';
  INSERT INTO toada.relogio_eventos_vistos (chave) VALUES (v_chave) ON CONFLICT DO NOTHING;
  IF NOT FOUND THEN RETURN jsonb_build_object('ok', true, 'novo', false, 'motivo', 'ja_visto'); END IF;
  SELECT c.pessoa_id, toada.relogio_decifrar(t.token_cifrado) AS token INTO v_c
    FROM toada.conexoes_relogio c
    JOIN toada.tokens_relogio t ON t.pessoa_id = c.pessoa_id AND t.fabricante = c.fabricante
    JOIN toada.pessoas p ON p.id = c.pessoa_id AND p.estado = 'ativa'
   WHERE c.fabricante = 'polar' AND c.estado = 'conectada' AND c.usuario_fabricante = p_usuario
     AND (c.vence_em IS NULL OR c.vence_em > now());
  IF v_c.pessoa_id IS NULL OR NOT toada.relogio_consentido(v_c.pessoa_id) THEN
    RETURN jsonb_build_object('ok', true, 'novo', false, 'motivo', 'sem_conexao');
  END IF;
  RETURN jsonb_build_object('ok', true, 'novo', true, 'tipo', v_tipo, 'pessoa_id', v_c.pessoa_id, 'token', v_c.token, 'url', v_url,
                            'dia', CASE WHEN p_dia ~ '^\d{4}-\d{2}-\d{2}$' THEN p_dia END);
END
$fn$;
COMMENT ON FUNCTION toada.relogio_polar_aviso(text, bigint, text, text, text, text) IS 'Workflow 45: anota o aviso uma vez só (com o momento do aviso, que a assinatura cobre) e devolve a pessoa, o token (decifrado, só para buscar o dado) e o endereço na API da Polar. Sem conexão viva (ou com a autorização vencida) ou sem consentimento, nada (DEC-301).';

-- A duração ISO 8601 da Polar (PT1H2M3.5S) em segundos.
CREATE OR REPLACE FUNCTION toada.relogio_duracao_s(p text)
RETURNS integer
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE WHEN p ~ '^P(\d+D)?T?(\d+H)?(\d+M)?([\d.]+S)?$' THEN
    round(coalesce(substring(p FROM '(\d+)D')::numeric, 0) * 86400 + coalesce(substring(p FROM '(\d+)H')::numeric, 0) * 3600
          + coalesce(substring(p FROM 'T(?:\d+H)?(\d+)M')::numeric, 0) * 60 + coalesce(substring(p FROM '([\d.]+)S')::numeric, 0))::integer END;
$fn$;
COMMENT ON FUNCTION toada.relogio_duracao_s(text) IS 'A duração ISO 8601 da Polar em segundos (vazio se o formato não é o esperado).';

-- O treino que a Polar devolveu (GET /v3/exercises/{id}?samples&zones&route): grava o resumo, as amostras e a rota.
CREATE OR REPLACE FUNCTION toada.relogio_polar_gravar_treino(p_pessoa uuid, p_t jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_id     bigint;
  v_novo   boolean;
  v_fuso   integer := CASE WHEN p_t ->> 'start_time_utc_offset' ~ '^-?\d{1,4}$' THEN (p_t ->> 'start_time_utc_offset')::integer END;
  v_inicio timestamptz;
  v_a      jsonb;
BEGIN
  IF p_t IS NULL OR jsonb_typeof(p_t) <> 'object' OR coalesce(p_t ->> 'id', '') !~ '^[A-Za-z0-9_-]{1,64}$'
     OR coalesce(p_t ->> 'start_time', '') !~ '^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'treino_invalido');
  END IF;
  IF NOT EXISTS (SELECT 1 FROM toada.conexoes_relogio c WHERE c.pessoa_id = p_pessoa AND c.fabricante = 'polar' AND c.estado = 'conectada')
     OR NOT toada.relogio_consentido(p_pessoa) THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sem_conexao');
  END IF;
  -- A Polar manda a hora local do relógio, sem fuso, e o fuso à parte (em minutos). Sem o fuso, supõe o de Brasília
  -- (-180) e o fuso_min fica vazio, para se saber que foi suposto.
  v_inicio := (left(p_t ->> 'start_time', 19))::timestamp AT TIME ZONE 'UTC' - make_interval(mins => coalesce(v_fuso, -180));

  INSERT INTO toada.treinos_importados AS ti (pessoa_id, fonte, id_fonte, esporte, esporte_detalhe, inicio, fuso_min, duracao_s, distancia_m,
                                              calorias, fc_media, fc_max, running_index, carga, zonas, aparelho, dados)
  VALUES (p_pessoa, 'polar', p_t ->> 'id', left(p_t ->> 'sport', 60), left(p_t ->> 'detailed_sport_info', 80), v_inicio, v_fuso,
          toada.relogio_duracao_s(p_t ->> 'duration'),
          CASE WHEN p_t ->> 'distance' ~ '^\d+(\.\d+)?$' THEN round((p_t ->> 'distance')::numeric, 1) END,
          CASE WHEN p_t ->> 'calories' ~ '^\d+(\.\d+)?$' THEN round((p_t ->> 'calories')::numeric)::integer END,
          CASE WHEN p_t #>> '{heart_rate,average}' ~ '^\d{1,3}$' THEN (p_t #>> '{heart_rate,average}')::smallint END,
          CASE WHEN p_t #>> '{heart_rate,maximum}' ~ '^\d{1,3}$' THEN (p_t #>> '{heart_rate,maximum}')::smallint END,
          CASE WHEN p_t ->> 'running-index' ~ '^\d{1,3}$' THEN (p_t ->> 'running-index')::smallint END,
          nullif(jsonb_strip_nulls(jsonb_build_object('training_load', p_t -> 'training_load', 'training_load_pro', p_t -> 'training_load_pro')), '{}'::jsonb),
          p_t -> 'heart_rate_zones', left(p_t ->> 'device', 80),
          p_t - ARRAY['samples', 'route', 'heart_rate_zones', 'polar_user', 'id', 'upload_time'])
  ON CONFLICT (pessoa_id, fonte, id_fonte) DO UPDATE SET recebido_em = now()
  RETURNING ti.id, (xmax = 0) INTO v_id, v_novo;

  IF v_novo THEN
    FOR v_a IN SELECT x FROM jsonb_array_elements(CASE WHEN jsonb_typeof(p_t -> 'samples') = 'array' THEN p_t -> 'samples' ELSE '[]'::jsonb END) x LOOP
      IF v_a ->> 'sample-type' ~ '^\d{1,2}$' AND coalesce(v_a ->> 'data', '') ~ '^[0-9.,eE+-]*$' THEN
        INSERT INTO toada.amostras_treino (treino_id, tipo, intervalo_s, valores)
        VALUES (v_id, (v_a ->> 'sample-type')::smallint,
                CASE WHEN v_a ->> 'recording-rate' ~ '^\d+$' THEN (v_a ->> 'recording-rate')::integer END, left(v_a ->> 'data', 2000000))
        ON CONFLICT DO NOTHING;
      END IF;
    END LOOP;
    IF jsonb_typeof(p_t -> 'route') = 'array' AND jsonb_array_length(p_t -> 'route') > 0 THEN
      INSERT INTO toada.rotas_treino (treino_id, pontos) VALUES (v_id, p_t -> 'route') ON CONFLICT DO NOTHING;
    END IF;
  END IF;
  UPDATE toada.conexoes_relogio c SET ultima_sincronizacao_em = now() WHERE c.pessoa_id = p_pessoa AND c.fabricante = 'polar';
  RETURN jsonb_build_object('ok', true, 'treino_id', v_id, 'novo', v_novo);
END
$fn$;
COMMENT ON FUNCTION toada.relogio_polar_gravar_treino(uuid, jsonb) IS 'Workflows 45 e 49: grava o treino da Polar (o resumo, as amostras e a rota), uma vez só por id. Devolve o número e se é novo; o 47 junta com o que a pessoa registrou (DEC-301).';

-- Os dados do dia (sono, recuperação, atividade, FC contínua, físico, SleepWise), como vieram.
CREATE OR REPLACE FUNCTION toada.relogio_polar_gravar_dia(p_pessoa uuid, p_tipo text, p_dia text, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_dia date;
BEGIN
  IF p_tipo NOT IN ('sono', 'recuperacao', 'atividade', 'fc_continua', 'fisico', 'sleepwise') OR p_dados IS NULL
     OR jsonb_typeof(p_dados) NOT IN ('object', 'array') OR length(p_dados::text) > 2000000 THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido');
  END IF;
  IF NOT EXISTS (SELECT 1 FROM toada.conexoes_relogio c WHERE c.pessoa_id = p_pessoa AND c.fabricante = 'polar' AND c.estado = 'conectada')
     OR NOT toada.relogio_consentido(p_pessoa) THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sem_conexao');
  END IF;
  v_dia := CASE WHEN p_dia ~ '^\d{4}-\d{2}-\d{2}$' THEN p_dia::date
                WHEN coalesce(p_dados ->> 'date', p_dados ->> 'created', '') ~ '^\d{4}-\d{2}-\d{2}' THEN left(coalesce(p_dados ->> 'date', p_dados ->> 'created'), 10)::date
                ELSE (now() AT TIME ZONE 'America/Sao_Paulo')::date END;
  INSERT INTO toada.dados_dia_relogio (pessoa_id, fonte, tipo, dia, dados) VALUES (p_pessoa, 'polar', p_tipo, v_dia, p_dados)
  ON CONFLICT (pessoa_id, fonte, tipo, dia) DO UPDATE SET dados = EXCLUDED.dados, recebido_em = now();
  UPDATE toada.conexoes_relogio c SET ultima_sincronizacao_em = now() WHERE c.pessoa_id = p_pessoa AND c.fabricante = 'polar';
  RETURN jsonb_build_object('ok', true, 'dia', v_dia);
END
$fn$;
COMMENT ON FUNCTION toada.relogio_polar_gravar_dia(uuid, text, text, jsonb) IS 'Workflow 45: grava um dado do dia da Polar (sono, recuperação, atividade, FC contínua, físico ou SleepWise), o mais novo por dia (DEC-301).';

-- O "apagar" do Desconectar (DEC-086): tudo o que veio do relógio. Os padrões e as análises (os SQL seguintes) acrescentam
-- as tabelas deles aqui.
CREATE OR REPLACE FUNCTION toada.relogio_apagar_importados(p_pessoa uuid, p_fabricante text)
RETURNS integer
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  n integer; m integer;
BEGIN
  DELETE FROM toada.treinos_importados t WHERE t.pessoa_id = p_pessoa AND t.fonte = p_fabricante;
  GET DIAGNOSTICS n = ROW_COUNT;
  DELETE FROM toada.dados_dia_relogio d WHERE d.pessoa_id = p_pessoa AND d.fonte = p_fabricante;
  GET DIAGNOSTICS m = ROW_COUNT;
  RETURN n + m;
END
$fn$;
COMMENT ON FUNCTION toada.relogio_apagar_importados(uuid, text) IS 'Apaga os treinos (com as amostras e a rota) e os dados do dia que vieram do relógio: o "apagar" do Desconectar (DEC-086, DEC-301).';

-- ---------------------------------------------------------------------------------------------------------------
-- 3. A conferência diária 49
-- ---------------------------------------------------------------------------------------------------------------

-- O que o 49 precisa para cuidar do webhook: o endereço que ele cadastra e se já tem a chave guardada.
CREATE OR REPLACE FUNCTION toada.relogio_polar_webhook_estado()
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT jsonb_build_object('tem_cliente', k.fabricante IS NOT NULL, 'url', k.webhook_url,
                            'tem_chave', w.fabricante IS NOT NULL, 'webhook_id', w.webhook_id)
    FROM (SELECT 1) um
    LEFT JOIN toada.relogio_cliente k ON k.fabricante = 'polar'
    LEFT JOIN toada.relogio_webhook w ON w.fabricante = 'polar';
$fn$;
COMMENT ON FUNCTION toada.relogio_polar_webhook_estado() IS 'Workflow 49: o endereço do webhook a cadastrar na Polar e se a chave já está guardada (DEC-301).';

-- O webhook criado agora: a Polar mostra a chave uma vez só; ela fica cifrada.
CREATE OR REPLACE FUNCTION toada.relogio_polar_webhook_gravar(p_id text, p_chave text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
BEGIN
  IF coalesce(p_id, '') !~ '^[A-Za-z0-9_-]{1,100}$' OR length(coalesce(p_chave, '')) NOT BETWEEN 16 AND 400 THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'webhook_invalido');
  END IF;
  INSERT INTO toada.relogio_webhook (fabricante, webhook_id, chave_cifrada) VALUES ('polar', p_id, toada.relogio_cifrar(p_chave))
  ON CONFLICT (fabricante) DO UPDATE SET webhook_id = EXCLUDED.webhook_id, chave_cifrada = EXCLUDED.chave_cifrada, ativo = true,
                                         criado_em = now(), conferido_em = now();
  RETURN jsonb_build_object('ok', true);
END
$fn$;
COMMENT ON FUNCTION toada.relogio_polar_webhook_gravar(text, text) IS 'Workflow 49: guarda o id e a chave de assinatura (cifrada) do webhook que acabou de criar na Polar (DEC-301).';

CREATE OR REPLACE FUNCTION toada.relogio_polar_webhook_conferido(p_ativo boolean)
RETURNS jsonb
LANGUAGE sql VOLATILE
SET search_path = toada, public
AS $fn$
  UPDATE toada.relogio_webhook w SET ativo = coalesce(p_ativo, w.ativo), conferido_em = now() WHERE w.fabricante = 'polar';
  SELECT jsonb_build_object('ok', true);
$fn$;
COMMENT ON FUNCTION toada.relogio_polar_webhook_conferido(boolean) IS 'Workflow 49: anota a conferência do webhook (ligado ou religado).';

-- As conexões vivas, com o token decifrado, para o 49 buscar os treinos dos últimos 30 dias que o webhook perdeu.
CREATE OR REPLACE FUNCTION toada.relogio_polar_conexoes_vivas()
RETURNS SETOF jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT jsonb_build_object('pessoa_id', c.pessoa_id, 'token', toada.relogio_decifrar(t.token_cifrado))
    FROM toada.conexoes_relogio c
    JOIN toada.tokens_relogio t ON t.pessoa_id = c.pessoa_id AND t.fabricante = c.fabricante
    JOIN toada.pessoas p ON p.id = c.pessoa_id AND p.estado = 'ativa'
   WHERE c.fabricante = 'polar' AND c.estado = 'conectada' AND (c.vence_em IS NULL OR c.vence_em > now())
     AND toada.relogio_consentido(c.pessoa_id);
$fn$;
COMMENT ON FUNCTION toada.relogio_polar_conexoes_vivas() IS 'Workflow 49: as conexões da Polar que valem (com o token decifrado, só para buscar os treinos), uma linha por pessoa (DEC-301).';

-- Dos treinos que a Polar lista, os que o Toada ainda não tem.
CREATE OR REPLACE FUNCTION toada.relogio_polar_treinos_faltando(p_pessoa uuid, p_ids jsonb)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT coalesce(jsonb_agg(x.id), '[]'::jsonb)
    FROM (SELECT DISTINCT e #>> '{}' AS id FROM jsonb_array_elements(CASE WHEN jsonb_typeof(p_ids) = 'array' THEN p_ids ELSE '[]'::jsonb END) e) x
   WHERE x.id ~ '^[A-Za-z0-9_-]{1,64}$'
     AND NOT EXISTS (SELECT 1 FROM toada.treinos_importados t WHERE t.pessoa_id = p_pessoa AND t.fonte = 'polar' AND t.id_fonte = x.id);
$fn$;
COMMENT ON FUNCTION toada.relogio_polar_treinos_faltando(uuid, jsonb) IS 'Workflow 49: dos ids de treino que a Polar lista, os que ainda não chegaram (DEC-301).';

-- A fila de revogar (sql/047): o 49 revoga na Polar e anota.
CREATE OR REPLACE FUNCTION toada.relogio_revogar_pendentes()
RETURNS SETOF jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT jsonb_build_object('id', r.id, 'usuario', r.usuario_fabricante, 'token', toada.relogio_decifrar(r.token_cifrado))
    FROM toada.relogio_revogar r WHERE r.fabricante = 'polar' ORDER BY r.id LIMIT 100;
$fn$;
COMMENT ON FUNCTION toada.relogio_revogar_pendentes() IS 'Workflow 49: os tokens da fila de revogar, decifrados só para o DELETE /v3/users/{id} (DEC-300).';

CREATE OR REPLACE FUNCTION toada.relogio_revogar_resultado(p_id bigint, p_revogou boolean)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_tent integer;
BEGIN
  IF p_revogou THEN
    DELETE FROM toada.relogio_revogar r WHERE r.id = p_id;
    RETURN jsonb_build_object('ok', true, 'saiu', true);
  END IF;
  UPDATE toada.relogio_revogar r SET tentativas = r.tentativas + 1 WHERE r.id = p_id RETURNING r.tentativas INTO v_tent;
  IF v_tent >= 7 THEN
    DELETE FROM toada.relogio_revogar r WHERE r.id = p_id;
    PERFORM toada.registrar_falha('49 - Treino - Conferência dos relógios', 'Revogar na Polar', 'polar_revogar_7_tentativas');
    RETURN jsonb_build_object('ok', true, 'saiu', true, 'desistiu', true);
  END IF;
  RETURN jsonb_build_object('ok', true, 'saiu', false);
END
$fn$;
COMMENT ON FUNCTION toada.relogio_revogar_resultado(bigint, boolean) IS 'Workflow 49: revogou, sai da fila; não revogou, tenta no dia seguinte; depois de 7 tentativas, sai e a falha vai ao administrador (DEC-018, DEC-300).';

-- A Polar recusou o token (401: a pessoa revogou pelo Polar Flow): a conexão passa a "venceu" (V9 pede para conectar
-- de novo) e o 45 e o 49 deixam de usar o token, sem falha repetida todo dia ao administrador.
CREATE OR REPLACE FUNCTION toada.relogio_polar_autorizacao_caiu(p_pessoa uuid)
RETURNS jsonb
LANGUAGE sql
SET search_path = toada, public
AS $fn$
  WITH x AS (
    UPDATE toada.conexoes_relogio c SET vence_em = now()
     WHERE c.pessoa_id = p_pessoa AND c.fabricante = 'polar' AND c.estado = 'conectada' AND (c.vence_em IS NULL OR c.vence_em > now())
    RETURNING 1)
  SELECT jsonb_build_object('ok', true, 'mudou', EXISTS (SELECT 1 FROM x));
$fn$;
COMMENT ON FUNCTION toada.relogio_polar_autorizacao_caiu(uuid) IS 'Workflows 45 e 49: a Polar respondeu 401 com o token da pessoa; a conexão vence agora e V9 mostra "A autorização venceu" (DEC-301).';

REVOKE ALL ON FUNCTION toada.relogio_polar_autorizacao_caiu(uuid), toada.relogio_polar_chave_webhook(), toada.relogio_polar_endereco(text, text, text),
  toada.relogio_polar_aviso(text, bigint, text, text, text, text), toada.relogio_duracao_s(text), toada.relogio_polar_gravar_treino(uuid, jsonb),
  toada.relogio_polar_gravar_dia(uuid, text, text, jsonb), toada.relogio_apagar_importados(uuid, text), toada.relogio_polar_webhook_estado(),
  toada.relogio_polar_webhook_gravar(text, text), toada.relogio_polar_webhook_conferido(boolean), toada.relogio_polar_conexoes_vivas(),
  toada.relogio_polar_treinos_faltando(uuid, jsonb), toada.relogio_revogar_pendentes(), toada.relogio_revogar_resultado(bigint, boolean) FROM PUBLIC;
