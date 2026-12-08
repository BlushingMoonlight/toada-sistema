-- 026_comida_agua.sql — O registro da comida e da água (PR 21a, DEC-182).
--
-- O que é: as tabelas da base de alimentos (alimentos, medidas_caseiras e, para o workflow 32 do PR 21b,
--   codigos_sem_produto), as do registro (refeicoes, itens_refeicao, registros_agua) e a preferencias_comida (V4); o
--   carboidrato e a gordura nas metas do dia; e as funções do workflow 30 (buscar, recentes, comida do dia, ver,
--   registrar, mudar e apagar uma refeição, as preferências) e do 33 (água do dia, registrar, mudar e apagar). A
--   toada.metas_do_dia, a toada.por_que, a toada.meus_dados, a toada.apagar_perfil e a toada.limpeza_diaria voltam com a
--   comida (cada uma a partir da última versão: sql/021, sql/022, sql/024 e sql/014). A conta das metas
--   (toada.calcular_metas, a mesma do motor do app) não muda: o carboidrato e a gordura saem da meta final de calorias
--   e de proteína, só no servidor.
-- Quem usa: o workflow 30 (POST /comida, /comida/buscar, /comida/recentes, /refeicao, /refeicao/ver, /refeicao/mudar,
--   /refeicao/apagar, /comida/preferencias e /comida/preferencias/salvar), o 33 (POST /agua, /agua/dia, /agua/mudar e
--   /agua/apagar), o 34 (as metas com o carboidrato e a gordura), o 13 (meus dados), o 11 (apagar) e o 02 (limpeza).
--   Os dados da base entram pelo sql/027 (gerado). O teste é o testes/sql/comida.sql.
-- Pode rodar de novo: sim (IF NOT EXISTS, ADD COLUMN IF NOT EXISTS, CREATE OR REPLACE; a regra da parte do histórico é
--   trocada por inteiro).
-- Esquema: toada. Dono: toada_n8n. Dado sensível (LGPD, art. 11): o que a pessoa come e bebe, as alergias e as
--   escolhas alimentares (que podem dizer a religião). Nada se grava sem o consentimento de saúde nem com a conta à
--   espera do responsável (toada.pode_gravar_saude). A base de alimentos não tem dado de pessoa.
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. A base de alimentos (dados.md, `alimento`)
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.alimentos (
  id             bigint        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  fonte          text          NOT NULL CHECK (fonte IN ('taco', 'off', 'propria')),
  codigo_taco    smallint      UNIQUE CHECK (codigo_taco BETWEEN 1 AND 9999),
  codigo_barras  text          UNIQUE CHECK (codigo_barras ~ '^[0-9]{8,14}$'),
  nome           text          NOT NULL CHECK (length(nome) BETWEEN 1 AND 200),
  marca          text          CHECK (length(marca) <= 120),
  nome_busca     text          GENERATED ALWAYS AS (toada.texto_normalizado(nome || ' ' || coalesce(marca, ''))) STORED,
  grupo          text,
  familia        text          CHECK (familia IN ('cereais_raizes_tuberculos', 'feijoes_leguminosas', 'carnes_peixes_ovos',
                                                'leite_derivados', 'frutas', 'verduras_legumes', 'castanhas_sementes',
                                                'oleos_gorduras')),
  kcal           numeric(6,1)  CHECK (kcal BETWEEN 0 AND 1000),
  proteina       numeric(6,1)  CHECK (proteina BETWEEN 0 AND 100),
  carboidrato    numeric(6,1)  CHECK (carboidrato BETWEEN 0 AND 100),
  gordura        numeric(6,1)  CHECK (gordura BETWEEN 0 AND 100),
  fibra          numeric(6,1)  CHECK (fibra BETWEEN 0 AND 100),
  sodio          numeric(8,1)  CHECK (sodio BETWEEN 0 AND 50000),
  calcio         numeric(8,1)  CHECK (calcio BETWEEN 0 AND 50000),
  ferro          numeric(7,2)  CHECK (ferro BETWEEN 0 AND 500),
  potassio       numeric(8,1)  CHECK (potassio BETWEEN 0 AND 50000),
  magnesio       numeric(8,1)  CHECK (magnesio BETWEEN 0 AND 50000),
  zinco          numeric(7,2)  CHECK (zinco BETWEEN 0 AND 500),
  liquido        boolean       NOT NULL DEFAULT false,
  porcao_g       numeric(6,1)  CHECK (porcao_g > 0 AND porcao_g <= 3000),
  porcao_nome    text          CHECK (length(porcao_nome) <= 60),
  lupa_sodio     boolean       GENERATED ALWAYS AS (CASE WHEN sodio IS NULL THEN NULL
                                                      ELSE sodio >= CASE WHEN liquido THEN 300 ELSE 600 END END) STORED,
  fonte_ferro    boolean       NOT NULL DEFAULT false,
  fonte_calcio   boolean       NOT NULL DEFAULT false,
  leguminosa     boolean       NOT NULL DEFAULT false,
  fruta_verdura  boolean       NOT NULL DEFAULT false,
  tempero        boolean       NOT NULL DEFAULT false,
  origem_animal  boolean,
  contem         text[],
  criado_em      timestamptz   NOT NULL DEFAULT now(),
  atualizado_em  timestamptz   NOT NULL DEFAULT now(),
  CHECK (fonte <> 'taco' OR codigo_taco IS NOT NULL),
  CHECK (fonte <> 'off' OR codigo_barras IS NOT NULL)
);
COMMENT ON TABLE  toada.alimentos IS 'A base de alimentos (dados.md, alimento): a TACO, 4ª ed. revisada e ampliada, NEPA/UNICAMP, Campinas, 2011 ("É permitida a reprodução parcial ou total desta obra, desde que citada a fonte"), pelo sql/027 (gerado de dados/alimentos/); depois, os produtos do Open Food Facts (workflow 32, PR 21b) e os da base própria. Valores por 100 g (por 100 ml nos líquidos). Vazio quer dizer sem dado, nunca zero. Sem dado de pessoa.';
COMMENT ON COLUMN toada.alimentos.id IS 'O alimento.';
COMMENT ON COLUMN toada.alimentos.fonte IS 'taco (a Tabela TACO), off (Open Food Facts, pelo código de barras, PR 21b) ou propria (a tabela de um rótulo lida e conferida, depois).';
COMMENT ON COLUMN toada.alimentos.codigo_taco IS 'O número do alimento na TACO (só na fonte taco).';
COMMENT ON COLUMN toada.alimentos.codigo_barras IS 'O código de barras (EAN/GTIN, de 8 a 14 dígitos), nos produtos embalados.';
COMMENT ON COLUMN toada.alimentos.nome IS 'O nome, como está na fonte (a TACO escreve "Feijão, carioca, cozido").';
COMMENT ON COLUMN toada.alimentos.marca IS 'A marca do produto embalado (vazia na TACO).';
COMMENT ON COLUMN toada.alimentos.nome_busca IS 'O nome e a marca sem acento, em minúsculas e sem pontuação (toada.texto_normalizado), para a busca.';
COMMENT ON COLUMN toada.alimentos.grupo IS 'O grupo da fonte (na TACO: "Cereais e derivados", "Leguminosas e derivados"...).';
COMMENT ON COLUMN toada.alimentos.familia IS 'A família de troca de conhecimento/nutricao/ideias-refeicao.md (seção 2), pelas regras do scripts/gerar_alimentos.mjs. Vazia quando a regra escrita não alcança o alimento.';
COMMENT ON COLUMN toada.alimentos.kcal IS 'Energia, em kcal por 100 g (ou 100 ml).';
COMMENT ON COLUMN toada.alimentos.proteina IS 'Proteína, em g por 100 g.';
COMMENT ON COLUMN toada.alimentos.carboidrato IS 'Carboidrato total, em g por 100 g.';
COMMENT ON COLUMN toada.alimentos.gordura IS 'Gordura (lipídios), em g por 100 g.';
COMMENT ON COLUMN toada.alimentos.fibra IS 'Fibra alimentar, em g por 100 g.';
COMMENT ON COLUMN toada.alimentos.sodio IS 'Sódio, em mg por 100 g. O número nunca vai à tela fora do Modo profissional; vale para a lupa (DEC-064).';
COMMENT ON COLUMN toada.alimentos.calcio IS 'Cálcio, em mg por 100 g (para o Modo profissional, entrega 4).';
COMMENT ON COLUMN toada.alimentos.ferro IS 'Ferro, em mg por 100 g (para o Modo profissional, entrega 4).';
COMMENT ON COLUMN toada.alimentos.potassio IS 'Potássio, em mg por 100 g (para o Modo profissional, entrega 4).';
COMMENT ON COLUMN toada.alimentos.magnesio IS 'Magnésio, em mg por 100 g (para o Modo profissional, entrega 4).';
COMMENT ON COLUMN toada.alimentos.zinco IS 'Zinco, em mg por 100 g (para o Modo profissional, entrega 4).';
COMMENT ON COLUMN toada.alimentos.liquido IS 'Se é bebida: os valores valem por 100 ml, a medida é em ml e o corte da lupa é o de 300 mg por 100 ml.';
COMMENT ON COLUMN toada.alimentos.porcao_g IS 'A porção do rótulo, em g ou ml (produtos embalados, PR 21b).';
COMMENT ON COLUMN toada.alimentos.porcao_nome IS 'O nome da porção do rótulo ("1 unidade", "2 fatias").';
COMMENT ON COLUMN toada.alimentos.lupa_sodio IS 'A lupa de "alto em sódio": 600 mg ou mais por 100 g, 300 mg ou mais por 100 ml (conhecimento/micronutrientes/sodio-lupa.md). Vazia sem o dado de sódio: nunca vira "sem lupa".';
COMMENT ON COLUMN toada.alimentos.fonte_ferro IS 'Conta como "dia com fonte de ferro" (grupos-semana.md): feijão, lentilha, grão-de-bico, carne, frango, peixe, ovo, couve, espinafre, rúcula.';
COMMENT ON COLUMN toada.alimentos.fonte_calcio IS 'Conta como "dia com fonte de cálcio" (grupos-semana.md): leite, iogurte, queijo; a bebida vegetal só com o cálcio declarado no rótulo.';
COMMENT ON COLUMN toada.alimentos.leguminosa IS 'Conta como "dia com feijão" (grupos-semana.md): feijão, lentilha, grão-de-bico, ervilha seca.';
COMMENT ON COLUMN toada.alimentos.fruta_verdura IS 'Conta como uma porção de fruta ou verdura (grupos-semana.md); o suco e o tempero não contam (DEC-182, Q-231).';
COMMENT ON COLUMN toada.alimentos.tempero IS 'Tempero ou enfeite (salsinha, cebolinha): não conta em grupo nenhum (grupos-semana.md).';
COMMENT ON COLUMN toada.alimentos.origem_animal IS 'true quando é claramente de origem animal (carnes, peixes, ovos, leite e derivados, mel, manteiga); vazio quando não foi conferido. Nunca é "não" por suposição (Q-231).';
COMMENT ON COLUMN toada.alimentos.contem IS 'Os alergênicos que o alimento contém. Vazio na TACO: nenhuma regra escrita ainda, e vazio quer dizer não conferido (Q-231).';
COMMENT ON COLUMN toada.alimentos.criado_em IS 'Quando entrou na base.';
COMMENT ON COLUMN toada.alimentos.atualizado_em IS 'A última mudança (os produtos do Open Food Facts se atualizam, PR 21b).';
CREATE INDEX IF NOT EXISTS alimentos_familia ON toada.alimentos (familia);

CREATE TABLE IF NOT EXISTS toada.medidas_caseiras (
  alimento_id  bigint        NOT NULL REFERENCES toada.alimentos (id) ON DELETE CASCADE,
  nome         text          NOT NULL CHECK (length(nome) BETWEEN 1 AND 60),
  gramas       numeric(7,1)  NOT NULL CHECK (gramas > 0 AND gramas <= 3000),
  ordem        smallint      NOT NULL DEFAULT 1 CHECK (ordem BETWEEN 1 AND 20),
  fonte        text          NOT NULL CHECK (fonte IN ('ibge_pof_2008', 'rotulo')),
  PRIMARY KEY (alimento_id, nome)
);
COMMENT ON TABLE  toada.medidas_caseiras IS 'As medidas caseiras de cada alimento (a "colher de sopa", a "concha", a "unidade"), em gramas (ou ml nos líquidos). As da TACO vêm da Tabela de Medidas Referidas para os Alimentos Consumidos no Brasil (POF 2008-2009, IBGE, 2011), pelo sql/027; o alimento sem medida fica só em gramas.';
COMMENT ON COLUMN toada.medidas_caseiras.alimento_id IS 'O alimento.';
COMMENT ON COLUMN toada.medidas_caseiras.nome IS 'O nome da medida, como a pessoa vê ("colher de sopa").';
COMMENT ON COLUMN toada.medidas_caseiras.gramas IS 'Quantos gramas (ou ml) tem uma medida.';
COMMENT ON COLUMN toada.medidas_caseiras.ordem IS 'A ordem na lista; a 1 é a sugerida.';
COMMENT ON COLUMN toada.medidas_caseiras.fonte IS 'ibge_pof_2008 (a tabela de medidas do IBGE) ou rotulo (a porção do produto, PR 21b).';

