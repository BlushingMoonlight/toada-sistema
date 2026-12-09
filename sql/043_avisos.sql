-- 043_avisos.sql — Os avisos no aparelho (Web Push), com a regra no banco (DEC-212).
--
-- O que é: as inscrições de Web Push de cada aparelho (inscricoes_push), as preferências dos avisos de V8
--   (preferencias_avisos), o registro dos avisos mandados (avisos_enviados) e a chave VAPID do servidor (vapid); as
--   funções que o workflow 52 (a inscrição e V8), o 50 (a agenda, a cada 15 minutos) e o 51 (o envio) chamam; os
--   meus dados com os avisos; e as inscrições que saem com o "Sair de todos os aparelhos" (a toada.sair de novo) e com
--   o consentimento avisos retirado (um gatilho).
-- Quem usa: os workflows 50, 51 e 52, o 13 (meus dados) e o 10 (sair). O teste é o testes/sql/avisos.sql.
-- Pode rodar de novo: sim. CREATE TABLE IF NOT EXISTS, CREATE OR REPLACE, a chave VAPID só é sorteada uma vez
--   (ON CONFLICT DO NOTHING) e a troca dos meus dados só renomeia a função anterior na primeira vez.
-- Esquema: toada. Dono: toada_n8n. Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.
-- O que a entrega 1 manda (DEC-212): o aviso "Avisos ligados" ao ligar (a confirmação, que testa o caminho inteiro) e
--   a água baixa no começo da tarde. O lembrete de treino espera o horário do treino (V5, dias_horarios_treino), que o
--   banco ainda não tem; o bom dia, o resumo da semana, a pergunta do dia e quem some, os PRs deles.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. A chave VAPID do servidor (uma só, sorteada aqui; DEC-212, como a RXSync faz desde o sql/082 dela)
-- ---------------------------------------------------------------------------------------------------------------
-- O Code node do n8n não lê credencial: a chave privada fica nesta tabela, que só a toada.vapid_chave lê (para o
-- workflow 51, que assina o pedido a cada serviço de push). A pública é calculada pelo 51 na primeira rodada e gravada
-- pela toada.vapid_publica_gravar; o app a recebe do 52 para inscrever o aparelho. Nunca vai aos meus dados, a log nem
-- ao repositório.
CREATE TABLE IF NOT EXISTS toada.vapid (
  id         smallint    PRIMARY KEY DEFAULT 1 CHECK (id = 1),
  privada    text        NOT NULL CHECK (privada ~ '^[0-9a-f]{64}$'),
  publica    text        CHECK (publica ~ '^[A-Za-z0-9_-]{87}$'),
  criada_em  timestamptz NOT NULL DEFAULT now()
);
COMMENT ON TABLE  toada.vapid IS 'A chave VAPID do Web Push do Toada (uma linha). Só a toada.vapid_chave lê; nunca sai do servidor (DEC-212).';
COMMENT ON COLUMN toada.vapid.id IS 'Sempre 1: uma chave só.';
COMMENT ON COLUMN toada.vapid.privada IS 'A chave privada P-256, 32 bytes em hex, sorteada pelo pgcrypto neste arquivo. Segredo do servidor.';
COMMENT ON COLUMN toada.vapid.publica IS 'A chave pública (65 bytes, base64url sem preenchimento: 87 letras), calculada pelo workflow 51. Não é segredo: o app a usa para inscrever o aparelho.';
COMMENT ON COLUMN toada.vapid.criada_em IS 'Quando a chave foi sorteada. Trocar a chave desliga todas as inscrições (cada aparelho precisa ligar de novo).';

INSERT INTO toada.vapid (id, privada) VALUES (1, encode(toada.gen_random_bytes(32), 'hex')) ON CONFLICT (id) DO NOTHING;

CREATE OR REPLACE FUNCTION toada.vapid_chave()
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT jsonb_build_object('privada', v.privada, 'publica', v.publica) FROM toada.vapid v WHERE v.id = 1;
$fn$;
COMMENT ON FUNCTION toada.vapid_chave() IS 'Workflow 51: a chave VAPID para assinar o envio (a privada nunca sai do 51; a execução não é guardada).';

CREATE OR REPLACE FUNCTION toada.vapid_publica_gravar(p_publica text)
RETURNS boolean
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
BEGIN
  IF p_publica IS NULL OR p_publica !~ '^[A-Za-z0-9_-]{87}$' THEN RETURN false; END IF;
  UPDATE toada.vapid SET publica = p_publica WHERE id = 1 AND publica IS NULL;
  RETURN FOUND;
END
$fn$;
COMMENT ON FUNCTION toada.vapid_publica_gravar(text) IS 'Workflow 51: grava a chave pública calculada da privada, uma vez só (DEC-212).';

