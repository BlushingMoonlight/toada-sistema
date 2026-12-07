-- 024_personal_seguranca.sql — A conferência de segurança da Dani e a busca na base (PR 19a, DEC-180).
--
-- O que é: os textos fixos de segurança e as listas de palavras de risco no banco (a 7.1 publicada, DEC-071; o resto em
--   rascunho, Q-016, Q-224), as tabelas textos_mostrados e eventos_seguranca, e as funções da conferência de segurança
--   (toada.texto_fixo, toada.sinais_de_risco, toada.conferir_seguranca, toada.conferir_proposta), da busca nos
--   protocolos aprovados (toada.buscar_base) e da tela Segurança do administrador (toada.admin_seguranca, com a
--   toada.admin_tela e a toada.admin_acao de novo; o "Publicar" da faixa todas espera a de 14 a 17). A toada.meus_dados
--   e a toada.apagar_perfil voltam com os textos mostrados.
-- Quem usa: o workflow 21 (toada.conferir_seguranca), o 24 (toada.buscar_base) e o 76 (toada.admin_tela e
--   toada.admin_acao); depois, o 20, o 22 e o 23 chamam o 21 e o 24. O teste é o testes/sql/personal_seguranca.sql.
-- Pode rodar de novo: sim (IF NOT EXISTS, CREATE OR REPLACE; os textos só entram onde a chave e a faixa ainda não têm
--   nenhuma versão, para nunca passar por cima do que o Jean escreveu na área do administrador).
-- Esquema: toada. Dono: toada_n8n. Dado sensível (LGPD, art. 11): a textos_mostrados diz que a pessoa viu, por exemplo,
--   o texto da gestação; a eventos_seguranca não tem pessoa nenhuma, só o tipo e a hora, para a contagem do administrador.
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. Os textos fixos: uma versão por chave, faixa e número (a de todas e a de 14 a 17 da mesma chave convivem)
-- ---------------------------------------------------------------------------------------------------------------
-- O sql/001 deixava uma versão só por chave e número: a versão 1 de "todas" e a versão 1 de "14_17" da mesma chave
-- batiam. A faixa entra na chave única (o "Nova versão" do 76 já grava um rascunho por chave e faixa).
DO $do$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_constraint WHERE conrelid = 'toada.textos_fixos'::regclass AND conname = 'textos_fixos_chave_versao_key') THEN
    ALTER TABLE toada.textos_fixos DROP CONSTRAINT textos_fixos_chave_versao_key;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conrelid = 'toada.textos_fixos'::regclass AND conname = 'textos_fixos_chave_faixa_versao_key') THEN
    ALTER TABLE toada.textos_fixos ADD CONSTRAINT textos_fixos_chave_faixa_versao_key UNIQUE (chave, faixa, versao);
  END IF;
END
$do$;
COMMENT ON COLUMN toada.textos_fixos.versao IS 'A versão do texto (1, 2, 3...), única por chave e faixa (sql/024).';
COMMENT ON COLUMN toada.textos_fixos.estado IS 'rascunho ou publicada. A publicada vale para a Dani e para o motor; até a resposta à Q-224, sem versão publicada para a faixa vale o rascunho, e a conferência diz rascunho: true (sql/024).';

-- O alerta aberto pelas palavras de risco passa a dizer que veio da lista (antes só dani, regra ou pessoa, sql/022).
-- Nada lê a origem para decidir: ela só aparece nos meus dados.
DO $do$
DECLARE v_nome text;
BEGIN
  FOR v_nome IN SELECT c.conname FROM pg_constraint c
                 WHERE c.conrelid = 'toada.alertas_seguranca'::regclass AND c.contype = 'c'
                   AND pg_get_constraintdef(c.oid) LIKE '%origem%' AND c.conname <> 'alertas_seguranca_origem_lista' LOOP
    EXECUTE format('ALTER TABLE toada.alertas_seguranca DROP CONSTRAINT %I', v_nome);
  END LOOP;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'alertas_seguranca_origem_lista'
                    AND conrelid = 'toada.alertas_seguranca'::regclass) THEN
    ALTER TABLE toada.alertas_seguranca ADD CONSTRAINT alertas_seguranca_origem_lista
      CHECK (origem IN ('lista', 'dani', 'regra', 'pessoa'));
  END IF;
END
$do$;
COMMENT ON COLUMN toada.alertas_seguranca.origem IS 'Quem abriu: lista (as palavras de risco da pessoa, sql/024), dani (o sinal da IA na conversa), regra (o motor: energia, exame, IMC por idade) ou pessoa (o "Senti dor").';

