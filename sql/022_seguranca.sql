-- 022_seguranca.sql — A cintura, as lesões, o histórico de peso e o alerta de segurança (PR 17b, DEC-175).
-- O que é: as tabelas medidas (a cintura do V2 e do "Aos poucos"; as outras medidas da fita, de E6, usam a mesma
--   tabela na entrega 4), lesoes, historico_peso e alertas_seguranca; as funções de gravar e de ver; a
--   toada.restricoes e a toada.por_que com o alerta; e os meus dados e o apagar com as tabelas novas.
-- Quem usa: o workflow 11 (POST /perfil/medidas, /perfil/lesao, /perfil/historico-peso e /perfil/alerta) e, depois,
--   o 21 (a conferência de segurança abre o alerta pela toada.abrir_alerta). O teste é o testes/sql/seguranca.sql.
-- Pode rodar de novo: sim (IF NOT EXISTS e CREATE OR REPLACE).
-- Esquema: toada. Dono: toada_n8n. Dado sensível (LGPD, art. 11): as medidas, as lesões e o histórico de peso só se
--   gravam com o consentimento de saúde. A exceção é o alerta de segurança: é uma trava de proteção e abre mesmo sem
--   ele (tutela da saúde, art. 11, II, f; DEC-175).
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. As tabelas
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.medidas (
  id         bigint       GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  pessoa_id  uuid         NOT NULL REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  tipo       text         NOT NULL CHECK (tipo IN ('cintura', 'abdomen', 'quadril', 'pescoco', 'torax', 'braco_relaxado',
                                                     'braco_contraido', 'antebraco', 'coxa_proximal', 'coxa_medial', 'panturrilha')),
  valor_cm   numeric(4,1) NOT NULL CHECK (valor_cm BETWEEN 15 AND 250),
  lado       text         CHECK (lado IN ('direito', 'esquerdo')),
  medido_em  timestamptz  NOT NULL DEFAULT now(),
  CHECK ((lado IS NULL) = (tipo NOT IN ('braco_relaxado', 'braco_contraido', 'antebraco', 'coxa_proximal', 'coxa_medial', 'panturrilha')))
);
CREATE INDEX IF NOT EXISTS medidas_pessoa ON toada.medidas (pessoa_id, tipo, medido_em DESC);
COMMENT ON TABLE  toada.medidas IS 'As medidas da fita (dados.md, seção 2): na entrega 1, a cintura (V2 e o "Aos poucos" do dia 5); as outras, em Medidas do corpo (E6), na entrega 4. Só de 18 anos em diante (DEC-066). Dado sensível.';
COMMENT ON COLUMN toada.medidas.id IS 'O registro.';
COMMENT ON COLUMN toada.medidas.pessoa_id IS 'A pessoa.';
COMMENT ON COLUMN toada.medidas.tipo IS 'Qual medida (os nomes do dicionário: cintura, abdomen, quadril, pescoco, torax, braco_relaxado, braco_contraido, antebraco, coxa_proximal, coxa_medial, panturrilha).';
COMMENT ON COLUMN toada.medidas.valor_cm IS 'A medida, em cm, com uma casa.';
COMMENT ON COLUMN toada.medidas.lado IS 'O lado, só nas medidas de um lado só (braço, antebraço, coxa e panturrilha): o lado_medida da pessoa.';
COMMENT ON COLUMN toada.medidas.medido_em IS 'Quando mediu.';

ALTER TABLE toada.corpo ADD COLUMN IF NOT EXISTS lado_medida text NOT NULL DEFAULT 'direito' CHECK (lado_medida IN ('direito', 'esquerdo'));
COMMENT ON COLUMN toada.corpo.lado_medida IS 'O lado em que a pessoa mede braço, antebraço, coxa e panturrilha; direito por padrão (DEC-066, Q-132).';

CREATE TABLE IF NOT EXISTS toada.lesoes (
  id                  uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
  pessoa_id           uuid        NOT NULL REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  regiao              text        NOT NULL CHECK (regiao IN ('joelho', 'quadril', 'lombar', 'punho', 'ombro', 'cotovelo', 'tornozelo', 'outra')),
  lado                text        CHECK (lado IN ('direito', 'esquerdo', 'os_dois')),
  desde               date,
  piora_com_movimento text        NOT NULL CHECK (piora_com_movimento IN ('sim', 'nao', 'nao_sei')),
  registrada_em       timestamptz NOT NULL DEFAULT now(),
  melhorou_em         timestamptz,
  CHECK (desde IS NULL OR desde >= date '1900-01-01')
);
CREATE INDEX IF NOT EXISTS lesoes_pessoa ON toada.lesoes (pessoa_id) WHERE melhorou_em IS NULL;
COMMENT ON TABLE  toada.lesoes IS 'Lesão ou dor atual (dados.md, lesoes_dores): onde, desde quando e se piora com algum movimento. A região é a mesma do catálogo (exercicios.regiao_carga): com lesão numa região, o exercício que a carrega sai do plano (DEC-059). Sem texto livre. Dado sensível.';
COMMENT ON COLUMN toada.lesoes.id IS 'A lesão.';
COMMENT ON COLUMN toada.lesoes.pessoa_id IS 'A pessoa.';
COMMENT ON COLUMN toada.lesoes.regiao IS 'Onde: joelho, quadril, lombar, punho, ombro, cotovelo, tornozelo (as regiões do catálogo) ou outra.';
COMMENT ON COLUMN toada.lesoes.lado IS 'O lado, quando há (direito, esquerdo ou os_dois); vazio na lombar e em outra.';
COMMENT ON COLUMN toada.lesoes.desde IS 'Desde quando (o dia aproximado), se a pessoa souber.';
COMMENT ON COLUMN toada.lesoes.piora_com_movimento IS 'Se piora com algum movimento: sim, nao ou nao_sei.';
COMMENT ON COLUMN toada.lesoes.registrada_em IS 'Quando a pessoa contou.';
COMMENT ON COLUMN toada.lesoes.melhorou_em IS 'Quando a pessoa disse que melhorou; vazio enquanto vale. A que melhorou some do plano e fica no histórico dela.';

