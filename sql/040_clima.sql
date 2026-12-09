-- 040_clima.sql — O clima do dia pela cidade da pessoa (entrega 3, PR E3-3; DEC-252).
--
-- O que é: a cidade da pessoa (cidade de dados.md: o nome, o estado e as coordenadas do Open-Meteo, com duas casas,
--   que é o centro da cidade), o clima do dia por cidade (clima_dia de dados.md: a máxima, a mínima, a umidade e a
--   chance de chuva, sem pessoa_id) e as funções do workflow 63: ver, salvar e apagar a cidade; as cidades para buscar
--   às 5h; gravar o que o Open-Meteo devolveu; e o clima de hoje de uma pessoa. A toada.cardio_de_hoje (sql/039) passa
--   a levar o clima no "Antes de sair" de T5: a máxima muda a água e o sal (a regra do limite 8 já está na
--   toada.preparo_do_dia); sem cidade, uma linha que convida a dizer.
-- Quem usa: o workflow 63 (POST /cidade e /cidade/salvar; todo dia às 5h, o clima); o 42 (POST /cardio/hoje, pela
--   toada.cardio_de_hoje). O teste é o testes/sql/clima.sql.
-- Pode rodar de novo: sim (IF NOT EXISTS, CREATE OR REPLACE).
-- Esquema: toada. Dono: toada_n8n. A cidade é dado pessoal (não sensível); fica na Política (o PR par do toada). Só o
--   nome e as coordenadas da cidade saem para o Open-Meteo; nenhum dado da pessoa. A exclusão da conta apaga a cidade
--   (ON DELETE CASCADE); a toada.meus_dados recebe a cidade no mesmo PR que recebe as atividades (DEC-250).
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. A cidade da pessoa e o clima do dia por cidade
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.cidades_pessoa (
  pessoa_id     uuid          PRIMARY KEY REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  nome          text          NOT NULL CHECK (length(nome) BETWEEN 1 AND 80),
  estado        text          CHECK (length(estado) <= 40),
  latitude      numeric(5,2)  NOT NULL CHECK (latitude BETWEEN -34 AND 6),
  longitude     numeric(5,2)  NOT NULL CHECK (longitude BETWEEN -74 AND -28),
  atualizada_em timestamptz   NOT NULL DEFAULT now()
);
COMMENT ON TABLE toada.cidades_pessoa IS 'A cidade da pessoa, para o clima do dia (cidade de dados.md, DEC-252). Uma por pessoa; dita no T5, "Aos poucos".';
COMMENT ON COLUMN toada.cidades_pessoa.pessoa_id IS 'De quem é a cidade.';
COMMENT ON COLUMN toada.cidades_pessoa.nome IS 'O nome da cidade, como o Open-Meteo devolveu ("Florianópolis").';
COMMENT ON COLUMN toada.cidades_pessoa.estado IS 'O estado, como o Open-Meteo devolveu ("Santa Catarina"); vazio quando não veio.';
COMMENT ON COLUMN toada.cidades_pessoa.latitude IS 'A latitude do centro da cidade, com duas casas (só no Brasil).';
COMMENT ON COLUMN toada.cidades_pessoa.longitude IS 'A longitude do centro da cidade, com duas casas (só no Brasil).';
COMMENT ON COLUMN toada.cidades_pessoa.atualizada_em IS 'Quando a pessoa disse ou mudou a cidade.';

CREATE TABLE IF NOT EXISTS toada.clima_dia (
  latitude    numeric(5,2)  NOT NULL,
  longitude   numeric(5,2)  NOT NULL,
  dia         date          NOT NULL,
  temp_max    numeric(4,1)  NOT NULL CHECK (temp_max BETWEEN -30 AND 60),
  temp_min    numeric(4,1)  CHECK (temp_min BETWEEN -30 AND 60),
  umidade_max smallint      CHECK (umidade_max BETWEEN 0 AND 100),
  chuva_prob  smallint      CHECK (chuva_prob BETWEEN 0 AND 100),
  buscado_em  timestamptz   NOT NULL DEFAULT now(),
  PRIMARY KEY (latitude, longitude, dia)
);
COMMENT ON TABLE toada.clima_dia IS 'O clima de um dia numa cidade (clima_dia de dados.md, DEC-252), do Open-Meteo, pelo workflow 63 às 5h. Sem pessoa_id; fica o de hoje e dos 2 dias antes; o mais velho sai quando o dia novo entra.';
COMMENT ON COLUMN toada.clima_dia.latitude IS 'A latitude da cidade, com duas casas (a mesma da toada.cidades_pessoa).';
COMMENT ON COLUMN toada.clima_dia.longitude IS 'A longitude da cidade, com duas casas.';
COMMENT ON COLUMN toada.clima_dia.dia IS 'O dia da previsão (Brasília).';
COMMENT ON COLUMN toada.clima_dia.temp_max IS 'A temperatura máxima do dia, em °C.';
COMMENT ON COLUMN toada.clima_dia.temp_min IS 'A temperatura mínima do dia, em °C.';
COMMENT ON COLUMN toada.clima_dia.umidade_max IS 'A umidade relativa máxima do dia, em %.';
COMMENT ON COLUMN toada.clima_dia.chuva_prob IS 'A maior chance de chuva do dia, em %.';
COMMENT ON COLUMN toada.clima_dia.buscado_em IS 'Quando o 63 buscou.';

