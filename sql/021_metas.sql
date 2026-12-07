-- 021_metas.sql — As metas do dia, a meta que a pessoa escolhe, o histórico e o "Por que este número" (DEC-174).
-- O que é: as tabelas metas_dia, metas_escolhidas e historico_metas; a toada.calcular_metas (a mesma conta do
--   app/motor.js do toada, o motor do Começo), a toada.limites_meta (os limites fixos de ciencia.md), a
--   toada.metas_do_dia (calcula, aplica a meta escolhida dentro dos limites e grava o dia), a toada.mudar_meta e a
--   toada.por_que (os dados de PQ; o texto fica na tela). Também a toada.meus_dados e a toada.apagar_perfil com as metas.
-- Quem usa: o workflow 34 (GET /metas, POST /meta, GET /por-que/:numero). O teste é o testes/sql/metas.sql e o
--   scripts/testar_metas.mjs, que confere a conta contra o motor.js nos cenários (Action "Testar o SQL").
-- Pode rodar de novo: sim (IF NOT EXISTS e CREATE OR REPLACE).
-- Esquema: toada. Dono: toada_n8n. Dado sensível (LGPD, art. 11): nada se calcula sem o consentimento de saúde.
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. As tabelas
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.metas_dia (
  pessoa_id       uuid         NOT NULL REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  dia             date         NOT NULL,
  gasto           integer      CHECK (gasto BETWEEN 0 AND 10000),
  repouso         integer      CHECK (repouso BETWEEN 0 AND 10000),
  calorias        integer      CHECK (calorias BETWEEN 0 AND 10000),
  proteina        integer      CHECK (proteina BETWEEN 0 AND 1000),
  agua            numeric(3,1) CHECK (agua BETWEEN 0 AND 10),
  refeicoes       smallint     CHECK (refeicoes BETWEEN 1 AND 8),
  conta           jsonb        NOT NULL DEFAULT '{}'::jsonb,
  protocolo_usado jsonb        NOT NULL DEFAULT '{}'::jsonb,
  calculado_em    timestamptz  NOT NULL DEFAULT now(),
  PRIMARY KEY (pessoa_id, dia)
);
COMMENT ON TABLE  toada.metas_dia IS 'As metas de cada dia (dados.md, meta_* e gasto_estimado), calculadas pela toada.metas_do_dia. Dado sensível. Sai com a conta, com "apagar tudo" e com "apagar as metas".';
COMMENT ON COLUMN toada.metas_dia.pessoa_id IS 'A pessoa.';
COMMENT ON COLUMN toada.metas_dia.dia IS 'O dia, no fuso de Brasília.';
COMMENT ON COLUMN toada.metas_dia.gasto IS 'O gasto estimado do dia sem treino (repouso × o fator da rotina), em kcal. Vazio quando as calorias não aparecem (14 a 17, gestação, transtorno alimentar) ou sem peso.';
COMMENT ON COLUMN toada.metas_dia.repouso IS 'O gasto em repouso (Mifflin-St Jeor), em kcal, para o piso e o PQ. Vazio quando o gasto não aparece.';
COMMENT ON COLUMN toada.metas_dia.calorias IS 'A meta de calorias, em kcal (a calculada ou a que a pessoa escolheu, dentro dos limites). Vazia quando não há meta de calorias à vista.';
COMMENT ON COLUMN toada.metas_dia.proteina IS 'A meta de proteína, em gramas. Vazia com doença renal (DEC-056) ou sem peso.';
COMMENT ON COLUMN toada.metas_dia.agua IS 'A meta de água, em litros. Vazia com doença renal (DEC-068).';
COMMENT ON COLUMN toada.metas_dia.refeicoes IS 'As refeições do dia, quando a meta é de refeições (14 a 17 e transtorno alimentar, DEC-063, DEC-068).';
COMMENT ON COLUMN toada.metas_dia.conta IS 'Os dados e os passos da conta, para o PQ: peso e data, altura, idade, sexo, rotina e fator, objetivo, déficit, piso, g/kg, o que veio da pessoa e o que um limite cortou. Sem nome nem e-mail.';
COMMENT ON COLUMN toada.metas_dia.protocolo_usado IS 'Por meta, o protocolo aprovado que gerou o número ({id, versao}) ou {"regra": "fixa"} enquanto não há um aprovado (DEC-051, DEC-053).';
COMMENT ON COLUMN toada.metas_dia.calculado_em IS 'Quando o dia foi calculado pela última vez.';

CREATE TABLE IF NOT EXISTS toada.metas_escolhidas (
  pessoa_id     uuid         NOT NULL REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  meta          text         NOT NULL CHECK (meta IN ('calorias', 'proteina', 'agua')),
  valor         numeric(6,1) NOT NULL CHECK (valor > 0),
  escolhida_em  timestamptz  NOT NULL DEFAULT now(),
  PRIMARY KEY (pessoa_id, meta)
);
COMMENT ON TABLE  toada.metas_escolhidas IS 'A meta que a pessoa mudou em C8 ("Mudar meta"), no lugar da calculada, até ela voltar ao cálculo (dados.md, meta_escolhida). Todo dia passa de novo pelos limites; o corte vale só no dia. Dado sensível.';
COMMENT ON COLUMN toada.metas_escolhidas.pessoa_id IS 'A pessoa.';
COMMENT ON COLUMN toada.metas_escolhidas.meta IS 'calorias (kcal), proteina (g) ou agua (L).';
COMMENT ON COLUMN toada.metas_escolhidas.valor IS 'O número que a pessoa escolheu, dentro dos limites do dia em que escolheu.';
COMMENT ON COLUMN toada.metas_escolhidas.escolhida_em IS 'Quando ela escolheu.';

