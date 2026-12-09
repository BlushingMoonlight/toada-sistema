-- 048_evolucao_peso.sql — O peso pela tendência, a cintura pela altura e a gordura estimada (entrega 4, DEC-270).
--
-- O que é: a pesagem pelo app (Registrar peso, de E e de E2), com o id_local da fila sem internet; a toada.tendencia_peso
--   (a média que dá mais peso às pesagens novas: motor.md, peça 7, item 1); a toada.cintura_altura (a faixa do NICE,
--   conhecimento/medidas/cintura-altura.md); a toada.gordura_estimada (a fórmula da Marinha, forma oficial do DoD,
--   conhecimento/medidas/estimativa-gordura.md); e os dados das telas Evolução (E) e Peso e cintura (E2), com os do
--   "Por que este número" da tendência e da cintura pela altura. Os protocolos estão em rascunho até o CRN e o CREF
--   (Q-155): os números daqui são os deles, como regra fixa do Toada (DEC-051).
-- Quem usa: o workflow 60 (POST /peso) e o 62 (POST /evolucao e /evolucao/peso). O teste é o testes/sql/evolucao_peso.sql.
-- Pode rodar de novo: sim (ADD COLUMN IF NOT EXISTS, CREATE ... IF NOT EXISTS e CREATE OR REPLACE).
-- Esquema: toada. Dono: toada_n8n. Dado sensível (LGPD, art. 11): o peso e as medidas. Nada se grava nem se lê sem o
--   consentimento de saúde nem com a conta à espera do responsável (toada.pode_gravar_saude). De 14 a 17, a evolução
--   mostra o peso (decisão do Jean, DEC-270), sem peso-alvo, cintura, cintura pela altura nem gordura (DEC-066).
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. A pesagem pelo app: o id_local da fila sem internet
-- ---------------------------------------------------------------------------------------------------------------
ALTER TABLE toada.pesagens ADD COLUMN IF NOT EXISTS id_local text CHECK (id_local ~ '^[A-Za-z0-9_-]{8,64}$');
CREATE UNIQUE INDEX IF NOT EXISTS pesagens_id_local ON toada.pesagens (pessoa_id, id_local) WHERE id_local IS NOT NULL;
COMMENT ON COLUMN toada.pesagens.id_local IS 'O número que o aparelho deu à pesagem feita em Registrar peso (E e E2): o mesmo pedido mandado de novo (a fila sem internet) não duplica. Vazio na pesagem do começo e na da Polar.';

-- ---------------------------------------------------------------------------------------------------------------
-- 2. O peso pela tendência (motor.md, peça 7; regra fixa, "média móvel")
-- ---------------------------------------------------------------------------------------------------------------
-- Um ponto por dia (a média das pesagens do dia, no fuso de Brasília). A tendência começa no primeiro peso e, a cada
-- dia com pesagem, anda uma fração da distância até o peso do dia: 1 − 0,9 elevado aos dias desde a pesagem anterior
-- (0,10 com pesagem todo dia; 0,52 com uma por semana). Assim, quem se pesa todo dia e quem se pesa uma vez por semana
-- têm a mesma suavidade no tempo, e o peso do dia (água, sal, intestino) pesa pouco. A fração tem teto em 30 dias.
CREATE OR REPLACE FUNCTION toada.tendencia_peso(p_pessoa uuid)
RETURNS TABLE (dia date, peso numeric, tendencia numeric)
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_t   numeric;
  v_ant date;
  v_x   record;
BEGIN
  FOR v_x IN SELECT (g.medido_em AT TIME ZONE 'America/Sao_Paulo')::date AS d, avg(g.peso_kg) AS p
               FROM toada.pesagens g WHERE g.pessoa_id = p_pessoa
              GROUP BY 1 ORDER BY 1 LOOP
    IF v_t IS NULL THEN v_t := v_x.p;
    ELSE v_t := v_t + (1 - power(0.9::numeric, least(v_x.d - v_ant, 30))) * (v_x.p - v_t);
    END IF;
    v_ant := v_x.d;
    dia := v_x.d; peso := round(v_x.p, 2); tendencia := round(v_t, 2);
    RETURN NEXT;
  END LOOP;
