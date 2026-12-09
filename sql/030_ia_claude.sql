-- 030_ia_claude.sql — A IA do Toada é só o Claude (a API da Anthropic): o custo com a escrita no cache (DEC-186).
--
-- O que é: o preço e o uso da IA no jeito da API da Anthropic. Na Anthropic, o usage.input_tokens conta só a entrada
--   que não veio nem foi para o cache; a leitura do cache (cache_read_input_tokens) e a escrita nele
--   (cache_creation_input_tokens) vêm à parte, cada uma com o seu preço. Por isso: a toada.precos_ia ganha a
--   cache_escrita_por_milhao; a toada.uso_ia troca a tokens_cache pela tokens_cache_leitura (sem o limite "até a
--   entrada", que era do provedor anterior) e ganha a tokens_cache_escrita; a toada.anotar_uso_ia passa a receber as quatro
--   contas; a toada.calcular_custo_ia cobra entrada × preço + leitura × preço da leitura + escrita × preço da escrita +
--   saída × preço; a tela Custo de IA e o "Mudar preço" (toada.admin_tela e toada.admin_acao, as do sql/024) mostram e
--   aceitam a escrita no cache. Saem os preços do provedor anterior (os gpt-*; não houve uso real) e entram os do claude-sonnet-5-5 e do
--   claude-haiku-5-5 (o guia da API da Anthropic, lido em 09/12/2026; o Jean confere na página de preços e muda em
--   Custo de IA). A porta da IA diz Anthropic e, de 14 a 17, fecha até a chave ia_14_a_17 ligar (seção 5, Q-250).
-- Quem usa: quem chama a IA (anotar_uso_ia), o 77 (calcular_custo_ia), o 76 (Custo de IA, mudar_preco) e a porta da
--   IA (pode_ir_a_ia). O teste é o testes/sql/ia_claude.sql.
-- Pode rodar de novo: sim (IF NOT EXISTS, a troca de nome e de CHECK só quando falta, CREATE OR REPLACE, os preços
--   só entram onde o modelo ainda não tem preço, para nunca passar por cima do que o Jean mudou na tela).
-- Esquema: toada. Dono: toada_n8n. Sem dado pessoal novo: a uso_ia continua só com a função, o modelo e os números de
--   tokens, nunca o texto, a foto nem a resposta.
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. O preço: a escrita no cache
-- ---------------------------------------------------------------------------------------------------------------
ALTER TABLE toada.precos_ia ADD COLUMN IF NOT EXISTS cache_escrita_por_milhao numeric(10,4) CHECK (cache_escrita_por_milhao >= 0);
COMMENT ON TABLE  toada.precos_ia IS 'O preço de cada modelo do Claude em dólar por milhão de tokens, que o Jean muda em Custo de IA (nível 2) quando a Anthropic muda o preço (DEC-186).';
COMMENT ON COLUMN toada.precos_ia.modelo IS 'O nome do modelo, como a Anthropic devolve no campo model da resposta (claude-sonnet-5-5, claude-haiku-5-5).';
COMMENT ON COLUMN toada.precos_ia.entrada_por_milhao IS 'Dólares por milhão de tokens de entrada que não vieram nem foram para o cache (usage.input_tokens).';
COMMENT ON COLUMN toada.precos_ia.saida_por_milhao IS 'Dólares por milhão de tokens de saída (usage.output_tokens, que já conta o raciocínio).';
COMMENT ON COLUMN toada.precos_ia.cache_por_milhao IS 'Dólares por milhão de tokens lidos do cache (usage.cache_read_input_tokens); vazio: o mesmo preço da entrada.';
COMMENT ON COLUMN toada.precos_ia.cache_escrita_por_milhao IS 'Dólares por milhão de tokens escritos no cache de 5 minutos (usage.cache_creation_input_tokens); vazio: o mesmo preço da entrada (modelo sem cache).';

-- Os preços do provedor anterior saem: a IA do Toada é só o Claude, e nenhuma chamada de verdade foi feita (DEC-186).
DELETE FROM toada.precos_ia WHERE modelo LIKE 'gpt-%' OR modelo ~ '^o[0-9]';

-- Os preços do guia da API da Anthropic, lidos em 09/12/2026 (por milhão de tokens, em dólar): o Sonnet 5.5, entrada
-- 2,00, saída 10,00, leitura do cache 0,10 e escrita (5 min) 2,50; o Haiku 5.5, entrada 0,10, saída 0,50, leitura 0,01
-- e escrita (5 min) 0,125, até 100 mil tokens de pedido (o caso do Toada: o Haiku fica no simples, pedidos curtos).
-- Acima de 100 mil tokens de pedido, o Haiku 5.5 custa 0,50 de entrada e 2,50 de saída; esta tabela não guarda essa
-- faixa, e um pedido assim seria contado pelo preço de baixo. Só entram onde o modelo ainda não tem preço.
INSERT INTO toada.precos_ia (modelo, entrada_por_milhao, saida_por_milhao, cache_por_milhao, cache_escrita_por_milhao)
VALUES ('claude-sonnet-5-5', 2.00, 10.00, 0.10, 2.50),
       ('claude-haiku-5-5', 0.10, 0.50, 0.01, 0.125)
ON CONFLICT (modelo) DO NOTHING;

-- ---------------------------------------------------------------------------------------------------------------
-- 2. O uso: a leitura e a escrita no cache, à parte da entrada
-- ---------------------------------------------------------------------------------------------------------------
-- No provedor anterior, o cache era uma parte da entrada (o CHECK tokens_cache <= tokens_entrada). Na Anthropic, a entrada, a
-- leitura e a escrita no cache são três números separados: o CHECK sai, e a coluna passa a dizer o que é.
DO $do$
DECLARE r record;
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'toada' AND table_name = 'uso_ia' AND column_name = 'tokens_cache') THEN
    ALTER TABLE toada.uso_ia RENAME COLUMN tokens_cache TO tokens_cache_leitura;
  END IF;
  FOR r IN SELECT c.conname FROM pg_constraint c
            WHERE c.conrelid = 'toada.uso_ia'::regclass AND c.contype = 'c'
              AND pg_get_constraintdef(c.oid) LIKE '%tokens_cache_leitura%' AND pg_get_constraintdef(c.oid) LIKE '%tokens_entrada%' LOOP
    EXECUTE format('ALTER TABLE toada.uso_ia DROP CONSTRAINT %I', r.conname);
  END LOOP;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c WHERE c.conrelid = 'toada.uso_ia'::regclass AND c.conname = 'uso_ia_cache_leitura_check') THEN
    ALTER TABLE toada.uso_ia ADD CONSTRAINT uso_ia_cache_leitura_check CHECK (tokens_cache_leitura >= 0);
  END IF;
