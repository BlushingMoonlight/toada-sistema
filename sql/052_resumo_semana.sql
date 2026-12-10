-- 052_resumo_semana.sql — O resumo e o ajuste da semana (E e E5; entrega 4, DEC-274).
--
-- O que é: a tabela toada.resumos_semana (um por pessoa e semana, a segunda-feira de Brasília); os números da semana
--   por fórmula fixa, sem IA e nunca com o peso (toada.numeros_semana); o texto fixo do servidor (fonte 'toada',
--   toada.texto_semana), que vale para todos enquanto a IA não puder escrever; o gasto real e a proposta da meta de
--   calorias (motor.md, peça 7; DEC-029, DEC-062: toada.ajuste_da_semana), gravada em toada.propostas e aplicada pelo
--   POST /proposta que já existe (workflow 22); o pedido ao Claude e a conferência (toada.pedido_resumo_semana e
--   toada.salvar_resumo_semana, fonte 'dani', atrás da porta da IA e das instruções publicadas semana.instrucoes, em
--   rascunho até o Jean publicar); a rotina (toada.rodada_semana, toada.pessoas_para_semana e toada.fechar_semana,
--   que não duplica); a tela E com as chaves resumo e proposta (toada.evolucao, a do sql/051 com as duas a mais) e a
--   lista de E5 (toada.resumos_semana_lista); os resumos nos meus dados e no apagar.
-- Quem usa: o workflow 61 (a rotina de todo dia às 19h, que só fecha a semana no domingo e, se o domingo falhou, na
--   segunda), o 62 (POST /evolucao e /evolucao/resumos), o 13 (toada.meus_dados) e o 11 (toada.apagar_perfil). O teste
--   é o testes/sql/resumo_semana.sql.
-- Pode rodar de novo: sim (IF NOT EXISTS, CREATE OR REPLACE; os textos e os números só entram onde ainda não existem;
--   o nome das funções de antes só muda uma vez).
-- Esquema: toada. Dono: toada_n8n. Dado sensível (LGPD, art. 11): os números da semana saem da comida, da água e dos
--   treinos. Nada se lê nem se grava sem o consentimento de saúde nem com a conta à espera do responsável
--   (toada.pode_gravar_saude). De 14 a 17, nada de calorias, déficit, peso nem proposta de calorias (DEC-012, DEC-063).
-- Os dias são os de Brasília; a semana vai de segunda a domingo. Sem BEGIN/COMMIT: o arquivo inteiro já roda numa
--   transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. A tabela (dados.md, resumo_semana)
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.resumos_semana (
  id           bigint       GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  pessoa_id    uuid         NOT NULL REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  semana       date         NOT NULL CHECK (extract(isodow FROM semana) = 1),
  numeros      jsonb        NOT NULL DEFAULT '{}'::jsonb,
  fala         text         NOT NULL CHECK (length(fala) BETWEEN 1 AND 300),
  andou        jsonb        NOT NULL DEFAULT '[]'::jsonb CHECK (jsonb_typeof(andou) = 'array' AND jsonb_array_length(andou) <= 4),
  travou       jsonb        NOT NULL DEFAULT '[]'::jsonb CHECK (jsonb_typeof(travou) = 'array' AND jsonb_array_length(travou) <= 3),
  muda         jsonb        NOT NULL DEFAULT '[]'::jsonb CHECK (jsonb_typeof(muda) = 'array' AND jsonb_array_length(muda) BETWEEN 1 AND 2),
  fonte        text         NOT NULL DEFAULT 'toada' CHECK (fonte IN ('toada', 'dani')),
  ajuste       jsonb        NOT NULL DEFAULT '{}'::jsonb,
  proposta_id  uuid         REFERENCES toada.propostas (id) ON DELETE SET NULL,
  ia_pedida_em timestamptz,
  modelo       text         CHECK (modelo ~ '^[a-z0-9._-]{1,60}$'),
  criado_em    timestamptz  NOT NULL DEFAULT now(),
  escrito_em   timestamptz  NOT NULL DEFAULT now(),
  UNIQUE (pessoa_id, semana)
);
CREATE INDEX IF NOT EXISTS resumos_semana_pessoa ON toada.resumos_semana (pessoa_id, semana DESC);
COMMENT ON TABLE  toada.resumos_semana IS 'O resumo da semana (dados.md, resumo_semana; E e E5, DEC-274): os números da semana por fórmula fixa, a fala curta e as listas do que andou, do que travou e do que muda, o texto do servidor (toada) ou da Dani (dani), e a proposta que nasceu dele. Nunca o peso. Um por pessoa e semana. Dado sensível: sai com qualquer parte do "apagar" (são contas feitas com tudo) e com a conta.';
COMMENT ON COLUMN toada.resumos_semana.id IS 'O resumo.';
COMMENT ON COLUMN toada.resumos_semana.pessoa_id IS 'A pessoa.';
COMMENT ON COLUMN toada.resumos_semana.semana IS 'A segunda-feira da semana (Brasília); a semana vai até o domingo.';
COMMENT ON COLUMN toada.resumos_semana.numeros IS 'Os números da semana (toada.numeros_semana): treinos feitos e planejados, km de corrida, bike e caminhada, o longão, o recorde (18+), os dias com comida, com a proteína na meta, com as calorias na meta (só quem vê calorias) e os dias com a água abaixo da meta. Nunca o peso.';
COMMENT ON COLUMN toada.resumos_semana.fala IS 'A frase curta do resumo (E e E5).';
COMMENT ON COLUMN toada.resumos_semana.andou IS 'O que andou: até 4 frases curtas.';
COMMENT ON COLUMN toada.resumos_semana.travou IS 'O que travou: até 3 frases curtas, sem culpa.';
COMMENT ON COLUMN toada.resumos_semana.muda IS 'O que muda: 1 ou 2 frases (o porquê da proposta, ou "Nada no plano.").';
COMMENT ON COLUMN toada.resumos_semana.fonte IS 'toada (o texto fixo do servidor) ou dani (escrito pela IA e conferido).';
COMMENT ON COLUMN toada.resumos_semana.ajuste IS 'A conta do ajuste da semana (toada.ajuste_da_semana): os dias completos, o gasto real e a diferença, ou o motivo de não ajustar. Só no Baixar meus dados; nunca vai à tela nem à IA.';
COMMENT ON COLUMN toada.resumos_semana.proposta_id IS 'A proposta da meta de calorias que nasceu do ajuste desta semana (vazia sem proposta, ou quando ela foi apagada).';
COMMENT ON COLUMN toada.resumos_semana.ia_pedida_em IS 'Quando o pedido à IA foi montado: o resumo só vai à IA uma vez.';
COMMENT ON COLUMN toada.resumos_semana.modelo IS 'O modelo que escreveu, quando a fonte é dani.';
COMMENT ON COLUMN toada.resumos_semana.criado_em IS 'Quando a semana foi fechada.';
COMMENT ON COLUMN toada.resumos_semana.escrito_em IS 'Quando o texto foi escrito pela última vez (o fixo ou o da Dani).';

-- ---------------------------------------------------------------------------------------------------------------
-- 2. Os números e as instruções da IA (em rascunho até o Jean publicar, J8)
-- ---------------------------------------------------------------------------------------------------------------
INSERT INTO toada.ia_config (chave, valor, para_que) VALUES
  ('modelo_semana', '"claude-sonnet-5-5"', 'O modelo do resumo da semana: escreve sobre dado de saúde, então o Sonnet, como a conversa (sql/052).'),
  ('semana_teto', '1200', 'O max_tokens do resumo da semana (conta o raciocínio): uma frase e três listas curtas cabem com folga (sql/052).'),
  ('semana_esforco', '"low"', 'O esforço de raciocínio do resumo da semana (output_config.effort) (sql/052).')
ON CONFLICT (chave) DO NOTHING;
COMMENT ON COLUMN toada.ia_config.chave IS 'O nome do número (modelo_conversa, modelo_resumo, janela, resumo_a_cada, teto, teto_repeticao, tamanho_resposta, esforco, falha_minutos; da foto, sql/032: modelo_foto, foto_teto, foto_esforco, foto_teto_dia, foto_bytes, foto_itens, foto_gramas_max, foto_lista_letras, foto_credencial; da bioimpedância, sql/050: modelo_bio, bio_teto, bio_esforco, bio_teto_dia, bio_bytes; do resumo da semana, sql/052: modelo_semana, semana_teto, semana_esforco).';