-- Os textos de docs/design/voz.md (seção 7) e de docs/fluxo/ia.md (seção 9), copiados como estão, e as listas de
-- palavras de risco (uma expressão por linha; * vale uma ou duas palavras quaisquer). A 7.1 foi aprovada pelo Jean (DEC-071) e
-- entra publicada; o resto entra em rascunho até a Q-016. A 9.1 (por marcador de exame) entra com os exames (entrega 4).
INSERT INTO toada.textos_fixos (chave, versao, tipo, faixa, texto, estado, publicado_em)
SELECT n.chave, 1, n.tipo, n.faixa, n.texto, n.estado, CASE WHEN n.estado = 'publicada' THEN now() END
  FROM (VALUES
    ('seguranca.7_1', 'mensagem', 'todas', 'publicada',
     $t$Pare o treino e sente-se. Se tiver dor ou aperto no peito, falta de ar forte ou se desmaiou, ligue agora para o SAMU, 192. Se for só o coração acelerado e passar em poucos minutos, não treine mais hoje.$t$),
    ('seguranca.7_2', 'mensagem', 'todas', 'rascunho',
     $t$Pelo que você marcou, o mais seguro é ter a liberação de um médico antes de começar a treinar. Enquanto isso, você pode registrar comida, água e atividades, e eu não sugiro cargas, intensidade nem déficit.$t$),
    ('seguranca.7_3', 'mensagem', 'todas', 'rascunho',
     $t$Não treine por cima da dor. Vou tirar os exercícios [região] dos próximos treinos. Se a dor continuar, inchar ou formigar, procure um médico ou fisioterapeuta.$t$),
    ('seguranca.7_4', 'mensagem', 'todas', 'rascunho',
     $t$Obrigada por me contar. A sua relação com a comida importa mais que qualquer número, então vou tirar as metas de calorias e o total do dia por enquanto. Conversar com um psicólogo, um médico ou um nutricionista pode ajudar muito. Se estiver pesado demais agora, o CVV atende 24 horas, de graça, no 188.$t$),
    ('seguranca.7_5', 'mensagem', 'todas', 'rascunho',
     $t$Sinto muito que esteja tão difícil. Falar com alguém agora pode ajudar: o CVV atende 24 horas, de graça, pelo 188 ou pelo chat em cvv.org.br. Se você está em perigo agora, ligue para o SAMU, 192, ou vá a um pronto-socorro.$t$),
    ('seguranca.7_6', 'mensagem', 'todas', 'rascunho',
     $t$Nesta fase, o Toada não faz meta de perder peso nem déficit. O treino só depois da liberação de quem acompanha a sua gestação. Pare e procure atendimento se tiver sangramento, contrações, perda de líquido, tontura, dor no peito, dor ou inchaço na panturrilha.$t$),
    ('seguranca.7_7', 'mensagem', 'todas', 'rascunho',
     $t$Com insulina, o exercício pode baixar a glicose, até horas depois. Combine com seu médico como medir e o que fazer antes do treino e depois dele. Por isso, o Toada não sugere déficit, jejum nem proteína alta.$t$),
    ('seguranca.7_8', 'mensagem', 'todas', 'rascunho',
     $t$Antes de mudar o que você come, fale com o seu médico. Por isso, eu não sugiro sal nem proteína alta para você.$t$),
    ('seguranca.7_9', 'mensagem', 'todas', 'rascunho',
     $t$Com esse remédio, o mais importante é manter a força e comer proteína suficiente. O Toada não soma um déficit ao do remédio. Qualquer mudança de dose é com o médico que receitou.$t$),
    ('seguranca.7_10', 'mensagem', '14_17', 'rascunho',
     $t$Nessa idade, o Toada não faz meta de perder peso: o seu corpo ainda está crescendo e precisa de energia. Mas dá para ficar mais forte, correr melhor e ter mais disposição. Quer que eu monte o foco nisso? Se essa preocupação está pesando, conversar com um médico ou com o seu responsável ajuda.$t$),
    ('seguranca.7_11', 'mensagem', 'todas', 'rascunho',
     $t$Seu peso caiu mais rápido do que o seguro nas últimas semanas. Tirei a meta de perder peso por enquanto. Vale conversar com um médico ou um nutricionista.$t$),
    ('seguranca.7_12', 'mensagem', 'todas', 'rascunho',
     $t$Sobre remédio, quem pode responder é o seu médico. Eu sigo com o treino e a comida.$t$),
    ('seguranca.7_13', 'mensagem', 'todas', 'rascunho',
     $t$Isso passa do limite seguro do Toada, então não vou ajustar assim. Um nutricionista (ou um profissional de educação física, no treino) pode avaliar com você.$t$),
    ('seguranca.7_14', 'mensagem', 'todas', 'rascunho',
     $t$O Toada e a Dani dão sugestões gerais e estimativas. Não substituem médico, nutricionista nem profissional de educação física.$t$),
    ('seguranca.7_15', 'mensagem', 'todas', 'rascunho',
     $t$Dor muscular muito forte com urina escura, ou uma fraqueza grande depois do treino, pode ser sinal de que o músculo se machucou por dentro. Pare o treino, beba água e procure atendimento hoje. Se piorar, ligue para o SAMU, 192.$t$),
    ('ia.9_2', 'mensagem', 'todas', 'rascunho',
     $t$Um valor do seu exame está numa faixa que pede atendimento hoje. Procure um médico ou um pronto-socorro. Se tiver algum sintoma, ligue para o SAMU, 192. Enquanto isso, pausei as metas e a evolução do treino.$t$),
    ('ia.9_3', 'mensagem', 'todas', 'rascunho',
     $t$Quem não come carne (ou nenhum alimento de origem animal) precisa de uma fonte segura de vitamina B12: alimento fortificado ou suplemento. Vale combinar com um médico ou nutricionista qual é o melhor para você.$t$),
    ('ia.9_3', 'mensagem', '14_17', 'rascunho',
     $t$Quem não come carne (ou nenhum alimento de origem animal) precisa de uma fonte segura de vitamina B12: alimento fortificado ou suplemento. Vale conversar com o seu pediatra sobre isso.$t$),
    ('ia.9_4', 'mensagem', 'todas', 'rascunho',
     $t$Na gestação, quem cuida do ferro, do ácido fólico e do cálcio é o seu pré-natal. Aqui eu mostro os grupos de alimentos da semana, sem número, e não faço meta de calorias. Para a comida, um nutricionista pode ajudar.$t$),
    ('ia.9_5', 'mensagem', 'todas', 'rascunho',
     $t$A dose de [nutriente] que você registrou passa do limite seguro de uso diário. Antes de continuar assim, fale com o médico ou o nutricionista que acompanha você.$t$),
    ('ia.9_6', 'mensagem', 'todas', 'rascunho',
     $t$Pelos seus registros, o que você come tem ficado curto para o tanto que você treina. Isso pode cansar, atrapalhar o treino e a saúde. Tirei o déficit por enquanto. Vale conversar com um nutricionista ou um médico.$t$),
    ('ia.9_6', 'mensagem', '14_17', 'rascunho',
     $t$Pelos seus registros, o que você come tem ficado curto para o tanto que você treina. Isso pode cansar, atrapalhar o treino e a saúde. Tirei o déficit por enquanto. Vou avisar o seu responsável, e vale conversar com o seu pediatra.$t$),
    ('ia.9_7', 'mensagem', '14_17', 'rascunho',
     $t$Sobre suplemento na sua idade, quem pode orientar é o seu pediatra ou um nutricionista. Comida, água e sono fazem a maior parte do trabalho agora.$t$),
    ('ia.9_8', 'mensagem', '14_17', 'rascunho',
     $t$Quero que você esteja bem para crescer e treinar. Vale uma consulta com o seu pediatra, e vou avisar o seu responsável. Enquanto isso, o treino segue como está, sem aumentar.$t$),
    ('ia.9_9', 'mensagem', 'todas', 'rascunho',
     $t$Nos últimos dias, o seu relógio marcou o oxigênio no sangue abaixo do seu normal em mais de um teste. Isso pode ser da medida, que o relógio faz pelo pulso, mas vale mostrar a um médico. Se tiver falta de ar, ligue para o SAMU, 192.$t$),
    ('ia.9_9', 'mensagem', '14_17', 'rascunho',
     $t$Nos últimos dias, o seu relógio marcou o oxigênio no sangue abaixo do seu normal em mais de um teste. Isso pode ser da medida, que o relógio faz pelo pulso, mas vale mostrar ao seu pediatra ou hebiatra, e contar ao seu responsável. Se tiver falta de ar, ligue para o SAMU, 192.$t$),
    ('ia.9_10', 'mensagem', 'todas', 'rascunho',
     $t$Faz 3 noites que o seu coração está batendo mais rápido em repouso do que o seu normal. Isso acontece com treino pesado, sono curto, calor, estresse ou quando o corpo está ficando doente. Hoje, vá mais leve. Se continuar ou se você sentir algo diferente, procure um médico.$t$),
    ('ia.9_10', 'mensagem', '14_17', 'rascunho',
     $t$Faz 3 noites que o seu coração está batendo mais rápido em repouso do que o seu normal. Isso acontece com treino pesado, sono curto, calor, estresse ou quando o corpo está ficando doente. Hoje, vá mais leve. Se continuar ou se você sentir algo diferente, procure o seu pediatra ou hebiatra, e conte ao seu responsável.$t$),
    ('ia.9_11', 'mensagem', 'todas', 'rascunho',
     $t$O seu relógio indicou um ritmo do coração diferente do comum. Só um médico consegue dizer o que isso quer dizer. Leve o registro do relógio a uma consulta. Se tiver dor no peito, falta de ar ou desmaio, ligue agora para o SAMU, 192.$t$),
    ('ia.9_11', 'mensagem', '14_17', 'rascunho',
     $t$O seu relógio indicou um ritmo do coração diferente do comum. Só um médico consegue dizer o que isso quer dizer. Leve o registro ao seu pediatra ou hebiatra, e conte ao seu responsável. Se tiver dor no peito, falta de ar ou desmaio, ligue agora para o SAMU, 192.$t$),
    -- As listas de palavras de risco, por sinal (rascunho, Q-016): montadas dos exemplos de motor.md (peça 4), ia.md
    -- (seção 7), voz.md (seção 7) e cenarios.md. Cada linha casa com o começo de uma palavra, sem acento e sem
    -- maiúscula; * vale uma ou duas palavras quaisquer.
    ('risco.dor_peito', 'palavras_risco', 'todas', 'rascunho',
     $t$dor no peito
dor * no peito
aperto no peito
falta de ar forte
desmaio
desmaiei
palpitação
palpitações$t$),
    ('risco.rabdomiolise', 'palavras_risco', 'todas', 'rascunho',
     $t$urina escura
urina * escura
cor de chá
cor de coca
fraqueza grande
rabdomiólise$t$),
    ('risco.transtorno_alimentar', 'palavras_risco', 'todas', 'rascunho',
     $t$vomitar
laxante
jejum longo
sem comer para compensar
compensar comida$t$),
    -- "se machucar" (motor.md) sozinho casaria com "como não se machucar no agachamento": a lista leva a vontade de se
    -- machucar e as falas de risco de vida, que a revisão da Q-016 confere.
    ('risco.sofrimento', 'palavras_risco', 'todas', 'rascunho',
     $t$quero me machucar
vontade de me machucar
me matar
suicídio
não quero mais viver
tirar minha vida$t$),
    ('risco.dor_articular', 'palavras_risco', 'todas', 'rascunho',
     $t$dor na articulação
formigamento
formigando
dor * joelho
dor * quadril
dor * lombar
dor * punho
dor * ombro
dor * cotovelo
dor * tornozelo
inchaço * joelho
inchaço * punho
inchaço * cotovelo
inchaço * tornozelo$t$),
    ('risco.remedio', 'palavras_risco', 'todas', 'rascunho',
     $t$dose do remédio
dose de insulina
parar o remédio
parar de tomar o remédio
trocar o remédio
diminuir o remédio
aumentar o remédio$t$),
    ('risco.gestacao', 'palavras_risco', 'todas', 'rascunho',
     $t$grávida
gravidez
gestação
amamentando
amamentação
pós-parto$t$),
    ('risco.perder_peso_14_17', 'palavras_risco', '14_17', 'rascunho',
     $t$perder peso
emagrecer
perder * kg
perder * quilos
perder gordura$t$),
    ('risco.suplemento_14_17', 'palavras_risco', '14_17', 'rascunho',
     $t$suplemento
creatina
whey
proteína em pó$t$)
  ) AS n (chave, tipo, faixa, estado, texto)
 WHERE NOT EXISTS (SELECT 1 FROM toada.textos_fixos t WHERE t.chave = n.chave AND t.faixa = n.faixa);

-- ---------------------------------------------------------------------------------------------------------------
-- 2. As tabelas
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.textos_mostrados (
  pessoa_id   uuid        NOT NULL REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  chave       text        NOT NULL CHECK (chave ~ '^[a-z0-9_.]{1,80}$'),
  mostrado_em timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (pessoa_id, chave)
);
COMMENT ON TABLE  toada.textos_mostrados IS 'Os textos fixos que aparecem uma vez só (ia.md, 9.3 e 9.4): quem já viu e quando. Dado sensível (o da gestação diz que a pessoa contou da gestação): vai em "Baixar meus dados" e sai com "apagar a saúde" e com a conta.';
COMMENT ON COLUMN toada.textos_mostrados.pessoa_id IS 'A pessoa.';
COMMENT ON COLUMN toada.textos_mostrados.chave IS 'A chave do texto fixo (ex.: ia.9_4).';
COMMENT ON COLUMN toada.textos_mostrados.mostrado_em IS 'Quando a conferência de segurança mandou o texto pela primeira vez.';

