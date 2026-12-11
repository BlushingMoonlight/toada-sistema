-- sql/050_relogios_avisos.sql — O que o relógio pede à pessoa no Hoje: o padrão de risco (peça 17 de motor.md, DEC-082)
-- e a pergunta da Dani quando o treino da Polar cruza pouco com o que ela registrou (peça 15, item 2; DEC-303).
--
-- O que é: a tabela padroes_risco_relogio (dados.md: padrao_risco_relogio), a regra fixa da FC de repouso alta (a única
--   dos três padrões com dado hoje: a SpO2 e o ritmo irregular esperam os dados sem webhook e um relógio que indique o
--   ritmo), o que espera a pessoa (toada.relogio_hoje, com o texto fixo da faixa) e a resposta dela
--   (toada.relogio_responder).
-- Quem usa: o gatilho dos dados do dia (o 45 grava a recuperação da noite); o workflow 47 (/relogio/avisos e
--   /relogio/avisos/responder); o Hoje (toada.hoje, da sessão A) pode juntar a toada.relogio_hoje logo depois do alerta
--   de segurança, como o sql/025 já reserva.
-- Pode rodar de novo: sim (IF NOT EXISTS, CREATE OR REPLACE, DROP TRIGGER IF EXISTS). Substitui a
--   toada.relogio_apagar_importados do sql/049 (os padrões de risco também saem no "apagar").
-- Esquema: toada. Dono: toada_n8n. Dado de saúde (LGPD, art. 11). Nunca é diagnóstico (DEC-082); nada daqui vai à IA.
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. A tabela
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.padroes_risco_relogio (
  id            bigserial PRIMARY KEY,
  pessoa_id     uuid NOT NULL REFERENCES toada.pessoas(id) ON DELETE CASCADE,
  padrao        text NOT NULL CHECK (padrao IN ('fc_repouso_alta', 'spo2_baixa', 'ritmo_irregular')),
  fonte         text NOT NULL DEFAULT 'polar' CHECK (fonte IN ('polar')),
  dia           date NOT NULL,
  dados         jsonb NOT NULL DEFAULT '{}'::jsonb,
  criado_em     timestamptz NOT NULL DEFAULT now(),
  resposta      text CHECK (resposta IN ('entendi', 'ja_falei', 'mais_leve')),
  respondido_em timestamptz
);
COMMENT ON TABLE  toada.padroes_risco_relogio IS 'padrao_risco_relogio (dados.md, DEC-082): quando a regra fixa acha um padrão de risco nos dados do relógio. Nunca é diagnóstico; vira a mensagem fixa de ia.md, seção 9, indicando o médico, sem alarme. Apaga em cascata com a conta.';
COMMENT ON COLUMN toada.padroes_risco_relogio.pessoa_id IS 'A pessoa.';
COMMENT ON COLUMN toada.padroes_risco_relogio.padrao IS 'fc_repouso_alta (ia.md 9.10), spo2_baixa (9.9) ou ritmo_irregular (9.11).';
COMMENT ON COLUMN toada.padroes_risco_relogio.fonte IS 'O relógio de onde vieram os números (DEC-085); o "apagar" do Desconectar apaga os dele.';
COMMENT ON COLUMN toada.padroes_risco_relogio.dia IS 'A última noite (ou o último teste) que fechou o padrão, no dia de Brasília.';
COMMENT ON COLUMN toada.padroes_risco_relogio.dados IS 'Os números que dispararam (a linha de base e as noites), para a revisão médica do protocolo (DEC-058). Fonte: Polar.';
COMMENT ON COLUMN toada.padroes_risco_relogio.criado_em IS 'Quando a regra achou.';
COMMENT ON COLUMN toada.padroes_risco_relogio.resposta IS 'O toque da pessoa: entendi, ja_falei ("Já falei com um médico") ou mais_leve ("Deixar o treino de hoje mais leve"). Vazio: ainda espera no Hoje.';
COMMENT ON COLUMN toada.padroes_risco_relogio.respondido_em IS 'Quando ela respondeu.';
CREATE INDEX IF NOT EXISTS padroes_risco_relogio_pessoa ON toada.padroes_risco_relogio (pessoa_id, criado_em DESC);
-- A mesma noite nunca grava o mesmo padrão duas vezes (duas entregas do 45 ao mesmo tempo).
CREATE UNIQUE INDEX IF NOT EXISTS padroes_risco_relogio_dia ON toada.padroes_risco_relogio (pessoa_id, padrao, dia);

