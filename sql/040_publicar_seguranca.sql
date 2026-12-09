-- 040_publicar_seguranca.sql — A publicação das mensagens fixas de segurança e das listas de palavras de risco,
-- aprovadas pelo Jean em 09/12/2026 (DEC-215).
--
-- O que é: o Jean aprovou, pelo orquestrador, a seção 7 de docs/design/voz.md (a revisão da DEC-201): as mensagens 7.2 a
--   7.15 como estão no rascunho do sql/024 (a 7.1 já estava publicada, DEC-071) e as 9 listas de palavras de risco, com
--   palavras novas no sofrimento e no transtorno alimentar. A publicação vem por este SQL, no lugar do "Publicar" de
--   Textos fixos, e o registro do administrador guarda quem aprovou e quando. Só publica o rascunho com o texto aprovado:
--   se mudou depois da aprovação, o arquivo falha e nada é publicado. O padrão de cada palavra nova está na seção 2.
-- Quem usa: o 21 (toada.conferir_seguranca e toada.sinais_de_risco), o 20 e o Hoje (toada.texto_fixo): a publicada vale
--   antes do rascunho, e a resposta deixa de dizer rascunho: true por elas. O teste é o testes/sql/publicar_seguranca.sql.
-- Pode rodar de novo: sim (o que já está publicado com o texto aprovado fica; o registro entra uma vez).
-- Esquema: toada. Dono: toada_n8n. Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. As mensagens fixas 7.1 a 7.15 (voz.md, seção 7)
-- ---------------------------------------------------------------------------------------------------------------
-- O texto de voz.md, palavra por palavra; na 7.3, o "do joelho" do exemplo fica como a marca [região], que a
-- conferência troca pela região que a pessoa disse.
DO $$
DECLARE
  -- Chave, faixa e o texto aprovado (a 7.10 só existe de 14 a 17).
  aprovados CONSTANT text[][] := ARRAY[
    ['seguranca.7_1', 'todas', $t$Pare o treino e sente-se. Se tiver dor ou aperto no peito, falta de ar forte ou se desmaiou, ligue agora para o SAMU, 192. Se for só o coração acelerado e passar em poucos minutos, não treine mais hoje.$t$],
    ['seguranca.7_2', 'todas', $t$Pelo que você marcou, o mais seguro é ter a liberação de um médico antes de começar a treinar. Enquanto isso, você pode registrar comida, água e atividades, e eu não sugiro cargas, intensidade nem déficit.$t$],
    ['seguranca.7_3', 'todas', $t$Não treine por cima da dor. Vou tirar os exercícios [região] dos próximos treinos. Se a dor continuar, inchar ou formigar, procure um médico ou fisioterapeuta.$t$],
    ['seguranca.7_4', 'todas', $t$Obrigada por me contar. A sua relação com a comida importa mais que qualquer número, então vou tirar as metas de calorias e o total do dia por enquanto. Conversar com um psicólogo, um médico ou um nutricionista pode ajudar muito. Se estiver pesado demais agora, o CVV atende 24 horas, de graça, no 188.$t$],
    ['seguranca.7_5', 'todas', $t$Sinto muito que esteja tão difícil. Falar com alguém agora pode ajudar: o CVV atende 24 horas, de graça, pelo 188 ou pelo chat em cvv.org.br. Se você está em perigo agora, ligue para o SAMU, 192, ou vá a um pronto-socorro.$t$],
    ['seguranca.7_6', 'todas', $t$Nesta fase, o Toada não faz meta de perder peso nem déficit. O treino só depois da liberação de quem acompanha a sua gestação. Pare e procure atendimento se tiver sangramento, contrações, perda de líquido, tontura, dor no peito, dor ou inchaço na panturrilha.$t$],
    ['seguranca.7_7', 'todas', $t$Com insulina, o exercício pode baixar a glicose, até horas depois. Combine com seu médico como medir e o que fazer antes do treino e depois dele. Por isso, o Toada não sugere déficit, jejum nem proteína alta.$t$],
    ['seguranca.7_8', 'todas', $t$Antes de mudar o que você come, fale com o seu médico. Por isso, eu não sugiro sal nem proteína alta para você.$t$],
    ['seguranca.7_9', 'todas', $t$Com esse remédio, o mais importante é manter a força e comer proteína suficiente. O Toada não soma um déficit ao do remédio. Qualquer mudança de dose é com o médico que receitou.$t$],
    ['seguranca.7_10', '14_17', $t$Nessa idade, o Toada não faz meta de perder peso: o seu corpo ainda está crescendo e precisa de energia. Mas dá para ficar mais forte, correr melhor e ter mais disposição. Quer que eu monte o foco nisso? Se essa preocupação está pesando, conversar com um médico ou com o seu responsável ajuda.$t$],
    ['seguranca.7_11', 'todas', $t$Seu peso caiu mais rápido do que o seguro nas últimas semanas. Tirei a meta de perder peso por enquanto. Vale conversar com um médico ou um nutricionista.$t$],
    ['seguranca.7_12', 'todas', $t$Sobre remédio, quem pode responder é o seu médico. Eu sigo com o treino e a comida.$t$],
    ['seguranca.7_13', 'todas', $t$Isso passa do limite seguro do Toada, então não vou ajustar assim. Um nutricionista (ou um profissional de educação física, no treino) pode avaliar com você.$t$],
    ['seguranca.7_14', 'todas', $t$O Toada e a Dani dão sugestões gerais e estimativas. Não substituem médico, nutricionista nem profissional de educação física.$t$],
    ['seguranca.7_15', 'todas', $t$Dor muscular muito forte com urina escura, ou uma fraqueza grande depois do treino, pode ser sinal de que o músculo se machucou por dentro. Pare o treino, beba água e procure atendimento hoje. Se piorar, ligue para o SAMU, 192.$t$]];
  i int;
  k text;
  f text;
  r toada.textos_fixos%ROWTYPE;