CREATE TABLE IF NOT EXISTS toada.historico_peso (
  pessoa_id      uuid         PRIMARY KEY REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  peso_maior_kg  numeric(5,2) CHECK (peso_maior_kg BETWEEN 25 AND 350),
  peso_menor_kg  numeric(5,2) CHECK (peso_menor_kg BETWEEN 25 AND 350),
  tentativas     text         CHECK (tentativas IN ('nenhuma', 'uma_ou_duas', 'tres_ou_mais', 'nao_dizer')),
  atualizado_em  timestamptz  NOT NULL DEFAULT now(),
  CHECK (peso_menor_kg IS NULL OR peso_maior_kg IS NULL OR peso_menor_kg <= peso_maior_kg)
);
COMMENT ON TABLE  toada.historico_peso IS 'Opcional (dados.md, historico_peso; DEC-062): o maior e o menor peso adulto e as tentativas anteriores de perder peso, em opções (sem texto livre, DEC-175). Ajusta a expectativa e mostra risco de restrição. Só de 18 anos em diante. Dado sensível.';
COMMENT ON COLUMN toada.historico_peso.pessoa_id IS 'A pessoa.';
COMMENT ON COLUMN toada.historico_peso.peso_maior_kg IS 'O maior peso adulto, se a pessoa quiser dizer.';
COMMENT ON COLUMN toada.historico_peso.peso_menor_kg IS 'O menor peso adulto, se a pessoa quiser dizer.';
COMMENT ON COLUMN toada.historico_peso.tentativas IS 'Quantas vezes tentou perder peso antes: nenhuma, uma_ou_duas, tres_ou_mais ou nao_dizer.';
COMMENT ON COLUMN toada.historico_peso.atualizado_em IS 'Quando mudou pela última vez.';

-- O que só existe de 18 anos em diante: o gatilho recusa de 14 a 17, e a data corrigida para menos de 18 apaga.
CREATE OR REPLACE FUNCTION toada.so_adulto()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
BEGIN
  PERFORM toada.exigir_adulto(NEW.pessoa_id, TG_TABLE_NAME);
  RETURN NEW;
END
$fn$;
COMMENT ON FUNCTION toada.so_adulto() IS 'Gatilho da medidas e da historico_peso: só de 18 anos em diante (DEC-066, DEC-062).';
DROP TRIGGER IF EXISTS medidas_adulto ON toada.medidas;
CREATE TRIGGER medidas_adulto BEFORE INSERT OR UPDATE ON toada.medidas FOR EACH ROW EXECUTE FUNCTION toada.so_adulto();
DROP TRIGGER IF EXISTS historico_peso_adulto ON toada.historico_peso;
CREATE TRIGGER historico_peso_adulto BEFORE INSERT OR UPDATE ON toada.historico_peso FOR EACH ROW EXECUTE FUNCTION toada.so_adulto();

CREATE OR REPLACE FUNCTION toada.pessoas_faixa_corpo()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
BEGIN
  IF toada.faixa_etaria(NEW.data_nascimento) IS DISTINCT FROM '18+' THEN
    DELETE FROM toada.medidas WHERE pessoa_id = NEW.id;
    DELETE FROM toada.historico_peso WHERE pessoa_id = NEW.id;
  END IF;
  RETURN NULL;
END
$fn$;
COMMENT ON FUNCTION toada.pessoas_faixa_corpo() IS 'Gatilho de toada.pessoas: a data corrigida para menos de 18 apaga as medidas e o histórico de peso (DEC-012, DEC-066).';
DROP TRIGGER IF EXISTS pessoas_faixa_corpo ON toada.pessoas;
CREATE TRIGGER pessoas_faixa_corpo AFTER UPDATE OF data_nascimento ON toada.pessoas
  FOR EACH ROW EXECUTE FUNCTION toada.pessoas_faixa_corpo();

CREATE TABLE IF NOT EXISTS toada.alertas_seguranca (
  id             uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
  pessoa_id      uuid        NOT NULL REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  motivo         text        NOT NULL CHECK (motivo IN ('dor_peito', 'rabdomiolise', 'transtorno_alimentar', 'sofrimento',
                                                          'energia_baixa', 'exame_critico', 'imc_idade')),
  origem         text        NOT NULL CHECK (origem IN ('dani', 'regra', 'pessoa')),
  aberto_em      timestamptz NOT NULL DEFAULT clock_timestamp(),
  sai_em         timestamptz,
  encerrado_em   timestamptz,
  encerrado_como text        CHECK (encerrado_como IN ('atendido', 'regra', 'tempo')),
  CHECK ((encerrado_em IS NULL) = (encerrado_como IS NULL)),
  CHECK (sai_em IS NULL OR motivo IN ('energia_baixa', 'imc_idade'))
);
CREATE UNIQUE INDEX IF NOT EXISTS alertas_seguranca_aberto ON toada.alertas_seguranca (pessoa_id, motivo) WHERE encerrado_em IS NULL;
COMMENT ON TABLE  toada.alertas_seguranca IS 'O alerta de segurança (dados.md, alerta_seguranca; ia.md, seção 7): a marca que pausa metas e números, com o motivo e a data. Um aberto por motivo. Sai quando a pessoa confirma que foi atendida, pela regra (o exame novo, a energia ou o IMC por idade de volta) ou pelo tempo, nos que têm prazo. Dado sensível.';
COMMENT ON COLUMN toada.alertas_seguranca.id IS 'O alerta.';
COMMENT ON COLUMN toada.alertas_seguranca.pessoa_id IS 'A pessoa.';
COMMENT ON COLUMN toada.alertas_seguranca.motivo IS 'dor_peito, rabdomiolise, transtorno_alimentar, sofrimento, energia_baixa, exame_critico ou imc_idade (ia.md, seção 7).';
COMMENT ON COLUMN toada.alertas_seguranca.origem IS 'Quem abriu: dani (o sinal na conversa), regra (o motor: energia, exame, IMC por idade) ou pessoa (o "Senti dor").';
COMMENT ON COLUMN toada.alertas_seguranca.aberto_em IS 'Quando abriu.';
COMMENT ON COLUMN toada.alertas_seguranca.sai_em IS 'Quando sai sozinho, só nos que têm prazo (energia baixa e IMC por idade; DEC-175, Q-223). Vazio: só sai pela pessoa ou pela regra.';
COMMENT ON COLUMN toada.alertas_seguranca.encerrado_em IS 'Quando saiu; vazio enquanto vale.';
COMMENT ON COLUMN toada.alertas_seguranca.encerrado_como IS 'atendido (a pessoa confirmou que passou por um profissional), regra (o dado voltou ao normal) ou tempo.';

-- Os motivos que valem agora.
CREATE OR REPLACE FUNCTION toada.alertas_ativos(p_pessoa uuid)
RETURNS text[]
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT coalesce(array_agg(a.motivo ORDER BY a.motivo), '{}')
    FROM toada.alertas_seguranca a
   WHERE a.pessoa_id = p_pessoa AND a.encerrado_em IS NULL AND (a.sai_em IS NULL OR a.sai_em > now())
     -- O IMC por idade só vale de 14 a 17: quem faz 18 sai dele sem precisar de nada.
     AND NOT (a.motivo = 'imc_idade'
              AND (SELECT toada.faixa_etaria(data_nascimento) FROM toada.pessoas WHERE id = p_pessoa) IS DISTINCT FROM '14-17');
