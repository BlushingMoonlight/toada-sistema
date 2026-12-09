-- 033_metas_e_refeicao.sql — Duas correções pequenas da comida e das metas (DEC-191).
--
-- O que é: (1) a toada.metas_do_dia de novo (a do sql/026), que sem calorias à vista (14 a 17, gestação, transtorno
--   alimentar) deixa de mandar o gasto e as calorias como chaves vazias, como já fazia com o carboidrato e a gordura;
--   a toada.limites_metas de novo (a do sql/021), sem os limites das calorias nesse caso; (2) a toada.mudar_refeicao de
--   novo (a do sql/026), que trava a pessoa antes da refeição, como a toada.registrar_refeicao: mudar uma refeição para
--   outro dia ao mesmo tempo que outra entra nele não passa do teto de 50.
-- Quem usa: o workflow 34 (POST /metas), o 30 e o 33 (metas_do_dia) e o 30 (POST /refeicao/mudar). O teste é o
--   testes/sql/metas_e_refeicao.sql.
-- Pode rodar de novo: sim (só CREATE OR REPLACE).
-- Esquema: toada. Dono: toada_n8n. Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. As metas sem as chaves das calorias para quem não as vê
-- ---------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION toada.metas_do_dia(p_pessoa uuid)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_dia   date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  v_calc  jsonb;
  v_prot  jsonb;
  v_ant   toada.metas_dia;
  v_tem   boolean;
  v_e     record;
  v_lim   jsonb;
  v_val   numeric;
  v_esc   jsonb := '{}'::jsonb;
  v_cort  jsonb := '{}'::jsonb;
  k       text;
  v_novo  numeric;
  v_velho numeric;
  v_mac   jsonb;
  v_sem   boolean;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM toada.pessoas WHERE id = p_pessoa AND estado = 'ativa') THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sem_conta');
  END IF;
  IF NOT toada.saude_consentida(p_pessoa) THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_consentimento'); END IF;
  -- Uma de cada vez por pessoa: o histórico nunca duplica.
  PERFORM 1 FROM toada.pessoas WHERE id = p_pessoa FOR NO KEY UPDATE;
  v_calc := toada.calcular_metas(p_pessoa);
  IF v_calc IS NULL OR NOT EXISTS (SELECT 1 FROM toada.objetivos WHERE pessoa_id = p_pessoa) THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sem_perfil');
  END IF;
  v_prot := toada.protocolo_da_meta((v_calc -> 'restricoes' ->> 'faixa_etaria') = '14-17');

  -- A meta escolhida vale no lugar da calculada, cortada pelos limites de hoje. O corte vale só no dia: a escolha da
  -- pessoa fica como ela escolheu e volta quando o limite deixa (o peso subiu de novo).
  FOR v_e IN SELECT * FROM toada.metas_escolhidas WHERE pessoa_id = p_pessoa LOOP
    v_lim := toada.limites_meta(v_calc, v_e.meta);
    IF NOT (v_lim ->> 'pode')::boolean OR v_calc ->> v_e.meta IS NULL THEN CONTINUE; END IF;
    v_val := least(greatest(v_e.valor, (v_lim ->> 'min')::numeric), (v_lim ->> 'max')::numeric);
    IF v_e.meta = 'agua' THEN v_val := round(v_val, 1); ELSE v_val := round(v_val); END IF;
    v_esc := v_esc || jsonb_build_object(v_e.meta, true);
    IF v_val <> v_e.valor THEN
      v_cort := v_cort || jsonb_build_object(v_e.meta, CASE WHEN v_val > v_e.valor THEN v_lim ->> 'regra_min' ELSE v_lim ->> 'regra_max' END);
    END IF;
    v_calc := jsonb_set(v_calc, ARRAY[v_e.meta], to_jsonb(v_val));
  END LOOP;
  -- O carboidrato e a gordura, da meta final de calorias e de proteína (sql/026).
  -- Sem calorias à vista (14 a 17, gestação, transtorno alimentar), as duas não existem para a pessoa: nem a chave sai
  -- (DEC-063, como o gasto e as calorias no /hoje do sql/025).
  v_sem := coalesce((v_calc -> 'restricoes' ->> 'sem_calorias_a_vista')::boolean, true);
  v_calc := jsonb_set(v_calc, '{conta}', (v_calc -> 'conta') || jsonb_build_object('escolhidas', v_esc, 'limitadas', v_cort));
  IF NOT v_sem THEN
    v_mac := toada.macros_do_dia((v_calc ->> 'calorias')::numeric, (v_calc ->> 'proteina')::numeric, (v_calc -> 'conta' ->> 'peso_kg')::numeric);
    v_calc := v_calc || jsonb_build_object('carboidrato', v_mac -> 'carboidrato', 'gordura', v_mac -> 'gordura');
    IF v_mac ->> 'gordura' IS NOT NULL THEN
      v_calc := jsonb_set(v_calc, '{conta,macros}', jsonb_build_object('gordura_pct_calorias', 25, 'gordura_min_g_kg', 0.5,
                                                                         'gordura_regra', v_mac -> 'gordura_regra'));
    END IF;
  END IF;

  -- O histórico do sistema: só quando o número muda de um cálculo para o outro (o primeiro não é mudança). A meta que
  -- a pessoa acabou de mudar ou de voltar ao cálculo (uma linha do histórico mais nova que o último cálculo) não entra
  -- de novo; a escolhida que um limite cortou entra como "limitada". O carboidrato e a gordura não entram: seguem as
  -- calorias e a proteína, que já entram.
  SELECT * INTO v_ant FROM toada.metas_dia WHERE pessoa_id = p_pessoa ORDER BY dia DESC LIMIT 1;
  v_tem := FOUND;
  IF v_tem THEN
    FOREACH k IN ARRAY ARRAY['gasto', 'calorias', 'proteina', 'agua', 'refeicoes'] LOOP
      IF EXISTS (SELECT 1 FROM toada.historico_metas h WHERE h.pessoa_id = p_pessoa AND h.meta = k AND h.em > v_ant.calculado_em) THEN
        CONTINUE;
      END IF;
      v_novo := (v_calc ->> k)::numeric;
      v_velho := CASE k WHEN 'gasto' THEN v_ant.gasto WHEN 'calorias' THEN v_ant.calorias WHEN 'proteina' THEN v_ant.proteina
                        WHEN 'agua' THEN v_ant.agua ELSE v_ant.refeicoes END;
      IF v_novo IS DISTINCT FROM v_velho THEN
        INSERT INTO toada.historico_metas (pessoa_id, meta, antes, depois, quem, motivo, protocolo_usado)
        VALUES (p_pessoa, k, v_velho, v_novo, 'sistema', CASE WHEN v_cort ? k THEN 'limitada' ELSE 'recalculada' END,
                coalesce(v_prot -> k, v_prot -> 'calorias'));
      END IF;
    END LOOP;
  END IF;

  INSERT INTO toada.metas_dia (pessoa_id, dia, gasto, repouso, calorias, proteina, carboidrato, gordura, agua, refeicoes, conta, protocolo_usado, calculado_em)
  VALUES (p_pessoa, v_dia, (v_calc ->> 'gasto')::integer, (v_calc ->> 'repouso')::integer, (v_calc ->> 'calorias')::integer,
          (v_calc ->> 'proteina')::integer, (v_calc ->> 'carboidrato')::integer, (v_calc ->> 'gordura')::integer,
          (v_calc ->> 'agua')::numeric, (v_calc ->> 'refeicoes')::smallint, v_calc -> 'conta', v_prot, clock_timestamp())
  ON CONFLICT (pessoa_id, dia) DO UPDATE SET gasto = EXCLUDED.gasto, repouso = EXCLUDED.repouso, calorias = EXCLUDED.calorias,
    proteina = EXCLUDED.proteina, carboidrato = EXCLUDED.carboidrato, gordura = EXCLUDED.gordura, agua = EXCLUDED.agua,
    refeicoes = EXCLUDED.refeicoes, conta = EXCLUDED.conta, protocolo_usado = EXCLUDED.protocolo_usado, calculado_em = EXCLUDED.calculado_em;

  RETURN jsonb_build_object('ok', true, 'dia', v_dia,
    -- Sem calorias à vista (14 a 17, gestação, transtorno alimentar), o gasto e as calorias não saem nem como chave
    -- vazia, como o carboidrato e a gordura (DEC-063; sql/033).
    'metas', jsonb_build_object('proteina', v_calc -> 'proteina', 'agua', v_calc -> 'agua', 'refeicoes', v_calc -> 'refeicoes')
               || CASE WHEN v_sem THEN '{}'::jsonb
                       ELSE jsonb_build_object('gasto', v_calc -> 'gasto', 'calorias', v_calc -> 'calorias',
                                               'carboidrato', v_calc -> 'carboidrato', 'gordura', v_calc -> 'gordura') END,
    'escolhidas', v_esc, 'limitadas', v_cort,
    'sem_meta', jsonb_build_object('calorias_a_vista', (v_calc -> 'restricoes' ->> 'sem_calorias_a_vista')::boolean,
                                   'proteina_agua', (v_calc -> 'restricoes' ->> 'sem_meta_proteina_agua')::boolean,
                                   'gestacao', (v_calc -> 'restricoes' ->> 'gestacao')::boolean),
    'faixa_etaria', v_calc -> 'restricoes' -> 'faixa_etaria',
    'ultimas', (SELECT coalesce(jsonb_object_agg(h.meta, jsonb_build_object('em', h.em, 'antes', h.antes, 'depois', h.depois, 'quem', h.quem, 'motivo', h.motivo)), '{}'::jsonb)
                  FROM (SELECT DISTINCT ON (meta) * FROM toada.historico_metas WHERE pessoa_id = p_pessoa ORDER BY meta, em DESC, id DESC) h
                 -- De 14 a 17, na gestação e com transtorno alimentar, nem a mudança do gasto e das calorias aparece.
                 WHERE NOT ((v_calc -> 'restricoes' ->> 'sem_calorias_a_vista')::boolean AND h.meta IN ('gasto', 'calorias'))));
