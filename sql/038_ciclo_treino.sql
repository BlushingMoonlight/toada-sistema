-- 038_ciclo_treino.sql — O ciclo do treino, a semana leve e o teste de campo (entrega 2, DEC-235 a DEC-237).
--
-- O que é: o workflow 44 (o ciclo, T10, e o teste de campo) e o que o ciclo muda no 40 e no 41. A semana leve vem pelo
--   calendário (a última do ciclo, já no sql/037) e pelos sinais, como proposta para a semana seguinte (DEC-235); na
--   semana leve, o treino de hoje e o "Começar" valem na versão mais leve (uma série a menos e a mesma carga, DEC-236).
--   O teste de campo (DEC-060, DEC-237) é uma oferta única, só de 18 ou mais, sem triagem positiva, com corrida nas
--   modalidades e depois de 2 semanas de conta; o resultado ajusta a experiência de corrida (o nível do plano).
-- Quem usa: o workflow 44 (POST /treino/ciclo, /treino/ciclo/semana-leve, /treino/teste-campo,
--   /treino/teste-campo/responder e /treino/teste-campo/resultado); o 40 e o 41 seguem chamando as mesmas funções, agora
--   com o ciclo (a toada.treino_semana, a toada.treino_hoje e a toada.comecar_treino do sql/037 passam a se chamar
--   *_037 e as novas, com o mesmo nome, chamam as antigas). O 23 (o Hoje, sessão da base) pode chamar a
--   toada.teste_campo_oferta para a pergunta do dia. O teste é o testes/sql/ciclo.sql.
-- Pode rodar de novo: sim (IF NOT EXISTS, CREATE OR REPLACE e a troca de nome só quando ainda não houve).
-- Esquema: toada. Dono: toada_n8n. Dado sensível (LGPD, art. 11): a semana leve e os sinais (disposição, dor, carga) e
--   o resultado do teste. Nada se grava sem o consentimento de saúde nem com a conta à espera do responsável; a conta
--   pausada só vê. Tudo apaga em cascata com a conta, com "apagar a saúde" e entra no "Meus dados".
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. As tabelas
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.semanas_leves (
  id             bigint       GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  pessoa_id      uuid         NOT NULL REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  plano_id       bigint       NOT NULL REFERENCES toada.planos_treino (id) ON DELETE CASCADE,
  semana         date         NOT NULL CHECK (extract(isodow FROM semana) = 1),
  motivos        jsonb        NOT NULL DEFAULT '[]'::jsonb CHECK (jsonb_typeof(motivos) = 'array'),
  estado         text         NOT NULL DEFAULT 'proposta' CHECK (estado IN ('proposta', 'aceita', 'recusada')),
  criada_em      timestamptz  NOT NULL DEFAULT now(),
  respondida_em  timestamptz,
  UNIQUE (pessoa_id, semana)
);
CREATE INDEX IF NOT EXISTS semanas_leves_pessoa ON toada.semanas_leves (pessoa_id, semana);
COMMENT ON TABLE  toada.semanas_leves IS 'A semana leve pelos sinais (DEC-235): a proposta para a semana seguinte e a resposta. Uma por semana da pessoa (mesmo que o plano se monte de novo); a recusada não volta naquela semana. A semana leve pelo calendário não entra aqui (é a última do ciclo). Dado sensível.';
COMMENT ON COLUMN toada.semanas_leves.id IS 'A proposta.';
COMMENT ON COLUMN toada.semanas_leves.pessoa_id IS 'A pessoa.';
COMMENT ON COLUMN toada.semanas_leves.plano_id IS 'O plano em uso quando a proposta nasceu.';
COMMENT ON COLUMN toada.semanas_leves.semana IS 'A segunda-feira da semana que fica leve (a seguinte à dos sinais).';
COMMENT ON COLUMN toada.semanas_leves.motivos IS 'Os sinais que levaram à proposta: [{ sinal, texto }] (disposicao, carga, repeticoes, dor), sem texto livre da pessoa.';
COMMENT ON COLUMN toada.semanas_leves.estado IS 'proposta (esperando), aceita ("Aplicar") ou recusada ("Agora não").';
COMMENT ON COLUMN toada.semanas_leves.criada_em IS 'Quando a proposta nasceu (ao abrir T10).';
COMMENT ON COLUMN toada.semanas_leves.respondida_em IS 'Quando a pessoa respondeu.';

CREATE TABLE IF NOT EXISTS toada.testes_campo (
  pessoa_id      uuid          PRIMARY KEY REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  oferecido_em   timestamptz   NOT NULL DEFAULT now(),
  resposta       text          CHECK (resposta IN ('aceito', 'recusado')),
  respondido_em  timestamptz,
  feito_em       timestamptz,
  distancia_m    smallint      CHECK (distancia_m BETWEEN 200 AND 5000),
  caminhou       boolean,
  nivel          text          CHECK (nivel IN ('comecando', 'voltando', 'ja_treina')),
  nivel_antes    text          CHECK (nivel_antes IN ('comecando', 'voltando', 'ja_treina')),
  CHECK ((feito_em IS NULL) = (distancia_m IS NULL) AND (feito_em IS NULL) = (nivel IS NULL))
);
COMMENT ON TABLE  toada.testes_campo IS 'O teste de campo (DEC-060, DEC-237): a oferta única, a resposta e o resultado de 12 minutos. Um por pessoa. Dado sensível.';
COMMENT ON COLUMN toada.testes_campo.pessoa_id IS 'A pessoa (uma oferta só, para sempre).';
COMMENT ON COLUMN toada.testes_campo.oferecido_em IS 'Quando a oferta apareceu (a pergunta do dia no Hoje ou T5).';
COMMENT ON COLUMN toada.testes_campo.resposta IS 'aceito ou recusado; vazio enquanto a pessoa não respondeu.';
COMMENT ON COLUMN toada.testes_campo.respondido_em IS 'Quando a pessoa respondeu.';
COMMENT ON COLUMN toada.testes_campo.feito_em IS 'Quando a pessoa registrou o resultado.';
COMMENT ON COLUMN toada.testes_campo.distancia_m IS 'A distância em 12 minutos, em metros.';
COMMENT ON COLUMN toada.testes_campo.caminhou IS '"Precisou caminhar?": true quando caminhou um pouco.';
COMMENT ON COLUMN toada.testes_campo.nivel IS 'O nível de corrida que o teste deu (os cortes da tabela de Cooper por sexo e idade, DEC-239); vira a experiência de corrida.';
COMMENT ON COLUMN toada.corpo.sexo_calculo IS 'O sexo usado nas fórmulas de gasto (masculino, feminino ou nao_dizer, que usa a média das duas) e nos cortes do teste de campo (nao_dizer usa os dos homens, DEC-239). Decide também se a pergunta da gestação aparece.';
COMMENT ON COLUMN toada.testes_campo.nivel_antes IS 'A experiência de corrida antes do teste (para o "continua" ou o "passa para").';

