-- 016_admin_telas.sql — O resto da área do administrador: as telas e as ações (administrador.md; DEC-157).
--
-- O que é: o que as telas do administrador leem e o que as ações mudam, menos a entrada (sql/013), os pedidos de
--   acesso (sql/014) e os protocolos (o 78, no PR 16): o Hoje inteiro, Pessoas e a ficha (pausar, reativar, mandar os
--   dados, excluir a pedido), o Custo de IA (o uso de cada chamada, os preços e o dólar, somados todo dia pelo 77),
--   Falhas (marcar como resolvida e desfazer), Segurança (só números, quando os alertas existirem), Textos fixos
--   (rascunho e publicar) e Sistema (os aparelhos, as sessões, o registro e as chaves, com o Modo profissional).
--   Duas portas só: toada.admin_tela e toada.admin_acao. Nada de saúde, conversa nem alerta de uma pessoa sai daqui.
-- Quem usa: o workflow 76 (toada.admin_tela, toada.admin_acao, sempre depois da toada.admin_porteiro na mesma chamada;
--   e, depois do e-mail, toada.admin_aviso_nao_saiu, toada.encerrar_sessoes e toada.desfazer_exclusao),
--   o 77 (toada.calcular_custo_ia) e, a partir do grupo 4, os workflows que chamam a IA (toada.anotar_uso_ia).
-- Pode rodar de novo: sim. CREATE ... IF NOT EXISTS, ADD COLUMN IF NOT EXISTS, as CHECK trocadas com DROP ... IF
--   EXISTS e CREATE OR REPLACE.
-- Esquema: toada. Dono: toada_n8n. O registro do administrador guarda só o evento (nunca o e-mail nem quem é a pessoa).
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- 1. A pausa (DEC-090, sem a cobrança, DEC-150): a conta fica só para ver.

ALTER TABLE toada.pessoas DROP CONSTRAINT IF EXISTS pessoas_estado_check;
ALTER TABLE toada.pessoas ADD CONSTRAINT pessoas_estado_check
  CHECK (estado IN ('ativa', 'aguardando_responsavel', 'excluindo', 'pausada'));
ALTER TABLE toada.pessoas ADD COLUMN IF NOT EXISTS pausada_em timestamptz;
ALTER TABLE toada.pessoas ADD COLUMN IF NOT EXISTS pausa_motivo text CHECK (length(pausa_motivo) <= 200);
COMMENT ON COLUMN toada.pessoas.pausada_em IS 'Quando o administrador pausou o acesso (estado pausada); vazio fora da pausa (DEC-157).';
COMMENT ON COLUMN toada.pessoas.pausa_motivo IS 'O motivo da pausa, escrito pelo administrador, até 200 letras; só ele vê. Vazio fora da pausa.';

-- A conta pausada também pode ser excluída (pela própria pessoa no 14, pelo responsável no 15 ou pelo administrador):
-- o "Desfazer" a devolve pausada.
ALTER TABLE toada.exclusoes DROP CONSTRAINT IF EXISTS exclusoes_estado_antes_check;
ALTER TABLE toada.exclusoes ADD CONSTRAINT exclusoes_estado_antes_check
  CHECK (estado_antes IN ('ativa', 'aguardando_responsavel', 'pausada'));
COMMENT ON COLUMN toada.exclusoes.estado_antes IS 'O estado da conta antes do pedido, para o desfazer devolver o mesmo (ativa, pausada, ou aguardando o responsável de 14 a 17).';