-- ---------------------------------------------------------------------------------------------------------------
-- 2. As tabelas
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.inscricoes_push (
  id               bigint      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  pessoa_id        uuid        NOT NULL REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  endpoint         text        NOT NULL UNIQUE CHECK (length(endpoint) <= 1000
                     AND endpoint ~ '^https://(web\.push\.apple\.com|fcm\.googleapis\.com|updates\.push\.services\.mozilla\.com|[a-z0-9-]+\.notify\.windows\.com)/'),
  p256dh           text        NOT NULL CHECK (p256dh ~ '^[A-Za-z0-9_-]{87}$'),
  auth             text        NOT NULL CHECK (auth ~ '^[A-Za-z0-9_-]{22}$'),
  criada_em        timestamptz NOT NULL DEFAULT now(),
  ultimo_envio_em  timestamptz,
  falhas           smallint    NOT NULL DEFAULT 0
);
CREATE INDEX IF NOT EXISTS inscricoes_push_pessoa ON toada.inscricoes_push (pessoa_id);
COMMENT ON TABLE  toada.inscricoes_push IS 'Cada aparelho em que a pessoa ligou os avisos (Web Push, workflow 52). Dado pessoal: o endereço e as chaves só servem para mandar o aviso a este aparelho. Apaga quando a pessoa desliga, quando o serviço responde 404 ou 410 (o aparelho saiu) e com a conta (DEC-212).';
COMMENT ON COLUMN toada.inscricoes_push.id IS 'A inscrição.';
COMMENT ON COLUMN toada.inscricoes_push.pessoa_id IS 'A pessoa.';
COMMENT ON COLUMN toada.inscricoes_push.endpoint IS 'O endereço do serviço de push do aparelho (Apple, Google, Mozilla ou Microsoft; nenhum outro).';
COMMENT ON COLUMN toada.inscricoes_push.p256dh IS 'A chave pública do aparelho (P-256), para cifrar o aviso. Não é segredo do servidor, mas é dado pessoal.';
COMMENT ON COLUMN toada.inscricoes_push.auth IS 'O segredo de autenticação do aparelho (16 bytes), para cifrar o aviso.';
COMMENT ON COLUMN toada.inscricoes_push.criada_em IS 'Quando o aparelho ligou os avisos (ou ligou de novo).';
COMMENT ON COLUMN toada.inscricoes_push.ultimo_envio_em IS 'O último aviso que o serviço aceitou.';
COMMENT ON COLUMN toada.inscricoes_push.falhas IS 'Envios seguidos que o serviço recusou sem ser 404 ou 410. Volta a zero no primeiro aceito.';

CREATE TABLE IF NOT EXISTS toada.preferencias_avisos (
  pessoa_id      uuid        PRIMARY KEY REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  limite_avisos  smallint    NOT NULL DEFAULT 2 CHECK (limite_avisos BETWEEN 0 AND 3),
  tipos          text[]      NOT NULL DEFAULT ARRAY['treino', 'agua', 'resumo_semana', 'pergunta_dia']
                   CHECK (tipos <@ ARRAY['treino', 'agua', 'resumo_semana', 'pergunta_dia', 'bom_dia']),
  atualizada_em  timestamptz NOT NULL DEFAULT now()
);
COMMENT ON TABLE  toada.preferencias_avisos IS 'O que a pessoa escolheu em Você › Avisos (V8; dados.md, limite_avisos e os tipos). Sem linha, os valores de quando ela nunca mexeu (ia.md, seção 3).';
COMMENT ON COLUMN toada.preferencias_avisos.pessoa_id IS 'A pessoa.';
COMMENT ON COLUMN toada.preferencias_avisos.limite_avisos IS 'Quantos avisos por dia fora do app: 0 a 3, 2 por padrão; de 14 a 17, no máximo 1, e o menor entre este e o do responsável (R4).';
COMMENT ON COLUMN toada.preferencias_avisos.tipos IS 'Quais avisos receber: treino, agua, resumo_semana, pergunta_dia e bom_dia (desligado por padrão, DEC-028; nunca de 14 a 17).';
COMMENT ON COLUMN toada.preferencias_avisos.atualizada_em IS 'A última vez que a pessoa salvou.';

CREATE TABLE IF NOT EXISTS toada.avisos_enviados (
  id          bigint      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  pessoa_id   uuid        NOT NULL REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  tipo        text        NOT NULL CHECK (tipo IN ('confirmacao', 'treino', 'agua', 'resumo_semana', 'pergunta_dia', 'bom_dia')),
  dia         date        NOT NULL,
  titulo      text        NOT NULL CHECK (length(titulo) BETWEEN 1 AND 60),
  estado      text        NOT NULL DEFAULT 'pendente' CHECK (estado IN ('pendente', 'enviado', 'falhou')),
  entregues   smallint    NOT NULL DEFAULT 0,
  criado_em   timestamptz NOT NULL DEFAULT now(),
  anotado_em  timestamptz
);
-- O mesmo assunto, no máximo uma vez por dia (ia.md, seção 3, "Nada repetido"); a confirmação fica de fora.
CREATE UNIQUE INDEX IF NOT EXISTS avisos_enviados_um_por_dia ON toada.avisos_enviados (pessoa_id, tipo, dia) WHERE tipo <> 'confirmacao';
CREATE INDEX IF NOT EXISTS avisos_enviados_pessoa_dia ON toada.avisos_enviados (pessoa_id, dia);
COMMENT ON TABLE  toada.avisos_enviados IS 'Cada aviso que o Toada mandou ao aparelho (arquitetura.md, aviso_enviado): o tipo, o dia e o título, sem o texto. Conta o limite por dia e o "nada repetido". Fica 90 dias (a agenda apaga) e apaga com a conta (DEC-212).';
COMMENT ON COLUMN toada.avisos_enviados.id IS 'O aviso.';
COMMENT ON COLUMN toada.avisos_enviados.pessoa_id IS 'A pessoa.';
COMMENT ON COLUMN toada.avisos_enviados.tipo IS 'confirmacao (ao ligar os avisos; não conta no limite), treino, agua, resumo_semana, pergunta_dia ou bom_dia.';
COMMENT ON COLUMN toada.avisos_enviados.dia IS 'O dia, no fuso de Brasília.';
COMMENT ON COLUMN toada.avisos_enviados.titulo IS 'O título que apareceu (voz.md, 6.9). O texto, que pode ter a água do dia, não fica guardado.';
COMMENT ON COLUMN toada.avisos_enviados.estado IS 'pendente (separado pela agenda, esperando o 51), enviado (algum aparelho aceitou) ou falhou (nenhum aceitou, ou o 51 não anotou em 1 hora).';
COMMENT ON COLUMN toada.avisos_enviados.entregues IS 'Quantos aparelhos o serviço de push aceitou.';
COMMENT ON COLUMN toada.avisos_enviados.criado_em IS 'Quando a agenda separou o aviso.';
COMMENT ON COLUMN toada.avisos_enviados.anotado_em IS 'Quando o 51 anotou o resultado.';

