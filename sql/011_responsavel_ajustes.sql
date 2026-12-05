-- 011_responsavel_ajustes.sql — A segunda metade do responsável (R3 a R5), o tempo de uso, os 90 dias sem responsável
--   e o e-mail novo do "Desfazer".
--
-- Quem usa: o workflow 15 (sempre depois do porteiro, workflow 03), o 10 (toada.entrar), o 13 (toada.sessao_para_baixar
--   e toada.meus_dados), o 14 (toada.reenviar_desfazer e toada.trocar_desfazer) e o 02 (toada.limpeza_diaria e os
--   avisos dos 90 dias).
-- Pode rodar de novo: sim. ADD COLUMN IF NOT EXISTS, CREATE TABLE IF NOT EXISTS, CREATE OR REPLACE e a troca da regra
--   de quem pede a exclusão por DROP CONSTRAINT IF EXISTS.
-- O que é: as funções do resto do workflow 15 e o que muda nos workflows 02, 10, 13 e 14 (DEC-139 a DEC-142), em detalhe:
--   - R3, Permissões e limites: o responsável retira as fotos, os avisos e os dados de saúde (consentimentos "por
--     responsável") e dá de novo só o que ele mesmo retirou ou o que ficou em aberto na confirmação (as fotos);
--     liga e desliga a conversa com a Dani (vinculos.configuracoes.conversa);
--   - R4, Avisos e tempo de uso: "Nenhum" ou "Até 1" aviso por dia (avisos_dia), o limite diário opcional
--     (limite_minutos_dia) e a semana do tempo de uso, que o app manda só como o total de cada dia (tempo_uso);
--   - R5: encerrar o vínculo (a conta volta a esperar um responsável) e excluir a conta do adolescente (o "Desfazer"
--     vai ao responsável; o adolescente continua podendo baixar os dados nos 7 dias, pelo workflow 13);
--   - os 90 dias sem responsável (a conta nova que nunca teve a confirmação e a do vínculo encerrado), com os e-mails
--     30 e 7 dias antes, mandados pelo workflow 02;
--   - "Mandar o e-mail de novo" (DEC-141): na entrada, a conta sendo excluída recebe um vale de uso único, e o código
--     novo do "Desfazer" vai para quem pediu a exclusão (DEC-142).
-- Esquema: toada. Dono: toada_n8n. O tempo de uso é só o total de minutos de cada dia (nada do que foi feito, DEC-140);
--   os códigos e os vales só ficam no banco como SHA-256.
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. Os 90 dias sem responsável (DEC-140): desde quando a conta espera e os avisos mandados
-- ---------------------------------------------------------------------------------------------------------------
ALTER TABLE toada.pessoas ADD COLUMN IF NOT EXISTS aguardando_desde timestamptz;
ALTER TABLE toada.pessoas ADD COLUMN IF NOT EXISTS aviso_sem_responsavel smallint CHECK (aviso_sem_responsavel IN (30, 7));
ALTER TABLE toada.pessoas ADD COLUMN IF NOT EXISTS aviso_sem_responsavel_em timestamptz;
COMMENT ON COLUMN toada.pessoas.aguardando_desde IS 'De 14 a 17: desde quando a conta espera um responsável (a conta nova ou o vínculo encerrado). Sem outro responsável em 90 dias, a conta é apagada (DEC-140). Vazio fora desse estado.';
COMMENT ON COLUMN toada.pessoas.aviso_sem_responsavel IS 'O último e-mail dos 90 dias que saiu: o de 30 ou o de 7 dias antes de apagar (DEC-140).';
COMMENT ON COLUMN toada.pessoas.aviso_sem_responsavel_em IS 'Quando saiu o último e-mail dos 90 dias; a conta só é apagada 7 dias depois do de 7 dias.';

-- O relógio dos 90 dias: começa quando a conta passa a esperar um responsável e para quando ela abre. A conta sendo
-- excluída que volta pelo "Desfazer" continua com o relógio de antes.
CREATE OR REPLACE FUNCTION toada.relogio_sem_responsavel()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
BEGIN
  IF NEW.estado = 'ativa' THEN
    NEW.aguardando_desde := NULL;
    NEW.aviso_sem_responsavel := NULL;
    NEW.aviso_sem_responsavel_em := NULL;
  ELSIF NEW.estado = 'aguardando_responsavel' AND NEW.aguardando_desde IS NULL THEN
    NEW.aguardando_desde := now();
  END IF;
  RETURN NEW;
END
$fn$;
COMMENT ON FUNCTION toada.relogio_sem_responsavel() IS 'Gatilho: marca desde quando a conta espera um responsável e limpa a marca quando ela abre (DEC-140).';
DROP TRIGGER IF EXISTS relogio_sem_responsavel ON toada.pessoas;
CREATE TRIGGER relogio_sem_responsavel BEFORE INSERT OR UPDATE OF estado ON toada.pessoas
  FOR EACH ROW EXECUTE FUNCTION toada.relogio_sem_responsavel();
-- As contas que já esperam contam desde a criação.
UPDATE toada.pessoas SET aguardando_desde = criada_em WHERE estado = 'aguardando_responsavel' AND aguardando_desde IS NULL;

-- ---------------------------------------------------------------------------------------------------------------
-- 2. A exclusão pedida pelo responsável e o e-mail novo do "Desfazer" (DEC-140 a DEC-142)
-- ---------------------------------------------------------------------------------------------------------------
ALTER TABLE toada.exclusoes ADD COLUMN IF NOT EXISTS responsavel_id uuid REFERENCES toada.responsaveis (id) ON DELETE SET NULL;
ALTER TABLE toada.exclusoes ADD COLUMN IF NOT EXISTS hash_desfazer_novo text CHECK (hash_desfazer_novo ~ '^[0-9a-f]{64}$');
ALTER TABLE toada.exclusoes ADD COLUMN IF NOT EXISTS hash_reenvio text CHECK (hash_reenvio ~ '^[0-9a-f]{64}$');
ALTER TABLE toada.exclusoes ADD COLUMN IF NOT EXISTS reenvio_vale_ate timestamptz;
COMMENT ON COLUMN toada.exclusoes.responsavel_id IS 'O responsável que pediu (pedida_por responsavel): o e-mail do "Desfazer", o primeiro e o novo, vai para ele (DEC-140, DEC-142).';
COMMENT ON COLUMN toada.exclusoes.hash_desfazer_novo IS 'O SHA-256 do código novo do "Desfazer" enquanto o e-mail dele sai; quando sai, troca o hash_desfazer (só o último vale, DEC-141). Se não sai, o anterior continua valendo.';
COMMENT ON COLUMN toada.exclusoes.hash_reenvio IS 'O SHA-256 do vale de uso único que a entrada pelo código dá à conta sendo excluída, para "Mandar o e-mail de novo" (DEC-141).';
COMMENT ON COLUMN toada.exclusoes.reenvio_vale_ate IS 'Até quando o vale vale (10 minutos, como o código da entrada).';
CREATE UNIQUE INDEX IF NOT EXISTS exclusoes_hash_reenvio ON toada.exclusoes (hash_reenvio) WHERE hash_reenvio IS NOT NULL;
-- A conta sem responsável por 90 dias também fica registrada como exclusão (o pedido é do sistema, DEC-140).
ALTER TABLE toada.exclusoes DROP CONSTRAINT IF EXISTS exclusoes_pedida_por_check;
ALTER TABLE toada.exclusoes ADD CONSTRAINT exclusoes_pedida_por_check
  CHECK (pedida_por IN ('pessoa', 'responsavel', 'administrador', 'sem_responsavel'));
COMMENT ON COLUMN toada.exclusoes.pedida_por IS 'Quem pediu: a pessoa, o responsável (14 a 17, DEC-035, DEC-140), o administrador, a pedido da pessoa, ou ninguém: a conta ficou 90 dias sem responsável (sem_responsavel, DEC-140).';

-- ---------------------------------------------------------------------------------------------------------------
-- 3. O tempo de uso (R4; DEC-140): só o total de minutos de cada dia, de 14 a 17
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.tempo_uso (
  pessoa_id uuid     NOT NULL REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  dia       date     NOT NULL,
  minutos   smallint NOT NULL CHECK (minutos BETWEEN 0 AND 1440),
  PRIMARY KEY (pessoa_id, dia)
);
COMMENT ON TABLE  toada.tempo_uso IS 'De 14 a 17: os minutos com o app aberto em cada dia, só o total, nada do que foi feito (fluxo/dados.md, tempo_uso; DEC-140). O responsável vê a semana em R4. Dado novo: a Política precisa citá-lo antes do primeiro usuário.';
COMMENT ON COLUMN toada.tempo_uso.pessoa_id IS 'O adolescente. Sai com a conta.';
COMMENT ON COLUMN toada.tempo_uso.dia IS 'O dia, em Brasília.';
COMMENT ON COLUMN toada.tempo_uso.minutos IS 'Os minutos com a tela do app aberta no dia, somados pelo aparelho.';

-- O app manda o total de cada dia direto (não pela fila), a cada 5 minutos e ao sair: fica o maior (o mesmo total que chega de novo
-- não muda nada). Só de 14 a 17 e só dos últimos 7 dias; o resto é ignorado. Um dia que não existe (31 de fevereiro)
-- recusa o pedido inteiro: o app manda só dias de verdade.
CREATE OR REPLACE FUNCTION toada.registrar_tempo_uso(p_pessoa uuid, p_dias jsonb)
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
  IF jsonb_typeof(p_dias) <> 'array' OR jsonb_array_length(p_dias) > 14 THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'pedido_invalido');
  END IF;
  INSERT INTO toada.tempo_uso AS t (pessoa_id, dia, minutos)
  SELECT p_pessoa, d.dia, max(d.minutos)
    FROM (SELECT (e->>'dia')::date AS dia, (e->>'minutos')::integer AS minutos
            FROM jsonb_array_elements(p_dias) e
           WHERE e->>'dia' ~ '^\d{4}-\d{2}-\d{2}$' AND e->>'minutos' ~ '^\d{1,4}$') d
   WHERE d.dia BETWEEN v_hoje - 6 AND v_hoje AND d.minutos BETWEEN 0 AND 1440
   GROUP BY d.dia
  ON CONFLICT (pessoa_id, dia) DO UPDATE SET minutos = greatest(t.minutos, EXCLUDED.minutos);
  GET DIAGNOSTICS v_n = ROW_COUNT;
  -- Volta o limite diário que o responsável pôs (vazio = sem limite): é por ele que o app sabe quando avisar (DEC-142).
  RETURN jsonb_build_object('ok', true, 'gravados', v_n, 'vinculo', true, 'limite_minutos_dia',
    (SELECT toada.ajustes_vinculo(v.configuracoes)->'limite_minutos_dia' FROM toada.vinculos v
      WHERE v.adolescente_id = p_pessoa AND v.estado = 'confirmado' LIMIT 1));
