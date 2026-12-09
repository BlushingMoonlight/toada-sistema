-- 037_dani_reenvio.sql — O "Tentar de novo" da conversa sem mensagem em dobro (DEC-210; o item 6 da seção 6 do
-- docs/fase3/plano.md, DEC-193).
--
-- O que é: a coluna id_local em toada.mensagens (o número que o aparelho dá à mensagem da pessoa, único por pessoa, como
--   nas refeições e na água do sql/026) e as funções que o usam. No reenvio com o mesmo id_local, a mensagem já gravada
--   é aproveitada (não se grava outra nem conta de novo no teto do dia); já respondida, a resposta volta como está, sem
--   a IA; sem resposta, a IA é chamada de novo, mas só se ela ainda for a última mensagem da pessoa (senão, o motivo
--   reenvio_antigo, e a resposta atrasada da IA não é gravada). Sem id_local (o app antigo), como no sql/031. Funções:
--   id_local_dani, respostas_da_mensagem, tem_mensagem_depois, reenvio_dani (novas); pedido_dani e gravar_conversa
--   (as do sql/031, mais o id_local; o resto igual).
-- Quem usa: o workflow 20 (a conversa). O teste é o testes/sql/dani_reenvio.sql.
-- Pode rodar de novo: sim (ADD COLUMN IF NOT EXISTS, CREATE INDEX IF NOT EXISTS, CREATE OR REPLACE).
-- Esquema: toada. Dono: toada_n8n. O id_local não diz nada da pessoa (é um número aleatório do aparelho) e sai com a
--   mensagem. Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. A coluna
-- ---------------------------------------------------------------------------------------------------------------
ALTER TABLE toada.mensagens ADD COLUMN IF NOT EXISTS id_local uuid CHECK (id_local IS NULL OR papel = 'pessoa');
COMMENT ON COLUMN toada.mensagens.id_local IS 'Na mensagem da pessoa: o número que o aparelho deu a ela (DEC-210). O "Tentar de novo" manda o mesmo, e o servidor aproveita a mensagem já gravada em vez de gravar outra. Vazio nas respostas da Dani e nas mensagens do app antigo.';
CREATE UNIQUE INDEX IF NOT EXISTS mensagens_id_local ON toada.mensagens (pessoa_id, id_local) WHERE id_local IS NOT NULL;

-- ---------------------------------------------------------------------------------------------------------------
-- 2. O id_local do pedido e a resposta já gravada
-- ---------------------------------------------------------------------------------------------------------------
-- { ok, id_local }: vazio (ou ausente) é o app antigo (ok, id_local nulo); um uuid (com ou sem os hífens, como o
-- T.novoId do app) é o id_local; qualquer outra coisa não serve (ok falso).
CREATE OR REPLACE FUNCTION toada.id_local_dani(p_mensagem jsonb)
RETURNS jsonb
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE
    WHEN p_mensagem -> 'id_local' IS NULL OR jsonb_typeof(p_mensagem -> 'id_local') = 'null'
         OR (jsonb_typeof(p_mensagem -> 'id_local') = 'string' AND btrim(p_mensagem ->> 'id_local') = '')
      THEN jsonb_build_object('ok', true, 'id_local', NULL)
    WHEN jsonb_typeof(p_mensagem -> 'id_local') = 'string'
         AND p_mensagem ->> 'id_local' ~* '^[0-9a-f]{8}-?[0-9a-f]{4}-?[0-9a-f]{4}-?[0-9a-f]{4}-?[0-9a-f]{12}$'
      THEN jsonb_build_object('ok', true, 'id_local', lower((p_mensagem ->> 'id_local')::uuid::text))
    ELSE jsonb_build_object('ok', false, 'id_local', NULL)
  END;
$fn$;
COMMENT ON FUNCTION toada.id_local_dani(jsonb) IS 'Lê o id_local do pedido da conversa (DEC-210): vazio é o app antigo; um uuid, com ou sem os hífens, vale; o resto é pedido inválido.';

