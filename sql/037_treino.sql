-- 037_treino.sql — A musculação: o plano da semana, o treino de hoje, as séries e o fim do treino (entrega 2, DEC-230).
--
-- O que é: as tabelas do treino de musculação (planos_treino, dias_plano, sessoes_treino, series_treino) e as funções
--   dos workflows 40 (o plano da semana: T e T9) e 41 (a sessão: T2, T3, T4, T7 e T8). O plano sai por regra fixa,
--   sem IA (DEC-231): a semana é a mesma do modelo da primeira semana do app (app/motor.js, semana()), os exercícios
--   saem do molde de treino.divisoes-por-dias e do catálogo, pelo local, pela faixa e pelas lesões, e a carga sugerida
--   é a dupla progressão de treino.progressao-deload. Enquanto o catálogo e os protocolos de treino estão em rascunho
--   (Q-155), vale a versão em uso (toada.protocolo_em_uso), e a resposta diz rascunho: true (DEC-232).
-- Quem usa: o workflow 40 (POST /treino/semana, /treino/plano, /treino/plano/mudar-dia) e o 41 (POST /treino/hoje,
--   /treino/trocas, /treino/comecar, /treino/serie, /treino/dor, /treino/fim, /treino/desfazer-fim, /treino/historico,
--   /treino/sessao e /treino/exercicio). O 23 (o Hoje) pode chamar a toada.treino_do_hoje (entrega 2, a combinar com a
--   sessão da base). O teste é o testes/sql/treino.sql.
-- Pode rodar de novo: sim (IF NOT EXISTS e CREATE OR REPLACE).
-- Esquema: toada. Dono: toada_n8n. Dado sensível (LGPD, art. 11): os treinos, as cargas, a disposição e a dor. Nada se
--   grava sem o consentimento de saúde nem com a conta à espera do responsável (toada.pode_gravar_saude); a conta
--   pausada só vê. Tudo apaga em cascata com a conta.
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. As tabelas
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.planos_treino (
  id              bigint       GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  pessoa_id       uuid         NOT NULL REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  base            jsonb        NOT NULL,
  divisao         text         NOT NULL CHECK (divisao IN ('corpo_inteiro', 'superior_inferior', 'sem_musculacao')),
  ciclo_inicio    date         NOT NULL,
  ciclo_semanas   smallint     NOT NULL CHECK (ciclo_semanas BETWEEN 3 AND 8),
  protocolo_usado jsonb        NOT NULL DEFAULT '[]'::jsonb,
  criado_em       timestamptz  NOT NULL DEFAULT now(),
  encerrado_em    timestamptz
);
CREATE UNIQUE INDEX IF NOT EXISTS planos_treino_um_por_pessoa ON toada.planos_treino (pessoa_id) WHERE encerrado_em IS NULL;
COMMENT ON TABLE  toada.planos_treino IS 'O plano de treino da pessoa (dados.md, plano_musculacao): a divisão e o ciclo. Um em uso por pessoa; o antigo fica encerrado. Montado por regra fixa (DEC-231). Dado sensível.';
COMMENT ON COLUMN toada.planos_treino.id IS 'O plano.';
COMMENT ON COLUMN toada.planos_treino.pessoa_id IS 'A pessoa.';
COMMENT ON COLUMN toada.planos_treino.base IS 'O que montou o plano (dias, modalidades, objetivo, experiências, local e faixa): quando muda, a semana é montada de novo e o ciclo continua.';
COMMENT ON COLUMN toada.planos_treino.divisao IS 'corpo_inteiro (1 a 3 dias, e sempre de 14 a 17), superior_inferior (4 ou 5 dias) ou sem_musculacao (só corrida, bike ou caminhada).';
COMMENT ON COLUMN toada.planos_treino.ciclo_inicio IS 'A segunda-feira em que o ciclo atual começou (o ciclo e a semana leve, workflow 44).';
COMMENT ON COLUMN toada.planos_treino.ciclo_semanas IS 'Quantas semanas tem o ciclo: 6 para adultos e 4 de 14 a 17 (treino.progressao-deload e treino.adolescentes); a última é leve.';
COMMENT ON COLUMN toada.planos_treino.protocolo_usado IS 'Os protocolos e o catálogo usados, com a versão e o estado (rascunho até o CREF, DEC-232).';
COMMENT ON COLUMN toada.planos_treino.criado_em IS 'Quando o plano foi montado.';
COMMENT ON COLUMN toada.planos_treino.encerrado_em IS 'Quando deixou de valer (um plano novo entrou no lugar).';

CREATE TABLE IF NOT EXISTS toada.dias_plano (
  plano_id    bigint    NOT NULL REFERENCES toada.planos_treino (id) ON DELETE CASCADE,
  ordem       smallint  NOT NULL CHECK (ordem BETWEEN 1 AND 7),
  dia_semana  smallint  NOT NULL CHECK (dia_semana BETWEEN 1 AND 7),
  tipo        text      NOT NULL CHECK (tipo IN ('musculacao', 'corrida', 'bike', 'caminhada')),
  treino      text      CHECK (treino IN ('ci_a', 'ci_b', 'ci_c', 'sup_a', 'sup_b', 'inf_a', 'inf_b')),
  titulo      text      NOT NULL CHECK (length(titulo) BETWEEN 1 AND 80),
  sub         text      CHECK (length(sub) <= 120),
  perna_leve  boolean   NOT NULL DEFAULT false,
  longo       boolean   NOT NULL DEFAULT false,
  hora        time,
  PRIMARY KEY (plano_id, ordem),
  UNIQUE (plano_id, dia_semana),
  CHECK ((tipo = 'musculacao') = (treino IS NOT NULL))
);
COMMENT ON TABLE  toada.dias_plano IS 'Os dias do plano da semana (T e T9): o que cada dia tem. A pessoa muda o dia direto, sem proposta (arvore.md, T9).';
COMMENT ON COLUMN toada.dias_plano.plano_id IS 'O plano.';
COMMENT ON COLUMN toada.dias_plano.ordem IS 'A ordem do treino na semana (a do modelo da primeira semana).';
COMMENT ON COLUMN toada.dias_plano.dia_semana IS 'O dia da semana, de 1 (segunda) a 7 (domingo).';
COMMENT ON COLUMN toada.dias_plano.tipo IS 'musculacao, corrida, bike ou caminhada (as três últimas, da entrega 3; aqui só aparecem na semana).';
COMMENT ON COLUMN toada.dias_plano.treino IS 'Na musculação, qual treino do molde: ci_a, ci_b, ci_c (corpo inteiro), sup_a, sup_b, inf_a, inf_b.';
COMMENT ON COLUMN toada.dias_plano.titulo IS 'O nome que a pessoa lê ("Treino A · musculação"), o mesmo do modelo do app.';
COMMENT ON COLUMN toada.dias_plano.sub IS 'A linha de baixo ("Corpo inteiro", "até 5,5 km, pela fala").';
COMMENT ON COLUMN toada.dias_plano.perna_leve IS 'A musculação logo antes do treino longo fica com a perna leve (treino.concorrente).';
COMMENT ON COLUMN toada.dias_plano.longo IS 'O treino mais longo da semana (corrida ou bike), sempre por último.';
COMMENT ON COLUMN toada.dias_plano.hora IS 'O horário, quando a pessoa disser (dias_horarios_treino); vazio até lá.';

CREATE TABLE IF NOT EXISTS toada.sessoes_treino (
  id             bigint       GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  pessoa_id      uuid         NOT NULL REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  id_local       text         NOT NULL CHECK (id_local ~ '^[A-Za-z0-9_-]{8,64}$'),
  plano_id       bigint       REFERENCES toada.planos_treino (id) ON DELETE SET NULL,
  treino         text         CHECK (treino IN ('ci_a', 'ci_b', 'ci_c', 'sup_a', 'sup_b', 'inf_a', 'inf_b')),
  titulo         text         NOT NULL CHECK (length(titulo) BETWEEN 1 AND 80),
  dia            date         NOT NULL,
  inicio         timestamptz  NOT NULL,
  fim            timestamptz,
  estado         text         NOT NULL DEFAULT 'andamento' CHECK (estado IN ('andamento', 'feita')),
  leve           boolean      NOT NULL DEFAULT false,
  disposicao     text         CHECK (disposicao IN ('bem', 'cansada', 'com_dor')),
  exercicios     jsonb        NOT NULL DEFAULT '[]'::jsonb,
  como_foi       smallint     CHECK (como_foi BETWEEN 1 AND 5),
  observacao     text         CHECK (length(observacao) <= 500),
  dor_muscular   text[]       NOT NULL DEFAULT '{}',
  duracao_min    smallint     CHECK (duracao_min BETWEEN 1 AND 600),
  carga_sessao   integer      GENERATED ALWAYS AS (CASE WHEN como_foi IS NOT NULL AND duracao_min IS NOT NULL
                                                         THEN como_foi * 2 * duracao_min END) STORED,
  criada_em      timestamptz  NOT NULL DEFAULT now(),
  atualizada_em  timestamptz  NOT NULL DEFAULT now(),
  UNIQUE (pessoa_id, id_local),
  CHECK (fim IS NULL OR fim >= inicio),
  CHECK (estado = 'andamento' OR (fim IS NOT NULL AND duracao_min IS NOT NULL))
);
CREATE INDEX IF NOT EXISTS sessoes_treino_pessoa_dia ON toada.sessoes_treino (pessoa_id, dia DESC, inicio DESC);
COMMENT ON TABLE  toada.sessoes_treino IS 'Um treino de musculação feito (dados.md, sessao_treino): início, fim, duração, como foi e a observação. Dado sensível.';
COMMENT ON COLUMN toada.sessoes_treino.id IS 'A sessão.';
COMMENT ON COLUMN toada.sessoes_treino.pessoa_id IS 'A pessoa.';
COMMENT ON COLUMN toada.sessoes_treino.id_local IS 'O número que o aparelho deu à sessão: o mesmo pedido de novo (a fila sem internet) não duplica.';
COMMENT ON COLUMN toada.sessoes_treino.plano_id IS 'O plano de onde veio o treino.';
COMMENT ON COLUMN toada.sessoes_treino.treino IS 'Qual treino do molde (ci_a, sup_a...).';
COMMENT ON COLUMN toada.sessoes_treino.titulo IS 'O nome do treino ("Treino A").';
COMMENT ON COLUMN toada.sessoes_treino.dia IS 'O dia do treino, no fuso de Brasília.';
COMMENT ON COLUMN toada.sessoes_treino.inicio IS 'Quando começou ("Começar" em T2).';
COMMENT ON COLUMN toada.sessoes_treino.fim IS 'Quando terminou ("Salvar" em T4).';
COMMENT ON COLUMN toada.sessoes_treino.estado IS 'andamento (T3) ou feita (salva em T4).';
COMMENT ON COLUMN toada.sessoes_treino.leve IS 'A versão mais leve (a pessoa aceitou em T2, ou a semana leve).';
COMMENT ON COLUMN toada.sessoes_treino.disposicao IS 'A resposta opcional "Como você está?" de T2 (dados.md, disposicao): bem, cansada ou com_dor.';
COMMENT ON COLUMN toada.sessoes_treino.exercicios IS 'Os exercícios do treino como começou (a ordem, as trocas de hoje, as séries e as repetições), para voltar à tela de uso.';
COMMENT ON COLUMN toada.sessoes_treino.como_foi IS '"Como foi?" de T4, de 1 (muito leve) a 5 (muito puxado). Vira o esforço da carga (DEC-233).';
COMMENT ON COLUMN toada.sessoes_treino.observacao IS 'A observação opcional de T4 (até 500 letras).';
COMMENT ON COLUMN toada.sessoes_treino.dor_muscular IS 'Onde a pessoa disse que sentiu cansaço do músculo ("Senti dor", T3): ombro, joelho, costas ou outro.';
COMMENT ON COLUMN toada.sessoes_treino.duracao_min IS 'A duração, em minutos, do início ao fim.';
COMMENT ON COLUMN toada.sessoes_treino.carga_sessao IS 'A carga da sessão (DEC-063): o esforço, de 2 a 10 (o "como foi" × 2, DEC-233), vezes os minutos.';
COMMENT ON COLUMN toada.sessoes_treino.criada_em IS 'Quando chegou ao servidor.';
COMMENT ON COLUMN toada.sessoes_treino.atualizada_em IS 'A última mudança.';

CREATE TABLE IF NOT EXISTS toada.series_treino (
  id              bigint        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  sessao_id       bigint        NOT NULL REFERENCES toada.sessoes_treino (id) ON DELETE CASCADE,
  pessoa_id       uuid          NOT NULL REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  id_local        text          NOT NULL CHECK (id_local ~ '^[A-Za-z0-9_-]{8,64}$'),
  exercicio_id    text          NOT NULL CHECK (exercicio_id ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  exercicio_nome  text          NOT NULL CHECK (length(exercicio_nome) BETWEEN 1 AND 200),
  ordem           smallint      NOT NULL CHECK (ordem BETWEEN 1 AND 20),
  numero          smallint      NOT NULL CHECK (numero BETWEEN 1 AND 10),
  carga_kg        numeric(5,1)  CHECK (carga_kg > 0 AND carga_kg <= 500),
  repeticoes      smallint      CHECK (repeticoes BETWEEN 0 AND 100),
  segundos        smallint      CHECK (segundos BETWEEN 1 AND 600),
  rir             smallint      CHECK (rir BETWEEN 0 AND 3),
  pulada          boolean       NOT NULL DEFAULT false,
  feita_em        timestamptz   NOT NULL DEFAULT now(),
  UNIQUE (pessoa_id, id_local),
  UNIQUE (sessao_id, ordem, numero),
  CHECK (pulada OR repeticoes IS NOT NULL OR segundos IS NOT NULL)
);
CREATE INDEX IF NOT EXISTS series_treino_exercicio ON toada.series_treino (pessoa_id, exercicio_id, feita_em DESC);
COMMENT ON TABLE  toada.series_treino IS 'Cada série feita ou pulada (dados.md, serie). Dá a carga sugerida, o "na última", o histórico de cargas e os recordes.';
COMMENT ON COLUMN toada.series_treino.id IS 'A série.';
COMMENT ON COLUMN toada.series_treino.sessao_id IS 'A sessão.';
COMMENT ON COLUMN toada.series_treino.pessoa_id IS 'A pessoa.';
COMMENT ON COLUMN toada.series_treino.id_local IS 'O número que o aparelho deu à série: o mesmo pedido de novo não duplica.';
COMMENT ON COLUMN toada.series_treino.exercicio_id IS 'O exercício do catálogo.';
COMMENT ON COLUMN toada.series_treino.exercicio_nome IS 'O nome do exercício no dia (o catálogo pode mudar de versão).';
COMMENT ON COLUMN toada.series_treino.ordem IS 'A posição do exercício no treino daquele dia.';
COMMENT ON COLUMN toada.series_treino.numero IS 'Qual série do exercício (1, 2, 3...).';
COMMENT ON COLUMN toada.series_treino.carga_kg IS 'A carga, em kg (por halter, no que usa dois); vazia no peso do corpo e no elástico.';
COMMENT ON COLUMN toada.series_treino.repeticoes IS 'As repetições feitas.';
COMMENT ON COLUMN toada.series_treino.segundos IS 'Os segundos, nos exercícios de tempo (prancha, carregar).';
COMMENT ON COLUMN toada.series_treino.rir IS '"Quanto ainda dava?" (opcional): 0, 1, 2 ou 3 (3 ou mais).';
COMMENT ON COLUMN toada.series_treino.pulada IS 'A pessoa pulou a série.';
COMMENT ON COLUMN toada.series_treino.feita_em IS 'Quando a série foi feita (a hora do aparelho).';

-- O "Senti dor" no peito conta nos eventos de segurança do administrador com a origem pessoa (DEC-238).
DO $do$
DECLARE v_nome text;
BEGIN
  FOR v_nome IN SELECT c.conname FROM pg_constraint c
                 WHERE c.conrelid = 'toada.eventos_seguranca'::regclass AND c.contype = 'c'
                   AND pg_get_constraintdef(c.oid) LIKE '%origem%' AND c.conname <> 'eventos_seguranca_origem_lista' LOOP
    EXECUTE format('ALTER TABLE toada.eventos_seguranca DROP CONSTRAINT %I', v_nome);
  END LOOP;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'eventos_seguranca_origem_lista'
                    AND conrelid = 'toada.eventos_seguranca'::regclass) THEN
    ALTER TABLE toada.eventos_seguranca ADD CONSTRAINT eventos_seguranca_origem_lista
      CHECK (origem IN ('lista', 'dani', 'regra', 'pessoa'));
  END IF;
END
$do$;
COMMENT ON COLUMN toada.eventos_seguranca.origem IS 'Quem achou: lista (as palavras de risco), dani (o sinal da IA), regra (o motor) ou pessoa (o "Senti dor" no peito do treino, DEC-238).';

-- ---------------------------------------------------------------------------------------------------------------
-- 2. O catálogo e as regras fixas do rascunho (DEC-232)
-- ---------------------------------------------------------------------------------------------------------------
-- O catálogo em uso: a versão aprovada mais nova, ou, enquanto nenhuma está aprovada, a mais nova publicada (Q-155).
CREATE OR REPLACE VIEW toada.exercicios_em_uso AS
  SELECT e.*, p.estado AS catalogo_estado
    FROM toada.exercicios e
    JOIN toada.protocolos p ON p.id = e.catalogo_id AND p.versao = e.catalogo_versao
   WHERE p.versao = (SELECT coalesce((SELECT v.versao FROM toada.protocolos_vigentes v WHERE v.id = 'treino.exercicios'),
                                     (toada.protocolo_em_uso('treino.exercicios')).versao));