END
$do$;
ALTER TABLE toada.uso_ia ADD COLUMN IF NOT EXISTS tokens_cache_escrita integer NOT NULL DEFAULT 0 CHECK (tokens_cache_escrita >= 0);
COMMENT ON TABLE  toada.uso_ia IS 'Uma linha por chamada à IA (a API da Anthropic, DEC-186): só a função, o modelo e os tokens que a resposta devolve no usage; nunca o texto, a foto nem a resposta. Gravada pelos workflows que chamam a IA (o 20 e o 22 primeiro; depois o 31, 48, 50, 61, 64, 65 e 66); fica 13 meses.';
COMMENT ON COLUMN toada.uso_ia.modelo IS 'O modelo usado, como a resposta devolve no campo model.';
COMMENT ON COLUMN toada.uso_ia.tokens_entrada IS 'Os tokens de entrada que não vieram nem foram para o cache (usage.input_tokens).';
COMMENT ON COLUMN toada.uso_ia.tokens_cache_leitura IS 'Os tokens lidos do cache (usage.cache_read_input_tokens): o fixo que veio pronto, bem mais barato. É a conferência do cache (DEC-178): a 2ª mensagem no prazo tem de vir com pelo menos o fixo.';
COMMENT ON COLUMN toada.uso_ia.tokens_cache_escrita IS 'Os tokens escritos no cache (usage.cache_creation_input_tokens): a 1ª chamada depois de 5 minutos sem uso, um pouco mais cara que a entrada.';
COMMENT ON COLUMN toada.uso_ia.tokens_saida IS 'Os tokens de saída (usage.output_tokens, que já conta o raciocínio).';

-- ---------------------------------------------------------------------------------------------------------------
-- 3. Anotar o uso e somar o custo
-- ---------------------------------------------------------------------------------------------------------------
-- A versão de 6 argumentos (a do sql/016, com o cache dentro da entrada) sai: nenhum workflow a chamava ainda.
DROP FUNCTION IF EXISTS toada.anotar_uso_ia(uuid, text, text, integer, integer, integer);

CREATE OR REPLACE FUNCTION toada.anotar_uso_ia(p_pessoa uuid, p_funcao text, p_modelo text, p_entrada integer,
                                               p_cache_leitura integer, p_cache_escrita integer, p_saida integer)
RETURNS void
LANGUAGE sql
SET search_path = toada, public
AS $fn$
  INSERT INTO toada.uso_ia (pessoa_id, funcao, modelo, tokens_entrada, tokens_cache_leitura, tokens_cache_escrita, tokens_saida)
  VALUES (p_pessoa, p_funcao, lower(p_modelo), greatest(coalesce(p_entrada, 0), 0), greatest(coalesce(p_cache_leitura, 0), 0),
          greatest(coalesce(p_cache_escrita, 0), 0), greatest(coalesce(p_saida, 0), 0));
$fn$;
COMMENT ON FUNCTION toada.anotar_uso_ia(uuid, text, text, integer, integer, integer, integer) IS 'Quem chama a IA anota o usage da resposta da Anthropic (nunca o texto): input_tokens, cache_read_input_tokens, cache_creation_input_tokens e output_tokens, nessa ordem, mesmo quando a resposta não serve. O 77 calcula o custo (DEC-186).';

CREATE OR REPLACE FUNCTION toada.calcular_custo_ia()
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_n integer;
  v_x integer;
BEGIN
  -- Os quatro números são separados (DEC-186): a entrada, a leitura e a escrita no cache, e a saída. Sem o preço da
  -- leitura ou da escrita, vale o da entrada.
  UPDATE toada.uso_ia u
     SET custo_usd = round((u.tokens_entrada * r.entrada_por_milhao
                            + u.tokens_cache_leitura * coalesce(r.cache_por_milhao, r.entrada_por_milhao)
                            + u.tokens_cache_escrita * coalesce(r.cache_escrita_por_milhao, r.entrada_por_milhao)
                            + u.tokens_saida * r.saida_por_milhao) / 1000000.0, 6)
    FROM toada.precos_ia r
   WHERE u.custo_usd IS NULL AND r.modelo = u.modelo;
  GET DIAGNOSTICS v_n = ROW_COUNT;
  -- O uso fica 13 meses (o mês corrente e o mesmo mês do ano anterior, para comparar).
  DELETE FROM toada.uso_ia WHERE em < now() - interval '13 months';
  GET DIAGNOSTICS v_x = ROW_COUNT;
  PERFORM toada.marcar_rodada(77::smallint);
  RETURN jsonb_build_object('ok', true, 'calculadas', v_n, 'apagadas', v_x,
    'sem_preco', (SELECT count(*) FROM toada.uso_ia u WHERE u.custo_usd IS NULL));
END
$fn$;
COMMENT ON FUNCTION toada.calcular_custo_ia() IS 'Workflow 77, todo dia de madrugada: o custo de cada chamada (entrada, leitura e escrita no cache e saída, cada uma com o seu preço; DEC-186), apaga o uso de mais de 13 meses e marca a rodada.';