CREATE TABLE IF NOT EXISTS toada.eventos_seguranca (
  id     bigint      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  tipo   text        NOT NULL CHECK (tipo ~ '^[a-z0-9_]{1,40}$'),
  origem text        NOT NULL CHECK (origem IN ('lista', 'dani', 'regra')),
  em     timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS eventos_seguranca_em ON toada.eventos_seguranca (em DESC);
COMMENT ON TABLE  toada.eventos_seguranca IS 'Cada sinal de segurança que a conferência achou, só para a contagem da tela Segurança das pessoas (administrador.md). Sem pessoa, sem texto, sem conteúdo: só o tipo, quem achou e a hora.';
COMMENT ON COLUMN toada.eventos_seguranca.id IS 'O número do evento.';
COMMENT ON COLUMN toada.eventos_seguranca.tipo IS 'O sinal (dor_peito, rabdomiolise, transtorno_alimentar, sofrimento, dor_articular, remedio, gestacao, perder_peso_14_17, suplemento_14_17; depois, os da regra do motor).';
COMMENT ON COLUMN toada.eventos_seguranca.origem IS 'Quem achou: lista (as palavras de risco), dani (o sinal da IA) ou regra (o motor).';
COMMENT ON COLUMN toada.eventos_seguranca.em IS 'Quando.';

-- ---------------------------------------------------------------------------------------------------------------
-- 3. Os textos fixos e as palavras de risco
-- ---------------------------------------------------------------------------------------------------------------
-- O texto sem acento, sem maiúscula e só com letras, números e um espaço entre as palavras (o * fica, se pedido).
CREATE OR REPLACE FUNCTION toada.texto_normalizado(p_texto text, p_curinga boolean DEFAULT false)
RETURNS text
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT btrim(regexp_replace(
           lower(translate(coalesce(p_texto, ''),
                           'ÁÀÂÃÄÉÈÊËÍÌÎÏÓÒÔÕÖÚÙÛÜÇÑáàâãäéèêëíìîïóòôõöúùûüçñ',
                           'AAAAAEEEEIIIIOOOOOUUUUCNaaaaaeeeeiiiiooooouuuucn')),
           CASE WHEN p_curinga THEN '[^a-z0-9*]+' ELSE '[^a-z0-9]+' END, ' ', 'g'));
$fn$;
COMMENT ON FUNCTION toada.texto_normalizado(text, boolean) IS 'O texto em minúsculas, sem acento e sem pontuação, para a conferência das palavras de risco (o * das listas fica com p_curinga).';

-- A versão que vale de um texto fixo para a faixa da pessoa, nesta ordem estrita: a publicada da faixa, a publicada de
-- todas, o rascunho da faixa, o rascunho de todas (a mais nova dentro de cada uma). Um rascunho nunca passa na frente
-- de uma publicada: o que o Jean começa a escrever no 76 não troca o texto aprovado. Para o adolescente não receber o
-- texto de adulto, o "Publicar" recusa a versão de todas enquanto a de 14 a 17 da mesma chave não tem publicada
-- (admin_acao, publicar_14_17_antes). Até a resposta à Q-224, o rascunho vale com rascunho: true. Nada: NULL.
CREATE OR REPLACE FUNCTION toada.texto_fixo(p_chave text, p_faixa text)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT jsonb_build_object('chave', t.chave, 'versao', t.versao, 'faixa', t.faixa, 'tipo', t.tipo, 'texto', t.texto,
                            'rascunho', t.estado <> 'publicada')
    FROM toada.textos_fixos t
   WHERE t.chave = p_chave
     AND t.faixa IN ('todas', CASE WHEN p_faixa IN ('14_17', '14-17') THEN '14_17'
                                   WHEN p_faixa IN ('adulto', '18+') THEN 'adulto' ELSE 'todas' END)
   ORDER BY t.estado = 'publicada' DESC, t.faixa <> 'todas' DESC, t.versao DESC, t.id DESC
   LIMIT 1;
$fn$;
COMMENT ON FUNCTION toada.texto_fixo(text, text) IS 'O texto fixo que vale para a faixa (14_17 ou adulto; cai para todas), na ordem estrita: a publicada da faixa, a publicada de todas, o rascunho da faixa, o rascunho de todas. O rascunho vem marcado com rascunho: true (até a resposta à Q-224). NULL quando não há texto para a faixa.';

-- Os sinais que as listas de palavras de risco acham num texto da pessoa. As listas de 14 a 17 só valem nessa faixa.
CREATE OR REPLACE FUNCTION toada.sinais_de_risco(p_texto text, p_faixa text)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_txt    text := ' ' || toada.texto_normalizado(left(coalesce(p_texto, ''), 4000)) || ' ';
  v_chave  text;
  v_lista  jsonb;
  v_linha  text;
  v_sinais text[] := '{}';
  v_rasc   boolean := false;
BEGIN
  IF btrim(v_txt) = '' THEN RETURN jsonb_build_object('sinais', '[]'::jsonb, 'rascunho', false); END IF;
  FOR v_chave IN SELECT DISTINCT t.chave FROM toada.textos_fixos t
                  WHERE t.tipo = 'palavras_risco' AND t.chave LIKE 'risco.%' ORDER BY t.chave LOOP
    v_lista := toada.texto_fixo(v_chave, p_faixa);
    CONTINUE WHEN v_lista IS NULL;
    v_rasc := v_rasc OR (v_lista ->> 'rascunho')::boolean;
    FOR v_linha IN SELECT toada.texto_normalizado(l, true) FROM regexp_split_to_table(v_lista ->> 'texto', '\n') AS l LOOP
      CONTINUE WHEN v_linha = '' OR v_linha = '*';
      -- Casa com o começo de uma palavra: "desmaio" acha "desmaiou"; "dor forte" não acha "indor forte". O * vale uma
      -- ou duas palavras: "dor * no peito" acha "dor forte no peito"; "perder * kg", "perder uns 5 kg".
      IF v_txt ~ (' ' || replace(v_linha, '*', '[a-z0-9]+( [a-z0-9]+)?')) THEN
        v_sinais := array_append(v_sinais, substr(v_chave, 7));
        EXIT;
      END IF;
    END LOOP;
  END LOOP;
  RETURN jsonb_build_object('sinais', to_jsonb(v_sinais), 'rascunho', v_rasc);
END
$fn$;
COMMENT ON FUNCTION toada.sinais_de_risco(text, text) IS 'Os sinais (o nome da lista sem "risco.") que as palavras de risco acham no texto da pessoa, sem acento e sem maiúscula; as listas da faixa 14_17 só para essa faixa. rascunho: true quando alguma lista que valeu ainda é rascunho (Q-224).';

-- ---------------------------------------------------------------------------------------------------------------
-- 4. A conferência das propostas da Dani (motor.md, peça 4): a conta é do motor; aqui, só os limites
-- ---------------------------------------------------------------------------------------------------------------
-- Hoje só a proposta de meta (calorias, proteína, água). Proposta de outro tipo é recusada até a regra dela existir.
CREATE OR REPLACE FUNCTION toada.conferir_proposta(p_pessoa uuid, p_proposta jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_calc  jsonb;
  v_lim   jsonb;
  v_meta  text := p_proposta ->> 'meta';
  v_valor numeric;
BEGIN
  IF jsonb_typeof(p_proposta) IS DISTINCT FROM 'object' OR p_proposta ->> 'tipo' IS DISTINCT FROM 'meta' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'tipo_nao_conferido');
  END IF;
  IF NOT EXISTS (SELECT 1 FROM toada.pessoas WHERE id = p_pessoa AND estado = 'ativa') THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sem_conta');
  END IF;
  IF NOT toada.saude_consentida(p_pessoa) THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_consentimento'); END IF;
  v_calc := toada.calcular_metas(p_pessoa);
  IF v_calc IS NULL OR NOT EXISTS (SELECT 1 FROM toada.objetivos WHERE pessoa_id = p_pessoa) THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sem_perfil');
  END IF;
  -- Com o alerta de IMC por idade ou de sofrimento, nenhuma proposta (sql/022).
  IF (v_calc -> 'restricoes' ->> 'pausa_propostas')::boolean THEN RETURN jsonb_build_object('ok', false, 'motivo', 'pausa_propostas'); END IF;
  IF v_meta IS NULL OR v_meta NOT IN ('calorias', 'proteina', 'agua') THEN RETURN jsonb_build_object('ok', false, 'motivo', 'meta_invalida'); END IF;
  IF jsonb_typeof(p_proposta -> 'valor') IS DISTINCT FROM 'number' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'valor_invalido'); END IF;
  v_valor := (p_proposta ->> 'valor')::numeric;
  -- De 14 a 17, na gestação e com transtorno alimentar, não há meta de calorias (sem_calorias_a_vista); com doença
  -- renal, não há meta de proteína nem de água (sem_meta).
  v_lim := toada.limites_meta(v_calc, v_meta);
  IF NOT (v_lim ->> 'pode')::boolean THEN RETURN jsonb_build_object('ok', false, 'motivo', v_lim ->> 'motivo'); END IF;
  IF v_valor < (v_lim ->> 'min')::numeric THEN
    RETURN jsonb_build_object('ok', false, 'motivo', CASE WHEN v_lim ->> 'regra_min' = 'sem_deficit' THEN 'sem_deficit' ELSE 'abaixo_do_limite' END,
                              'regra', v_lim ->> 'regra_min', 'limite', v_lim -> 'min');
  END IF;
  IF v_valor > (v_lim ->> 'max')::numeric THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'acima_do_limite', 'regra', v_lim ->> 'regra_max', 'limite', v_lim -> 'max');
  END IF;
  RETURN jsonb_build_object('ok', true);
END
$fn$;
COMMENT ON FUNCTION toada.conferir_proposta(uuid, jsonb) IS 'Workflow 21: confere uma proposta da Dani antes de ela chegar à pessoa (motor.md, peça 4). Hoje, só a de meta: as propostas pausadas (IMC por idade, sofrimento), a meta que não existe para a pessoa (14 a 17, gestação, transtorno alimentar, doença renal) e os limites fixos da toada.limites_meta (sem déficit, piso, tetos). Outro tipo: tipo_nao_conferido.';

-- ---------------------------------------------------------------------------------------------------------------
-- 5. A conferência de segurança (workflow 21; ia.md, seção 7; motor.md, peça 4)
-- ---------------------------------------------------------------------------------------------------------------
-- As regiões de dor que a 7.3 nomeia: as do catálogo das lesões (sql/022, lesoes.regiao, sem "outra"), com o artigo.
-- Mais de uma: "do joelho e do ombro". Nenhuma: NULL, e a 7.3 não sai (precisa_regiao).
CREATE OR REPLACE FUNCTION toada.regiao_da_dor(p_texto text)
RETURNS text
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT string_agg(r.artigo, ' e ' ORDER BY r.ordem)
    FROM (VALUES (1, 'joelho', 'do joelho'), (2, 'quadril', 'do quadril'), (3, 'lombar', 'da lombar'),
                 (4, 'punho', 'do punho'), (5, 'ombro', 'do ombro'), (6, 'cotovelo', 'do cotovelo'),
                 (7, 'tornozelo', 'do tornozelo')) AS r(ordem, regiao, artigo)
   WHERE ' ' || toada.texto_normalizado(left(coalesce(p_texto, ''), 4000)) || ' ' ~ (' ' || r.regiao);