$fn$;
COMMENT ON FUNCTION toada.alertas_ativos(uuid) IS 'Os motivos dos alertas de segurança que valem agora (os abertos e ainda no prazo; o de IMC por idade só de 14 a 17).';

-- ---------------------------------------------------------------------------------------------------------------
-- 2. As restrições com o alerta (a do sql/008, mais o bloco do alerta; o resto fica igual)
-- ---------------------------------------------------------------------------------------------------------------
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
  v_imc         numeric;
  v_al          text[] := toada.alertas_ativos(p_pessoa);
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
    -- Problema no coração (triagem 3, DEC-134): nunca déficit nem proteína alta, mesmo com a liberação médica. A
    -- liberação só tira o modo cuidado; o limite 11 de necessidades.md (condicoes-especiais.md) continua.
    IF v_s.problema_coracao THEN
      v_sem_deficit := true; v_prot_alta := true; v_mot := array_append(v_mot, 'problema_coracao');
    END IF;
    IF v_s.doenca_renal THEN
      v_sem_deficit := true; v_sem_prot := true; v_prot_alta := true; v_mot := array_append(v_mot, 'doenca_renal');
    END IF;
    IF v_s.diabetes_insulina = 'sim' THEN
      v_sem_deficit := true; v_prot_alta := true; v_jejum := true; v_mot := array_append(v_mot, 'diabetes_insulina');
    END IF;
    IF v_s.historico_ta = 'sim' THEN v_sem_deficit := true; v_sem_cal := true; v_mot := array_append(v_mot, 'historico_ta'); END IF;
    -- Remédio para emagrecer (DEC-133, DEC-134): nada de déficit do Toada por cima do que o remédio faz.
    IF v_s.remedio_emagrecer = 'sim' THEN
      v_sem_deficit := true; v_sem_extra := true; v_mot := array_append(v_mot, 'remedio_emagrecer');
    END IF;
  END IF;
  -- IMC abaixo de 18,5 de adulto (DEC-133, DEC-134; de 14 a 17 o déficit já não existe): com a altura e a pesagem mais recente; sem uma das duas, não conta.
  SELECT pg.peso_kg / ((c.altura_cm / 100) ^ 2) INTO v_imc
    FROM toada.corpo c
    JOIN LATERAL (SELECT p.peso_kg FROM toada.pesagens p WHERE p.pessoa_id = c.pessoa_id ORDER BY p.medido_em DESC, p.id DESC LIMIT 1) pg ON true
   WHERE c.pessoa_id = p_pessoa AND c.altura_cm IS NOT NULL;
  IF v_faixa = '18+' AND v_imc IS NOT NULL AND v_imc < 18.5 THEN
    v_sem_deficit := true; v_mot := array_append(v_mot, 'imc_baixo');
  END IF;
  -- Quem perde gordura sem ter respondido o "Antes do déficit" ainda não recebe déficit.
  IF v_obj = 'perder_gordura' AND (NOT v_tem OR v_s.historico_ta IS NULL OR v_s.diabetes_insulina IS NULL OR v_s.remedio_emagrecer IS NULL) THEN
    v_sem_deficit := true; v_mot := array_append(v_mot, 'antes_do_deficit_sem_resposta');
  END IF;

  -- O alerta de segurança (ia.md, seção 7; DEC-175): o que cada motivo pausa enquanto vale.
  IF v_al && ARRAY['transtorno_alimentar', 'energia_baixa', 'exame_critico', 'sofrimento'] THEN v_sem_deficit := true; END IF;
  IF v_al && ARRAY['transtorno_alimentar', 'exame_critico', 'sofrimento'] THEN v_sem_cal := true; END IF;
  -- O IMC por idade nunca aparece à pessoa (DEC-066): fica fora dos motivos e da lista; só pausa as propostas.
  v_mot := v_mot || (SELECT coalesce(array_agg('alerta_' || m), '{}') FROM unnest(array_remove(v_al, 'imc_idade')) m);

  RETURN jsonb_build_object(
    'faixa_etaria', v_faixa,
    'sem_deficit', v_sem_deficit,             -- nunca déficit (14 a 17, gestação, coração, rins, insulina, TA, remédio, IMC < 18,5)
    'sem_deficit_extra', v_sem_extra,         -- remédio para emagrecer (também no sem_deficit, DEC-134)
    'sem_calorias_a_vista', v_sem_cal,        -- 14 a 17, gestação fora do Modo profissional (DEC-054) e TA
    'sem_meta_proteina_agua', v_sem_prot,     -- doença renal (DEC-068)
    'sem_proteina_alta', v_prot_alta,         -- gestação, coração, doença renal e insulina (motor.md, DEC-134)
    'sem_jejum', v_jejum,                     -- insulina (DEC-022)
    -- Sal (motor.md, DEC-029): nunca de 14 a 17, sem a condicoes_saude respondida, na gestação, com pressão sem
    -- controle, doença renal, problema no coração ou diabetes com insulina.
    'sem_sal', NOT v_condicoes_respondidas OR v_faixa <> '18+' OR NOT v_tem OR v_gest OR v_s.doenca_renal
               OR v_s.pressao_sem_controle OR v_s.problema_coracao OR v_s.diabetes_insulina = 'sim'
               OR 'exame_critico' = ANY (v_al),
    'modo_cuidado', v_cuidado,                -- sem números de déficit, cargas nem intensidade
    'gestacao', v_gest,
    -- O alerta de segurança: os motivos que valem, o treino parado (até a pessoa dizer que foi atendida), a
    -- progressão de treino parada (exame crítico) e as propostas da Dani paradas (IMC por idade, sofrimento).
    'alertas', to_jsonb(array_remove(v_al, 'imc_idade')),
    'treino_bloqueado', v_al && ARRAY['dor_peito', 'rabdomiolise', 'sofrimento'],
    'sem_progressao', v_al && ARRAY['exame_critico', 'dor_peito', 'rabdomiolise'],
    'pausa_propostas', v_al && ARRAY['imc_idade', 'sofrimento'],
    'motivos', to_jsonb(v_mot));
END
$fn$;
COMMENT ON FUNCTION toada.restricoes(uuid) IS 'O que o motor e a Dani nunca propõem para a pessoa agora, com os motivos (regulacao.md, seção 7): sem déficit, sem déficit extra, sem calorias à vista, sem meta de proteína e água, sem proteína alta, sem jejum, sem sal e o modo cuidado, como o app (sql/008, DEC-134); e o alerta de segurança que vale, com o que ele pausa: o déficit e as calorias, o treino, a progressão e as propostas (sql/022, DEC-175).';

-- O PQ do sql/021: com um alerta que esconde as calorias, a conta também não fala de déficit.
CREATE OR REPLACE FUNCTION toada.por_que(p_pessoa uuid, p_numero text)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_d    toada.metas_dia;
  v_r    jsonb;
  v_valor numeric;