-- ---------------------------------------------------------------------------------------------------------------
-- 4. As telas do administrador (a do sql/024; muda só o Custo de IA: os preços com a escrita no cache e o uso do cache
--    no mês)
-- ---------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION toada.admin_tela(p_tela text, p_param jsonb)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  p     jsonb := coalesce(p_param, '{}'::jsonb);
  v_id  uuid;
  v_r   jsonb;
  v_mes timestamptz := toada.admin_mes();
  v_cus numeric;
  v_atv bigint;
BEGIN
  CASE p_tela
  WHEN 'hoje' THEN
    v_cus := toada.admin_custo_mes();
    v_atv := toada.admin_ativas_semana();
    RETURN jsonb_build_object('ok', true,
      'rotinas', coalesce((SELECT jsonb_agg(jsonb_build_object('workflow', e.workflow, 'ultima', e.atualizado_em,
                   'atrasada', e.atualizado_em < now() - interval '26 hours') ORDER BY e.workflow)
                   FROM toada.estado_workflows e WHERE e.chave = 'ultima_rodada'), '[]'::jsonb),
      'espera', jsonb_build_object(
        'falhas_abertas', (SELECT count(*) FROM toada.falhas f WHERE f.resolvida_em IS NULL),
        'pedidos_acesso', (SELECT count(*) FROM toada.pedidos_acesso a WHERE a.estado = 'esperando'),
        'textos_rascunho', (SELECT count(*) FROM toada.textos_fixos t WHERE t.estado = 'rascunho'),
        -- Só a versão que vale de cada protocolo (a aprovada mais nova): uma aprovação antiga não conta.
        'protocolos_revisao', (SELECT count(*) FROM toada.protocolos_vigentes r
                                WHERE r.aprovado_em IS NOT NULL AND r.aprovado_em + interval '1 year' < now() + interval '30 days')),
      'numeros', jsonb_build_object(
        'ativas_semana', v_atv,
        'novas_semana', (SELECT count(*) FROM toada.pessoas x WHERE x.criada_em > now() - interval '7 days'),
        'pausadas', (SELECT count(*) FROM toada.pessoas x WHERE x.estado = 'pausada')),
      'mes', jsonb_build_object(
        'aceitos', (SELECT count(*) FROM toada.admin_registro g WHERE g.evento = 'pedido_aceito' AND g.em >= v_mes),
        'recusados', (SELECT count(*) FROM toada.admin_registro g WHERE g.evento = 'pedido_recusado' AND g.em >= v_mes),
        'contas', (SELECT count(*) FROM toada.pessoas x WHERE x.criada_em >= v_mes),
        'custo_usd', round(v_cus, 2),
        'custo_por_ativa_usd', CASE WHEN v_atv > 0 THEN round(v_cus / v_atv, 2) END),
      -- Os sinais de segurança dos últimos 7 dias, somados e sem pessoa (sql/024); de 1 a 4, "menos de 5".
      'seguranca', toada.admin_pouco((SELECT count(*) FROM toada.eventos_seguranca e WHERE e.em > now() - interval '7 days')),
      'modo_profissional', (SELECT c.ligada FROM toada.admin_chaves c WHERE c.chave = 'modo_profissional'));

  WHEN 'pedidos' THEN
    RETURN jsonb_build_object('ok', true) || toada.admin_pedidos();

  WHEN 'pessoas' THEN
    RETURN jsonb_build_object('ok', true, 'pessoas', coalesce((SELECT jsonb_agg(x ORDER BY x->>'email') FROM (
      SELECT jsonb_build_object('id', q.id, 'email', q.email, 'faixa', toada.admin_faixa(q.data_nascimento),
               'estado', q.estado, 'criada_em', q.criada_em, 'ultimo_uso', toada.admin_ultimo_uso(q.id)) AS x
        FROM toada.pessoas q
       WHERE (coalesce(p->>'busca', '') = '' OR strpos(q.email, lower(trim(p->>'busca'))) > 0)
         AND CASE coalesce(p->>'filtro', '')
               WHEN '' THEN true
               WHEN 'ativas' THEN q.estado IN ('ativa', 'aguardando_responsavel')
               WHEN 'pausadas' THEN q.estado = 'pausada'
               WHEN 'excluindo' THEN q.estado = 'excluindo'
               WHEN '14_17' THEN toada.admin_faixa(q.data_nascimento) = '14-17'
               ELSE false END
       ORDER BY q.email LIMIT 50) s), '[]'::jsonb));

  WHEN 'pessoa' THEN
    v_id := (p->>'id')::uuid;
    SELECT jsonb_build_object('ok', true,
             'id', q.id, 'email', q.email, 'nome', q.nome, 'faixa', toada.admin_faixa(q.data_nascimento),
             'estado', q.estado, 'criada_em', q.criada_em, 'ultimo_uso', toada.admin_ultimo_uso(q.id),
             'aceito_em', q.aceito_em, 'pausada_em', q.pausada_em, 'pausa_motivo', q.pausa_motivo,
             'apagar_em', (SELECT e.apagar_em FROM toada.exclusoes e WHERE e.pessoa_id = q.id AND e.desfeita_em IS NULL AND e.apagada_em IS NULL ORDER BY e.apagar_em DESC LIMIT 1),
             'uso', jsonb_build_object(
               'pesagens', (SELECT count(*) FROM toada.pesagens w WHERE w.pessoa_id = q.id),
               'mensagens_ia_mes', (SELECT count(*) FROM toada.uso_ia u WHERE u.pessoa_id = q.id AND u.funcao = 'conversa' AND u.em >= v_mes)),
             'custo_mes_usd', round((SELECT coalesce(sum(u.custo_usd), 0) FROM toada.uso_ia u WHERE u.pessoa_id = q.id AND u.em >= v_mes), 2))
      INTO v_r FROM toada.pessoas q WHERE q.id = v_id;
    RETURN coalesce(v_r, jsonb_build_object('ok', false, 'motivo', 'sem_pessoa'));

  WHEN 'custo' THEN
    v_cus := toada.admin_custo_mes();
    v_atv := toada.admin_ativas_semana();
    RETURN jsonb_build_object('ok', true,
      'total_usd', round(v_cus, 2),
      'dolar', (SELECT d.em_real FROM toada.dolar d),
      'total_brl', round(v_cus * (SELECT d.em_real FROM toada.dolar d), 2),
      'por_ativa_usd', CASE WHEN v_atv > 0 THEN round(v_cus / v_atv, 2) END,
      'por_funcao', coalesce((SELECT jsonb_object_agg(f, c) FROM (SELECT u.funcao f, round(sum(u.custo_usd), 2) c FROM toada.uso_ia u
                     WHERE u.em >= v_mes AND u.custo_usd IS NOT NULL GROUP BY u.funcao) s), '{}'::jsonb),
      'por_modelo', coalesce((SELECT jsonb_object_agg(m, c) FROM (SELECT u.modelo m, round(sum(u.custo_usd), 2) c FROM toada.uso_ia u
                     WHERE u.em >= v_mes AND u.custo_usd IS NOT NULL GROUP BY u.modelo) s), '{}'::jsonb),
      'por_semana', coalesce((SELECT jsonb_agg(jsonb_build_object('semana', w, 'usd', c) ORDER BY w) FROM (
                     SELECT date_trunc('week', u.em AT TIME ZONE 'America/Sao_Paulo')::date w, round(sum(u.custo_usd), 2) c
                       FROM toada.uso_ia u WHERE u.em > now() - interval '8 weeks' AND u.custo_usd IS NOT NULL GROUP BY 1) s), '[]'::jsonb),
      -- O cache no mês (DEC-178, DEC-186): os tokens lidos, os escritos e os de entrada sem cache, somados. Só números.
      'cache_mes', (SELECT jsonb_build_object('leitura', coalesce(sum(u.tokens_cache_leitura), 0),
                     'escrita', coalesce(sum(u.tokens_cache_escrita), 0), 'entrada', coalesce(sum(u.tokens_entrada), 0))
                      FROM toada.uso_ia u WHERE u.em >= v_mes),
      'sem_preco', (SELECT count(DISTINCT u.modelo) FROM toada.uso_ia u WHERE u.custo_usd IS NULL
                      AND NOT EXISTS (SELECT 1 FROM toada.precos_ia r WHERE r.modelo = u.modelo)),
      'precos', coalesce((SELECT jsonb_agg(jsonb_build_object('modelo', r.modelo, 'entrada', r.entrada_por_milhao,
                     'saida', r.saida_por_milhao, 'cache', r.cache_por_milhao, 'cache_escrita', r.cache_escrita_por_milhao,
                     'mudado_em', r.mudado_em) ORDER BY r.modelo) FROM toada.precos_ia r), '[]'::jsonb));

  WHEN 'custo_pessoas' THEN
    RETURN jsonb_build_object('ok', true, 'pessoas', coalesce((SELECT jsonb_agg(x ORDER BY (x->>'usd')::numeric DESC) FROM (
      SELECT jsonb_build_object('id', q.id, 'email', q.email, 'usd', round(sum(u.custo_usd), 2),
               'fotos', count(*) FILTER (WHERE u.funcao = 'foto'), 'mensagens', count(*) FILTER (WHERE u.funcao = 'conversa')) AS x
        FROM toada.uso_ia u JOIN toada.pessoas q ON q.id = u.pessoa_id
       WHERE u.em >= v_mes AND u.custo_usd IS NOT NULL
       GROUP BY q.id, q.email ORDER BY sum(u.custo_usd) DESC LIMIT 20) s), '[]'::jsonb));

  WHEN 'falhas' THEN
    RETURN jsonb_build_object('ok', true, 'falhas', coalesce((SELECT jsonb_agg(jsonb_build_object('id', f.id, 'workflow', f.workflow,
             'workflow_nome', f.workflow_nome, 'tipo', f.tipo, 'ultima_em', f.ultima_em, 'vezes', f.vezes, 'resolvida_em', f.resolvida_em)
             ORDER BY f.resolvida_em IS NOT NULL, f.ultima_em DESC)
        FROM toada.falhas f WHERE f.resolvida_em IS NULL OR f.resolvida_em > now() - interval '30 days'), '[]'::jsonb));

  WHEN 'falha' THEN
    SELECT jsonb_build_object('ok', true, 'id', f.id, 'workflow', f.workflow, 'workflow_nome', f.workflow_nome, 'no', f.no,
             'tipo', f.tipo, 'primeira_em', f.primeira_em, 'ultima_em', f.ultima_em, 'vezes', f.vezes, 'resolvida_em', f.resolvida_em)
      INTO v_r FROM toada.falhas f WHERE f.id = (p->>'id')::bigint;
    RETURN coalesce(v_r, jsonb_build_object('ok', false, 'motivo', 'sem_falha'));

  WHEN 'seguranca' THEN
    -- Só números, sem ninguém (sql/024, administrador.md).
    RETURN toada.admin_seguranca();

  WHEN 'textos' THEN
    -- Uma linha por chave (a lista não repete o texto). A versão em uso é a da faixa todas, ou da única que houver; o
    -- rascunho, de qualquer faixa; faixas diz quais existem. A página do texto (AT2) separa as faixas (sql/024).
    RETURN jsonb_build_object('ok', true, 'textos', coalesce((SELECT jsonb_agg(x ORDER BY x->>'chave') FROM (
      SELECT jsonb_build_object('chave', c.chave, 'tipo', c.tipo, 'faixas', c.faixas,
               'versao_em_uso', (SELECT max(t.versao) FROM toada.textos_fixos t WHERE t.chave = c.chave AND t.faixa = c.base AND t.estado = 'publicada'),
               'publicado_em', (SELECT max(t.publicado_em) FROM toada.textos_fixos t WHERE t.chave = c.chave AND t.faixa = c.base),
               'rascunho', EXISTS (SELECT 1 FROM toada.textos_fixos t WHERE t.chave = c.chave AND t.estado = 'rascunho')) AS x
        FROM (SELECT t.chave, min(t.tipo) AS tipo, jsonb_agg(DISTINCT t.faixa ORDER BY t.faixa) AS faixas,
                     CASE WHEN bool_or(t.faixa = 'todas') THEN 'todas' ELSE min(t.faixa) END AS base
                FROM toada.textos_fixos t GROUP BY t.chave) c) s), '[]'::jsonb));

  WHEN 'texto' THEN
    RETURN jsonb_build_object('ok', true, 'chave', p->>'chave', 'versoes', coalesce((SELECT jsonb_agg(jsonb_build_object('id', t.id,
             'versao', t.versao, 'faixa', t.faixa, 'texto', t.texto, 'estado', t.estado, 'criado_em', t.criado_em,
             'publicado_em', t.publicado_em) ORDER BY t.versao DESC, t.faixa)
        FROM toada.textos_fixos t WHERE t.chave = p->>'chave'), '[]'::jsonb));

  WHEN 'sistema' THEN
    RETURN jsonb_build_object('ok', true,
      'aparelhos', coalesce((SELECT jsonb_agg(jsonb_build_object('id', l.id, 'aparelho', l.aparelho, 'criada_em', l.criada_em,
                     'ultimo_uso', l.ultimo_uso_em) ORDER BY l.ultimo_uso_em DESC)
                     FROM toada.admin_lembrancas l WHERE l.esquecida_em IS NULL), '[]'::jsonb),
      'sessoes', coalesce((SELECT jsonb_agg(jsonb_build_object('aparelho', s.aparelho, 'criada_em', s.criada_em,
                     'ultimo_uso', s.ultimo_uso_em) ORDER BY s.ultimo_uso_em DESC)
                     FROM toada.admin_sessoes s WHERE s.encerrada_em IS NULL AND s.criada_em > now() - interval '8 hours'
                       AND s.ultimo_uso_em > now() - interval '30 minutes'), '[]'::jsonb),
      'registro', coalesce((SELECT jsonb_agg(jsonb_build_object('em', g.em, 'evento', g.evento, 'aparelho', g.aparelho) ORDER BY g.em DESC)
                     FROM (SELECT * FROM toada.admin_registro ORDER BY em DESC LIMIT 100) g), '[]'::jsonb),
      'chaves', (SELECT jsonb_object_agg(c.chave, jsonb_build_object('ligada', c.ligada, 'mudada_em', c.mudada_em)) FROM toada.admin_chaves c),
      -- O que o Modo profissional mostraria (DEC-052): os protocolos dele aprovados e os que faltam.
      'profissional', jsonb_build_object(
        -- Um título por protocolo: aprovado é o que tem versão vigente; falta é o que está em uso sem nenhuma aprovada.
        'aprovados', coalesce((SELECT jsonb_agg(r.titulo ORDER BY r.titulo) FROM toada.protocolos_vigentes r
                       WHERE r.modo_profissional), '[]'::jsonb),
        'faltam', coalesce((SELECT jsonb_agg(u.titulo ORDER BY u.titulo)
                       FROM (SELECT DISTINCT ON (id) * FROM toada.protocolos WHERE retirado_em IS NULL ORDER BY id, versao_ordem DESC) u
                      WHERE u.modo_profissional AND NOT EXISTS (SELECT 1 FROM toada.protocolos_vigentes v WHERE v.id = u.id)), '[]'::jsonb)));

  ELSE
    RETURN jsonb_build_object('ok', false, 'motivo', 'tela_desconhecida');
  END CASE;
