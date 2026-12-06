-- 017_amostras.sql — As Amostras dos protocolos e as telas de Protocolos do administrador (administrador.md; DEC-158).
--
-- O que é: os planos que o motor gera para os cenários de personas inventadas de cenarios.md (DEC-067), gravados a
--   cada Merge, e o que as telas Protocolos (AR) e Protocolo (AR2) leem: o estado de cada protocolo, a versão em uso,
--   quem aprovou e quando, a próxima revisão anual (DEC-058), o histórico de versões e as Amostras. Nunca de pessoas
--   reais: a tabela não tem pessoa_id, e as entradas são as dos cenários do repositório.
-- Quem usa: o workflow 78 (toada.gravar_amostras, chamada pela Action "Publicar no banco e no n8n" no Merge, com o
--   token de publicação e a prova do GitHub; toada.admin_protocolos, chamada pelo app do administrador, sempre depois
--   da toada.admin_porteiro na mesma chamada).
-- Pode rodar de novo: sim. CREATE ... IF NOT EXISTS e CREATE OR REPLACE.
-- Esquema: toada. Dono: toada_n8n.
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- 1. As Amostras

CREATE TABLE IF NOT EXISTS toada.amostras_plano (
  id         bigint      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  versao     text        NOT NULL CHECK (versao ~ '^[0-9a-f]{40}$'),
  cenario    text        NOT NULL CHECK (cenario ~ '^[0-9]{2}$'),
  titulo     text        NOT NULL CHECK (length(titulo) BETWEEN 1 AND 200),
  protocolos jsonb       NOT NULL DEFAULT '[]'::jsonb CHECK (jsonb_typeof(protocolos) = 'array'),
  resultado  jsonb       NOT NULL CHECK (jsonb_typeof(resultado) = 'object' AND length(resultado::text) <= 200000),
  passou     boolean     NOT NULL,
  falhas     text[]      NOT NULL DEFAULT '{}' CHECK (cardinality(falhas) <= 100),
  fora       text[]      NOT NULL DEFAULT '{}' CHECK (cardinality(fora) <= 50),
  gerada_em  timestamptz NOT NULL DEFAULT now(),
  UNIQUE (versao, cenario)
);
COMMENT ON TABLE  toada.amostras_plano IS 'Os planos gerados pelo motor para os cenários de personas inventadas de cenarios.md, a cada Merge, para o profissional auditar em Protocolos antes de assinar (DEC-067, DEC-158). Nunca de pessoas reais. Ficam as dos últimos 30 Merges.';
COMMENT ON COLUMN toada.amostras_plano.id IS 'O número da amostra.';
COMMENT ON COLUMN toada.amostras_plano.versao IS 'O commit da main do toada-sistema que gerou a amostra (o mesmo conhecimento/ publicado pelo 04 naquele Merge).';
COMMENT ON COLUMN toada.amostras_plano.cenario IS 'O número do cenário em cenarios.md (01, 02...).';
COMMENT ON COLUMN toada.amostras_plano.titulo IS 'O título do cenário (a persona inventada e o objetivo).';
COMMENT ON COLUMN toada.amostras_plano.protocolos IS 'Os protocolos que o cenário usa, com a versão de cada um publicada naquele Merge: [{id, versao}].';
COMMENT ON COLUMN toada.amostras_plano.resultado IS 'O que o motor devolveu para o cenário (as metas e a primeira semana de treino).';
COMMENT ON COLUMN toada.amostras_plano.passou IS 'Se o cenário passou em todos os testes que o motor já cumpre.';
COMMENT ON COLUMN toada.amostras_plano.falhas IS 'Cada teste que não passou, em texto curto (o esperado e o obtido).';
COMMENT ON COLUMN toada.amostras_plano.fora IS 'O que o cenário pede e o motor ainda não faz (ex.: as ideias do dia, no grupo 4).';
COMMENT ON COLUMN toada.amostras_plano.gerada_em IS 'Quando a amostra foi gravada.';
CREATE INDEX IF NOT EXISTS amostras_plano_gerada ON toada.amostras_plano (gerada_em DESC);

-- A versão em uso de um protocolo: a mais nova publicada e não retirada (rascunho, em revisão ou aprovada).
CREATE OR REPLACE FUNCTION toada.protocolo_em_uso(p_id text)
RETURNS toada.protocolos
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT * FROM toada.protocolos WHERE id = p_id AND retirado_em IS NULL ORDER BY versao_ordem DESC LIMIT 1;
$fn$;
COMMENT ON FUNCTION toada.protocolo_em_uso(text) IS 'A versão mais nova publicada e não retirada de um protocolo (o que está em conhecimento/ hoje), aprovada ou não.';