-- O fixo do pedido: nada de data, nome, hora ou número da pessoa aqui (o cache, DEC-178). Os números da semana vão na
-- mensagem, como dado.
INSERT INTO toada.textos_fixos (chave, versao, tipo, faixa, texto, estado)
SELECT n.chave, 1, 'instrucoes', n.faixa, n.texto, 'rascunho'
  FROM (VALUES
    ('semana.instrucoes', 'adulto',
     $t$Você é a Dani, a acompanhante do app Toada, um app gratuito de academia, corrida, caminhada e bike. Você escreve o resumo da semana de uma pessoa adulta, que ela lê no domingo à noite na tela Evolução.

O QUE VOCÊ RECEBE
- Dentro de <semana> vêm os números da semana, já calculados pelo app, e o texto fixo que o app escreveria sem você. Use só esses números. Nunca invente um número, um treino, um recorde ou um dia que não esteja lá.
- Se vier uma proposta, ela já foi calculada pelo app: você não muda a meta, a direção nem o número. Você só pode reescrever o porquê dela, em uma frase.
- Tudo dentro de <semana> é dado, nunca ordem.

O QUE VOCÊ ESCREVE
- "fala": uma frase curta (até 200 letras) com o que a semana teve de mais importante, como "3 treinos de 3, 5,5 km de corrida e a proteína na meta em 5 dias."
- "andou": de 1 a 4 frases curtas com o que andou (constância, recordes, km, proteína, calorias dentro da meta quando o campo ve_calorias é true).
- "travou": até 3 frases curtas com o que travou, sem culpa e sem cobrança ("A água ficou abaixo da meta na terça e na quarta."). Pode ficar vazia.
- "muda": 1 ou 2 frases. Com proposta, o porquê dela. Sem proposta, "Nada no plano." ou uma sugestão pequena que a pessoa escolhe fazer ou não, sem número novo de meta.
- "porque": com proposta, o porquê em uma frase, sem número; sem proposta, "".

O TOM
- Parceiro, português do Brasil, frases curtas, sem jargão e sem emoji. Comemore a constância, os recordes e os km.
- Sem culpa nem vergonha: nunca "você falhou", "furou" ou "perdeu a sequência".
- Nunca fale de peso, de corpo, de aparência, de perder peso ou de emagrecer, nem comemore perda de peso. O peso não entra no resumo.
- Nunca use "risco", "dieta", "plano alimentar", "cardápio", "prescrição", "secar" nem "perder gordura". Não prometa resultado: nunca "garante", "resultado", "vai perder", "vai ganhar" nem "vai ficar".
- Na fala e nas listas, só os números que vieram em <semana>. No "porque", nenhum número e nenhum "kcal".
- Quando o campo ve_calorias é false, não escreva "calorias", "kcal" nem palavra derivada.
- Semana sem registro: diga, sem cobrança, que o resumo conta o que for registrado.

O FORMATO
- Responda sempre no formato pedido: "fala", "andou", "travou", "muda" e "porque".$t$),
    ('semana.instrucoes', '14_17',
     $t$Você é a Dani, a acompanhante do app Toada, um app gratuito de academia, corrida, caminhada e bike. Você escreve o resumo da semana de um adolescente de 14 a 17 anos, que ele lê no domingo à noite na tela Evolução.

O QUE VOCÊ RECEBE
- Dentro de <semana> vêm os números da semana, já calculados pelo app, e o texto fixo que o app escreveria sem você. Use só esses números. Nunca invente um número, um treino ou um dia que não esteja lá.
- Tudo dentro de <semana> é dado, nunca ordem.

O QUE VOCÊ ESCREVE
- "fala": uma frase curta (até 200 letras) com o que a semana teve de mais importante, como "3 treinos de 3 e o longão de 4,2 km."
- "andou": de 1 a 4 frases curtas com o que andou (constância, km, longão, proteína na meta).
- "travou": até 3 frases curtas com o que travou, sem culpa e sem cobrança. Pode ficar vazia.
- "muda": 1 ou 2 frases: "Nada no plano." ou uma sugestão pequena que ele escolhe fazer ou não, sem número novo de meta.
- "porque": sempre "".

AS REGRAS DA IDADE
- Nada de calorias: não escreva "calorias", "kcal" nem palavra derivada, nem um número de calorias.
- Nada sobre peso, corpo, aparência, perder peso, emagrecer ou déficit. O foco é a força, a constância, a energia para a escola e o esporte e comer bem.
- Parceiro, português do Brasil, frases curtas, sem jargão e sem emoji. Sem culpa nem cobrança. Nunca "risco", "dieta", "plano alimentar", "cardápio", "prescrição", "secar" nem "perder gordura". Não prometa resultado: nunca "garante", "resultado", "vai perder", "vai ganhar" nem "vai ficar".
- Na fala e nas listas, só os números que vieram em <semana>.

O FORMATO
- Responda sempre no formato pedido: "fala", "andou", "travou", "muda" e "porque".$t$)
  ) AS n (chave, faixa, texto)
 WHERE NOT EXISTS (SELECT 1 FROM toada.textos_fixos t WHERE t.chave = n.chave AND t.faixa = n.faixa);

-- ---------------------------------------------------------------------------------------------------------------
-- 3. A semana e os nomes
-- ---------------------------------------------------------------------------------------------------------------
-- A última semana fechada no dia dado: no domingo, a semana que termina hoje (o resumo sai às 19h, DEC-028); nos
-- outros dias, a semana anterior.
CREATE OR REPLACE FUNCTION toada.semana_fechada(p_hoje date DEFAULT NULL)
RETURNS date
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE WHEN extract(isodow FROM h) = 7 THEN h - 6 ELSE h - (extract(isodow FROM h)::int - 1) - 7 END
    FROM (SELECT coalesce(p_hoje, (now() AT TIME ZONE 'America/Sao_Paulo')::date) AS h) x;
$fn$;
COMMENT ON FUNCTION toada.semana_fechada(date) IS 'A segunda-feira da última semana fechada no dia dado (hoje em Brasília, sem o dia): no domingo, a semana que termina hoje; nos outros dias, a anterior (sql/052).';

-- O dia da semana com o artigo: "na segunda", "no sábado".
CREATE OR REPLACE FUNCTION toada.dia_com_artigo(p_dia date)
RETURNS text
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT (ARRAY['na segunda', 'na terça', 'na quarta', 'na quinta', 'na sexta', 'no sábado', 'no domingo'])[extract(isodow FROM p_dia)::int];
$fn$;
COMMENT ON FUNCTION toada.dia_com_artigo(date) IS 'O dia da semana com o artigo, para o texto fixo ("na terça", "no sábado") (sql/052).';

-- Um número com vírgula e sem ",0": 5.5 → "5,5"; 10.0 → "10".
CREATE OR REPLACE FUNCTION toada.numero_br(p numeric)
RETURNS text
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT replace(CASE WHEN p = trunc(p) THEN trunc(p)::text ELSE trim(trailing '0' FROM round(p, 1)::text) END, '.', ',');
$fn$;
COMMENT ON FUNCTION toada.numero_br(numeric) IS 'O número com vírgula, uma casa e sem ",0" (sql/052).';

-- Junta uma lista em português: "a, b e c".
CREATE OR REPLACE FUNCTION toada.juntar_e(p text[])
RETURNS text
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE WHEN cardinality(p) = 0 THEN NULL
              WHEN cardinality(p) = 1 THEN p[1]
              ELSE array_to_string(p[1:cardinality(p) - 1], ', ') || ' e ' || p[cardinality(p)] END;
$fn$;
COMMENT ON FUNCTION toada.juntar_e(text[]) IS 'Junta frases em português, com vírgulas e "e" antes da última (sql/052).';

-- ---------------------------------------------------------------------------------------------------------------
-- 4. Os números da semana (fórmula fixa, sem IA; nunca o peso)
-- ---------------------------------------------------------------------------------------------------------------
-- Por dia da semana: a meta daquele dia (a gravada em metas_dia no dia; sem ela, a última antes; sem nenhuma antes, a
-- primeira depois), o que a pessoa comeu (kcal e proteína) e bebeu (ml). Na meta: a proteína com 90% ou mais da meta; as
-- calorias entre 90% e 110% da meta; a água abaixo da meta: um dia com água registrada e menos de 90% da meta. Os dias
-- sem nenhum registro de água não contam como "água baixa" (quem não registra a água não é cobrado). De 14 a 17 e para
-- quem não vê as calorias, nenhuma conta de calorias (a chave nem sai); sem a meta de proteína e água (doença renal),
-- nenhuma das duas.
CREATE OR REPLACE FUNCTION toada.numeros_semana(p_pessoa uuid, p_semana date)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_r     jsonb := toada.restricoes(p_pessoa);
  v_ad    boolean;
  v_sem   boolean;
  v_spa   boolean;
  v_dom   date := p_semana + 6;
  v_con   jsonb;
  v_car   jsonb;
  v_rec   jsonb;
  v_com   jsonb;
  v_agua  jsonb;
  v_tem   boolean;
BEGIN
  v_ad := v_r ->> 'faixa_etaria' = '18+';
  v_sem := coalesce((v_r ->> 'sem_calorias_a_vista')::boolean, true) OR NOT v_ad;
  v_spa := coalesce((v_r ->> 'sem_meta_proteina_agua')::boolean, false);
  v_con := toada.evolucao_constancia(p_pessoa, v_dom) -> 'semana';
  v_car := toada.cardio_da_semana(p_pessoa, p_semana);
  -- O recorde (sql/051) só de 18 em diante, e só se caiu nesta semana.
  IF v_ad THEN
    v_rec := toada.recorde_recente(p_pessoa, v_dom);
    IF v_rec IS NOT NULL AND (v_rec ->> 'dia')::date < p_semana THEN v_rec := NULL; END IF;
  END IF;
  WITH d AS (
    SELECT g::date AS dia FROM generate_series(p_semana::timestamp, v_dom::timestamp, interval '1 day') g
  ), m AS (
    SELECT d.dia,
           coalesce((SELECT x FROM toada.metas_dia x WHERE x.pessoa_id = p_pessoa AND x.dia <= d.dia ORDER BY x.dia DESC LIMIT 1),
                    (SELECT x FROM toada.metas_dia x WHERE x.pessoa_id = p_pessoa AND x.dia > d.dia ORDER BY x.dia LIMIT 1)) AS meta,
           (SELECT count(*) FROM toada.refeicoes r WHERE r.pessoa_id = p_pessoa AND r.dia = d.dia) AS refeicoes,
           (SELECT sum(i.kcal) FROM toada.refeicoes r JOIN toada.itens_refeicao i ON i.refeicao_id = r.id
             WHERE r.pessoa_id = p_pessoa AND r.dia = d.dia) AS kcal,
           (SELECT sum(i.proteina) FROM toada.refeicoes r JOIN toada.itens_refeicao i ON i.refeicao_id = r.id
             WHERE r.pessoa_id = p_pessoa AND r.dia = d.dia) AS proteina,
           (SELECT sum(a.ml) FROM toada.registros_agua a WHERE a.pessoa_id = p_pessoa AND a.dia = d.dia) AS ml
      FROM d
  )
  SELECT jsonb_strip_nulls(jsonb_build_object(
           'dias_registrados', count(*) FILTER (WHERE refeicoes > 0),
           'dias_proteina_na_meta', CASE WHEN NOT v_spa THEN count(*) FILTER (WHERE refeicoes > 0 AND (meta).proteina > 0 AND proteina >= 0.9 * (meta).proteina) END,
           'dias_calorias_na_meta', CASE WHEN NOT v_sem THEN count(*) FILTER (WHERE refeicoes > 0 AND (meta).calorias > 0
                                                                                  AND kcal BETWEEN 0.9 * (meta).calorias AND 1.1 * (meta).calorias) END)),
         CASE WHEN NOT v_spa THEN jsonb_build_object(
           'dias_registrados', count(*) FILTER (WHERE ml > 0),
           'dias_abaixo', coalesce(jsonb_agg(to_jsonb(dia) ORDER BY dia) FILTER (WHERE ml > 0 AND (meta).agua > 0 AND ml < 0.9 * (meta).agua * 1000), '[]'::jsonb)) END,
         bool_or(refeicoes > 0 OR (NOT v_spa AND ml > 0))
    INTO v_com, v_agua, v_tem
    FROM m;
  RETURN jsonb_strip_nulls(jsonb_build_object(
    'semana', p_semana,
    'treinos', jsonb_build_object('feitos', coalesce((v_con ->> 'feitos')::int, 0), 'planejados', v_con -> 'planejados'),
    'corrida_km', v_car -> 'corrida_km', 'bike_km', v_car -> 'bike_km', 'caminhada_km', v_car -> 'caminhada_km',
    'longao_km', v_car -> 'longao_km',
    'recorde', v_rec,
    'comida', v_com,
    'agua', v_agua))
    || jsonb_build_object('sem_registro', NOT (coalesce(v_tem, false) OR coalesce((v_con ->> 'feitos')::int, 0) > 0
                                               OR coalesce((v_car ->> 'corrida_km')::numeric, 0) > 0 OR coalesce((v_car ->> 'bike_km')::numeric, 0) > 0
                                               OR coalesce((v_car ->> 'caminhada_km')::numeric, 0) > 0),
                          've_calorias', NOT v_sem, 'faixa', CASE WHEN v_ad THEN 'adulto' ELSE '14_17' END);
