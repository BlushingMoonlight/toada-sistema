-- 006_limite_ip.sql — O limite de pedidos de código por endereço de rede (IP), no próprio Toada.
--
-- O que é: a tabela das tentativas por IP e a função que o workflow 10 chama antes de pedir o código
--   (POST /entrar/codigo). Fica no banco do Toada, e não no Traefik, que é de todos os projetos (ADR 0011, DEC-129).
--   A regra fica aqui; o workflow só chama (DEC-106).
-- Quem usa: o workflow 10 (toada.conferir_ip) e o 02 (toada.limpeza_diaria, que passa a apagar as tentativas).
-- Pode rodar de novo: sim. IF NOT EXISTS, CREATE OR REPLACE e o segredo só é criado uma vez.
-- Esquema: toada. Dono: toada_n8n. O IP nunca fica guardado: só o SHA-256 dele com um segredo do banco, por 24 horas.
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- O segredo que entra no resumo do IP: sem ele, o resumo de um IPv4 se desfaz testando os 4 bilhões de endereços.
CREATE TABLE IF NOT EXISTS toada.segredo_ip (
  um        boolean PRIMARY KEY DEFAULT true CHECK (um),
  segredo   text NOT NULL,
  criado_em timestamptz NOT NULL DEFAULT now()
);
COMMENT ON TABLE toada.segredo_ip IS 'Uma linha só: o segredo aleatório que entra no resumo do IP (DEC-129). Nunca sai do banco.';
COMMENT ON COLUMN toada.segredo_ip.um IS 'Sempre true: garante uma linha só.';
COMMENT ON COLUMN toada.segredo_ip.segredo IS '32 bytes aleatórios em hexadecimal, criados uma vez por este arquivo.';
COMMENT ON COLUMN toada.segredo_ip.criado_em IS 'Quando o segredo foi criado.';
INSERT INTO toada.segredo_ip (segredo) VALUES (toada.aleatorio_hex(32)) ON CONFLICT (um) DO NOTHING;

CREATE TABLE IF NOT EXISTS toada.tentativas_ip (
  id        bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  hash_ip   text NOT NULL CHECK (hash_ip ~ '^[0-9a-f]{64}$'),
  acao      text NOT NULL CHECK (acao IN ('entrar_codigo')),
  criado_em timestamptz NOT NULL DEFAULT now()
);
COMMENT ON TABLE toada.tentativas_ip IS 'Os pedidos de código por endereço de rede, das últimas 24 horas (DEC-129). Sem o IP, sem o e-mail.';
COMMENT ON COLUMN toada.tentativas_ip.id IS 'Número da tentativa.';
COMMENT ON COLUMN toada.tentativas_ip.hash_ip IS 'SHA-256 do segredo com a rede do pedido (o IPv4 inteiro; no IPv6, os primeiros 64 bits).';
COMMENT ON COLUMN toada.tentativas_ip.acao IS 'O que foi pedido: entrar_codigo (POST /entrar/codigo).';
COMMENT ON COLUMN toada.tentativas_ip.criado_em IS 'Quando o pedido chegou. Apagada depois de 24 horas pela toada.limpeza_diaria (e pela própria toada.conferir_ip).';
CREATE INDEX IF NOT EXISTS tentativas_ip_rede ON toada.tentativas_ip (hash_ip, acao, criado_em);
CREATE INDEX IF NOT EXISTS tentativas_ip_criado ON toada.tentativas_ip (criado_em);