-- ---------------------------------------------------------------------------------------------------------------
-- 3. As regras (ia.md, seção 3; arquitetura.md, "Avisos")
-- ---------------------------------------------------------------------------------------------------------------
-- Os avisos fecham para quem não está ativa (14 a 17 à espera do responsável, pausada, excluindo) e sem o
-- consentimento avisos (que o responsável também retira, R3). Vazio: abertos.
CREATE OR REPLACE FUNCTION toada.avisos_fechados(p_pessoa uuid)
RETURNS text
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE
    WHEN p.id IS NULL OR p.estado IN ('excluindo', 'pausada') THEN 'sem_conta'
    WHEN p.estado = 'aguardando_responsavel' THEN 'aguardando_responsavel'
    WHEN toada.faixa_etaria(p.data_nascimento) = '14-17'
         AND NOT EXISTS (SELECT 1 FROM toada.vinculos v WHERE v.adolescente_id = p.id AND v.estado = 'confirmado') THEN 'aguardando_responsavel'
    WHEN NOT coalesce((SELECT c.dado FROM toada.consentimentos_atuais c WHERE c.pessoa_id = p.id AND c.tipo = 'avisos'), false) THEN 'sem_consentimento'
  END
  FROM (SELECT 1) um LEFT JOIN toada.pessoas p ON p.id = p_pessoa;
$fn$;
COMMENT ON FUNCTION toada.avisos_fechados(uuid) IS 'Vazio quando os avisos podem sair para a pessoa; senão, o motivo: sem_conta, aguardando_responsavel (14 a 17 sem o vínculo confirmado, DEC-035) ou sem_consentimento (o consentimento avisos, da pessoa ou retirado pelo responsável).';

-- Quantos avisos por dia valem agora: o da pessoa (2 por padrão); de 14 a 17, no máximo 1 e o menor com o do
-- responsável (R4, vinculos.configuracoes.avisos_dia, 1 por padrão).
CREATE OR REPLACE FUNCTION toada.avisos_limite(p_pessoa uuid)
RETURNS smallint
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE WHEN toada.faixa_etaria(p.data_nascimento) = '14-17'
    THEN least(1, coalesce(pa.limite_avisos, 1),
               -- Convertido com segurança: o que não for 0 ou 1 vale 1, o padrão protetor (uma configuração ruim não
               -- derruba a rodada do 50).
               coalesce((SELECT CASE WHEN v.configuracoes ->> 'avisos_dia' IN ('0', '1') THEN (v.configuracoes ->> 'avisos_dia')::smallint ELSE 1::smallint END
                           FROM toada.vinculos v WHERE v.adolescente_id = p.id AND v.estado = 'confirmado' LIMIT 1), 1))::smallint
    ELSE coalesce(pa.limite_avisos, 2)
  END
  FROM toada.pessoas p LEFT JOIN toada.preferencias_avisos pa ON pa.pessoa_id = p.id
 WHERE p.id = p_pessoa;
$fn$;
COMMENT ON FUNCTION toada.avisos_limite(uuid) IS 'O limite de avisos por dia que vale: o da pessoa (2 por padrão, 0 a 3); de 14 a 17, no máximo 1 e o menor entre o dela e o do responsável (DEC-012, DEC-140).';

-- O silêncio: das 21h às 8h, para todas as idades, até os horários de acordar e dormir serem confirmados (DEC-062).
CREATE OR REPLACE FUNCTION toada.avisos_silencio(p_agora timestamptz)
RETURNS boolean
LANGUAGE sql IMMUTABLE
AS $fn$
  SELECT extract(hour FROM (p_agora AT TIME ZONE 'America/Sao_Paulo')) >= 21
      OR extract(hour FROM (p_agora AT TIME ZONE 'America/Sao_Paulo')) < 8;
$fn$;
COMMENT ON FUNCTION toada.avisos_silencio(timestamptz) IS 'Se a hora cai no silêncio da noite: das 21h às 8h em Brasília, até os horários da pessoa serem confirmados (DEC-062).';

-- O número da água como a pessoa lê (voz.md, 2: vírgula decimal): 600 ml, 1,2 L.
CREATE OR REPLACE FUNCTION toada.avisos_litros(p_ml numeric)
RETURNS text
LANGUAGE sql IMMUTABLE
AS $fn$
  SELECT CASE WHEN p_ml < 1000 THEN round(p_ml)::text || ' ml'
              ELSE replace(to_char(round(p_ml / 1000.0, 1), 'FM990.0'), '.', ',') || ' L' END;