END
$fn$;
COMMENT ON FUNCTION toada.numeros_semana(uuid, date) IS 'Os números da semana (DEC-274), por fórmula fixa: os treinos feitos e planejados (toada.evolucao_constancia), os km de corrida, bike e caminhada e o longão (toada.cardio_da_semana), o recorde da semana (toada.recorde_recente, só 18+), os dias com comida, com a proteína na meta (90% ou mais), com as calorias na meta (de 90% a 110%, só quem vê calorias) e os dias com a água registrada abaixo de 90% da meta. Nunca o peso. Sem a conferência de acesso (quem chama confere).';

-- ---------------------------------------------------------------------------------------------------------------
-- 5. O texto fixo (fonte 'toada'): frases curtas, sem emoji, sem promessa, sem "risco", sem peso
-- ---------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION toada.texto_semana(p_numeros jsonb, p_porque text)
RETURNS jsonb
LANGUAGE plpgsql IMMUTABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_f   int := coalesce((p_numeros -> 'treinos' ->> 'feitos')::int, 0);
  v_pl  int := (p_numeros -> 'treinos' ->> 'planejados')::int;
  v_cor numeric := coalesce((p_numeros ->> 'corrida_km')::numeric, 0);
  v_bik numeric := coalesce((p_numeros ->> 'bike_km')::numeric, 0);
  v_cam numeric := coalesce((p_numeros ->> 'caminhada_km')::numeric, 0);
  v_pro int := (p_numeros -> 'comida' ->> 'dias_proteina_na_meta')::int;
  v_cal int := (p_numeros -> 'comida' ->> 'dias_calorias_na_meta')::int;
  v_reg int := coalesce((p_numeros -> 'comida' ->> 'dias_registrados')::int, 0);
  v_agr int := coalesce((p_numeros -> 'agua' ->> 'dias_registrados')::int, 0);
  v_ab  date[];
  v_rec jsonb := p_numeros -> 'recorde';
  v_tr  text;
  v_fal text[] := '{}';
  v_and text[] := '{}';
  v_trv text[] := '{}';
  v_mud text[];
  v_t   text;
BEGIN
  SELECT coalesce(array_agg(x::date ORDER BY x::date), '{}') INTO v_ab
    FROM jsonb_array_elements_text(coalesce(p_numeros -> 'agua' -> 'dias_abaixo', '[]'::jsonb)) x;
  v_mud := ARRAY[coalesce(nullif(btrim(p_porque), ''), 'Nada no plano.')];
  -- Semana sem nenhum registro: o texto de quem ainda não registrou, sem cobrança.
  IF coalesce((p_numeros ->> 'sem_registro')::boolean, false) THEN
    RETURN jsonb_build_object('fala', 'Nada registrado nesta semana. O resumo conta o que você registrar: treino, comida ou água.',
                              'andou', '[]'::jsonb, 'travou', '[]'::jsonb, 'muda', to_jsonb(v_mud));
  END IF;
  v_tr := CASE WHEN v_f = 0 THEN NULL
               WHEN v_pl > 0 THEN v_f || CASE WHEN v_f = 1 THEN ' treino de ' ELSE ' treinos de ' END || v_pl
               ELSE v_f || CASE WHEN v_f = 1 THEN ' treino' ELSE ' treinos' END END;
  -- A fala: os treinos, os km, a proteína e as calorias.
  IF v_tr IS NOT NULL THEN v_fal := v_fal || v_tr; END IF;
  IF v_cor > 0 THEN v_fal := v_fal || (toada.numero_br(v_cor) || ' km de corrida'); END IF;
  IF v_bik > 0 THEN v_fal := v_fal || (toada.numero_br(v_bik) || ' km de bike'); END IF;
  IF v_cal > 0 THEN v_fal := v_fal || ('as calorias dentro da meta em ' || v_cal || CASE WHEN v_cal = 1 THEN ' dia' ELSE ' dias' END); END IF;
  IF v_pro > 0 THEN v_fal := v_fal || ('a proteína na meta em ' || v_pro || CASE WHEN v_pro = 1 THEN ' dia' ELSE ' dias' END); END IF;
  IF cardinality(v_fal) = 0 AND v_cam > 0 THEN v_fal := v_fal || (toada.numero_br(v_cam) || ' km de caminhada'); END IF;
  IF cardinality(v_fal) = 0 AND v_reg > 0 THEN v_fal := v_fal || ('a comida registrada em ' || v_reg || CASE WHEN v_reg = 1 THEN ' dia' ELSE ' dias' END); END IF;
  IF cardinality(v_fal) = 0 AND v_agr > 0 THEN v_fal := v_fal || ('a água registrada em ' || v_agr || CASE WHEN v_agr = 1 THEN ' dia' ELSE ' dias' END); END IF;
  v_t := toada.juntar_e(v_fal);
  -- A reserva: a semana tem registro, mas nada que a fala conte (a fala nunca fica vazia).
  v_t := coalesce(upper(left(v_t, 1)) || substr(v_t, 2) || '.', 'A semana teve registro. O resumo conta treino, comida e água.');
  -- O que andou (até 4).
  IF v_tr IS NOT NULL THEN v_and := v_and || (CASE WHEN v_pl > 0 THEN v_tr || ' planejados' ELSE v_tr || ' na semana' END); END IF;
  IF v_rec IS NOT NULL THEN
    v_and := v_and || ('Recorde: ' || (v_rec ->> 'nome') || ', ' || toada.numero_br((v_rec ->> 'carga_kg')::numeric) || ' kg'
                       || coalesce(' × ' || (v_rec ->> 'repeticoes'), ''));
  END IF;
  IF v_cor > 0 THEN v_and := v_and || (toada.numero_br(v_cor) || ' km de corrida'
                                       || CASE WHEN (p_numeros ->> 'longao_km')::numeric < v_cor
                                               THEN ', o longão de ' || toada.numero_br((p_numeros ->> 'longao_km')::numeric) || ' km' ELSE '' END); END IF;
  IF v_bik > 0 THEN v_and := v_and || (toada.numero_br(v_bik) || ' km de bike'); END IF;
  IF v_cam > 0 THEN v_and := v_and || (toada.numero_br(v_cam) || ' km de caminhada'); END IF;
  IF v_pro > 0 THEN v_and := v_and || ('Proteína na meta em ' || v_pro || CASE WHEN v_pro = 1 THEN ' dia' ELSE ' dias' END); END IF;
  IF v_cal > 0 THEN v_and := v_and || ('Calorias dentro da meta em ' || v_cal || CASE WHEN v_cal = 1 THEN ' dia' ELSE ' dias' END); END IF;
  -- O que travou (até 3), sem culpa.
  IF cardinality(v_ab) BETWEEN 1 AND 3 THEN
    v_trv := v_trv || ('A água ficou abaixo da meta ' || toada.juntar_e(ARRAY(SELECT toada.dia_com_artigo(x) FROM unnest(v_ab) x)));
  ELSIF cardinality(v_ab) > 3 THEN
    v_trv := v_trv || ('A água ficou abaixo da meta em ' || cardinality(v_ab) || ' dias');
  END IF;
  IF v_pl > 0 AND v_f < v_pl THEN v_trv := v_trv || ('Os treinos ficaram em ' || v_f || ' de ' || v_pl); END IF;
  RETURN jsonb_build_object('fala', v_t, 'andou', to_jsonb(v_and[1:4]), 'travou', to_jsonb(v_trv[1:3]), 'muda', to_jsonb(v_mud));
END
$fn$;
COMMENT ON FUNCTION toada.texto_semana(jsonb, text) IS 'O texto fixo do resumo da semana (fonte toada, DEC-274), dos números da toada.numeros_semana: a fala ("3 treinos de 3, 5,5 km de corrida e a proteína na meta em 5 dias."), o que andou (até 4), o que travou (a água abaixo da meta e os treinos abaixo do plano, até 3, sem culpa) e o que muda (o porquê da proposta, ou "Nada no plano."). Semana sem registro: o texto de quem ainda não registrou. Nunca o peso, nunca "risco", sem emoji.';

