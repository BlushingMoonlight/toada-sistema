-- 003_base_tecnica.sql — A base técnica: os protocolos, os trechos para a busca da Dani e o catálogo de exercícios.
--
-- O que é: as tabelas do grupo "Base técnica" de docs/fluxo/arquitetura.md (protocolos, trechos_protocolo, exercicios)
--   e as funções que o workflow 04 chama para gravar o que vem de conhecimento/ (DEC-051, DEC-053). A regra "só o
--   aprovado vale" fica aqui, nas vistas protocolos_vigentes e exercicios_vigentes (DEC-106, DEC-123).
-- Quem usa: o workflow 04 (toada.publicar_conhecimento); depois, o motor (34, 40, 44, 61) e a busca da Dani (24) leem
--   só as vistas; a área do administrador (76, 78) lê tudo, com o estado. A tabela amostras_plano entra com o 78.
-- Pode rodar de novo: sim. Tudo é IF NOT EXISTS ou CREATE OR REPLACE.
-- Esquema: toada. Dono: toada_n8n. Sem dado de pessoa: conhecimento/ só tem protocolos e o catálogo.
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. Os protocolos (e o catálogo de exercícios, como um protocolo do tipo "catalogo"), uma linha por versão
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.protocolos (
  id                text        NOT NULL CHECK (id ~ '^[a-z]+\.[a-z0-9-]+$'),
  versao            text        NOT NULL CHECK (versao ~ '^[0-9]{1,4}\.[0-9]{1,4}\.[0-9]{1,4}$'),
  versao_ordem      integer[]   NOT NULL,
  tipo              text        NOT NULL DEFAULT 'protocolo' CHECK (tipo IN ('protocolo', 'catalogo')),
  titulo            text        NOT NULL CHECK (length(titulo) BETWEEN 1 AND 200),
  area              text        NOT NULL CHECK (area IN ('nutricao', 'treino', 'exames', 'medidas', 'micronutrientes')),
  assina            text[]      NOT NULL DEFAULT '{}',
  vale_para         jsonb       NOT NULL DEFAULT '{}'::jsonb,
  faixas            text[]      NOT NULL DEFAULT '{}' CHECK (faixas <@ ARRAY['18+', '14-17']::text[]),
  modo_profissional boolean     NOT NULL DEFAULT false,
  estado            text        NOT NULL CHECK (estado IN ('rascunho', 'em revisão', 'aprovado')),
  aprovado_por      text        CHECK (length(aprovado_por) <= 200),
  aprovado_em       date,
  decisoes          text[]      NOT NULL DEFAULT '{}',
  fontes            text[]      NOT NULL DEFAULT '{}',
  parametros        jsonb       NOT NULL DEFAULT '{}'::jsonb,
  exercicios        text[]      NOT NULL DEFAULT '{}',
  texto             text        NOT NULL DEFAULT '' CHECK (length(texto) <= 200000),
  arquivo           text        NOT NULL CHECK (arquivo ~ '^conhecimento/[a-z0-9/._-]+\.(md|json)$' AND arquivo !~ '\.\.'),
  resumo            text        NOT NULL CHECK (resumo ~ '^[0-9a-f]{64}$'),
  publicado_em      timestamptz NOT NULL DEFAULT now(),
  atualizado_em     timestamptz NOT NULL DEFAULT now(),
  retirado_em       timestamptz,
  PRIMARY KEY (id, versao),
  CHECK (estado <> 'aprovado' OR (aprovado_por IS NOT NULL AND aprovado_em IS NOT NULL)),
  CHECK (NOT (modo_profissional AND '14-17' = ANY (faixas))),
  CHECK ((tipo = 'protocolo') = (arquivo ~ '\.md$'))
);
COMMENT ON TABLE  toada.protocolos IS 'A cópia publicada de conhecimento/: cada versão de cada protocolo e do catálogo de exercícios. A fonte é o repositório; nada se edita aqui (DEC-051). Só a versão aprovada mais nova vale (vista protocolos_vigentes).';
COMMENT ON COLUMN toada.protocolos.id IS 'O id do cabeçalho, igual ao caminho (nutricao/necessidades.md → nutricao.necessidades); o catálogo é treino.exercicios.';
COMMENT ON COLUMN toada.protocolos.versao IS 'A versão do cabeçalho (0.x em rascunho, 1.0.0 em diante quando aprovado).';
COMMENT ON COLUMN toada.protocolos.versao_ordem IS 'A versão em números, para achar a mais nova (0.10.0 vem depois de 0.9.0).';
COMMENT ON COLUMN toada.protocolos.tipo IS 'protocolo (um arquivo .md) ou catalogo (o conhecimento/exercicios.json).';
COMMENT ON COLUMN toada.protocolos.titulo IS 'O título do protocolo.';
COMMENT ON COLUMN toada.protocolos.area IS 'A pasta de conhecimento/: nutricao, treino, exames, medidas ou micronutrientes.';
COMMENT ON COLUMN toada.protocolos.assina IS 'Quem assina: CRN, CREF e/ou CRM.';
COMMENT ON COLUMN toada.protocolos.vale_para IS 'O "vale_para" do cabeçalho (objetivos, níveis, faixa etária, condições), como está no arquivo.';
COMMENT ON COLUMN toada.protocolos.faixas IS 'Para que faixa vale: 18+ e/ou 14-17 (DEC-012). A busca da Dani filtra por aqui.';
COMMENT ON COLUMN toada.protocolos.modo_profissional IS 'true: o item só existe com a chave Modo profissional ligada e o protocolo aprovado; nunca de 14 a 17 (DEC-052).';
COMMENT ON COLUMN toada.protocolos.estado IS 'rascunho, em revisão ou aprovado. Só o aprovado vale para o motor e para a Dani (DEC-051).';
COMMENT ON COLUMN toada.protocolos.aprovado_por IS 'Nome e registro de quem aprovou (ex.: CRN-3 12345); vazio fora do aprovado.';
COMMENT ON COLUMN toada.protocolos.aprovado_em IS 'Quando foi aprovado; vazio fora do aprovado.';
COMMENT ON COLUMN toada.protocolos.decisoes IS 'As DEC que sustentam o protocolo.';
COMMENT ON COLUMN toada.protocolos.fontes IS 'As fontes do cabeçalho.';
COMMENT ON COLUMN toada.protocolos.parametros IS 'Os números que o motor usa (o "parametros" do cabeçalho), em texto como no arquivo.';
COMMENT ON COLUMN toada.protocolos.exercicios IS 'Os ids do catálogo citados pelo protocolo.';
COMMENT ON COLUMN toada.protocolos.texto IS 'O corpo do protocolo (Markdown), para a área do administrador. O catálogo não tem texto.';
COMMENT ON COLUMN toada.protocolos.arquivo IS 'O caminho do arquivo no toada-sistema.';
COMMENT ON COLUMN toada.protocolos.resumo IS 'O SHA-256 do arquivo como a Action mandou: mostra se a mesma versão mudou.';
COMMENT ON COLUMN toada.protocolos.publicado_em IS 'Quando esta versão chegou ao banco.';
COMMENT ON COLUMN toada.protocolos.atualizado_em IS 'A última vez que esta versão (ainda não aprovada) foi regravada.';
COMMENT ON COLUMN toada.protocolos.retirado_em IS 'Quando deixou de valer: o arquivo saiu de conhecimento/, ou a pasta voltou para uma versão menor (vazio = vale). Retirado não vale, nem aprovado.';

