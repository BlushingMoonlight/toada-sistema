-- 005_entrar.sql — Entrar pelo código no e-mail: pedir o código, conferir, criar a conta e a sessão, e sair.
--
-- O que é: as funções que o workflow 10 chama (entrada.md, passos 15 e 16, e "Já tenho conta" no passo 1), sobre as
--   tabelas do 004_conta. A regra fica aqui; o workflow só chama e manda o e-mail (DEC-106, DEC-125, DEC-126).
-- Quem usa: o workflow 10 (toada.pedir_codigo, toada.entrar, toada.sair) e, depois, o 15 (toada.conferir_codigo, para
--   o responsável).
-- Pode rodar de novo: sim. Só CREATE OR REPLACE.
-- Esquema: toada. Dono: toada_n8n. O código e o token só saem destas funções uma vez, para o e-mail e para o app;
--   no banco fica só o SHA-256 de cada um.
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- Um texto aleatório forte (o gen_random_uuid usa o gerador seguro do Postgres): n bytes em hexadecimal.
CREATE OR REPLACE FUNCTION toada.aleatorio_hex(p_bytes integer)
RETURNS text
LANGUAGE sql VOLATILE
SET search_path = toada, public
AS $fn$
  -- Cada uuid v4 tem 122 bits aleatórios; junta quantos forem precisos e tira os 6 bits fixos de cada um.
  SELECT left(string_agg(substr(h, 1, 12) || substr(h, 14, 3) || substr(h, 18, 15), '' ORDER BY n), p_bytes * 2)
    FROM (SELECT replace(gen_random_uuid()::text, '-', '') AS h, n FROM generate_series(1, (p_bytes * 2) / 30 + 1) AS n) x;
$fn$;
COMMENT ON FUNCTION toada.aleatorio_hex(integer) IS 'n bytes aleatórios fortes em hexadecimal, tirados do gen_random_uuid (só as partes aleatórias).';

-- O SHA-256 em hexadecimal de um texto.
CREATE OR REPLACE FUNCTION toada.hash_hex(p_texto text)
RETURNS text
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT encode(sha256(convert_to(p_texto, 'UTF8')), 'hex');
$fn$;
COMMENT ON FUNCTION toada.hash_hex(text) IS 'O SHA-256 de um texto, em hexadecimal.';

-- Pede um código: confere o e-mail e os limites (até 5 por hora; bloqueio de 15 minutos depois de 5 erros somados) e
-- devolve o código para o e-mail. Devolve { ok, codigo, vale_ate } ou { ok false, motivo, espera_minutos }.
CREATE OR REPLACE FUNCTION toada.pedir_codigo(p_email text, p_para text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_email  text := lower(trim(coalesce(p_email, '')));
  v_codigo text;
  v_espera integer;
BEGIN
  IF v_email !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' OR length(v_email) > 254 THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'email_invalido');
  END IF;
  IF p_para NOT IN ('pessoa', 'responsavel') OR p_para IS NULL THEN RAISE EXCEPTION 'para inválido'; END IF;
  -- Um pedido de cada vez por e-mail: dois cliques juntos não passam do limite.
  PERFORM pg_advisory_xact_lock(hashtext('toada.codigo:' || v_email));

  v_espera := toada.espera_bloqueio(v_email, p_para);
  IF v_espera > 0 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'bloqueado', 'espera_minutos', v_espera); END IF;
  IF (SELECT count(*) FROM toada.codigos_entrada c
       WHERE c.email = v_email AND c.para = p_para AND c.criado_em > now() - interval '1 hour') >= 5 THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'muitos_pedidos', 'espera_minutos', 60);
  END IF;

  -- 6 dígitos de 4 bytes aleatórios (o viés do resto da divisão é desprezível: menos de 1 em 4000).
  v_codigo := lpad((('x' || toada.aleatorio_hex(4))::bit(32)::bigint % 1000000)::text, 6, '0');
  -- Vale só o último código que chegou (toada.conferir_codigo olha o mais novo). Se o e-mail não sair, o workflow
  -- desfaz este pedido (toada.desfazer_codigo) e o anterior volta a valer.
  INSERT INTO toada.codigos_entrada (email, para, hash_codigo, vale_ate)
  VALUES (v_email, p_para, toada.hash_hex(v_email || ':' || v_codigo), now() + interval '10 minutes');
  RETURN jsonb_build_object('ok', true, 'codigo', v_codigo, 'vale_ate', now() + interval '10 minutes');
END
$fn$;
COMMENT ON FUNCTION toada.pedir_codigo(text, text) IS 'Workflow 10 (e 15): gera o código de 6 dígitos (10 minutos, uma vez só), dentro dos limites de pedidos e erros (DEC-125, DEC-126). O código só sai daqui para o e-mail.';

-- Minutos que faltam do bloqueio: 5 erros somados nos últimos 15 minutos bloqueiam por 15 minutos (DEC-126).
CREATE OR REPLACE FUNCTION toada.espera_bloqueio(p_email text, p_para text)
RETURNS integer
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  -- 20 erros somados em 24 horas travam até completar o dia (contra o chute lento, DEC-126).
  SELECT CASE
    WHEN coalesce(sum(c.tentativas) FILTER (WHERE c.criado_em > now() - interval '15 minutes'), 0) >= 5
      THEN greatest(1, ceil(extract(epoch FROM (max(c.criado_em) FILTER (WHERE c.tentativas > 0 AND c.criado_em > now() - interval '15 minutes') + interval '15 minutes' - now())) / 60)::integer)
    WHEN coalesce(sum(c.tentativas), 0) >= 20
      THEN greatest(1, ceil(extract(epoch FROM (min(c.criado_em) FILTER (WHERE c.tentativas > 0) + interval '24 hours' - now())) / 60)::integer)
    ELSE 0 END
    FROM toada.codigos_entrada c
   WHERE c.email = p_email AND c.para = p_para AND c.criado_em > now() - interval '24 hours';