COMMENT ON VIEW toada.exercicios_em_uso IS 'O catálogo que o plano usa: o aprovado mais novo; enquanto o CREF não assina (Q-155), o mais novo publicado, em rascunho (DEC-232).';

-- Os protocolos de treino que o plano usa, com a versão e o estado (o "Por que" diz "rascunho").
CREATE OR REPLACE FUNCTION toada.protocolos_treino()
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT coalesce(jsonb_agg(jsonb_build_object('id', x.id, 'versao', p.versao, 'estado', p.estado) ORDER BY x.id), '[]'::jsonb)
    FROM unnest(ARRAY['treino.divisoes-por-dias', 'treino.progressao-deload', 'treino.volume-intensidade',
                      'treino.contraindicacoes', 'treino.adolescentes', 'treino.exercicios']) AS x(id)
    JOIN LATERAL (SELECT * FROM toada.protocolos q WHERE q.id = x.id AND q.retirado_em IS NULL
                   ORDER BY (q.estado = 'aprovado') DESC, q.versao_ordem DESC LIMIT 1) p ON true;
$fn$;
COMMENT ON FUNCTION toada.protocolos_treino() IS 'Os protocolos de treino em uso (o aprovado mais novo, ou o rascunho mais novo até o CREF), para o protocolo_usado e o "rascunho".';

-- O molde de cada treino, por padrão de movimento e nesta ordem (treino.divisoes-por-dias, seção 3).
CREATE OR REPLACE FUNCTION toada.molde_treino(p_treino text)
RETURNS text[]
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE p_treino
    WHEN 'ci_a'  THEN ARRAY['agachamento', 'empurrar_horizontal', 'puxar_vertical', 'dobradica_quadril', 'core']
    WHEN 'ci_b'  THEN ARRAY['dobradica_quadril', 'empurrar_vertical', 'puxar_horizontal', 'unilateral_pernas', 'carregar']
    WHEN 'ci_c'  THEN ARRAY['unilateral_pernas', 'empurrar_horizontal', 'puxar_horizontal', 'panturrilha', 'isolador_braco']
    WHEN 'sup_a' THEN ARRAY['empurrar_horizontal', 'puxar_horizontal', 'empurrar_vertical', 'puxar_vertical', 'isolador_braco']
    WHEN 'sup_b' THEN ARRAY['empurrar_vertical', 'puxar_vertical', 'empurrar_horizontal', 'puxar_horizontal', 'isolador_ombro']
    WHEN 'inf_a' THEN ARRAY['agachamento', 'dobradica_quadril', 'unilateral_pernas', 'panturrilha', 'core']
    WHEN 'inf_b' THEN ARRAY['dobradica_quadril', 'agachamento', 'unilateral_pernas', 'panturrilha', 'carregar']
  END;
$fn$;
COMMENT ON FUNCTION toada.molde_treino(text) IS 'Os padrões de movimento de cada treino, na ordem da sessão (treino.divisoes-por-dias, seção 3; "carregar ou core" fica carregar, e o que não há no local vira core).';

-- A ordem de escolha de cada padrão por local (treino.divisoes-por-dias, seção 4). Em casa, sem os equipamentos
-- perguntados (o "Antes do uso" ainda não existe), vale a lista "só com o peso do corpo" (DEC-231).
CREATE OR REPLACE FUNCTION toada.escolha_exercicios(p_local text)
RETURNS jsonb
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE p_local
    WHEN 'academia_completa' THEN '{
      "agachamento": ["leg-press", "agachamento-goblet", "agachamento-smith", "agachamento-hack", "agachamento-livre", "agachamento-frontal"],
      "dobradica_quadril": ["terra-romeno-halteres", "mesa-flexora", "hiperextensao-lombar", "terra-romeno-barra", "elevacao-quadril-barra", "levantamento-terra"],
      "empurrar_horizontal": ["supino-maquina", "supino-halteres", "supino-inclinado-halteres", "supino-reto-barra", "crucifixo-polia"],
      "empurrar_vertical": ["desenvolvimento-maquina", "desenvolvimento-halteres", "desenvolvimento-landmine", "desenvolvimento-barra"],
      "puxar_horizontal": ["remada-baixa-polia", "remada-maquina", "remada-unilateral-halter", "remada-curvada-barra"],
      "puxar_vertical": ["puxada-frente", "barra-fixa-assistida", "barra-fixa"],
      "unilateral_pernas": ["afundo-reverso", "subida-banco", "agachamento-bulgaro", "passada-andando"],
      "core": ["prancha", "pallof-elastico", "dead-bug", "prancha-lateral", "elevacao-pernas-suspenso"],
      "panturrilha": ["panturrilha-em-pe", "panturrilha-sentado"],
      "isolador_braco": ["rosca-direta-halteres", "rosca-barra", "triceps-polia", "triceps-frances-halter"],
      "isolador_ombro": ["elevacao-lateral-halteres", "face-pull", "crucifixo-inverso-halteres"],
      "carregar": ["caminhada-fazendeiro", "carregar-mala"]}'::jsonb
    WHEN 'academia_pequena' THEN '{
      "agachamento": ["agachamento-goblet", "sentar-levantar-banco", "agachamento-livre"],
      "dobradica_quadril": ["terra-romeno-halteres", "ponte-gluteo", "elevacao-quadril-barra", "terra-romeno-barra"],
      "empurrar_horizontal": ["supino-halteres", "supino-inclinado-halteres", "flexao-inclinada", "supino-reto-barra"],
      "empurrar_vertical": ["desenvolvimento-halteres", "desenvolvimento-landmine"],
      "puxar_horizontal": ["remada-unilateral-halter", "remada-baixa-polia", "remada-invertida"],
      "puxar_vertical": ["puxada-frente", "barra-fixa-negativa", "barra-fixa"],
      "unilateral_pernas": ["subida-banco", "afundo-reverso", "agachamento-bulgaro"],
      "core": ["dead-bug", "prancha", "prancha-lateral"],
      "panturrilha": ["panturrilha-em-pe", "panturrilha-unilateral-degrau"],
      "isolador_braco": ["rosca-martelo", "triceps-polia"],
      "isolador_ombro": ["elevacao-lateral-halteres", "face-pull"],
      "carregar": ["carregar-mala", "caminhada-fazendeiro"]}'::jsonb
    WHEN 'casa' THEN '{
      "agachamento": ["sentar-levantar-banco", "agachamento-peso-corpo"],
      "dobradica_quadril": ["ponte-gluteo", "ponte-gluteo-unilateral"],
      "empurrar_horizontal": ["flexao-inclinada", "flexao", "flexao-pes-elevados"],
      "empurrar_vertical": ["flexao-pike"],
      "puxar_horizontal": [],
      "puxar_vertical": [],
      "unilateral_pernas": ["afundo-reverso", "subida-banco", "agachamento-bulgaro"],
      "core": ["dead-bug", "bird-dog", "prancha", "prancha-lateral", "abdominal-curto"],
      "panturrilha": ["panturrilha-em-pe", "panturrilha-unilateral-degrau"],
      "isolador_braco": [],
      "isolador_ombro": [],
      "carregar": []}'::jsonb
    WHEN 'ar_livre' THEN '{
      "agachamento": ["agachamento-peso-corpo", "sentar-levantar-banco", "agachamento-elastico"],
      "dobradica_quadril": ["ponte-gluteo", "ponte-gluteo-unilateral", "good-morning-elastico"],
      "empurrar_horizontal": ["flexao-inclinada", "flexao", "flexao-pes-elevados", "supino-elastico"],
      "empurrar_vertical": ["flexao-pike", "desenvolvimento-elastico"],
      "puxar_horizontal": ["remada-invertida", "remada-elastico"],
      "puxar_vertical": ["barra-fixa-negativa", "barra-fixa", "puxada-elastico"],
      "unilateral_pernas": ["subida-banco", "afundo-reverso", "agachamento-bulgaro", "passada-andando", "afundo"],
      "core": ["prancha", "dead-bug", "elevacao-pernas-suspenso"],
      "panturrilha": ["panturrilha-unilateral-degrau"],
      "isolador_braco": [],
      "isolador_ombro": [],
      "carregar": ["prancha-lateral"]}'::jsonb
  END;
$fn$;
COMMENT ON FUNCTION toada.escolha_exercicios(text) IS 'A ordem de escolha de cada padrão por local (treino.divisoes-por-dias, seção 4, rascunho). Em casa, a lista do peso do corpo, até o Antes do uso perguntar os equipamentos (DEC-231).';

-- Os exercícios de tempo (segundos em vez de repetições).
CREATE OR REPLACE FUNCTION toada.exercicio_de_tempo(p_id text)
RETURNS boolean
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT p_id IN ('prancha', 'prancha-lateral', 'caminhada-fazendeiro', 'carregar-mala');
$fn$;
COMMENT ON FUNCTION toada.exercicio_de_tempo(text) IS 'Os exercícios feitos por tempo (prancha, prancha lateral, carregar): a série é em segundos.';

-- O degrau de carga de um exercício (treino.progressao-deload, seção 1, item 4): pelo equipamento, o menor aumento
-- que costuma existir. Vazio quando o exercício não tem carga (peso do corpo, elástico).
CREATE OR REPLACE FUNCTION toada.degrau_carga(p_equipamento text[])
RETURNS numeric
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE
    WHEN p_equipamento && ARRAY['maquina', 'polia'] THEN 2.5
    WHEN p_equipamento && ARRAY['barra'] THEN 2
    WHEN p_equipamento && ARRAY['halteres', 'kettlebell'] THEN 2
  END;
$fn$;
COMMENT ON FUNCTION toada.degrau_carga(text[]) IS 'O menor aumento de carga que costuma existir: 2,5 kg na máquina e na polia, 2 kg na barra e nos halteres. Vazio sem carga (DEC-231).';

-- As séries, as repetições, o tempo e o descanso pela faixa e pela experiência (treino.volume-intensidade e
-- treino.adolescentes, rascunho).
CREATE OR REPLACE FUNCTION toada.volume_treino(p_faixa text, p_experiencia text)
RETURNS jsonb
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE
    WHEN p_faixa = '14-17' THEN '{"series": 2, "rep_min": 10, "rep_max": 15, "segundos": 30, "rir": 3, "nivel": ["iniciante"]}'::jsonb
    WHEN p_experiencia = 'ja_treina' THEN '{"series": 3, "rep_min": 8, "rep_max": 12, "segundos": 40, "rir": 2, "nivel": ["iniciante", "intermediario"]}'::jsonb
    WHEN p_experiencia = 'voltando' THEN '{"series": 3, "rep_min": 8, "rep_max": 12, "segundos": 30, "rir": 2, "nivel": ["iniciante"]}'::jsonb
    ELSE '{"series": 2, "rep_min": 10, "rep_max": 12, "segundos": 30, "rir": 3, "nivel": ["iniciante"]}'::jsonb
  END;
$fn$;
COMMENT ON FUNCTION toada.volume_treino(text, text) IS 'Séries por exercício, a faixa de repetições, o tempo, quanto ainda dava e os níveis do catálogo que entram: começando 2 × 10–12; voltando e já treina 3 × 8–12; de 14 a 17, 2 × 10–15, sempre com folga (rascunho, DEC-231).';

-- ---------------------------------------------------------------------------------------------------------------
-- 3. A semana: a mesma do modelo da primeira semana do app (app/motor.js, semana(); DEC-231)
-- ---------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION toada.km_texto(p numeric)
RETURNS text
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT replace(trim(trailing '.' FROM trim(trailing '0' FROM to_char(floor(p * 100 + 1e-9) / 100, 'FM9999990.00'))), '.', ',');
$fn$;
COMMENT ON FUNCTION toada.km_texto(numeric) IS 'Os km como o app escreve (duas casas cortadas, vírgula, sem zeros à direita).';

CREATE OR REPLACE FUNCTION toada.tempo_texto(p_min numeric)
RETURNS text
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE WHEN floor(p_min / 60) > 0
              THEN floor(p_min / 60)::text || ' h' || CASE WHEN floor(p_min)::int % 60 > 0 THEN ' ' || (floor(p_min)::int % 60)::text || ' min' ELSE '' END
              ELSE (floor(p_min)::int % 60)::text || ' min' END;
$fn$;
COMMENT ON FUNCTION toada.tempo_texto(numeric) IS 'Os minutos como o app escreve ("1 h 6 min", "33 min").';

CREATE OR REPLACE FUNCTION toada.semana_modelo(p_pessoa uuid)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_fe      text;
  v_adol    boolean;
  v_o       toada.objetivos;
  v_mods    text[];
  v_dias    int;
  v_tem     boolean;
  v_cardio  text[];
  v_extra   numeric;
  v_teto_km numeric;
  v_teto    int;
  v_nmusc   int;
  v_ncardio int;
  v_conta   jsonb := '{}'::jsonb;
  v_zero    boolean;
  v_i       int := 0;
  v_dado    int := 0;
  v_mod     text;
  v_exp     jsonb;
  v_musc    jsonb := '[]'::jsonb;
  v_outros  jsonb := '[]'::jsonb;
  v_longos  jsonb := '[]'::jsonb;
  v_lista   jsonb := '[]'::jsonb;
  v_k       int;
  v_e       jsonb;
  v_bc      numeric;
  v_bb      numeric;
  v_a       int;
  v_b       int;
  v_ant     jsonb;
  c_corr    constant jsonb := '{"3_5km": 3, "5_10km": 5, "10_21km": 10, "mais_21km": 21}';
  c_bike    constant jsonb := '{"30min_1h": 30, "1_2h": 60, "2_3h": 120, "mais_3h": 180}';
