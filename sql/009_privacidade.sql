-- 009_privacidade.sql — Os consentimentos, os meus dados e a exclusão da conta (workflows 12, 13 e 14).
--
-- O que é: as funções de "Privacidade e dados" (V10) e de "Excluir conta" (V11), do arvore.md: dar e retirar cada
--   consentimento com a versão do texto (toada.mudar_consentimento, workflow 12), juntar tudo o que o Toada guarda da
--   pessoa num arquivo (toada.meus_dados, workflow 13) e excluir a conta com 7 dias para desfazer pelo e-mail
--   (toada.pedir_exclusao e toada.desfazer_exclusao, workflow 14; DEC-030, DEC-135). As tabelas já existem
--   (sql/004: consentimentos, exclusoes); aqui entram só duas colunas da exclusoes.
-- Quem usa: os workflows 12, 13 e 14, sempre depois do porteiro (workflow 03); o desfazer vem do link do e-mail, sem
--   sessão (a conta está bloqueada), e só vale com o código de uso único do e-mail.
-- Pode rodar de novo: sim. ADD COLUMN IF NOT EXISTS, CREATE INDEX IF NOT EXISTS e CREATE OR REPLACE.
-- Esquema: toada. Dono: toada_n8n. O arquivo dos meus dados leva dado sensível (LGPD, art. 11) e só sai para a
--   própria pessoa; o código do desfazer só fica no banco como SHA-256 (o mesmo cuidado do token da sessão).
-- De 14 a 17 anos (DEC-035): o adolescente retira qualquer consentimento, mas não dá de novo o que o responsável
--   retirou (o responsável só deixa mais protegido); a exclusão pedida pelo adolescente desfeita volta ao estado de
--   antes (aguardando o responsável, se era o caso).
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. O que a exclusão guarda para o desfazer
-- ---------------------------------------------------------------------------------------------------------------
ALTER TABLE toada.exclusoes ADD COLUMN IF NOT EXISTS hash_desfazer text CHECK (hash_desfazer ~ '^[0-9a-f]{64}$');
ALTER TABLE toada.exclusoes ADD COLUMN IF NOT EXISTS estado_antes text CHECK (estado_antes IN ('ativa', 'aguardando_responsavel'));
COMMENT ON COLUMN toada.exclusoes.hash_desfazer IS 'O SHA-256 do código de uso único do "Desfazer" do e-mail (o código nunca fica no banco). Sai quando a exclusão é desfeita ou acontece.';
COMMENT ON COLUMN toada.exclusoes.estado_antes IS 'O estado da conta antes do pedido, para o desfazer devolver o mesmo (ativa, ou aguardando o responsável de 14 a 17).';
CREATE UNIQUE INDEX IF NOT EXISTS exclusoes_hash_desfazer ON toada.exclusoes (hash_desfazer) WHERE hash_desfazer IS NOT NULL;

