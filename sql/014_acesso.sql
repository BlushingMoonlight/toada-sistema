-- 014_acesso.sql — O pedido de acesso: gratuito e só por convite (DEC-150).
--
-- O que é: a tabela e as funções do pedido de acesso (acesso.md): quem chega pelo site pede com o e-mail, confirma
--   pela página do link do e-mail, e o Jean aceita ou recusa no administrador. O código de conta nova (workflow 10) só
--   vai a quem tem conta ou a um e-mail aceito. A regra fica aqui; os workflows só chamam, mandam o e-mail e respondem
--   (DEC-106).
-- Quem usa: o workflow 16 (toada.acesso_pedir, toada.acesso_envio_falhou, toada.acesso_ver, toada.acesso_confirmar),
--   o 76 (toada.admin_hoje, toada.admin_pedidos, toada.admin_decidir_pedido, toada.admin_aceite_nao_saiu), o 10 (toada.pedir_codigo,
--   toada.entrar, pelo gatilho da conta nova) e o 02 (toada.limpeza_diaria).
-- Pode rodar de novo: sim. CREATE ... IF NOT EXISTS, ADD COLUMN IF NOT EXISTS e CREATE OR REPLACE.
-- Esquema: toada. Dono: toada_n8n. O e-mail do pedido fica só enquanto ele vale; o recusado guarda só o resumo
--   (SHA-256) do e-mail, por 30 dias. O código do link, só como SHA-256.
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- 1. A tabela