CREATE TABLE IF NOT EXISTS toada.historico_metas (
  id              uuid         PRIMARY KEY DEFAULT gen_random_uuid(),
  pessoa_id       uuid         NOT NULL REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  meta            text         NOT NULL CHECK (meta IN ('gasto', 'calorias', 'proteina', 'agua', 'refeicoes')),
  antes           numeric(7,1),
  depois          numeric(7,1),
  quem            text         NOT NULL CHECK (quem IN ('pessoa', 'dani', 'sistema')),
  motivo          text         NOT NULL CHECK (motivo IN ('mudada_pela_pessoa', 'voltou_ao_calculo', 'recalculada', 'limitada', 'proposta_aplicada')),
  protocolo_usado jsonb        NOT NULL DEFAULT '{}'::jsonb,
  em              timestamptz  NOT NULL DEFAULT clock_timestamp()
);
COMMENT ON TABLE  toada.historico_metas IS 'Cada mudança de meta (dados.md, historico_metas): o antes, o depois, quem mudou e o porquê. O primeiro cálculo não entra (não é mudança). Dado sensível.';
COMMENT ON COLUMN toada.historico_metas.id IS 'O registro.';
COMMENT ON COLUMN toada.historico_metas.pessoa_id IS 'A pessoa.';
COMMENT ON COLUMN toada.historico_metas.meta IS 'gasto, calorias, proteina, agua ou refeicoes.';
COMMENT ON COLUMN toada.historico_metas.antes IS 'O número de antes (vazio se não havia).';
COMMENT ON COLUMN toada.historico_metas.depois IS 'O número de depois (vazio se a meta saiu).';
COMMENT ON COLUMN toada.historico_metas.quem IS 'pessoa (C8), dani (proposta aplicada pela pessoa, workflow 22) ou sistema (o cálculo do dia mudou, ou um limite cortou a meta escolhida).';
COMMENT ON COLUMN toada.historico_metas.motivo IS 'mudada_pela_pessoa, voltou_ao_calculo, recalculada (os dados mudaram), limitada (um limite cortou a meta escolhida) ou proposta_aplicada.';
COMMENT ON COLUMN toada.historico_metas.protocolo_usado IS 'O protocolo (ou a regra fixa) que valia na mudança.';
COMMENT ON COLUMN toada.historico_metas.em IS 'Quando mudou.';
CREATE INDEX IF NOT EXISTS historico_metas_pessoa ON toada.historico_metas (pessoa_id, meta, em DESC);

-- ---------------------------------------------------------------------------------------------------------------
-- 2. A conta (a mesma do app/motor.js; necessidades.md, adolescentes.md, hidratacao-sodio.md)
-- ---------------------------------------------------------------------------------------------------------------
-- Os números em double precision e o arredondamento floor(x + 0,5), como o Math.round do JavaScript, para dar o mesmo
-- número que o app. O modo cuidado também tira o déficit (motor.md, peça 4: "sem números de déficit"); no app, o modo
-- cuidado nem mostra a proposta.
CREATE OR REPLACE FUNCTION toada.calcular_metas(p_pessoa uuid)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_r        jsonb := toada.restricoes(p_pessoa);
  v_nasc     date;
  v_rotina   text;
  v_sexo     text;
  v_altura   double precision;
  v_peso     double precision;
  v_peso_em  timestamptz;
  v_obj      text;
  v_idade    integer;
  v_hoje     date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  v_adol     boolean;
  v_sem_def  boolean;
  v_fator    double precision;
  v_repouso  double precision;
  v_gasto    double precision;
  v_meta     double precision;
  v_deficit  double precision;
  v_piso     double precision;
  v_em_def   boolean := false;
  v_gkg      double precision;
  v_min_a    double precision;
  v_max_a    double precision;
  m          jsonb;