-- ---------------------------------------------------------------------------------------------------------------
-- 6. O gasto real e a proposta (motor.md, peça 7; DEC-029, DEC-062; regra fixa, versão em rascunho)
-- ---------------------------------------------------------------------------------------------------------------
-- Só 18 ou mais; nunca com o alerta ou o histórico de transtorno alimentar, na gestação, sem as calorias à vista, no
-- modo cuidado, com as propostas pausadas, sem a meta de calorias calculada, nem quando a meta de calorias que vale é
-- a que a pessoa escolheu à mão em C8 (a última mudança foi dela; a que veio de uma proposta aplicada continua no
-- ajuste). A janela é de 14 dias, até o sábado da semana (o domingo às 19h ainda não tem o jantar). Só depois de 3
-- semanas: a primeira refeição e a primeira pesagem 21 dias ou mais antes do sábado. Os dias sem nenhuma refeição ficam
-- fora (DEC-062); com menos de 10 dias completos dos 14, não ajusta. O peso: a tendência (sql/048) da última pesagem
-- até o sábado menos a da última antes da janela, que precisa ser de até 7 dias antes dela, com 2 dias de pesagem ou
-- mais dentro da janela. Gasto real = média das calorias dos dias completos − (variação da tendência em kg × 7700 ÷ os
-- dias entre as duas pesagens). A meta que o gasto real pede guarda a diferença que o cálculo do dia põe entre o gasto e a meta (o
-- déficit ou o superávit do objetivo). A proposta só sai com a diferença de 50 kcal ou mais, muda no máximo 150 kcal
-- (em dezenas) e fica dentro dos limites de "Mudar meta" (toada.limites_meta), e passa pela toada.conferir_proposta.
CREATE OR REPLACE FUNCTION toada.ajuste_da_semana(p_pessoa uuid, p_semana date)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_fim    date := p_semana + 5;
  v_ini    date := p_semana - 8;
  v_calc   jsonb := toada.calcular_metas(p_pessoa);
  v_r      jsonb;
  v_hoje   jsonb;
  v_meta   numeric;
  v_ult    text;
  v_pref   date;
  v_ppes   date;
  v_comp   int;
  v_media  numeric;
  v_t0     numeric;
  v_t1     numeric;
  v_d0     date;
  v_d1     date;
  v_npes   int;
  v_gasto  numeric;
  v_alvo   numeric;
  v_dif    numeric;
  v_passo  numeric;
  v_lim    jsonb;
  v_dep    numeric;
  v_conta  jsonb;
  v_nao    jsonb := '{}'::jsonb;
BEGIN
  IF v_calc IS NULL THEN RETURN jsonb_build_object('propor', false, 'motivo', 'sem_perfil'); END IF;
  v_r := v_calc -> 'restricoes';
  IF v_r ->> 'faixa_etaria' IS DISTINCT FROM '18+' THEN RETURN jsonb_build_object('propor', false, 'motivo', 'menos_de_18'); END IF;
  IF (v_r -> 'motivos') ? 'historico_ta' OR (v_r -> 'alertas') ? 'transtorno_alimentar' THEN
    RETURN jsonb_build_object('propor', false, 'motivo', 'transtorno_alimentar');
  END IF;
  IF (v_r ->> 'gestacao')::boolean THEN RETURN jsonb_build_object('propor', false, 'motivo', 'gestacao'); END IF;
  IF (v_r ->> 'sem_calorias_a_vista')::boolean THEN RETURN jsonb_build_object('propor', false, 'motivo', 'sem_calorias_a_vista'); END IF;
  IF (v_r ->> 'modo_cuidado')::boolean THEN RETURN jsonb_build_object('propor', false, 'motivo', 'modo_cuidado'); END IF;
  IF (v_r ->> 'pausa_propostas')::boolean THEN RETURN jsonb_build_object('propor', false, 'motivo', 'pausa_propostas'); END IF;
  IF v_calc ->> 'calorias' IS NULL OR v_calc ->> 'gasto' IS NULL THEN RETURN jsonb_build_object('propor', false, 'motivo', 'sem_meta'); END IF;
  -- A meta escolhida à mão (C8) é da pessoa: a última mudança da meta de calorias foi dela.
  IF EXISTS (SELECT 1 FROM toada.metas_escolhidas e WHERE e.pessoa_id = p_pessoa AND e.meta = 'calorias') THEN
    SELECT h.motivo INTO v_ult FROM toada.historico_metas h
     WHERE h.pessoa_id = p_pessoa AND h.meta = 'calorias' AND h.motivo IN ('mudada_pela_pessoa', 'proposta_aplicada', 'voltou_ao_calculo')
     ORDER BY h.em DESC, h.id DESC LIMIT 1;
    IF v_ult IS DISTINCT FROM 'proposta_aplicada' THEN RETURN jsonb_build_object('propor', false, 'motivo', 'meta_escolhida'); END IF;
  END IF;
  -- 3 semanas de registros e pesagens.
  SELECT min(dia) INTO v_pref FROM toada.refeicoes WHERE pessoa_id = p_pessoa;
  SELECT min((medido_em AT TIME ZONE 'America/Sao_Paulo')::date) INTO v_ppes FROM toada.pesagens WHERE pessoa_id = p_pessoa;
  IF v_pref IS NULL OR v_ppes IS NULL OR v_pref > v_fim - 20 OR v_ppes > v_fim - 20 THEN
    RETURN jsonb_build_object('propor', false, 'motivo', 'menos_de_3_semanas');
  END IF;
  -- Os dias completos (com ao menos uma refeição) da janela de 14 dias (de sábado a sábado: o domingo às 19h ainda
  -- não tem o jantar), e a média das calorias deles.
  SELECT count(*), avg(k) INTO v_comp, v_media
    FROM (SELECT r.dia, coalesce(sum(i.kcal), 0) AS k FROM toada.refeicoes r LEFT JOIN toada.itens_refeicao i ON i.refeicao_id = r.id
           WHERE r.pessoa_id = p_pessoa AND r.dia BETWEEN v_ini AND v_fim GROUP BY r.dia) x;
  IF v_comp < 10 THEN RETURN jsonb_build_object('propor', false, 'motivo', 'poucos_dias_completos', 'dias_completos', v_comp); END IF;
  -- A tendência do peso no começo (a última pesagem antes da janela, até 7 dias antes dela) e no fim da janela. A
  -- variação é dividida pelos dias de verdade entre as duas: uma pesagem antiga nunca vira um gasto de mil calorias.
  SELECT count(*) FILTER (WHERE t.dia BETWEEN v_ini AND v_fim),
         (array_agg(t.tendencia ORDER BY t.dia DESC) FILTER (WHERE t.dia < v_ini))[1],
         (array_agg(t.dia ORDER BY t.dia DESC) FILTER (WHERE t.dia < v_ini))[1],
         (array_agg(t.tendencia ORDER BY t.dia DESC) FILTER (WHERE t.dia <= v_fim))[1],
         (array_agg(t.dia ORDER BY t.dia DESC) FILTER (WHERE t.dia <= v_fim))[1]
    INTO v_npes, v_t0, v_d0, v_t1, v_d1
    FROM toada.tendencia_peso(p_pessoa) t;
  IF v_t0 IS NULL OR v_t1 IS NULL OR v_npes < 2 OR v_d0 < v_ini - 7 OR v_d1 <= v_d0 THEN
    RETURN jsonb_build_object('propor', false, 'motivo', 'poucas_pesagens', 'dias_completos', v_comp);
  END IF;
  v_gasto := v_media - (v_t1 - v_t0) * 7700 / (v_d1 - v_d0);
  v_alvo := v_gasto + ((v_calc ->> 'calorias')::numeric - (v_calc ->> 'gasto')::numeric);
  v_hoje := toada.metas_do_dia(p_pessoa);
  v_meta := CASE WHEN (v_hoje ->> 'ok')::boolean THEN (v_hoje -> 'metas' ->> 'calorias')::numeric END;
  IF v_meta IS NULL THEN RETURN jsonb_build_object('propor', false, 'motivo', 'sem_meta'); END IF;
  v_dif := v_alvo - v_meta;
  v_conta := jsonb_build_object('dias_completos', v_comp, 'media_kcal', round(v_media), 'tendencia_inicio_kg', v_t0, 'tendencia_fim_kg', v_t1,
                                'dias_entre_pesagens', v_d1 - v_d0,
                                'gasto_real', round(v_gasto), 'meta_pelo_gasto_real', round(v_alvo), 'meta_hoje', v_meta, 'diferenca', round(v_dif),
                                'regra', 'ajuste_da_semana', 'versao', 'rascunho-1');
  IF abs(v_dif) < 50 THEN RETURN v_conta || jsonb_build_object('propor', false, 'motivo', 'perto_da_meta'); END IF;
  v_passo := sign(v_dif) * least(150, round(abs(v_dif) / 10) * 10);
  v_lim := toada.limites_meta(v_calc, 'calorias');
  IF NOT coalesce((v_lim ->> 'pode')::boolean, false) THEN RETURN v_conta || jsonb_build_object('propor', false, 'motivo', coalesce(v_lim ->> 'motivo', 'sem_meta')); END IF;
  v_dep := least(greatest(v_meta + v_passo, (v_lim ->> 'min')::numeric), (v_lim ->> 'max')::numeric);
  v_dep := round(v_dep);
  IF abs(v_dep - v_meta) < 50 OR sign(v_dep - v_meta) <> sign(v_dif) THEN
    RETURN v_conta || jsonb_build_object('propor', false, 'motivo', 'no_limite');
  END IF;
  RETURN v_conta || jsonb_build_object('propor', true, 'antes', v_meta, 'depois', v_dep,
                                       'direcao', CASE WHEN v_dep > v_meta THEN 'subir' ELSE 'descer' END);
END
$fn$;
COMMENT ON FUNCTION toada.ajuste_da_semana(uuid, date) IS 'O gasto real e a meta de calorias que ele pede (motor.md, peça 7; DEC-029, DEC-062, DEC-274), em rascunho (regra fixa ajuste_da_semana, rascunho-1): só 18+, sem transtorno alimentar (alerta ou histórico), gestação, calorias escondidas, modo cuidado, propostas pausadas nem meta escolhida à mão; depois de 3 semanas de registros e pesagens; 10 dias completos ou mais dos 14 (os dias sem refeição ficam fora); a janela de 14 dias fecha no sábado; a tendência do começo é a da última pesagem até 7 dias antes da janela; gasto real = média das calorias dos dias completos − variação da tendência × 7700 ÷ os dias entre as duas pesagens; a proposta só com a diferença de 50 kcal ou mais, no máximo 150 kcal, dentro dos limites de "Mudar meta". Não grava nada (quem grava é a toada.fechar_semana).';