ALTER TABLE toada.treinos_importados ADD COLUMN IF NOT EXISTS duvida_resposta text CHECK (duvida_resposta IN ('mesmo', 'outro'));
COMMENT ON COLUMN toada.treinos_importados.duvida_resposta IS 'Na dúvida (cruzam de 20% até a metade), o que a pessoa respondeu à Dani: mesmo (junta) ou outro (vira uma atividade da Polar). DEC-303.';

-- ---------------------------------------------------------------------------------------------------------------
-- 2. A regra fixa da FC de repouso alta (peça 17; números do protocolo, para a revisão médica)
-- ---------------------------------------------------------------------------------------------------------------
-- A FC de repouso da noite é a FC média da Nightly Recharge (heart_rate_avg). Dispara quando as 3 últimas noites,
-- seguidas, estão 10 bpm ou mais acima da linha de base (a mediana das 4 semanas anteriores, com pelo menos 14 noites).
-- No máximo uma vez a cada 14 dias, salvo se piorar (5 bpm a mais do que da última vez).
CREATE OR REPLACE FUNCTION toada.relogio_conferir_fc_repouso(p_pessoa uuid)
RETURNS text
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_ult    date;
  v_noites numeric[];
  v_base   numeric;
  v_n      integer;
  v_min    numeric;
  v_antes  toada.padroes_risco_relogio;
BEGIN
  IF NOT toada.relogio_consentido(p_pessoa) THEN RETURN 'sem_consentimento'; END IF;
  -- O mesmo bloqueio por pessoa do sql/049: duas noites que chegam juntas passam uma depois da outra.
  PERFORM 1 FROM toada.pessoas WHERE id = p_pessoa FOR NO KEY UPDATE;
  SELECT max(d.dia) INTO v_ult FROM toada.dados_dia_relogio d WHERE d.pessoa_id = p_pessoa AND d.tipo = 'recuperacao';
  IF v_ult IS NULL THEN RETURN 'sem_dado'; END IF;
  -- Uma noite antiga que chegou agora (a conferência do 49 buscou o que faltava) não vira aviso de hoje.
  IF v_ult < (now() AT TIME ZONE 'America/Sao_Paulo')::date - 2 THEN RETURN 'antigo'; END IF;
  SELECT array_agg(x.fc ORDER BY x.dia) INTO v_noites
    FROM (SELECT d.dia, (d.dados ->> 'heart_rate_avg')::numeric AS fc FROM toada.dados_dia_relogio d
           WHERE d.pessoa_id = p_pessoa AND d.tipo = 'recuperacao' AND d.dia BETWEEN v_ult - 2 AND v_ult
             AND d.dados ->> 'heart_rate_avg' ~ '^\d{2,3}(\.\d+)?$') x;
  IF coalesce(array_length(v_noites, 1), 0) < 3 THEN RETURN 'poucas_noites'; END IF;
  SELECT percentile_cont(0.5) WITHIN GROUP (ORDER BY (d.dados ->> 'heart_rate_avg')::numeric), count(*)
    INTO v_base, v_n
    FROM toada.dados_dia_relogio d
   WHERE d.pessoa_id = p_pessoa AND d.tipo = 'recuperacao' AND d.dia BETWEEN v_ult - 30 AND v_ult - 3
     AND d.dados ->> 'heart_rate_avg' ~ '^\d{2,3}(\.\d+)?$';
  IF v_n < 14 THEN RETURN 'pouca_base'; END IF;
  SELECT min(f) INTO v_min FROM unnest(v_noites) f;
  IF v_min < v_base + 10 THEN RETURN 'normal'; END IF;
  SELECT * INTO v_antes FROM toada.padroes_risco_relogio p
   WHERE p.pessoa_id = p_pessoa AND p.padrao = 'fc_repouso_alta' AND p.criado_em > now() - interval '14 days'
   ORDER BY p.criado_em DESC LIMIT 1;
  IF v_antes.id IS NOT NULL AND (v_antes.dia = v_ult OR v_min - v_base < coalesce((v_antes.dados ->> 'acima_min')::numeric, 0) + 5) THEN
    RETURN 'ja_avisado';
  END IF;
  INSERT INTO toada.padroes_risco_relogio (pessoa_id, padrao, dia, dados)
  VALUES (p_pessoa, 'fc_repouso_alta', v_ult, jsonb_build_object('linha_base', round(v_base, 1), 'noites_base', v_n,
          'noites', to_jsonb(v_noites), 'acima_min', round(v_min - v_base, 1), 'fonte', 'polar', 'protocolo', 'rascunho'))
  ON CONFLICT (pessoa_id, padrao, dia) DO NOTHING;
  RETURN 'disparou';