$fn$;
COMMENT ON FUNCTION toada.avisos_litros(numeric) IS 'A quantidade de água escrita como no app: até 999 ml em ml, depois em litros com uma casa e vírgula.';

-- Os aparelhos de uma pessoa, no formato que o 51 manda.
CREATE OR REPLACE FUNCTION toada.avisos_destinos(p_pessoa uuid)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT coalesce(jsonb_agg(jsonb_build_object('inscricao_id', i.id, 'endpoint', i.endpoint, 'p256dh', i.p256dh, 'auth', i.auth) ORDER BY i.id), '[]'::jsonb)
    FROM toada.inscricoes_push i WHERE i.pessoa_id = p_pessoa;
$fn$;
COMMENT ON FUNCTION toada.avisos_destinos(uuid) IS 'Workflows 50 e 52: os aparelhos inscritos da pessoa (o endereço e as chaves), para o 51 cifrar e mandar.';

-- ---------------------------------------------------------------------------------------------------------------
-- 4. V8 e a inscrição (workflow 52)
-- ---------------------------------------------------------------------------------------------------------------
-- V8 (POST /avisos): o que a tela mostra. A chave pública vai junto, para o app inscrever o aparelho.
CREATE OR REPLACE FUNCTION toada.avisos_estado(p_pessoa uuid)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_p     record;
  v_pa    record;
  v_c     record;
  v_faixa text;
BEGIN
  SELECT * INTO v_p FROM toada.pessoas WHERE id = p_pessoa AND estado NOT IN ('excluindo', 'pausada');
  IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_conta'); END IF;
  v_faixa := toada.faixa_etaria(v_p.data_nascimento);
  SELECT * INTO v_pa FROM toada.preferencias_avisos WHERE pessoa_id = p_pessoa;
  SELECT c.dado, c.por INTO v_c FROM toada.consentimentos_atuais c WHERE c.pessoa_id = p_pessoa AND c.tipo = 'avisos';
  RETURN jsonb_build_object('ok', true,
    'faixa_etaria', v_faixa,
    'publica', (SELECT publica FROM toada.vapid WHERE id = 1),
    'fechados', toada.avisos_fechados(p_pessoa),
    -- Retirado pelo responsável: só ele dá de novo (R3, DEC-140).
    'retirado_pelo_responsavel', coalesce(v_faixa = '14-17' AND v_c.dado = false AND v_c.por = 'responsavel', false),
    'limite_avisos', CASE WHEN v_faixa = '14-17' THEN least(1, coalesce(v_pa.limite_avisos, 1)) ELSE coalesce(v_pa.limite_avisos, 2) END,
    'limite_que_vale', toada.avisos_limite(p_pessoa),
    'tipos', to_jsonb(coalesce(v_pa.tipos, ARRAY['treino', 'agua', 'resumo_semana', 'pergunta_dia'])),
    'silencio', jsonb_build_object('de', '21h', 'ate', '8h', 'confirmado', false),
    'aparelhos', (SELECT count(*) FROM toada.inscricoes_push WHERE pessoa_id = p_pessoa));
END
$fn$;
COMMENT ON FUNCTION toada.avisos_estado(uuid) IS 'Workflow 52 (POST /avisos, V8): a chave pública VAPID, se os avisos estão fechados e por quê, o limite (o escolhido e o que vale, com o do responsável), os tipos, o silêncio e quantos aparelhos estão inscritos (DEC-212).';

-- V8, "Salvar" (POST /avisos/salvar) { limite_avisos, tipos }. De 14 a 17: no máximo 1, sem bom dia.
CREATE OR REPLACE FUNCTION toada.avisos_salvar(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_faixa text;
  v_lim   integer;
  v_tipos text[];
BEGIN
  SELECT toada.faixa_etaria(data_nascimento) INTO v_faixa FROM toada.pessoas WHERE id = p_pessoa AND estado NOT IN ('excluindo', 'pausada');
  IF v_faixa IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_conta'); END IF;
  IF p_dados IS NULL OR jsonb_typeof(p_dados) <> 'object'
     OR jsonb_typeof(p_dados -> 'limite_avisos') IS DISTINCT FROM 'number' OR jsonb_typeof(p_dados -> 'tipos') IS DISTINCT FROM 'array' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'pedido_invalido');
  END IF;
  v_lim := (p_dados ->> 'limite_avisos')::numeric;
  IF v_lim IS NULL OR v_lim::numeric <> (p_dados ->> 'limite_avisos')::numeric OR v_lim < 0 OR v_lim > (CASE WHEN v_faixa = '14-17' THEN 1 ELSE 3 END) THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'limite_invalido');
  END IF;
  SELECT coalesce(array_agg(DISTINCT t ORDER BY t), '{}') INTO v_tipos FROM jsonb_array_elements_text(p_dados -> 'tipos') t;
  IF NOT v_tipos <@ ARRAY['treino', 'agua', 'resumo_semana', 'pergunta_dia', 'bom_dia'] OR (v_faixa = '14-17' AND 'bom_dia' = ANY (v_tipos)) THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'tipo_invalido');
  END IF;
  INSERT INTO toada.preferencias_avisos (pessoa_id, limite_avisos, tipos, atualizada_em)
  VALUES (p_pessoa, v_lim, v_tipos, now())
  ON CONFLICT (pessoa_id) DO UPDATE SET limite_avisos = EXCLUDED.limite_avisos, tipos = EXCLUDED.tipos, atualizada_em = EXCLUDED.atualizada_em;
  RETURN toada.avisos_estado(p_pessoa);