BEGIN
  IF v_r IS NULL THEN RETURN NULL; END IF;
  SELECT p.data_nascimento, p.rotina_trabalho INTO v_nasc, v_rotina FROM toada.pessoas p WHERE p.id = p_pessoa;
  SELECT c.sexo_calculo, c.altura_cm INTO v_sexo, v_altura FROM toada.corpo c WHERE c.pessoa_id = p_pessoa;
  SELECT g.peso_kg, g.medido_em INTO v_peso, v_peso_em FROM toada.pesagens g WHERE g.pessoa_id = p_pessoa ORDER BY g.medido_em DESC, g.id DESC LIMIT 1;
  SELECT o.objetivo INTO v_obj FROM toada.objetivos o WHERE o.pessoa_id = p_pessoa;
  v_idade := date_part('year', age(v_hoje, v_nasc))::integer;
  v_adol := (v_r ->> 'faixa_etaria') = '14-17';
  v_sem_def := (v_r ->> 'sem_deficit')::boolean OR (v_r ->> 'modo_cuidado')::boolean;

  m := jsonb_build_object('restricoes', v_r, 'gasto', NULL, 'repouso', NULL, 'calorias', NULL, 'proteina', NULL, 'agua', NULL,
         'refeicoes', NULL,
         'conta', jsonb_build_object('peso_kg', v_peso, 'peso_em', v_peso_em, 'altura_cm', v_altura, 'idade', v_idade,
                                     'sexo_calculo', v_sexo, 'rotina_trabalho', v_rotina, 'objetivo', v_obj));

  -- A água (hidratacao-sodio.md, regra 1): 35 mL por kg, presa na faixa do sexo; sem peso, o começo da faixa.
  v_min_a := CASE WHEN v_sexo = 'masculino' THEN 2.5 ELSE 2.0 END;
  v_max_a := CASE WHEN v_sexo = 'masculino' THEN 3.7 ELSE 2.7 END;

  IF v_adol THEN
    -- De 14 a 17 (adolescentes.md): proteína 1,2 g/kg, refeições e água; nunca calorias à vista, nunca déficit.
    m := m || jsonb_build_object('refeicoes', 4);
    IF NOT (v_r ->> 'sem_meta_proteina_agua')::boolean THEN
      IF v_peso IS NOT NULL THEN m := m || jsonb_build_object('proteina', floor(1.2 * v_peso + 0.5)::integer); END IF;
      m := m || jsonb_build_object('agua', floor((CASE WHEN v_peso IS NULL THEN v_min_a ELSE least(v_max_a, greatest(v_min_a, v_peso * 0.035)) END) * 10 + 1e-9) / 10);
    END IF;
    m := jsonb_set(m, '{conta,g_kg}', to_jsonb(1.2));
    RETURN m;
  END IF;

  IF v_peso IS NOT NULL AND v_altura IS NOT NULL AND v_idade IS NOT NULL THEN
    v_repouso := 10 * v_peso + 6.25 * v_altura - 5 * v_idade
                 + CASE v_sexo WHEN 'masculino' THEN 5 WHEN 'feminino' THEN -161 ELSE -78 END;
    v_fator := CASE v_rotina WHEN 'em_pe' THEN 1.3 WHEN 'bracal' THEN 1.4 ELSE 1.2 END;
    v_gasto := v_repouso * v_fator;
    v_meta := v_gasto;
    IF v_obj = 'perder_gordura' AND NOT v_sem_def THEN
      -- Ritmo "devagar": 0,5% do peso por semana; déficit no máximo o menor entre 25% do gasto e 750 kcal; a meta
      -- nunca abaixo do piso (o maior entre 1.200 ou 1.500 kcal e o gasto em repouso).
      v_deficit := least(0.005 * v_peso * 7700 / 7, 0.25 * v_gasto, 750);
      v_piso := greatest(CASE WHEN v_sexo = 'feminino' THEN 1200 ELSE 1500 END, v_repouso);
      v_meta := greatest(v_gasto - v_deficit, v_piso);
      v_em_def := v_meta < v_gasto;
    ELSIF v_obj = 'ganhar_massa' THEN
      v_meta := v_gasto * 1.10;   -- superávit padrão de 10%
    END IF;
    IF NOT (v_r ->> 'sem_calorias_a_vista')::boolean THEN
      m := m || jsonb_build_object('gasto', floor(v_gasto + 0.5)::integer, 'repouso', floor(v_repouso + 0.5)::integer,
                                   'calorias', floor(v_meta + 0.5)::integer);
    END IF;
    IF NOT (v_r ->> 'sem_meta_proteina_agua')::boolean THEN
      v_gkg := CASE WHEN v_em_def AND NOT (v_r ->> 'sem_proteina_alta')::boolean THEN 2.0 ELSE 1.6 END;
      m := m || jsonb_build_object('proteina', floor(v_gkg * v_peso + 0.5)::integer);
    END IF;
    m := jsonb_set(m, '{conta}', (m -> 'conta') || jsonb_build_object(
           'fator_rotina', v_fator, 'deficit', CASE WHEN v_em_def THEN floor(v_gasto - v_meta + 0.5)::integer END,
           'deficit_ritmo', CASE WHEN v_deficit IS NOT NULL THEN floor(v_deficit + 0.5)::integer END,
           'piso', CASE WHEN v_piso IS NOT NULL THEN floor(v_piso + 0.5)::integer END,
           'cortada_pelo_piso', v_piso IS NOT NULL AND v_gasto - v_deficit < v_piso,
           'superavit', v_obj = 'ganhar_massa', 'sem_deficit', v_sem_def AND v_obj = 'perder_gordura', 'g_kg', v_gkg));
  END IF;
  IF NOT (v_r ->> 'sem_meta_proteina_agua')::boolean THEN
    m := m || jsonb_build_object('agua', floor((CASE WHEN v_peso IS NULL THEN v_min_a ELSE least(v_max_a, greatest(v_min_a, v_peso * 0.035)) END) * 10 + 1e-9) / 10);
  END IF;
  IF (v_r -> 'motivos') ? 'historico_ta' THEN m := m || jsonb_build_object('refeicoes', 4); END IF;
  RETURN m;
END
$fn$;
COMMENT ON FUNCTION toada.calcular_metas(uuid) IS 'A conta das metas de hoje, igual à do app/motor.js (o motor do Começo): gasto, repouso, calorias, proteína, água e refeições, com os dados da conta. Só calcula; não grava. O scripts/testar_metas.mjs confere contra o motor.js nos cenários.';