END
$fn$;
COMMENT ON FUNCTION toada.relogio_conferir_fc_repouso(uuid) IS 'Peça 17 (DEC-082, DEC-303): a FC de repouso da noite (Nightly Recharge da Polar) 10 bpm ou mais acima da mediana das 4 semanas anteriores (pelo menos 14 noites) por 3 noites seguidas grava um padrão; no máximo uma vez a cada 14 dias, salvo se piorar 5 bpm. Os números são do rascunho do protocolo, para a revisão médica.';

CREATE OR REPLACE FUNCTION toada.relogio_dia_chegou()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
BEGIN
  IF NEW.tipo = 'recuperacao' THEN
    BEGIN
      PERFORM toada.relogio_conferir_fc_repouso(NEW.pessoa_id);
    EXCEPTION WHEN OTHERS THEN
      PERFORM toada.registrar_falha('sql/050', 'relogio_conferir_fc_repouso', 'erro_do_banco:' || SQLSTATE);
    END;
  END IF;
  RETURN NULL;
END
$fn$;
DROP TRIGGER IF EXISTS relogio_dia_chegou ON toada.dados_dia_relogio;
CREATE TRIGGER relogio_dia_chegou AFTER INSERT OR UPDATE ON toada.dados_dia_relogio
  FOR EACH ROW EXECUTE FUNCTION toada.relogio_dia_chegou();
COMMENT ON FUNCTION toada.relogio_dia_chegou() IS 'Gatilho: a recuperação da noite que o 45 gravou passa pela regra da FC de repouso alta (DEC-303). Uma falha vai ao administrador, sem dado, e não perde o dado do dia.';

-- ---------------------------------------------------------------------------------------------------------------
-- 3. O que espera a pessoa
-- ---------------------------------------------------------------------------------------------------------------
-- O padrão de risco ainda sem resposta (até 14 dias), com o texto fixo da faixa, e as dúvidas da regra que junta (até
-- 7 dias), cada uma com a pergunta da Dani. Na ordem do Hoje: o padrão primeiro (logo depois do alerta de segurança).
CREATE OR REPLACE FUNCTION toada.relogio_hoje(p_pessoa uuid, p_faixa text)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE WHEN NOT toada.relogio_consentido(p_pessoa) THEN '[]'::jsonb ELSE coalesce((
    SELECT jsonb_agg(x.item ORDER BY x.ordem, x.quando DESC) FROM (
      SELECT 1 AS ordem, p.criado_em AS quando,
             jsonb_build_object('tipo', 'padrao_risco_relogio', 'id', p.id, 'padrao', p.padrao, 'fonte', 'Polar',
               'chave_texto', t ->> 'chave', 'versao', t -> 'versao', 'texto', t ->> 'texto', 'rascunho', t -> 'rascunho',
               'acoes', CASE WHEN p.padrao = 'fc_repouso_alta'
                             THEN jsonb_build_array(jsonb_build_object('resposta', 'entendi', 'rotulo', 'Entendi'),
                                                    jsonb_build_object('resposta', 'mais_leve', 'rotulo', 'Deixar o treino de hoje mais leve'))
                             ELSE jsonb_build_array(jsonb_build_object('resposta', 'entendi', 'rotulo', 'Entendi'),
                                                    jsonb_build_object('resposta', 'ja_falei', 'rotulo', 'Já falei com um médico')) END) AS item
        FROM (SELECT DISTINCT ON (q.padrao) q.* FROM toada.padroes_risco_relogio q
               WHERE q.pessoa_id = p_pessoa AND q.criado_em > now() - interval '14 days'
               ORDER BY q.padrao, q.criado_em DESC, q.id DESC) p
        LEFT JOIN LATERAL (SELECT toada.texto_fixo(CASE p.padrao WHEN 'spo2_baixa' THEN 'ia.9_9' WHEN 'fc_repouso_alta' THEN 'ia.9_10'
                                                                 ELSE 'ia.9_11' END, p_faixa) AS t) tx ON true
       WHERE p.resposta IS NULL
      UNION ALL
      SELECT 2, t.recebido_em,
             jsonb_build_object('tipo', 'duvida_relogio', 'id', t.id, 'fonte', 'Polar', 'atividade_id', a.id,
               'texto', 'A ' || CASE toada.relogio_modalidade(t.esporte, t.esporte_detalhe) WHEN 'corrida' THEN 'corrida' WHEN 'caminhada' THEN 'caminhada'
                                                  WHEN 'bike' THEN 'pedalada' ELSE 'atividade' END
                        || ' das ' || to_char(t.inicio AT TIME ZONE 'America/Sao_Paulo', 'HH24"h"MI')
                        || ' que chegou da Polar é a mesma que você registrou às '
                        || to_char(a.iniciada_em AT TIME ZONE 'America/Sao_Paulo', 'HH24"h"MI') || '?',
               'acoes', jsonb_build_array(jsonb_build_object('resposta', 'mesmo', 'rotulo', 'É a mesma'),
                                          jsonb_build_object('resposta', 'outro', 'rotulo', 'São duas'))) AS item
        FROM toada.treinos_importados t
        JOIN toada.atividades a ON a.id = t.atividade_id
       WHERE t.pessoa_id = p_pessoa AND t.juntado = 'duvida' AND t.duvida_resposta IS NULL
         AND t.recebido_em > now() - interval '7 days'
    ) x), '[]'::jsonb) END;