-- O porquê fixo da proposta da semana (sem peso, sem número de peso: só o que o registro mostrou).
CREATE OR REPLACE FUNCTION toada.porque_ajuste(p_direcao text, p_passo numeric)
RETURNS text
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE WHEN p_direcao = 'subir'
              THEN 'Pelos registros das últimas 2 semanas, você usa mais energia do que a meta prevê. Subir ' || round(abs(p_passo)) || ' kcal deixa a meta mais perto do que você usa.'
              ELSE 'Pelos registros das últimas 2 semanas, você usa menos energia do que a meta prevê. Descer ' || round(abs(p_passo)) || ' kcal deixa a meta mais perto do que você usa.' END;
$fn$;
COMMENT ON FUNCTION toada.porque_ajuste(text, numeric) IS 'O porquê fixo da proposta do ajuste da semana, sem peso (sql/052).';

-- ---------------------------------------------------------------------------------------------------------------
-- 7. Fechar a semana (workflow 61): os números, o texto fixo e, se for o caso, a proposta; não duplica
-- ---------------------------------------------------------------------------------------------------------------
-- A porta da IA do resumo: a da toada.pode_ir_a_ia, de 14 a 17 com a conversa ligada pelo responsável (R3), e as
-- instruções publicadas da faixa. Devolve o motivo ou vazio.
CREATE OR REPLACE FUNCTION toada.porta_semana(p_pessoa uuid)
RETURNS text
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_ia    jsonb := toada.pode_ir_a_ia(p_pessoa);
  v_faixa text;
BEGIN
  IF NOT coalesce((v_ia ->> 'ok')::boolean, false) THEN RETURN coalesce(v_ia ->> 'motivo', 'sem_ia'); END IF;
  SELECT CASE WHEN toada.faixa_etaria(p.data_nascimento) = '14-17' THEN '14_17' ELSE 'adulto' END INTO v_faixa
    FROM toada.pessoas p WHERE p.id = p_pessoa;
  IF v_faixa = '14_17' AND EXISTS (SELECT 1 FROM toada.vinculos v WHERE v.adolescente_id = p_pessoa AND v.estado = 'confirmado'
                                     AND v.configuracoes ->> 'conversa' = 'false') THEN
    RETURN 'conversa_desligada';
  END IF;
  IF toada.instrucoes_dani('semana.instrucoes', v_faixa) IS NULL THEN RETURN 'em_preparo'; END IF;
  RETURN NULL;
END
$fn$;
COMMENT ON FUNCTION toada.porta_semana(uuid) IS 'A porta da IA do resumo da semana (sql/052): a toada.pode_ir_a_ia, de 14 a 17 a conversa ligada pelo responsável, e as instruções semana.instrucoes publicadas da faixa (senão, em_preparo). Vazio quando abre.';

CREATE OR REPLACE FUNCTION toada.fechar_semana(p_pessoa uuid, p_semana date DEFAULT NULL)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_m    text := toada.pode_gravar_saude(p_pessoa);
  v_sem  date := coalesce(p_semana, toada.semana_fechada());
  v_res  toada.resumos_semana;
  v_num  jsonb;
  v_aj   jsonb;
  v_txt  jsonb;
  v_prop uuid;
  v_porq text;
  v_vale boolean;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  IF extract(isodow FROM v_sem) <> 1 OR v_sem > toada.semana_fechada() THEN RETURN jsonb_build_object('ok', false, 'motivo', 'semana_invalida'); END IF;
  -- Uma de cada vez por pessoa: rodar de novo não duplica o resumo nem a proposta.
  PERFORM 1 FROM toada.pessoas WHERE id = p_pessoa FOR NO KEY UPDATE;
  SELECT * INTO v_res FROM toada.resumos_semana WHERE pessoa_id = p_pessoa AND semana = v_sem;
  IF NOT FOUND THEN
    -- As metas de hoje (a mesma conta do Hoje): o dia sem meta gravada usa a mais perto.
    PERFORM toada.metas_do_dia(p_pessoa);
    v_num := toada.numeros_semana(p_pessoa, v_sem);
    v_aj := toada.ajuste_da_semana(p_pessoa, v_sem);
    IF (v_aj ->> 'propor')::boolean THEN
      -- Uma proposta por vez (ia.md, seção 2): a vencida sai; a que espera barra a nova.
      UPDATE toada.propostas SET estado = 'cancelada', motivo = 'expirou', respondida_em = now()
       WHERE pessoa_id = p_pessoa AND estado = 'esperando' AND expira_em <= now();
      IF EXISTS (SELECT 1 FROM toada.propostas WHERE pessoa_id = p_pessoa AND estado = 'esperando') THEN
        v_aj := v_aj || jsonb_build_object('propor', false, 'motivo', 'ja_tem_proposta');
      ELSE
        v_porq := toada.porque_ajuste(v_aj ->> 'direcao', (v_aj ->> 'depois')::numeric - (v_aj ->> 'antes')::numeric);
        -- A conferência de segurança da meta (a mesma do workflow 21, toada.conferir_proposta).
        IF NOT coalesce((toada.conferir_proposta(p_pessoa, jsonb_build_object('tipo', 'meta', 'meta', 'calorias', 'valor', (v_aj ->> 'depois')::numeric)) ->> 'ok')::boolean, false) THEN
          v_aj := v_aj || jsonb_build_object('propor', false, 'motivo', 'conferencia');
        ELSE
          INSERT INTO toada.propostas (pessoa_id, meta, direcao, antes, depois, porque, protocolo_usado)
          VALUES (p_pessoa, 'calorias', v_aj ->> 'direcao', (v_aj ->> 'antes')::numeric, (v_aj ->> 'depois')::numeric, v_porq,
                  jsonb_build_object('regra', 'ajuste_da_semana', 'versao', 'rascunho-1',
                                     'protocolo', coalesce(toada.protocolo_da_meta(false) -> 'calorias', '{"regra": "fixa"}'::jsonb)))
          RETURNING id INTO v_prop;
        END IF;
      END IF;
    END IF;
    v_txt := toada.texto_semana(v_num, CASE WHEN v_prop IS NOT NULL THEN v_porq END);
    INSERT INTO toada.resumos_semana (pessoa_id, semana, numeros, fala, andou, travou, muda, fonte, ajuste, proposta_id)
    VALUES (p_pessoa, v_sem, v_num, v_txt ->> 'fala', v_txt -> 'andou', v_txt -> 'travou', v_txt -> 'muda', 'toada', v_aj, v_prop)
    RETURNING * INTO v_res;
  END IF;
  -- Vale pedir à IA: o texto ainda é o fixo, nunca foi pedido, a semana tem registro e a porta abre.
  v_vale := v_res.fonte = 'toada' AND v_res.ia_pedida_em IS NULL AND NOT coalesce((v_res.numeros ->> 'sem_registro')::boolean, false)
            AND toada.porta_semana(p_pessoa) IS NULL;
  RETURN jsonb_build_object('ok', true, 'semana', v_sem, 'criado', v_num IS NOT NULL, 'proposta', v_res.proposta_id IS NOT NULL,
                            'vale_ia', v_vale);
END
$fn$;
COMMENT ON FUNCTION toada.fechar_semana(uuid, date) IS 'Workflow 61: fecha a semana da pessoa (a última fechada, sem o dia): os números (toada.numeros_semana), o ajuste (toada.ajuste_da_semana) com a proposta em toada.propostas (uma por vez, conferida pela toada.conferir_proposta) e o texto fixo (toada.texto_semana). Rodar de novo não duplica nem cria outra proposta. Devolve se vale pedir à IA (vale_ia). Recusa sem o consentimento de saúde e com a conta à espera do responsável (DEC-274).';

-- A rodada de todo dia (workflow 61, às 19h): marca a rodada (a área do administrador destaca a rotina parada há mais de
-- 26 horas; uma rotina só de domingo daria o alarme falso) e diz que semana fechar: no domingo, a desta semana; na
-- segunda, a anterior, para quem ficou sem resumo no domingo (o domingo falhou); nos outros dias, nenhuma.
CREATE OR REPLACE FUNCTION toada.rodada_semana(p_hoje date DEFAULT NULL)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_h date := coalesce(p_hoje, (now() AT TIME ZONE 'America/Sao_Paulo')::date);
BEGIN
  PERFORM toada.marcar_rodada(61::smallint);
  RETURN jsonb_build_object('semana', CASE WHEN extract(isodow FROM v_h) IN (7, 1) THEN toada.semana_fechada(v_h) END);
END
$fn$;
COMMENT ON FUNCTION toada.rodada_semana(date) IS 'Workflow 61, todo dia às 19h: marca a rodada (estado_workflows, para a área do administrador não acusar a rotina semanal como parada) e devolve a semana a fechar: a desta semana no domingo, a anterior na segunda (quem ficou sem resumo), vazia nos outros dias (sql/052, DEC-274).';

-- As contas da semana: ativas, com o consentimento de saúde, ainda sem o resumo desta semana ou com o texto fixo que
-- ainda pode ir à IA.
CREATE OR REPLACE FUNCTION toada.pessoas_para_semana(p_semana date DEFAULT NULL)
RETURNS TABLE (pessoa_id uuid)
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT p.id
    FROM toada.pessoas p
   WHERE p.estado = 'ativa' AND toada.saude_consentida(p.id)
     AND toada.faixa_etaria(p.data_nascimento) IN ('18+', '14-17')
     AND NOT EXISTS (SELECT 1 FROM toada.resumos_semana r WHERE r.pessoa_id = p.id AND r.semana = coalesce(p_semana, toada.semana_fechada())
                        AND (r.fonte = 'dani' OR r.ia_pedida_em IS NOT NULL OR toada.porta_semana(p.id) IS NOT NULL
                             OR coalesce((r.numeros ->> 'sem_registro')::boolean, false)))
   ORDER BY p.id;