-- O protocolo que vale para cada meta: o aprovado mais novo ou a regra fixa (DEC-051, DEC-053).
CREATE OR REPLACE FUNCTION toada.protocolo_da_meta(p_adolescente boolean)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT jsonb_build_object(
    'calorias', coalesce((SELECT jsonb_build_object('id', v.id, 'versao', v.versao) FROM toada.protocolos_vigentes v
                           WHERE v.id = CASE WHEN p_adolescente THEN 'nutricao.adolescentes' ELSE 'nutricao.necessidades' END), '{"regra": "fixa"}'::jsonb),
    'proteina', coalesce((SELECT jsonb_build_object('id', v.id, 'versao', v.versao) FROM toada.protocolos_vigentes v
                           WHERE v.id = CASE WHEN p_adolescente THEN 'nutricao.adolescentes' ELSE 'nutricao.necessidades' END), '{"regra": "fixa"}'::jsonb),
    'agua', coalesce((SELECT jsonb_build_object('id', v.id, 'versao', v.versao) FROM toada.protocolos_vigentes v
                       WHERE v.id = 'nutricao.hidratacao-sodio'), '{"regra": "fixa"}'::jsonb));
$fn$;
COMMENT ON FUNCTION toada.protocolo_da_meta(boolean) IS 'Por meta, o protocolo aprovado mais novo ({id, versao}) ou {"regra": "fixa"}. Enquanto o CRN não aprova, é a regra fixa (DEC-051).';

-- ---------------------------------------------------------------------------------------------------------------
-- 3. Os limites para a meta escolhida (ciencia.md, "Limites que o app nunca ultrapassa"; necessidades.md)
-- ---------------------------------------------------------------------------------------------------------------
-- Calorias: no mínimo o piso (limite 1: 1.200 ou 1.500 kcal e o gasto em repouso; nunca 800 ou menos) e o déficit
-- máximo (limite 2: 25% do gasto ou 750 kcal; limite 3: 1% do peso por semana); sem déficit (limite 11, modo
-- cuidado), no mínimo o gasto. No máximo o ganho de 0,5% do peso por semana (limite 4).
-- Proteína: de 0,8 g/kg (a RDA; de 14 a 17, 0,85; a conferir no protocolo) até 2,4 g/kg (limite 5); sem proteína alta, até 1,6 g/kg;
-- de 14 a 17, até 1,8 g/kg (adolescentes.md), e até 1,2 g/kg sem proteína alta.
-- Água: a faixa do sexo de hidratacao-sodio.md (2,0 a 2,7 L; masculino, 2,5 a 3,7 L).
CREATE OR REPLACE FUNCTION toada.limites_meta(p_calc jsonb, p_meta text)
RETURNS jsonb
LANGUAGE plpgsql IMMUTABLE
SET search_path = toada, public
AS $fn$
DECLARE
  r       jsonb := p_calc -> 'restricoes';
  c       jsonb := p_calc -> 'conta';
  v_peso  double precision := (c ->> 'peso_kg')::double precision;
  v_adol  boolean := (r ->> 'faixa_etaria') = '14-17';
  v_alta  boolean := (r ->> 'sem_proteina_alta')::boolean;
  v_gasto double precision := (p_calc ->> 'gasto')::double precision;
  v_rep   double precision := (p_calc ->> 'repouso')::double precision;
  v_min   double precision;
  v_max   double precision;
  v_regra_min text;
BEGIN
  IF p_meta = 'calorias' THEN
    IF (r ->> 'sem_calorias_a_vista')::boolean THEN RETURN jsonb_build_object('pode', false, 'motivo', 'sem_calorias_a_vista'); END IF;
    IF v_gasto IS NULL THEN RETURN jsonb_build_object('pode', false, 'motivo', 'sem_peso'); END IF;
    IF (r ->> 'sem_deficit')::boolean OR (r ->> 'modo_cuidado')::boolean THEN
      v_min := v_gasto; v_regra_min := 'sem_deficit';
    ELSE
      v_min := v_gasto - least(0.25 * v_gasto, 750, 0.01 * v_peso * 7700 / 7); v_regra_min := 'deficit_maximo';
      IF greatest(CASE WHEN (c ->> 'sexo_calculo') = 'feminino' THEN 1200 ELSE 1500 END, v_rep, 801) > v_min THEN
        v_min := greatest(CASE WHEN (c ->> 'sexo_calculo') = 'feminino' THEN 1200 ELSE 1500 END, v_rep, 801); v_regra_min := 'piso';
      END IF;
    END IF;
    v_max := v_gasto + 0.005 * v_peso * 7700 / 7;
    RETURN jsonb_build_object('pode', true, 'min', ceil(v_min), 'max', floor(v_max), 'regra_min', v_regra_min, 'regra_max', 'ganho_maximo', 'passo', 1);
  ELSIF p_meta = 'proteina' THEN
    IF (r ->> 'sem_meta_proteina_agua')::boolean THEN RETURN jsonb_build_object('pode', false, 'motivo', 'sem_meta'); END IF;
    IF v_peso IS NULL THEN RETURN jsonb_build_object('pode', false, 'motivo', 'sem_peso'); END IF;
    v_max := v_peso * CASE WHEN v_adol AND v_alta THEN 1.2 WHEN v_adol THEN 1.8 WHEN v_alta THEN 1.6 ELSE 2.4 END;
    RETURN jsonb_build_object('pode', true, 'min', ceil(CASE WHEN v_adol THEN 0.85 ELSE 0.8 END * v_peso), 'max', floor(v_max), 'regra_min', 'proteina_minima',
                              'regra_max', CASE WHEN v_alta THEN 'sem_proteina_alta' WHEN v_adol THEN 'teto_14_17' ELSE 'proteina_teto' END, 'passo', 1);
  ELSIF p_meta = 'agua' THEN
    IF (r ->> 'sem_meta_proteina_agua')::boolean THEN RETURN jsonb_build_object('pode', false, 'motivo', 'sem_meta'); END IF;
    RETURN jsonb_build_object('pode', true, 'min', CASE WHEN (c ->> 'sexo_calculo') = 'masculino' THEN 2.5 ELSE 2.0 END,
                              'max', CASE WHEN (c ->> 'sexo_calculo') = 'masculino' THEN 3.7 ELSE 2.7 END,
                              'regra_min', 'faixa_agua', 'regra_max', 'faixa_agua', 'passo', 0.1);
  END IF;
  RETURN jsonb_build_object('pode', false, 'motivo', 'meta_invalida');
