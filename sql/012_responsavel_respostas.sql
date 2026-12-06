-- 012_responsavel_respostas.sql — As respostas do Jean de 05/12/2026 sobre o responsável (Q-198, Q-199, Q-203 e Q-204):
--   o tempo de uso por aparelho e por 14 dias, a saúde e as fotos que o adolescente retirou e o que o responsável
--   novo dá de novo.
--
-- Quem usa: o workflow 15 (toada.registrar_tempo_uso, toada.confirmar_vinculo, toada.responsavel_pode_dar pela
--   toada.area_responsavel e pela toada.mudar_consentimento_responsavel), o 13 (toada.meus_dados) e o 02
--   (toada.limpeza_diaria).
-- Pode rodar de novo: sim. ADD COLUMN IF NOT EXISTS, a chave do tempo_uso trocada só se ainda for a velha,
--   DROP FUNCTION IF EXISTS e CREATE OR REPLACE.
-- O que é: as respostas, em detalhe (DEC-145):
--   - Q-198: o tempo de uso guarda só os últimos 14 dias; a limpeza diária apaga o resto;
--   - Q-199: o responsável novo nunca dá de novo a saúde (nem as fotos) que o adolescente retirou: a confirmação
--     registra no vínculo a autorização que ele aceitou, e o consentimento só volta quando o adolescente der de novo;
--   - Q-203: o responsável dá de novo o que qualquer responsável retirou (ele ou um de antes), nunca o que o
--     adolescente retirou;
--   - Q-204: cada aparelho manda o seu total com um código aleatório do aparelho, e o servidor soma.
-- Esquema: toada. Dono: toada_n8n. O código do aparelho é aleatório, gerado pelo app, e não identifica o aparelho fora
--   do Toada.
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. O tempo de uso por aparelho (Q-204) e por 14 dias (Q-198)
-- ---------------------------------------------------------------------------------------------------------------
ALTER TABLE toada.tempo_uso ADD COLUMN IF NOT EXISTS aparelho text NOT NULL DEFAULT '' CHECK (aparelho ~ '^([a-z0-9]{8,32})?$');
COMMENT ON COLUMN toada.tempo_uso.aparelho IS 'O código aleatório do aparelho, gerado pelo app (vazio: o que chegou antes do sql/012). O total do dia é a soma dos aparelhos (DEC-145).';
COMMENT ON COLUMN toada.tempo_uso.minutos IS 'Os minutos com a tela do app aberta no dia, neste aparelho.';
COMMENT ON TABLE  toada.tempo_uso IS 'De 14 a 17: os minutos com o app aberto em cada dia e em cada aparelho, só o total, nada do que foi feito (fluxo/dados.md, tempo_uso; DEC-140, DEC-145). O responsável vê a semana em R4, somada. Fica 14 dias. Dado novo: a Política precisa citá-lo antes do primeiro usuário.';
DO $do$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_attribute a ON a.attrelid = c.conrelid AND a.attnum = ANY (c.conkey)
                  WHERE c.conrelid = 'toada.tempo_uso'::regclass AND c.contype = 'p' AND a.attname = 'aparelho') THEN
    ALTER TABLE toada.tempo_uso DROP CONSTRAINT IF EXISTS tempo_uso_pkey;
    ALTER TABLE toada.tempo_uso ADD CONSTRAINT tempo_uso_pkey PRIMARY KEY (pessoa_id, dia, aparelho);
  END IF;
END
$do$;