$fn$;
COMMENT ON FUNCTION toada.relogio_hoje(uuid, text) IS 'Workflow 47 (/relogio/avisos) e o Hoje: o padrão de risco do relógio sem resposta (o texto fixo da faixa, 14_17 ou adulto, de ia.md 9.9 a 9.11) e as dúvidas da regra que junta, com a pergunta da Dani (DEC-082, DEC-303). Sem o consentimento da Polar, nada.';

-- A resposta da pessoa. { tipo: padrao_risco_relogio | duvida_relogio, id, resposta }.
CREATE OR REPLACE FUNCTION toada.relogio_responder(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_tipo text := p_dados ->> 'tipo';
  v_resp text := p_dados ->> 'resposta';
  v_id   bigint;
  t      toada.treinos_importados;
  v_mod  text;
  v_aid  uuid;
BEGIN
  IF jsonb_typeof(p_dados) IS DISTINCT FROM 'object' OR coalesce(p_dados ->> 'id', '') !~ '^\d{1,18}$' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'pedido_invalido');
  END IF;
  v_id := (p_dados ->> 'id')::bigint;
  IF NOT EXISTS (SELECT 1 FROM toada.pessoas p WHERE p.id = p_pessoa AND p.estado <> 'excluindo') THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sem_conta');
  END IF;
  IF v_tipo = 'padrao_risco_relogio' THEN
    IF v_resp NOT IN ('entendi', 'ja_falei', 'mais_leve') THEN RETURN jsonb_build_object('ok', false, 'motivo', 'pedido_invalido'); END IF;
    UPDATE toada.padroes_risco_relogio SET resposta = v_resp, respondido_em = now()
     WHERE id = v_id AND pessoa_id = p_pessoa AND resposta IS NULL;
    IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'motivo', 'nao_encontrado'); END IF;
    RETURN jsonb_build_object('ok', true);
  ELSIF v_tipo = 'duvida_relogio' THEN
    IF v_resp NOT IN ('mesmo', 'outro') THEN RETURN jsonb_build_object('ok', false, 'motivo', 'pedido_invalido'); END IF;
    PERFORM 1 FROM toada.pessoas WHERE id = p_pessoa FOR NO KEY UPDATE;
    SELECT * INTO t FROM toada.treinos_importados WHERE id = v_id AND pessoa_id = p_pessoa AND juntado = 'duvida' AND duvida_resposta IS NULL;
    IF t.id IS NULL OR t.atividade_id IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'nao_encontrado'); END IF;
    IF NOT toada.relogio_consentido(p_pessoa) THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_consentimento'); END IF;
    IF v_resp = 'mesmo' AND NOT EXISTS (SELECT 1 FROM toada.treinos_importados o WHERE o.atividade_id = t.atividade_id AND o.juntado IN ('nova', 'juntou')) THEN
      -- É o mesmo: junta como na regra (o relógio vale para o que mede; a pessoa, para o que diz).
      UPDATE toada.treinos_importados
         SET juntado = 'juntou', duvida_resposta = 'mesmo',
             antes = (SELECT jsonb_build_object('iniciada_em', a.iniciada_em, 'dia', a.dia, 'duracao_min', a.duracao_min,
                        'distancia_km', a.distancia_km, 'fc_media', a.fc_media, 'met', a.met, 'gasto_toada', a.gasto_toada,
                        'peso_usado_kg', a.peso_usado_kg) FROM toada.atividades a WHERE a.id = t.atividade_id)
       WHERE id = t.id;
      PERFORM toada.relogio_por_na_atividade(t.atividade_id, t.id);
      RETURN jsonb_build_object('ok', true, 'juntado', 'juntou');
    END IF;
    -- São dois (ou a atividade já tem outro treino do relógio): vira uma atividade da Polar.
    v_mod := toada.relogio_modalidade(t.esporte, t.esporte_detalhe);
    INSERT INTO toada.atividades (pessoa_id, id_local, modalidade, tipo, iniciada_em, dia, duracao_min, fonte)
    VALUES (t.pessoa_id, 'polar-t' || t.id, v_mod, CASE WHEN v_mod = 'bike' THEN toada.relogio_tipo_bike(t.esporte_detalhe) END,
            t.inicio, (t.inicio AT TIME ZONE 'America/Sao_Paulo')::date, round(t.duracao_s / 60.0, 1), 'polar')
    ON CONFLICT (pessoa_id, id_local) DO NOTHING
    RETURNING id INTO v_aid;
    IF v_aid IS NULL THEN
      SELECT id INTO v_aid FROM toada.atividades WHERE pessoa_id = t.pessoa_id AND id_local = 'polar-t' || t.id AND fonte = 'polar';
      IF v_aid IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'erro'); END IF;
    END IF;
    UPDATE toada.treinos_importados SET juntado = 'nova', atividade_id = v_aid, duvida_resposta = v_resp WHERE id = t.id;
    PERFORM toada.relogio_por_na_atividade(v_aid, t.id);
    -- "É a mesma", mas a atividade já tem outro treino da Polar: contam os dois trechos do relógio, e a resposta diz por quê.
    RETURN jsonb_build_object('ok', true, 'juntado', 'nova') || CASE WHEN v_resp = 'mesmo' THEN jsonb_build_object('motivo', 'ja_tinha_outro_treino') ELSE '{}'::jsonb END;
  END IF;
  RETURN jsonb_build_object('ok', false, 'motivo', 'pedido_invalido');