-- ---------------------------------------------------------------------------------------------------------------
-- 2. Ver, salvar e apagar a cidade (o passo de T5)
-- ---------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION toada.cidade_json(p_c toada.cidades_pessoa)
RETURNS jsonb
LANGUAGE sql IMMUTABLE
AS $fn$ SELECT CASE WHEN p_c.pessoa_id IS NULL THEN NULL ELSE jsonb_strip_nulls(jsonb_build_object('nome', p_c.nome, 'estado', p_c.estado)) END; $fn$;
COMMENT ON FUNCTION toada.cidade_json(toada.cidades_pessoa) IS 'A cidade como o app mostra: o nome e o estado (as coordenadas não saem).';

CREATE OR REPLACE FUNCTION toada.ver_cidade(p_pessoa uuid)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_m text := toada.pode_gravar_saude(p_pessoa);
  v_c toada.cidades_pessoa;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  SELECT * INTO v_c FROM toada.cidades_pessoa WHERE pessoa_id = p_pessoa;
  RETURN jsonb_build_object('ok', true, 'cidade', toada.cidade_json(v_c));
END
$fn$;
COMMENT ON FUNCTION toada.ver_cidade(uuid) IS 'Workflow 63 (POST /cidade): a cidade da pessoa, ou null.';

-- { nome, estado, latitude, longitude } (o que o 63 achou no Open-Meteo), ou { apagar: true }.
-- { nao_achou: true }: o 63 buscou e o Open-Meteo não achou a cidade no Brasil.
CREATE OR REPLACE FUNCTION toada.salvar_cidade(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_m   text := toada.pode_gravar_saude(p_pessoa);
  v_c   toada.cidades_pessoa;
  v_lat numeric;
  v_lon numeric;
  v_nome text := btrim(coalesce(p_dados ->> 'nome', ''));
  v_est  text := nullif(btrim(coalesce(p_dados ->> 'estado', '')), '');
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  IF jsonb_typeof(p_dados) IS DISTINCT FROM 'object' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'pedido_invalido'); END IF;
  IF (p_dados ->> 'apagar') = 'true' THEN
    DELETE FROM toada.cidades_pessoa WHERE pessoa_id = p_pessoa;
    RETURN jsonb_build_object('ok', true, 'cidade', NULL);
  END IF;
  IF (p_dados ->> 'nao_achou') = 'true' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'cidade_nao_achada'); END IF;
  IF jsonb_typeof(p_dados -> 'latitude') IS DISTINCT FROM 'number' OR jsonb_typeof(p_dados -> 'longitude') IS DISTINCT FROM 'number' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'cidade_nao_achada');
  END IF;
  v_lat := round((p_dados ->> 'latitude')::numeric, 2);
  v_lon := round((p_dados ->> 'longitude')::numeric, 2);
  IF v_lat NOT BETWEEN -34 AND 6 OR v_lon NOT BETWEEN -74 AND -28 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'cidade_nao_achada'); END IF;
  IF length(v_nome) NOT BETWEEN 1 AND 80 OR length(coalesce(v_est, '')) > 40 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'pedido_invalido'); END IF;
  INSERT INTO toada.cidades_pessoa (pessoa_id, nome, estado, latitude, longitude, atualizada_em)
  VALUES (p_pessoa, v_nome, v_est, v_lat, v_lon, now())
  ON CONFLICT (pessoa_id) DO UPDATE SET nome = EXCLUDED.nome, estado = EXCLUDED.estado, latitude = EXCLUDED.latitude,
    longitude = EXCLUDED.longitude, atualizada_em = now()
  RETURNING * INTO v_c;
  RETURN jsonb_build_object('ok', true, 'cidade', toada.cidade_json(v_c));
