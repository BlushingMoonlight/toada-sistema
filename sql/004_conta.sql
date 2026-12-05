-- 004_conta.sql — A conta: as pessoas, os responsáveis, as sessões, os códigos de entrada, os consentimentos e as exclusões.
--
-- O que é: as 8 tabelas do grupo "Conta" de docs/fluxo/arquitetura.md, o porteiro de verdade (confere o hash do token
--   na tabela das sessões) e a limpeza de todo dia com as regras da conta (DEC-106, DEC-125).
-- Quem usa: o workflow 03 (toada.porteiro), o 02 (toada.limpeza_diaria) e, a partir do PR 4 da entrega 1, os
--   workflows 10 a 15 (entrar, começo, consentimentos, meus dados, excluir, responsável), que chamam as funções deles.
-- Pode rodar de novo: sim. Tudo é IF NOT EXISTS ou CREATE OR REPLACE.
-- Esquema: toada. Dono: toada_n8n. Dado pessoal: e-mail, nome e data de nascimento (comum); os consentimentos dizem o
--   que a pessoa autorizou. O dado de saúde entra nos grupos seguintes, sempre com a pessoa_id e em cascata.
-- Datas e idade no fuso de Brasília (America/Sao_Paulo), qualquer que seja o fuso do servidor (DEC-123).
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. As pessoas (quem usa o app; de 14 anos em diante, DEC-012)
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.pessoas (
  id              uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
  email           text        NOT NULL UNIQUE CHECK (email = lower(email) AND email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' AND length(email) <= 254),
  nome            text        CHECK (length(nome) BETWEEN 1 AND 60),
  data_nascimento date        NOT NULL,
  estado          text        NOT NULL DEFAULT 'ativa' CHECK (estado IN ('ativa', 'aguardando_responsavel', 'excluindo')),
  criada_em       timestamptz NOT NULL DEFAULT now(),
  atualizada_em   timestamptz NOT NULL DEFAULT now()
);
COMMENT ON TABLE  toada.pessoas IS 'Quem usa o app. Criada pelo workflow 10 quando o código do e-mail confere (entrada.md, passo 16). O resto do perfil entra nos grupos seguintes, com a pessoa_id.';
COMMENT ON COLUMN toada.pessoas.id IS 'O código interno da pessoa; nunca aparece na tela nem em log.';
COMMENT ON COLUMN toada.pessoas.email IS 'O e-mail da conta, em minúsculas: entrar e avisos.';
COMMENT ON COLUMN toada.pessoas.nome IS 'Como a pessoa quer ser chamada (passo 4 do começo).';
COMMENT ON COLUMN toada.pessoas.data_nascimento IS 'Para a idade e a faixa (toada.faixa_etaria): 14 a 17 ou 18 ou mais. Abaixo de 14 a conta não existe (DEC-012).';
COMMENT ON COLUMN toada.pessoas.estado IS 'ativa; aguardando_responsavel (14 a 17 até o responsável confirmar, DEC-035); excluindo (pediu para excluir: bloqueada, apagada depois dos 7 dias, DEC-030).';
COMMENT ON COLUMN toada.pessoas.criada_em IS 'Quando a conta foi criada.';
COMMENT ON COLUMN toada.pessoas.atualizada_em IS 'A última mudança nesta linha (cada função que muda a pessoa grava o valor).';

-- A faixa que muda as regras do app, calculada da data de nascimento no dia de hoje em Brasília (dados.md, faixa_etaria).
CREATE OR REPLACE FUNCTION toada.faixa_etaria(p_nascimento date)
RETURNS text
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  -- Os anos completos (comparar o intervalo com '18 years' erraria: o Postgres conta o mês como 30 dias).
  SELECT CASE
    WHEN p_nascimento IS NULL THEN NULL
    WHEN date_part('year', age((now() AT TIME ZONE 'America/Sao_Paulo')::date, p_nascimento)) >= 18 THEN '18+'
    WHEN date_part('year', age((now() AT TIME ZONE 'America/Sao_Paulo')::date, p_nascimento)) >= 14 THEN '14-17'
    ELSE 'menos_de_14'
  END;
$fn$;
COMMENT ON FUNCTION toada.faixa_etaria(date) IS 'A faixa no dia de hoje, no fuso de Brasília: 18+, 14-17 ou menos_de_14 (o app não segue, DEC-012).';

-- ---------------------------------------------------------------------------------------------------------------
-- 2. Os responsáveis e o vínculo com o adolescente (14 a 17, DEC-012, DEC-035)
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.responsaveis (
  id        uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
  email     text        NOT NULL UNIQUE CHECK (email = lower(email) AND email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' AND length(email) <= 254),
  nome      text        CHECK (length(nome) BETWEEN 1 AND 60),
  criado_em timestamptz NOT NULL DEFAULT now()
);
COMMENT ON TABLE  toada.responsaveis IS 'A conta do responsável legal, criada quando ele confirma o convite (R1). Entra pelo código no e-mail e vê a área do responsável.';
COMMENT ON COLUMN toada.responsaveis.id IS 'O código interno do responsável.';
COMMENT ON COLUMN toada.responsaveis.email IS 'O e-mail do responsável, em minúsculas.';
COMMENT ON COLUMN toada.responsaveis.nome IS 'Como o responsável quer ser chamado.';
COMMENT ON COLUMN toada.responsaveis.criado_em IS 'Quando confirmou o primeiro vínculo.';

CREATE TABLE IF NOT EXISTS toada.vinculos (
  id               uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
  adolescente_id   uuid        NOT NULL REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  email_convidado  text        NOT NULL CHECK (email_convidado = lower(email_convidado) AND email_convidado ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' AND length(email_convidado) <= 254),
  responsavel_id   uuid        REFERENCES toada.responsaveis (id) ON DELETE SET NULL,
  estado           text        NOT NULL DEFAULT 'convidado' CHECK (estado IN ('convidado', 'confirmado', 'recusado', 'encerrado')),
  configuracoes    jsonb       NOT NULL DEFAULT '{}'::jsonb,
  convidado_em     timestamptz NOT NULL DEFAULT now(),
  confirmado_em    timestamptz,
  encerrado_em     timestamptz,
  CHECK (estado <> 'confirmado' OR (responsavel_id IS NOT NULL AND confirmado_em IS NOT NULL))
);
CREATE UNIQUE INDEX IF NOT EXISTS vinculos_um_vivo ON toada.vinculos (adolescente_id) WHERE estado IN ('convidado', 'confirmado');
CREATE INDEX IF NOT EXISTS vinculos_responsavel ON toada.vinculos (responsavel_id);
COMMENT ON TABLE  toada.vinculos IS 'O vínculo do adolescente (14 a 17) com o responsável: um vivo por adolescente. Até confirmar, a conversa, as fotos e os avisos ficam fechados (DEC-035).';
COMMENT ON COLUMN toada.vinculos.id IS 'O código interno do vínculo.';
COMMENT ON COLUMN toada.vinculos.adolescente_id IS 'A conta do adolescente.';
COMMENT ON COLUMN toada.vinculos.email_convidado IS 'O e-mail para onde foi o convite (passo 17 do começo; "Trocar e-mail" em V12).';
COMMENT ON COLUMN toada.vinculos.responsavel_id IS 'A conta do responsável, quando ele confirma.';
COMMENT ON COLUMN toada.vinculos.estado IS 'convidado, confirmado, recusado ou encerrado (aos 18, ou quando o adolescente ou o responsável sai).';
COMMENT ON COLUMN toada.vinculos.configuracoes IS 'O que o responsável controla (avisos, tempo de uso e o resto da área do responsável), como o workflow 15 grava.';
COMMENT ON COLUMN toada.vinculos.convidado_em IS 'Quando o convite saiu (ou saiu de novo).';
COMMENT ON COLUMN toada.vinculos.confirmado_em IS 'Quando o responsável confirmou.';
COMMENT ON COLUMN toada.vinculos.encerrado_em IS 'Quando o vínculo acabou.';

-- O responsável que sai (exclui a própria conta) encerra os vínculos antes: o adolescente de 14 a 17 volta a esperar um
-- responsável (as travas da DEC-035 voltam), e o vínculo encerrado fica sem o responsavel_id.
CREATE OR REPLACE FUNCTION toada.responsavel_saindo()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
BEGIN
  UPDATE toada.pessoas p SET estado = 'aguardando_responsavel', atualizada_em = now()
    FROM toada.vinculos v
   WHERE v.responsavel_id = OLD.id AND v.estado = 'confirmado' AND p.id = v.adolescente_id
     AND p.estado = 'ativa' AND toada.faixa_etaria(p.data_nascimento) = '14-17';
  UPDATE toada.vinculos SET estado = 'encerrado', encerrado_em = now()
   WHERE responsavel_id = OLD.id AND estado IN ('convidado', 'confirmado');
  RETURN OLD;
END
$fn$;
COMMENT ON FUNCTION toada.responsavel_saindo() IS 'Antes de apagar um responsável: encerra os vínculos vivos dele e devolve o adolescente de 14 a 17 ao estado aguardando_responsavel (DEC-035, DEC-125).';
DROP TRIGGER IF EXISTS responsavel_saindo ON toada.responsaveis;
CREATE TRIGGER responsavel_saindo BEFORE DELETE ON toada.responsaveis
  FOR EACH ROW EXECUTE FUNCTION toada.responsavel_saindo();

CREATE TABLE IF NOT EXISTS toada.afericoes_idade (
  id         uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
  vinculo_id uuid        NOT NULL REFERENCES toada.vinculos (id) ON DELETE CASCADE,
  metodo     text        NOT NULL CHECK (length(metodo) BETWEEN 1 AND 60),
  resultado  text        NOT NULL CHECK (resultado IN ('pendente', 'confere', 'nao_confere')),
  feita_em   timestamptz NOT NULL DEFAULT now()
);
COMMENT ON TABLE  toada.afericoes_idade IS 'A conferência da idade feita com o responsável (DEC-012): o método e o resultado, nunca o documento. O método ainda está em aberto (Q-064).';
COMMENT ON COLUMN toada.afericoes_idade.id IS 'O código interno da conferência.';
COMMENT ON COLUMN toada.afericoes_idade.vinculo_id IS 'O vínculo conferido.';
COMMENT ON COLUMN toada.afericoes_idade.metodo IS 'Como foi conferida (o nome do método, Q-064).';
COMMENT ON COLUMN toada.afericoes_idade.resultado IS 'pendente, confere ou nao_confere.';
COMMENT ON COLUMN toada.afericoes_idade.feita_em IS 'Quando foi feita.';

-- ---------------------------------------------------------------------------------------------------------------
-- 3. Os códigos de entrada e as sessões (arquitetura.md: código de 6 dígitos no e-mail; só o hash do token no banco)
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.codigos_entrada (
  id          uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
  email       text        NOT NULL CHECK (email = lower(email) AND length(email) <= 254),
  para        text        NOT NULL CHECK (para IN ('pessoa', 'responsavel')),
  hash_codigo text        NOT NULL CHECK (hash_codigo ~ '^[0-9a-f]{64}$'),
  criado_em   timestamptz NOT NULL DEFAULT now(),
  vale_ate    timestamptz NOT NULL,
  tentativas  smallint    NOT NULL DEFAULT 0 CHECK (tentativas BETWEEN 0 AND 5),
  usado_em    timestamptz
);
CREATE INDEX IF NOT EXISTS codigos_entrada_email ON toada.codigos_entrada (email, para, criado_em DESC);
COMMENT ON TABLE  toada.codigos_entrada IS 'Os códigos de 6 dígitos mandados ao e-mail (workflow 10 e, para o responsável, 15). Vale 10 minutos e uma vez só; 5 erros vencem o código (DEC-125). Só o hash fica aqui; a limpeza apaga depois de 1 dia.';
COMMENT ON COLUMN toada.codigos_entrada.id IS 'O código interno do pedido.';
COMMENT ON COLUMN toada.codigos_entrada.email IS 'Para onde foi o código, em minúsculas.';
COMMENT ON COLUMN toada.codigos_entrada.para IS 'pessoa (entrar no app) ou responsavel (confirmar o convite e entrar na área do responsável).';
COMMENT ON COLUMN toada.codigos_entrada.hash_codigo IS 'O SHA-256 do e-mail com o código; o código em si nunca fica guardado.';
COMMENT ON COLUMN toada.codigos_entrada.criado_em IS 'Quando foi mandado.';
COMMENT ON COLUMN toada.codigos_entrada.vale_ate IS 'Até quando vale (10 minutos depois de mandado).';
COMMENT ON COLUMN toada.codigos_entrada.tentativas IS 'Quantas vezes erraram este código; no 5º erro ele vence.';
COMMENT ON COLUMN toada.codigos_entrada.usado_em IS 'Quando foi usado (vale uma vez só).';

CREATE TABLE IF NOT EXISTS toada.sessoes (
  id             uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
  pessoa_id      uuid        REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  responsavel_id uuid        REFERENCES toada.responsaveis (id) ON DELETE CASCADE,
  hash_token     text        NOT NULL UNIQUE CHECK (hash_token ~ '^[0-9a-f]{64}$'),
  aparelho       text        CHECK (length(aparelho) <= 120),
  criada_em      timestamptz NOT NULL DEFAULT now(),
  ultimo_uso_em  timestamptz NOT NULL DEFAULT now(),
  vale_ate       timestamptz NOT NULL,
  encerrada_em   timestamptz,
  CHECK ((pessoa_id IS NULL) <> (responsavel_id IS NULL))
);
CREATE INDEX IF NOT EXISTS sessoes_pessoa ON toada.sessoes (pessoa_id) WHERE pessoa_id IS NOT NULL;
CREATE INDEX IF NOT EXISTS sessoes_responsavel ON toada.sessoes (responsavel_id) WHERE responsavel_id IS NOT NULL;
COMMENT ON TABLE  toada.sessoes IS 'As sessões do app e da área do responsável. O app guarda o token; aqui fica só o SHA-256 dele. Acaba com 90 dias sem uso ou 365 dias depois de criada (DEC-125); "Sessão acabou" pede para entrar de novo (voz.md).';
COMMENT ON COLUMN toada.sessoes.id IS 'O código interno da sessão.';
COMMENT ON COLUMN toada.sessoes.pessoa_id IS 'A pessoa (sessão do app); vazio na sessão do responsável.';
COMMENT ON COLUMN toada.sessoes.responsavel_id IS 'O responsável (área do responsável); vazio na sessão do app.';
COMMENT ON COLUMN toada.sessoes.hash_token IS 'O SHA-256 do token que o app guarda; o token em si nunca fica guardado.';
COMMENT ON COLUMN toada.sessoes.aparelho IS 'Um nome curto do aparelho (ex.: iPhone, Safari), para a lista de aparelhos.';
COMMENT ON COLUMN toada.sessoes.criada_em IS 'Quando a pessoa entrou.';
COMMENT ON COLUMN toada.sessoes.ultimo_uso_em IS 'O último pedido do app com esta sessão (anotado de hora em hora, no máximo).';
COMMENT ON COLUMN toada.sessoes.vale_ate IS 'O fim da sessão, qualquer que seja o uso (365 dias depois de criada).';
COMMENT ON COLUMN toada.sessoes.encerrada_em IS 'Quando foi encerrada (sair, sair de todos, excluir a conta).';

-- ---------------------------------------------------------------------------------------------------------------
-- 4. Os consentimentos (um registro por vez que a pessoa dá ou retira, com a versão do texto)
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.consentimentos (
  id            uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
  pessoa_id     uuid        NOT NULL REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  tipo          text        NOT NULL CHECK (tipo IN ('saude', 'avisos', 'fotos', 'integracao', 'bioimpedancia_ia', 'exames', 'relogio_polar', 'relogio_zepp')),
  dado          boolean     NOT NULL,
  versao_texto  text        NOT NULL CHECK (length(versao_texto) BETWEEN 1 AND 40),
  por           text        NOT NULL DEFAULT 'pessoa' CHECK (por IN ('pessoa', 'responsavel')),
  responsavel_id uuid       REFERENCES toada.responsaveis (id) ON DELETE SET NULL,
  registrado_em timestamptz NOT NULL DEFAULT now(),
  CHECK (por = 'responsavel' OR responsavel_id IS NULL)
);
CREATE INDEX IF NOT EXISTS consentimentos_pessoa ON toada.consentimentos (pessoa_id, tipo, registrado_em DESC);
COMMENT ON TABLE  toada.consentimentos IS 'Cada vez que um consentimento foi dado ou retirado (dados.md, consentimentos), sem apagar os anteriores. O que vale é o último de cada tipo (toada.consentimentos_atuais).';
COMMENT ON COLUMN toada.consentimentos.id IS 'O código interno do registro.';
COMMENT ON COLUMN toada.consentimentos.pessoa_id IS 'A pessoa.';
COMMENT ON COLUMN toada.consentimentos.tipo IS 'saude, avisos, fotos, integracao, bioimpedancia_ia, exames, relogio_polar ou relogio_zepp.';
COMMENT ON COLUMN toada.consentimentos.dado IS 'true: deu; false: retirou.';
COMMENT ON COLUMN toada.consentimentos.versao_texto IS 'A versão do texto que a pessoa leu.';
COMMENT ON COLUMN toada.consentimentos.por IS 'Quem deu ou retirou: a pessoa, ou o responsável (14 a 17, DEC-035).';
COMMENT ON COLUMN toada.consentimentos.responsavel_id IS 'Qual responsável deu ou retirou (vazio quando foi a pessoa, ou depois que o responsável saiu).';
COMMENT ON COLUMN toada.consentimentos.registrado_em IS 'Quando.';

CREATE OR REPLACE VIEW toada.consentimentos_atuais AS
  SELECT DISTINCT ON (c.pessoa_id, c.tipo) c.pessoa_id, c.tipo, c.dado, c.versao_texto, c.por, c.registrado_em
    FROM toada.consentimentos c
   ORDER BY c.pessoa_id, c.tipo, c.registrado_em DESC, c.id;
COMMENT ON VIEW toada.consentimentos_atuais IS 'O consentimento que vale agora: o último registro de cada tipo, por pessoa.';

-- ---------------------------------------------------------------------------------------------------------------
-- 5. As exclusões (fica só o registro do pedido, sem dado de saúde; arquitetura.md, "Segurança e LGPD")
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.exclusoes (
  id          uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
  pessoa_id   uuid        NOT NULL,
  pedida_por  text        NOT NULL CHECK (pedida_por IN ('pessoa', 'responsavel', 'administrador')),
  pedida_em   timestamptz NOT NULL DEFAULT now(),
  apagar_em   timestamptz NOT NULL,
  desfeita_em timestamptz,
  apagada_em  timestamptz,
  CHECK (desfeita_em IS NULL OR apagada_em IS NULL)
);
CREATE UNIQUE INDEX IF NOT EXISTS exclusoes_uma_viva ON toada.exclusoes (pessoa_id) WHERE desfeita_em IS NULL AND apagada_em IS NULL;
CREATE INDEX IF NOT EXISTS exclusoes_a_apagar ON toada.exclusoes (apagar_em) WHERE desfeita_em IS NULL AND apagada_em IS NULL;
COMMENT ON TABLE  toada.exclusoes IS 'Os pedidos de exclusão da conta (workflow 14). A conta fica bloqueada; depois dos 7 dias para desfazer, a limpeza apaga a pessoa e tudo o que é dela (DEC-030). Fica só esta linha, sem e-mail nem dado de saúde.';
COMMENT ON COLUMN toada.exclusoes.id IS 'O código interno do pedido.';
COMMENT ON COLUMN toada.exclusoes.pessoa_id IS 'O código interno da pessoa (sem ligação: depois de apagada, ele não identifica ninguém).';
COMMENT ON COLUMN toada.exclusoes.pedida_por IS 'Quem pediu: a pessoa, o responsável (14 a 17, DEC-035) ou o administrador, a pedido da pessoa.';
COMMENT ON COLUMN toada.exclusoes.pedida_em IS 'Quando foi pedida.';
COMMENT ON COLUMN toada.exclusoes.apagar_em IS 'Quando a limpeza apaga (7 dias depois do pedido).';
COMMENT ON COLUMN toada.exclusoes.desfeita_em IS 'Quando a pessoa desfez, dentro dos 7 dias.';
COMMENT ON COLUMN toada.exclusoes.apagada_em IS 'Quando a limpeza apagou a conta.';

-- ---------------------------------------------------------------------------------------------------------------
-- 6. O porteiro (workflow 03): o token do app vira a pessoa ou o responsável, ou a recusa
-- ---------------------------------------------------------------------------------------------------------------
-- Troca a do 001, que recusava tudo. Devolve ok, quem (pessoa ou responsavel), o id, a faixa e o estado da conta, ou
-- ok false e o motivo (sem_sessao, sessao_vencida, conta_excluindo, menos_de_14, sem_vinculo). Anota o uso de hora em hora no máximo.
CREATE OR REPLACE FUNCTION toada.porteiro(p_token text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_s record;
  v_p record;
BEGIN
  IF p_token IS NULL OR p_token !~ '^[A-Za-z0-9_-]{43,128}$' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sem_sessao');
  END IF;
  SELECT s.id, s.pessoa_id, s.responsavel_id, s.ultimo_uso_em, s.vale_ate, s.encerrada_em INTO v_s
    FROM toada.sessoes s WHERE s.hash_token = encode(sha256(convert_to(p_token, 'UTF8')), 'hex');
  IF NOT FOUND OR v_s.encerrada_em IS NOT NULL THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sem_sessao');
  END IF;
  IF v_s.vale_ate <= now() OR v_s.ultimo_uso_em <= now() - interval '90 days' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sessao_vencida');
  END IF;
  IF v_s.ultimo_uso_em < now() - interval '1 hour' THEN
    UPDATE toada.sessoes SET ultimo_uso_em = now() WHERE id = v_s.id;
  END IF;

  IF v_s.responsavel_id IS NOT NULL THEN
    -- O responsável só entra enquanto tem um vínculo vivo (convidado ou confirmado).
    IF NOT EXISTS (SELECT 1 FROM toada.vinculos v WHERE v.responsavel_id = v_s.responsavel_id
                    AND v.estado IN ('convidado', 'confirmado')) THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'sem_vinculo');
    END IF;
    RETURN jsonb_build_object('ok', true, 'quem', 'responsavel', 'responsavel_id', v_s.responsavel_id);
  END IF;

  SELECT p.estado, toada.faixa_etaria(p.data_nascimento) AS faixa INTO v_p FROM toada.pessoas p WHERE p.id = v_s.pessoa_id;
  IF v_p.estado = 'excluindo' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'conta_excluindo');
  END IF;
  IF v_p.faixa = 'menos_de_14' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'menos_de_14');
  END IF;
  RETURN jsonb_build_object('ok', true, 'quem', 'pessoa', 'pessoa_id', v_s.pessoa_id, 'faixa_etaria', v_p.faixa,
                            'estado', v_p.estado);
END
$fn$;
COMMENT ON FUNCTION toada.porteiro(text) IS 'Workflow 03: confere o SHA-256 do token na tabela sessoes (90 dias sem uso, 365 no máximo, DEC-125) e devolve a pessoa ou o responsável, com a faixa e o estado, ou a recusa.';

-- ---------------------------------------------------------------------------------------------------------------
-- 7. A limpeza de todo dia (workflow 02), agora com as regras da conta (DEC-030, DEC-106)
-- ---------------------------------------------------------------------------------------------------------------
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

  PERFORM toada.marcar_rodada(2::smallint);
  RETURN jsonb_build_object('apagados', jsonb_build_object('codigos', v_codigos, 'sessoes', v_sessoes, 'contas', v_contas, 'responsaveis', v_resp));
END
$fn$;
COMMENT ON FUNCTION toada.limpeza_diaria() IS 'Workflow 02: a limpeza diária. Códigos de entrada depois de 1 dia, sessões encerradas ou vencidas depois de 30 dias, as contas excluídas depois dos 7 dias e o responsável sem vínculo vivo (DEC-030, DEC-125). Devolve só contagens.';

-- ---------------------------------------------------------------------------------------------------------------
-- 8. Ninguém de fora: o app só chega ao banco pelo n8n (DEC-098)
-- ---------------------------------------------------------------------------------------------------------------
REVOKE ALL ON toada.pessoas, toada.responsaveis, toada.vinculos, toada.afericoes_idade, toada.codigos_entrada,
              toada.sessoes, toada.consentimentos, toada.consentimentos_atuais, toada.exclusoes FROM PUBLIC;
REVOKE ALL ON FUNCTION toada.faixa_etaria(date), toada.responsavel_saindo(), toada.porteiro(text), toada.limpeza_diaria() FROM PUBLIC;