EXCEPTION WHEN invalid_text_representation OR numeric_value_out_of_range THEN
  -- Um id que não é número nem uuid: o mesmo que não achar.
  RETURN jsonb_build_object('ok', false, 'motivo', 'pedido_invalido');
END
$fn$;
COMMENT ON FUNCTION toada.admin_tela(text, jsonb) IS 'Workflow 76 (POST /admin/tela): o que cada tela do administrador mostra. Nunca saúde, conversa nem alerta de uma pessoa (administrador.md, DEC-157); a Segurança só com números somados (sql/024, DEC-180); o Custo de IA com a leitura e a escrita no cache (sql/030, DEC-186). Só depois da toada.admin_porteiro.';

-- As ações do administrador (workflow 76), recriadas a partir do sql/024: só o mudar_preco muda (a escrita no cache).
CREATE OR REPLACE FUNCTION toada.admin_acao(p_acao text, p_param jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  p     jsonb := coalesce(p_param, '{}'::jsonb);
  v_q   toada.pessoas%ROWTYPE;
  v_r   jsonb;
  v_n   integer;
  v_t   toada.textos_fixos%ROWTYPE;
BEGIN
  CASE p_acao
  WHEN 'aceitar_pedido', 'recusar_pedido' THEN
    RETURN toada.admin_decidir_pedido((p->>'id')::bigint, p_acao = 'aceitar_pedido');

  WHEN 'pausar', 'reativar', 'mandar_dados', 'excluir_pessoa' THEN
    SELECT * INTO v_q FROM toada.pessoas WHERE id = (p->>'id')::uuid FOR UPDATE;
    IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_pessoa'); END IF;
    IF p_acao = 'pausar' THEN
      -- Só a conta ativa pausa (a de 14 a 17 que espera o responsável segue o relógio dos 90 dias, DEC-143).
      IF v_q.estado <> 'ativa' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'estado_nao_permite'); END IF;
      IF length(trim(coalesce(p->>'motivo', ''))) NOT BETWEEN 1 AND 200 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'motivo_invalido'); END IF;
      UPDATE toada.pessoas SET estado = 'pausada', pausada_em = now(), pausa_motivo = trim(p->>'motivo'), atualizada_em = now() WHERE id = v_q.id;
      INSERT INTO toada.admin_registro (evento) VALUES ('pessoa_pausada');
      RETURN jsonb_build_object('ok', true, 'aviso', jsonb_build_object('tipo', 'pausa', 'para', v_q.email));
    ELSIF p_acao = 'reativar' THEN
      IF v_q.estado <> 'pausada' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'estado_nao_permite'); END IF;
      -- De 14 a 17 sem vínculo confirmado (encerrado durante a pausa), volta a esperar o responsável, nunca ativa.
      UPDATE toada.pessoas
         SET estado = CASE WHEN toada.faixa_etaria(v_q.data_nascimento) = '14-17'
                            AND NOT EXISTS (SELECT 1 FROM toada.vinculos v WHERE v.adolescente_id = v_q.id AND v.estado = 'confirmado')
                           THEN 'aguardando_responsavel' ELSE 'ativa' END,
             pausada_em = NULL, pausa_motivo = NULL, atualizada_em = now()
       WHERE id = v_q.id;
      INSERT INTO toada.admin_registro (evento) VALUES ('pessoa_reativada');
      SELECT estado INTO v_q.estado FROM toada.pessoas WHERE id = v_q.id;
      -- O estado novo vai ao 76 (o texto do e-mail muda quando a conta volta a esperar o responsável) e à tela.
      RETURN jsonb_build_object('ok', true, 'estado', v_q.estado,
               'aviso', jsonb_build_object('tipo', 'reativacao', 'para', v_q.email, 'estado', v_q.estado));
    ELSIF p_acao = 'mandar_dados' THEN
      IF v_q.estado = 'excluindo' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'estado_nao_permite'); END IF;
      INSERT INTO toada.admin_registro (evento) VALUES ('dados_enviados');
      -- Os dados vão só ao e-mail da própria conta (o mesmo arquivo de "Baixar meus dados", DEC-135).
      RETURN jsonb_build_object('ok', true, 'aviso', jsonb_build_object('tipo', 'dados', 'para', v_q.email, 'dados', toada.meus_dados(v_q.id)));
    ELSE
      IF p->>'confirmacao' IS DISTINCT FROM 'EXCLUIR' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'confirmacao_errada'); END IF;
      v_r := toada.pedir_exclusao(v_q.id, 'administrador');
      IF NOT (v_r->>'ok')::boolean THEN RETURN v_r; END IF;
      -- Como no workflow 14: as sessões só saem depois que o e-mail com o "Desfazer" sai (o 76 chama a
      -- toada.encerrar_sessoes); se o e-mail não sai, o 76 desfaz o pedido (toada.desfazer_exclusao).
      INSERT INTO toada.admin_registro (evento) VALUES ('exclusao_pedida');
      RETURN jsonb_build_object('ok', true, 'aviso', jsonb_build_object('tipo', 'exclusao', 'para', v_r->>'email', 'pessoa_id', v_q.id,
               'codigo_desfazer', v_r->>'codigo_desfazer', 'apagar_em', v_r->'apagar_em'));
    END IF;

  WHEN 'resolver_falha', 'reabrir_falha' THEN
    UPDATE toada.falhas SET resolvida_em = CASE WHEN p_acao = 'resolver_falha' THEN now() END
     WHERE id = (p->>'id')::bigint AND (resolvida_em IS NULL) = (p_acao = 'resolver_falha');
    GET DIAGNOSTICS v_n = ROW_COUNT;
    IF v_n = 0 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_falha'); END IF;
    INSERT INTO toada.admin_registro (evento, detalhe) VALUES (CASE WHEN p_acao = 'resolver_falha' THEN 'falha_resolvida' ELSE 'falha_reaberta' END,
      jsonb_build_object('falha', (p->>'id')::bigint));
    RETURN jsonb_build_object('ok', true);

  WHEN 'mudar_preco' THEN
    -- A leitura do cache ('cache') e a escrita nele ('cache_escrita') podem ficar vazias: vale o preço da entrada.
    IF coalesce(p->>'modelo', '') !~ '^[a-z0-9._-]{1,60}$'
       OR coalesce(p->>'entrada', '') !~ '^[0-9]{1,5}(\.[0-9]{1,4})?$' OR coalesce(p->>'saida', '') !~ '^[0-9]{1,5}(\.[0-9]{1,4})?$'
       OR coalesce(p->>'cache', '') !~ '^([0-9]{1,5}(\.[0-9]{1,4})?)?$'
       OR coalesce(p->>'cache_escrita', '') !~ '^([0-9]{1,5}(\.[0-9]{1,4})?)?$' THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'preco_invalido');
    END IF;
    INSERT INTO toada.precos_ia (modelo, entrada_por_milhao, saida_por_milhao, cache_por_milhao, cache_escrita_por_milhao)
    VALUES (p->>'modelo', (p->>'entrada')::numeric, (p->>'saida')::numeric, nullif(p->>'cache', '')::numeric,
            nullif(p->>'cache_escrita', '')::numeric)
    ON CONFLICT (modelo) DO UPDATE SET entrada_por_milhao = EXCLUDED.entrada_por_milhao, saida_por_milhao = EXCLUDED.saida_por_milhao,
                                       cache_por_milhao = EXCLUDED.cache_por_milhao,
                                       cache_escrita_por_milhao = EXCLUDED.cache_escrita_por_milhao, mudado_em = now();
    INSERT INTO toada.admin_registro (evento, detalhe) VALUES ('preco_ia_mudado', jsonb_build_object('modelo', p->>'modelo'));
    RETURN jsonb_build_object('ok', true);

  WHEN 'mudar_dolar' THEN
    IF coalesce(p->>'em_real', '') !~ '^[0-9]{1,3}(\.[0-9]{1,4})?$' OR (p->>'em_real')::numeric <= 0 THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'dolar_invalido');
    END IF;
    INSERT INTO toada.dolar (em_real) VALUES ((p->>'em_real')::numeric)
    ON CONFLICT (um) DO UPDATE SET em_real = EXCLUDED.em_real, mudado_em = now();
    INSERT INTO toada.admin_registro (evento) VALUES ('dolar_mudado');
    RETURN jsonb_build_object('ok', true);

  WHEN 'novo_texto' THEN
    -- A versão nova fica como rascunho até "Publicar" (nível 3). Um rascunho por texto e faixa: o novo troca o anterior.
    IF coalesce(p->>'chave', '') !~ '^[a-z0-9_.]{1,80}$' OR coalesce(p->>'faixa', 'todas') NOT IN ('todas', 'adulto', '14_17')
       OR length(coalesce(p->>'texto', '')) NOT BETWEEN 1 AND 20000 THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'texto_invalido');
    END IF;
    SELECT * INTO v_t FROM toada.textos_fixos WHERE chave = p->>'chave' ORDER BY versao DESC LIMIT 1;
    IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_texto'); END IF;
    DELETE FROM toada.textos_fixos WHERE chave = p->>'chave' AND faixa = coalesce(p->>'faixa', 'todas') AND estado = 'rascunho';
    INSERT INTO toada.textos_fixos (chave, versao, tipo, faixa, texto, estado)
    VALUES (p->>'chave', (SELECT coalesce(max(t.versao), 0) + 1 FROM toada.textos_fixos t WHERE t.chave = p->>'chave' AND t.estado = 'publicada'),
            v_t.tipo, coalesce(p->>'faixa', 'todas'), p->>'texto', 'rascunho');
    INSERT INTO toada.admin_registro (evento, detalhe) VALUES ('texto_rascunho', jsonb_build_object('chave', p->>'chave'));
    RETURN jsonb_build_object('ok', true);

  WHEN 'publicar_texto' THEN
    -- Nível 3: digitar o nome do texto (DEC-089).
    SELECT * INTO v_t FROM toada.textos_fixos WHERE id = (p->>'id')::bigint AND estado = 'rascunho' FOR UPDATE;
    IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_rascunho'); END IF;
    IF p->>'confirmacao' IS DISTINCT FROM v_t.chave THEN RETURN jsonb_build_object('ok', false, 'motivo', 'confirmacao_errada'); END IF;
    -- A de todas só sai depois da de 14 a 17, quando a chave tem versão de 14 a 17: senão o adolescente passaria a
    -- receber o texto de adulto, porque a publicada de todas vence o rascunho da faixa (sql/024, toada.texto_fixo).
    IF v_t.faixa = 'todas'
       AND EXISTS (SELECT 1 FROM toada.textos_fixos t WHERE t.chave = v_t.chave AND t.faixa = '14_17')
       AND NOT EXISTS (SELECT 1 FROM toada.textos_fixos t WHERE t.chave = v_t.chave AND t.faixa = '14_17' AND t.estado = 'publicada') THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'publicar_14_17_antes');
    END IF;
    UPDATE toada.textos_fixos SET estado = 'publicada', publicado_em = now() WHERE id = v_t.id;
    INSERT INTO toada.admin_registro (evento, detalhe) VALUES ('texto_publicado', jsonb_build_object('chave', v_t.chave, 'versao', v_t.versao));
    RETURN jsonb_build_object('ok', true);

  WHEN 'esquecer_aparelho' THEN
    UPDATE toada.admin_lembrancas SET esquecida_em = now() WHERE id = (p->>'id')::bigint AND esquecida_em IS NULL;
    GET DIAGNOSTICS v_n = ROW_COUNT;
    IF v_n = 0 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_aparelho'); END IF;
    UPDATE toada.admin_sessoes SET encerrada_em = now() WHERE lembranca_id = (p->>'id')::bigint AND encerrada_em IS NULL;
    INSERT INTO toada.admin_registro (evento) VALUES ('aparelho_esquecido');
    RETURN jsonb_build_object('ok', true);

  WHEN 'mudar_chave' THEN
    IF coalesce(p->>'chave', '') NOT IN ('modo_profissional', 'foto_prato') OR jsonb_typeof(p->'ligar') <> 'boolean' THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'chave_invalida');
    END IF;
    -- O Modo profissional é de nível 3: digitar "Modo profissional" (DEC-052).
    IF p->>'chave' = 'modo_profissional' AND p->>'confirmacao' IS DISTINCT FROM 'Modo profissional' THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'confirmacao_errada');
    END IF;
    UPDATE toada.admin_chaves SET ligada = (p->>'ligar')::boolean, mudada_em = now() WHERE chave = p->>'chave' AND ligada <> (p->>'ligar')::boolean;
    GET DIAGNOSTICS v_n = ROW_COUNT;
    IF v_n > 0 THEN
      INSERT INTO toada.admin_registro (evento, detalhe) VALUES (CASE WHEN (p->>'ligar')::boolean THEN 'chave_ligada' ELSE 'chave_desligada' END,
        jsonb_build_object('chave', p->>'chave'));
    END IF;
    RETURN jsonb_build_object('ok', true);

  ELSE
    RETURN jsonb_build_object('ok', false, 'motivo', 'acao_desconhecida');
  END CASE;