EXCEPTION WHEN invalid_datetime_format OR datetime_field_overflow THEN
  RETURN jsonb_build_object('ok', false, 'motivo', 'pedido_invalido');
END
$fn$;
COMMENT ON FUNCTION toada.registrar_tempo_uso(uuid, jsonb) IS 'Workflow 15: grava o total de minutos de cada dia que o app mandou (só de 14 a 17, só com vínculo confirmado, só os últimos 7 dias; fica o maior) e devolve o limite diário do responsável. DEC-140, DEC-142.';

-- ---------------------------------------------------------------------------------------------------------------
-- 4. O que o adolescente e o responsável veem (V12, R, R2 a R5)
-- ---------------------------------------------------------------------------------------------------------------
-- Os ajustes do vínculo com os valores de quando o responsável nunca mexeu: a conversa ligada, até 1 aviso por dia e
-- sem limite de tempo (o que vale sempre de 14 a 17 fica nas regras, não aqui).
CREATE OR REPLACE FUNCTION toada.ajustes_vinculo(p_config jsonb)
RETURNS jsonb
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT jsonb_build_object(
    'conversa', coalesce((p_config->>'conversa')::boolean, true),
    'avisos_dia', coalesce((p_config->>'avisos_dia')::integer, 1),
    'limite_minutos_dia', (p_config->>'limite_minutos_dia')::integer);