-- ---------------------------------------------------------------------------------------------------------------
-- 2. As peças do ciclo
-- ---------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION toada.hoje_sp()
RETURNS date
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT (now() AT TIME ZONE 'America/Sao_Paulo')::date;
$fn$;
COMMENT ON FUNCTION toada.hoje_sp() IS 'O dia de hoje no horário de Brasília.';

-- Os grupos de T10 (Peito, Costas, Pernas e Ombros) a partir dos músculos do catálogo.
CREATE OR REPLACE FUNCTION toada.grupos_musculo(p_musculos text[])
RETURNS text[]
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT coalesce(array_agg(DISTINCT g ORDER BY g), '{}') FROM (
    SELECT CASE
      WHEN m = 'peitoral' THEN 'peito'
      WHEN m IN ('dorsais', 'romboides', 'trapézio') THEN 'costas'
      WHEN m IN ('quadríceps', 'glúteos', 'posteriores da coxa', 'adutores', 'panturrilha') THEN 'pernas'
      WHEN m LIKE 'deltoide%' THEN 'ombros'
    END AS g FROM unnest(p_musculos) m) x WHERE g IS NOT NULL;
$fn$;
COMMENT ON FUNCTION toada.grupos_musculo(text[]) IS 'Os grupos de T10 que um exercício trabalha (peito, costas, pernas, ombros); braços e tronco ficam fora da conta.';

-- A faixa de séries por grupo na semana (treino.volume-intensidade, rascunho; treino-profissional.md, seção 3).
CREATE OR REPLACE FUNCTION toada.faixa_series_semana(p_faixa text, p_experiencia text)
RETURNS jsonb
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE
    WHEN p_faixa = '14-17' THEN '{"min": 4, "max": 8}'::jsonb
    WHEN p_experiencia = 'ja_treina' THEN '{"min": 10, "max": 20}'::jsonb
    WHEN p_experiencia = 'voltando' THEN '{"min": 6, "max": 10}'::jsonb
    ELSE '{"min": 4, "max": 8}'::jsonb
  END;
$fn$;
COMMENT ON FUNCTION toada.faixa_series_semana(text, text) IS 'As séries por grupo na semana: começando 4 a 8 (saúde), voltando 6 a 10, já treina 10 a 20 (o teto de 20), de 14 a 17 4 a 8 (rascunho até o CREF, DEC-232).';

-- Os sinais da semana leve (DEC-235; motor.md, peça 14; treino-profissional.md, seção 4), nos últimos 7 dias.
CREATE OR REPLACE FUNCTION toada.sinais_deload(p_pessoa uuid)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_hoje   date := toada.hoje_sp();
  v_s      jsonb := '[]'::jsonb;
  v_n      int;
  v_atual  numeric;
  v_antes  numeric;
  v_semanas int;
  v_r      record;
BEGIN
  -- 1. A disposição baixa: 2 ou mais treinos da semana com "Com cansaço" ou "Com dor".
  SELECT count(*) INTO v_n FROM toada.sessoes_treino
   WHERE pessoa_id = p_pessoa AND estado = 'feita' AND dia > v_hoje - 7 AND disposicao IN ('cansada', 'com_dor');
  IF v_n >= 2 THEN
    v_s := v_s || jsonb_build_object('sinal', 'disposicao', 'texto', 'a disposição ficou baixa em ' || v_n || ' treinos');
  END IF;
  -- 2. A carga da semana (esforço × minutos) 30% ou mais acima da média das 4 anteriores, com pelo menos 3 delas com treino.
  SELECT coalesce(sum(carga_sessao), 0) INTO v_atual FROM toada.sessoes_treino
   WHERE pessoa_id = p_pessoa AND estado = 'feita' AND dia > v_hoje - 7;
  SELECT coalesce(sum(carga_sessao), 0) / 4.0, count(DISTINCT (v_hoje - 7 - dia) / 7) INTO v_antes, v_semanas FROM toada.sessoes_treino
   WHERE pessoa_id = p_pessoa AND estado = 'feita' AND dia > v_hoje - 35 AND dia <= v_hoje - 7 AND carga_sessao IS NOT NULL;
  IF v_semanas >= 3 AND v_antes > 0 AND v_atual >= v_antes * 1.3 THEN
    v_s := v_s || jsonb_build_object('sinal', 'carga', 'texto',
                    'a carga da semana está ' || round((v_atual / v_antes - 1) * 100) || '% acima das 4 anteriores');
  END IF;
  -- 3. As repetições caindo com a mesma carga em 2 sessões seguidas no mesmo exercício (a primeira série de cada sessão).
  SELECT x.exercicio_nome, x.r0, x.r2 INTO v_r FROM (
    SELECT st.exercicio_nome, s.dia, st.repeticoes AS r2,
           lag(st.repeticoes, 1) OVER w AS r1, lag(st.repeticoes, 2) OVER w AS r0,
           st.carga_kg AS c2, lag(st.carga_kg, 1) OVER w AS c1, lag(st.carga_kg, 2) OVER w AS c0
      FROM toada.series_treino st JOIN toada.sessoes_treino s ON s.id = st.sessao_id
     WHERE st.pessoa_id = p_pessoa AND s.estado = 'feita' AND st.numero = 1 AND NOT st.pulada
       AND st.carga_kg IS NOT NULL AND st.repeticoes IS NOT NULL AND s.dia > v_hoje - 28
    WINDOW w AS (PARTITION BY st.exercicio_id ORDER BY s.inicio)) x
   WHERE x.dia > v_hoje - 7 AND x.c0 = x.c1 AND x.c1 = x.c2 AND x.r0 > x.r1 AND x.r1 > x.r2
   ORDER BY x.dia DESC LIMIT 1;
  IF FOUND THEN
    v_s := v_s || jsonb_build_object('sinal', 'repeticoes', 'texto',
                    'o ' || lower(left(v_r.exercicio_nome, 1)) || substr(v_r.exercicio_nome, 2) || ' caiu de ' || v_r.r0 || ' para ' || v_r.r2 || ' repetições com a mesma carga');
  END IF;
  -- 4. A dor: uma lesão nova na semana, ou o cansaço do músculo anotado em 2 treinos.
  SELECT count(*) INTO v_n FROM toada.sessoes_treino
   WHERE pessoa_id = p_pessoa AND estado = 'feita' AND dia > v_hoje - 7 AND cardinality(dor_muscular) > 0;
  IF v_n >= 2 OR EXISTS (SELECT 1 FROM toada.lesoes WHERE pessoa_id = p_pessoa AND registrada_em > now() - interval '7 days') THEN
    v_s := v_s || jsonb_build_object('sinal', 'dor', 'texto', 'apareceu dor nos treinos');
  END IF;
  RETURN v_s;