END
$fn$;
COMMENT ON FUNCTION toada.metas_do_dia(uuid) IS 'Workflow 34 (POST /metas, C8 e o Hoje) e workflows 30 e 33: as metas de hoje, com a escolhida pela pessoa no lugar da calculada (dentro dos limites de hoje), o carboidrato e a gordura que saem delas (sql/026) e a última mudança de cada uma. Grava o dia e, quando um número muda, o historico_metas. Sem o consentimento de saúde, não calcula (DEC-135). Sem calorias à vista, o gasto, as calorias, o carboidrato e a gordura nem saem como chave (sql/033).';

CREATE OR REPLACE FUNCTION toada.limites_metas(p_pessoa uuid)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE v_calc jsonb;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM toada.pessoas WHERE id = p_pessoa AND estado = 'ativa') OR NOT toada.saude_consentida(p_pessoa) THEN
    RETURN NULL;
  END IF;
  v_calc := toada.calcular_metas(p_pessoa);
  IF v_calc IS NULL THEN RETURN NULL; END IF;
  RETURN jsonb_build_object('proteina', toada.limites_meta(v_calc, 'proteina'), 'agua', toada.limites_meta(v_calc, 'agua'))
      || CASE WHEN coalesce((v_calc -> 'restricoes' ->> 'sem_calorias_a_vista')::boolean, true) THEN '{}'::jsonb
              ELSE jsonb_build_object('calorias', toada.limites_meta(v_calc, 'calorias')) END;
