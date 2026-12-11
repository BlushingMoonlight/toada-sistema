-- sql/049_relogios_juntar.sql — A regra que junta o treino do relógio com o que a pessoa registrou (peça 15 de motor.md,
-- DEC-087) e os dois números das calorias (peça 16, DEC-081), na entrega 3 (a Polar, a sessão F; DEC-302).
--
-- O que é: a ligação de cada treino importado (sql/048) com a atividade dela (toada.atividades, o SQL das atividades da sessão C, #178), o número de
-- calorias do relógio ao lado do do Toada e o combinado. Dois gatilhos fazem tudo sozinhos:
--   - chegou um treino da Polar (45 ou 49): junta com a atividade que a pessoa registrou, ou cria uma com a fonte
--     "polar";
--   - a pessoa registrou uma atividade (42) depois de o treino ter chegado: junta com a que veio da Polar, e a dela fica.
-- Nunca conta duas vezes: o mesmo treino é um registro só.
-- Quem usa: os gatilhos (o 45 e o 49 gravam o treino; o 42 grava a atividade); o 43 pelo "apagar" do Desconectar.
-- Pode rodar de novo: sim (IF NOT EXISTS, CREATE OR REPLACE, DROP TRIGGER IF EXISTS).
-- Esquema: toada. Dono: toada_n8n. Dado de saúde (LGPD, art. 11). Depende do SQL das atividades (sessão C, #178) e do sql/048.
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. As colunas
-- ---------------------------------------------------------------------------------------------------------------
ALTER TABLE toada.treinos_importados ADD COLUMN IF NOT EXISTS atividade_id uuid REFERENCES toada.atividades(id) ON DELETE SET NULL;
ALTER TABLE toada.treinos_importados ADD COLUMN IF NOT EXISTS juntado text CHECK (juntado IN ('nova', 'juntou', 'duvida', 'fora'));
ALTER TABLE toada.treinos_importados ADD COLUMN IF NOT EXISTS antes jsonb;
COMMENT ON COLUMN toada.treinos_importados.atividade_id IS 'A atividade em que o treino entrou (a criada ou a que a pessoa registrou), ou, na dúvida, a que talvez seja a mesma (DEC-302).';
COMMENT ON COLUMN toada.treinos_importados.juntado IS 'nova (virou uma atividade com a fonte polar), juntou (completou a que a pessoa registrou), duvida (cruzam de 20% até a metade: conta só a dela até a Dani perguntar) ou fora (musculação e esportes que não são corrida, caminhada, bike nem outra; fica só aqui).';
COMMENT ON COLUMN toada.treinos_importados.antes IS 'No "juntou": os números que a pessoa tinha registrado, para voltar a eles se ela apagar os dados da Polar.';
CREATE INDEX IF NOT EXISTS treinos_importados_atividade ON toada.treinos_importados (atividade_id) WHERE atividade_id IS NOT NULL;

ALTER TABLE toada.atividades ADD COLUMN IF NOT EXISTS gasto_relogio integer CHECK (gasto_relogio BETWEEN 0 AND 20000);
COMMENT ON COLUMN toada.atividades.gasto_relogio IS 'As calorias que o relógio mandou (gasto_atividade_relogio, com a fonte "Polar", DEC-085). O combinado sai da toada.gasto_atividade (DEC-081).';

-- ---------------------------------------------------------------------------------------------------------------
-- 2. As regras fixas
-- ---------------------------------------------------------------------------------------------------------------
-- O esporte da Polar na modalidade do Toada. Musculação (e o que não se encaixa como atividade) fica de fora: vazio.
CREATE OR REPLACE FUNCTION toada.relogio_modalidade(p_esporte text, p_detalhe text)
RETURNS text
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE
    WHEN s ~ '(STRENGTH|WEIGHT|GYM|CROSSFIT|CORE|FUNCTIONAL)' THEN NULL
    WHEN s ~ 'RUN' THEN 'corrida'
    WHEN s ~ '(WALK|HIK)' THEN 'caminhada'
    WHEN s ~ '(BIK|CYCL|SPINNING)' THEN 'bike'
    ELSE 'outra' END
  FROM (SELECT upper(coalesce(p_detalhe, '') || ' ' || coalesce(p_esporte, '')) AS s) x;
$fn$;
COMMENT ON FUNCTION toada.relogio_modalidade(text, text) IS 'O esporte da Polar (sport, detailed_sport_info) na modalidade do Toada; musculação fica de fora (vazio) e entra pela entrega da musculação (DEC-302).';

-- O tipo da bike pelo esporte da Polar (os outros, vazio: quem diz o tipo é a pessoa).
CREATE OR REPLACE FUNCTION toada.relogio_tipo_bike(p_detalhe text)
RETURNS text
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE WHEN upper(coalesce(p_detalhe, '')) ~ '(INDOOR|SPINNING)' THEN 'ergometrica'
              WHEN upper(coalesce(p_detalhe, '')) ~ 'MOUNTAIN' THEN 'trilha'
              WHEN upper(coalesce(p_detalhe, '')) ~ 'ROAD' THEN 'estrada' END;
$fn$;
COMMENT ON FUNCTION toada.relogio_tipo_bike(text) IS 'Na bike, o tipo pelo esporte da Polar (indoor: ergométrica; mountain: trilha; road: estrada).';

-- Quanto dois treinos se cruzam: o tempo junto sobre a duração do mais curto (0 a 1). Corrida e caminhada são o mesmo
-- grupo (peça 15).
CREATE OR REPLACE FUNCTION toada.relogio_cruzamento(p_mod_a text, p_ini_a timestamptz, p_min_a numeric,
                                                    p_mod_b text, p_ini_b timestamptz, p_min_b numeric)
RETURNS numeric
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE
    WHEN (CASE WHEN p_mod_a IN ('corrida', 'caminhada') THEN 'pe' ELSE p_mod_a END)
         IS DISTINCT FROM (CASE WHEN p_mod_b IN ('corrida', 'caminhada') THEN 'pe' ELSE p_mod_b END) THEN 0
    WHEN least(p_min_a, p_min_b) IS NULL OR least(p_min_a, p_min_b) <= 0 THEN 0
    ELSE greatest(0, extract(epoch FROM least(p_ini_a + make_interval(secs => p_min_a * 60), p_ini_b + make_interval(secs => p_min_b * 60))
                                         - greatest(p_ini_a, p_ini_b)) / 60) / least(p_min_a, p_min_b) END;
$fn$;
COMMENT ON FUNCTION toada.relogio_cruzamento(text, timestamptz, numeric, text, timestamptz, numeric) IS 'Peça 15 (DEC-087): quanto dois treinos da mesma modalidade se cruzam, sobre o mais curto. Metade ou mais: é o mesmo; de 20% até a metade: dúvida.';

-- O gasto combinado (peça 16, DEC-081): perto (a diferença até 25% do menor), a média; longe, o menor. Só um: ele.
CREATE OR REPLACE FUNCTION toada.gasto_atividade(p_toada integer, p_relogio integer)
RETURNS integer
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE
    WHEN p_toada IS NULL THEN p_relogio
    WHEN p_relogio IS NULL THEN p_toada
    WHEN abs(p_toada - p_relogio) <= 0.25 * least(p_toada, p_relogio) THEN round((p_toada + p_relogio) / 2.0)::integer
    ELSE least(p_toada, p_relogio) END;
$fn$;
COMMENT ON FUNCTION toada.gasto_atividade(integer, integer) IS 'Peça 16 (DEC-081, proposta do rascunho do protocolo): o gasto combinado do Toada e do relógio; perto, a média; longe, o menor (protege a meta de um número inflado). De 14 a 17, quem mostra esconde (DEC-063).';

-- ---------------------------------------------------------------------------------------------------------------
-- 3. Juntar
-- ---------------------------------------------------------------------------------------------------------------
-- Põe na atividade o que o relógio mede (a duração, a distância, a FC, a hora do começo e as calorias dele); o que a
-- pessoa diz (o esforço, o tipo, a observação) fica. O MET e o gasto do Toada saem de novo pela conta do 42.
-- Se um número medido não passa na conferência (o GPS que pulou), nenhum dos medidos entra; só a FC e as calorias.
CREATE OR REPLACE FUNCTION toada.relogio_por_na_atividade(p_atividade uuid, p_importado bigint)
RETURNS void
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  a   toada.atividades;
  t   toada.treinos_importados;
  v_kcal integer;
  v_d jsonb := '{}';
  v_c jsonb;
BEGIN
  SELECT * INTO a FROM toada.atividades WHERE id = p_atividade;
  SELECT * INTO t FROM toada.treinos_importados WHERE id = p_importado;
  IF a.id IS NULL OR t.id IS NULL THEN RETURN; END IF;
  -- De 14 a 17, nenhuma caloria na atividade (DEC-063): o número da Polar fica só em treinos_importados.
  SELECT CASE WHEN toada.faixa_etaria(p.data_nascimento) = '18+' AND t.calorias BETWEEN 0 AND 20000 THEN t.calorias END
    INTO v_kcal FROM toada.pessoas p WHERE p.id = a.pessoa_id;
  IF t.duracao_s >= 60 AND t.duracao_s <= 86400 THEN v_d := v_d || jsonb_build_object('duracao_min', round(t.duracao_s / 60.0, 1)); END IF;
  IF t.distancia_m > 10 AND t.distancia_m <= 400000 THEN v_d := v_d || jsonb_build_object('distancia_km', round(t.distancia_m / 1000.0, 2)); END IF;
  IF t.fc_media BETWEEN 30 AND 240 THEN v_d := v_d || jsonb_build_object('fc_media', t.fc_media); END IF;
  v_c := toada.atividade_conferida(a.pessoa_id, v_d, a);
  IF v_c ? 'motivo' THEN
    -- Um número do relógio que não passa (o GPS que pulou): fica o da pessoa; a FC e as calorias entram.
    UPDATE toada.atividades SET fc_media = coalesce((v_d ->> 'fc_media')::smallint, fc_media),
           gasto_relogio = v_kcal, fonte = 'polar', atualizada_em = now()
     WHERE id = a.id;
    RETURN;
  END IF;
  UPDATE toada.atividades
     SET iniciada_em = t.inicio, dia = (t.inicio AT TIME ZONE 'America/Sao_Paulo')::date,
         duracao_min = (v_c ->> 'duracao_min')::numeric, distancia_km = (v_c ->> 'distancia_km')::numeric,
         fc_media = (v_c ->> 'fc_media')::numeric::smallint, met = (v_c ->> 'met')::numeric,
         gasto_toada = (v_c ->> 'gasto_toada')::numeric::integer, peso_usado_kg = (v_c ->> 'peso_usado_kg')::numeric,
         gasto_relogio = v_kcal, fonte = 'polar', atualizada_em = now()
   WHERE id = a.id;
END
$fn$;
COMMENT ON FUNCTION toada.relogio_por_na_atividade(uuid, bigint) IS 'Peça 15 (DEC-087): o relógio vale para o que ele mede; a pessoa, para o que ela diz. A atividade passa a citar a Polar (DEC-085).';

-- Um treino que chegou: acha a atividade da pessoa que é o mesmo treino, ou cria uma.
CREATE OR REPLACE FUNCTION toada.relogio_juntar_treino(p_importado bigint)
RETURNS text
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  t     toada.treinos_importados;
  v_mod text;
  v_min numeric;
  v_x   numeric;
  v_id  uuid;
BEGIN
  SELECT * INTO t FROM toada.treinos_importados WHERE id = p_importado;
  IF t.id IS NULL OR t.juntado IS NOT NULL THEN RETURN coalesce(t.juntado, 'sem_treino'); END IF;
  -- Uma de cada vez por pessoa, o mesmo bloqueio do registrar_atividade (42): o 42 e o 45 ao mesmo tempo esperam um ao
  -- outro, e o segundo já enxerga o primeiro (nunca conta duas vezes).
  PERFORM 1 FROM toada.pessoas WHERE id = t.pessoa_id FOR NO KEY UPDATE;
  v_mod := toada.relogio_modalidade(t.esporte, t.esporte_detalhe);
  v_min := round(coalesce(t.duracao_s, 0) / 60.0, 1);
  IF v_mod IS NULL OR v_min < 1 OR v_min > 1440 THEN
    UPDATE toada.treinos_importados SET juntado = 'fora' WHERE id = t.id;
    RETURN 'fora';
  END IF;
  -- A atividade da pessoa que mais cruza (a que ela registrou e que ainda não tem treino do relógio).
  SELECT a.id, toada.relogio_cruzamento(a.modalidade, a.iniciada_em, a.duracao_min, v_mod, t.inicio, v_min)
    INTO v_id, v_x
    FROM toada.atividades a
   WHERE a.pessoa_id = t.pessoa_id AND a.fonte = 'pessoa'
     AND a.iniciada_em BETWEEN t.inicio - interval '1 day' AND t.inicio + interval '1 day'
     AND NOT EXISTS (SELECT 1 FROM toada.treinos_importados o WHERE o.atividade_id = a.id AND o.juntado IN ('nova', 'juntou'))
   ORDER BY 2 DESC, a.criada_em LIMIT 1;
  IF v_id IS NOT NULL AND v_x >= 0.5 THEN
    UPDATE toada.treinos_importados
       SET juntado = 'juntou', atividade_id = v_id,
           antes = (SELECT jsonb_build_object('iniciada_em', a.iniciada_em, 'dia', a.dia, 'duracao_min', a.duracao_min,
                      'distancia_km', a.distancia_km, 'fc_media', a.fc_media, 'met', a.met, 'gasto_toada', a.gasto_toada,
                      'peso_usado_kg', a.peso_usado_kg) FROM toada.atividades a WHERE a.id = v_id)
     WHERE id = t.id;
    PERFORM toada.relogio_por_na_atividade(v_id, t.id);
    RETURN 'juntou';
  END IF;
  IF v_id IS NOT NULL AND v_x >= 0.2 THEN
    -- Cruzam pouco: conta só a dela até a Dani perguntar (peça 15, item 2).
    UPDATE toada.treinos_importados SET juntado = 'duvida', atividade_id = v_id WHERE id = t.id;
    RETURN 'duvida';
  END IF;
  -- Nenhuma: uma atividade nova, com a fonte "polar". Os números do relógio entram pela mesma conta.
  INSERT INTO toada.atividades (pessoa_id, id_local, modalidade, tipo, iniciada_em, dia, duracao_min, fonte)
  VALUES (t.pessoa_id, 'polar-t' || t.id, v_mod, CASE WHEN v_mod = 'bike' THEN toada.relogio_tipo_bike(t.esporte_detalhe) END,
          t.inicio, (t.inicio AT TIME ZONE 'America/Sao_Paulo')::date, v_min, 'polar')
  ON CONFLICT (pessoa_id, id_local) DO NOTHING
  RETURNING id INTO v_id;
  IF v_id IS NULL THEN
    SELECT id INTO v_id FROM toada.atividades WHERE pessoa_id = t.pessoa_id AND id_local = 'polar-t' || t.id AND fonte = 'polar';
    -- O id_local já é de uma atividade da pessoa: nada é sobrescrito (o gatilho registra a falha).
    IF v_id IS NULL THEN RAISE EXCEPTION 'id_local ocupado' USING ERRCODE = '23505'; END IF;
  END IF;
  UPDATE toada.treinos_importados SET juntado = 'nova', atividade_id = v_id WHERE id = t.id;
  PERFORM toada.relogio_por_na_atividade(v_id, t.id);
  RETURN 'nova';
END
$fn$;
COMMENT ON FUNCTION toada.relogio_juntar_treino(bigint) IS 'Peça 15 (DEC-087, DEC-302): o treino da Polar que chegou junta com a atividade que a pessoa registrou (metade ou mais do mais curto), fica em dúvida (de 20% até a metade) ou vira uma atividade nova com a fonte "polar". Musculação fica de fora.';

-- A pessoa registrou uma atividade (42) e o mesmo treino já tinha chegado da Polar: a dela fica, com os números do
-- relógio, e a que veio da Polar sai. Assim o app continua com o registro que ele conhece (o id_local dela).
CREATE OR REPLACE FUNCTION toada.relogio_juntar_atividade(p_atividade uuid)
RETURNS text
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  a    toada.atividades;
  v_t  bigint;
  v_p  uuid;
  v_x  numeric;
BEGIN
  SELECT * INTO a FROM toada.atividades WHERE id = p_atividade;
  IF a.id IS NULL OR a.fonte <> 'pessoa' THEN RETURN 'nada'; END IF;
  PERFORM 1 FROM toada.pessoas WHERE id = a.pessoa_id FOR NO KEY UPDATE;
  SELECT t.id, p.id, toada.relogio_cruzamento(p.modalidade, p.iniciada_em, p.duracao_min, a.modalidade, a.iniciada_em, a.duracao_min)
    INTO v_t, v_p, v_x
    FROM toada.treinos_importados t
    JOIN toada.atividades p ON p.id = t.atividade_id
   WHERE t.pessoa_id = a.pessoa_id AND t.juntado = 'nova'
     AND p.iniciada_em BETWEEN a.iniciada_em - interval '1 day' AND a.iniciada_em + interval '1 day'
   ORDER BY 3 DESC LIMIT 1;
  IF v_t IS NULL OR v_x < 0.5 THEN RETURN 'nada'; END IF;
  UPDATE toada.treinos_importados
     SET juntado = 'juntou', atividade_id = a.id,
         antes = jsonb_build_object('iniciada_em', a.iniciada_em, 'dia', a.dia, 'duracao_min', a.duracao_min, 'distancia_km', a.distancia_km,
                                    'fc_media', a.fc_media, 'met', a.met, 'gasto_toada', a.gasto_toada, 'peso_usado_kg', a.peso_usado_kg)
   WHERE id = v_t;
  DELETE FROM toada.atividades WHERE id = v_p;
  PERFORM toada.relogio_por_na_atividade(a.id, v_t);
  RETURN 'juntou';
END
$fn$;
COMMENT ON FUNCTION toada.relogio_juntar_atividade(uuid) IS 'Peça 15 (DEC-087, DEC-302): a atividade registrada à mão depois de o mesmo treino chegar da Polar fica (com os números do relógio), e a criada pela Polar sai. Nunca conta duas vezes.';

-- Os treinos que ficaram sem juntar (uma falha no gatilho) e as dúvidas cuja atividade a pessoa apagou: o 49 roda
-- todo dia. Devolve quantos juntou.
CREATE OR REPLACE FUNCTION toada.relogio_juntar_pendentes()
RETURNS integer
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_id bigint; n integer := 0;
BEGIN
  UPDATE toada.treinos_importados SET juntado = NULL WHERE juntado = 'duvida' AND atividade_id IS NULL;
  FOR v_id IN SELECT id FROM toada.treinos_importados WHERE juntado IS NULL ORDER BY id LIMIT 500 LOOP
    BEGIN
      PERFORM toada.relogio_juntar_treino(v_id);
      n := n + 1;
    EXCEPTION WHEN OTHERS THEN
      PERFORM toada.registrar_falha('sql/049', 'relogio_juntar_pendentes', 'erro_do_banco:' || SQLSTATE);
    END;
  END LOOP;
  RETURN n;
END
$fn$;
COMMENT ON FUNCTION toada.relogio_juntar_pendentes() IS 'Workflow 49 (todo dia): junta os treinos que o gatilho não conseguiu juntar e solta a dúvida cuja atividade a pessoa apagou (DEC-302).';

-- ---------------------------------------------------------------------------------------------------------------
-- 4. Os gatilhos. Uma falha aqui não perde o treino nem a atividade: vai ao administrador, sem dado (DEC-018).
-- ---------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION toada.relogio_treino_chegou()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
BEGIN
  BEGIN
    PERFORM toada.relogio_juntar_treino(NEW.id);
  EXCEPTION WHEN OTHERS THEN
    PERFORM toada.registrar_falha('sql/049', 'relogio_juntar_treino', 'erro_do_banco:' || SQLSTATE);
  END;
  RETURN NULL;
END
$fn$;
DROP TRIGGER IF EXISTS relogio_treino_chegou ON toada.treinos_importados;
CREATE TRIGGER relogio_treino_chegou AFTER INSERT ON toada.treinos_importados
  FOR EACH ROW EXECUTE FUNCTION toada.relogio_treino_chegou();
COMMENT ON FUNCTION toada.relogio_treino_chegou() IS 'Gatilho: o treino que o 45 ou o 49 gravou passa pela regra que junta (DEC-302).';

CREATE OR REPLACE FUNCTION toada.relogio_atividade_registrada()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
BEGIN
  IF NEW.fonte = 'pessoa' AND EXISTS (SELECT 1 FROM toada.treinos_importados t WHERE t.pessoa_id = NEW.pessoa_id AND t.juntado = 'nova') THEN
    BEGIN
      PERFORM toada.relogio_juntar_atividade(NEW.id);
    EXCEPTION WHEN OTHERS THEN
      PERFORM toada.registrar_falha('sql/049', 'relogio_juntar_atividade', 'erro_do_banco:' || SQLSTATE);
    END;
  END IF;
  RETURN NULL;
END
$fn$;
DROP TRIGGER IF EXISTS relogio_atividade_registrada ON toada.atividades;
CREATE TRIGGER relogio_atividade_registrada AFTER INSERT ON toada.atividades
  FOR EACH ROW EXECUTE FUNCTION toada.relogio_atividade_registrada();
COMMENT ON FUNCTION toada.relogio_atividade_registrada() IS 'Gatilho: a atividade que a pessoa registrou (42) junta com a que já veio da Polar (DEC-302).';

-- ---------------------------------------------------------------------------------------------------------------
-- 5. O "apagar" do Desconectar (substitui o do sql/048): sai o que veio da Polar; o que a pessoa registrou volta aos
--    números dela.
-- ---------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION toada.relogio_apagar_importados(p_pessoa uuid, p_fabricante text)
RETURNS integer
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  n integer; m integer; k integer;
  r record; v_a toada.atividades; v_d jsonb; v_c jsonb;
BEGIN
  -- O que a pessoa registrou volta ao que ela tinha, campo a campo, só onde ainda está o número do relógio (o que ela
  -- corrigiu depois de juntar fica); o MET e o gasto saem de novo pela conta do 42.
  FOR r IN SELECT x.id, x.iniciada_em, x.duracao_min, x.distancia_km, x.fc_media, t.antes AS t_antes, t.inicio AS t_inicio,
                  t.duracao_s AS t_dur, t.distancia_m AS t_dist, t.fc_media AS t_fc
             FROM toada.atividades x JOIN toada.treinos_importados t ON t.atividade_id = x.id
            WHERE t.pessoa_id = p_pessoa AND t.fonte = p_fabricante AND t.juntado = 'juntou' AND t.antes IS NOT NULL LOOP
    v_d := '{}';
    IF r.duracao_min = round(r.t_dur / 60.0, 1) THEN v_d := v_d || jsonb_build_object('duracao_min', r.t_antes -> 'duracao_min'); END IF;
    IF r.distancia_km IS NOT DISTINCT FROM round(r.t_dist / 1000.0, 2) THEN v_d := v_d || jsonb_build_object('distancia_km', r.t_antes -> 'distancia_km'); END IF;
    IF r.fc_media IS NOT DISTINCT FROM r.t_fc THEN v_d := v_d || jsonb_build_object('fc_media', r.t_antes -> 'fc_media'); END IF;
    SELECT * INTO v_a FROM toada.atividades WHERE id = r.id;
    v_c := toada.atividade_conferida(p_pessoa, v_d, v_a);
    UPDATE toada.atividades
       SET iniciada_em = CASE WHEN iniciada_em = r.t_inicio THEN (r.t_antes ->> 'iniciada_em')::timestamptz ELSE iniciada_em END,
           duracao_min = CASE WHEN v_c ? 'motivo' THEN coalesce((v_d ->> 'duracao_min')::numeric, duracao_min) ELSE (v_c ->> 'duracao_min')::numeric END,
           distancia_km = CASE WHEN v_c ? 'motivo' THEN CASE WHEN v_d ? 'distancia_km' THEN (v_d ->> 'distancia_km')::numeric ELSE distancia_km END ELSE (v_c ->> 'distancia_km')::numeric END,
           fc_media = CASE WHEN v_c ? 'motivo' THEN CASE WHEN v_d ? 'fc_media' THEN (v_d ->> 'fc_media')::smallint ELSE fc_media END ELSE (v_c ->> 'fc_media')::numeric::smallint END,
           met = CASE WHEN v_c ? 'motivo' THEN met ELSE (v_c ->> 'met')::numeric END,
           gasto_toada = CASE WHEN v_c ? 'motivo' THEN gasto_toada ELSE (v_c ->> 'gasto_toada')::numeric::integer END,
           peso_usado_kg = CASE WHEN v_c ? 'motivo' THEN peso_usado_kg ELSE (v_c ->> 'peso_usado_kg')::numeric END,
           gasto_relogio = NULL, fonte = 'pessoa', atualizada_em = now()
     WHERE id = r.id;
    UPDATE toada.atividades SET dia = (iniciada_em AT TIME ZONE 'America/Sao_Paulo')::date WHERE id = r.id;
  END LOOP;
  -- O que a Polar criou sai.
  DELETE FROM toada.atividades a
   USING toada.treinos_importados t
   WHERE t.atividade_id = a.id AND t.pessoa_id = p_pessoa AND t.fonte = p_fabricante AND t.juntado = 'nova';
  GET DIAGNOSTICS k = ROW_COUNT;
  DELETE FROM toada.treinos_importados t WHERE t.pessoa_id = p_pessoa AND t.fonte = p_fabricante;
  GET DIAGNOSTICS n = ROW_COUNT;
  DELETE FROM toada.dados_dia_relogio d WHERE d.pessoa_id = p_pessoa AND d.fonte = p_fabricante;
  GET DIAGNOSTICS m = ROW_COUNT;
  RETURN n + m + k;
END
$fn$;
COMMENT ON FUNCTION toada.relogio_apagar_importados(uuid, text) IS 'O "apagar" do Desconectar (DEC-086): apaga os treinos, as amostras, a rota, os dados do dia e as atividades que vieram da Polar; a atividade que a pessoa registrou e que a Polar completou volta aos números dela (DEC-302).';

REVOKE ALL ON FUNCTION toada.relogio_modalidade(text, text), toada.relogio_tipo_bike(text),
  toada.relogio_cruzamento(text, timestamptz, numeric, text, timestamptz, numeric), toada.gasto_atividade(integer, integer),
  toada.relogio_por_na_atividade(uuid, bigint), toada.relogio_juntar_treino(bigint), toada.relogio_juntar_atividade(uuid),
  toada.relogio_juntar_pendentes(), toada.relogio_treino_chegou(), toada.relogio_atividade_registrada(), toada.relogio_apagar_importados(uuid, text) FROM PUBLIC;
