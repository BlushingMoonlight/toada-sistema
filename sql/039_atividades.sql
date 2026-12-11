-- 039_atividades.sql — Corrida, caminhada e bike: registrar à mão, os planos até 21 km e o preparo do dia (entrega 3,
--   PR E3-2; DEC-250 e DEC-251).
--
-- O que é: a tabela das atividades (atividade_corrida e atividade_bike de dados.md, numa tabela só, com a modalidade),
--   a dos planos de corrida, caminhada e bike (planos_cardio, uma linha por pessoa e modalidade), e as funções do
--   workflow 42: registrar, mudar, apagar e listar atividades; o maior treino dos últimos 30 dias; o MET e o gasto
--   (motor.md, peça 2); a carga da sessão (peça 13); a semana do cardio (peça 5, por regra fixa até os protocolos
--   treino.corrida e treino.bike serem aprovados, DEC-251); e a corrida, caminhada ou bike de hoje (T5), com o preparo
--   do dia (peça 3, só a parte de antes de sair). A conta da água do dia com o treino e o calor fica pronta
--   (toada.agua_treino_calor) para o 34 somar, num PR da base (DEC-252).
-- Quem usa: o workflow 42 (POST /atividade, /atividade/mudar, /atividade/apagar, /atividades e /cardio/hoje); o 40, da
--   entrega 2, lê a semana do cardio pela toada.cardio_semana (DEC-250). O teste é o testes/sql/atividades.sql.
-- Pode rodar de novo: sim (IF NOT EXISTS, CREATE OR REPLACE).
-- Esquema: toada. Dono: toada_n8n. Dado sensível (LGPD, art. 11): o treino, o esforço, a frequência cardíaca e o gasto.
--   Nada se grava nem se lê sem o consentimento de saúde nem com a conta à espera do responsável
--   (toada.pode_gravar_saude). De 14 a 17, nenhuma caloria é calculada nem sai (DEC-063). A toada.meus_dados e a
--   toada.apagar_perfil recebem as atividades num PR depois do Merge das entregas 1 e 2 (DEC-250); a exclusão da conta já
--   apaga tudo (ON DELETE CASCADE).
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. As atividades (dados.md: atividade_corrida, atividade_bike, ritmo_corrida, gasto_atividade_toada, carga_sessao)
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.atividades (
  id            uuid          PRIMARY KEY DEFAULT gen_random_uuid(),
  pessoa_id     uuid          NOT NULL REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  id_local      text          NOT NULL CHECK (id_local ~ '^[A-Za-z0-9_-]{8,64}$'),
  modalidade    text          NOT NULL CHECK (modalidade IN ('corrida', 'caminhada', 'bike', 'outra')),
  tipo          text          CHECK (tipo IN ('leve', 'intervalado', 'longo', 'prova', 'rua', 'estrada', 'trilha', 'ergometrica', 'aula')),
  iniciada_em   timestamptz   NOT NULL,
  dia           date          NOT NULL,
  distancia_km  numeric(6,2)  CHECK (distancia_km > 0 AND distancia_km <= 400),
  duracao_min   numeric(6,1)  NOT NULL CHECK (duracao_min >= 1 AND duracao_min <= 1440),
  esforco       smallint      CHECK (esforco BETWEEN 1 AND 10),
  subida_m      integer       CHECK (subida_m BETWEEN 0 AND 10000),
  fc_media      smallint      CHECK (fc_media BETWEEN 30 AND 240),
  potencia_w    smallint      CHECK (potencia_w BETWEEN 1 AND 2500),
  observacao    text          CHECK (length(observacao) <= 280),
  fonte         text          NOT NULL DEFAULT 'pessoa' CHECK (fonte IN ('pessoa', 'polar')),
  met           numeric(4,1),
  gasto_toada   integer       CHECK (gasto_toada BETWEEN 0 AND 20000),
  peso_usado_kg numeric(5,2),
  carga_sessao  integer       GENERATED ALWAYS AS (CASE WHEN esforco IS NULL THEN NULL ELSE (esforco * round(duracao_min))::integer END) STORED,
  criada_em     timestamptz   NOT NULL DEFAULT now(),
  atualizada_em timestamptz   NOT NULL DEFAULT now(),
  UNIQUE (pessoa_id, id_local),
  CHECK (modalidade = 'bike' OR tipo IS NULL OR tipo IN ('leve', 'intervalado', 'longo', 'prova')),
  CHECK (modalidade <> 'bike' OR tipo IS NULL OR tipo IN ('rua', 'estrada', 'trilha', 'ergometrica', 'aula'))
);
CREATE INDEX IF NOT EXISTS atividades_pessoa_dia ON toada.atividades (pessoa_id, iniciada_em DESC);
COMMENT ON TABLE  toada.atividades IS 'Cada corrida, caminhada, pedal ou outra atividade (dados.md: atividade_corrida e atividade_bike), registrada à mão em T6 (fonte pessoa) ou, com a Polar, pela regra que junta (fonte polar, entrega 3, PR E3-5). Dado sensível. Apaga em cascata com a conta.';
COMMENT ON COLUMN toada.atividades.id IS 'A atividade.';
COMMENT ON COLUMN toada.atividades.pessoa_id IS 'De quem é.';
COMMENT ON COLUMN toada.atividades.id_local IS 'O identificador que o aparelho deu ao registro (a fila sem internet): o mesmo id_local não grava duas vezes.';
COMMENT ON COLUMN toada.atividades.modalidade IS 'corrida, caminhada, bike ou outra (T6).';
COMMENT ON COLUMN toada.atividades.tipo IS 'Na corrida e na caminhada: leve, intervalado, longo ou prova. Na bike: rua, estrada, trilha, ergometrica ou aula. Opcional.';
COMMENT ON COLUMN toada.atividades.iniciada_em IS 'Quando começou (a pessoa diz; vazio é agora menos a duração).';
COMMENT ON COLUMN toada.atividades.dia IS 'O dia em Brasília em que começou.';
COMMENT ON COLUMN toada.atividades.distancia_km IS 'A distância, em km (opcional na bike ergométrica, na aula e em outra).';
COMMENT ON COLUMN toada.atividades.duracao_min IS 'A duração, em minutos.';
COMMENT ON COLUMN toada.atividades.esforco IS 'O esforço que a pessoa deu, de 1 a 10 (opcional; sem ele, não há carga da sessão).';
COMMENT ON COLUMN toada.atividades.subida_m IS 'A subida acumulada, em metros (opcional).';
COMMENT ON COLUMN toada.atividades.fc_media IS 'A frequência cardíaca média, em bpm (opcional).';
COMMENT ON COLUMN toada.atividades.potencia_w IS 'A potência média, em watts (opcional, na bike).';
COMMENT ON COLUMN toada.atividades.observacao IS 'O que a pessoa quis anotar (até 280 letras).';
COMMENT ON COLUMN toada.atividades.fonte IS 'pessoa (registrada à mão) ou polar (veio do relógio, DEC-085).';
COMMENT ON COLUMN toada.atividades.met IS 'O MET usado na conta do gasto (Compendium 2024, pela velocidade ou pelo esforço; toada.met_atividade).';
COMMENT ON COLUMN toada.atividades.gasto_toada IS 'O gasto da atividade pelo Toada (gasto_atividade_toada): (MET − 1) × peso × horas. Vazio de 14 a 17 (DEC-063) e sem pesagem.';
COMMENT ON COLUMN toada.atividades.peso_usado_kg IS 'O peso da última pesagem usado no gasto, para a conta poder ser mostrada no "Por que este número".';
COMMENT ON COLUMN toada.atividades.carga_sessao IS 'A carga da sessão: esforço × minutos (motor.md, peça 13; DEC-063).';
COMMENT ON COLUMN toada.atividades.criada_em IS 'Quando foi gravada.';
COMMENT ON COLUMN toada.atividades.atualizada_em IS 'A última mudança.';