-- O app manda o total de cada dia neste aparelho, direto (não pela fila), a cada 5 minutos e ao sair: fica o maior de
-- cada dia e aparelho. Só de 14 a 17, só com vínculo confirmado e só dos últimos 7 dias. A resposta traz o limite e
-- os minutos de hoje nos outros aparelhos, para o app somar com os dele (DEC-142, DEC-145).
DROP FUNCTION IF EXISTS toada.registrar_tempo_uso(uuid, jsonb);
CREATE OR REPLACE FUNCTION toada.registrar_tempo_uso(p_pessoa uuid, p_dias jsonb, p_aparelho text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_hoje date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  v_n    integer;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM toada.pessoas p WHERE p.id = p_pessoa AND toada.faixa_etaria(p.data_nascimento) = '14-17') THEN
    RETURN jsonb_build_object('ok', true, 'gravados', 0);
  END IF;
  -- Sem vínculo confirmado, nada é gravado: o app para de contar (o responsável saiu ou ainda não confirmou).
  IF NOT EXISTS (SELECT 1 FROM toada.vinculos v WHERE v.adolescente_id = p_pessoa AND v.estado = 'confirmado') THEN
    RETURN jsonb_build_object('ok', true, 'gravados', 0, 'vinculo', false);
  END IF;
  IF jsonb_typeof(p_dias) <> 'array' OR jsonb_array_length(p_dias) > 14 OR p_aparelho IS NULL OR p_aparelho !~ '^[a-z0-9]{8,32}$' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'pedido_invalido');
  END IF;
  INSERT INTO toada.tempo_uso AS t (pessoa_id, dia, aparelho, minutos)
  SELECT p_pessoa, d.dia, p_aparelho, max(d.minutos)
    FROM (SELECT (e->>'dia')::date AS dia, (e->>'minutos')::integer AS minutos
            FROM jsonb_array_elements(p_dias) e
           WHERE e->>'dia' ~ '^\d{4}-\d{2}-\d{2}$' AND e->>'minutos' ~ '^\d{1,4}$') d
   WHERE d.dia BETWEEN v_hoje - 6 AND v_hoje AND d.minutos BETWEEN 0 AND 1440
   GROUP BY d.dia
  ON CONFLICT (pessoa_id, dia, aparelho) DO UPDATE SET minutos = greatest(t.minutos, EXCLUDED.minutos);
  GET DIAGNOSTICS v_n = ROW_COUNT;
  RETURN jsonb_build_object('ok', true, 'gravados', v_n, 'vinculo', true,
    'limite_minutos_dia', (SELECT toada.ajustes_vinculo(v.configuracoes)->'limite_minutos_dia' FROM toada.vinculos v
                            WHERE v.adolescente_id = p_pessoa AND v.estado = 'confirmado' LIMIT 1),
    'outros_hoje', (SELECT coalesce(sum(t.minutos), 0)::integer FROM toada.tempo_uso t
                     WHERE t.pessoa_id = p_pessoa AND t.dia = v_hoje AND t.aparelho <> p_aparelho));
EXCEPTION WHEN invalid_datetime_format OR datetime_field_overflow THEN
  RETURN jsonb_build_object('ok', false, 'motivo', 'pedido_invalido');
END
$fn$;
COMMENT ON FUNCTION toada.registrar_tempo_uso(uuid, jsonb, text) IS 'Workflow 15: grava o total de minutos de cada dia que um aparelho mandou (só de 14 a 17, só com vínculo confirmado, só os últimos 7 dias; fica o maior de cada dia e aparelho) e devolve o limite diário do responsável e os minutos de hoje nos outros aparelhos. DEC-140, DEC-142, DEC-145.';

-- ---------------------------------------------------------------------------------------------------------------
-- 2. A autorização do responsável fica no vínculo; o que o adolescente retirou continua com ele (Q-199)
-- ---------------------------------------------------------------------------------------------------------------
ALTER TABLE toada.vinculos ADD COLUMN IF NOT EXISTS autorizacao_saude_versao text;
ALTER TABLE toada.vinculos ADD COLUMN IF NOT EXISTS autorizacao_saude_em timestamptz;
COMMENT ON COLUMN toada.vinculos.autorizacao_saude_versao IS 'A versão do texto da autorização dos dados de saúde que o responsável aceitou ao confirmar (obrigatória, DEC-091). Fica mesmo quando a saúde continua desligada porque o adolescente a retirou (DEC-145).';
COMMENT ON COLUMN toada.vinculos.autorizacao_saude_em IS 'Quando o responsável aceitou a autorização dos dados de saúde (DEC-091, DEC-145).';

-- A última palavra sobre a permissão foi do próprio adolescente, retirando: ninguém além dele liga de novo (DEC-140,
-- DEC-145).
CREATE OR REPLACE FUNCTION toada.adolescente_retirou(p_pessoa uuid, p_tipo text)
RETURNS boolean
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT coalesce((SELECT NOT c.dado AND c.por = 'pessoa' FROM toada.consentimentos c
                    WHERE c.pessoa_id = p_pessoa AND c.tipo = p_tipo
                    ORDER BY c.registrado_em DESC, c.id LIMIT 1), false);
