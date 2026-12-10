-- 051_evolucao_treino.sql — A constância, a força e a corrida na Evolução (E, E3 e E4; entrega 4, DEC-273).
--
-- O que é: as chaves constancia, forca e corrida da tela Evolução (toada.evolucao, que ganha as três sem mudar as que
--   já existem), os dados de Força (E3, toada.evolucao_forca) e os de Corrida e bike (E4, toada.evolucao_corrida), com a
--   carga da semana comparada com a média das 4 anteriores (DEC-063: "mais pesada", "mais leve" ou "parecida", nunca
--   risco). Só lê: as tabelas são as da musculação (sql/037: toada.sessoes_treino, toada.series_treino,
--   toada.planos_treino e toada.dias_plano) e as da corrida (sql/039: toada.atividades), sem mexer nelas. Cada leitura
--   confere antes se a tabela existe (to_regclass): sem ela, a parte vem vazia, zerada ou nula, e o arquivo aplica
--   mesmo antes daquelas entregas (o plpgsql só procura a tabela quando o comando roda).
-- Quem usa: o workflow 62 (POST /evolucao, /evolucao/forca e /evolucao/corrida). O teste é o
--   testes/sql/evolucao_treino.sql.
-- Pode rodar de novo: sim (CREATE OR REPLACE).
-- Esquema: toada. Dono: toada_n8n. Dado sensível (LGPD, art. 11): os treinos, as cargas e as atividades. Nada se lê sem
--   o consentimento de saúde nem com a conta à espera do responsável (toada.pode_gravar_saude). De 14 a 17, sem a
--   carga (o esforço × minutos), sem o recorde e sem a máxima estimada (DEC-063); os km, o longão e o "subiu" ficam.
-- Os dias são os de Brasília (as colunas dia já são a data de Brasília); a semana vai de segunda a domingo.
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. O primeiro registro de treino (uma sessão de musculação feita ou uma atividade)
-- ---------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION toada.primeiro_treino(p_pessoa uuid)
RETURNS date
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_a date;
  v_b date;
BEGIN
  IF to_regclass('toada.sessoes_treino') IS NOT NULL THEN
    SELECT min(dia) INTO v_a FROM toada.sessoes_treino WHERE pessoa_id = p_pessoa AND estado = 'feita';
  END IF;
  IF to_regclass('toada.atividades') IS NOT NULL THEN
    SELECT min(dia) INTO v_b FROM toada.atividades WHERE pessoa_id = p_pessoa;
  END IF;
  RETURN least(v_a, v_b);
END
$fn$;
COMMENT ON FUNCTION toada.primeiro_treino(uuid) IS 'O dia do primeiro registro de treino da pessoa: a sessão de musculação feita (sql/037) ou a atividade (sql/039) mais antiga; vazio sem nenhum (ou sem as tabelas). Dá o começo da média das 4 semanas e das semanas de E4 (DEC-273).';

-- ---------------------------------------------------------------------------------------------------------------
-- 2. A constância (E): dias com treino na semana e no mês, contra os do plano (funcionalidades.md, 8.03)
-- ---------------------------------------------------------------------------------------------------------------
-- Feitos: os dias distintos com uma sessão de musculação feita ou uma atividade (dias seguidos contam como qualquer
-- outro; não existe sequência, DEC-027). A semana é a inteira, de segunda a domingo; o mês, do dia 1 até hoje.
-- Planejados: os dias do plano em uso (o mais novo sem encerrado_em); no mês, os dias de 1 até hoje cujo dia da
-- semana (1 = segunda) está no plano, a partir do dia em que o plano nasceu. Sem plano, planejados vazio.
CREATE OR REPLACE FUNCTION toada.evolucao_constancia(p_pessoa uuid, p_hoje date)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_seg   date := p_hoje - (extract(isodow FROM p_hoje)::int - 1);
  v_mes   date := date_trunc('month', p_hoje)::date;
  v_de    date;
  v_dias  date[] := '{}';
  v_x     date[];
  v_plano bigint;
  v_dsem  smallint[];
  v_ps    integer;
  v_pm    integer;
  v_ini   date;