END
$fn$;
COMMENT ON FUNCTION toada.avisos_salvar(uuid, jsonb) IS 'Workflow 52 (POST /avisos/salvar, V8 "Salvar"): o limite por dia (0 a 3; de 14 a 17, 0 ou 1) e os tipos (de 14 a 17, sem bom dia, DEC-012).';

-- Ligar os avisos neste aparelho (POST /avisos/inscricao) { endpoint, p256dh, auth, versao }: dá o consentimento
-- avisos com a versão do texto (se ainda não vale), grava a inscrição e separa o aviso "Avisos ligados", que o 52
-- manda pelo 51 na hora (a confirmação: testa o caminho inteiro e não conta no limite). O mesmo aparelho de outra
-- conta passa para esta; até 10 aparelhos por pessoa (o mais antigo sai).
CREATE OR REPLACE FUNCTION toada.avisos_inscrever(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_end   text := p_dados ->> 'endpoint';
  v_c     jsonb;
  v_f     text;
  v_insc  bigint;
  v_aviso bigint;
BEGIN
  PERFORM 1 FROM toada.pessoas WHERE id = p_pessoa FOR UPDATE;
  v_f := toada.avisos_fechados(p_pessoa);
  IF v_f IN ('sem_conta', 'aguardando_responsavel') THEN RETURN jsonb_build_object('ok', false, 'motivo', v_f); END IF;
  -- De 14 a 17, com o "Nenhum" do responsável (R4), não liga nem manda o "Avisos ligados".
  IF toada.avisos_limite(p_pessoa) = 0
     AND (SELECT toada.faixa_etaria(data_nascimento) FROM toada.pessoas WHERE id = p_pessoa) = '14-17' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'responsavel_nenhum');
  END IF;
  IF p_dados IS NULL OR jsonb_typeof(p_dados) <> 'object' OR v_end IS NULL OR length(v_end) > 1000
     OR v_end !~ '^https://(web\.push\.apple\.com|fcm\.googleapis\.com|updates\.push\.services\.mozilla\.com|[a-z0-9-]+\.notify\.windows\.com)/'
     OR coalesce(p_dados ->> 'p256dh', '') !~ '^[A-Za-z0-9_-]{87}$' OR coalesce(p_dados ->> 'auth', '') !~ '^[A-Za-z0-9_-]{22}$' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'inscricao_invalida');
  END IF;
  IF v_f = 'sem_consentimento' THEN
    -- O texto do consentimento é o de V8 (avisos-v1, o mesmo do voz.md e da Política v7).
    IF p_dados ->> 'versao' IS DISTINCT FROM 'avisos-v1' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'versao_invalida'); END IF;
    v_c := toada.mudar_consentimento(p_pessoa, 'avisos', true, p_dados ->> 'versao');
    IF NOT (v_c ->> 'ok')::boolean THEN RETURN jsonb_build_object('ok', false, 'motivo', v_c ->> 'motivo'); END IF;
  END IF;
  INSERT INTO toada.inscricoes_push (pessoa_id, endpoint, p256dh, auth)
  VALUES (p_pessoa, v_end, p_dados ->> 'p256dh', p_dados ->> 'auth')
  ON CONFLICT (endpoint) DO UPDATE SET pessoa_id = EXCLUDED.pessoa_id, p256dh = EXCLUDED.p256dh, auth = EXCLUDED.auth,
                                       criada_em = now(), falhas = 0
  RETURNING id INTO v_insc;
  DELETE FROM toada.inscricoes_push WHERE id IN (
    SELECT id FROM toada.inscricoes_push WHERE pessoa_id = p_pessoa ORDER BY criada_em DESC, id DESC OFFSET 10);
  INSERT INTO toada.avisos_enviados (pessoa_id, tipo, dia, titulo)
  VALUES (p_pessoa, 'confirmacao', (now() AT TIME ZONE 'America/Sao_Paulo')::date, 'Avisos ligados')
  RETURNING id INTO v_aviso;
  RETURN jsonb_build_object('ok', true, 'estado', toada.avisos_estado(p_pessoa),
    'envios', jsonb_build_array(jsonb_build_object('aviso_id', v_aviso, 'tipo', 'confirmacao', 'titulo', 'Avisos ligados',
      'texto', 'É por aqui que eu te aviso. Pode deixar o Toada fechado.', 'url', 'voce/avisos.html',
      'destinos', (SELECT jsonb_agg(jsonb_build_object('inscricao_id', i.id, 'endpoint', i.endpoint, 'p256dh', i.p256dh, 'auth', i.auth))
                     FROM toada.inscricoes_push i WHERE i.id = v_insc))));
END
$fn$;
COMMENT ON FUNCTION toada.avisos_inscrever(uuid, jsonb) IS 'Workflow 52 (POST /avisos/inscricao): dá o consentimento avisos com a versão (de 14 a 17, nunca o que o responsável retirou), grava a inscrição do aparelho (só os serviços de push conhecidos) e devolve o aviso "Avisos ligados" para o 51 (DEC-212).';