$fn$;
COMMENT ON FUNCTION toada.adolescente_retirou(uuid, text) IS 'Se o último registro da permissão é o próprio adolescente retirando: então só ele dá de novo (DEC-140, DEC-145).';

CREATE OR REPLACE FUNCTION toada.confirmar_vinculo(p_resp uuid, p_vinculo uuid, p_saude boolean, p_fotos boolean, p_versao text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_v record;
  v_t timestamptz := clock_timestamp();
BEGIN
  SELECT v.id, v.adolescente_id, v.nome_convite, toada.faixa_etaria(p.data_nascimento) AS faixa, p.estado AS conta INTO v_v
    FROM toada.vinculos v JOIN toada.pessoas p ON p.id = v.adolescente_id
   WHERE v.id = p_vinculo AND v.responsavel_id = p_resp AND v.estado = 'convidado' FOR UPDATE OF v, p;
  IF NOT FOUND OR v_v.conta = 'excluindo' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_vinculo'); END IF;
  IF v_v.faixa <> '14-17' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'fez_18'); END IF;
  IF p_saude IS NOT TRUE THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_autorizacao'); END IF;
  IF p_versao IS NULL OR p_versao !~ '^[a-z0-9][a-z0-9._-]{0,39}$' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'versao_invalida'); END IF;

  -- A autorização que o responsável aceitou fica no vínculo, sempre (DEC-091, DEC-145).
  UPDATE toada.vinculos SET estado = 'confirmado', confirmado_em = now(), autorizacao_saude_versao = p_versao, autorizacao_saude_em = v_t
   WHERE id = v_v.id;
  UPDATE toada.pessoas SET estado = 'ativa', nome = coalesce(nome, v_v.nome_convite), atualizada_em = now()
   WHERE id = v_v.adolescente_id AND estado = 'aguardando_responsavel';
  -- A saúde e as fotos que o próprio adolescente retirou continuam desligadas até ele dar de novo (Q-199, DEC-145).
  IF NOT toada.adolescente_retirou(v_v.adolescente_id, 'saude') THEN
    INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, responsavel_id, registrado_em)
    VALUES (v_v.adolescente_id, 'saude', true, p_versao, 'responsavel', p_resp, v_t);
  END IF;
  IF p_fotos IS TRUE AND NOT toada.adolescente_retirou(v_v.adolescente_id, 'fotos') THEN
    INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, responsavel_id, registrado_em)
    VALUES (v_v.adolescente_id, 'fotos', true, p_versao, 'responsavel', p_resp, v_t);
  END IF;
  -- A conferência da idade: por enquanto, a data que o adolescente declarou, e o método fica para a Q-064.
  INSERT INTO toada.afericoes_idade (vinculo_id, metodo, resultado) VALUES (v_v.id, 'autodeclaracao', 'pendente');
  RETURN toada.area_responsavel(p_resp);
END
$fn$;
COMMENT ON FUNCTION toada.confirmar_vinculo(uuid, uuid, boolean, boolean, text) IS 'Workflow 15: o responsável confirma o vínculo com a autorização dos dados de saúde (e, se quiser, a das fotos), registrada no vínculo; a conta do adolescente abre. O que o adolescente retirou continua desligado (DEC-091, DEC-137, DEC-145).';

-- ---------------------------------------------------------------------------------------------------------------
-- 3. O que o responsável dá de novo (Q-203)
-- ---------------------------------------------------------------------------------------------------------------
-- R3: o que retirou qualquer responsável (ele ou um de antes), ou as fotos em aberto; nunca o que o adolescente
-- retirou (DEC-140, DEC-145). O p_resp fica na assinatura: quem chama não muda.
CREATE OR REPLACE FUNCTION toada.responsavel_pode_dar(p_resp uuid, p_pessoa uuid, p_tipo text)
RETURNS boolean
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE WHEN u.tipo IS NULL THEN p_tipo = 'fotos'
              ELSE NOT u.dado AND u.por = 'responsavel' END
    FROM (SELECT p_tipo AS t) x
    LEFT JOIN LATERAL (SELECT c.tipo, c.dado, c.por FROM toada.consentimentos c
                        WHERE c.pessoa_id = p_pessoa AND c.tipo = p_tipo
                        ORDER BY c.registrado_em DESC, c.id LIMIT 1) u ON true;