END
$fn$;
COMMENT ON FUNCTION toada.limites_metas(uuid) IS 'Workflow 34 (GET /metas): o mínimo e o máximo de cada meta hoje, com a regra de cada ponta, para a tela de "Mudar meta". Sem calorias à vista, sem a chave das calorias (sql/033).';

-- ---------------------------------------------------------------------------------------------------------------
-- 2. O "Mudar refeição" com a pessoa travada antes
-- ---------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION toada.mudar_refeicao(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_m     text := toada.pode_gravar_saude(p_pessoa);
  v_r     toada.refeicoes;
  v_id    uuid;
  v_em    timestamptz;
  v_tipo  text;
  v_novos jsonb := '[]'::jsonb;
  v_i     jsonb;
  v_c     jsonb;
  v_q     numeric;
  v_ant   jsonb;
  v_vistos bigint[] := '{}';
  k       integer := 0;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  -- Uma de cada vez por pessoa, como a toada.registrar_refeicao, e na mesma ordem (a pessoa antes da refeição): mudar a
  -- refeição para outro dia ao mesmo tempo que outra entra nele não passa do teto de 50 (sql/033).
  PERFORM 1 FROM toada.pessoas WHERE id = p_pessoa FOR NO KEY UPDATE;
  BEGIN v_id := (p_dados ->> 'id')::uuid;
  EXCEPTION WHEN invalid_text_representation THEN RETURN jsonb_build_object('ok', false, 'motivo', 'refeicao_invalida'); END;
  SELECT * INTO v_r FROM toada.refeicoes WHERE id = v_id AND pessoa_id = p_pessoa FOR UPDATE;
  IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'motivo', 'refeicao_invalida'); END IF;
  v_em := CASE WHEN p_dados ? 'comida_em' THEN toada.quando_valido(p_dados ->> 'comida_em') ELSE v_r.comida_em END;
  IF v_em IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'hora_invalida'); END IF;
  v_tipo := coalesce(nullif(p_dados ->> 'tipo', ''), v_r.tipo);
  IF v_tipo NOT IN ('cafe', 'almoco', 'lanche', 'jantar', 'outra') THEN RETURN jsonb_build_object('ok', false, 'motivo', 'tipo_invalido'); END IF;
  -- Mudar para outro dia respeita o teto de 50 refeições daquele dia.
  IF (v_em AT TIME ZONE 'America/Sao_Paulo')::date <> v_r.dia
     AND (SELECT count(*) FROM toada.refeicoes WHERE pessoa_id = p_pessoa AND dia = (v_em AT TIME ZONE 'America/Sao_Paulo')::date) >= 50 THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'limite_dia');
  END IF;

  IF p_dados ? 'itens' THEN
    IF jsonb_typeof(p_dados -> 'itens') IS DISTINCT FROM 'array' OR jsonb_array_length(p_dados -> 'itens') = 0 THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'sem_itens');   -- tirar tudo é "Apagar refeição"
    END IF;
    IF jsonb_array_length(p_dados -> 'itens') > 30 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'itens_demais'); END IF;
    FOR v_i IN SELECT * FROM jsonb_array_elements(p_dados -> 'itens') LOOP
      k := k + 1;
      IF jsonb_typeof(v_i) <> 'object' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'alimento_invalido', 'item', k); END IF;
      IF jsonb_typeof(v_i -> 'alimento_id') = 'number' THEN
        v_q := CASE WHEN jsonb_typeof(v_i -> 'quantidade') = 'number' THEN (v_i ->> 'quantidade')::numeric END;
        v_c := toada.item_calculado((v_i ->> 'alimento_id')::numeric::bigint, v_i ->> 'medida', v_q);
        IF NOT (v_c ->> 'ok')::boolean THEN RETURN v_c || jsonb_build_object('item', k); END IF;
      ELSIF jsonb_typeof(v_i -> 'item_id') = 'number' THEN
        -- O mesmo item duas vezes duplicaria o que foi comido: recusado.
        IF (v_i ->> 'item_id')::numeric::bigint = ANY (v_vistos) THEN
          RETURN jsonb_build_object('ok', false, 'motivo', 'item_repetido', 'item', k);
        END IF;
        v_vistos := v_vistos || (v_i ->> 'item_id')::numeric::bigint;
        SELECT to_jsonb(i) - 'id' - 'refeicao_id' - 'pessoa_id' INTO v_ant FROM toada.itens_refeicao i
         WHERE i.id = (v_i ->> 'item_id')::numeric::bigint AND i.refeicao_id = v_id;
        IF v_ant IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'item_invalido', 'item', k); END IF;
        v_c := v_ant;
      ELSE
        RETURN jsonb_build_object('ok', false, 'motivo', 'alimento_invalido', 'item', k);
      END IF;
      v_novos := v_novos || jsonb_build_array(v_c || jsonb_build_object('ordem', k));
    END LOOP;
    DELETE FROM toada.itens_refeicao WHERE refeicao_id = v_id;
    PERFORM toada.gravar_itens(v_id, p_pessoa, v_novos);
  END IF;
  UPDATE toada.refeicoes SET tipo = v_tipo, comida_em = v_em, dia = (v_em AT TIME ZONE 'America/Sao_Paulo')::date, atualizada_em = now()
   WHERE id = v_id;
  RETURN jsonb_build_object('ok', true, 'refeicao',
    toada.refeicao_vista(v_id, coalesce((toada.restricoes(p_pessoa) ->> 'sem_calorias_a_vista')::boolean, true)));
EXCEPTION WHEN numeric_value_out_of_range OR invalid_text_representation THEN
  RETURN jsonb_build_object('ok', false, 'motivo', 'pedido_invalido');
END
$fn$;
COMMENT ON FUNCTION toada.mudar_refeicao(uuid, jsonb) IS 'Workflow 30 (POST /refeicao/mudar, C6 "Salvar"): muda a refeição, a hora e a lista de itens (mudar a quantidade, trocar, tirar, acrescentar). A lista vazia é recusada: tirar tudo é "Apagar refeição". O mesmo item_id duas vezes é recusado (item_repetido); outro dia respeita o teto de 50, com a pessoa travada antes, como no registrar (sql/033).';
