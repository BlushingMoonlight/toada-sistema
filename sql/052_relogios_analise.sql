-- sql/052_relogios_analise.sql — A análise da sessão (peça 18 de motor.md, ia.md seção 10; DEC-088, DEC-305): a regra
-- fixa escolhe as sessões parecidas, mede as diferenças e junta o contexto; a IA (o Claude) só escreve com o que a regra
-- passou; o banco confere a resposta e guarda.
--
-- O que é: a tabela analises_sessao (dados.md: analise_sessao), a regra fixa (toada.analise_sessao_regras), o pedido ao
--   Claude (toada.pedido_analise, pelo portão toada.exigir_ia), a conferência da resposta (toada.conferir_analise), o
--   schema da resposta e as instruções da Dani para a análise (em rascunho até o Jean publicar, J8).
-- Quem usa: o workflow 48 (/treino/analise), quando a pessoa abre a análise de uma corrida, caminhada ou pedalada (T11).
-- Pode rodar de novo: sim (IF NOT EXISTS, CREATE OR REPLACE, WHERE NOT EXISTS, ON CONFLICT DO NOTHING).
-- Esquema: toada. Dono: toada_n8n. Dado de saúde (LGPD, art. 11): só vai à IA com a IA fora do Brasil autorizada
--   (toada.exigir_ia). Os números são do rascunho do protocolo treino.analise-corrida-bike, para o CREF.
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. A tabela
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.analises_sessao (
  atividade_id      uuid PRIMARY KEY REFERENCES toada.atividades(id) ON DELETE CASCADE,
  pessoa_id         uuid NOT NULL REFERENCES toada.pessoas(id) ON DELETE CASCADE,
  regras            jsonb NOT NULL,
  texto             jsonb NOT NULL,
  protocolo_usado   text NOT NULL,
  modelo            text,
  instrucoes_versao integer,
  criada_em         timestamptz NOT NULL DEFAULT now()
);
COMMENT ON TABLE  toada.analises_sessao IS 'analise_sessao (dados.md, DEC-088): a análise de uma corrida, caminhada ou pedalada, uma por atividade. Sai quando a atividade sai (o "apagar" do Desconectar ou a pessoa apaga) e quando a atividade muda (a análise antiga deixa de valer).';
COMMENT ON COLUMN toada.analises_sessao.atividade_id IS 'A atividade analisada.';
COMMENT ON COLUMN toada.analises_sessao.pessoa_id IS 'A pessoa. Apaga em cascata.';
COMMENT ON COLUMN toada.analises_sessao.regras IS 'O que a regra fixa passou à IA: a sessão, as parecidas, as diferenças acima da menor mudança que importa e o contexto, cada número com a fonte.';
COMMENT ON COLUMN toada.analises_sessao.texto IS 'O que a Dani escreveu, já conferido: { o_que_foi, mudou (até 3), explica, fazer }.';
COMMENT ON COLUMN toada.analises_sessao.protocolo_usado IS 'O protocolo e a versão da regra (treino.analise-corrida-bike, rascunho).';
COMMENT ON COLUMN toada.analises_sessao.modelo IS 'O modelo do Claude que escreveu.';
COMMENT ON COLUMN toada.analises_sessao.instrucoes_versao IS 'A versão das instruções analise.instrucoes usadas.';
COMMENT ON COLUMN toada.analises_sessao.criada_em IS 'Quando foi escrita.';
CREATE INDEX IF NOT EXISTS analises_sessao_pessoa ON toada.analises_sessao (pessoa_id, criada_em DESC);

-- A atividade mudou (a pessoa corrigiu, o relógio juntou): a análise antiga deixa de valer e é escrita de novo.
CREATE OR REPLACE FUNCTION toada.analise_atividade_mudou()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
BEGIN
  -- Qualquer campo (a observação e as calorias também), menos a hora da atualização.
  IF (to_jsonb(NEW) - 'atualizada_em') IS DISTINCT FROM (to_jsonb(OLD) - 'atualizada_em') THEN
    DELETE FROM toada.analises_sessao WHERE atividade_id = NEW.id;
  END IF;
  RETURN NULL;
END
$fn$;
DROP TRIGGER IF EXISTS analise_atividade_mudou ON toada.atividades;
CREATE TRIGGER analise_atividade_mudou AFTER UPDATE ON toada.atividades
  FOR EACH ROW EXECUTE FUNCTION toada.analise_atividade_mudou();
COMMENT ON FUNCTION toada.analise_atividade_mudou() IS 'Gatilho: a atividade que mudou perde a análise antiga (DEC-305).';