-- De 14 a 17, o vínculo que acaba durante a pausa termina a pausa: a conta passa a esperar um responsável e os 90 dias
-- começam na hora, como na conta ativa (DEC-140, DEC-143). A pausa nunca segura os dados de um menor sem responsável.
CREATE OR REPLACE FUNCTION toada.encerrar_vinculo(p_resp uuid, p_vinculo uuid)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_v record;
BEGIN
  SELECT * INTO v_v FROM toada.vinculo_do_responsavel(p_resp, p_vinculo);
  IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_vinculo'); END IF;
  UPDATE toada.vinculos SET estado = 'encerrado', encerrado_em = now() WHERE id = v_v.vinculo_id;
  UPDATE toada.pessoas SET estado = 'aguardando_responsavel', aguardando_desde = now(),
         aviso_sem_responsavel = NULL, aviso_sem_responsavel_em = NULL, pausada_em = NULL, pausa_motivo = NULL,
         atualizada_em = now()
   WHERE id = v_v.adolescente_id AND estado IN ('ativa', 'pausada');
  RETURN jsonb_build_object('ok', true, 'email', v_v.email, 'nome', v_v.nome, 'apagar_em', now() + interval '90 days');
END
$fn$;
COMMENT ON FUNCTION toada.encerrar_vinculo(uuid, uuid) IS 'Workflow 15: R5, o responsável encerra o vínculo; a conta (ativa ou pausada) volta a esperar um responsável, e os 90 dias começam (DEC-140, DEC-157).';

CREATE OR REPLACE FUNCTION toada.responsavel_saindo()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
BEGIN
  UPDATE toada.pessoas p SET estado = 'aguardando_responsavel', pausada_em = NULL, pausa_motivo = NULL, atualizada_em = now()
    FROM toada.vinculos v
   WHERE v.responsavel_id = OLD.id AND v.estado = 'confirmado' AND p.id = v.adolescente_id
     AND p.estado IN ('ativa', 'pausada') AND toada.faixa_etaria(p.data_nascimento) = '14-17';
  UPDATE toada.vinculos SET estado = 'encerrado', encerrado_em = now()
   WHERE responsavel_id = OLD.id AND estado IN ('convidado', 'confirmado');
  RETURN OLD;
END
$fn$;
COMMENT ON FUNCTION toada.responsavel_saindo() IS 'Antes de apagar um responsável: encerra os vínculos vivos dele e devolve o adolescente de 14 a 17 (ativo ou pausado) ao estado aguardando_responsavel (DEC-035, DEC-125, DEC-157).';

-- 2. As chaves do Sistema (liga e desliga, com registro). O Modo profissional começa desligado (DEC-052).

CREATE TABLE IF NOT EXISTS toada.admin_chaves (
  chave     text PRIMARY KEY CHECK (chave IN ('modo_profissional', 'foto_prato')),
  ligada    boolean NOT NULL,
  mudada_em timestamptz NOT NULL DEFAULT now()
);
COMMENT ON TABLE  toada.admin_chaves IS 'As chaves da área do administrador, Sistema › Chaves (DEC-052, DEC-157). Os workflows leem daqui.';
COMMENT ON COLUMN toada.admin_chaves.chave IS 'modo_profissional (nível 3, começa desligada) ou foto_prato (nível 2, começa ligada; desligar numa emergência de custo).';
COMMENT ON COLUMN toada.admin_chaves.ligada IS 'Ligada ou desligada.';
COMMENT ON COLUMN toada.admin_chaves.mudada_em IS 'A última mudança.';
INSERT INTO toada.admin_chaves (chave, ligada) VALUES ('modo_profissional', false), ('foto_prato', true) ON CONFLICT (chave) DO NOTHING;

-- 3. O custo de IA (tecnico.md, seção 8): cada chamada anota os tokens; o 77 multiplica pelo preço do dia.