BEGIN
  v_de := least(v_seg, v_mes);
  IF to_regclass('toada.sessoes_treino') IS NOT NULL THEN
    SELECT coalesce(array_agg(DISTINCT dia), '{}') INTO v_x FROM toada.sessoes_treino
     WHERE pessoa_id = p_pessoa AND estado = 'feita' AND dia BETWEEN v_de AND v_seg + 6;
    v_dias := v_dias || v_x;
  END IF;
  IF to_regclass('toada.atividades') IS NOT NULL THEN
    SELECT coalesce(array_agg(DISTINCT dia), '{}') INTO v_x FROM toada.atividades
     WHERE pessoa_id = p_pessoa AND dia BETWEEN v_de AND v_seg + 6;
    v_dias := v_dias || v_x;
  END IF;
  IF to_regclass('toada.planos_treino') IS NOT NULL AND to_regclass('toada.dias_plano') IS NOT NULL THEN
    SELECT id, (criado_em AT TIME ZONE 'America/Sao_Paulo')::date INTO v_plano, v_ini
      FROM toada.planos_treino WHERE pessoa_id = p_pessoa AND encerrado_em IS NULL ORDER BY id DESC LIMIT 1;
    IF v_plano IS NOT NULL THEN
      SELECT count(*), coalesce(array_agg(dia_semana), '{}') INTO v_ps, v_dsem FROM toada.dias_plano WHERE plano_id = v_plano;
      SELECT count(*) INTO v_pm FROM generate_series(greatest(v_mes, v_ini)::timestamp, p_hoje::timestamp, interval '1 day') g
       WHERE extract(isodow FROM g)::smallint = ANY (v_dsem);
    END IF;
  END IF;
  RETURN jsonb_build_object(
    'semana', jsonb_build_object('feitos', (SELECT count(DISTINCT d) FROM unnest(v_dias) d WHERE d BETWEEN v_seg AND v_seg + 6),
                                 'planejados', v_ps),
    'mes', jsonb_build_object('feitos', (SELECT count(DISTINCT d) FROM unnest(v_dias) d WHERE d BETWEEN v_mes AND p_hoje),
                              'planejados', v_pm));
END
$fn$;
COMMENT ON FUNCTION toada.evolucao_constancia(uuid, date) IS 'A constância de E (8.03, DEC-273): os dias distintos com musculação feita ou atividade na semana inteira (segunda a domingo) e no mês (do dia 1 até hoje), contra os dias do plano em uso (no mês, os dias até hoje no dia da semana do plano). Sem plano, planejados vazio; dias seguidos contam como qualquer outro.';

-- ---------------------------------------------------------------------------------------------------------------
-- 3. A carga da semana (E e E4; DEC-063): a soma de esforço × minutos, contra a média das 4 semanas anteriores
-- ---------------------------------------------------------------------------------------------------------------
-- A soma da carga_sessao das sessões de musculação feitas e das atividades da semana; a média é a soma das 4 semanas
-- anteriores dividida por 4, só quando o primeiro registro tem 4 semanas ou mais antes desta segunda (senão, vazia).
-- Acima de 1,2 × a média, "mais_pesada"; abaixo de 0,8 ×, "mais_leve"; no meio, "parecida". Nunca "risco" (DEC-063).
-- Sem a faixa: quem chama decide (de 14 a 17, não aparece).
CREATE OR REPLACE FUNCTION toada.carga_da_semana(p_pessoa uuid, p_hoje date)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_seg   date := p_hoje - (extract(isodow FROM p_hoje)::int - 1);
  v_sem   numeric := 0;
  v_ant   numeric := 0;
  v_a     numeric;
  v_b     numeric;
  v_prim  date := toada.primeiro_treino(p_pessoa);
  v_media numeric;
BEGIN
  IF to_regclass('toada.sessoes_treino') IS NOT NULL THEN
    SELECT coalesce(sum(carga_sessao) FILTER (WHERE dia BETWEEN v_seg AND v_seg + 6), 0),
           coalesce(sum(carga_sessao) FILTER (WHERE dia BETWEEN v_seg - 28 AND v_seg - 1), 0)
      INTO v_a, v_b FROM toada.sessoes_treino
     WHERE pessoa_id = p_pessoa AND estado = 'feita' AND dia BETWEEN v_seg - 28 AND v_seg + 6;
    v_sem := v_sem + v_a; v_ant := v_ant + v_b;
  END IF;
  IF to_regclass('toada.atividades') IS NOT NULL THEN
    SELECT coalesce(sum(carga_sessao) FILTER (WHERE dia BETWEEN v_seg AND v_seg + 6), 0),
           coalesce(sum(carga_sessao) FILTER (WHERE dia BETWEEN v_seg - 28 AND v_seg - 1), 0)
      INTO v_a, v_b FROM toada.atividades
     WHERE pessoa_id = p_pessoa AND dia BETWEEN v_seg - 28 AND v_seg + 6;
    v_sem := v_sem + v_a; v_ant := v_ant + v_b;
  END IF;
  IF v_prim IS NOT NULL AND v_prim <= v_seg - 28 THEN v_media := v_ant / 4.0; END IF;
  RETURN jsonb_build_object('semana', v_sem::integer, 'media_4', round(v_media)::integer,
    'comparacao', CASE WHEN v_media IS NULL OR v_media = 0 THEN NULL
                       WHEN v_sem > 1.2 * v_media THEN 'mais_pesada'
                       WHEN v_sem < 0.8 * v_media THEN 'mais_leve'
                       ELSE 'parecida' END);