-- A resposta já gravada de uma mensagem da pessoa: as mensagens da Dani depois dela, até a próxima da pessoa (a ia, os
-- textos fixos ou a falha, no formato das respostas da toada.gravar_conversa), e a proposta que veio com elas, se ainda
-- espera a pessoa. respostas vazio: a mensagem ainda não tem resposta.
CREATE OR REPLACE FUNCTION toada.respostas_da_mensagem(p_pessoa uuid, p_mensagem bigint)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  WITH resp AS (
    SELECT m.id, m.texto, m.origem, m.chave_texto
      FROM toada.mensagens m
     WHERE m.pessoa_id = p_pessoa AND m.papel = 'dani' AND m.id > p_mensagem
       AND m.id < coalesce((SELECT min(x.id) FROM toada.mensagens x WHERE x.pessoa_id = p_pessoa AND x.papel = 'pessoa' AND x.id > p_mensagem),
                           9223372036854775807)
  )
  SELECT jsonb_build_object(
    'respostas', coalesce((SELECT jsonb_agg(jsonb_strip_nulls(jsonb_build_object('texto', r.texto, 'origem', r.origem, 'chave', r.chave_texto)) ORDER BY r.id)
                             FROM resp r), '[]'::jsonb),
    'proposta', (SELECT pp FROM toada.proposta_da_pessoa(p_pessoa) pp
                  WHERE EXISTS (SELECT 1 FROM toada.propostas p JOIN resp r ON r.id = p.mensagem_id WHERE p.id = (pp ->> 'id')::uuid)));
$fn$;
COMMENT ON FUNCTION toada.respostas_da_mensagem(uuid, bigint) IS 'A resposta já gravada de uma mensagem da pessoa (DEC-210): as mensagens da Dani depois dela até a próxima da pessoa e a proposta que veio com elas, se ainda espera. Vazia: a mensagem ainda não tem resposta.';

-- A pessoa já mandou outra mensagem depois desta: a desta não é mais a última. Uma resposta a ela entraria depois da
-- conversa nova (e seria lida como resposta da outra), e o pedido à IA terminaria numa fala da Dani. Por isso ela não
-- vai à IA nem recebe resposta gravada (reenvio_antigo, DEC-210).
CREATE OR REPLACE FUNCTION toada.tem_mensagem_depois(p_pessoa uuid, p_mensagem bigint)
RETURNS boolean
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT EXISTS (SELECT 1 FROM toada.mensagens m WHERE m.pessoa_id = p_pessoa AND m.papel = 'pessoa' AND m.id > p_mensagem);
$fn$;
COMMENT ON FUNCTION toada.tem_mensagem_depois(uuid, bigint) IS 'Se a pessoa já mandou outra mensagem depois desta (DEC-210): a desta deixa de ser a última, e o reenvio sem resposta volta com reenvio_antigo, sem a IA.';

