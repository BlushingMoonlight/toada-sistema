-- 013_admin_entrada.sql — A entrada do administrador: o e-mail, a senha, o código, o aparelho lembrado e a sessão.
--
-- O que é: as tabelas e as funções da entrada da área do administrador (administrador.md, "A entrada, passo a
--   passo"; DEC-146 e DEC-147). A regra fica aqui; o workflow 75 só chama, manda o e-mail e responde (DEC-106).
-- Quem usa: o workflow 75 (toada.admin_entrar, toada.admin_conferir_codigo, toada.admin_pedir_senha,
--   toada.admin_criar_senha, toada.admin_reenviar, toada.admin_sair, toada.admin_porteiro), o 00 (toada.admin_definir_email,
--   com o segredo ADMIN_EMAIL que a Action manda) e o 02 (toada.limpeza_diaria).
-- Pode rodar de novo: sim. CREATE ... IF NOT EXISTS e CREATE OR REPLACE.
-- Esquema: toada. Dono: toada_n8n. A senha fica só como resumo bcrypt (pgcrypto, no próprio esquema toada); o código,
--   os tokens e o lugar de cada tentativa, só como SHA-256. O e-mail fica só em toada.admin_acesso.
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- O bcrypt (crypt e gen_salt). O pgcrypto é uma extensão confiável: o dono do banco a cria sem ser superusuário.
CREATE EXTENSION IF NOT EXISTS pgcrypto SCHEMA toada;

-- 1. As tabelas

CREATE TABLE IF NOT EXISTS toada.admin_acesso (
  um         boolean PRIMARY KEY DEFAULT true CHECK (um),
  email      text NOT NULL CHECK (email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' AND length(email) <= 254),
  senha_hash text CHECK (senha_hash IS NULL OR senha_hash ~ '^[$]2[abxy][$]'),
  senha_em   timestamptz,
  email_em   timestamptz NOT NULL DEFAULT now()
);
COMMENT ON TABLE toada.admin_acesso IS 'Uma linha só: o e-mail do administrador (do segredo ADMIN_EMAIL, DEC-146) e a senha como resumo bcrypt. Sem senha, a entrada é o primeiro acesso.';
COMMENT ON COLUMN toada.admin_acesso.um IS 'Sempre true: garante uma linha só.';
COMMENT ON COLUMN toada.admin_acesso.email IS 'O e-mail do administrador, em minúsculas. Só a toada.admin_definir_email grava (workflow 00, pela Action).';
COMMENT ON COLUMN toada.admin_acesso.senha_hash IS 'A senha só como resumo bcrypt (custo 12). Vazia: ainda não há senha (o primeiro acesso cria).';
COMMENT ON COLUMN toada.admin_acesso.senha_em IS 'Quando a senha foi criada ou trocada pela última vez.';
COMMENT ON COLUMN toada.admin_acesso.email_em IS 'Quando o e-mail foi gravado ou trocado pela última vez.';

CREATE TABLE IF NOT EXISTS toada.admin_codigos (
  id          bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  para        text NOT NULL CHECK (para IN ('entrar', 'senha')),
  desafio_hash text NOT NULL CHECK (desafio_hash ~ '^[0-9a-f]{64}$'),
  codigo_hash text NOT NULL CHECK (codigo_hash ~ '^[0-9a-f]{64}$'),
  criado_em   timestamptz NOT NULL DEFAULT now(),
  vale_ate    timestamptz NOT NULL,
  erros       smallint NOT NULL DEFAULT 0 CHECK (erros BETWEEN 0 AND 5),
  usado_em    timestamptz
);
COMMENT ON TABLE toada.admin_codigos IS 'Os códigos de 6 números do administrador (a entrada num aparelho novo e a senha nova), só como resumo. Saem em 1 dia (DEC-147).';
COMMENT ON COLUMN toada.admin_codigos.id IS 'Número do código.';
COMMENT ON COLUMN toada.admin_codigos.para IS 'entrar: o segundo fator, depois da senha certa; senha: o primeiro acesso ou "Esqueci a senha".';
COMMENT ON COLUMN toada.admin_codigos.desafio_hash IS 'SHA-256 do desafio que só quem pediu recebeu (a senha certa, na entrada; o pedido da senha nova): o código só vale com ele, e o "Reenviar código" também.';
COMMENT ON COLUMN toada.admin_codigos.codigo_hash IS 'SHA-256 do id com o código: o código só sai uma vez, para o e-mail.';
COMMENT ON COLUMN toada.admin_codigos.criado_em IS 'Quando o código foi gerado. Conta no limite de 5 por hora do seu tipo.';
COMMENT ON COLUMN toada.admin_codigos.vale_ate IS '10 minutos depois de criado.';
COMMENT ON COLUMN toada.admin_codigos.erros IS 'Quantas vezes erraram este código. No 5º, ele deixa de valer; os da senha nova somam também no teto de 20 por dia.';
COMMENT ON COLUMN toada.admin_codigos.usado_em IS 'Quando foi usado, ou quando outro mais novo o substituiu. Usado não vale de novo.';
CREATE INDEX IF NOT EXISTS admin_codigos_para ON toada.admin_codigos (para, criado_em);
CREATE INDEX IF NOT EXISTS admin_codigos_desafio ON toada.admin_codigos (desafio_hash);

CREATE TABLE IF NOT EXISTS toada.admin_lembrancas (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  token_hash    text NOT NULL UNIQUE CHECK (token_hash ~ '^[0-9a-f]{64}$'),
  aparelho      text NOT NULL DEFAULT '' CHECK (length(aparelho) <= 120),
  criada_em     timestamptz NOT NULL DEFAULT now(),
  ultimo_uso_em timestamptz NOT NULL DEFAULT now(),
  esquecida_em  timestamptz
);
COMMENT ON TABLE toada.admin_lembrancas IS 'Os aparelhos lembrados do administrador: entram com a senha, sem o código. Valem 30 dias sem uso e 90 no máximo.';
COMMENT ON COLUMN toada.admin_lembrancas.id IS 'Número da lembrança.';
COMMENT ON COLUMN toada.admin_lembrancas.token_hash IS 'SHA-256 do token que fica no aparelho. O token só sai uma vez, para o aparelho.';
COMMENT ON COLUMN toada.admin_lembrancas.aparelho IS 'O nome do aparelho que o navegador informa (ex.: "Safari no iPad"), para a lista de aparelhos.';
COMMENT ON COLUMN toada.admin_lembrancas.criada_em IS 'Quando o aparelho foi lembrado. Vale até 90 dias depois.';
COMMENT ON COLUMN toada.admin_lembrancas.ultimo_uso_em IS 'A última entrada por este aparelho. Vale até 30 dias depois.';
COMMENT ON COLUMN toada.admin_lembrancas.esquecida_em IS 'Quando foi esquecida ("Esquecer este aparelho", "Sair de todos", a senha nova ou o e-mail trocado).';

CREATE TABLE IF NOT EXISTS toada.admin_sessoes (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  token_hash    text NOT NULL UNIQUE CHECK (token_hash ~ '^[0-9a-f]{64}$'),
  aparelho      text NOT NULL DEFAULT '' CHECK (length(aparelho) <= 120),
  lembranca_id  bigint REFERENCES toada.admin_lembrancas (id) ON DELETE SET NULL,
  criada_em     timestamptz NOT NULL DEFAULT now(),
  ultimo_uso_em timestamptz NOT NULL DEFAULT now(),
  encerrada_em  timestamptz
);
COMMENT ON TABLE toada.admin_sessoes IS 'As sessões do administrador: 8 horas no máximo e 30 minutos sem uso. Saem 30 dias depois de encerradas.';
COMMENT ON COLUMN toada.admin_sessoes.id IS 'Número da sessão.';
COMMENT ON COLUMN toada.admin_sessoes.token_hash IS 'SHA-256 do token da sessão. O token só sai uma vez, para o aparelho.';
COMMENT ON COLUMN toada.admin_sessoes.aparelho IS 'O nome do aparelho que o navegador informa, para a lista de aparelhos.';
COMMENT ON COLUMN toada.admin_sessoes.lembranca_id IS 'O aparelho lembrado por onde a sessão entrou, quando houver.';
COMMENT ON COLUMN toada.admin_sessoes.criada_em IS 'Quando a sessão começou. Vale até 8 horas depois.';
COMMENT ON COLUMN toada.admin_sessoes.ultimo_uso_em IS 'O último pedido com a sessão. Vale até 30 minutos depois.';
COMMENT ON COLUMN toada.admin_sessoes.encerrada_em IS 'Quando foi encerrada ("Sair", "Sair de todos", a senha nova ou o e-mail trocado).';

CREATE TABLE IF NOT EXISTS toada.admin_tentativas (
  id         bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  hash_lugar text NOT NULL CHECK (hash_lugar ~ '^[0-9a-f]{64}$'),
  criado_em  timestamptz NOT NULL DEFAULT now()
);
COMMENT ON TABLE toada.admin_tentativas IS 'As tentativas erradas na entrada do administrador (senha ou código), por lugar, das últimas 24 horas. 5 em 15 minutos bloqueiam o lugar por 15 minutos.';
COMMENT ON COLUMN toada.admin_tentativas.id IS 'Número da tentativa.';
COMMENT ON COLUMN toada.admin_tentativas.hash_lugar IS 'SHA-256 do segredo com a rede do pedido (o mesmo resumo da DEC-129, com outro rótulo). Sem o IP.';
COMMENT ON COLUMN toada.admin_tentativas.criado_em IS 'Quando errou. Sai depois de 24 horas.';
CREATE INDEX IF NOT EXISTS admin_tentativas_lugar ON toada.admin_tentativas (hash_lugar, criado_em);

CREATE TABLE IF NOT EXISTS toada.admin_registro (
  id         bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  em         timestamptz NOT NULL DEFAULT now(),
  evento     text NOT NULL CHECK (evento IN ('email_gravado', 'email_trocado', 'entrou', 'senha_errada', 'codigo_errado',
               'codigo_senha_errado',
               'bloqueado', 'codigo_pedido', 'codigo_nao_saiu', 'senha_criada', 'saiu', 'saiu_de_todos', 'aparelho_esquecido')),
  hash_lugar text CHECK (hash_lugar IS NULL OR hash_lugar ~ '^[0-9a-f]{64}$'),
  aparelho   text NOT NULL DEFAULT '' CHECK (length(aparelho) <= 120),
  detalhe    jsonb NOT NULL DEFAULT '{}'::jsonb
);
COMMENT ON TABLE toada.admin_registro IS 'O registro do administrador (12 meses): cada entrada, tentativa errada, bloqueio, código pedido, senha criada e e-mail trocado. Nunca senha, código, token nem e-mail. As ações das telas entram aqui no PR 14.';
COMMENT ON COLUMN toada.admin_registro.id IS 'Número do registro.';
COMMENT ON COLUMN toada.admin_registro.em IS 'Quando aconteceu. Sai depois de 12 meses.';
COMMENT ON COLUMN toada.admin_registro.evento IS 'O que aconteceu, numa lista fechada.';
COMMENT ON COLUMN toada.admin_registro.hash_lugar IS 'O resumo do lugar do pedido (o mesmo de admin_tentativas), para ver se as tentativas vieram de um lugar só.';
COMMENT ON COLUMN toada.admin_registro.aparelho IS 'O nome do aparelho que o navegador informa, quando há.';
COMMENT ON COLUMN toada.admin_registro.detalhe IS 'O detalhe sem segredo: para quê (entrar ou senha), se lembrou o aparelho, quantas sessões encerrou.';
CREATE INDEX IF NOT EXISTS admin_registro_em ON toada.admin_registro (em);
CREATE INDEX IF NOT EXISTS admin_registro_bloqueio ON toada.admin_registro (hash_lugar, em) WHERE evento = 'bloqueado';
CREATE INDEX IF NOT EXISTS admin_registro_senha_errada ON toada.admin_registro (em) WHERE evento = 'codigo_senha_errado';

-- 2. As peças

-- O resumo do lugar do pedido: a rede (o IPv4 inteiro; no IPv6, os primeiros 64 bits), com o segredo da DEC-129 e o
-- rótulo "admin". IP vazio ou ilegível conta como um lugar só: quem não manda IP não escapa do bloqueio.
CREATE OR REPLACE FUNCTION toada.admin_lugar(p_ip text)
RETURNS text
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_rede  inet;
  v_texto text;
BEGIN
  BEGIN
    v_rede := trim(p_ip)::inet;
    IF family(v_rede) = 6 AND host(v_rede)::inet <<= '::ffff:0:0/96'::inet THEN
      v_rede := '0.0.0.0'::inet + (host(v_rede)::inet - '::ffff:0.0.0.0'::inet);
    END IF;
    v_texto := CASE WHEN family(v_rede) = 6 THEN network(set_masklen(v_rede, 64))::text ELSE host(v_rede) END;
  EXCEPTION WHEN others THEN
    v_texto := 'ilegivel';
  END;
  RETURN toada.hash_hex((SELECT segredo FROM toada.segredo_ip) || ':admin:' || coalesce(v_texto, 'ilegivel'));
END
$fn$;
COMMENT ON FUNCTION toada.admin_lugar(text) IS 'O resumo do lugar de um pedido ao administrador (a rede com o segredo da DEC-129). Sem o IP.';

-- Quantos minutos falta o bloqueio do lugar (0: livre). O 5º erro em 15 minutos grava o bloqueio no registro, e o
-- lugar fica bloqueado até 15 minutos depois dele (o último erro), sem depender de quando foi o primeiro.
CREATE OR REPLACE FUNCTION toada.admin_espera(p_lugar text)
RETURNS integer
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE WHEN max(r.em) IS NULL THEN 0
              ELSE greatest(1, ceil(extract(epoch FROM (max(r.em) + interval '15 minutes' - now())) / 60)::integer) END
    FROM toada.admin_registro r
   WHERE r.evento = 'bloqueado' AND r.hash_lugar = p_lugar AND r.em > now() - interval '15 minutes';
$fn$;
COMMENT ON FUNCTION toada.admin_espera(text) IS 'Os minutos que faltam do bloqueio do lugar (5 erros em 15 minutos; DEC-147). 0: livre.';

-- Anota um erro do lugar e devolve a resposta: quantas tentativas faltam, ou o bloqueio (que vai ao registro).
CREATE OR REPLACE FUNCTION toada.admin_errou(p_lugar text, p_evento text, p_aparelho text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_erros integer;
BEGIN
  INSERT INTO toada.admin_tentativas (hash_lugar) VALUES (p_lugar);
  INSERT INTO toada.admin_registro (evento, hash_lugar, aparelho) VALUES (p_evento, p_lugar, left(coalesce(p_aparelho, ''), 120));
  SELECT count(*) INTO v_erros FROM toada.admin_tentativas WHERE hash_lugar = p_lugar AND criado_em > now() - interval '15 minutes';
  IF v_erros >= 5 THEN
    INSERT INTO toada.admin_registro (evento, hash_lugar, aparelho) VALUES ('bloqueado', p_lugar, left(coalesce(p_aparelho, ''), 120));
    RETURN jsonb_build_object('ok', false, 'motivo', 'bloqueado', 'espera_minutos', 15);
  END IF;
  RETURN jsonb_build_object('ok', false, 'motivo', CASE WHEN p_evento IN ('codigo_errado', 'codigo_senha_errado') THEN 'codigo_nao_confere' ELSE 'nao_confere' END,
                            'restam', 5 - v_erros);
END
$fn$;
COMMENT ON FUNCTION toada.admin_errou(text, text, text) IS 'Anota uma tentativa errada (senha ou código), com o registro, e devolve quantas faltam ou o bloqueio de 15 minutos.';

-- Um token aleatório de 32 bytes, em base64 de endereço (43 caracteres): sessão, lembrança e desafio.
CREATE OR REPLACE FUNCTION toada.admin_token()
RETURNS text
LANGUAGE sql VOLATILE
SET search_path = toada, public
AS $fn$
  SELECT translate(rtrim(encode(decode(toada.aleatorio_hex(32), 'hex'), 'base64'), '='), '+/', '-_');
$fn$;
COMMENT ON FUNCTION toada.admin_token() IS 'Um token aleatório forte de 43 caracteres (sessão, lembrança do aparelho e desafio do administrador).';

-- Gera um código de 6 números para o e-mail, preso ao desafio de quem pediu. Até 5 por hora de cada tipo (a entrada e a
-- senha nova contam à parte: pedir a senha nova não trava a entrada). O anterior do mesmo tipo deixa de valer (vale o
-- último). Devolve { ok, codigo, email } ou { ok false, motivo: 'muitos_pedidos', espera_minutos }.
CREATE OR REPLACE FUNCTION toada.admin_novo_codigo(p_para text, p_desafio_hash text, p_lugar text, p_aparelho text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_codigo text;
  v_id     bigint;
  v_espera integer;
BEGIN
  IF (SELECT count(*) FROM toada.admin_codigos WHERE para = p_para AND criado_em > now() - interval '1 hour') >= 5 THEN
    SELECT greatest(1, ceil(extract(epoch FROM (min(c.criado_em) + interval '1 hour' - now())) / 60)::integer) INTO v_espera
      FROM toada.admin_codigos c WHERE c.para = p_para AND c.criado_em > now() - interval '1 hour';
    RETURN jsonb_build_object('ok', false, 'motivo', 'muitos_pedidos', 'espera_minutos', v_espera);
  END IF;
  UPDATE toada.admin_codigos SET usado_em = now() WHERE para = p_para AND usado_em IS NULL;
  v_codigo := lpad((('x' || toada.aleatorio_hex(4))::bit(32)::bigint % 1000000)::text, 6, '0');
  INSERT INTO toada.admin_codigos (para, desafio_hash, codigo_hash, vale_ate)
  VALUES (p_para, p_desafio_hash, repeat('0', 64), now() + interval '10 minutes')
  RETURNING id INTO v_id;
  UPDATE toada.admin_codigos SET codigo_hash = toada.hash_hex(v_id || ':' || v_codigo) WHERE id = v_id;
  INSERT INTO toada.admin_registro (evento, hash_lugar, aparelho, detalhe)
  VALUES ('codigo_pedido', p_lugar, left(coalesce(p_aparelho, ''), 120), jsonb_build_object('para', p_para));
  RETURN jsonb_build_object('ok', true, 'codigo', v_codigo, 'email', (SELECT email FROM toada.admin_acesso));
END
$fn$;
COMMENT ON FUNCTION toada.admin_novo_codigo(text, text, text, text) IS 'Gera o código de 6 números do administrador, preso a um desafio (10 minutos, vale o último, até 5 por hora de cada tipo; DEC-147). O código e o e-mail só seguem para o envio.';

-- Confere o código do desafio: o último que vale, do tipo pedido e daquele desafio. Errado soma no código (no 5º erro
-- ele cai). O código da senha nova tem também um teto do dia (Q-206): 20 códigos errados da senha nova em 24 horas,
-- contados no registro para qualquer e-mail (o teto não diz se o e-mail é o do administrador), fecham a senha nova até
-- completar o dia (como os 20 erros da DEC-126), contra o chute espalhado por muitos lugares.
-- Devolve 'certo', 'errado' ou 'fechado_dia'; o certo sai marcado como usado.
CREATE OR REPLACE FUNCTION toada.admin_codigo_confere(p_para text, p_desafio text, p_codigo text)
RETURNS text
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_c toada.admin_codigos%ROWTYPE;
BEGIN
  IF p_para = 'senha' AND (SELECT count(*) FROM toada.admin_registro
                            WHERE evento = 'codigo_senha_errado' AND em > now() - interval '24 hours') >= 20 THEN
    RETURN 'fechado_dia';
  END IF;
  IF coalesce(p_desafio, '') !~ '^[A-Za-z0-9_-]{43}$' THEN RETURN 'errado'; END IF;
  SELECT * INTO v_c FROM toada.admin_codigos
   WHERE para = p_para AND desafio_hash = toada.hash_hex(p_desafio) AND usado_em IS NULL AND vale_ate > now() AND erros < 5
   ORDER BY id DESC LIMIT 1 FOR UPDATE;
  IF NOT FOUND THEN RETURN 'errado'; END IF;
  IF coalesce(p_codigo, '') ~ '^[0-9]{6}$' AND v_c.codigo_hash = toada.hash_hex(v_c.id || ':' || p_codigo) THEN
    UPDATE toada.admin_codigos SET usado_em = now() WHERE id = v_c.id;
    RETURN 'certo';
  END IF;
  UPDATE toada.admin_codigos SET erros = erros + 1 WHERE id = v_c.id;
  RETURN 'errado';
END
$fn$;
COMMENT ON FUNCTION toada.admin_codigo_confere(text, text, text) IS 'Confere o código de um desafio (o último que vale) e o marca como usado; o errado soma no código (5 erros e ele cai). A senha nova fecha no dia com 20 erros somados.';

-- Cria a sessão (e, se pedido, a lembrança do aparelho). Os tokens saem uma vez só, para o aparelho.
CREATE OR REPLACE FUNCTION toada.admin_nova_sessao(p_lembranca_id bigint, p_lembrar boolean, p_aparelho text, p_lugar text, p_detalhe jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_token     text := toada.admin_token();
  v_lembranca text;
  v_lid       bigint := p_lembranca_id;
  v_aparelho  text := left(coalesce(p_aparelho, ''), 120);
BEGIN
  IF v_lid IS NULL AND p_lembrar THEN
    v_lembranca := toada.admin_token();
    INSERT INTO toada.admin_lembrancas (token_hash, aparelho) VALUES (toada.hash_hex(v_lembranca), v_aparelho) RETURNING id INTO v_lid;
  END IF;
  INSERT INTO toada.admin_sessoes (token_hash, aparelho, lembranca_id) VALUES (toada.hash_hex(v_token), v_aparelho, v_lid);
  INSERT INTO toada.admin_registro (evento, hash_lugar, aparelho, detalhe)
  VALUES ('entrou', p_lugar, v_aparelho, coalesce(p_detalhe, '{}'::jsonb) || jsonb_build_object('lembrou', v_lembranca IS NOT NULL));
  RETURN jsonb_strip_nulls(jsonb_build_object('ok', true, 'token', v_token, 'lembranca', v_lembranca,
                                              'vale_ate', now() + interval '8 hours'));
END
$fn$;
COMMENT ON FUNCTION toada.admin_nova_sessao(bigint, boolean, text, text, jsonb) IS 'Cria a sessão do administrador (8 horas, 30 minutos sem uso) e, se pedido, a lembrança do aparelho; anota a entrada no registro.';

-- Encerra todas as sessões e esquece todos os aparelhos (senha nova, e-mail trocado, "Sair de todos").
CREATE OR REPLACE FUNCTION toada.admin_encerrar_tudo()
RETURNS integer
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_n integer;
BEGIN
  UPDATE toada.admin_sessoes SET encerrada_em = now() WHERE encerrada_em IS NULL;
  GET DIAGNOSTICS v_n = ROW_COUNT;
  UPDATE toada.admin_lembrancas SET esquecida_em = now() WHERE esquecida_em IS NULL;
  RETURN v_n;
END
$fn$;
COMMENT ON FUNCTION toada.admin_encerrar_tudo() IS 'Encerra todas as sessões e esquece todos os aparelhos do administrador. Devolve quantas sessões encerrou.';

-- 3. O que o workflow 00 chama

-- Grava o e-mail do administrador, que a Action manda do segredo ADMIN_EMAIL (DEC-146). O mesmo e-mail não muda nada;
-- um e-mail novo troca, encerra as sessões, esquece os aparelhos e invalida os códigos (a senha continua). O registro
-- diz só que trocou, nunca o e-mail.
CREATE OR REPLACE FUNCTION toada.admin_definir_email(p_email text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_email text := lower(trim(coalesce(p_email, '')));
  v_antes text;
BEGIN
  IF v_email !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' OR length(v_email) > 254 THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'email_invalido');
  END IF;
  PERFORM pg_advisory_xact_lock(hashtext('toada.admin'));
  SELECT email INTO v_antes FROM toada.admin_acesso;
  IF v_antes = v_email THEN RETURN jsonb_build_object('ok', true, 'mudou', false); END IF;
  IF v_antes IS NULL THEN
    INSERT INTO toada.admin_acesso (email) VALUES (v_email);
    INSERT INTO toada.admin_registro (evento) VALUES ('email_gravado');
  ELSE
    UPDATE toada.admin_acesso SET email = v_email, email_em = now();
    PERFORM toada.admin_encerrar_tudo();
    UPDATE toada.admin_codigos SET usado_em = now() WHERE usado_em IS NULL;
    INSERT INTO toada.admin_registro (evento) VALUES ('email_trocado');
  END IF;
  RETURN jsonb_build_object('ok', true, 'mudou', true);
END
$fn$;
COMMENT ON FUNCTION toada.admin_definir_email(text) IS 'Workflow 00: grava o e-mail do administrador (segredo ADMIN_EMAIL, DEC-146). Trocar encerra as sessões, esquece os aparelhos e invalida os códigos; a senha continua (DEC-147). Devolve só se mudou.';

-- 4. O que o workflow 75 chama

-- Entrar: e-mail e senha. Num aparelho lembrado (o token da lembrança), entra direto; num aparelho novo, gera o desafio
-- (só quem acertou a senha o recebe) e o código da entrada, preso a ele, para o e-mail. Errado (e-mail, senha ou ainda
-- sem senha) dá a mesma resposta: "não confere". O bcrypt roda antes da trava, para uma enxurrada de pedidos não
-- segurar os outros.
-- Devolve { ok, token, lembranca?, vale_ate } ou { ok, passo: 'codigo', desafio, codigo, email } ou { ok false, ... }.
CREATE OR REPLACE FUNCTION toada.admin_entrar(p_email text, p_senha text, p_lembranca text, p_aparelho text, p_ip text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_lugar   text := toada.admin_lugar(p_ip);
  v_espera  integer;
  v_a       toada.admin_acesso%ROWTYPE;
  v_certo   boolean;
  v_lid     bigint;
  v_desafio text;
  v_r       jsonb;
BEGIN
  v_espera := toada.admin_espera(v_lugar);
  IF v_espera > 0 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'bloqueado', 'espera_minutos', v_espera); END IF;

  SELECT * INTO v_a FROM toada.admin_acesso;
  -- O bcrypt roda sempre (com um sal novo quando não há senha): a resposta leva o mesmo tempo nos dois casos.
  v_certo := coalesce(p_senha, '') <> '' AND length(p_senha) <= 200
             AND crypt(p_senha, coalesce(v_a.senha_hash, gen_salt('bf', 12))) = v_a.senha_hash
             AND v_a.email = lower(trim(coalesce(p_email, '')));

  PERFORM pg_advisory_xact_lock(hashtext('toada.admin'));
  v_espera := toada.admin_espera(v_lugar);
  IF v_espera > 0 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'bloqueado', 'espera_minutos', v_espera); END IF;
  IF NOT coalesce(v_certo, false) THEN RETURN toada.admin_errou(v_lugar, 'senha_errada', p_aparelho); END IF;

  -- O aparelho lembrado: até 30 dias sem uso e 90 no máximo.
  IF coalesce(p_lembranca, '') <> '' THEN
    UPDATE toada.admin_lembrancas SET ultimo_uso_em = now()
     WHERE token_hash = toada.hash_hex(p_lembranca) AND esquecida_em IS NULL
       AND ultimo_uso_em > now() - interval '30 days' AND criada_em > now() - interval '90 days'
    RETURNING id INTO v_lid;
    IF v_lid IS NOT NULL THEN
      RETURN toada.admin_nova_sessao(v_lid, false, p_aparelho, v_lugar, jsonb_build_object('por', 'aparelho_lembrado'));
    END IF;
  END IF;

  v_desafio := toada.admin_token();
  v_r := toada.admin_novo_codigo('entrar', toada.hash_hex(v_desafio), v_lugar, p_aparelho);
  IF (v_r->>'ok')::boolean THEN v_r := v_r || jsonb_build_object('passo', 'codigo', 'desafio', v_desafio); END IF;
  RETURN v_r;
END
$fn$;
COMMENT ON FUNCTION toada.admin_entrar(text, text, text, text, text) IS 'Workflow 75 (POST /admin/entrar): confere o e-mail e a senha (bcrypt) dentro do bloqueio do lugar; aparelho lembrado entra direto, aparelho novo recebe o desafio e o código (DEC-146, DEC-147).';

-- O código da entrada (o segundo fator), com o desafio que só quem acertou a senha recebeu. Certo: a sessão e, com
-- "Lembrar este aparelho", a lembrança.
CREATE OR REPLACE FUNCTION toada.admin_conferir_codigo(p_desafio text, p_codigo text, p_lembrar boolean, p_aparelho text, p_ip text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_lugar  text := toada.admin_lugar(p_ip);
  v_espera integer;
BEGIN
  PERFORM pg_advisory_xact_lock(hashtext('toada.admin'));
  v_espera := toada.admin_espera(v_lugar);
  IF v_espera > 0 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'bloqueado', 'espera_minutos', v_espera); END IF;
  IF toada.admin_codigo_confere('entrar', p_desafio, p_codigo) <> 'certo' THEN RETURN toada.admin_errou(v_lugar, 'codigo_errado', p_aparelho); END IF;
  RETURN toada.admin_nova_sessao(NULL, coalesce(p_lembrar, false), p_aparelho, v_lugar, jsonb_build_object('por', 'codigo'));
END
$fn$;
COMMENT ON FUNCTION toada.admin_conferir_codigo(text, text, boolean, text, text) IS 'Workflow 75 (POST /admin/codigo): confere o código do desafio da entrada (10 minutos, uma vez só); o errado conta no bloqueio do lugar. Certo: a sessão e, se pedido, a lembrança.';

-- "Reenviar código" na tela do código: só com o desafio da senha certa, até 30 minutos depois dela (o desafio não se
-- renova) e nunca de antes de uma senha nova. Vencido ou desconhecido: "desafio_vencido", e a tela volta para "Entrar".
CREATE OR REPLACE FUNCTION toada.admin_reenviar(p_desafio text, p_aparelho text, p_ip text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_lugar  text := toada.admin_lugar(p_ip);
  v_espera integer;
  v_hash   text;
BEGIN
  PERFORM pg_advisory_xact_lock(hashtext('toada.admin'));
  v_espera := toada.admin_espera(v_lugar);
  IF v_espera > 0 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'bloqueado', 'espera_minutos', v_espera); END IF;
  IF coalesce(p_desafio, '') !~ '^[A-Za-z0-9_-]{43}$' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'desafio_vencido'); END IF;
  v_hash := toada.hash_hex(p_desafio);
  IF coalesce((SELECT min(criado_em) FROM toada.admin_codigos WHERE para = 'entrar' AND desafio_hash = v_hash), '-infinity')
     < greatest(now() - interval '30 minutes', coalesce((SELECT senha_em FROM toada.admin_acesso), '-infinity')) THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'desafio_vencido');
  END IF;
  RETURN toada.admin_novo_codigo('entrar', v_hash, v_lugar, p_aparelho);
END
$fn$;
COMMENT ON FUNCTION toada.admin_reenviar(text, text, text) IS 'Workflow 75 (POST /admin/reenviar): outro código do mesmo desafio da entrada, até 30 minutos depois da senha certa, até 5 códigos por hora (DEC-147).';

-- "Primeiro acesso ou esqueci a senha": o e-mail. A resposta é sempre um desafio novo, para qualquer e-mail; só o do
-- administrador, dentro do limite, ganha também o código para o e-mail (o workflow responde antes de mandar, sem dizer
-- se mandou). O e-mail errado não conta no bloqueio (não é tentativa de senha).
CREATE OR REPLACE FUNCTION toada.admin_pedir_senha(p_email text, p_aparelho text, p_ip text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_lugar   text := toada.admin_lugar(p_ip);
  v_espera  integer;
  v_desafio text := toada.admin_token();
  v_r       jsonb;
BEGIN
  PERFORM pg_advisory_xact_lock(hashtext('toada.admin'));
  v_espera := toada.admin_espera(v_lugar);
  IF v_espera > 0 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'bloqueado', 'espera_minutos', v_espera); END IF;
  IF EXISTS (SELECT 1 FROM toada.admin_acesso WHERE email = lower(trim(coalesce(p_email, '')))) THEN
    v_r := toada.admin_novo_codigo('senha', toada.hash_hex(v_desafio), v_lugar, p_aparelho);
    IF (v_r->>'ok')::boolean THEN RETURN v_r || jsonb_build_object('desafio', v_desafio); END IF;
  END IF;
  RETURN jsonb_build_object('ok', true, 'desafio', v_desafio);
END
$fn$;
COMMENT ON FUNCTION toada.admin_pedir_senha(text, text, text) IS 'Workflow 75 (POST /admin/senha-pedir): sempre um desafio novo; só o e-mail do administrador, dentro do limite, ganha também o código da senha nova (DEC-146, DEC-147). A resposta não diz se o código saiu.';

-- A senha nova, com o desafio e o código da senha. Certo: grava o bcrypt, encerra as sessões e esquece os aparelhos; a
-- tela volta para "Entrar". A senha tem de 12 a 200 caracteres.
CREATE OR REPLACE FUNCTION toada.admin_criar_senha(p_desafio text, p_codigo text, p_senha text, p_aparelho text, p_ip text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_lugar  text := toada.admin_lugar(p_ip);
  v_espera integer;
  v_n      integer;
  v_c      text;
BEGIN
  IF char_length(coalesce(p_senha, '')) < 12 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'senha_curta'); END IF;
  IF char_length(p_senha) > 200 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'senha_longa'); END IF;
  PERFORM pg_advisory_xact_lock(hashtext('toada.admin'));
  v_espera := toada.admin_espera(v_lugar);
  IF v_espera > 0 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'bloqueado', 'espera_minutos', v_espera); END IF;
  v_c := toada.admin_codigo_confere('senha', p_desafio, p_codigo);
  IF v_c = 'fechado_dia' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'senha_fechada_hoje'); END IF;
  IF v_c <> 'certo' THEN RETURN toada.admin_errou(v_lugar, 'codigo_senha_errado', p_aparelho); END IF;
  -- A senha nova derruba o que a antiga abriu: os códigos pendentes e (pelo senha_em) os desafios da entrada.
  UPDATE toada.admin_codigos SET usado_em = now() WHERE usado_em IS NULL;
  UPDATE toada.admin_acesso SET senha_hash = crypt(p_senha, gen_salt('bf', 12)), senha_em = now();
  v_n := toada.admin_encerrar_tudo();
  INSERT INTO toada.admin_registro (evento, hash_lugar, aparelho, detalhe)
  VALUES ('senha_criada', v_lugar, left(coalesce(p_aparelho, ''), 120), jsonb_build_object('sessoes_encerradas', v_n));
  RETURN jsonb_build_object('ok', true);