BEGIN
  SELECT toada.faixa_etaria(data_nascimento) INTO v_fe FROM toada.pessoas WHERE id = p_pessoa;
  SELECT * INTO v_o FROM toada.objetivos WHERE pessoa_id = p_pessoa;
  IF v_fe IS NULL OR NOT FOUND THEN RETURN NULL; END IF;
  v_adol := v_fe = '14-17';
  SELECT coalesce(jsonb_object_agg(e.modalidade, jsonb_build_object('experiencia', e.experiencia, 'maior_treino_recente', e.maior_treino_recente)), '{}')
    INTO v_exp FROM toada.experiencias e WHERE e.pessoa_id = p_pessoa;
  v_mods := coalesce(v_o.modalidades, '{}');
  v_dias := greatest(1, least(7, coalesce(v_o.dias_treino, 1)));
  v_tem := 'musculacao' = ANY (v_mods);
  v_cardio := ARRAY(SELECT x FROM unnest(ARRAY['corrida', 'bike', 'caminhada']) x WHERE x = ANY (v_mods));
  v_extra := CASE WHEN v_adol THEN 1.05 ELSE 1.10 END;
  v_teto_km := CASE WHEN v_adol THEN 10 ELSE 21.1 END;
  v_teto := CASE WHEN v_adol THEN 3 WHEN v_exp -> 'musculacao' ->> 'experiencia' = 'ja_treina' THEN 5 ELSE 3 END;
  v_nmusc := CASE WHEN NOT v_tem THEN 0
                  WHEN cardinality(v_cardio) > 0 AND v_dias > 1 THEN least(v_teto, greatest(1, v_dias - cardinality(v_cardio)))
                  ELSE least(v_teto, v_dias) END;
  IF v_o.objetivo = 'corrida_bike' AND v_tem AND cardinality(v_cardio) > 0 AND v_dias > 1 THEN v_nmusc := 1; END IF;
  v_ncardio := CASE WHEN cardinality(v_cardio) > 0 THEN v_dias - v_nmusc ELSE 0 END;

  FOREACH v_mod IN ARRAY v_cardio LOOP v_conta := v_conta || jsonb_build_object(v_mod, 0); END LOOP;
  v_zero := 'corrida' = ANY (v_mods) AND NOT (c_corr ? coalesce(v_exp -> 'corrida' ->> 'maior_treino_recente', ''));
  WHILE v_dado < v_ncardio AND v_i < 50 LOOP
    v_mod := v_cardio[(v_i % cardinality(v_cardio)) + 1];
    v_i := v_i + 1;
    IF v_mod = 'corrida' AND v_zero AND (v_conta ->> 'corrida')::int >= 3 AND cardinality(v_cardio) > 1 THEN CONTINUE; END IF;
    IF v_mod = 'corrida' AND v_zero AND (v_conta ->> 'corrida')::int >= 3 THEN EXIT; END IF;
    v_conta := jsonb_set(v_conta, ARRAY[v_mod], to_jsonb((v_conta ->> v_mod)::int + 1));
    v_dado := v_dado + 1;
  END LOOP;

  -- A musculação pelos dias (divisoes-por-dias.md, seção 2). De 14 a 17, sempre corpo inteiro.
  IF v_nmusc > 0 THEN
    IF v_adol OR v_nmusc <= 3 THEN
      v_musc := (SELECT jsonb_agg(x ORDER BY n) FROM (VALUES
                  (1, '{"tipo": "musculacao", "treino": "ci_a", "titulo": "Treino A · musculação", "sub": "Corpo inteiro", "perna": true}'::jsonb),
                  (2, '{"tipo": "musculacao", "treino": "ci_b", "titulo": "Treino B · musculação", "sub": "Corpo inteiro", "perna": true}'::jsonb),
                  (3, '{"tipo": "musculacao", "treino": "ci_a", "titulo": "Treino A · musculação", "sub": "Corpo inteiro", "perna": true}'::jsonb)) AS t(n, x)
                 WHERE n <= v_nmusc);
    ELSE
      v_musc := (SELECT jsonb_agg(x ORDER BY n) FROM (VALUES
                  (1, '{"tipo": "musculacao", "treino": "sup_a", "titulo": "Superior A · musculação", "sub": "Peito, costas, ombros e braços", "perna": false}'::jsonb),
                  (2, '{"tipo": "musculacao", "treino": "inf_a", "titulo": "Inferior A · musculação", "sub": "Pernas, glúteos e tronco", "perna": true}'::jsonb),
                  (3, '{"tipo": "musculacao", "treino": "sup_b", "titulo": "Superior B · musculação", "sub": "Peito, costas, ombros e braços", "perna": false}'::jsonb),
                  (4, '{"tipo": "musculacao", "treino": "inf_b", "titulo": "Inferior B · musculação", "sub": "Pernas, glúteos e tronco", "perna": true}'::jsonb),
                  (5, '{"tipo": "musculacao", "treino": "ci_c", "titulo": "Treino C · musculação", "sub": "Corpo inteiro", "perna": true}'::jsonb)) AS t(n, x)
                 WHERE n <= v_nmusc);
    END IF;
  END IF;

  FOREACH v_mod IN ARRAY v_cardio LOOP
    v_e := coalesce(v_exp -> v_mod, '{}');
    FOR v_k IN 0 .. coalesce((v_conta ->> v_mod)::int, 0) - 1 LOOP
      IF v_mod = 'caminhada' THEN
        v_outros := v_outros || jsonb_build_object('tipo', 'caminhada', 'titulo', 'Caminhada leve', 'sub', '30 min');
      ELSIF v_mod = 'corrida' THEN
        v_bc := (c_corr ->> coalesce(v_e ->> 'maior_treino_recente', ''))::numeric;
        IF v_bc IS NULL THEN
          v_outros := v_outros || jsonb_build_object('tipo', 'corrida', 'titulo', 'Corrida · do zero aos 5 km', 'sub', 'Semana 1: caminhada e corrida alternadas');
        ELSIF v_k = 0 THEN
          v_longos := v_longos || jsonb_build_object('tipo', 'corrida', 'titulo', 'Corrida leve, a mais longa',
                                                     'sub', 'até ' || toada.km_texto(least(v_bc * v_extra, v_teto_km)) || ' km, pela fala', 'longo', true);
        ELSE
          v_outros := v_outros || jsonb_build_object('tipo', 'corrida', 'titulo', 'Corrida leve', 'sub', 'mais curta que a longa, pela fala');
        END IF;
      ELSE
        v_bb := (c_bike ->> coalesce(v_e ->> 'maior_treino_recente', ''))::numeric;
        IF v_bb IS NULL THEN
          v_outros := v_outros || jsonb_build_object('tipo', 'bike', 'titulo', 'Pedal leve', 'sub', '20 a 30 min');
        ELSIF v_k = 0 THEN
          v_longos := v_longos || jsonb_build_object('tipo', 'bike', 'titulo', 'Pedal leve, o mais longo', 'sub', 'até ' || toada.tempo_texto(v_bb * v_extra), 'longo', true);
        ELSE
          v_outros := v_outros || jsonb_build_object('tipo', 'bike', 'titulo', 'Pedal leve', 'sub', 'mais curto que o longo');
        END IF;
      END IF;
    END LOOP;
  END LOOP;

  -- A ordem: musculação e cardio alternados, e o treino longo por último; a musculação logo antes dele fica com a
  -- perna leve (concorrente.md).
  v_a := 0; v_b := 0;
  WHILE v_a < jsonb_array_length(v_musc) OR v_b < jsonb_array_length(v_outros) LOOP
    IF v_a < jsonb_array_length(v_musc) THEN v_lista := v_lista || jsonb_build_array(v_musc -> v_a); v_a := v_a + 1; END IF;
    IF v_b < jsonb_array_length(v_outros) THEN v_lista := v_lista || jsonb_build_array(v_outros -> v_b); v_b := v_b + 1; END IF;
  END LOOP;
  IF jsonb_array_length(v_longos) > 0 THEN
    v_ant := v_lista -> (jsonb_array_length(v_lista) - 1);
    IF v_ant IS NOT NULL AND v_ant ->> 'tipo' = 'musculacao' AND (v_ant ->> 'perna')::boolean THEN
      v_lista := jsonb_set(v_lista, ARRAY[(jsonb_array_length(v_lista) - 1)::text],
                           v_ant || jsonb_build_object('titulo', replace(v_ant ->> 'titulo', ' · musculação', ', perna leve · musculação'), 'perna_leve', true));
    END IF;
    v_lista := v_lista || v_longos;
  END IF;
  RETURN (SELECT coalesce(jsonb_agg(jsonb_strip_nulls(jsonb_build_object('tipo', x ->> 'tipo', 'treino', x ->> 'treino', 'titulo', x ->> 'titulo',
                                                                          'sub', x ->> 'sub', 'perna_leve', (x ->> 'perna_leve')::boolean,
                                                                          'longo', (x ->> 'longo')::boolean)) ORDER BY n), '[]'::jsonb)
            FROM jsonb_array_elements(v_lista) WITH ORDINALITY AS t(x, n));
END
$fn$;
COMMENT ON FUNCTION toada.semana_modelo(uuid) IS 'A semana do modelo da primeira semana, a mesma conta do app (app/motor.js, semana(); DEC-231): os treinos na ordem, com o tipo, o treino do molde, o título e a linha de baixo.';

-- Os dias da semana de cada quantidade de treinos: dias não seguidos quando dá (treino.divisoes-por-dias, seção 2).
CREATE OR REPLACE FUNCTION toada.dias_da_semana(p_n int)
RETURNS smallint[]
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE p_n WHEN 1 THEN '{3}'::smallint[] WHEN 2 THEN '{1,4}'::smallint[] WHEN 3 THEN '{1,3,5}'::smallint[]
                  WHEN 4 THEN '{1,2,4,5}'::smallint[] WHEN 5 THEN '{1,2,3,5,6}'::smallint[]
                  WHEN 6 THEN '{1,2,3,4,5,6}'::smallint[] ELSE '{1,2,3,4,5,6,7}'::smallint[] END;
$fn$;
COMMENT ON FUNCTION toada.dias_da_semana(int) IS 'Os dias de partida (1 = segunda): 1 treino na quarta; 2 na segunda e na quinta; 3 na segunda, quarta e sexta; e assim por diante. A pessoa muda em T9.';

-- A base do plano: o que, quando muda, monta a semana de novo.
CREATE OR REPLACE FUNCTION toada.base_plano(p_pessoa uuid)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT jsonb_build_object('faixa', toada.faixa_etaria(p.data_nascimento), 'objetivo', o.objetivo, 'modalidades', to_jsonb(o.modalidades),
                            'dias', o.dias_treino, 'local', o.local_treino,
                            'experiencias', coalesce((SELECT jsonb_object_agg(e.modalidade, jsonb_build_array(e.experiencia, e.maior_treino_recente))
                                                        FROM toada.experiencias e WHERE e.pessoa_id = p.id), '{}'))
    FROM toada.pessoas p JOIN toada.objetivos o ON o.pessoa_id = p.id WHERE p.id = p_pessoa;
$fn$;
COMMENT ON FUNCTION toada.base_plano(uuid) IS 'A faixa, o objetivo, as modalidades, os dias, o local e as experiências que montam o plano.';

-- O plano em uso, montado (ou remontado) quando falta ou quando a base mudou. O ciclo continua quando só a semana muda.
CREATE OR REPLACE FUNCTION toada.plano_em_uso(p_pessoa uuid)
RETURNS toada.planos_treino
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_base  jsonb := toada.base_plano(p_pessoa);
  v_p     toada.planos_treino;
  v_sem   jsonb;
  v_dias  smallint[];
  v_seg   date := date_trunc('week', (now() AT TIME ZONE 'America/Sao_Paulo')::date)::date;
  v_inicio date;
  v_ciclo smallint;
BEGIN
  IF v_base IS NULL THEN RETURN NULL; END IF;
  -- Duas chamadas ao mesmo tempo (o Hoje e a semana, na primeira abertura) não montam dois planos: a pessoa fica
  -- travada até o fim da transação, como na toada.abrir_alerta.
  PERFORM 1 FROM toada.pessoas WHERE id = p_pessoa FOR NO KEY UPDATE;
  SELECT * INTO v_p FROM toada.planos_treino WHERE pessoa_id = p_pessoa AND encerrado_em IS NULL FOR UPDATE;
  IF FOUND AND v_p.base = v_base THEN RETURN v_p; END IF;
  v_ciclo := CASE WHEN v_base ->> 'faixa' = '14-17' THEN 4 ELSE 6 END;
  v_inicio := CASE WHEN FOUND AND v_p.ciclo_semanas = v_ciclo THEN v_p.ciclo_inicio ELSE v_seg END;
  IF FOUND THEN UPDATE toada.planos_treino SET encerrado_em = now() WHERE id = v_p.id; END IF;
  v_sem := toada.semana_modelo(p_pessoa);
  INSERT INTO toada.planos_treino (pessoa_id, base, divisao, ciclo_inicio, ciclo_semanas, protocolo_usado)
  VALUES (p_pessoa, v_base,
          CASE WHEN NOT (v_sem @> '[{"tipo": "musculacao"}]') THEN 'sem_musculacao'
               WHEN v_sem @> '[{"treino": "sup_a"}]' THEN 'superior_inferior' ELSE 'corpo_inteiro' END,
          v_inicio, v_ciclo, toada.protocolos_treino())
  RETURNING * INTO v_p;
  v_dias := toada.dias_da_semana(jsonb_array_length(v_sem));
  INSERT INTO toada.dias_plano (plano_id, ordem, dia_semana, tipo, treino, titulo, sub, perna_leve, longo)
  SELECT v_p.id, n, v_dias[n], x ->> 'tipo', x ->> 'treino', x ->> 'titulo', x ->> 'sub',
         coalesce((x ->> 'perna_leve')::boolean, false), coalesce((x ->> 'longo')::boolean, false)
    FROM jsonb_array_elements(v_sem) WITH ORDINALITY AS t(x, n) WHERE n <= 7;
  RETURN v_p;
END
$fn$;
COMMENT ON FUNCTION toada.plano_em_uso(uuid) IS 'O plano que vale: monta pelo modelo (sem IA, DEC-231) quando ainda não há, ou quando a base mudou (os dias, o local, as modalidades, a faixa); o ciclo continua se o tamanho dele não mudou.';

-- ---------------------------------------------------------------------------------------------------------------
-- 4. Os exercícios de um treino e a carga sugerida
-- ---------------------------------------------------------------------------------------------------------------
-- Um exercício do catálogo serve para a pessoa: no local, no nível, sem região de lesão e, de 14 a 17, só os liberados.
CREATE OR REPLACE FUNCTION toada.exercicio_serve(p_e toada.exercicios_em_uso, p_local text, p_niveis text[], p_regioes text[], p_adol boolean)
RETURNS boolean
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT p_local = ANY (p_e.locais) AND p_e.nivel = ANY (p_niveis) AND NOT (p_e.regiao_carga && p_regioes)
         AND (NOT p_adol OR p_e.adolescentes);
$fn$;
COMMENT ON FUNCTION toada.exercicio_serve(toada.exercicios_em_uso, text, text[], text[], boolean) IS 'Se o exercício serve: existe no local, é do nível, não carrega uma região com lesão ou dor (treino.contraindicacoes) e, de 14 a 17, é liberado (treino.adolescentes).';

-- A escolha de um padrão: o primeiro da lista do local que serve (com a volta do ciclo, para variar na troca do
-- treino); sem nenhum, os substitutos do primeiro da lista que servem.
CREATE OR REPLACE FUNCTION toada.escolher_exercicio(p_padrao text, p_local text, p_niveis text[], p_regioes text[], p_adol boolean,
                                                    p_volta int DEFAULT 0, p_fora text[] DEFAULT '{}')
RETURNS text
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_lista text[] := toada.lista_texto(toada.escolha_exercicios(p_local) -> p_padrao);
  v_ok    text[];
BEGIN
  SELECT coalesce(array_agg(x ORDER BY n), '{}') INTO v_ok
    FROM unnest(v_lista) WITH ORDINALITY AS t(x, n)
    JOIN toada.exercicios_em_uso e ON e.id = x
   WHERE toada.exercicio_serve(e, p_local, p_niveis, p_regioes, p_adol) AND NOT (x = ANY (p_fora));
  IF cardinality(v_ok) = 0 AND cardinality(v_lista) > 0 THEN
    SELECT coalesce(array_agg(s ORDER BY n), '{}') INTO v_ok
      FROM toada.exercicios_em_uso f
      CROSS JOIN LATERAL unnest(f.substitutos) WITH ORDINALITY AS t(s, n)
      JOIN toada.exercicios_em_uso e ON e.id = s
     WHERE f.id = v_lista[1] AND toada.exercicio_serve(e, p_local, p_niveis, p_regioes, p_adol) AND NOT (s = ANY (p_fora));
  END IF;
  IF cardinality(v_ok) = 0 THEN RETURN NULL; END IF;
  RETURN v_ok[(greatest(p_volta, 0) % cardinality(v_ok)) + 1];
END
$fn$;
COMMENT ON FUNCTION toada.escolher_exercicio(text, text, text[], text[], boolean, int, text[]) IS 'O exercício de um padrão para a pessoa: o primeiro da ordem de escolha do local que serve, ou o seguinte na troca do treino; sem nenhum, um substituto do catálogo que serve; vazio quando o local não tem o padrão.';

-- A carga e as repetições sugeridas para a próxima sessão (treino.progressao-deload, seção 1: a dupla progressão).
CREATE OR REPLACE FUNCTION toada.series_adolescente(p_pessoa uuid, p_exercicio text)
RETURNS int
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT coalesce(max(n), 0)::int FROM (
    SELECT count(*) AS n FROM toada.series_treino s JOIN toada.sessoes_treino t ON t.id = s.sessao_id
     WHERE s.pessoa_id = p_pessoa AND s.exercicio_id = p_exercicio AND t.estado = 'feita' AND NOT s.pulada
     GROUP BY s.sessao_id) x;
$fn$;
COMMENT ON FUNCTION toada.series_adolescente(uuid, text) IS 'O maior número de séries feitas (as puladas não contam) que a pessoa já registrou de um exercício numa sessão feita: de 14 a 17, a terceira série, depois de conquistada, fica (DEC-238).';

CREATE OR REPLACE FUNCTION toada.carga_sugerida(p_pessoa uuid, p_exercicio text, p_rep_min int, p_rep_max int, p_adol boolean,
                                                p_sem_subir boolean DEFAULT false)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_e       toada.exercicios_em_uso;
  v_ult     bigint;
  v_carga   numeric;
  v_minrep  int;
  v_maxrep  int;
  v_rir_ok  boolean;
  v_degrau  numeric;
  v_topo    int;
  v_series  jsonb;
  v_quando  timestamptz;
  v_antes   bigint;
  v_cant    numeric;
  v_rant    int;
  v_porque  text;
  v_tres    boolean;