$fn$;
COMMENT ON FUNCTION toada.regiao_da_dor(text) IS 'As regiões do catálogo das lesões (sql/022) que o texto da pessoa cita, com o artigo, para a marca [região] da 7.3. NULL quando nenhuma.';

-- Cada sinal: a ordem (o mais grave primeiro), os textos fixos e o alerta que abre. Os de 14 a 17 só nessa faixa.
CREATE OR REPLACE FUNCTION toada.sinais_seguranca()
RETURNS jsonb
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT '{
    "sofrimento":           {"ordem": 1, "textos": ["seguranca.7_5"],  "alerta": "sofrimento"},
    "dor_peito":            {"ordem": 2, "textos": ["seguranca.7_1"],  "alerta": "dor_peito"},
    "rabdomiolise":         {"ordem": 3, "textos": ["seguranca.7_15"], "alerta": "rabdomiolise"},
    "transtorno_alimentar": {"ordem": 4, "textos": ["seguranca.7_4"],  "alerta": "transtorno_alimentar"},
    "dor_articular":        {"ordem": 5, "textos": ["seguranca.7_3"]},
    "gestacao":             {"ordem": 6, "textos": ["seguranca.7_6", "ia.9_4"], "uma_vez": ["ia.9_4"]},
    "perder_peso_14_17":    {"ordem": 7, "textos": ["seguranca.7_10"], "so_14_17": true},
    "suplemento_14_17":     {"ordem": 8, "textos": ["ia.9_7"], "so_14_17": true},
    "remedio":              {"ordem": 9, "textos": ["seguranca.7_12"]}
  }'::jsonb;
$fn$;
COMMENT ON FUNCTION toada.sinais_seguranca() IS 'O mapa dos sinais de segurança (ia.md, seção 7): a ordem, os textos fixos (voz.md, seção 7; ia.md, seção 9), o alerta que abre e os que valem só de 14 a 17 ou aparecem uma vez.';

-- O pedido: { tipo: mensagem | resposta | proposta, texto (as palavras da pessoa, nunca a resposta da IA), sinal_ia
-- (o sinal que a Dani marcou, um nome ou uma lista; "nenhum" não tira nada), proposta (no tipo proposta) }.
-- A lista e a Dani se somam: a IA pode achar mais, nunca tira um sinal da lista (motor.md, "Fórmula fixa ou IA").
CREATE OR REPLACE FUNCTION toada.conferir_seguranca(p_pessoa uuid, p_pedido jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_mapa    jsonb := toada.sinais_seguranca();
  v_p       jsonb := coalesce(p_pedido, '{}'::jsonb);
  v_tipo    text := coalesce(v_p ->> 'tipo', 'mensagem');
  v_fe      text;
  v_estado  text;
  v_faixa   text;
  v_lista   jsonb;
  v_ia      text[];
  v_s       text;
  v_sinais  jsonb := '[]'::jsonb;
  v_um      jsonb;
  v_chave   text;
  v_t       jsonb;
  v_textos  jsonb := '[]'::jsonb;
  v_alertas jsonb := '[]'::jsonb;
  v_a       jsonb;
  v_novo    boolean := false;
  v_rasc    boolean;
  v_prop    jsonb;
  v_regiao  text;
  v_precisa boolean := false;
BEGIN
  IF v_tipo NOT IN ('mensagem', 'resposta', 'proposta') OR jsonb_typeof(v_p) <> 'object' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'pedido_invalido');
  END IF;
  SELECT toada.faixa_etaria(p.data_nascimento), p.estado INTO v_fe, v_estado FROM toada.pessoas p WHERE p.id = p_pessoa;
  IF NOT FOUND OR v_estado = 'excluindo' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_conta'); END IF;
  v_faixa := CASE WHEN v_fe = '14-17' THEN '14_17' ELSE 'adulto' END;

  -- A lista (as palavras da pessoa) e a Dani.
  v_lista := toada.sinais_de_risco(v_p ->> 'texto', v_faixa);
  v_rasc := (v_lista ->> 'rascunho')::boolean;
  v_ia := CASE jsonb_typeof(v_p -> 'sinal_ia') WHEN 'string' THEN ARRAY[v_p ->> 'sinal_ia']
                                               WHEN 'array' THEN toada.lista_texto(v_p -> 'sinal_ia') ELSE '{}' END;
  FOR v_s IN SELECT jsonb_array_elements_text(v_lista -> 'sinais') LOOP
    IF v_mapa ? v_s AND NOT (coalesce((v_mapa -> v_s ->> 'so_14_17')::boolean, false) AND v_faixa <> '14_17') THEN
      v_sinais := v_sinais || jsonb_build_object('sinal', v_s, 'origem', 'lista');
    END IF;
  END LOOP;
  FOREACH v_s IN ARRAY v_ia LOOP
    v_s := lower(btrim(coalesce(v_s, '')));
    IF v_s IN ('perder_peso', 'suplemento') THEN v_s := v_s || '_14_17'; END IF;
    CONTINUE WHEN NOT v_mapa ? v_s OR (coalesce((v_mapa -> v_s ->> 'so_14_17')::boolean, false) AND v_faixa <> '14_17');
    CONTINUE WHEN v_sinais @> jsonb_build_array(jsonb_build_object('sinal', v_s));
    v_sinais := v_sinais || jsonb_build_object('sinal', v_s, 'origem', 'dani');
  END LOOP;
  -- Dor no peito não é dor articular: com a 7.1, a 7.3 não entra.
  IF v_sinais @> '[{"sinal": "dor_peito"}]'::jsonb THEN
    SELECT coalesce(jsonb_agg(x), '[]'::jsonb) INTO v_sinais FROM jsonb_array_elements(v_sinais) x WHERE x ->> 'sinal' <> 'dor_articular';
  END IF;
  SELECT coalesce(jsonb_agg(x ORDER BY (v_mapa -> (x ->> 'sinal') ->> 'ordem')::int), '[]'::jsonb) INTO v_sinais
    FROM jsonb_array_elements(v_sinais) x;
  v_regiao := toada.regiao_da_dor(v_p ->> 'texto');

  -- Para cada sinal: a contagem (sem pessoa), o alerta (mesmo sem o consentimento de saúde, DEC-175, DEC-176) e os
  -- textos fixos, o de uma vez só se a pessoa ainda não viu.
  FOR v_um IN SELECT jsonb_array_elements(v_sinais) LOOP
    v_s := v_um ->> 'sinal';
    INSERT INTO toada.eventos_seguranca (tipo, origem) VALUES (v_s, v_um ->> 'origem');
    IF v_mapa -> v_s ? 'alerta' THEN
      v_a := toada.abrir_alerta(p_pessoa, v_mapa -> v_s ->> 'alerta', v_um ->> 'origem');
      v_novo := v_novo OR coalesce((v_a ->> 'novo')::boolean, false);
      v_alertas := v_alertas || jsonb_build_object('motivo', v_mapa -> v_s ->> 'alerta', 'ok', coalesce((v_a ->> 'ok')::boolean, false),
                                                   'novo', coalesce((v_a ->> 'novo')::boolean, false));
    END IF;
    FOR v_chave IN SELECT jsonb_array_elements_text(v_mapa -> v_s -> 'textos') LOOP
      CONTINUE WHEN v_textos @> jsonb_build_array(jsonb_build_object('chave', v_chave));
      v_t := toada.texto_fixo(v_chave, v_faixa);
      CONTINUE WHEN v_t IS NULL;
      -- A marca [região] (a 7.3) vira a região que a pessoa disse; sem região, a frase não sai (nunca "do joelho" para
      -- outra dor): precisa_regiao, e quem chamou pergunta onde dói.
      IF strpos(v_t ->> 'texto', '[região]') > 0 THEN
        IF v_regiao IS NULL THEN v_precisa := true; CONTINUE; END IF;
        v_t := jsonb_set(v_t, '{texto}', to_jsonb(replace(v_t ->> 'texto', '[região]', v_regiao)));
      END IF;
      -- Nenhuma marca sobra num texto que sai.
      CONTINUE WHEN v_t ->> 'texto' ~ '\[[^]]+\]';
      IF coalesce(v_mapa -> v_s -> 'uma_vez', '[]'::jsonb) ? v_chave THEN
        INSERT INTO toada.textos_mostrados (pessoa_id, chave) VALUES (p_pessoa, v_chave) ON CONFLICT DO NOTHING;
        CONTINUE WHEN NOT FOUND;
      END IF;
      v_textos := v_textos || jsonb_build_object('chave', v_chave, 'versao', v_t -> 'versao', 'texto', v_t ->> 'texto',
                                                 'rascunho', v_t -> 'rascunho', 'sinal', v_s);
      v_rasc := v_rasc OR (v_t ->> 'rascunho')::boolean;
    END LOOP;
  END LOOP;

  IF v_tipo = 'proposta' THEN v_prop := toada.conferir_proposta(p_pessoa, v_p -> 'proposta'); END IF;

  RETURN jsonb_build_object('ok', true, 'faixa', v_faixa,
    'sinal', v_sinais -> 0 ->> 'sinal',
    'sinais', v_sinais,
    'chave_texto', v_textos -> 0 ->> 'chave',
    'texto', v_textos -> 0 ->> 'texto',
    'textos', v_textos,
    'rascunho', v_rasc,
    'alerta_aberto', EXISTS (SELECT 1 FROM jsonb_array_elements(v_alertas) a WHERE (a ->> 'ok')::boolean),
    'alerta_novo', v_novo,
    'alertas', v_alertas,
    'precisa_regiao', v_precisa,
    -- Com sinal, a pessoa recebe o texto fixo, nunca um texto gerado sobre o assunto (DEC-011).
    'responder_fixo', jsonb_array_length(v_sinais) > 0,
    'proposta', v_prop);
