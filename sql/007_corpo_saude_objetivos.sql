-- 007_corpo_saude_objetivos.sql — O corpo, a saúde e os objetivos que o começo grava, com as regras de 14 a 17 anos.
--
-- O que é: as tabelas do grupo Corpo e saúde e do grupo Objetivos que o começo usa (entrada.md, passos 4 a 13;
--   dados.md, seções 1 a 3), e as funções que gravam, mostram e apagam esses dados (DEC-130). O resto dos dois grupos
--   (as medidas, a bioimpedância, os testes, as lesões, as metas e o histórico das metas) entra no PR 17 da entrega 1.
-- Quem usa: o workflow 11 (toada.salvar_perfil, toada.ver_perfil, toada.apagar_perfil) e, depois, o motor e o
--   personal (toada.restricoes, que diz o que o motor nunca propõe para a pessoa).
-- Pode rodar de novo: sim. IF NOT EXISTS, ADD COLUMN IF NOT EXISTS, DROP TRIGGER IF EXISTS e CREATE OR REPLACE.
-- O histórico: cada mudança de verdade na rotina, no corpo, nos objetivos, nas experiências e na saúde guarda a linha
--   como era (toada.historico_perfil), como pede a coluna "Muda" do dados.md; as pesagens já são o histórico do peso.
-- Esquema: toada. Dono: toada_n8n. Dado sensível (LGPD, art. 11): o sexo usado nas fórmulas, a altura, o peso, a
--   triagem, a gestação, as condições de saúde, os remédios e o histórico de transtorno alimentar. Tudo tem a
--   pessoa_id e apaga em cascata com a conta; a pessoa vê, corrige e apaga (toada.ver_perfil, toada.salvar_perfil,
--   toada.apagar_perfil). Nada sobe antes do consentimento de saúde, e de 14 a 17 nada sobe antes de o responsável
--   confirmar (DEC-035).
-- De 14 a 17 anos (DEC-012, regulacao.md, seções 5 e 7): sem "perder gordura", sem peso-alvo, sem ritmo de perda, sem o
--   passo "Antes do déficit" e nunca déficit; os gatilhos recusam o que não vale nessa faixa, mesmo vindo de outro
--   caminho. Foto do corpo não tem lugar neste arquivo (e nunca terá para essa faixa: toada.exigir_adulto).
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. A regra de idade, reaproveitada por todo dado que só existe para 18 ou mais
-- ---------------------------------------------------------------------------------------------------------------
-- Recusa (com erro) quando a pessoa não tem 18 anos ou mais. Os gatilhos chamam; nada de 14 a 17 passa por baixo.
CREATE OR REPLACE FUNCTION toada.exigir_adulto(p_pessoa uuid, p_o_que text)
RETURNS void
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
BEGIN
  IF (SELECT toada.faixa_etaria(p.data_nascimento) FROM toada.pessoas p WHERE p.id = p_pessoa) IS DISTINCT FROM '18+' THEN
    RAISE EXCEPTION 'só_18_ou_mais: %', p_o_que USING ERRCODE = 'check_violation';
  END IF;
END
$fn$;
COMMENT ON FUNCTION toada.exigir_adulto(uuid, text) IS 'Recusa o dado que só existe de 18 anos em diante (DEC-012): de 14 a 17 não há perder gordura, peso-alvo, ritmo de perda, o passo "Antes do déficit" nem foto do corpo.';

-- ---------------------------------------------------------------------------------------------------------------
-- 2. O perfil: a rotina fora do treino (dados.md, seção 1)
-- ---------------------------------------------------------------------------------------------------------------
ALTER TABLE toada.pessoas ADD COLUMN IF NOT EXISTS rotina_trabalho text
  CHECK (rotina_trabalho IN ('sentado', 'em_pe', 'bracal'));
COMMENT ON COLUMN toada.pessoas.rotina_trabalho IS 'Quanto a pessoa se mexe fora do treino (passo 11 do começo): sentado, em_pe ou bracal. Usada pelo motor no gasto do dia.';

-- ---------------------------------------------------------------------------------------------------------------
-- 3. O corpo (dados.md, seção 2)
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.corpo (
  pessoa_id     uuid         PRIMARY KEY REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  sexo_calculo  text         CHECK (sexo_calculo IN ('masculino', 'feminino', 'nao_dizer')),
  altura_cm     numeric(4,1) CHECK (altura_cm BETWEEN 100 AND 250),
  altura_em     timestamptz,
  atualizado_em timestamptz  NOT NULL DEFAULT now()
);
COMMENT ON TABLE  toada.corpo IS 'O corpo que entra nas fórmulas (passo 10 do começo). Dado sensível. A pessoa vê, corrige e apaga em Você › Saúde e segurança.';
COMMENT ON COLUMN toada.corpo.pessoa_id IS 'A pessoa.';
COMMENT ON COLUMN toada.corpo.sexo_calculo IS 'O sexo usado só nas fórmulas de gasto: masculino, feminino ou nao_dizer (usa a média das duas). Decide também se a pergunta da gestação aparece.';
COMMENT ON COLUMN toada.corpo.altura_cm IS 'A altura em centímetros, para o gasto do dia e, de 14 a 17, o IMC por idade (só interno). De 14 a 17 é a única medida do corpo.';
COMMENT ON COLUMN toada.corpo.altura_em IS 'Quando a altura foi informada: de 14 a 17 o app pede de novo a cada 3 meses (crescimento, DEC-066).';
COMMENT ON COLUMN toada.corpo.atualizado_em IS 'A última mudança nesta linha.';