$fn$;
COMMENT ON FUNCTION toada.ajustes_vinculo(jsonb) IS 'Os ajustes do responsável (conversa, avisos_dia, limite_minutos_dia) com os valores de quando ele nunca mexeu (DEC-139, DEC-140).';

-- V12: o de antes, mais, depois de confirmado, os ajustes do responsável que o adolescente sabe que existem: a
-- conversa, os avisos por dia e o limite diário (ECA Digital; DEC-140). O app compara o limite com os minutos dele.
CREATE OR REPLACE FUNCTION toada.meu_responsavel(p_pessoa uuid)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT coalesce(
    (SELECT jsonb_build_object('ok', true, 'estado', v.estado, 'email', toada.email_mascarado(v.email_convidado),
                               'convidado_em', v.convidado_em, 'confirmado_em', v.confirmado_em,
                               'ajustes', CASE WHEN v.estado = 'confirmado' THEN toada.ajustes_vinculo(v.configuracoes) END)
       FROM toada.vinculos v WHERE v.adolescente_id = p_pessoa AND v.estado IN ('convidado', 'confirmado')),
    jsonb_build_object('ok', true, 'estado', 'nenhum'));
$fn$;

COMMENT ON FUNCTION toada.meu_responsavel(uuid) IS 'Workflow 15: o vínculo do adolescente para V12 (o estado, o e-mail escondido, as datas e, depois de confirmado, a conversa, os avisos por dia e o limite diário que o responsável pôs; DEC-140).';

-- R3: o que este responsável pode dar de novo. Só o que ele mesmo retirou (o último registro é "por responsável" e
-- dele), ou as fotos que ficaram em aberto na confirmação; nunca o que o adolescente ou outro responsável retirou
-- (DEC-140, DEC-143).
CREATE OR REPLACE FUNCTION toada.responsavel_pode_dar(p_resp uuid, p_pessoa uuid, p_tipo text)
RETURNS boolean
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE WHEN u.tipo IS NULL THEN p_tipo = 'fotos'
              ELSE NOT u.dado AND u.por = 'responsavel' AND u.responsavel_id = p_resp END
    FROM (SELECT p_tipo AS t) x
    LEFT JOIN LATERAL (SELECT c.tipo, c.dado, c.por, c.responsavel_id FROM toada.consentimentos c
                        WHERE c.pessoa_id = p_pessoa AND c.tipo = p_tipo
                        ORDER BY c.registrado_em DESC, c.id LIMIT 1) u ON true;
$fn$;
COMMENT ON FUNCTION toada.responsavel_pode_dar(uuid, uuid, text) IS 'Workflow 15: se o responsável pode dar de novo a permissão (só o que ele mesmo retirou, ou as fotos em aberto). DEC-140, DEC-143.';

-- R e R2 a R5: o de antes, mais os ajustes, a semana do tempo de uso e, com a conta sendo excluída, quando ela some.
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
             (SELECT jsonb_agg(jsonb_build_object('dia', d.dia, 'minutos', coalesce(t.minutos, 0)) ORDER BY d.dia)
                FROM (SELECT (now() AT TIME ZONE 'America/Sao_Paulo')::date - n AS dia FROM generate_series(0, 6) AS n) d
                LEFT JOIN toada.tempo_uso t ON t.pessoa_id = p.id AND t.dia = d.dia) END,
           'apagar_em', CASE WHEN p.estado = 'excluindo' THEN
             (SELECT e.apagar_em FROM toada.exclusoes e WHERE e.pessoa_id = p.id AND e.desfeita_em IS NULL AND e.apagada_em IS NULL
               ORDER BY e.pedida_em DESC LIMIT 1) END)
         ORDER BY v.convidado_em), '[]'::jsonb))
    FROM toada.vinculos v JOIN toada.pessoas p ON p.id = v.adolescente_id
   WHERE v.responsavel_id = p_resp AND v.estado IN ('convidado', 'confirmado')
     AND toada.faixa_etaria(p.data_nascimento) = '14-17';   -- fez 18: some da área já no dia, antes da limpeza
$fn$;
COMMENT ON FUNCTION toada.area_responsavel(uuid) IS 'Workflow 15: os adolescentes vinculados ao responsável, só o que a área mostra: o estado, os consentimentos, os ajustes, a semana do tempo de uso e, com a conta sendo excluída, quando ela some (arvore.md, R a R5; DEC-137, DEC-140).';

-- ---------------------------------------------------------------------------------------------------------------
-- 5. R3 e R4: o responsável muda os ajustes e os consentimentos
-- ---------------------------------------------------------------------------------------------------------------
-- O vínculo confirmado deste responsável, com o adolescente de 14 a 17 e a conta que não está sendo excluída, travado
-- para a mudança (o adolescente e o responsável nunca gravam ao mesmo tempo). Vazio: não é dele, ou não vale mais.
CREATE OR REPLACE FUNCTION toada.vinculo_do_responsavel(p_resp uuid, p_vinculo uuid)
RETURNS TABLE (vinculo_id uuid, adolescente_id uuid, email text, nome text, configuracoes jsonb)
LANGUAGE sql
SET search_path = toada, public
AS $fn$
  SELECT v.id, p.id, p.email, coalesce(p.nome, v.nome_convite), v.configuracoes
    FROM toada.vinculos v JOIN toada.pessoas p ON p.id = v.adolescente_id
   WHERE v.id = p_vinculo AND v.responsavel_id = p_resp AND v.estado = 'confirmado'
     AND p.estado <> 'excluindo' AND toada.faixa_etaria(p.data_nascimento) = '14-17'
     FOR UPDATE OF v, p;