-- ---------------------------------------------------------------------------------------------------------------
-- 2. Dar ou retirar um consentimento (workflow 12; V10, "Retirar permissão")
-- ---------------------------------------------------------------------------------------------------------------
-- Grava um registro novo (o histórico nunca muda) e devolve os consentimentos que valem. Recusa:
--   tipo_invalido, versao_invalida (dar sem a versão do texto), responsavel_retirou (de 14 a 17, dar de novo o que o
--   responsável retirou), sem_conta. Todos se retiram aqui, inclusive o dos dados de saúde: retirar é tão fácil quanto
--   dar (LGPD, art. 8, § 5º; arvore.md, V10). Sem ele, nada usa os dados de saúde (toada.saude_consentida, abaixo).
-- A pessoa fica travada durante a mudança: o adolescente e o responsável (workflow 15) nunca gravam ao mesmo tempo.
CREATE OR REPLACE FUNCTION toada.mudar_consentimento(p_pessoa uuid, p_tipo text, p_dado boolean, p_versao text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_faixa  text;
  v_atual  record;
  v_versao text := p_versao;
  v_tem    boolean;
BEGIN
  SELECT toada.faixa_etaria(p.data_nascimento) INTO v_faixa FROM toada.pessoas p WHERE p.id = p_pessoa AND p.estado <> 'excluindo'
     FOR UPDATE;
  IF v_faixa IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_conta'); END IF;
  IF p_tipo IS NULL OR p_tipo NOT IN ('saude', 'avisos', 'fotos', 'integracao', 'bioimpedancia_ia', 'exames', 'relogio_polar', 'relogio_zepp')
     OR p_dado IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'tipo_invalido');
  END IF;

  SELECT c.dado, c.versao_texto, c.por INTO v_atual FROM toada.consentimentos_atuais c WHERE c.pessoa_id = p_pessoa AND c.tipo = p_tipo;
  v_tem := FOUND;
  IF p_dado THEN
    IF v_versao IS NULL OR v_versao !~ '^[a-z0-9][a-z0-9._-]{0,39}$' THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'versao_invalida');
    END IF;
    IF v_faixa = '14-17' AND v_tem AND NOT v_atual.dado AND v_atual.por = 'responsavel' THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'responsavel_retirou');
    END IF;
  ELSE
    -- Retirar o que já não vale não grava nada; a versão é a do texto que estava valendo.
    IF NOT v_tem OR NOT v_atual.dado THEN
      RETURN jsonb_build_object('ok', true, 'consentimentos', toada.meus_consentimentos(p_pessoa));
    END IF;
    v_versao := v_atual.versao_texto;
  END IF;
  -- Dar de novo o mesmo, na mesma versão, também não grava.
  IF NOT (v_tem AND v_atual.dado = p_dado AND v_atual.versao_texto = v_versao) THEN
    -- A hora do relógio, não a da transação: dois registros no mesmo pedido nunca empatam (consentimentos_atuais).
    INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, registrado_em)
    VALUES (p_pessoa, p_tipo, p_dado, v_versao, 'pessoa', clock_timestamp());
  END IF;
  RETURN jsonb_build_object('ok', true, 'consentimentos', toada.meus_consentimentos(p_pessoa));
END
$fn$;
COMMENT ON FUNCTION toada.mudar_consentimento(uuid, text, boolean, text) IS 'Workflow 12: a pessoa dá ou retira um consentimento, com a versão do texto; um registro novo por mudança, sem apagar os anteriores. Todos se retiram, inclusive o dos dados de saúde; de 14 a 17, o que o responsável retirou só ele dá de novo (DEC-035, DEC-135).';

-- O consentimento dos dados de saúde vale agora? Todo workflow que lê, calcula ou manda à IA dado de saúde (o motor, a
-- Dani, a comida, o treino, a evolução) pergunta aqui antes e, se não vale, para com o motivo sem_consentimento (o mesmo
-- da salvar_perfil, sql/007). Ver, baixar e apagar os próprios dados (o /perfil do 11 e o 13) não pergunta: é o direito
-- de acesso.
CREATE OR REPLACE FUNCTION toada.saude_consentida(p_pessoa uuid)
RETURNS boolean
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT coalesce((SELECT c.dado FROM toada.consentimentos_atuais c WHERE c.pessoa_id = p_pessoa AND c.tipo = 'saude'), false);
$fn$;
COMMENT ON FUNCTION toada.saude_consentida(uuid) IS 'Se o consentimento dos dados de saúde vale agora. Todo workflow que usa dado de saúde pergunta aqui antes (DEC-135).';

-- Os consentimentos que valem agora, para a tela V10 (o que foi dado, quando e por quem).
CREATE OR REPLACE FUNCTION toada.meus_consentimentos(p_pessoa uuid)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT coalesce(jsonb_agg(jsonb_build_object('tipo', c.tipo, 'dado', c.dado, 'versao_texto', c.versao_texto, 'por', c.por,
                                               'registrado_em', c.registrado_em) ORDER BY c.tipo), '[]'::jsonb)
    FROM toada.consentimentos_atuais c WHERE c.pessoa_id = p_pessoa;