END
$fn$;
COMMENT ON FUNCTION toada.carga_da_semana(uuid, date) IS 'A carga da semana (DEC-063, DEC-273): a soma de esforço × minutos das sessões de musculação feitas e das atividades da semana, a média das 4 semanas anteriores (vazia se o primeiro registro tem menos de 4 semanas antes desta segunda) e a comparação: mais_pesada (acima de 1,2 × a média), mais_leve (abaixo de 0,8 ×) ou parecida. Nunca risco. A faixa fica com quem chama (de 14 a 17, sem carga).';

-- ---------------------------------------------------------------------------------------------------------------
-- 4. A força nos últimos 28 dias, por exercício (E3)
-- ---------------------------------------------------------------------------------------------------------------
-- As séries não puladas com carga, de sessões feitas nos últimos 28 dias. de_kg: a maior carga da primeira sessão da
-- janela; para_kg: a da última; semanas: entre as duas (de 1 a 4); maxima_estimada: Epley, carga × (1 + reps/30), da
-- melhor série com 1 a 12 repetições, no inteiro (a faixa fica com quem chama). Da mais recente para a mais antiga.
CREATE OR REPLACE FUNCTION toada.forca_janela(p_pessoa uuid, p_hoje date)
RETURNS TABLE (exercicio_id text, nome text, de_kg numeric, para_kg numeric, semanas integer, maxima_estimada integer,
               ultima_vez date, ultimo_inicio timestamptz)
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
#variable_conflict use_column
BEGIN
  IF to_regclass('toada.sessoes_treino') IS NULL OR to_regclass('toada.series_treino') IS NULL THEN RETURN; END IF;
  RETURN QUERY
  WITH s AS (
    SELECT st.exercicio_id AS ex, st.exercicio_nome AS nm, st.carga_kg AS kg, st.repeticoes AS reps, st.feita_em AS em,
           se.id AS sessao, se.dia AS d, se.inicio AS ini
      FROM toada.series_treino st JOIN toada.sessoes_treino se ON se.id = st.sessao_id
     WHERE st.pessoa_id = p_pessoa AND se.pessoa_id = p_pessoa AND se.estado = 'feita'
       AND NOT st.pulada AND st.carga_kg IS NOT NULL AND se.dia > p_hoje - 28 AND se.dia <= p_hoje
  ), por_sessao AS (
    SELECT ex, sessao, d, ini, max(kg) AS maior FROM s GROUP BY ex, sessao, d, ini
  ), e AS (
    SELECT ex, (array_agg(maior ORDER BY ini, sessao))[1] AS de, (array_agg(maior ORDER BY ini DESC, sessao DESC))[1] AS para,
           min(d) AS d0, max(d) AS d1, max(ini) AS i1
      FROM por_sessao GROUP BY ex
  )
  SELECT e.ex,
         (SELECT s2.nm FROM s s2 WHERE s2.ex = e.ex ORDER BY s2.ini DESC, s2.em DESC LIMIT 1),
         e.de, e.para,
         least(4, greatest(1, ceil((e.d1 - e.d0) / 7.0)))::integer,
         (SELECT round(max(s3.kg * (1 + s3.reps / 30.0)))::integer FROM s s3 WHERE s3.ex = e.ex AND s3.reps BETWEEN 1 AND 12),
         e.d1, e.i1
    FROM e
   ORDER BY e.d1 DESC, e.i1 DESC, e.ex;