$fn$;
COMMENT ON FUNCTION toada.vinculo_do_responsavel(uuid, uuid) IS 'O vínculo confirmado do responsável com o adolescente de 14 a 17, travado para a mudança; vazio se não é dele ou não vale mais.';

-- "Salvar" de R3 (a conversa) e de R4 (os avisos por dia e o limite diário). Só as chaves que vierem mudam:
-- conversa (true ou false), avisos_dia (0 ou 1, o máximo de 14 a 17) e limite_minutos_dia (null = sem limite, ou de 1
-- a 1440). Recusa: sem_vinculo, pedido_invalido.
CREATE OR REPLACE FUNCTION toada.salvar_ajustes_responsavel(p_resp uuid, p_vinculo uuid, p_ajustes jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_v   record;
  v_a   jsonb := CASE WHEN jsonb_typeof(p_ajustes) = 'object' THEN p_ajustes ELSE NULL END;
  v_c   jsonb;
BEGIN
  SELECT * INTO v_v FROM toada.vinculo_do_responsavel(p_resp, p_vinculo);
  IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_vinculo'); END IF;
  IF v_a IS NULL OR v_a = '{}'::jsonb OR EXISTS (SELECT 1 FROM jsonb_object_keys(v_a) k WHERE k NOT IN ('conversa', 'avisos_dia', 'limite_minutos_dia'))
     OR (v_a ? 'conversa' AND jsonb_typeof(v_a->'conversa') <> 'boolean')
     OR (v_a ? 'avisos_dia' AND NOT (v_a->'avisos_dia' IN ('0'::jsonb, '1'::jsonb)))
     OR (v_a ? 'limite_minutos_dia' AND jsonb_typeof(v_a->'limite_minutos_dia') <> 'null'
         AND NOT (jsonb_typeof(v_a->'limite_minutos_dia') = 'number' AND (v_a->>'limite_minutos_dia') ~ '^\d{1,4}$'
                  AND (v_a->>'limite_minutos_dia')::integer BETWEEN 1 AND 1440)) THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'pedido_invalido');
  END IF;
  v_c := v_v.configuracoes || v_a;
  IF v_c->'limite_minutos_dia' = 'null'::jsonb THEN v_c := v_c - 'limite_minutos_dia'; END IF;
  UPDATE toada.vinculos SET configuracoes = v_c WHERE id = v_v.vinculo_id;
  RETURN toada.area_responsavel(p_resp);
END
$fn$;
COMMENT ON FUNCTION toada.salvar_ajustes_responsavel(uuid, uuid, jsonb) IS 'Workflow 15: "Salvar" de R3 (a conversa) e de R4 (os avisos por dia e o limite diário), em vinculos.configuracoes (DEC-139, DEC-140).';

-- R3: o responsável retira ou dá de novo as fotos, os avisos e os dados de saúde do adolescente. Retirar vale sempre
-- (fica "por responsável", e o adolescente não dá de novo, DEC-135). Dar de novo só o que ele mesmo retirou, ou as
-- fotos que ficaram em aberto na confirmação; nunca o que o próprio adolescente ou outro responsável retirou (DEC-140).
-- Recusa: sem_vinculo, tipo_invalido, versao_invalida, adolescente_retirou (o adolescente retirou ou nunca deu),
-- outro_responsavel_retirou (um responsável de antes retirou).
CREATE OR REPLACE FUNCTION toada.mudar_consentimento_responsavel(p_resp uuid, p_vinculo uuid, p_tipo text, p_dado boolean, p_versao text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_v     record;
  v_atual record;
  v_tem   boolean;
  v_versao text := p_versao;
BEGIN
  SELECT * INTO v_v FROM toada.vinculo_do_responsavel(p_resp, p_vinculo);
  IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_vinculo'); END IF;
  IF p_tipo IS NULL OR p_tipo NOT IN ('fotos', 'avisos', 'saude') OR p_dado IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'tipo_invalido');
  END IF;
  SELECT c.dado, c.versao_texto, c.por INTO v_atual FROM toada.consentimentos_atuais c WHERE c.pessoa_id = v_v.adolescente_id AND c.tipo = p_tipo;
  v_tem := FOUND;
  IF p_dado THEN
    IF v_versao IS NULL OR v_versao !~ '^[a-z0-9][a-z0-9._-]{0,39}$' THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'versao_invalida');
    END IF;
    IF v_tem AND v_atual.dado THEN
      RETURN toada.area_responsavel(p_resp);   -- já vale: nada a gravar
    END IF;
    IF NOT toada.responsavel_pode_dar(p_resp, v_v.adolescente_id, p_tipo) THEN
      RETURN jsonb_build_object('ok', false, 'motivo', CASE WHEN v_tem AND v_atual.por = 'responsavel' THEN 'outro_responsavel_retirou' ELSE 'adolescente_retirou' END);
    END IF;
  ELSE
    IF NOT v_tem OR NOT v_atual.dado THEN
      RETURN toada.area_responsavel(p_resp);   -- já não vale: nada a gravar
    END IF;
    v_versao := v_atual.versao_texto;
  END IF;
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, responsavel_id, registrado_em)
  VALUES (v_v.adolescente_id, p_tipo, p_dado, v_versao, 'responsavel', p_resp, clock_timestamp());
  RETURN toada.area_responsavel(p_resp);
END
$fn$;
COMMENT ON FUNCTION toada.mudar_consentimento_responsavel(uuid, uuid, text, boolean, text) IS 'Workflow 15: R3, o responsável retira ou dá de novo as fotos, os avisos e os dados de saúde do adolescente; dá de novo só o que ele retirou ou as fotos em aberto na confirmação (DEC-135, DEC-140).';