-- ---------------------------------------------------------------------------------------------------------------
-- 2. Os trechos de cada versão (as seções "## " do texto), para a busca de texto da Dani (workflow 24, DEC-053)
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.trechos_protocolo (
  protocolo_id text     NOT NULL,
  versao       text     NOT NULL,
  ordem        smallint NOT NULL CHECK (ordem BETWEEN 1 AND 500),
  titulo       text     NOT NULL DEFAULT '' CHECK (length(titulo) <= 200),
  texto        text     NOT NULL CHECK (length(texto) BETWEEN 1 AND 8000),
  busca        tsvector GENERATED ALWAYS AS (to_tsvector('portuguese', titulo || ' ' || texto)) STORED,
  PRIMARY KEY (protocolo_id, versao, ordem),
  FOREIGN KEY (protocolo_id, versao) REFERENCES toada.protocolos (id, versao) ON DELETE CASCADE
);
CREATE INDEX IF NOT EXISTS trechos_protocolo_busca ON toada.trechos_protocolo USING gin (busca);
COMMENT ON TABLE  toada.trechos_protocolo IS 'Os pedaços do texto de cada versão de protocolo, para a busca da Dani (24). A busca só olha os da versão vigente (DEC-053).';
COMMENT ON COLUMN toada.trechos_protocolo.protocolo_id IS 'O id do protocolo.';
COMMENT ON COLUMN toada.trechos_protocolo.versao IS 'A versão do protocolo.';
COMMENT ON COLUMN toada.trechos_protocolo.ordem IS 'A posição do trecho no texto (1, 2, 3...).';
COMMENT ON COLUMN toada.trechos_protocolo.titulo IS 'O título da seção de onde veio (o "## " do Markdown).';
COMMENT ON COLUMN toada.trechos_protocolo.texto IS 'O texto do trecho (até 8000 letras; seção maior vira mais de um trecho).';
COMMENT ON COLUMN toada.trechos_protocolo.busca IS 'O índice de busca em português do título e do texto (calculado).';

