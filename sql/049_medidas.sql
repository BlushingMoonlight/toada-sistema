-- 049_medidas.sql — As medidas do corpo (Medidas do corpo, E6; entrega 4, DEC-271).
--
-- O que é: as 11 medidas da fita abertas em Registrar medidas (na entrega 1, só a cintura, DEC-175); a toada.mudou_medida
--   (a reta pelas 3 últimas medidas da mesma série, conhecimento/medidas/mudou.md: "mudou" só acima de 2 cm, DEC-066); e
--   os dados de E6: as medidas que a pessoa acompanha (a cintura, sugerida, e as que ela já registrou), cada uma com a
--   última, as 3 últimas e "mudou" ou "ficou igual", e o lado das medidas de um lado só. De 14 a 17, só a altura, com a
--   data e a próxima (a cada 3 meses, DEC-066). O protocolo está em rascunho até o CREF e o CRN (Q-155): vale como regra
--   fixa do Toada.
-- Quem usa: o workflow 64 (POST /medidas e /medidas/ver) e o 11 (POST /perfil/medidas, que continua igual para a cintura
--   de V2). O teste é o testes/sql/medidas.sql.
-- Pode rodar de novo: sim (CREATE OR REPLACE).
-- Esquema: toada. Dono: toada_n8n. Dado sensível (LGPD, art. 11): as medidas. Nada se grava nem se lê sem o
--   consentimento de saúde nem com a conta à espera do responsável (toada.pode_gravar_saude).
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. Registrar medidas: as 11 da fita (a do sql/022, sem a trava "só a cintura" da entrega 1)
-- ---------------------------------------------------------------------------------------------------------------
-- { medidas: [{ tipo, valor_cm }], lado }. Todas ou nenhuma (até 11 por pedido).
CREATE OR REPLACE FUNCTION toada.registrar_medidas(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_m    text := toada.pode_gravar_saude(p_pessoa);
  v_lado text;
  v_x    jsonb;
  v_n    integer := 0;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  IF (SELECT toada.faixa_etaria(data_nascimento) FROM toada.pessoas WHERE id = p_pessoa) <> '18+' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'so_18_ou_mais');
  END IF;
  IF jsonb_typeof(p_dados) IS DISTINCT FROM 'object' OR jsonb_typeof(p_dados -> 'medidas') IS DISTINCT FROM 'array'
     OR jsonb_array_length(p_dados -> 'medidas') NOT BETWEEN 0 AND 11
     OR (p_dados ? 'lado' AND p_dados ->> 'lado' NOT IN ('direito', 'esquerdo'))
     OR EXISTS (SELECT 1 FROM jsonb_array_elements(p_dados -> 'medidas') x
                 WHERE jsonb_typeof(x) IS DISTINCT FROM 'object' OR jsonb_typeof(x -> 'valor_cm') IS DISTINCT FROM 'number') THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido');
  END IF;
  IF NOT EXISTS (SELECT 1 FROM toada.corpo WHERE pessoa_id = p_pessoa) THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sem_perfil');
  END IF;
  BEGIN
    -- Dentro do bloco: uma medida recusada desfaz também a troca do lado (todas ou nenhuma).
    IF p_dados ? 'lado' THEN
      UPDATE toada.corpo SET lado_medida = p_dados ->> 'lado' WHERE pessoa_id = p_pessoa AND lado_medida <> p_dados ->> 'lado';
    END IF;
    SELECT lado_medida INTO v_lado FROM toada.corpo WHERE pessoa_id = p_pessoa;
    FOR v_x IN SELECT * FROM jsonb_array_elements(p_dados -> 'medidas') LOOP
      INSERT INTO toada.medidas (pessoa_id, tipo, valor_cm, lado)
      VALUES (p_pessoa, v_x ->> 'tipo', round((v_x ->> 'valor_cm')::numeric, 1),
              CASE WHEN v_x ->> 'tipo' IN ('braco_relaxado', 'braco_contraido', 'antebraco', 'coxa_proximal', 'coxa_medial', 'panturrilha') THEN v_lado END);
      v_n := v_n + 1;
    END LOOP;
  EXCEPTION WHEN check_violation OR invalid_text_representation OR not_null_violation OR numeric_value_out_of_range THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido');
  END;
  RETURN jsonb_build_object('ok', true, 'gravadas', v_n, 'lado', v_lado);
