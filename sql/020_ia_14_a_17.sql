-- 020_ia_14_a_17.sql — A Dani abre de 14 a 17 com as duas autorizações (DEC-173, resposta à Q-222).
-- O que é: a toada.pode_ir_a_ia de novo, igual à do sql/019 sem o motivo aguardando_q222. O Jean aceitou o risco da
--   leitura da regra da OpenAI para menores (DEC-173): de 14 a 17, a porta abre com a autorização do adolescente (o
--   passo 3b) e a do responsável do vínculo confirmado, dada desde a confirmação (DEC-167). O resto da regra não muda.
-- Quem usa: a toada.exigir_ia (sql/019), o portão de todo workflow antes da OpenAI. O teste é o
--   testes/sql/ia_fora_do_brasil.sql (Action "Testar o SQL").
-- Pode rodar de novo: sim (CREATE OR REPLACE).
-- Esquema: toada. Dono: toada_n8n. Só lê. Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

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
  END IF;
  RETURN jsonb_build_object('ok', true);
END $$;
COMMENT ON FUNCTION toada.pode_ir_a_ia(uuid) IS 'A porta de toda chamada à OpenAI (DEC-167, DEC-172, DEC-173): ok true só com a conta ativa, a saúde e a IA fora do Brasil dadas pela pessoa e, de 14 a 17, também pelo responsável do vínculo confirmado. O motivo diz o que falta.';
REVOKE ALL ON FUNCTION toada.pode_ir_a_ia(uuid) FROM PUBLIC;