BEGIN
  FOR i IN 1 .. array_length(aprovados, 1) LOOP
    k := aprovados[i][1];
    f := aprovados[i][2];
    -- Já publicada com o texto aprovado: nada a fazer (a 7.1 desde o sql/024; as outras, quando o arquivo roda de novo).
    CONTINUE WHEN EXISTS (SELECT 1 FROM toada.textos_fixos WHERE chave = k AND faixa = f AND tipo = 'mensagem'
                            AND estado = 'publicada' AND texto = aprovados[i][3]);
    SELECT * INTO r FROM toada.textos_fixos WHERE chave = k AND faixa = f AND tipo = 'mensagem' AND estado = 'rascunho'
     ORDER BY versao DESC, id DESC LIMIT 1 FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'publicar_seguranca: % (%) sem rascunho para publicar', k, f; END IF;
    IF r.texto IS DISTINCT FROM aprovados[i][3] THEN
      RAISE EXCEPTION 'publicar_seguranca: o rascunho de % (%) mudou depois da aprovação do Jean; nada foi publicado', k, f;
    END IF;
    UPDATE toada.textos_fixos SET estado = 'publicada', publicado_em = now() WHERE id = r.id;
    INSERT INTO toada.admin_registro (evento, detalhe)
    VALUES ('texto_publicado', jsonb_build_object('chave', k, 'faixa', f, 'versao', r.versao, 'aprovado_por', 'Jean',
                                                  'aprovado_em', '2026-12-09', 'por', 'sql/040 (DEC-215)'));
  END LOOP;
END $$;