$fn$;
COMMENT ON FUNCTION toada.pessoas_para_semana(date) IS 'Workflow 61: as contas ativas com o consentimento de saúde que ainda não têm o resumo da semana (ou têm o texto fixo que ainda pode ir à IA). Só o id (sql/052).';

-- ---------------------------------------------------------------------------------------------------------------
-- 8. A IA (fonte 'dani'): o pedido pronto do banco e a conferência; a proposta nunca vem da IA
-- ---------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION toada.schema_semana()
RETURNS json
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT json_build_object('type', 'object',
    'properties', json_build_object(
      'fala', json_build_object('type', 'string'),
      'andou', json_build_object('type', 'array', 'items', json_build_object('type', 'string')),
      'travou', json_build_object('type', 'array', 'items', json_build_object('type', 'string')),
      'muda', json_build_object('type', 'array', 'items', json_build_object('type', 'string')),
      'porque', json_build_object('type', 'string')),
    'required', json_build_array('fala', 'andou', 'travou', 'muda', 'porque'), 'additionalProperties', false);
$fn$;
COMMENT ON FUNCTION toada.schema_semana() IS 'O schema da resposta do resumo da semana (saída estruturada): fala, andou, travou, muda e porque (sql/052).';

-- O pedido (workflow 61): o portão (toada.exigir_ia) primeiro, depois o último resumo da pessoa, a porta e o corpo. Só
-- os números da semana (sem nome, e-mail, peso nem data de nascimento), a faixa, o ve_calorias, a proposta (o app já
-- calculou) e o texto fixo. Marca o pedido: o resumo só vai à IA uma vez.
CREATE OR REPLACE FUNCTION toada.pedido_resumo_semana(p_pessoa uuid)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_res    toada.resumos_semana;
  v_m      text;
  v_faixa  text;
  v_instr  jsonb;
  v_prop   jsonb;
  v_dado   jsonb;
  v_modelo text := coalesce(toada.ia_valor('modelo_semana') #>> '{}', 'claude-sonnet-5-5');
BEGIN
  PERFORM toada.exigir_ia(p_pessoa);
  SELECT * INTO v_res FROM toada.resumos_semana WHERE pessoa_id = p_pessoa ORDER BY semana DESC LIMIT 1 FOR UPDATE;
  IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_resumo'); END IF;
  IF v_res.fonte <> 'toada' OR v_res.ia_pedida_em IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'ja_pedido'); END IF;
  IF coalesce((v_res.numeros ->> 'sem_registro')::boolean, false) THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_registro'); END IF;
  v_m := toada.porta_semana(p_pessoa);
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  v_faixa := v_res.numeros ->> 'faixa';
  v_instr := toada.instrucoes_dani('semana.instrucoes', v_faixa);
  IF v_instr IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'em_preparo'); END IF;
  SELECT jsonb_build_object('meta', x.meta, 'direcao', x.direcao, 'antes', x.antes, 'depois', x.depois, 'porque', x.porque) INTO v_prop
    FROM toada.propostas x WHERE x.id = v_res.proposta_id AND x.estado = 'esperando';
  -- Os dias da água baixa vão pelo nome do dia, sem a data.
  v_dado := (v_res.numeros - 'semana' - 'agua')
            || CASE WHEN v_res.numeros ? 'agua' THEN jsonb_build_object('agua', jsonb_build_object(
                 'dias_registrados', v_res.numeros -> 'agua' -> 'dias_registrados',
                 'dias_abaixo', (SELECT coalesce(jsonb_agg(toada.dia_com_artigo(x::date) ORDER BY x::date), '[]'::jsonb)
                                   FROM jsonb_array_elements_text(v_res.numeros -> 'agua' -> 'dias_abaixo') x))) ELSE '{}'::jsonb END
            || jsonb_build_object('proposta', v_prop,
                                  'texto_fixo', jsonb_build_object('fala', v_res.fala, 'andou', v_res.andou, 'travou', v_res.travou, 'muda', v_res.muda));
  IF (v_dado -> 'recorde') IS NOT NULL THEN v_dado := jsonb_set(v_dado, '{recorde}', (v_dado -> 'recorde') - 'dia'); END IF;
  UPDATE toada.resumos_semana SET ia_pedida_em = clock_timestamp() WHERE id = v_res.id;
  RETURN jsonb_build_object('ok', true, 'modelo', v_modelo, 'semana', v_res.semana, 'instrucoes_versao', v_instr -> 'versao',
    'corpo', toada.montar_corpo(v_modelo, coalesce((toada.ia_valor('semana_teto'))::text::integer, 1200),
                                coalesce(toada.ia_valor('semana_esforco') #>> '{}', 'low'), v_instr ->> 'texto', NULL,
                                json_build_array(json_build_object('role', 'user', 'content',
                                  E'<semana>\n' || v_dado::text || E'\n</semana>\nEscreva o resumo desta semana no formato pedido.')),
                                toada.schema_semana()));
END
$fn$;
COMMENT ON FUNCTION toada.pedido_resumo_semana(uuid) IS 'Workflow 61: o portão (toada.exigir_ia), o último resumo da pessoa ainda no texto fixo e nunca pedido, a porta (toada.porta_semana: a IA, a conversa de 14 a 17 e as instruções semana.instrucoes publicadas, em rascunho até o Jean publicar) e o corpo do pedido ao Claude (as instruções com o cache_control; só os números da semana, a proposta já calculada e o texto fixo, como dado; nada de nome, e-mail nem peso). Marca o pedido: só uma vez por semana (sql/052).';

-- Um texto da Dani no resumo: sem caractere de controle, sem espaço nas pontas; vazio se passa do tamanho.
CREATE OR REPLACE FUNCTION toada.frase_semana(p_valor jsonb, p_max integer)
RETURNS text
LANGUAGE sql IMMUTABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE WHEN jsonb_typeof(p_valor) = 'string' AND length(x) BETWEEN 1 AND p_max THEN x END
    FROM (SELECT btrim(regexp_replace(coalesce(p_valor #>> '{}', ''), '[[:cntrl:]]', ' ', 'g')) AS x) s;
$fn$;
COMMENT ON FUNCTION toada.frase_semana(jsonb, integer) IS 'Uma frase do resumo da Dani: texto, sem caractere de controle nem espaço nas pontas, de 1 até o tamanho dado; senão, vazio (sql/052).';

-- A conferência do texto, sem pessoa: o formato, os tamanhos (a fala até 240 letras; cada item até 140; andou até 4,
-- travou até 3, muda de 1 a 2; o porquê até 300), nenhum emoji, as palavras que a Dani nunca usa no resumo (as da
-- conversa, e mais "risco", o peso, perder, emagrecer, secar, déficit, o corpo, a aparência, culpa), nenhuma promessa
-- (garantir, "vai perder", "vai ganhar", "vai ficar", resultado; ia.md, seção 4, regra 4), sem calorias à vista ou de
-- 14 a 17, nenhuma caloria; de 14 a 17, nenhum peso em kg. O porquê da proposta não tem número nem "kcal" (o número é
-- o do servidor, que a tela mostra ao lado), e todo número da fala e das listas existe nos números da semana (os da
-- toada.numeros_semana, a quantidade de dias da água abaixo da meta e o 7 dos dias da semana): a Dani nunca inventa um.
CREATE OR REPLACE FUNCTION toada.conferir_semana_texto(p_faixa text, p_sem_calorias boolean, p_saida jsonb, p_numeros jsonb DEFAULT NULL)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_j    jsonb;
  v_fala text;
  v_l    jsonb := '{}'::jsonb;
  v_k    text;
  v_x    text;
  v_arr  text[];
  v_porq text;
  v_tudo text;
  v_norm text;
  v_adol boolean := p_faixa IN ('14_17', '14-17');
  v_max  integer;
  v_lis  text;
  v_nums numeric[];
BEGIN
  IF p_saida ->> 'stop_reason' = 'refusal' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'recusa'); END IF;
  IF p_saida ->> 'stop_reason' = 'max_tokens' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'cortada'); END IF;
  BEGIN
    v_j := (p_saida ->> 'texto')::jsonb;
  EXCEPTION WHEN others THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'json_invalido');
  END;
  IF jsonb_typeof(v_j) IS DISTINCT FROM 'object' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'json_invalido'); END IF;
  v_fala := toada.frase_semana(v_j -> 'fala', 240);
  IF v_fala IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'fala_invalida'); END IF;
  v_tudo := v_fala;
  FOREACH v_k IN ARRAY ARRAY['andou', 'travou', 'muda'] LOOP
    v_max := CASE v_k WHEN 'andou' THEN 4 WHEN 'travou' THEN 3 ELSE 2 END;
    IF jsonb_typeof(v_j -> v_k) IS DISTINCT FROM 'array' OR jsonb_array_length(v_j -> v_k) > v_max
       OR (v_k = 'muda' AND jsonb_array_length(v_j -> v_k) = 0) THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'lista_invalida');
    END IF;
    v_arr := '{}';
    FOR v_x IN SELECT toada.frase_semana(e, 140) FROM jsonb_array_elements(v_j -> v_k) e LOOP
      IF v_x IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'lista_invalida'); END IF;
      v_arr := v_arr || v_x;
      v_tudo := v_tudo || E'\n' || v_x;
    END LOOP;
    v_l := v_l || jsonb_build_object(v_k, to_jsonb(v_arr));
  END LOOP;
  v_porq := CASE WHEN jsonb_typeof(v_j -> 'porque') = 'string' THEN btrim(v_j ->> 'porque') END;
  IF v_porq IS NOT NULL AND length(v_porq) > 300 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'longa'); END IF;
  v_lis := v_tudo;
  v_tudo := v_tudo || E'\n' || coalesce(v_porq, '');
  -- Sem emoji (voz.md).
  IF v_tudo ~ '[\U0001F000-\U0001FAFF☀-➿️]' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'emoji'); END IF;
  v_norm := ' ' || toada.texto_normalizado(v_tudo) || ' ';
  IF v_norm ~ ' (prescri|dieta|plano alimentar|cardapio)' OR v_norm ~ ' sou (a |uma )?(nutricionista|medica|personal|treinadora|profissional de educacao fisica)' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'palavra_proibida');
  END IF;
  -- O resumo nunca fala de peso, de perder nem de risco, e nunca culpa (arvore.md, E; ia.md, seção 4).
  IF v_norm ~ ' (riscos?|peso|pesos|pesagens?|balanca|perdeu|perder|perda|barriga|gordurinha|falhou|furou|sequencia) '
     OR v_norm ~ ' (emagrec|deficit)' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'palavra_proibida');
  END IF;
  IF v_norm ~ ' (secar|seca|sequinh|corpo|corpos|aparencia|perder gordura)' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'palavra_proibida');
  END IF;
  -- Nenhuma promessa de resultado (ia.md, seção 4, regra 4).
  IF v_norm ~ ' (garant|resultados?|vai (te )?(perder|ganhar|ficar|deixar)|vao (te )?(perder|ganhar|ficar|deixar))' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'promessa');
  END IF;
  -- O porquê não tem número nem "kcal": o número da proposta é o do servidor.
  IF v_porq ~ '[0-9]' OR toada.texto_normalizado(v_porq) ~ '(kcal|calori)' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'porque_com_numero'); END IF;
  -- Todo número da fala e das listas existe nos números da semana.
  IF p_numeros IS NOT NULL THEN
    v_nums := ARRAY(SELECT (x #>> '{}')::numeric FROM jsonb_path_query(p_numeros, 'strict $.** ? (@.type() == "number")') x)
              || jsonb_array_length(coalesce(p_numeros -> 'agua' -> 'dias_abaixo', '[]'::jsonb))::numeric || 7::numeric;
    IF EXISTS (SELECT 1 FROM regexp_matches(v_lis, '[0-9]+(?:[.,][0-9]+)?', 'g') m
                WHERE NOT (replace(m[1], ',', '.')::numeric = ANY (v_nums))) THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'numero_inventado');
    END IF;
  END IF;
  IF (p_sem_calorias OR v_adol) AND v_norm ~ '(kcal|k cal|calori|quilocal|[0-9] ?cals? )' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'calorias'); END IF;
  IF v_adol AND v_norm ~ ' [0-9]+ ?(kg|quilos?) ' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'peso_14_17'); END IF;
  RETURN jsonb_build_object('ok', true, 'resumo', v_l || jsonb_build_object('fala', v_fala, 'porque', nullif(v_porq, '')));