END
$fn$;
COMMENT ON FUNCTION toada.sinais_deload(uuid) IS 'Os sinais da semana leve nos últimos 7 dias (DEC-235): a disposição baixa em 2 treinos, a carga da semana 30% acima da média das 4 anteriores, as repetições caindo com a mesma carga em 2 sessões seguidas e a dor. Sem relógio (a VFC e a FC entram com a entrega das integrações) e sem o sono, que o Toada ainda não pergunta.';

-- O plano em uso sem montar (para ler; quem monta é a toada.plano_em_uso).
CREATE OR REPLACE FUNCTION toada.plano_atual(p_pessoa uuid)
RETURNS toada.planos_treino
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT * FROM toada.planos_treino WHERE pessoa_id = p_pessoa AND encerrado_em IS NULL ORDER BY id DESC LIMIT 1;
$fn$;
COMMENT ON FUNCTION toada.plano_atual(uuid) IS 'O plano em uso, como está (sem montar nem remontar).';

-- Se uma semana é leve, e por quê (DEC-235): a aceita pelos sinais, ou a última do ciclo pelo calendário, menos quando
-- uma aceita veio nas 2 semanas antes dela (duas semanas leves tão perto não ajudam).
CREATE OR REPLACE FUNCTION toada.semana_leve(p_pessoa uuid, p_semana date DEFAULT NULL)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_p   toada.planos_treino := toada.plano_atual(p_pessoa);
  v_seg date := date_trunc('week', coalesce(p_semana, toada.hoje_sp()))::date;
BEGIN
  IF v_p.id IS NULL THEN RETURN jsonb_build_object('leve', false); END IF;
  IF EXISTS (SELECT 1 FROM toada.semanas_leves WHERE pessoa_id = p_pessoa AND semana = v_seg AND estado = 'aceita') THEN
    RETURN jsonb_build_object('leve', true, 'porque', 'sinais');
  END IF;
  IF toada.semana_do_ciclo(v_p, v_seg) = v_p.ciclo_semanas
     AND NOT EXISTS (SELECT 1 FROM toada.semanas_leves WHERE pessoa_id = p_pessoa AND estado = 'aceita'
                      AND semana BETWEEN v_seg - 14 AND v_seg - 7) THEN
    RETURN jsonb_build_object('leve', true, 'porque', 'calendario');
  END IF;
  RETURN jsonb_build_object('leve', false);
END
$fn$;
COMMENT ON FUNCTION toada.semana_leve(uuid, date) IS 'Se a semana (a de hoje, sem data) é leve: pelos sinais (a proposta aceita) ou pelo calendário (a última do ciclo; pulada quando uma semana leve pelos sinais veio nas 2 semanas antes). DEC-235.';

-- A próxima semana leve a partir da semana seguinte: a data e o porquê.
CREATE OR REPLACE FUNCTION toada.proxima_semana_leve(p_pessoa uuid)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_seg date := date_trunc('week', toada.hoje_sp())::date;
  v_l   jsonb;
BEGIN
  FOR i IN 1..12 LOOP
    v_l := toada.semana_leve(p_pessoa, v_seg + 7 * i);
    IF (v_l ->> 'leve')::boolean THEN RETURN v_l || jsonb_build_object('semana', v_seg + 7 * i); END IF;
  END LOOP;
  RETURN NULL;
END
$fn$;
COMMENT ON FUNCTION toada.proxima_semana_leve(uuid) IS 'A próxima semana leve depois desta (a segunda-feira e o porquê), olhando até 12 semanas à frente.';

-- ---------------------------------------------------------------------------------------------------------------
-- 3. O ciclo do treino (T10): workflow 44
-- ---------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION toada.fase_treino(p_pessoa uuid)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_est   jsonb := toada.estado_treino(p_pessoa);
  v_p     toada.planos_treino;
  v_hoje  date := toada.hoje_sp();
  v_seg   date;
  v_sc    int;
  v_volta int;
  v_fe    text;
  v_exp   text;
  v_faixa jsonb;
  v_sin   jsonb;
  v_prop  toada.semanas_leves;
  v_grupos jsonb;