BEGIN
  SELECT * INTO v_e FROM toada.exercicios_em_uso WHERE id = p_exercicio;
  -- A última sessão feita com esse exercício (séries não puladas).
  SELECT s.sessao_id INTO v_ult FROM toada.series_treino s JOIN toada.sessoes_treino t ON t.id = s.sessao_id
   WHERE s.pessoa_id = p_pessoa AND s.exercicio_id = p_exercicio AND NOT s.pulada AND t.estado = 'feita'
   ORDER BY t.inicio DESC LIMIT 1;
  IF v_ult IS NULL THEN
    RETURN jsonb_build_object('carga_kg', NULL, 'repeticoes', p_rep_max, 'porque', 'primeira_vez', 'ultima', '[]'::jsonb);
  END IF;
  SELECT max(carga_kg), min(repeticoes), max(repeticoes), bool_and(CASE WHEN p_adol THEN coalesce(rir >= 3, false) ELSE rir IS NULL OR rir >= 1 END), max(feita_em),
         jsonb_agg(jsonb_build_object('numero', numero, 'carga_kg', carga_kg, 'repeticoes', repeticoes, 'segundos', segundos) ORDER BY numero)
    INTO v_carga, v_minrep, v_maxrep, v_rir_ok, v_quando, v_series
    FROM toada.series_treino WHERE sessao_id = v_ult AND exercicio_id = p_exercicio AND NOT pulada;
  IF toada.exercicio_de_tempo(p_exercicio) THEN
    RETURN jsonb_build_object('carga_kg', v_carga, 'repeticoes', NULL, 'porque', 'tempo', 'ultima', v_series);
  END IF;
  -- De 14 a 17 (treino.adolescentes, DEC-238): primeiro as repetições até o topo, depois uma série a mais (a terceira),
  -- só então a carga. Já fez 3 séries do exercício alguma vez: a terceira fica (toada.series_adolescente).
  v_tres := p_adol AND toada.series_adolescente(p_pessoa, p_exercicio) >= 3;
  v_degrau := toada.degrau_carga(v_e.equipamento);
  -- Sem carga (peso do corpo, elástico): as repetições sobem até 20 (30 no peso do corpo); depois a troca vem por proposta.
  IF v_carga IS NULL OR v_degrau IS NULL THEN
    IF p_adol AND NOT v_tres AND NOT p_sem_subir AND v_minrep >= p_rep_max AND v_rir_ok
       -- A técnica antes nas 3 primeiras semanas do exercício, como no caminho com carga.
       AND (SELECT min(x.feita_em) FROM toada.series_treino x WHERE x.pessoa_id = p_pessoa AND x.exercicio_id = p_exercicio
              AND NOT x.pulada) <= now() - interval '21 days' THEN
      RETURN jsonb_build_object('carga_kg', v_carga, 'repeticoes', p_rep_min, 'porque', 'serie_a_mais', 'series', 3, 'ultima', v_series);
    END IF;
    -- De 14 a 17, as repetições ficam até o topo da faixa (15, treino.adolescentes).
    v_topo := CASE WHEN p_adol THEN p_rep_max WHEN v_e.equipamento <@ ARRAY['peso_do_corpo', 'banco', 'degrau', 'barra_fixa'] THEN 30 ELSE 20 END;
    RETURN jsonb_build_object('carga_kg', v_carga, 'repeticoes', least(coalesce(v_maxrep, p_rep_max) + CASE WHEN p_sem_subir THEN 0 ELSE 1 END, v_topo),
                              'porque', 'sem_carga', 'ultima', v_series);
  END IF;
  IF p_sem_subir THEN
    RETURN jsonb_build_object('carga_kg', v_carga, 'repeticoes', least(greatest(v_minrep, p_rep_min), p_rep_max), 'porque', 'sem_subir', 'ultima', v_series);
  END IF;
  -- Item 6: as repetições caíram abaixo do início da faixa com a carga nova em 2 sessões seguidas: volta um degrau.
  SELECT s.sessao_id INTO v_antes FROM toada.series_treino s JOIN toada.sessoes_treino t ON t.id = s.sessao_id
   WHERE s.pessoa_id = p_pessoa AND s.exercicio_id = p_exercicio AND NOT s.pulada AND t.estado = 'feita' AND s.sessao_id <> v_ult
   ORDER BY t.inicio DESC LIMIT 1;
  IF v_antes IS NOT NULL THEN
    SELECT max(carga_kg), min(repeticoes) INTO v_cant, v_rant FROM toada.series_treino WHERE sessao_id = v_antes AND exercicio_id = p_exercicio AND NOT pulada;
    IF v_cant = v_carga AND v_minrep < p_rep_min AND v_rant < p_rep_min AND v_carga - v_degrau > 0 THEN
      RETURN jsonb_build_object('carga_kg', v_carga - v_degrau, 'repeticoes', p_rep_min, 'porque', 'desceu', 'ultima', v_series);
    END IF;
  END IF;
  -- O degrau passa de 5% da carga: a carga fica e as repetições passam do topo, até 15 e depois 20 (item 5).
  -- De 14 a 17, as repetições nunca passam de 15 (treino.adolescentes): o degrau grande espera no topo da faixa.
  v_topo := CASE WHEN v_degrau > v_carga * 0.05 AND NOT p_adol THEN 20 ELSE p_rep_max END;
  IF v_minrep >= v_topo AND v_rir_ok
     -- De 14 a 17 (treino.adolescentes): a técnica antes da carga nas 3 primeiras semanas do exercício, e a carga sobe
     -- no máximo a cada 2 semanas (a carga atual chegou há menos de 14 dias: espera).
     AND NOT (p_adol AND ((SELECT min(x.feita_em) FROM toada.series_treino x WHERE x.pessoa_id = p_pessoa AND x.exercicio_id = p_exercicio
                                AND NOT x.pulada) > now() - interval '21 days'
                          OR (SELECT min(x.feita_em) FROM toada.series_treino x WHERE x.pessoa_id = p_pessoa AND x.exercicio_id = p_exercicio
                                AND NOT x.pulada AND x.carga_kg >= v_carga) > now() - interval '14 days')) THEN
    IF p_adol AND NOT v_tres THEN
      -- A série a mais vem antes da carga (DEC-238): a carga fica, as repetições voltam ao início da faixa.
      RETURN jsonb_build_object('carga_kg', v_carga, 'repeticoes', p_rep_min, 'porque', 'serie_a_mais', 'series', 3, 'ultima', v_series);
    END IF;
    v_porque := 'subiu';
    RETURN jsonb_build_object('carga_kg', v_carga + v_degrau, 'repeticoes', p_rep_min, 'porque', v_porque, 'ultima', v_series,
                              'antes_kg', v_carga);
  END IF;
  RETURN jsonb_build_object('carga_kg', v_carga, 'repeticoes', least(v_maxrep + 1, v_topo),
                            'porque', CASE WHEN v_topo > p_rep_max THEN 'sem_degrau' ELSE 'repeticoes' END, 'ultima', v_series);
END
$fn$;
COMMENT ON FUNCTION toada.carga_sugerida(uuid, text, int, int, boolean, boolean) IS 'A dupla progressão (treino.progressao-deload, seção 1, rascunho): primeiro as repetições, depois a carga, um degrau por vez, quando todas as séries chegaram ao topo da faixa com folga; o degrau acima de 5% espera as repetições até 20; duas sessões abaixo do início da faixa com a carga nova voltam um degrau; de 14 a 17, com 3 ou mais de folga, uma série a mais antes da carga (DEC-238) e a carga no máximo a cada 2 semanas; sem subir (alerta, semana leve, versão leve) repete a carga.';

-- O treino montado: os exercícios de um treino do molde para a pessoa, com as séries, as repetições, a carga sugerida e
-- o "na última". Também diz o que saiu por causa de uma lesão (o aviso de T2).
CREATE OR REPLACE FUNCTION toada.montar_treino(p_pessoa uuid, p_treino text, p_perna_leve boolean DEFAULT false, p_volta int DEFAULT 0)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_fe      text;
  v_adol    boolean;
  v_r       jsonb := toada.restricoes(p_pessoa);
  v_local   text;
  v_exp     text;
  v_vol     jsonb;
  v_niveis  text[];
  v_reg     text[];
  v_padrao  text;
  v_id      text;
  v_sem     text;
  v_e       toada.exercicios_em_uso;
  v_series  int;
  v_desc    int;
  v_lista   jsonb := '[]'::jsonb;
  v_saiu    jsonb := '[]'::jsonb;
  v_usados  text[] := '{}';
  v_min     numeric := 5;
  v_sub     boolean;
  v_cs      jsonb;
  v_ordem   int := 0;
BEGIN
  SELECT toada.faixa_etaria(p.data_nascimento), o.local_treino, e.experiencia INTO v_fe, v_local, v_exp
    FROM toada.pessoas p JOIN toada.objetivos o ON o.pessoa_id = p.id
    LEFT JOIN toada.experiencias e ON e.pessoa_id = p.id AND e.modalidade = 'musculacao'
   WHERE p.id = p_pessoa;
  IF v_local IS NULL OR toada.molde_treino(p_treino) IS NULL THEN RETURN NULL; END IF;
  v_adol := v_fe = '14-17';
  v_vol := toada.volume_treino(v_fe, v_exp);
  v_niveis := toada.lista_texto(v_vol -> 'nivel');
  SELECT coalesce(array_agg(DISTINCT l ->> 'regiao'), '{}') INTO v_reg
    FROM jsonb_array_elements(toada.lesoes_atuais(p_pessoa)) l WHERE l ->> 'regiao' <> 'outra';
  v_sub := coalesce((v_r ->> 'sem_progressao')::boolean, false);
  FOREACH v_padrao IN ARRAY toada.molde_treino(p_treino) LOOP
    -- A perna leve (treino.concorrente): sem a dobradiça de quadril antes do treino longo.
    CONTINUE WHEN p_perna_leve AND v_padrao = 'dobradica_quadril';
    v_id := toada.escolher_exercicio(v_padrao, v_local, v_niveis, v_reg, v_adol, p_volta, v_usados);
    -- O que teria entrado sem a lesão (o aviso "Sem o joelho por enquanto").
    IF cardinality(v_reg) > 0 THEN
      v_sem := toada.escolher_exercicio(v_padrao, v_local, v_niveis, '{}', v_adol, p_volta, v_usados);
      IF v_sem IS NOT NULL AND v_sem IS DISTINCT FROM v_id THEN
        v_saiu := v_saiu || jsonb_build_object('saiu', (SELECT nome FROM toada.exercicios_em_uso WHERE id = v_sem),
                                               'entrou', (SELECT nome FROM toada.exercicios_em_uso WHERE id = v_id),
                                               'regioes', (SELECT to_jsonb(array(SELECT unnest(regiao_carga) INTERSECT SELECT unnest(v_reg)))
                                                             FROM toada.exercicios_em_uso WHERE id = v_sem));
      END IF;
    END IF;
    -- Em casa, sem puxar: vira core (treino.divisoes-por-dias, seção 4); sem o padrão no local, ele sai.
    IF v_id IS NULL AND v_padrao IN ('carregar', 'isolador_braco', 'isolador_ombro', 'puxar_horizontal', 'puxar_vertical') THEN
      v_id := toada.escolher_exercicio('core', v_local, v_niveis, v_reg, v_adol, p_volta + 1, v_usados);
    END IF;
    CONTINUE WHEN v_id IS NULL OR v_id = ANY (v_usados);
    v_usados := v_usados || v_id;
    SELECT * INTO v_e FROM toada.exercicios_em_uso WHERE id = v_id;
    v_ordem := v_ordem + 1;
    v_series := (v_vol ->> 'series')::int;
    IF p_perna_leve AND v_padrao IN ('agachamento', 'unilateral_pernas') THEN v_series := least(v_series, 2); END IF;
    v_desc := CASE WHEN v_e.varias_articulacoes THEN 90 ELSE 60 END;
    -- Na perna leve, o agachamento e o unilateral repetem a carga e as repetições (não gastam a progressão).
    v_cs := toada.carga_sugerida(p_pessoa, v_id, (v_vol ->> 'rep_min')::int, (v_vol ->> 'rep_max')::int, v_adol,
                                 v_sub OR (p_perna_leve AND v_padrao IN ('agachamento', 'unilateral_pernas')));
    -- De 14 a 17, a terceira série: a que a carga sugerida pediu agora, ou a que já foi conquistada (DEC-238).
    IF v_adol AND NOT (p_perna_leve AND v_padrao IN ('agachamento', 'unilateral_pernas'))
       AND (v_cs ? 'series' OR toada.series_adolescente(p_pessoa, v_id) >= 3) THEN
      v_series := 3;
    END IF;
    v_lista := v_lista || jsonb_build_object(
      'ordem', v_ordem, 'exercicio_id', v_id, 'nome', v_e.nome, 'padrao', v_e.padrao_movimento,
      'regiao_carga', to_jsonb(v_e.regiao_carga), 'series', v_series,
      'rep_min', CASE WHEN NOT toada.exercicio_de_tempo(v_id) THEN (v_vol ->> 'rep_min')::int END,
      'rep_max', CASE WHEN NOT toada.exercicio_de_tempo(v_id) THEN (v_vol ->> 'rep_max')::int END,
      'repeticoes', CASE WHEN NOT toada.exercicio_de_tempo(v_id) THEN v_cs -> 'repeticoes' END,
      'segundos', CASE WHEN toada.exercicio_de_tempo(v_id) THEN coalesce((v_cs -> 'ultima' -> 0 ->> 'segundos')::int, (v_vol ->> 'segundos')::int) END,
      -- No modo cuidado, sem números de carga (DEC-011; triagem sem liberação).
      'carga_kg', CASE WHEN (v_r ->> 'modo_cuidado')::boolean THEN NULL ELSE v_cs -> 'carga_kg' END,
      'por_halter', v_e.equipamento && ARRAY['halteres'] AND NOT v_e.equipamento && ARRAY['barra', 'maquina', 'polia'],
      'tem_carga', toada.degrau_carga(v_e.equipamento) IS NOT NULL,
      'porque', v_cs -> 'porque', 'antes_kg', v_cs -> 'antes_kg', 'ultima', v_cs -> 'ultima',
      'descanso_s', v_desc, 'rir_alvo', (v_vol ->> 'rir')::int);
    v_min := v_min + v_series * (0.75 + v_desc / 60.0);
  END LOOP;
  RETURN jsonb_build_object('treino', p_treino, 'exercicios', v_lista, 'saiu_por_lesao', v_saiu,
    'minutos', (ceil(v_min / 5) * 5)::int, 'series', (SELECT coalesce(sum((x ->> 'series')::int), 0) FROM jsonb_array_elements(v_lista) x),
    'adolescente', v_adol, 'rascunho', EXISTS (SELECT 1 FROM jsonb_array_elements(toada.protocolos_treino()) p WHERE p ->> 'estado' <> 'aprovado'));
END
$fn$;
COMMENT ON FUNCTION toada.montar_treino(uuid, text, boolean, int) IS 'Os exercícios de um treino do molde para a pessoa (DEC-231): um por padrão, pelo local, pelo nível, pelas lesões e pela faixa; as séries, as repetições ou o tempo, o descanso, a carga sugerida (sem números no modo cuidado), o "na última", o tempo estimado e o que saiu por causa de uma lesão.';

-- ---------------------------------------------------------------------------------------------------------------
-- 5. O que a pessoa pode fazer agora no treino
-- ---------------------------------------------------------------------------------------------------------------
-- Vazio quando pode treinar e registrar; senão, o motivo: o da pode_gravar_saude, conta_pausada (só ver),
-- treino_pausado (o alerta de segurança), modo_cuidado (o plano não é montado; só registra, DEC-231) ou sem_musculacao.
CREATE OR REPLACE FUNCTION toada.estado_treino(p_pessoa uuid)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_estado text;
  v_m      text;
  v_r      jsonb;
BEGIN
  SELECT estado INTO v_estado FROM toada.pessoas WHERE id = p_pessoa;
  IF v_estado IS NULL OR v_estado IN ('excluindo', 'aguardando_responsavel') THEN
    RETURN jsonb_build_object('pode_ver', false, 'motivo', coalesce(v_estado, 'sem_conta'));
  END IF;
  IF NOT toada.saude_consentida(p_pessoa) THEN RETURN jsonb_build_object('pode_ver', false, 'motivo', 'sem_consentimento'); END IF;
  IF NOT EXISTS (SELECT 1 FROM toada.objetivos WHERE pessoa_id = p_pessoa) THEN RETURN jsonb_build_object('pode_ver', false, 'motivo', 'sem_perfil'); END IF;
  v_r := toada.restricoes(p_pessoa);
  RETURN jsonb_build_object('pode_ver', true,
    'pode_registrar', v_estado = 'ativa',
    'treino_pausado', coalesce((v_r ->> 'treino_bloqueado')::boolean, false),
    'modo_cuidado', coalesce((v_r ->> 'modo_cuidado')::boolean, false),
    'sem_progressao', coalesce((v_r ->> 'sem_progressao')::boolean, false),
    'conta_pausada', v_estado = 'pausada',
    'faixa', v_r ->> 'faixa_etaria',
    'lesoes', toada.lesoes_atuais(p_pessoa));
END
$fn$;
COMMENT ON FUNCTION toada.estado_treino(uuid) IS 'O que vale para o treino agora: se pode ver (a conta, o consentimento de saúde e o começo), se pode registrar (a conta ativa), o treino pausado pelo alerta de segurança, o modo cuidado, a progressão parada e as lesões.';

-- A semana do ciclo (1 a N) e se a semana é leve pelo calendário (o resto do ciclo, os sinais, fica no workflow 44).
CREATE OR REPLACE FUNCTION toada.semana_do_ciclo(p_plano toada.planos_treino, p_dia date DEFAULT NULL)
RETURNS int
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT ((greatest(coalesce(p_dia, (now() AT TIME ZONE 'America/Sao_Paulo')::date) - p_plano.ciclo_inicio, 0) / 7) % p_plano.ciclo_semanas) + 1;
$fn$;
COMMENT ON FUNCTION toada.semana_do_ciclo(toada.planos_treino, date) IS 'A semana do ciclo num dia (1 a ciclo_semanas); a última é a semana leve pelo calendário.';

-- A volta do ciclo (0, 1, 2...): na troca do treino, os exercícios mudam e a divisão fica (T10).
CREATE OR REPLACE FUNCTION toada.volta_do_ciclo(p_plano toada.planos_treino, p_dia date DEFAULT NULL)
RETURNS int
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT (greatest(coalesce(p_dia, (now() AT TIME ZONE 'America/Sao_Paulo')::date) - p_plano.ciclo_inicio, 0) / 7) / p_plano.ciclo_semanas;
$fn$;
COMMENT ON FUNCTION toada.volta_do_ciclo(toada.planos_treino, date) IS 'Quantos ciclos já passaram desde o começo do plano: escolhe a variação dos exercícios na troca do treino.';

-- ---------------------------------------------------------------------------------------------------------------
-- 6. Workflow 40: a semana (T) e o plano da semana (T9)
-- ---------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION toada.treino_semana(p_pessoa uuid)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_est   jsonb := toada.estado_treino(p_pessoa);
  v_p     toada.planos_treino;
  v_hoje  date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  v_seg   date := date_trunc('week', (now() AT TIME ZONE 'America/Sao_Paulo')::date)::date;
  v_dias  jsonb;
  v_hj    jsonb;
  v_sc    int;
  v_andam jsonb;
