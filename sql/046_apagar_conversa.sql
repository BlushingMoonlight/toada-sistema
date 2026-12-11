-- 046_apagar_conversa.sql — "Apagar a conversa" em V7 sem abrir de novo o teto do dia (DEC-217).
--
-- O que é: a pessoa apaga a conversa com a Dani em "O que a Dani sabe" (V7): as mensagens, o resumo e as propostas,
--   sem as metas (DEC-198), pela toada.apagar_perfil(pessoa, 'conversa') do sql/031, que o workflow 11 já chama. O teto
--   de mensagens por dia (ia_config.mensagens_dia) contava as mensagens de hoje na própria toada.mensagens: apagar a
--   conversa zerava a conta, e o limite de gasto voltava a abrir no mesmo dia. Agora a contagem das mensagens de hoje
--   que saíram fica numa tabela pequena (conversa_apagada_dia, só o número, sem texto), e a porta soma as duas.
--   Funções: mensagens_de_hoje (nova); porta_dani (a do sql/031, com a soma); apagar_perfil (a de antes, a do sql/038, com a
--   contagem antes de apagar); meus_dados (a do sql/045, com a contagem).
-- Quem usa: o workflow 11 (POST /perfil/apagar), o 20 e o 23 (a porta) e o 13 (meus dados). O teste é o
--   testes/sql/apagar_conversa.sql.
-- Pode rodar de novo: sim (CREATE TABLE IF NOT EXISTS, CREATE OR REPLACE).
-- Esquema: toada. Dono: toada_n8n. Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. As mensagens de hoje que saíram com a conversa (só o número)
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.conversa_apagada_dia (
  pessoa_id  uuid     NOT NULL REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  dia        date     NOT NULL,
  mensagens  integer  NOT NULL CHECK (mensagens >= 0),
  PRIMARY KEY (pessoa_id, dia)
);
COMMENT ON TABLE  toada.conversa_apagada_dia IS 'Quantas mensagens da pessoa à Dani, de hoje, saíram com "Apagar a conversa" (V7, DEC-217): o teto do dia continua contando com elas. Só o número, nunca o texto. A linha de outro dia sai no próximo apagar; sai com a conta e vai em "Baixar meus dados".';
COMMENT ON COLUMN toada.conversa_apagada_dia.pessoa_id IS 'A pessoa.';
COMMENT ON COLUMN toada.conversa_apagada_dia.dia IS 'O dia (horário de Brasília).';
COMMENT ON COLUMN toada.conversa_apagada_dia.mensagens IS 'Quantas mensagens da pessoa, daquele dia, saíram com a conversa.';
REVOKE ALL ON TABLE toada.conversa_apagada_dia FROM PUBLIC;

-- As mensagens da pessoa à Dani hoje (horário de Brasília), contando as que saíram com a conversa.
CREATE OR REPLACE FUNCTION toada.mensagens_de_hoje(p_pessoa uuid)
RETURNS integer
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT (SELECT count(*) FROM toada.mensagens m WHERE m.pessoa_id = p_pessoa AND m.papel = 'pessoa'
             AND m.em >= (date_trunc('day', now() AT TIME ZONE 'America/Sao_Paulo') AT TIME ZONE 'America/Sao_Paulo'))::integer
       + coalesce((SELECT c.mensagens FROM toada.conversa_apagada_dia c
                    WHERE c.pessoa_id = p_pessoa AND c.dia = (now() AT TIME ZONE 'America/Sao_Paulo')::date), 0);
$fn$;
COMMENT ON FUNCTION toada.mensagens_de_hoje(uuid) IS 'O teto do dia: as mensagens da pessoa à Dani hoje (horário de Brasília), mais as de hoje que saíram com "Apagar a conversa" (DEC-217).';

-- ---------------------------------------------------------------------------------------------------------------
-- 2. A porta da conversa com a contagem nova (a do sql/031; o resto igual)
-- ---------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION toada.porta_dani(p_pessoa uuid)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_ia    jsonb := toada.pode_ir_a_ia(p_pessoa);
  v_faixa text;
BEGIN
  SELECT CASE WHEN toada.faixa_etaria(p.data_nascimento) = '14-17' THEN '14_17' ELSE 'adulto' END INTO v_faixa
    FROM toada.pessoas p WHERE p.id = p_pessoa;
  IF NOT coalesce((v_ia ->> 'ok')::boolean, false) THEN
    RETURN jsonb_build_object('aberta', false, 'motivo', v_ia ->> 'motivo', 'faixa', v_faixa, 'fora_do_ar', toada.ia_fora_do_ar());
  END IF;
  -- De 14 a 17, a conversa desligada pelo responsável (R3, DEC-140) fecha a Dani.
  IF v_faixa = '14_17' AND EXISTS (SELECT 1 FROM toada.vinculos v WHERE v.adolescente_id = p_pessoa AND v.estado = 'confirmado'
                                     AND v.configuracoes ->> 'conversa' = 'false') THEN
    RETURN jsonb_build_object('aberta', false, 'motivo', 'conversa_desligada', 'faixa', v_faixa, 'fora_do_ar', toada.ia_fora_do_ar());
  END IF;
  -- O teto de mensagens por dia (ia_config.mensagens_dia): com as de hoje que saíram com a conversa (DEC-217).
  IF toada.mensagens_de_hoje(p_pessoa) >= coalesce((toada.ia_valor('mensagens_dia'))::text::integer, 200) THEN
    RETURN jsonb_build_object('aberta', false, 'motivo', 'limite_do_dia', 'faixa', v_faixa, 'fora_do_ar', toada.ia_fora_do_ar());
  END IF;
  IF toada.instrucoes_dani('dani.instrucoes', v_faixa) IS NULL THEN
    RETURN jsonb_build_object('aberta', false, 'motivo', 'em_preparo', 'faixa', v_faixa, 'fora_do_ar', toada.ia_fora_do_ar());
  END IF;
  RETURN jsonb_build_object('aberta', true, 'motivo', NULL, 'faixa', v_faixa, 'fora_do_ar', toada.ia_fora_do_ar());