END
$fn$;
COMMENT ON FUNCTION toada.forca_janela(uuid, date) IS 'A força de E3 (DEC-273): por exercício, nos últimos 28 dias (séries não puladas com carga, de sessões feitas), a maior carga da primeira e da última sessão, as semanas entre as duas (1 a 4), a máxima estimada pelo Epley (a melhor série com 1 a 12 repetições, no inteiro) e o último dia. A faixa fica com quem chama (de 14 a 17, sem a máxima).';

-- O recorde novo mais recente dos últimos 30 dias: uma série não pulada com carga maior que toda carga do mesmo
-- exercício nas sessões feitas antes; a primeira vez de um exercício não é recorde. Vazio sem nenhum.
CREATE OR REPLACE FUNCTION toada.recorde_recente(p_pessoa uuid, p_hoje date)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE v_r jsonb;
BEGIN
  IF to_regclass('toada.sessoes_treino') IS NULL OR to_regclass('toada.series_treino') IS NULL THEN RETURN NULL; END IF;
  SELECT jsonb_build_object('nome', st.exercicio_nome, 'carga_kg', st.carga_kg, 'repeticoes', st.repeticoes, 'dia', se.dia)
    INTO v_r
    FROM toada.series_treino st JOIN toada.sessoes_treino se ON se.id = st.sessao_id
   WHERE st.pessoa_id = p_pessoa AND se.pessoa_id = p_pessoa AND se.estado = 'feita' AND NOT st.pulada
     AND st.carga_kg IS NOT NULL AND coalesce(st.repeticoes, 0) >= 1 AND se.dia > p_hoje - 30 AND se.dia <= p_hoje
     AND st.carga_kg > (SELECT max(a.carga_kg) FROM toada.series_treino a JOIN toada.sessoes_treino b ON b.id = a.sessao_id
                         WHERE a.pessoa_id = p_pessoa AND b.pessoa_id = p_pessoa AND a.exercicio_id = st.exercicio_id
                           AND b.estado = 'feita' AND NOT a.pulada AND a.carga_kg IS NOT NULL
                           AND (b.inicio, b.id) < (se.inicio, se.id))
   ORDER BY se.dia DESC, se.inicio DESC, st.carga_kg DESC, st.repeticoes DESC NULLS LAST
   LIMIT 1;
  RETURN v_r;
END
$fn$;
COMMENT ON FUNCTION toada.recorde_recente(uuid, date) IS 'O recorde de E (DEC-273): a série mais recente dos últimos 30 dias com carga maior que toda carga do mesmo exercício nas sessões feitas antes (a primeira vez não é recorde): nome, carga, repetições e dia. Só de 18 em diante (quem chama decide).';

-- ---------------------------------------------------------------------------------------------------------------
-- 5. A corrida, a bike e a caminhada de uma semana (E e E4)
-- ---------------------------------------------------------------------------------------------------------------
-- Os km de cada modalidade (uma casa), o ritmo das corridas com distância (segundos por km), o longão (a maior
-- corrida) e a carga das atividades da semana (a faixa fica com quem chama).
CREATE OR REPLACE FUNCTION toada.cardio_da_semana(p_pessoa uuid, p_inicio date)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE v_r jsonb;
BEGIN
  IF to_regclass('toada.atividades') IS NULL THEN
    RETURN jsonb_build_object('corrida_km', 0, 'bike_km', 0, 'caminhada_km', 0, 'ritmo_seg_km', NULL, 'longao_km', NULL, 'carga', 0);
  END IF;
  SELECT jsonb_build_object(
           'corrida_km', round(coalesce(sum(distancia_km) FILTER (WHERE modalidade = 'corrida'), 0), 1),
           'bike_km', round(coalesce(sum(distancia_km) FILTER (WHERE modalidade = 'bike'), 0), 1),
           'caminhada_km', round(coalesce(sum(distancia_km) FILTER (WHERE modalidade = 'caminhada'), 0), 1),
           'ritmo_seg_km', round(sum(duracao_min * 60) FILTER (WHERE modalidade = 'corrida' AND distancia_km IS NOT NULL)
                                 / nullif(sum(distancia_km) FILTER (WHERE modalidade = 'corrida' AND distancia_km IS NOT NULL), 0))::integer,
           'longao_km', max(distancia_km) FILTER (WHERE modalidade = 'corrida'),
           'carga', coalesce(sum(carga_sessao), 0))
    INTO v_r
    FROM toada.atividades WHERE pessoa_id = p_pessoa AND dia BETWEEN p_inicio AND p_inicio + 6;
  RETURN v_r;