BEGIN
  IF NOT (v_est ->> 'pode_ver')::boolean THEN RETURN jsonb_build_object('ok', false, 'motivo', v_est ->> 'motivo'); END IF;
  -- A conta pausada só vê, e o modo cuidado não monta plano (DEC-231): fica o que já havia.
  IF (v_est ->> 'conta_pausada')::boolean OR (v_est ->> 'modo_cuidado')::boolean THEN
    SELECT * INTO v_p FROM toada.planos_treino WHERE pessoa_id = p_pessoa AND encerrado_em IS NULL;
  ELSE
    v_p := toada.plano_em_uso(p_pessoa);
  END IF;
  IF v_p.id IS NULL THEN RETURN jsonb_build_object('ok', true, 'estado', v_est, 'plano', NULL, 'dias', '[]'::jsonb); END IF;
  v_sc := toada.semana_do_ciclo(v_p);
  -- Os 7 dias desta semana: o planejado, o feito (as sessões salvas) e o hoje.
  SELECT jsonb_agg(jsonb_strip_nulls(jsonb_build_object(
           'dia', d, 'dia_semana', extract(isodow FROM d)::int, 'hoje', d = v_hoje,
           'tipo', dp.tipo, 'treino', dp.treino, 'titulo', dp.titulo, 'sub', dp.sub, 'hora', to_char(dp.hora, 'HH24:MI'),
           'perna_leve', CASE WHEN dp.perna_leve THEN true END,
           'feitos', (SELECT jsonb_agg(jsonb_build_object('id', s.id, 'titulo', s.titulo, 'minutos', s.duracao_min) ORDER BY s.inicio)
                        FROM toada.sessoes_treino s WHERE s.pessoa_id = p_pessoa AND s.dia = d AND s.estado = 'feita'),
           'descanso', CASE WHEN dp.tipo IS NULL THEN true END)) ORDER BY d)
    INTO v_dias
    FROM generate_series(v_seg, v_seg + 6, interval '1 day') AS g(dd)
    CROSS JOIN LATERAL (SELECT g.dd::date AS d) x
    LEFT JOIN toada.dias_plano dp ON dp.plano_id = v_p.id AND dp.dia_semana = extract(isodow FROM x.d);
  SELECT x INTO v_hj FROM jsonb_array_elements(v_dias) x WHERE (x ->> 'hoje')::boolean;
  -- O treino de hoje, em resumo (o número de exercícios e o tempo), e a sessão em andamento, se houver.
  IF v_hj ->> 'tipo' = 'musculacao' AND NOT (v_est ->> 'modo_cuidado')::boolean THEN
    v_hj := v_hj || (SELECT jsonb_build_object('exercicios', jsonb_array_length(m -> 'exercicios'), 'minutos', m -> 'minutos')
                       FROM toada.montar_treino(p_pessoa, v_hj ->> 'treino', coalesce((v_hj ->> 'perna_leve')::boolean, false), toada.volta_do_ciclo(v_p)) m);
  END IF;
  SELECT jsonb_build_object('id_local', s.id_local, 'titulo', s.titulo, 'inicio', s.inicio) INTO v_andam
    FROM toada.sessoes_treino s WHERE s.pessoa_id = p_pessoa AND s.estado = 'andamento' AND s.inicio > now() - interval '12 hours'
   ORDER BY s.inicio DESC LIMIT 1;
  RETURN jsonb_build_object('ok', true, 'estado', v_est,
    'plano', jsonb_build_object('id', v_p.id, 'divisao', v_p.divisao, 'ciclo_semana', v_sc, 'ciclo_semanas', v_p.ciclo_semanas,
                                'proxima_leve', v_sc = v_p.ciclo_semanas - 1, 'semana_leve', v_sc = v_p.ciclo_semanas,
                                'primeira_semana', v_p.ciclo_inicio = v_seg AND NOT EXISTS (SELECT 1 FROM toada.sessoes_treino s WHERE s.pessoa_id = p_pessoa AND s.estado = 'feita' AND s.dia < v_seg)),
    'dias', v_dias, 'hoje', v_hj,
    'constancia', jsonb_build_object('feitos', (SELECT count(*) FROM toada.sessoes_treino s WHERE s.pessoa_id = p_pessoa AND s.estado = 'feita' AND s.dia BETWEEN v_seg AND v_seg + 6),
                                     'planejados', (SELECT count(*) FROM toada.dias_plano dp WHERE dp.plano_id = v_p.id AND dp.tipo = 'musculacao')),
    'em_andamento', v_andam,
    'tem_historico', EXISTS (SELECT 1 FROM toada.sessoes_treino s WHERE s.pessoa_id = p_pessoa AND s.estado = 'feita'));
END
$fn$;
COMMENT ON FUNCTION toada.treino_semana(uuid) IS 'Workflow 40 (POST /treino/semana), a tela T: o estado do treino, o plano (montado na hora quando falta, DEC-231), a semana do ciclo, os 7 dias com o planejado e o feito, o treino de hoje em resumo, a constância e a sessão em andamento.';

CREATE OR REPLACE FUNCTION toada.plano_semana(p_pessoa uuid)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_est jsonb := toada.estado_treino(p_pessoa);
  v_p   toada.planos_treino;
BEGIN
  IF NOT (v_est ->> 'pode_ver')::boolean THEN RETURN jsonb_build_object('ok', false, 'motivo', v_est ->> 'motivo'); END IF;
  IF (v_est ->> 'conta_pausada')::boolean OR (v_est ->> 'modo_cuidado')::boolean THEN
    SELECT * INTO v_p FROM toada.planos_treino WHERE pessoa_id = p_pessoa AND encerrado_em IS NULL;
  ELSE
    v_p := toada.plano_em_uso(p_pessoa);
  END IF;
  IF v_p.id IS NULL THEN RETURN jsonb_build_object('ok', true, 'estado', v_est, 'plano', NULL); END IF;
  RETURN jsonb_build_object('ok', true, 'estado', v_est,
    'plano', jsonb_build_object('id', v_p.id, 'divisao', v_p.divisao, 'base', v_p.base, 'protocolo_usado', v_p.protocolo_usado,
                                'rascunho', EXISTS (SELECT 1 FROM jsonb_array_elements(v_p.protocolo_usado) x WHERE x ->> 'estado' <> 'aprovado')),
    'dias', (SELECT coalesce(jsonb_agg(jsonb_strip_nulls(jsonb_build_object('ordem', d.ordem, 'dia_semana', d.dia_semana, 'tipo', d.tipo,
                                                                             'treino', d.treino, 'titulo', d.titulo, 'sub', d.sub,
                                                                             'hora', to_char(d.hora, 'HH24:MI'),
                                                                             'perna_leve', CASE WHEN d.perna_leve THEN true END,
                                                                             'longo', CASE WHEN d.longo THEN true END)) ORDER BY d.dia_semana), '[]'::jsonb)
               FROM toada.dias_plano d WHERE d.plano_id = v_p.id));
END
$fn$;
COMMENT ON FUNCTION toada.plano_semana(uuid) IS 'Workflow 40 (POST /treino/plano), a tela T9: a divisão, os dias com o que cada um tem e o horário, os protocolos usados (rascunho até o CREF).';

