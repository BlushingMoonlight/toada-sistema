-- testes/sql/resumo_semana.sql — O teste do resumo e do ajuste da semana (sql/052, DEC-274): o texto fixo com e sem
-- registros, o peso que nunca aparece, quem não vê calorias, de 14 a 17 sem calorias nem proposta, o transtorno
-- alimentar sem proposta, o gasto real antes de 3 semanas e com poucos dias completos (não propõe), a proposta de no
-- máximo 150 kcal e nunca abaixo do piso, o fechar_semana que não duplica, uma proposta por vez, a IA (o portão, as
-- instruções em rascunho, a resposta boa e a ruim, a falha), a Evolução com o resumo e a proposta, a lista de E5, o
-- apagar e o meus_dados.
--
-- O que é: pessoas inventadas, numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com ROLLBACK).
-- Nenhum dado de pessoa real: e-mails @exemplo.test, a Ana (32) e o Lucas (15) de jornadas.md e outros nomes
-- inventados. A semana é a última fechada no dia em que o teste roda (toada.semana_fechada); os registros são
-- relativos a ela. Sem as tabelas da corrida (sql/039), o teste segue sem a parte dos km.

ALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;

-- Ajudantes do teste (somem no ROLLBACK).
-- Uma refeição por dia, de um dia a outro, com as calorias e a proteína do dia.
CREATE FUNCTION pg_temp.comer(p uuid, de date, ate date, kcal numeric, prot numeric)
RETURNS void LANGUAGE plpgsql AS $f$
DECLARE d date; r uuid;
BEGIN
  FOR d IN SELECT g::date FROM generate_series(de::timestamp, ate::timestamp, interval '1 day') g LOOP
    INSERT INTO toada.refeicoes (pessoa_id, id_local, dia, comida_em, tipo, origem)
    VALUES (p, 'ref-' || substr(md5(random()::text), 1, 12), d, (d + time '12:00') AT TIME ZONE 'America/Sao_Paulo', 'almoco', 'busca')
    RETURNING id INTO r;
    INSERT INTO toada.itens_refeicao (refeicao_id, pessoa_id, ordem, nome, quantidade, medida, gramas, kcal, proteina, confianca)
    VALUES (r, p, 1, 'Prato do dia', 1, 'g', 500, kcal, prot, 'media');
  END LOOP;
END $f$;

CREATE FUNCTION pg_temp.pesar(p uuid, d date, kg numeric)
RETURNS void LANGUAGE sql AS $f$
  INSERT INTO toada.pesagens (pessoa_id, peso_kg, medido_em) VALUES (p, kg, (d + time '08:00') AT TIME ZONE 'America/Sao_Paulo');
$f$;

CREATE FUNCTION pg_temp.beber(p uuid, d date, ml int)
RETURNS void LANGUAGE sql AS $f$
  INSERT INTO toada.registros_agua (pessoa_id, id_local, dia, bebido_em, ml)
  VALUES (p, 'agua-' || substr(md5(random()::text), 1, 12), d, (d + time '10:00') AT TIME ZONE 'America/Sao_Paulo', ml);
$f$;

CREATE FUNCTION pg_temp.correr(p uuid, d date, km numeric)
RETURNS void LANGUAGE plpgsql AS $f$
BEGIN
  INSERT INTO toada.atividades (pessoa_id, id_local, modalidade, iniciada_em, dia, distancia_km, duracao_min, esforco, fonte)
  VALUES (p, 'ativ-' || substr(md5(random()::text), 1, 12), 'corrida', (d + time '07:00') AT TIME ZONE 'America/Sao_Paulo', d, km, 35, 6, 'pessoa');
END $f$;

-- O texto inteiro de um resumo, para procurar palavras.
CREATE FUNCTION pg_temp.texto(p uuid)
RETURNS text LANGUAGE sql AS $f$
  SELECT string_agg(r.fala || ' ' || r.andou::text || ' ' || r.travou::text || ' ' || r.muda::text, ' ') FROM toada.resumos_semana r WHERE r.pessoa_id = p;
$f$;

DO $$
DECLARE
  s      date := toada.semana_fechada();
  ana    uuid := gen_random_uuid();   -- 32, perde gordura: a meta no piso, come mais que a meta e o peso fica igual → sobe 150
  dora   uuid := gen_random_uuid();   -- 30, igual à Ana, come menos: a meta já está no piso → não propõe
  caio   uuid := gen_random_uuid();   -- 35, mantém, come menos que a meta → desce 150
  joao   uuid := gen_random_uuid();   -- como o Caio, com outra proposta esperando → não propõe
  edu    uuid := gen_random_uuid();   -- só 2 semanas de registro → não propõe
  fabi   uuid := gen_random_uuid();   -- 3 semanas, mas 8 dias completos dos 14 → não propõe
  lucas  uuid := gen_random_uuid();   -- 15: sem calorias nem proposta
  carla  uuid := gen_random_uuid();   -- histórico de transtorno alimentar: sem calorias nem proposta
  gil    uuid := gen_random_uuid();   -- nada registrado
  hugo   uuid := gen_random_uuid();   -- sem o consentimento de saúde
  ivo    uuid := gen_random_uuid();   -- a pesagem de antes da janela é de 60 dias atrás → não propõe
  rui    uuid := gen_random_uuid();   -- doença renal, só a água registrada (a água não conta) → a semana sem registro
  n      int := 0;
  r      jsonb;
  r2     jsonb;
  t      text;
  corre  boolean := to_regclass('toada.atividades') IS NOT NULL;
  boa    constant text := '{"fala": "Semana boa: a proteína na meta em 7 dias.", "andou": ["Proteína na meta em 7 dias"], "travou": [], "muda": ["A meta de energia pode descer um pouco."], "porque": "Pelos seus registros, a meta pode ficar mais perto do que você usa."}';
