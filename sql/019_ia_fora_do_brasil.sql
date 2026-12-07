-- 019_ia_fora_do_brasil.sql — A trava da IA fora do Brasil: nada vai à OpenAI sem o consentimento do art. 33, VIII
-- (DEC-167, DEC-172). Sem o aditivo da ANPD, esse consentimento é a única base da transferência.
-- O que é: o tipo novo de consentimento `ia_fora_do_brasil` (o passo 3b e, de 14 a 17, a autorização do responsável),
--   a toada.pode_ir_a_ia (diz se pode e o motivo) e a toada.exigir_ia (o portão: para com erro quando não pode).
-- Quem usa: todo workflow que chama a OpenAI, pelo portão antes da chamada (o scripts/trava_ia.mjs, no conferir_n8n.mjs,
--   barra a chamada sem ele). O teste é o testes/sql/ia_fora_do_brasil.sql (Action "Testar o SQL").
-- Pode rodar de novo: sim (a troca do CHECK é por nome; as funções são CREATE OR REPLACE).
-- Esquema: toada. Dono: toada_n8n. Só lê; a gravação do novo tipo (3b, V10 e R1) entra com a tela, antes do PR 19.
-- A regra: (1) a conta existe e está ativa; (2) o consentimento da saúde vale (DEC-135); (3) o último
--   `ia_fora_do_brasil` dado pela própria pessoa é "deu"; (4) de 14 a 17, há um vínculo confirmado e o último
--   `ia_fora_do_brasil` dado pelo responsável desse vínculo, desde a confirmação, é "deu" (as duas autorizações,
--   DEC-167; responsável novo autoriza de novo); até a resposta à Q-222, fechada de 14 a 17. Menos de 14: nunca.
--   A mudar_consentimento (009) e a do responsável (011) ainda recusam o tipo novo: a porta fica fechada para todos.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. O tipo novo de consentimento
-- ---------------------------------------------------------------------------------------------------------------
ALTER TABLE toada.consentimentos DROP CONSTRAINT IF EXISTS consentimentos_tipo_check;
ALTER TABLE toada.consentimentos ADD CONSTRAINT consentimentos_tipo_check
  CHECK (tipo IN ('saude', 'avisos', 'fotos', 'integracao', 'bioimpedancia_ia', 'exames', 'relogio_polar', 'relogio_zepp',
                  'ia_fora_do_brasil'));
COMMENT ON COLUMN toada.consentimentos.tipo IS 'saude, avisos, fotos, integracao, bioimpedancia_ia, exames, relogio_polar, relogio_zepp ou ia_fora_do_brasil (a transferência à OpenAI, art. 33, VIII; DEC-167). De 14 a 17, o ia_fora_do_brasil vale por quem deu: o do adolescente (por pessoa) e o do responsável (por responsavel), os dois.';

-- ---------------------------------------------------------------------------------------------------------------
-- 2. A porta da IA
-- ---------------------------------------------------------------------------------------------------------------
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
    -- A regra da OpenAI para menores (Q-222, DEC-172): até a resposta do Jean, fechada de 14 a 17 mesmo com tudo dado.
    -- Sai num SQL novo, no PR que aplica a resposta.
    RETURN jsonb_build_object('ok', false, 'motivo', 'aguardando_q222');
  END IF;
  RETURN jsonb_build_object('ok', true);
END $$;
COMMENT ON FUNCTION toada.pode_ir_a_ia(uuid) IS 'A porta de toda chamada à OpenAI (DEC-167, DEC-172): ok true só com a conta ativa, a saúde e a IA fora do Brasil dadas pela pessoa e, de 14 a 17, também pelo responsável do vínculo confirmado. O motivo diz o que falta.';
REVOKE ALL ON FUNCTION toada.pode_ir_a_ia(uuid) FROM PUBLIC;

CREATE OR REPLACE FUNCTION toada.exigir_ia(p_pessoa uuid)
RETURNS boolean LANGUAGE plpgsql STABLE SECURITY INVOKER SET search_path = pg_catalog, toada AS $$
DECLARE r jsonb := toada.pode_ir_a_ia(p_pessoa);
BEGIN
  IF NOT (r ->> 'ok')::boolean THEN RAISE EXCEPTION 'ia_bloqueada: %', r ->> 'motivo' USING ERRCODE = 'P0001'; END IF;
  RETURN true;
END $$;
COMMENT ON FUNCTION toada.exigir_ia(uuid) IS 'O portão do workflow antes da OpenAI (DEC-172): devolve true quando a toada.pode_ir_a_ia deixa; senão para com o erro ia_bloqueada e o motivo, e nada segue para a IA.';
REVOKE ALL ON FUNCTION toada.exigir_ia(uuid) FROM PUBLIC;