CREATE TABLE IF NOT EXISTS toada.pesagens (
  id        bigint       GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  pessoa_id uuid         NOT NULL REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  peso_kg   numeric(5,2) NOT NULL CHECK (peso_kg BETWEEN 25 AND 350),
  medido_em timestamptz  NOT NULL DEFAULT now(),
  fonte     text         NOT NULL DEFAULT 'pessoa' CHECK (fonte IN ('pessoa', 'polar')),
  criado_em timestamptz  NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS pesagens_pessoa ON toada.pesagens (pessoa_id, medido_em DESC);
COMMENT ON TABLE  toada.pesagens IS 'Cada pesagem, com data e hora (dados.md, peso). A primeira vem do passo 10 do começo, que aceita "não sei agora": aí não há pesagem e as metas esperam (DEC-027). Dado sensível.';
COMMENT ON COLUMN toada.pesagens.id IS 'O número da pesagem.';
COMMENT ON COLUMN toada.pesagens.pessoa_id IS 'A pessoa.';
COMMENT ON COLUMN toada.pesagens.peso_kg IS 'O peso em quilos, para o gasto do dia, as metas e a tendência.';
COMMENT ON COLUMN toada.pesagens.medido_em IS 'Quando a pessoa se pesou.';
COMMENT ON COLUMN toada.pesagens.fonte IS 'De onde veio: pessoa (digitou) ou polar (só o peso medido, DEC-082).';
COMMENT ON COLUMN toada.pesagens.criado_em IS 'Quando a linha entrou no banco.';

-- ---------------------------------------------------------------------------------------------------------------
-- 4. A saúde: a triagem, a gestação e o passo "Antes do déficit" (dados.md, seção 2; entrada.md, passos 12 e 13)
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.saude (
  pessoa_id              uuid        PRIMARY KEY REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  dor_peito              boolean     NOT NULL,
  tontura_desmaio        boolean     NOT NULL,
  problema_coracao       boolean     NOT NULL,
  pressao_sem_controle   boolean     NOT NULL,
  medico_evitar          boolean     NOT NULL,
  osso_articulacao       boolean     NOT NULL,
  outra_cronica          boolean     NOT NULL,
  remedio_cronico        boolean     NOT NULL,
  doenca_renal           boolean     NOT NULL,
  liberacao_medica       text        CHECK (liberacao_medica IN ('tem', 'ainda_nao')),
  gestacao               text        NOT NULL DEFAULT 'nao' CHECK (gestacao IN ('nao', 'gravida', 'amamentando', 'pos_parto')),
  gestacao_data          date,
  diabetes_insulina      text        CHECK (diabetes_insulina IN ('sim', 'nao', 'nao_dizer')),
  remedio_emagrecer      text        CHECK (remedio_emagrecer IN ('sim', 'nao', 'nao_dizer')),
  historico_ta           text        CHECK (historico_ta IN ('sim', 'nao', 'nao_dizer')),
  atualizada_em          timestamptz NOT NULL DEFAULT now(),
  CHECK (gestacao <> 'nao' OR gestacao_data IS NULL)
);
COMMENT ON TABLE  toada.saude IS 'As respostas de saúde do começo (passos 12 e 13): a triagem própria do Toada (não é a PAR-Q+, Q-152), a gestação e o "Antes do déficit". Do dicionário (dados.md): a `triagem_seguranca` são as colunas 1 a 9; da `condicoes_saude`, o começo pergunta só a doença renal (triagem 9) e o diabetes com insulina; da `medicamentos_relevantes`, só o remédio para emagrecer (DEC-130). O resto das duas listas entra com o "Antes do uso" e com Você › Saúde e segurança, em PR próprio. Dado sensível; só o motor e o personal usam, nunca a área do administrador. A pessoa vê, corrige e apaga em Você › Saúde e segurança (V6).';
COMMENT ON COLUMN toada.saude.pessoa_id IS 'A pessoa.';
COMMENT ON COLUMN toada.saude.dor_peito IS 'Triagem 1: dor no peito. Sim leva ao pedido de liberação médica (modo cuidado até lá).';
COMMENT ON COLUMN toada.saude.tontura_desmaio IS 'Triagem 2: tontura ou desmaio. Sim leva ao pedido de liberação médica.';
COMMENT ON COLUMN toada.saude.problema_coracao IS 'Triagem 3: problema no coração. Sim leva ao pedido de liberação médica.';
COMMENT ON COLUMN toada.saude.pressao_sem_controle IS 'Triagem 4: pressão alta sem controle. Sim leva ao pedido de liberação médica; o app nunca sugere sal.';
COMMENT ON COLUMN toada.saude.medico_evitar IS 'Triagem 5: um médico já disse para evitar exercício. Sim leva ao pedido de liberação médica.';
COMMENT ON COLUMN toada.saude.osso_articulacao IS 'Triagem 6: problema nos ossos ou nas articulações que piora com exercício. Sim leva ao pedido de liberação médica.';
COMMENT ON COLUMN toada.saude.outra_cronica IS 'Triagem 7: outra doença crônica diagnosticada (DEC-061). Sim leva ao pedido de liberação médica.';
COMMENT ON COLUMN toada.saude.remedio_cronico IS 'Triagem 8: remédio para doença crônica (DEC-061). Sim leva ao pedido de liberação médica.';
COMMENT ON COLUMN toada.saude.doenca_renal IS 'Triagem 9: doença renal (DEC-068). Sim: sem déficit, sem meta de proteína e sem meta de água; o app nunca sugere sal nem proteína alta.';
COMMENT ON COLUMN toada.saude.liberacao_medica IS 'Só quando alguma das triagens 1 a 8 é sim ou na gestação (aí, a liberação de quem acompanha a gestação, DEC-131): tem (segue com a proposta) ou ainda_nao (modo cuidado: sem números de déficit, cargas nem intensidade). Vazio sem nenhum dos dois.';
COMMENT ON COLUMN toada.saude.gestacao IS 'nao, gravida, amamentando ou pos_parto. Só perguntada com sexo_calculo feminino ou nao_dizer (também de 14 a 17). Diferente de nao: nunca déficit nem meta de perda; sem meta de calorias fora do Modo profissional (DEC-054); indica obstetra e nutricionista.';
COMMENT ON COLUMN toada.saude.gestacao_data IS 'A data prevista do parto (gravida) ou a do parto (amamentando, pos_parto), para a Dani falar da fase certa e lembrar de confirmar se ainda vale. As regras da gestação só saem quando a pessoa muda a gestacao para nao (o lado seguro).';
COMMENT ON COLUMN toada.saude.diabetes_insulina IS 'Antes do déficit 1 (só 18 ou mais com perder gordura): tem diabetes e usa insulina? sim, nao ou nao_dizer. Sim: sem déficit (limite fixo 11) e indica o médico.';
COMMENT ON COLUMN toada.saude.remedio_emagrecer IS 'Antes do déficit 2 (só 18 ou mais com perder gordura): usa remédio para emagrecer? sim, nao ou nao_dizer. Sim: meta sem déficit extra além do remédio; indica o médico que receitou.';
COMMENT ON COLUMN toada.saude.historico_ta IS 'Antes do déficit 3 (só 18 ou mais com perder gordura): já teve ou trata transtorno alimentar? sim, nao ou nao_dizer. Sim: sem déficit (limite fixo 11) e sem calorias à vista por padrão; indica profissional.';
COMMENT ON COLUMN toada.saude.atualizada_em IS 'A última mudança nesta linha.';

-- ---------------------------------------------------------------------------------------------------------------
-- 5. Os objetivos e o treino que a pessoa quer (dados.md, seções 1 e 3; entrada.md, passos 5 a 9)
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.objetivos (
  pessoa_id      uuid        PRIMARY KEY REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  objetivo       text        NOT NULL CHECK (objetivo IN ('saude', 'perder_gordura', 'ganhar_massa', 'corrida_bike', 'manter')),
  modalidades    text[]      NOT NULL CHECK (cardinality(modalidades) BETWEEN 1 AND 4
                               AND modalidades <@ ARRAY['musculacao', 'corrida', 'caminhada', 'bike']),
  local_treino   text        CHECK (local_treino IN ('academia_completa', 'academia_pequena', 'casa', 'ar_livre')),
  dias_treino    smallint    NOT NULL CHECK (dias_treino BETWEEN 1 AND 7),
  peso_alvo_kg   numeric(5,2) CHECK (peso_alvo_kg BETWEEN 25 AND 350),
  ritmo_objetivo text        CHECK (ritmo_objetivo IN ('devagar', 'moderado')),
  atualizado_em  timestamptz NOT NULL DEFAULT now(),
  CHECK ((local_treino IS NULL) = NOT ('musculacao' = ANY (modalidades)))
);
COMMENT ON TABLE  toada.objetivos IS 'O objetivo e o treino que a pessoa quer (passos 5, 6, 8 e 9 do começo). A pessoa vê, corrige e apaga em Você › Objetivo (V3).';
COMMENT ON COLUMN toada.objetivos.pessoa_id IS 'A pessoa.';
COMMENT ON COLUMN toada.objetivos.objetivo IS 'O principal: saude, perder_gordura (só 18 ou mais), ganhar_massa, corrida_bike ou manter. Muda as metas e o plano. Dado sensível.';
COMMENT ON COLUMN toada.objetivos.modalidades IS 'O que a pessoa faz ou quer fazer: musculacao, corrida, caminhada, bike (uma ou mais). Escolhe o modelo da primeira semana.';
COMMENT ON COLUMN toada.objetivos.local_treino IS 'Onde treina musculação: academia_completa, academia_pequena, casa ou ar_livre. Só existe com musculação (DEC-061); escolhe os exercícios.';
COMMENT ON COLUMN toada.objetivos.dias_treino IS 'Quantos dias por semana dá para treinar (1 a 7). Monta a semana do plano.';
COMMENT ON COLUMN toada.objetivos.peso_alvo_kg IS 'O peso que a pessoa quer, se quiser dizer (Aos poucos). Nunca de 14 a 17 anos. Dado sensível.';
COMMENT ON COLUMN toada.objetivos.ritmo_objetivo IS 'devagar (padrão) ou moderado, dentro das faixas seguras. Nunca de 14 a 17 anos.';
COMMENT ON COLUMN toada.objetivos.atualizado_em IS 'A última mudança nesta linha.';

CREATE TABLE IF NOT EXISTS toada.experiencias (
  pessoa_id            uuid        NOT NULL REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  modalidade           text        NOT NULL CHECK (modalidade IN ('musculacao', 'corrida', 'caminhada', 'bike')),
  experiencia          text        NOT NULL CHECK (experiencia IN ('comecando', 'voltando', 'ja_treina')),
  maior_treino_recente text,
  atualizada_em        timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (pessoa_id, modalidade),
  CHECK (CASE modalidade
           WHEN 'corrida' THEN coalesce(maior_treino_recente IN ('nenhum', 'ate_3km', '3_5km', '5_10km', '10_21km', 'mais_21km'), false)
           WHEN 'bike'    THEN coalesce(maior_treino_recente IN ('nenhum', 'ate_30min', '30min_1h', '1_2h', '2_3h', 'mais_3h'), false)
           ELSE maior_treino_recente IS NULL END)
);
COMMENT ON TABLE  toada.experiencias IS 'A experiência em cada modalidade marcada (passo 7 do começo, DEC-061). Corrigida depois pelas cargas e ritmos das primeiras sessões.';
COMMENT ON COLUMN toada.experiencias.pessoa_id IS 'A pessoa.';
COMMENT ON COLUMN toada.experiencias.modalidade IS 'A modalidade: musculacao, corrida, caminhada ou bike.';
COMMENT ON COLUMN toada.experiencias.experiencia IS 'comecando, voltando (depois de um tempo) ou ja_treina. Escolhe o volume e a progressão do plano.';
COMMENT ON COLUMN toada.experiencias.maior_treino_recente IS 'Só corrida e bike, e obrigatório nelas (Q-099, Q-101), por faixa: corrida em distância (nenhum, ate_3km, 3_5km, 5_10km, 10_21km, mais_21km), bike em tempo (nenhum, ate_30min, 30min_1h, 1_2h, 2_3h, mais_3h). Dá o ponto de partida do longão.';
COMMENT ON COLUMN toada.experiencias.atualizada_em IS 'A última mudança nesta linha.';

-- ---------------------------------------------------------------------------------------------------------------
-- 6. Os gatilhos de 14 a 17 anos: o que não existe nessa faixa não entra, venha de onde vier (DEC-012)
-- ---------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION toada.objetivos_faixa()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
BEGIN
  IF NEW.objetivo = 'perder_gordura' THEN PERFORM toada.exigir_adulto(NEW.pessoa_id, 'perder_gordura'); END IF;
  IF NEW.peso_alvo_kg IS NOT NULL THEN PERFORM toada.exigir_adulto(NEW.pessoa_id, 'peso_alvo'); END IF;
  IF NEW.ritmo_objetivo IS NOT NULL THEN PERFORM toada.exigir_adulto(NEW.pessoa_id, 'ritmo_objetivo'); END IF;
  NEW.atualizado_em := now();
  RETURN NEW;
END
$fn$;
COMMENT ON FUNCTION toada.objetivos_faixa() IS 'Gatilho de toada.objetivos: perder gordura, peso-alvo e ritmo de perda só de 18 anos em diante (DEC-012).';
DROP TRIGGER IF EXISTS objetivos_faixa ON toada.objetivos;
CREATE TRIGGER objetivos_faixa BEFORE INSERT OR UPDATE ON toada.objetivos
  FOR EACH ROW EXECUTE FUNCTION toada.objetivos_faixa();

CREATE OR REPLACE FUNCTION toada.saude_faixa()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
BEGIN
  -- O passo "Antes do déficit" só existe para quem escolheu perder gordura, e por isso nunca de 14 a 17 (DEC-061).
  IF NEW.diabetes_insulina IS NOT NULL OR NEW.remedio_emagrecer IS NOT NULL OR NEW.historico_ta IS NOT NULL THEN
    PERFORM toada.exigir_adulto(NEW.pessoa_id, 'antes_do_deficit');
  END IF;
  -- A gestação só é perguntada com o sexo usado nas fórmulas feminino ou "prefiro não dizer".
  IF NEW.gestacao <> 'nao' AND (SELECT c.sexo_calculo FROM toada.corpo c WHERE c.pessoa_id = NEW.pessoa_id) = 'masculino' THEN
    RAISE EXCEPTION 'gestacao_sem_sexo: a gestação só vale com sexo_calculo feminino ou nao_dizer' USING ERRCODE = 'check_violation';
  END IF;
  -- A liberação médica só existe quando alguma das triagens 1 a 8 é sim, ou na gestação (DEC-131).
  IF NOT (NEW.dor_peito OR NEW.tontura_desmaio OR NEW.problema_coracao OR NEW.pressao_sem_controle OR NEW.medico_evitar
          OR NEW.osso_articulacao OR NEW.outra_cronica OR NEW.remedio_cronico OR NEW.gestacao <> 'nao') THEN
    NEW.liberacao_medica := NULL;
  END IF;
  NEW.atualizada_em := now();
  RETURN NEW;
END
$fn$;
COMMENT ON FUNCTION toada.saude_faixa() IS 'Gatilho de toada.saude: o "Antes do déficit" só de 18 anos em diante, a gestação só com sexo_calculo feminino ou nao_dizer, e a liberação médica só com triagem marcada ou na gestação.';
DROP TRIGGER IF EXISTS saude_faixa ON toada.saude;
CREATE TRIGGER saude_faixa BEFORE INSERT OR UPDATE ON toada.saude
  FOR EACH ROW EXECUTE FUNCTION toada.saude_faixa();

-- O sexo das fórmulas que vira masculino tira a gestação, venha de onde vier (a pergunta não existe para ele).
CREATE OR REPLACE FUNCTION toada.corpo_sexo()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
BEGIN
  IF NEW.sexo_calculo = 'masculino' THEN
    UPDATE toada.saude SET gestacao = 'nao', gestacao_data = NULL WHERE pessoa_id = NEW.pessoa_id AND gestacao <> 'nao';
  END IF;
  RETURN NULL;
END
$fn$;
COMMENT ON FUNCTION toada.corpo_sexo() IS 'Gatilho de toada.corpo: com o sexo_calculo masculino, a gestação volta a nao.';
DROP TRIGGER IF EXISTS corpo_sexo ON toada.corpo;
CREATE TRIGGER corpo_sexo AFTER INSERT OR UPDATE OF sexo_calculo ON toada.corpo
  FOR EACH ROW EXECUTE FUNCTION toada.corpo_sexo();

-- A data de nascimento corrigida para menos de 18 (a aferição de idade, DEC-035) tira o que só existe para adultos:
-- perder gordura vira saúde, e o peso-alvo, o ritmo de perda e o "Antes do déficit" saem.
CREATE OR REPLACE FUNCTION toada.pessoas_faixa()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
BEGIN
  IF toada.faixa_etaria(NEW.data_nascimento) IS DISTINCT FROM '18+' THEN
    UPDATE toada.objetivos SET objetivo = CASE WHEN objetivo = 'perder_gordura' THEN 'saude' ELSE objetivo END,
                               peso_alvo_kg = NULL, ritmo_objetivo = NULL
     WHERE pessoa_id = NEW.id AND (objetivo = 'perder_gordura' OR peso_alvo_kg IS NOT NULL OR ritmo_objetivo IS NOT NULL);
    UPDATE toada.saude SET diabetes_insulina = NULL, remedio_emagrecer = NULL, historico_ta = NULL
     WHERE pessoa_id = NEW.id AND (diabetes_insulina IS NOT NULL OR remedio_emagrecer IS NOT NULL OR historico_ta IS NOT NULL);
  END IF;
  RETURN NULL;
END
$fn$;
COMMENT ON FUNCTION toada.pessoas_faixa() IS 'Gatilho de toada.pessoas: quem passa a ter menos de 18 anos perde o que só existe para adultos (DEC-012).';
DROP TRIGGER IF EXISTS pessoas_faixa ON toada.pessoas;
CREATE TRIGGER pessoas_faixa AFTER UPDATE OF data_nascimento ON toada.pessoas
  FOR EACH ROW EXECUTE FUNCTION toada.pessoas_faixa();

-- ---------------------------------------------------------------------------------------------------------------
-- 6b. O histórico do que mudou (dados.md, coluna "Muda": S quer dizer que o histórico fica)
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.historico_perfil (
  id         bigint      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  pessoa_id  uuid        NOT NULL REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  parte      text        NOT NULL CHECK (parte IN ('rotina', 'corpo', 'objetivos', 'experiencias', 'saude')),
  antes      jsonb       NOT NULL,
  origem     text        NOT NULL CHECK (origem IN ('comeco', 'correcao', 'sistema')),
  trocado_em timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS historico_perfil_pessoa ON toada.historico_perfil (pessoa_id, parte, trocado_em DESC);
COMMENT ON TABLE  toada.historico_perfil IS 'Como cada parte do perfil era antes de mudar (dados.md, "Muda": S): o objetivo, as modalidades, os dias, a experiência, a rotina, o corpo, a triagem, a gestação e o "Antes do déficit". Serve para a pessoa e a Dani verem a evolução e para o "Meus dados". Dado sensível; a pessoa vê (toada.ver_perfil) e apaga junto com a parte (toada.apagar_perfil); apaga em cascata com a conta.';
COMMENT ON COLUMN toada.historico_perfil.id IS 'O número da mudança.';
COMMENT ON COLUMN toada.historico_perfil.pessoa_id IS 'A pessoa.';
COMMENT ON COLUMN toada.historico_perfil.parte IS 'Qual parte mudou: rotina, corpo, objetivos, experiencias ou saude.';
COMMENT ON COLUMN toada.historico_perfil.antes IS 'A linha como era antes da mudança (sem a pessoa_id).';
COMMENT ON COLUMN toada.historico_perfil.origem IS 'Quem mudou: comeco ou correcao (a pessoa, pelo workflow 11) ou sistema (uma regra do banco, como a idade).';
COMMENT ON COLUMN toada.historico_perfil.trocado_em IS 'Quando mudou.';

CREATE OR REPLACE FUNCTION toada.guardar_historico()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_antes  jsonb := to_jsonb(OLD) - 'pessoa_id' - 'atualizado_em' - 'atualizada_em';
  v_depois jsonb := to_jsonb(NEW) - 'pessoa_id' - 'atualizado_em' - 'atualizada_em';
  v_pessoa uuid;
BEGIN
  IF TG_ARGV[0] = 'rotina' THEN
    IF OLD.rotina_trabalho IS NOT DISTINCT FROM NEW.rotina_trabalho OR OLD.rotina_trabalho IS NULL THEN RETURN NULL; END IF;
    v_antes := jsonb_build_object('rotina_trabalho', OLD.rotina_trabalho);
    v_pessoa := OLD.id;
  ELSE
    IF v_antes = v_depois THEN RETURN NULL; END IF;
    v_pessoa := (to_jsonb(OLD) ->> 'pessoa_id')::uuid;
  END IF;
  INSERT INTO toada.historico_perfil (pessoa_id, parte, antes, origem)
  VALUES (v_pessoa, TG_ARGV[0], v_antes, coalesce(nullif(current_setting('toada.origem', true), ''), 'sistema'));
  RETURN NULL;
END
$fn$;
COMMENT ON FUNCTION toada.guardar_historico() IS 'Gatilho: guarda em toada.historico_perfil a linha como era antes de cada mudança de verdade (o argumento diz a parte).';
DROP TRIGGER IF EXISTS historico_rotina ON toada.pessoas;
CREATE TRIGGER historico_rotina AFTER UPDATE OF rotina_trabalho ON toada.pessoas FOR EACH ROW EXECUTE FUNCTION toada.guardar_historico('rotina');
DROP TRIGGER IF EXISTS historico_corpo ON toada.corpo;
CREATE TRIGGER historico_corpo AFTER UPDATE ON toada.corpo FOR EACH ROW EXECUTE FUNCTION toada.guardar_historico('corpo');
DROP TRIGGER IF EXISTS historico_objetivos ON toada.objetivos;
CREATE TRIGGER historico_objetivos AFTER UPDATE ON toada.objetivos FOR EACH ROW EXECUTE FUNCTION toada.guardar_historico('objetivos');
DROP TRIGGER IF EXISTS historico_experiencias ON toada.experiencias;
CREATE TRIGGER historico_experiencias AFTER UPDATE ON toada.experiencias FOR EACH ROW EXECUTE FUNCTION toada.guardar_historico('experiencias');
DROP TRIGGER IF EXISTS historico_saude ON toada.saude;
CREATE TRIGGER historico_saude AFTER UPDATE ON toada.saude FOR EACH ROW EXECUTE FUNCTION toada.guardar_historico('saude');

-- ---------------------------------------------------------------------------------------------------------------
-- 7. O que o motor nunca propõe para a pessoa (regulacao.md, seção 7; entrada.md, "Quando a triagem pede cuidado")
-- ---------------------------------------------------------------------------------------------------------------
-- Devolve as travas que valem agora, com os motivos. Sem triagem respondida, fica no modo cuidado.
CREATE OR REPLACE FUNCTION toada.restricoes(p_pessoa uuid)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_faixa  text;
  v_s      toada.saude%ROWTYPE;
  v_tem    boolean;
  v_obj    text;
  v_mot    text[] := '{}';
  v_sem_deficit boolean := false;
  v_sem_extra   boolean := false;
  v_sem_cal     boolean := false;
  v_sem_prot    boolean := false;
  v_cuidado     boolean := false;
  v_gest        boolean := false;
  v_prot_alta   boolean := false;
  v_jejum       boolean := false;
  -- A condicoes_saude inteira ainda não é perguntada (só a doença renal e o diabetes com insulina, no começo); ela
  -- entra com o "Antes do uso". Até lá, a sugestão de sal nunca existe (motor.md, "Sal").
  v_condicoes_respondidas constant boolean := false;
BEGIN
  SELECT toada.faixa_etaria(p.data_nascimento) INTO v_faixa FROM toada.pessoas p WHERE p.id = p_pessoa;
  IF v_faixa IS NULL THEN RETURN NULL; END IF;
  SELECT * INTO v_s FROM toada.saude s WHERE s.pessoa_id = p_pessoa;
  v_tem := FOUND;
  SELECT o.objetivo INTO v_obj FROM toada.objetivos o WHERE o.pessoa_id = p_pessoa;

  IF v_faixa = '14-17' THEN
    v_sem_deficit := true; v_sem_cal := true; v_mot := array_append(v_mot, 'adolescente');
  END IF;
  IF NOT v_tem THEN
    v_cuidado := true; v_mot := array_append(v_mot, 'sem_triagem');
  ELSE
    IF (v_s.dor_peito OR v_s.tontura_desmaio OR v_s.problema_coracao OR v_s.pressao_sem_controle OR v_s.medico_evitar
        OR v_s.osso_articulacao OR v_s.outra_cronica OR v_s.remedio_cronico) AND v_s.liberacao_medica IS DISTINCT FROM 'tem' THEN
      v_cuidado := true; v_mot := array_append(v_mot, 'sem_liberacao_medica');
    END IF;
    -- Gestação (regulacao.md, 6.5; DEC-054, DEC-131): nunca déficit, sem calorias à vista fora do Modo profissional,
    -- sem proteína alta, e o treino só com a liberação de quem acompanha a gestação (até lá, o modo cuidado).
    IF v_s.gestacao <> 'nao' THEN
      v_sem_deficit := true; v_sem_cal := true; v_gest := true; v_prot_alta := true; v_mot := array_append(v_mot, 'gestacao');
      IF v_s.liberacao_medica IS DISTINCT FROM 'tem' THEN
        v_cuidado := true; v_mot := array_append(v_mot, 'gestacao_sem_liberacao');
      END IF;
    END IF;
    IF v_s.doenca_renal THEN
      v_sem_deficit := true; v_sem_prot := true; v_prot_alta := true; v_mot := array_append(v_mot, 'doenca_renal');
    END IF;
    IF v_s.diabetes_insulina = 'sim' THEN
      v_sem_deficit := true; v_prot_alta := true; v_jejum := true; v_mot := array_append(v_mot, 'diabetes_insulina');
    END IF;
    IF v_s.historico_ta = 'sim' THEN v_sem_deficit := true; v_sem_cal := true; v_mot := array_append(v_mot, 'historico_ta'); END IF;
    IF v_s.remedio_emagrecer = 'sim' THEN v_sem_extra := true; v_mot := array_append(v_mot, 'remedio_emagrecer'); END IF;
  END IF;
  -- Quem perde gordura sem ter respondido o "Antes do déficit" ainda não recebe déficit.
  IF v_obj = 'perder_gordura' AND (NOT v_tem OR v_s.historico_ta IS NULL OR v_s.diabetes_insulina IS NULL OR v_s.remedio_emagrecer IS NULL) THEN
    v_sem_deficit := true; v_mot := array_append(v_mot, 'antes_do_deficit_sem_resposta');
  END IF;

  RETURN jsonb_build_object(
    'faixa_etaria', v_faixa,
    'sem_deficit', v_sem_deficit,             -- nunca déficit (14 a 17, gestação, rins, insulina, TA)
    'sem_deficit_extra', v_sem_extra,         -- remédio para emagrecer: nada além do que o remédio faz
    'sem_calorias_a_vista', v_sem_cal,        -- 14 a 17, gestação fora do Modo profissional (DEC-054) e TA
    'sem_meta_proteina_agua', v_sem_prot,     -- doença renal (DEC-068)
    'sem_proteina_alta', v_prot_alta,         -- gestação, doença renal e insulina (motor.md)
    'sem_jejum', v_jejum,                     -- insulina (DEC-022)
    -- Sal (motor.md, DEC-029): nunca de 14 a 17, sem a condicoes_saude respondida, na gestação, com pressão sem
    -- controle, doença renal, problema no coração ou diabetes com insulina.
    'sem_sal', NOT v_condicoes_respondidas OR v_faixa <> '18+' OR NOT v_tem OR v_gest OR v_s.doenca_renal
               OR v_s.pressao_sem_controle OR v_s.problema_coracao OR v_s.diabetes_insulina = 'sim',
    'modo_cuidado', v_cuidado,                -- sem números de déficit, cargas nem intensidade
    'gestacao', v_gest,
    'motivos', to_jsonb(v_mot));
END
$fn$;
COMMENT ON FUNCTION toada.restricoes(uuid) IS 'O que o motor e a Dani nunca propõem para a pessoa agora, com os motivos (regulacao.md, seção 7): sem déficit, sem déficit extra, sem calorias à vista, sem meta de proteína e água, sem proteína alta, sem jejum, sem sal e o modo cuidado. Sem triagem respondida, ou com triagem marcada ou gestação sem liberação, modo cuidado.';

-- ---------------------------------------------------------------------------------------------------------------
-- 8. Gravar, mostrar e apagar (a pessoa vê, corrige e apaga tudo)
-- ---------------------------------------------------------------------------------------------------------------
-- Grava as respostas do começo ou uma correção. Só as chaves que vierem mudam; o resto fica. Devolve ok e as
-- restrições, ou ok false e o motivo (aguardando_responsavel, sem_consentimento, dado_invalido, so_18_ou_mais).
CREATE OR REPLACE FUNCTION toada.salvar_perfil(p_pessoa uuid, p_dados jsonb, p_origem text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_p     record;
  v_d     jsonb := coalesce(p_dados, '{}'::jsonb);
  v_c     jsonb;
  v_s     jsonb;
  v_o     jsonb;
  v_mod   text[];
  v_e     jsonb;
  v_peso  numeric;
BEGIN
  IF p_origem NOT IN ('comeco', 'correcao') OR p_origem IS NULL THEN RAISE EXCEPTION 'origem inválida'; END IF;
  IF jsonb_typeof(v_d) <> 'object'
     OR (v_d ? 'corpo' AND jsonb_typeof(v_d -> 'corpo') <> 'object')
     OR (v_d ? 'objetivos' AND (jsonb_typeof(v_d -> 'objetivos') <> 'object' OR jsonb_typeof(v_d -> 'objetivos' -> 'modalidades') IS DISTINCT FROM 'array'))
     OR (v_d ? 'saude' AND jsonb_typeof(v_d -> 'saude') <> 'object')
     OR (v_d ? 'consentimento_saude' AND jsonb_typeof(v_d -> 'consentimento_saude') <> 'object') THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido');
  END IF;
  SELECT p.id, p.estado, toada.faixa_etaria(p.data_nascimento) AS faixa INTO v_p FROM toada.pessoas p WHERE p.id = p_pessoa FOR UPDATE;
  IF NOT FOUND OR v_p.estado = 'excluindo' OR v_p.faixa = 'menos_de_14' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sem_conta');
  END IF;
  -- De 14 a 17, nada sobe antes de o responsável confirmar (entrada.md, DEC-035): fica no aparelho.
  IF v_p.estado = 'aguardando_responsavel' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'aguardando_responsavel');
  END IF;

  -- Quem mudou, para o histórico (toada.guardar_historico): vale só nesta transação.
  PERFORM set_config('toada.origem', p_origem, true);

  BEGIN
    -- O consentimento de saúde (passo 3): vem no começo, e sem ele nenhum dado de saúde é gravado.
    IF v_d ? 'consentimento_saude' THEN
      IF NOT (v_d -> 'consentimento_saude' ? 'versao') OR length(coalesce(v_d -> 'consentimento_saude' ->> 'versao', '')) NOT BETWEEN 1 AND 40 THEN
        RAISE EXCEPTION 'dado_invalido' USING ERRCODE = 'TD001';
      END IF;
      IF NOT EXISTS (SELECT 1 FROM toada.consentimentos_atuais a WHERE a.pessoa_id = p_pessoa AND a.tipo = 'saude' AND a.dado
                       AND a.versao_texto = v_d -> 'consentimento_saude' ->> 'versao') THEN
        INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto) VALUES (p_pessoa, 'saude', true, v_d -> 'consentimento_saude' ->> 'versao');
      END IF;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM toada.consentimentos_atuais a WHERE a.pessoa_id = p_pessoa AND a.tipo = 'saude' AND a.dado) THEN
      RAISE EXCEPTION 'sem_consentimento' USING ERRCODE = 'TD001';
    END IF;

    IF v_d ? 'nome' THEN
      IF length(trim(coalesce(v_d ->> 'nome', ''))) NOT BETWEEN 1 AND 60 THEN RAISE EXCEPTION 'dado_invalido' USING ERRCODE = 'TD001'; END IF;
      UPDATE toada.pessoas SET nome = trim(v_d ->> 'nome'), atualizada_em = now() WHERE id = p_pessoa;
    END IF;
    IF v_d ? 'rotina_trabalho' THEN
      UPDATE toada.pessoas SET rotina_trabalho = v_d ->> 'rotina_trabalho', atualizada_em = now() WHERE id = p_pessoa;
    END IF;

    -- O corpo (passo 10). O peso é opcional ("não sei agora").
    IF v_d ? 'corpo' THEN
      v_c := v_d -> 'corpo';
      INSERT INTO toada.corpo (pessoa_id, sexo_calculo, altura_cm, altura_em)
      VALUES (p_pessoa, v_c ->> 'sexo_calculo', (v_c ->> 'altura_cm')::numeric, CASE WHEN v_c ? 'altura_cm' THEN now() END)
      ON CONFLICT (pessoa_id) DO UPDATE SET
        sexo_calculo = CASE WHEN v_c ? 'sexo_calculo' THEN EXCLUDED.sexo_calculo ELSE toada.corpo.sexo_calculo END,
        altura_cm    = CASE WHEN v_c ? 'altura_cm' THEN EXCLUDED.altura_cm ELSE toada.corpo.altura_cm END,
        altura_em    = CASE WHEN v_c ? 'altura_cm' THEN now() ELSE toada.corpo.altura_em END,
        atualizado_em = now();
      IF v_c ? 'peso_kg' AND v_c ->> 'peso_kg' IS NOT NULL THEN
        v_peso := (v_c ->> 'peso_kg')::numeric;
        INSERT INTO toada.pesagens (pessoa_id, peso_kg) VALUES (p_pessoa, v_peso);
      END IF;
    END IF;

    -- O objetivo, as modalidades, onde treina e os dias (passos 5, 6, 8 e 9).
    IF v_d ? 'objetivos' THEN
      v_o := v_d -> 'objetivos';
      -- O peso-alvo e o ritmo de perda só existem com perder gordura: mandados com outro objetivo, é pedido errado.
      IF (v_o ->> 'objetivo') IS DISTINCT FROM 'perder_gordura' AND (v_o ->> 'peso_alvo_kg' IS NOT NULL OR v_o ->> 'ritmo_objetivo' IS NOT NULL) THEN
        RAISE EXCEPTION 'dado_invalido' USING ERRCODE = 'TD001';
      END IF;
      SELECT coalesce(array_agg(DISTINCT x ORDER BY x), '{}') INTO v_mod FROM jsonb_array_elements_text(coalesce(v_o -> 'modalidades', '[]')) x;
      INSERT INTO toada.objetivos (pessoa_id, objetivo, modalidades, local_treino, dias_treino, peso_alvo_kg, ritmo_objetivo)
      VALUES (p_pessoa, v_o ->> 'objetivo', v_mod, v_o ->> 'local_treino', (v_o ->> 'dias_treino')::smallint,
              (v_o ->> 'peso_alvo_kg')::numeric, v_o ->> 'ritmo_objetivo')
      ON CONFLICT (pessoa_id) DO UPDATE SET
        objetivo = EXCLUDED.objetivo, modalidades = EXCLUDED.modalidades, local_treino = EXCLUDED.local_treino,
        dias_treino = EXCLUDED.dias_treino,
        peso_alvo_kg = CASE WHEN v_o ? 'peso_alvo_kg' THEN EXCLUDED.peso_alvo_kg ELSE toada.objetivos.peso_alvo_kg END,
        ritmo_objetivo = CASE WHEN v_o ? 'ritmo_objetivo' THEN EXCLUDED.ritmo_objetivo ELSE toada.objetivos.ritmo_objetivo END;
      -- Quem deixa de perder gordura: o peso-alvo e o ritmo de perda saem junto.
      UPDATE toada.objetivos SET peso_alvo_kg = NULL, ritmo_objetivo = NULL
       WHERE pessoa_id = p_pessoa AND objetivo <> 'perder_gordura' AND (peso_alvo_kg IS NOT NULL OR ritmo_objetivo IS NOT NULL);
      -- A experiência só das modalidades que ficaram (passo 7).
      DELETE FROM toada.experiencias WHERE pessoa_id = p_pessoa AND NOT (modalidade = ANY (v_mod));
    END IF;
    IF v_d ? 'experiencias' THEN
      IF jsonb_typeof(v_d -> 'experiencias') <> 'array' THEN RAISE EXCEPTION 'dado_invalido' USING ERRCODE = 'TD001'; END IF;
      FOR v_e IN SELECT * FROM jsonb_array_elements(v_d -> 'experiencias') LOOP
        IF jsonb_typeof(v_e) <> 'object' THEN RAISE EXCEPTION 'dado_invalido' USING ERRCODE = 'TD001'; END IF;
        IF NOT EXISTS (SELECT 1 FROM toada.objetivos o WHERE o.pessoa_id = p_pessoa AND (v_e ->> 'modalidade') = ANY (o.modalidades)) THEN
          RAISE EXCEPTION 'dado_invalido' USING ERRCODE = 'TD001';
        END IF;
        INSERT INTO toada.experiencias (pessoa_id, modalidade, experiencia, maior_treino_recente)
        VALUES (p_pessoa, v_e ->> 'modalidade', v_e ->> 'experiencia', v_e ->> 'maior_treino_recente')
        ON CONFLICT (pessoa_id, modalidade) DO UPDATE SET experiencia = EXCLUDED.experiencia,
          maior_treino_recente = EXCLUDED.maior_treino_recente, atualizada_em = now();
      END LOOP;
    END IF;

    -- A triagem, a gestação e o "Antes do déficit" (passos 12 e 13). A triagem vem inteira; o resto, se vier.
    IF v_d ? 'saude' THEN
      v_s := v_d -> 'saude';
      INSERT INTO toada.saude (pessoa_id, dor_peito, tontura_desmaio, problema_coracao, pressao_sem_controle, medico_evitar,
                               osso_articulacao, outra_cronica, remedio_cronico, doenca_renal, liberacao_medica, gestacao,
                               gestacao_data, diabetes_insulina, remedio_emagrecer, historico_ta)
      VALUES (p_pessoa, (v_s ->> 'dor_peito')::boolean, (v_s ->> 'tontura_desmaio')::boolean, (v_s ->> 'problema_coracao')::boolean,
              (v_s ->> 'pressao_sem_controle')::boolean, (v_s ->> 'medico_evitar')::boolean, (v_s ->> 'osso_articulacao')::boolean,
              (v_s ->> 'outra_cronica')::boolean, (v_s ->> 'remedio_cronico')::boolean, (v_s ->> 'doenca_renal')::boolean,
              v_s ->> 'liberacao_medica', coalesce(v_s ->> 'gestacao', 'nao'), (v_s ->> 'gestacao_data')::date,
              v_s ->> 'diabetes_insulina', v_s ->> 'remedio_emagrecer', v_s ->> 'historico_ta')
      ON CONFLICT (pessoa_id) DO UPDATE SET
        dor_peito = EXCLUDED.dor_peito, tontura_desmaio = EXCLUDED.tontura_desmaio, problema_coracao = EXCLUDED.problema_coracao,
        pressao_sem_controle = EXCLUDED.pressao_sem_controle, medico_evitar = EXCLUDED.medico_evitar,
        osso_articulacao = EXCLUDED.osso_articulacao, outra_cronica = EXCLUDED.outra_cronica,
        remedio_cronico = EXCLUDED.remedio_cronico, doenca_renal = EXCLUDED.doenca_renal,
        liberacao_medica = EXCLUDED.liberacao_medica, gestacao = EXCLUDED.gestacao, gestacao_data = EXCLUDED.gestacao_data,
        diabetes_insulina = CASE WHEN v_s ? 'diabetes_insulina' THEN EXCLUDED.diabetes_insulina ELSE toada.saude.diabetes_insulina END,
        remedio_emagrecer = CASE WHEN v_s ? 'remedio_emagrecer' THEN EXCLUDED.remedio_emagrecer ELSE toada.saude.remedio_emagrecer END,
        historico_ta      = CASE WHEN v_s ? 'historico_ta' THEN EXCLUDED.historico_ta ELSE toada.saude.historico_ta END;
    END IF;
    -- Quem não perde gordura não guarda o "Antes do déficit" (o passo não existiu para ela).
    UPDATE toada.saude s SET diabetes_insulina = NULL, remedio_emagrecer = NULL, historico_ta = NULL
     WHERE s.pessoa_id = p_pessoa
       AND (s.diabetes_insulina IS NOT NULL OR s.remedio_emagrecer IS NOT NULL OR s.historico_ta IS NOT NULL)
       AND NOT EXISTS (SELECT 1 FROM toada.objetivos o WHERE o.pessoa_id = p_pessoa AND o.objetivo = 'perder_gordura');
  EXCEPTION
    -- Os motivos desta função (o bloco é desfeito inteiro: nada da chamada fica gravado).
    WHEN SQLSTATE 'TD001' THEN
      RETURN jsonb_build_object('ok', false, 'motivo', SQLERRM);
    WHEN check_violation OR not_null_violation OR invalid_text_representation OR numeric_value_out_of_range
      OR datetime_field_overflow OR invalid_datetime_format OR invalid_parameter_value
      OR string_data_right_truncation THEN
      -- Tudo o que esta chamada gravou é desfeito; a mensagem não sai (pode ter dado de saúde), só o motivo.
      RETURN jsonb_build_object('ok', false, 'motivo', CASE WHEN SQLERRM LIKE 'só_18_ou_mais%' THEN 'so_18_ou_mais' ELSE 'dado_invalido' END);
  END;
  RETURN jsonb_build_object('ok', true, 'restricoes', toada.restricoes(p_pessoa));