-- Para o workflow 32 (PR 21b): o código lido que o Open Food Facts não conhece, para não perguntar de novo a cada
-- leitura. Sem pessoa: só o código e quando foi visto. Sai depois de 7 dias (toada.limpeza_diaria).
CREATE TABLE IF NOT EXISTS toada.codigos_sem_produto (
  codigo_barras  text         PRIMARY KEY CHECK (codigo_barras ~ '^[0-9]{8,14}$'),
  primeiro_em    timestamptz  NOT NULL DEFAULT now(),
  ultimo_em      timestamptz  NOT NULL DEFAULT now(),
  vezes          integer      NOT NULL DEFAULT 1 CHECK (vezes > 0)
);
COMMENT ON TABLE  toada.codigos_sem_produto IS 'Os códigos de barras que o Open Food Facts não conhece (workflow 32, PR 21b), para a próxima leitura ir direto à "Fotografar a tabela" ou à busca. Sem pessoa. Sai 7 dias depois da última leitura (toada.limpeza_diaria).';
COMMENT ON COLUMN toada.codigos_sem_produto.codigo_barras IS 'O código lido.';
COMMENT ON COLUMN toada.codigos_sem_produto.primeiro_em IS 'A primeira leitura sem produto.';
COMMENT ON COLUMN toada.codigos_sem_produto.ultimo_em IS 'A última leitura sem produto.';
COMMENT ON COLUMN toada.codigos_sem_produto.vezes IS 'Quantas leituras sem produto (de qualquer pessoa).';

-- ---------------------------------------------------------------------------------------------------------------
-- 2. O registro (dados.md, `refeicao`, `item_refeicao`, `registro_agua`) e as preferências (V4)
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.refeicoes (
  id             uuid         PRIMARY KEY DEFAULT gen_random_uuid(),
  pessoa_id      uuid         NOT NULL REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  id_local       text         NOT NULL CHECK (id_local ~ '^[A-Za-z0-9_-]{8,64}$'),
  dia            date         NOT NULL,
  comida_em      timestamptz  NOT NULL,
  tipo           text         NOT NULL CHECK (tipo IN ('cafe', 'almoco', 'lanche', 'jantar', 'outra')),
  origem         text         NOT NULL CHECK (origem IN ('busca', 'repetir', 'codigo', 'foto', 'texto', 'voz', 'conversa')),
  criada_em      timestamptz  NOT NULL DEFAULT now(),
  atualizada_em  timestamptz  NOT NULL DEFAULT now(),
  UNIQUE (pessoa_id, id_local)
);
COMMENT ON TABLE  toada.refeicoes IS 'Cada refeição registrada (dados.md, refeicao). Dado sensível. A pessoa vê, muda e apaga (C6); sai com a parte comida do apagar_perfil, com o "tudo" e com a conta.';
COMMENT ON COLUMN toada.refeicoes.id IS 'A refeição.';
COMMENT ON COLUMN toada.refeicoes.pessoa_id IS 'A pessoa.';
COMMENT ON COLUMN toada.refeicoes.id_local IS 'O número que o aparelho deu ao registro: o mesmo pedido mandado de novo (a fila de quando estava sem internet) não duplica.';
COMMENT ON COLUMN toada.refeicoes.dia IS 'O dia da refeição, no fuso de Brasília.';
COMMENT ON COLUMN toada.refeicoes.comida_em IS 'Quando a pessoa comeu (agora, por padrão; até 30 dias para trás).';
COMMENT ON COLUMN toada.refeicoes.tipo IS 'cafe, almoco, lanche, jantar ou outra (sugerida pela hora, e a pessoa troca).';
COMMENT ON COLUMN toada.refeicoes.origem IS 'Como entrou (dados.md, origem_registro): busca e repetir (PR 21a); codigo (PR 21b); foto, texto, voz e conversa (com a IA, depois).';
COMMENT ON COLUMN toada.refeicoes.criada_em IS 'Quando foi registrada.';
COMMENT ON COLUMN toada.refeicoes.atualizada_em IS 'A última mudança (C6).';
CREATE INDEX IF NOT EXISTS refeicoes_pessoa_dia ON toada.refeicoes (pessoa_id, dia, comida_em);

CREATE TABLE IF NOT EXISTS toada.itens_refeicao (
  id             bigint        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  refeicao_id    uuid          NOT NULL REFERENCES toada.refeicoes (id) ON DELETE CASCADE,
  pessoa_id      uuid          NOT NULL REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  ordem          smallint      NOT NULL CHECK (ordem BETWEEN 1 AND 30),
  alimento_id    bigint        REFERENCES toada.alimentos (id) ON DELETE SET NULL,
  nome           text          NOT NULL,
  quantidade     numeric(6,2)  NOT NULL CHECK (quantidade > 0),
  medida         text          NOT NULL,
  gramas         numeric(7,1)  NOT NULL CHECK (gramas > 0 AND gramas <= 3000),
  kcal           numeric(7,1),
  proteina       numeric(6,1),
  carboidrato    numeric(6,1),
  gordura        numeric(6,1),
  fibra          numeric(6,1),
  sodio          numeric(8,1),
  confianca      text          NOT NULL CHECK (confianca IN ('alta', 'media', 'baixa')),
  familia        text,
  lupa_sodio     boolean,
  fonte_ferro    boolean       NOT NULL DEFAULT false,
  fonte_calcio   boolean       NOT NULL DEFAULT false,
  leguminosa     boolean       NOT NULL DEFAULT false,
  fruta_verdura  boolean       NOT NULL DEFAULT false,
  tempero        boolean       NOT NULL DEFAULT false
);
COMMENT ON TABLE  toada.itens_refeicao IS 'Cada alimento de uma refeição (dados.md, item_refeicao), com os números já calculados na hora (a base pode mudar depois; o registro não). Dado sensível.';
COMMENT ON COLUMN toada.itens_refeicao.id IS 'O item.';
COMMENT ON COLUMN toada.itens_refeicao.refeicao_id IS 'A refeição.';
COMMENT ON COLUMN toada.itens_refeicao.pessoa_id IS 'A pessoa (a mesma da refeição), para as contas da semana.';
COMMENT ON COLUMN toada.itens_refeicao.ordem IS 'A ordem na refeição.';
COMMENT ON COLUMN toada.itens_refeicao.alimento_id IS 'O alimento da base (vazio se o produto saiu da base; o item fica com o que foi gravado).';
COMMENT ON COLUMN toada.itens_refeicao.nome IS 'O nome do alimento na hora do registro.';
COMMENT ON COLUMN toada.itens_refeicao.quantidade IS 'Quantas medidas (ou quantos gramas, quando a medida é g ou ml).';
COMMENT ON COLUMN toada.itens_refeicao.medida IS 'A medida caseira ("colher de sopa") ou g (ml nos líquidos).';
COMMENT ON COLUMN toada.itens_refeicao.gramas IS 'O total em gramas (ou ml).';
COMMENT ON COLUMN toada.itens_refeicao.kcal IS 'Energia do item, em kcal. Vazia quando a base não tem o dado (nunca zero).';
COMMENT ON COLUMN toada.itens_refeicao.proteina IS 'Proteína do item, em g.';
COMMENT ON COLUMN toada.itens_refeicao.carboidrato IS 'Carboidrato do item, em g.';
COMMENT ON COLUMN toada.itens_refeicao.gordura IS 'Gordura do item, em g.';
COMMENT ON COLUMN toada.itens_refeicao.fibra IS 'Fibra do item, em g.';
COMMENT ON COLUMN toada.itens_refeicao.sodio IS 'Sódio do item, em mg (sodio_dia; o número só no Modo profissional, DEC-064).';
COMMENT ON COLUMN toada.itens_refeicao.confianca IS 'confianca_estimativa: alta (rótulo, código de barras), media (base de alimentos com medida caseira), baixa (foto).';
COMMENT ON COLUMN toada.itens_refeicao.familia IS 'A família de troca do alimento na hora do registro.';
COMMENT ON COLUMN toada.itens_refeicao.lupa_sodio IS 'A lupa de sódio do alimento na hora do registro (vazia sem o dado).';
COMMENT ON COLUMN toada.itens_refeicao.fonte_ferro IS 'Conta como fonte de ferro (grupos_semana).';
COMMENT ON COLUMN toada.itens_refeicao.fonte_calcio IS 'Conta como fonte de cálcio (grupos_semana).';
COMMENT ON COLUMN toada.itens_refeicao.leguminosa IS 'Conta como "dia com feijão" (grupos_semana).';
COMMENT ON COLUMN toada.itens_refeicao.fruta_verdura IS 'Conta como uma porção de fruta ou verdura (grupos_semana).';
COMMENT ON COLUMN toada.itens_refeicao.tempero IS 'Tempero ou enfeite: não conta em grupo nenhum.';
CREATE INDEX IF NOT EXISTS itens_refeicao_refeicao ON toada.itens_refeicao (refeicao_id, ordem);
CREATE INDEX IF NOT EXISTS itens_refeicao_pessoa ON toada.itens_refeicao (pessoa_id, alimento_id);

CREATE TABLE IF NOT EXISTS toada.registros_agua (
  id          bigint       GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  pessoa_id   uuid         NOT NULL REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  id_local    text         NOT NULL CHECK (id_local ~ '^[A-Za-z0-9_-]{8,64}$'),
  dia         date         NOT NULL,
  bebido_em   timestamptz  NOT NULL,
  ml          smallint     NOT NULL CHECK (ml BETWEEN 10 AND 2000),
  criado_em   timestamptz  NOT NULL DEFAULT now(),
  UNIQUE (pessoa_id, id_local)
);
COMMENT ON TABLE  toada.registros_agua IS 'Cada vez que a pessoa bebe água (dados.md, registro_agua). Dado sensível. A pessoa corrige e apaga em C7; sai com a parte comida do apagar_perfil, com o "tudo" e com a conta.';
COMMENT ON COLUMN toada.registros_agua.id IS 'O registro.';
COMMENT ON COLUMN toada.registros_agua.pessoa_id IS 'A pessoa.';
COMMENT ON COLUMN toada.registros_agua.id_local IS 'O número que o aparelho deu: o mesmo pedido de novo não duplica.';
COMMENT ON COLUMN toada.registros_agua.dia IS 'O dia, no fuso de Brasília.';
COMMENT ON COLUMN toada.registros_agua.bebido_em IS 'Quando bebeu (agora, por padrão; até 30 dias para trás).';
COMMENT ON COLUMN toada.registros_agua.ml IS 'Quanto, em ml (o recipiente_padrao, ou outra quantidade).';
COMMENT ON COLUMN toada.registros_agua.criado_em IS 'Quando foi registrado.';
CREATE INDEX IF NOT EXISTS registros_agua_pessoa_dia ON toada.registros_agua (pessoa_id, dia, bebido_em);

CREATE TABLE IF NOT EXISTS toada.preferencias_comida (
  pessoa_id             uuid         PRIMARY KEY REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  restricoes            text[]       NOT NULL DEFAULT '{}' CHECK (cardinality(restricoes) <= 20),
  escolhas_alimentares  text[]       NOT NULL DEFAULT '{}' CHECK (escolhas_alimentares <@ ARRAY['vegetariano', 'vegano', 'sem_carne_vermelha', 'religiao']),
  nao_gosta             text[]       NOT NULL DEFAULT '{}' CHECK (cardinality(nao_gosta) <= 30),
  recipiente_ml         smallint     CHECK (recipiente_ml BETWEEN 50 AND 2000),
  atualizado_em         timestamptz  NOT NULL DEFAULT now()
);
COMMENT ON TABLE  toada.preferencias_comida IS 'Comida: restrições e escolhas (V4; dados.md, restricoes, escolhas_alimentares, nao_gosta e recipiente_padrao). Dado sensível (a alergia é de saúde; a escolha pode dizer a religião). O que mudou fica no historico_perfil (parte comida).';
COMMENT ON COLUMN toada.preferencias_comida.pessoa_id IS 'A pessoa.';
COMMENT ON COLUMN toada.preferencias_comida.restricoes IS 'O que não pode comer: alergia, intolerância (lactose, glúten), outra, como a pessoa escreveu (até 20, de até 60 letras).';
COMMENT ON COLUMN toada.preferencias_comida.escolhas_alimentares IS 'vegetariano, vegano, sem_carne_vermelha ou religiao.';
COMMENT ON COLUMN toada.preferencias_comida.nao_gosta IS 'O que a pessoa não come por gosto (até 30, de até 60 letras).';
COMMENT ON COLUMN toada.preferencias_comida.recipiente_ml IS 'O copo ou a garrafa que a pessoa usa, em ml: um toque em "+ água" registra isso. Vazio: 250 ml.';
COMMENT ON COLUMN toada.preferencias_comida.atualizado_em IS 'A última mudança.';