CREATE TABLE IF NOT EXISTS toada.pedidos_acesso (
  id              bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  email           text CHECK (email IS NULL OR (email = lower(email) AND email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' AND length(email) <= 254)),
  email_hash      text NOT NULL UNIQUE CHECK (email_hash ~ '^[0-9a-f]{64}$'),
  estado          text NOT NULL DEFAULT 'nao_confirmado' CHECK (estado IN ('nao_confirmado', 'esperando', 'aceito', 'recusado')),
  pedido_em       timestamptz NOT NULL DEFAULT now(),
  confirmado_em   timestamptz,
  decidido_em     timestamptz,
  codigo_hash     text UNIQUE CHECK (codigo_hash IS NULL OR codigo_hash ~ '^[0-9a-f]{64}$'),
  codigo_vale_ate timestamptz,
  CHECK ((estado = 'recusado') = (email IS NULL))
);
COMMENT ON TABLE toada.pedidos_acesso IS 'Os pedidos de acesso (DEC-150, acesso.md): o e-mail, o estado e as datas. Sem nome, idade nem objetivo. O não confirmado sai em 24 horas, o aceito sem conta em 90 dias e o recusado em 30; o aceito sai quando a conta é criada.';
COMMENT ON COLUMN toada.pedidos_acesso.id IS 'O número do pedido; é o que o administrador manda para aceitar ou recusar.';
COMMENT ON COLUMN toada.pedidos_acesso.email IS 'O e-mail do pedido, em minúsculas. Vazio no recusado (fica só o resumo).';
COMMENT ON COLUMN toada.pedidos_acesso.email_hash IS 'O SHA-256 do e-mail (toada.acesso_resumo): acha o pedido e, no recusado, segura os 30 dias sem guardar o e-mail.';
COMMENT ON COLUMN toada.pedidos_acesso.estado IS 'nao_confirmado (esperando o toque no link); esperando (confirmado, aparece ao Jean); aceito; recusado.';
COMMENT ON COLUMN toada.pedidos_acesso.pedido_em IS 'Quando o pedido foi feito (ou refeito, depois de vencer).';
COMMENT ON COLUMN toada.pedidos_acesso.confirmado_em IS 'Quando a pessoa tocou em "Confirmar o pedido"; a ordem da lista do Jean.';
COMMENT ON COLUMN toada.pedidos_acesso.decidido_em IS 'Quando o Jean aceitou ou recusou; conta os 90 e os 30 dias.';
COMMENT ON COLUMN toada.pedidos_acesso.codigo_hash IS 'O SHA-256 do código do link de confirmação (o código só sai para o e-mail); vazio depois de confirmar.';
COMMENT ON COLUMN toada.pedidos_acesso.codigo_vale_ate IS 'Até quando o link de confirmação vale (24 horas, Q-207).';
CREATE INDEX IF NOT EXISTS pedidos_acesso_esperando ON toada.pedidos_acesso (confirmado_em) WHERE estado = 'esperando';

CREATE TABLE IF NOT EXISTS toada.acesso_envios (
  id         bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  email_hash text NOT NULL CHECK (email_hash ~ '^[0-9a-f]{64}$'),
  em         timestamptz NOT NULL DEFAULT now()
);
COMMENT ON TABLE toada.acesso_envios IS 'Cada pedido de acesso, de qualquer e-mail e em qualquer caso (também de quem já tem conta): até 5 por hora no mesmo e-mail (DEC-126). Sai em 24 horas.';
COMMENT ON COLUMN toada.acesso_envios.id IS 'O número do envio.';
COMMENT ON COLUMN toada.acesso_envios.email_hash IS 'O resumo do e-mail (toada.acesso_resumo), nunca o e-mail.';
COMMENT ON COLUMN toada.acesso_envios.em IS 'Quando o pedido chegou.';
CREATE INDEX IF NOT EXISTS acesso_envios_email ON toada.acesso_envios (email_hash, em);

ALTER TABLE toada.pessoas ADD COLUMN IF NOT EXISTS aceito_em timestamptz;
COMMENT ON COLUMN toada.pessoas.aceito_em IS 'Quando o pedido de acesso desta conta foi aceito (DEC-150); vazio nas contas de antes do convite.';

-- O registro do administrador ganha o aceitar e o recusar (DEC-150).
ALTER TABLE toada.admin_registro DROP CONSTRAINT IF EXISTS admin_registro_evento_check;
ALTER TABLE toada.admin_registro ADD CONSTRAINT admin_registro_evento_check CHECK (evento IN ('email_gravado', 'email_trocado',
  'entrou', 'senha_errada', 'codigo_errado', 'codigo_senha_errado', 'bloqueado', 'codigo_pedido', 'codigo_nao_saiu',
  'senha_criada', 'saiu', 'saiu_de_todos', 'aparelho_esquecido', 'pedido_aceito', 'pedido_recusado', 'aceite_nao_saiu'));

-- O limite da rede (DEC-129) vale também para o pedido e a confirmação, cada um com a sua conta.
ALTER TABLE toada.tentativas_ip DROP CONSTRAINT IF EXISTS tentativas_ip_acao_check;
ALTER TABLE toada.tentativas_ip ADD CONSTRAINT tentativas_ip_acao_check CHECK (acao IN ('entrar_codigo', 'responsavel_convite',
  'responsavel_entrar', 'acesso_pedir', 'acesso_confirmar'));
COMMENT ON COLUMN toada.tentativas_ip.acao IS 'O que foi pedido: entrar_codigo (POST /entrar/codigo e /responsavel/codigo), responsavel_convite, responsavel_entrar, acesso_pedir (POST /acesso/pedir) ou acesso_confirmar (POST /acesso/confirmar).';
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
  IF p_acao IS NULL OR p_acao NOT IN ('entrar_codigo', 'responsavel_convite', 'responsavel_entrar', 'acesso_pedir', 'acesso_confirmar') THEN RAISE EXCEPTION 'ação inválida'; END IF;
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
COMMENT ON FUNCTION toada.conferir_ip(text, text) IS 'Workflows 10, 15 e 16: confere e anota um pedido do endereço de rede (até 20 em 10 minutos e 200 em 24 horas; DEC-129). Guarda só o resumo da rede, por 24 horas.';

-- 2. As peças

-- O resumo do e-mail do pedido (o rótulo separa este resumo dos outros SHA-256 do banco).
CREATE OR REPLACE FUNCTION toada.acesso_resumo(p_email text)
RETURNS text
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT toada.hash_hex('acesso:' || lower(trim(coalesce(p_email, ''))));
$fn$;
COMMENT ON FUNCTION toada.acesso_resumo(text) IS 'O SHA-256 do e-mail do pedido de acesso, em minúsculas.';

-- O e-mail escondido para a página de confirmação: a primeira letra e o domínio ("a••@exemplo.test").
CREATE OR REPLACE FUNCTION toada.acesso_escondido(p_email text)
RETURNS text
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT left(p_email, 1) || '••@' || split_part(p_email, '@', 2);
$fn$;
COMMENT ON FUNCTION toada.acesso_escondido(text) IS 'O e-mail com só a primeira letra e o domínio, para a página de confirmação.';

-- 3. O pedido (workflow 16, POST /acesso/pedir)

-- Devolve sempre ok para o site, com o que mandar ao e-mail: confirmar (com o código do link), aceite, conta ou nada.
-- O site responde igual em todos os casos: a resposta não diz se o e-mail já pediu, foi aceito ou tem conta.
-- Recusas: email_invalido, menos_de_14 e muitos_pedidos (5 por hora no mesmo e-mail, em qualquer caso).
CREATE OR REPLACE FUNCTION toada.acesso_pedir(p_email text, p_tem_14 boolean)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_email  text := lower(trim(coalesce(p_email, '')));
  v_hash   text;
  v_a      record;
  v_hora   integer;
  v_1o     timestamptz;
  v_codigo text;
  v_enviar text;
  v_envio  bigint;
BEGIN
  IF v_email !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' OR length(v_email) > 254 THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'email_invalido');
  END IF;
  -- Sem "Tenho 14 anos ou mais", nada é guardado (DEC-012, Q-209).
  IF p_tem_14 IS NOT TRUE THEN RETURN jsonb_build_object('ok', false, 'motivo', 'menos_de_14'); END IF;
  v_hash := toada.acesso_resumo(v_email);
  PERFORM pg_advisory_xact_lock(hashtext('toada.acesso:' || v_hash));

  SELECT count(*), min(e.em) INTO v_hora, v_1o FROM toada.acesso_envios e
   WHERE e.email_hash = v_hash AND e.em > now() - interval '1 hour';
  IF v_hora >= 5 THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'muitos_pedidos',
      'espera_minutos', greatest(1, ceil(extract(epoch FROM (v_1o + interval '1 hour' - now())) / 60)::integer));
  END IF;
  INSERT INTO toada.acesso_envios (email_hash) VALUES (v_hash) RETURNING id INTO v_envio;

  SELECT a.* INTO v_a FROM toada.pedidos_acesso a WHERE a.email_hash = v_hash FOR UPDATE;

  IF EXISTS (SELECT 1 FROM toada.pessoas p WHERE p.email = v_email) THEN
    v_enviar := 'conta';
  ELSIF v_a.id IS NOT NULL AND v_a.estado = 'recusado' AND v_a.decidido_em > now() - interval '30 days' THEN
    v_enviar := 'nada';
  ELSIF v_a.id IS NOT NULL AND v_a.estado = 'aceito' AND v_a.decidido_em > now() - interval '90 days' THEN
    v_enviar := 'aceite';
  ELSE
    v_enviar := 'confirmar';
  END IF;

  IF v_enviar = 'confirmar' THEN
    -- O código do link: 32 bytes aleatórios em base64url (43 letras); aqui fica só o SHA-256. Vale o último.
    v_codigo := translate(rtrim(encode(decode(toada.aleatorio_hex(32), 'hex'), 'base64'), '='), '+/', '-_');
    IF v_a.id IS NULL THEN
      INSERT INTO toada.pedidos_acesso (email, email_hash, codigo_hash, codigo_vale_ate)
      VALUES (v_email, v_hash, toada.hash_hex(v_codigo), now() + interval '24 hours');
    ELSIF v_a.estado = 'esperando' THEN
      -- Confirmar de novo não cria outro pedido nem muda o lugar na lista.
      UPDATE toada.pedidos_acesso SET codigo_hash = toada.hash_hex(v_codigo), codigo_vale_ate = now() + interval '24 hours'
       WHERE id = v_a.id;
    ELSE
      -- O não confirmado, o aceito vencido e o recusado de mais de 30 dias recomeçam do zero.
      UPDATE toada.pedidos_acesso SET email = v_email, estado = 'nao_confirmado', pedido_em = now(), confirmado_em = NULL,
             decidido_em = NULL, codigo_hash = toada.hash_hex(v_codigo), codigo_vale_ate = now() + interval '24 hours'
       WHERE id = v_a.id;
    END IF;
  END IF;

  RETURN jsonb_strip_nulls(jsonb_build_object('ok', true, 'enviar', v_enviar,
    'email', CASE WHEN v_enviar = 'nada' THEN NULL ELSE v_email END, 'codigo', v_codigo,
    'envio', CASE WHEN v_enviar = 'nada' THEN NULL ELSE v_envio END));
END
$fn$;
COMMENT ON FUNCTION toada.acesso_pedir(text, boolean) IS 'Workflow 16 (POST /acesso/pedir): grava ou refaz o pedido e diz o que mandar ao e-mail (confirmar, aceite, conta ou nada). O código do link só sai daqui para o e-mail (DEC-150).';

-- O e-mail não saiu: aquele envio não conta no limite, e o pedido que ele criou ou recomeçou (e que nenhum envio
-- mais novo refez) é apagado, porque o link nunca chegou. O envio vem da toada.acesso_pedir, para uma falha atrasada
-- não apagar o envio de um pedido mais novo.
DROP FUNCTION IF EXISTS toada.acesso_envio_falhou(text);
CREATE OR REPLACE FUNCTION toada.acesso_envio_falhou(p_email text, p_envio bigint)
RETURNS integer
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_hash text := toada.acesso_resumo(p_email);
  v_em   timestamptz;
BEGIN
  PERFORM pg_advisory_xact_lock(hashtext('toada.acesso:' || v_hash));
  DELETE FROM toada.acesso_envios e WHERE e.id = p_envio AND e.email_hash = v_hash RETURNING e.em INTO v_em;
  IF v_em IS NULL THEN RETURN 0; END IF;
  DELETE FROM toada.pedidos_acesso a
   WHERE a.email_hash = v_hash AND a.estado = 'nao_confirmado' AND a.pedido_em = v_em;
  RETURN 1;
END
$fn$;
COMMENT ON FUNCTION toada.acesso_envio_falhou(text, bigint) IS 'Workflow 16: quando o e-mail não sai, aquele envio não conta no limite e o pedido que ele criou ou recomeçou é apagado.';

-- 4. A confirmação (workflow 16, POST /acesso/confirmar): ver (a página abre) e confirmar (o toque no botão)

CREATE OR REPLACE FUNCTION toada.acesso_ver(p_codigo text)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_email text;
BEGIN
  IF coalesce(p_codigo, '') !~ '^[A-Za-z0-9_-]{43}$' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'incompleto'); END IF;
  SELECT a.email INTO v_email FROM toada.pedidos_acesso a
   WHERE a.codigo_hash = toada.hash_hex(p_codigo) AND a.codigo_vale_ate > now() AND a.estado IN ('nao_confirmado', 'esperando');
  IF v_email IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'vencido'); END IF;
  RETURN jsonb_build_object('ok', true, 'email', toada.acesso_escondido(v_email));
