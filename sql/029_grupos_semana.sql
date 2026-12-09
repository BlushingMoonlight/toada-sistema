-- 029_grupos_semana.sql — Os grupos de alimentos da semana (Nutrientes da semana, C10; DEC-185).
--
-- O que é: a toada.grupos_semana, que conta, nos últimos 7 dias, os dias com fonte de ferro, com fonte de cálcio e
--   com feijão e as porções de frutas e verduras, a partir dos itens registrados (as marcas da toada.alimentos, copiadas
--   no item na hora do registro, sql/026), contra os dias com registro. Sem miligramas e sem "falta"
--   (conhecimento/micronutrientes/grupos-semana.md, em rascunho até o CRN, DEC-051). Os textos fixos 9.3 (a B12, para
--   quem é vegetariano ou vegano) e 9.4 (a gestação) saem uma vez, pela toada.textos_mostrados (sql/024).
-- Quem usa: o workflow 36 (POST /comida/nutrientes { fim }). O teste é o testes/sql/grupos_semana.sql.
-- Pode rodar de novo: sim (CREATE OR REPLACE).
-- Esquema: toada. Dono: toada_n8n. Dado sensível (LGPD, art. 11): lê o que a pessoa come; não guarda nada novo além
--   da marca "já viu" do texto fixo (textos_mostrados, que já vai nos meus dados e sai com o apagar). Nada se lê sem o
--   consentimento de saúde nem com a conta à espera do responsável (toada.pode_gravar_saude).
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. Os grupos da semana (C10)
-- ---------------------------------------------------------------------------------------------------------------
-- A janela são os 7 dias até o dia pedido (vazio é hoje). Um dia entra na conta com pelo menos 1 refeição registrada
-- (grupos_dia_conta_min_refeicoes); dia sem registro não é dia sem o grupo. O tempero e o enfeite não contam. As
-- referências da semana (ferro e cálcio em todos os dias com registro, feijão em 5, frutas e verduras 5 por dia) são
-- propostas do grupos-semana.md e não saem de 14 a 17 (só a contagem, para não virar meta). Com alerta de transtorno
-- alimentar, nenhuma contagem.
CREATE OR REPLACE FUNCTION toada.grupos_semana(p_pessoa uuid, p_fim text DEFAULT NULL)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_m      text := toada.pode_gravar_saude(p_pessoa);
  v_r      jsonb;
  v_adulto boolean;
  v_fim    date;
  v_ini    date;
  v_dias   integer;
  v_ferro  integer;
  v_calcio integer;
  v_feijao integer;
  v_fv     integer;
  v_fv_d   integer;
  v_avisos jsonb := '[]'::jsonb;
  v_esc    text[];
  v_t      jsonb;
  v_chave  text;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  v_fim := toada.dia_valido(p_fim);
  IF v_fim IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'dia_invalido'); END IF;
  v_ini := v_fim - 6;
  v_r := toada.restricoes(p_pessoa);
  v_adulto := coalesce(v_r ->> 'faixa_etaria', '') = '18+';

  -- Com o alerta de transtorno alimentar aberto, a tela não mostra contagens (grupos-semana.md, "Para quem vale").
  IF coalesce(v_r -> 'alertas', '[]'::jsonb) ? 'transtorno_alimentar' THEN
    RETURN jsonb_build_object('ok', true, 'inicio', v_ini, 'fim', v_fim, 'sem_contagens', true, 'grupos', '[]'::jsonb, 'avisos', '[]'::jsonb, 'lupa', '[]'::jsonb);
  END IF;

  SELECT count(*), count(*) FILTER (WHERE d.ferro), count(*) FILTER (WHERE d.calcio), count(*) FILTER (WHERE d.feijao),
         coalesce(sum(d.fv), 0), count(*) FILTER (WHERE d.fv > 0)
    INTO v_dias, v_ferro, v_calcio, v_feijao, v_fv, v_fv_d
    FROM (SELECT r.dia,
                 bool_or(i.fonte_ferro AND NOT i.tempero) AS ferro,
                 bool_or(i.fonte_calcio AND NOT i.tempero) AS calcio,
                 bool_or(i.leguminosa AND NOT i.tempero) AS feijao,
                 count(*) FILTER (WHERE i.fruta_verdura AND NOT i.tempero) AS fv
            FROM toada.refeicoes r JOIN toada.itens_refeicao i ON i.refeicao_id = r.id
           WHERE r.pessoa_id = p_pessoa AND r.dia BETWEEN v_ini AND v_fim
           GROUP BY r.dia) d;

  -- Os textos fixos de uma vez só: a B12 (9.3) para quem é vegetariano ou vegano; a gestação (9.4).
  SELECT escolhas_alimentares INTO v_esc FROM toada.preferencias_comida WHERE pessoa_id = p_pessoa;
  FOREACH v_chave IN ARRAY ARRAY['ia.9_3', 'ia.9_4'] LOOP
    CONTINUE WHEN v_chave = 'ia.9_3' AND NOT coalesce(v_esc && ARRAY['vegetariano', 'vegano'], false);
    CONTINUE WHEN v_chave = 'ia.9_4' AND NOT coalesce((v_r ->> 'gestacao')::boolean, false);
    v_t := toada.texto_fixo(v_chave, v_r ->> 'faixa_etaria');
    CONTINUE WHEN v_t IS NULL OR v_t ->> 'texto' ~ '\[[^]]+\]';
    INSERT INTO toada.textos_mostrados (pessoa_id, chave) VALUES (p_pessoa, v_chave) ON CONFLICT DO NOTHING;
    CONTINUE WHEN NOT FOUND;
    v_avisos := v_avisos || jsonb_build_object('chave', v_chave, 'texto', v_t ->> 'texto', 'rascunho', (v_t ->> 'rascunho')::boolean);
  END LOOP;

  RETURN jsonb_build_object('ok', true, 'inicio', v_ini, 'fim', v_fim, 'dias_com_registro', v_dias, 'sem_contagens', false,
    'grupos', CASE WHEN v_dias = 0 THEN '[]'::jsonb ELSE jsonb_build_array(
      jsonb_strip_nulls(jsonb_build_object('grupo', 'ferro', 'dias', v_ferro, 'de', v_dias, 'referencia', CASE WHEN v_adulto THEN v_dias END)),
      jsonb_strip_nulls(jsonb_build_object('grupo', 'calcio', 'dias', v_calcio, 'de', v_dias, 'referencia', CASE WHEN v_adulto THEN v_dias END)),
      jsonb_strip_nulls(jsonb_build_object('grupo', 'feijao', 'dias', v_feijao, 'de', v_dias, 'referencia', CASE WHEN v_adulto THEN least(5, v_dias) END)),
      jsonb_strip_nulls(jsonb_build_object('grupo', 'frutas_verduras', 'porcoes', v_fv, 'dias', v_fv_d, 'de', v_dias,
                                           'por_dia', round(v_fv::numeric / v_dias, 1), 'referencia_por_dia', CASE WHEN v_adulto THEN 5 END))) END,
    'avisos', v_avisos,
    -- O sódio pela lupa da semana (4.05, sodio-lupa.md): os industrializados com a lupa, pelo nome e quantas vezes.
    -- Nunca miligramas fora do Modo profissional; o sal de casa não entra.
    'lupa', coalesce((SELECT jsonb_agg(jsonb_build_object('nome', x.nome, 'vezes', x.n) ORDER BY x.n DESC, x.nome)
                        FROM (SELECT i.nome, count(*) AS n FROM toada.itens_refeicao i JOIN toada.refeicoes r ON r.id = i.refeicao_id
                               WHERE r.pessoa_id = p_pessoa AND r.dia BETWEEN v_ini AND v_fim AND i.lupa_sodio
                               GROUP BY i.nome ORDER BY n DESC, i.nome LIMIT 10) x), '[]'::jsonb),
    'sal_de_casa_fora', true);
END
$fn$;
COMMENT ON FUNCTION toada.grupos_semana(uuid, text) IS 'Workflow 36 (POST /comida/nutrientes, C10): nos 7 dias até o dia pedido, os dias com fonte de ferro, de cálcio e com feijão e as porções de frutas e verduras, contra os dias com registro; o tempero não conta; sem miligramas. As referências da semana só de 18 anos ou mais; com alerta de transtorno alimentar, nenhuma contagem. Os textos 9.3 (B12) e 9.4 (gestação), uma vez. O sódio pela lupa da semana (os produtos, pelo nome e quantas vezes, no máximo 10), sem miligramas. Recusa sem o consentimento de saúde e com a conta à espera do responsável.';

-- ---------------------------------------------------------------------------------------------------------------
-- 2. Ninguém de fora: o app só chega ao banco pelo n8n (DEC-098)
-- ---------------------------------------------------------------------------------------------------------------
REVOKE ALL ON FUNCTION toada.grupos_semana(uuid, text) FROM PUBLIC;