BEGIN
  v_seg := date_trunc('week', v_hoje)::date;
  IF NOT (v_est ->> 'pode_ver')::boolean THEN RETURN jsonb_build_object('ok', false, 'motivo', v_est ->> 'motivo'); END IF;
  IF (v_est ->> 'modo_cuidado')::boolean THEN RETURN jsonb_build_object('ok', false, 'motivo', 'modo_cuidado', 'estado', v_est); END IF;
  IF (v_est ->> 'conta_pausada')::boolean THEN v_p := toada.plano_atual(p_pessoa); ELSE v_p := toada.plano_em_uso(p_pessoa); END IF;
  IF v_p.id IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_plano', 'estado', v_est); END IF;
  IF v_p.divisao = 'sem_musculacao' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_musculacao', 'estado', v_est); END IF;
  v_sc := toada.semana_do_ciclo(v_p);
  v_volta := toada.volta_do_ciclo(v_p);
  SELECT toada.faixa_etaria(p.data_nascimento), e.experiencia INTO v_fe, v_exp
    FROM toada.pessoas p LEFT JOIN toada.experiencias e ON e.pessoa_id = p.id AND e.modalidade = 'musculacao' WHERE p.id = p_pessoa;
  v_faixa := toada.faixa_series_semana(v_fe, v_exp);

  -- A proposta da semana leve pelos sinais (DEC-235): para a semana seguinte, uma vez por semana, quando a pessoa pode
  -- registrar, o treino não está pausado, esta semana e a seguinte não são leves e a leve do calendário não está a menos
  -- de 2 semanas. A recusada não volta naquela semana.
  SELECT * INTO v_prop FROM toada.semanas_leves WHERE pessoa_id = p_pessoa AND semana = v_seg + 7;
  IF v_prop.id IS NULL AND (v_est ->> 'pode_registrar')::boolean AND NOT (v_est ->> 'treino_pausado')::boolean
     AND NOT coalesce((toada.restricoes(p_pessoa) ->> 'pausa_propostas')::boolean, false)
     AND v_sc <= v_p.ciclo_semanas - 2
     AND NOT (toada.semana_leve(p_pessoa) ->> 'leve')::boolean
     AND NOT EXISTS (SELECT 1 FROM toada.semanas_leves WHERE pessoa_id = p_pessoa AND estado = 'aceita' AND semana > v_seg - 21) THEN
    v_sin := toada.sinais_deload(p_pessoa);
    IF jsonb_array_length(v_sin) > 0 THEN
      INSERT INTO toada.semanas_leves (pessoa_id, plano_id, semana, motivos) VALUES (p_pessoa, v_p.id, v_seg + 7, v_sin)
      ON CONFLICT (pessoa_id, semana) DO NOTHING
      RETURNING * INTO v_prop;
    END IF;
  END IF;

  -- As séries feitas nesta semana por grupo, contra a faixa.
  SELECT coalesce(jsonb_agg(jsonb_build_object('grupo', g.grupo, 'series', coalesce(c.n, 0), 'min', v_faixa -> 'min', 'max', v_faixa -> 'max')
                            ORDER BY g.ordem), '[]'::jsonb) INTO v_grupos
    FROM (VALUES ('peito', 1), ('costas', 2), ('pernas', 3), ('ombros', 4)) g(grupo, ordem)
    LEFT JOIN (SELECT gm AS grupo, count(*) AS n
                 FROM toada.series_treino st
                 JOIN toada.sessoes_treino s ON s.id = st.sessao_id
                 JOIN toada.exercicios e ON e.id = st.exercicio_id
                                         AND e.catalogo_versao = (SELECT max(catalogo_versao) FROM toada.exercicios x WHERE x.id = st.exercicio_id)
                 CROSS JOIN LATERAL unnest(toada.grupos_musculo(e.musculos)) gm
                WHERE st.pessoa_id = p_pessoa AND s.dia >= v_seg AND NOT st.pulada
                GROUP BY gm) c ON c.grupo = g.grupo;

  RETURN jsonb_build_object('ok', true, 'estado', v_est,
    'ciclo', jsonb_build_object('semana', v_sc, 'semanas', v_p.ciclo_semanas, 'adolescente', v_fe = '14-17',
                                'semana_leve', toada.semana_leve(p_pessoa), 'proxima_leve', toada.proxima_semana_leve(p_pessoa),
                                'troca_em', v_p.ciclo_inicio + (v_volta + 1) * v_p.ciclo_semanas * 7),
    'proposta', CASE WHEN v_prop.estado = 'proposta' AND (v_est ->> 'pode_registrar')::boolean AND NOT (v_est ->> 'treino_pausado')::boolean
                          AND NOT coalesce((toada.restricoes(p_pessoa) ->> 'pausa_propostas')::boolean, false) THEN jsonb_build_object('semana', v_prop.semana, 'motivos', v_prop.motivos) END,
    'musculos', v_grupos,
    'rascunho', EXISTS (SELECT 1 FROM jsonb_array_elements(toada.protocolos_treino()) p WHERE p ->> 'estado' <> 'aprovado'));
END
$fn$;
COMMENT ON FUNCTION toada.fase_treino(uuid) IS 'Workflow 44 (POST /treino/ciclo), a tela T10 (DEC-059, DEC-235): a semana do ciclo, se esta é leve e por quê, a próxima semana leve, a data da troca do treino, a proposta da semana leve pelos sinais (nasce aqui, para a semana seguinte, uma vez por semana) e as séries por grupo nesta semana contra a faixa. No modo cuidado, sem plano.';

-- "Aplicar" ou "Agora não" da proposta da semana leve: { aceita }.
CREATE OR REPLACE FUNCTION toada.responder_semana_leve(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_est jsonb := toada.estado_treino(p_pessoa);
  v_prox date := date_trunc('week', toada.hoje_sp())::date + 7;
  v_id bigint;
BEGIN
  IF NOT (v_est ->> 'pode_ver')::boolean THEN RETURN jsonb_build_object('ok', false, 'motivo', v_est ->> 'motivo'); END IF;
  IF NOT (v_est ->> 'pode_registrar')::boolean THEN RETURN jsonb_build_object('ok', false, 'motivo', 'conta_pausada'); END IF;
  IF jsonb_typeof(p_dados -> 'aceita') IS DISTINCT FROM 'boolean' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido'); END IF;
  IF (v_est ->> 'treino_pausado')::boolean OR (v_est ->> 'modo_cuidado')::boolean
     OR coalesce((toada.restricoes(p_pessoa) ->> 'pausa_propostas')::boolean, false) THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'treino_pausado');
  END IF;
  SELECT id INTO v_id FROM toada.semanas_leves WHERE pessoa_id = p_pessoa AND semana = v_prox AND estado = 'proposta' FOR UPDATE;
  IF v_id IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_proposta'); END IF;
  UPDATE toada.semanas_leves SET estado = CASE WHEN (p_dados ->> 'aceita')::boolean THEN 'aceita' ELSE 'recusada' END, respondida_em = now()
   WHERE id = v_id;
  RETURN toada.fase_treino(p_pessoa);