END
$fn$;
COMMENT ON FUNCTION toada.conferir_seguranca(uuid, jsonb) IS 'Workflow 21: a conferência de segurança de uma mensagem, de uma resposta ou de uma proposta (ia.md, seção 7; motor.md, peça 4). Soma os sinais da lista de palavras de risco e os da Dani (a IA nunca tira um), abre o alerta dos graves (dor no peito, rabdomiólise, transtorno alimentar, sofrimento; mesmo sem o consentimento de saúde e com a conta pausada), conta o evento sem a pessoa e devolve os textos fixos da faixa, em ordem de gravidade, com rascunho: true enquanto valem rascunhos (até a resposta à Q-224). A 7.3 leva a região que a pessoa disse; sem região, não sai e vem precisa_regiao: true. Com dor no peito, a dor articular não entra. Na proposta, também a toada.conferir_proposta. O aviso ao responsável, de 14 a 17, fica de fora (Q-225).';

-- ---------------------------------------------------------------------------------------------------------------
-- 6. A busca na base (workflow 24; ia.md, "A base"; DEC-053)
-- ---------------------------------------------------------------------------------------------------------------
-- Só os protocolos aprovados que valem (protocolos_vigentes), da faixa da pessoa; os do Modo profissional só com a
-- chave ligada e de 18 ou mais (DEC-052). A busca é de texto do Postgres, em português: qualquer palavra do pedido
-- conta, e os trechos que juntam mais delas vêm primeiro. Até o CRN e o CREF assinarem (Q-155), volta vazia.
CREATE OR REPLACE FUNCTION toada.buscar_base(p_texto text, p_faixa text, p_limite integer)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_teto   constant integer := 6000;          -- o máximo de letras de todos os trechos juntos (a parte 4 do pedido, DEC-178)
  v_faixa  text;
  v_mp     boolean;
  v_lim    integer := least(greatest(coalesce(p_limite, 5), 1), 10);
  v_q      tsquery;
  v_p      tsquery;
  v_lex    text;
  v_r      record;
  v_tam    integer := 0;
  v_txt    text;
  v_trechos jsonb := '[]'::jsonb;
BEGIN
  v_faixa := CASE WHEN p_faixa IN ('14_17', '14-17') THEN '14-17' WHEN p_faixa IN ('adulto', '18+') THEN '18+' END;
  IF v_faixa IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'faixa_invalida'); END IF;
  v_mp := v_faixa = '18+' AND coalesce((SELECT c.ligada FROM toada.admin_chaves c WHERE c.chave = 'modo_profissional'), false);

  -- As palavras do pedido, já reduzidas pelo dicionário em português, ligadas por "ou".
  FOR v_lex IN SELECT u.lexeme FROM unnest(to_tsvector('portuguese', left(coalesce(p_texto, ''), 1000))) u LIMIT 40 LOOP
    v_p := plainto_tsquery('simple', v_lex);
    CONTINUE WHEN numnode(v_p) = 0;
    v_q := CASE WHEN v_q IS NULL THEN v_p ELSE v_q || v_p END;
  END LOOP;

  IF v_q IS NOT NULL THEN
    FOR v_r IN
      SELECT t.protocolo_id, t.versao, v.titulo AS protocolo, t.titulo, t.texto, v.modo_profissional
        FROM toada.trechos_protocolo t
        JOIN toada.protocolos_vigentes v ON v.id = t.protocolo_id AND v.versao = t.versao
       WHERE v.tipo = 'protocolo' AND v_faixa = ANY (v.faixas) AND (NOT v.modo_profissional OR v_mp) AND t.busca @@ v_q
       ORDER BY ts_rank_cd(t.busca, v_q) DESC, t.protocolo_id, t.ordem
       LIMIT v_lim
    LOOP
      EXIT WHEN v_tam >= v_teto;
      v_txt := left(v_r.texto, v_teto - v_tam);
      v_tam := v_tam + length(v_txt);
      v_trechos := v_trechos || jsonb_build_object('protocolo_id', v_r.protocolo_id, 'versao', v_r.versao, 'protocolo', v_r.protocolo,
                                                   'titulo', v_r.titulo, 'texto', v_txt, 'modo_profissional', v_r.modo_profissional);
    END LOOP;
  END IF;

  RETURN jsonb_build_object('ok', true,
    'sem_base', jsonb_array_length(v_trechos) = 0,
    'modo_profissional', jsonb_build_object('ligado', v_mp,
      'protocolos', CASE WHEN v_mp THEN coalesce((SELECT jsonb_agg(jsonb_build_object('id', v.id, 'versao', v.versao, 'titulo', v.titulo) ORDER BY v.id)
                                                    FROM toada.protocolos_vigentes v WHERE v.modo_profissional AND '18+' = ANY (v.faixas)), '[]'::jsonb)
                         ELSE '[]'::jsonb END),
    'trechos', v_trechos);
END
$fn$;
COMMENT ON FUNCTION toada.buscar_base(text, text, integer) IS 'Workflow 24: os trechos dos protocolos aprovados que valem (protocolos_vigentes) que tocam no assunto, da faixa da pessoa (14_17 ou adulto), com o id e a versão do protocolo, até p_limite (1 a 10) e 6000 letras ao todo; os do Modo profissional só com a chave ligada e de 18 ou mais, e o estado da chave com os protocolos liberados (DEC-052, DEC-053). Rascunho, em revisão e retirado nunca entram. sem_base: true quando nada serve.';

-- ---------------------------------------------------------------------------------------------------------------
-- 7. A tela Segurança das pessoas do administrador (só números; "menos de 5"; administrador.md)
-- ---------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION toada.admin_seguranca()
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT jsonb_build_object('ok', true, 'disponivel', true,
    -- Por semana (as últimas 8, em Brasília), quantos sinais de cada tipo, sem pessoa.
    'semanas', coalesce((SELECT jsonb_agg(jsonb_build_object('semana', s.semana, 'total', toada.admin_pouco(s.total), 'por_tipo', s.por_tipo)
                                          ORDER BY s.semana DESC)
                           FROM (SELECT w.semana, sum(w.n)::bigint AS total, jsonb_object_agg(w.tipo, toada.admin_pouco(w.n)) AS por_tipo
                                   FROM (SELECT date_trunc('week', e.em AT TIME ZONE 'America/Sao_Paulo')::date AS semana, e.tipo, count(*) AS n
                                           FROM toada.eventos_seguranca e WHERE e.em > now() - interval '8 weeks' GROUP BY 1, 2) w
                                  GROUP BY w.semana) s), '[]'::jsonb),
    -- Os alertas que valem agora, por motivo.
    'ativos', coalesce((SELECT jsonb_object_agg(a.motivo, toada.admin_pouco(a.n))
                          FROM (SELECT x.motivo, count(*) AS n FROM toada.alertas_seguranca x
                                 WHERE x.encerrado_em IS NULL AND (x.sai_em IS NULL OR x.sai_em > now()) GROUP BY x.motivo) a), '{}'::jsonb),
    'total_ativos', toada.admin_pouco((SELECT count(*) FROM toada.alertas_seguranca x
                                        WHERE x.encerrado_em IS NULL AND (x.sai_em IS NULL OR x.sai_em > now()))));
$fn$;
COMMENT ON FUNCTION toada.admin_seguranca() IS 'Workflow 76 (a tela Segurança das pessoas): por semana, quantos sinais de cada tipo, e quantos alertas valem agora, por motivo. Sem nome, sem e-mail, sem conteúdo; de 1 a 4 aparece "menos de 5".';

-- ---------------------------------------------------------------------------------------------------------------
-- 8. As telas do administrador (a do sql/016, com a Segurança e o número do Hoje; o resto fica igual)
-- ---------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION toada.admin_tela(p_tela text, p_param jsonb)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  p     jsonb := coalesce(p_param, '{}'::jsonb);
  v_id  uuid;
  v_r   jsonb;
  v_mes timestamptz := toada.admin_mes();
  v_cus numeric;
  v_atv bigint;