END
$fn$;
COMMENT ON FUNCTION toada.salvar_cidade(uuid, jsonb) IS 'Workflow 63 (POST /cidade/salvar): grava a cidade que o 63 achou no Open-Meteo (só no Brasil), ou apaga com { apagar: true }. Devolve o nome e o estado.';

-- ---------------------------------------------------------------------------------------------------------------
-- 3. O clima do dia (o 63 às 5h) e o clima de hoje de uma pessoa
-- ---------------------------------------------------------------------------------------------------------------
-- As cidades das pessoas com corrida, caminhada ou bike no plano, sem o clima de hoje ainda.
CREATE OR REPLACE FUNCTION toada.cidades_para_clima()
RETURNS TABLE (latitude numeric, longitude numeric)
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT DISTINCT c.latitude, c.longitude
    FROM toada.cidades_pessoa c
   WHERE EXISTS (SELECT 1 FROM toada.planos_cardio p WHERE p.pessoa_id = c.pessoa_id)
     AND NOT EXISTS (SELECT 1 FROM toada.clima_dia d WHERE d.latitude = c.latitude AND d.longitude = c.longitude AND d.dia = toada.hoje_brasilia())
   ORDER BY 1, 2
   LIMIT 500;
$fn$;
COMMENT ON FUNCTION toada.cidades_para_clima() IS 'Workflow 63 (todo dia às 5h): as cidades (só as coordenadas) de quem tem corrida, caminhada ou bike no plano e ainda sem o clima de hoje; até 500 por rodada.';

-- [ { latitude, longitude, dia, temp_max, temp_min, umidade_max, chuva_prob } ]: grava o que o Open-Meteo devolveu e
-- tira o que tem mais de 3 dias. O que vier fora do lugar ou do número é pulado.
CREATE OR REPLACE FUNCTION toada.gravar_clima(p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_n integer := 0;
  v_i jsonb;
  v_dia date;
BEGIN
  IF jsonb_typeof(p_dados) IS DISTINCT FROM 'array' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'pedido_invalido'); END IF;
  FOR v_i IN SELECT x FROM jsonb_array_elements(p_dados) x LIMIT 500 LOOP
    CONTINUE WHEN jsonb_typeof(v_i -> 'latitude') IS DISTINCT FROM 'number' OR jsonb_typeof(v_i -> 'longitude') IS DISTINCT FROM 'number'
      OR jsonb_typeof(v_i -> 'temp_max') IS DISTINCT FROM 'number' OR coalesce(v_i ->> 'dia', '') !~ '^\d{4}-\d{2}-\d{2}$';
    CONTINUE WHEN (v_i ->> 'temp_max')::numeric NOT BETWEEN -30 AND 60
      OR (v_i ->> 'latitude')::numeric NOT BETWEEN -34 AND 6 OR (v_i ->> 'longitude')::numeric NOT BETWEEN -74 AND -28;
    -- Uma data que não existe (2026-02-31) é pulada, sem derrubar o resto.
    BEGIN
      v_dia := (v_i ->> 'dia')::date;
    EXCEPTION WHEN others THEN
      CONTINUE;
    END;
    INSERT INTO toada.clima_dia (latitude, longitude, dia, temp_max, temp_min, umidade_max, chuva_prob, buscado_em)
    VALUES (round((v_i ->> 'latitude')::numeric, 2), round((v_i ->> 'longitude')::numeric, 2), v_dia,
            round((v_i ->> 'temp_max')::numeric, 1),
            CASE WHEN jsonb_typeof(v_i -> 'temp_min') = 'number' AND (v_i ->> 'temp_min')::numeric BETWEEN -30 AND 60 THEN round((v_i ->> 'temp_min')::numeric, 1) END,
            CASE WHEN jsonb_typeof(v_i -> 'umidade_max') = 'number' AND (v_i ->> 'umidade_max')::numeric BETWEEN 0 AND 100 THEN round((v_i ->> 'umidade_max')::numeric) END,
            CASE WHEN jsonb_typeof(v_i -> 'chuva_prob') = 'number' AND (v_i ->> 'chuva_prob')::numeric BETWEEN 0 AND 100 THEN round((v_i ->> 'chuva_prob')::numeric) END,
            now())
    ON CONFLICT (latitude, longitude, dia) DO UPDATE SET temp_max = EXCLUDED.temp_max, temp_min = EXCLUDED.temp_min,
      umidade_max = EXCLUDED.umidade_max, chuva_prob = EXCLUDED.chuva_prob, buscado_em = now();
    v_n := v_n + 1;
  END LOOP;
  -- Fica o clima de hoje e dos 2 dias antes (3 dias ao todo).
  DELETE FROM toada.clima_dia WHERE dia < toada.hoje_brasilia() - 2;
  RETURN jsonb_build_object('ok', true, 'gravados', v_n);