END
$fn$;
COMMENT ON FUNCTION toada.porta_dani(uuid) IS 'A porta da conversa: aberta com a toada.pode_ir_a_ia, a conversa ligada pelo responsável (de 14 a 17; senão, conversa_desligada), abaixo do teto do dia (ia_config.mensagens_dia, contando as de hoje que saíram com "Apagar a conversa", DEC-217; senão, limite_do_dia) e as instruções publicadas da faixa (senão, em_preparo); fora_do_ar quando o serviço falhou há pouco (DEC-188).';

-- ---------------------------------------------------------------------------------------------------------------
-- 3. O apagar com a contagem (a do sql/031; o resto igual)
-- ---------------------------------------------------------------------------------------------------------------
-- A do sql/031 fica com outro nome e continua fazendo o apagar; esta conta antes as mensagens de hoje que vão sair.
DO $do$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_proc WHERE proname = 'apagar_perfil_antes_da_contagem' AND pronamespace = 'toada'::regnamespace) THEN
    ALTER FUNCTION toada.apagar_perfil(uuid, text) RENAME TO apagar_perfil_antes_da_contagem;
  END IF;
END
$do$;

CREATE OR REPLACE FUNCTION toada.apagar_perfil(p_pessoa uuid, p_o_que text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_dia date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  v_n   integer;
BEGIN
  IF p_o_que IN ('conversa', 'tudo') THEN
    -- A mesma trava da toada.gravar_conversa: uma mensagem que chega agora não fica fora da conta.
    PERFORM 1 FROM toada.pessoas WHERE id = p_pessoa FOR NO KEY UPDATE;
    SELECT count(*) INTO v_n FROM toada.mensagens m WHERE m.pessoa_id = p_pessoa AND m.papel = 'pessoa'
       AND m.em >= (date_trunc('day', now() AT TIME ZONE 'America/Sao_Paulo') AT TIME ZONE 'America/Sao_Paulo');
    -- O dia que já passou não conta mais nada.
    DELETE FROM toada.conversa_apagada_dia WHERE pessoa_id = p_pessoa AND dia < v_dia;
    IF v_n > 0 THEN
      INSERT INTO toada.conversa_apagada_dia (pessoa_id, dia, mensagens) VALUES (p_pessoa, v_dia, v_n)
      ON CONFLICT (pessoa_id, dia) DO UPDATE SET mensagens = toada.conversa_apagada_dia.mensagens + EXCLUDED.mensagens;
    END IF;
  END IF;
  RETURN toada.apagar_perfil_antes_da_contagem(p_pessoa, p_o_que);
END
$fn$;
COMMENT ON FUNCTION toada.apagar_perfil(uuid, text) IS 'Workflow 11: apaga a parte pedida (a toada.apagar_perfil_antes_da_contagem, a do sql/031). Com a conversa (conversa ou tudo), conta antes as mensagens de hoje da pessoa em conversa_apagada_dia, para o teto do dia continuar contando com elas (DEC-217).';
COMMENT ON FUNCTION toada.apagar_perfil_antes_da_contagem(uuid, text) IS 'A apagar_perfil do sql/031 (a saúde, as pesagens, o corpo, os objetivos, as metas, a comida, a conversa com o resumo e as propostas, ou tudo). A toada.apagar_perfil a chama depois de contar as mensagens de hoje (DEC-217).';

-- ---------------------------------------------------------------------------------------------------------------
-- 4. Os meus dados com a contagem (a do sql/045, mais conversa.apagadas_hoje; o resto igual)
-- ---------------------------------------------------------------------------------------------------------------
DO $do$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_proc WHERE proname = 'meus_dados_antes_da_contagem' AND pronamespace = 'toada'::regnamespace) THEN
    ALTER FUNCTION toada.meus_dados(uuid) RENAME TO meus_dados_antes_da_contagem;
  END IF;
END
$do$;

CREATE OR REPLACE FUNCTION toada.meus_dados(p_pessoa uuid)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE WHEN d.d IS NULL THEN NULL ELSE jsonb_set(d.d, '{conversa,apagadas_por_dia}',
    coalesce((SELECT jsonb_agg(jsonb_build_object('dia', c.dia, 'mensagens', c.mensagens) ORDER BY c.dia)
                FROM toada.conversa_apagada_dia c WHERE c.pessoa_id = p_pessoa), '[]'::jsonb)) END
    FROM (SELECT toada.meus_dados_antes_da_contagem(p_pessoa) AS d) d;
$fn$;
COMMENT ON FUNCTION toada.meus_dados(uuid) IS 'Workflow 13: tudo o que o Toada guarda da pessoa (a toada.meus_dados_antes_da_contagem) e, na conversa, quantas mensagens do dia saíram com "Apagar a conversa" (só o número, DEC-217).';
COMMENT ON FUNCTION toada.meus_dados_antes_da_contagem(uuid) IS 'A meus_dados do sql/045 (tudo o que o Toada guarda da pessoa, com os avisos e o "Entendi"). A toada.meus_dados a chama e acrescenta a contagem da conversa apagada (DEC-217).';

REVOKE ALL ON FUNCTION toada.mensagens_de_hoje(uuid), toada.porta_dani(uuid), toada.apagar_perfil(uuid, text),
  toada.apagar_perfil_antes_da_contagem(uuid, text), toada.meus_dados(uuid), toada.meus_dados_antes_da_contagem(uuid) FROM PUBLIC;