END
$fn$;
COMMENT ON FUNCTION toada.relogio_responder(uuid, jsonb) IS 'Workflow 47 (/relogio/avisos/responder): a resposta ao padrão de risco (Entendi, Já falei com um médico, Deixar o treino de hoje mais leve) ou à pergunta da dúvida (É a mesma: junta; São duas: vira uma atividade da Polar). Só o que é da pessoa da sessão (DEC-303).';

-- ---------------------------------------------------------------------------------------------------------------
-- 4. O "apagar" do Desconectar (substitui o do sql/049): o mesmo, e saem também os padrões de risco da Polar.
-- ---------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION toada.relogio_apagar_importados(p_pessoa uuid, p_fabricante text)
RETURNS integer
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  n integer; m integer; k integer; q integer;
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
  -- Os padrões de risco que os números dela dispararam também saem (DEC-303).
  DELETE FROM toada.padroes_risco_relogio p WHERE p.pessoa_id = p_pessoa AND p.fonte = p_fabricante;
  GET DIAGNOSTICS q = ROW_COUNT;
  RETURN n + m + k + q;
END
$fn$;
COMMENT ON FUNCTION toada.relogio_apagar_importados(uuid, text) IS 'O "apagar" do Desconectar (DEC-086): apaga os treinos, as amostras, a rota, os dados do dia, os padrões de risco e as atividades que vieram da Polar; a atividade que a pessoa registrou e que a Polar completou volta aos números dela (DEC-302, DEC-303).';

REVOKE ALL ON FUNCTION toada.relogio_conferir_fc_repouso(uuid), toada.relogio_dia_chegou(), toada.relogio_hoje(uuid, text),
  toada.relogio_responder(uuid, jsonb), toada.relogio_apagar_importados(uuid, text) FROM PUBLIC;