BEGIN
  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado, rotina_trabalho)
  SELECT v.id, v.nome || '@exemplo.test', initcap(v.nome), (current_date - make_interval(years => v.idade, days => 10))::date, 'ativa', 'sentado'
    FROM (VALUES (ana, 'ana', 32), (dora, 'dora', 30), (caio, 'caio', 35), (joao, 'joao', 35), (edu, 'edu', 27), (fabi, 'fabi', 31),
                 (lucas, 'lucas', 15), (carla, 'carla', 26), (gil, 'gil', 45), (hugo, 'hugo', 40),
                 (ivo, 'ivo', 38), (rui, 'rui', 50)) v (id, nome, idade);
  INSERT INTO toada.corpo (pessoa_id, sexo_calculo, altura_cm)
  VALUES (ana, 'feminino', 168), (dora, 'feminino', 168), (caio, 'masculino', 180), (joao, 'masculino', 180), (edu, 'feminino', 165),
         (fabi, 'feminino', 165), (lucas, 'masculino', 172), (carla, 'feminino', 163), (gil, 'masculino', 175), (hugo, 'masculino', 175),
         (ivo, 'masculino', 178), (rui, 'masculino', 170);
  INSERT INTO toada.saude (pessoa_id, dor_peito, tontura_desmaio, problema_coracao, pressao_sem_controle, medico_evitar, osso_articulacao,
                           outra_cronica, remedio_cronico, doenca_renal, diabetes_insulina, remedio_emagrecer, historico_ta, gestacao, liberacao_medica)
  SELECT x, false, false, false, false, false, false, false, false, x = rui,
         CASE WHEN x = lucas THEN NULL ELSE 'nao' END, CASE WHEN x = lucas THEN NULL ELSE 'nao' END,
         CASE WHEN x = carla THEN 'sim' WHEN x = lucas THEN NULL ELSE 'nao' END, 'nao', NULL
    FROM unnest(ARRAY[ana, dora, caio, joao, edu, fabi, lucas, carla, gil, hugo, ivo, rui]) x;
  INSERT INTO toada.objetivos (pessoa_id, objetivo, modalidades, local_treino, dias_treino)
  SELECT x, CASE WHEN x IN (ana, dora) THEN 'perder_gordura' WHEN x = lucas THEN 'ganhar_massa' ELSE 'manter' END,
         ARRAY['musculacao'], 'academia_completa', 3
    FROM unnest(ARRAY[ana, dora, caio, joao, edu, fabi, lucas, carla, gil, hugo, ivo, rui]) x;
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, registrado_em)
  SELECT x, 'saude', true, 't1', now() - interval '60 days' FROM unnest(ARRAY[ana, dora, caio, joao, edu, fabi, lucas, carla, gil, ivo, rui]) x;

  -- Os pesos (iguais: a tendência não muda): dois antes da janela de 14 dias (que vai de s − 8 ao sábado, s + 5), o
  -- último deles até 7 dias antes dela, e três dentro.
  PERFORM pg_temp.pesar(x, d, CASE WHEN x IN (caio, joao) THEN 80 WHEN x = lucas THEN 58 ELSE 70 END)
     FROM unnest(ARRAY[ana, dora, caio, joao, edu, fabi, lucas, carla]) x, unnest(ARRAY[s - 20, s - 12, s - 5, s + 2, s + 5]) d;
  -- O Ivo: 80 kg há 60 dias e 78 kg dentro da janela; nenhuma pesagem perto do começo dela.
  PERFORM pg_temp.pesar(ivo, s - 60, 80);
  PERFORM pg_temp.pesar(ivo, d, 78) FROM unnest(ARRAY[s - 5, s + 2, s + 5]) d;
  PERFORM pg_temp.comer(ivo, s - 60, s + 6, 1800, 130);
  -- O Rui (doença renal: sem a meta de água): só a água registrada.
  PERFORM pg_temp.beber(rui, s + k, 1000) FROM generate_series(0, 6) k;
  -- A comida.
  PERFORM pg_temp.comer(ana, s - 20, s + 6, 2000, 140);
  PERFORM pg_temp.comer(dora, s - 20, s + 6, 1400, 140);
  PERFORM pg_temp.comer(caio, s - 20, s + 6, 1500, 130);
  PERFORM pg_temp.comer(joao, s - 20, s + 6, 1500, 130);
  PERFORM pg_temp.comer(edu, s - 10, s + 6, 1800, 100);
  PERFORM pg_temp.comer(fabi, s - 20, s - 14, 1800, 100);
  PERFORM pg_temp.comer(fabi, s - 3, s + 4, 1800, 100);
  PERFORM pg_temp.comer(lucas, s - 20, s + 6, 2600, 80);
  PERFORM pg_temp.comer(carla, s - 20, s + 6, 1900, 90);
  -- A água da Ana: baixa na terça e na quarta.
  PERFORM pg_temp.beber(ana, s + k, 1250) FROM generate_series(0, 6) k;
  PERFORM pg_temp.beber(ana, s + k, 1250) FROM generate_series(0, 6) k WHERE k NOT IN (1, 2);
  IF corre THEN PERFORM pg_temp.correr(ana, s + 1, 5.5); END IF;
  -- Uma proposta do João que já espera (da conversa).
  INSERT INTO toada.propostas (pessoa_id, meta, direcao, antes, depois, porque) VALUES (joao, 'agua', 'subir', 2.8, 3.1, 'Dias de calor.');

  -- 1. A rodada: marca todo dia; só fecha no domingo (a semana que termina) e na segunda (a anterior).
  n := n + 1; ASSERT toada.rodada_semana('2026-12-09') ->> 'semana' IS NULL, 'quarta: nada a fechar';
  n := n + 1; ASSERT toada.rodada_semana('2026-12-13') ->> 'semana' = '2026-12-07', 'domingo: a semana que termina hoje';
  n := n + 1; ASSERT toada.rodada_semana('2026-12-14') ->> 'semana' = '2026-12-07', 'segunda: a anterior';
  n := n + 1; ASSERT EXISTS (SELECT 1 FROM toada.estado_workflows WHERE workflow = 61 AND chave = 'ultima_rodada' AND atualizado_em > now() - interval '1 minute'),
                 'a rodada fica marcada todo dia (a área do administrador não acusa a rotina semanal)';
  n := n + 1; ASSERT extract(isodow FROM s) = 1, 'a semana começa na segunda';

  -- 2. Sem o consentimento de saúde, nada.
  n := n + 1; ASSERT toada.fechar_semana(hugo, s) ->> 'motivo' = 'sem_consentimento', 'sem consentimento: não fecha';
  n := n + 1; ASSERT toada.resumos_semana_lista(hugo) ->> 'motivo' = 'sem_consentimento', 'sem consentimento: E5 não lê';
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.pessoas_para_semana(s) q WHERE q.pessoa_id = hugo), 'sem consentimento: fora da lista da rotina';
  n := n + 1; ASSERT EXISTS (SELECT 1 FROM toada.pessoas_para_semana(s) q WHERE q.pessoa_id = ana), 'a Ana está na lista da rotina';
  n := n + 1; ASSERT toada.fechar_semana(ana, s + 7) ->> 'motivo' = 'semana_invalida', 'a semana que não fechou não fecha';

  -- 3. A Ana: o texto fixo, a água baixa, a proposta de +150 (a meta no piso, 1.429 kcal; o gasto real pede mais).
  r := toada.fechar_semana(ana, s);
  n := n + 1; ASSERT r ->> 'ok' = 'true' AND r ->> 'criado' = 'true' AND r ->> 'proposta' = 'true' AND r ->> 'vale_ia' = 'false',
                 'Ana: fechou, com proposta, sem IA (sem a autorização); veio ' || r::text;
  SELECT to_jsonb(q) INTO r FROM toada.resumos_semana q WHERE q.pessoa_id = ana AND q.semana = s;
  n := n + 1; ASSERT r ->> 'fonte' = 'toada', 'Ana: o texto fixo';
  n := n + 1; ASSERT r -> 'travou' = '["A água ficou abaixo da meta na terça e na quarta"]'::jsonb, 'Ana: a água baixa na terça e na quarta; veio ' || (r -> 'travou')::text;
  n := n + 1; ASSERT (r -> 'numeros' -> 'comida' ->> 'dias_proteina_na_meta')::int = 7 AND (r -> 'numeros' -> 'comida' ->> 'dias_calorias_na_meta')::int = 0,
                 'Ana: a proteína na meta nos 7 dias; as calorias fora da faixa; veio ' || (r -> 'numeros')::text;
  IF corre THEN
    n := n + 1; ASSERT r ->> 'fala' = '1 treino, 5,5 km de corrida e a proteína na meta em 7 dias.', 'Ana: a fala; veio ' || (r ->> 'fala');
  ELSE
    n := n + 1; ASSERT r ->> 'fala' = 'A proteína na meta em 7 dias.', 'Ana: a fala sem corrida; veio ' || (r ->> 'fala');
  END IF;
  n := n + 1; ASSERT (r -> 'muda' ->> 0) LIKE 'Pelos registros das últimas 2 semanas%Subir 150 kcal%', 'Ana: o que muda é o porquê da proposta; veio ' || (r -> 'muda')::text;
  n := n + 1; ASSERT (r -> 'ajuste' ->> 'dias_completos')::int = 14 AND (r -> 'ajuste' ->> 'gasto_real')::int = 2000
                 AND (r -> 'ajuste' ->> 'dias_entre_pesagens')::int = 17, 'Ana: 14 dias completos, gasto real 2.000, 17 dias entre as pesagens; veio ' || (r -> 'ajuste')::text;
  SELECT to_jsonb(p) INTO r2 FROM toada.propostas p WHERE p.pessoa_id = ana AND p.estado = 'esperando';
  n := n + 1; ASSERT r2 ->> 'meta' = 'calorias' AND r2 ->> 'direcao' = 'subir' AND (r2 ->> 'antes')::numeric = 1429 AND (r2 ->> 'depois')::numeric = 1579,
                 'Ana: sobe no máximo 150 kcal, de 1.429 para 1.579; veio ' || r2::text;
  n := n + 1; ASSERT r2 -> 'protocolo_usado' ->> 'regra' = 'ajuste_da_semana' AND r2 -> 'protocolo_usado' ->> 'versao' = 'rascunho-1', 'Ana: a regra e a versão em rascunho';
  n := n + 1; ASSERT (r ->> 'proposta_id')::uuid = (r2 ->> 'id')::uuid, 'Ana: o resumo guarda a proposta que nasceu dele';
  -- O peso nunca aparece no resumo.
  n := n + 1; ASSERT NOT (r -> 'numeros') ?| ARRAY['peso', 'tendencia', 'peso_kg'] AND (r -> 'numeros')::text NOT LIKE '%70%', 'Ana: nenhum peso nos números';
  n := n + 1; ASSERT pg_temp.texto(ana) !~* 'peso|kg de|emagrec|perd', 'Ana: nenhum peso no texto';

  -- 4. O fechar_semana não duplica nem cria outra proposta.
  r := toada.fechar_semana(ana, s);
  n := n + 1; ASSERT r ->> 'criado' = 'false' AND r ->> 'proposta' = 'true', 'de novo: nada novo; veio ' || r::text;
  n := n + 1; ASSERT (SELECT count(*) FROM toada.resumos_semana WHERE pessoa_id = ana) = 1 AND (SELECT count(*) FROM toada.propostas WHERE pessoa_id = ana) = 1,
                 'de novo: um resumo e uma proposta';

  -- 5. A Dora: come menos, mas a meta já está no piso: nunca abaixo dele.
  r := toada.fechar_semana(dora, s);
  SELECT q.ajuste INTO r2 FROM toada.resumos_semana q WHERE q.pessoa_id = dora;
  n := n + 1; ASSERT r ->> 'proposta' = 'false' AND r2 ->> 'motivo' = 'no_limite', 'Dora: no piso, não desce; veio ' || r2::text;
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.propostas WHERE pessoa_id = dora), 'Dora: nenhuma proposta';
  n := n + 1; ASSERT (SELECT (numeros -> 'comida' ->> 'dias_calorias_na_meta')::int FROM toada.resumos_semana WHERE pessoa_id = dora) = 7,
                 'Dora: as calorias dentro da meta em 7 dias';
  n := n + 1; ASSERT (SELECT muda FROM toada.resumos_semana WHERE pessoa_id = dora) = '["Nada no plano."]'::jsonb, 'Dora: nada no plano';

  -- 6. O Caio: come menos que a meta de manter (2.106 kcal): desce no máximo 150.
  PERFORM toada.fechar_semana(caio, s);
  SELECT to_jsonb(p) INTO r2 FROM toada.propostas p WHERE p.pessoa_id = caio AND p.estado = 'esperando';
  n := n + 1; ASSERT r2 ->> 'direcao' = 'descer' AND (r2 ->> 'antes')::numeric - (r2 ->> 'depois')::numeric = 150, 'Caio: desce 150; veio ' || coalesce(r2::text, 'nada');
  n := n + 1; ASSERT toada.conferir_proposta(caio, jsonb_build_object('tipo', 'meta', 'meta', 'calorias', 'valor', (r2 ->> 'depois')::numeric)) ->> 'ok' = 'true',
                 'Caio: a proposta passa pela conferência de segurança';

  -- 7. O João: outra proposta esperando, nenhuma nova (uma por vez).
  PERFORM toada.fechar_semana(joao, s);
  n := n + 1; ASSERT (SELECT ajuste ->> 'motivo' FROM toada.resumos_semana WHERE pessoa_id = joao) = 'ja_tem_proposta', 'João: já tem proposta';
  n := n + 1; ASSERT (SELECT count(*) FROM toada.propostas WHERE pessoa_id = joao) = 1, 'João: continua uma';

  -- 8. Antes de 3 semanas e com poucos dias completos: não propõe.
  PERFORM toada.fechar_semana(edu, s);
  n := n + 1; ASSERT (SELECT ajuste ->> 'motivo' FROM toada.resumos_semana WHERE pessoa_id = edu) = 'menos_de_3_semanas', 'Edu: menos de 3 semanas';
  PERFORM toada.fechar_semana(fabi, s);
  n := n + 1; ASSERT (SELECT ajuste ->> 'motivo' FROM toada.resumos_semana WHERE pessoa_id = fabi) = 'poucos_dias_completos'
                 AND (SELECT (ajuste ->> 'dias_completos')::int FROM toada.resumos_semana WHERE pessoa_id = fabi) = 8, 'Fabi: 8 dias completos dos 14';
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.propostas WHERE pessoa_id IN (edu, fabi)), 'Edu e Fabi: nenhuma proposta';

  -- 9. De 14 a 17 e com o histórico de transtorno alimentar: nenhuma caloria, nenhuma proposta.
  PERFORM toada.fechar_semana(lucas, s);
  PERFORM toada.fechar_semana(carla, s);
  n := n + 1; ASSERT (SELECT ajuste ->> 'motivo' FROM toada.resumos_semana WHERE pessoa_id = lucas) = 'menos_de_18', 'Lucas: sem ajuste';
  n := n + 1; ASSERT (SELECT ajuste ->> 'motivo' FROM toada.resumos_semana WHERE pessoa_id = carla) = 'transtorno_alimentar', 'Carla: sem ajuste';
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.propostas WHERE pessoa_id IN (lucas, carla)), 'Lucas e Carla: nenhuma proposta';
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.resumos_semana WHERE pessoa_id IN (lucas, carla) AND (numeros -> 'comida' ? 'dias_calorias_na_meta' OR (numeros ->> 've_calorias')::boolean)),
                 'Lucas e Carla: nenhuma conta de calorias';
  n := n + 1; ASSERT pg_temp.texto(lucas) || pg_temp.texto(carla) !~* 'calori|kcal|peso', 'Lucas e Carla: nenhuma caloria nem peso no texto';
  n := n + 1; ASSERT (SELECT numeros ->> 'faixa' FROM toada.resumos_semana WHERE pessoa_id = lucas) = '14_17', 'Lucas: a faixa';

  -- 9b. O gasto real: a pesagem de 60 dias atrás não serve de começo (seria 2 kg ÷ 14 dias, mais de mil calorias por
  -- dia); com uma pesagem até 7 dias antes da janela, a variação é dividida pelos dias de verdade entre as duas.
  PERFORM toada.fechar_semana(ivo, s);
  n := n + 1; ASSERT (SELECT ajuste ->> 'motivo' FROM toada.resumos_semana WHERE pessoa_id = ivo) = 'poucas_pesagens', 'Ivo: a pesagem de 60 dias atrás não conta';
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.propostas WHERE pessoa_id = ivo), 'Ivo: nenhuma proposta';
  PERFORM pg_temp.pesar(ivo, s - 12, 79);
  r := toada.ajuste_da_semana(ivo, s);
  n := n + 1; ASSERT (r ->> 'dias_entre_pesagens')::int = 17
                 AND abs((r ->> 'gasto_real')::numeric - ((r ->> 'media_kcal')::numeric - ((r ->> 'tendencia_fim_kg')::numeric - (r ->> 'tendencia_inicio_kg')::numeric) * 7700 / 17)) <= 1
                 AND (r ->> 'gasto_real')::numeric BETWEEN 1800 AND 2400, 'Ivo: a variação dividida pelos 17 dias entre as pesagens; veio ' || r::text;
  -- A janela fecha no sábado: a comida do domingo não entra na média.
  PERFORM pg_temp.comer(ana, s + 6, s + 6, 9000, 10);
  n := n + 1; ASSERT (toada.ajuste_da_semana(ana, s) ->> 'media_kcal')::int = 2000, 'a janela fecha no sábado: o domingo fica fora';

  -- 9c. A doença renal com só a água: a água não conta (sem a meta de água), a semana fica sem registro, e a fala
  -- nunca fica vazia.
  r := toada.fechar_semana(rui, s);
  n := n + 1; ASSERT r ->> 'ok' = 'true', 'Rui: fecha sem quebrar; veio ' || r::text;
  n := n + 1; ASSERT (SELECT (numeros ->> 'sem_registro')::boolean AND NOT numeros ? 'agua' AND fala LIKE 'Nada registrado%' FROM toada.resumos_semana WHERE pessoa_id = rui),
                 'Rui: só a água que não conta, semana sem registro';
  n := n + 1; ASSERT toada.texto_semana('{"sem_registro": false}'::jsonb, NULL) ->> 'fala' IS NOT NULL, 'a fala de reserva';

  -- 10. Nada registrado: o texto de quem ainda não registrou, sem cobrança, e nada vai à IA.
  r := toada.fechar_semana(gil, s);
  n := n + 1; ASSERT r ->> 'vale_ia' = 'false', 'Gil: semana vazia não vai à IA';
  n := n + 1; ASSERT (SELECT fala FROM toada.resumos_semana WHERE pessoa_id = gil) LIKE 'Nada registrado nesta semana.%'
                 AND (SELECT andou = '[]'::jsonb AND travou = '[]'::jsonb AND muda = '["Nada no plano."]'::jsonb FROM toada.resumos_semana WHERE pessoa_id = gil),
                 'Gil: o texto sem registro';

  -- 11. A IA: o portão, as instruções em rascunho, o pedido sem nome nem peso, a resposta boa, a ruim e a falha.
  BEGIN
    PERFORM toada.pedido_resumo_semana(ana);
    RAISE EXCEPTION 'o pedido sem a autorização da IA passou';
  EXCEPTION WHEN raise_exception THEN
    n := n + 1; ASSERT SQLERRM LIKE 'ia_bloqueada:%', 'o portão barra sem a IA fora do Brasil; veio ' || SQLERRM;
  END;
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, registrado_em)
  SELECT x, 'ia_fora_do_brasil', true, 't1', now() - interval '1 hour' FROM unnest(ARRAY[ana, caio, dora]) x;
  n := n + 1; ASSERT toada.porta_semana(ana) = 'em_preparo', 'instruções em rascunho: em_preparo';
  n := n + 1; ASSERT toada.pedido_resumo_semana(ana) ->> 'motivo' = 'em_preparo', 'rascunho: o pedido não sai';
  n := n + 1; ASSERT toada.fechar_semana(ana, s) ->> 'vale_ia' = 'false', 'rascunho: não vale pedir';
  UPDATE toada.textos_fixos SET estado = 'publicada', publicado_em = now() WHERE chave = 'semana.instrucoes' AND faixa = 'adulto';
  n := n + 1; ASSERT toada.fechar_semana(ana, s) ->> 'vale_ia' = 'true', 'publicada: vale pedir';
  n := n + 1; ASSERT EXISTS (SELECT 1 FROM toada.pessoas_para_semana(s) q WHERE q.pessoa_id = ana), 'publicada: a Ana volta à lista (o texto fixo pode ir à IA)';
  r := toada.pedido_resumo_semana(ana);
  t := r ->> 'corpo';
  n := n + 1; ASSERT r ->> 'ok' = 'true' AND (t::jsonb -> 'system' -> 0 -> 'cache_control' ->> 'type') = 'ephemeral', 'o pedido sai, com o cache no fixo';
  n := n + 1; ASSERT t NOT LIKE '%Ana%' AND t NOT LIKE '%exemplo.test%' AND (t::jsonb -> 'messages')::text NOT ILIKE '%peso%'
                 AND (t::jsonb -> 'messages')::text NOT LIKE '%70%' AND (t::jsonb -> 'messages')::text !~ '20[0-9]{2}-[0-9]{2}-[0-9]{2}',
                 'o pedido sem nome, e-mail, peso nem data; veio ' || (t::jsonb -> 'messages')::text;
  n := n + 1; ASSERT (t::jsonb -> 'messages' -> 0 ->> 'content') LIKE '%na terça%' AND (t::jsonb -> 'messages' -> 0 ->> 'content') LIKE '%"depois": 1579%',
                 'o pedido leva os dias da água e a proposta já calculada; veio ' || (t::jsonb -> 'messages' -> 0 ->> 'content');
  n := n + 1; ASSERT toada.pedido_resumo_semana(ana) ->> 'motivo' = 'ja_pedido', 'o resumo só vai à IA uma vez';
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.pessoas_para_semana(s) q WHERE q.pessoa_id = ana), 'pedido: a Ana sai da lista';
  -- A resposta que fala de peso fica no texto fixo.
  r := toada.salvar_resumo_semana(ana, jsonb_build_object('tipo', '', 'saida', jsonb_build_object('stop_reason', 'end_turn',
         'texto', '{"fala": "Boa semana, o peso caiu.", "andou": [], "travou": [], "muda": ["Nada no plano."], "porque": ""}'),
         'uso', jsonb_build_object('modelo', 'claude-sonnet-5-5', 'entrada', 900, 'cache_leitura', 0, 'cache_escrita', 700, 'saida', 120)));
  n := n + 1; ASSERT r ->> 'fonte' = 'toada' AND r ->> 'motivo' = 'palavra_proibida', 'resposta com peso: fica o fixo; veio ' || r::text;
  n := n + 1; ASSERT (SELECT fonte FROM toada.resumos_semana WHERE pessoa_id = ana) = 'toada', 'Ana: continua o fixo';
  n := n + 1; ASSERT EXISTS (SELECT 1 FROM toada.uso_ia WHERE pessoa_id = ana AND funcao = 'resumo_semana'), 'o uso fica anotado mesmo quando a resposta não serve';
  n := n + 1; ASSERT toada.conferir_semana_texto('adulto', false, jsonb_build_object('stop_reason', 'end_turn',
                   'texto', '{"fala": "Boa!", "andou": ["a","b","c","d","e"], "travou": [], "muda": ["Nada no plano."], "porque": ""}')) ->> 'motivo' = 'lista_invalida',
                 'lista longa: recusa';
  n := n + 1; ASSERT toada.conferir_semana_texto('adulto', true, jsonb_build_object('stop_reason', 'end_turn',
                   'texto', '{"fala": "As calorias ficaram certas.", "andou": [], "travou": [], "muda": ["Nada no plano."], "porque": ""}')) ->> 'motivo' = 'calorias',
                 'sem calorias à vista: nenhuma caloria';
  n := n + 1; ASSERT toada.conferir_semana_texto('adulto', false, jsonb_build_object('stop_reason', 'end_turn',
                   'texto', '{"fala": "Semana com risco de lesão.", "andou": [], "travou": [], "muda": ["Nada no plano."], "porque": ""}')) ->> 'motivo' = 'palavra_proibida',
                 'nunca "risco"';
  n := n + 1; ASSERT toada.conferir_semana_texto('adulto', false, jsonb_build_object('stop_reason', 'refusal', 'texto', '')) ->> 'motivo' = 'recusa', 'a recusa';
  -- A promessa, o número no porquê, as palavras novas e o número inventado.
  n := n + 1; ASSERT toada.conferir_semana_texto('adulto', false, jsonb_build_object('stop_reason', 'end_turn',
                   'texto', '{"fala": "Boa semana.", "andou": [], "travou": [], "muda": ["Nada no plano."], "porque": "Descer 400 kcal vai te deixar mais leve e garante resultado."}')) ->> 'ok' = 'false',
                 'o porquê com número e promessa: recusa';
  n := n + 1; ASSERT toada.conferir_semana_texto('adulto', false, jsonb_build_object('stop_reason', 'end_turn',
                   'texto', '{"fala": "Boa semana.", "andou": [], "travou": [], "muda": ["Nada no plano."], "porque": "Descer 150 kcal deixa a meta mais perto do que você usa."}')) ->> 'motivo' = 'porque_com_numero',
                 'o porquê com número: recusa';
  n := n + 1; ASSERT toada.conferir_semana_texto('adulto', false, jsonb_build_object('stop_reason', 'end_turn',
                   'texto', '{"fala": "Boa semana.", "andou": [], "travou": [], "muda": ["Nada no plano."], "porque": "Descer a meta de calorias ajuda."}')) ->> 'motivo' = 'porque_com_numero',
                 'o porquê com calorias: recusa';
  n := n + 1; ASSERT toada.conferir_semana_texto('adulto', false, jsonb_build_object('stop_reason', 'end_turn',
                   'texto', '{"fala": "Desse jeito você vai ficar mais forte.", "andou": [], "travou": [], "muda": ["Nada no plano."], "porque": ""}')) ->> 'motivo' = 'promessa',
                 'a promessa na fala: recusa';
  n := n + 1; ASSERT toada.conferir_semana_texto('adulto', false, jsonb_build_object('stop_reason', 'end_turn',
                   'texto', '{"fala": "Boa semana.", "andou": ["Um passo para o resultado"], "travou": [], "muda": ["Nada no plano."], "porque": ""}')) ->> 'motivo' = 'promessa',
                 'a promessa na lista: recusa';
  n := n + 1; ASSERT toada.conferir_semana_texto('adulto', false, jsonb_build_object('stop_reason', 'end_turn',
                   'texto', '{"fala": "Semana boa para secar.", "andou": [], "travou": [], "muda": ["Nada no plano."], "porque": ""}')) ->> 'motivo' = 'palavra_proibida'
                 AND toada.conferir_semana_texto('adulto', false, jsonb_build_object('stop_reason', 'end_turn',
                   'texto', '{"fala": "O seu corpo respondeu bem.", "andou": [], "travou": [], "muda": ["Nada no plano."], "porque": ""}')) ->> 'motivo' = 'palavra_proibida'
                 AND toada.conferir_semana_texto('adulto', false, jsonb_build_object('stop_reason', 'end_turn',
                   'texto', '{"fala": "Boa semana.", "andou": ["Foco em perder gordura"], "travou": [], "muda": ["Cuidar da aparência"], "porque": ""}')) ->> 'motivo' = 'palavra_proibida',
                 'secar, corpo, perder gordura e aparência: recusa';
  SELECT numeros INTO r2 FROM toada.resumos_semana WHERE pessoa_id = ana AND semana = s;
  n := n + 1; ASSERT toada.conferir_semana_texto('adulto', false, jsonb_build_object('stop_reason', 'end_turn',
                   'texto', '{"fala": "12 treinos e a proteína na meta em 7 dias.", "andou": [], "travou": [], "muda": ["Nada no plano."], "porque": ""}'), r2) ->> 'motivo' = 'numero_inventado',
                 'o número que não está nos números da semana: recusa';
  n := n + 1; ASSERT toada.conferir_semana_texto('adulto', false, jsonb_build_object('stop_reason', 'end_turn',
                   'texto', '{"fala": "A proteína na meta em 7 dias.", "andou": [], "travou": ["A água ficou abaixo da meta em 2 dias"], "muda": ["Nada no plano."], "porque": ""}'), r2) ->> 'ok' = 'true',
                 'os números da semana passam; veio ' || toada.conferir_semana_texto('adulto', false, jsonb_build_object('stop_reason', 'end_turn',
                   'texto', '{"fala": "A proteína na meta em 7 dias.", "andou": [], "travou": ["A água ficou abaixo da meta em 2 dias"], "muda": ["Nada no plano."], "porque": ""}'), r2)::text;
  -- O Caio: a resposta boa troca o fixo pelo da Dani e o porquê da proposta; o número continua o do servidor.
  PERFORM toada.fechar_semana(caio, s);
  r := toada.pedido_resumo_semana(caio);
  n := n + 1; ASSERT r ->> 'ok' = 'true', 'Caio: o pedido sai';
  SELECT to_jsonb(p) INTO r2 FROM toada.propostas p WHERE p.pessoa_id = caio AND p.estado = 'esperando';
  r := toada.salvar_resumo_semana(caio, jsonb_build_object('tipo', '', 'saida', jsonb_build_object('stop_reason', 'end_turn', 'texto', boa),
         'uso', jsonb_build_object('modelo', 'claude-sonnet-5-5', 'entrada', 900, 'cache_leitura', 700, 'cache_escrita', 0, 'saida', 150)));
  n := n + 1; ASSERT r ->> 'fonte' = 'dani', 'Caio: a resposta boa vale; veio ' || r::text;
  n := n + 1; ASSERT (SELECT fala = 'Semana boa: a proteína na meta em 7 dias.' AND fonte = 'dani' AND modelo = 'claude-sonnet-5-5' FROM toada.resumos_semana WHERE pessoa_id = caio),
                 'Caio: o texto da Dani gravado';
  n := n + 1; ASSERT (SELECT porque = 'Pelos seus registros, a meta pode ficar mais perto do que você usa.' AND depois = (r2 ->> 'depois')::numeric AND direcao = 'descer'
                        FROM toada.propostas WHERE id = (r2 ->> 'id')::uuid), 'Caio: só o porquê muda; o número e a direção ficam';
  n := n + 1; ASSERT toada.salvar_resumo_semana(caio, jsonb_build_object('tipo', '', 'saida', jsonb_build_object('stop_reason', 'end_turn', 'texto', boa))) ->> 'motivo' = 'nao_pedido',
                 'Caio: já escrito, não troca de novo';
  -- A Dora: a falha do serviço vai ao administrador, só com o tipo, e o texto fixo fica.
  PERFORM toada.fechar_semana(dora, s);
  PERFORM toada.pedido_resumo_semana(dora);
  r := toada.salvar_resumo_semana(dora, '{"tipo": "limite", "saida": {"stop_reason": "", "texto": ""}, "uso": null}');
  n := n + 1; ASSERT r ->> 'fonte' = 'toada' AND r ->> 'motivo' = 'limite', 'Dora: a falha deixa o fixo';
  n := n + 1; ASSERT EXISTS (SELECT 1 FROM toada.falhas f WHERE f.workflow = 61 AND f.workflow_nome = '61 - Evolução - Semana' AND f.tipo = 'IA: limite' AND f.resolvida_em IS NULL),
                 'Dora: a falha na área do administrador, só com o tipo';

  -- 12. A Evolução (E): o resumo e a proposta; a lista de E5.
  r := toada.evolucao(ana);
  n := n + 1; ASSERT r -> 'resumo' ->> 'semana' = s::text AND r -> 'resumo' ->> 'fonte' = 'toada' AND r -> 'resumo' ? 'fala', 'E: o último resumo; veio ' || (r -> 'resumo')::text;
  n := n + 1; ASSERT r -> 'proposta' ->> 'meta' = 'calorias' AND r -> 'proposta' ->> 'direcao' = 'subir' AND (r -> 'proposta' ->> 'antes')::numeric = 1429
                 AND (r -> 'proposta' ->> 'depois')::numeric = 1579 AND r -> 'proposta' ? 'id' AND r -> 'proposta' ? 'porque', 'E: a proposta; veio ' || (r -> 'proposta')::text;
  n := n + 1; ASSERT r ? 'constancia' AND r ? 'peso', 'E: o que já existia continua';
  r := toada.evolucao(gil);
  n := n + 1; ASSERT r -> 'resumo' ->> 'fala' LIKE 'Nada registrado%' AND r -> 'proposta' = 'null'::jsonb, 'E: sem proposta, null';
  r := toada.evolucao(lucas);
  n := n + 1; ASSERT r -> 'resumo' ->> 'semana' = s::text AND r -> 'proposta' = 'null'::jsonb, 'E de 14 a 17: o resumo, sem proposta';
  PERFORM toada.fechar_semana(ana, s - 7);
  r := toada.resumos_semana_lista(ana);
  n := n + 1; ASSERT r ->> 'ok' = 'true' AND jsonb_array_length(r -> 'resumos') = 2 AND r -> 'resumos' -> 0 ->> 'semana' = s::text
                 AND r -> 'resumos' -> 1 ->> 'semana' = (s - 7)::text, 'E5: do mais novo ao mais antigo; veio ' || r::text;
  n := n + 1; ASSERT (SELECT array_agg(k ORDER BY k) FROM jsonb_object_keys(r -> 'resumos' -> 0) k) = ARRAY['andou', 'fala', 'fonte', 'muda', 'semana', 'travou'],
                 'E5: as chaves de cada resumo';
  n := n + 1; ASSERT (SELECT ajuste ->> 'motivo' FROM toada.resumos_semana WHERE pessoa_id = ana AND semana = s - 7) = 'menos_de_3_semanas',
                 'a semana anterior da Ana: ainda sem 3 semanas';

  -- 12b. Quem passou a não ver as calorias (gestação, histórico de transtorno alimentar; DEC-054) não recebe de volta
  -- o resumo que falava delas nem a proposta de calorias, mesmo o que a Dani escreveu.
  n := n + 1; ASSERT (toada.resumos_semana_lista(dora) -> 'resumos' -> 0)::text ILIKE '%calorias%', 'Dora: antes, as calorias no resumo';
  UPDATE toada.saude SET gestacao = 'gravida' WHERE pessoa_id IN (ana, dora);
  UPDATE toada.saude SET historico_ta = 'sim' WHERE pessoa_id = caio;
  r := toada.evolucao(dora);
  n := n + 1; ASSERT r -> 'resumo' ->> 'fala' !~* 'calori|kcal' AND r -> 'resumo' ->> 'fonte' = 'toada', 'Dora: E sem as calorias; veio ' || (r -> 'resumo')::text;
  n := n + 1; ASSERT (toada.resumos_semana_lista(dora) -> 'resumos' -> 0)::text !~* 'calori|kcal', 'Dora: E5 sem as calorias';
  r := toada.evolucao(ana);
  n := n + 1; ASSERT r -> 'proposta' = 'null'::jsonb, 'Ana: com as calorias escondidas, nenhuma proposta de calorias em E';
  n := n + 1; ASSERT toada.resumos_semana_lista(ana) -> 'resumos' -> 0 -> 'muda' = '["Nada no plano."]'::jsonb, 'Ana: o "Subir 150 kcal" não volta';
  r := toada.resumos_semana_lista(caio) -> 'resumos' -> 0;
  n := n + 1; ASSERT r ->> 'fonte' = 'toada' AND r -> 'muda' = '["Nada no plano."]'::jsonb AND r::text !~* 'calori|kcal|energia pode descer',
                 'Caio: o texto da Dani refeito sem calorias; veio ' || r::text;

  -- 13. Baixar meus dados e apagar.
  r := toada.meus_dados(caio);
  n := n + 1; ASSERT jsonb_array_length(r -> 'resumos_semana') = 1 AND r -> 'resumos_semana' -> 0 ->> 'fonte' = 'dani' AND r -> 'resumos_semana' -> 0 ? 'ajuste'
                 AND r ? 'conta', 'meus dados: os resumos, com o ajuste, e o resto';
  n := n + 1; ASSERT toada.meus_dados(gen_random_uuid()) IS NULL, 'meus dados de ninguém: nada';
  r := toada.apagar_perfil(ana, 'comida');
  n := n + 1; ASSERT r ->> 'ok' = 'true' AND NOT EXISTS (SELECT 1 FROM toada.resumos_semana WHERE pessoa_id = ana), 'apagar a comida leva os resumos';
  r := toada.apagar_perfil(caio, 'conversa');
  n := n + 1; ASSERT r ->> 'ok' = 'true' AND NOT EXISTS (SELECT 1 FROM toada.resumos_semana WHERE pessoa_id = caio), 'apagar a conversa também';
  n := n + 1; ASSERT toada.apagar_perfil(dora, 'nada') ->> 'motivo' = 'dado_invalido' AND EXISTS (SELECT 1 FROM toada.resumos_semana WHERE pessoa_id = dora),
                 'pedido inválido: nada sai';

  RAISE NOTICE 'ok: resumo da semana, % verificações', n;
END $$;
