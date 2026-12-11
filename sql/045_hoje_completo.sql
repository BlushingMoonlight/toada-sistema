-- 045_hoje_completo.sql — O Hoje completo: o nome, o consumo e a água do dia no workflow 23, o "Entendi" da energia
-- baixa e a falha da IA que não entra depois de outra mensagem (DEC-216; a Q-279 respondida).
--
-- O que é: a toada.hoje (a do sql/031) passa a devolver o primeiro nome da pessoa, o total do que ela comeu hoje (o
--   mesmo da Comida, sem as calorias de 14 a 17, na gestação e com transtorno alimentar), a água de hoje e se a foto do
--   prato está aberta, e o Hoje deixa de chamar o workflow 30; a coluna entendido_em em toada.alertas_seguranca e a
--   toada.entender_alerta, o "Entendi" da energia baixa (ia.md, 9.6), que tira o aviso do Hoje sem encerrar o alerta; a
--   toada.hoje_alertas (a do sql/025) sem o alerta já entendido; os meus dados (a do sql/043) com o entendido_em; e a
--   toada.registrar_falha_ia (a do sql/031) que só grava a falha na última mensagem da pessoa, como a gravar_conversa
--   (sql/041, DEC-210).
-- Quem usa: o workflow 23 (POST /hoje e POST /hoje/entendi), o 20 (a falha da IA) e o 13 (meus dados). O teste é o
--   testes/sql/hoje_completo.sql.
-- Pode rodar de novo: sim (ADD COLUMN IF NOT EXISTS, CREATE OR REPLACE).
-- Esquema: toada. Dono: toada_n8n. Dado sensível (LGPD, art. 11): o consumo, a água e o alerta são dados de saúde e só
--   saem para a própria pessoa. Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. O "Entendi" da energia baixa (ia.md, 9.6; DEC-216)
-- ---------------------------------------------------------------------------------------------------------------
-- A energia baixa é o alerta leve (DEC-176): tem prazo, não tem telefone e não pausa o app, só o déficit. O "Entendi"
-- diz que a pessoa leu: o aviso sai do Hoje, e o alerta continua valendo (sem déficit, em V6 com "Já fui atendido") até
-- sair pela pessoa, pela regra ou pelo prazo. Um alerta novo de energia baixa (outra linha) aparece de novo no Hoje.
ALTER TABLE toada.alertas_seguranca ADD COLUMN IF NOT EXISTS entendido_em timestamptz CHECK (entendido_em IS NULL OR motivo = 'energia_baixa');
COMMENT ON COLUMN toada.alertas_seguranca.entendido_em IS 'Só na energia baixa: quando a pessoa tocou "Entendi" no Hoje (ia.md, 9.6; DEC-216). O aviso sai do Hoje; o alerta continua valendo até sair. Vazio: ainda não entendido.';

CREATE OR REPLACE FUNCTION toada.entender_alerta(p_pessoa uuid, p_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_a toada.alertas_seguranca;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM toada.pessoas WHERE id = p_pessoa AND estado <> 'excluindo') THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sem_conta');
  END IF;
  SELECT * INTO v_a FROM toada.alertas_seguranca
   WHERE id = p_id AND pessoa_id = p_pessoa AND encerrado_em IS NULL AND (sai_em IS NULL OR sai_em > now()) FOR UPDATE;
  IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_alerta'); END IF;
  -- Só a energia baixa tem o "Entendi": os outros saem só com "Já fui atendido" (V6) ou pela regra.
  IF v_a.motivo <> 'energia_baixa' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'so_atendido'); END IF;
  UPDATE toada.alertas_seguranca SET entendido_em = coalesce(entendido_em, clock_timestamp()) WHERE id = p_id;
  RETURN jsonb_build_object('ok', true);
END
$fn$;
COMMENT ON FUNCTION toada.entender_alerta(uuid, uuid) IS 'Workflow 23 (POST /hoje/entendi): o "Entendi" da energia baixa (ia.md, 9.6; DEC-216). O aviso sai do Hoje e o alerta continua valendo, sem déficit, até sair pela pessoa, pela regra ou pelo prazo. Os outros alertas: so_atendido. Tocar de novo não muda a data.';

-- A do sql/025, sem o alerta de energia baixa já entendido (o resto igual).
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
    LEFT JOIN LATERAL (SELECT toada.texto_fixo(m.chave, p_faixa) AS t) x ON true
   WHERE NOT EXISTS (SELECT 1 FROM toada.alertas_seguranca s WHERE s.id = (a ->> 'id')::uuid AND s.entendido_em IS NOT NULL);