END
$fn$;
COMMENT ON FUNCTION toada.tendencia_peso(uuid) IS 'O peso pela tendência (motor.md, peça 7): um ponto por dia com pesagem (a média do dia), e a tendência que anda 1 − 0,9^(dias desde a anterior) da distância até o peso do dia, com teto em 30 dias. Regra fixa do Toada (média móvel).';

-- ---------------------------------------------------------------------------------------------------------------
-- 3. A cintura pela altura (conhecimento/medidas/cintura-altura.md; a faixa do NICE NG246)
-- ---------------------------------------------------------------------------------------------------------------
-- Duas casas; a faixa sai do número já arredondado. Abaixo de 0,4, sem rótulo. Com IMC de 35 ou mais, sem faixa e com
-- a indicação do médico (NICE 1.9.5). Só a cintura do ponto médio (a da tabela medidas, DEC-066).
CREATE OR REPLACE FUNCTION toada.cintura_altura(p_cintura numeric, p_altura numeric, p_peso numeric)
RETURNS jsonb
LANGUAGE plpgsql IMMUTABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_r   numeric;
  v_imc numeric;
BEGIN
  IF p_cintura IS NULL OR p_altura IS NULL OR p_altura <= 0 THEN RETURN NULL; END IF;
  v_r := round(p_cintura / p_altura, 2);
  v_imc := CASE WHEN p_peso IS NOT NULL THEN p_peso / power(p_altura / 100, 2) END;
  RETURN jsonb_build_object('valor', v_r, 'cintura_cm', p_cintura, 'altura_cm', p_altura,
    'faixa', CASE WHEN v_imc >= 35 THEN NULL
                  WHEN v_r < 0.4 THEN NULL
                  WHEN v_r < 0.5 THEN 'saudavel'
                  WHEN v_r < 0.6 THEN 'aumentada'
                  ELSE 'alta' END,
    'imc_35_ou_mais', coalesce(v_imc >= 35, false),
    -- De 0,5 para cima, ou com IMC de 35 ou mais: o aviso fixo que indica o médico, sem urgência.
    'indica_medico', coalesce(v_imc >= 35, false) OR v_r >= 0.5);
END
$fn$;
COMMENT ON FUNCTION toada.cintura_altura(numeric, numeric, numeric) IS 'A cintura pela altura com duas casas e a faixa do NICE (saudavel de 0,4 a 0,49, aumentada de 0,5 a 0,59, alta de 0,6 para cima; abaixo de 0,4 sem rótulo; com IMC de 35 ou mais, sem faixa). indica_medico de 0,5 para cima ou com IMC de 35 ou mais. Rascunho até o CRN (Q-155).';

-- ---------------------------------------------------------------------------------------------------------------
-- 4. A gordura estimada (conhecimento/medidas/estimativa-gordura.md; Marinha, forma oficial do DoD, em polegadas)
-- ---------------------------------------------------------------------------------------------------------------
-- Homens: abdômen e pescoço; mulheres: cintura, quadril e pescoço; "prefiro não dizer": a média das duas (pede as
-- quatro). Sem uma das medidas, ou com a conta do log em zero ou menos, não estima. O número sai inteiro, com a faixa de
-- ±4 pontos, sempre como estimativa. Nunca por foto (DEC-029) e nunca liga a Katch-McArdle (DEC-068).
CREATE OR REPLACE FUNCTION toada.gordura_marinha(p_sexo text, p_altura numeric, p_abdomen numeric, p_cintura numeric,
                                                 p_quadril numeric, p_pescoco numeric)
RETURNS numeric
LANGUAGE plpgsql IMMUTABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_m numeric;
  v_f numeric;