END
$fn$;
COMMENT ON FUNCTION toada.acesso_ver(text) IS 'Workflow 16: a página de confirmação abre e mostra o e-mail escondido. Abrir não confirma nada (o antivírus do e-mail abre links sozinho).';

CREATE OR REPLACE FUNCTION toada.acesso_confirmar(p_codigo text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_id bigint;
BEGIN
  IF coalesce(p_codigo, '') !~ '^[A-Za-z0-9_-]{43}$' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'incompleto'); END IF;
  UPDATE toada.pedidos_acesso
     SET estado = 'esperando', confirmado_em = coalesce(confirmado_em, now()), codigo_hash = NULL, codigo_vale_ate = NULL
   WHERE codigo_hash = toada.hash_hex(p_codigo) AND codigo_vale_ate > now() AND estado IN ('nao_confirmado', 'esperando')
  RETURNING id INTO v_id;
  IF v_id IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'vencido'); END IF;
  RETURN jsonb_build_object('ok', true);
END
$fn$;
COMMENT ON FUNCTION toada.acesso_confirmar(text) IS 'Workflow 16: o toque em "Confirmar o pedido". O pedido passa a esperar o Jean; o link deixa de valer.';

-- 5. O administrador (workflow 76): a lista, aceitar e recusar

-- Só os confirmados, do mais antigo para o mais novo, com o e-mail e a data (o Jean não vê mais nada).
CREATE OR REPLACE FUNCTION toada.admin_pedidos()
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT jsonb_build_object('total', count(*), 'pedidos', coalesce(jsonb_agg(jsonb_build_object(
           'id', a.id, 'email', a.email, 'confirmado_em', a.confirmado_em) ORDER BY a.confirmado_em, a.id), '[]'::jsonb))
    FROM (SELECT * FROM toada.pedidos_acesso WHERE estado = 'esperando' ORDER BY confirmado_em, id LIMIT 200) a;