END
$fn$;
COMMENT ON FUNCTION toada.responder_semana_leve(uuid, jsonb) IS 'Workflow 44 (POST /treino/ciclo/semana-leve): "Aplicar" (a semana seguinte fica leve) ou "Agora não" da proposta pelos sinais; devolve o ciclo de novo.';

-- ---------------------------------------------------------------------------------------------------------------
-- 4. O ciclo no 40 e no 41: as funções do sql/037 ganham a semana leve (DEC-236)
-- ---------------------------------------------------------------------------------------------------------------
DO $do$
BEGIN
  IF to_regprocedure('toada.treino_semana_037(uuid)') IS NULL THEN
    ALTER FUNCTION toada.treino_semana(uuid) RENAME TO treino_semana_037;
  END IF;
  IF to_regprocedure('toada.treino_hoje_037(uuid, jsonb)') IS NULL THEN
    ALTER FUNCTION toada.treino_hoje(uuid, jsonb) RENAME TO treino_hoje_037;
  END IF;
  IF to_regprocedure('toada.comecar_treino_037(uuid, jsonb)') IS NULL THEN
    ALTER FUNCTION toada.comecar_treino(uuid, jsonb) RENAME TO comecar_treino_037;
  END IF;
  IF to_regprocedure('toada.registrar_serie_037(uuid, jsonb)') IS NULL THEN
    ALTER FUNCTION toada.registrar_serie(uuid, jsonb) RENAME TO registrar_serie_037;
  END IF;
  IF to_regprocedure('toada.trocas_exercicio_037(uuid, text)') IS NULL THEN
    ALTER FUNCTION toada.trocas_exercicio(uuid, text) RENAME TO trocas_exercicio_037;
  END IF;
END
$do$;

CREATE OR REPLACE FUNCTION toada.treino_semana(p_pessoa uuid)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_r jsonb := toada.treino_semana_037(p_pessoa);
  v_l jsonb;
  v_n jsonb;
BEGIN
  IF jsonb_typeof(v_r -> 'plano') IS DISTINCT FROM 'object' THEN RETURN v_r; END IF;
  v_l := toada.semana_leve(p_pessoa);
  v_n := toada.proxima_semana_leve(p_pessoa);
  RETURN jsonb_set(v_r, '{plano}', (v_r -> 'plano') || jsonb_build_object(
    'semana_leve', (v_l ->> 'leve')::boolean, 'semana_leve_porque', v_l -> 'porque',
    'proxima_leve', v_n IS NOT NULL AND (v_n ->> 'semana')::date = date_trunc('week', toada.hoje_sp())::date + 7,
    'rascunho', EXISTS (SELECT 1 FROM jsonb_array_elements(toada.protocolos_treino()) p WHERE p ->> 'estado' <> 'aprovado')));
END
$fn$;
COMMENT ON FUNCTION toada.treino_semana(uuid) IS 'Workflow 40 (POST /treino/semana), a tela T: a do sql/037 (toada.treino_semana_037) com a semana leve pelo calendário ou pelos sinais, se a próxima é leve (DEC-235) e se os protocolos estão em rascunho.';