-- ---------------------------------------------------------------------------------------------------------------
-- 6. R5: encerrar o vínculo e excluir a conta do adolescente
-- ---------------------------------------------------------------------------------------------------------------
-- Encerrar (DEC-140): o vínculo fica encerrado e a conta volta a esperar um responsável, com as travas de antes da
-- confirmação; o relógio dos 90 dias começa (o gatilho do item 1). Devolve o e-mail e o nome do adolescente para o
-- aviso na hora. Recusa: sem_vinculo.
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
         aviso_sem_responsavel = NULL, aviso_sem_responsavel_em = NULL, atualizada_em = now()
   WHERE id = v_v.adolescente_id AND estado = 'ativa';
  RETURN jsonb_build_object('ok', true, 'email', v_v.email, 'nome', v_v.nome, 'apagar_em', now() + interval '90 days');
END
$fn$;
COMMENT ON FUNCTION toada.encerrar_vinculo(uuid, uuid) IS 'Workflow 15: R5, o responsável encerra o vínculo; a conta volta a esperar um responsável, e os 90 dias começam (DEC-140).';

-- Excluir a conta do adolescente (DEC-140): a mesma exclusão do 009, pedida pelo responsável. O "Desfazer" vai ao
-- responsável; o adolescente é avisado e continua podendo baixar os dados nos 7 dias (as sessões dele ficam: o
-- porteiro já recusa a conta bloqueada, e só o 13 a aceita, pela toada.sessao_para_baixar). Recusa: sem_vinculo.
CREATE OR REPLACE FUNCTION toada.pedir_exclusao_responsavel(p_resp uuid, p_vinculo uuid)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_v record;
  v_r jsonb;
BEGIN
  SELECT * INTO v_v FROM toada.vinculo_do_responsavel(p_resp, p_vinculo);
  IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_vinculo'); END IF;
  v_r := toada.pedir_exclusao(v_v.adolescente_id, 'responsavel');
  IF v_r->>'ok' <> 'true' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_vinculo'); END IF;
  UPDATE toada.exclusoes SET responsavel_id = p_resp
   WHERE pessoa_id = v_v.adolescente_id AND desfeita_em IS NULL AND apagada_em IS NULL;
  RETURN jsonb_build_object('ok', true, 'email', (SELECT r.email FROM toada.responsaveis r WHERE r.id = p_resp),
                            'email_adolescente', v_v.email, 'nome', v_v.nome,
                            'codigo_desfazer', v_r->>'codigo_desfazer', 'apagar_em', v_r->'apagar_em');
END
$fn$;
COMMENT ON FUNCTION toada.pedir_exclusao_responsavel(uuid, uuid) IS 'Workflow 15: R5, o responsável pede a exclusão da conta do adolescente; o código do "Desfazer" vai ao e-mail dele (DEC-140).';

-- O "Desfazer": o de antes (009), mais o vale e o código novo saindo junto.
CREATE OR REPLACE FUNCTION toada.desfazer_exclusao(p_codigo text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_e toada.exclusoes%ROWTYPE;
BEGIN
  IF p_codigo IS NULL OR p_codigo !~ '^[0-9a-f]{64}$' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'codigo_invalido'); END IF;
  SELECT * INTO v_e FROM toada.exclusoes
   WHERE hash_desfazer = toada.hash_hex(p_codigo) AND desfeita_em IS NULL AND apagada_em IS NULL AND apagar_em > now()
   FOR UPDATE;
  IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'motivo', 'codigo_invalido'); END IF;
  UPDATE toada.exclusoes SET desfeita_em = now(), hash_desfazer = NULL, hash_desfazer_novo = NULL, hash_reenvio = NULL, reenvio_vale_ate = NULL
   WHERE id = v_e.id;
  -- As sessões abertas durante a exclusão (a entrada pelo código, só para baixar os dados) acabam aqui: a conta volta,
  -- e a pessoa entra de novo pelo código, como antes (DEC-141, DEC-143).
  UPDATE toada.sessoes SET encerrada_em = now()
   WHERE pessoa_id = v_e.pessoa_id AND criada_em > v_e.pedida_em AND encerrada_em IS NULL;
  -- De 14 a 17, se o vínculo com o responsável acabou durante os 7 dias, a conta volta aguardando o responsável.
  UPDATE toada.pessoas p
     SET estado = CASE WHEN coalesce(v_e.estado_antes, 'ativa') = 'ativa' AND toada.faixa_etaria(p.data_nascimento) = '14-17'
                        AND NOT EXISTS (SELECT 1 FROM toada.vinculos v WHERE v.adolescente_id = p.id AND v.estado = 'confirmado')
                       THEN 'aguardando_responsavel' ELSE coalesce(v_e.estado_antes, 'ativa') END,
         atualizada_em = now()
   WHERE p.id = v_e.pessoa_id AND p.estado = 'excluindo';
  RETURN jsonb_build_object('ok', true);
END
$fn$;
COMMENT ON FUNCTION toada.desfazer_exclusao(text) IS 'Workflow 14: o "Desfazer" do e-mail, dentro dos 7 dias, devolve a conta ao estado de antes; a pessoa entra de novo pelo código no e-mail. Código errado, usado ou vencido: codigo_invalido (DEC-135, DEC-141).';

-- A limpeza marca a exclusão feita: o hash do código, o código novo e o vale saem da linha (o 009 tirava só o código).
CREATE OR REPLACE FUNCTION toada.exclusao_apagada()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
BEGIN
  NEW.hash_desfazer := NULL;
  NEW.hash_desfazer_novo := NULL;
  NEW.hash_reenvio := NULL;
  NEW.reenvio_vale_ate := NULL;
  RETURN NEW;
END
$fn$;
COMMENT ON FUNCTION toada.exclusao_apagada() IS 'Gatilho: quando a limpeza marca a exclusão como feita (apagada_em), os hashes do desfazer e do vale saem da linha, que fica só como registro do pedido.';