EXCEPTION WHEN invalid_text_representation OR numeric_value_out_of_range THEN
  -- Um id que não é número nem uuid: o mesmo que não achar.
  RETURN jsonb_build_object('ok', false, 'motivo', 'pedido_invalido');
END
$fn$;
COMMENT ON FUNCTION toada.admin_acao(text, jsonb) IS 'Workflow 76 (POST /admin/acao): as ações do administrador, com o registro (só o evento) e, quando há, o aviso por e-mail que o 76 manda. Só depois da toada.admin_porteiro (DEC-157). O publicar_texto da faixa todas espera a de 14 a 17 da mesma chave (sql/024); o mudar_preco aceita a escrita no cache (sql/030, DEC-186).';

-- ---------------------------------------------------------------------------------------------------------------
-- 5. A porta da IA: a Anthropic como destino e, de 14 a 17, fechada até a segurança infantil (Q-250)
-- ---------------------------------------------------------------------------------------------------------------
-- A chave nova ia_14_a_17 começa desligada. Ela não muda pela tela Chaves (o mudar_chave só aceita as duas de antes):
-- liga num SQL novo, no PR que puser o system prompt de segurança infantil da Anthropic nas instruções de 14 a 17.
DO $$
DECLARE c text;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conrelid = 'toada.admin_chaves'::regclass AND contype = 'c'
                  AND pg_get_constraintdef(oid) LIKE '%ia_14_a_17%') THEN
    FOR c IN SELECT conname FROM pg_constraint WHERE conrelid = 'toada.admin_chaves'::regclass AND contype = 'c'
              AND pg_get_constraintdef(oid) LIKE '%modo_profissional%' LOOP
      EXECUTE format('ALTER TABLE toada.admin_chaves DROP CONSTRAINT %I', c);
    END LOOP;
    ALTER TABLE toada.admin_chaves ADD CONSTRAINT admin_chaves_chave_check
      CHECK (chave IN ('modo_profissional', 'foto_prato', 'ia_14_a_17'));
  END IF;