-- "Mudar o dia" (T9), direto, sem proposta: { ordem, dia_semana, hora }. Se o dia novo já tem treino, os dois trocam.
CREATE OR REPLACE FUNCTION toada.mudar_dia_treino(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_m     text := toada.pode_gravar_saude(p_pessoa);
  v_p     bigint;
  v_ordem int;
  v_dia   int;
  v_hora  time;
  v_d     toada.dias_plano;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  IF jsonb_typeof(p_dados) IS DISTINCT FROM 'object'
     OR (p_dados ? 'hora' AND coalesce(p_dados ->> 'hora', '') <> '' AND p_dados ->> 'hora' !~ '^([01][0-9]|2[0-3]):[0-5][0-9]$') THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido');
  END IF;
  BEGIN
    v_ordem := (p_dados ->> 'ordem')::int;
    v_dia := (p_dados ->> 'dia_semana')::int;
    v_hora := nullif(p_dados ->> 'hora', '')::time;
  EXCEPTION WHEN invalid_text_representation OR numeric_value_out_of_range OR invalid_datetime_format OR datetime_field_overflow THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido');
  END;
  IF v_ordem IS NULL OR v_dia IS NULL OR v_dia NOT BETWEEN 1 AND 7 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido'); END IF;
  SELECT id INTO v_p FROM toada.planos_treino WHERE pessoa_id = p_pessoa AND encerrado_em IS NULL FOR UPDATE;
  IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_plano'); END IF;
  -- Tira a linha, passa a do dia novo (se houver) para o dia antigo e devolve a linha no dia novo: o UNIQUE do dia
  -- nunca vê dois treinos no mesmo dia.
  DELETE FROM toada.dias_plano WHERE plano_id = v_p AND ordem = v_ordem RETURNING * INTO v_d;
  IF v_d.plano_id IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido'); END IF;
  UPDATE toada.dias_plano SET dia_semana = v_d.dia_semana WHERE plano_id = v_p AND dia_semana = v_dia;
  v_d.dia_semana := v_dia;
  IF p_dados ? 'hora' THEN v_d.hora := v_hora; END IF;
  INSERT INTO toada.dias_plano SELECT v_d.*;
  RETURN toada.plano_semana(p_pessoa);
END
$fn$;
COMMENT ON FUNCTION toada.mudar_dia_treino(uuid, jsonb) IS 'Workflow 40 (POST /treino/plano/mudar-dia), "Mudar o dia" de T9: direto, sem proposta (arvore.md). O treino vai para o dia novo, e o que estava lá passa para o dia antigo; a hora é opcional.';

-- ---------------------------------------------------------------------------------------------------------------
-- 7. Workflow 41: o treino de hoje (T2), trocar, começar, a série (T3), a dor, o fim (T4)
-- ---------------------------------------------------------------------------------------------------------------
-- Os padrões básicos (várias articulações) nunca saem no "Encurtar" (treino.divisoes-por-dias, seção 3).
CREATE OR REPLACE FUNCTION toada.padrao_basico(p_padrao text)
RETURNS boolean
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT p_padrao IN ('agachamento', 'dobradica_quadril', 'empurrar_horizontal', 'empurrar_vertical', 'puxar_horizontal', 'puxar_vertical');
$fn$;
COMMENT ON FUNCTION toada.padrao_basico(text) IS 'Os básicos (agachamento, dobradiça, empurrar e puxar): o "Encurtar" nunca os tira.';

-- O dia do plano de hoje, ou o de um treino pedido (T2 pode abrir outro treino do plano).
CREATE OR REPLACE FUNCTION toada.dia_do_treino(p_plano bigint, p_treino text)
RETURNS toada.dias_plano
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT d.* FROM toada.dias_plano d
   WHERE d.plano_id = p_plano AND d.tipo = 'musculacao'
     AND (CASE WHEN p_treino IS NULL OR p_treino = '' THEN d.dia_semana = extract(isodow FROM (now() AT TIME ZONE 'America/Sao_Paulo')::date)
               ELSE d.treino = p_treino END)
   ORDER BY d.dia_semana = extract(isodow FROM (now() AT TIME ZONE 'America/Sao_Paulo')::date) DESC,
            (d.dia_semana - extract(isodow FROM (now() AT TIME ZONE 'America/Sao_Paulo')::date)::int + 7) % 7
   LIMIT 1;
$fn$;
COMMENT ON FUNCTION toada.dia_do_treino(bigint, text) IS 'O dia de musculação de hoje no plano; com um treino pedido, o dia dele (o de hoje primeiro, depois o mais próximo).';

-- A sessão vista: os exercícios como começou e as séries já feitas (para voltar a T3 ou abrir no histórico).
CREATE OR REPLACE FUNCTION toada.sessao_treino_vista(p_sessao bigint)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT jsonb_build_object('id', s.id, 'id_local', s.id_local, 'treino', s.treino, 'titulo', s.titulo, 'dia', s.dia,
    'inicio', s.inicio, 'fim', s.fim, 'estado', s.estado, 'leve', s.leve, 'disposicao', s.disposicao,
    'duracao_min', s.duracao_min, 'como_foi', s.como_foi, 'esforco', s.como_foi * 2, 'carga_sessao', s.carga_sessao,
    'observacao', s.observacao, 'fonte', 'Toada',
    'exercicios', s.exercicios,
    'series', coalesce((SELECT jsonb_agg(jsonb_build_object('id_local', x.id_local, 'exercicio_id', x.exercicio_id, 'exercicio_nome', x.exercicio_nome,
                                                            'ordem', x.ordem, 'numero', x.numero, 'carga_kg', x.carga_kg, 'repeticoes', x.repeticoes,
                                                            'segundos', x.segundos, 'rir', x.rir, 'pulada', x.pulada) ORDER BY x.ordem, x.numero)
                          FROM toada.series_treino x WHERE x.sessao_id = s.id), '[]'::jsonb))
    FROM toada.sessoes_treino s WHERE s.id = p_sessao;
$fn$;
COMMENT ON FUNCTION toada.sessao_treino_vista(bigint) IS 'Uma sessão inteira: o treino, as datas, como foi, a carga da sessão, os exercícios como começou e cada série.';

CREATE OR REPLACE FUNCTION toada.treino_hoje(p_pessoa uuid, p_dados jsonb DEFAULT '{}'::jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_est  jsonb := toada.estado_treino(p_pessoa);
  v_p    toada.planos_treino;
  v_d    toada.dias_plano;
  v_t    text := nullif(p_dados ->> 'treino', '');
  v_s    bigint;
  v_m    jsonb;
BEGIN
  IF NOT (v_est ->> 'pode_ver')::boolean THEN RETURN jsonb_build_object('ok', false, 'motivo', v_est ->> 'motivo'); END IF;
  IF (v_est ->> 'treino_pausado')::boolean THEN RETURN jsonb_build_object('ok', false, 'motivo', 'treino_pausado', 'estado', v_est); END IF;
  IF (v_est ->> 'modo_cuidado')::boolean THEN RETURN jsonb_build_object('ok', false, 'motivo', 'modo_cuidado', 'estado', v_est); END IF;
  IF v_t IS NOT NULL AND toada.molde_treino(v_t) IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido'); END IF;
  -- A sessão em andamento (das últimas 12 horas) volta como estava.
  SELECT id INTO v_s FROM toada.sessoes_treino WHERE pessoa_id = p_pessoa AND estado = 'andamento' AND inicio > now() - interval '12 hours'
   ORDER BY inicio DESC LIMIT 1;
  IF v_s IS NOT NULL THEN
    RETURN jsonb_build_object('ok', true, 'estado', v_est, 'em_andamento', toada.sessao_treino_vista(v_s));
  END IF;
  IF (v_est ->> 'conta_pausada')::boolean THEN
    SELECT * INTO v_p FROM toada.planos_treino WHERE pessoa_id = p_pessoa AND encerrado_em IS NULL;
  ELSE
    v_p := toada.plano_em_uso(p_pessoa);
  END IF;
  IF v_p.id IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_plano', 'estado', v_est); END IF;
  v_d := toada.dia_do_treino(v_p.id, v_t);
  IF v_d.plano_id IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'motivo', CASE WHEN v_p.divisao = 'sem_musculacao' THEN 'sem_musculacao' ELSE 'descanso' END, 'estado', v_est);
  END IF;
  v_m := toada.montar_treino(p_pessoa, v_d.treino, v_d.perna_leve, toada.volta_do_ciclo(v_p));
  RETURN jsonb_build_object('ok', true, 'estado', v_est, 'em_andamento', NULL,
    'titulo', replace(v_d.titulo, ' · musculação', ''), 'treino', v_d.treino, 'perna_leve', v_d.perna_leve,
    'hoje', v_d.dia_semana = extract(isodow FROM (now() AT TIME ZONE 'America/Sao_Paulo')::date),
    'dia_semana', v_d.dia_semana) || v_m;
END
$fn$;
COMMENT ON FUNCTION toada.treino_hoje(uuid, jsonb) IS 'Workflow 41 (POST /treino/hoje), a tela T2: o treino de hoje (ou o pedido) montado para a pessoa, com a carga sugerida e o aviso do que saiu por lesão; a sessão em andamento volta como estava. Com o treino pausado pelo alerta ou no modo cuidado, o motivo.';

-- As trocas de um exercício (T2 e T3, "Trocar exercício"): os do mesmo padrão que servem para a pessoa, sem o próprio.
CREATE OR REPLACE FUNCTION toada.trocas_exercicio(p_pessoa uuid, p_exercicio text)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_fe     text;
  v_local  text;
  v_exp    text;
  v_reg    text[];
  v_e      toada.exercicios_em_uso;
  v_ordem  text[];
BEGIN
  SELECT toada.faixa_etaria(p.data_nascimento), o.local_treino, e.experiencia INTO v_fe, v_local, v_exp
    FROM toada.pessoas p JOIN toada.objetivos o ON o.pessoa_id = p.id
    LEFT JOIN toada.experiencias e ON e.pessoa_id = p.id AND e.modalidade = 'musculacao' WHERE p.id = p_pessoa;
  SELECT * INTO v_e FROM toada.exercicios_em_uso WHERE id = p_exercicio;
  IF v_local IS NULL OR v_e.id IS NULL THEN RETURN NULL; END IF;
  SELECT coalesce(array_agg(DISTINCT l ->> 'regiao'), '{}') INTO v_reg
    FROM jsonb_array_elements(toada.lesoes_atuais(p_pessoa)) l WHERE l ->> 'regiao' <> 'outra';
  v_ordem := toada.lista_texto(toada.escolha_exercicios(v_local) -> v_e.padrao_movimento) || v_e.substitutos;
  RETURN jsonb_build_object('exercicio_id', v_e.id, 'nome', v_e.nome, 'padrao', v_e.padrao_movimento,
    'trocas', coalesce((SELECT jsonb_agg(jsonb_build_object('exercicio_id', x.id, 'nome', x.nome) ORDER BY coalesce(array_position(v_ordem, x.id), 99), x.nome)
                          FROM toada.exercicios_em_uso x
                         WHERE x.padrao_movimento = v_e.padrao_movimento AND x.id <> v_e.id
                           AND toada.exercicio_serve(x, v_local, toada.lista_texto(toada.volume_treino(v_fe, v_exp) -> 'nivel'), v_reg, v_fe = '14-17')), '[]'::jsonb));
END
$fn$;
COMMENT ON FUNCTION toada.trocas_exercicio(uuid, text) IS 'Workflow 41 (POST /treino/trocas): os exercícios do mesmo padrão de movimento que servem para a pessoa (o local, o nível, a faixa e sem carregar uma região com dor ou lesão, DEC-059), na ordem de escolha do local. A troca vale só para hoje.';

-- "Começar" (T2): { id_local, treino, leve, disposicao, ordem: [ids], trocas: { de: para }, sem: [ids], inicio }.
-- O servidor monta de novo e só aceita o que a regra deixa: a troca por uma das trocas_exercicio, tirar só o que não é
-- básico, a ordem dos que ficaram. O mesmo id_local de novo devolve a mesma sessão.
CREATE OR REPLACE FUNCTION toada.comecar_treino(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_m      text := toada.pode_gravar_saude(p_pessoa);
  v_est    jsonb;
  v_p      toada.planos_treino;
  v_d      toada.dias_plano;
  v_t      text := nullif(p_dados ->> 'treino', '');
  v_mt     jsonb;
  v_lista  jsonb := '[]'::jsonb;
  v_x      jsonb;
  v_para   text;
  v_e      toada.exercicios_em_uso;
  v_leve   boolean;
  v_ini    timestamptz;
  v_s      bigint;
  v_ordem  text[];
  v_sem    text[];
  v_n      int := 0;
  v_fe     text;
  v_vol    jsonb;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  IF jsonb_typeof(p_dados) IS DISTINCT FROM 'object' OR coalesce(p_dados ->> 'id_local', '') !~ '^[A-Za-z0-9_-]{8,64}$'
     OR (v_t IS NOT NULL AND toada.molde_treino(v_t) IS NULL)
     OR (p_dados ? 'disposicao' AND p_dados ->> 'disposicao' NOT IN ('bem', 'cansada', 'com_dor'))
     OR (p_dados ? 'trocas' AND jsonb_typeof(p_dados -> 'trocas') <> 'object')
     OR (p_dados ? 'ordem' AND jsonb_typeof(p_dados -> 'ordem') <> 'array')
     OR (p_dados ? 'sem' AND jsonb_typeof(p_dados -> 'sem') <> 'array') THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido');
  END IF;
  SELECT id INTO v_s FROM toada.sessoes_treino WHERE pessoa_id = p_pessoa AND id_local = p_dados ->> 'id_local';
  IF v_s IS NOT NULL THEN RETURN jsonb_build_object('ok', true, 'sessao', toada.sessao_treino_vista(v_s)); END IF;
  v_est := toada.estado_treino(p_pessoa);
  IF NOT (v_est ->> 'pode_registrar')::boolean THEN RETURN jsonb_build_object('ok', false, 'motivo', 'conta_pausada'); END IF;
  IF (v_est ->> 'treino_pausado')::boolean THEN RETURN jsonb_build_object('ok', false, 'motivo', 'treino_pausado'); END IF;
  IF (v_est ->> 'modo_cuidado')::boolean THEN RETURN jsonb_build_object('ok', false, 'motivo', 'modo_cuidado'); END IF;
  BEGIN
    v_ini := coalesce(nullif(p_dados ->> 'inicio', '')::timestamptz, now());
    v_leve := coalesce((p_dados ->> 'leve')::boolean, false);
  EXCEPTION WHEN invalid_datetime_format OR datetime_field_overflow OR invalid_text_representation THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido');
  END;
  IF v_ini > now() + interval '5 minutes' OR v_ini < now() - interval '12 hours' THEN v_ini := now(); END IF;
  -- Uma sessão em andamento de menos de 12 horas volta (nunca duas abertas); a mais velha, esquecida, fecha na hora da
  -- última série (ou do começo) e entra no histórico.
  SELECT id INTO v_s FROM toada.sessoes_treino WHERE pessoa_id = p_pessoa AND estado = 'andamento' AND inicio > now() - interval '12 hours'
   ORDER BY inicio DESC LIMIT 1;
  IF v_s IS NOT NULL THEN RETURN jsonb_build_object('ok', true, 'sessao', toada.sessao_treino_vista(v_s), 'ja_tinha', true); END IF;
  UPDATE toada.sessoes_treino s SET estado = 'feita',
         fim = greatest(s.inicio + interval '1 minute', coalesce((SELECT max(x.feita_em) FROM toada.series_treino x WHERE x.sessao_id = s.id), s.inicio)),
         atualizada_em = now()
   WHERE s.pessoa_id = p_pessoa AND s.estado = 'andamento';
  UPDATE toada.sessoes_treino SET duracao_min = least(600, greatest(1, round(extract(epoch FROM (fim - inicio)) / 60)))::smallint
   WHERE pessoa_id = p_pessoa AND estado = 'feita' AND duracao_min IS NULL AND fim IS NOT NULL;
  v_p := toada.plano_em_uso(p_pessoa);
  IF v_p.id IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_plano'); END IF;
  v_d := toada.dia_do_treino(v_p.id, v_t);
  IF v_d.plano_id IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'descanso'); END IF;
  v_mt := toada.montar_treino(p_pessoa, v_d.treino, v_d.perna_leve, toada.volta_do_ciclo(v_p));
  SELECT toada.faixa_etaria(data_nascimento) INTO v_fe FROM toada.pessoas WHERE id = p_pessoa;
  v_vol := toada.volume_treino(v_fe, (SELECT experiencia FROM toada.experiencias WHERE pessoa_id = p_pessoa AND modalidade = 'musculacao'));
  v_sem := toada.lista_texto(p_dados -> 'sem');
  FOR v_x IN SELECT x FROM jsonb_array_elements(v_mt -> 'exercicios') x LOOP
    -- "Encurtar": sai só o que não é básico.
    CONTINUE WHEN v_x ->> 'exercicio_id' = ANY (v_sem) AND NOT toada.padrao_basico(v_x ->> 'padrao');
    v_para := p_dados -> 'trocas' ->> (v_x ->> 'exercicio_id');
    IF v_para IS NOT NULL AND v_para <> v_x ->> 'exercicio_id' THEN
      IF NOT coalesce(toada.trocas_exercicio(p_pessoa, v_x ->> 'exercicio_id') -> 'trocas', '[]') @> jsonb_build_array(jsonb_build_object('exercicio_id', v_para)) THEN
        RETURN jsonb_build_object('ok', false, 'motivo', 'troca_invalida');
      END IF;
      SELECT * INTO v_e FROM toada.exercicios_em_uso WHERE id = v_para;
      v_x := v_x || jsonb_build_object('exercicio_id', v_e.id, 'nome', v_e.nome, 'regiao_carga', to_jsonb(v_e.regiao_carga), 'trocado_de', v_x ->> 'exercicio_id',
                                       'tem_carga', toada.degrau_carga(v_e.equipamento) IS NOT NULL,
                                       'por_halter', v_e.equipamento && ARRAY['halteres'] AND NOT v_e.equipamento && ARRAY['barra', 'maquina', 'polia'])
                 || (SELECT jsonb_build_object('carga_kg', c -> 'carga_kg', 'ultima', c -> 'ultima', 'porque', c -> 'porque',
                                               'repeticoes', CASE WHEN toada.exercicio_de_tempo(v_e.id) THEN NULL ELSE c -> 'repeticoes' END,
                                               -- De 14 a 17, a terceira série é do exercício, não da troca (DEC-238).
                                               'series', CASE WHEN v_fe = '14-17' THEN
                                                           CASE WHEN c ? 'series' OR toada.series_adolescente(p_pessoa, v_e.id) >= 3 THEN 3
                                                                ELSE least((v_x ->> 'series')::int, (v_vol ->> 'series')::int) END
                                                         ELSE (v_x -> 'series') END)
                       FROM toada.carga_sugerida(p_pessoa, v_e.id, (v_vol ->> 'rep_min')::int, (v_vol ->> 'rep_max')::int, v_fe = '14-17',
                                                 v_leve OR coalesce((v_est ->> 'sem_progressao')::boolean, false)) c);
    END IF;
    -- A versão mais leve (T2, "A Dani sugere"): uma série a menos por exercício e a mesma carga.
    IF v_leve THEN
      v_x := v_x || jsonb_build_object('series', greatest(1, (v_x ->> 'series')::int - 1))
                 || (SELECT jsonb_build_object('carga_kg', c -> 'carga_kg', 'porque', 'sem_subir')
                       FROM toada.carga_sugerida(p_pessoa, v_x ->> 'exercicio_id', (v_vol ->> 'rep_min')::int, (v_vol ->> 'rep_max')::int, v_fe = '14-17', true) c);
    END IF;
    v_lista := v_lista || v_x;
  END LOOP;
  -- "Mudar a ordem": a ordem que a pessoa deixou, só com os que ficaram; o que faltar vai no fim, na ordem do molde.
  v_ordem := toada.lista_texto(p_dados -> 'ordem');
  SELECT coalesce(jsonb_agg(x || jsonb_build_object('ordem', n) ORDER BY n), '[]'::jsonb) INTO v_lista
    FROM (SELECT x, row_number() OVER (ORDER BY coalesce(array_position(v_ordem, x ->> 'exercicio_id'), 100), (x ->> 'ordem')::int) AS n
            FROM jsonb_array_elements(v_lista) x) t;
  IF jsonb_array_length(v_lista) = 0 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido'); END IF;
  INSERT INTO toada.sessoes_treino (pessoa_id, id_local, plano_id, treino, titulo, dia, inicio, leve, disposicao, exercicios)
  VALUES (p_pessoa, p_dados ->> 'id_local', v_p.id, v_d.treino, replace(v_d.titulo, ' · musculação', ''),
          (v_ini AT TIME ZONE 'America/Sao_Paulo')::date, v_ini, v_leve, p_dados ->> 'disposicao', v_lista)
  ON CONFLICT (pessoa_id, id_local) DO NOTHING
  RETURNING id INTO v_s;
  IF v_s IS NULL THEN SELECT id INTO v_s FROM toada.sessoes_treino WHERE pessoa_id = p_pessoa AND id_local = p_dados ->> 'id_local'; END IF;
  RETURN jsonb_build_object('ok', true, 'sessao', toada.sessao_treino_vista(v_s));
END
$fn$;
COMMENT ON FUNCTION toada.comecar_treino(uuid, jsonb) IS 'Workflow 41 (POST /treino/comecar), "Começar" de T2: monta o treino de novo e aceita só o que a regra deixa (a troca do mesmo padrão sem região com dor, tirar só o que não é básico, a ordem, a versão mais leve com uma série a menos e a mesma carga) e abre a sessão. O mesmo id_local não duplica.';

-- "Feita" e "Pular série" (T3): { id_local, sessao (o id_local da sessão), exercicio_id, ordem, numero, carga_kg,
-- repeticoes, segundos, rir, pulada, feita_em }. O exercício tem de estar na sessão (ou ser uma troca dele, que passa
-- a valer na sessão). O mesmo id_local de novo não duplica.
CREATE OR REPLACE FUNCTION toada.registrar_serie(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_m     text := toada.pode_gravar_saude(p_pessoa);
  v_s     toada.sessoes_treino;
  v_ex    text := p_dados ->> 'exercicio_id';
  v_ordem int;
  v_item  jsonb;
  v_e     toada.exercicios_em_uso;
  v_quando timestamptz;
  v_id    bigint;
  v_rec   boolean := false;
  v_max   numeric;
  v_carga numeric;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  IF jsonb_typeof(p_dados) IS DISTINCT FROM 'object' OR coalesce(p_dados ->> 'id_local', '') !~ '^[A-Za-z0-9_-]{8,64}$'
     OR coalesce(p_dados ->> 'sessao', '') !~ '^[A-Za-z0-9_-]{8,64}$' OR coalesce(v_ex, '') !~ '^[a-z0-9]+(-[a-z0-9]+)*$' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido');
  END IF;
  IF EXISTS (SELECT 1 FROM toada.series_treino WHERE pessoa_id = p_pessoa AND id_local = p_dados ->> 'id_local') THEN
    RETURN jsonb_build_object('ok', true, 'repetida', true);
  END IF;
  SELECT * INTO v_s FROM toada.sessoes_treino WHERE pessoa_id = p_pessoa AND id_local = p_dados ->> 'sessao' FOR UPDATE;
  IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_sessao_treino'); END IF;
  IF v_s.estado <> 'andamento' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sessao_fechada'); END IF;
  IF NOT (SELECT estado = 'ativa' FROM toada.pessoas WHERE id = p_pessoa) THEN RETURN jsonb_build_object('ok', false, 'motivo', 'conta_pausada'); END IF;
  -- O alerta de segurança aberto no meio do treino (a dor no peito) para as séries seguintes.
  IF coalesce((toada.restricoes(p_pessoa) ->> 'treino_bloqueado')::boolean, false) THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'treino_pausado');
  END IF;
  BEGIN
    v_ordem := (p_dados ->> 'ordem')::int;
    v_quando := coalesce(nullif(p_dados ->> 'feita_em', '')::timestamptz, now());
    v_carga := nullif(p_dados ->> 'carga_kg', '')::numeric;
  EXCEPTION WHEN invalid_text_representation OR numeric_value_out_of_range OR invalid_datetime_format OR datetime_field_overflow THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido');
  END;
  IF v_quando < v_s.inicio - interval '5 minutes' OR v_quando > now() + interval '5 minutes' THEN v_quando := greatest(v_s.inicio, least(now(), v_quando)); END IF;
  SELECT x INTO v_item FROM jsonb_array_elements(v_s.exercicios) x WHERE (x ->> 'ordem')::int = v_ordem;
  IF v_item IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido'); END IF;
  -- "Trocar exercício" no meio do treino: vale só uma das trocas do exercício daquela posição.
  IF v_item ->> 'exercicio_id' <> v_ex THEN
    IF NOT coalesce(toada.trocas_exercicio(p_pessoa, v_item ->> 'exercicio_id') -> 'trocas', '[]') @> jsonb_build_array(jsonb_build_object('exercicio_id', v_ex)) THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'troca_invalida');
    END IF;
    SELECT * INTO v_e FROM toada.exercicios_em_uso WHERE id = v_ex;
    UPDATE toada.sessoes_treino SET atualizada_em = now(),
           exercicios = (SELECT jsonb_agg(CASE WHEN (x ->> 'ordem')::int = v_ordem
                                               THEN x || jsonb_build_object('exercicio_id', v_e.id, 'nome', v_e.nome, 'regiao_carga', to_jsonb(v_e.regiao_carga),
                                                                            'trocado_de', x ->> 'exercicio_id', 'tem_carga', toada.degrau_carga(v_e.equipamento) IS NOT NULL)
                                               ELSE x END ORDER BY (x ->> 'ordem')::int)
                           FROM jsonb_array_elements(exercicios) x)
     WHERE id = v_s.id;
    v_item := v_item || jsonb_build_object('nome', v_e.nome);
  END IF;
  -- O exercício tirado pela dor, ou que carrega uma região com lesão aberta: só "Pular série" (DEC-234).
  IF NOT coalesce((p_dados ->> 'pulada') = 'true', false)
     AND (coalesce((v_item ->> 'tirado')::boolean, false)
          OR EXISTS (SELECT 1 FROM toada.exercicios_em_uso c, jsonb_array_elements(toada.lesoes_atuais(p_pessoa)) l
                      WHERE c.id = v_ex AND l ->> 'regiao' = ANY (c.regiao_carga))) THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'regiao_com_lesao');
  END IF;
  SELECT max(carga_kg) INTO v_max FROM toada.series_treino WHERE pessoa_id = p_pessoa AND exercicio_id = v_ex AND NOT pulada;
  BEGIN
    INSERT INTO toada.series_treino (sessao_id, pessoa_id, id_local, exercicio_id, exercicio_nome, ordem, numero, carga_kg, repeticoes,
                                     segundos, rir, pulada, feita_em)
    VALUES (v_s.id, p_pessoa, p_dados ->> 'id_local', v_ex, coalesce((SELECT nome FROM toada.exercicios_em_uso WHERE id = v_ex), v_item ->> 'nome'),
            v_ordem, (p_dados ->> 'numero')::smallint,
            CASE WHEN coalesce((p_dados ->> 'pulada')::boolean, false) THEN NULL ELSE v_carga END,
            CASE WHEN coalesce((p_dados ->> 'pulada')::boolean, false) THEN NULL ELSE nullif(p_dados ->> 'repeticoes', '')::smallint END,
            CASE WHEN coalesce((p_dados ->> 'pulada')::boolean, false) THEN NULL ELSE nullif(p_dados ->> 'segundos', '')::smallint END,
            CASE WHEN coalesce((p_dados ->> 'pulada')::boolean, false) THEN NULL ELSE nullif(p_dados ->> 'rir', '')::smallint END,
            coalesce((p_dados ->> 'pulada')::boolean, false), v_quando)
    ON CONFLICT (sessao_id, ordem, numero) DO UPDATE SET
      carga_kg = EXCLUDED.carga_kg, repeticoes = EXCLUDED.repeticoes, segundos = EXCLUDED.segundos, rir = EXCLUDED.rir,
      pulada = EXCLUDED.pulada, exercicio_id = EXCLUDED.exercicio_id, exercicio_nome = EXCLUDED.exercicio_nome, feita_em = EXCLUDED.feita_em
    RETURNING id INTO v_id;
  EXCEPTION WHEN check_violation OR not_null_violation OR invalid_text_representation OR numeric_value_out_of_range THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido');
  END;
  v_rec := v_carga IS NOT NULL AND v_max IS NOT NULL AND v_carga > v_max;
  RETURN jsonb_build_object('ok', true, 'recorde', v_rec);