-- ---------------------------------------------------------------------------------------------------------------
-- 2. Os planos de corrida, caminhada e bike (dados.md: plano_corrida, plano_bike; DEC-250, DEC-251)
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.planos_cardio (
  pessoa_id       uuid        NOT NULL REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  modalidade      text        NOT NULL CHECK (modalidade IN ('corrida', 'caminhada', 'bike')),
  modelo          text        NOT NULL CHECK (modelo IN ('zero_5km', '5_10km', '10_21km', 'manter', 'caminhada', 'bike')),
  inicio          date        NOT NULL,
  protocolo_usado text        NOT NULL DEFAULT 'regra fixa',
  criado_em       timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (pessoa_id, modalidade)
);
COMMENT ON TABLE  toada.planos_cardio IS 'O plano de cada modalidade de cardio da pessoa (DEC-250): o modelo e a segunda-feira da semana 1. As sessões de cada semana saem da toada.cardio_semana, por regra fixa (DEC-251). Criado na primeira vez que a semana é pedida.';
COMMENT ON COLUMN toada.planos_cardio.pessoa_id IS 'De quem é.';
COMMENT ON COLUMN toada.planos_cardio.modalidade IS 'corrida, caminhada ou bike.';
COMMENT ON COLUMN toada.planos_cardio.modelo IS 'zero_5km (9 semanas, o Couch to 5K do NHS, Q-286), 5_10km (8 semanas), 10_21km (14 semanas, o longão até 18 km), manter (já passa dos 21 km), caminhada (por tempo) ou bike (por tempo).';
COMMENT ON COLUMN toada.planos_cardio.inicio IS 'A segunda-feira da semana 1, em Brasília.';
COMMENT ON COLUMN toada.planos_cardio.protocolo_usado IS 'O protocolo que gerou o plano: "regra fixa" até treino.corrida e treino.bike serem aprovados (DEC-251).';
COMMENT ON COLUMN toada.planos_cardio.criado_em IS 'Quando o plano foi criado.';

-- ---------------------------------------------------------------------------------------------------------------
-- 3. As contas fixas: o MET, o maior treino recente, o dia em Brasília
-- ---------------------------------------------------------------------------------------------------------------
-- O MET do Compendium of Physical Activities 2024 (adultos), pela velocidade média; sem velocidade, pelo esforço.
-- Faixas aproximadas dos códigos de corrida (12xxx), caminhada (17xxx) e bike (01xxx); a conta é marcada como
-- estimativa (motor.md, peça 2).
CREATE OR REPLACE FUNCTION toada.met_atividade(p_mod text, p_tipo text, p_kmh numeric, p_esforco integer)
RETURNS numeric
LANGUAGE sql IMMUTABLE
AS $fn$
  SELECT CASE
    WHEN p_mod = 'corrida' AND p_kmh IS NOT NULL THEN CASE
      WHEN p_kmh < 7.0 THEN 6.5  WHEN p_kmh < 8.4 THEN 8.3  WHEN p_kmh < 9.7 THEN 9.0  WHEN p_kmh < 10.8 THEN 9.8
      WHEN p_kmh < 11.3 THEN 10.5 WHEN p_kmh < 12.1 THEN 11.0 WHEN p_kmh < 12.9 THEN 11.5 WHEN p_kmh < 13.8 THEN 11.8
      WHEN p_kmh < 14.5 THEN 12.3 WHEN p_kmh < 16.1 THEN 12.8 ELSE 14.5 END
    WHEN p_mod = 'caminhada' AND p_kmh IS NOT NULL THEN CASE
      WHEN p_kmh < 3.2 THEN 2.3 WHEN p_kmh < 4.0 THEN 2.8 WHEN p_kmh < 4.8 THEN 3.0 WHEN p_kmh < 5.6 THEN 3.5
      WHEN p_kmh < 6.4 THEN 4.3 WHEN p_kmh < 7.2 THEN 5.0 ELSE 7.0 END
    WHEN p_mod = 'bike' AND p_kmh IS NOT NULL AND coalesce(p_tipo, '') NOT IN ('ergometrica', 'aula') THEN CASE
      WHEN p_kmh < 16 THEN 4.0 WHEN p_kmh < 19.3 THEN 6.8 WHEN p_kmh < 22.5 THEN 8.0 WHEN p_kmh < 25.7 THEN 10.0
      WHEN p_kmh < 30.6 THEN 12.0 ELSE 15.8 END
    -- Sem velocidade: pelo esforço (leve até 4, moderado 5 e 6, forte 7 ou mais); sem esforço, moderado.
    WHEN p_mod = 'corrida' THEN CASE WHEN coalesce(p_esforco, 5) <= 4 THEN 8.0 WHEN coalesce(p_esforco, 5) <= 6 THEN 9.8 ELSE 11.5 END
    WHEN p_mod = 'caminhada' THEN CASE WHEN coalesce(p_esforco, 5) <= 4 THEN 3.0 WHEN coalesce(p_esforco, 5) <= 6 THEN 3.5 ELSE 5.0 END
    WHEN p_mod = 'bike' THEN CASE WHEN coalesce(p_esforco, 5) <= 4 THEN 4.8 WHEN coalesce(p_esforco, 5) <= 6 THEN 6.8 ELSE 8.8 END
    ELSE CASE WHEN coalesce(p_esforco, 5) <= 4 THEN 3.0 WHEN coalesce(p_esforco, 5) <= 6 THEN 4.5 ELSE 6.5 END
  END;
$fn$;
COMMENT ON FUNCTION toada.met_atividade(text, text, numeric, integer) IS 'O MET do Compendium 2024 (motor.md, peça 2): pela velocidade média na corrida, na caminhada e na bike de rua; sem velocidade (ou na ergométrica e na aula), pelo esforço de 1 a 10. Estimativa por faixa.';

-- O começo da faixa do maior_treino_recente (a primeira semana, DEC-068): km na corrida e minutos na bike.
CREATE OR REPLACE FUNCTION toada.comeco_da_faixa(p_mod text, p_faixa text)
RETURNS numeric
LANGUAGE sql IMMUTABLE
AS $fn$
  SELECT CASE WHEN p_mod = 'corrida' THEN CASE p_faixa WHEN '3_5km' THEN 3 WHEN '5_10km' THEN 5 WHEN '10_21km' THEN 10 WHEN 'mais_21km' THEN 21 END
              WHEN p_mod = 'bike' THEN CASE p_faixa WHEN '30min_1h' THEN 30 WHEN '1_2h' THEN 60 WHEN '2_3h' THEN 120 WHEN 'mais_3h' THEN 180 END END;
$fn$;
COMMENT ON FUNCTION toada.comeco_da_faixa(text, text) IS 'O começo da faixa de maior_treino_recente (o mesmo BASE_CORRIDA e BASE_BIKE do app/motor.js): km na corrida, minutos na bike; vazio em "nenhum" e "até 3 km ou 15 min" / "até 30 min".';