-- O histórico ganha a parte "comida" (as preferências, V4). A regra inteira é trocada, para poder rodar de novo.
ALTER TABLE toada.historico_perfil DROP CONSTRAINT IF EXISTS historico_perfil_parte_check;
ALTER TABLE toada.historico_perfil ADD CONSTRAINT historico_perfil_parte_check
  CHECK (parte IN ('rotina', 'corpo', 'objetivos', 'experiencias', 'saude', 'comida'));
COMMENT ON COLUMN toada.historico_perfil.parte IS 'Qual parte mudou: rotina, corpo, objetivos, experiencias, saude ou comida (as preferências de V4, sql/026).';
DROP TRIGGER IF EXISTS historico_comida ON toada.preferencias_comida;
CREATE TRIGGER historico_comida AFTER UPDATE ON toada.preferencias_comida FOR EACH ROW EXECUTE FUNCTION toada.guardar_historico('comida');

-- O carboidrato e a gordura do dia (C8 mostra, sem "Mudar meta"; necessidades.md, seção 6).
ALTER TABLE toada.metas_dia ADD COLUMN IF NOT EXISTS carboidrato integer CHECK (carboidrato BETWEEN 0 AND 2000);
ALTER TABLE toada.metas_dia ADD COLUMN IF NOT EXISTS gordura integer CHECK (gordura BETWEEN 0 AND 1000);
COMMENT ON COLUMN toada.metas_dia.carboidrato IS 'A meta de carboidrato, em gramas: o resto das calorias depois da proteína e da gordura (necessidades.md, seção 6). Vazia sem meta de calorias à vista e sem meta de proteína (doença renal).';
COMMENT ON COLUMN toada.metas_dia.gordura IS 'A meta de gordura, em gramas: 25% das calorias, nunca abaixo de 0,5 g/kg (necessidades.md, seção 6; o 0,5 g/kg sem fonte, Q-233). Vazia sem meta de calorias à vista.';

-- ---------------------------------------------------------------------------------------------------------------
-- 3. As peças
-- ---------------------------------------------------------------------------------------------------------------
-- A foto do prato (workflow 31) não existe ainda: sem a credencial da OpenAI, a câmera não abre (DEC-182, Q-230). Até
-- o 31 sair, por PR, esta função é sempre falsa, com ou sem a chave foto_prato do administrador.
CREATE OR REPLACE FUNCTION toada.foto_ligada()
RETURNS boolean
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT false;
$fn$;
COMMENT ON FUNCTION toada.foto_ligada() IS 'Se a foto do prato e a da tabela nutricional estão ligadas. Sempre falsa até o workflow 31 sair por PR com a credencial (DEC-182, Q-230): C2 abre em "Buscar alimento".';

-- A faixa da estimativa (DEC-019): ± por confiança. Foto ±40% (nutrientes-profissional.md, faixa_erro_foto_pct,
-- proposta); base com medida caseira ±20% (metade do erro da foto: "saber a porção corta o erro pela metade",
-- tecnico.md, seção 6); rótulo ±10% (só o erro da quantidade). As duas últimas são propostas (Q-232).
CREATE OR REPLACE FUNCTION toada.faixa_pct(p_confianca text)
RETURNS numeric
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE p_confianca WHEN 'alta' THEN 0.10 WHEN 'media' THEN 0.20 ELSE 0.40 END;
$fn$;
COMMENT ON FUNCTION toada.faixa_pct(text) IS 'A meia largura da faixa da estimativa por confiança (DEC-019): alta 10%, media 20%, baixa 40% (propostas, Q-232).';

-- A refeição pela hora, em Brasília (arvore.md, C2: "sugerida pela hora"). Os cortes são proposta (DEC-182).
CREATE OR REPLACE FUNCTION toada.tipo_pela_hora(p_em timestamptz)
RETURNS text
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE WHEN h >= 4 AND h < 10 THEN 'cafe' WHEN h >= 10 AND h < 15 THEN 'almoco'
              WHEN h >= 15 AND h < 18 THEN 'lanche' WHEN h >= 18 AND h < 23 THEN 'jantar' ELSE 'outra' END
    FROM (SELECT extract(hour FROM p_em AT TIME ZONE 'America/Sao_Paulo')::int AS h) x;
$fn$;
COMMENT ON FUNCTION toada.tipo_pela_hora(timestamptz) IS 'A refeição sugerida pela hora de Brasília: café das 4h às 10h, almoço até as 15h, lanche até as 18h, jantar até as 23h, senão outra.';

-- Um item calculado: o alimento, a medida (ou g/ml) e a quantidade viram gramas e números. Vazio na base fica vazio.
CREATE OR REPLACE FUNCTION toada.item_calculado(p_alimento bigint, p_medida text, p_quantidade numeric)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  a      toada.alimentos;
  v_g    numeric;
  v_med  text := nullif(btrim(coalesce(p_medida, '')), '');
  v_q    numeric := p_quantidade;
  v_mg   numeric;
BEGIN
  SELECT * INTO a FROM toada.alimentos WHERE id = p_alimento;
  IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'motivo', 'alimento_invalido'); END IF;
  IF v_med IS NULL OR v_med IN ('g', 'ml') THEN
    v_med := CASE WHEN a.liquido THEN 'ml' ELSE 'g' END;
    IF v_q IS NULL OR v_q < 1 OR v_q > 3000 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'quantidade_invalida'); END IF;
    v_q := round(v_q, 0); v_g := v_q;
  ELSE
    SELECT m.gramas INTO v_mg FROM toada.medidas_caseiras m WHERE m.alimento_id = a.id AND m.nome = v_med;
    IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'motivo', 'medida_invalida'); END IF;
    v_q := coalesce(v_q, 1);
    IF v_q < 0.25 OR v_q > 20 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'quantidade_invalida'); END IF;
    v_q := round(v_q * 4) / 4;   -- de quarto em quarto ("meia concha", "1 e 1/2 colher")
    v_g := round(v_mg * v_q, 1);
    IF v_g > 3000 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'quantidade_invalida'); END IF;
  END IF;
  RETURN jsonb_build_object('ok', true, 'alimento_id', a.id, 'nome', a.nome, 'quantidade', v_q, 'medida', v_med, 'gramas', v_g,
    'kcal', round(a.kcal * v_g / 100, 1), 'proteina', round(a.proteina * v_g / 100, 1),
    'carboidrato', round(a.carboidrato * v_g / 100, 1), 'gordura', round(a.gordura * v_g / 100, 1),
    'fibra', round(a.fibra * v_g / 100, 1), 'sodio', round(a.sodio * v_g / 100, 1),
    'confianca', CASE WHEN a.fonte = 'taco' THEN 'media' ELSE 'alta' END,
    'familia', a.familia, 'lupa_sodio', a.lupa_sodio, 'fonte_ferro', a.fonte_ferro, 'fonte_calcio', a.fonte_calcio,
    'leguminosa', a.leguminosa, 'fruta_verdura', a.fruta_verdura, 'tempero', a.tempero);
END
$fn$;
COMMENT ON FUNCTION toada.item_calculado(bigint, text, numeric) IS 'Um item: o alimento, a medida caseira (ou g, ml) e a quantidade viram gramas e os números da base. O dado que a base não tem fica vazio, nunca zero. Recusa alimento, medida ou quantidade inválidos.';

-- Os números que a pessoa vê. De 14 a 17, na gestação e com transtorno alimentar (sem_calorias_a_vista), nada de
-- calorias, carboidrato nem gordura: só a proteína (DEC-012, DEC-054, DEC-063). O sódio em mg nunca sai daqui
-- (só no Modo profissional, DEC-064); a lupa sai.
CREATE OR REPLACE FUNCTION toada.numeros_visiveis(p_numeros jsonb, p_sem_calorias boolean)
RETURNS jsonb
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  -- Sem calorias à vista, também a marca de "incompleto" das calorias, do carboidrato e da gordura: nem a chave diz que
  -- o número existe (DEC-063). Sem nada dentro, o "incompleto" sai.
  SELECT CASE WHEN p_sem_calorias THEN
           (p_numeros - 'kcal' - 'carboidrato' - 'gordura' - 'faixa' - 'sodio' - 'fibra' - 'incompleto')
           || CASE WHEN jsonb_typeof(p_numeros -> 'incompleto') = 'object'
                    AND (p_numeros -> 'incompleto') - 'kcal' - 'carboidrato' - 'gordura' - 'sodio' <> '{}'::jsonb
                   THEN jsonb_build_object('incompleto', (p_numeros -> 'incompleto') - 'kcal' - 'carboidrato' - 'gordura' - 'sodio')
                   ELSE '{}'::jsonb END
         ELSE p_numeros - 'sodio' - 'fibra' END;
$fn$;
COMMENT ON FUNCTION toada.numeros_visiveis(jsonb, boolean) IS 'Tira dos números o que a pessoa não vê: sem calorias à vista, as calorias, o carboidrato, a gordura e a faixa, também dentro do "incompleto"; o sódio em mg e a fibra nunca (o Modo profissional fica para a entrega 4).';

-- A refeição como a pessoa vê (C6 e as listas): os itens, as medidas de cada um e o total com a faixa.
CREATE OR REPLACE FUNCTION toada.refeicao_vista(p_refeicao uuid, p_sem_calorias boolean)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  WITH it AS (
    SELECT i.*, a.marca, a.fonte, a.liquido FROM toada.itens_refeicao i LEFT JOIN toada.alimentos a ON a.id = i.alimento_id
     WHERE i.refeicao_id = p_refeicao
  ), tot AS (
    SELECT sum(kcal) AS kcal, sum(proteina) AS proteina, sum(carboidrato) AS carboidrato, sum(gordura) AS gordura,
           sum(kcal * (1 - toada.faixa_pct(confianca))) AS kmin, sum(kcal * (1 + toada.faixa_pct(confianca))) AS kmax,
           CASE WHEN bool_or(confianca = 'baixa') THEN 'baixa' WHEN bool_or(confianca = 'media') THEN 'media' ELSE 'alta' END AS confianca,
           jsonb_strip_nulls(jsonb_build_object(
             'kcal', CASE WHEN bool_or(kcal IS NULL) THEN true END, 'proteina', CASE WHEN bool_or(proteina IS NULL) THEN true END,
             'carboidrato', CASE WHEN bool_or(carboidrato IS NULL) THEN true END, 'gordura', CASE WHEN bool_or(gordura IS NULL) THEN true END)) AS incompleto
      FROM it
  )
  SELECT jsonb_build_object('id', r.id, 'tipo', r.tipo, 'comida_em', r.comida_em, 'dia', r.dia, 'origem', r.origem,
    'itens', coalesce((SELECT jsonb_agg(toada.numeros_visiveis(jsonb_build_object(
                 'item_id', it.id, 'alimento_id', it.alimento_id, 'nome', it.nome, 'marca', it.marca,
                 'fonte', CASE it.fonte WHEN 'taco' THEN 'TACO' WHEN 'off' THEN 'Open Food Facts' WHEN 'propria' THEN 'Rótulo' END,
                 'quantidade', it.quantidade, 'medida', it.medida, 'gramas', it.gramas, 'liquido', coalesce(it.liquido, false),
                 'kcal', round(it.kcal), 'proteina', it.proteina, 'carboidrato', it.carboidrato, 'gordura', it.gordura,
                 'confianca', it.confianca, 'lupa_sodio', it.lupa_sodio,
                 'medidas', coalesce((SELECT jsonb_agg(jsonb_build_object('nome', m.nome, 'gramas', m.gramas) ORDER BY m.ordem)
                                        FROM toada.medidas_caseiras m WHERE m.alimento_id = it.alimento_id), '[]'::jsonb)),
                 p_sem_calorias) ORDER BY it.ordem) FROM it), '[]'::jsonb),
    'total', toada.numeros_visiveis(jsonb_build_object(
               'kcal', round(t.kcal), 'proteina', round(t.proteina, 1), 'carboidrato', round(t.carboidrato, 1), 'gordura', round(t.gordura, 1),
               'faixa', CASE WHEN t.kcal IS NOT NULL THEN jsonb_build_object('min', round(t.kmin / 10) * 10, 'max', round(t.kmax / 10) * 10) END,
               'confianca', t.confianca, 'incompleto', t.incompleto), p_sem_calorias))
    FROM toada.refeicoes r, tot t
   WHERE r.id = p_refeicao;
$fn$;
COMMENT ON FUNCTION toada.refeicao_vista(uuid, boolean) IS 'Uma refeição como a pessoa vê: os itens (com as medidas caseiras do alimento, para mudar a quantidade) e o total aproximado com a faixa (DEC-019) e a confiança. O que falta na base marca o total como incompleto. Sem calorias à vista, só a proteína.';

-- O pedido de itens: [{ alimento_id, medida, quantidade }] (1 a 30) vira os itens calculados, ou o motivo e o índice.
CREATE OR REPLACE FUNCTION toada.itens_do_pedido(p_itens jsonb)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_out  jsonb := '[]'::jsonb;
  v_i    jsonb;
  v_c    jsonb;
  k      integer := 0;
  v_q    numeric;