END
$fn$;
COMMENT ON FUNCTION toada.cardio_da_semana(uuid, date) IS 'Uma semana de E4 (DEC-273), de segunda a domingo: os km de corrida, bike e caminhada, o ritmo das corridas com distância (segundos por km), o longão (a maior corrida) e a carga das atividades. Zerado sem a tabela de atividades (sql/039).';

-- ---------------------------------------------------------------------------------------------------------------
-- 6. As três chaves novas de E: a constância, a força e a corrida
-- ---------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION toada.evolucao_treino(p_pessoa uuid, p_adulto boolean, p_hoje date)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_seg  date := p_hoje - (extract(isodow FROM p_hoje)::int - 1);
  v_c    jsonb := toada.cardio_da_semana(p_pessoa, v_seg);
  v_sub  jsonb;
BEGIN
  SELECT jsonb_build_object('nome', f.nome, 'de_kg', f.de_kg, 'para_kg', f.para_kg) INTO v_sub
    FROM toada.forca_janela(p_pessoa, p_hoje) f WHERE f.para_kg > f.de_kg
   ORDER BY f.ultima_vez DESC, f.ultimo_inicio DESC LIMIT 1;
  RETURN jsonb_build_object(
    'constancia', toada.evolucao_constancia(p_pessoa, p_hoje),
    'forca', jsonb_build_object('recorde', CASE WHEN p_adulto THEN toada.recorde_recente(p_pessoa, p_hoje) END, 'subiu', v_sub),
    'corrida', jsonb_build_object('corrida_km', v_c -> 'corrida_km', 'bike_km', v_c -> 'bike_km', 'caminhada_km', v_c -> 'caminhada_km',
                                  'longao_km', v_c -> 'longao_km',
                                  'carga', CASE WHEN p_adulto THEN toada.carga_da_semana(p_pessoa, p_hoje) END));
END
$fn$;
COMMENT ON FUNCTION toada.evolucao_treino(uuid, boolean, date) IS 'As chaves constancia, forca e corrida de E (DEC-273): a constância da semana e do mês; o recorde novo dos últimos 30 dias (só 18+) e o exercício mais recente cuja carga subiu nas 4 semanas; os km da semana, o longão e a carga com a comparação (só 18+). Sem a conferência de acesso (quem chama confere).';

CREATE OR REPLACE FUNCTION toada.evolucao(p_pessoa uuid)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_m  text := toada.pode_gravar_saude(p_pessoa);
  v_r  jsonb;
  v_p  jsonb;
  v_h  date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  v_r := toada.restricoes(p_pessoa);
  v_p := toada.evolucao_peso(p_pessoa);
  IF v_r ->> 'faixa_etaria' IS DISTINCT FROM '18+' THEN
    -- De 14 a 17: o peso (DEC-270) e a altura com a próxima medida; sem cintura nem gordura (DEC-066); a constância, o
    -- "subiu" e os km, sem a carga nem o recorde (DEC-273).
    RETURN jsonb_build_object('ok', true, 'faixa_etaria', v_r ->> 'faixa_etaria',
      'peso', jsonb_build_object('tendencia', v_p -> 'tendencia', 'pesagens_no_total', v_p -> 'pesagens_no_total'),
      'altura', toada.medidas_do_corpo(p_pessoa) -> 'altura')
      || toada.evolucao_treino(p_pessoa, false, v_h);
  END IF;
  RETURN jsonb_build_object('ok', true, 'faixa_etaria', '18+',
    'peso', jsonb_build_object('tendencia', v_p -> 'tendencia', 'pesagens_no_total', v_p -> 'pesagens_no_total'),
    'medidas', jsonb_build_object('cintura', v_p -> 'cintura',
                                  'tipos', (SELECT count(DISTINCT tipo) FROM toada.medidas WHERE pessoa_id = p_pessoa)))
    || toada.evolucao_treino(p_pessoa, true, v_h);
END
$fn$;
COMMENT ON FUNCTION toada.evolucao(uuid) IS 'Workflow 62 (POST /evolucao, E): o peso pela tendência e o resumo das medidas, de 18 anos em diante; de 14 a 17, o peso (DEC-270) e a altura com a próxima medida; para todos, a constância, a força e a corrida (sql/051, DEC-273), de 14 a 17 sem a carga nem o recorde. As outras partes da entrega 4 acrescentam as suas chaves. Recusa sem o consentimento de saúde e com a conta à espera do responsável.';