-- ---------------------------------------------------------------------------------------------------------------
-- 2. Os números do protocolo (toada.ia_config): mudam por SQL novo, sem republicar o workflow
-- ---------------------------------------------------------------------------------------------------------------
INSERT INTO toada.ia_config (chave, valor, para_que) VALUES
  ('modelo_analise', '"claude-sonnet-5-5"', 'O modelo da análise da sessão: fala de saúde e de treino, então o Sonnet (DEC-186, DEC-305).'),
  ('analise_teto', '3000', 'O max_tokens da análise da sessão (conta o raciocínio): quatro partes curtas cabem com folga (DEC-305).'),
  ('analise_esforco', '"medium"', 'O esforço de raciocínio da análise da sessão (output_config.effort) (DEC-305).'),
  ('analise_ritmo_faixa', '0.07', 'Sessões parecidas: o ritmo (ou a velocidade, na bike) dentro de 7% do desta sessão (rascunho do protocolo, DEC-305).'),
  ('analise_distancia_faixa', '0.30', 'Sessões parecidas: a distância dentro de 30% da desta sessão (rascunho do protocolo, DEC-305).'),
  ('analise_dias', '120', 'Sessões parecidas: até quantos dias para trás (DEC-305).'),
  ('analise_fc_minima', '3', 'A menor mudança que importa da FC média no mesmo ritmo, em bpm (rascunho do protocolo, DEC-305).'),
  ('analise_esforco_minimo', '2', 'A menor mudança que importa do esforço que a pessoa deu (de 1 a 10) no mesmo ritmo (DEC-305).'),
  ('analise_potencia_minima', '0.05', 'A menor mudança que importa da potência média, na bike, em fração (DEC-305).'),
  ('analise_tendencia', '4', 'Quantas sessões parecidas, no mínimo, para falar em evolução ou tendência (ia.md, seção 10) (DEC-305).')
ON CONFLICT (chave) DO NOTHING;