BEGIN
  IF p_altura IS NULL OR p_pescoco IS NULL THEN RETURN NULL; END IF;
  IF p_sexo IN ('masculino', 'nao_dizer') AND p_abdomen IS NOT NULL AND p_abdomen - p_pescoco > 0 THEN
    v_m := 86.010 * log((p_abdomen - p_pescoco) / 2.54) - 70.041 * log(p_altura / 2.54) + 36.76;
  END IF;
  IF p_sexo IN ('feminino', 'nao_dizer') AND p_cintura IS NOT NULL AND p_quadril IS NOT NULL AND p_cintura + p_quadril - p_pescoco > 0 THEN
    v_f := 163.205 * log((p_cintura + p_quadril - p_pescoco) / 2.54) - 97.684 * log(p_altura / 2.54) - 78.387;
  END IF;
  RETURN CASE p_sexo WHEN 'masculino' THEN v_m WHEN 'feminino' THEN v_f
                     ELSE CASE WHEN v_m IS NOT NULL AND v_f IS NOT NULL THEN (v_m + v_f) / 2 END END;
END
$fn$;
COMMENT ON FUNCTION toada.gordura_marinha(text, numeric, numeric, numeric, numeric, numeric) IS 'A % de gordura pela fórmula da Marinha (Hodgdon e Beckett, forma do DoD, medidas em cm divididas por 2,54 antes do log10). Homens: abdômen e pescoço; mulheres: cintura, quadril e pescoço; nao_dizer: a média das duas. Vazio sem as medidas ou com a conta do log em zero ou menos. Rascunho até o CRN e o CREF (Q-155).';

-- A gordura estimada da pessoa, com as últimas medidas de cada tipo. Só 18 ou mais; com o alerta de transtorno
-- alimentar, fechada (o protocolo, "Os limites fixos por cima").
CREATE OR REPLACE FUNCTION toada.gordura_estimada(p_pessoa uuid)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_c   toada.corpo;
  v_m   jsonb;
  v_g   numeric;
  v_pct integer;
BEGIN
  SELECT * INTO v_c FROM toada.corpo WHERE pessoa_id = p_pessoa;
  IF v_c.sexo_calculo IS NULL OR v_c.altura_cm IS NULL THEN RETURN NULL; END IF;
  SELECT jsonb_object_agg(u.tipo, u.valor_cm) INTO v_m
    FROM (SELECT DISTINCT ON (m.tipo) m.tipo, m.valor_cm FROM toada.medidas m
           WHERE m.pessoa_id = p_pessoa AND m.tipo IN ('abdomen', 'cintura', 'quadril', 'pescoco')
           ORDER BY m.tipo, m.medido_em DESC, m.id DESC) u;
  v_g := toada.gordura_marinha(v_c.sexo_calculo, v_c.altura_cm, (v_m ->> 'abdomen')::numeric, (v_m ->> 'cintura')::numeric,
                               (v_m ->> 'quadril')::numeric, (v_m ->> 'pescoco')::numeric);
  IF v_g IS NULL OR v_g < 2 OR v_g > 70 THEN RETURN NULL; END IF;
  v_pct := round(v_g);
  RETURN jsonb_build_object('pct', v_pct, 'de', greatest(v_pct - 4, 2), 'ate', v_pct + 4, 'estimativa', true,
    'medidas', CASE v_c.sexo_calculo WHEN 'masculino' THEN '["abdomen", "pescoco"]'::jsonb
                                     WHEN 'feminino' THEN '["cintura", "quadril", "pescoco"]'::jsonb
                                     ELSE '["abdomen", "cintura", "quadril", "pescoco"]'::jsonb END);
END
$fn$;
COMMENT ON FUNCTION toada.gordura_estimada(uuid) IS 'A gordura estimada da pessoa pelas últimas medidas (a toada.gordura_marinha): o número inteiro, a faixa de ±4 pontos e as medidas usadas, sempre marcada como estimativa. Vazio sem as medidas. Quem chama confere a faixa etária e o alerta de transtorno alimentar.';