$fn$;
COMMENT ON FUNCTION toada.admin_pedidos() IS 'Workflow 76: os pedidos de acesso confirmados (até 200), do mais antigo para o mais novo, só com o e-mail e a data.';

-- Aceitar (nível 1) ou recusar (nível 2, a confirmação é da tela). Devolve o e-mail para o 76 mandar o aceite ou a
-- recusa. O recusado perde o e-mail na hora: fica só o resumo, pelos 30 dias.
CREATE OR REPLACE FUNCTION toada.admin_decidir_pedido(p_id bigint, p_aceitar boolean)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_email text;
BEGIN
  IF p_aceitar IS NULL THEN RAISE EXCEPTION 'decisão vazia'; END IF;
  SELECT a.email INTO v_email FROM toada.pedidos_acesso a WHERE a.id = p_id AND a.estado = 'esperando' FOR UPDATE;
  IF v_email IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'pedido_nao_esta_esperando'); END IF;
  IF p_aceitar THEN
    UPDATE toada.pedidos_acesso SET estado = 'aceito', decidido_em = now() WHERE id = p_id;
    INSERT INTO toada.admin_registro (evento) VALUES ('pedido_aceito');
  ELSE
    UPDATE toada.pedidos_acesso SET estado = 'recusado', decidido_em = now(), email = NULL, codigo_hash = NULL, codigo_vale_ate = NULL
     WHERE id = p_id;
    INSERT INTO toada.admin_registro (evento) VALUES ('pedido_recusado');
  END IF;
  RETURN jsonb_build_object('ok', true, 'email', v_email, 'enviar', CASE WHEN p_aceitar THEN 'aceite' ELSE 'recusa' END);