$fn$;
COMMENT ON FUNCTION toada.espera_bloqueio(text, text) IS 'Quantos minutos faltam do bloqueio do e-mail (0 = livre): 5 erros somados em 15 minutos bloqueiam até 15 minutos; 20 em 24 horas, até completar o dia.';

-- O e-mail não saiu: apaga o pedido que acabou de ser feito (não conta no limite) e o código anterior volta a valer.
CREATE OR REPLACE FUNCTION toada.desfazer_codigo(p_email text, p_para text)
RETURNS integer
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_n integer;
BEGIN
  DELETE FROM toada.codigos_entrada WHERE id = (
    SELECT c.id FROM toada.codigos_entrada c
     WHERE c.email = lower(trim(coalesce(p_email, ''))) AND c.para = p_para AND c.usado_em IS NULL AND c.tentativas = 0
       AND c.criado_em > now() - interval '5 minutes'
     ORDER BY c.criado_em DESC LIMIT 1);
  GET DIAGNOSTICS v_n = ROW_COUNT;
  RETURN v_n;
END
$fn$;
COMMENT ON FUNCTION toada.desfazer_codigo(text, text) IS 'Workflow 10: quando o e-mail não sai, apaga o pedido de código que acabou de ser feito.';

-- Confere um código: 'certo' (e marca como usado), 'errado' (soma um erro; no 5º o código vence), 'vencido' (não há
-- código valendo) ou 'bloqueado'.
CREATE OR REPLACE FUNCTION toada.conferir_codigo(p_email text, p_para text, p_codigo text)
RETURNS text
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_email text := lower(trim(coalesce(p_email, '')));
  v_c     record;
BEGIN
  PERFORM pg_advisory_xact_lock(hashtext('toada.codigo:' || v_email));
  IF toada.espera_bloqueio(v_email, p_para) > 0 THEN RETURN 'bloqueado'; END IF;
  SELECT c.id, c.hash_codigo, c.tentativas INTO v_c FROM toada.codigos_entrada c
   WHERE c.email = v_email AND c.para = p_para AND c.usado_em IS NULL AND c.vale_ate > now() AND c.tentativas < 5
   ORDER BY c.criado_em DESC LIMIT 1;
  IF NOT FOUND THEN RETURN 'vencido'; END IF;
  IF coalesce(p_codigo, '') !~ '^[0-9]{6}$' OR toada.hash_hex(v_email || ':' || p_codigo) <> v_c.hash_codigo THEN
    UPDATE toada.codigos_entrada SET tentativas = tentativas + 1 WHERE id = v_c.id;
    RETURN 'errado';
  END IF;
  UPDATE toada.codigos_entrada SET usado_em = now() WHERE id = v_c.id;
  RETURN 'certo';
END
$fn$;
COMMENT ON FUNCTION toada.conferir_codigo(text, text, text) IS 'Confere o código do e-mail: certo, errado, vencido ou bloqueado (DEC-125, DEC-126).';

-- Entrar: confere o código e devolve a sessão. Conta nova (o fim do começo) precisa da data de nascimento; quem já tem
-- conta entra só com o e-mail e o código ("Já tenho conta"). Devolve { ok, token, nova, faixa_etaria, estado } ou
-- { ok false, motivo }: codigo_errado, codigo_vencido, bloqueado, sem_conta, menos_de_14, conta_excluindo.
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
    RETURN jsonb_build_object('ok', false, 'motivo', 'conta_excluindo');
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
COMMENT ON FUNCTION toada.entrar(text, text, jsonb) IS 'Workflow 10: confere o código e cria a sessão; cria a conta no fim do começo (com a data de nascimento). O token só sai daqui para o app (DEC-125, DEC-126).';

-- Sair: encerra esta sessão ou, com p_todas, todas as da mesma pessoa. Devolve quantas foram encerradas.
CREATE OR REPLACE FUNCTION toada.sair(p_token text, p_todas boolean)
RETURNS integer
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_s record;
  v_n integer;
BEGIN
  IF p_token IS NULL OR p_token !~ '^[A-Za-z0-9_-]{43,128}$' THEN RETURN 0; END IF;
  SELECT s.id, s.pessoa_id, s.responsavel_id INTO v_s FROM toada.sessoes s
   WHERE s.hash_token = toada.hash_hex(p_token) AND s.encerrada_em IS NULL;
  IF NOT FOUND THEN RETURN 0; END IF;
  UPDATE toada.sessoes SET encerrada_em = now()
   WHERE encerrada_em IS NULL
     AND (id = v_s.id OR (coalesce(p_todas, false)
          AND (pessoa_id = v_s.pessoa_id OR responsavel_id = v_s.responsavel_id)));
  GET DIAGNOSTICS v_n = ROW_COUNT;
  RETURN v_n;
END
$fn$;
COMMENT ON FUNCTION toada.sair(text, boolean) IS 'Workflow 10: encerra a sessão do token ou todas as da mesma pessoa ("Sair de todos os aparelhos").';

REVOKE ALL ON FUNCTION toada.aleatorio_hex(integer), toada.hash_hex(text), toada.pedir_codigo(text, text),
  toada.espera_bloqueio(text, text), toada.desfazer_codigo(text, text), toada.conferir_codigo(text, text, text), toada.entrar(text, text, jsonb),
  toada.sair(text, boolean) FROM PUBLIC;