END
$fn$;
COMMENT ON FUNCTION toada.limites_meta(jsonb, text) IS 'O mínimo e o máximo que a pessoa pode escolher para uma meta, pela conta de hoje e pelos limites fixos de ciencia.md (1 a 5 e 11), com a regra de cada ponta. pode false com o motivo quando a meta não existe para ela.';

-- ---------------------------------------------------------------------------------------------------------------
-- 4. As metas do dia: calcula, aplica a escolhida (dentro dos limites) e grava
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
  v_calc := jsonb_set(v_calc, '{conta}', (v_calc -> 'conta') || jsonb_build_object('escolhidas', v_esc, 'limitadas', v_cort));

  -- O histórico do sistema: só quando o número muda de um cálculo para o outro (o primeiro não é mudança). A meta que
  -- a pessoa acabou de mudar ou de voltar ao cálculo (uma linha do histórico mais nova que o último cálculo) não entra
  -- de novo; a escolhida que um limite cortou entra como "limitada".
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

  INSERT INTO toada.metas_dia (pessoa_id, dia, gasto, repouso, calorias, proteina, agua, refeicoes, conta, protocolo_usado, calculado_em)
  VALUES (p_pessoa, v_dia, (v_calc ->> 'gasto')::integer, (v_calc ->> 'repouso')::integer, (v_calc ->> 'calorias')::integer,
          (v_calc ->> 'proteina')::integer, (v_calc ->> 'agua')::numeric, (v_calc ->> 'refeicoes')::smallint,
          v_calc -> 'conta', v_prot, clock_timestamp())
  ON CONFLICT (pessoa_id, dia) DO UPDATE SET gasto = EXCLUDED.gasto, repouso = EXCLUDED.repouso, calorias = EXCLUDED.calorias,
    proteina = EXCLUDED.proteina, agua = EXCLUDED.agua, refeicoes = EXCLUDED.refeicoes, conta = EXCLUDED.conta,
    protocolo_usado = EXCLUDED.protocolo_usado, calculado_em = EXCLUDED.calculado_em;

  RETURN jsonb_build_object('ok', true, 'dia', v_dia,
    'metas', jsonb_build_object('gasto', v_calc -> 'gasto', 'calorias', v_calc -> 'calorias', 'proteina', v_calc -> 'proteina',
                                'agua', v_calc -> 'agua', 'refeicoes', v_calc -> 'refeicoes'),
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
COMMENT ON FUNCTION toada.metas_do_dia(uuid) IS 'Workflow 34 (GET /metas, C8 e o Hoje): as metas de hoje, com a escolhida pela pessoa no lugar da calculada (dentro dos limites de hoje) e a última mudança de cada uma. Grava o dia e, quando um número muda, o historico_metas. Sem o consentimento de saúde, não calcula (DEC-135).';

-- ---------------------------------------------------------------------------------------------------------------
-- 5. Mudar uma meta (C8, "Mudar meta")
-- ---------------------------------------------------------------------------------------------------------------
-- p_valor vazio: volta ao cálculo. Fora dos limites, recusa com a regra e o limite, para a tela dizer por quê.
CREATE OR REPLACE FUNCTION toada.mudar_meta(p_pessoa uuid, p_meta text, p_valor numeric)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_calc  jsonb;
  v_lim   jsonb;
  v_antes numeric;
  v_prot  jsonb;
  v_val   numeric := p_valor;
  v_escolhida numeric;
BEGIN
  IF p_meta IS NULL OR p_meta NOT IN ('calorias', 'proteina', 'agua') THEN RETURN jsonb_build_object('ok', false, 'motivo', 'meta_invalida'); END IF;
  IF NOT EXISTS (SELECT 1 FROM toada.pessoas WHERE id = p_pessoa AND estado = 'ativa') THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_conta'); END IF;
  IF NOT toada.saude_consentida(p_pessoa) THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_consentimento'); END IF;
  PERFORM 1 FROM toada.pessoas WHERE id = p_pessoa FOR NO KEY UPDATE;
  v_calc := toada.calcular_metas(p_pessoa);
  IF v_calc IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_perfil'); END IF;
  v_lim := toada.limites_meta(v_calc, p_meta);
  IF NOT (v_lim ->> 'pode')::boolean THEN RETURN jsonb_build_object('ok', false, 'motivo', v_lim ->> 'motivo'); END IF;
  v_prot := toada.protocolo_da_meta((v_calc -> 'restricoes' ->> 'faixa_etaria') = '14-17') -> p_meta;
  -- O antes é o número que a pessoa vê (o do último cálculo; a escolhida pode estar cortada por um limite).
  SELECT e.valor INTO v_escolhida FROM toada.metas_escolhidas e WHERE e.pessoa_id = p_pessoa AND e.meta = p_meta;
  SELECT CASE p_meta WHEN 'calorias' THEN d.calorias WHEN 'proteina' THEN d.proteina ELSE d.agua END INTO v_antes
    FROM toada.metas_dia d WHERE d.pessoa_id = p_pessoa ORDER BY d.dia DESC LIMIT 1;
  v_antes := coalesce(v_antes, v_escolhida, (v_calc ->> p_meta)::numeric);

  IF v_val IS NULL THEN
    DELETE FROM toada.metas_escolhidas WHERE pessoa_id = p_pessoa AND meta = p_meta;
    IF FOUND THEN
      INSERT INTO toada.historico_metas (pessoa_id, meta, antes, depois, quem, motivo, protocolo_usado)
      VALUES (p_pessoa, p_meta, v_antes, (v_calc ->> p_meta)::numeric, 'pessoa', 'voltou_ao_calculo', coalesce(v_prot, '{}'::jsonb));
    END IF;
  ELSE
    v_val := CASE WHEN p_meta = 'agua' THEN round(v_val, 1) ELSE round(v_val) END;
    IF v_val < (v_lim ->> 'min')::numeric THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'abaixo_do_limite', 'regra', v_lim ->> 'regra_min', 'limite', v_lim -> 'min');
    END IF;
    IF v_val > (v_lim ->> 'max')::numeric THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'acima_do_limite', 'regra', v_lim ->> 'regra_max', 'limite', v_lim -> 'max');
    END IF;
    IF v_val IS DISTINCT FROM v_escolhida THEN
      INSERT INTO toada.metas_escolhidas (pessoa_id, meta, valor) VALUES (p_pessoa, p_meta, v_val)
      ON CONFLICT (pessoa_id, meta) DO UPDATE SET valor = EXCLUDED.valor, escolhida_em = now();
      IF v_val IS DISTINCT FROM v_antes THEN
        INSERT INTO toada.historico_metas (pessoa_id, meta, antes, depois, quem, motivo, protocolo_usado)
        VALUES (p_pessoa, p_meta, v_antes, v_val, 'pessoa', 'mudada_pela_pessoa', coalesce(v_prot, '{}'::jsonb));
      END IF;
    END IF;
  END IF;
  RETURN toada.metas_do_dia(p_pessoa);