-- ---------------------------------------------------------------------------------------------------------------
-- 7. "Mandar o e-mail de novo" (DEC-141, DEC-142) e o "Baixar meus dados" nos 7 dias (DEC-140)
-- ---------------------------------------------------------------------------------------------------------------
-- Entrar: o de antes (005), menos a conta sendo excluída. Com o código certo, ela recebe um vale de uso único (10
-- minutos) para "Mandar o e-mail de novo" e, quando foi o responsável que pediu, uma sessão que só serve para baixar
-- os dados (o porteiro recusa a conta bloqueada; só o 13 a aceita). Devolve { ok false, motivo conta_excluindo,
-- reenvio, para (pessoa ou responsavel), token (só quando foi o responsável) }.
CREATE OR REPLACE FUNCTION toada.entrar(p_email text, p_codigo text, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_email  text := lower(trim(coalesce(p_email, '')));
  v_d      jsonb := CASE WHEN jsonb_typeof(p_dados) = 'object' THEN p_dados ELSE '{}'::jsonb END;
  v_res    text;
  v_p      record;
  v_nova   boolean := false;
  v_nasc   date;
  v_faixa  text;
  v_token  text;
  v_e      record;
  v_vale   text;
BEGIN
  v_res := toada.conferir_codigo(v_email, 'pessoa', p_codigo);
  IF v_res = 'errado' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'codigo_errado'); END IF;
  IF v_res = 'vencido' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'codigo_vencido'); END IF;
  IF v_res = 'bloqueado' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'bloqueado', 'espera_minutos', toada.espera_bloqueio(v_email, 'pessoa'));
  END IF;

  SELECT p.id, p.estado, p.data_nascimento INTO v_p FROM toada.pessoas p WHERE p.email = v_email;
  IF NOT FOUND THEN
    BEGIN v_nasc := NULLIF(v_d->>'data_nascimento', '')::date; EXCEPTION WHEN others THEN v_nasc := NULL; END;
    IF v_nasc IS NULL OR v_nasc > (now() AT TIME ZONE 'America/Sao_Paulo')::date OR v_nasc < date '1900-01-01' THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'sem_conta');
    END IF;
    v_faixa := toada.faixa_etaria(v_nasc);
    -- Abaixo de 14 o app não segue e não guarda nada (DEC-012).
    -- O e-mail também sai: os códigos dele são apagados agora, sem esperar a limpeza.
    IF v_faixa = 'menos_de_14' THEN
      DELETE FROM toada.codigos_entrada WHERE email = v_email AND para = 'pessoa';
      RETURN jsonb_build_object('ok', false, 'motivo', 'menos_de_14');
    END IF;
    -- De 14 a 17, até o responsável confirmar, só o e-mail e a data de nascimento (a faixa e o dia dos 18) ficam no
    -- servidor; o nome sobe quando ele confirma (entrada.md, DEC-035, DEC-126).
    INSERT INTO toada.pessoas (email, nome, data_nascimento, estado)
    VALUES (v_email, CASE WHEN v_faixa = '14-17' THEN NULL ELSE NULLIF(left(trim(coalesce(v_d->>'nome', '')), 60), '') END, v_nasc,
            CASE WHEN v_faixa = '14-17' THEN 'aguardando_responsavel' ELSE 'ativa' END)
    RETURNING id, estado, data_nascimento INTO v_p;
    v_nova := true;
  ELSIF v_p.estado = 'excluindo' THEN
    SELECT e.id, e.pedida_por INTO v_e FROM toada.exclusoes e
     WHERE e.pessoa_id = v_p.id AND e.desfeita_em IS NULL AND e.apagada_em IS NULL AND e.apagar_em > now()
     ORDER BY e.pedida_em DESC LIMIT 1 FOR UPDATE;
    IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'motivo', 'conta_excluindo'); END IF;
    v_vale := toada.aleatorio_hex(32);
    UPDATE toada.exclusoes SET hash_reenvio = toada.hash_hex(v_vale), reenvio_vale_ate = now() + interval '10 minutes' WHERE id = v_e.id;
    IF v_e.pedida_por = 'responsavel' THEN
      v_token := translate(rtrim(encode(decode(toada.aleatorio_hex(32), 'hex'), 'base64'), '='), '+/', '-_');
      INSERT INTO toada.sessoes (pessoa_id, hash_token, aparelho, vale_ate)
      VALUES (v_p.id, toada.hash_hex(v_token), NULLIF(left(trim(coalesce(v_d->>'aparelho', '')), 120), ''), now() + interval '7 days');
    END IF;
    RETURN jsonb_strip_nulls(jsonb_build_object('ok', false, 'motivo', 'conta_excluindo', 'reenvio', v_vale,
                                                'para', CASE WHEN v_e.pedida_por = 'responsavel' THEN 'responsavel' ELSE 'pessoa' END,
                                                'token', v_token));
  END IF;

  -- O token: 32 bytes aleatórios em base64url (43 letras). O app guarda; aqui fica só o SHA-256.
  v_token := translate(rtrim(encode(decode(toada.aleatorio_hex(32), 'hex'), 'base64'), '='), '+/', '-_');
  INSERT INTO toada.sessoes (pessoa_id, hash_token, aparelho, vale_ate)
  VALUES (v_p.id, toada.hash_hex(v_token), NULLIF(left(trim(coalesce(v_d->>'aparelho', '')), 120), ''),
          now() + interval '365 days');
  RETURN jsonb_build_object('ok', true, 'token', v_token, 'nova', v_nova,
                            'faixa_etaria', toada.faixa_etaria(v_p.data_nascimento), 'estado', v_p.estado);
END
$fn$;
COMMENT ON FUNCTION toada.entrar(text, text, jsonb) IS 'Workflow 10: confere o código e cria a sessão; cria a conta no fim do começo (com a data de nascimento). A conta sendo excluída recebe o vale do "Mandar o e-mail de novo" e, se foi o responsável que pediu, a sessão só para baixar os dados (DEC-125, DEC-126, DEC-140, DEC-141).';