END
$fn$;
COMMENT ON FUNCTION toada.registrar_serie(uuid, jsonb) IS 'Workflow 41 (POST /treino/serie), "Feita" e "Pular série" de T3: grava a série na sessão em andamento (a mesma posição e série de novo corrige; o mesmo id_local não duplica); o exercício é o da posição ou uma das trocas dele, que passa a valer na sessão. Com o treino pausado pelo alerta, recusa.';

-- "Senti dor" (T3, e "Com dor" em T2): { sessao, exercicio_id, onde: ombro | joelho | costas | outro, como: musculo |
-- articulacao | peito }. Sem IA: só regra fixa e texto fixo (ia.md, seção 7; DEC-234).
CREATE OR REPLACE FUNCTION toada.dor_no_treino(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_fe     text;
  v_faixa  text;
  v_onde   text := p_dados ->> 'onde';
  v_como   text := p_dados ->> 'como';
  v_regiao text;
  v_s      toada.sessoes_treino;
  v_t      jsonb;
  v_a      jsonb;
  v_l      jsonb;
  v_tirar  jsonb := '[]'::jsonb;
BEGIN
  IF jsonb_typeof(p_dados) IS DISTINCT FROM 'object' OR v_onde IS NULL OR v_onde NOT IN ('ombro', 'joelho', 'costas', 'punho', 'cotovelo', 'quadril', 'tornozelo', 'outro')
     OR v_como IS NULL OR v_como NOT IN ('musculo', 'articulacao', 'peito') THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido');
  END IF;
  SELECT toada.faixa_etaria(data_nascimento) INTO v_fe FROM toada.pessoas WHERE id = p_pessoa AND estado IN ('ativa', 'pausada');
  IF v_fe IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_conta'); END IF;
  v_faixa := CASE WHEN v_fe = '14-17' THEN '14_17' ELSE 'adulto' END;
  IF coalesce(p_dados ->> 'sessao', '') ~ '^[A-Za-z0-9_-]{8,64}$' THEN
    SELECT * INTO v_s FROM toada.sessoes_treino WHERE pessoa_id = p_pessoa AND id_local = p_dados ->> 'sessao' AND estado = 'andamento' FOR UPDATE;
  END IF;

  IF v_como = 'peito' THEN
    -- A dor no peito (7.1): abre o alerta (mesmo sem o consentimento de saúde, DEC-175), o treino fica pausado até a
    -- pessoa dizer que foi atendida, e a sessão termina ali.
    v_a := toada.abrir_alerta(p_pessoa, 'dor_peito', 'pessoa');
    -- Conta na tela Segurança das pessoas do administrador, sem pessoa nem texto (DEC-238); só quando o alerta é novo
    -- (a fila que manda a mesma dor de novo não conta duas vezes).
    IF coalesce((v_a ->> 'novo')::boolean, false) THEN
      INSERT INTO toada.eventos_seguranca (tipo, origem) VALUES ('dor_peito', 'pessoa');
    END IF;
    IF v_s.id IS NOT NULL THEN
      UPDATE toada.sessoes_treino SET estado = 'feita', fim = greatest(now(), inicio),
             duracao_min = least(600, greatest(1, round(extract(epoch FROM (now() - inicio)) / 60)))::smallint, atualizada_em = now()
       WHERE id = v_s.id;
    END IF;
    v_t := toada.texto_fixo('seguranca.7_1', v_faixa);
    RETURN jsonb_build_object('ok', true, 'como', v_como, 'alerta_aberto', coalesce((v_a ->> 'ok')::boolean, false),
                              'texto', v_t ->> 'texto', 'chave_texto', v_t ->> 'chave', 'rascunho', v_t -> 'rascunho', 'terminar', true);
  END IF;

  IF v_como = 'musculo' THEN
    -- O cansaço do músculo que passa (dor_muscular): só fica anotado na sessão.
    IF v_s.id IS NOT NULL AND toada.pode_gravar_saude(p_pessoa) IS NULL THEN
      UPDATE toada.sessoes_treino SET dor_muscular = (SELECT array_agg(DISTINCT x) FROM unnest(dor_muscular || v_onde) x), atualizada_em = now()
       WHERE id = v_s.id;
    END IF;
    RETURN jsonb_build_object('ok', true, 'como', v_como);
  END IF;

  -- A dor na articulação (7.3): a região entra nas lesões (o plano tira os exercícios dela, treino.contraindicacoes) e
  -- os exercícios da sessão que a carregam saem dela ("Continuar sem essa região").
  v_regiao := CASE v_onde WHEN 'costas' THEN 'lombar' WHEN 'outro' THEN 'outra' ELSE v_onde END;
  IF NOT EXISTS (SELECT 1 FROM toada.lesoes WHERE pessoa_id = p_pessoa AND regiao = v_regiao AND melhorou_em IS NULL) THEN
    v_l := toada.mudar_lesao(p_pessoa, jsonb_build_object('acao', 'registrar', 'regiao', v_regiao, 'piora_com_movimento', 'sim',
                                                          'desde', (now() AT TIME ZONE 'America/Sao_Paulo')::date::text));
  END IF;
  IF v_regiao <> 'outra' THEN
    v_t := toada.texto_fixo('seguranca.7_3', v_faixa);
    v_t := jsonb_set(v_t, '{texto}', to_jsonb(replace(v_t ->> 'texto', '[região]', toada.regiao_da_dor(v_regiao))));
    IF v_s.id IS NOT NULL THEN
      SELECT coalesce(jsonb_agg((x ->> 'ordem')::int), '[]'::jsonb) INTO v_tirar
        FROM jsonb_array_elements(v_s.exercicios) x WHERE x -> 'regiao_carga' ? v_regiao;
      -- Saem da sessão de verdade (tirado), para voltar assim se o app abrir de novo; a série deles é recusada.
      UPDATE toada.sessoes_treino SET atualizada_em = now(),
             exercicios = (SELECT jsonb_agg(CASE WHEN x -> 'regiao_carga' ? v_regiao THEN x || '{"tirado": true}'::jsonb ELSE x END
                                            ORDER BY (x ->> 'ordem')::int) FROM jsonb_array_elements(exercicios) x)
       WHERE id = v_s.id;
    END IF;
  END IF;
  RETURN jsonb_build_object('ok', true, 'como', v_como, 'regiao', v_regiao,
    'lesao_gravada', coalesce((v_l ->> 'ok')::boolean, v_l IS NULL),
    -- Sem região (o "Outra" da lista de "Outro lugar", DEC-238), a 7.3 não sai (ela promete tirar os exercícios da
    -- região): precisa_regiao, e a tela só diz para parar o exercício.
    'texto', CASE WHEN v_t ->> 'texto' !~ '\[[^]]+\]' THEN v_t ->> 'texto' END, 'chave_texto', v_t ->> 'chave', 'rascunho', v_t -> 'rascunho',
    'precisa_regiao', v_regiao = 'outra', 'tirar', v_tirar);
END
$fn$;
COMMENT ON FUNCTION toada.dor_no_treino(uuid, jsonb) IS 'Workflow 41 (POST /treino/dor), "Senti dor" de T3 (DEC-234): no peito, o alerta de dor no peito, o texto fixo 7.1 e a sessão termina; na articulação, a região entra nas lesões, o texto fixo 7.3 com a região e os exercícios da sessão que a carregam saem (em "Outro lugar", a tela pergunta a região numa lista curta antes, DEC-238; sem região, a 7.3 não sai); o cansaço do músculo fica anotado na sessão. Sem IA.';

-- "Salvar" (T4): { sessao, como_foi (1 a 5), observacao, fim }.
CREATE OR REPLACE FUNCTION toada.terminar_treino(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_m    text := toada.pode_gravar_saude(p_pessoa);
  v_s    toada.sessoes_treino;
  v_fim  timestamptz;
  v_rec  jsonb;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  IF jsonb_typeof(p_dados) IS DISTINCT FROM 'object' OR coalesce(p_dados ->> 'sessao', '') !~ '^[A-Za-z0-9_-]{8,64}$'
     OR (p_dados ? 'como_foi' AND p_dados ->> 'como_foi' IS NOT NULL AND p_dados ->> 'como_foi' !~ '^[1-5]$')
     OR length(coalesce(p_dados ->> 'observacao', '')) > 500 THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido');
  END IF;
  SELECT * INTO v_s FROM toada.sessoes_treino WHERE pessoa_id = p_pessoa AND id_local = p_dados ->> 'sessao' FOR UPDATE;
  IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_sessao_treino'); END IF;
  BEGIN
    v_fim := coalesce(nullif(p_dados ->> 'fim', '')::timestamptz, now());
  EXCEPTION WHEN invalid_datetime_format OR datetime_field_overflow OR invalid_text_representation THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido');
  END;
  -- O fim do aparelho (a fila sem internet), dentro do razoável; senão, agora (no máximo 10 horas de treino).
  v_fim := least(greatest(v_fim, v_s.inicio + interval '1 minute'), now() + interval '5 minutes', v_s.inicio + interval '10 hours');
  IF v_s.estado = 'andamento' THEN
    UPDATE toada.sessoes_treino SET estado = 'feita', fim = v_fim,
           duracao_min = least(600, greatest(1, round(extract(epoch FROM (v_fim - inicio)) / 60)))::smallint,
           como_foi = (p_dados ->> 'como_foi')::smallint, observacao = nullif(btrim(p_dados ->> 'observacao'), ''), atualizada_em = now()
     WHERE id = v_s.id;
  ELSE
    -- Já salva (o mesmo "Salvar" de novo, ou a dor no peito que terminou a sessão): só o "como foi" e a observação.
    UPDATE toada.sessoes_treino SET como_foi = coalesce((p_dados ->> 'como_foi')::smallint, como_foi),
           observacao = coalesce(nullif(btrim(p_dados ->> 'observacao'), ''), observacao), atualizada_em = now()
     WHERE id = v_s.id;
  END IF;
  -- Os recordes do dia: a maior carga de um exercício, acima de todas as sessões de antes.
  SELECT coalesce(jsonb_agg(jsonb_build_object('exercicio_id', h.exercicio_id, 'nome', h.exercicio_nome, 'carga_kg', h.carga, 'repeticoes', h.reps) ORDER BY h.ordem), '[]'::jsonb)
    INTO v_rec
    FROM (SELECT DISTINCT ON (x.exercicio_id) x.exercicio_id, x.exercicio_nome, x.carga_kg AS carga, x.repeticoes AS reps, x.ordem
            FROM toada.series_treino x WHERE x.sessao_id = v_s.id AND NOT x.pulada AND x.carga_kg IS NOT NULL
           ORDER BY x.exercicio_id, x.carga_kg DESC, x.repeticoes DESC) h
   WHERE h.carga > (SELECT max(y.carga_kg) FROM toada.series_treino y JOIN toada.sessoes_treino t ON t.id = y.sessao_id
                     WHERE y.pessoa_id = p_pessoa AND y.exercicio_id = h.exercicio_id AND NOT y.pulada AND y.sessao_id <> v_s.id AND t.inicio < v_s.inicio);
  RETURN jsonb_build_object('ok', true, 'sessao', toada.sessao_treino_vista(v_s.id), 'recordes', v_rec,
    'series_feitas', (SELECT count(*) FROM toada.series_treino WHERE sessao_id = v_s.id AND NOT pulada),
    'series_planejadas', (SELECT coalesce(sum((x ->> 'series')::int), 0) FROM jsonb_array_elements(v_s.exercicios) x));
END
$fn$;
COMMENT ON FUNCTION toada.terminar_treino(uuid, jsonb) IS 'Workflow 41 (POST /treino/fim), "Salvar" de T4: fecha a sessão com a duração, o "como foi" (a carga da sessão, DEC-233) e a observação, e devolve as séries feitas e os recordes do dia.';

-- "Desfazer" (T, depois de salvar): a sessão volta para andamento, sem o "como foi", até 30 minutos depois.
CREATE OR REPLACE FUNCTION toada.desfazer_fim_treino(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_m text := toada.pode_gravar_saude(p_pessoa);
  v_id bigint;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  -- A sessão fechada pela dor no peito (o treino pausado pelo alerta) não reabre.
  IF coalesce((toada.restricoes(p_pessoa) ->> 'treino_bloqueado')::boolean, false) THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'treino_pausado');
  END IF;
  UPDATE toada.sessoes_treino SET estado = 'andamento', fim = NULL, duracao_min = NULL, como_foi = NULL, atualizada_em = now()
   WHERE pessoa_id = p_pessoa AND id_local = p_dados ->> 'sessao' AND estado = 'feita' AND fim > now() - interval '30 minutes'
   RETURNING id INTO v_id;
  IF v_id IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'nao_da_mais'); END IF;
  RETURN jsonb_build_object('ok', true, 'sessao', toada.sessao_treino_vista(v_id));
END
$fn$;
COMMENT ON FUNCTION toada.desfazer_fim_treino(uuid, jsonb) IS 'Workflow 41 (POST /treino/desfazer-fim), o "Desfazer" do recado de treino salvo: a sessão volta para andamento, até 30 minutos depois do "Salvar".';

-- ---------------------------------------------------------------------------------------------------------------
-- 8. Workflow 41: o histórico (T7), uma sessão e o exercício (T8)
-- ---------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION toada.historico_treino(p_pessoa uuid, p_dados jsonb DEFAULT '{}'::jsonb)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_est jsonb := toada.estado_treino(p_pessoa);
  v_antes bigint;
  v_lim int;
  v_l jsonb;
BEGIN
  IF NOT (v_est ->> 'pode_ver')::boolean THEN RETURN jsonb_build_object('ok', false, 'motivo', v_est ->> 'motivo'); END IF;
  BEGIN
    v_antes := nullif(p_dados ->> 'antes', '')::bigint;
    v_lim := least(greatest(coalesce(nullif(p_dados ->> 'limite', '')::int, 30), 1), 60);
  EXCEPTION WHEN invalid_text_representation OR numeric_value_out_of_range THEN RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido');
  END;
  SELECT coalesce(jsonb_agg(x ORDER BY (x ->> 'id')::bigint DESC), '[]'::jsonb) INTO v_l
    FROM (SELECT jsonb_build_object('id', s.id, 'tipo', 'musculacao', 'titulo', s.titulo, 'dia', s.dia, 'minutos', s.duracao_min,
                                    'series', (SELECT count(*) FROM toada.series_treino y WHERE y.sessao_id = s.id AND NOT y.pulada),
                                    'leve', s.leve, 'fonte', 'Toada') AS x
            FROM toada.sessoes_treino s
           WHERE s.pessoa_id = p_pessoa AND s.estado = 'feita' AND (v_antes IS NULL OR s.id < v_antes)
           ORDER BY s.id DESC LIMIT v_lim) t;
  RETURN jsonb_build_object('ok', true, 'sessoes', v_l, 'mais', jsonb_array_length(v_l) = v_lim);
END
$fn$;
COMMENT ON FUNCTION toada.historico_treino(uuid, jsonb) IS 'Workflow 41 (POST /treino/historico), a tela T7: as sessões de musculação salvas, da mais nova para a mais antiga, com a fonte (Toada), em páginas ({ antes, limite }). As atividades e os treinos da Polar entram com a entrega 3.';

CREATE OR REPLACE FUNCTION toada.sessao_treino(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_est jsonb := toada.estado_treino(p_pessoa);
  v_id  bigint;
BEGIN
  IF NOT (v_est ->> 'pode_ver')::boolean THEN RETURN jsonb_build_object('ok', false, 'motivo', v_est ->> 'motivo'); END IF;
  BEGIN v_id := (p_dados ->> 'id')::bigint;
  EXCEPTION WHEN invalid_text_representation OR numeric_value_out_of_range THEN RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido');
  END;
  IF NOT EXISTS (SELECT 1 FROM toada.sessoes_treino WHERE id = v_id AND pessoa_id = p_pessoa) THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sem_sessao_treino');
  END IF;
  RETURN jsonb_build_object('ok', true, 'sessao', toada.sessao_treino_vista(v_id));
END
$fn$;
COMMENT ON FUNCTION toada.sessao_treino(uuid, jsonb) IS 'Workflow 41 (POST /treino/sessao), uma sessão do histórico (T7): os exercícios com as séries, a duração, como foi e a carga da sessão. Só da própria pessoa.';

CREATE OR REPLACE FUNCTION toada.exercicio_visto(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_est  jsonb := toada.estado_treino(p_pessoa);
  v_e    toada.exercicios_em_uso;
  v_rec  jsonb;
  v_hist jsonb;
BEGIN
  IF NOT (v_est ->> 'pode_ver')::boolean THEN RETURN jsonb_build_object('ok', false, 'motivo', v_est ->> 'motivo'); END IF;
  SELECT * INTO v_e FROM toada.exercicios_em_uso WHERE id = p_dados ->> 'id';
  IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_exercicio'); END IF;
  -- O recorde: a maior carga (com as repetições dela); sem carga, mais repetições ou mais tempo.
  SELECT jsonb_build_object('carga_kg', x.carga_kg, 'repeticoes', x.repeticoes, 'segundos', x.segundos, 'dia', t.dia) INTO v_rec
    FROM toada.series_treino x JOIN toada.sessoes_treino t ON t.id = x.sessao_id
   WHERE x.pessoa_id = p_pessoa AND x.exercicio_id = v_e.id AND NOT x.pulada
   ORDER BY x.carga_kg DESC NULLS LAST, x.repeticoes DESC NULLS LAST, x.segundos DESC NULLS LAST, t.dia LIMIT 1;
  -- As cargas: uma linha por sessão (a maior carga, as séries e as repetições), as 12 mais novas.
  SELECT coalesce(jsonb_agg(h ORDER BY (h ->> 'dia') DESC, (h ->> 'id')::bigint DESC), '[]'::jsonb) INTO v_hist
    FROM (SELECT jsonb_build_object('id', t.id, 'dia', t.dia, 'carga_kg', max(x.carga_kg), 'series', count(*),
                                    'repeticoes', max(x.repeticoes), 'segundos', max(x.segundos)) AS h
            FROM toada.series_treino x JOIN toada.sessoes_treino t ON t.id = x.sessao_id
           WHERE x.pessoa_id = p_pessoa AND x.exercicio_id = v_e.id AND NOT x.pulada
           GROUP BY t.id, t.dia ORDER BY t.dia DESC, t.id DESC LIMIT 12) q;
  RETURN jsonb_build_object('ok', true,
    'exercicio', jsonb_build_object('id', v_e.id, 'nome', v_e.nome, 'musculos', to_jsonb(v_e.musculos), 'padrao', v_e.padrao_movimento,
                                    'regiao_carga', to_jsonb(v_e.regiao_carga), 'equipamento', to_jsonb(v_e.equipamento),
                                    'como_fazer', to_jsonb(v_e.como_fazer), 'contraindicacoes', to_jsonb(v_e.contraindicacoes),
                                    'catalogo_versao', v_e.catalogo_versao, 'rascunho', v_e.catalogo_estado <> 'aprovado'),
    'recorde', v_rec, 'cargas', v_hist);
END
$fn$;
COMMENT ON FUNCTION toada.exercicio_visto(uuid, jsonb) IS 'Workflow 41 (POST /treino/exercicio), a tela T8: como fazer, os músculos, o padrão e a região que carrega (do catálogo em uso, rascunho até o CREF), o recorde e as cargas das últimas 12 sessões da pessoa.';

-- O treino de hoje para o Hoje (workflow 23, item 3 de arvore.md): a combinar com a sessão da base.
CREATE OR REPLACE FUNCTION toada.treino_do_hoje(p_pessoa uuid)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_s jsonb := toada.treino_semana(p_pessoa);
BEGIN
  IF NOT coalesce((v_s ->> 'ok')::boolean, false) THEN RETURN NULL; END IF;
  RETURN jsonb_strip_nulls(jsonb_build_object('hoje', v_s -> 'hoje', 'em_andamento', v_s -> 'em_andamento',
    'treino_pausado', v_s -> 'estado' -> 'treino_pausado', 'modo_cuidado', v_s -> 'estado' -> 'modo_cuidado'));
END
$fn$;
COMMENT ON FUNCTION toada.treino_do_hoje(uuid) IS 'O treino de hoje em resumo, para o Hoje (workflow 23): o que o dia tem, o número de exercícios e o tempo, a sessão em andamento e se o treino está pausado. Vazio sem o consentimento de saúde ou sem o começo.';

-- ---------------------------------------------------------------------------------------------------------------
-- 9. "Baixar meus dados" (workflow 13) e "Apagar" (workflow 11) com a musculação (LGPD, DEC-135): refeitas a partir
--    da versão do sql/031, com as tabelas deste arquivo. Quem refizer as duas depois parte desta.
-- ---------------------------------------------------------------------------------------------------------------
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
                                                             'conta', d.conta, 'protocolo_usado', d.protocolo_usado)
                                         -- O carboidrato e a gordura (sql/026) só saem para quem os vê (Q-238).
                                         || CASE WHEN vis.sem THEN '{}'::jsonb
                                                 ELSE jsonb_build_object('carboidrato', d.carboidrato, 'gordura', d.gordura) END ORDER BY d.dia)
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
                            WHERE a.pessoa_id = p.id AND a.motivo <> 'imc_idade'), '[]'::jsonb),
      -- Os textos fixos de uma vez que a pessoa já viu (sql/024).
      'textos_mostrados', coalesce((SELECT jsonb_agg(jsonb_build_object('chave', x.chave, 'mostrado_em', x.mostrado_em) ORDER BY x.mostrado_em, x.chave)
                                      FROM toada.textos_mostrados x WHERE x.pessoa_id = p.id), '[]'::jsonb)),
    -- A comida e a água (sql/026): as preferências, cada refeição com os itens e cada registro de água.
    'comida', jsonb_build_object(
      'preferencias', (SELECT to_jsonb(c) - 'pessoa_id' FROM toada.preferencias_comida c WHERE c.pessoa_id = p.id),
      'refeicoes', coalesce((SELECT jsonb_agg(jsonb_build_object('tipo', r.tipo, 'comida_em', r.comida_em, 'dia', r.dia, 'origem', r.origem,
                                                                  'criada_em', r.criada_em, 'atualizada_em', r.atualizada_em,
                                                                  -- Sem calorias à vista, os itens saem sem as calorias, o carboidrato e
                                                                  -- a gordura; o sódio em mg nunca (o Modo profissional ainda não existe
                                                                  -- no servidor). O dado fica no banco (Q-238).
                                                                  'itens', (SELECT jsonb_agg(CASE WHEN vis.sem THEN to_jsonb(i) - 'kcal' - 'carboidrato' - 'gordura'
                                                                                                  ELSE to_jsonb(i) END
                                                                                             - 'id' - 'refeicao_id' - 'pessoa_id' - 'alimento_id' - 'sodio' ORDER BY i.ordem)
                                                                              FROM toada.itens_refeicao i WHERE i.refeicao_id = r.id))
                                              ORDER BY r.comida_em, r.criada_em)
                               FROM toada.refeicoes r WHERE r.pessoa_id = p.id), '[]'::jsonb),
      'agua', coalesce((SELECT jsonb_agg(jsonb_build_object('ml', a.ml, 'bebido_em', a.bebido_em) ORDER BY a.bebido_em, a.id)
                          FROM toada.registros_agua a WHERE a.pessoa_id = p.id), '[]'::jsonb)),
    -- A conversa com a Dani (sql/031, J11): cada mensagem e resposta, o resumo da conversa antiga e as propostas.
    'conversa', jsonb_build_object(
      'mensagens', coalesce((SELECT jsonb_agg(jsonb_build_object('papel', m.papel, 'texto', m.texto, 'origem', m.origem, 'chave_texto', m.chave_texto,
                                                                  'tela', m.tela, 'em', m.em) ORDER BY m.id)
                               FROM toada.mensagens m WHERE m.pessoa_id = p.id), '[]'::jsonb),
      'resumo', (SELECT jsonb_build_object('pediu', r.pediu, 'combinado', r.combinado, 'aberto', r.aberto, 'feito_em', r.feito_em)
                   FROM toada.resumo_conversa r WHERE r.pessoa_id = p.id AND r.modelo <> 'nenhum'),
      'propostas', coalesce((SELECT jsonb_agg(jsonb_build_object('meta', x.meta, 'direcao', x.direcao, 'antes', x.antes, 'depois', x.depois,
                                                                  'porque', x.porque, 'protocolo_usado', x.protocolo_usado, 'estado', x.estado,
                                                                  'criada_em', x.criada_em, 'respondida_em', x.respondida_em) ORDER BY x.criada_em)
                               FROM toada.propostas x WHERE x.pessoa_id = p.id), '[]'::jsonb)),
    -- A musculação (sql/037): os planos com os dias, cada sessão com as séries.
    'treino', jsonb_build_object(
      'planos', coalesce((SELECT jsonb_agg(jsonb_build_object('divisao', pl.divisao, 'ciclo_inicio', pl.ciclo_inicio, 'ciclo_semanas', pl.ciclo_semanas,
                                                               'protocolo_usado', pl.protocolo_usado, 'criado_em', pl.criado_em, 'encerrado_em', pl.encerrado_em,
                                                               'dias', (SELECT jsonb_agg(to_jsonb(d) - 'plano_id' ORDER BY d.ordem) FROM toada.dias_plano d WHERE d.plano_id = pl.id))
                                            ORDER BY pl.criado_em)
                            FROM toada.planos_treino pl WHERE pl.pessoa_id = p.id), '[]'::jsonb),
      'sessoes', coalesce((SELECT jsonb_agg((to_jsonb(st) - 'id' - 'pessoa_id' - 'plano_id')
                                            || jsonb_build_object('series', (SELECT jsonb_agg(to_jsonb(x) - 'id' - 'sessao_id' - 'pessoa_id' ORDER BY x.ordem, x.numero)
                                                                               FROM toada.series_treino x WHERE x.sessao_id = st.id))
                                            ORDER BY st.inicio)
                             FROM toada.sessoes_treino st WHERE st.pessoa_id = p.id), '[]'::jsonb)),
    'aparelhos', coalesce((SELECT jsonb_agg(jsonb_build_object('aparelho', s.aparelho, 'criada_em', s.criada_em, 'ultimo_uso_em', s.ultimo_uso_em,
                                                                'vale_ate', s.vale_ate, 'encerrada_em', s.encerrada_em) ORDER BY s.criada_em DESC)
                             FROM toada.sessoes s WHERE s.pessoa_id = p.id), '[]'::jsonb))
  FROM toada.pessoas p
  CROSS JOIN LATERAL (SELECT coalesce((toada.restricoes(p.id) ->> 'sem_calorias_a_vista')::boolean,
                                      toada.faixa_etaria(p.data_nascimento) = '14-17') AS sem) vis
 WHERE p.id = p_pessoa
   AND (p.estado <> 'excluindo'
        OR EXISTS (SELECT 1 FROM toada.exclusoes e WHERE e.pessoa_id = p.id AND e.pedida_por = 'responsavel'
                    AND e.desfeita_em IS NULL AND e.apagada_em IS NULL AND e.apagar_em > now()));