-- ---------------------------------------------------------------------------------------------------------------
-- 5. Registrar peso (workflow 60, POST /peso)
-- ---------------------------------------------------------------------------------------------------------------
-- { id_local, peso_kg, medido_em }. De 25 a 350 kg (a mesma faixa da tabela), até 10 pesagens por dia; o mesmo
-- id_local não duplica. Devolve os dados de E2 (de 14 a 17, sem cintura nem gordura, DEC-270).
CREATE OR REPLACE FUNCTION toada.registrar_peso(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_m   text := toada.pode_gravar_saude(p_pessoa);
  v_loc text := p_dados ->> 'id_local';
  v_kg  numeric;
  v_em  timestamptz;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  IF jsonb_typeof(p_dados) IS DISTINCT FROM 'object' OR v_loc IS NULL OR v_loc !~ '^[A-Za-z0-9_-]{8,64}$' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'pedido_invalido');
  END IF;
  v_kg := CASE WHEN jsonb_typeof(p_dados -> 'peso_kg') = 'number' THEN round((p_dados ->> 'peso_kg')::numeric, 1) END;
  IF v_kg IS NULL OR v_kg < 25 OR v_kg > 350 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'peso_invalido'); END IF;
  v_em := toada.quando_valido(p_dados ->> 'medido_em');
  IF v_em IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'hora_invalida'); END IF;
  PERFORM 1 FROM toada.pessoas WHERE id = p_pessoa FOR NO KEY UPDATE;
  IF NOT EXISTS (SELECT 1 FROM toada.pesagens WHERE pessoa_id = p_pessoa AND id_local = v_loc)
     AND (SELECT count(*) FROM toada.pesagens WHERE pessoa_id = p_pessoa
             AND (medido_em AT TIME ZONE 'America/Sao_Paulo')::date = (v_em AT TIME ZONE 'America/Sao_Paulo')::date) >= 10 THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'limite_dia');
  END IF;
  INSERT INTO toada.pesagens (pessoa_id, peso_kg, medido_em, fonte, id_local)
  VALUES (p_pessoa, v_kg, v_em, 'pessoa', v_loc)
  ON CONFLICT (pessoa_id, id_local) WHERE id_local IS NOT NULL DO NOTHING;
  RETURN toada.evolucao_peso(p_pessoa);
END
$fn$;
COMMENT ON FUNCTION toada.registrar_peso(uuid, jsonb) IS 'Workflow 60 (POST /peso, "Registrar peso" de E e E2): grava a pesagem (25 a 350 kg, uma casa; até 10 por dia; o mesmo id_local não duplica) e devolve os dados de E2. De 14 a 17 também (DEC-270: o peso aparece; sem cintura nem gordura). Recusa sem o consentimento de saúde e com a conta à espera do responsável.';