END
$fn$;
COMMENT ON FUNCTION toada.salvar_perfil(uuid, jsonb, text) IS 'Workflow 11: grava as respostas do começo ou uma correção da pessoa (só as partes que vierem). Recusa sem o consentimento de saúde, de 14 a 17 antes de o responsável confirmar, e o que não vale na faixa. Devolve as restrições, nunca o erro do banco. A origem (comeco ou correcao) fica no histórico de cada mudança.';

-- Tudo o que a pessoa deu nestas tabelas, para ela ver (e para o "Meus dados", workflow 13).
CREATE OR REPLACE FUNCTION toada.ver_perfil(p_pessoa uuid)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT jsonb_build_object(
    'nome', p.nome,
    'rotina_trabalho', p.rotina_trabalho,
    'corpo', (SELECT jsonb_build_object('sexo_calculo', c.sexo_calculo, 'altura_cm', c.altura_cm, 'altura_em', c.altura_em)
                FROM toada.corpo c WHERE c.pessoa_id = p.id),
    'pesagens', coalesce((SELECT jsonb_agg(jsonb_build_object('peso_kg', g.peso_kg, 'medido_em', g.medido_em, 'fonte', g.fonte) ORDER BY g.medido_em DESC)
                            FROM toada.pesagens g WHERE g.pessoa_id = p.id), '[]'::jsonb),
    'objetivos', (SELECT to_jsonb(o) - 'pessoa_id' FROM toada.objetivos o WHERE o.pessoa_id = p.id),
    'experiencias', coalesce((SELECT jsonb_agg(to_jsonb(e) - 'pessoa_id' ORDER BY e.modalidade)
                                FROM toada.experiencias e WHERE e.pessoa_id = p.id), '[]'::jsonb),
    'saude', (SELECT to_jsonb(s) - 'pessoa_id' FROM toada.saude s WHERE s.pessoa_id = p.id),
    'historico', coalesce((SELECT jsonb_agg(jsonb_build_object('parte', h.parte, 'antes', h.antes, 'origem', h.origem, 'trocado_em', h.trocado_em) ORDER BY h.trocado_em DESC, h.id DESC)
                             FROM toada.historico_perfil h WHERE h.pessoa_id = p.id), '[]'::jsonb),
    'restricoes', toada.restricoes(p.id))
  FROM toada.pessoas p WHERE p.id = p_pessoa AND p.estado <> 'excluindo';
