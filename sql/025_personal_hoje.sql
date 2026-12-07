-- 025_personal_hoje.sql — O Hoje (o Início) no servidor, sem IA (PR 19c, DEC-181).
--
-- O que é: a toada.hoje, que monta numa chamada só o que o Hoje (H, arvore.md) mostra, sem esperar pela IA: o estado
--   da conta, o que espera a pessoa (na ordem da árvore: o alerta de segurança com o texto fixo da faixa; a conta
--   pausada ou aguardando o responsável; o lugar da proposta da Dani e o da pergunta do dia, ainda vazios), as metas
--   de hoje (as da toada.metas_do_dia, sem as chaves de gasto e de calorias de 14 a 17, na gestação e com transtorno
--   alimentar), a porta da Dani (toada.pode_ir_a_ia) e, vazios até os PRs deles, a mensagem do dia, o treino, o
--   consumo e a água. A toada.hoje_alertas dá os alertas em ordem de gravidade, com o texto fixo.
-- Quem usa: o workflow 23 (POST /hoje). O teste é o testes/sql/personal_hoje.sql (Action "Testar o SQL").
-- Pode rodar de novo: sim (CREATE OR REPLACE).
-- Esquema: toada. Dono: toada_n8n. Dado sensível (LGPD, art. 11): as metas e os alertas são dados de saúde; nada aqui
--   vai à IA. Só grava o que a toada.metas_do_dia já grava (as metas do dia e o histórico delas).
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. Os alertas de segurança que esperam a pessoa, com o texto fixo da faixa
-- ---------------------------------------------------------------------------------------------------------------
-- Os mesmos da toada.alertas_da_pessoa (os que valem; o de IMC por idade nunca aparece, DEC-066), um por vez na tela,
-- nesta ordem de gravidade: os quatro da conversa na ordem da conferência de segurança (DEC-180: sofrimento, dor no
-- peito, rabdomiólise), o valor crítico de exame (atendimento hoje, DEC-065), o transtorno alimentar e, por último, a
-- energia baixa, o alerta leve (DEC-176). Cada um com o texto fixo de ia.md, seção 7 (voz.md, 7.1, 7.4, 7.5 e 7.15;
-- ia.md, 9.2 e 9.6), pela toada.texto_fixo: a versão da faixa, com rascunho: true enquanto vale o rascunho (Q-224).
CREATE OR REPLACE FUNCTION toada.hoje_alertas(p_pessoa uuid, p_faixa text)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT coalesce(jsonb_agg(jsonb_build_object(
           'tipo', 'alerta_seguranca', 'id', a ->> 'id', 'motivo', a ->> 'motivo', 'aberto_em', a -> 'aberto_em',
           'sai_em', a -> 'sai_em', 'pode_encerrar', a -> 'pode_encerrar',
           'chave_texto', t ->> 'chave', 'versao', t -> 'versao', 'texto', t ->> 'texto', 'rascunho', t -> 'rascunho')
           ORDER BY m.ordem, a ->> 'aberto_em'), '[]'::jsonb)
    FROM jsonb_array_elements(toada.alertas_da_pessoa(p_pessoa)) a
    JOIN (VALUES ('sofrimento', 1, 'seguranca.7_5'), ('dor_peito', 2, 'seguranca.7_1'), ('rabdomiolise', 3, 'seguranca.7_15'),
                 ('exame_critico', 4, 'ia.9_2'), ('transtorno_alimentar', 5, 'seguranca.7_4'), ('energia_baixa', 6, 'ia.9_6'))
         AS m (motivo, ordem, chave) ON m.motivo = a ->> 'motivo'
    LEFT JOIN LATERAL (SELECT toada.texto_fixo(m.chave, p_faixa) AS t) x ON true;
$fn$;
COMMENT ON FUNCTION toada.hoje_alertas(uuid, text) IS 'O Hoje: os alertas de segurança que valem (os da toada.alertas_da_pessoa; o de IMC por idade nunca aparece, DEC-066), em ordem de gravidade, cada um com o texto fixo da faixa (14_17 ou adulto) e o rascunho (DEC-181).';

-- ---------------------------------------------------------------------------------------------------------------
-- 2. O Hoje
-- ---------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION toada.hoje(p_pessoa uuid)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_p      toada.pessoas;
  v_fe     text;
  v_faixa  text;
  v_espera jsonb;
  v_metas  jsonb;
  v_sem    boolean;
  v_md     toada.metas_dia;
  v_ia     jsonb;
  k        text;