$fn$;
COMMENT ON FUNCTION toada.responsavel_pode_dar(uuid, uuid, text) IS 'Workflow 15: se o responsável pode dar de novo a permissão: o que um responsável retirou (ele ou um de antes) ou as fotos em aberto; nunca o que o adolescente retirou (DEC-140, DEC-145).';
COMMENT ON FUNCTION toada.mudar_consentimento_responsavel(uuid, uuid, text, boolean, text) IS 'Workflow 15: R3, o responsável retira ou dá de novo as fotos, os avisos e os dados de saúde do adolescente; dá de novo o que um responsável retirou ou as fotos em aberto, nunca o que o adolescente retirou (adolescente_retirou; DEC-135, DEC-140, DEC-145).';

-- ---------------------------------------------------------------------------------------------------------------
-- 4. R4 soma os aparelhos; os meus dados levam o aparelho e a autorização; a limpeza guarda 14 dias
-- ---------------------------------------------------------------------------------------------------------------
-- R e R2 a R5: o de antes (011), com a semana do tempo de uso somando os aparelhos de cada dia (DEC-145).
CREATE OR REPLACE FUNCTION toada.area_responsavel(p_resp uuid)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT jsonb_build_object('ok', true, 'adolescentes', coalesce(jsonb_agg(jsonb_build_object(
           'vinculo_id', v.id, 'estado', v.estado, 'nome', coalesce(p.nome, v.nome_convite), 'idade', toada.idade(p.data_nascimento),
           'conta', p.estado, 'convidado_em', v.convidado_em, 'confirmado_em', v.confirmado_em,
           'consentimentos', CASE WHEN v.estado = 'confirmado' THEN toada.meus_consentimentos(p.id) END,
           'configuracoes', CASE WHEN v.estado = 'confirmado' THEN v.configuracoes END,
           'ajustes', CASE WHEN v.estado = 'confirmado' THEN toada.ajustes_vinculo(v.configuracoes) END,
           'pode_dar', CASE WHEN v.estado = 'confirmado' THEN
             coalesce((SELECT jsonb_agg(t ORDER BY t) FROM unnest(ARRAY['avisos', 'fotos', 'saude']) t
                        WHERE toada.responsavel_pode_dar(p_resp, p.id, t)), '[]'::jsonb) END,
           'tempo_semana', CASE WHEN v.estado = 'confirmado' THEN
             (SELECT jsonb_agg(jsonb_build_object('dia', d.dia,
                       'minutos', least(1440, (SELECT coalesce(sum(t.minutos), 0) FROM toada.tempo_uso t WHERE t.pessoa_id = p.id AND t.dia = d.dia))) ORDER BY d.dia)
                FROM (SELECT (now() AT TIME ZONE 'America/Sao_Paulo')::date - n AS dia FROM generate_series(0, 6) AS n) d) END,
           'apagar_em', CASE WHEN p.estado = 'excluindo' THEN
             (SELECT e.apagar_em FROM toada.exclusoes e WHERE e.pessoa_id = p.id AND e.desfeita_em IS NULL AND e.apagada_em IS NULL
               ORDER BY e.pedida_em DESC LIMIT 1) END)
         ORDER BY v.convidado_em), '[]'::jsonb))
    FROM toada.vinculos v JOIN toada.pessoas p ON p.id = v.adolescente_id
   WHERE v.responsavel_id = p_resp AND v.estado IN ('convidado', 'confirmado')
     AND toada.faixa_etaria(p.data_nascimento) = '14-17';   -- fez 18: some da área já no dia, antes da limpeza
$fn$;
COMMENT ON FUNCTION toada.area_responsavel(uuid) IS 'Workflow 15: os adolescentes vinculados ao responsável, só o que a área mostra: o estado, os consentimentos, os ajustes, a semana do tempo de uso (somando os aparelhos) e, com a conta sendo excluída, quando ela some (arvore.md, R a R5; DEC-137, DEC-140, DEC-145).';