CREATE OR REPLACE FUNCTION toada.treino_hoje(p_pessoa uuid, p_dados jsonb DEFAULT '{}'::jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_r   jsonb := toada.treino_hoje_037(p_pessoa, p_dados);
  v_fe  text;
  v_vol jsonb;
  v_ex  jsonb;
BEGIN
  IF NOT coalesce((v_r ->> 'ok')::boolean, false) OR jsonb_typeof(v_r -> 'exercicios') IS DISTINCT FROM 'array' THEN RETURN v_r; END IF;
  IF NOT (toada.semana_leve(p_pessoa) ->> 'leve')::boolean THEN RETURN v_r || '{"semana_leve": false}'::jsonb; END IF;
  -- Na semana leve, a carga não sobe (a mesma conta do "Começar" na versão mais leve, sql/037).
  SELECT toada.faixa_etaria(p.data_nascimento), toada.volume_treino(toada.faixa_etaria(p.data_nascimento), e.experiencia) INTO v_fe, v_vol
    FROM toada.pessoas p LEFT JOIN toada.experiencias e ON e.pessoa_id = p.id AND e.modalidade = 'musculacao' WHERE p.id = p_pessoa;
  SELECT coalesce(jsonb_agg(x || jsonb_build_object('carga_kg', c -> 'carga_kg', 'porque', 'sem_subir', 'antes_kg', NULL)
                              || CASE WHEN x ->> 'repeticoes' IS NOT NULL THEN jsonb_build_object('repeticoes', c -> 'repeticoes') ELSE '{}'::jsonb END
                            ORDER BY o), '[]'::jsonb)
    INTO v_ex FROM (SELECT v_r AS r) z
    CROSS JOIN LATERAL jsonb_array_elements(v_r -> 'exercicios') WITH ORDINALITY e(x, o)
    CROSS JOIN LATERAL toada.carga_sugerida(p_pessoa, x ->> 'exercicio_id', (v_vol ->> 'rep_min')::int, (v_vol ->> 'rep_max')::int, v_fe = '14-17', true) c;
  RETURN jsonb_set(v_r, '{exercicios}', v_ex) || '{"semana_leve": true}'::jsonb;
END
$fn$;
COMMENT ON FUNCTION toada.treino_hoje(uuid, jsonb) IS 'Workflow 41 (POST /treino/hoje), a tela T2: a do sql/037 (toada.treino_hoje_037) com semana_leve: na semana leve, a carga sugerida não sobe e a tela já abre na versão mais leve (DEC-236).';

CREATE OR REPLACE FUNCTION toada.comecar_treino(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
BEGIN
  IF jsonb_typeof(p_dados) = 'object' AND (toada.semana_leve(p_pessoa) ->> 'leve')::boolean THEN
    RETURN toada.comecar_treino_037(p_pessoa, p_dados || '{"leve": true}'::jsonb);
  END IF;
  RETURN toada.comecar_treino_037(p_pessoa, p_dados);
END
$fn$;
COMMENT ON FUNCTION toada.comecar_treino(uuid, jsonb) IS 'Workflow 41 (POST /treino/comecar): a do sql/037 (toada.comecar_treino_037); na semana leve, sempre a versão mais leve, uma série a menos e a mesma carga (DEC-236).';

-- De 14 a 17, nunca série até a falha (DEC-012): o "0" de "quanto ainda dava" é recusado também no servidor.
CREATE OR REPLACE FUNCTION toada.registrar_serie(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_rir smallint;
BEGIN
  IF jsonb_typeof(p_dados) = 'object' AND (SELECT toada.faixa_etaria(data_nascimento) FROM toada.pessoas WHERE id = p_pessoa) = '14-17' THEN
    -- A mesma conversão do sql/037 ("00", " 0" e "+0" também são zero).
    BEGIN
      v_rir := nullif(p_dados ->> 'rir', '')::smallint;
    EXCEPTION WHEN invalid_text_representation OR numeric_value_out_of_range THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido');
    END;
    IF v_rir = 0 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido'); END IF;
  END IF;
  RETURN toada.registrar_serie_037(p_pessoa, p_dados);
END
$fn$;
COMMENT ON FUNCTION toada.registrar_serie(uuid, jsonb) IS 'Workflow 41 (POST /treino/serie): a do sql/037 (toada.registrar_serie_037); de 14 a 17, recusa o "0" de quanto ainda dava (nunca até a falha, DEC-012).';

-- As trocas com o que a tela precisa para seguir sem internet: se tem carga, se é por halter e a região que carrega.
CREATE OR REPLACE FUNCTION toada.trocas_exercicio(p_pessoa uuid, p_exercicio text)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_r jsonb := toada.trocas_exercicio_037(p_pessoa, p_exercicio);
BEGIN
  IF jsonb_typeof(v_r -> 'trocas') IS DISTINCT FROM 'array' THEN RETURN v_r; END IF;
  RETURN jsonb_set(v_r, '{trocas}', coalesce((
    SELECT jsonb_agg(t || jsonb_build_object('tem_carga', toada.degrau_carga(e.equipamento) IS NOT NULL,
                                             'por_halter', e.equipamento && ARRAY['halteres'] AND NOT e.equipamento && ARRAY['barra', 'maquina', 'polia'],
                                             'regiao_carga', to_jsonb(e.regiao_carga)) ORDER BY o)
      FROM jsonb_array_elements(v_r -> 'trocas') WITH ORDINALITY x(t, o)
      LEFT JOIN toada.exercicios_em_uso e ON e.id = t ->> 'exercicio_id'), '[]'::jsonb));
END
$fn$;
COMMENT ON FUNCTION toada.trocas_exercicio(uuid, text) IS 'T2 e T3 ("Trocar exercício"): a do sql/037 (toada.trocas_exercicio_037) com tem_carga, por_halter e regiao_carga de cada troca, para a tela seguir certa sem internet.';

-- ---------------------------------------------------------------------------------------------------------------
-- 5. O teste de campo (DEC-060, DEC-237): workflow 44
-- ---------------------------------------------------------------------------------------------------------------
-- Se o teste cabe para a pessoa: 18 ou mais, com corrida, depois de 2 semanas de conta, sem triagem positiva (o modo
-- cuidado, a gestação, o coração), sem alerta, sem lesão aberta e com a conta ativa.
CREATE OR REPLACE FUNCTION toada.teste_campo_cabe(p_pessoa uuid)
RETURNS boolean
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT coalesce((
    SELECT p.estado = 'ativa' AND toada.saude_consentida(p.id)
       AND toada.faixa_etaria(p.data_nascimento) = '18+'
       AND p.criada_em <= now() - interval '14 days'
       AND 'corrida' = ANY (o.modalidades)
       AND NOT coalesce((r ->> 'modo_cuidado')::boolean, false)
       AND NOT coalesce((r ->> 'gestacao')::boolean, false)
       AND NOT coalesce((r -> 'motivos') ? 'problema_coracao', false)
       AND coalesce(jsonb_array_length(r -> 'alertas'), 0) = 0
       AND NOT EXISTS (SELECT 1 FROM toada.lesoes l WHERE l.pessoa_id = p.id AND l.melhorou_em IS NULL)
      FROM toada.pessoas p JOIN toada.objetivos o ON o.pessoa_id = p.id
      CROSS JOIN LATERAL toada.restricoes(p.id) r
     WHERE p.id = p_pessoa), false);
$fn$;
COMMENT ON FUNCTION toada.teste_campo_cabe(uuid) IS 'Se o teste de campo cabe (DEC-060, DEC-237): 18 ou mais, com corrida, 2 semanas de conta, sem triagem positiva (modo cuidado, gestação, coração), sem alerta de segurança, sem lesão aberta, com a conta ativa e o consentimento de saúde.';

-- A oferta única (a pergunta do dia no Hoje, sessão da base): quando cabe e ainda não foi feita, registra e devolve.
CREATE OR REPLACE FUNCTION toada.teste_campo_oferta(p_pessoa uuid)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_t toada.testes_campo;
BEGIN
  SELECT * INTO v_t FROM toada.testes_campo WHERE pessoa_id = p_pessoa;
  IF FOUND THEN RETURN jsonb_build_object('oferta', v_t.resposta IS NULL AND toada.teste_campo_cabe(p_pessoa)); END IF;
  IF NOT toada.teste_campo_cabe(p_pessoa) THEN RETURN jsonb_build_object('oferta', false); END IF;
  INSERT INTO toada.testes_campo (pessoa_id) VALUES (p_pessoa) ON CONFLICT (pessoa_id) DO NOTHING;
  RETURN jsonb_build_object('oferta', true);
END
$fn$;
COMMENT ON FUNCTION toada.teste_campo_oferta(uuid) IS 'A oferta única do teste de campo (DEC-060): quando cabe e nunca foi oferecido, registra a oferta; enquanto a pessoa não responde, a oferta continua. Para a pergunta do dia no Hoje (o 23, sessão da base).';

-- O estado do teste (as telas do teste de campo): { ok, cabe, estado, resultado }.
CREATE OR REPLACE FUNCTION toada.teste_campo(p_pessoa uuid)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_est jsonb := toada.estado_treino(p_pessoa);
  v_t   toada.testes_campo;
BEGIN
  IF NOT (v_est ->> 'pode_ver')::boolean THEN RETURN jsonb_build_object('ok', false, 'motivo', v_est ->> 'motivo'); END IF;
  SELECT * INTO v_t FROM toada.testes_campo WHERE pessoa_id = p_pessoa;
  IF v_t.feito_em IS NOT NULL THEN
    RETURN jsonb_build_object('ok', true, 'estado', 'feito', 'resultado', jsonb_build_object(
      'distancia_m', v_t.distancia_m, 'caminhou', v_t.caminhou, 'nivel', v_t.nivel, 'nivel_antes', v_t.nivel_antes,
      'dia', (v_t.feito_em AT TIME ZONE 'America/Sao_Paulo')::date));
  END IF;
  IF NOT toada.teste_campo_cabe(p_pessoa) THEN RETURN jsonb_build_object('ok', false, 'motivo', 'teste_nao_cabe'); END IF;
  RETURN jsonb_build_object('ok', true, 'estado', CASE WHEN v_t.resposta = 'aceito' THEN 'aceito' WHEN v_t.resposta = 'recusado' THEN 'recusado' ELSE 'oferta' END);
END
$fn$;
COMMENT ON FUNCTION toada.teste_campo(uuid) IS 'Workflow 44 (POST /treino/teste-campo): o estado do teste (oferta, aceito, recusado ou feito, com o resultado); quando não cabe, teste_nao_cabe.';

-- "Fazer o teste" ou "Agora não": { aceita }. O recusado não volta (a oferta é única).
CREATE OR REPLACE FUNCTION toada.responder_teste_campo(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
BEGIN
  IF jsonb_typeof(p_dados -> 'aceita') IS DISTINCT FROM 'boolean' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido'); END IF;
  IF NOT toada.teste_campo_cabe(p_pessoa) THEN RETURN jsonb_build_object('ok', false, 'motivo', 'teste_nao_cabe'); END IF;
  INSERT INTO toada.testes_campo (pessoa_id) VALUES (p_pessoa) ON CONFLICT (pessoa_id) DO NOTHING;
  UPDATE toada.testes_campo SET resposta = CASE WHEN (p_dados ->> 'aceita')::boolean THEN 'aceito' ELSE 'recusado' END, respondido_em = now()
   WHERE pessoa_id = p_pessoa AND resposta IS NULL AND feito_em IS NULL;
  RETURN toada.teste_campo(p_pessoa);
END
$fn$;
COMMENT ON FUNCTION toada.responder_teste_campo(uuid, jsonb) IS 'Workflow 44 (POST /treino/teste-campo/responder): aceita ou recusa a oferta única (a resposta não muda depois).';

-- O nível de corrida pelos 12 minutos; quem precisou caminhar fica no máximo em voltando. Os cortes são os da tabela
-- de Cooper (Cooper, K. H., 1968, JAMA 203: 201-204), por sexo e idade (DEC-239): abaixo do "fraco" (Poor), começando; até o "abaixo da média" (Below Average) ou caminhando, voltando; da média para cima, já
-- treina. De 18 a 19, a faixa de 20 a 29 (a tabela adulta começa aos 20). Sem o sexo (nao_dizer), os cortes dos
-- homens, os mais altos: na dúvida, o nível mais leve.
CREATE OR REPLACE FUNCTION toada.nivel_teste_campo(p_metros int, p_caminhou boolean, p_sexo text, p_idade int)
RETURNS text
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE WHEN p_metros < c.fraco THEN 'comecando'
              WHEN p_metros < c.media OR coalesce(p_caminhou, false) THEN 'voltando'
              ELSE 'ja_treina' END
    FROM (SELECT CASE WHEN f THEN (CASE WHEN p_idade < 30 THEN 1500 WHEN p_idade < 40 THEN 1400 WHEN p_idade < 50 THEN 1200 ELSE 1100 END)
                      ELSE (CASE WHEN p_idade < 30 THEN 1600 WHEN p_idade < 40 THEN 1500 WHEN p_idade < 50 THEN 1400 ELSE 1300 END) END AS fraco,
                 CASE WHEN f THEN (CASE WHEN p_idade < 30 THEN 1800 WHEN p_idade < 40 THEN 1700 WHEN p_idade < 50 THEN 1500 ELSE 1400 END)
                      ELSE (CASE WHEN p_idade < 30 THEN 2200 WHEN p_idade < 40 THEN 1900 WHEN p_idade < 50 THEN 1700 ELSE 1600 END) END AS media
            FROM (SELECT coalesce(p_sexo, '') = 'feminino' AS f) x) c;
$fn$;
COMMENT ON FUNCTION toada.nivel_teste_campo(integer, boolean, text, integer) IS 'O nível de corrida pelo teste de 12 minutos, pela tabela de Cooper (1968) por sexo e idade (DEC-239): abaixo do Poor, começando; abaixo do Average ou caminhou, voltando; senão, já treina. Homens 20-29: 1.600 e 2.200 m; mulheres 20-29: 1.500 e 1.800 m; mais velhos, cortes menores. Sem o sexo, os cortes dos homens.';

-- "Salvar" do resultado: { distancia_km, caminhou }. A experiência de corrida passa a ser a do teste (o plano se monta
-- de novo no próximo pedido, com o ciclo mantido).
CREATE OR REPLACE FUNCTION toada.registrar_teste_campo(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_m     int;
  v_cam   boolean;
  v_antes text;
  v_nivel text;
  v_t     toada.testes_campo;
BEGIN
  IF NOT toada.teste_campo_cabe(p_pessoa) THEN RETURN jsonb_build_object('ok', false, 'motivo', 'teste_nao_cabe'); END IF;
  SELECT * INTO v_t FROM toada.testes_campo WHERE pessoa_id = p_pessoa FOR UPDATE;
  IF v_t.feito_em IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'ja_feito'); END IF;
  IF v_t.resposta = 'recusado' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'recusado'); END IF;
  BEGIN
    v_m := round((p_dados ->> 'distancia_km')::numeric * 1000);
    v_cam := coalesce((p_dados ->> 'caminhou')::boolean, false);
  EXCEPTION WHEN invalid_text_representation OR numeric_value_out_of_range OR feature_not_supported THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido');
  END;
  IF v_m IS NULL OR v_m < 200 OR v_m > 5000 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'distancia_fora'); END IF;
  v_nivel := toada.nivel_teste_campo(v_m, v_cam,
                                     (SELECT sexo_calculo FROM toada.corpo WHERE pessoa_id = p_pessoa),
                                     (SELECT extract(year FROM age(toada.hoje_sp(), data_nascimento))::int FROM toada.pessoas WHERE id = p_pessoa));
  SELECT experiencia INTO v_antes FROM toada.experiencias WHERE pessoa_id = p_pessoa AND modalidade = 'corrida' FOR UPDATE;
  INSERT INTO toada.testes_campo (pessoa_id, resposta, respondido_em) VALUES (p_pessoa, 'aceito', now())
  ON CONFLICT (pessoa_id) DO NOTHING;
  UPDATE toada.testes_campo SET resposta = 'aceito', respondido_em = coalesce(respondido_em, now()), feito_em = now(),
         distancia_m = v_m, caminhou = v_cam, nivel = v_nivel, nivel_antes = v_antes
   WHERE pessoa_id = p_pessoa;
  IF v_antes IS NULL THEN
    -- Sem a experiência de corrida (não deveria acontecer: o teste só cabe com corrida), o nível não muda nada.
    NULL;
  ELSIF v_antes <> v_nivel THEN
    -- O gatilho do perfil guarda a experiência antiga no histórico (sql/007).
    UPDATE toada.experiencias SET experiencia = v_nivel, atualizada_em = now() WHERE pessoa_id = p_pessoa AND modalidade = 'corrida';
  END IF;
  RETURN jsonb_build_object('ok', true, 'distancia_m', v_m, 'nivel', v_nivel, 'nivel_antes', v_antes, 'mudou', v_antes IS NOT NULL AND v_antes <> v_nivel);
END
$fn$;
COMMENT ON FUNCTION toada.registrar_teste_campo(uuid, jsonb) IS 'Workflow 44 (POST /treino/teste-campo/resultado): o resultado dos 12 minutos (0,2 a 5 km); o nível sai da toada.nivel_teste_campo e vira a experiência de corrida (DEC-237). Uma vez só.';

-- ---------------------------------------------------------------------------------------------------------------
-- 6. Meus dados e apagar a saúde (LGPD): a semana leve e o teste de campo entram
-- ---------------------------------------------------------------------------------------------------------------
DO $do$
BEGIN
  IF to_regprocedure('toada.meus_dados_037(uuid)') IS NULL THEN
    ALTER FUNCTION toada.meus_dados(uuid) RENAME TO meus_dados_037;
  END IF;
  IF to_regprocedure('toada.apagar_perfil_037(uuid, text)') IS NULL THEN
    ALTER FUNCTION toada.apagar_perfil(uuid, text) RENAME TO apagar_perfil_037;
  END IF;
END
$do$;

CREATE OR REPLACE FUNCTION toada.meus_dados(p_pessoa uuid)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT r || jsonb_build_object('treino', coalesce(r -> 'treino', '{}'::jsonb) || jsonb_build_object(
    'semanas_leves', coalesce((SELECT jsonb_agg(jsonb_build_object('semana', s.semana, 'motivos', s.motivos, 'estado', s.estado,
                                                                    'criada_em', s.criada_em, 'respondida_em', s.respondida_em) ORDER BY s.semana)
                                 FROM toada.semanas_leves s WHERE s.pessoa_id = p_pessoa), '[]'::jsonb),
    'teste_campo', (SELECT jsonb_build_object('oferecido_em', t.oferecido_em, 'resposta', t.resposta, 'respondido_em', t.respondido_em,
                                              'feito_em', t.feito_em, 'distancia_m', t.distancia_m, 'caminhou', t.caminhou,
                                              'nivel', t.nivel, 'nivel_antes', t.nivel_antes)
                      FROM toada.testes_campo t WHERE t.pessoa_id = p_pessoa)))
    FROM (SELECT toada.meus_dados_037(p_pessoa) AS r) x;
$fn$;
COMMENT ON FUNCTION toada.meus_dados(uuid) IS 'O "Baixar meus dados" (LGPD, art. 18): o do sql/037 (toada.meus_dados_037) com a semana leve e o teste de campo no bloco treino (sql/038).';

CREATE OR REPLACE FUNCTION toada.apagar_perfil(p_pessoa uuid, p_o_que text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_n int := 0;
  v_k int;
  v_r jsonb;
BEGIN
  IF p_o_que IN ('saude', 'tudo') THEN
    DELETE FROM toada.semanas_leves WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
    DELETE FROM toada.testes_campo WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
  END IF;
  v_r := toada.apagar_perfil_037(p_pessoa, p_o_que);
  IF coalesce((v_r ->> 'ok')::boolean, false) AND v_n > 0 THEN
    v_r := jsonb_set(v_r, '{apagados}', to_jsonb(coalesce((v_r ->> 'apagados')::int, 0) + v_n));
  END IF;
  RETURN v_r;
END
$fn$;
COMMENT ON FUNCTION toada.apagar_perfil(uuid, text) IS 'Workflow 11: o do sql/037 (toada.apagar_perfil_037); "saude" e "tudo" levam também a semana leve e o teste de campo (sql/038).';

REVOKE ALL ON TABLE toada.semanas_leves, toada.testes_campo FROM PUBLIC;
REVOKE ALL ON FUNCTION toada.hoje_sp(), toada.grupos_musculo(text[]), toada.faixa_series_semana(text, text),
  toada.sinais_deload(uuid), toada.plano_atual(uuid), toada.semana_leve(uuid, date), toada.proxima_semana_leve(uuid),
  toada.fase_treino(uuid), toada.responder_semana_leve(uuid, jsonb), toada.treino_semana(uuid), toada.treino_hoje(uuid, jsonb),
  toada.comecar_treino(uuid, jsonb), toada.registrar_serie(uuid, jsonb), toada.trocas_exercicio(uuid, text), toada.teste_campo_cabe(uuid), toada.teste_campo_oferta(uuid), toada.teste_campo(uuid),
  toada.responder_teste_campo(uuid, jsonb), toada.nivel_teste_campo(integer, boolean, text, integer), toada.registrar_teste_campo(uuid, jsonb),
  toada.meus_dados(uuid), toada.apagar_perfil(uuid, text) FROM PUBLIC;