-- O maior treino dos últimos 30 dias (dados.md, maior_treino_recente; limite 9): na corrida e na caminhada, a maior
-- distância; na bike, a maior duração. Sem registro nos 30 dias, o começo da faixa que a pessoa marcou (DEC-068).
CREATE OR REPLACE FUNCTION toada.maior_recente(p_pessoa uuid, p_mod text, p_dia date)
RETURNS numeric
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT coalesce(
    (SELECT max(CASE WHEN p_mod = 'bike' THEN a.duracao_min ELSE a.distancia_km END)
       FROM toada.atividades a
      WHERE a.pessoa_id = p_pessoa AND a.dia > p_dia - 30 AND a.dia <= p_dia
        AND a.modalidade = CASE WHEN p_mod = 'caminhada' THEN 'caminhada' ELSE p_mod END),
    (SELECT toada.comeco_da_faixa(p_mod, e.maior_treino_recente) FROM toada.experiencias e
      WHERE e.pessoa_id = p_pessoa AND e.modalidade = p_mod));
$fn$;
COMMENT ON FUNCTION toada.maior_recente(uuid, text, date) IS 'O maior treino dos últimos 30 dias até o dia (km na corrida e na caminhada, minutos na bike), pelas atividades gravadas; sem nenhuma, o começo da faixa do maior_treino_recente (DEC-068). Vazio quando nem isso existe.';

CREATE OR REPLACE FUNCTION toada.hoje_brasilia()
RETURNS date
LANGUAGE sql STABLE
AS $fn$ SELECT (now() AT TIME ZONE 'America/Sao_Paulo')::date; $fn$;
COMMENT ON FUNCTION toada.hoje_brasilia() IS 'A data de hoje em Brasília.';

-- ---------------------------------------------------------------------------------------------------------------
-- 4. Registrar, mudar, apagar e listar (T6 e o Histórico)
-- ---------------------------------------------------------------------------------------------------------------
-- A atividade como sai para o app: sem caloria nenhuma de 14 a 17 nem para quem não vê calorias (DEC-063, DEC-054).
CREATE OR REPLACE FUNCTION toada.atividade_json(p_a toada.atividades, p_sem_calorias boolean)
RETURNS jsonb
LANGUAGE sql IMMUTABLE
AS $fn$
  SELECT jsonb_strip_nulls(jsonb_build_object(
    'id', p_a.id, 'modalidade', p_a.modalidade, 'tipo', p_a.tipo, 'iniciada_em', p_a.iniciada_em, 'dia', p_a.dia,
    'distancia_km', p_a.distancia_km, 'duracao_min', p_a.duracao_min, 'esforco', p_a.esforco, 'subida_m', p_a.subida_m,
    'fc_media', p_a.fc_media, 'potencia_w', p_a.potencia_w, 'observacao', p_a.observacao, 'fonte', p_a.fonte,
    'carga_sessao', p_a.carga_sessao,
    -- O ritmo (min/km) na corrida e na caminhada; a velocidade (km/h) na bike.
    'ritmo_min_km', CASE WHEN p_a.modalidade IN ('corrida', 'caminhada') AND p_a.distancia_km > 0
                         THEN round(p_a.duracao_min / p_a.distancia_km, 2) END,
    'velocidade_kmh', CASE WHEN p_a.modalidade = 'bike' AND p_a.distancia_km > 0
                           THEN round(p_a.distancia_km / (p_a.duracao_min / 60), 1) END,
    'gasto_toada', CASE WHEN p_sem_calorias THEN NULL ELSE p_a.gasto_toada END));
$fn$;
COMMENT ON FUNCTION toada.atividade_json(toada.atividades, boolean) IS 'Uma atividade para o app, com o ritmo ou a velocidade; sem o gasto quando a pessoa não vê calorias.';

-- Os campos de T6, conferidos. Devolve o registro pronto (sem id nem pessoa) ou o motivo da recusa.
CREATE OR REPLACE FUNCTION toada.atividade_conferida(p_pessoa uuid, p_dados jsonb, p_antes toada.atividades DEFAULT NULL)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_mod   text := coalesce(p_dados ->> 'modalidade', p_antes.modalidade);
  v_tipo  text := CASE WHEN p_dados ? 'tipo' THEN nullif(p_dados ->> 'tipo', '') ELSE p_antes.tipo END;
  v_dur   numeric;
  v_dist  numeric;
  v_esf   integer;
  v_ini   timestamptz;
  v_kmh   numeric;
  v_met   numeric;
  v_peso  numeric;
  v_faixa text;
  v_num   jsonb := '{}';
  k       text;