-- O reenvio (workflow 20, logo depois do porteiro): com um id_local já gravado e a resposta já gravada, o 20 devolve a
-- resposta sem passar pela porta, pela segurança nem pela IA. { ok, respondida, repetida, mensagem_id, respostas,
-- proposta }; sem id_local ou sem a mensagem, respondida falso e o caminho de sempre. Sem resposta e com outra mensagem
-- da pessoa depois, reenvio_antigo (o 20 responde sem a IA). A conta que está sendo excluída não lê nada (sem_conta),
-- como na toada.conversa_historico. Sem o portão: só devolve o que já está no histórico da pessoa.
CREATE OR REPLACE FUNCTION toada.reenvio_dani(p_pessoa uuid, p_mensagem jsonb)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_loc jsonb := toada.id_local_dani(coalesce(p_mensagem, '{}'::jsonb));
  v_id  bigint;
  v_r   jsonb;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM toada.pessoas WHERE id = p_pessoa AND estado <> 'excluindo') THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_conta'); END IF;
  IF NOT (v_loc ->> 'ok')::boolean THEN RETURN jsonb_build_object('ok', false, 'motivo', 'pedido_invalido'); END IF;
  IF v_loc ->> 'id_local' IS NULL THEN RETURN jsonb_build_object('ok', true, 'respondida', false, 'repetida', false); END IF;
  SELECT m.id INTO v_id FROM toada.mensagens m
   WHERE m.pessoa_id = p_pessoa AND m.id_local = (v_loc ->> 'id_local')::uuid AND m.papel = 'pessoa';
  IF v_id IS NULL THEN RETURN jsonb_build_object('ok', true, 'respondida', false, 'repetida', false); END IF;
  v_r := toada.respostas_da_mensagem(p_pessoa, v_id);
  IF jsonb_array_length(v_r -> 'respostas') = 0 AND toada.tem_mensagem_depois(p_pessoa, v_id) THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'reenvio_antigo', 'respondida', false, 'repetida', true, 'mensagem_id', v_id);
  END IF;
  IF jsonb_array_length(v_r -> 'respostas') = 0 THEN
    RETURN jsonb_build_object('ok', true, 'respondida', false, 'repetida', true, 'mensagem_id', v_id);
  END IF;
  RETURN jsonb_build_object('ok', true, 'respondida', true, 'repetida', true, 'mensagem_id', v_id,
                            'respostas', v_r -> 'respostas', 'proposta', v_r -> 'proposta');
END
$fn$;
COMMENT ON FUNCTION toada.reenvio_dani(uuid, jsonb) IS 'Workflow 20, logo depois do porteiro (DEC-210): o reenvio com um id_local já gravado e já respondido devolve a resposta gravada, sem a porta, a segurança nem a IA; sem resposta e com outra mensagem da pessoa depois, reenvio_antigo; senão, o caminho de sempre. A conta em exclusão: sem_conta.';