END
$fn$;
COMMENT ON FUNCTION toada.registrar_medidas(uuid, jsonb) IS 'Workflow 11 (POST /perfil/medidas, a cintura de V2) e 64 (POST /medidas, E6): grava as medidas da fita (as 11 do dicionário, até 11 por pedido; 15 a 250 cm, uma casa), todas ou nenhuma, e o lado das medidas de um lado só. Só 18 ou mais (DEC-066), com o consentimento de saúde (sql/049, DEC-271).';

-- ---------------------------------------------------------------------------------------------------------------
-- 2. "Mudou" ou "ficou igual" (conhecimento/medidas/mudou.md; DEC-066)
-- ---------------------------------------------------------------------------------------------------------------
-- As 3 últimas medidas da série (o mesmo tipo e o mesmo lado); a reta pelos 3 pontos (mínimos quadrados, pela data); a
-- mudança é a reta entre a primeira e a última data. Acima do corte (em valor absoluto), "mudou", com o sentido; senão,
-- "ficou igual". Com menos de 3, vazio (só os números). Sem "melhorou" nem "piorou".
CREATE OR REPLACE FUNCTION toada.mudou_medida(p_pessoa uuid, p_tipo text, p_lado text, p_corte numeric DEFAULT 2)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_n   integer;
  v_b   numeric;
  v_dt  numeric;
  v_mud numeric;
BEGIN
  WITH u AS (SELECT m.valor_cm AS y, extract(epoch FROM m.medido_em) / 86400 AS x FROM toada.medidas m
              WHERE m.pessoa_id = p_pessoa AND m.tipo = p_tipo AND m.lado IS NOT DISTINCT FROM p_lado
              ORDER BY m.medido_em DESC, m.id DESC LIMIT 3)
  SELECT count(*), regr_slope(y, x), max(x) - min(x) INTO v_n, v_b, v_dt FROM u;
  IF v_n < 3 THEN RETURN NULL; END IF;
  -- Três medidas na mesma hora (a reta não existe): a mudança é zero.
  v_mud := round(coalesce(v_b * v_dt, 0), 1);
  RETURN jsonb_build_object('mudou', abs(v_mud) > p_corte, 'cm', v_mud,
                            'sentido', CASE WHEN abs(v_mud) <= p_corte THEN 'igual' WHEN v_mud < 0 THEN 'caiu' ELSE 'subiu' END);
END
$fn$;
COMMENT ON FUNCTION toada.mudou_medida(uuid, text, text, numeric) IS 'A regra do "mudou" (mudou.md, DEC-066): a reta pelas 3 últimas medidas da série (tipo e lado), a mudança entre a primeira e a última data; mudou só acima do corte (2 cm na fita), com o sentido (caiu ou subiu); senão, igual. Vazio com menos de 3. Rascunho até o CREF e o CRN (Q-155).';