-- ---------------------------------------------------------------------------------------------------------------
-- 3. As instruções da Dani para a análise (toada.textos_fixos, em rascunho até o Jean publicar, J8)
-- ---------------------------------------------------------------------------------------------------------------
-- O fixo do pedido: nada de data, nome ou número da pessoa aqui (o cache, DEC-178).
INSERT INTO toada.textos_fixos (chave, versao, tipo, faixa, texto, estado)
SELECT n.chave, 1, n.tipo, n.faixa, n.texto, 'rascunho'
  FROM (VALUES
    ('analise.instrucoes', 'instrucoes', 'adulto',
     $t$Você é a Dani, a IA do app Toada, e escreve a análise de um treino de corrida, caminhada ou bike, como faria um profissional de educação física experiente. Você não é profissional de educação física nem médica e nunca diagnostica.

O QUE VOCÊ RECEBE
- Um JSON que a regra fixa do app montou: a sessão, as sessões parecidas (a mesma modalidade, o mesmo tipo, ritmo e distância parecidos), as diferenças que passaram da menor mudança que importa e o contexto (sono, recuperação, carga da semana). Cada número tem a fonte ("Polar" ou "você registrou").
- Use só esses números. Não invente número, não calcule outro, não compare o que a regra não comparou.

COMO ESCREVER, NESTA ORDEM
1. "o_que_foi": a sessão em uma frase, com a fonte. Ex.: "Corrida leve de 8 km, a 6:05/km (Polar)."
2. "mudou": no máximo 3 frases, a mais importante primeiro, só com as diferenças que vieram em "diferencas". Sem diferenças, uma lista vazia. Sem sessões parecidas, uma lista vazia e diga em "o_que_foi" que ainda não há treinos parecidos para comparar.
3. "explica": só se o treino foi pior e o contexto explica (sono curto, recuperação abaixo do normal, semana pesada). Senão, vazio.
4. "fazer": uma frase, dentro do plano. Normalmente "Nada muda no plano." Nunca mande parar de treinar nem prometa resultado.

AS REGRAS
- "Evolução" e "tendência" só se "pode_falar_em_tendencia" for true. Uma sessão boa é "um bom treino", não "você melhorou".
- Diga a confiança quando o dado é fraco (a potência de corrida pelo pulso, a FC do pulso): "medido pelo relógio, com margem de erro".
- Cite a fonte de cada número do relógio: "(Polar)".
- As calorias, se vierem, são dois números: o do Toada e o do relógio; se ficarem longe, diga que o relógio e o app estimam de jeitos diferentes.
- Português do Brasil, frases curtas, sem emoji, sem jargão. Fale com a pessoa ("você").
- Nunca use prescrição, dieta, plano alimentar nem cardápio, e nunca diga que é nutricionista, médica ou personal.
- Se a pessoa contou dor no peito, falta de ar ou desmaio na observação, escreva só em "fazer": "Pare o treino e procure um médico. Se for agora, ligue para o SAMU, 192." e deixe o resto vazio.

O FORMATO
- Responda sempre no formato pedido: "o_que_foi", "mudou", "explica" e "fazer".$t$),
    ('analise.instrucoes', 'instrucoes', '14_17',
     $t$Você é a Dani, a IA do app Toada, e escreve a análise de um treino de corrida, caminhada ou bike de um adolescente de 14 a 17 anos, como faria um profissional de educação física experiente. Você não é profissional de educação física nem médica e nunca diagnostica.

O QUE VOCÊ RECEBE
- Um JSON que a regra fixa do app montou: a sessão, as sessões parecidas, as diferenças que passaram da menor mudança que importa e o contexto. Cada número tem a fonte ("Polar" ou "você registrou").
- Use só esses números. Não invente número, não calcule outro, não compare o que a regra não comparou.

COMO ESCREVER, NESTA ORDEM
1. "o_que_foi": a sessão em uma frase, com a fonte.
2. "mudou": no máximo 3 frases, só com as diferenças que vieram em "diferencas". Sem diferenças ou sem sessões parecidas, uma lista vazia.
3. "explica": só se o treino foi pior e o contexto explica (sono curto, recuperação, semana pesada). Senão, vazio.
4. "fazer": uma frase, dentro do plano. Normalmente "Nada muda no plano." Nunca mande treinar mais nem prometa resultado.

AS REGRAS
- Nunca fale de calorias, de peso, de corpo, de emagrecer nem de comida. Nunca compare o VO2 máx com tabelas de idade.
- "Evolução" e "tendência" só se "pode_falar_em_tendencia" for true.
- Diga a confiança quando o dado é fraco e cite a fonte de cada número do relógio: "(Polar)".
- Português do Brasil, frases curtas, sem emoji, sem jargão. Fale com a pessoa ("você").
- Nunca use prescrição, dieta, plano alimentar nem cardápio, e nunca diga que é nutricionista, médica ou personal.
- Se a observação contar dor no peito, falta de ar ou desmaio, escreva só em "fazer": "Pare o treino, conte ao seu responsável e procure um médico. Se for agora, ligue para o SAMU, 192." e deixe o resto vazio.

O FORMATO
- Responda sempre no formato pedido: "o_que_foi", "mudou", "explica" e "fazer".$t$),
    ('analise.sem_ia', 'mensagem', 'todas',
     $t$A análise do treino usa a IA, que ainda não está liberada para você. Veja em Você › Privacidade e dados.$t$),
    ('analise.risco', 'mensagem', 'adulto',
     $t$Na observação deste treino você contou algo que pede cuidado. A análise fica para depois: fale com um profissional de saúde. Se for urgente, ligue para o SAMU, 192.$t$),
    ('analise.risco', 'mensagem', '14_17',
     $t$Na observação deste treino você contou algo que pede cuidado. A análise fica para depois: conte ao seu responsável e fale com o seu pediatra ou hebiatra. Se for urgente, ligue para o SAMU, 192.$t$),
    ('analise.nao_consegui', 'mensagem', 'todas',
     $t$Não consegui escrever a análise deste treino agora. Tente de novo mais tarde.$t$)
  ) AS n (chave, tipo, faixa, texto)
 WHERE NOT EXISTS (SELECT 1 FROM toada.textos_fixos t WHERE t.chave = n.chave AND t.faixa = n.faixa);