CREATE TABLE IF NOT EXISTS toada.precos_ia (
  modelo             text PRIMARY KEY CHECK (modelo ~ '^[a-z0-9._-]{1,60}$'),
  entrada_por_milhao numeric(10,4) NOT NULL CHECK (entrada_por_milhao >= 0),
  saida_por_milhao   numeric(10,4) NOT NULL CHECK (saida_por_milhao >= 0),
  cache_por_milhao   numeric(10,4) CHECK (cache_por_milhao >= 0),
  mudado_em          timestamptz NOT NULL DEFAULT now()
);
COMMENT ON TABLE  toada.precos_ia IS 'O preço de cada modelo em dólar por milhão de tokens, que o Jean muda em Custo de IA (nível 2) quando a OpenAI muda o preço.';
COMMENT ON COLUMN toada.precos_ia.modelo IS 'O nome do modelo, como a OpenAI devolve.';
COMMENT ON COLUMN toada.precos_ia.entrada_por_milhao IS 'Dólares por milhão de tokens de entrada.';
COMMENT ON COLUMN toada.precos_ia.saida_por_milhao IS 'Dólares por milhão de tokens de saída.';
COMMENT ON COLUMN toada.precos_ia.cache_por_milhao IS 'Dólares por milhão de tokens de entrada em cache; vazio: o mesmo preço da entrada.';
COMMENT ON COLUMN toada.precos_ia.mudado_em IS 'A última mudança.';

CREATE TABLE IF NOT EXISTS toada.dolar (
  um         boolean PRIMARY KEY DEFAULT true CHECK (um),
  em_real    numeric(8,4) NOT NULL CHECK (em_real > 0),
  mudado_em  timestamptz NOT NULL DEFAULT now()
);
COMMENT ON TABLE  toada.dolar IS 'Uma linha só: quantos reais vale um dólar, para o Custo de IA mostrar também em real. O Jean muda (nível 2); sem linha, só em dólar.';
COMMENT ON COLUMN toada.dolar.um IS 'Sempre true: garante uma linha só.';
COMMENT ON COLUMN toada.dolar.em_real IS 'Reais por dólar.';
COMMENT ON COLUMN toada.dolar.mudado_em IS 'A última mudança.';

CREATE TABLE IF NOT EXISTS toada.uso_ia (
  id             bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  em             timestamptz NOT NULL DEFAULT now(),
  pessoa_id      uuid REFERENCES toada.pessoas(id) ON DELETE SET NULL,
  funcao         text NOT NULL CHECK (funcao IN ('conversa', 'foto', 'resumo_semana', 'avisos', 'laudo', 'bioimpedancia', 'retorno_mes', 'outra')),
  modelo         text NOT NULL CHECK (modelo ~ '^[a-z0-9._-]{1,60}$'),
  tokens_entrada integer NOT NULL CHECK (tokens_entrada >= 0),
  tokens_cache   integer NOT NULL DEFAULT 0 CHECK (tokens_cache >= 0 AND tokens_cache <= tokens_entrada),
  tokens_saida   integer NOT NULL CHECK (tokens_saida >= 0),
  custo_usd      numeric(12,6)
);
CREATE INDEX IF NOT EXISTS uso_ia_em ON toada.uso_ia (em);
CREATE INDEX IF NOT EXISTS uso_ia_sem_custo ON toada.uso_ia (id) WHERE custo_usd IS NULL;
COMMENT ON TABLE  toada.uso_ia IS 'Uma linha por chamada à IA: só a função, o modelo e os tokens que a OpenAI devolve; nunca o texto, a foto nem a resposta. Gravada pelos workflows 20, 31, 48, 50, 61, 64, 65 e 66 (a partir do grupo 4); fica 13 meses.';
COMMENT ON COLUMN toada.uso_ia.em IS 'Quando a chamada foi feita.';
COMMENT ON COLUMN toada.uso_ia.pessoa_id IS 'De quem foi a chamada; vazio quando a conta é apagada (o custo continua no total do mês).';
COMMENT ON COLUMN toada.uso_ia.funcao IS 'Para que foi a chamada (Custo de IA, por função).';
COMMENT ON COLUMN toada.uso_ia.modelo IS 'O modelo usado.';
COMMENT ON COLUMN toada.uso_ia.tokens_entrada IS 'Os tokens de entrada que a OpenAI devolveu.';
COMMENT ON COLUMN toada.uso_ia.tokens_cache IS 'Dos tokens de entrada, quantos vieram do cache (mais baratos).';
COMMENT ON COLUMN toada.uso_ia.tokens_saida IS 'Os tokens de saída que a OpenAI devolveu.';
COMMENT ON COLUMN toada.uso_ia.custo_usd IS 'O custo em dólar, com o preço do modelo no dia em que o 77 somou; vazio até lá (ou enquanto o modelo não tem preço).';

