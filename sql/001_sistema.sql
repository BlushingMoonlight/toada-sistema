-- 001_sistema.sql — O sistema: os SQL aplicados, o estado dos workflows, as falhas e os textos fixos.
--
-- O que é: as 4 tabelas do grupo "Sistema" de docs/fluxo/arquitetura.md e as funções que os workflows 00 a 03 chamam.
--   As regras ficam aqui, no banco; os workflows só chamam as funções (DEC-106).
-- Quem usa: o workflow 00 (toada.aplicar_sql), o 01 (toada.registrar_falha), o 02 (toada.limpeza_diaria), o 03
--   (toada.porteiro) e, depois, a área do administrador (falhas, estado das rotinas, textos fixos).
-- Pode rodar de novo: sim. Tudo é IF NOT EXISTS ou CREATE OR REPLACE. É o primeiro arquivo: antes dele, o workflow 00
--   cria só a toada.sql_aplicados e a toada.aplicar_sql com o mesmo texto daqui (sql/LEIA-ME.md, "O primeiro arquivo").
-- Esquema: toada (DEC-104). Dono: toada_n8n (DEC-101). Sem dado de pessoa nestas tabelas.
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. Os SQL aplicados (o workflow 00 anota cada arquivo de sql/ que rodou)
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.sql_aplicados (
  arquivo     text        PRIMARY KEY CHECK (arquivo ~ '^[0-9]{3}_[a-z0-9_]+\.sql$'),
  resumo      text        NOT NULL CHECK (resumo ~ '^[0-9a-f]{64}$'),
  aplicado_em timestamptz NOT NULL DEFAULT now()
);
COMMENT ON TABLE  toada.sql_aplicados IS 'Cada arquivo de sql/ que o workflow 00 já aplicou. Arquivo aplicado não roda de novo (DEC-005).';
COMMENT ON COLUMN toada.sql_aplicados.arquivo IS 'O nome do arquivo (NNN_assunto.sql).';
COMMENT ON COLUMN toada.sql_aplicados.resumo IS 'O SHA-256 do texto do arquivo, como a Action mandou: mostra se o arquivo mudou depois de aplicado.';
COMMENT ON COLUMN toada.sql_aplicados.aplicado_em IS 'Quando foi aplicado.';

-- ---------------------------------------------------------------------------------------------------------------
-- 2. O estado dos workflows (o que cada workflow lembra entre rodadas; a última rodada de cada rotina)
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.estado_workflows (
  workflow      smallint    NOT NULL CHECK (workflow BETWEEN 0 AND 99),
  chave         text        NOT NULL CHECK (length(chave) BETWEEN 1 AND 100),
  valor         text,
  atualizado_em timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (workflow, chave)
);
COMMENT ON TABLE  toada.estado_workflows IS 'O que cada workflow lembra entre rodadas. A chave ultima_rodada é a última vez que a rotina rodou: a área do administrador mostra em destaque a que passou de 26 horas (administrador.md).';
COMMENT ON COLUMN toada.estado_workflows.workflow IS 'O número do workflow (0 a 99, arquitetura.md).';
COMMENT ON COLUMN toada.estado_workflows.chave IS 'O nome do que é lembrado (ex.: ultima_rodada).';
COMMENT ON COLUMN toada.estado_workflows.valor IS 'O valor lembrado, em texto. Nunca dado de saúde.';
COMMENT ON COLUMN toada.estado_workflows.atualizado_em IS 'Quando o valor mudou pela última vez.';

-- ---------------------------------------------------------------------------------------------------------------
-- 3. As falhas (só aparecem na área do administrador, DEC-018)
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.falhas (
  id            bigint      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  workflow      smallint    CHECK (workflow BETWEEN 0 AND 99),
  workflow_nome text        NOT NULL CHECK (length(workflow_nome) <= 120),
  no            text        NOT NULL DEFAULT '' CHECK (length(no) <= 120),
  tipo          text        NOT NULL CHECK (length(tipo) BETWEEN 1 AND 200),
  primeira_em   timestamptz NOT NULL DEFAULT now(),
  ultima_em     timestamptz NOT NULL DEFAULT now(),
  vezes         integer     NOT NULL DEFAULT 1 CHECK (vezes >= 1),
  resolvida_em  timestamptz
);
-- Uma falha aberta por workflow, nó e tipo: a repetição soma em "vezes" em vez de virar outra linha.
CREATE UNIQUE INDEX IF NOT EXISTS falhas_aberta_unica
  ON toada.falhas (workflow_nome, no, tipo) WHERE resolvida_em IS NULL;
CREATE INDEX IF NOT EXISTS falhas_abertas_recentes
  ON toada.falhas (ultima_em DESC) WHERE resolvida_em IS NULL;