-- Os meus dados: o de antes (011), mais a autorização que o responsável aceitou e o aparelho de cada dia de uso.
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
    'aparelhos', coalesce((SELECT jsonb_agg(jsonb_build_object('aparelho', s.aparelho, 'criada_em', s.criada_em, 'ultimo_uso_em', s.ultimo_uso_em,
                                                                'vale_ate', s.vale_ate, 'encerrada_em', s.encerrada_em) ORDER BY s.criada_em DESC)
                             FROM toada.sessoes s WHERE s.pessoa_id = p.id), '[]'::jsonb))
  FROM toada.pessoas p
 WHERE p.id = p_pessoa
   AND (p.estado <> 'excluindo'
        OR EXISTS (SELECT 1 FROM toada.exclusoes e WHERE e.pessoa_id = p.id AND e.pedida_por = 'responsavel'
                    AND e.desfeita_em IS NULL AND e.apagada_em IS NULL AND e.apagar_em > now()));
$fn$;
COMMENT ON FUNCTION toada.meus_dados(uuid) IS 'Workflow 13: tudo o que o Toada guarda da pessoa (conta, perfil com o histórico, consentimentos com o histórico, o vínculo com o responsável e a autorização que ele aceitou, o tempo de uso por aparelho e os aparelhos), para baixar. Sem hash de token nem de código. Cada grupo acrescenta as suas tabelas (DEC-135, DEC-137, DEC-140, DEC-145).';

-- A limpeza do 011, mais o tempo de uso depois de 14 dias (Q-198).
CREATE OR REPLACE FUNCTION toada.limpeza_diaria()
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_codigos  integer;
  v_sessoes  integer;
  v_contas   integer := 0;
  v_resp     integer;
  v_ip       integer;
  v_18       integer;
  v_90       integer := 0;
  v_tempo    integer;
  v_e        record;