END $$;
INSERT INTO toada.admin_chaves (chave, ligada) VALUES ('ia_14_a_17', false) ON CONFLICT (chave) DO NOTHING;
COMMENT ON COLUMN toada.admin_chaves.chave IS 'modo_profissional (nível 3, começa desligada), foto_prato (nível 2, começa ligada; desligar numa emergência de custo) ou ia_14_a_17 (começa desligada; a Dani de 14 a 17 só abre com ela ligada, e ela só liga por um SQL novo, no PR que puser o system prompt de segurança infantil da Anthropic nas instruções de 14 a 17; DEC-186, Q-250).';

-- A mesma porta do sql/020, com uma regra a mais no fim do caminho de 14 a 17: com tudo dado, fecha com o motivo
-- aguardando_seguranca_infantil enquanto a chave ia_14_a_17 estiver desligada.
CREATE OR REPLACE FUNCTION toada.pode_ir_a_ia(p_pessoa uuid)
RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY INVOKER SET search_path = pg_catalog, toada AS $$
DECLARE
  v_p     toada.pessoas;
  v_faixa text;
  v_vinc  timestamptz;
  v_resp  uuid;
  v_dado  boolean;
BEGIN
  SELECT * INTO v_p FROM toada.pessoas WHERE id = p_pessoa;
  IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_pessoa'); END IF;
  IF v_p.estado <> 'ativa' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'conta_' || v_p.estado); END IF;
  v_faixa := toada.faixa_etaria(v_p.data_nascimento);
  IF v_faixa NOT IN ('18+', '14-17') THEN RETURN jsonb_build_object('ok', false, 'motivo', 'menos_de_14'); END IF;
  IF NOT toada.saude_consentida(p_pessoa) THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sem_saude');
  END IF;
  SELECT c.dado INTO v_dado FROM toada.consentimentos c
   WHERE c.pessoa_id = p_pessoa AND c.tipo = 'ia_fora_do_brasil' AND c.por = 'pessoa'
   ORDER BY c.registrado_em DESC, c.id DESC LIMIT 1;
  IF NOT coalesce(v_dado, false) THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_ia_fora_do_brasil'); END IF;
  IF v_faixa = '14-17' THEN
    SELECT v.confirmado_em, v.responsavel_id INTO v_vinc, v_resp FROM toada.vinculos v
     WHERE v.adolescente_id = p_pessoa AND v.estado = 'confirmado' ORDER BY v.confirmado_em DESC LIMIT 1;
    IF v_vinc IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_responsavel'); END IF;
    v_dado := NULL;
    SELECT c.dado INTO v_dado FROM toada.consentimentos c
     WHERE c.pessoa_id = p_pessoa AND c.tipo = 'ia_fora_do_brasil' AND c.por = 'responsavel'
       AND c.responsavel_id = v_resp AND c.registrado_em >= v_vinc
     ORDER BY c.registrado_em DESC, c.id DESC LIMIT 1;
    IF NOT coalesce(v_dado, false) THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_ia_fora_do_brasil_responsavel'); END IF;
    -- A regra de menores da Anthropic pede o system prompt de segurança infantil dela (Q-250): até ele estar nas
    -- instruções de 14 a 17 e a chave ligada, a Dani fica fechada nessa faixa, mesmo com tudo dado.
    IF NOT coalesce((SELECT k.ligada FROM toada.admin_chaves k WHERE k.chave = 'ia_14_a_17'), false) THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'aguardando_seguranca_infantil');
    END IF;
  END IF;
  RETURN jsonb_build_object('ok', true);