COMMENT ON TABLE  toada.falhas IS 'Cada falha de workflow, gravada pelo 01. Nunca o conteúdo da execução nem dado de pessoa: só onde e o tipo do erro (DEC-018, dados.md: falha).';
COMMENT ON COLUMN toada.falhas.id IS 'O número da falha.';
COMMENT ON COLUMN toada.falhas.workflow IS 'O número do workflow (o NN do nome), quando o nome começa por ele.';
COMMENT ON COLUMN toada.falhas.workflow_nome IS 'O nome do workflow que falhou (NN - Área - Nome).';
COMMENT ON COLUMN toada.falhas.no IS 'O nome do nó onde parou (vazio quando a falha foi no disparo).';
COMMENT ON COLUMN toada.falhas.tipo IS 'O tipo do erro, sem a mensagem: a classe do erro e o código (ex.: NodeApiError:500, NodeOperationError:23505). A mensagem pode ter dado de pessoa e não é guardada.';
COMMENT ON COLUMN toada.falhas.primeira_em IS 'A primeira vez desta falha aberta.';
COMMENT ON COLUMN toada.falhas.ultima_em IS 'A última vez que ela se repetiu.';
COMMENT ON COLUMN toada.falhas.vezes IS 'Quantas vezes aconteceu enquanto estava aberta.';
COMMENT ON COLUMN toada.falhas.resolvida_em IS 'Quando o Jean marcou como resolvida na área do administrador (vazio = aberta).';

-- ---------------------------------------------------------------------------------------------------------------
-- 4. Os textos fixos (as mensagens de segurança e a lista de palavras de risco, com cada versão; DEC-011, DEC-049)
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.textos_fixos (
  id           bigint      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  chave        text        NOT NULL CHECK (chave ~ '^[a-z0-9_.]{1,80}$'),
  versao       integer     NOT NULL CHECK (versao >= 1),
  tipo         text        NOT NULL CHECK (tipo IN ('mensagem', 'palavras_risco')),
  faixa        text        NOT NULL DEFAULT 'todas' CHECK (faixa IN ('todas', 'adulto', '14_17')),
  texto        text        NOT NULL CHECK (length(texto) BETWEEN 1 AND 20000),
  estado       text        NOT NULL DEFAULT 'rascunho' CHECK (estado IN ('rascunho', 'publicada')),
  criado_em    timestamptz NOT NULL DEFAULT now(),
  publicado_em timestamptz,
  UNIQUE (chave, versao)
);
COMMENT ON TABLE  toada.textos_fixos IS 'As mensagens de segurança e a lista de palavras de risco: texto fixo, nunca gerado pela IA. Cada mudança é uma versão nova; vale a última publicada (administrador.md, Textos fixos).';
COMMENT ON COLUMN toada.textos_fixos.id IS 'O número da linha.';
COMMENT ON COLUMN toada.textos_fixos.chave IS 'Qual texto (ex.: seguranca.7_1 para a dor no peito, voz.md seção 7).';
COMMENT ON COLUMN toada.textos_fixos.versao IS 'A versão do texto (1, 2, 3...).';
COMMENT ON COLUMN toada.textos_fixos.tipo IS 'mensagem (o texto que a pessoa lê) ou palavras_risco (a lista que pausa as metas).';
COMMENT ON COLUMN toada.textos_fixos.faixa IS 'Para quem vale: todas, adulto ou 14_17 (DEC-012).';
COMMENT ON COLUMN toada.textos_fixos.texto IS 'O texto, igual ao aprovado.';
COMMENT ON COLUMN toada.textos_fixos.estado IS 'rascunho ou publicada. Só a publicada vale para a Dani e para o motor.';
COMMENT ON COLUMN toada.textos_fixos.criado_em IS 'Quando a versão foi criada.';
COMMENT ON COLUMN toada.textos_fixos.publicado_em IS 'Quando foi publicada (vazio no rascunho).';

-- ---------------------------------------------------------------------------------------------------------------
-- 5. As funções que os workflows 00 a 03 chamam
-- ---------------------------------------------------------------------------------------------------------------

-- 00: aplica um arquivo de sql/ numa transação só e anota. Devolve aplicado, ja_aplicado ou ja_aplicado_diferente.
CREATE OR REPLACE FUNCTION toada.aplicar_sql(p_arquivo text, p_sql text, p_resumo text)
RETURNS text
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_resumo text;
BEGIN
  IF p_arquivo IS NULL OR p_arquivo !~ '^[0-9]{3}_[a-z0-9_]+\.sql$' THEN
    RAISE EXCEPTION 'nome de arquivo inválido';
  END IF;
  IF p_resumo IS NULL OR p_resumo !~ '^[0-9a-f]{64}$' THEN
    RAISE EXCEPTION 'resumo inválido';
  END IF;
  -- Um pedido de cada vez: duas publicações juntas esperam uma pela outra.
  PERFORM pg_advisory_xact_lock(hashtext('toada.aplicar_sql'));
  SELECT s.resumo INTO v_resumo FROM toada.sql_aplicados s WHERE s.arquivo = p_arquivo;
  IF FOUND THEN
    RETURN CASE WHEN v_resumo = p_resumo THEN 'ja_aplicado' ELSE 'ja_aplicado_diferente' END;
  END IF;
  EXECUTE p_sql;
  INSERT INTO toada.sql_aplicados (arquivo, resumo) VALUES (p_arquivo, p_resumo);
  RETURN 'aplicado';