END
$fn$;
COMMENT ON FUNCTION toada.mudar_meta(uuid, text, numeric) IS 'Workflow 34 (POST /meta, C8): a pessoa muda a meta de calorias, proteína ou água, ou volta ao cálculo (valor vazio). Fora dos limites fixos, recusa com a regra e o limite (abaixo_do_limite, acima_do_limite). Grava o historico_metas e devolve as metas de hoje.';

-- Os limites de cada meta hoje, para a tela de "Mudar meta" dizer até onde vai antes de a pessoa salvar.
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
  RETURN jsonb_build_object('calorias', toada.limites_meta(v_calc, 'calorias'), 'proteina', toada.limites_meta(v_calc, 'proteina'),
                            'agua', toada.limites_meta(v_calc, 'agua'));
END
$fn$;
COMMENT ON FUNCTION toada.limites_metas(uuid) IS 'Workflow 34 (GET /metas): o mínimo e o máximo de cada meta hoje, com a regra de cada ponta, para a tela de "Mudar meta".';

-- ---------------------------------------------------------------------------------------------------------------
-- 6. Por que este número (PQ): os dados, em pedaços; o texto em palavras fica na tela (voz.md)
-- ---------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION toada.por_que(p_pessoa uuid, p_numero text)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_d    toada.metas_dia;
  v_r    jsonb;
  v_valor numeric;