-- Grava as amostras de um Merge (workflow 78). Pedido: { versao, amostras: [{ cenario, titulo, protocolos: [ids],
-- resultado, passou, falhas, fora }] }. Tudo ou nada; o mesmo Merge de novo troca as amostras dele.
CREATE OR REPLACE FUNCTION toada.gravar_amostras(p jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_versao text := p->>'versao';
  v_a      jsonb;
  v_n      integer := 0;
  v_x      integer;
BEGIN
  IF v_versao IS NULL OR v_versao !~ '^[0-9a-f]{40}$' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'versao_invalida'); END IF;
  IF jsonb_typeof(p->'amostras') IS DISTINCT FROM 'array' OR jsonb_array_length(p->'amostras') NOT BETWEEN 1 AND 200 THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'amostras_invalidas');
  END IF;
  DELETE FROM toada.amostras_plano WHERE versao = v_versao;
  FOR v_a IN SELECT x FROM jsonb_array_elements(p->'amostras') x LOOP
    INSERT INTO toada.amostras_plano (versao, cenario, titulo, protocolos, resultado, passou, falhas, fora)
    VALUES (v_versao, v_a->>'cenario', v_a->>'titulo',
      -- A versão de cada protocolo é a publicada agora (o 04 publica conhecimento/ antes, no mesmo Merge).
      coalesce((SELECT jsonb_agg(jsonb_build_object('id', i, 'versao', (toada.protocolo_em_uso(i)).versao) ORDER BY i)
                  FROM jsonb_array_elements_text(CASE WHEN jsonb_typeof(v_a->'protocolos') = 'array' THEN v_a->'protocolos' ELSE '[]'::jsonb END) i),
               '[]'::jsonb),
      v_a->'resultado', (v_a->>'passou')::boolean,
      coalesce(ARRAY(SELECT left(f, 500) FROM jsonb_array_elements_text(CASE WHEN jsonb_typeof(v_a->'falhas') = 'array' THEN v_a->'falhas' ELSE '[]'::jsonb END) f), '{}'),
      coalesce(ARRAY(SELECT left(f, 300) FROM jsonb_array_elements_text(CASE WHEN jsonb_typeof(v_a->'fora') = 'array' THEN v_a->'fora' ELSE '[]'::jsonb END) f), '{}'));
    v_n := v_n + 1;
  END LOOP;
  -- Ficam as dos últimos 30 Merges.
  DELETE FROM toada.amostras_plano a
   WHERE a.versao NOT IN (SELECT versao FROM toada.amostras_plano GROUP BY versao ORDER BY max(gerada_em) DESC LIMIT 30);
  GET DIAGNOSTICS v_x = ROW_COUNT;
  RETURN jsonb_build_object('ok', true, 'gravadas', v_n, 'apagadas', v_x,
    'falharam', (SELECT count(*) FROM toada.amostras_plano WHERE versao = v_versao AND NOT passou));
EXCEPTION WHEN check_violation OR not_null_violation OR invalid_text_representation OR unique_violation THEN
  RETURN jsonb_build_object('ok', false, 'motivo', 'amostra_invalida');
END
$fn$;
COMMENT ON FUNCTION toada.gravar_amostras(jsonb) IS 'Workflow 78 (POST /amostras, só da Action na main): grava as amostras dos cenários de um Merge, com a versão de cada protocolo publicada naquele Merge; ficam as dos últimos 30 (DEC-067, DEC-158).';

-- 2. As telas Protocolos (AR) e Protocolo (AR2). Só mostram: aprovar é um PR no GitHub (DEC-051).
CREATE OR REPLACE FUNCTION toada.admin_protocolos(p_tela text, p jsonb)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_ult text := (SELECT versao FROM toada.amostras_plano ORDER BY gerada_em DESC, id DESC LIMIT 1);
  v_p   toada.protocolos%ROWTYPE;