-- Desligar neste aparelho (POST /avisos/inscricao/apagar) { endpoint }. O consentimento fica: quem retira é V10.
CREATE OR REPLACE FUNCTION toada.avisos_desinscrever(p_pessoa uuid, p_endpoint text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM toada.pessoas WHERE id = p_pessoa) THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_conta'); END IF;
  DELETE FROM toada.inscricoes_push WHERE pessoa_id = p_pessoa AND endpoint = p_endpoint;
  RETURN toada.avisos_estado(p_pessoa);
END
$fn$;
COMMENT ON FUNCTION toada.avisos_desinscrever(uuid, text) IS 'Workflow 52 (POST /avisos/inscricao/apagar): apaga a inscrição deste aparelho, só da própria pessoa.';

-- ---------------------------------------------------------------------------------------------------------------
-- 5. A agenda (workflow 50, a cada 15 minutos) e a anotação do envio (workflow 51)
-- ---------------------------------------------------------------------------------------------------------------
-- Vê quem tem gatilho agora, aplica o fechado, o silêncio, o limite do dia, o "nada repetido" e o tipo escolhido,
-- separa cada aviso (estado pendente: não sai duas vezes) e devolve os envios para o 51. Texto fixo do voz.md (6.9),
-- sem IA. Gatilho da entrega 1: a água baixa, das 14h às 15h59, quando a pessoa bebeu menos de 35% da meta do dia
-- (DEC-212). Também apaga os avisos de mais de 90 dias, marca como falhou o pendente de mais de 1 hora e marca a rodada.
CREATE OR REPLACE FUNCTION toada.avisos_agenda(p_agora timestamptz DEFAULT now())
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_dia    date := (p_agora AT TIME ZONE 'America/Sao_Paulo')::date;
  v_hora   integer := extract(hour FROM (p_agora AT TIME ZONE 'America/Sao_Paulo'));
  v_envios jsonb := '[]'::jsonb;
  v_p      record;
  v_a      jsonb;
  v_ml     numeric;
  v_meta   numeric;
  v_texto  text;
  v_id     bigint;
  v_n      integer;
  v_total  integer := 0;
BEGIN
  DELETE FROM toada.avisos_enviados WHERE criado_em < p_agora - interval '90 days';
  UPDATE toada.avisos_enviados SET estado = 'falhou', anotado_em = p_agora
   WHERE estado = 'pendente' AND criado_em < p_agora - interval '1 hour';
  PERFORM toada.marcar_rodada(50::smallint);
  IF toada.avisos_silencio(p_agora) THEN RETURN jsonb_build_object('envios', v_envios); END IF;

  -- A água baixa no meio do dia (ia.md, seção 3).
  IF v_hora BETWEEN 14 AND 15 THEN
    FOR v_p IN
      SELECT p.id FROM toada.pessoas p
       WHERE p.estado = 'ativa'
         AND EXISTS (SELECT 1 FROM toada.inscricoes_push i WHERE i.pessoa_id = p.id)
         AND toada.avisos_fechados(p.id) IS NULL
         AND 'agua' = ANY (coalesce((SELECT pa.tipos FROM toada.preferencias_avisos pa WHERE pa.pessoa_id = p.id),
                                    ARRAY['treino', 'agua', 'resumo_semana', 'pergunta_dia']))
         AND NOT EXISTS (SELECT 1 FROM toada.avisos_enviados e WHERE e.pessoa_id = p.id AND e.tipo = 'agua' AND e.dia = v_dia)
         AND (SELECT count(*) FROM toada.avisos_enviados e WHERE e.pessoa_id = p.id AND e.dia = v_dia AND e.tipo <> 'confirmacao')
             < toada.avisos_limite(p.id)
       ORDER BY p.id
       LIMIT 500
    LOOP
      -- O teto de 300 aparelhos por rodada, o mesmo do nó "Mandar os avisos" do 51: quem não coube fica para a rodada
      -- seguinte (15 minutos depois, ainda na janela), sem nada separado.
      SELECT count(*) INTO v_n FROM toada.inscricoes_push i WHERE i.pessoa_id = v_p.id;
      EXIT WHEN v_total + v_n > 300;
      BEGIN
        -- A água do dia pela mesma função de C7: sem o consentimento de saúde ou com doença renal (sem meta), nada.
        v_a := toada.agua_do_dia(v_p.id, v_dia::text);
        CONTINUE WHEN NOT coalesce((v_a ->> 'ok')::boolean, false) OR v_a ->> 'sem_meta' IS NOT NULL OR v_a ->> 'meta_l' IS NULL;
        v_ml := (v_a ->> 'ml')::numeric;
        v_meta := (v_a ->> 'meta_l')::numeric;
        CONTINUE WHEN v_meta <= 0 OR v_ml >= v_meta * 1000 * 0.35;
        v_texto := CASE WHEN v_ml = 0 THEN 'Ainda não tem água registrada hoje. Um copo agora ajuda.'
                        ELSE 'Até agora foram ' || toada.avisos_litros(v_ml) || ' de ' || replace(to_char(round(v_meta, 1), 'FM990.0'), '.', ',') || ' L. Um copo agora ajuda.' END;
        INSERT INTO toada.avisos_enviados (pessoa_id, tipo, dia, titulo, criado_em) VALUES (v_p.id, 'agua', v_dia, 'Água', p_agora)
        RETURNING id INTO v_id;
        v_total := v_total + v_n;
        v_envios := v_envios || jsonb_build_object('aviso_id', v_id, 'tipo', 'agua', 'titulo', 'Água', 'texto', v_texto,
                                                   'url', 'comida/agua.html', 'destinos', toada.avisos_destinos(v_p.id));
      EXCEPTION WHEN OTHERS THEN
        -- Uma pessoa com um problema não segura as outras; a falha vai ao administrador só com o tipo (DEC-018).
        PERFORM toada.registrar_falha('50 - Avisos - Agenda', 'Ver quem tem aviso agora', 'agua:' || SQLSTATE);
      END;
    END LOOP;
  END IF;
  RETURN jsonb_build_object('envios', v_envios);