-- ---------------------------------------------------------------------------------------------------------------
-- 3. O pedido da conversa com o id_local (a do sql/031, mais o reenvio; o resto igual)
-- ---------------------------------------------------------------------------------------------------------------
-- p_mensagem: { texto, tela, id_local }; p_base: a resposta do workflow 24. No reenvio (o mesmo id_local, o mesmo
-- texto), a mensagem já gravada é aproveitada: não se grava outra nem conta de novo no teto do dia; já respondida, volta
-- a resposta gravada (respondida, sem o corpo), e o 20 não chama a IA.
CREATE OR REPLACE FUNCTION toada.pedido_dani(p_pessoa uuid, p_mensagem jsonb, p_base jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_porta  jsonb;
  v_faixa  text;
  v_instr  jsonb;
  v_texto  text := btrim(coalesce(p_mensagem ->> 'texto', ''));
  v_tela   text := CASE WHEN p_mensagem ->> 'tela' ~ '^[A-Za-z0-9_./-]{1,40}$' THEN p_mensagem ->> 'tela' END;
  v_loc    jsonb := toada.id_local_dani(coalesce(p_mensagem, '{}'::jsonb));
  v_id     bigint;
  v_antigo toada.mensagens;
  v_resp   jsonb;
  v_var    text;
  v_msgs   json;
  v_modelo text := coalesce(toada.ia_valor('modelo_conversa') #>> '{}', 'claude-sonnet-5-5');
  v_esf    text := coalesce(toada.ia_valor('esforco') #>> '{}', 'low');
BEGIN
  PERFORM toada.exigir_ia(p_pessoa);
  IF NOT (v_loc ->> 'ok')::boolean THEN RETURN jsonb_build_object('ok', false, 'motivo', 'pedido_invalido'); END IF;
  IF v_loc ->> 'id_local' IS NOT NULL THEN
    -- Uma de cada vez por pessoa: o mesmo id_local mandado duas vezes ao mesmo tempo não grava duas.
    PERFORM 1 FROM toada.pessoas WHERE id = p_pessoa FOR NO KEY UPDATE;
    SELECT * INTO v_antigo FROM toada.mensagens m
     WHERE m.pessoa_id = p_pessoa AND m.id_local = (v_loc ->> 'id_local')::uuid AND m.papel = 'pessoa';
  END IF;
  IF v_antigo.id IS NOT NULL THEN
    -- O mesmo id_local com outro texto não é um reenvio: a segurança (21) conferiu o texto novo, não o gravado.
    IF v_antigo.texto IS DISTINCT FROM v_texto THEN RETURN jsonb_build_object('ok', false, 'motivo', 'id_local_repetido'); END IF;
    v_resp := toada.respostas_da_mensagem(p_pessoa, v_antigo.id);
    IF jsonb_array_length(v_resp -> 'respostas') > 0 THEN
      RETURN jsonb_build_object('ok', true, 'respondida', true, 'repetida', true, 'mensagem_id', v_antigo.id,
                                'respostas', v_resp -> 'respostas', 'proposta', v_resp -> 'proposta');
    END IF;
    -- Sem resposta, mas a pessoa já mandou outra depois: não vai à IA (o app oferece mandar como mensagem nova).
    IF toada.tem_mensagem_depois(p_pessoa, v_antigo.id) THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'reenvio_antigo', 'mensagem_id', v_antigo.id);
    END IF;
  END IF;
  v_porta := toada.porta_dani(p_pessoa);
  -- No reenvio, a mensagem já está contada no teto do dia: o limite_do_dia não a barra (as instruções ainda valem).
  IF v_antigo.id IS NOT NULL AND v_porta ->> 'motivo' = 'limite_do_dia' THEN
    v_porta := jsonb_build_object('aberta', toada.instrucoes_dani('dani.instrucoes', v_porta ->> 'faixa') IS NOT NULL,
                                  'motivo', CASE WHEN toada.instrucoes_dani('dani.instrucoes', v_porta ->> 'faixa') IS NULL THEN 'em_preparo' END,
                                  'faixa', v_porta ->> 'faixa');
  END IF;
  IF NOT (v_porta ->> 'aberta')::boolean THEN RETURN jsonb_build_object('ok', false, 'motivo', v_porta ->> 'motivo'); END IF;
  IF length(v_texto) NOT BETWEEN 1 AND 2000 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'texto_invalido'); END IF;
  v_faixa := v_porta ->> 'faixa';
  v_instr := toada.instrucoes_dani('dani.instrucoes', v_faixa);

  IF v_antigo.id IS NOT NULL THEN
    v_id := v_antigo.id;
    v_tela := coalesce(v_tela, v_antigo.tela);
  ELSE
    INSERT INTO toada.mensagens (pessoa_id, papel, texto, origem, tela, id_local)
    VALUES (p_pessoa, 'pessoa', v_texto, 'pessoa', v_tela, (v_loc ->> 'id_local')::uuid)
    RETURNING id INTO v_id;
  END IF;
  v_var := toada.base_em_texto(coalesce(p_base, '{}'::jsonb)) || E'\n<pessoa>\n' || toada.contexto_dani(p_pessoa, v_tela)::text || E'\n</pessoa>';
  v_msgs := toada.janela_dani(p_pessoa, coalesce((toada.ia_valor('janela'))::text::integer, 12));
  RETURN jsonb_build_object('ok', true, 'respondida', false, 'repetida', v_antigo.id IS NOT NULL,
    'mensagem_id', v_id, 'modelo', v_modelo, 'faixa', v_faixa, 'instrucoes_versao', v_instr -> 'versao',
    'corpo', toada.montar_corpo(v_modelo, coalesce((toada.ia_valor('teto'))::text::integer, 1500), v_esf, v_instr ->> 'texto', v_var, v_msgs, toada.schema_dani(v_faixa)),
    -- Cortada (stop_reason max_tokens), o mesmo pedido vai de novo com o teto maior (DEC-178).
    'corpo_repeticao', toada.montar_corpo(v_modelo, coalesce((toada.ia_valor('teto_repeticao'))::text::integer, 3000), v_esf, v_instr ->> 'texto', v_var, v_msgs, toada.schema_dani(v_faixa)));
END
$fn$;
COMMENT ON FUNCTION toada.pedido_dani(uuid, jsonb, jsonb) IS 'Workflow 20: o portão (toada.exigir_ia) e a porta (as instruções publicadas), grava a mensagem da pessoa e monta o corpo do pedido ao Claude na ordem estável (o fixo com o cache_control, a Base e a pessoa, a janela com o resumo), com o teto e o da repetição (DEC-178, DEC-188). No reenvio com o mesmo id_local (DEC-210), aproveita a mensagem gravada, sem contar de novo no teto do dia, e, já respondida, devolve a resposta gravada sem o corpo; sem resposta e com outra mensagem da pessoa depois, reenvio_antigo, sem o corpo.';

-- ---------------------------------------------------------------------------------------------------------------
-- 4. A gravação com o id_local (a do sql/031, mais o reenvio; o resto igual)
-- ---------------------------------------------------------------------------------------------------------------
-- p_dados: { origem: texto_fixo, texto, tela, id_local, conferencia } (o sinal veio da lista, antes da IA) ou
--   { origem: ia, mensagem_id, resposta, conferencia, uso }. No reenvio do texto fixo (o mesmo id_local), a mensagem
--   da pessoa não é gravada de novo e, já respondida, volta a resposta gravada. A resposta da IA a uma mensagem que já
--   tem resposta (dois reenvios ao mesmo tempo) anota o uso e devolve a resposta gravada, sem gravar outra; a uma
--   mensagem que já não é a última da pessoa, anota o uso e volta com reenvio_antigo, sem gravar nada.
CREATE OR REPLACE FUNCTION toada.gravar_conversa(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_d      jsonb := coalesce(p_dados, '{}'::jsonb);
  v_conf   jsonb := coalesce(v_d -> 'conferencia', '{}'::jsonb);
  v_faixa  text;
  v_msg    bigint := (v_d ->> 'mensagem_id')::bigint;
  v_t      jsonb;
  v_saidas jsonb := '[]'::jsonb;
  v_id     bigint;
  v_prop   jsonb;
  v_uso    jsonb := v_d -> 'uso';
  v_texto  text;
  v_loc    jsonb := toada.id_local_dani(v_d);
  v_antigo toada.mensagens;
  v_resp   jsonb;
BEGIN
  SELECT CASE WHEN toada.faixa_etaria(p.data_nascimento) = '14-17' THEN '14_17' ELSE 'adulto' END INTO v_faixa FROM toada.pessoas p WHERE p.id = p_pessoa;
  IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_conta'); END IF;
  IF v_d ->> 'origem' = 'texto_fixo' THEN
    v_texto := btrim(coalesce(v_d ->> 'texto', ''));
    IF length(v_texto) NOT BETWEEN 1 AND 2000 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'texto_invalido'); END IF;
    IF NOT (v_loc ->> 'ok')::boolean THEN RETURN jsonb_build_object('ok', false, 'motivo', 'pedido_invalido'); END IF;
    IF v_loc ->> 'id_local' IS NOT NULL THEN
      PERFORM 1 FROM toada.pessoas WHERE id = p_pessoa FOR NO KEY UPDATE;
      SELECT * INTO v_antigo FROM toada.mensagens m
       WHERE m.pessoa_id = p_pessoa AND m.id_local = (v_loc ->> 'id_local')::uuid AND m.papel = 'pessoa';
    END IF;
    IF v_antigo.id IS NOT NULL THEN
      IF v_antigo.texto IS DISTINCT FROM v_texto THEN RETURN jsonb_build_object('ok', false, 'motivo', 'id_local_repetido'); END IF;
      v_resp := toada.respostas_da_mensagem(p_pessoa, v_antigo.id);
      IF jsonb_array_length(v_resp -> 'respostas') > 0 THEN
        RETURN jsonb_build_object('ok', true, 'repetida', true, 'respostas', v_resp -> 'respostas', 'proposta', v_resp -> 'proposta',
                                  'proposta_recusada', NULL, 'precisa_resumo', false);
      END IF;
      IF toada.tem_mensagem_depois(p_pessoa, v_antigo.id) THEN RETURN jsonb_build_object('ok', false, 'motivo', 'reenvio_antigo'); END IF;
    ELSE
      INSERT INTO toada.mensagens (pessoa_id, papel, texto, origem, tela, id_local)
      VALUES (p_pessoa, 'pessoa', v_texto, 'pessoa', CASE WHEN v_d ->> 'tela' ~ '^[A-Za-z0-9_./-]{1,40}$' THEN v_d ->> 'tela' END,
              (v_loc ->> 'id_local')::uuid);
    END IF;
  ELSIF v_d ->> 'origem' = 'ia' THEN
    IF NOT EXISTS (SELECT 1 FROM toada.mensagens WHERE id = v_msg AND pessoa_id = p_pessoa AND papel = 'pessoa') THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'sem_mensagem');
    END IF;
    IF jsonb_typeof(v_uso) = 'object' THEN
      PERFORM toada.anotar_uso_ia(p_pessoa, 'conversa', v_uso ->> 'modelo', (v_uso ->> 'entrada')::integer, (v_uso ->> 'cache_leitura')::integer,
                                  (v_uso ->> 'cache_escrita')::integer, (v_uso ->> 'saida')::integer);
    END IF;
    UPDATE toada.ia_estado SET ultimo_sucesso_em = clock_timestamp(), falhas_seguidas = 0 WHERE id = 1;
    -- Dois reenvios ao mesmo tempo: o segundo a gravar encontra a resposta do primeiro e devolve essa (o uso fica anotado).
    PERFORM 1 FROM toada.pessoas WHERE id = p_pessoa FOR NO KEY UPDATE;
    v_resp := toada.respostas_da_mensagem(p_pessoa, v_msg);
    IF jsonb_array_length(v_resp -> 'respostas') > 0 THEN
      RETURN jsonb_build_object('ok', true, 'repetida', true, 'respostas', v_resp -> 'respostas', 'proposta', v_resp -> 'proposta',
                                'proposta_recusada', NULL, 'precisa_resumo', false);
    END IF;
    -- Só a última mensagem da pessoa recebe resposta: a de uma mensagem que já não é a última entraria depois da conversa
    -- nova e seria lida como resposta da outra. O uso fica anotado; nada se grava.
    IF toada.tem_mensagem_depois(p_pessoa, v_msg) THEN RETURN jsonb_build_object('ok', false, 'motivo', 'reenvio_antigo'); END IF;
  ELSE
    RETURN jsonb_build_object('ok', false, 'motivo', 'pedido_invalido');
  END IF;

  -- Com sinal (da lista antes da IA, ou da Dani depois), a pessoa recebe os textos fixos, nunca um texto gerado sobre o
  -- assunto (DEC-011); a resposta da IA, se houve, é descartada.
  IF coalesce((v_conf ->> 'responder_fixo')::boolean, false) OR v_d ->> 'origem' = 'texto_fixo' THEN
    FOR v_t IN SELECT x FROM jsonb_array_elements(CASE WHEN jsonb_typeof(v_conf -> 'textos') = 'array' THEN v_conf -> 'textos' ELSE '[]'::jsonb END) x LOOP
      CONTINUE WHEN length(coalesce(v_t ->> 'texto', '')) NOT BETWEEN 1 AND 4000;
      INSERT INTO toada.mensagens (pessoa_id, papel, texto, origem, chave_texto)
      VALUES (p_pessoa, 'dani', v_t ->> 'texto', 'texto_fixo', CASE WHEN v_t ->> 'chave' ~ '^[a-z0-9_.]{1,80}$' THEN v_t ->> 'chave' END);
      v_saidas := v_saidas || jsonb_build_object('texto', v_t ->> 'texto', 'origem', 'texto_fixo', 'chave', v_t ->> 'chave', 'rascunho', v_t -> 'rascunho');
    END LOOP;
    -- A dor sem região: a 7.3 não sai (DEC-180); a Dani pergunta onde dói.
    IF coalesce((v_conf ->> 'precisa_regiao')::boolean, false) AND NOT v_saidas @> '[{"chave": "seguranca.7_3"}]'::jsonb THEN
      v_t := toada.texto_dani('dani.onde_doi', v_faixa);
      IF v_t IS NOT NULL THEN
        INSERT INTO toada.mensagens (pessoa_id, papel, texto, origem, chave_texto) VALUES (p_pessoa, 'dani', v_t ->> 'texto', 'texto_fixo', 'dani.onde_doi');
        v_saidas := v_saidas || jsonb_build_object('texto', v_t ->> 'texto', 'origem', 'texto_fixo', 'chave', 'dani.onde_doi', 'rascunho', v_t -> 'rascunho');
      END IF;
    END IF;
    -- Nenhum texto (todos já vistos, por exemplo): a pessoa nunca fica sem resposta.
    IF jsonb_array_length(v_saidas) = 0 THEN
      v_t := toada.texto_dani('dani.nao_consegui', v_faixa);
      INSERT INTO toada.mensagens (pessoa_id, papel, texto, origem, chave_texto) VALUES (p_pessoa, 'dani', v_t ->> 'texto', 'texto_fixo', 'dani.nao_consegui');
      v_saidas := jsonb_build_array(jsonb_build_object('texto', v_t ->> 'texto', 'origem', 'texto_fixo', 'chave', 'dani.nao_consegui', 'rascunho', v_t -> 'rascunho'));
    END IF;
  ELSE
    v_texto := btrim(coalesce(v_d -> 'resposta' ->> 'texto', ''));
    IF length(v_texto) NOT BETWEEN 1 AND 4000 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'resposta_invalida'); END IF;
    INSERT INTO toada.mensagens (pessoa_id, papel, texto, origem) VALUES (p_pessoa, 'dani', v_texto, 'ia') RETURNING id INTO v_id;
    v_saidas := jsonb_build_array(jsonb_build_object('texto', v_texto, 'origem', 'ia'));
    IF jsonb_typeof(v_d -> 'resposta' -> 'proposta') = 'object' THEN
      v_prop := toada.criar_proposta(p_pessoa, v_d -> 'resposta' -> 'proposta', v_id);
    END IF;
  END IF;
  RETURN jsonb_build_object('ok', true, 'repetida', false, 'respostas', v_saidas,
    'proposta', CASE WHEN coalesce((v_prop ->> 'ok')::boolean, false) THEN v_prop -> 'proposta' END,
    'proposta_recusada', CASE WHEN v_prop IS NOT NULL AND NOT (v_prop ->> 'ok')::boolean THEN v_prop ->> 'motivo' END,
    'precisa_resumo', toada.precisa_resumo(p_pessoa));
END
$fn$;
COMMENT ON FUNCTION toada.gravar_conversa(uuid, jsonb) IS 'Workflow 20: grava a resposta (a do Claude conferida ou, com sinal, os textos fixos no lugar, DEC-011), a pergunta "onde dói" quando falta a região, a proposta (toada.criar_proposta), o uso (tokens de entrada, de cache lido e escrito e de saída) e o sucesso da IA; devolve o que a pessoa lê e se o resumo precisa ser refeito. No reenvio com o mesmo id_local, ou com a mensagem já respondida, não grava de novo e devolve a resposta gravada; a mensagem sem resposta que já não é a última da pessoa não recebe resposta (reenvio_antigo; a da IA só anota o uso) (DEC-210).';