-- ---------------------------------------------------------------------------------------------------------------
-- 7. Força (E3, workflow 62: POST /evolucao/forca)
-- ---------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION toada.evolucao_forca(p_pessoa uuid, p_hoje date)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_m  text := toada.pode_gravar_saude(p_pessoa);
  v_fx text;
  v_l  jsonb;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  v_fx := toada.restricoes(p_pessoa) ->> 'faixa_etaria';
  SELECT coalesce(jsonb_agg(jsonb_build_object('exercicio_id', f.exercicio_id, 'nome', f.nome, 'de_kg', f.de_kg, 'para_kg', f.para_kg,
                                               'semanas', f.semanas,
                                               -- De 14 a 17, sem a máxima estimada (a prancheta do adolescente não a mostra).
                                               'maxima_estimada', CASE WHEN v_fx = '18+' THEN f.maxima_estimada END,
                                               'ultima_vez', f.ultima_vez)
                            ORDER BY f.ultima_vez DESC, f.ultimo_inicio DESC, f.exercicio_id), '[]'::jsonb)
    INTO v_l
    FROM (SELECT * FROM toada.forca_janela(p_pessoa, p_hoje) LIMIT 20) f;
  RETURN jsonb_build_object('ok', true, 'faixa_etaria', v_fx, 'exercicios', v_l);
END
$fn$;
COMMENT ON FUNCTION toada.evolucao_forca(uuid, date) IS 'Força (E3, DEC-273) num dia dado (o teste usa o dia fixo): até 20 exercícios dos últimos 28 dias, do mais recente para o mais antigo, com a carga do começo e do fim da janela, as semanas e a máxima estimada pelo Epley (vazia de 14 a 17). Recusa sem o consentimento de saúde e com a conta à espera do responsável.';

CREATE OR REPLACE FUNCTION toada.evolucao_forca(p_pessoa uuid)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT toada.evolucao_forca(p_pessoa, (now() AT TIME ZONE 'America/Sao_Paulo')::date);
$fn$;
COMMENT ON FUNCTION toada.evolucao_forca(uuid) IS 'Workflow 62 (POST /evolucao/forca, E3): a toada.evolucao_forca no dia de hoje em Brasília (DEC-273).';