END
$fn$;
COMMENT ON FUNCTION toada.avisos_agenda(timestamptz) IS 'Workflow 50 (a cada 15 minutos): separa os avisos de agora com as regras de ia.md, seção 3 (fechado, silêncio das 21h às 8h, limite do dia com o do responsável, nada repetido, o tipo escolhido) e devolve os envios com o texto fixo e os aparelhos, para o 51. Na entrega 1, a água baixa (DEC-212). Apaga os avisos de mais de 90 dias e marca a rodada.';

-- O resultado do 51: [{ aviso_id, inscricao_id, status }]. 2xx: o aparelho recebeu; 404 ou 410: o aparelho saiu, e a
-- inscrição é apagada; o resto conta uma falha. O aviso fica enviado se algum aparelho recebeu, senão falhou.
CREATE OR REPLACE FUNCTION toada.avisos_anotar(p_resultados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_r        jsonb;
  v_aviso    record;
  v_status   integer;
  v_apagadas integer := 0;
BEGIN
  IF p_resultados IS NULL OR jsonb_typeof(p_resultados) <> 'array' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'pedido_invalido'); END IF;
  FOR v_r IN SELECT x FROM jsonb_array_elements(p_resultados) x LOOP
    CONTINUE WHEN jsonb_typeof(v_r -> 'aviso_id') IS DISTINCT FROM 'number';
    SELECT * INTO v_aviso FROM toada.avisos_enviados WHERE id = (v_r ->> 'aviso_id')::bigint;
    CONTINUE WHEN NOT FOUND;
    v_status := coalesce((v_r ->> 'status')::integer, 0);
    -- Só a inscrição da mesma pessoa do aviso. -1: o 51 não tentou (passou do teto), e nada conta.
    IF v_status = -1 THEN
      NULL;
    ELSIF v_status BETWEEN 200 AND 299 THEN
      UPDATE toada.inscricoes_push SET ultimo_envio_em = now(), falhas = 0
       WHERE id = (v_r ->> 'inscricao_id')::bigint AND pessoa_id = v_aviso.pessoa_id;
      UPDATE toada.avisos_enviados SET entregues = entregues + 1 WHERE id = v_aviso.id;
    ELSIF v_status IN (404, 410) THEN
      DELETE FROM toada.inscricoes_push WHERE id = (v_r ->> 'inscricao_id')::bigint AND pessoa_id = v_aviso.pessoa_id;
      v_apagadas := v_apagadas + 1;
    ELSE
      UPDATE toada.inscricoes_push SET falhas = least(falhas + 1, 1000)
       WHERE id = (v_r ->> 'inscricao_id')::bigint AND pessoa_id = v_aviso.pessoa_id;
    END IF;
  END LOOP;
  UPDATE toada.avisos_enviados SET estado = CASE WHEN entregues > 0 THEN 'enviado' ELSE 'falhou' END, anotado_em = now()
   WHERE estado = 'pendente' AND id IN (SELECT (x ->> 'aviso_id')::bigint FROM jsonb_array_elements(p_resultados) x
                                          WHERE jsonb_typeof(x -> 'aviso_id') = 'number' AND coalesce((x ->> 'status')::integer, 0) <> -1);
  -- O aviso que o 51 não chegou a tentar em nenhum aparelho sai: a rodada seguinte o separa de novo (não fica travado
  -- pelo "uma vez por dia").
  DELETE FROM toada.avisos_enviados WHERE estado = 'pendente' AND id IN (SELECT (x ->> 'aviso_id')::bigint FROM jsonb_array_elements(p_resultados) x
                                          WHERE jsonb_typeof(x -> 'aviso_id') = 'number' AND (x ->> 'status')::integer = -1);
  RETURN jsonb_build_object('ok', true, 'inscricoes_apagadas', v_apagadas);
END
$fn$;
COMMENT ON FUNCTION toada.avisos_anotar(jsonb) IS 'Workflow 51: anota o resultado de cada envio (2xx recebeu; 404 ou 410 apaga a inscrição; o resto conta falha) e fecha o aviso como enviado ou falhou (DEC-212).';

-- ---------------------------------------------------------------------------------------------------------------
-- 6. Os meus dados com os avisos (workflow 13; LGPD, art. 18)
-- ---------------------------------------------------------------------------------------------------------------
-- A função de antes (a do último SQL que a mudou) passa a se chamar meus_dados_antes_dos_avisos, e a meus_dados nova
-- acrescenta a chave avisos. Assim este arquivo não copia a função inteira (e não desfaz o que outro SQL mudou nela).
-- Quem mudar a meus_dados depois muda a meus_dados_antes_dos_avisos, ou copia as duas.
DO $do$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_proc WHERE proname = 'meus_dados_antes_dos_avisos' AND pronamespace = 'toada'::regnamespace) THEN
    ALTER FUNCTION toada.meus_dados(uuid) RENAME TO meus_dados_antes_dos_avisos;
  END IF;