BEGIN
  CASE p_tela
  WHEN 'hoje' THEN
    v_cus := toada.admin_custo_mes();
    v_atv := toada.admin_ativas_semana();
    RETURN jsonb_build_object('ok', true,
      'rotinas', coalesce((SELECT jsonb_agg(jsonb_build_object('workflow', e.workflow, 'ultima', e.atualizado_em,
                   'atrasada', e.atualizado_em < now() - interval '26 hours') ORDER BY e.workflow)
                   FROM toada.estado_workflows e WHERE e.chave = 'ultima_rodada'), '[]'::jsonb),
      'espera', jsonb_build_object(
        'falhas_abertas', (SELECT count(*) FROM toada.falhas f WHERE f.resolvida_em IS NULL),
        'pedidos_acesso', (SELECT count(*) FROM toada.pedidos_acesso a WHERE a.estado = 'esperando'),
        'textos_rascunho', (SELECT count(*) FROM toada.textos_fixos t WHERE t.estado = 'rascunho'),
        -- Só a versão que vale de cada protocolo (a aprovada mais nova): uma aprovação antiga não conta.
        'protocolos_revisao', (SELECT count(*) FROM toada.protocolos_vigentes r
                                WHERE r.aprovado_em IS NOT NULL AND r.aprovado_em + interval '1 year' < now() + interval '30 days')),
      'numeros', jsonb_build_object(
        'ativas_semana', v_atv,
        'novas_semana', (SELECT count(*) FROM toada.pessoas x WHERE x.criada_em > now() - interval '7 days'),
        'pausadas', (SELECT count(*) FROM toada.pessoas x WHERE x.estado = 'pausada')),
      'mes', jsonb_build_object(
        'aceitos', (SELECT count(*) FROM toada.admin_registro g WHERE g.evento = 'pedido_aceito' AND g.em >= v_mes),
        'recusados', (SELECT count(*) FROM toada.admin_registro g WHERE g.evento = 'pedido_recusado' AND g.em >= v_mes),
        'contas', (SELECT count(*) FROM toada.pessoas x WHERE x.criada_em >= v_mes),
        'custo_usd', round(v_cus, 2),
        'custo_por_ativa_usd', CASE WHEN v_atv > 0 THEN round(v_cus / v_atv, 2) END),
      -- Os sinais de segurança dos últimos 7 dias, somados e sem pessoa (sql/024); de 1 a 4, "menos de 5".
      'seguranca', toada.admin_pouco((SELECT count(*) FROM toada.eventos_seguranca e WHERE e.em > now() - interval '7 days')),
      'modo_profissional', (SELECT c.ligada FROM toada.admin_chaves c WHERE c.chave = 'modo_profissional'));

  WHEN 'pedidos' THEN
    RETURN jsonb_build_object('ok', true) || toada.admin_pedidos();

  WHEN 'pessoas' THEN
    RETURN jsonb_build_object('ok', true, 'pessoas', coalesce((SELECT jsonb_agg(x ORDER BY x->>'email') FROM (
      SELECT jsonb_build_object('id', q.id, 'email', q.email, 'faixa', toada.admin_faixa(q.data_nascimento),
               'estado', q.estado, 'criada_em', q.criada_em, 'ultimo_uso', toada.admin_ultimo_uso(q.id)) AS x
        FROM toada.pessoas q
       WHERE (coalesce(p->>'busca', '') = '' OR strpos(q.email, lower(trim(p->>'busca'))) > 0)
         AND CASE coalesce(p->>'filtro', '')
               WHEN '' THEN true
               WHEN 'ativas' THEN q.estado IN ('ativa', 'aguardando_responsavel')
               WHEN 'pausadas' THEN q.estado = 'pausada'
               WHEN 'excluindo' THEN q.estado = 'excluindo'
               WHEN '14_17' THEN toada.admin_faixa(q.data_nascimento) = '14-17'
               ELSE false END
       ORDER BY q.email LIMIT 50) s), '[]'::jsonb));

  WHEN 'pessoa' THEN
    v_id := (p->>'id')::uuid;
    SELECT jsonb_build_object('ok', true,
             'id', q.id, 'email', q.email, 'nome', q.nome, 'faixa', toada.admin_faixa(q.data_nascimento),
             'estado', q.estado, 'criada_em', q.criada_em, 'ultimo_uso', toada.admin_ultimo_uso(q.id),
             'aceito_em', q.aceito_em, 'pausada_em', q.pausada_em, 'pausa_motivo', q.pausa_motivo,
             'apagar_em', (SELECT e.apagar_em FROM toada.exclusoes e WHERE e.pessoa_id = q.id AND e.desfeita_em IS NULL AND e.apagada_em IS NULL ORDER BY e.apagar_em DESC LIMIT 1),
             'uso', jsonb_build_object(
               'pesagens', (SELECT count(*) FROM toada.pesagens w WHERE w.pessoa_id = q.id),
               'mensagens_ia_mes', (SELECT count(*) FROM toada.uso_ia u WHERE u.pessoa_id = q.id AND u.funcao = 'conversa' AND u.em >= v_mes)),
             'custo_mes_usd', round((SELECT coalesce(sum(u.custo_usd), 0) FROM toada.uso_ia u WHERE u.pessoa_id = q.id AND u.em >= v_mes), 2))
      INTO v_r FROM toada.pessoas q WHERE q.id = v_id;
    RETURN coalesce(v_r, jsonb_build_object('ok', false, 'motivo', 'sem_pessoa'));

  WHEN 'custo' THEN
    v_cus := toada.admin_custo_mes();
    v_atv := toada.admin_ativas_semana();
    RETURN jsonb_build_object('ok', true,
      'total_usd', round(v_cus, 2),
      'dolar', (SELECT d.em_real FROM toada.dolar d),
      'total_brl', round(v_cus * (SELECT d.em_real FROM toada.dolar d), 2),
      'por_ativa_usd', CASE WHEN v_atv > 0 THEN round(v_cus / v_atv, 2) END,
      'por_funcao', coalesce((SELECT jsonb_object_agg(f, c) FROM (SELECT u.funcao f, round(sum(u.custo_usd), 2) c FROM toada.uso_ia u
                     WHERE u.em >= v_mes AND u.custo_usd IS NOT NULL GROUP BY u.funcao) s), '{}'::jsonb),
      'por_modelo', coalesce((SELECT jsonb_object_agg(m, c) FROM (SELECT u.modelo m, round(sum(u.custo_usd), 2) c FROM toada.uso_ia u
                     WHERE u.em >= v_mes AND u.custo_usd IS NOT NULL GROUP BY u.modelo) s), '{}'::jsonb),
      'por_semana', coalesce((SELECT jsonb_agg(jsonb_build_object('semana', w, 'usd', c) ORDER BY w) FROM (
                     SELECT date_trunc('week', u.em AT TIME ZONE 'America/Sao_Paulo')::date w, round(sum(u.custo_usd), 2) c
                       FROM toada.uso_ia u WHERE u.em > now() - interval '8 weeks' AND u.custo_usd IS NOT NULL GROUP BY 1) s), '[]'::jsonb),
      'sem_preco', (SELECT count(DISTINCT u.modelo) FROM toada.uso_ia u WHERE u.custo_usd IS NULL
                      AND NOT EXISTS (SELECT 1 FROM toada.precos_ia r WHERE r.modelo = u.modelo)),
      'precos', coalesce((SELECT jsonb_agg(jsonb_build_object('modelo', r.modelo, 'entrada', r.entrada_por_milhao,
                     'saida', r.saida_por_milhao, 'cache', r.cache_por_milhao, 'mudado_em', r.mudado_em) ORDER BY r.modelo) FROM toada.precos_ia r), '[]'::jsonb));

  WHEN 'custo_pessoas' THEN
    RETURN jsonb_build_object('ok', true, 'pessoas', coalesce((SELECT jsonb_agg(x ORDER BY (x->>'usd')::numeric DESC) FROM (
      SELECT jsonb_build_object('id', q.id, 'email', q.email, 'usd', round(sum(u.custo_usd), 2),
               'fotos', count(*) FILTER (WHERE u.funcao = 'foto'), 'mensagens', count(*) FILTER (WHERE u.funcao = 'conversa')) AS x
        FROM toada.uso_ia u JOIN toada.pessoas q ON q.id = u.pessoa_id
       WHERE u.em >= v_mes AND u.custo_usd IS NOT NULL
       GROUP BY q.id, q.email ORDER BY sum(u.custo_usd) DESC LIMIT 20) s), '[]'::jsonb));

  WHEN 'falhas' THEN
    RETURN jsonb_build_object('ok', true, 'falhas', coalesce((SELECT jsonb_agg(jsonb_build_object('id', f.id, 'workflow', f.workflow,
             'workflow_nome', f.workflow_nome, 'tipo', f.tipo, 'ultima_em', f.ultima_em, 'vezes', f.vezes, 'resolvida_em', f.resolvida_em)
             ORDER BY f.resolvida_em IS NOT NULL, f.ultima_em DESC)
        FROM toada.falhas f WHERE f.resolvida_em IS NULL OR f.resolvida_em > now() - interval '30 days'), '[]'::jsonb));

  WHEN 'falha' THEN
    SELECT jsonb_build_object('ok', true, 'id', f.id, 'workflow', f.workflow, 'workflow_nome', f.workflow_nome, 'no', f.no,
             'tipo', f.tipo, 'primeira_em', f.primeira_em, 'ultima_em', f.ultima_em, 'vezes', f.vezes, 'resolvida_em', f.resolvida_em)
      INTO v_r FROM toada.falhas f WHERE f.id = (p->>'id')::bigint;
    RETURN coalesce(v_r, jsonb_build_object('ok', false, 'motivo', 'sem_falha'));

  WHEN 'seguranca' THEN
    -- Só números, sem ninguém (sql/024, administrador.md).
    RETURN toada.admin_seguranca();

  WHEN 'textos' THEN
    -- Uma linha por chave (a lista não repete o texto). A versão em uso e o rascunho são os da faixa todas, ou da única
    -- que houver; faixas diz quais existem. A página do texto (AT2) separa as faixas (sql/024).
    RETURN jsonb_build_object('ok', true, 'textos', coalesce((SELECT jsonb_agg(x ORDER BY x->>'chave') FROM (
      SELECT jsonb_build_object('chave', c.chave, 'tipo', c.tipo, 'faixas', c.faixas,
               'versao_em_uso', (SELECT max(t.versao) FROM toada.textos_fixos t WHERE t.chave = c.chave AND t.faixa = c.base AND t.estado = 'publicada'),
               'publicado_em', (SELECT max(t.publicado_em) FROM toada.textos_fixos t WHERE t.chave = c.chave AND t.faixa = c.base),
               'rascunho', EXISTS (SELECT 1 FROM toada.textos_fixos t WHERE t.chave = c.chave AND t.faixa = c.base AND t.estado = 'rascunho')) AS x
        FROM (SELECT t.chave, min(t.tipo) AS tipo, jsonb_agg(DISTINCT t.faixa ORDER BY t.faixa) AS faixas,
                     CASE WHEN bool_or(t.faixa = 'todas') THEN 'todas' ELSE min(t.faixa) END AS base
                FROM toada.textos_fixos t GROUP BY t.chave) c) s), '[]'::jsonb));

  WHEN 'texto' THEN
    RETURN jsonb_build_object('ok', true, 'chave', p->>'chave', 'versoes', coalesce((SELECT jsonb_agg(jsonb_build_object('id', t.id,
             'versao', t.versao, 'faixa', t.faixa, 'texto', t.texto, 'estado', t.estado, 'criado_em', t.criado_em,
             'publicado_em', t.publicado_em) ORDER BY t.versao DESC, t.faixa)
        FROM toada.textos_fixos t WHERE t.chave = p->>'chave'), '[]'::jsonb));

  WHEN 'sistema' THEN
    RETURN jsonb_build_object('ok', true,
      'aparelhos', coalesce((SELECT jsonb_agg(jsonb_build_object('id', l.id, 'aparelho', l.aparelho, 'criada_em', l.criada_em,
                     'ultimo_uso', l.ultimo_uso_em) ORDER BY l.ultimo_uso_em DESC)
                     FROM toada.admin_lembrancas l WHERE l.esquecida_em IS NULL), '[]'::jsonb),
      'sessoes', coalesce((SELECT jsonb_agg(jsonb_build_object('aparelho', s.aparelho, 'criada_em', s.criada_em,
                     'ultimo_uso', s.ultimo_uso_em) ORDER BY s.ultimo_uso_em DESC)
                     FROM toada.admin_sessoes s WHERE s.encerrada_em IS NULL AND s.criada_em > now() - interval '8 hours'
                       AND s.ultimo_uso_em > now() - interval '30 minutes'), '[]'::jsonb),
      'registro', coalesce((SELECT jsonb_agg(jsonb_build_object('em', g.em, 'evento', g.evento, 'aparelho', g.aparelho) ORDER BY g.em DESC)
                     FROM (SELECT * FROM toada.admin_registro ORDER BY em DESC LIMIT 100) g), '[]'::jsonb),
      'chaves', (SELECT jsonb_object_agg(c.chave, jsonb_build_object('ligada', c.ligada, 'mudada_em', c.mudada_em)) FROM toada.admin_chaves c),
      -- O que o Modo profissional mostraria (DEC-052): os protocolos dele aprovados e os que faltam.
      'profissional', jsonb_build_object(
        -- Um título por protocolo: aprovado é o que tem versão vigente; falta é o que está em uso sem nenhuma aprovada.
        'aprovados', coalesce((SELECT jsonb_agg(r.titulo ORDER BY r.titulo) FROM toada.protocolos_vigentes r
                       WHERE r.modo_profissional), '[]'::jsonb),
        'faltam', coalesce((SELECT jsonb_agg(u.titulo ORDER BY u.titulo)
                       FROM (SELECT DISTINCT ON (id) * FROM toada.protocolos WHERE retirado_em IS NULL ORDER BY id, versao_ordem DESC) u
                      WHERE u.modo_profissional AND NOT EXISTS (SELECT 1 FROM toada.protocolos_vigentes v WHERE v.id = u.id)), '[]'::jsonb)));

  ELSE
    RETURN jsonb_build_object('ok', false, 'motivo', 'tela_desconhecida');
  END CASE;