$fn$;
COMMENT ON FUNCTION toada.meus_consentimentos(uuid) IS 'Workflow 12: o último registro de cada tipo de consentimento da pessoa (o que vale agora), para Privacidade e dados.';

-- ---------------------------------------------------------------------------------------------------------------
-- 3. Os meus dados (workflow 13; V10, "Baixar meus dados"): o direito de acesso e de portabilidade (LGPD, art. 18)
-- ---------------------------------------------------------------------------------------------------------------
-- Tudo o que o Toada guarda da pessoa, num objeto só. Nada de outra pessoa (do responsável, só o e-mail que o
-- adolescente mesmo deu e o estado do vínculo) e nada que sirva para entrar (sem hash de token nem de código).
-- Cada grupo seguinte acrescenta as suas tabelas aqui, com um CREATE OR REPLACE que mantém as anteriores.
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
    'responsavel', coalesce((SELECT jsonb_agg(jsonb_build_object('email_convidado', v.email_convidado, 'estado', v.estado,
                                                                  'convidado_em', v.convidado_em, 'confirmado_em', v.confirmado_em,
                                                                  'encerrado_em', v.encerrado_em, 'configuracoes', v.configuracoes,
                                                                  'afericoes_idade', coalesce((SELECT jsonb_agg(jsonb_build_object('metodo', a.metodo, 'resultado', a.resultado, 'feita_em', a.feita_em) ORDER BY a.feita_em)
                                                                                                 FROM toada.afericoes_idade a WHERE a.vinculo_id = v.id), '[]'::jsonb))
                                               ORDER BY v.convidado_em)
                               FROM toada.vinculos v WHERE v.adolescente_id = p.id), '[]'::jsonb),
    'aparelhos', coalesce((SELECT jsonb_agg(jsonb_build_object('aparelho', s.aparelho, 'criada_em', s.criada_em, 'ultimo_uso_em', s.ultimo_uso_em,
                                                                'vale_ate', s.vale_ate, 'encerrada_em', s.encerrada_em) ORDER BY s.criada_em DESC)
                             FROM toada.sessoes s WHERE s.pessoa_id = p.id), '[]'::jsonb))
  FROM toada.pessoas p WHERE p.id = p_pessoa AND p.estado <> 'excluindo';
$fn$;
COMMENT ON FUNCTION toada.meus_dados(uuid) IS 'Workflow 13: tudo o que o Toada guarda da pessoa (conta, perfil com o histórico, consentimentos com o histórico, o vínculo com o responsável e os aparelhos), para baixar. Sem hash de token nem de código. Cada grupo acrescenta as suas tabelas (DEC-135).';