BEGIN
  CASE p_tela
  WHEN 'protocolos' THEN
    -- A lista por área, com o estado da versão em uso, quem aprovou e quando e a próxima revisão anual (DEC-058).
    RETURN jsonb_build_object('ok', true,
      'amostras', CASE WHEN v_ult IS NULL THEN NULL ELSE jsonb_build_object(
                    'gerada_em', (SELECT max(gerada_em) FROM toada.amostras_plano WHERE versao = v_ult),
                    'cenarios', (SELECT count(*) FROM toada.amostras_plano WHERE versao = v_ult),
                    'falharam', (SELECT count(*) FROM toada.amostras_plano WHERE versao = v_ult AND NOT passou)) END,
      'protocolos', coalesce((
        SELECT jsonb_agg(jsonb_build_object(
                 'id', u.id, 'titulo', u.titulo, 'area', u.area, 'tipo', u.tipo, 'versao', u.versao, 'estado', u.estado,
                 -- Quem aprovou, quando e a próxima revisão são da versão que vale para o motor e para a Dani (a
                 -- aprovada mais nova), que pode ser mais antiga que a em uso (um rascunho por cima, DEC-053).
                 'versao_vigente', v.versao, 'aprovado_por', v.aprovado_por, 'aprovado_em', v.aprovado_em,
                 'proxima_revisao', (v.aprovado_em + interval '1 year')::date,
                 'modo_profissional', u.modo_profissional)
               ORDER BY u.area, u.titulo)
          FROM (SELECT DISTINCT ON (id) * FROM toada.protocolos WHERE retirado_em IS NULL ORDER BY id, versao_ordem DESC) u
          LEFT JOIN toada.protocolos_vigentes v ON v.id = u.id), '[]'::jsonb));

  WHEN 'protocolo' THEN
    v_p := toada.protocolo_em_uso(p->>'id');
    IF v_p.id IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_protocolo'); END IF;
    RETURN jsonb_build_object('ok', true,
      'id', v_p.id, 'titulo', v_p.titulo, 'area', v_p.area, 'tipo', v_p.tipo, 'versao', v_p.versao, 'estado', v_p.estado,
      -- A aprovação e a próxima revisão são da versão vigente (a aprovada mais nova); o histórico mostra cada versão.
      'versao_vigente', (SELECT v.versao FROM toada.protocolos_vigentes v WHERE v.id = v_p.id),
      'aprovado_por', (SELECT v.aprovado_por FROM toada.protocolos_vigentes v WHERE v.id = v_p.id),
      'aprovado_em', (SELECT v.aprovado_em FROM toada.protocolos_vigentes v WHERE v.id = v_p.id),
      'proxima_revisao', (SELECT (v.aprovado_em + interval '1 year')::date FROM toada.protocolos_vigentes v WHERE v.id = v_p.id),
      'assina', to_jsonb(v_p.assina), 'faixas', to_jsonb(v_p.faixas), 'modo_profissional', v_p.modo_profissional,
      'decisoes', to_jsonb(v_p.decisoes), 'fontes', to_jsonb(v_p.fontes), 'parametros', v_p.parametros,
      'texto', CASE WHEN v_p.tipo = 'protocolo' THEN v_p.texto END,
      'exercicios', CASE WHEN v_p.tipo = 'catalogo' THEN (SELECT count(*) FROM toada.exercicios e WHERE e.catalogo_versao = v_p.versao) END,
      'versoes', (SELECT jsonb_agg(jsonb_build_object('versao', r.versao, 'estado', r.estado, 'aprovado_por', r.aprovado_por,
                     'aprovado_em', r.aprovado_em, 'publicado_em', r.publicado_em, 'retirado_em', r.retirado_em) ORDER BY r.versao_ordem DESC)
                    FROM toada.protocolos r WHERE r.id = v_p.id),
      -- As Amostras do último Merge que usam este protocolo (DEC-067). Nunca de pessoas reais.
      'amostras', coalesce((SELECT jsonb_agg(jsonb_build_object('cenario', a.cenario, 'titulo', a.titulo, 'passou', a.passou,
                      'falhas', to_jsonb(a.falhas), 'fora', to_jsonb(a.fora), 'resultado', a.resultado,
                      'versao_protocolo', (SELECT x->>'versao' FROM jsonb_array_elements(a.protocolos) x WHERE x->>'id' = v_p.id LIMIT 1),
                      'gerada_em', a.gerada_em) ORDER BY a.cenario)
                    FROM toada.amostras_plano a
                   WHERE a.versao = v_ult AND a.protocolos @> jsonb_build_array(jsonb_build_object('id', v_p.id))), '[]'::jsonb));

  ELSE
    RETURN jsonb_build_object('ok', false, 'motivo', 'tela_desconhecida');
  END CASE;
END
$fn$;
COMMENT ON FUNCTION toada.admin_protocolos(text, jsonb) IS 'Workflow 78 (POST /admin/protocolos): as telas Protocolos e Protocolo do administrador; só mostram (aprovar é um PR, DEC-051). Só depois da toada.admin_porteiro (DEC-158).';

REVOKE ALL ON TABLE toada.amostras_plano FROM PUBLIC;
REVOKE ALL ON FUNCTION toada.protocolo_em_uso(text), toada.gravar_amostras(jsonb), toada.admin_protocolos(text, jsonb) FROM PUBLIC;