BEGIN
  IF p_numero IS NULL OR p_numero NOT IN ('gasto', 'calorias', 'proteina', 'agua', 'refeicoes') THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'numero_invalido');
  END IF;
  IF NOT toada.saude_consentida(p_pessoa) THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_consentimento'); END IF;
  SELECT * INTO v_d FROM toada.metas_dia WHERE pessoa_id = p_pessoa ORDER BY dia DESC LIMIT 1;
  IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_metas'); END IF;
  v_r := toada.restricoes(p_pessoa);
  -- De 14 a 17, na gestação e com transtorno alimentar, o gasto e as calorias não aparecem, nem aqui (DEC-063).
  IF p_numero IN ('gasto', 'calorias') AND (v_r ->> 'sem_calorias_a_vista')::boolean THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sem_calorias_a_vista');
  END IF;
  v_valor := CASE p_numero WHEN 'gasto' THEN v_d.gasto WHEN 'calorias' THEN v_d.calorias WHEN 'proteina' THEN v_d.proteina
                           WHEN 'agua' THEN v_d.agua ELSE v_d.refeicoes END;
  IF v_valor IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_meta'); END IF;
  RETURN jsonb_build_object('ok', true, 'numero', p_numero, 'valor', v_valor, 'dia', v_d.dia,
    'faixa_etaria', v_r -> 'faixa_etaria',
    -- A conta: os passos e os dados, com as datas (peso_em). De 14 a 17 e com transtorno alimentar, nada de déficit.
    'conta', CASE WHEN (v_r ->> 'faixa_etaria') = '14-17' OR (v_r -> 'motivos') ? 'historico_ta' OR (v_r ->> 'sem_calorias_a_vista')::boolean
                  THEN v_d.conta - 'deficit' - 'deficit_ritmo' - 'piso' - 'cortada_pelo_piso' - 'sem_deficit' - 'superavit'
                  ELSE v_d.conta END,
    'gasto', CASE WHEN p_numero = 'calorias' THEN v_d.gasto END,
    'repouso', CASE WHEN p_numero IN ('gasto', 'calorias') THEN v_d.repouso END,
    'regra', coalesce(v_d.protocolo_usado -> p_numero, v_d.protocolo_usado -> 'calorias', '{"regra": "fixa"}'::jsonb),
    'escolhida', coalesce((v_d.conta -> 'escolhidas' ->> p_numero)::boolean, false),
    'limitada', v_d.conta -> 'limitadas' -> p_numero,
    'ultima_mudanca', (SELECT jsonb_build_object('em', h.em, 'antes', h.antes, 'depois', h.depois, 'quem', h.quem, 'motivo', h.motivo)
                         FROM toada.historico_metas h WHERE h.pessoa_id = p_pessoa AND h.meta = p_numero ORDER BY h.em DESC, h.id DESC LIMIT 1));
END
$fn$;
COMMENT ON FUNCTION toada.por_que(uuid, text) IS 'Workflow 34 (GET /por-que/:numero, PQ): de um número do dia (gasto, calorias, proteína, água ou refeições), a conta com os dados e as datas, a regra (o protocolo com a versão, ou a fixa), se a pessoa escolheu, se um limite cortou e a última mudança. De 14 a 17, na gestação e com transtorno alimentar, recusa o gasto e as calorias; de 14 a 17, com transtorno alimentar e com um alerta que esconde as calorias, a conta não traz déficit (sql/022).';

-- ---------------------------------------------------------------------------------------------------------------
-- 3. Gravar e ver (workflow 11): a pessoa ativa, com o consentimento de saúde
-- ---------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION toada.pode_gravar_saude(p_pessoa uuid)
RETURNS text
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE
    WHEN NOT EXISTS (SELECT 1 FROM toada.pessoas WHERE id = p_pessoa AND estado = 'ativa') THEN 'sem_conta'
    WHEN NOT toada.saude_consentida(p_pessoa) THEN 'sem_consentimento'
  END;
$fn$;
COMMENT ON FUNCTION toada.pode_gravar_saude(uuid) IS 'Vazio quando a pessoa pode gravar dado de saúde agora; senão, o motivo (sem_conta ou sem_consentimento, DEC-135).';

-- As medidas (V2 e o "Aos poucos": a cintura; E6, na entrega 4, as outras). { medidas: [{ tipo, valor_cm }], lado }
CREATE OR REPLACE FUNCTION toada.registrar_medidas(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_m    text := toada.pode_gravar_saude(p_pessoa);
  v_lado text;
  v_x    jsonb;
  v_n    integer := 0;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  IF (SELECT toada.faixa_etaria(data_nascimento) FROM toada.pessoas WHERE id = p_pessoa) <> '18+' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'so_18_ou_mais');
  END IF;
  IF jsonb_typeof(p_dados) IS DISTINCT FROM 'object' OR jsonb_typeof(p_dados -> 'medidas') IS DISTINCT FROM 'array'
     OR jsonb_array_length(p_dados -> 'medidas') NOT BETWEEN 0 AND 11
     OR (p_dados ? 'lado' AND p_dados ->> 'lado' NOT IN ('direito', 'esquerdo'))
     -- Entrega 1: só a cintura (V2 e o "Aos poucos"); as outras medidas de E6 abrem com a tela, na entrega 4 (DEC-175).
     OR EXISTS (SELECT 1 FROM jsonb_array_elements(p_dados -> 'medidas') x
                 WHERE jsonb_typeof(x) IS DISTINCT FROM 'object' OR x ->> 'tipo' IS DISTINCT FROM 'cintura') THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido');
  END IF;
  IF NOT EXISTS (SELECT 1 FROM toada.corpo WHERE pessoa_id = p_pessoa) THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sem_perfil');
  END IF;
  BEGIN
    -- Dentro do bloco: uma medida recusada desfaz também a troca do lado (todas ou nenhuma).
    IF p_dados ? 'lado' THEN
      UPDATE toada.corpo SET lado_medida = p_dados ->> 'lado' WHERE pessoa_id = p_pessoa AND lado_medida <> p_dados ->> 'lado';
    END IF;
    SELECT lado_medida INTO v_lado FROM toada.corpo WHERE pessoa_id = p_pessoa;
    FOR v_x IN SELECT * FROM jsonb_array_elements(p_dados -> 'medidas') LOOP
      INSERT INTO toada.medidas (pessoa_id, tipo, valor_cm, lado)
      VALUES (p_pessoa, v_x ->> 'tipo', round((v_x ->> 'valor_cm')::numeric, 1),
              CASE WHEN v_x ->> 'tipo' IN ('braco_relaxado', 'braco_contraido', 'antebraco', 'coxa_proximal', 'coxa_medial', 'panturrilha') THEN v_lado END);
      v_n := v_n + 1;
    END LOOP;
  EXCEPTION WHEN check_violation OR invalid_text_representation OR not_null_violation OR numeric_value_out_of_range THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido');
  END;
  RETURN jsonb_build_object('ok', true, 'gravadas', v_n, 'lado', v_lado);