-- ---------------------------------------------------------------------------------------------------------------
-- 3. Medidas do corpo (E6, workflow 64: POST /medidas/ver)
-- ---------------------------------------------------------------------------------------------------------------
-- De 18 anos em diante: as que a pessoa acompanha (a cintura, sugerida a todos, e as que ela já registrou), na ordem do
-- dicionário, cada uma com a última, as 3 últimas (da mais antiga para a mais nova) e o "mudou"; o lado. Com o
-- transtorno alimentar (o alerta ou o histórico da triagem), os números ficam fechados (pontos-e-guia.md; mudou.md):
-- só o nome de cada uma, e a tela mostra o motivo e o profissional. De 14 a 17: só a altura, a data e
-- a próxima (3 meses depois), sem mais nada (DEC-066).
CREATE OR REPLACE FUNCTION toada.medidas_do_corpo(p_pessoa uuid)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_m    text := toada.pode_gravar_saude(p_pessoa);
  v_r    jsonb;
  v_c    toada.corpo;
  v_ta   boolean;
  v_ord  text[] := ARRAY['cintura', 'abdomen', 'quadril', 'pescoco', 'torax', 'braco_relaxado', 'braco_contraido', 'antebraco',
                         'coxa_proximal', 'coxa_medial', 'panturrilha'];
  v_lis  jsonb := '[]'::jsonb;
  v_t    text;
  v_lado text;
  v_ult  jsonb;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  v_r := toada.restricoes(p_pessoa);
  SELECT * INTO v_c FROM toada.corpo WHERE pessoa_id = p_pessoa;
  IF v_r ->> 'faixa_etaria' IS DISTINCT FROM '18+' THEN
    RETURN jsonb_build_object('ok', true, 'faixa_etaria', v_r ->> 'faixa_etaria',
      'altura', CASE WHEN v_c.altura_cm IS NOT NULL THEN jsonb_build_object('cm', v_c.altura_cm, 'medida_em', v_c.altura_em,
                       'proxima', ((coalesce(v_c.altura_em, v_c.atualizado_em) AT TIME ZONE 'America/Sao_Paulo')::date + interval '3 months')::date) END);
  END IF;
  -- O alerta aberto ou o histórico declarado na triagem (como o sql/048, DEC-270).
  v_ta := coalesce(v_r -> 'alertas', '[]'::jsonb) ? 'transtorno_alimentar'
          OR coalesce(v_r -> 'motivos', '[]'::jsonb) ? 'historico_ta';
  FOREACH v_t IN ARRAY v_ord LOOP
    CONTINUE WHEN v_t <> 'cintura' AND NOT EXISTS (SELECT 1 FROM toada.medidas WHERE pessoa_id = p_pessoa AND tipo = v_t);
    -- A série é a do lado atual da pessoa (trocar de lado começa uma série nova, mudou.md).
    v_lado := CASE WHEN v_t IN ('braco_relaxado', 'braco_contraido', 'antebraco', 'coxa_proximal', 'coxa_medial', 'panturrilha')
                   THEN coalesce(v_c.lado_medida, 'direito') END;
    SELECT coalesce(jsonb_agg(jsonb_build_object('cm', u.valor_cm, 'medido_em', u.medido_em) ORDER BY u.medido_em, u.id), '[]'::jsonb)
      INTO v_ult
      FROM (SELECT m.id, m.valor_cm, m.medido_em FROM toada.medidas m
             WHERE m.pessoa_id = p_pessoa AND m.tipo = v_t AND m.lado IS NOT DISTINCT FROM v_lado
             ORDER BY m.medido_em DESC, m.id DESC LIMIT 3) u;
    -- Com o transtorno alimentar, os números ficam fechados (pontos-e-guia.md; mudou.md): só o nome de cada uma.
    IF v_ta THEN
      v_lis := v_lis || jsonb_build_object('tipo', v_t, 'lado', v_lado);
    ELSE
      v_lis := v_lis || jsonb_build_object('tipo', v_t, 'lado', v_lado,
        'ultima', v_ult -> (jsonb_array_length(v_ult) - 1),
        'ultimas', v_ult,
        'mudou', toada.mudou_medida(p_pessoa, v_t, v_lado));
    END IF;
  END LOOP;
  RETURN jsonb_build_object('ok', true, 'faixa_etaria', '18+', 'lado', coalesce(v_c.lado_medida, 'direito'),
    'medidas', v_lis, 'registradas', (SELECT count(*) FROM toada.medidas WHERE pessoa_id = p_pessoa),
    'fechado_por_alerta', v_ta);
END
$fn$;
COMMENT ON FUNCTION toada.medidas_do_corpo(uuid) IS 'Workflow 64 (POST /medidas/ver, E6): de 18 anos em diante, as medidas que a pessoa acompanha (a cintura e as já registradas), cada uma com a última, as 3 últimas da série do lado atual e o "mudou" (os números fechados com o alerta ou o histórico de transtorno alimentar), e o lado; de 14 a 17, só a altura, a data e a próxima, a cada 3 meses (DEC-066). Recusa sem o consentimento de saúde e com a conta à espera do responsável.';