BEGIN
  SELECT * INTO v_p FROM toada.pessoas WHERE id = p_pessoa;
  IF NOT FOUND OR v_p.estado = 'excluindo' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_conta'); END IF;
  v_fe := toada.faixa_etaria(v_p.data_nascimento);
  IF v_fe IS DISTINCT FROM '18+' AND v_fe IS DISTINCT FROM '14-17' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_conta'); END IF;
  v_faixa := CASE WHEN v_fe = '14-17' THEN '14_17' ELSE 'adulto' END;

  -- O que espera a pessoa, uma coisa por vez na tela, nesta prioridade (arvore.md, Hoje, item 1; telas.md, seção 2):
  -- 1. o alerta de segurança (com o texto fixo), mesmo sem o consentimento de saúde e com a conta pausada (DEC-176).
  --    Com relógio (entrega 3), o padrão de risco do relógio entra logo depois dele (DEC-082).
  v_espera := toada.hoje_alertas(p_pessoa, v_faixa);
  -- 2. a conta pausada pelo administrador (DEC-090, DEC-157); de 14 a 17, a conta esperando o responsável, que o Hoje
  --    explica com "Reenviar convite" (DEC-035). O texto é o da tela (voz.md), não um texto fixo de segurança; o motivo
  --    da pausa fica só no registro do administrador.
  IF v_p.estado = 'pausada' THEN
    v_espera := v_espera || jsonb_build_array(jsonb_build_object('tipo', 'conta_pausada', 'desde', v_p.pausada_em));
  ELSIF v_p.estado = 'aguardando_responsavel' THEN
    v_espera := v_espera || jsonb_build_array(jsonb_build_object('tipo', 'aguardando_responsavel'));
  END IF;
  -- 3. a proposta da Dani para confirmar: entra aqui com o workflow 22 (PR 19b). Até lá, não existe, e o lugar fica
  --    vazio (a chave proposta: null na resposta).
  -- 4. a pergunta do dia (entrada.md, "Aos poucos"; DEC-062): fica de fora até a resposta à Q-227.
  -- 5. com relógio, "Sua corrida chegou da Polar", no fim da fila (entrega 3, DEC-088).

  -- As metas de hoje: as chaves da toada.metas_do_dia (a mesma do workflow 34), sem os limites. A conta pausada só vê
  -- (DEC-090): o último dia calculado, sem calcular de novo. De 14 a 17, aguardando o responsável, o começo ainda está
  -- no aparelho (sql/023) e o app mostra as metas do motor dele. Sem o consentimento de saúde, nada se calcula e vem o
  -- motivo (DEC-135); o alerta aparece assim mesmo.
  IF NOT toada.saude_consentida(p_pessoa) THEN
    v_metas := jsonb_build_object('ok', false, 'motivo', 'sem_consentimento');
  ELSIF v_p.estado = 'aguardando_responsavel' THEN
    v_metas := jsonb_build_object('ok', false, 'motivo', 'aguardando_responsavel');
  ELSIF v_p.estado = 'pausada' THEN
    SELECT * INTO v_md FROM toada.metas_dia WHERE pessoa_id = p_pessoa ORDER BY dia DESC LIMIT 1;
    IF NOT FOUND THEN
      v_metas := jsonb_build_object('ok', false, 'motivo', 'sem_perfil');
    ELSE
      v_metas := jsonb_build_object('ok', true, 'dia', v_md.dia, 'so_ver', true,
        'metas', jsonb_build_object('gasto', v_md.gasto, 'calorias', v_md.calorias, 'proteina', v_md.proteina,
                                    'agua', v_md.agua, 'refeicoes', v_md.refeicoes));
    END IF;
  ELSE
    v_metas := toada.metas_do_dia(p_pessoa);
  END IF;
  -- De 14 a 17, na gestação (em qualquer caso, pela toada.restricoes: o Modo profissional da DEC-054 ainda não existe no servidor e, quando entrar, devolve as calorias) e com transtorno alimentar (o histórico ou o alerta),
  -- o gasto e as calorias não existem para a pessoa (DEC-063): saem as chaves, não só o número. A regra é a da
  -- toada.restricoes, a mesma da toada.metas_do_dia e do PQ.
  v_sem := coalesce((toada.restricoes(p_pessoa) ->> 'sem_calorias_a_vista')::boolean, v_fe = '14-17');
  IF v_sem AND (v_metas ->> 'ok')::boolean THEN
    FOREACH k IN ARRAY ARRAY['gasto', 'calorias', 'repouso'] LOOP
      v_metas := v_metas #- ARRAY['metas', k] #- ARRAY['escolhidas', k] #- ARRAY['limitadas', k] #- ARRAY['ultimas', k];
    END LOOP;
  END IF;

  -- A porta da Dani: a tela mostra a conversa só com ela aberta (DEC-167, DEC-172, DEC-173).
  v_ia := toada.pode_ir_a_ia(p_pessoa);

  RETURN jsonb_build_object('ok', true,
    'dia', (now() AT TIME ZONE 'America/Sao_Paulo')::date,
    'estado', v_p.estado,
    'faixa', v_faixa,
    'espera', v_espera,
    -- A proposta da Dani: chega com o workflow 22 (PR 19b).
    'proposta', NULL,
    -- A mensagem da Dani para hoje (arvore.md, Hoje, item 2): fica vazia até a resposta à Q-226.
    'mensagem_dia', NULL,
    -- O treino de hoje (item 3): chega com o treino (entrega 2).
    'treino', NULL,
    'metas', v_metas,
    -- O que a pessoa comeu e bebeu hoje (itens 4 e 5): chegam com o registro da comida e da água (PRs 21 e 22).
    'consumo', NULL,
    'agua', NULL,
    'ia', jsonb_build_object('aberta', coalesce((v_ia ->> 'ok')::boolean, false), 'motivo', v_ia -> 'motivo'));
END
$fn$;
COMMENT ON FUNCTION toada.hoje(uuid) IS 'Workflow 23 (POST /hoje): o Hoje sem esperar pela IA (DEC-181). O estado da conta; o que espera a pessoa, na ordem da árvore (os alertas de segurança com o texto fixo da faixa, depois a conta pausada ou aguardando o responsável; a proposta e a pergunta do dia ainda não existem); as metas da toada.metas_do_dia sem os limites e sem as chaves de gasto e de calorias de 14 a 17, na gestação e com transtorno alimentar (sem o consentimento de saúde, o motivo; a conta pausada vê o último dia); a porta da Dani (aberta e o motivo); e, vazios até os PRs deles, a mensagem do dia (Q-226), o treino, o consumo e a água.';

REVOKE ALL ON FUNCTION toada.hoje_alertas(uuid, text), toada.hoje(uuid) FROM PUBLIC;