-- 4. O registro do administrador: os eventos novos (só o evento; o detalhe nunca leva e-mail nem a pessoa).

ALTER TABLE toada.admin_registro DROP CONSTRAINT IF EXISTS admin_registro_evento_check;
ALTER TABLE toada.admin_registro ADD CONSTRAINT admin_registro_evento_check CHECK (evento IN ('email_gravado', 'email_trocado',
  'entrou', 'senha_errada', 'codigo_errado', 'codigo_senha_errado', 'bloqueado', 'codigo_pedido', 'codigo_nao_saiu',
  'senha_criada', 'saiu', 'saiu_de_todos', 'aparelho_esquecido', 'pedido_aceito', 'pedido_recusado', 'aceite_nao_saiu',
  'pessoa_pausada', 'pessoa_reativada', 'dados_enviados', 'exclusao_pedida', 'falha_resolvida', 'falha_reaberta',
  'texto_rascunho', 'texto_publicado', 'preco_ia_mudado', 'dolar_mudado', 'chave_ligada', 'chave_desligada',
  'aviso_nao_saiu'));

-- 5. As peças

-- A faixa de quem tem a data de nascimento (o administrador nunca vê a data, só a faixa).
CREATE OR REPLACE FUNCTION toada.admin_faixa(p_nasc date)
RETURNS text
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT toada.faixa_etaria(p_nasc);
$fn$;
COMMENT ON FUNCTION toada.admin_faixa(date) IS 'A faixa (14-17 ou 18+, a mesma da toada.faixa_etaria) que a ficha mostra no lugar da data de nascimento.';

-- O começo do mês e da semana em Brasília.
CREATE OR REPLACE FUNCTION toada.admin_mes()
RETURNS timestamptz
LANGUAGE sql STABLE
AS $fn$ SELECT date_trunc('month', now() AT TIME ZONE 'America/Sao_Paulo') AT TIME ZONE 'America/Sao_Paulo'; $fn$;
COMMENT ON FUNCTION toada.admin_mes() IS 'O começo do mês corrente em Brasília.';

-- O último uso de cada pessoa (a sessão mais recente).
CREATE OR REPLACE FUNCTION toada.admin_ultimo_uso(p_pessoa uuid)
RETURNS timestamptz
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$ SELECT max(s.ultimo_uso_em) FROM toada.sessoes s WHERE s.pessoa_id = p_pessoa; $fn$;
COMMENT ON FUNCTION toada.admin_ultimo_uso(uuid) IS 'O último uso da pessoa, pela sessão mais recente (com a precisão de uma hora).';

-- Número pequeno vira "menos de 5" (Segurança das pessoas), para ninguém ser identificado.
CREATE OR REPLACE FUNCTION toada.admin_pouco(p_n bigint)
RETURNS jsonb
LANGUAGE sql IMMUTABLE
AS $fn$ SELECT CASE WHEN p_n > 0 AND p_n < 5 THEN to_jsonb('menos de 5'::text) ELSE to_jsonb(p_n) END; $fn$;
COMMENT ON FUNCTION toada.admin_pouco(bigint) IS 'Números de 1 a 4 aparecem como "menos de 5" (administrador.md, Segurança das pessoas). Sem uso até os alertas do grupo 4, que a tela Segurança passa a mostrar.';