END
$fn$;
COMMENT ON FUNCTION toada.aplicar_sql(text, text, text) IS 'Workflow 00: aplica um arquivo de sql/ uma vez só, inteiro ou nada, e anota em sql_aplicados.';

-- 01: grava uma falha; a mesma falha aberta só soma em "vezes".
CREATE OR REPLACE FUNCTION toada.registrar_falha(p_workflow_nome text, p_no text, p_tipo text)
RETURNS bigint
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_nome text := left(COALESCE(NULLIF(trim(p_workflow_nome), ''), '(sem nome)'), 120);
  v_no   text := left(COALESCE(trim(p_no), ''), 120);
  v_tipo text := left(COALESCE(NULLIF(trim(p_tipo), ''), 'Erro'), 200);
  v_num  smallint := CASE WHEN v_nome ~ '^[0-9]{2} ' THEN left(v_nome, 2)::smallint END;
  v_id   bigint;
BEGIN
  INSERT INTO toada.falhas (workflow, workflow_nome, no, tipo)
  VALUES (v_num, v_nome, v_no, v_tipo)
  ON CONFLICT (workflow_nome, no, tipo) WHERE resolvida_em IS NULL
  DO UPDATE SET vezes = toada.falhas.vezes + 1, ultima_em = now()
  RETURNING id INTO v_id;
  RETURN v_id;
END
$fn$;
COMMENT ON FUNCTION toada.registrar_falha(text, text, text) IS 'Workflow 01: grava a falha só com onde e o tipo (DEC-018).';

-- Marca a última rodada de uma rotina (a área do administrador destaca a que passou de 26 horas).
CREATE OR REPLACE FUNCTION toada.marcar_rodada(p_workflow smallint)
RETURNS void
LANGUAGE sql
SET search_path = toada, public
AS $fn$
  INSERT INTO toada.estado_workflows (workflow, chave, valor, atualizado_em)
  VALUES (p_workflow, 'ultima_rodada', to_char(now() AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD HH24:MI'), now())
  ON CONFLICT (workflow, chave) DO UPDATE SET valor = EXCLUDED.valor, atualizado_em = EXCLUDED.atualizado_em;
$fn$;
COMMENT ON FUNCTION toada.marcar_rodada(smallint) IS 'Anota a última rodada de uma rotina em estado_workflows (chave ultima_rodada).';

-- 02: a limpeza de todo dia. Cada grupo de tabelas acrescenta a sua regra num SQL novo (CREATE OR REPLACE desta
-- função): sessões vencidas e códigos usados (002_conta), os dados das contas excluídas depois dos 7 dias (DEC-030).
-- Neste arquivo ainda não há o que apagar: só marca a rodada.
CREATE OR REPLACE FUNCTION toada.limpeza_diaria()
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
BEGIN
  PERFORM toada.marcar_rodada(2::smallint);
  RETURN jsonb_build_object('apagados', '{}'::jsonb);
END
$fn$;
COMMENT ON FUNCTION toada.limpeza_diaria() IS 'Workflow 02: a limpeza diária. As regras entram com as tabelas de cada grupo; devolve só contagens.';

-- 03: o porteiro. Recebe o token do app e devolve a pessoa ou a recusa. A tabela das sessões nasce no 002_conta, que
-- troca esta função pela que confere o hash do token. Até lá, recusa tudo.
CREATE OR REPLACE FUNCTION toada.porteiro(p_token text)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
BEGIN
  RETURN jsonb_build_object('ok', false, 'motivo', 'sem_sessao');
END
$fn$;
COMMENT ON FUNCTION toada.porteiro(text) IS 'Workflow 03: valida o token do app. Até o 002_conta, recusa tudo.';

-- ---------------------------------------------------------------------------------------------------------------
-- 6. Ninguém de fora: o app só chega ao banco pelo n8n (DEC-098)
-- ---------------------------------------------------------------------------------------------------------------
REVOKE ALL ON ALL TABLES IN SCHEMA toada FROM PUBLIC, anon, authenticated;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA toada FROM PUBLIC, anon, authenticated;
REVOKE ALL ON ALL FUNCTIONS IN SCHEMA toada FROM PUBLIC, anon, authenticated;
-- Sem IN SCHEMA: só assim o padrão global do Postgres (EXECUTE para PUBLIC) sai das funções que o toada_n8n criar.
ALTER DEFAULT PRIVILEGES REVOKE EXECUTE ON FUNCTIONS FROM PUBLIC;