$fn$;
COMMENT ON FUNCTION toada.hoje_alertas(uuid, text) IS 'O Hoje: os alertas de segurança que valem (os da toada.alertas_da_pessoa; o de IMC por idade nunca aparece, DEC-066), menos a energia baixa já entendida (DEC-216), em ordem de gravidade, cada um com o texto fixo da faixa (14_17 ou adulto) e o rascunho (DEC-181).';

-- ---------------------------------------------------------------------------------------------------------------
-- 2. O Hoje com o nome, o consumo e a água (a do sql/031; o resto igual; Q-279, DEC-216)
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
  v_porta  jsonb;
  v_prop   jsonb;
  v_dia    date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  v_cons   jsonb;
  v_agua   jsonb;
  v_foto   jsonb;
  k        text;
BEGIN
  SELECT * INTO v_p FROM toada.pessoas WHERE id = p_pessoa;
  IF NOT FOUND OR v_p.estado = 'excluindo' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_conta'); END IF;
  v_fe := toada.faixa_etaria(v_p.data_nascimento);
  IF v_fe IS DISTINCT FROM '18+' AND v_fe IS DISTINCT FROM '14-17' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_conta'); END IF;
  v_faixa := CASE WHEN v_fe = '14-17' THEN '14_17' ELSE 'adulto' END;

  -- O que espera a pessoa, uma coisa por vez na tela, nesta prioridade (arvore.md, Hoje, item 1; telas.md, seção 2):
  -- 1. o alerta de segurança (com o texto fixo), mesmo sem o consentimento de saúde e com a conta pausada (DEC-176);
  --    a energia baixa já entendida sai daqui e fica só em V6 (DEC-216).
  v_espera := toada.hoje_alertas(p_pessoa, v_faixa);
  -- 2. a conta pausada pelo administrador (DEC-090, DEC-157); de 14 a 17, a conta esperando o responsável (DEC-035).
  IF v_p.estado = 'pausada' THEN
    v_espera := v_espera || jsonb_build_array(jsonb_build_object('tipo', 'conta_pausada', 'desde', v_p.pausada_em));
  ELSIF v_p.estado = 'aguardando_responsavel' THEN
    v_espera := v_espera || jsonb_build_array(jsonb_build_object('tipo', 'aguardando_responsavel'));
  END IF;
  -- 3. a proposta da Dani para confirmar (workflow 22, sql/031).
  v_prop := CASE WHEN v_p.estado = 'ativa' THEN toada.proposta_da_pessoa(p_pessoa) END;
  IF v_prop IS NOT NULL THEN v_espera := v_espera || jsonb_build_array(jsonb_build_object('tipo', 'proposta', 'id', v_prop -> 'id')); END IF;
  -- 4. a pergunta do dia: fica de fora até a resposta à Q-227. 5. com relógio, a corrida da Polar (entrega 3).

  -- As metas de hoje (as da toada.metas_do_dia, a mesma do workflow 34, sem os limites), como no sql/031.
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
  -- De 14 a 17, na gestação e com transtorno alimentar (o histórico ou o alerta), o gasto e as calorias não existem
  -- para a pessoa (DEC-063): saem as chaves, não só o número. A regra é a da toada.restricoes.
  v_sem := coalesce((toada.restricoes(p_pessoa) ->> 'sem_calorias_a_vista')::boolean, v_fe = '14-17');
  IF v_sem AND (v_metas ->> 'ok')::boolean THEN
    FOREACH k IN ARRAY ARRAY['gasto', 'calorias', 'repouso'] LOOP
      v_metas := v_metas #- ARRAY['metas', k] #- ARRAY['escolhidas', k] #- ARRAY['limitadas', k] #- ARRAY['ultimas', k];
    END LOOP;
  END IF;

  -- O que a pessoa comeu e bebeu hoje (itens 4 e 5 da árvore; Q-279): o mesmo total da Comida (toada.comida_do_dia, o
  -- workflow 30), sem as calorias, o carboidrato, a gordura e a faixa quando ela não os vê (toada.numeros_visiveis), e
  -- a água do dia. Só com o consentimento de saúde: sem ele, nada se guarda (DEC-135) e os dois vêm vazios.
  IF toada.saude_consentida(p_pessoa) THEN
    SELECT toada.numeros_visiveis(jsonb_build_object(
             'kcal', round(sum(i.kcal)), 'proteina', round(sum(i.proteina)), 'carboidrato', round(sum(i.carboidrato)), 'gordura', round(sum(i.gordura)),
             'faixa', CASE WHEN sum(i.kcal) IS NOT NULL THEN jsonb_build_object(
                        'min', round(sum(i.kcal * (1 - toada.faixa_pct(i.confianca))) / 10) * 10,
                        'max', round(sum(i.kcal * (1 + toada.faixa_pct(i.confianca))) / 10) * 10) END,
             'incompleto', jsonb_strip_nulls(jsonb_build_object('kcal', CASE WHEN bool_or(i.kcal IS NULL) THEN true END,
                             'proteina', CASE WHEN bool_or(i.proteina IS NULL) THEN true END,
                             'carboidrato', CASE WHEN bool_or(i.carboidrato IS NULL) THEN true END,
                             'gordura', CASE WHEN bool_or(i.gordura IS NULL) THEN true END))), v_sem)
      INTO v_cons
      FROM toada.refeicoes r JOIN toada.itens_refeicao i ON i.refeicao_id = r.id
     WHERE r.pessoa_id = p_pessoa AND r.dia = v_dia;
    -- As refeições feitas hoje (para "Refeições feitas" de 14 a 17 e na gestação, e o vazio "Nenhuma refeição hoje ainda").
    v_cons := v_cons || jsonb_build_object('refeicoes', (SELECT count(*) FROM toada.refeicoes r WHERE r.pessoa_id = p_pessoa AND r.dia = v_dia));
    v_agua := (SELECT jsonb_build_object('ml', coalesce(sum(a.ml), 0)) FROM toada.registros_agua a WHERE a.pessoa_id = p_pessoa AND a.dia = v_dia);
  END IF;
  v_foto := toada.pode_foto(p_pessoa);

  v_porta := toada.porta_dani(p_pessoa);

  RETURN jsonb_build_object('ok', true,
    'dia', v_dia,
    'estado', v_p.estado,
    'faixa', v_faixa,
    -- O primeiro nome, para "Oi, Ana" (voz.md, H; o nome do passo 4 do começo). Vazio sem o nome: a tela diz "Hoje".
    'nome', nullif(split_part(btrim(coalesce(v_p.nome, '')), ' ', 1), ''),
    'espera', v_espera,
    'proposta', v_prop,
    -- A mensagem da Dani para hoje (arvore.md, Hoje, item 2): fica vazia até a resposta à Q-226.
    'mensagem_dia', NULL,
    -- O treino de hoje (item 3): chega com o treino (entrega 2).
    'treino', NULL,
    'metas', v_metas,
    'consumo', v_cons,
    'agua', v_agua,
    -- "Uma foto já resolve" quando a foto do prato está aberta para a pessoa (toada.pode_foto, DEC-190).
    'pode_foto', coalesce((v_foto ->> 'pode')::boolean, false),
    'ia', jsonb_build_object('aberta', coalesce((v_porta ->> 'aberta')::boolean, false) AND NOT coalesce((v_porta ->> 'fora_do_ar')::boolean, false),
                             'motivo', CASE WHEN coalesce((v_porta ->> 'aberta')::boolean, false) AND coalesce((v_porta ->> 'fora_do_ar')::boolean, false)
                                            THEN to_jsonb('fora_do_ar'::text) ELSE v_porta -> 'motivo' END));