-- ---------------------------------------------------------------------------------------------------------------
-- 6. Peso e cintura (E2) e o "Por que este número" da tendência e da cintura pela altura
-- ---------------------------------------------------------------------------------------------------------------
-- A tendência aparece com 3 pesagens ou mais (em dias diferentes); a variação é a tendência de hoje menos a de 4
-- semanas atrás (a do último dia com pesagem até lá; sem nenhum, a do primeiro dia). O gráfico leva os pontos das
-- últimas 8 semanas. De 14 a 17, o peso aparece (decisão do Jean, DEC-270), sem cintura, cintura pela altura nem
-- gordura (DEC-066). Com o transtorno alimentar, a cintura, a cintura pela altura e a gordura estimada ficam fechadas.
CREATE OR REPLACE FUNCTION toada.evolucao_peso(p_pessoa uuid)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_m     text := toada.pode_gravar_saude(p_pessoa);
  v_r     jsonb;
  v_hoje  date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  v_serie jsonb;
  v_todos jsonb;
  v_n     integer;
  v_ult_dia date;
  v_ult_t numeric;
  v_ant_dia date;
  v_ant   numeric;
  v_alt   numeric;
  v_cint  record;
  v_peso  numeric;
  v_ta    boolean;
  v_ado   boolean;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  v_r := toada.restricoes(p_pessoa);
  -- De 14 a 17, os números do corpo além do peso ficam fechados (DEC-066), como com o transtorno alimentar.
  v_ado := v_r ->> 'faixa_etaria' IS DISTINCT FROM '18+';
  -- O transtorno alimentar fecha os números do corpo: o alerta aberto ou o histórico declarado na triagem (como o
  -- Hoje e a C10, DEC-198).
  v_ta := coalesce(v_r -> 'alertas', '[]'::jsonb) ? 'transtorno_alimentar'
          OR coalesce(v_r -> 'motivos', '[]'::jsonb) ? 'historico_ta';

  -- A tendência é calculada uma vez só, e as contas abaixo leem dela.
  SELECT coalesce(jsonb_agg(jsonb_build_object('dia', t.dia, 'peso', t.peso, 'tendencia', t.tendencia) ORDER BY t.dia), '[]'::jsonb)
    INTO v_todos FROM toada.tendencia_peso(p_pessoa) t;
  v_n := jsonb_array_length(v_todos);
  IF v_n > 0 THEN
    v_ult_dia := (v_todos -> (v_n - 1) ->> 'dia')::date;
    v_ult_t   := (v_todos -> (v_n - 1) ->> 'tendencia')::numeric;
    -- A variação parte do último ponto até 4 semanas atrás; sem ele, do primeiro dia, e a tela diz quantos dias são.
    SELECT (e ->> 'dia')::date, (e ->> 'tendencia')::numeric INTO v_ant_dia, v_ant
      FROM jsonb_array_elements(v_todos) e WHERE (e ->> 'dia')::date <= v_hoje - 28
     ORDER BY (e ->> 'dia')::date DESC LIMIT 1;
    IF v_ant IS NULL THEN
      v_ant_dia := (v_todos -> 0 ->> 'dia')::date;
      v_ant     := (v_todos -> 0 ->> 'tendencia')::numeric;
    END IF;
  END IF;
  SELECT coalesce(jsonb_agg(e ORDER BY (e ->> 'dia')::date), '[]'::jsonb) INTO v_serie
    FROM jsonb_array_elements(v_todos) e WHERE (e ->> 'dia')::date > v_hoje - 56;

  SELECT altura_cm INTO v_alt FROM toada.corpo WHERE pessoa_id = p_pessoa;
  SELECT m.valor_cm, m.medido_em, m.lado INTO v_cint FROM toada.medidas m
   WHERE m.pessoa_id = p_pessoa AND m.tipo = 'cintura' ORDER BY m.medido_em DESC, m.id DESC LIMIT 1;
  SELECT g.peso_kg INTO v_peso FROM toada.pesagens g WHERE g.pessoa_id = p_pessoa ORDER BY g.medido_em DESC, g.id DESC LIMIT 1;

  RETURN jsonb_build_object('ok', true, 'faixa_etaria', v_r ->> 'faixa_etaria',
    'pesagens_no_total', (SELECT count(*) FROM toada.pesagens WHERE pessoa_id = p_pessoa),
    'dias_com_pesagem', v_n,
    'tendencia', CASE WHEN v_n >= 3 THEN jsonb_build_object(
        'kg', round(v_ult_t, 1), 'dia', v_ult_dia,
        'variacao_4_semanas', round(v_ult_t - v_ant, 1),
        -- Quantos dias a variação cobre: 28 ou mais, "em 4 semanas"; menos, a tela diz os dias.
        'variacao_dias', v_ult_dia - v_ant_dia,
        -- Os dados do "Por que este número" (PQ da tendência): quantas pesagens entraram nas 4 semanas (pelo dia no
        -- fuso de Brasília, como a variação) e a última.
        'pesagens_4_semanas', (SELECT count(*) FROM toada.pesagens WHERE pessoa_id = p_pessoa
                                AND (medido_em AT TIME ZONE 'America/Sao_Paulo')::date > v_hoje - 28),
        'ultima_kg', (SELECT g.peso_kg FROM toada.pesagens g WHERE g.pessoa_id = p_pessoa ORDER BY g.medido_em DESC, g.id DESC LIMIT 1),
        'regra', 'fixa') END,
    'serie', CASE WHEN v_n >= 3 THEN v_serie ELSE '[]'::jsonb END,
    'pesagens', coalesce((SELECT jsonb_agg(jsonb_build_object('id', g.id, 'kg', round(g.peso_kg, 1), 'medido_em', g.medido_em, 'fonte', g.fonte)
                                           ORDER BY g.medido_em DESC, g.id DESC)
                            FROM (SELECT * FROM toada.pesagens WHERE pessoa_id = p_pessoa ORDER BY medido_em DESC, id DESC LIMIT 10) g), '[]'::jsonb),
    -- Com o transtorno alimentar, os números da cintura ficam fechados (pontos-e-guia.md; mudou.md).
    'cintura', CASE WHEN v_cint.valor_cm IS NOT NULL AND NOT v_ta AND NOT v_ado THEN jsonb_build_object('cm', v_cint.valor_cm, 'medido_em', v_cint.medido_em) END,
    'cintura_altura', CASE WHEN NOT v_ta AND NOT v_ado THEN toada.cintura_altura(v_cint.valor_cm, v_alt, v_peso) END,
    'gordura_estimada', CASE WHEN NOT v_ta AND NOT v_ado THEN toada.gordura_estimada(p_pessoa) END,
    'fechado_por_alerta', v_ta);