BEGIN
  IF p_numero IS NULL OR p_numero NOT IN ('gasto', 'calorias', 'proteina', 'agua', 'refeicoes') THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'numero_invalido');
  END IF;
  IF NOT toada.saude_consentida(p_pessoa) THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_consentimento'); END IF;
  SELECT * INTO v_d FROM toada.metas_dia WHERE pessoa_id = p_pessoa ORDER BY dia DESC LIMIT 1;
  IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_metas'); END IF;
  v_r := toada.restricoes(p_pessoa);
  -- De 14 a 17, na gestação e com transtorno alimentar, o gasto e as calorias não aparecem, nem aqui (DEC-063).
  IF p_numero IN ('gasto', 'calorias') AND (v_r ->> 'sem_calorias_a_vista')::boolean THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sem_calorias_a_vista');
  END IF;
  v_valor := CASE p_numero WHEN 'gasto' THEN v_d.gasto WHEN 'calorias' THEN v_d.calorias WHEN 'proteina' THEN v_d.proteina
                           WHEN 'agua' THEN v_d.agua ELSE v_d.refeicoes END;
  IF v_valor IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_meta'); END IF;
  RETURN jsonb_build_object('ok', true, 'numero', p_numero, 'valor', v_valor, 'dia', v_d.dia,
    'faixa_etaria', v_r -> 'faixa_etaria',
    -- A conta: os passos e os dados, com as datas (peso_em). De 14 a 17 e com transtorno alimentar, nada de déficit.
    'conta', CASE WHEN (v_r ->> 'faixa_etaria') = '14-17' OR (v_r -> 'motivos') ? 'historico_ta'
                  THEN v_d.conta - 'deficit' - 'deficit_ritmo' - 'piso' - 'cortada_pelo_piso' - 'sem_deficit' - 'superavit'
                  ELSE v_d.conta END,
    'gasto', CASE WHEN p_numero = 'calorias' THEN v_d.gasto END,
    'repouso', CASE WHEN p_numero IN ('gasto', 'calorias') THEN v_d.repouso END,
    'regra', coalesce(v_d.protocolo_usado -> p_numero, v_d.protocolo_usado -> 'calorias', '{"regra": "fixa"}'::jsonb),
    'escolhida', coalesce((v_d.conta -> 'escolhidas' ->> p_numero)::boolean, false),
    'limitada', v_d.conta -> 'limitadas' -> p_numero,
    'ultima_mudanca', (SELECT jsonb_build_object('em', h.em, 'antes', h.antes, 'depois', h.depois, 'quem', h.quem, 'motivo', h.motivo)
                         FROM toada.historico_metas h WHERE h.pessoa_id = p_pessoa AND h.meta = p_numero ORDER BY h.em DESC, h.id DESC LIMIT 1));
END
$fn$;
COMMENT ON FUNCTION toada.por_que(uuid, text) IS 'Workflow 34 (GET /por-que/:numero, PQ): de um número do dia (gasto, calorias, proteína, água ou refeições), a conta com os dados e as datas, a regra (o protocolo com a versão, ou a fixa), se a pessoa escolheu, se um limite cortou e a última mudança. De 14 a 17, na gestação e com transtorno alimentar, recusa o gasto e as calorias; de 14 a 17 e com transtorno alimentar, a conta não traz déficit.';

-- ---------------------------------------------------------------------------------------------------------------
-- 7. Os meus dados e o apagar, com as metas
-- ---------------------------------------------------------------------------------------------------------------
-- Os meus dados: o do 012, mais as metas de cada dia, as escolhidas e o histórico.
CREATE OR REPLACE FUNCTION toada.meus_dados(p_pessoa uuid)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT jsonb_build_object(
    'formato', 'toada-meus-dados-1',
    'gerado_em', now(),
    'conta', jsonb_build_object('email', p.email, 'nome', p.nome, 'data_nascimento', p.data_nascimento,
                                'faixa_etaria', toada.faixa_etaria(p.data_nascimento), 'estado', p.estado,
                                'criada_em', p.criada_em, 'atualizada_em', p.atualizada_em),
    'perfil', toada.ver_perfil(p.id),
    'consentimentos', coalesce((SELECT jsonb_agg(jsonb_build_object('tipo', c.tipo, 'dado', c.dado, 'versao_texto', c.versao_texto,
                                                                     'por', c.por, 'registrado_em', c.registrado_em) ORDER BY c.registrado_em, c.id)
                                  FROM toada.consentimentos c WHERE c.pessoa_id = p.id), '[]'::jsonb),
    'responsavel', coalesce((SELECT jsonb_agg(jsonb_build_object('email_convidado', v.email_convidado, 'nome_convite', v.nome_convite, 'estado', v.estado,
                                                                  'convidado_em', v.convidado_em, 'confirmado_em', v.confirmado_em,
                                                                  'encerrado_em', v.encerrado_em, 'configuracoes', v.configuracoes,
                                                                  'autorizacao_saude_versao', v.autorizacao_saude_versao, 'autorizacao_saude_em', v.autorizacao_saude_em,
                                                                  'afericoes_idade', coalesce((SELECT jsonb_agg(jsonb_build_object('metodo', a.metodo, 'resultado', a.resultado, 'feita_em', a.feita_em) ORDER BY a.feita_em)
                                                                                                 FROM toada.afericoes_idade a WHERE a.vinculo_id = v.id), '[]'::jsonb))
                                               ORDER BY v.convidado_em)
                               FROM toada.vinculos v WHERE v.adolescente_id = p.id), '[]'::jsonb),
    'tempo_uso', coalesce((SELECT jsonb_agg(jsonb_build_object('dia', t.dia, 'aparelho', t.aparelho, 'minutos', t.minutos) ORDER BY t.dia, t.aparelho)
                             FROM toada.tempo_uso t WHERE t.pessoa_id = p.id), '[]'::jsonb),
    'metas', jsonb_build_object(
      'dias', coalesce((SELECT jsonb_agg(jsonb_build_object('dia', d.dia, 'gasto', d.gasto, 'repouso', d.repouso, 'calorias', d.calorias,
                                                             'proteina', d.proteina, 'agua', d.agua, 'refeicoes', d.refeicoes,
                                                             'conta', d.conta, 'protocolo_usado', d.protocolo_usado) ORDER BY d.dia)
                          FROM toada.metas_dia d WHERE d.pessoa_id = p.id), '[]'::jsonb),
      'escolhidas', coalesce((SELECT jsonb_agg(jsonb_build_object('meta', e.meta, 'valor', e.valor, 'escolhida_em', e.escolhida_em) ORDER BY e.meta)
                                FROM toada.metas_escolhidas e WHERE e.pessoa_id = p.id), '[]'::jsonb),
      'historico', coalesce((SELECT jsonb_agg(jsonb_build_object('meta', h.meta, 'antes', h.antes, 'depois', h.depois, 'quem', h.quem,
                                                                  'motivo', h.motivo, 'protocolo_usado', h.protocolo_usado, 'em', h.em) ORDER BY h.em, h.id)
                               FROM toada.historico_metas h WHERE h.pessoa_id = p.id), '[]'::jsonb)),
    'aparelhos', coalesce((SELECT jsonb_agg(jsonb_build_object('aparelho', s.aparelho, 'criada_em', s.criada_em, 'ultimo_uso_em', s.ultimo_uso_em,
                                                                'vale_ate', s.vale_ate, 'encerrada_em', s.encerrada_em) ORDER BY s.criada_em DESC)
                             FROM toada.sessoes s WHERE s.pessoa_id = p.id), '[]'::jsonb))
  FROM toada.pessoas p
 WHERE p.id = p_pessoa
   AND (p.estado <> 'excluindo'
        OR EXISTS (SELECT 1 FROM toada.exclusoes e WHERE e.pessoa_id = p.id AND e.pedida_por = 'responsavel'
                    AND e.desfeita_em IS NULL AND e.apagada_em IS NULL AND e.apagar_em > now()));