END
$fn$;
COMMENT ON FUNCTION toada.admin_decidir_pedido(bigint, boolean) IS 'Workflow 76: aceita ou recusa um pedido que espera; devolve o e-mail só para o aviso. O registro guarda a decisão, nunca o e-mail (DEC-147, DEC-150).';

-- O Hoje do administrador, nesta primeira parte: o que espera o Jean (os pedidos de acesso confirmados e as falhas
-- abertas). O resto do Hoje (as rotinas, os números do dia e do mês) entra com o resto do 76 e o 77.
CREATE OR REPLACE FUNCTION toada.admin_hoje()
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT jsonb_build_object(
    'pedidos_acesso', (SELECT count(*) FROM toada.pedidos_acesso WHERE estado = 'esperando'),
    'falhas_abertas', (SELECT count(*) FROM toada.falhas WHERE resolvida_em IS NULL));
$fn$;
COMMENT ON FUNCTION toada.admin_hoje() IS 'Workflow 76: o "Espera por você" do Hoje do administrador: quantos pedidos de acesso e quantas falhas abertas. Só contagens.';

-- O e-mail do aceite não saiu: o pedido volta para a lista do Jean, para tentar de novo.
CREATE OR REPLACE FUNCTION toada.admin_aceite_nao_saiu(p_id bigint)
RETURNS integer
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_n integer;
BEGIN
  UPDATE toada.pedidos_acesso SET estado = 'esperando', decidido_em = NULL
   WHERE id = p_id AND estado = 'aceito' AND decidido_em > now() - interval '5 minutes';
  GET DIAGNOSTICS v_n = ROW_COUNT;
  IF v_n > 0 THEN INSERT INTO toada.admin_registro (evento) VALUES ('aceite_nao_saiu'); END IF;
  RETURN v_n;