-- Confere e anota um pedido do endereço de rede. Até 20 pedidos em 10 minutos e 200 em 24 horas por rede: folga para
-- uma academia ou uma operadora com muita gente no mesmo IP, e corte para quem manda e-mail para muitos endereços.
-- IP vazio: passa sem contar (os limites por e-mail da toada.pedir_codigo continuam valendo). IP que veio mas não se
-- lê conta numa rede só, a "ilegivel": quem manda lixo no cabeçalho não escapa do limite.
CREATE OR REPLACE FUNCTION toada.conferir_ip(p_ip text, p_acao text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_rede   inet;
  v_hash   text;
  v_texto  text;
  v_10min  integer;
  v_dia    integer;
  v_espera integer;
BEGIN
  IF p_acao IS NULL OR p_acao NOT IN ('entrar_codigo') THEN RAISE EXCEPTION 'ação inválida'; END IF;
  IF trim(coalesce(p_ip, '')) = '' THEN RETURN jsonb_build_object('ok', true, 'contou', false); END IF;
  BEGIN
    v_rede := trim(p_ip)::inet;
    -- O IPv4 escrito como IPv6 (::ffff:1.2.3.4) volta a ser o IPv4: senão todos cairiam na mesma rede ::/64.
    IF family(v_rede) = 6 AND host(v_rede)::inet <<= '::ffff:0:0/96'::inet THEN
      v_rede := '0.0.0.0'::inet + (host(v_rede)::inet - '::ffff:0.0.0.0'::inet);
    END IF;
    -- O IPv6 de uma casa costuma vir com um /64 inteiro: conta a rede, não o endereço.
    v_texto := CASE WHEN family(v_rede) = 6 THEN network(set_masklen(v_rede, 64))::text ELSE host(v_rede) END;
  EXCEPTION WHEN others THEN
    v_texto := 'ilegivel';
  END;
  v_hash := toada.hash_hex((SELECT segredo FROM toada.segredo_ip) || ':' || p_acao || ':' || v_texto);
  -- Um pedido de cada vez por rede: dois juntos não passam do limite.
  PERFORM pg_advisory_xact_lock(hashtext('toada.ip:' || v_hash));

  DELETE FROM toada.tentativas_ip WHERE criado_em < now() - interval '24 hours';
  SELECT count(*) FILTER (WHERE t.criado_em > now() - interval '10 minutes'), count(*)
    INTO v_10min, v_dia
    FROM toada.tentativas_ip t
   WHERE t.hash_ip = v_hash AND t.acao = p_acao;

  IF v_dia >= 200 THEN
    SELECT greatest(1, ceil(extract(epoch FROM (min(t.criado_em) + interval '24 hours' - now())) / 60)::integer) INTO v_espera
      FROM toada.tentativas_ip t WHERE t.hash_ip = v_hash AND t.acao = p_acao;
    RETURN jsonb_build_object('ok', false, 'motivo', 'muitos_pedidos_rede', 'espera_minutos', v_espera);
  END IF;
  IF v_10min >= 20 THEN
    SELECT greatest(1, ceil(extract(epoch FROM (min(t.criado_em) + interval '10 minutes' - now())) / 60)::integer) INTO v_espera
      FROM toada.tentativas_ip t WHERE t.hash_ip = v_hash AND t.acao = p_acao AND t.criado_em > now() - interval '10 minutes';
    RETURN jsonb_build_object('ok', false, 'motivo', 'muitos_pedidos_rede', 'espera_minutos', v_espera);
  END IF;

  INSERT INTO toada.tentativas_ip (hash_ip, acao) VALUES (v_hash, p_acao);
  RETURN jsonb_build_object('ok', true, 'contou', true);
END
$fn$;
COMMENT ON FUNCTION toada.conferir_ip(text, text) IS 'Workflow 10: confere e anota um pedido de código do endereço de rede (até 20 em 10 minutos e 200 em 24 horas; DEC-129). Guarda só o resumo da rede, por 24 horas.';

-- A limpeza diária (workflow 02) passa a apagar também as tentativas por rede depois de 24 horas: mesmo sem nenhum
-- pedido novo, o resumo não fica mais que isso. Mantém tudo o que o 004_conta pôs nela.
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

  -- O responsável que ficou sem vínculo vivo há mais de 1 dia (o adolescente saiu, fez 18 ou recusou): o e-mail de um
  -- terceiro não fica sem finalidade. As sessões dele saem em cascata.
  DELETE FROM toada.responsaveis r
   WHERE r.criado_em < now() - interval '1 day'
     AND NOT EXISTS (SELECT 1 FROM toada.vinculos v WHERE v.responsavel_id = r.id
                      AND (v.estado IN ('convidado', 'confirmado') OR v.encerrado_em > now() - interval '1 day'));
  GET DIAGNOSTICS v_resp = ROW_COUNT;

  -- As tentativas por rede depois de 24 horas (DEC-129): o resumo da rede não fica mais que isso.
  DELETE FROM toada.tentativas_ip WHERE criado_em < now() - interval '24 hours';
  GET DIAGNOSTICS v_ip = ROW_COUNT;

  PERFORM toada.marcar_rodada(2::smallint);
  RETURN jsonb_build_object('apagados', jsonb_build_object('codigos', v_codigos, 'sessoes', v_sessoes, 'contas', v_contas, 'responsaveis', v_resp, 'tentativas_ip', v_ip));
END
$fn$;
COMMENT ON FUNCTION toada.limpeza_diaria() IS 'Workflow 02: a limpeza diária. Códigos de entrada depois de 1 dia, sessões encerradas ou vencidas depois de 30 dias, as contas excluídas depois dos 7 dias o responsável sem vínculo vivo (DEC-030, DEC-125) e as tentativas por rede depois de 24 horas (DEC-129). Devolve só contagens.';

REVOKE ALL ON TABLE toada.segredo_ip, toada.tentativas_ip FROM PUBLIC;
REVOKE ALL ON FUNCTION toada.conferir_ip(text, text), toada.limpeza_diaria() FROM PUBLIC;