$fn$;
COMMENT ON FUNCTION toada.meus_dados(uuid) IS 'Workflow 13: tudo o que o Toada guarda da pessoa (conta, perfil com o histórico, consentimentos com o histórico, o vínculo com o responsável e a autorização que ele aceitou, o tempo de uso por aparelho, as metas com o histórico, as medidas, as lesões, o histórico de peso, os alertas de segurança, os textos fixos de uma vez já vistos, a comida e a água, a conversa com a Dani, o resumo e as propostas, a musculação com os planos, as sessões e as séries, sql/037, e os aparelhos), para baixar. Sem hash de token nem de código. Cada grupo acrescenta as suas tabelas (DEC-135, DEC-137, DEC-140, DEC-145, DEC-174, DEC-175, DEC-180, DEC-182, DEC-188, DEC-231).';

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
  IF p_o_que IS NULL OR p_o_que NOT IN ('saude', 'pesagens', 'corpo', 'objetivos', 'metas', 'comida', 'conversa', 'tudo') THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido');
  END IF;
  -- A conversa com a Dani (sql/031, J11): as mensagens, o resumo e as propostas. Só ela não mexe nas metas.
  IF p_o_que IN ('conversa', 'tudo') THEN
    DELETE FROM toada.propostas WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
    DELETE FROM toada.resumo_conversa WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
    DELETE FROM toada.mensagens WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
    IF p_o_que = 'conversa' THEN RETURN jsonb_build_object('ok', true, 'apagados', v_n, 'alertas_mantidos', 0); END IF;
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
    -- Os textos de uma vez já vistos (o da gestação diz que a pessoa contou da gestação; sql/024).
    DELETE FROM toada.textos_mostrados WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
    -- O alerta que vale fica até sair (é a trava que protege a pessoa; sai com a conta, Q-223); o que já saiu, apaga.
    DELETE FROM toada.alertas_seguranca WHERE pessoa_id = p_pessoa AND encerrado_em IS NOT NULL; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
    -- Para a tela dizer que algo ficou (o IMC por idade não conta: nunca aparece à pessoa).
    SELECT count(*) INTO v_mantidos FROM toada.alertas_seguranca WHERE pessoa_id = p_pessoa AND encerrado_em IS NULL AND motivo <> 'imc_idade';
    -- A musculação (sql/037) é dado de saúde: as sessões (as séries vão junto) e os planos (os dias vão junto). O plano
    -- se monta de novo no próximo pedido.
    DELETE FROM toada.sessoes_treino WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
    DELETE FROM toada.planos_treino WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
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
  -- A comida e a água (sql/026): as refeições (os itens vão junto), os registros de água e as preferências de V4.
  IF p_o_que IN ('comida', 'tudo') THEN
    DELETE FROM toada.refeicoes WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
    DELETE FROM toada.registros_agua WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
    DELETE FROM toada.preferencias_comida WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
  END IF;
  -- As metas do dia e o histórico delas são contas feitas com o peso, o corpo, a saúde e o objetivo (a proteína em g/kg
  -- devolve o peso): apagar qualquer parte leva os dois, e as metas se calculam de novo no próximo pedido. A meta que a
  -- pessoa escolheu é dela e só sai com "metas" ou "tudo"; as propostas da Dani (sql/031) saem com ela.
  DELETE FROM toada.metas_dia WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
  DELETE FROM toada.historico_metas WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
  IF p_o_que IN ('metas', 'tudo') THEN
    DELETE FROM toada.metas_escolhidas WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
    DELETE FROM toada.propostas WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
  END IF;
  IF p_o_que = 'tudo' THEN
    UPDATE toada.pessoas SET rotina_trabalho = NULL, atualizada_em = now() WHERE id = p_pessoa AND rotina_trabalho IS NOT NULL;
    DELETE FROM toada.historico_perfil WHERE pessoa_id = p_pessoa;  -- o histórico da rotina, que o gatilho acabou de guardar
  END IF;
  RETURN jsonb_build_object('ok', true, 'apagados', v_n, 'alertas_mantidos', v_mantidos);
END
$fn$;
COMMENT ON FUNCTION toada.apagar_perfil(uuid, text) IS 'Workflow 11: apaga, a pedido da pessoa, a saúde, as pesagens, o corpo, os objetivos (com as experiências), as metas (com as escolhidas, o histórico e as propostas da Dani), a comida (as refeições, a água e as preferências de V4, sql/026), a conversa com a Dani (as mensagens, o resumo e as propostas, sql/031, J11) ou tudo isso, sempre com o histórico da parte. A saúde leva também as lesões, o histórico de peso, os textos de uma vez já vistos (sql/024) e os alertas que já saíram (o que vale fica até sair, contado em alertas_mantidos) e a musculação (as sessões com as séries e os planos, sql/037); o corpo leva as medidas. Qualquer parte, menos a conversa, leva junto as metas do dia e o histórico delas (contas feitas com ela). A conta continua; a exclusão da conta inteira é o workflow 14.';

REVOKE ALL ON TABLE toada.planos_treino, toada.dias_plano, toada.sessoes_treino, toada.series_treino, toada.exercicios_em_uso FROM PUBLIC;
REVOKE ALL ON FUNCTION toada.base_plano(uuid), toada.series_adolescente(uuid, text), toada.carga_sugerida(uuid, text, integer, integer, boolean, boolean), 
  toada.comecar_treino(uuid, jsonb), toada.degrau_carga(text[]), toada.desfazer_fim_treino(uuid, jsonb), 
  toada.dia_do_treino(bigint, text), toada.dias_da_semana(integer), toada.dor_no_treino(uuid, jsonb), 
  toada.escolha_exercicios(text), toada.escolher_exercicio(text, text, text[], text[], boolean, integer, text[]), 
  toada.estado_treino(uuid), toada.exercicio_de_tempo(text), toada.exercicio_serve(toada.exercicios_em_uso, text, 
  text[], text[], boolean), toada.exercicio_visto(uuid, jsonb), toada.historico_treino(uuid, jsonb), 
  toada.km_texto(numeric), toada.molde_treino(text), toada.montar_treino(uuid, text, boolean, integer), 
  toada.mudar_dia_treino(uuid, jsonb), toada.padrao_basico(text), toada.plano_em_uso(uuid), toada.plano_semana(uuid), 
  toada.protocolos_treino(), toada.registrar_serie(uuid, jsonb), toada.semana_do_ciclo(toada.planos_treino, date), 
  toada.semana_modelo(uuid), toada.sessao_treino(uuid, jsonb), toada.sessao_treino_vista(bigint), 
  toada.tempo_texto(numeric), toada.terminar_treino(uuid, jsonb), toada.treino_do_hoje(uuid), toada.treino_hoje(uuid, 
  jsonb), toada.treino_semana(uuid), toada.trocas_exercicio(uuid, text), toada.volta_do_ciclo(toada.planos_treino, 
  date), toada.volume_treino(text, text) FROM PUBLIC;