EXCEPTION WHEN invalid_text_representation OR numeric_value_out_of_range THEN
  -- Um id que não é número nem uuid: o mesmo que não achar.
  RETURN jsonb_build_object('ok', false, 'motivo', 'pedido_invalido');
END
$fn$;
COMMENT ON FUNCTION toada.admin_tela(text, jsonb) IS 'Workflow 76 (POST /admin/tela): o que cada tela do administrador mostra. Nunca saúde, conversa nem alerta de uma pessoa (administrador.md, DEC-157); a Segurança só com números somados (sql/024, DEC-180). Só depois da toada.admin_porteiro.';

-- As ações do administrador (workflow 76), recriadas a partir do sql/016: só o publicar_texto muda.
CREATE OR REPLACE FUNCTION toada.admin_acao(p_acao text, p_param jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  p     jsonb := coalesce(p_param, '{}'::jsonb);
  v_q   toada.pessoas%ROWTYPE;
  v_r   jsonb;
  v_n   integer;
  v_t   toada.textos_fixos%ROWTYPE;
BEGIN
  CASE p_acao
  WHEN 'aceitar_pedido', 'recusar_pedido' THEN
    RETURN toada.admin_decidir_pedido((p->>'id')::bigint, p_acao = 'aceitar_pedido');

  WHEN 'pausar', 'reativar', 'mandar_dados', 'excluir_pessoa' THEN
    SELECT * INTO v_q FROM toada.pessoas WHERE id = (p->>'id')::uuid FOR UPDATE;
    IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_pessoa'); END IF;
    IF p_acao = 'pausar' THEN
      -- Só a conta ativa pausa (a de 14 a 17 que espera o responsável segue o relógio dos 90 dias, DEC-143).
      IF v_q.estado <> 'ativa' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'estado_nao_permite'); END IF;
      IF length(trim(coalesce(p->>'motivo', ''))) NOT BETWEEN 1 AND 200 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'motivo_invalido'); END IF;
      UPDATE toada.pessoas SET estado = 'pausada', pausada_em = now(), pausa_motivo = trim(p->>'motivo'), atualizada_em = now() WHERE id = v_q.id;
      INSERT INTO toada.admin_registro (evento) VALUES ('pessoa_pausada');
      RETURN jsonb_build_object('ok', true, 'aviso', jsonb_build_object('tipo', 'pausa', 'para', v_q.email));
    ELSIF p_acao = 'reativar' THEN
      IF v_q.estado <> 'pausada' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'estado_nao_permite'); END IF;
      -- De 14 a 17 sem vínculo confirmado (encerrado durante a pausa), volta a esperar o responsável, nunca ativa.
      UPDATE toada.pessoas
         SET estado = CASE WHEN toada.faixa_etaria(v_q.data_nascimento) = '14-17'
                            AND NOT EXISTS (SELECT 1 FROM toada.vinculos v WHERE v.adolescente_id = v_q.id AND v.estado = 'confirmado')
                           THEN 'aguardando_responsavel' ELSE 'ativa' END,
             pausada_em = NULL, pausa_motivo = NULL, atualizada_em = now()
       WHERE id = v_q.id;
      INSERT INTO toada.admin_registro (evento) VALUES ('pessoa_reativada');
      SELECT estado INTO v_q.estado FROM toada.pessoas WHERE id = v_q.id;
      -- O estado novo vai ao 76 (o texto do e-mail muda quando a conta volta a esperar o responsável) e à tela.
      RETURN jsonb_build_object('ok', true, 'estado', v_q.estado,
               'aviso', jsonb_build_object('tipo', 'reativacao', 'para', v_q.email, 'estado', v_q.estado));
    ELSIF p_acao = 'mandar_dados' THEN
      IF v_q.estado = 'excluindo' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'estado_nao_permite'); END IF;
      INSERT INTO toada.admin_registro (evento) VALUES ('dados_enviados');
      -- Os dados vão só ao e-mail da própria conta (o mesmo arquivo de "Baixar meus dados", DEC-135).
      RETURN jsonb_build_object('ok', true, 'aviso', jsonb_build_object('tipo', 'dados', 'para', v_q.email, 'dados', toada.meus_dados(v_q.id)));
    ELSE
      IF p->>'confirmacao' IS DISTINCT FROM 'EXCLUIR' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'confirmacao_errada'); END IF;
      v_r := toada.pedir_exclusao(v_q.id, 'administrador');
      IF NOT (v_r->>'ok')::boolean THEN RETURN v_r; END IF;
      -- Como no workflow 14: as sessões só saem depois que o e-mail com o "Desfazer" sai (o 76 chama a
      -- toada.encerrar_sessoes); se o e-mail não sai, o 76 desfaz o pedido (toada.desfazer_exclusao).
      INSERT INTO toada.admin_registro (evento) VALUES ('exclusao_pedida');
      RETURN jsonb_build_object('ok', true, 'aviso', jsonb_build_object('tipo', 'exclusao', 'para', v_r->>'email', 'pessoa_id', v_q.id,
               'codigo_desfazer', v_r->>'codigo_desfazer', 'apagar_em', v_r->'apagar_em'));
    END IF;

  WHEN 'resolver_falha', 'reabrir_falha' THEN
    UPDATE toada.falhas SET resolvida_em = CASE WHEN p_acao = 'resolver_falha' THEN now() END
     WHERE id = (p->>'id')::bigint AND (resolvida_em IS NULL) = (p_acao = 'resolver_falha');
    GET DIAGNOSTICS v_n = ROW_COUNT;
    IF v_n = 0 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_falha'); END IF;
    INSERT INTO toada.admin_registro (evento, detalhe) VALUES (CASE WHEN p_acao = 'resolver_falha' THEN 'falha_resolvida' ELSE 'falha_reaberta' END,
      jsonb_build_object('falha', (p->>'id')::bigint));
    RETURN jsonb_build_object('ok', true);

  WHEN 'mudar_preco' THEN
    IF coalesce(p->>'modelo', '') !~ '^[a-z0-9._-]{1,60}$'
       OR coalesce(p->>'entrada', '') !~ '^[0-9]{1,5}(\.[0-9]{1,4})?$' OR coalesce(p->>'saida', '') !~ '^[0-9]{1,5}(\.[0-9]{1,4})?$'
       OR coalesce(p->>'cache', '') !~ '^([0-9]{1,5}(\.[0-9]{1,4})?)?$' THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'preco_invalido');
    END IF;
    INSERT INTO toada.precos_ia (modelo, entrada_por_milhao, saida_por_milhao, cache_por_milhao)
    VALUES (p->>'modelo', (p->>'entrada')::numeric, (p->>'saida')::numeric, nullif(p->>'cache', '')::numeric)
    ON CONFLICT (modelo) DO UPDATE SET entrada_por_milhao = EXCLUDED.entrada_por_milhao, saida_por_milhao = EXCLUDED.saida_por_milhao,
                                       cache_por_milhao = EXCLUDED.cache_por_milhao, mudado_em = now();
    INSERT INTO toada.admin_registro (evento, detalhe) VALUES ('preco_ia_mudado', jsonb_build_object('modelo', p->>'modelo'));
    RETURN jsonb_build_object('ok', true);

  WHEN 'mudar_dolar' THEN
    IF coalesce(p->>'em_real', '') !~ '^[0-9]{1,3}(\.[0-9]{1,4})?$' OR (p->>'em_real')::numeric <= 0 THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'dolar_invalido');
    END IF;
    INSERT INTO toada.dolar (em_real) VALUES ((p->>'em_real')::numeric)
    ON CONFLICT (um) DO UPDATE SET em_real = EXCLUDED.em_real, mudado_em = now();
    INSERT INTO toada.admin_registro (evento) VALUES ('dolar_mudado');
    RETURN jsonb_build_object('ok', true);

  WHEN 'novo_texto' THEN
    -- A versão nova fica como rascunho até "Publicar" (nível 3). Um rascunho por texto e faixa: o novo troca o anterior.
    IF coalesce(p->>'chave', '') !~ '^[a-z0-9_.]{1,80}$' OR coalesce(p->>'faixa', 'todas') NOT IN ('todas', 'adulto', '14_17')
       OR length(coalesce(p->>'texto', '')) NOT BETWEEN 1 AND 20000 THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'texto_invalido');
    END IF;
    SELECT * INTO v_t FROM toada.textos_fixos WHERE chave = p->>'chave' ORDER BY versao DESC LIMIT 1;
    IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_texto'); END IF;
    DELETE FROM toada.textos_fixos WHERE chave = p->>'chave' AND faixa = coalesce(p->>'faixa', 'todas') AND estado = 'rascunho';
    INSERT INTO toada.textos_fixos (chave, versao, tipo, faixa, texto, estado)
    VALUES (p->>'chave', (SELECT coalesce(max(t.versao), 0) + 1 FROM toada.textos_fixos t WHERE t.chave = p->>'chave' AND t.estado = 'publicada'),
            v_t.tipo, coalesce(p->>'faixa', 'todas'), p->>'texto', 'rascunho');
    INSERT INTO toada.admin_registro (evento, detalhe) VALUES ('texto_rascunho', jsonb_build_object('chave', p->>'chave'));
    RETURN jsonb_build_object('ok', true);

  WHEN 'publicar_texto' THEN
    -- Nível 3: digitar o nome do texto (DEC-089).
    SELECT * INTO v_t FROM toada.textos_fixos WHERE id = (p->>'id')::bigint AND estado = 'rascunho' FOR UPDATE;
    IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_rascunho'); END IF;
    IF p->>'confirmacao' IS DISTINCT FROM v_t.chave THEN RETURN jsonb_build_object('ok', false, 'motivo', 'confirmacao_errada'); END IF;
    -- A de todas só sai depois da de 14 a 17, quando a chave tem versão de 14 a 17: senão o adolescente passaria a
    -- receber o texto de adulto, porque a publicada de todas vence o rascunho da faixa (sql/024, toada.texto_fixo).
    IF v_t.faixa = 'todas'
       AND EXISTS (SELECT 1 FROM toada.textos_fixos t WHERE t.chave = v_t.chave AND t.faixa = '14_17')
       AND NOT EXISTS (SELECT 1 FROM toada.textos_fixos t WHERE t.chave = v_t.chave AND t.faixa = '14_17' AND t.estado = 'publicada') THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'publicar_14_17_antes');
    END IF;
    UPDATE toada.textos_fixos SET estado = 'publicada', publicado_em = now() WHERE id = v_t.id;
    INSERT INTO toada.admin_registro (evento, detalhe) VALUES ('texto_publicado', jsonb_build_object('chave', v_t.chave, 'versao', v_t.versao));
    RETURN jsonb_build_object('ok', true);

  WHEN 'esquecer_aparelho' THEN
    UPDATE toada.admin_lembrancas SET esquecida_em = now() WHERE id = (p->>'id')::bigint AND esquecida_em IS NULL;
    GET DIAGNOSTICS v_n = ROW_COUNT;
    IF v_n = 0 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_aparelho'); END IF;
    UPDATE toada.admin_sessoes SET encerrada_em = now() WHERE lembranca_id = (p->>'id')::bigint AND encerrada_em IS NULL;
    INSERT INTO toada.admin_registro (evento) VALUES ('aparelho_esquecido');
    RETURN jsonb_build_object('ok', true);

  WHEN 'mudar_chave' THEN
    IF coalesce(p->>'chave', '') NOT IN ('modo_profissional', 'foto_prato') OR jsonb_typeof(p->'ligar') <> 'boolean' THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'chave_invalida');
    END IF;
    -- O Modo profissional é de nível 3: digitar "Modo profissional" (DEC-052).
    IF p->>'chave' = 'modo_profissional' AND p->>'confirmacao' IS DISTINCT FROM 'Modo profissional' THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'confirmacao_errada');
    END IF;
    UPDATE toada.admin_chaves SET ligada = (p->>'ligar')::boolean, mudada_em = now() WHERE chave = p->>'chave' AND ligada <> (p->>'ligar')::boolean;
    GET DIAGNOSTICS v_n = ROW_COUNT;
    IF v_n > 0 THEN
      INSERT INTO toada.admin_registro (evento, detalhe) VALUES (CASE WHEN (p->>'ligar')::boolean THEN 'chave_ligada' ELSE 'chave_desligada' END,
        jsonb_build_object('chave', p->>'chave'));
    END IF;
    RETURN jsonb_build_object('ok', true);

  ELSE
    RETURN jsonb_build_object('ok', false, 'motivo', 'acao_desconhecida');
  END CASE;