END
$fn$;
COMMENT ON FUNCTION toada.registrar_medidas(uuid, jsonb) IS 'Workflow 11 (POST /perfil/medidas): grava a cintura (na entrega 1, só ela; as outras medidas da fita abrem na entrega 4), todas ou nenhuma, e o lado das medidas de um lado só. Só 18 ou mais (DEC-066), com o consentimento de saúde.';

-- Uma lesão ou dor nova, ou "melhorou". { acao: registrar, regiao, lado, desde, piora_com_movimento } ou { acao: melhorou, id }
CREATE OR REPLACE FUNCTION toada.mudar_lesao(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_m  text := toada.pode_gravar_saude(p_pessoa);
  v_id uuid;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  IF jsonb_typeof(p_dados) IS DISTINCT FROM 'object' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido'); END IF;
  IF p_dados ->> 'acao' = 'registrar' THEN
    IF (SELECT count(*) FROM toada.lesoes WHERE pessoa_id = p_pessoa AND melhorou_em IS NULL) >= 10 THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'muitas_lesoes');
    END IF;
    BEGIN
      INSERT INTO toada.lesoes (pessoa_id, regiao, lado, desde, piora_com_movimento)
      VALUES (p_pessoa, p_dados ->> 'regiao',
              CASE WHEN p_dados ->> 'regiao' IN ('lombar', 'outra') THEN NULL ELSE p_dados ->> 'lado' END,
              (p_dados ->> 'desde')::date, coalesce(p_dados ->> 'piora_com_movimento', 'nao_sei'))
      RETURNING id INTO v_id;
      IF (SELECT desde FROM toada.lesoes WHERE id = v_id) > (now() AT TIME ZONE 'America/Sao_Paulo')::date THEN
        RAISE EXCEPTION 'desde no futuro' USING ERRCODE = 'check_violation';
      END IF;
    EXCEPTION WHEN check_violation OR invalid_text_representation OR not_null_violation OR invalid_datetime_format OR datetime_field_overflow THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido');
    END;
  ELSIF p_dados ->> 'acao' = 'melhorou' THEN
    BEGIN
      v_id := (p_dados ->> 'id')::uuid;
    EXCEPTION WHEN invalid_text_representation THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido');
    END;
    UPDATE toada.lesoes SET melhorou_em = now() WHERE id = v_id AND pessoa_id = p_pessoa AND melhorou_em IS NULL;
    IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_lesao'); END IF;
  ELSE
    RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido');
  END IF;
  RETURN jsonb_build_object('ok', true, 'id', v_id, 'lesoes', toada.lesoes_atuais(p_pessoa));
END
$fn$;
COMMENT ON FUNCTION toada.mudar_lesao(uuid, jsonb) IS 'Workflow 11 (POST /perfil/lesao): registra uma lesão ou dor (a região do catálogo, o lado, desde quando e se piora com movimento) ou marca que melhorou. De 14 a 17 também (a lesão protege o treino). Até 10 ao mesmo tempo.';

CREATE OR REPLACE FUNCTION toada.lesoes_atuais(p_pessoa uuid)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT coalesce(jsonb_agg(jsonb_build_object('id', l.id, 'regiao', l.regiao, 'lado', l.lado, 'desde', l.desde,
                                               'piora_com_movimento', l.piora_com_movimento, 'registrada_em', l.registrada_em)
                            ORDER BY l.registrada_em DESC), '[]'::jsonb)
    FROM toada.lesoes l WHERE l.pessoa_id = p_pessoa AND l.melhorou_em IS NULL;
$fn$;
COMMENT ON FUNCTION toada.lesoes_atuais(uuid) IS 'As lesões e dores que valem agora (o motor tira do plano os exercícios das regiões delas).';

-- O histórico de peso (V6 e o "Aos poucos" do dia 9). { peso_maior_kg, peso_menor_kg, tentativas }; tudo vazio apaga.
CREATE OR REPLACE FUNCTION toada.salvar_historico_peso(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_m text := toada.pode_gravar_saude(p_pessoa);
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  IF (SELECT toada.faixa_etaria(data_nascimento) FROM toada.pessoas WHERE id = p_pessoa) <> '18+' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'so_18_ou_mais');
  END IF;
  IF jsonb_typeof(p_dados) IS DISTINCT FROM 'object' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido'); END IF;
  IF p_dados ->> 'peso_maior_kg' IS NULL AND p_dados ->> 'peso_menor_kg' IS NULL AND p_dados ->> 'tentativas' IS NULL THEN
    DELETE FROM toada.historico_peso WHERE pessoa_id = p_pessoa;
    RETURN jsonb_build_object('ok', true, 'historico_peso', NULL);
  END IF;
  BEGIN
    INSERT INTO toada.historico_peso (pessoa_id, peso_maior_kg, peso_menor_kg, tentativas)
    VALUES (p_pessoa, (p_dados ->> 'peso_maior_kg')::numeric, (p_dados ->> 'peso_menor_kg')::numeric, p_dados ->> 'tentativas')
    ON CONFLICT (pessoa_id) DO UPDATE SET peso_maior_kg = EXCLUDED.peso_maior_kg, peso_menor_kg = EXCLUDED.peso_menor_kg,
      tentativas = EXCLUDED.tentativas, atualizado_em = now();
  EXCEPTION WHEN check_violation OR invalid_text_representation OR numeric_value_out_of_range THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido');
  END;
  RETURN jsonb_build_object('ok', true, 'historico_peso', (SELECT to_jsonb(h) - 'pessoa_id' FROM toada.historico_peso h WHERE h.pessoa_id = p_pessoa));
END
$fn$;
COMMENT ON FUNCTION toada.salvar_historico_peso(uuid, jsonb) IS 'Workflow 11 (POST /perfil/historico-peso): grava ou apaga (tudo vazio) o histórico de peso opcional. Só 18 ou mais (DEC-062).';

-- ---------------------------------------------------------------------------------------------------------------
-- 4. O alerta de segurança
-- ---------------------------------------------------------------------------------------------------------------
-- O que passou do prazo sai como "tempo", e o IMC por idade de quem fez 18 sai como "regra" (chamado antes de abrir,
-- encerrar e apagar; os meus dados mostram o vencido como saído).
CREATE OR REPLACE FUNCTION toada.encerrar_alertas_vencidos(p_pessoa uuid)
RETURNS void
LANGUAGE sql
SET search_path = toada, public
AS $fn$
  UPDATE toada.alertas_seguranca SET encerrado_em = sai_em, encerrado_como = 'tempo'
   WHERE pessoa_id = p_pessoa AND encerrado_em IS NULL AND sai_em <= now();
  UPDATE toada.alertas_seguranca SET encerrado_em = clock_timestamp(), encerrado_como = 'regra'
   WHERE pessoa_id = p_pessoa AND encerrado_em IS NULL AND motivo = 'imc_idade'
     AND (SELECT toada.faixa_etaria(data_nascimento) FROM toada.pessoas WHERE id = p_pessoa) IS DISTINCT FROM '14-17';