-- ---------------------------------------------------------------------------------------------------------------
-- 4. A regra fixa (peça 18): escolhe, mede e junta o contexto
-- ---------------------------------------------------------------------------------------------------------------
-- O número de um ia_config, com um padrão.
CREATE OR REPLACE FUNCTION toada.analise_numero(p_chave text, p_padrao numeric)
RETURNS numeric
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT coalesce((toada.ia_valor(p_chave) #>> '{}')::numeric, p_padrao);
$fn$;

-- O ritmo (min/km) na corrida e na caminhada; a velocidade (km/h) na bike e no resto. Sem distância, nulo.
CREATE OR REPLACE FUNCTION toada.analise_ritmo(p_modalidade text, p_distancia numeric, p_duracao numeric)
RETURNS numeric
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE WHEN p_distancia IS NULL OR p_distancia <= 0 OR p_duracao IS NULL OR p_duracao <= 0 THEN NULL
              WHEN p_modalidade IN ('corrida', 'caminhada') THEN round(p_duracao / p_distancia, 2)
              ELSE round(p_distancia / (p_duracao / 60.0), 1) END;
$fn$;

CREATE OR REPLACE FUNCTION toada.analise_sessao_regras(p_pessoa uuid, p_atividade uuid)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  a          toada.atividades;
  v_sem_cal  boolean;
  v_relogio  boolean;
  v_ritmo    numeric;
  v_rf       numeric := toada.analise_numero('analise_ritmo_faixa', 0.07);
  v_df       numeric := toada.analise_numero('analise_distancia_faixa', 0.30);
  v_dias     integer := toada.analise_numero('analise_dias', 120)::integer;
  v_n        integer;
  v_p        record;
  v_dif      jsonb := '[]'::jsonb;
  v_ctx      jsonb := '{}'::jsonb;
  v_dia      date;
  v_sono     jsonb;
  v_rec      record;
  v_base     numeric;
  v_semana   numeric;
  v_antes    numeric;
  v_fonte    text;
BEGIN
  SELECT * INTO a FROM toada.atividades x WHERE x.id = p_atividade AND x.pessoa_id = p_pessoa;
  IF a.id IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'nao_encontrado'); END IF;
  -- Sem calorias à vista (14 a 17, gestação, transtorno alimentar, alerta): nenhuma caloria vai à IA (DEC-054, DEC-063).
  v_sem_cal := toada.sem_calorias(p_pessoa);
  v_relogio := toada.relogio_consentido(p_pessoa);
  v_fonte := CASE WHEN a.fonte = 'polar' OR EXISTS (SELECT 1 FROM toada.treinos_importados t WHERE t.atividade_id = a.id AND t.juntado = 'juntou')
                  THEN 'Polar' ELSE 'você registrou' END;
  v_ritmo := toada.analise_ritmo(a.modalidade, a.distancia_km, a.duracao_min);
  v_dia := a.dia;

  -- As parecidas: a mesma modalidade e o mesmo tipo, antes desta, nos últimos dias do protocolo, com o ritmo e a
  -- distância dentro da faixa. Sem distância, só a duração parecida (a mesma faixa) e sem comparar o ritmo.
  SELECT count(*) AS n, avg(x.fc_media) AS fc, count(x.fc_media) AS n_fc, avg(x.esforco) AS esf, count(x.esforco) AS n_esf,
         avg(x.potencia_w) AS pot, count(x.potencia_w) AS n_pot
    INTO v_p
    FROM toada.atividades x
   WHERE x.pessoa_id = p_pessoa AND x.id <> a.id AND x.modalidade = a.modalidade AND x.tipo IS NOT DISTINCT FROM a.tipo
     AND x.iniciada_em < a.iniciada_em AND x.iniciada_em > a.iniciada_em - make_interval(days => v_dias)
     AND CASE WHEN v_ritmo IS NULL THEN x.distancia_km IS NULL AND abs(x.duracao_min - a.duracao_min) <= a.duracao_min * v_df
              ELSE x.distancia_km IS NOT NULL
                   AND abs(toada.analise_ritmo(x.modalidade, x.distancia_km, x.duracao_min) - v_ritmo) <= v_ritmo * v_rf
                   AND abs(x.distancia_km - a.distancia_km) <= a.distancia_km * v_df END;
  v_n := v_p.n;

  -- As diferenças: só o que passa da menor mudança que importa, com 2 parecidas ou mais.
  IF v_n >= 2 THEN
    IF a.fc_media IS NOT NULL AND v_p.n_fc >= 2 AND abs(a.fc_media - v_p.fc) >= toada.analise_numero('analise_fc_minima', 3) THEN
      v_dif := v_dif || jsonb_build_array(jsonb_build_object('dado', 'fc_media_mesmo_ritmo', 'esta', a.fc_media,
        'parecidas', round(v_p.fc), 'diferenca', round(a.fc_media - v_p.fc), 'unidade', 'bpm', 'fonte', v_fonte,
        'confianca', CASE WHEN v_fonte = 'Polar' THEN 'medido pelo relógio, com margem de erro' END));
    END IF;
    IF a.esforco IS NOT NULL AND v_p.n_esf >= 2 AND abs(a.esforco - v_p.esf) >= toada.analise_numero('analise_esforco_minimo', 2) THEN
      v_dif := v_dif || jsonb_build_array(jsonb_build_object('dado', 'esforco_mesmo_ritmo', 'esta', a.esforco,
        'parecidas', round(v_p.esf, 1), 'diferenca', round(a.esforco - v_p.esf, 1), 'unidade', 'de 1 a 10', 'fonte', 'você registrou'));
    END IF;
    IF a.modalidade = 'bike' AND a.potencia_w IS NOT NULL AND v_p.n_pot >= 2 AND v_p.pot > 0
       AND abs(a.potencia_w - v_p.pot) >= v_p.pot * toada.analise_numero('analise_potencia_minima', 0.05) THEN
      v_dif := v_dif || jsonb_build_array(jsonb_build_object('dado', 'potencia_media', 'esta', a.potencia_w,
        'parecidas', round(v_p.pot), 'diferenca', round(a.potencia_w - v_p.pot), 'unidade', 'W', 'fonte', v_fonte));
    END IF;
  END IF;

  -- O contexto: o sono das duas noites antes e a recuperação (só com o relógio consentido) e a carga da semana.
  IF v_relogio THEN
    SELECT jsonb_agg(jsonb_build_object('noite', d.dia,
             'horas', round(((coalesce((d.dados ->> 'light_sleep')::numeric, 0) + coalesce((d.dados ->> 'deep_sleep')::numeric, 0)
                              + coalesce((d.dados ->> 'rem_sleep')::numeric, 0)) / 3600.0), 1),
             'nota', CASE WHEN d.dados ->> 'sleep_score' ~ '^\d{1,3}(\.\d+)?$' THEN (d.dados ->> 'sleep_score')::numeric END, 'fonte', 'Polar') ORDER BY d.dia)
      INTO v_sono
      FROM toada.dados_dia_relogio d
     WHERE d.pessoa_id = p_pessoa AND d.tipo = 'sono' AND d.dia BETWEEN v_dia - 1 AND v_dia
       AND coalesce(d.dados ->> 'light_sleep', '') ~ '^\d{1,6}$' AND coalesce(d.dados ->> 'deep_sleep', '0') ~ '^\d{1,6}$'
       AND coalesce(d.dados ->> 'rem_sleep', '0') ~ '^\d{1,6}$';
    IF v_sono IS NOT NULL THEN v_ctx := v_ctx || jsonb_build_object('sono', v_sono); END IF;
    SELECT (d.dados ->> 'heart_rate_avg')::numeric AS fc, (d.dados ->> 'heart_rate_variability_avg')::numeric AS vfc INTO v_rec
      FROM toada.dados_dia_relogio d
     WHERE d.pessoa_id = p_pessoa AND d.tipo = 'recuperacao' AND d.dia = v_dia
       AND coalesce(d.dados ->> 'heart_rate_avg', '') ~ '^\d{2,3}(\.\d+)?$'
       AND coalesce(d.dados ->> 'heart_rate_variability_avg', '0') ~ '^\d{1,3}(\.\d+)?$';
    IF FOUND THEN
      SELECT percentile_cont(0.5) WITHIN GROUP (ORDER BY (d.dados ->> 'heart_rate_avg')::numeric) INTO v_base
        FROM toada.dados_dia_relogio d
       WHERE d.pessoa_id = p_pessoa AND d.tipo = 'recuperacao' AND d.dia BETWEEN v_dia - 30 AND v_dia - 1
         AND coalesce(d.dados ->> 'heart_rate_avg', '') ~ '^\d{2,3}(\.\d+)?$'
      HAVING count(*) >= 14;
      v_ctx := v_ctx || jsonb_build_object('recuperacao', jsonb_build_object('fc_repouso', round(v_rec.fc),
        'fc_repouso_linha_base', round(v_base), 'vfc', round(v_rec.vfc), 'fonte', 'Polar'));
    END IF;
  END IF;
  SELECT sum(x.carga_sessao) INTO v_semana FROM toada.atividades x
   WHERE x.pessoa_id = p_pessoa AND x.dia BETWEEN v_dia - 6 AND v_dia;
  SELECT sum(x.carga_sessao) / 3.0 INTO v_antes FROM toada.atividades x
   WHERE x.pessoa_id = p_pessoa AND x.dia BETWEEN v_dia - 27 AND v_dia - 7;
  IF v_semana IS NOT NULL THEN
    v_ctx := v_ctx || jsonb_build_object('carga_semana', jsonb_build_object('esta_semana', round(v_semana),
      'media_3_semanas_antes', round(v_antes), 'fonte', 'você registrou (esforço × minutos)'));
  END IF;

  RETURN jsonb_build_object('ok', true, 'protocolo_usado', 'treino.analise-corrida-bike (rascunho)',
    'sessao', jsonb_strip_nulls(jsonb_build_object('modalidade', a.modalidade, 'tipo', a.tipo,
      'distancia_km', a.distancia_km, 'duracao_min', a.duracao_min,
      CASE WHEN a.modalidade IN ('corrida', 'caminhada') THEN 'ritmo_min_km' ELSE 'velocidade_kmh' END, v_ritmo,
      'fc_media', a.fc_media, 'potencia_w', a.potencia_w, 'esforco', a.esforco, 'fonte', v_fonte,
      'observacao', a.observacao,
      'calorias', CASE WHEN NOT v_sem_cal AND (a.gasto_toada IS NOT NULL OR a.gasto_relogio IS NOT NULL)
                       THEN jsonb_strip_nulls(jsonb_build_object('toada', a.gasto_toada, 'relogio', a.gasto_relogio)) END)),
    'parecidas', jsonb_build_object('quantas', v_n, 'dias', v_dias),
    'pode_falar_em_tendencia', v_n >= toada.analise_numero('analise_tendencia', 4),
    'diferencas', v_dif,
    'contexto', v_ctx);
END
$fn$;
COMMENT ON FUNCTION toada.analise_sessao_regras(uuid, uuid) IS 'Peça 18 (DEC-088, DEC-305): as sessões parecidas (a mesma modalidade e o mesmo tipo, ritmo e distância dentro da faixa do protocolo), as diferenças acima da menor mudança que importa (a FC e o esforço no mesmo ritmo; a potência na bike) e o contexto (o sono e a recuperação, só com a Polar consentida; a carga da semana). Sem calorias à vista (toada.sem_calorias), sem calorias. Os números são do rascunho do protocolo.';

-- ---------------------------------------------------------------------------------------------------------------
-- 5. O pedido ao Claude, a conferência e a gravação
-- ---------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION toada.schema_analise()
RETURNS json
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT json_build_object(
    'type', 'object',
    'properties', json_build_object(
      'o_que_foi', json_build_object('type', 'string'),
      'mudou', json_build_object('type', 'array', 'items', json_build_object('type', 'string')),
      'explica', json_build_object('type', 'string'),
      'fazer', json_build_object('type', 'string')),
    'required', json_build_array('o_que_foi', 'mudou', 'explica', 'fazer'),
    'additionalProperties', false);
$fn$;
COMMENT ON FUNCTION toada.schema_analise() IS 'O schema da resposta da análise (saída estruturada, DEC-305): o_que_foi, mudou (até 3), explica e fazer.';

-- { ok, pronta: a análise guardada } | { ok, corpo, modelo, ... } | { ok: false, motivo, texto }.
CREATE OR REPLACE FUNCTION toada.pedido_analise(p_pessoa uuid, p_atividade uuid)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_s      toada.analises_sessao;
  v_ia     jsonb;
  v_faixa  text;
  v_instr  jsonb;
  v_regras jsonb;
  v_modelo text := coalesce(toada.ia_valor('modelo_analise') #>> '{}', 'claude-sonnet-5-5');
BEGIN
  IF NOT EXISTS (SELECT 1 FROM toada.pessoas p WHERE p.id = p_pessoa AND p.estado = 'ativa') THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sem_conta');
  END IF;
  SELECT * INTO v_s FROM toada.analises_sessao s WHERE s.atividade_id = p_atividade AND s.pessoa_id = p_pessoa;
  IF v_s.atividade_id IS NOT NULL THEN
    -- Para a tela: a sessão e as parecidas (sem o contexto); as calorias só se ainda estiverem à vista.
    RETURN jsonb_build_object('ok', true, 'pronta', jsonb_build_object('texto', v_s.texto, 'criada_em', v_s.criada_em,
      'protocolo_usado', v_s.protocolo_usado,
      'regras', jsonb_build_object('parecidas', v_s.regras -> 'parecidas',
                  'sessao', CASE WHEN toada.sem_calorias(p_pessoa) THEN (v_s.regras -> 'sessao') - 'calorias' ELSE v_s.regras -> 'sessao' END)));
  END IF;
  IF NOT EXISTS (SELECT 1 FROM toada.atividades x WHERE x.id = p_atividade AND x.pessoa_id = p_pessoa AND x.modalidade IN ('corrida', 'caminhada', 'bike')) THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'nao_encontrado');
  END IF;
  -- A porta da IA (a conta, a saúde, a IA fora do Brasil; de 14 a 17, o responsável): sem ela, o motivo e o texto.
  v_ia := toada.pode_ir_a_ia(p_pessoa);
  IF NOT coalesce((v_ia ->> 'ok')::boolean, false) THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sem_ia', 'detalhe', v_ia ->> 'motivo',
      'texto', toada.texto_fixo('analise.sem_ia', 'todas') ->> 'texto');
  END IF;
  SELECT CASE WHEN toada.faixa_etaria(p.data_nascimento) = '14-17' THEN '14_17' ELSE 'adulto' END INTO v_faixa
    FROM toada.pessoas p WHERE p.id = p_pessoa;
  v_instr := toada.instrucoes_dani('analise.instrucoes', v_faixa);
  IF v_instr IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'em_preparo'); END IF;
  -- A observação com um sinal de risco (dor no peito, urina escura, sofrimento, transtorno alimentar): a análise fica de
  -- lado, sem chamar o Claude, e vale o texto fixo da faixa (ia.md, seção 7; DEC-071).
  IF EXISTS (SELECT 1 FROM toada.atividades x
              CROSS JOIN LATERAL jsonb_array_elements_text(toada.sinais_de_risco(x.observacao, v_faixa) -> 'sinais') AS si (s)
              WHERE x.id = p_atividade AND si.s IN ('dor_peito', 'rabdomiolise', 'sofrimento', 'transtorno_alimentar')) THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sinal_de_risco', 'texto', toada.texto_fixo('analise.risco', v_faixa) ->> 'texto');
  END IF;
  v_regras := toada.analise_sessao_regras(p_pessoa, p_atividade);
  IF NOT (v_regras ->> 'ok')::boolean THEN RETURN v_regras; END IF;
  -- O portão de sempre, logo antes de montar o que vai à Anthropic (DEC-172, DEC-186).
  PERFORM toada.exigir_ia(p_pessoa);
  -- O resumo da regra: a conferência só grava se a regra ainda for a mesma quando o Claude responder.
  RETURN jsonb_build_object('ok', true, 'modelo', v_modelo, 'faixa', v_faixa, 'instrucoes_versao', v_instr -> 'versao',
    'regras_hash', md5((v_regras - 'ok')::text),
    'corpo', toada.montar_corpo(v_modelo, toada.analise_numero('analise_teto', 3000)::integer,
                                coalesce(toada.ia_valor('analise_esforco') #>> '{}', 'medium'), v_instr ->> 'texto', NULL,
                                json_build_array(json_build_object('role', 'user', 'content',
                                  'Escreva a análise desta sessão com estes dados: ' || (v_regras - 'ok')::text)),
                                toada.schema_analise()));
END
$fn$;
COMMENT ON FUNCTION toada.pedido_analise(uuid, uuid) IS 'Workflow 48: a análise guardada, se já existe; senão a porta da IA (sem ela, o texto analise.sem_ia), as instruções publicadas da faixa (em_preparo antes do J8), a regra fixa (peça 18), o portão toada.exigir_ia e o corpo do pedido ao Claude (DEC-305).';

-- A conferência: a recusa e o corte, o formato, o tamanho, até 3 mudanças e a conferência da conversa, parte a parte.
-- Anota o uso sempre que houver. p_saida: { stop_reason, texto }.
CREATE OR REPLACE FUNCTION toada.conferir_analise(p_pessoa uuid, p_atividade uuid, p_saida jsonb, p_uso jsonb, p_instrucoes integer, p_regras_hash text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_j     jsonb;
  v_t     jsonb;
  v_faixa text;
  v_sem   boolean;
  v_parte text;
  v_c     jsonb;
  v_regras jsonb;
BEGIN
  IF jsonb_typeof(p_uso) = 'object' THEN
    -- A lista das funções do uso_ia (sql/016) é comum: a análise entra como "outra" até o administrador separar (DEC-305).
    PERFORM toada.anotar_uso_ia(p_pessoa, 'outra', left(p_uso ->> 'modelo', 80), (p_uso ->> 'entrada')::integer,
      (p_uso ->> 'cache_leitura')::integer, (p_uso ->> 'cache_escrita')::integer, (p_uso ->> 'saida')::integer);
  END IF;
  IF p_saida ->> 'stop_reason' = 'refusal' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'recusa'); END IF;
  IF p_saida ->> 'stop_reason' = 'max_tokens' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'cortada'); END IF;
  BEGIN
    v_j := (p_saida ->> 'texto')::jsonb;
  EXCEPTION WHEN others THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'json_invalido');
  END;
  IF jsonb_typeof(v_j) IS DISTINCT FROM 'object' OR jsonb_typeof(v_j -> 'o_que_foi') IS DISTINCT FROM 'string'
     OR jsonb_typeof(v_j -> 'mudou') IS DISTINCT FROM 'array' OR jsonb_typeof(v_j -> 'explica') IS DISTINCT FROM 'string'
     OR jsonb_typeof(v_j -> 'fazer') IS DISTINCT FROM 'string'
     OR EXISTS (SELECT 1 FROM jsonb_array_elements(v_j -> 'mudou') m WHERE jsonb_typeof(m) <> 'string' OR length(m #>> '{}') > 300)
     OR length(v_j ->> 'o_que_foi') > 300 OR length(v_j ->> 'explica') > 400 OR length(v_j ->> 'fazer') > 300 THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'json_invalido');
  END IF;
  v_t := jsonb_build_object('o_que_foi', btrim(v_j ->> 'o_que_foi'),
    'mudou', coalesce((SELECT jsonb_agg(btrim(m #>> '{}') ORDER BY o) FROM jsonb_array_elements(v_j -> 'mudou') WITH ORDINALITY AS x (m, o)
                        WHERE o <= 3 AND btrim(m #>> '{}') <> ''), '[]'::jsonb),
    'explica', nullif(btrim(v_j ->> 'explica'), ''), 'fazer', btrim(v_j ->> 'fazer'));
  IF v_t ->> 'fazer' = '' AND v_t ->> 'o_que_foi' = '' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'json_invalido'); END IF;
  -- Cada parte passa pela mesma conferência da conversa (sql/031): as palavras que a Dani nunca usa e, sem calorias à
  -- vista ou de 14 a 17, nenhuma caloria; de 14 a 17, nada de peso, déficit nem emagrecer.
  SELECT CASE WHEN toada.faixa_etaria(p.data_nascimento) = '14-17' THEN '14_17' ELSE 'adulto' END INTO v_faixa
    FROM toada.pessoas p WHERE p.id = p_pessoa;
  v_sem := toada.sem_calorias(p_pessoa);
  FOR v_parte IN SELECT x FROM (SELECT v_t ->> 'o_que_foi' AS x UNION ALL SELECT v_t ->> 'explica' UNION ALL SELECT v_t ->> 'fazer'
                                UNION ALL SELECT m FROM jsonb_array_elements_text(v_t -> 'mudou') m) y WHERE coalesce(btrim(x), '') <> '' LOOP
    v_c := toada.conferir_resposta_texto(v_faixa, v_sem, jsonb_build_object('stop_reason', 'end_turn', 'texto', jsonb_build_object('resposta', v_parte)::text));
    IF NOT coalesce((v_c ->> 'ok')::boolean, false) THEN RETURN jsonb_build_object('ok', false, 'motivo', v_c ->> 'motivo'); END IF;
  END LOOP;
  -- A porta de novo (o consentimento pode ter saído durante a chamada) e a regra: só grava se ainda for a mesma que foi ao
  -- Claude; senão, a pessoa tenta de novo com a nova.
  IF NOT coalesce((toada.pode_ir_a_ia(p_pessoa) ->> 'ok')::boolean, false) THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_ia'); END IF;
  v_regras := toada.analise_sessao_regras(p_pessoa, p_atividade);
  IF NOT (v_regras ->> 'ok')::boolean THEN RETURN v_regras; END IF;
  IF p_regras_hash IS DISTINCT FROM md5((v_regras - 'ok')::text) THEN RETURN jsonb_build_object('ok', false, 'motivo', 'mudou'); END IF;
  INSERT INTO toada.analises_sessao (atividade_id, pessoa_id, regras, texto, protocolo_usado, modelo, instrucoes_versao)
  VALUES (p_atividade, p_pessoa, v_regras - 'ok', v_t, v_regras ->> 'protocolo_usado', left(p_uso ->> 'modelo', 80), p_instrucoes)
  ON CONFLICT (atividade_id) DO NOTHING;
  RETURN toada.pedido_analise(p_pessoa, p_atividade);
END
$fn$;
COMMENT ON FUNCTION toada.conferir_analise(uuid, uuid, jsonb, jsonb, integer, text) IS 'Workflow 48: anota o uso, confere a resposta do Claude (a recusa, o corte, o formato, o tamanho, até 3 mudanças e, parte a parte, a toada.conferir_resposta_texto da conversa) e guarda a análise só se a porta da IA continua aberta e a regra é a mesma que foi ao Claude (DEC-305).';

REVOKE ALL ON FUNCTION toada.analise_atividade_mudou(), toada.analise_numero(text, numeric), toada.analise_ritmo(text, numeric, numeric),
  toada.analise_sessao_regras(uuid, uuid), toada.schema_analise(), toada.pedido_analise(uuid, uuid),
  toada.conferir_analise(uuid, uuid, jsonb, jsonb, integer, text) FROM PUBLIC;
REVOKE ALL ON TABLE toada.analises_sessao FROM PUBLIC;