BEGIN
  -- Os códigos de entrada depois de 1 dia (usados, vencidos ou não).
  DELETE FROM toada.codigos_entrada WHERE criado_em < now() - interval '1 day';
  GET DIAGNOSTICS v_codigos = ROW_COUNT;

  -- As sessões encerradas ou vencidas, 30 dias depois (a lista de aparelhos ainda mostra as recentes).
  DELETE FROM toada.sessoes
   WHERE (encerrada_em IS NOT NULL AND encerrada_em < now() - interval '30 days')
      OR vale_ate < now() - interval '30 days'
      OR ultimo_uso_em < now() - interval '120 days';
  GET DIAGNOSTICS v_sessoes = ROW_COUNT;

  -- As contas excluídas, passados os 7 dias para desfazer: apaga a pessoa e, em cascata, tudo o que é dela.
  FOR v_e IN SELECT e.id, e.pessoa_id FROM toada.exclusoes e
              WHERE e.desfeita_em IS NULL AND e.apagada_em IS NULL AND e.apagar_em <= now()
              ORDER BY e.apagar_em LIMIT 500
  LOOP
    DELETE FROM toada.pessoas WHERE id = v_e.pessoa_id;
    UPDATE toada.exclusoes SET apagada_em = now() WHERE id = v_e.id;
    v_contas := v_contas + 1;
  END LOOP;

  -- Aos 18 (DEC-035, DEC-137): o vínculo termina, e a conta que esperava o responsável abre. A faixa já muda sozinha
  -- (toada.faixa_etaria); o app avisa o adolescente, e o responsável deixa de ver a conta.
  UPDATE toada.pessoas p SET nome = v.nome_convite, atualizada_em = now()
    FROM toada.vinculos v
   WHERE p.id = v.adolescente_id AND p.nome IS NULL AND v.nome_convite IS NOT NULL
     AND v.estado IN ('convidado', 'confirmado') AND toada.faixa_etaria(p.data_nascimento) = '18+';
  UPDATE toada.vinculos v SET estado = 'encerrado', encerrado_em = now()
    FROM toada.pessoas p
   WHERE p.id = v.adolescente_id AND v.estado IN ('convidado', 'confirmado') AND toada.faixa_etaria(p.data_nascimento) = '18+';
  GET DIAGNOSTICS v_18 = ROW_COUNT;
  UPDATE toada.pessoas SET estado = 'ativa', atualizada_em = now()
   WHERE estado = 'aguardando_responsavel' AND toada.faixa_etaria(data_nascimento) = '18+';

  -- 90 dias sem responsável (DEC-140): a conta nova que nunca teve a confirmação e a do vínculo encerrado. Os dados
  -- ficaram guardados, sem uso pela Dani, até aqui.
  FOR v_e IN SELECT p.id FROM toada.pessoas p
              WHERE p.estado = 'aguardando_responsavel' AND toada.faixa_etaria(p.data_nascimento) = '14-17'
                AND p.aguardando_desde <= now() - interval '90 days'
                AND p.aviso_sem_responsavel = 7 AND p.aviso_sem_responsavel_em <= now() - interval '7 days'
              ORDER BY p.aguardando_desde LIMIT 500
  LOOP
    -- Confere de novo na hora de apagar: um responsável que confirmou agora mesmo salva a conta.
    DELETE FROM toada.pessoas
     WHERE id = v_e.id AND estado = 'aguardando_responsavel' AND aguardando_desde <= now() - interval '90 days'
       AND aviso_sem_responsavel = 7 AND aviso_sem_responsavel_em <= now() - interval '7 days';
    IF FOUND THEN
      INSERT INTO toada.exclusoes (pessoa_id, pedida_por, apagar_em, apagada_em) VALUES (v_e.id, 'sem_responsavel', now(), now());
      v_90 := v_90 + 1;
    END IF;
  END LOOP;

  -- O responsável que ficou sem vínculo vivo há mais de 1 dia (o adolescente saiu, fez 18, recusou ou ele encerrou):
  -- o e-mail de um terceiro não fica sem finalidade. As sessões dele saem em cascata.
  DELETE FROM toada.responsaveis r
   WHERE r.criado_em < now() - interval '1 day'
     AND NOT EXISTS (SELECT 1 FROM toada.vinculos v WHERE v.responsavel_id = r.id
                      AND (v.estado IN ('convidado', 'confirmado') OR v.encerrado_em > now() - interval '1 day'));
  GET DIAGNOSTICS v_resp = ROW_COUNT;

  -- O tempo de uso guarda só os últimos 14 dias (DEC-145, Q-198): R4 mostra 7, e o resto sai.
  DELETE FROM toada.tempo_uso WHERE dia < (now() AT TIME ZONE 'America/Sao_Paulo')::date - 13;
  GET DIAGNOSTICS v_tempo = ROW_COUNT;

  -- As tentativas por rede depois de 24 horas (DEC-129): o resumo da rede não fica mais que isso.
  DELETE FROM toada.tentativas_ip WHERE criado_em < now() - interval '24 hours';
  GET DIAGNOSTICS v_ip = ROW_COUNT;

  PERFORM toada.marcar_rodada(2::smallint);
  RETURN jsonb_build_object('apagados', jsonb_build_object('codigos', v_codigos, 'sessoes', v_sessoes, 'contas', v_contas, 'responsaveis', v_resp,
                                                           'tentativas_ip', v_ip, 'sem_responsavel', v_90, 'tempo_uso', v_tempo),
                            'vinculos_aos_18', v_18);
END
$fn$;
COMMENT ON FUNCTION toada.limpeza_diaria() IS 'Workflow 02: a limpeza diária. Códigos de entrada depois de 1 dia, sessões encerradas ou vencidas depois de 30 dias, as contas excluídas depois dos 7 dias, o vínculo de quem fez 18 (DEC-137), as contas 90 dias sem responsável (DEC-140), o responsável sem vínculo vivo (DEC-030, DEC-125), o tempo de uso depois de 14 dias (DEC-145) e as tentativas por rede depois de 24 horas (DEC-129). Devolve só contagens.';

REVOKE ALL ON FUNCTION toada.registrar_tempo_uso(uuid, jsonb, text), toada.adolescente_retirou(uuid, text),
  toada.confirmar_vinculo(uuid, uuid, boolean, boolean, text), toada.responsavel_pode_dar(uuid, uuid, text),
  toada.area_responsavel(uuid), toada.meus_dados(uuid), toada.limpeza_diaria() FROM PUBLIC;