$fn$;
COMMENT ON FUNCTION toada.encerrar_alertas_vencidos(uuid) IS 'Fecha os alertas da pessoa que passaram do prazo ("tempo") e o de IMC por idade de quem fez 18 ("regra"; sql/022, DEC-175).';

-- Abrir: o workflow 21 (a conferência de segurança, PR 19) e o motor chamam. Um aberto por motivo: abrir de novo
-- devolve o que já está aberto. O prazo só nos que têm (energia baixa e IMC por idade).
CREATE OR REPLACE FUNCTION toada.abrir_alerta(p_pessoa uuid, p_motivo text, p_origem text, p_dias integer DEFAULT NULL)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_id uuid;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM toada.pessoas WHERE id = p_pessoa AND estado IN ('ativa', 'pausada')) THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sem_conta');
  END IF;
  IF p_motivo IS NULL OR p_origem IS NULL
     OR (p_dias IS NOT NULL AND (p_dias NOT BETWEEN 1 AND 90 OR p_motivo NOT IN ('energia_baixa', 'imc_idade'))) THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido');
  END IF;
  -- O IMC por idade é só de 14 a 17 (ia.md, seção 7).
  IF p_motivo = 'imc_idade' AND (SELECT toada.faixa_etaria(data_nascimento) FROM toada.pessoas WHERE id = p_pessoa) IS DISTINCT FROM '14-17' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'so_14_a_17');
  END IF;
  PERFORM 1 FROM toada.pessoas WHERE id = p_pessoa FOR NO KEY UPDATE;
  -- O que passou do prazo sai antes (o índice único só vê os abertos).
  PERFORM toada.encerrar_alertas_vencidos(p_pessoa);
  SELECT id INTO v_id FROM toada.alertas_seguranca WHERE pessoa_id = p_pessoa AND motivo = p_motivo AND encerrado_em IS NULL;
  IF FOUND THEN RETURN jsonb_build_object('ok', true, 'id', v_id, 'novo', false); END IF;
  BEGIN
    INSERT INTO toada.alertas_seguranca (pessoa_id, motivo, origem, sai_em)
    VALUES (p_pessoa, p_motivo, p_origem, CASE WHEN p_dias IS NOT NULL THEN now() + make_interval(days => p_dias) END)
    RETURNING id INTO v_id;
  EXCEPTION WHEN check_violation THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido');
  END;
  RETURN jsonb_build_object('ok', true, 'id', v_id, 'novo', true);
END
$fn$;
COMMENT ON FUNCTION toada.abrir_alerta(uuid, text, text, integer) IS 'O workflow 21 e o motor: abre o alerta de segurança de um motivo (ia.md, seção 7), um por motivo. O prazo (dias) só na energia baixa e no IMC por idade. O aviso ao responsável, de 14 a 17, é do 21.';

-- "Já fui atendido" (V6): a pessoa confirma que passou por um profissional. O IMC por idade não sai por aqui: sai pela
-- regra, quando o IMC volta (Q-223).
CREATE OR REPLACE FUNCTION toada.encerrar_alerta(p_pessoa uuid, p_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_a toada.alertas_seguranca;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM toada.pessoas WHERE id = p_pessoa AND estado = 'ativa') THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sem_conta');
  END IF;
  PERFORM toada.encerrar_alertas_vencidos(p_pessoa);
  SELECT * INTO v_a FROM toada.alertas_seguranca WHERE id = p_id AND pessoa_id = p_pessoa AND encerrado_em IS NULL FOR UPDATE;
  IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_alerta'); END IF;
  IF v_a.motivo = 'imc_idade' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'so_pela_regra'); END IF;
  UPDATE toada.alertas_seguranca SET encerrado_em = clock_timestamp(), encerrado_como = 'atendido' WHERE id = p_id;
  RETURN jsonb_build_object('ok', true, 'alertas', toada.alertas_da_pessoa(p_pessoa));
END
$fn$;
COMMENT ON FUNCTION toada.encerrar_alerta(uuid, uuid) IS 'Workflow 11 (POST /perfil/alerta, "Já fui atendido" em V6): a pessoa confirma que passou por um profissional e o alerta sai. O IMC por idade só sai pela regra.';

-- A regra encerra o alerta quando o dado volta (a energia, o IMC por idade, um exame novo sem o valor crítico).
CREATE OR REPLACE FUNCTION toada.encerrar_alerta_pela_regra(p_pessoa uuid, p_motivo text)
RETURNS boolean
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
BEGIN
  IF p_motivo NOT IN ('energia_baixa', 'imc_idade', 'exame_critico') THEN RETURN false; END IF;
  UPDATE toada.alertas_seguranca SET encerrado_em = clock_timestamp(), encerrado_como = 'regra'
   WHERE pessoa_id = p_pessoa AND motivo = p_motivo AND encerrado_em IS NULL;
  RETURN FOUND;
END
$fn$;
COMMENT ON FUNCTION toada.encerrar_alerta_pela_regra(uuid, text) IS 'O motor: encerra o alerta de energia baixa, IMC por idade ou exame crítico quando o dado volta. Dor no peito, rabdomiólise, transtorno alimentar e sofrimento nunca saem pela regra (ia.md, seção 7).';

-- O que a pessoa vê em V6: os alertas que valem, sem texto (o texto fixo fica na tela, voz.md).
CREATE OR REPLACE FUNCTION toada.alertas_da_pessoa(p_pessoa uuid)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT coalesce(jsonb_agg(jsonb_build_object('id', a.id, 'motivo', a.motivo, 'aberto_em', a.aberto_em, 'sai_em', a.sai_em,
                                               'pode_encerrar', a.motivo <> 'imc_idade') ORDER BY a.aberto_em), '[]'::jsonb)
    FROM toada.alertas_seguranca a
   WHERE a.pessoa_id = p_pessoa AND a.encerrado_em IS NULL AND (a.sai_em IS NULL OR a.sai_em > now())
     -- De 14 a 17, o IMC por idade nunca aparece ao adolescente (DEC-066).
     AND NOT (a.motivo = 'imc_idade');
$fn$;
COMMENT ON FUNCTION toada.alertas_da_pessoa(uuid) IS 'Os alertas que valem, para V6 ("Já fui atendido"). O de IMC por idade nunca aparece ao adolescente (DEC-066).';