END $$;
COMMENT ON COLUMN toada.consentimentos.tipo IS 'saude, avisos, fotos, integracao, bioimpedancia_ia, exames, relogio_polar, relogio_zepp ou ia_fora_do_brasil (a transferência à Anthropic, nos Estados Unidos, art. 33, VIII; DEC-167, DEC-186). De 14 a 17, o ia_fora_do_brasil vale por quem deu: o do adolescente (por pessoa) e o do responsável (por responsavel), os dois.';
COMMENT ON FUNCTION toada.pode_ir_a_ia(uuid) IS 'A porta de toda chamada à IA, a API da Anthropic (DEC-167, DEC-172, DEC-173, DEC-186): ok true só com a conta ativa, a saúde e a IA fora do Brasil dadas pela pessoa e, de 14 a 17, também pelo responsável do vínculo confirmado e com a chave ia_14_a_17 ligada (a segurança infantil da Anthropic nas instruções, Q-250; senão, aguardando_seguranca_infantil). O motivo diz o que falta.';
COMMENT ON FUNCTION toada.exigir_ia(uuid) IS 'O portão do workflow antes da Anthropic (DEC-172, DEC-186): devolve true quando a toada.pode_ir_a_ia deixa; senão para com o erro ia_bloqueada e o motivo, e nada segue para a IA.';

-- ---------------------------------------------------------------------------------------------------------------
-- 6. Ninguém de fora: o app só chega ao banco pelo n8n (DEC-098)
-- ---------------------------------------------------------------------------------------------------------------
REVOKE ALL ON TABLE toada.precos_ia, toada.uso_ia FROM PUBLIC;
REVOKE ALL ON FUNCTION toada.anotar_uso_ia(uuid, text, text, integer, integer, integer, integer), toada.calcular_custo_ia(),
  toada.admin_tela(text, jsonb), toada.admin_acao(text, jsonb), toada.pode_ir_a_ia(uuid) FROM PUBLIC;