-- "Mandar o e-mail de novo" (workflow 14): com o vale da entrada, um código novo do "Desfazer" para quem pediu a
-- exclusão (a pessoa, ou o responsável, DEC-142). O código novo só vale depois que o e-mail sai (toada.trocar_desfazer);
-- até lá, o anterior continua valendo. O vale é de uso único. Recusa: vale_invalido.
CREATE OR REPLACE FUNCTION toada.reenviar_desfazer(p_reenvio text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_e      record;
  v_codigo text := toada.aleatorio_hex(32);
BEGIN
  IF p_reenvio IS NULL OR p_reenvio !~ '^[0-9a-f]{64}$' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'vale_invalido'); END IF;
  SELECT e.id, e.pedida_por, e.apagar_em, p.email AS email_pessoa, r.email AS email_resp, p.nome, p.estado INTO v_e
    FROM toada.exclusoes e JOIN toada.pessoas p ON p.id = e.pessoa_id
    LEFT JOIN toada.responsaveis r ON r.id = e.responsavel_id
   WHERE e.hash_reenvio = toada.hash_hex(p_reenvio) AND e.reenvio_vale_ate > now()
     AND e.desfeita_em IS NULL AND e.apagada_em IS NULL AND e.apagar_em > now()
   FOR UPDATE OF e;
  IF NOT FOUND OR v_e.estado <> 'excluindo' OR (v_e.pedida_por = 'responsavel' AND v_e.email_resp IS NULL) THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'vale_invalido');
  END IF;
  UPDATE toada.exclusoes SET hash_reenvio = NULL, reenvio_vale_ate = NULL, hash_desfazer_novo = toada.hash_hex(v_codigo) WHERE id = v_e.id;
  RETURN jsonb_build_object('ok', true, 'exclusao_id', v_e.id,
                            'para', CASE WHEN v_e.pedida_por = 'responsavel' THEN 'responsavel' ELSE 'pessoa' END,
                            'email', CASE WHEN v_e.pedida_por = 'responsavel' THEN v_e.email_resp ELSE v_e.email_pessoa END,
                            'email_mascarado', toada.email_mascarado(CASE WHEN v_e.pedida_por = 'responsavel' THEN v_e.email_resp ELSE v_e.email_pessoa END),
                            'nome', v_e.nome, 'codigo_desfazer', v_codigo, 'apagar_em', v_e.apagar_em);
END
$fn$;
COMMENT ON FUNCTION toada.reenviar_desfazer(text) IS 'Workflow 14: "Mandar o e-mail de novo", com o vale da entrada; gera o código novo do "Desfazer" para quem pediu a exclusão (DEC-141, DEC-142). Só vale depois que o e-mail sai.';

-- O e-mail novo saiu: o código dele troca o anterior (só o último vale, DEC-141). Só se o código ainda for o que está
-- esperando: com dois pedidos quase juntos, cada e-mail troca só o próprio código, e vale o do último que saiu.
DROP FUNCTION IF EXISTS toada.trocar_desfazer(uuid);
CREATE OR REPLACE FUNCTION toada.trocar_desfazer(p_exclusao uuid, p_codigo text)
RETURNS boolean
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
BEGIN
  UPDATE toada.exclusoes SET hash_desfazer = hash_desfazer_novo, hash_desfazer_novo = NULL
   WHERE id = p_exclusao AND p_codigo ~ '^[0-9a-f]{64}$' AND hash_desfazer_novo = toada.hash_hex(p_codigo)
     AND desfeita_em IS NULL AND apagada_em IS NULL;
  RETURN FOUND;
END
$fn$;
COMMENT ON FUNCTION toada.trocar_desfazer(uuid, text) IS 'Workflow 14: com o e-mail novo enviado, o código dele passa a ser o único que vale, se ainda for o que está esperando (DEC-141).';

-- O 13 nos 7 dias da exclusão pedida pelo responsável (DEC-140; LGPD, art. 18): o porteiro recusa a conta bloqueada,
-- e só aqui uma sessão dela volta a ser a pessoa, e só para baixar os dados. Fora disso, vazio.
CREATE OR REPLACE FUNCTION toada.sessao_para_baixar(p_token text)
RETURNS uuid
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT s.pessoa_id
    FROM toada.sessoes s JOIN toada.pessoas p ON p.id = s.pessoa_id
   WHERE p_token ~ '^[A-Za-z0-9_-]{43,128}$' AND s.hash_token = toada.hash_hex(p_token)
     AND s.encerrada_em IS NULL AND s.vale_ate > now() AND coalesce(s.ultimo_uso_em, s.criada_em) > now() - interval '90 days'
     AND p.estado = 'excluindo'
     AND EXISTS (SELECT 1 FROM toada.exclusoes e WHERE e.pessoa_id = p.id AND e.pedida_por = 'responsavel'
                  AND e.desfeita_em IS NULL AND e.apagada_em IS NULL AND e.apagar_em > now());
$fn$;
COMMENT ON FUNCTION toada.sessao_para_baixar(text) IS 'Workflow 13: a pessoa da sessão, só quando a conta está sendo excluída a pedido do responsável (nos 7 dias ela baixa os próprios dados, DEC-140).';