-- ---------------------------------------------------------------------------------------------------------------
-- 3. O catálogo de exercícios, um por versão do catálogo (DEC-058, DEC-059)
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.exercicios (
  catalogo_id         text    NOT NULL DEFAULT 'treino.exercicios' CHECK (catalogo_id = 'treino.exercicios'),
  catalogo_versao     text    NOT NULL,
  id                  text    NOT NULL CHECK (id ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  nome                text    NOT NULL CHECK (length(nome) BETWEEN 1 AND 200),
  musculos            text[]  NOT NULL DEFAULT '{}',
  equipamento         text[]  NOT NULL DEFAULT '{}',
  locais              text[]  NOT NULL DEFAULT '{}',
  nivel               text    NOT NULL,
  padrao_movimento    text    NOT NULL,
  varias_articulacoes boolean NOT NULL DEFAULT false,
  regiao_carga        text[]  NOT NULL DEFAULT '{}',
  substitutos         text[]  NOT NULL DEFAULT '{}',
  contraindicacoes    text[]  NOT NULL DEFAULT '{}',
  como_fazer          text[]  NOT NULL DEFAULT '{}',
  adolescentes        boolean NOT NULL,
  PRIMARY KEY (catalogo_versao, id),
  FOREIGN KEY (catalogo_id, catalogo_versao) REFERENCES toada.protocolos (id, versao) ON DELETE CASCADE
);
COMMENT ON TABLE  toada.exercicios IS 'O catálogo de exercícios de conhecimento/exercicios.json, uma cópia por versão do catálogo. Só a versão aprovada vale (vista exercicios_vigentes).';
COMMENT ON COLUMN toada.exercicios.catalogo_id IS 'Sempre treino.exercicios (o catálogo na tabela protocolos).';
COMMENT ON COLUMN toada.exercicios.catalogo_versao IS 'A versão do catálogo de onde veio.';
COMMENT ON COLUMN toada.exercicios.id IS 'O id do exercício (minúsculas e hífen).';
COMMENT ON COLUMN toada.exercicios.nome IS 'O nome que a pessoa lê.';
COMMENT ON COLUMN toada.exercicios.musculos IS 'Os músculos trabalhados.';
COMMENT ON COLUMN toada.exercicios.equipamento IS 'Tudo o que o exercício pede.';
COMMENT ON COLUMN toada.exercicios.locais IS 'Onde costuma existir, pelo local_treino.';
COMMENT ON COLUMN toada.exercicios.nivel IS 'O nível de quem faz.';
COMMENT ON COLUMN toada.exercicios.padrao_movimento IS 'O padrão (agachamento, empurrar, puxar...), para trocar por outro do mesmo padrão (DEC-059).';
COMMENT ON COLUMN toada.exercicios.varias_articulacoes IS 'true para os básicos de várias articulações, que vêm primeiro na sessão.';
COMMENT ON COLUMN toada.exercicios.regiao_carga IS 'As regiões que carrega: com dor ou lesão numa delas, o exercício sai do plano (DEC-059).';
COMMENT ON COLUMN toada.exercicios.substitutos IS 'Os substitutos, em ordem de preferência.';
COMMENT ON COLUMN toada.exercicios.contraindicacoes IS 'Quando não fazer.';
COMMENT ON COLUMN toada.exercicios.como_fazer IS 'Os passos de como fazer.';
COMMENT ON COLUMN toada.exercicios.adolescentes IS 'false para o que não entra de 14 a 17 (carga alta supervisionada).';

-- ---------------------------------------------------------------------------------------------------------------
-- 4. O que vale: só a versão aprovada mais nova de cada protocolo, e o catálogo dela
-- ---------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW toada.protocolos_vigentes AS
  SELECT DISTINCT ON (p.id) p.*
    FROM toada.protocolos p
   WHERE p.estado = 'aprovado' AND p.retirado_em IS NULL
   ORDER BY p.id, p.versao_ordem DESC;
COMMENT ON VIEW toada.protocolos_vigentes IS 'Só a versão aprovada mais nova de cada protocolo que está em conhecimento/. O motor e a busca da Dani leem só daqui (DEC-051, DEC-053). Sem linha aqui, o motor usa as fórmulas de motor.md e a Dani as regras fixas.';

CREATE OR REPLACE VIEW toada.exercicios_vigentes AS
  SELECT e.*
    FROM toada.exercicios e
    JOIN toada.protocolos_vigentes v ON v.id = e.catalogo_id AND v.versao = e.catalogo_versao;
COMMENT ON VIEW toada.exercicios_vigentes IS 'O catálogo de exercícios da versão aprovada mais nova. Vazio enquanto o catálogo está em rascunho.';

-- ---------------------------------------------------------------------------------------------------------------
-- 5. A função que o workflow 04 chama (um pedido por arquivo, e um último com a lista do que está em conhecimento/)
-- ---------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION toada.versao_ordem(p_versao text)
RETURNS integer[]
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT array_agg(x::integer ORDER BY n) FROM unnest(string_to_array(p_versao, '.')) WITH ORDINALITY AS t(x, n);
$fn$;
COMMENT ON FUNCTION toada.versao_ordem(text) IS 'A versão (1.2.10) em números ({1,2,10}), para ordenar.';

-- Lê uma lista de texto do pedido (um array JSON; o que não é texto vira texto).
CREATE OR REPLACE FUNCTION toada.lista_texto(p jsonb)
RETURNS text[]
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT COALESCE(array_agg(x ORDER BY n), '{}') FROM jsonb_array_elements_text(
    CASE WHEN jsonb_typeof(p) = 'array' THEN p ELSE '[]'::jsonb END) WITH ORDINALITY AS t(x, n);
$fn$;
COMMENT ON FUNCTION toada.lista_texto(jsonb) IS 'Um array JSON como lista de texto (vazio quando não é array).';

-- O 04: grava um protocolo, o catálogo, ou marca como retirado o que saiu de conhecimento/.
-- Devolve: novo, igual, atualizado (protocolo e catálogo) ou o número de retirados (lista).
-- Uma versão aprovada nunca muda: mudar o texto pede versão nova (DEC-051).
CREATE OR REPLACE FUNCTION toada.publicar_conhecimento(p_pedido jsonb)
RETURNS text
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_tipo   text := p_pedido->>'tipo';
  v_d      jsonb := p_pedido->'dados';
  v_resumo text := p_pedido->>'resumo';
  v_id     text;
  v_versao text;
  v_estado text;
  v_atual  record;
  v_n      integer;
  v_existia boolean := false;
BEGIN
  -- Uma publicação de cada vez.
  PERFORM pg_advisory_xact_lock(hashtext('toada.publicar_conhecimento'));

  IF v_tipo = 'lista' THEN
    -- Uma lista vazia retiraria tudo: só um erro do lado da Action faria isso.
    IF jsonb_typeof(p_pedido->'ids') IS DISTINCT FROM 'array' OR jsonb_array_length(p_pedido->'ids') = 0 THEN
      RAISE EXCEPTION 'lista vazia: nada foi retirado';
    END IF;
    UPDATE toada.protocolos SET retirado_em = now()
     WHERE retirado_em IS NULL AND NOT (id = ANY (toada.lista_texto(p_pedido->'ids')));
    GET DIAGNOSTICS v_n = ROW_COUNT;
    RETURN v_n::text;
  END IF;
  IF v_tipo NOT IN ('protocolo', 'catalogo') OR v_tipo IS NULL THEN RAISE EXCEPTION 'tipo de pedido inválido'; END IF;
  IF jsonb_typeof(v_d) IS DISTINCT FROM 'object' THEN RAISE EXCEPTION 'pedido sem os dados'; END IF;

  v_id := v_d->>'id'; v_versao := v_d->>'versao'; v_estado := v_d->>'estado';
  IF v_tipo = 'catalogo' AND v_id IS DISTINCT FROM 'treino.exercicios' THEN RAISE EXCEPTION 'o catálogo é o treino.exercicios'; END IF;
  IF v_tipo = 'protocolo' AND v_id = 'treino.exercicios' THEN RAISE EXCEPTION 'treino.exercicios é o catálogo'; END IF;

  -- Vale a versão que está na pasta: as maiores ficam retiradas (um revert volta de verdade), as menores voltam a valer.
  UPDATE toada.protocolos SET retirado_em = now()
   WHERE id = v_id AND retirado_em IS NULL AND versao_ordem > toada.versao_ordem(v_versao);
  UPDATE toada.protocolos SET retirado_em = NULL
   WHERE id = v_id AND retirado_em IS NOT NULL AND versao_ordem <= toada.versao_ordem(v_versao);

  SELECT p.resumo, p.estado, p.publicado_em INTO v_atual FROM toada.protocolos p WHERE p.id = v_id AND p.versao = v_versao;
  IF FOUND THEN
    v_existia := true;
    IF v_atual.resumo = v_resumo THEN RETURN 'igual'; END IF;
    IF v_atual.estado = 'aprovado' THEN
      RAISE EXCEPTION 'a versão % de % está aprovada e não muda: suba a versão no cabeçalho', v_versao, v_id;
    END IF;
    DELETE FROM toada.protocolos WHERE id = v_id AND versao = v_versao;   -- os trechos e os exercícios vão junto
  END IF;

  INSERT INTO toada.protocolos (id, versao, versao_ordem, tipo, titulo, area, assina, vale_para, faixas,
                                modo_profissional, estado, aprovado_por, aprovado_em, decisoes, fontes, parametros,
                                exercicios, texto, arquivo, resumo, publicado_em)
  VALUES (v_id, v_versao, toada.versao_ordem(v_versao), v_tipo, v_d->>'titulo', v_d->>'area',
          toada.lista_texto(v_d->'assina'), COALESCE(v_d->'vale_para', '{}'::jsonb), toada.lista_texto(v_d->'faixas'),
          COALESCE((v_d->>'modo_profissional')::boolean, false), v_estado, NULLIF(v_d->>'aprovado_por', ''),
          NULLIF(v_d->>'aprovado_em', '')::date, toada.lista_texto(v_d->'decisoes'), toada.lista_texto(v_d->'fontes'),
          COALESCE(v_d->'parametros', '{}'::jsonb), toada.lista_texto(v_d->'exercicios'), COALESCE(v_d->>'texto', ''),
          p_pedido->>'arquivo', v_resumo, CASE WHEN v_existia THEN v_atual.publicado_em ELSE now() END);

  IF v_tipo = 'protocolo' THEN
    INSERT INTO toada.trechos_protocolo (protocolo_id, versao, ordem, titulo, texto)
    SELECT v_id, v_versao, n, COALESCE(t->>'titulo', ''), t->>'texto'
      FROM jsonb_array_elements(COALESCE(v_d->'trechos', '[]'::jsonb)) WITH ORDINALITY AS x(t, n);
  ELSE
    INSERT INTO toada.exercicios (catalogo_versao, id, nome, musculos, equipamento, locais, nivel, padrao_movimento,
                                  varias_articulacoes, regiao_carga, substitutos, contraindicacoes, como_fazer, adolescentes)
    SELECT v_versao, e->>'id', e->>'nome', toada.lista_texto(e->'musculos'), toada.lista_texto(e->'equipamento'),
           toada.lista_texto(e->'locais'), e->>'nivel', e->>'padrao_movimento',
           COALESCE((e->>'varias_articulacoes')::boolean, false), toada.lista_texto(e->'regiao_carga'),
           toada.lista_texto(e->'substitutos'), toada.lista_texto(e->'contraindicacoes'), toada.lista_texto(e->'como_fazer'),
           (e->>'adolescentes')::boolean
      FROM jsonb_array_elements(COALESCE(v_d->'exercicios_catalogo', '[]'::jsonb)) AS x(e);
  END IF;
  RETURN CASE WHEN v_existia THEN 'atualizado' ELSE 'novo' END;
END
$fn$;
COMMENT ON FUNCTION toada.publicar_conhecimento(jsonb) IS 'Workflow 04: grava um protocolo ou o catálogo de conhecimento/ (tipo protocolo ou catalogo), ou marca como retirado o que saiu da pasta (tipo lista). Versão aprovada não muda (DEC-051).';

-- ---------------------------------------------------------------------------------------------------------------
-- 6. Ninguém de fora: o app só chega ao banco pelo n8n (DEC-098)
-- ---------------------------------------------------------------------------------------------------------------
REVOKE ALL ON toada.protocolos, toada.trechos_protocolo, toada.exercicios, toada.protocolos_vigentes,
              toada.exercicios_vigentes FROM PUBLIC;
REVOKE ALL ON FUNCTION toada.versao_ordem(text), toada.lista_texto(jsonb), toada.publicar_conhecimento(jsonb) FROM PUBLIC;