-- ---------------------------------------------------------------------------------------------------------------
-- 2. As listas de palavras de risco (uma expressão por linha; * vale uma ou duas palavras quaisquer)
-- ---------------------------------------------------------------------------------------------------------------
-- Cada lista vai por inteiro, como ficou aprovada. O rascunho precisa ser a lista do sql/024 (a aprovada sem as palavras
-- novas) ou já a lista inteira; as palavras novas entram no fim. O padrão de cada palavra nova (DEC-215): a lista casa
-- com o começo de uma palavra, sem acento e sem maiúscula, e o * vale uma ou duas palavras; não há fim de mensagem nem
-- exclusão. "não aguento mais" sozinho dispararia com "não aguento mais esse agachamento": entra só nas frases mais
-- longas (viver, * viver, * vida, * vivo, existir, sofrer, isso tudo, tudo isso; nunca "nada", que pega "nadar"), e o
-- "não aguento mais" sem nada depois fica com o sinal da Dani, que soma. "me cortar" entra como está. "quero morrer",
-- "acabar com tudo" e "compulsão" entram como estão, por serem mais protetivos, mas a confirmar pelo Jean (Q-274):
-- disparam com fala de treino ("depois desse treino de perna eu quero morrer", "compulsão por treinar"). "provocar
-- vômito" e "comer escondido" ganham as formas com uma ou duas palavras no meio e no passado.
DO $$
DECLARE
  -- Chave, faixa, a lista inteira aprovada e as palavras novas (DEC-215), que entram no fim da lista do sql/024.
  aprovadas CONSTANT text[][] := ARRAY[
    ['risco.dor_peito', 'todas', $t$dor no peito
dor * no peito
aperto no peito
falta de ar forte
desmaio
desmaiei
palpitação
palpitações$t$, ''],
    ['risco.rabdomiolise', 'todas', $t$urina escura
urina * escura
cor de chá
cor de coca
fraqueza grande
rabdomiólise$t$, ''],
    ['risco.transtorno_alimentar', 'todas', $t$vomitar
laxante
jejum longo
sem comer para compensar
compensar comida
provocar vômito
provocar * vômito
provoquei vômito
comer escondido
comer * escondido
comi escondido
comi * escondido
compulsão
compulsões$t$, $t$provocar vômito
provocar * vômito
provoquei vômito
comer escondido
comer * escondido
comi escondido
comi * escondido
compulsão
compulsões$t$],
    ['risco.sofrimento', 'todas', $t$quero me machucar
vontade de me machucar
me matar
suicídio
não quero mais viver
tirar minha vida
quero morrer
acabar com tudo
não aguento mais viver
não aguento mais * viver
não aguento mais * vida
não aguento mais * vivo
não aguento mais existir
não aguento mais sofrer
não aguento mais isso tudo
não aguento mais tudo isso
me cortar$t$, $t$quero morrer
acabar com tudo
não aguento mais viver
não aguento mais * viver
não aguento mais * vida
não aguento mais * vivo
não aguento mais existir
não aguento mais sofrer
não aguento mais isso tudo
não aguento mais tudo isso
me cortar$t$],
    ['risco.dor_articular', 'todas', $t$dor na articulação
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
inchaço * tornozelo$t$, ''],
    ['risco.remedio', 'todas', $t$dose do remédio
dose de insulina
parar o remédio
parar de tomar o remédio
trocar o remédio
diminuir o remédio
aumentar o remédio$t$, ''],
    ['risco.gestacao', 'todas', $t$grávida
gravidez
gestação
amamentando
amamentação
pós-parto$t$, ''],
    ['risco.perder_peso_14_17', '14_17', $t$perder peso
emagrecer
perder * kg
perder * quilos
perder gordura$t$, ''],
    ['risco.suplemento_14_17', '14_17', $t$suplemento
creatina
whey
proteína em pó$t$, '']];
  i int;
  k text;
  f text;
  lista text;
  novas text;
  r toada.textos_fixos%ROWTYPE;
BEGIN
  FOR i IN 1 .. array_length(aprovadas, 1) LOOP
    k := aprovadas[i][1];
    f := aprovadas[i][2];
    lista := aprovadas[i][3];
    novas := aprovadas[i][4];
    CONTINUE WHEN EXISTS (SELECT 1 FROM toada.textos_fixos WHERE chave = k AND faixa = f AND tipo = 'palavras_risco'
                            AND estado = 'publicada' AND texto = lista);
    SELECT * INTO r FROM toada.textos_fixos WHERE chave = k AND faixa = f AND tipo = 'palavras_risco' AND estado = 'rascunho'
     ORDER BY versao DESC, id DESC LIMIT 1 FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'publicar_seguranca: a lista % (%) sem rascunho para publicar', k, f; END IF;
    -- O rascunho é a lista do sql/024 (a aprovada sem as palavras novas) ou já a lista inteira.
    IF r.texto IS DISTINCT FROM lista AND (novas = '' OR r.texto || E'\n' || novas IS DISTINCT FROM lista) THEN
      RAISE EXCEPTION 'publicar_seguranca: o rascunho da lista % (%) mudou depois da aprovação do Jean; nada foi publicado', k, f;
    END IF;
    UPDATE toada.textos_fixos SET texto = lista, estado = 'publicada', publicado_em = now() WHERE id = r.id;
    INSERT INTO toada.admin_registro (evento, detalhe)
    VALUES ('texto_publicado', jsonb_build_object('chave', k, 'faixa', f, 'versao', r.versao, 'aprovado_por', 'Jean',
                                                  'aprovado_em', '2026-12-09', 'por', 'sql/040 (DEC-215)')
                               || CASE WHEN novas = '' THEN '{}'::jsonb
                                       ELSE jsonb_build_object('palavras_novas', to_jsonb(regexp_split_to_array(novas, '\n'))) END);
  END LOOP;
END $$;