-- Os meus dados: o de antes (010), mais o tempo de uso. Com a conta sendo excluída, só quando foi o responsável que
-- pediu (DEC-140); na exclusão pedida pela própria pessoa, nada, como antes.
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
                                                                  'afericoes_idade', coalesce((SELECT jsonb_agg(jsonb_build_object('metodo', a.metodo, 'resultado', a.resultado, 'feita_em', a.feita_em) ORDER BY a.feita_em)
                                                                                                 FROM toada.afericoes_idade a WHERE a.vinculo_id = v.id), '[]'::jsonb))
                                               ORDER BY v.convidado_em)
                               FROM toada.vinculos v WHERE v.adolescente_id = p.id), '[]'::jsonb),
    'tempo_uso', coalesce((SELECT jsonb_agg(jsonb_build_object('dia', t.dia, 'minutos', t.minutos) ORDER BY t.dia)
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
COMMENT ON FUNCTION toada.meus_dados(uuid) IS 'Workflow 13: tudo o que o Toada guarda da pessoa (conta, perfil com o histórico, consentimentos com o histórico, o vínculo com o responsável, o tempo de uso e os aparelhos), para baixar. Sem hash de token nem de código. Cada grupo acrescenta as suas tabelas (DEC-135, DEC-137, DEC-140).';

-- ---------------------------------------------------------------------------------------------------------------
-- 8. Os e-mails dos 90 dias e a limpeza de todo dia (workflow 02)
-- ---------------------------------------------------------------------------------------------------------------
-- Os e-mails que o 02 manda hoje: 30 dias antes (aos 60) e 7 dias antes (aos 83). O de 30 sai sempre primeiro, e o de 7
-- só 23 dias depois dele: quando o de 30 sai atrasado (a conta já tinha mais de 60 dias, como no primeiro dia do 011),
-- a data dos dois é a mesma. Devolve uma linha por e-mail, com o dia em que a conta será apagada. Depois que o e-mail
-- sai, o 02 marca (toada.aviso_sem_responsavel_saiu).
CREATE OR REPLACE FUNCTION toada.avisos_sem_responsavel()
RETURNS TABLE (pessoa_id uuid, email text, dias smallint, apagar_em timestamptz)
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT p.id, p.email,
         CASE WHEN p.aviso_sem_responsavel = 30 THEN 7 ELSE 30 END::smallint,
         greatest(p.aguardando_desde + interval '90 days',
                  CASE WHEN p.aviso_sem_responsavel = 30 THEN now() + interval '7 days' ELSE now() + interval '30 days' END)
    FROM toada.pessoas p
   WHERE p.estado = 'aguardando_responsavel' AND toada.faixa_etaria(p.data_nascimento) = '14-17'
     AND ((p.aviso_sem_responsavel = 30 AND p.aguardando_desde <= now() - interval '83 days'
           AND p.aviso_sem_responsavel_em <= now() - interval '23 days')
       OR (p.aguardando_desde <= now() - interval '60 days' AND p.aviso_sem_responsavel IS NULL))
   ORDER BY p.aguardando_desde
   LIMIT 500;
$fn$;
COMMENT ON FUNCTION toada.avisos_sem_responsavel() IS 'Workflow 02: as contas que esperam um responsável e recebem hoje o e-mail de 30 ou de 7 dias antes de serem apagadas (DEC-140).';

CREATE OR REPLACE FUNCTION toada.aviso_sem_responsavel_saiu(p_pessoa uuid, p_dias smallint)
RETURNS boolean
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
BEGIN
  IF p_dias IS NULL OR p_dias NOT IN (30, 7) THEN RETURN false; END IF;
  UPDATE toada.pessoas SET aviso_sem_responsavel = p_dias, aviso_sem_responsavel_em = now()
   WHERE id = p_pessoa AND estado = 'aguardando_responsavel';
  RETURN FOUND;
END
$fn$;
COMMENT ON FUNCTION toada.aviso_sem_responsavel_saiu(uuid, smallint) IS 'Workflow 02: marca que o e-mail de 30 ou de 7 dias antes saiu.';

-- A limpeza do 010, mais as contas que passaram 90 dias sem responsável: só com o e-mail de 7 dias antes já mandado,
-- e 7 dias depois dele (o e-mail que atrasou empurra o dia). Fica o registro em exclusoes (sem_responsavel).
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

  -- As tentativas por rede depois de 24 horas (DEC-129): o resumo da rede não fica mais que isso.
  DELETE FROM toada.tentativas_ip WHERE criado_em < now() - interval '24 hours';
  GET DIAGNOSTICS v_ip = ROW_COUNT;

  PERFORM toada.marcar_rodada(2::smallint);
  RETURN jsonb_build_object('apagados', jsonb_build_object('codigos', v_codigos, 'sessoes', v_sessoes, 'contas', v_contas, 'responsaveis', v_resp,
                                                           'tentativas_ip', v_ip, 'sem_responsavel', v_90),
                            'vinculos_aos_18', v_18);
END
$fn$;
COMMENT ON FUNCTION toada.limpeza_diaria() IS 'Workflow 02: a limpeza diária. Códigos de entrada depois de 1 dia, sessões encerradas ou vencidas depois de 30 dias, as contas excluídas depois dos 7 dias, o vínculo de quem fez 18 (DEC-137), as contas 90 dias sem responsável (DEC-140), o responsável sem vínculo vivo (DEC-030, DEC-125) e as tentativas por rede depois de 24 horas (DEC-129). Devolve só contagens.';

REVOKE ALL ON FUNCTION toada.relogio_sem_responsavel(), toada.registrar_tempo_uso(uuid, jsonb), toada.meu_responsavel(uuid), toada.ajustes_vinculo(jsonb),
  toada.area_responsavel(uuid), toada.vinculo_do_responsavel(uuid, uuid), toada.salvar_ajustes_responsavel(uuid, uuid, jsonb),
  toada.mudar_consentimento_responsavel(uuid, uuid, text, boolean, text), toada.encerrar_vinculo(uuid, uuid), toada.pedir_exclusao_responsavel(uuid, uuid),
  toada.desfazer_exclusao(text), toada.exclusao_apagada(), toada.entrar(text, text, jsonb), toada.reenviar_desfazer(text), toada.trocar_desfazer(uuid, text),
  toada.sessao_para_baixar(text), toada.meus_dados(uuid), toada.avisos_sem_responsavel(), toada.aviso_sem_responsavel_saiu(uuid, smallint),
  toada.limpeza_diaria() FROM PUBLIC;