BEGIN
  IF jsonb_typeof(p_itens) IS DISTINCT FROM 'array' OR jsonb_array_length(p_itens) = 0 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_itens'); END IF;
  IF jsonb_array_length(p_itens) > 30 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'itens_demais'); END IF;
  FOR v_i IN SELECT * FROM jsonb_array_elements(p_itens) LOOP
    k := k + 1;
    IF jsonb_typeof(v_i) <> 'object' OR jsonb_typeof(v_i -> 'alimento_id') <> 'number' THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'alimento_invalido', 'item', k);
    END IF;
    v_q := CASE WHEN jsonb_typeof(v_i -> 'quantidade') = 'number' THEN (v_i ->> 'quantidade')::numeric END;
    v_c := toada.item_calculado((v_i ->> 'alimento_id')::numeric::bigint, v_i ->> 'medida', v_q);
    IF NOT (v_c ->> 'ok')::boolean THEN RETURN v_c || jsonb_build_object('item', k); END IF;
    v_out := v_out || jsonb_build_array(v_c || jsonb_build_object('ordem', k));
  END LOOP;
  RETURN jsonb_build_object('ok', true, 'itens', v_out);
EXCEPTION WHEN numeric_value_out_of_range OR invalid_text_representation THEN
  RETURN jsonb_build_object('ok', false, 'motivo', 'alimento_invalido', 'item', k);
END
$fn$;
COMMENT ON FUNCTION toada.itens_do_pedido(jsonb) IS 'Confere e calcula a lista de itens de um pedido (1 a 30): devolve os itens prontos para gravar, ou o primeiro problema com o número do item.';

CREATE OR REPLACE FUNCTION toada.gravar_itens(p_refeicao uuid, p_pessoa uuid, p_itens jsonb)
RETURNS void
LANGUAGE sql
SET search_path = toada, public
AS $fn$
  INSERT INTO toada.itens_refeicao (refeicao_id, pessoa_id, ordem, alimento_id, nome, quantidade, medida, gramas, kcal, proteina,
    carboidrato, gordura, fibra, sodio, confianca, familia, lupa_sodio, fonte_ferro, fonte_calcio, leguminosa, fruta_verdura, tempero)
  SELECT p_refeicao, p_pessoa, (i ->> 'ordem')::smallint, (i ->> 'alimento_id')::bigint, i ->> 'nome', (i ->> 'quantidade')::numeric,
         i ->> 'medida', (i ->> 'gramas')::numeric, (i ->> 'kcal')::numeric, (i ->> 'proteina')::numeric, (i ->> 'carboidrato')::numeric,
         (i ->> 'gordura')::numeric, (i ->> 'fibra')::numeric, (i ->> 'sodio')::numeric, i ->> 'confianca', i ->> 'familia',
         (i ->> 'lupa_sodio')::boolean, coalesce((i ->> 'fonte_ferro')::boolean, false), coalesce((i ->> 'fonte_calcio')::boolean, false),
         coalesce((i ->> 'leguminosa')::boolean, false), coalesce((i ->> 'fruta_verdura')::boolean, false), coalesce((i ->> 'tempero')::boolean, false)
    FROM jsonb_array_elements(p_itens) i;
$fn$;
COMMENT ON FUNCTION toada.gravar_itens(uuid, uuid, jsonb) IS 'Grava os itens já calculados (toada.itens_do_pedido) de uma refeição.';

-- Quando: um texto de data e hora do aparelho; vazio é agora. Até 30 dias para trás e 10 minutos para a frente. O
-- texto sem fuso é a hora de Brasília (o SET timezone vale só dentro da função); com fuso, vale o fuso dele.
CREATE OR REPLACE FUNCTION toada.quando_valido(p_texto text)
RETURNS timestamptz
LANGUAGE plpgsql STABLE
SET search_path = toada, public
SET timezone = 'America/Sao_Paulo'
AS $fn$
DECLARE v timestamptz;
BEGIN
  IF p_texto IS NULL OR btrim(p_texto) = '' THEN RETURN now(); END IF;
  v := p_texto::timestamptz;
  IF v < now() - interval '30 days' OR v > now() + interval '10 minutes' THEN RETURN NULL; END IF;
  RETURN v;
EXCEPTION WHEN OTHERS THEN RETURN NULL;
END
$fn$;
COMMENT ON FUNCTION toada.quando_valido(text) IS 'A hora do registro: vazia é agora; sem fuso, a hora de Brasília; fora de 30 dias para trás a 10 minutos para a frente, ou que não é data, devolve vazio (o pedido é recusado).';

-- O dia pedido: vazio é hoje; nunca o futuro, nem mais de 400 dias para trás.
CREATE OR REPLACE FUNCTION toada.dia_valido(p_texto text)
RETURNS date
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_hoje date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  v date;
BEGIN
  IF p_texto IS NULL OR btrim(p_texto) = '' THEN RETURN v_hoje; END IF;
  IF p_texto !~ '^\d{4}-\d{2}-\d{2}$' THEN RETURN NULL; END IF;
  v := p_texto::date;
  IF v > v_hoje OR v < v_hoje - 400 THEN RETURN NULL; END IF;
  RETURN v;
EXCEPTION WHEN OTHERS THEN RETURN NULL;
END
$fn$;
COMMENT ON FUNCTION toada.dia_valido(text) IS 'O dia de Comida e de C7: vazio é hoje (Brasília); recusa o futuro e mais de 400 dias para trás.';

-- ---------------------------------------------------------------------------------------------------------------
-- 4. Buscar e repetir (C2)
-- ---------------------------------------------------------------------------------------------------------------
-- A busca na base (nunca no Open Food Facts, DEC-182): cada palavra do pedido começa uma palavra do nome; o que a pessoa
-- mais registrou nos últimos 90 dias vem antes, depois o nome que começa pela primeira palavra, depois o mais curto.
-- Texto vazio: os alimentos que a pessoa mais registra (alimentos_frequentes).
CREATE OR REPLACE FUNCTION toada.buscar_alimentos(p_pessoa uuid, p_texto text, p_limite integer DEFAULT 20)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_m     text := toada.pode_gravar_saude(p_pessoa);
  v_sem   boolean;
  v_pal   text[];
  v_lim   integer := least(greatest(coalesce(p_limite, 20), 1), 30);
  v_res   jsonb;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  v_sem := coalesce((toada.restricoes(p_pessoa) ->> 'sem_calorias_a_vista')::boolean, true);
  -- As palavras sem as ligações ("suco de laranja" acha "Laranja, pêra, suco").
  SELECT coalesce(array_agg(w), '{}') INTO v_pal
    FROM unnest(string_to_array(toada.texto_normalizado(left(coalesce(p_texto, ''), 80)), ' ')) w
   WHERE w <> '' AND w NOT IN ('de', 'da', 'do', 'das', 'dos', 'com', 'e', 'a', 'o', 'em', 'na', 'no', 'ao');
  v_pal := v_pal[1:6];

  WITH freq AS (
    SELECT i.alimento_id, count(*) AS n FROM toada.itens_refeicao i JOIN toada.refeicoes r ON r.id = i.refeicao_id
     WHERE i.pessoa_id = p_pessoa AND r.comida_em > now() - interval '90 days' AND i.alimento_id IS NOT NULL
     GROUP BY i.alimento_id
  ), achados AS (
    SELECT a.*, coalesce(f.n, 0) AS vezes
      FROM toada.alimentos a LEFT JOIN freq f ON f.alimento_id = a.id
     WHERE (cardinality(v_pal) = 0 AND f.n IS NOT NULL)
        OR (cardinality(v_pal) > 0 AND NOT EXISTS (SELECT 1 FROM unnest(v_pal) w WHERE a.nome_busca !~ ('(^| )' || w)))
     ORDER BY coalesce(f.n, 0) DESC, (cardinality(v_pal) > 0 AND a.nome_busca LIKE v_pal[1] || '%') DESC, length(a.nome), a.id
     LIMIT v_lim
  )
  SELECT coalesce(jsonb_agg(toada.numeros_visiveis(jsonb_build_object(
           'alimento_id', x.id, 'nome', x.nome, 'marca', x.marca,
           'fonte', CASE x.fonte WHEN 'taco' THEN 'TACO' WHEN 'off' THEN 'Open Food Facts' ELSE 'Rótulo' END,
           'liquido', x.liquido, 'vezes', x.vezes, 'lupa_sodio', x.lupa_sodio,
           'medida', jsonb_build_object('nome', coalesce(m.nome, CASE WHEN x.liquido THEN 'ml' ELSE 'g' END),
                                        'quantidade', CASE WHEN m.nome IS NULL THEN 100 ELSE 1 END, 'gramas', coalesce(m.gramas, 100)),
           'kcal', round(x.kcal * coalesce(m.gramas, 100) / 100), 'proteina', round(x.proteina * coalesce(m.gramas, 100) / 100, 1),
           'medidas', coalesce((SELECT jsonb_agg(jsonb_build_object('nome', mm.nome, 'gramas', mm.gramas) ORDER BY mm.ordem)
                                  FROM toada.medidas_caseiras mm WHERE mm.alimento_id = x.id), '[]'::jsonb)), v_sem)
           ORDER BY x.vezes DESC, (cardinality(v_pal) > 0 AND x.nome_busca LIKE v_pal[1] || '%') DESC, length(x.nome), x.id), '[]'::jsonb)
    INTO v_res
    FROM achados x
    LEFT JOIN LATERAL (SELECT mc.nome, mc.gramas FROM toada.medidas_caseiras mc WHERE mc.alimento_id = x.id ORDER BY mc.ordem LIMIT 1) m ON true;
  RETURN jsonb_build_object('ok', true, 'frequentes', cardinality(v_pal) = 0, 'alimentos', v_res);
END
$fn$;
COMMENT ON FUNCTION toada.buscar_alimentos(uuid, text, integer) IS 'Workflow 30 (POST /comida/buscar, C2): a busca na base de alimentos (TACO e o que já está na base; nunca o Open Food Facts ao vivo), com a medida sugerida e o número dela; texto vazio devolve os alimentos que a pessoa mais registra. Sem calorias à vista, só a proteína.';

-- As refeições recentes para "repetir" (C2): até 8 dos últimos 30 dias, sem repetir o mesmo prato.
CREATE OR REPLACE FUNCTION toada.refeicoes_recentes(p_pessoa uuid)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_m   text := toada.pode_gravar_saude(p_pessoa);
  v_sem boolean;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  v_sem := coalesce((toada.restricoes(p_pessoa) ->> 'sem_calorias_a_vista')::boolean, true);
  RETURN jsonb_build_object('ok', true, 'refeicoes', coalesce((
    SELECT jsonb_agg(toada.numeros_visiveis(jsonb_build_object('id', x.id, 'tipo', x.tipo, 'comida_em', x.comida_em,
                       'resumo', x.resumo, 'kcal', x.kcal, 'proteina', x.proteina), v_sem) ORDER BY x.comida_em DESC)
      FROM (SELECT d.* FROM (SELECT DISTINCT ON (s.assinatura) s.* FROM (
              SELECT r.id, r.tipo, r.comida_em,
                     string_agg(i.nome, ' · ' ORDER BY i.ordem) AS resumo,
                     string_agg(coalesce(i.alimento_id::text, i.nome) || ':' || i.medida || ':' || i.quantidade, '|' ORDER BY i.ordem) AS assinatura,
                     round(sum(i.kcal)) AS kcal, round(sum(i.proteina), 1) AS proteina
                FROM toada.refeicoes r JOIN toada.itens_refeicao i ON i.refeicao_id = r.id
               WHERE r.pessoa_id = p_pessoa AND r.comida_em > now() - interval '30 days'
               GROUP BY r.id) s
            ORDER BY s.assinatura, s.comida_em DESC) d
     ORDER BY d.comida_em DESC LIMIT 8) x), '[]'::jsonb));
END
$fn$;
COMMENT ON FUNCTION toada.refeicoes_recentes(uuid) IS 'Workflow 30 (POST /comida/recentes, C2 "repetir"): até 8 refeições dos últimos 30 dias, sem o mesmo prato duas vezes, a mais nova primeiro. Repetir grava direto, com "Desfazer" (toada.registrar_refeicao com repetir_de).';