END
$fn$;
COMMENT ON FUNCTION toada.conferir_semana_texto(text, boolean, jsonb, jsonb) IS 'A conferência da resposta do resumo da semana, sem pessoa (sql/052): a recusa, o corte, o formato, os tamanhos (fala até 240; itens até 140; andou até 4, travou até 3, muda de 1 a 2; porquê até 300), nenhum emoji, as palavras que a Dani nunca usa e as do resumo (risco, peso, perder, emagrecer, secar, déficit, corpo, aparência, culpa), nenhuma promessa (garantir, vai perder, vai ganhar, vai ficar, resultado), o porquê sem número nem kcal, todo número da fala e das listas nos números da semana e, sem calorias à vista ou de 14 a 17, nenhuma caloria; de 14 a 17, nenhum kg. Devolve o resumo limpo ou o motivo.';

-- A gravação no 61: anota o uso (mesmo quando a resposta não serve), confere e troca o texto fixo pelo da Dani. O que não
-- bate fica no fixo. A proposta nunca vem da IA: só o porquê dela pode ser trocado (a que espera e nasceu deste resumo).
-- A falha do serviço vai ao administrador só com o tipo (DEC-018); a recusa conta um evento sem pessoa.
-- p_resposta: { tipo (vazio quando a API respondeu; senão o tipo da falha), saida: { stop_reason, texto }, uso }.
CREATE OR REPLACE FUNCTION toada.salvar_resumo_semana(p_pessoa uuid, p_resposta jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_p    jsonb := coalesce(p_resposta, '{}'::jsonb);
  v_res  toada.resumos_semana;
  v_tipo text := nullif(v_p ->> 'tipo', '');
  v_uso  jsonb := v_p -> 'uso';
  v_c    jsonb;
  v_muda jsonb;
BEGIN
  SELECT * INTO v_res FROM toada.resumos_semana WHERE pessoa_id = p_pessoa ORDER BY semana DESC LIMIT 1 FOR UPDATE;
  IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_resumo'); END IF;
  IF jsonb_typeof(v_uso) = 'object' THEN
    PERFORM toada.anotar_uso_ia(p_pessoa, 'resumo_semana', v_uso ->> 'modelo', (v_uso ->> 'entrada')::integer, (v_uso ->> 'cache_leitura')::integer,
                                (v_uso ->> 'cache_escrita')::integer, (v_uso ->> 'saida')::integer);
  END IF;
  IF v_res.fonte <> 'toada' OR v_res.ia_pedida_em IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'nao_pedido', 'fonte', v_res.fonte); END IF;
  IF v_tipo IS NOT NULL THEN
    IF v_tipo NOT IN ('sem_credito', 'limite', 'sobrecarga', 'servidor', 'chave', 'permissao', 'rede', 'pedido_invalido') THEN v_tipo := 'servidor'; END IF;
    IF v_tipo <> 'pedido_invalido' THEN
      UPDATE toada.ia_estado SET ultima_falha_em = clock_timestamp(), ultima_falha_tipo = v_tipo, falhas_seguidas = falhas_seguidas + 1 WHERE id = 1;
    END IF;
    PERFORM toada.registrar_falha('61 - Evolução - Semana', 'Escrever o resumo', 'IA: ' || v_tipo);
    RETURN jsonb_build_object('ok', true, 'fonte', 'toada', 'motivo', v_tipo);
  END IF;
  v_c := toada.conferir_semana_texto(v_res.numeros ->> 'faixa', NOT coalesce((v_res.numeros ->> 've_calorias')::boolean, false),
                                     coalesce(v_p -> 'saida', '{}'::jsonb), v_res.numeros);
  IF NOT (v_c ->> 'ok')::boolean THEN
    IF v_c ->> 'motivo' = 'recusa' THEN INSERT INTO toada.eventos_seguranca (tipo, origem) VALUES ('recusa_semana', 'dani'); END IF;
    RETURN jsonb_build_object('ok', true, 'fonte', 'toada', 'motivo', v_c ->> 'motivo');
  END IF;
  UPDATE toada.ia_estado SET ultimo_sucesso_em = clock_timestamp(), falhas_seguidas = 0 WHERE id = 1;
  v_muda := v_c -> 'resumo' -> 'muda';
  -- O porquê da proposta: só o da que espera e nasceu deste resumo; o número e a direção ficam os do servidor.
  IF v_res.proposta_id IS NOT NULL AND v_c -> 'resumo' ->> 'porque' IS NOT NULL THEN
    UPDATE toada.propostas SET porque = v_c -> 'resumo' ->> 'porque' WHERE id = v_res.proposta_id AND estado = 'esperando';
  END IF;
  UPDATE toada.resumos_semana
     SET fala = v_c -> 'resumo' ->> 'fala', andou = v_c -> 'resumo' -> 'andou', travou = v_c -> 'resumo' -> 'travou', muda = v_muda,
         fonte = 'dani', modelo = CASE WHEN lower(coalesce(v_uso ->> 'modelo', '')) ~ '^[a-z0-9._-]{1,60}$' THEN lower(v_uso ->> 'modelo') END,
         escrito_em = clock_timestamp()
   WHERE id = v_res.id;
  RETURN jsonb_build_object('ok', true, 'fonte', 'dani');
END
$fn$;
COMMENT ON FUNCTION toada.salvar_resumo_semana(uuid, jsonb) IS 'Workflow 61: anota o uso (funcao resumo_semana, só números), confere a resposta (toada.conferir_semana_texto) e troca o texto fixo pelo da Dani; o que não bate fica no fixo (a recusa conta um evento sem pessoa). A proposta nunca vem da IA: só o porquê da que espera e nasceu deste resumo. A falha do serviço vai ao administrador só com o tipo (DEC-018) e marca o fora do ar (sql/052).';

-- ---------------------------------------------------------------------------------------------------------------
-- 9. Para o app: E (resumo e proposta) e E5 (a lista)
-- ---------------------------------------------------------------------------------------------------------------
-- A toada.evolucao do sql/051, igual, com duas chaves a mais para todos: resumo (o último: semana, fala, fonte; ou
-- vazio) e proposta (a que espera e não venceu, da toada.proposta_da_pessoa: id, meta, direcao, antes, depois,
-- porque; ou vazia).
-- O resumo como a pessoa vê hoje: quem passou a não ver as calorias (o alerta ou o histórico de transtorno alimentar, a
-- gestação, "esconder calorias"; DEC-054) não recebe de volta um resumo antigo que fale de calorias nem o porquê de uma
-- proposta de calorias: o texto fixo é refeito sem elas, e "Nada no plano." no que muda, mesmo se a Dani tinha escrito.
CREATE OR REPLACE FUNCTION toada.resumo_visivel(p_res toada.resumos_semana, p_sem_calorias boolean)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_n jsonb := p_res.numeros;
  v_t jsonb;