END
$fn$;
COMMENT ON FUNCTION toada.evolucao_peso(uuid) IS 'Workflow 62 (POST /evolucao/peso, E2) e o 60 depois de registrar: a tendência (com 3 dias de pesagem ou mais; a variação de 4 semanas e os dados do PQ), os pontos das últimas 8 semanas, as 10 pesagens mais novas, a última cintura, a cintura pela altura e a gordura estimada (fechadas com o alerta ou o histórico de transtorno alimentar). De 14 a 17, só o peso (DEC-270). Recusa sem o consentimento de saúde e com a conta à espera do responsável.';

-- ---------------------------------------------------------------------------------------------------------------
-- 7. A tela Evolução (E): o que está pronto nesta parte
-- ---------------------------------------------------------------------------------------------------------------
-- Nesta parte: o peso pela tendência (18 ou mais) e o resumo dos atalhos (a última cintura; quantas medidas). O resumo
-- da semana, a constância, a força, a corrida, os marcos, os exames e os testes entram nas partes seguintes da
-- entrega 4, cada uma com a sua chave; a tela mostra só o que vier.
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
    -- De 14 a 17: o peso aparece (DEC-270), sem cintura nem gordura (DEC-066); o resto entra com as partes seguintes.
    RETURN jsonb_build_object('ok', true, 'faixa_etaria', v_r ->> 'faixa_etaria',
      'peso', jsonb_build_object('tendencia', v_p -> 'tendencia', 'pesagens_no_total', v_p -> 'pesagens_no_total'));
  END IF;
  RETURN jsonb_build_object('ok', true, 'faixa_etaria', '18+',
    'peso', jsonb_build_object('tendencia', v_p -> 'tendencia', 'pesagens_no_total', v_p -> 'pesagens_no_total'),
    'medidas', jsonb_build_object('cintura', v_p -> 'cintura',
                                  'tipos', (SELECT count(DISTINCT tipo) FROM toada.medidas WHERE pessoa_id = p_pessoa)));
END
$fn$;
COMMENT ON FUNCTION toada.evolucao(uuid) IS 'Workflow 62 (POST /evolucao, E): nesta parte, o peso pela tendência e o resumo das medidas, de 18 anos em diante; de 14 a 17, só o peso (DEC-270). As outras partes da entrega 4 acrescentam as suas chaves. Recusa sem o consentimento de saúde e com a conta à espera do responsável.';

-- ---------------------------------------------------------------------------------------------------------------
-- 8. Ninguém de fora: o app só chega ao banco pelo n8n (DEC-098)
-- ---------------------------------------------------------------------------------------------------------------
REVOKE ALL ON FUNCTION toada.tendencia_peso(uuid), toada.cintura_altura(numeric, numeric, numeric),
  toada.gordura_marinha(text, numeric, numeric, numeric, numeric, numeric), toada.gordura_estimada(uuid),
  toada.registrar_peso(uuid, jsonb), toada.evolucao_peso(uuid), toada.evolucao(uuid) FROM PUBLIC;