-- ---------------------------------------------------------------------------------------------------------------
-- 8. Corrida e bike (E4, workflow 62: POST /evolucao/corrida)
-- ---------------------------------------------------------------------------------------------------------------
-- As semanas: esta e as 3 anteriores, da mais nova para a mais antiga, só as que vêm desde o primeiro registro. A
-- carga (18+): a da semana, a média, a comparação e as sessões desta semana (a musculação com o esforço do "como
-- foi" × 2; a atividade com o esforço dela). O maior treino dos últimos 30 dias e se a Polar mandou algum.
CREATE OR REPLACE FUNCTION toada.evolucao_corrida(p_pessoa uuid, p_hoje date)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_m     text := toada.pode_gravar_saude(p_pessoa);
  v_fx    text;
  v_ad    boolean;
  v_seg   date := p_hoje - (extract(isodow FROM p_hoje)::int - 1);
  v_prim  date := toada.primeiro_treino(p_pessoa);
  v_sems  jsonb := '[]'::jsonb;
  v_i     date;
  v_w     jsonb;
  v_a     jsonb := '[]'::jsonb;
  v_b     jsonb := '[]'::jsonb;
  v_carga jsonb;
  v_maior jsonb;
  v_polar boolean := false;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  v_fx := toada.restricoes(p_pessoa) ->> 'faixa_etaria';
  v_ad := v_fx = '18+';
  FOR k IN 0..3 LOOP
    v_i := v_seg - 7 * k;
    EXIT WHEN v_prim IS NULL OR v_i + 6 < v_prim;
    v_w := toada.cardio_da_semana(p_pessoa, v_i);
    -- De 14 a 17, sem a carga (DEC-063).
    IF NOT v_ad THEN v_w := jsonb_set(v_w, '{carga}', 'null'::jsonb); END IF;
    v_sems := v_sems || jsonb_build_array(jsonb_build_object('inicio', v_i) || v_w);
  END LOOP;
  IF v_ad THEN
    IF to_regclass('toada.sessoes_treino') IS NOT NULL THEN
      SELECT coalesce(jsonb_agg(jsonb_build_object('_em', extract(epoch FROM inicio), 'tipo', 'musculacao', 'titulo', titulo,
                                                   'esforco', como_foi * 2, 'minutos', duracao_min, 'carga', carga_sessao)), '[]'::jsonb)
        INTO v_a FROM toada.sessoes_treino
       WHERE pessoa_id = p_pessoa AND estado = 'feita' AND carga_sessao IS NOT NULL AND dia BETWEEN v_seg AND v_seg + 6;
    END IF;
    IF to_regclass('toada.atividades') IS NOT NULL THEN
      SELECT coalesce(jsonb_agg(jsonb_build_object('_em', extract(epoch FROM iniciada_em), 'tipo', modalidade, 'titulo', NULL,
                                                   'esforco', esforco, 'minutos', round(duracao_min)::integer, 'carga', carga_sessao)), '[]'::jsonb)
        INTO v_b FROM toada.atividades
       WHERE pessoa_id = p_pessoa AND carga_sessao IS NOT NULL AND dia BETWEEN v_seg AND v_seg + 6;
    END IF;
    v_carga := toada.carga_da_semana(p_pessoa, p_hoje)
      || jsonb_build_object('sessoes', (SELECT coalesce(jsonb_agg(x - '_em' ORDER BY (x ->> '_em')::numeric), '[]'::jsonb)
                                          FROM jsonb_array_elements(v_a || v_b) x));
  END IF;
  IF to_regclass('toada.atividades') IS NOT NULL THEN
    -- A regra dos 30 dias é da corrida, pela distância (sql/039, toada.maior_recente): a bike conta pela duração e a
    -- caminhada não tem. De 14 a 17, a regra é a do longão, e o maior treino não vai (minimização).
    SELECT jsonb_build_object('modalidade', modalidade, 'distancia_km', distancia_km, 'dia', dia) INTO v_maior
      FROM toada.atividades
     WHERE v_ad AND pessoa_id = p_pessoa AND modalidade = 'corrida' AND distancia_km IS NOT NULL AND dia > p_hoje - 30 AND dia <= p_hoje
     ORDER BY distancia_km DESC, dia DESC LIMIT 1;
    v_polar := EXISTS (SELECT 1 FROM toada.atividades
                        WHERE pessoa_id = p_pessoa AND fonte = 'polar' AND dia > p_hoje - 30 AND dia <= p_hoje);
  END IF;
  RETURN jsonb_build_object('ok', true, 'faixa_etaria', v_fx, 'semanas', v_sems, 'carga', v_carga,
                            'maior_30d', v_maior, 'polar', v_polar);
END
$fn$;
COMMENT ON FUNCTION toada.evolucao_corrida(uuid, date) IS 'Corrida e bike (E4, DEC-273) num dia dado (o teste usa o dia fixo): esta semana e as 3 anteriores desde o primeiro registro (km de corrida, bike e caminhada, o ritmo, o longão e a carga das atividades), a carga da semana com a média das 4 anteriores, a comparação e as sessões desta semana, o maior treino dos últimos 30 dias e se a Polar mandou algum. De 14 a 17, sem nenhuma carga (DEC-063). Recusa sem o consentimento de saúde e com a conta à espera do responsável.';

CREATE OR REPLACE FUNCTION toada.evolucao_corrida(p_pessoa uuid)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT toada.evolucao_corrida(p_pessoa, (now() AT TIME ZONE 'America/Sao_Paulo')::date);
$fn$;
COMMENT ON FUNCTION toada.evolucao_corrida(uuid) IS 'Workflow 62 (POST /evolucao/corrida, E4): a toada.evolucao_corrida no dia de hoje em Brasília (DEC-273).';

-- ---------------------------------------------------------------------------------------------------------------
-- 9. Ninguém de fora: o app só chega ao banco pelo n8n (DEC-098)
-- ---------------------------------------------------------------------------------------------------------------
REVOKE ALL ON FUNCTION toada.primeiro_treino(uuid), toada.evolucao_constancia(uuid, date), toada.carga_da_semana(uuid, date),
  toada.forca_janela(uuid, date), toada.recorde_recente(uuid, date), toada.cardio_da_semana(uuid, date),
  toada.evolucao_treino(uuid, boolean, date), toada.evolucao(uuid), toada.evolucao_forca(uuid, date), toada.evolucao_forca(uuid),
  toada.evolucao_corrida(uuid, date), toada.evolucao_corrida(uuid) FROM PUBLIC;