-- ---------------------------------------------------------------------------------------------------------------
-- 4. Excluir a conta (workflow 14; V11): bloqueia na hora, encerra as sessões e apaga depois de 7 dias (DEC-030)
-- ---------------------------------------------------------------------------------------------------------------
-- Devolve { ok, email, codigo_desfazer, apagar_em } para o 14 mandar o e-mail com o "Desfazer"; o código vale até a
-- exclusão acontecer e só fica no banco como SHA-256. A conta fica bloqueada na hora (o porteiro recusa o estado
-- excluindo). Com o e-mail enviado, o 14 encerra as sessões (toada.encerrar_sessoes); se o e-mail não sai, o 14
-- desfaz o pedido pelo próprio código, e a conta continua como estava. Recusa: sem_conta (já pedida ou não existe).
CREATE OR REPLACE FUNCTION toada.pedir_exclusao(p_pessoa uuid, p_por text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_p      toada.pessoas%ROWTYPE;
  v_codigo text := toada.aleatorio_hex(32);
  v_apagar timestamptz := now() + interval '7 days';
BEGIN
  IF p_por IS NULL OR p_por NOT IN ('pessoa', 'responsavel', 'administrador') THEN
    RAISE EXCEPTION 'pedir_exclusao: quem pediu é inválido' USING ERRCODE = 'check_violation';
  END IF;
  SELECT * INTO v_p FROM toada.pessoas WHERE id = p_pessoa FOR UPDATE;
  IF NOT FOUND OR v_p.estado = 'excluindo' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_conta'); END IF;

  INSERT INTO toada.exclusoes (pessoa_id, pedida_por, apagar_em, hash_desfazer, estado_antes)
  VALUES (p_pessoa, p_por, v_apagar, toada.hash_hex(v_codigo), v_p.estado);
  UPDATE toada.pessoas SET estado = 'excluindo', atualizada_em = now() WHERE id = p_pessoa;
  -- A assinatura no Asaas é cancelada junto quando ela existir (entrega 1, PR 27).
  RETURN jsonb_build_object('ok', true, 'email', v_p.email, 'codigo_desfazer', v_codigo, 'apagar_em', v_apagar);
END
$fn$;
COMMENT ON FUNCTION toada.pedir_exclusao(uuid, text) IS 'Workflow 14: a conta fica bloqueada na hora (estado excluindo) e a limpeza apaga tudo depois de 7 dias. Devolve o código de uso único do "Desfazer" para o e-mail (DEC-030, DEC-135).';

-- Com o e-mail do pedido enviado: todas as sessões da pessoa terminam (quem desfizer entra de novo pelo código).
CREATE OR REPLACE FUNCTION toada.encerrar_sessoes(p_pessoa uuid)
RETURNS integer
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_n integer;
BEGIN
  UPDATE toada.sessoes SET encerrada_em = now() WHERE pessoa_id = p_pessoa AND encerrada_em IS NULL;
  GET DIAGNOSTICS v_n = ROW_COUNT;
  RETURN v_n;
END
$fn$;
COMMENT ON FUNCTION toada.encerrar_sessoes(uuid) IS 'Workflow 14: encerra todas as sessões da pessoa depois que o e-mail do pedido de exclusão saiu. Devolve quantas.';

-- O "Desfazer" do e-mail: com o código certo, dentro dos 7 dias, a conta volta ao estado de antes. Não abre sessão:
-- a pessoa entra de novo pelo código no e-mail. Recusa: codigo_invalido (errado, já usado, desfeito ou vencido).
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
  UPDATE toada.exclusoes SET desfeita_em = now(), hash_desfazer = NULL WHERE id = v_e.id;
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
COMMENT ON FUNCTION toada.desfazer_exclusao(text) IS 'Workflow 14: o "Desfazer" do e-mail, dentro dos 7 dias, devolve a conta ao estado de antes; a pessoa entra de novo pelo código no e-mail. Código errado, usado ou vencido: codigo_invalido (DEC-135).';

-- A limpeza (workflow 02) apaga a conta como antes (sql/004); o código do desfazer sai junto com a exclusão feita.
CREATE OR REPLACE FUNCTION toada.exclusao_apagada()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
BEGIN
  NEW.hash_desfazer := NULL;
  RETURN NEW;
END
$fn$;
COMMENT ON FUNCTION toada.exclusao_apagada() IS 'Gatilho: quando a limpeza marca a exclusão como feita (apagada_em), o hash do código do desfazer sai da linha, que fica só como registro do pedido.';
DROP TRIGGER IF EXISTS exclusao_apagada ON toada.exclusoes;
CREATE TRIGGER exclusao_apagada BEFORE UPDATE OF apagada_em ON toada.exclusoes
  FOR EACH ROW WHEN (NEW.apagada_em IS NOT NULL) EXECUTE FUNCTION toada.exclusao_apagada();

REVOKE ALL ON FUNCTION toada.mudar_consentimento(uuid, text, boolean, text), toada.saude_consentida(uuid), toada.meus_consentimentos(uuid), toada.meus_dados(uuid),
  toada.pedir_exclusao(uuid, text), toada.encerrar_sessoes(uuid), toada.desfazer_exclusao(text), toada.exclusao_apagada() FROM PUBLIC;