END
$fn$;
COMMENT ON FUNCTION toada.admin_aceite_nao_saiu(bigint) IS 'Workflow 76: o e-mail do aceite não saiu; o pedido volta a esperar.';

-- 6. A conta nova (workflow 10)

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

  -- Só por convite (DEC-150): o código da pessoa vai a quem já tem conta ou a um e-mail com o pedido aceito (90 dias).
  -- O e-mail sem acesso não recebe nada e fica sabendo disso na tela (como "sem conta" da DEC-126).
  IF p_para = 'pessoa' AND NOT EXISTS (SELECT 1 FROM toada.pessoas p WHERE p.email = v_email)
     AND NOT EXISTS (SELECT 1 FROM toada.pedidos_acesso a
                      WHERE a.email_hash = toada.acesso_resumo(v_email) AND a.estado = 'aceito'
                        AND a.decidido_em > now() - interval '90 days') THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sem_acesso');
  END IF;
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
COMMENT ON FUNCTION toada.pedir_codigo(text, text) IS 'Workflow 10 (e 15): gera o código de 6 dígitos (10 minutos, uma vez só), dentro dos limites de pedidos e erros (DEC-125, DEC-126). O da pessoa só vai a quem tem conta ou a um e-mail com o pedido aceito (DEC-150). O código só sai daqui para o e-mail.';

-- A conta nasce com a data do aceite, e o pedido sai: a conta já é o registro (acesso.md).
CREATE OR REPLACE FUNCTION toada.pessoa_aceita()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
BEGIN
  DELETE FROM toada.pedidos_acesso a
   WHERE a.email_hash = toada.acesso_resumo(NEW.email) AND a.estado = 'aceito' AND a.decidido_em > now() - interval '90 days'
  RETURNING a.decidido_em INTO NEW.aceito_em;
  -- A regra inteira no banco: conta nova só com o pedido aceito (a toada.pedir_codigo já confere antes do código).
  IF NEW.aceito_em IS NULL THEN RAISE EXCEPTION 'conta nova sem pedido de acesso aceito'; END IF;
  RETURN NEW;
END
$fn$;
COMMENT ON FUNCTION toada.pessoa_aceita() IS 'Gatilho: a conta nova guarda quando o pedido foi aceito, e o pedido sai (DEC-150).';
DROP TRIGGER IF EXISTS pessoa_aceita ON toada.pessoas;
CREATE TRIGGER pessoa_aceita BEFORE INSERT ON toada.pessoas FOR EACH ROW EXECUTE FUNCTION toada.pessoa_aceita();