END
$fn$;
COMMENT ON FUNCTION toada.hoje(uuid) IS 'Workflow 23 (POST /hoje): o Hoje sem esperar pela IA (DEC-181). O estado da conta; o primeiro nome; o que espera a pessoa, na ordem da árvore (os alertas de segurança com o texto fixo da faixa, sem a energia baixa já entendida, depois a conta pausada ou aguardando o responsável, depois a proposta da Dani); as metas da toada.metas_do_dia sem os limites e sem as chaves de gasto e de calorias de 14 a 17, na gestação e com transtorno alimentar (sem o consentimento de saúde, o motivo; a conta pausada vê o último dia); o consumo e a água de hoje, com o consentimento de saúde e sem as calorias quando a pessoa não as vê (DEC-216); se a foto do prato está aberta; a porta da Dani (aberta e o motivo); e, vazios até os PRs deles, a mensagem do dia (Q-226) e o treino.';

-- ---------------------------------------------------------------------------------------------------------------
-- 3. A falha da IA só na última mensagem da pessoa (a do sql/031; DEC-210, DEC-216)
-- ---------------------------------------------------------------------------------------------------------------
-- Antes, a falha de uma mensagem A podia entrar na conversa depois de a pessoa mandar a B (de outra aba ou de outro
-- aparelho) e de a B já ter resposta: "a Dani volta logo" apareceria como resposta da B. Agora, como na
-- toada.gravar_conversa (sql/041), com a mesma trava na pessoa: se a A já tem resposta (dois reenvios ao mesmo tempo),
-- volta a resposta gravada; se a A já não é a última mensagem da pessoa, nada se grava e volta reenvio_antigo (o app
-- oferece "Mandar de novo"). O uso e o aviso ao administrador ficam como antes.
CREATE OR REPLACE FUNCTION toada.registrar_falha_ia(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_d     jsonb := coalesce(p_dados, '{}'::jsonb);
  v_tipo  text := v_d ->> 'tipo';
  v_onde  text := coalesce(v_d ->> 'onde', 'conversa');
  v_serv  boolean;
  v_faixa text;
  v_t     jsonb;
  v_uso   jsonb := v_d -> 'uso';
  v_msg   bigint;
  v_resp  jsonb;
BEGIN
  IF v_tipo IS NULL OR v_tipo NOT IN ('sem_credito', 'limite', 'sobrecarga', 'servidor', 'chave', 'permissao', 'rede', 'pedido_invalido',
                                      'recusa', 'cortada', 'resposta_invalida') THEN
    v_tipo := 'servidor';
  END IF;
  IF v_onde NOT IN ('conversa', 'resumo') THEN v_onde := 'conversa'; END IF;
  v_serv := v_tipo IN ('sem_credito', 'limite', 'sobrecarga', 'servidor', 'chave', 'permissao', 'rede');
  IF v_serv THEN
    UPDATE toada.ia_estado SET ultima_falha_em = clock_timestamp(), ultima_falha_tipo = v_tipo, falhas_seguidas = falhas_seguidas + 1 WHERE id = 1;
  END IF;
  -- O aviso ao administrador, só onde e o tipo, nunca o texto nem a pessoa (DEC-018).
  IF v_tipo = 'recusa' THEN
    INSERT INTO toada.eventos_seguranca (tipo, origem) VALUES ('recusa_ia', 'dani');
  ELSIF v_serv OR v_tipo = 'pedido_invalido' THEN
    PERFORM toada.registrar_falha('20 - Personal - Conversa', CASE WHEN v_onde = 'resumo' THEN 'Resumir a conversa' ELSE 'Perguntar à Dani' END, 'IA: ' || v_tipo);
  END IF;
  IF jsonb_typeof(v_uso) = 'object' AND p_pessoa IS NOT NULL THEN
    PERFORM toada.anotar_uso_ia(p_pessoa, 'conversa', v_uso ->> 'modelo', (v_uso ->> 'entrada')::integer, (v_uso ->> 'cache_leitura')::integer,
                                (v_uso ->> 'cache_escrita')::integer, (v_uso ->> 'saida')::integer);
  END IF;
  IF v_onde = 'resumo' THEN RETURN jsonb_build_object('ok', true, 'fora_do_ar', toada.ia_fora_do_ar()); END IF;

  SELECT CASE WHEN toada.faixa_etaria(p.data_nascimento) = '14-17' THEN '14_17' ELSE 'adulto' END INTO v_faixa FROM toada.pessoas p WHERE p.id = p_pessoa;
  v_t := toada.texto_dani(CASE WHEN v_serv THEN 'dani.volta_logo' WHEN v_tipo = 'recusa' THEN 'dani.nao_posso' ELSE 'dani.nao_consegui' END, coalesce(v_faixa, 'adulto'));
  IF v_d ->> 'mensagem_id' ~ '^[0-9]{1,18}$' THEN v_msg := (v_d ->> 'mensagem_id')::bigint; END IF;
  IF v_msg IS NOT NULL AND EXISTS (SELECT 1 FROM toada.mensagens WHERE id = v_msg AND pessoa_id = p_pessoa AND papel = 'pessoa') THEN
    -- A mesma trava da toada.gravar_conversa: duas gravações da mesma pessoa não se cruzam.
    PERFORM 1 FROM toada.pessoas WHERE id = p_pessoa FOR NO KEY UPDATE;
    v_resp := toada.respostas_da_mensagem(p_pessoa, v_msg);
    IF jsonb_array_length(v_resp -> 'respostas') > 0 THEN
      RETURN jsonb_build_object('ok', true, 'repetida', true, 'fora_do_ar', toada.ia_fora_do_ar(), 'respostas', v_resp -> 'respostas');
    END IF;
    IF toada.tem_mensagem_depois(p_pessoa, v_msg) THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'reenvio_antigo', 'fora_do_ar', toada.ia_fora_do_ar());
    END IF;
    INSERT INTO toada.mensagens (pessoa_id, papel, texto, origem, chave_texto)
    VALUES (p_pessoa, 'dani', v_t ->> 'texto', CASE WHEN v_serv THEN 'falha' ELSE 'texto_fixo' END, v_t ->> 'chave');
  END IF;
  RETURN jsonb_build_object('ok', true, 'fora_do_ar', toada.ia_fora_do_ar(),
    'respostas', jsonb_build_array(jsonb_build_object('texto', v_t ->> 'texto', 'origem', CASE WHEN v_serv THEN 'falha' ELSE 'texto_fixo' END,
                                                      'chave', v_t ->> 'chave', 'rascunho', v_t -> 'rascunho')));