-- Registrar em E6: grava e devolve a tela.
CREATE OR REPLACE FUNCTION toada.registrar_medidas_e6(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE v_r jsonb;
BEGIN
  IF jsonb_typeof(p_dados -> 'medidas') = 'array' AND jsonb_array_length(p_dados -> 'medidas') = 0 THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'nenhuma_medida');
  END IF;
  -- Em E6, cada tipo uma vez por pedido: dois pontos no mesmo instante pesariam na reta das 3 últimas (o V2, no
  -- workflow 11, continua como estava).
  IF jsonb_typeof(p_dados -> 'medidas') = 'array'
     AND (SELECT count(*) <> count(DISTINCT x ->> 'tipo') FROM jsonb_array_elements(p_dados -> 'medidas') x) THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido');
  END IF;
  v_r := toada.registrar_medidas(p_pessoa, p_dados);
  IF NOT (v_r ->> 'ok')::boolean THEN RETURN v_r; END IF;
  RETURN toada.medidas_do_corpo(p_pessoa) || jsonb_build_object('gravadas', v_r -> 'gravadas');
END
$fn$;
COMMENT ON FUNCTION toada.registrar_medidas_e6(uuid, jsonb) IS 'Workflow 64 (POST /medidas, "Registrar medidas" de E6): grava pela toada.registrar_medidas (pelo menos uma) e devolve E6.';

-- ---------------------------------------------------------------------------------------------------------------
-- 4. A tela Evolução (E): o resumo das medidas ganha a de 14 a 17 (a altura)
-- ---------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION toada.evolucao(p_pessoa uuid)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_m  text := toada.pode_gravar_saude(p_pessoa);
  v_r  jsonb;
  v_p  jsonb;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  v_r := toada.restricoes(p_pessoa);
  v_p := toada.evolucao_peso(p_pessoa);
  IF v_r ->> 'faixa_etaria' IS DISTINCT FROM '18+' THEN
    -- De 14 a 17: o peso (DEC-270) e a altura com a próxima medida; sem cintura nem gordura (DEC-066).
    RETURN jsonb_build_object('ok', true, 'faixa_etaria', v_r ->> 'faixa_etaria',
      'peso', jsonb_build_object('tendencia', v_p -> 'tendencia', 'pesagens_no_total', v_p -> 'pesagens_no_total'),
      'altura', toada.medidas_do_corpo(p_pessoa) -> 'altura');
  END IF;
  RETURN jsonb_build_object('ok', true, 'faixa_etaria', '18+',
    'peso', jsonb_build_object('tendencia', v_p -> 'tendencia', 'pesagens_no_total', v_p -> 'pesagens_no_total'),
    'medidas', jsonb_build_object('cintura', v_p -> 'cintura',
                                  'tipos', (SELECT count(DISTINCT tipo) FROM toada.medidas WHERE pessoa_id = p_pessoa)));
END
$fn$;
COMMENT ON FUNCTION toada.evolucao(uuid) IS 'Workflow 62 (POST /evolucao, E): o peso pela tendência e o resumo das medidas, de 18 anos em diante; de 14 a 17, o peso (DEC-270) e a altura com a próxima medida. As outras partes da entrega 4 acrescentam as suas chaves. Recusa sem o consentimento de saúde e com a conta à espera do responsável.';

-- ---------------------------------------------------------------------------------------------------------------
-- 5. Ninguém de fora: o app só chega ao banco pelo n8n (DEC-098)
-- ---------------------------------------------------------------------------------------------------------------
REVOKE ALL ON FUNCTION toada.registrar_medidas(uuid, jsonb), toada.mudou_medida(uuid, text, text, numeric),
  toada.medidas_do_corpo(uuid), toada.registrar_medidas_e6(uuid, jsonb), toada.evolucao(uuid) FROM PUBLIC;