-- 7. A limpeza diária (workflow 02): mantém tudo o que o 013 pôs nela e apaga também os pedidos de acesso vencidos.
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
  v_tempo    integer;
  v_admin    integer := 0;
  v_acesso   integer := 0;
  v_n        integer;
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

  -- O tempo de uso guarda só os últimos 14 dias (DEC-145, Q-198): R4 mostra 7, e o resto sai.
  DELETE FROM toada.tempo_uso WHERE dia < (now() AT TIME ZONE 'America/Sao_Paulo')::date - 13;
  GET DIAGNOSTICS v_tempo = ROW_COUNT;

  -- As tentativas por rede depois de 24 horas (DEC-129): o resumo da rede não fica mais que isso.
  DELETE FROM toada.tentativas_ip WHERE criado_em < now() - interval '24 hours';
  GET DIAGNOSTICS v_ip = ROW_COUNT;

  -- O administrador (DEC-147): os códigos depois de 1 dia, as tentativas depois de 24 horas, as sessões 30 dias depois
  -- de acabarem, os aparelhos 30 dias depois de deixarem de valer e o registro depois de 12 meses.
  DELETE FROM toada.admin_codigos WHERE criado_em < now() - interval '1 day';
  GET DIAGNOSTICS v_n = ROW_COUNT; v_admin := v_admin + v_n;
  DELETE FROM toada.admin_tentativas WHERE criado_em < now() - interval '24 hours';
  GET DIAGNOSTICS v_n = ROW_COUNT; v_admin := v_admin + v_n;
  DELETE FROM toada.admin_sessoes
   WHERE coalesce(encerrada_em, least(criada_em + interval '8 hours', ultimo_uso_em + interval '30 minutes')) < now() - interval '30 days';
  GET DIAGNOSTICS v_n = ROW_COUNT; v_admin := v_admin + v_n;
  DELETE FROM toada.admin_lembrancas
   WHERE coalesce(esquecida_em, least(criada_em + interval '90 days', ultimo_uso_em + interval '30 days')) < now() - interval '30 days';
  GET DIAGNOSTICS v_n = ROW_COUNT; v_admin := v_admin + v_n;
  DELETE FROM toada.admin_registro WHERE em < now() - interval '12 months';
  GET DIAGNOSTICS v_n = ROW_COUNT; v_admin := v_admin + v_n;

  -- Os pedidos de acesso (DEC-150, acesso.md): o não confirmado depois de 24 horas, o aceito sem conta depois de 90
  -- dias e o recusado (só o resumo do e-mail) depois de 30 dias. O esperando fica até o Jean responder.
  DELETE FROM toada.pedidos_acesso
   WHERE (estado = 'nao_confirmado' AND pedido_em < now() - interval '24 hours')
      OR (estado = 'aceito' AND decidido_em < now() - interval '90 days')
      OR (estado = 'recusado' AND decidido_em < now() - interval '30 days');
  GET DIAGNOSTICS v_acesso = ROW_COUNT;
  DELETE FROM toada.acesso_envios WHERE em < now() - interval '24 hours';
  GET DIAGNOSTICS v_n = ROW_COUNT; v_acesso := v_acesso + v_n;

  PERFORM toada.marcar_rodada(2::smallint);
  RETURN jsonb_build_object('apagados', jsonb_build_object('codigos', v_codigos, 'sessoes', v_sessoes, 'contas', v_contas, 'responsaveis', v_resp,
                                                           'tentativas_ip', v_ip, 'sem_responsavel', v_90, 'tempo_uso', v_tempo,
                                                           'administrador', v_admin, 'pedidos_acesso', v_acesso),
                            'vinculos_aos_18', v_18);
END
$fn$;
COMMENT ON FUNCTION toada.limpeza_diaria() IS 'Workflow 02: a limpeza diária. Códigos de entrada depois de 1 dia, sessões encerradas ou vencidas depois de 30 dias, as contas excluídas depois dos 7 dias, o vínculo de quem fez 18 (DEC-137), as contas 90 dias sem responsável (DEC-140), o responsável sem vínculo vivo (DEC-030, DEC-125), o tempo de uso depois de 14 dias (DEC-145), as tentativas por rede depois de 24 horas (DEC-129) o que é do administrador (DEC-147) e os pedidos de acesso vencidos (DEC-150). Devolve só contagens.';

REVOKE ALL ON TABLE toada.pedidos_acesso, toada.acesso_envios FROM PUBLIC;
REVOKE ALL ON FUNCTION toada.acesso_resumo(text), toada.acesso_escondido(text), toada.acesso_pedir(text, boolean),
  toada.acesso_envio_falhou(text, bigint), toada.acesso_ver(text), toada.acesso_confirmar(text), toada.admin_pedidos(), toada.admin_hoje(),
  toada.admin_decidir_pedido(bigint, boolean), toada.admin_aceite_nao_saiu(bigint), toada.pedir_codigo(text, text),
  toada.pessoa_aceita(), toada.conferir_ip(text, text), toada.limpeza_diaria() FROM PUBLIC;