END
$fn$;
COMMENT ON FUNCTION toada.gravar_clima(jsonb) IS 'Workflow 63 (todo dia às 5h): grava o clima do dia de cada cidade e tira o que passou de 3 dias (hoje e os 2 antes ficam).';

-- { cidade: { nome, estado }, temp_max, temp_min, umidade_max, chuva_prob } de hoje; só { cidade } sem a previsão;
-- '{}' sem cidade.
CREATE OR REPLACE FUNCTION toada.clima_de_hoje(p_pessoa uuid)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT coalesce((
    SELECT jsonb_build_object('cidade', toada.cidade_json(c))
           || coalesce((SELECT jsonb_strip_nulls(jsonb_build_object('temp_max', d.temp_max, 'temp_min', d.temp_min,
                                  'umidade_max', d.umidade_max, 'chuva_prob', d.chuva_prob))
                          FROM toada.clima_dia d
                         WHERE d.latitude = c.latitude AND d.longitude = c.longitude AND d.dia = toada.hoje_brasilia()), '{}')
      FROM toada.cidades_pessoa c WHERE c.pessoa_id = p_pessoa), '{}');
$fn$;
COMMENT ON FUNCTION toada.clima_de_hoje(uuid) IS 'O clima de hoje na cidade da pessoa (DEC-252): a cidade e a previsão; só a cidade quando a previsão não chegou; vazio sem cidade.';

-- "Clima em Florianópolis: máxima de 31 °C, com calor; chance de chuva de 70%".
CREATE OR REPLACE FUNCTION toada.clima_texto(p_clima jsonb)
RETURNS text
LANGUAGE sql IMMUTABLE
AS $fn$
  SELECT 'Clima em ' || (p_clima -> 'cidade' ->> 'nome') || ': máxima de ' || replace(round((p_clima ->> 'temp_max')::numeric)::text, '.', ',') || ' °C'
         || CASE WHEN (p_clima ->> 'temp_max')::numeric >= 30 THEN ', com calor: prefira o começo da manhã ou o fim da tarde'
                 WHEN (p_clima ->> 'temp_max')::numeric < 12 THEN ', frio: aqueça mais antes de começar'
                 ELSE '' END
         || CASE WHEN (p_clima ->> 'chuva_prob')::numeric >= 60 THEN '; chance de chuva de ' || (p_clima ->> 'chuva_prob') || '%' ELSE '' END;
$fn$;
COMMENT ON FUNCTION toada.clima_texto(jsonb) IS 'A linha do clima no "Antes de sair" de T5 (DEC-252): a máxima, o calor (30 °C ou mais) ou o frio e a chuva provável.';