-- ---------------------------------------------------------------------------------------------------------------
-- 5. O perfil, os meus dados e o apagar, com as tabelas novas (as do sql/007 e do sql/021, mais as novas)
-- ---------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION toada.ver_perfil(p_pessoa uuid)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT jsonb_build_object(
    'nome', p.nome,
    'rotina_trabalho', p.rotina_trabalho,
    'corpo', (SELECT jsonb_build_object('sexo_calculo', c.sexo_calculo, 'altura_cm', c.altura_cm, 'altura_em', c.altura_em,
                                        'lado_medida', c.lado_medida)
                FROM toada.corpo c WHERE c.pessoa_id = p.id),
    'pesagens', coalesce((SELECT jsonb_agg(jsonb_build_object('peso_kg', g.peso_kg, 'medido_em', g.medido_em, 'fonte', g.fonte) ORDER BY g.medido_em DESC)
                            FROM toada.pesagens g WHERE g.pessoa_id = p.id), '[]'::jsonb),
    'objetivos', (SELECT to_jsonb(o) - 'pessoa_id' FROM toada.objetivos o WHERE o.pessoa_id = p.id),
    'experiencias', coalesce((SELECT jsonb_agg(to_jsonb(e) - 'pessoa_id' ORDER BY e.modalidade)
                                FROM toada.experiencias e WHERE e.pessoa_id = p.id), '[]'::jsonb),
    'saude', (SELECT to_jsonb(s) - 'pessoa_id' FROM toada.saude s WHERE s.pessoa_id = p.id),
    'historico', coalesce((SELECT jsonb_agg(jsonb_build_object('parte', h.parte, 'antes', h.antes, 'origem', h.origem, 'trocado_em', h.trocado_em) ORDER BY h.trocado_em DESC, h.id DESC)
                             FROM toada.historico_perfil h WHERE h.pessoa_id = p.id), '[]'::jsonb),
    'medidas', coalesce((SELECT jsonb_agg(jsonb_build_object('tipo', m.tipo, 'valor_cm', m.valor_cm, 'lado', m.lado, 'medido_em', m.medido_em)
                                          ORDER BY m.tipo, m.medido_em DESC)
                           FROM toada.medidas m WHERE m.pessoa_id = p.id), '[]'::jsonb),
    'lesoes', toada.lesoes_atuais(p.id),
    'historico_peso', (SELECT to_jsonb(h) - 'pessoa_id' FROM toada.historico_peso h WHERE h.pessoa_id = p.id),
    'alertas', toada.alertas_da_pessoa(p.id),
    'restricoes', toada.restricoes(p.id))
  FROM toada.pessoas p WHERE p.id = p_pessoa AND p.estado <> 'excluindo';
$fn$;
COMMENT ON FUNCTION toada.ver_perfil(uuid) IS 'Workflow 11 (e o 13, "Meus dados"): tudo o que a pessoa deu no começo e corrigiu depois, com o histórico das mudanças, as medidas, as lesões que valem, o histórico de peso, os alertas de segurança e as restrições que valem (sql/022). Só para a própria pessoa (o workflow passa pelo porteiro).';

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
    'responsavel', coalesce((SELECT jsonb_agg(jsonb_build_object('email_convidado', v.email_convidado, 'nome_convite', v.nome_convite, 'estado', v.estado,
                                                                  'convidado_em', v.convidado_em, 'confirmado_em', v.confirmado_em,
                                                                  'encerrado_em', v.encerrado_em, 'configuracoes', v.configuracoes,
                                                                  'autorizacao_saude_versao', v.autorizacao_saude_versao, 'autorizacao_saude_em', v.autorizacao_saude_em,
                                                                  'afericoes_idade', coalesce((SELECT jsonb_agg(jsonb_build_object('metodo', a.metodo, 'resultado', a.resultado, 'feita_em', a.feita_em) ORDER BY a.feita_em)
                                                                                                 FROM toada.afericoes_idade a WHERE a.vinculo_id = v.id), '[]'::jsonb))
                                               ORDER BY v.convidado_em)
                               FROM toada.vinculos v WHERE v.adolescente_id = p.id), '[]'::jsonb),
    'tempo_uso', coalesce((SELECT jsonb_agg(jsonb_build_object('dia', t.dia, 'aparelho', t.aparelho, 'minutos', t.minutos) ORDER BY t.dia, t.aparelho)
                             FROM toada.tempo_uso t WHERE t.pessoa_id = p.id), '[]'::jsonb),
    'metas', jsonb_build_object(
      'dias', coalesce((SELECT jsonb_agg(jsonb_build_object('dia', d.dia, 'gasto', d.gasto, 'repouso', d.repouso, 'calorias', d.calorias,
                                                             'proteina', d.proteina, 'agua', d.agua, 'refeicoes', d.refeicoes,
                                                             'conta', d.conta, 'protocolo_usado', d.protocolo_usado) ORDER BY d.dia)
                          FROM toada.metas_dia d WHERE d.pessoa_id = p.id), '[]'::jsonb),
      'escolhidas', coalesce((SELECT jsonb_agg(jsonb_build_object('meta', e.meta, 'valor', e.valor, 'escolhida_em', e.escolhida_em) ORDER BY e.meta)
                                FROM toada.metas_escolhidas e WHERE e.pessoa_id = p.id), '[]'::jsonb),
      'historico', coalesce((SELECT jsonb_agg(jsonb_build_object('meta', h.meta, 'antes', h.antes, 'depois', h.depois, 'quem', h.quem,
                                                                  'motivo', h.motivo, 'protocolo_usado', h.protocolo_usado, 'em', h.em) ORDER BY h.em, h.id)
                               FROM toada.historico_metas h WHERE h.pessoa_id = p.id), '[]'::jsonb)),
    'seguranca', jsonb_build_object(
      'medidas', coalesce((SELECT jsonb_agg(jsonb_build_object('tipo', m.tipo, 'valor_cm', m.valor_cm, 'lado', m.lado, 'medido_em', m.medido_em) ORDER BY m.medido_em, m.id)
                             FROM toada.medidas m WHERE m.pessoa_id = p.id), '[]'::jsonb),
      'lesoes', coalesce((SELECT jsonb_agg(to_jsonb(l) - 'pessoa_id' - 'id' ORDER BY l.registrada_em) FROM toada.lesoes l WHERE l.pessoa_id = p.id), '[]'::jsonb),
      'historico_peso', (SELECT to_jsonb(h) - 'pessoa_id' FROM toada.historico_peso h WHERE h.pessoa_id = p.id),
      -- O alerta de IMC por idade nunca aparece ao adolescente (DEC-066, Q-223).
      -- O que passou do prazo e ainda não foi fechado aparece como saído pelo tempo.
      'alertas', coalesce((SELECT jsonb_agg(jsonb_build_object('motivo', a.motivo, 'origem', a.origem, 'aberto_em', a.aberto_em, 'sai_em', a.sai_em,
                                                               'encerrado_em', coalesce(a.encerrado_em, CASE WHEN a.sai_em <= now() THEN a.sai_em END),
                                                               'encerrado_como', coalesce(a.encerrado_como, CASE WHEN a.sai_em <= now() THEN 'tempo' END))
                                            ORDER BY a.aberto_em) FROM toada.alertas_seguranca a
                            WHERE a.pessoa_id = p.id AND a.motivo <> 'imc_idade'), '[]'::jsonb)),
    'aparelhos', coalesce((SELECT jsonb_agg(jsonb_build_object('aparelho', s.aparelho, 'criada_em', s.criada_em, 'ultimo_uso_em', s.ultimo_uso_em,
                                                                'vale_ate', s.vale_ate, 'encerrada_em', s.encerrada_em) ORDER BY s.criada_em DESC)
                             FROM toada.sessoes s WHERE s.pessoa_id = p.id), '[]'::jsonb))
  FROM toada.pessoas p
 WHERE p.id = p_pessoa
   AND (p.estado <> 'excluindo'
        OR EXISTS (SELECT 1 FROM toada.exclusoes e WHERE e.pessoa_id = p.id AND e.pedida_por = 'responsavel'
                    AND e.desfeita_em IS NULL AND e.apagada_em IS NULL AND e.apagar_em > now()));