BEGIN
  IF jsonb_typeof(p_dados) IS DISTINCT FROM 'object' THEN RETURN jsonb_build_object('motivo', 'pedido_invalido'); END IF;
  IF v_mod IS NULL OR v_mod NOT IN ('corrida', 'caminhada', 'bike', 'outra') THEN RETURN jsonb_build_object('motivo', 'modalidade_invalida'); END IF;
  IF v_tipo IS NOT NULL AND NOT (
       (v_mod = 'bike' AND v_tipo IN ('rua', 'estrada', 'trilha', 'ergometrica', 'aula'))
    OR (v_mod <> 'bike' AND v_tipo IN ('leve', 'intervalado', 'longo', 'prova'))) THEN
    RETURN jsonb_build_object('motivo', 'tipo_invalido');
  END IF;
  -- Os números: o que veio no pedido vale; o que não veio fica como estava (no "mudar").
  FOREACH k IN ARRAY ARRAY['duracao_min', 'distancia_km', 'esforco', 'subida_m', 'fc_media', 'potencia_w'] LOOP
    IF p_dados ? k THEN
      IF jsonb_typeof(p_dados -> k) = 'null' THEN v_num := v_num || jsonb_build_object(k, NULL);
      ELSIF jsonb_typeof(p_dados -> k) = 'number' THEN v_num := v_num || jsonb_build_object(k, p_dados -> k);
      ELSE RETURN jsonb_build_object('motivo', 'numero_invalido', 'campo', k); END IF;
    ELSIF p_antes.id IS NOT NULL THEN
      v_num := v_num || jsonb_build_object(k, to_jsonb(p_antes) -> k);
    END IF;
  END LOOP;
  v_dur  := (v_num ->> 'duracao_min')::numeric;
  v_dist := (v_num ->> 'distancia_km')::numeric;
  IF v_dur IS NULL OR v_dur < 1 OR v_dur > 1440 THEN RETURN jsonb_build_object('motivo', 'duracao_invalida'); END IF;
  IF v_dist IS NOT NULL AND (v_dist < 0.01 OR v_dist > 400) THEN RETURN jsonb_build_object('motivo', 'distancia_invalida'); END IF;
  -- Corrida e caminhada pedem a distância; na bike, só na rua, na estrada e na trilha (T6).
  IF v_dist IS NULL AND (v_mod IN ('corrida', 'caminhada') OR (v_mod = 'bike' AND coalesce(v_tipo, 'rua') IN ('rua', 'estrada', 'trilha'))) THEN
    RETURN jsonb_build_object('motivo', 'falta_distancia');
  END IF;
  -- Um ritmo impossível é erro de digitação (corrida mais rápida que 2:30/km; bike acima de 70 km/h).
  IF v_dist IS NOT NULL THEN
    v_kmh := v_dist / (v_dur / 60);
    IF (v_mod IN ('corrida', 'caminhada') AND v_kmh > 24) OR (v_mod = 'bike' AND v_kmh > 70) OR v_kmh > 70 THEN
      RETURN jsonb_build_object('motivo', 'ritmo_impossivel');
    END IF;
  END IF;
  IF (v_num ->> 'esforco')::numeric NOT IN (1, 2, 3, 4, 5, 6, 7, 8, 9, 10) THEN RETURN jsonb_build_object('motivo', 'esforco_invalido'); END IF;
  v_esf := (v_num ->> 'esforco')::integer;
  IF (v_num ->> 'subida_m')::numeric NOT BETWEEN 0 AND 10000 OR (v_num ->> 'fc_media')::numeric NOT BETWEEN 30 AND 240
     OR (v_num ->> 'potencia_w')::numeric NOT BETWEEN 1 AND 2500 THEN
    RETURN jsonb_build_object('motivo', 'numero_invalido');
  END IF;
  IF p_dados ? 'observacao' AND length(p_dados ->> 'observacao') > 280 THEN RETURN jsonb_build_object('motivo', 'observacao_longa'); END IF;
  -- A hora do começo: a que a pessoa disse (até 30 dias para trás); sem hora, agora menos a duração.
  IF p_dados ? 'iniciada_em' THEN
    v_ini := toada.quando_valido(p_dados ->> 'iniciada_em');
    IF v_ini IS NULL THEN RETURN jsonb_build_object('motivo', 'hora_invalida'); END IF;
  ELSE
    v_ini := coalesce(p_antes.iniciada_em, now() - make_interval(mins => round(v_dur)::integer));
  END IF;
  -- O gasto do Toada (peça 2): (MET − 1) × peso × horas. De 14 a 17, nenhum (os treinos entram pelo nível de
  -- atividade, DEC-063); sem pesagem, nenhum.
  SELECT toada.faixa_etaria(data_nascimento) INTO v_faixa FROM toada.pessoas WHERE id = p_pessoa;
  v_met := toada.met_atividade(v_mod, v_tipo, v_kmh, v_esf);
  SELECT p.peso_kg INTO v_peso FROM toada.pesagens p WHERE p.pessoa_id = p_pessoa ORDER BY p.medido_em DESC, p.id DESC LIMIT 1;
  RETURN jsonb_build_object(
    'modalidade', v_mod, 'tipo', v_tipo, 'iniciada_em', v_ini, 'dia', (v_ini AT TIME ZONE 'America/Sao_Paulo')::date,
    'distancia_km', v_dist, 'duracao_min', v_dur, 'esforco', v_esf,
    'subida_m', v_num -> 'subida_m', 'fc_media', v_num -> 'fc_media', 'potencia_w', v_num -> 'potencia_w',
    'observacao', CASE WHEN p_dados ? 'observacao' THEN nullif(btrim(p_dados ->> 'observacao'), '') ELSE p_antes.observacao END,
    'met', v_met,
    'peso_usado_kg', CASE WHEN v_faixa = '18+' THEN v_peso END,
    'gasto_toada', CASE WHEN v_faixa = '18+' AND v_peso IS NOT NULL THEN round((v_met - 1) * v_peso * v_dur / 60) END);
END
$fn$;
COMMENT ON FUNCTION toada.atividade_conferida(uuid, jsonb, toada.atividades) IS 'Confere os campos de T6 (a modalidade, o tipo, a duração, a distância, o ritmo possível, o esforço de 1 a 10, os opcionais) e calcula o MET e o gasto do Toada; devolve o registro pronto ou { motivo }.';

-- O que cada função devolve junto: o que a pessoa não vê (calorias) e se pode gravar.
CREATE OR REPLACE FUNCTION toada.sem_calorias(p_pessoa uuid)
RETURNS boolean
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$ SELECT coalesce((toada.restricoes(p_pessoa) ->> 'sem_calorias_a_vista')::boolean, true); $fn$;
COMMENT ON FUNCTION toada.sem_calorias(uuid) IS 'Verdadeiro quando a pessoa não vê calorias (14 a 17, gestação, transtorno alimentar, alertas; toada.restricoes).';

-- { id_local, modalidade, tipo, iniciada_em, distancia_km, duracao_min, esforco, subida_m, fc_media, potencia_w, observacao }
CREATE OR REPLACE FUNCTION toada.registrar_atividade(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_m   text := toada.pode_gravar_saude(p_pessoa);
  v_loc text := p_dados ->> 'id_local';
  v_c   jsonb;
  v_a   toada.atividades;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  IF jsonb_typeof(p_dados) IS DISTINCT FROM 'object' OR v_loc IS NULL OR v_loc !~ '^[A-Za-z0-9_-]{8,64}$' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'pedido_invalido');
  END IF;
  -- O mesmo id_local devolve o que já foi gravado (a fila sem internet manda de novo).
  SELECT * INTO v_a FROM toada.atividades WHERE pessoa_id = p_pessoa AND id_local = v_loc;
  IF v_a.id IS NOT NULL THEN
    RETURN jsonb_build_object('ok', true, 'atividade', toada.atividade_json(v_a, toada.sem_calorias(p_pessoa)));
  END IF;
  v_c := toada.atividade_conferida(p_pessoa, p_dados);
  IF v_c ? 'motivo' THEN RETURN jsonb_build_object('ok', false) || v_c; END IF;
  -- Uma de cada vez por pessoa, para o teto do dia (30 atividades) valer.
  PERFORM 1 FROM toada.pessoas WHERE id = p_pessoa FOR NO KEY UPDATE;
  IF (SELECT count(*) FROM toada.atividades WHERE pessoa_id = p_pessoa AND dia = (v_c ->> 'dia')::date) >= 30 THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'limite_dia');
  END IF;
  INSERT INTO toada.atividades (pessoa_id, id_local, modalidade, tipo, iniciada_em, dia, distancia_km, duracao_min, esforco,
                                subida_m, fc_media, potencia_w, observacao, met, gasto_toada, peso_usado_kg)
  VALUES (p_pessoa, v_loc, v_c ->> 'modalidade', v_c ->> 'tipo', (v_c ->> 'iniciada_em')::timestamptz, (v_c ->> 'dia')::date,
          (v_c ->> 'distancia_km')::numeric, (v_c ->> 'duracao_min')::numeric, (v_c ->> 'esforco')::smallint,
          (v_c ->> 'subida_m')::numeric::integer, (v_c ->> 'fc_media')::numeric::smallint, (v_c ->> 'potencia_w')::numeric::smallint,
          v_c ->> 'observacao', (v_c ->> 'met')::numeric, (v_c ->> 'gasto_toada')::numeric::integer, (v_c ->> 'peso_usado_kg')::numeric)
  ON CONFLICT (pessoa_id, id_local) DO NOTHING
  RETURNING * INTO v_a;
  IF v_a.id IS NULL THEN SELECT * INTO v_a FROM toada.atividades WHERE pessoa_id = p_pessoa AND id_local = v_loc; END IF;
  RETURN jsonb_build_object('ok', true, 'atividade', toada.atividade_json(v_a, toada.sem_calorias(p_pessoa)));
END
$fn$;
COMMENT ON FUNCTION toada.registrar_atividade(uuid, jsonb) IS 'Workflow 42 (POST /atividade, T6 "Salvar"): grava a corrida, a caminhada, o pedal ou outra atividade, com o MET, o gasto do Toada (só 18 ou mais) e a carga da sessão. O mesmo id_local não duplica. Até 30 por dia.';