-- ---------------------------------------------------------------------------------------------------------------
-- 5. Registrar, ver, mudar e apagar uma refeição (C2, C3 sem a foto, C6)
-- ---------------------------------------------------------------------------------------------------------------
-- { id_local, tipo, comida_em, origem (busca ou codigo), itens: [{ alimento_id, medida, quantidade }] }, ou
-- { id_local, tipo, comida_em, repetir_de } (copia os itens de uma refeição da pessoa, origem repetir). O mesmo id_local
-- de novo devolve a refeição já gravada, sem duplicar (a fila do aparelho sem internet).
CREATE OR REPLACE FUNCTION toada.registrar_refeicao(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_m     text := toada.pode_gravar_saude(p_pessoa);
  v_id    uuid;
  v_loc   text := p_dados ->> 'id_local';
  v_em    timestamptz;
  v_tipo  text;
  v_orig  text := coalesce(p_dados ->> 'origem', 'busca');
  v_itens jsonb;
  v_rep   uuid;
  v_sem   boolean;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  IF jsonb_typeof(p_dados) IS DISTINCT FROM 'object' OR v_loc IS NULL OR v_loc !~ '^[A-Za-z0-9_-]{8,64}$' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'pedido_invalido');
  END IF;
  v_sem := coalesce((toada.restricoes(p_pessoa) ->> 'sem_calorias_a_vista')::boolean, true);
  -- Uma de cada vez por pessoa: o mesmo id_local mandado duas vezes ao mesmo tempo não grava duas.
  PERFORM 1 FROM toada.pessoas WHERE id = p_pessoa FOR NO KEY UPDATE;
  SELECT id INTO v_id FROM toada.refeicoes WHERE pessoa_id = p_pessoa AND id_local = v_loc;
  IF FOUND THEN RETURN jsonb_build_object('ok', true, 'repetido', true, 'refeicao', toada.refeicao_vista(v_id, v_sem)); END IF;

  v_em := toada.quando_valido(p_dados ->> 'comida_em');
  IF v_em IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'hora_invalida'); END IF;
  v_tipo := coalesce(nullif(p_dados ->> 'tipo', ''), toada.tipo_pela_hora(v_em));
  IF v_tipo NOT IN ('cafe', 'almoco', 'lanche', 'jantar', 'outra') THEN RETURN jsonb_build_object('ok', false, 'motivo', 'tipo_invalido'); END IF;

  IF p_dados ? 'repetir_de' THEN
    BEGIN v_rep := (p_dados ->> 'repetir_de')::uuid;
    EXCEPTION WHEN invalid_text_representation THEN RETURN jsonb_build_object('ok', false, 'motivo', 'refeicao_invalida'); END;
    IF NOT EXISTS (SELECT 1 FROM toada.refeicoes WHERE id = v_rep AND pessoa_id = p_pessoa) THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'refeicao_invalida');
    END IF;
    -- Os itens como estão gravados (o número da hora), com a ordem de novo.
    SELECT jsonb_agg(to_jsonb(i) - 'id' - 'refeicao_id' - 'pessoa_id' ORDER BY i.ordem) INTO v_itens
      FROM toada.itens_refeicao i WHERE i.refeicao_id = v_rep;
    v_orig := 'repetir';
  ELSE
    IF v_orig NOT IN ('busca', 'codigo') THEN RETURN jsonb_build_object('ok', false, 'motivo', 'origem_invalida'); END IF;
    v_itens := toada.itens_do_pedido(p_dados -> 'itens');
    IF NOT (v_itens ->> 'ok')::boolean THEN RETURN v_itens; END IF;
    v_itens := v_itens -> 'itens';
  END IF;

  -- O teto do dia: 50 refeições (um aparelho preso num laço não enche o banco).
  IF (SELECT count(*) FROM toada.refeicoes WHERE pessoa_id = p_pessoa AND dia = (v_em AT TIME ZONE 'America/Sao_Paulo')::date) >= 50 THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'limite_dia');
  END IF;
  INSERT INTO toada.refeicoes (pessoa_id, id_local, dia, comida_em, tipo, origem)
  VALUES (p_pessoa, v_loc, (v_em AT TIME ZONE 'America/Sao_Paulo')::date, v_em, v_tipo, v_orig)
  RETURNING id INTO v_id;
  PERFORM toada.gravar_itens(v_id, p_pessoa, v_itens);
  RETURN jsonb_build_object('ok', true, 'repetido', false, 'refeicao', toada.refeicao_vista(v_id, v_sem));
END
$fn$;
COMMENT ON FUNCTION toada.registrar_refeicao(uuid, jsonb) IS 'Workflow 30 (POST /refeicao, C2): grava uma refeição pela busca (ou pelo código, no PR 21b) ou repetindo uma recente. A foto, o texto e a voz não entram até o workflow 31 (DEC-182). O mesmo id_local não duplica. Até 50 refeições por dia (limite_dia). Recusa sem o consentimento de saúde e com a conta à espera do responsável (sem_conta).';

CREATE OR REPLACE FUNCTION toada.ver_refeicao(p_pessoa uuid, p_refeicao uuid)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE v_m text := toada.pode_gravar_saude(p_pessoa);
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  IF NOT EXISTS (SELECT 1 FROM toada.refeicoes WHERE id = p_refeicao AND pessoa_id = p_pessoa) THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'refeicao_invalida');
  END IF;
  RETURN jsonb_build_object('ok', true, 'refeicao',
    toada.refeicao_vista(p_refeicao, coalesce((toada.restricoes(p_pessoa) ->> 'sem_calorias_a_vista')::boolean, true)));
END
$fn$;
COMMENT ON FUNCTION toada.ver_refeicao(uuid, uuid) IS 'Workflow 30 (POST /refeicao/ver, C6): uma refeição da pessoa, com os itens e as medidas de cada um.';

-- { id, tipo, comida_em, itens: [{ item_id } | { alimento_id, medida, quantidade }] }: a lista nova inteira. O item
-- só com item_id fica como estava (também o do produto que saiu da base); o resto é calculado de novo.
CREATE OR REPLACE FUNCTION toada.mudar_refeicao(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_m     text := toada.pode_gravar_saude(p_pessoa);
  v_r     toada.refeicoes;
  v_id    uuid;
  v_em    timestamptz;
  v_tipo  text;
  v_novos jsonb := '[]'::jsonb;
  v_i     jsonb;
  v_c     jsonb;
  v_q     numeric;
  v_ant   jsonb;
  v_vistos bigint[] := '{}';
  k       integer := 0;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  BEGIN v_id := (p_dados ->> 'id')::uuid;
  EXCEPTION WHEN invalid_text_representation THEN RETURN jsonb_build_object('ok', false, 'motivo', 'refeicao_invalida'); END;
  SELECT * INTO v_r FROM toada.refeicoes WHERE id = v_id AND pessoa_id = p_pessoa FOR UPDATE;
  IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'motivo', 'refeicao_invalida'); END IF;
  v_em := CASE WHEN p_dados ? 'comida_em' THEN toada.quando_valido(p_dados ->> 'comida_em') ELSE v_r.comida_em END;
  IF v_em IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'hora_invalida'); END IF;
  v_tipo := coalesce(nullif(p_dados ->> 'tipo', ''), v_r.tipo);
  IF v_tipo NOT IN ('cafe', 'almoco', 'lanche', 'jantar', 'outra') THEN RETURN jsonb_build_object('ok', false, 'motivo', 'tipo_invalido'); END IF;
  -- Mudar para outro dia respeita o teto de 50 refeições daquele dia.
  IF (v_em AT TIME ZONE 'America/Sao_Paulo')::date <> v_r.dia
     AND (SELECT count(*) FROM toada.refeicoes WHERE pessoa_id = p_pessoa AND dia = (v_em AT TIME ZONE 'America/Sao_Paulo')::date) >= 50 THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'limite_dia');
  END IF;

  IF p_dados ? 'itens' THEN
    IF jsonb_typeof(p_dados -> 'itens') IS DISTINCT FROM 'array' OR jsonb_array_length(p_dados -> 'itens') = 0 THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'sem_itens');   -- tirar tudo é "Apagar refeição"
    END IF;
    IF jsonb_array_length(p_dados -> 'itens') > 30 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'itens_demais'); END IF;
    FOR v_i IN SELECT * FROM jsonb_array_elements(p_dados -> 'itens') LOOP
      k := k + 1;
      IF jsonb_typeof(v_i) <> 'object' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'alimento_invalido', 'item', k); END IF;
      IF jsonb_typeof(v_i -> 'alimento_id') = 'number' THEN
        v_q := CASE WHEN jsonb_typeof(v_i -> 'quantidade') = 'number' THEN (v_i ->> 'quantidade')::numeric END;
        v_c := toada.item_calculado((v_i ->> 'alimento_id')::numeric::bigint, v_i ->> 'medida', v_q);
        IF NOT (v_c ->> 'ok')::boolean THEN RETURN v_c || jsonb_build_object('item', k); END IF;
      ELSIF jsonb_typeof(v_i -> 'item_id') = 'number' THEN
        -- O mesmo item duas vezes duplicaria o que foi comido: recusado.
        IF (v_i ->> 'item_id')::numeric::bigint = ANY (v_vistos) THEN
          RETURN jsonb_build_object('ok', false, 'motivo', 'item_repetido', 'item', k);
        END IF;
        v_vistos := v_vistos || (v_i ->> 'item_id')::numeric::bigint;
        SELECT to_jsonb(i) - 'id' - 'refeicao_id' - 'pessoa_id' INTO v_ant FROM toada.itens_refeicao i
         WHERE i.id = (v_i ->> 'item_id')::numeric::bigint AND i.refeicao_id = v_id;
        IF v_ant IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'item_invalido', 'item', k); END IF;
        v_c := v_ant;
      ELSE
        RETURN jsonb_build_object('ok', false, 'motivo', 'alimento_invalido', 'item', k);
      END IF;
      v_novos := v_novos || jsonb_build_array(v_c || jsonb_build_object('ordem', k));
    END LOOP;
    DELETE FROM toada.itens_refeicao WHERE refeicao_id = v_id;
    PERFORM toada.gravar_itens(v_id, p_pessoa, v_novos);
  END IF;
  UPDATE toada.refeicoes SET tipo = v_tipo, comida_em = v_em, dia = (v_em AT TIME ZONE 'America/Sao_Paulo')::date, atualizada_em = now()
   WHERE id = v_id;
  RETURN jsonb_build_object('ok', true, 'refeicao',
    toada.refeicao_vista(v_id, coalesce((toada.restricoes(p_pessoa) ->> 'sem_calorias_a_vista')::boolean, true)));
EXCEPTION WHEN numeric_value_out_of_range OR invalid_text_representation THEN
  RETURN jsonb_build_object('ok', false, 'motivo', 'pedido_invalido');
END
$fn$;
COMMENT ON FUNCTION toada.mudar_refeicao(uuid, jsonb) IS 'Workflow 30 (POST /refeicao/mudar, C6 "Salvar"): muda a refeição, a hora e a lista de itens (mudar a quantidade, trocar, tirar, acrescentar). A lista vazia é recusada: tirar tudo é "Apagar refeição". O mesmo item_id duas vezes é recusado (item_repetido); outro dia respeita o teto de 50.';

-- Apaga e devolve a cópia para o "Desfazer" (o app manda de volta a /refeicao, com um id_local novo).
CREATE OR REPLACE FUNCTION toada.apagar_refeicao(p_pessoa uuid, p_refeicao uuid)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_m   text := toada.pode_gravar_saude(p_pessoa);
  v_r   toada.refeicoes;
  v_cop jsonb;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  SELECT * INTO v_r FROM toada.refeicoes WHERE id = p_refeicao AND pessoa_id = p_pessoa FOR UPDATE;
  IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'motivo', 'refeicao_invalida'); END IF;
  SELECT jsonb_build_object('tipo', v_r.tipo, 'comida_em', v_r.comida_em, 'origem', CASE WHEN v_r.origem = 'codigo' THEN 'codigo' ELSE 'busca' END,
           'itens', coalesce(jsonb_agg(jsonb_build_object('alimento_id', i.alimento_id, 'medida', i.medida, 'quantidade', i.quantidade) ORDER BY i.ordem)
                               FILTER (WHERE i.alimento_id IS NOT NULL), '[]'::jsonb),
           -- O item cujo alimento saiu da base não volta pelo "Desfazer": vai pelo nome, para a tela dizer qual ficou de fora.
           'descartados', coalesce(jsonb_agg(jsonb_build_object('nome', i.nome, 'quantidade', i.quantidade, 'medida', i.medida) ORDER BY i.ordem)
                               FILTER (WHERE i.alimento_id IS NULL), '[]'::jsonb))
    INTO v_cop FROM toada.itens_refeicao i WHERE i.refeicao_id = p_refeicao;
  DELETE FROM toada.refeicoes WHERE id = p_refeicao;
  RETURN jsonb_build_object('ok', true, 'desfazer', v_cop);
END
$fn$;
COMMENT ON FUNCTION toada.apagar_refeicao(uuid, uuid) IS 'Workflow 30 (POST /refeicao/apagar, C6 "Apagar refeição"): apaga a refeição e os itens, e devolve a cópia para o "Desfazer" (registrada de novo pela /refeicao), com os itens cujo alimento saiu da base em "descartados", pelo nome.';