-- ---------------------------------------------------------------------------------------------------------------
-- 4. T5 com o clima (troca a toada.cardio_de_hoje do sql/039)
-- ---------------------------------------------------------------------------------------------------------------
-- { modalidade (opcional: corrida, caminhada ou bike; sem ela, a primeira que ainda tem sessão na semana) }
CREATE OR REPLACE FUNCTION toada.cardio_de_hoje(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_m     text := toada.pode_gravar_saude(p_pessoa);
  v_r     jsonb;
  v_sem   jsonb;
  v_mod   text := nullif(p_dados ->> 'modalidade', '');
  v_m2    jsonb;
  v_ses   jsonb;
  v_min   numeric;
  v_ritmo numeric;
  v_clima jsonb;
  v_prep  jsonb;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  IF v_mod IS NOT NULL AND v_mod NOT IN ('corrida', 'caminhada', 'bike') THEN RETURN jsonb_build_object('ok', false, 'motivo', 'modalidade_invalida'); END IF;
  v_r := toada.restricoes(p_pessoa);
  -- O alerta que para o treino (dor no peito, rabdomiólise, sofrimento): T5 não mostra sessão; o Hoje já mostra o texto.
  IF (v_r ->> 'treino_bloqueado')::boolean THEN RETURN jsonb_build_object('ok', true, 'bloqueado', true); END IF;
  v_sem := toada.cardio_semana(p_pessoa);
  IF v_sem = '{}' THEN RETURN jsonb_build_object('ok', true, 'sem_cardio', true); END IF;
  IF v_mod IS NULL THEN
    SELECT key INTO v_mod FROM jsonb_each(v_sem) WHERE (value ->> 'feitas')::integer < (value ->> 'total')::integer
     ORDER BY array_position(ARRAY['corrida', 'bike', 'caminhada'], key) LIMIT 1;
    v_mod := coalesce(v_mod, (SELECT key FROM jsonb_each(v_sem) ORDER BY array_position(ARRAY['corrida', 'bike', 'caminhada'], key) LIMIT 1));
  END IF;
  v_m2 := v_sem -> v_mod;
  IF v_m2 IS NULL THEN RETURN jsonb_build_object('ok', true, 'sem_cardio', true, 'modalidade', v_mod); END IF;
  SELECT s INTO v_ses FROM jsonb_array_elements(v_m2 -> 'sessoes') s WHERE NOT (s ->> 'feita')::boolean ORDER BY (s ->> 'ordem')::integer LIMIT 1;
  -- Os minutos estimados, para o preparo: o alvo em minutos; ou os km pelo ritmo médio das corridas dos últimos 30
  -- dias (sem nenhuma, 7 min/km).
  IF v_ses IS NOT NULL THEN
    v_min := (v_ses ->> 'alvo_min')::numeric;
    IF v_min IS NULL AND v_ses ? 'alvo_km' THEN
      SELECT sum(a.duracao_min) / nullif(sum(a.distancia_km), 0) INTO v_ritmo FROM toada.atividades a
       WHERE a.pessoa_id = p_pessoa AND a.modalidade = v_mod AND a.dia > toada.hoje_brasilia() - 30 AND a.distancia_km > 0;
      v_min := (v_ses ->> 'alvo_km')::numeric * least(greatest(coalesce(v_ritmo, 7), 3), 12);
    END IF;
  END IF;
  -- O clima do dia na cidade da pessoa (DEC-252): muda a água e o sal do preparo; sem cidade, o convite para dizer.
  v_clima := toada.clima_de_hoje(p_pessoa);
  IF v_ses IS NULL THEN
    v_prep := '[]';
  ELSE
    v_prep := toada.preparo_do_dia(p_pessoa, v_min, (v_clima ->> 'temp_max')::numeric);
    v_prep := v_prep || jsonb_build_array(CASE
      WHEN v_clima ? 'temp_max' THEN jsonb_build_object('chave', 'clima', 'texto', toada.clima_texto(v_clima))
      WHEN v_clima ? 'cidade' THEN jsonb_build_object('chave', 'clima', 'texto', 'Clima: a previsão de hoje ainda não chegou')
      ELSE jsonb_build_object('chave', 'cidade', 'texto', 'Clima: diga a sua cidade') END);
  END IF;
  RETURN jsonb_build_object('ok', true, 'modalidade', v_mod,
    'modalidades', (SELECT jsonb_agg(key ORDER BY array_position(ARRAY['corrida', 'bike', 'caminhada'], key)) FROM jsonb_each(v_sem)),
    'semana', v_m2 - 'sessoes', 'sessoes', v_m2 -> 'sessoes',
    -- A próxima sessão da semana que ainda não foi feita (DEC-250); vazia quando a semana está feita.
    'sessao', v_ses,
    'minutos_estimados', round(v_min),
    'preparo', v_prep,
    'cidade', v_clima -> 'cidade',
    'modo_cuidado', (v_r ->> 'modo_cuidado')::boolean);
END
$fn$;
COMMENT ON FUNCTION toada.cardio_de_hoje(uuid, jsonb) IS 'Workflow 42 (POST /cardio/hoje, T5): a próxima sessão da semana que ainda não foi feita, na modalidade pedida (ou na primeira que ainda tem sessão), com o que fazer, a zona pela fala, a semana e o preparo do dia, com o clima da cidade (DEC-252; sql/040). Com o treino parado por um alerta, só { bloqueado }.';

REVOKE ALL ON TABLE toada.cidades_pessoa, toada.clima_dia FROM PUBLIC;