-- { id, e os campos que mudam }
CREATE OR REPLACE FUNCTION toada.mudar_atividade(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_m text := toada.pode_gravar_saude(p_pessoa);
  v_a toada.atividades;
  v_c jsonb;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  IF jsonb_typeof(p_dados) IS DISTINCT FROM 'object' OR coalesce(p_dados ->> 'id', '') !~ '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'registro_invalido');
  END IF;
  SELECT * INTO v_a FROM toada.atividades WHERE id = (p_dados ->> 'id')::uuid AND pessoa_id = p_pessoa FOR UPDATE;
  IF v_a.id IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'registro_invalido'); END IF;
  v_c := toada.atividade_conferida(p_pessoa, p_dados - 'id', v_a);
  IF v_c ? 'motivo' THEN RETURN jsonb_build_object('ok', false) || v_c; END IF;
  -- O que a pessoa corrige passa a valer, também no que veio do relógio (DEC-087).
  UPDATE toada.atividades SET modalidade = v_c ->> 'modalidade', tipo = v_c ->> 'tipo',
         iniciada_em = (v_c ->> 'iniciada_em')::timestamptz, dia = (v_c ->> 'dia')::date,
         distancia_km = (v_c ->> 'distancia_km')::numeric, duracao_min = (v_c ->> 'duracao_min')::numeric,
         esforco = (v_c ->> 'esforco')::smallint, subida_m = (v_c ->> 'subida_m')::numeric::integer,
         fc_media = (v_c ->> 'fc_media')::numeric::smallint, potencia_w = (v_c ->> 'potencia_w')::numeric::smallint,
         observacao = v_c ->> 'observacao', met = (v_c ->> 'met')::numeric,
         gasto_toada = (v_c ->> 'gasto_toada')::numeric::integer, peso_usado_kg = (v_c ->> 'peso_usado_kg')::numeric,
         atualizada_em = now()
   WHERE id = v_a.id
  RETURNING * INTO v_a;
  RETURN jsonb_build_object('ok', true, 'atividade', toada.atividade_json(v_a, toada.sem_calorias(p_pessoa)));
END
$fn$;
COMMENT ON FUNCTION toada.mudar_atividade(uuid, jsonb) IS 'Workflow 42 (POST /atividade/mudar): corrige uma atividade da pessoa; o que ela corrige passa a valer, também no que veio do relógio (DEC-087).';

CREATE OR REPLACE FUNCTION toada.apagar_atividade(p_pessoa uuid, p_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_m text := toada.pode_gravar_saude(p_pessoa);
  v_a toada.atividades;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  DELETE FROM toada.atividades WHERE id = p_id AND pessoa_id = p_pessoa RETURNING * INTO v_a;
  IF v_a.id IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'registro_invalido'); END IF;
  -- A cópia para o "Desfazer" (o app manda de novo pelo /atividade, com um id_local novo).
  RETURN jsonb_build_object('ok', true, 'desfazer',
    jsonb_strip_nulls(to_jsonb(v_a) - 'id' - 'pessoa_id' - 'id_local' - 'dia' - 'met' - 'gasto_toada' - 'peso_usado_kg'
                      - 'carga_sessao' - 'criada_em' - 'atualizada_em' - 'fonte'));
END
$fn$;
COMMENT ON FUNCTION toada.apagar_atividade(uuid, uuid) IS 'Workflow 42 (POST /atividade/apagar): apaga uma atividade da pessoa e devolve a cópia para o "Desfazer".';