-- ---------------------------------------------------------------------------------------------------------------
-- 6. A Comida do dia (C)
-- ---------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION toada.comida_do_dia(p_pessoa uuid, p_dia text DEFAULT NULL)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_m     text := toada.pode_gravar_saude(p_pessoa);
  v_dia   date := toada.dia_valido(p_dia);
  v_hoje  date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  v_r     jsonb;
  v_sem   boolean;
  v_metas jsonb;
  v_md    toada.metas_dia;
  v_ref   jsonb;
  v_tot   jsonb;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  IF v_dia IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'dia_invalido'); END IF;
  v_r := toada.restricoes(p_pessoa);
  v_sem := coalesce((v_r ->> 'sem_calorias_a_vista')::boolean, true);
  -- As metas: as de hoje são calculadas (e gravadas) agora; as de outro dia, as que foram gravadas naquele dia.
  IF v_dia = v_hoje THEN
    v_metas := toada.metas_do_dia(p_pessoa);
    v_metas := CASE WHEN (v_metas ->> 'ok')::boolean THEN v_metas -> 'metas' END;
  ELSE
    SELECT * INTO v_md FROM toada.metas_dia WHERE pessoa_id = p_pessoa AND dia = v_dia;
    IF FOUND THEN
      v_metas := jsonb_build_object('calorias', v_md.calorias, 'proteina', v_md.proteina, 'carboidrato', v_md.carboidrato,
                                    'gordura', v_md.gordura, 'agua', v_md.agua, 'refeicoes', v_md.refeicoes);
    END IF;
  END IF;
  IF v_metas IS NOT NULL THEN
    v_metas := jsonb_strip_nulls(jsonb_build_object('calorias', v_metas -> 'calorias', 'proteina', v_metas -> 'proteina',
                 'carboidrato', v_metas -> 'carboidrato', 'gordura', v_metas -> 'gordura', 'agua', v_metas -> 'agua',
                 'refeicoes', v_metas -> 'refeicoes'));
    IF v_sem THEN v_metas := v_metas - 'calorias' - 'carboidrato' - 'gordura'; END IF;
  END IF;

  SELECT coalesce(jsonb_agg(toada.refeicao_vista(r.id, v_sem) ORDER BY r.comida_em, r.criada_em), '[]'::jsonb) INTO v_ref
    FROM toada.refeicoes r WHERE r.pessoa_id = p_pessoa AND r.dia = v_dia;
  SELECT toada.numeros_visiveis(jsonb_build_object(
           'kcal', round(sum(i.kcal)), 'proteina', round(sum(i.proteina)), 'carboidrato', round(sum(i.carboidrato)), 'gordura', round(sum(i.gordura)),
           'faixa', CASE WHEN sum(i.kcal) IS NOT NULL THEN jsonb_build_object(
                      'min', round(sum(i.kcal * (1 - toada.faixa_pct(i.confianca))) / 10) * 10,
                      'max', round(sum(i.kcal * (1 + toada.faixa_pct(i.confianca))) / 10) * 10) END,
           'refeicoes', count(DISTINCT r.id),
           'incompleto', jsonb_strip_nulls(jsonb_build_object('kcal', CASE WHEN bool_or(i.kcal IS NULL) THEN true END,
                           'proteina', CASE WHEN bool_or(i.proteina IS NULL) THEN true END,
                           'carboidrato', CASE WHEN bool_or(i.carboidrato IS NULL) THEN true END,
                           'gordura', CASE WHEN bool_or(i.gordura IS NULL) THEN true END))), v_sem)
    INTO v_tot
    FROM toada.refeicoes r JOIN toada.itens_refeicao i ON i.refeicao_id = r.id
   WHERE r.pessoa_id = p_pessoa AND r.dia = v_dia;

  RETURN jsonb_build_object('ok', true, 'dia', v_dia, 'hoje', v_dia = v_hoje,
    'faixa_etaria', v_r -> 'faixa_etaria', 'sem_calorias_a_vista', v_sem,
    'metas', v_metas, 'total', v_tot, 'refeicoes', v_ref,
    'tipo_sugerido', toada.tipo_pela_hora(now()),
    -- C2 abre na foto só quando ela existe; até lá, em "Buscar alimento" (DEC-182). "Escrever" e "Fotografar a
    -- tabela" também dependem da IA.
    'pode_foto', toada.foto_ligada(),
    'agua', (SELECT jsonb_build_object('ml', coalesce(sum(a.ml), 0)) FROM toada.registros_agua a WHERE a.pessoa_id = p_pessoa AND a.dia = v_dia),
    'sal', toada.sal_do_dia(p_pessoa, v_dia));
END
$fn$;

-- O sal do dia (C7, DEC-064): só os itens com a lupa de sódio, pelo nome e quantas vezes, com o aviso de que o sal de
-- casa não entra. Nunca o número de mg (o Modo profissional fica para a entrega 4). A sugestão de sal não existe ainda
-- (restricoes: sem_sal enquanto a condicoes_saude não é perguntada).
CREATE OR REPLACE FUNCTION toada.sal_do_dia(p_pessoa uuid, p_dia date)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT jsonb_build_object(
    'lupa', coalesce((SELECT jsonb_agg(jsonb_build_object('nome', x.nome, 'vezes', x.n) ORDER BY x.n DESC, x.nome)
                        FROM (SELECT i.nome, count(*) AS n FROM toada.itens_refeicao i JOIN toada.refeicoes r ON r.id = i.refeicao_id
                               WHERE r.pessoa_id = p_pessoa AND r.dia = p_dia AND i.lupa_sodio GROUP BY i.nome) x), '[]'::jsonb),
    'sal_de_casa_fora', true,
    'sugestao_sal', NULL);
$fn$;
COMMENT ON FUNCTION toada.sal_do_dia(uuid, date) IS 'O sal do dia (C7, DEC-064): os itens com a lupa de "alto em sódio", pelo nome e quantas vezes, e o aviso de que o sal de casa não entra. Nunca miligramas fora do Modo profissional; de 14 a 17, a tela explica a lupa sem número.';
COMMENT ON FUNCTION toada.comida_do_dia(uuid, text) IS 'Workflow 30 (POST /comida, a seção Comida): o dia escolhido (hoje por padrão) com as refeições e os itens, o total aproximado com a faixa contra as metas (calorias, proteína, carboidrato e gordura), a água e o sal do dia, a refeição sugerida pela hora e pode_foto (falso até o workflow 31). Sem calorias à vista (14 a 17, gestação, transtorno alimentar), só a proteína e as refeições.';

-- ---------------------------------------------------------------------------------------------------------------
-- 7. Água (C7, workflow 33)
-- ---------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION toada.agua_do_dia(p_pessoa uuid, p_dia text DEFAULT NULL)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_m    text := toada.pode_gravar_saude(p_pessoa);
  v_dia  date := toada.dia_valido(p_dia);
  v_hoje date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  v_r    jsonb;
  v_meta numeric;
  v_x    jsonb;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  IF v_dia IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'dia_invalido'); END IF;
  v_r := toada.restricoes(p_pessoa);
  IF v_dia = v_hoje THEN
    v_x := toada.metas_do_dia(p_pessoa);
    IF (v_x ->> 'ok')::boolean THEN v_meta := (v_x -> 'metas' ->> 'agua')::numeric; END IF;
  ELSE
    SELECT agua INTO v_meta FROM toada.metas_dia WHERE pessoa_id = p_pessoa AND dia = v_dia;
  END IF;
  RETURN jsonb_build_object('ok', true, 'dia', v_dia, 'hoje', v_dia = v_hoje, 'faixa_etaria', v_r -> 'faixa_etaria',
    'ml', (SELECT coalesce(sum(ml), 0) FROM toada.registros_agua WHERE pessoa_id = p_pessoa AND dia = v_dia),
    'meta_l', v_meta,
    -- Com doença renal, a água não tem meta: o motivo e o profissional (DEC-068); o registro continua.
    'sem_meta', CASE WHEN (v_r ->> 'sem_meta_proteina_agua')::boolean THEN 'doenca_renal' END,
    -- A meta de hoje é só a base (o treino e o calor entram depois, DEC-174).
    'meta_partes', CASE WHEN v_meta IS NOT NULL THEN jsonb_build_object('base', v_meta, 'treino', NULL, 'calor', NULL) END,
    'recipiente_ml', coalesce((SELECT recipiente_ml FROM toada.preferencias_comida WHERE pessoa_id = p_pessoa), 250),
    'registros', coalesce((SELECT jsonb_agg(jsonb_build_object('id', a.id, 'ml', a.ml, 'bebido_em', a.bebido_em) ORDER BY a.bebido_em, a.id)
                             FROM toada.registros_agua a WHERE a.pessoa_id = p_pessoa AND a.dia = v_dia), '[]'::jsonb),
    'sal', toada.sal_do_dia(p_pessoa, v_dia));
END
$fn$;
COMMENT ON FUNCTION toada.agua_do_dia(uuid, text) IS 'Workflow 33 (POST /agua/dia, C7): quanto bebeu no dia e a meta (só a base, por enquanto), o recipiente de "+ água", os registros para corrigir e o sal do dia pela lupa. Com doença renal, sem meta (o motivo).';

-- { id_local, ml (vazio: o recipiente_padrao), bebido_em }. O mesmo id_local não duplica.
CREATE OR REPLACE FUNCTION toada.registrar_agua(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_m   text := toada.pode_gravar_saude(p_pessoa);
  v_loc text := p_dados ->> 'id_local';
  v_ml  numeric;
  v_em  timestamptz;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  IF jsonb_typeof(p_dados) IS DISTINCT FROM 'object' OR v_loc IS NULL OR v_loc !~ '^[A-Za-z0-9_-]{8,64}$' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'pedido_invalido');
  END IF;
  v_ml := CASE WHEN jsonb_typeof(p_dados -> 'ml') = 'number' THEN (p_dados ->> 'ml')::numeric
               WHEN p_dados -> 'ml' IS NULL OR jsonb_typeof(p_dados -> 'ml') = 'null'
               THEN coalesce((SELECT recipiente_ml FROM toada.preferencias_comida WHERE pessoa_id = p_pessoa), 250) END;
  IF v_ml IS NULL OR v_ml < 10 OR v_ml > 2000 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'quantidade_invalida'); END IF;
  v_em := toada.quando_valido(p_dados ->> 'bebido_em');
  IF v_em IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'hora_invalida'); END IF;
  -- Uma de cada vez por pessoa, para o teto do dia (100 registros) valer; o mesmo id_local passa (não grava de novo).
  PERFORM 1 FROM toada.pessoas WHERE id = p_pessoa FOR NO KEY UPDATE;
  IF NOT EXISTS (SELECT 1 FROM toada.registros_agua WHERE pessoa_id = p_pessoa AND id_local = v_loc)
     AND (SELECT count(*) FROM toada.registros_agua WHERE pessoa_id = p_pessoa AND dia = (v_em AT TIME ZONE 'America/Sao_Paulo')::date) >= 100 THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'limite_dia');
  END IF;
  INSERT INTO toada.registros_agua (pessoa_id, id_local, dia, bebido_em, ml)
  VALUES (p_pessoa, v_loc, (v_em AT TIME ZONE 'America/Sao_Paulo')::date, v_em, round(v_ml))
  ON CONFLICT (pessoa_id, id_local) DO NOTHING;
  RETURN toada.agua_do_dia(p_pessoa, ((v_em AT TIME ZONE 'America/Sao_Paulo')::date)::text);
END
$fn$;
COMMENT ON FUNCTION toada.registrar_agua(uuid, jsonb) IS 'Workflow 33 (POST /agua, C7 "+ água"): registra a água (o recipiente da pessoa, ou outra quantidade de 10 a 2000 ml) e devolve o dia. O mesmo id_local não duplica. Até 100 registros por dia (limite_dia).';

CREATE OR REPLACE FUNCTION toada.mudar_agua(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_m   text := toada.pode_gravar_saude(p_pessoa);
  v_ml  numeric;
  v_dia date;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  IF jsonb_typeof(p_dados -> 'id') <> 'number' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'registro_invalido'); END IF;
  v_ml := CASE WHEN jsonb_typeof(p_dados -> 'ml') = 'number' THEN (p_dados ->> 'ml')::numeric END;
  IF v_ml IS NULL OR v_ml < 10 OR v_ml > 2000 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'quantidade_invalida'); END IF;
  UPDATE toada.registros_agua SET ml = round(v_ml)
   WHERE id = (p_dados ->> 'id')::numeric::bigint AND pessoa_id = p_pessoa
  RETURNING dia INTO v_dia;
  IF v_dia IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'registro_invalido'); END IF;
  RETURN toada.agua_do_dia(p_pessoa, v_dia::text);
EXCEPTION WHEN numeric_value_out_of_range THEN RETURN jsonb_build_object('ok', false, 'motivo', 'registro_invalido');
END
$fn$;
COMMENT ON FUNCTION toada.mudar_agua(uuid, jsonb) IS 'Workflow 33 (POST /agua/mudar, C7): corrige a quantidade de um registro de água da pessoa.';

CREATE OR REPLACE FUNCTION toada.apagar_agua(p_pessoa uuid, p_id bigint)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_m   text := toada.pode_gravar_saude(p_pessoa);
  v_a   toada.registros_agua;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  DELETE FROM toada.registros_agua WHERE id = p_id AND pessoa_id = p_pessoa RETURNING * INTO v_a;
  IF v_a.id IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'registro_invalido'); END IF;
  RETURN toada.agua_do_dia(p_pessoa, v_a.dia::text)
         || jsonb_build_object('desfazer', jsonb_build_object('ml', v_a.ml, 'bebido_em', v_a.bebido_em));
END
$fn$;
COMMENT ON FUNCTION toada.apagar_agua(uuid, bigint) IS 'Workflow 33 (POST /agua/apagar, C7): apaga um registro de água da pessoa e devolve o dia, com a cópia para o "Desfazer".';