END
$do$;

CREATE OR REPLACE FUNCTION toada.meus_dados(p_pessoa uuid)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE WHEN d.d IS NULL THEN NULL ELSE d.d || jsonb_build_object('avisos', jsonb_build_object(
    'preferencias', (SELECT jsonb_build_object('limite_avisos', pa.limite_avisos, 'tipos', pa.tipos, 'atualizada_em', pa.atualizada_em)
                       FROM toada.preferencias_avisos pa WHERE pa.pessoa_id = p_pessoa),
    -- Dos aparelhos, só o serviço e as datas: o endereço e as chaves servem só para mandar o aviso.
    'aparelhos', coalesce((SELECT jsonb_agg(jsonb_build_object('servico', substring(i.endpoint FROM '^https://([^/]+)/'),
                                                               'criada_em', i.criada_em, 'ultimo_envio_em', i.ultimo_envio_em) ORDER BY i.criada_em)
                             FROM toada.inscricoes_push i WHERE i.pessoa_id = p_pessoa), '[]'::jsonb),
    'enviados', coalesce((SELECT jsonb_agg(jsonb_build_object('tipo', e.tipo, 'titulo', e.titulo, 'estado', e.estado, 'criado_em', e.criado_em) ORDER BY e.criado_em)
                            FROM toada.avisos_enviados e WHERE e.pessoa_id = p_pessoa), '[]'::jsonb))) END
    FROM (SELECT toada.meus_dados_antes_dos_avisos(p_pessoa) AS d) d;
$fn$;
COMMENT ON FUNCTION toada.meus_dados(uuid) IS 'Workflow 13: tudo o que o Toada guarda da pessoa (a toada.meus_dados_antes_dos_avisos) e os avisos: as preferências, os aparelhos inscritos (só o serviço e as datas) e os avisos mandados (DEC-212).';
COMMENT ON FUNCTION toada.meus_dados_antes_dos_avisos(uuid) IS 'A meus_dados de antes do sql/043 (conta, perfil, consentimentos, responsável, tempo de uso, metas, segurança, comida e água, conversa e aparelhos). A toada.meus_dados a chama e acrescenta os avisos (DEC-212).';

-- ---------------------------------------------------------------------------------------------------------------
-- 6b. Quando as inscrições saem junto: "Sair de todos os aparelhos" e o consentimento avisos retirado
-- ---------------------------------------------------------------------------------------------------------------
-- A toada.sair do sql/005, igual, mais: "Sair de todos os aparelhos" apaga as inscrições de Web Push da pessoa (os
-- aparelhos param de receber; quem entrar de novo liga em V8).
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
  IF coalesce(p_todas, false) AND v_s.pessoa_id IS NOT NULL THEN
    DELETE FROM toada.inscricoes_push WHERE pessoa_id = v_s.pessoa_id;
  END IF;
  RETURN v_n;
END
$fn$;
COMMENT ON FUNCTION toada.sair(text, boolean) IS 'Workflow 10: encerra a sessão do token ou todas as da mesma pessoa ("Sair de todos os aparelhos", que também apaga as inscrições de Web Push dela, DEC-212).';

-- O consentimento avisos retirado (pela pessoa em V10 ou pelo responsável em R3, por qualquer caminho que grave na
-- toada.consentimentos): as inscrições da pessoa saem na hora.
CREATE OR REPLACE FUNCTION toada.avisos_retirados()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
BEGIN
  DELETE FROM toada.inscricoes_push WHERE pessoa_id = NEW.pessoa_id;
  RETURN NULL;
END
$fn$;
COMMENT ON FUNCTION toada.avisos_retirados() IS 'Gatilho: o consentimento avisos retirado apaga as inscrições de Web Push da pessoa (DEC-212).';
DROP TRIGGER IF EXISTS avisos_retirados ON toada.consentimentos;
CREATE TRIGGER avisos_retirados AFTER INSERT ON toada.consentimentos
  FOR EACH ROW WHEN (NEW.tipo = 'avisos' AND NOT NEW.dado) EXECUTE FUNCTION toada.avisos_retirados();

-- ---------------------------------------------------------------------------------------------------------------
-- 7. Permissões: só o dono (toada_n8n) usa
-- ---------------------------------------------------------------------------------------------------------------
REVOKE ALL ON TABLE toada.vapid, toada.inscricoes_push, toada.preferencias_avisos, toada.avisos_enviados FROM PUBLIC;
REVOKE ALL ON FUNCTION toada.vapid_chave(), toada.vapid_publica_gravar(text), toada.avisos_fechados(uuid), toada.avisos_limite(uuid),
  toada.avisos_silencio(timestamptz), toada.avisos_litros(numeric), toada.avisos_destinos(uuid), toada.avisos_estado(uuid),
  toada.avisos_salvar(uuid, jsonb), toada.avisos_inscrever(uuid, jsonb), toada.avisos_desinscrever(uuid, text),
  toada.avisos_agenda(timestamptz), toada.avisos_anotar(jsonb), toada.meus_dados(uuid), toada.meus_dados_antes_dos_avisos(uuid), toada.sair(text, boolean), toada.avisos_retirados() FROM PUBLIC;