-- { antes (a iniciada_em da última que o app já tem), limite (até 50) }: da mais nova para a mais antiga (T7).
CREATE OR REPLACE FUNCTION toada.listar_atividades(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_m     text := toada.pode_gravar_saude(p_pessoa);
  v_antes timestamptz;
  v_lim   integer;
  v_sem   boolean := toada.sem_calorias(p_pessoa);
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  BEGIN
    v_antes := nullif(p_dados ->> 'antes', '')::timestamptz;
    v_lim := least(greatest(coalesce((p_dados ->> 'limite')::integer, 20), 1), 50);
  EXCEPTION WHEN OTHERS THEN RETURN jsonb_build_object('ok', false, 'motivo', 'pedido_invalido');
  END;
  RETURN jsonb_build_object('ok', true, 'atividades', coalesce((
    SELECT jsonb_agg(toada.atividade_json(a, v_sem) ORDER BY a.iniciada_em DESC)
      FROM (SELECT * FROM toada.atividades x
             WHERE x.pessoa_id = p_pessoa AND (v_antes IS NULL OR x.iniciada_em < v_antes)
             ORDER BY x.iniciada_em DESC LIMIT v_lim) a), '[]'::jsonb));
END
$fn$;
COMMENT ON FUNCTION toada.listar_atividades(uuid, jsonb) IS 'Workflow 42 (POST /atividades): as atividades da pessoa, da mais nova para a mais antiga, de 20 em 20 (até 50), para o Histórico (T7, entrega 2) e T5.';

-- ---------------------------------------------------------------------------------------------------------------
-- 5. A semana do cardio (motor.md, peça 5; DEC-250, DEC-251)
-- ---------------------------------------------------------------------------------------------------------------
-- Quantas sessões de cada modalidade de cardio na semana: a mesma conta do app/motor.js (semana()): a musculação fica
-- com os dias do nível, o cardio com o resto, um de cada por vez; do zero aos 5 km, no máximo 3 corridas.
CREATE OR REPLACE FUNCTION toada.cardio_sessoes_semana(p_pessoa uuid)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_o      toada.objetivos;
  v_adol   boolean;
  v_cardio text[];
  v_musc   boolean;
  v_teto   integer;
  v_nmusc  integer;
  v_ncard  integer;
  v_conta  jsonb := '{}';
  v_zero   boolean;
  v_mod    text;
  i        integer := 0;
  v_dado   integer := 0;
BEGIN
  SELECT * INTO v_o FROM toada.objetivos WHERE pessoa_id = p_pessoa;
  IF v_o.pessoa_id IS NULL THEN RETURN '{}'; END IF;
  v_adol := (SELECT toada.faixa_etaria(data_nascimento) FROM toada.pessoas WHERE id = p_pessoa) = '14-17';
  v_cardio := ARRAY(SELECT m FROM unnest(ARRAY['corrida', 'bike', 'caminhada']) m WHERE m = ANY (v_o.modalidades));
  IF cardinality(v_cardio) = 0 THEN RETURN '{}'; END IF;
  v_musc := 'musculacao' = ANY (v_o.modalidades);
  v_teto := CASE WHEN v_adol THEN 3
                 WHEN (SELECT experiencia FROM toada.experiencias WHERE pessoa_id = p_pessoa AND modalidade = 'musculacao') = 'ja_treina' THEN 5
                 ELSE 3 END;
  v_nmusc := CASE WHEN NOT v_musc THEN 0
                  WHEN v_o.dias_treino > 1 THEN least(v_teto, greatest(1, v_o.dias_treino - cardinality(v_cardio)))
                  ELSE least(v_teto, v_o.dias_treino) END;
  IF v_o.objetivo = 'corrida_bike' AND v_musc AND v_o.dias_treino > 1 THEN v_nmusc := 1; END IF;
  v_ncard := v_o.dias_treino - v_nmusc;
  FOREACH v_mod IN ARRAY v_cardio LOOP v_conta := v_conta || jsonb_build_object(v_mod, 0); END LOOP;
  v_zero := 'corrida' = ANY (v_cardio) AND toada.comeco_da_faixa('corrida',
              (SELECT maior_treino_recente FROM toada.experiencias WHERE pessoa_id = p_pessoa AND modalidade = 'corrida')) IS NULL;
  WHILE v_dado < v_ncard AND i < 50 LOOP
    v_mod := v_cardio[(i % cardinality(v_cardio)) + 1];
    i := i + 1;
    IF v_mod = 'corrida' AND v_zero AND (v_conta ->> 'corrida')::integer >= 3 THEN
      IF cardinality(v_cardio) > 1 THEN CONTINUE; ELSE EXIT; END IF;
    END IF;
    v_conta := jsonb_set(v_conta, ARRAY[v_mod], to_jsonb((v_conta ->> v_mod)::integer + 1));
    v_dado := v_dado + 1;
  END LOOP;
  RETURN v_conta;
END
$fn$;
COMMENT ON FUNCTION toada.cardio_sessoes_semana(uuid) IS 'Quantas sessões de corrida, bike e caminhada na semana, pela mesma conta do app/motor.js (os dias de treino, a musculação pelo nível, o objetivo corrida_bike e o máximo de 3 corridas do zero aos 5 km).';

-- O Couch to 5K do NHS, semana a semana (Q-286): o que fazer em cada uma das 3 sessões.
CREATE OR REPLACE FUNCTION toada.c25k(p_semana integer, p_sessao integer)
RETURNS jsonb
LANGUAGE sql IMMUTABLE
AS $fn$
  SELECT CASE
    WHEN p_semana = 1 THEN jsonb_build_object('titulo', 'Caminhada e corrida alternadas', 'detalhe', '5 min caminhando; depois, 8 vezes: 1 min correndo e 1 min e meio caminhando', 'minutos', 25)
    WHEN p_semana = 2 THEN jsonb_build_object('titulo', 'Caminhada e corrida alternadas', 'detalhe', '5 min caminhando; depois, 6 vezes: 1 min e meio correndo e 2 min caminhando', 'minutos', 26)
    WHEN p_semana = 3 THEN jsonb_build_object('titulo', 'Caminhada e corrida alternadas', 'detalhe', '5 min caminhando; depois, 2 vezes: 1 min e meio correndo, 1 min e meio caminhando, 3 min correndo e 3 min caminhando', 'minutos', 23)
    WHEN p_semana = 4 THEN jsonb_build_object('titulo', 'Caminhada e corrida alternadas', 'detalhe', '5 min caminhando; 3 correndo, 1 e meio caminhando, 5 correndo, 2 e meio caminhando, 3 correndo, 1 e meio caminhando e 5 correndo', 'minutos', 27)
    WHEN p_semana = 5 AND p_sessao = 1 THEN jsonb_build_object('titulo', 'Caminhada e corrida alternadas', 'detalhe', '5 min caminhando; depois, 3 vezes: 5 min correndo e 3 min caminhando', 'minutos', 29)
    WHEN p_semana = 5 AND p_sessao = 2 THEN jsonb_build_object('titulo', 'Caminhada e corrida alternadas', 'detalhe', '5 min caminhando; 8 min correndo, 5 caminhando e 8 correndo', 'minutos', 26)
    WHEN p_semana = 5 THEN jsonb_build_object('titulo', 'Corrida leve, sem parar', 'detalhe', '5 min caminhando e 20 min correndo, devagar', 'minutos', 25)
    WHEN p_semana = 6 AND p_sessao = 1 THEN jsonb_build_object('titulo', 'Caminhada e corrida alternadas', 'detalhe', '5 min caminhando; 5 correndo, 3 caminhando, 8 correndo, 3 caminhando e 5 correndo', 'minutos', 29)
    WHEN p_semana = 6 AND p_sessao = 2 THEN jsonb_build_object('titulo', 'Caminhada e corrida alternadas', 'detalhe', '5 min caminhando; 10 min correndo, 3 caminhando e 10 correndo', 'minutos', 28)
    WHEN p_semana = 6 THEN jsonb_build_object('titulo', 'Corrida leve, sem parar', 'detalhe', '5 min caminhando e 25 min correndo, devagar', 'minutos', 30)
    WHEN p_semana = 7 THEN jsonb_build_object('titulo', 'Corrida leve, sem parar', 'detalhe', '5 min caminhando e 25 min correndo, devagar', 'minutos', 30)
    WHEN p_semana = 8 THEN jsonb_build_object('titulo', 'Corrida leve, sem parar', 'detalhe', '5 min caminhando e 28 min correndo, devagar', 'minutos', 33)
    ELSE jsonb_build_object('titulo', 'Corrida leve, sem parar', 'detalhe', '5 min caminhando e 30 min correndo, devagar', 'minutos', 35)
  END;
$fn$;
COMMENT ON FUNCTION toada.c25k(integer, integer) IS 'O plano do zero aos 5 km: o Couch to 5K do NHS (9 semanas, 3 vezes), sessão a sessão (DEC-251, Q-286). Depois da semana 9, a sessão da semana 9.';

CREATE OR REPLACE FUNCTION toada.km_texto_cardio(p numeric)
RETURNS text
LANGUAGE sql IMMUTABLE
AS $fn$ SELECT replace(trim(trailing '.' FROM trim(trailing '0' FROM to_char(floor(p * 10) / 10, 'FM9990.0'))), '.', ','); $fn$;
COMMENT ON FUNCTION toada.km_texto_cardio(numeric) IS 'O número com uma casa, para baixo e com vírgula ("5,5"; "10"), para a corrida, a caminhada e a bike. Outra função da km_texto do sql/037 (a musculação, duas casas), para uma não trocar a outra.';

CREATE OR REPLACE FUNCTION toada.minutos_texto(p numeric)
RETURNS text
LANGUAGE sql IMMUTABLE
AS $fn$
  SELECT CASE WHEN floor(p / 60) > 0
              THEN floor(p / 60)::text || ' h' || CASE WHEN floor(p)::integer % 60 > 0 THEN ' ' || (floor(p)::integer % 60)::text || ' min' ELSE '' END
              ELSE floor(p)::text || ' min' END;
$fn$;
COMMENT ON FUNCTION toada.minutos_texto(numeric) IS 'Os minutos como o app escreve ("1 h 10 min", "45 min").';

-- A semana de cada modalidade de cardio: as sessões, na ordem, com o que já foi feito. Cria o plano na primeira vez.
-- { corrida: { modelo, semana, leve: bool, sessoes: [ { ordem, titulo, detalhe, zona, alvo_km | alvo_min, longo,
--   feita } ], feitas, total, maior_30_dias }, bike: ..., caminhada: ... }
CREATE OR REPLACE FUNCTION toada.cardio_semana(p_pessoa uuid, p_dia date DEFAULT NULL)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_dia    date := coalesce(p_dia, toada.hoje_brasilia());
  v_seg    date := v_dia - (extract(isodow FROM v_dia)::integer - 1);
  v_r      jsonb := toada.restricoes(p_pessoa);
  v_adol   boolean;
  v_cuid   boolean;
  v_semprog boolean;
  v_fator  numeric;
  v_teto   numeric;
  v_n      jsonb := toada.cardio_sessoes_semana(p_pessoa);
  v_out    jsonb := '{}';
  v_mod    text;
  v_qtd    integer;
  v_pl     toada.planos_cardio;
  v_exp    text;
  v_faixa  text;
  v_sem    integer;
  v_leve   boolean;
  v_maior  numeric;
  v_limite numeric;
  v_longo  numeric;
  v_outro  numeric;
  v_feitas integer;
  v_ses    jsonb;
  v_s      jsonb;
  k        integer;
  v_tiro   boolean;
BEGIN
  IF v_r IS NULL OR toada.pode_gravar_saude(p_pessoa) IS NOT NULL THEN RETURN '{}'; END IF;
  v_adol := v_r ->> 'faixa_etaria' = '14-17';
  v_cuid := (v_r ->> 'modo_cuidado')::boolean;
  v_semprog := (v_r ->> 'sem_progressao')::boolean OR v_cuid;
  -- Limite 9: no máximo 10% acima do maior dos últimos 30 dias; limite 14: de 14 a 17, 5% e no máximo 10 km. Sem
  -- progressão (modo cuidado, exame crítico), nada acima do maior.
  v_fator := CASE WHEN v_semprog THEN 1.00 WHEN v_adol THEN 1.05 ELSE 1.10 END;
  v_teto := CASE WHEN v_adol THEN 10 ELSE 21.1 END;
  FOR v_mod, v_qtd IN SELECT key, value::integer FROM jsonb_each_text(v_n) LOOP
    CONTINUE WHEN v_qtd < 1;
    SELECT * INTO v_pl FROM toada.planos_cardio WHERE pessoa_id = p_pessoa AND modalidade = v_mod;
    IF v_pl.pessoa_id IS NULL THEN
      SELECT maior_treino_recente INTO v_faixa FROM toada.experiencias WHERE pessoa_id = p_pessoa AND modalidade = v_mod;
      INSERT INTO toada.planos_cardio (pessoa_id, modalidade, modelo, inicio)
      VALUES (p_pessoa, v_mod,
              CASE WHEN v_mod <> 'corrida' THEN v_mod
                   WHEN v_faixa IN ('3_5km', '5_10km') THEN '5_10km'
                   WHEN v_faixa = '10_21km' THEN '10_21km'
                   WHEN v_faixa = 'mais_21km' THEN 'manter'
                   ELSE 'zero_5km' END,
              v_seg)
      ON CONFLICT (pessoa_id, modalidade) DO NOTHING;
      SELECT * INTO v_pl FROM toada.planos_cardio WHERE pessoa_id = p_pessoa AND modalidade = v_mod;
    END IF;
    v_sem := greatest(1, (v_seg - v_pl.inicio) / 7 + 1);
    -- A semana mais leve: a cada 4 (25% a menos, sem tiros; DEC-251). Não no do zero aos 5 km, que repete a semana.
    v_leve := v_pl.modelo <> 'zero_5km' AND v_sem % 4 = 0;
    v_maior := toada.maior_recente(p_pessoa, v_mod, v_dia - 1);
    v_feitas := (SELECT count(*) FROM toada.atividades a WHERE a.pessoa_id = p_pessoa AND a.dia BETWEEN v_seg AND v_seg + 6
                   AND a.modalidade = v_mod)::integer;
    v_ses := '[]';
    IF v_pl.modelo = 'zero_5km' THEN
      FOR k IN 1..v_qtd LOOP
        v_s := toada.c25k(least(v_sem, 9), least(k, 3))
               || jsonb_build_object('zona', 'leve', 'alvo_min', (toada.c25k(least(v_sem, 9), least(k, 3)) ->> 'minutos')::integer);
        v_ses := v_ses || jsonb_build_array(v_s);
      END LOOP;
    ELSIF v_mod = 'caminhada' THEN
      -- Por tempo: de 20 min, 5 min a mais por semana, até 60 (150 a 300 min na semana; corrida.md, seção 7).
      v_longo := least(60, 20 + 5 * (v_sem - 1)) * CASE WHEN v_leve THEN 0.75 ELSE 1 END;
      FOR k IN 1..v_qtd LOOP
        v_ses := v_ses || jsonb_build_array(jsonb_build_object('titulo', 'Caminhada leve',
                   'detalhe', toada.minutos_texto(v_longo) || ', num passo em que dá para conversar', 'zona', 'leve',
                   'alvo_min', round(v_longo)));
      END LOOP;
    ELSE
      -- Corrida (km) e bike (minutos): o longão sobe 10% por semana a partir do começo da faixa, até o alvo do modelo,
      -- e nunca passa do limite pelo maior dos últimos 30 dias. As outras sessões ficam em ~60% dele.
      v_maior := coalesce(v_maior, CASE WHEN v_mod = 'bike' THEN 20 ELSE 3 END);
      v_limite := v_maior * v_fator;
      IF v_mod = 'corrida' THEN
        v_longo := least(v_limite, v_teto,
                         CASE v_pl.modelo WHEN '5_10km' THEN 10 ELSE 18 END);
        IF v_pl.modelo = '10_21km' AND v_sem >= 13 THEN v_longo := v_longo * CASE WHEN v_sem = 13 THEN 0.75 ELSE 0.6 END; END IF;
      ELSE
        v_longo := least(v_limite, 240);
      END IF;
      IF v_leve THEN v_longo := least(v_longo, v_maior); END IF;
      v_outro := v_longo * CASE WHEN v_leve THEN 0.45 ELSE 0.6 END;
      v_outro := CASE WHEN v_mod = 'corrida' THEN greatest(2, v_outro) ELSE greatest(20, v_outro) END;
      -- O piso nunca passa do longão: o limite 9 vale para toda sessão (DEC-251).
      v_outro := least(v_outro, v_longo);
      -- Um treino um pouco mais forte por semana, depois de 4 semanas de base, nunca na semana leve, no modo cuidado
      -- nem de 14 a 17 (corrida.md, seção 2).
      v_tiro := v_mod = 'corrida' AND v_sem > 4 AND NOT v_leve AND NOT v_cuid AND NOT v_adol AND NOT v_semprog AND v_qtd >= 3;
      FOR k IN 1..v_qtd LOOP
        IF k = v_qtd THEN
          v_s := jsonb_build_object('titulo', CASE WHEN v_mod = 'corrida' THEN 'Corrida leve, a mais longa' ELSE 'Pedal leve, o mais longo' END,
                   'detalhe', CASE WHEN v_mod = 'corrida' THEN 'Até ' || toada.km_texto_cardio(v_longo) || ' km, num ritmo em que dá para conversar'
                                   ELSE 'Até ' || toada.minutos_texto(v_longo) || ', num ritmo em que dá para conversar' END,
                   'zona', 'leve', 'longo', true);
          v_s := v_s || CASE WHEN v_mod = 'corrida' THEN jsonb_build_object('alvo_km', round(floor(v_longo * 10) / 10, 1))
                             ELSE jsonb_build_object('alvo_min', floor(v_longo)) END;
        ELSIF k = 1 AND v_tiro THEN
          v_s := jsonb_build_object('titulo', 'Corrida com tiros curtos',
                   'detalhe', '10 min leve; 5 vezes: 3 min em frases curtas e 2 min leve; 5 min leve', 'zona', 'moderada', 'alvo_min', 35);
        ELSE
          v_s := jsonb_build_object('titulo', CASE WHEN v_mod = 'corrida' THEN 'Corrida leve' ELSE 'Pedal leve' END,
                   'detalhe', CASE WHEN v_mod = 'corrida' THEN toada.km_texto_cardio(v_outro) || ' km, num ritmo em que dá para conversar'
                                   ELSE toada.minutos_texto(v_outro) || ', num ritmo em que dá para conversar' END,
                   'zona', 'leve');
          v_s := v_s || CASE WHEN v_mod = 'corrida' THEN jsonb_build_object('alvo_km', round(floor(v_outro * 10) / 10, 1))
                             ELSE jsonb_build_object('alvo_min', floor(v_outro)) END;
        END IF;
        v_ses := v_ses || jsonb_build_array(v_s);
      END LOOP;
    END IF;
    -- A ordem e o que foi feito: as feitas são as primeiras da lista.
    v_ses := (SELECT jsonb_agg(x.s || jsonb_build_object('ordem', x.n, 'feita', x.n <= v_feitas) ORDER BY x.n)
                FROM jsonb_array_elements(v_ses) WITH ORDINALITY x(s, n));
    v_out := v_out || jsonb_build_object(v_mod, jsonb_build_object(
      'modelo', v_pl.modelo, 'semana', v_sem, 'semana_leve', v_leve, 'sessoes', v_ses,
      'feitas', least(v_feitas, v_qtd), 'total', v_qtd,
      'maior_30_dias', CASE WHEN v_mod = 'caminhada' THEN NULL ELSE v_maior END,
      'protocolo_usado', v_pl.protocolo_usado));
  END LOOP;
  RETURN v_out;
END
$fn$;
COMMENT ON FUNCTION toada.cardio_semana(uuid, date) IS 'A semana de corrida, caminhada e bike da pessoa (DEC-250, DEC-251): as sessões pelo modelo e pela semana do plano, com o limite 9 (10% acima do maior dos últimos 30 dias; 14 a 17: 5% e 10 km; sem progressão no modo cuidado e com exame crítico), a semana leve a cada 4 e os tiros só depois de 4 semanas. O 40 (entrega 2) lê daqui. Cria o plano na primeira vez: ela mesma confere o toada.pode_gravar_saude: sem conta ou sem consentimento, devolve vazio.';

-- ---------------------------------------------------------------------------------------------------------------
-- 6. A corrida, caminhada ou bike de hoje (T5), com o preparo do dia (motor.md, peça 3; DEC-251)
-- ---------------------------------------------------------------------------------------------------------------
-- A água do dia por causa do treino e do calor (peça 3): 0,5 L por hora de treino, e 0,5 L com 30 °C ou mais. O 34
-- soma isto à base num PR da entrega 1 (DEC-252); o teto continua o dele.
CREATE OR REPLACE FUNCTION toada.agua_treino_calor(p_pessoa uuid, p_dia date, p_max_c numeric DEFAULT NULL)
RETURNS numeric
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT round((coalesce((SELECT sum(a.duracao_min) FROM toada.atividades a WHERE a.pessoa_id = p_pessoa AND a.dia = p_dia), 0) / 60.0 * 0.5
                + CASE WHEN p_max_c >= 30 THEN 0.5 ELSE 0 END)::numeric, 1);
$fn$;
COMMENT ON FUNCTION toada.agua_treino_calor(uuid, date, numeric) IS 'A parte da meta de água que vem do treino (0,5 L por hora, hidratacao-sodio.md) e do calor (0,5 L com 30 °C ou mais), em litros, de uma casa. O 34 soma à base, com o teto dele (DEC-252).';

-- O preparo de antes de sair, para uma sessão de tantos minutos (estimados), pela faixa, pelas restrições e pelo calor.
CREATE OR REPLACE FUNCTION toada.preparo_do_dia(p_pessoa uuid, p_minutos numeric, p_max_c numeric DEFAULT NULL)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_r    jsonb := toada.restricoes(p_pessoa);
  v_l    jsonb := '[]';
  v_sal  boolean;
BEGIN
  IF v_r IS NULL THEN RETURN '[]'; END IF;
  -- Água: até 500 ml até 30 min antes; em treino de mais de 1 hora, levar água (até 500 ml por hora, nunca mais de
  -- 1 L por hora, limite 7). Sem meta de água (doença renal), o texto sem número (DEC-056).
  v_l := v_l || jsonb_build_array(jsonb_build_object('chave', 'agua', 'texto',
           CASE WHEN (v_r ->> 'sem_meta_proteina_agua')::boolean
                THEN 'Água: beba antes como o seu médico orientou' || CASE WHEN p_minutos > 60 THEN ', e leve água' ELSE '' END
                ELSE 'Água: 500 ml até 30 min antes' || CASE WHEN p_minutos > 60 THEN ', e leve água (até 500 ml por hora)' ELSE '' END END));
  -- Sal (limite 8, DEC-029): treino de mais de 2 horas, ou de mais de 1 hora com 30 °C ou mais; e a toada.restricoes
  -- sem o "sem_sal" (18 ou mais, as condições de saúde respondidas, sem pressão alta, rins, coração, gestação, insulina
  -- nem alerta).
  v_sal := NOT (v_r ->> 'sem_sal')::boolean AND jsonb_array_length(coalesce(v_r -> 'alertas', '[]')) = 0
           AND (p_minutos > 120 OR (p_minutos > 60 AND p_max_c >= 30));
  IF v_sal THEN
    v_l := v_l || jsonb_build_array(jsonb_build_object('chave', 'sal', 'texto',
             'Sal: uma pitada na água de antes (' || CASE WHEN p_minutos > 120 THEN 'treino de mais de 2 horas' ELSE 'treino longo com calor' END
             || ', e você não marcou pressão alta)'));
  END IF;
  -- O que comer: em treino de mais de 75 min, uma refeição leve com carboidrato antes (sem número de caloria).
  IF p_minutos > 75 THEN
    v_l := v_l || jsonb_build_array(jsonb_build_object('chave', 'comida', 'texto',
             'Comida: uma refeição leve de 1 a 3 horas antes, com pão, fruta ou aveia'));
  END IF;
  RETURN v_l;
END
$fn$;
COMMENT ON FUNCTION toada.preparo_do_dia(uuid, numeric, numeric) IS 'O "Antes de sair" de T5 (motor.md, peça 3; DEC-251): a água antes e, acima de 1 hora, levar água; o sal só pela regra do limite 8 (nunca de 14 a 17); o que comer antes em treino longo. Sem número de caloria.';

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
  RETURN jsonb_build_object('ok', true, 'modalidade', v_mod,
    'modalidades', (SELECT jsonb_agg(key ORDER BY array_position(ARRAY['corrida', 'bike', 'caminhada'], key)) FROM jsonb_each(v_sem)),
    'semana', v_m2 - 'sessoes', 'sessoes', v_m2 -> 'sessoes',
    -- A próxima sessão da semana que ainda não foi feita (DEC-250); vazia quando a semana está feita.
    'sessao', v_ses,
    'minutos_estimados', round(v_min),
    'preparo', CASE WHEN v_ses IS NULL THEN '[]'::jsonb ELSE toada.preparo_do_dia(p_pessoa, v_min) END,
    'modo_cuidado', (v_r ->> 'modo_cuidado')::boolean);
END
$fn$;
COMMENT ON FUNCTION toada.cardio_de_hoje(uuid, jsonb) IS 'Workflow 42 (POST /cardio/hoje, T5): a próxima sessão da semana que ainda não foi feita, na modalidade pedida (ou na primeira que ainda tem sessão), com o que fazer, a zona pela fala, a semana e o preparo do dia. Com o treino parado por um alerta, só { bloqueado }.';

REVOKE ALL ON TABLE toada.atividades, toada.planos_cardio FROM PUBLIC;