END
$fn$;
COMMENT ON FUNCTION toada.admin_criar_senha(text, text, text, text, text) IS 'Workflow 75 (POST /admin/senha): confere o desafio e o código da senha e grava a senha nova (bcrypt, 12 a 200 caracteres); encerra as sessões e esquece os aparelhos (DEC-146, DEC-147). 20 erros do dia fecham a senha nova até completar o dia.';

-- O e-mail com o código não saiu (o Resend recusou ou não respondeu): o código daquele desafio cai e não conta no
-- limite da hora; a falha vai para o workflow 01 pelo próprio 75.
CREATE OR REPLACE FUNCTION toada.admin_codigo_nao_saiu(p_desafio text)
RETURNS integer
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_n integer;
BEGIN
  IF coalesce(p_desafio, '') !~ '^[A-Za-z0-9_-]{43}$' THEN RETURN 0; END IF;
  DELETE FROM toada.admin_codigos WHERE id = (SELECT max(id) FROM toada.admin_codigos WHERE desafio_hash = toada.hash_hex(p_desafio));
  GET DIAGNOSTICS v_n = ROW_COUNT;
  IF v_n > 0 THEN INSERT INTO toada.admin_registro (evento) VALUES ('codigo_nao_saiu'); END IF;
  RETURN v_n;