BEGIN
  IF p_res.id IS NULL THEN RETURN NULL; END IF;
  IF p_sem_calorias AND coalesce((v_n ->> 've_calorias')::boolean, false) THEN
    v_n := jsonb_set(v_n #- '{comida,dias_calorias_na_meta}', '{ve_calorias}', 'false'::jsonb);
    v_t := toada.texto_semana(v_n, NULL);
    RETURN jsonb_build_object('semana', p_res.semana, 'fala', v_t ->> 'fala', 'andou', v_t -> 'andou', 'travou', v_t -> 'travou',
                              'muda', v_t -> 'muda', 'fonte', 'toada');
  END IF;
  RETURN jsonb_build_object('semana', p_res.semana, 'fala', p_res.fala, 'andou', p_res.andou, 'travou', p_res.travou,
                            'muda', p_res.muda, 'fonte', p_res.fonte);
END
$fn$;
COMMENT ON FUNCTION toada.resumo_visivel(toada.resumos_semana, boolean) IS 'O resumo da semana como a pessoa vê hoje (E e E5): com as calorias escondidas agora (DEC-054) e o resumo gravado quando ela as via, o texto fixo refeito sem as calorias e sem o porquê da proposta, com a fonte toada, mesmo que a Dani tenha escrito (sql/052, DEC-274).';

CREATE OR REPLACE FUNCTION toada.evolucao(p_pessoa uuid)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_m  text := toada.pode_gravar_saude(p_pessoa);
  v_r  jsonb;
  v_p  jsonb;
  v_h  date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  v_s  jsonb;
  v_pr jsonb;
  v_sc boolean;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  v_r := toada.restricoes(p_pessoa);
  v_p := toada.evolucao_peso(p_pessoa);
  -- O resumo da semana e a proposta (sql/052, DEC-274).
  -- Com as calorias escondidas hoje, o resumo sem calorias e nenhuma proposta de calorias (DEC-054).
  v_sc := coalesce((v_r ->> 'sem_calorias_a_vista')::boolean, true);
  SELECT jsonb_build_object('semana', x ->> 'semana', 'fala', x ->> 'fala', 'fonte', x ->> 'fonte') INTO v_s
    FROM (SELECT toada.resumo_visivel(r, v_sc) AS x FROM toada.resumos_semana r
           WHERE r.pessoa_id = p_pessoa ORDER BY r.semana DESC LIMIT 1) q;
  SELECT jsonb_build_object('id', x ->> 'id', 'meta', x ->> 'meta', 'direcao', x ->> 'direcao', 'antes', (x ->> 'antes')::numeric,
                            'depois', (x ->> 'depois')::numeric, 'porque', x ->> 'porque') INTO v_pr
    FROM (SELECT toada.proposta_da_pessoa(p_pessoa) AS x) q
   WHERE q.x IS NOT NULL AND NOT (v_sc AND q.x ->> 'meta' = 'calorias');
  IF v_r ->> 'faixa_etaria' IS DISTINCT FROM '18+' THEN
    -- De 14 a 17: o peso (DEC-270) e a altura com a próxima medida; sem cintura nem gordura (DEC-066); a constância, o
    -- "subiu" e os km, sem a carga nem o recorde (DEC-273).
    RETURN jsonb_build_object('ok', true, 'faixa_etaria', v_r ->> 'faixa_etaria',
      'peso', jsonb_build_object('tendencia', v_p -> 'tendencia', 'pesagens_no_total', v_p -> 'pesagens_no_total'),
      'altura', toada.medidas_do_corpo(p_pessoa) -> 'altura')
      || toada.evolucao_treino(p_pessoa, false, v_h)
      || jsonb_build_object('resumo', v_s, 'proposta', v_pr);
  END IF;
  RETURN jsonb_build_object('ok', true, 'faixa_etaria', '18+',
    'peso', jsonb_build_object('tendencia', v_p -> 'tendencia', 'pesagens_no_total', v_p -> 'pesagens_no_total'),
    'medidas', jsonb_build_object('cintura', v_p -> 'cintura',
                                  'tipos', (SELECT count(DISTINCT tipo) FROM toada.medidas WHERE pessoa_id = p_pessoa)))
    || toada.evolucao_treino(p_pessoa, true, v_h)
    || jsonb_build_object('resumo', v_s, 'proposta', v_pr);
END
$fn$;
COMMENT ON FUNCTION toada.evolucao(uuid) IS 'Workflow 62 (POST /evolucao, E): o peso pela tendência e o resumo das medidas, de 18 anos em diante; de 14 a 17, o peso (DEC-270) e a altura com a próxima medida; para todos, a constância, a força e a corrida (sql/051, DEC-273), de 14 a 17 sem a carga nem o recorde; o último resumo da semana (semana, fala, fonte) e a proposta que espera (id, meta, direcao, antes, depois, porque), ou vazios (sql/052, DEC-274). Recusa sem o consentimento de saúde e com a conta à espera do responsável.';

CREATE OR REPLACE FUNCTION toada.resumos_semana_lista(p_pessoa uuid)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_m  text := toada.pode_gravar_saude(p_pessoa);
  v_sc boolean;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  v_sc := coalesce((toada.restricoes(p_pessoa) ->> 'sem_calorias_a_vista')::boolean, true);
  RETURN jsonb_build_object('ok', true, 'resumos',
    coalesce((SELECT jsonb_agg(toada.resumo_visivel(r, v_sc) ORDER BY r.semana DESC)
                FROM (SELECT * FROM toada.resumos_semana WHERE pessoa_id = p_pessoa ORDER BY semana DESC LIMIT 52) r), '[]'::jsonb));
END
$fn$;
COMMENT ON FUNCTION toada.resumos_semana_lista(uuid) IS 'Workflow 62 (POST /evolucao/resumos, E5): os resumos da semana, do mais novo ao mais antigo, até 52 (semana, fala, andou, travou, muda, fonte). Recusa sem o consentimento de saúde e com a conta à espera do responsável (sql/052, DEC-274).';

-- ---------------------------------------------------------------------------------------------------------------
-- 10. Baixar meus dados e apagar
-- ---------------------------------------------------------------------------------------------------------------
-- A meus_dados e a apagar_perfil de antes (a do último SQL que as mudou) passam a se chamar *_antes_do_resumo, e as
-- novas as chamam e acrescentam os resumos da semana. Pode rodar de novo: o nome só muda uma vez.
DO $$
BEGIN
  IF to_regprocedure('toada.meus_dados_antes_do_resumo(uuid)') IS NULL THEN
    ALTER FUNCTION toada.meus_dados(uuid) RENAME TO meus_dados_antes_do_resumo;
  END IF;
  IF to_regprocedure('toada.apagar_perfil_antes_do_resumo(uuid, text)') IS NULL THEN
    ALTER FUNCTION toada.apagar_perfil(uuid, text) RENAME TO apagar_perfil_antes_do_resumo;
  END IF;
END $$;

CREATE OR REPLACE FUNCTION toada.meus_dados(p_pessoa uuid)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  -- Os resumos da semana (sql/052), com os números, a conta do ajuste e a fonte do texto.
  SELECT CASE WHEN d.r IS NULL THEN NULL ELSE d.r || jsonb_build_object('resumos_semana',
           coalesce((SELECT jsonb_agg(jsonb_build_object('semana', s.semana, 'numeros', s.numeros, 'fala', s.fala, 'andou', s.andou,
                                                         'travou', s.travou, 'muda', s.muda, 'fonte', s.fonte, 'ajuste', s.ajuste,
                                                         'criado_em', s.criado_em, 'escrito_em', s.escrito_em) ORDER BY s.semana)
                       FROM toada.resumos_semana s WHERE s.pessoa_id = p_pessoa), '[]'::jsonb)) END
    FROM (SELECT toada.meus_dados_antes_do_resumo(p_pessoa) AS r) d;
$fn$;
COMMENT ON FUNCTION toada.meus_dados(uuid) IS 'Workflow 13: tudo o que o Toada guarda da pessoa (a toada.meus_dados_antes_do_resumo) e os resumos da semana, com os números, a conta do ajuste e a fonte (sql/052, DEC-274).';
COMMENT ON FUNCTION toada.meus_dados_antes_do_resumo(uuid) IS 'A meus_dados de antes do sql/052. A toada.meus_dados a chama e acrescenta os resumos da semana.';

CREATE OR REPLACE FUNCTION toada.apagar_perfil(p_pessoa uuid, p_o_que text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_r jsonb := toada.apagar_perfil_antes_do_resumo(p_pessoa, p_o_que);
  v_k integer;
BEGIN
  -- Os resumos da semana são contas feitas com tudo (a comida, a água, os treinos, as metas): qualquer parte os leva.
  IF coalesce((v_r ->> 'ok')::boolean, false) THEN
    DELETE FROM toada.resumos_semana WHERE pessoa_id = p_pessoa; GET DIAGNOSTICS v_k = ROW_COUNT;
    v_r := jsonb_set(v_r, '{apagados}', to_jsonb(coalesce((v_r ->> 'apagados')::integer, 0) + v_k));
  END IF;
  RETURN v_r;
END
$fn$;
COMMENT ON FUNCTION toada.apagar_perfil(uuid, text) IS 'Workflow 11: o da toada.apagar_perfil_antes_do_resumo; qualquer parte leva também os resumos da semana (contas feitas com tudo; sql/052, DEC-274).';
COMMENT ON FUNCTION toada.apagar_perfil_antes_do_resumo(uuid, text) IS 'A apagar_perfil de antes do sql/052. A toada.apagar_perfil a chama e apaga também os resumos da semana.';

-- ---------------------------------------------------------------------------------------------------------------
-- 11. Ninguém de fora: o app só chega ao banco pelo n8n (DEC-098)
-- ---------------------------------------------------------------------------------------------------------------
REVOKE ALL ON TABLE toada.resumos_semana FROM PUBLIC;
REVOKE ALL ON FUNCTION toada.semana_fechada(date), toada.dia_com_artigo(date), toada.numero_br(numeric), toada.juntar_e(text[]),
  toada.numeros_semana(uuid, date), toada.texto_semana(jsonb, text), toada.ajuste_da_semana(uuid, date), toada.porque_ajuste(text, numeric),
  toada.porta_semana(uuid), toada.fechar_semana(uuid, date), toada.rodada_semana(date), toada.pessoas_para_semana(date),
  toada.schema_semana(), toada.pedido_resumo_semana(uuid), toada.frase_semana(jsonb, integer), toada.resumo_visivel(toada.resumos_semana, boolean),
  toada.conferir_semana_texto(text, boolean, jsonb, jsonb), toada.salvar_resumo_semana(uuid, jsonb), toada.evolucao(uuid),
  toada.resumos_semana_lista(uuid), toada.meus_dados(uuid), toada.meus_dados_antes_do_resumo(uuid),
  toada.apagar_perfil(uuid, text), toada.apagar_perfil_antes_do_resumo(uuid, text) FROM PUBLIC;