-- O custo do mês, em dólar.
CREATE OR REPLACE FUNCTION toada.admin_custo_mes()
RETURNS numeric
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$ SELECT coalesce(sum(u.custo_usd), 0) FROM toada.uso_ia u WHERE u.em >= toada.admin_mes(); $fn$;
COMMENT ON FUNCTION toada.admin_custo_mes() IS 'O custo de IA do mês corrente em dólar (o que o 77 já somou).';

-- Quantas pessoas usaram o app nos últimos 7 dias.
CREATE OR REPLACE FUNCTION toada.admin_ativas_semana()
RETURNS bigint
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT count(DISTINCT s.pessoa_id) FROM toada.sessoes s
   WHERE s.pessoa_id IS NOT NULL AND s.ultimo_uso_em > now() - interval '7 days';
$fn$;
COMMENT ON FUNCTION toada.admin_ativas_semana() IS 'Pessoas com uso nos últimos 7 dias (pela sessão).';

-- 6. As telas (workflow 76, POST /admin/tela). Uma porta só; cada tela devolve só o que ela mostra.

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
      -- Os alertas de segurança entram com o grupo 4 (workflow 21): até lá, a área diz que ainda não há.
      'seguranca', NULL,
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
      'sem_preco', (SELECT count(DISTINCT u.modelo) FROM toada.uso_ia u WHERE u.custo_usd IS NULL
                      AND NOT EXISTS (SELECT 1 FROM toada.precos_ia r WHERE r.modelo = u.modelo)),
      'precos', coalesce((SELECT jsonb_agg(jsonb_build_object('modelo', r.modelo, 'entrada', r.entrada_por_milhao,
                     'saida', r.saida_por_milhao, 'cache', r.cache_por_milhao, 'mudado_em', r.mudado_em) ORDER BY r.modelo) FROM toada.precos_ia r), '[]'::jsonb));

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
    -- Os alertas de segurança entram com o grupo 4 (workflow 21, ia.md, seção 7): até lá, nada para contar.
    RETURN jsonb_build_object('ok', true, 'disponivel', false);

  WHEN 'textos' THEN
    RETURN jsonb_build_object('ok', true, 'textos', coalesce((SELECT jsonb_agg(x ORDER BY x->>'chave') FROM (
      SELECT jsonb_build_object('chave', t.chave, 'tipo', min(t.tipo),
               'versao_em_uso', max(t.versao) FILTER (WHERE t.estado = 'publicada'),
               'publicado_em', max(t.publicado_em),
               'rascunho', bool_or(t.estado = 'rascunho')) AS x
        FROM toada.textos_fixos t GROUP BY t.chave) s), '[]'::jsonb));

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
COMMENT ON FUNCTION toada.admin_tela(text, jsonb) IS 'Workflow 76 (POST /admin/tela): o que cada tela do administrador mostra. Nunca saúde, conversa nem alerta de uma pessoa (administrador.md, DEC-157). Só depois da toada.admin_porteiro.';

-- 7. As ações (workflow 76, POST /admin/acao). Devolve, quando há, o e-mail que o 76 manda (para quem e qual).
--    O nível de confirmação é da tela; no nível 3, a tela confere a palavra digitada e o banco recusa a ação sem a
--    confirmação certa (EXCLUIR, a chave do texto, "Modo profissional"), uma segunda trava.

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
    IF coalesce(p->>'modelo', '') !~ '^[a-z0-9._-]{1,60}$'
       OR coalesce(p->>'entrada', '') !~ '^[0-9]{1,5}(\.[0-9]{1,4})?$' OR coalesce(p->>'saida', '') !~ '^[0-9]{1,5}(\.[0-9]{1,4})?$'
       OR coalesce(p->>'cache', '') !~ '^([0-9]{1,5}(\.[0-9]{1,4})?)?$' THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'preco_invalido');
    END IF;
    INSERT INTO toada.precos_ia (modelo, entrada_por_milhao, saida_por_milhao, cache_por_milhao)
    VALUES (p->>'modelo', (p->>'entrada')::numeric, (p->>'saida')::numeric, nullif(p->>'cache', '')::numeric)
    ON CONFLICT (modelo) DO UPDATE SET entrada_por_milhao = EXCLUDED.entrada_por_milhao, saida_por_milhao = EXCLUDED.saida_por_milhao,
                                       cache_por_milhao = EXCLUDED.cache_por_milhao, mudado_em = now();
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
COMMENT ON FUNCTION toada.admin_acao(text, jsonb) IS 'Workflow 76 (POST /admin/acao): as ações do administrador, com o registro (só o evento) e, quando há, o aviso por e-mail que o 76 manda. Só depois da toada.admin_porteiro (DEC-157).';