$fn$;
COMMENT ON FUNCTION toada.meus_dados(uuid) IS 'Workflow 13: tudo o que o Toada guarda da pessoa (conta, perfil com o histórico, consentimentos com o histórico, o vínculo com o responsável e a autorização que ele aceitou, o tempo de uso por aparelho, as metas com o histórico e os aparelhos), para baixar. Sem hash de token nem de código. Cada grupo acrescenta as suas tabelas (DEC-135, DEC-137, DEC-140, DEC-145, DEC-174).';

-- O apagar do 007, mais as metas: "metas" apaga só elas; "tudo" leva também as metas (são contas feitas com o resto).
CREATE OR REPLACE FUNCTION toada.apagar_perfil(p_pessoa uuid, p_o_que text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_n integer := 0;
  v_k integer;
BEGIN
  IF p_o_que IS NULL OR p_o_que NOT IN ('saude', 'pesagens', 'corpo', 'objetivos', 'metas', 'tudo') THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido');
  END IF;
  -- O histórico da parte sai junto (a pessoa pediu para apagar).
  DELETE FROM toada.historico_perfil h WHERE h.pessoa_id = p_pessoa
     AND (p_o_que = 'tudo' OR h.parte = p_o_que OR (p_o_que = 'objetivos' AND h.parte = 'experiencias'));
  GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
  IF p_o_que IN ('saude', 'tudo') THEN DELETE FROM toada.saude WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k; END IF;
  IF p_o_que IN ('pesagens', 'tudo') THEN DELETE FROM toada.pesagens WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k; END IF;
  IF p_o_que IN ('corpo', 'tudo') THEN DELETE FROM toada.corpo WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k; END IF;
  IF p_o_que IN ('objetivos', 'tudo') THEN
    DELETE FROM toada.experiencias WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
    DELETE FROM toada.objetivos WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
  END IF;
  -- As metas do dia e o histórico delas são contas feitas com o peso, o corpo, a saúde e o objetivo (a proteína em g/kg
  -- devolve o peso): apagar qualquer parte leva os dois, e as metas se calculam de novo no próximo pedido. A meta que a
  -- pessoa escolheu é dela e só sai com "metas" ou "tudo".
  DELETE FROM toada.metas_dia WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
  DELETE FROM toada.historico_metas WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
  IF p_o_que IN ('metas', 'tudo') THEN
    DELETE FROM toada.metas_escolhidas WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
  END IF;
  IF p_o_que = 'tudo' THEN
    UPDATE toada.pessoas SET rotina_trabalho = NULL, atualizada_em = now() WHERE id = p_pessoa AND rotina_trabalho IS NOT NULL;
    DELETE FROM toada.historico_perfil WHERE pessoa_id = p_pessoa;  -- o histórico da rotina, que o gatilho acabou de guardar
  END IF;
  RETURN jsonb_build_object('ok', true, 'apagados', v_n);
END
$fn$;
COMMENT ON FUNCTION toada.apagar_perfil(uuid, text) IS 'Workflow 11: apaga, a pedido da pessoa, a saúde, as pesagens, o corpo, os objetivos (com as experiências), as metas (com as escolhidas e o histórico) ou tudo isso, sempre com o histórico da parte. Qualquer parte leva junto as metas do dia e o histórico delas (contas feitas com ela). A conta continua; a exclusão da conta inteira é o workflow 14.';

REVOKE ALL ON TABLE toada.metas_dia, toada.metas_escolhidas, toada.historico_metas FROM PUBLIC;
REVOKE ALL ON FUNCTION toada.calcular_metas(uuid), toada.protocolo_da_meta(boolean), toada.limites_meta(jsonb, text),
  toada.metas_do_dia(uuid), toada.mudar_meta(uuid, text, numeric), toada.limites_metas(uuid), toada.por_que(uuid, text),
  toada.meus_dados(uuid), toada.apagar_perfil(uuid, text) FROM PUBLIC;