$fn$;
COMMENT ON FUNCTION toada.ver_perfil(uuid) IS 'Workflow 11 (e o 13, "Meus dados"): tudo o que a pessoa deu no começo e corrigiu depois, com o histórico das mudanças e as restrições que valem. Só para a própria pessoa (o workflow passa pelo porteiro).';

-- Apaga uma parte ou tudo destas tabelas, quando a pessoa pede. A conta continua; sem triagem, o app volta ao modo
-- cuidado (toada.restricoes) até a pessoa responder de novo. Devolve quantas linhas saíram.
CREATE OR REPLACE FUNCTION toada.apagar_perfil(p_pessoa uuid, p_o_que text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_n integer := 0;
  v_k integer;
BEGIN
  IF p_o_que IS NULL OR p_o_que NOT IN ('saude', 'pesagens', 'corpo', 'objetivos', 'tudo') THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido');
  END IF;
  -- O histórico da parte sai junto (a pessoa pediu para apagar).
  DELETE FROM toada.historico_perfil h WHERE h.pessoa_id = p_pessoa
     AND (p_o_que = 'tudo' OR h.parte = p_o_que OR (p_o_que = 'objetivos' AND h.parte = 'experiencias'));
  GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
  IF p_o_que IN ('saude', 'tudo') THEN DELETE FROM toada.saude WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k; END IF;
  IF p_o_que IN ('pesagens', 'tudo') THEN DELETE FROM toada.pesagens WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k; END IF;
  IF p_o_que IN ('corpo', 'tudo') THEN DELETE FROM toada.corpo WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k; END IF;
  IF p_o_que IN ('objetivos', 'tudo') THEN
    DELETE FROM toada.experiencias WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
    DELETE FROM toada.objetivos WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
  END IF;
  IF p_o_que = 'tudo' THEN
    UPDATE toada.pessoas SET rotina_trabalho = NULL, atualizada_em = now() WHERE id = p_pessoa AND rotina_trabalho IS NOT NULL;
    DELETE FROM toada.historico_perfil WHERE pessoa_id = p_pessoa;  -- o histórico da rotina, que o gatilho acabou de guardar
  END IF;
  RETURN jsonb_build_object('ok', true, 'apagados', v_n);
END
$fn$;
COMMENT ON FUNCTION toada.apagar_perfil(uuid, text) IS 'Workflow 11: apaga, a pedido da pessoa, a saúde, as pesagens, o corpo, os objetivos (com as experiências) ou tudo isso, sempre com o histórico da parte. A conta continua; a exclusão da conta inteira é o workflow 14.';

REVOKE ALL ON TABLE toada.corpo, toada.pesagens, toada.saude, toada.objetivos, toada.experiencias, toada.historico_perfil FROM PUBLIC;
REVOKE ALL ON FUNCTION toada.exigir_adulto(uuid, text), toada.objetivos_faixa(), toada.saude_faixa(), toada.corpo_sexo(), toada.pessoas_faixa(),
  toada.guardar_historico(), toada.restricoes(uuid),
  toada.salvar_perfil(uuid, jsonb, text), toada.ver_perfil(uuid), toada.apagar_perfil(uuid, text) FROM PUBLIC;