-- O aviso que não saiu (o 76): a ação continua feita; só o registro diz que o e-mail não chegou.
CREATE OR REPLACE FUNCTION toada.admin_aviso_nao_saiu(p_tipo text)
RETURNS void
LANGUAGE sql
SET search_path = toada, public
AS $fn$ INSERT INTO toada.admin_registro (evento, detalhe) VALUES ('aviso_nao_saiu', jsonb_build_object('tipo', left(p_tipo, 20))); $fn$;
COMMENT ON FUNCTION toada.admin_aviso_nao_saiu(text) IS 'Workflow 76: o e-mail de uma ação (pausa, reativação, dados, exclusão) não saiu; fica no registro, sem o endereço.';

-- 8. O uso da IA (os workflows que chamam a IA, a partir do grupo 4) e a soma do dia (workflow 77).

CREATE OR REPLACE FUNCTION toada.anotar_uso_ia(p_pessoa uuid, p_funcao text, p_modelo text, p_entrada integer, p_cache integer, p_saida integer)
RETURNS void
LANGUAGE sql
SET search_path = toada, public
AS $fn$
  INSERT INTO toada.uso_ia (pessoa_id, funcao, modelo, tokens_entrada, tokens_cache, tokens_saida)
  VALUES (p_pessoa, p_funcao, lower(p_modelo), greatest(coalesce(p_entrada, 0), 0),
          least(greatest(coalesce(p_cache, 0), 0), greatest(coalesce(p_entrada, 0), 0)), greatest(coalesce(p_saida, 0), 0));
$fn$;
COMMENT ON FUNCTION toada.anotar_uso_ia(uuid, text, text, integer, integer, integer) IS 'Quem chama a IA anota os tokens da resposta (nunca o texto). O 77 calcula o custo.';

CREATE OR REPLACE FUNCTION toada.calcular_custo_ia()
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_n integer;
  v_x integer;
BEGIN
  UPDATE toada.uso_ia u
     SET custo_usd = round(((u.tokens_entrada - u.tokens_cache) * r.entrada_por_milhao
                            + u.tokens_cache * coalesce(r.cache_por_milhao, r.entrada_por_milhao)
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
COMMENT ON FUNCTION toada.calcular_custo_ia() IS 'Workflow 77, todo dia de madrugada: o custo de cada chamada com o preço do modelo, apaga o uso de mais de 13 meses e marca a rodada.';

REVOKE ALL ON TABLE toada.admin_chaves, toada.precos_ia, toada.dolar, toada.uso_ia FROM PUBLIC;
REVOKE ALL ON FUNCTION toada.admin_faixa(date), toada.admin_mes(), toada.admin_ultimo_uso(uuid), toada.admin_pouco(bigint),
  toada.admin_custo_mes(), toada.admin_ativas_semana(), toada.admin_tela(text, jsonb), toada.admin_acao(text, jsonb),
  toada.admin_aviso_nao_saiu(text), toada.anotar_uso_ia(uuid, text, text, integer, integer, integer), toada.calcular_custo_ia() FROM PUBLIC;