END
$fn$;
COMMENT ON FUNCTION toada.registrar_falha_ia(uuid, jsonb) IS 'Workflow 20: quando a IA não responde. Falha do serviço (sem crédito, 429, 529, 5xx, 401, 403, tempo esgotado): "a Dani volta logo", o Hoje fora do ar por alguns minutos e a falha ao administrador (só o tipo); o pedido inválido (400) também vai ao administrador. A recusa do modelo não é falha: "não posso ajudar com isso aqui" e um evento sem pessoa. A resposta cortada duas vezes ou fora da conferência: "não consegui". Grava a resposta fixa só na última mensagem da pessoa ainda sem resposta (já respondida: volta a resposta gravada; com outra mensagem depois: reenvio_antigo, sem gravar; DEC-210, DEC-216) e anota o uso, quando houve.';

-- ---------------------------------------------------------------------------------------------------------------
-- 4. Os meus dados com o "Entendi" (a do sql/043, mais o entendido_em de cada alerta; o resto igual)
-- ---------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION toada.meus_dados(p_pessoa uuid)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE WHEN d.d IS NULL THEN NULL ELSE jsonb_set(d.d || jsonb_build_object('avisos', jsonb_build_object(
    'preferencias', (SELECT jsonb_build_object('limite_avisos', pa.limite_avisos, 'tipos', pa.tipos, 'atualizada_em', pa.atualizada_em)
                       FROM toada.preferencias_avisos pa WHERE pa.pessoa_id = p_pessoa),
    'aparelhos', coalesce((SELECT jsonb_agg(jsonb_build_object('servico', substring(i.endpoint FROM '^https://([^/]+)/'),
                                                               'criada_em', i.criada_em, 'ultimo_envio_em', i.ultimo_envio_em) ORDER BY i.criada_em)
                             FROM toada.inscricoes_push i WHERE i.pessoa_id = p_pessoa), '[]'::jsonb),
    'enviados', coalesce((SELECT jsonb_agg(jsonb_build_object('tipo', e.tipo, 'titulo', e.titulo, 'estado', e.estado, 'criado_em', e.criado_em) ORDER BY e.criado_em)
                            FROM toada.avisos_enviados e WHERE e.pessoa_id = p_pessoa), '[]'::jsonb))),
    -- Os alertas como no sql/031 (o de IMC por idade nunca aparece; o que passou do prazo, como saído pelo tempo), com o
    -- "Entendi" da energia baixa (DEC-216).
    '{seguranca,alertas}',
    coalesce((SELECT jsonb_agg(jsonb_build_object('motivo', a.motivo, 'origem', a.origem, 'aberto_em', a.aberto_em, 'sai_em', a.sai_em,
                                                  'encerrado_em', coalesce(a.encerrado_em, CASE WHEN a.sai_em <= now() THEN a.sai_em END),
                                                  'encerrado_como', coalesce(a.encerrado_como, CASE WHEN a.sai_em <= now() THEN 'tempo' END))
                               || CASE WHEN a.motivo = 'energia_baixa' THEN jsonb_build_object('entendido_em', a.entendido_em) ELSE '{}'::jsonb END
                               ORDER BY a.aberto_em)
                FROM toada.alertas_seguranca a WHERE a.pessoa_id = p_pessoa AND a.motivo <> 'imc_idade'), '[]'::jsonb)) END
    FROM (SELECT toada.meus_dados_antes_dos_avisos(p_pessoa) AS d) d;
$fn$;
COMMENT ON FUNCTION toada.meus_dados(uuid) IS 'Workflow 13: tudo o que o Toada guarda da pessoa (a toada.meus_dados_antes_dos_avisos), os avisos (as preferências, os aparelhos inscritos, só o serviço e as datas, e os avisos mandados, DEC-212) e, nos alertas, o "Entendi" da energia baixa (DEC-216).';

REVOKE ALL ON FUNCTION toada.entender_alerta(uuid, uuid), toada.hoje_alertas(uuid, text), toada.hoje(uuid),
  toada.registrar_falha_ia(uuid, jsonb), toada.meus_dados(uuid) FROM PUBLIC;