EXCEPTION WHEN invalid_text_representation OR numeric_value_out_of_range THEN
  -- Um id que não é número nem uuid: o mesmo que não achar.
  RETURN jsonb_build_object('ok', false, 'motivo', 'pedido_invalido');
END
$fn$;
COMMENT ON FUNCTION toada.admin_acao(text, jsonb) IS 'Workflow 76 (POST /admin/acao): as ações do administrador, com o registro (só o evento) e, quando há, o aviso por e-mail que o 76 manda. Só depois da toada.admin_porteiro (DEC-157). O publicar_texto da faixa todas espera a de 14 a 17 da mesma chave (sql/024).';

-- ---------------------------------------------------------------------------------------------------------------
-- 9. Os meus dados e o apagar com os textos mostrados (as do sql/022, mais a textos_mostrados; o resto fica igual)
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
                            WHERE a.pessoa_id = p.id AND a.motivo <> 'imc_idade'), '[]'::jsonb),
      -- Os textos fixos de uma vez que a pessoa já viu (sql/024).
      'textos_mostrados', coalesce((SELECT jsonb_agg(jsonb_build_object('chave', x.chave, 'mostrado_em', x.mostrado_em) ORDER BY x.mostrado_em, x.chave)
                                      FROM toada.textos_mostrados x WHERE x.pessoa_id = p.id), '[]'::jsonb)),
    'aparelhos', coalesce((SELECT jsonb_agg(jsonb_build_object('aparelho', s.aparelho, 'criada_em', s.criada_em, 'ultimo_uso_em', s.ultimo_uso_em,
                                                                'vale_ate', s.vale_ate, 'encerrada_em', s.encerrada_em) ORDER BY s.criada_em DESC)
                             FROM toada.sessoes s WHERE s.pessoa_id = p.id), '[]'::jsonb))
  FROM toada.pessoas p
 WHERE p.id = p_pessoa
   AND (p.estado <> 'excluindo'
        OR EXISTS (SELECT 1 FROM toada.exclusoes e WHERE e.pessoa_id = p.id AND e.pedida_por = 'responsavel'
                    AND e.desfeita_em IS NULL AND e.apagada_em IS NULL AND e.apagar_em > now()));
$fn$;
COMMENT ON FUNCTION toada.meus_dados(uuid) IS 'Workflow 13: tudo o que o Toada guarda da pessoa (conta, perfil com o histórico, consentimentos com o histórico, o vínculo com o responsável e a autorização que ele aceitou, o tempo de uso por aparelho, as metas com o histórico, as medidas, as lesões, o histórico de peso, os alertas de segurança, os textos fixos de uma vez já vistos e os aparelhos), para baixar. Sem hash de token nem de código. Cada grupo acrescenta as suas tabelas (DEC-135, DEC-137, DEC-140, DEC-145, DEC-174, DEC-175, DEC-180).';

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
COMMENT ON FUNCTION toada.apagar_perfil(uuid, text) IS 'Workflow 11: apaga, a pedido da pessoa, a saúde, as pesagens, o corpo, os objetivos (com as experiências), as metas (com as escolhidas e o histórico) ou tudo isso, sempre com o histórico da parte. A saúde leva também as lesões, o histórico de peso, os textos de uma vez já vistos (sql/024) e os alertas que já saíram (o que vale fica até sair, contado em alertas_mantidos); o corpo leva as medidas. Qualquer parte leva junto as metas do dia e o histórico delas (contas feitas com ela). A conta continua; a exclusão da conta inteira é o workflow 14.';

-- ---------------------------------------------------------------------------------------------------------------
-- 10. Ninguém de fora: o app só chega ao banco pelo n8n (DEC-098)
-- ---------------------------------------------------------------------------------------------------------------
REVOKE ALL ON TABLE toada.textos_mostrados, toada.eventos_seguranca FROM PUBLIC;
REVOKE ALL ON FUNCTION toada.texto_normalizado(text, boolean), toada.texto_fixo(text, text), toada.sinais_de_risco(text, text),
  toada.conferir_proposta(uuid, jsonb), toada.sinais_seguranca(), toada.conferir_seguranca(uuid, jsonb),
  toada.buscar_base(text, text, integer), toada.admin_seguranca(), toada.admin_tela(text, jsonb), toada.admin_acao(text, jsonb),
  toada.meus_dados(uuid), toada.apagar_perfil(uuid, text), toada.regiao_da_dor(text) FROM PUBLIC;