$fn$;
COMMENT ON FUNCTION toada.meus_dados(uuid) IS 'Workflow 13: tudo o que o Toada guarda da pessoa (conta, perfil com o histórico, consentimentos com o histórico, o vínculo com o responsável e a autorização que ele aceitou, o tempo de uso por aparelho, as metas com o histórico, as medidas, as lesões, o histórico de peso, os alertas de segurança e os aparelhos), para baixar. Sem hash de token nem de código. Cada grupo acrescenta as suas tabelas (DEC-135, DEC-137, DEC-140, DEC-145, DEC-174, DEC-175).';

CREATE OR REPLACE FUNCTION toada.apagar_perfil(p_pessoa uuid, p_o_que text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_n integer := 0;
  v_k integer;
  v_mantidos integer := 0;
BEGIN
  IF p_o_que IS NULL OR p_o_que NOT IN ('saude', 'pesagens', 'corpo', 'objetivos', 'metas', 'tudo') THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido');
  END IF;
  PERFORM toada.encerrar_alertas_vencidos(p_pessoa);
  -- O histórico da parte sai junto (a pessoa pediu para apagar).
  DELETE FROM toada.historico_perfil h WHERE h.pessoa_id = p_pessoa
     AND (p_o_que = 'tudo' OR h.parte = p_o_que OR (p_o_que = 'objetivos' AND h.parte = 'experiencias'));
  GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
  IF p_o_que IN ('saude', 'tudo') THEN
    DELETE FROM toada.saude WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
    DELETE FROM toada.lesoes WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
    DELETE FROM toada.historico_peso WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
    -- O alerta que vale fica até sair (é a trava que protege a pessoa; sai com a conta, Q-223); o que já saiu, apaga.
    DELETE FROM toada.alertas_seguranca WHERE pessoa_id = p_pessoa AND encerrado_em IS NOT NULL; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
    -- Para a tela dizer que algo ficou (o IMC por idade não conta: nunca aparece à pessoa).
    SELECT count(*) INTO v_mantidos FROM toada.alertas_seguranca WHERE pessoa_id = p_pessoa AND encerrado_em IS NULL AND motivo <> 'imc_idade';
  END IF;
  IF p_o_que IN ('pesagens', 'tudo') THEN DELETE FROM toada.pesagens WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k; END IF;
  IF p_o_que IN ('corpo', 'tudo') THEN
    DELETE FROM toada.medidas WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
    DELETE FROM toada.corpo WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
  END IF;
  IF p_o_que IN ('objetivos', 'tudo') THEN
    DELETE FROM toada.experiencias WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
    DELETE FROM toada.objetivos WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
  END IF;
  -- As metas do dia e o histórico delas são contas feitas com o peso, o corpo, a saúde e o objetivo (a proteína em g/kg
  -- devolve o peso): apagar qualquer parte leva os dois, e as metas se calculam de novo no próximo pedido. A meta que a
  -- pessoa escolheu é dela e só sai com "metas" ou "tudo".
  DELETE FROM toada.metas_dia WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
  DELETE FROM toada.historico_metas WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
  IF p_o_que IN ('metas', 'tudo') THEN
    DELETE FROM toada.metas_escolhidas WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
  END IF;
  IF p_o_que = 'tudo' THEN
    UPDATE toada.pessoas SET rotina_trabalho = NULL, atualizada_em = now() WHERE id = p_pessoa AND rotina_trabalho IS NOT NULL;
    DELETE FROM toada.historico_perfil WHERE pessoa_id = p_pessoa;  -- o histórico da rotina, que o gatilho acabou de guardar
  END IF;
  RETURN jsonb_build_object('ok', true, 'apagados', v_n, 'alertas_mantidos', v_mantidos);
END
$fn$;
COMMENT ON FUNCTION toada.apagar_perfil(uuid, text) IS 'Workflow 11: apaga, a pedido da pessoa, a saúde, as pesagens, o corpo, os objetivos (com as experiências), as metas (com as escolhidas e o histórico) ou tudo isso, sempre com o histórico da parte. A saúde leva também as lesões, o histórico de peso e os alertas que já saíram (o que vale fica até sair, contado em alertas_mantidos); o corpo leva as medidas. Qualquer parte leva junto as metas do dia e o histórico delas (contas feitas com ela). A conta continua; a exclusão da conta inteira é o workflow 14.';

REVOKE ALL ON TABLE toada.medidas, toada.lesoes, toada.historico_peso, toada.alertas_seguranca FROM PUBLIC;
REVOKE ALL ON FUNCTION toada.so_adulto(), toada.pessoas_faixa_corpo(), toada.alertas_ativos(uuid), toada.restricoes(uuid),
  toada.por_que(uuid, text), toada.pode_gravar_saude(uuid), toada.registrar_medidas(uuid, jsonb), toada.mudar_lesao(uuid, jsonb),
  toada.lesoes_atuais(uuid), toada.salvar_historico_peso(uuid, jsonb), toada.abrir_alerta(uuid, text, text, integer),
  toada.encerrar_alerta(uuid, uuid), toada.encerrar_alerta_pela_regra(uuid, text), toada.alertas_da_pessoa(uuid),
  toada.encerrar_alertas_vencidos(uuid),
  toada.ver_perfil(uuid), toada.meus_dados(uuid), toada.apagar_perfil(uuid, text) FROM PUBLIC;