-- ---------------------------------------------------------------------------------------------------------------
-- 8. As preferências (V4: restrições, escolhas, o que não gosta, o recipiente da água)
-- ---------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION toada.ver_preferencias_comida(p_pessoa uuid)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_m text := toada.pode_gravar_saude(p_pessoa);
  v_p toada.preferencias_comida;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  SELECT * INTO v_p FROM toada.preferencias_comida WHERE pessoa_id = p_pessoa;
  RETURN jsonb_build_object('ok', true, 'restricoes', to_jsonb(coalesce(v_p.restricoes, '{}')),
    'escolhas_alimentares', to_jsonb(coalesce(v_p.escolhas_alimentares, '{}')), 'nao_gosta', to_jsonb(coalesce(v_p.nao_gosta, '{}')),
    'recipiente_ml', v_p.recipiente_ml, 'recipiente_padrao_ml', 250, 'atualizado_em', v_p.atualizado_em);
END
$fn$;
COMMENT ON FUNCTION toada.ver_preferencias_comida(uuid) IS 'Workflow 30 (POST /comida/preferencias, V4): as restrições, as escolhas alimentares, o que não gosta e o recipiente da água.';

-- Uma lista de textos curtos: sem repetir, sem vazio, até p_max itens de até 60 letras. NULL quando não é lista.
CREATE OR REPLACE FUNCTION toada.lista_curta(p_lista jsonb, p_max integer)
RETURNS text[]
LANGUAGE plpgsql IMMUTABLE
SET search_path = toada, public
AS $fn$
DECLARE v text[];
BEGIN
  IF p_lista IS NULL OR jsonb_typeof(p_lista) = 'null' THEN RETURN '{}'; END IF;
  IF jsonb_typeof(p_lista) <> 'array' THEN RETURN NULL; END IF;
  IF EXISTS (SELECT 1 FROM jsonb_array_elements(p_lista) e WHERE jsonb_typeof(e) <> 'string') THEN RETURN NULL; END IF;
  SELECT coalesce(array_agg(t ORDER BY primeiro), '{}') INTO v
    FROM (SELECT left(btrim(regexp_replace(e, '\s+', ' ', 'g')), 60) AS t, min(o) AS primeiro
            FROM jsonb_array_elements_text(p_lista) WITH ORDINALITY x (e, o)
           WHERE btrim(e) <> '' GROUP BY 1) y;
  IF cardinality(v) > p_max THEN RETURN NULL; END IF;
  RETURN v;
END
$fn$;
COMMENT ON FUNCTION toada.lista_curta(jsonb, integer) IS 'Uma lista de textos do app (restrições, o que não gosta): sem repetir nem vazio, cada um com até 60 letras; vazio se passar de p_max.';

-- { restricoes, escolhas_alimentares, nao_gosta, recipiente_ml }: a parte que vier é trocada; a que não vier fica.
CREATE OR REPLACE FUNCTION toada.salvar_preferencias_comida(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_m   text := toada.pode_gravar_saude(p_pessoa);
  v_p   toada.preferencias_comida;
  v_res text[];
  v_esc text[];
  v_nao text[];
  v_rec numeric;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  IF jsonb_typeof(p_dados) IS DISTINCT FROM 'object' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'pedido_invalido'); END IF;
  SELECT * INTO v_p FROM toada.preferencias_comida WHERE pessoa_id = p_pessoa FOR UPDATE;
  v_res := CASE WHEN p_dados ? 'restricoes' THEN toada.lista_curta(p_dados -> 'restricoes', 20) ELSE coalesce(v_p.restricoes, '{}') END;
  v_nao := CASE WHEN p_dados ? 'nao_gosta' THEN toada.lista_curta(p_dados -> 'nao_gosta', 30) ELSE coalesce(v_p.nao_gosta, '{}') END;
  v_esc := CASE WHEN p_dados ? 'escolhas_alimentares' THEN toada.lista_curta(p_dados -> 'escolhas_alimentares', 4) ELSE coalesce(v_p.escolhas_alimentares, '{}') END;
  IF v_res IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'restricoes_invalidas'); END IF;
  IF v_nao IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'nao_gosta_invalido'); END IF;
  IF v_esc IS NULL OR NOT v_esc <@ ARRAY['vegetariano', 'vegano', 'sem_carne_vermelha', 'religiao'] THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'escolhas_invalidas');
  END IF;
  IF p_dados ? 'recipiente_ml' AND jsonb_typeof(p_dados -> 'recipiente_ml') <> 'null' THEN
    v_rec := CASE WHEN jsonb_typeof(p_dados -> 'recipiente_ml') = 'number' THEN (p_dados ->> 'recipiente_ml')::numeric END;
    IF v_rec IS NULL OR v_rec < 50 OR v_rec > 2000 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'recipiente_invalido'); END IF;
  ELSIF p_dados ? 'recipiente_ml' THEN v_rec := NULL;
  ELSE v_rec := v_p.recipiente_ml;
  END IF;
  -- A correção da pessoa (o gatilho guarda o antes no historico_perfil, parte comida).
  PERFORM set_config('toada.origem', 'correcao', true);
  INSERT INTO toada.preferencias_comida (pessoa_id, restricoes, escolhas_alimentares, nao_gosta, recipiente_ml)
  VALUES (p_pessoa, v_res, v_esc, v_nao, round(v_rec))
  ON CONFLICT (pessoa_id) DO UPDATE SET restricoes = EXCLUDED.restricoes, escolhas_alimentares = EXCLUDED.escolhas_alimentares,
    nao_gosta = EXCLUDED.nao_gosta, recipiente_ml = EXCLUDED.recipiente_ml, atualizado_em = now()
  WHERE (toada.preferencias_comida.restricoes, toada.preferencias_comida.escolhas_alimentares, toada.preferencias_comida.nao_gosta,
         toada.preferencias_comida.recipiente_ml) IS DISTINCT FROM (EXCLUDED.restricoes, EXCLUDED.escolhas_alimentares, EXCLUDED.nao_gosta, EXCLUDED.recipiente_ml);
  PERFORM set_config('toada.origem', '', true);
  RETURN toada.ver_preferencias_comida(p_pessoa);
END
$fn$;
COMMENT ON FUNCTION toada.salvar_preferencias_comida(uuid, jsonb) IS 'Workflow 30 (POST /comida/preferencias/salvar, V4 "Salvar"): grava as restrições, as escolhas alimentares, o que não gosta e o recipiente da água; o que mudou fica no historico_perfil (parte comida).';

-- ---------------------------------------------------------------------------------------------------------------
-- 9. As metas do dia com o carboidrato e a gordura (a do sql/021, com as macros no fim; o resto fica igual)
-- ---------------------------------------------------------------------------------------------------------------
-- necessidades.md, seção 6: gordura no padrão de 25% das calorias, nunca abaixo do maior entre 20% das calorias e
-- 0,5 g/kg (o 25% já passa dos 20%; o 0,5 g/kg está sem fonte, Q-233); carboidrato é o resto, nunca negativo. Sai da
-- meta final (a escolhida pela pessoa, dentro dos limites). Sem meta de calorias à vista, nenhuma das duas; sem meta
-- de proteína (doença renal), sem carboidrato (o resto não se conta sem a proteína; o mais protetivo, DEC-182).
CREATE OR REPLACE FUNCTION toada.macros_do_dia(p_calorias numeric, p_proteina numeric, p_peso numeric)
RETURNS jsonb
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE WHEN p_calorias IS NULL THEN jsonb_build_object('carboidrato', NULL, 'gordura', NULL)
    ELSE (SELECT jsonb_build_object(
            'gordura', floor(g + 0.5)::integer,
            'carboidrato', CASE WHEN p_proteina IS NOT NULL THEN greatest(0, floor((p_calorias - 4 * p_proteina - 9 * floor(g + 0.5)) / 4 + 0.5))::integer END,
            'gordura_regra', CASE WHEN p_peso IS NOT NULL AND 0.5 * p_peso > 0.25 * p_calorias / 9 THEN 'g_kg' ELSE 'pct' END)
            FROM (SELECT greatest(0.25 * p_calorias / 9, coalesce(0.5 * p_peso, 0)) AS g) x) END;
$fn$;
COMMENT ON FUNCTION toada.macros_do_dia(numeric, numeric, numeric) IS 'O carboidrato e a gordura do dia (necessidades.md, seção 6): gordura de 25% das calorias, nunca abaixo de 0,5 g/kg; carboidrato é o resto depois da proteína e da gordura, nunca negativo. Sem calorias, nenhuma; sem proteína, sem carboidrato.';

CREATE OR REPLACE FUNCTION toada.metas_do_dia(p_pessoa uuid)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_dia   date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  v_calc  jsonb;
  v_prot  jsonb;
  v_ant   toada.metas_dia;
  v_tem   boolean;
  v_e     record;
  v_lim   jsonb;
  v_val   numeric;
  v_esc   jsonb := '{}'::jsonb;
  v_cort  jsonb := '{}'::jsonb;
  k       text;
  v_novo  numeric;
  v_velho numeric;
  v_mac   jsonb;
  v_sem   boolean;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM toada.pessoas WHERE id = p_pessoa AND estado = 'ativa') THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sem_conta');
  END IF;
  IF NOT toada.saude_consentida(p_pessoa) THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_consentimento'); END IF;
  -- Uma de cada vez por pessoa: o histórico nunca duplica.
  PERFORM 1 FROM toada.pessoas WHERE id = p_pessoa FOR NO KEY UPDATE;
  v_calc := toada.calcular_metas(p_pessoa);
  IF v_calc IS NULL OR NOT EXISTS (SELECT 1 FROM toada.objetivos WHERE pessoa_id = p_pessoa) THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sem_perfil');
  END IF;
  v_prot := toada.protocolo_da_meta((v_calc -> 'restricoes' ->> 'faixa_etaria') = '14-17');

  -- A meta escolhida vale no lugar da calculada, cortada pelos limites de hoje. O corte vale só no dia: a escolha da
  -- pessoa fica como ela escolheu e volta quando o limite deixa (o peso subiu de novo).
  FOR v_e IN SELECT * FROM toada.metas_escolhidas WHERE pessoa_id = p_pessoa LOOP
    v_lim := toada.limites_meta(v_calc, v_e.meta);
    IF NOT (v_lim ->> 'pode')::boolean OR v_calc ->> v_e.meta IS NULL THEN CONTINUE; END IF;
    v_val := least(greatest(v_e.valor, (v_lim ->> 'min')::numeric), (v_lim ->> 'max')::numeric);
    IF v_e.meta = 'agua' THEN v_val := round(v_val, 1); ELSE v_val := round(v_val); END IF;
    v_esc := v_esc || jsonb_build_object(v_e.meta, true);
    IF v_val <> v_e.valor THEN
      v_cort := v_cort || jsonb_build_object(v_e.meta, CASE WHEN v_val > v_e.valor THEN v_lim ->> 'regra_min' ELSE v_lim ->> 'regra_max' END);
    END IF;
    v_calc := jsonb_set(v_calc, ARRAY[v_e.meta], to_jsonb(v_val));
  END LOOP;
  -- O carboidrato e a gordura, da meta final de calorias e de proteína (sql/026).
  -- Sem calorias à vista (14 a 17, gestação, transtorno alimentar), as duas não existem para a pessoa: nem a chave sai
  -- (DEC-063, como o gasto e as calorias no /hoje do sql/025).
  v_sem := coalesce((v_calc -> 'restricoes' ->> 'sem_calorias_a_vista')::boolean, true);
  v_calc := jsonb_set(v_calc, '{conta}', (v_calc -> 'conta') || jsonb_build_object('escolhidas', v_esc, 'limitadas', v_cort));
  IF NOT v_sem THEN
    v_mac := toada.macros_do_dia((v_calc ->> 'calorias')::numeric, (v_calc ->> 'proteina')::numeric, (v_calc -> 'conta' ->> 'peso_kg')::numeric);
    v_calc := v_calc || jsonb_build_object('carboidrato', v_mac -> 'carboidrato', 'gordura', v_mac -> 'gordura');
    IF v_mac ->> 'gordura' IS NOT NULL THEN
      v_calc := jsonb_set(v_calc, '{conta,macros}', jsonb_build_object('gordura_pct_calorias', 25, 'gordura_min_g_kg', 0.5,
                                                                         'gordura_regra', v_mac -> 'gordura_regra'));
    END IF;
  END IF;

  -- O histórico do sistema: só quando o número muda de um cálculo para o outro (o primeiro não é mudança). A meta que
  -- a pessoa acabou de mudar ou de voltar ao cálculo (uma linha do histórico mais nova que o último cálculo) não entra
  -- de novo; a escolhida que um limite cortou entra como "limitada". O carboidrato e a gordura não entram: seguem as
  -- calorias e a proteína, que já entram.
  SELECT * INTO v_ant FROM toada.metas_dia WHERE pessoa_id = p_pessoa ORDER BY dia DESC LIMIT 1;
  v_tem := FOUND;
  IF v_tem THEN
    FOREACH k IN ARRAY ARRAY['gasto', 'calorias', 'proteina', 'agua', 'refeicoes'] LOOP
      IF EXISTS (SELECT 1 FROM toada.historico_metas h WHERE h.pessoa_id = p_pessoa AND h.meta = k AND h.em > v_ant.calculado_em) THEN
        CONTINUE;
      END IF;
      v_novo := (v_calc ->> k)::numeric;
      v_velho := CASE k WHEN 'gasto' THEN v_ant.gasto WHEN 'calorias' THEN v_ant.calorias WHEN 'proteina' THEN v_ant.proteina
                        WHEN 'agua' THEN v_ant.agua ELSE v_ant.refeicoes END;
      IF v_novo IS DISTINCT FROM v_velho THEN
        INSERT INTO toada.historico_metas (pessoa_id, meta, antes, depois, quem, motivo, protocolo_usado)
        VALUES (p_pessoa, k, v_velho, v_novo, 'sistema', CASE WHEN v_cort ? k THEN 'limitada' ELSE 'recalculada' END,
                coalesce(v_prot -> k, v_prot -> 'calorias'));
      END IF;
    END LOOP;
  END IF;

  INSERT INTO toada.metas_dia (pessoa_id, dia, gasto, repouso, calorias, proteina, carboidrato, gordura, agua, refeicoes, conta, protocolo_usado, calculado_em)
  VALUES (p_pessoa, v_dia, (v_calc ->> 'gasto')::integer, (v_calc ->> 'repouso')::integer, (v_calc ->> 'calorias')::integer,
          (v_calc ->> 'proteina')::integer, (v_calc ->> 'carboidrato')::integer, (v_calc ->> 'gordura')::integer,
          (v_calc ->> 'agua')::numeric, (v_calc ->> 'refeicoes')::smallint, v_calc -> 'conta', v_prot, clock_timestamp())
  ON CONFLICT (pessoa_id, dia) DO UPDATE SET gasto = EXCLUDED.gasto, repouso = EXCLUDED.repouso, calorias = EXCLUDED.calorias,
    proteina = EXCLUDED.proteina, carboidrato = EXCLUDED.carboidrato, gordura = EXCLUDED.gordura, agua = EXCLUDED.agua,
    refeicoes = EXCLUDED.refeicoes, conta = EXCLUDED.conta, protocolo_usado = EXCLUDED.protocolo_usado, calculado_em = EXCLUDED.calculado_em;

  RETURN jsonb_build_object('ok', true, 'dia', v_dia,
    'metas', jsonb_build_object('gasto', v_calc -> 'gasto', 'calorias', v_calc -> 'calorias', 'proteina', v_calc -> 'proteina',
                                'agua', v_calc -> 'agua', 'refeicoes', v_calc -> 'refeicoes')
               || CASE WHEN v_sem THEN '{}'::jsonb
                       ELSE jsonb_build_object('carboidrato', v_calc -> 'carboidrato', 'gordura', v_calc -> 'gordura') END,
    'escolhidas', v_esc, 'limitadas', v_cort,
    'sem_meta', jsonb_build_object('calorias_a_vista', (v_calc -> 'restricoes' ->> 'sem_calorias_a_vista')::boolean,
                                   'proteina_agua', (v_calc -> 'restricoes' ->> 'sem_meta_proteina_agua')::boolean,
                                   'gestacao', (v_calc -> 'restricoes' ->> 'gestacao')::boolean),
    'faixa_etaria', v_calc -> 'restricoes' -> 'faixa_etaria',
    'ultimas', (SELECT coalesce(jsonb_object_agg(h.meta, jsonb_build_object('em', h.em, 'antes', h.antes, 'depois', h.depois, 'quem', h.quem, 'motivo', h.motivo)), '{}'::jsonb)
                  FROM (SELECT DISTINCT ON (meta) * FROM toada.historico_metas WHERE pessoa_id = p_pessoa ORDER BY meta, em DESC, id DESC) h
                 -- De 14 a 17, na gestação e com transtorno alimentar, nem a mudança do gasto e das calorias aparece.
                 WHERE NOT ((v_calc -> 'restricoes' ->> 'sem_calorias_a_vista')::boolean AND h.meta IN ('gasto', 'calorias'))));