END
$fn$;
COMMENT ON FUNCTION toada.admin_codigo_nao_saiu(text) IS 'Workflow 75: o código cujo e-mail não saiu cai e não conta no limite da hora.';

-- O porteiro do administrador: a sessão vale 8 horas e 30 minutos sem uso. Cada pedido renova o "sem uso".
CREATE OR REPLACE FUNCTION toada.admin_porteiro(p_token text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_id bigint;
BEGIN
  IF coalesce(p_token, '') !~ '^[A-Za-z0-9_-]{43}$' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_sessao'); END IF;
  UPDATE toada.admin_sessoes SET ultimo_uso_em = now()
   WHERE token_hash = toada.hash_hex(p_token) AND encerrada_em IS NULL
     AND criada_em > now() - interval '8 hours' AND ultimo_uso_em > now() - interval '30 minutes'
  RETURNING id INTO v_id;
  IF v_id IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_sessao'); END IF;
  RETURN jsonb_build_object('ok', true, 'sessao_id', v_id);
END
$fn$;
COMMENT ON FUNCTION toada.admin_porteiro(text) IS 'Workflows 75 a 78: confere a sessão do administrador (8 horas, 30 minutos sem uso) e renova o uso. Devolve só o número da sessão.';

-- Sair: esta sessão, ou todas e todos os aparelhos ("Sair de todos"). Com o token da lembrança, esquece também este
-- aparelho ("Esquecer este aparelho").
CREATE OR REPLACE FUNCTION toada.admin_sair(p_token text, p_todos boolean, p_lembranca text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_n         integer := 0;
  v_esqueceu  boolean := false;
  v_aparelho  text;
BEGIN
  IF coalesce(p_todos, false) THEN
    IF NOT (toada.admin_porteiro(p_token)->>'ok')::boolean THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_sessao'); END IF;
    v_n := toada.admin_encerrar_tudo();
    INSERT INTO toada.admin_registro (evento, detalhe) VALUES ('saiu_de_todos', jsonb_build_object('sessoes_encerradas', v_n));
    RETURN jsonb_build_object('ok', true, 'encerradas', v_n);
  END IF;
  IF coalesce(p_token, '') ~ '^[A-Za-z0-9_-]{43}$' THEN
    UPDATE toada.admin_sessoes SET encerrada_em = now()
     WHERE token_hash = toada.hash_hex(p_token) AND encerrada_em IS NULL
    RETURNING aparelho INTO v_aparelho;
    GET DIAGNOSTICS v_n = ROW_COUNT;
    IF v_n > 0 THEN INSERT INTO toada.admin_registro (evento, aparelho) VALUES ('saiu', v_aparelho); END IF;
  END IF;
  IF coalesce(p_lembranca, '') ~ '^[A-Za-z0-9_-]{43}$' THEN
    UPDATE toada.admin_lembrancas SET esquecida_em = now()
     WHERE token_hash = toada.hash_hex(p_lembranca) AND esquecida_em IS NULL
    RETURNING aparelho INTO v_aparelho;
    v_esqueceu := FOUND;
    IF v_esqueceu THEN INSERT INTO toada.admin_registro (evento, aparelho) VALUES ('aparelho_esquecido', v_aparelho); END IF;
  END IF;
  RETURN jsonb_build_object('ok', true, 'encerradas', v_n, 'esqueceu', v_esqueceu);
END
$fn$;
COMMENT ON FUNCTION toada.admin_sair(text, boolean, text) IS 'Workflow 75 (POST /admin/sair): encerra a sessão, ou todas com os aparelhos ("Sair de todos", só com sessão válida); com o token da lembrança, esquece o aparelho.';

-- 5. A limpeza diária (workflow 02): mantém tudo o que o 012 pôs nela e apaga também o que é do administrador.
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

  PERFORM toada.marcar_rodada(2::smallint);
  RETURN jsonb_build_object('apagados', jsonb_build_object('codigos', v_codigos, 'sessoes', v_sessoes, 'contas', v_contas, 'responsaveis', v_resp,
                                                           'tentativas_ip', v_ip, 'sem_responsavel', v_90, 'tempo_uso', v_tempo,
                                                           'administrador', v_admin),
                            'vinculos_aos_18', v_18);
END
$fn$;
COMMENT ON FUNCTION toada.limpeza_diaria() IS 'Workflow 02: a limpeza diária. Códigos de entrada depois de 1 dia, sessões encerradas ou vencidas depois de 30 dias, as contas excluídas depois dos 7 dias, o vínculo de quem fez 18 (DEC-137), as contas 90 dias sem responsável (DEC-140), o responsável sem vínculo vivo (DEC-030, DEC-125), o tempo de uso depois de 14 dias (DEC-145), as tentativas por rede depois de 24 horas (DEC-129) e o que é do administrador (DEC-147). Devolve só contagens.';

REVOKE ALL ON TABLE toada.admin_acesso, toada.admin_codigos, toada.admin_lembrancas, toada.admin_sessoes,
  toada.admin_tentativas, toada.admin_registro FROM PUBLIC;
REVOKE ALL ON FUNCTION toada.admin_lugar(text), toada.admin_espera(text), toada.admin_errou(text, text, text),
  toada.admin_token(), toada.admin_novo_codigo(text, text, text, text), toada.admin_codigo_confere(text, text, text),
  toada.admin_codigo_nao_saiu(text),
  toada.admin_nova_sessao(bigint, boolean, text, text, jsonb), toada.admin_encerrar_tudo(),
  toada.admin_definir_email(text), toada.admin_entrar(text, text, text, text, text),
  toada.admin_conferir_codigo(text, text, boolean, text, text), toada.admin_reenviar(text, text, text),
  toada.admin_pedir_senha(text, text, text), toada.admin_criar_senha(text, text, text, text, text),
  toada.admin_porteiro(text), toada.admin_sair(text, boolean, text), toada.limpeza_diaria() FROM PUBLIC;