END
$fn$;
COMMENT ON FUNCTION toada.metas_do_dia(uuid) IS 'Workflow 34 (POST /metas, C8 e o Hoje) e workflows 30 e 33: as metas de hoje, com a escolhida pela pessoa no lugar da calculada (dentro dos limites de hoje), o carboidrato e a gordura que saem delas (sql/026) e a última mudança de cada uma. Grava o dia e, quando um número muda, o historico_metas. Sem o consentimento de saúde, não calcula (DEC-135).';

-- O PQ do sql/022 com o carboidrato e a gordura (recusados sem calorias à vista, como as calorias).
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
  IF p_numero IS NULL OR p_numero NOT IN ('gasto', 'calorias', 'proteina', 'carboidrato', 'gordura', 'agua', 'refeicoes') THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'numero_invalido');
  END IF;
  IF NOT toada.saude_consentida(p_pessoa) THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_consentimento'); END IF;
  SELECT * INTO v_d FROM toada.metas_dia WHERE pessoa_id = p_pessoa ORDER BY dia DESC LIMIT 1;
  IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_metas'); END IF;
  v_r := toada.restricoes(p_pessoa);
  -- De 14 a 17, na gestação e com transtorno alimentar, o gasto, as calorias e o que sai delas não aparecem (DEC-063).
  IF p_numero IN ('gasto', 'calorias', 'carboidrato', 'gordura') AND (v_r ->> 'sem_calorias_a_vista')::boolean THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sem_calorias_a_vista');
  END IF;
  v_valor := CASE p_numero WHEN 'gasto' THEN v_d.gasto WHEN 'calorias' THEN v_d.calorias WHEN 'proteina' THEN v_d.proteina
                           WHEN 'carboidrato' THEN v_d.carboidrato WHEN 'gordura' THEN v_d.gordura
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
    -- O carboidrato e a gordura saem das calorias e da proteína do dia: a tela mostra de onde.
    'calorias', CASE WHEN p_numero IN ('carboidrato', 'gordura') THEN v_d.calorias END,
    'proteina', CASE WHEN p_numero = 'carboidrato' THEN v_d.proteina END,
    'gordura', CASE WHEN p_numero = 'carboidrato' THEN v_d.gordura END,
    'regra', coalesce(v_d.protocolo_usado -> p_numero, v_d.protocolo_usado -> 'calorias', '{"regra": "fixa"}'::jsonb),
    'escolhida', coalesce((v_d.conta -> 'escolhidas' ->> p_numero)::boolean, false),
    'limitada', v_d.conta -> 'limitadas' -> p_numero,
    'ultima_mudanca', (SELECT jsonb_build_object('em', h.em, 'antes', h.antes, 'depois', h.depois, 'quem', h.quem, 'motivo', h.motivo)
                         FROM toada.historico_metas h WHERE h.pessoa_id = p_pessoa AND h.meta = p_numero ORDER BY h.em DESC, h.id DESC LIMIT 1));
END
$fn$;
COMMENT ON FUNCTION toada.por_que(uuid, text) IS 'Workflow 34 (POST /metas/por-que, PQ): de um número do dia (gasto, calorias, proteína, carboidrato, gordura, água ou refeições), a conta com os dados e as datas, a regra (o protocolo com a versão, ou a fixa), se a pessoa escolheu, se um limite cortou e a última mudança. De 14 a 17, na gestação e com transtorno alimentar, recusa o gasto, as calorias, o carboidrato e a gordura; de 14 a 17, com transtorno alimentar e com um alerta que esconde as calorias, a conta não traz déficit (sql/022, sql/026).';

-- ---------------------------------------------------------------------------------------------------------------
-- 10. Os meus dados, o apagar e a limpeza com a comida (as do sql/024 e do sql/014, mais a comida; o resto igual)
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
COMMENT ON FUNCTION toada.meus_dados(uuid) IS 'Workflow 13: tudo o que o Toada guarda da pessoa (conta, perfil com o histórico, consentimentos com o histórico, o vínculo com o responsável e a autorização que ele aceitou, o tempo de uso por aparelho, as metas com o histórico, as medidas, as lesões, o histórico de peso, os alertas de segurança, os textos fixos de uma vez já vistos, a comida e a água e os aparelhos), para baixar. Sem hash de token nem de código. Cada grupo acrescenta as suas tabelas (DEC-135, DEC-137, DEC-140, DEC-145, DEC-174, DEC-175, DEC-180, DEC-182).';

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
  IF p_o_que IS NULL OR p_o_que NOT IN ('saude', 'pesagens', 'corpo', 'objetivos', 'metas', 'comida', 'tudo') THEN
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
    -- Os textos de uma vez já vistos (o da gestação diz que a pessoa contou da gestação; sql/024).
    DELETE FROM toada.textos_mostrados WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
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
  -- A comida e a água (sql/026): as refeições (os itens vão junto), os registros de água e as preferências de V4.
  IF p_o_que IN ('comida', 'tudo') THEN
    DELETE FROM toada.refeicoes WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
    DELETE FROM toada.registros_agua WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
    DELETE FROM toada.preferencias_comida WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT; v_n := v_n + v_k;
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
COMMENT ON FUNCTION toada.apagar_perfil(uuid, text) IS 'Workflow 11: apaga, a pedido da pessoa, a saúde, as pesagens, o corpo, os objetivos (com as experiências), as metas (com as escolhidas e o histórico), a comida (as refeições, a água e as preferências de V4, sql/026) ou tudo isso, sempre com o histórico da parte. A saúde leva também as lesões, o histórico de peso, os textos de uma vez já vistos (sql/024) e os alertas que já saíram (o que vale fica até sair, contado em alertas_mantidos); o corpo leva as medidas. Qualquer parte leva junto as metas do dia e o histórico delas (contas feitas com ela). A conta continua; a exclusão da conta inteira é o workflow 14.';

-- A limpeza diária (workflow 02): a do sql/014, mais os códigos sem produto depois de 7 dias.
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
  v_barras   integer;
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

  -- Os códigos de barras sem produto, 7 dias depois da última leitura (sql/026, workflow 32 do PR 21b).
  DELETE FROM toada.codigos_sem_produto WHERE ultimo_em < now() - interval '7 days';
  GET DIAGNOSTICS v_barras = ROW_COUNT;

  PERFORM toada.marcar_rodada(2::smallint);
  RETURN jsonb_build_object('apagados', jsonb_build_object('codigos', v_codigos, 'sessoes', v_sessoes, 'contas', v_contas, 'responsaveis', v_resp,
                                                           'tentativas_ip', v_ip, 'sem_responsavel', v_90, 'tempo_uso', v_tempo,
                                                           'administrador', v_admin, 'pedidos_acesso', v_acesso, 'codigos_sem_produto', v_barras),
                            'vinculos_aos_18', v_18);
END
$fn$;
COMMENT ON FUNCTION toada.limpeza_diaria() IS 'Workflow 02: a limpeza diária. Códigos de entrada depois de 1 dia, sessões encerradas ou vencidas depois de 30 dias, as contas excluídas depois dos 7 dias, o vínculo de quem fez 18 (DEC-137), as contas 90 dias sem responsável (DEC-140), o responsável sem vínculo vivo (DEC-030, DEC-125), o tempo de uso depois de 14 dias (DEC-145), as tentativas por rede depois de 24 horas (DEC-129), o que é do administrador (DEC-147), os pedidos de acesso vencidos (DEC-150) e os códigos de barras sem produto depois de 7 dias (DEC-182). Devolve só contagens.';

-- ---------------------------------------------------------------------------------------------------------------
-- 11. Ninguém de fora: o app só chega ao banco pelo n8n (DEC-098)
-- ---------------------------------------------------------------------------------------------------------------
REVOKE ALL ON TABLE toada.alimentos, toada.medidas_caseiras, toada.codigos_sem_produto, toada.refeicoes, toada.itens_refeicao,
  toada.registros_agua, toada.preferencias_comida FROM PUBLIC;
REVOKE ALL ON FUNCTION toada.foto_ligada(), toada.faixa_pct(text), toada.tipo_pela_hora(timestamptz),
  toada.item_calculado(bigint, text, numeric), toada.numeros_visiveis(jsonb, boolean), toada.refeicao_vista(uuid, boolean),
  toada.itens_do_pedido(jsonb), toada.gravar_itens(uuid, uuid, jsonb), toada.quando_valido(text), toada.dia_valido(text),
  toada.buscar_alimentos(uuid, text, integer), toada.refeicoes_recentes(uuid), toada.registrar_refeicao(uuid, jsonb),
  toada.ver_refeicao(uuid, uuid), toada.mudar_refeicao(uuid, jsonb), toada.apagar_refeicao(uuid, uuid),
  toada.comida_do_dia(uuid, text), toada.sal_do_dia(uuid, date), toada.agua_do_dia(uuid, text), toada.registrar_agua(uuid, jsonb),
  toada.mudar_agua(uuid, jsonb), toada.apagar_agua(uuid, bigint), toada.ver_preferencias_comida(uuid), toada.lista_curta(jsonb, integer),
  toada.salvar_preferencias_comida(uuid, jsonb), toada.macros_do_dia(numeric, numeric, numeric), toada.metas_do_dia(uuid),
  toada.por_que(uuid, text), toada.meus_dados(uuid), toada.apagar_perfil(uuid, text), toada.limpeza_diaria() FROM PUBLIC;
