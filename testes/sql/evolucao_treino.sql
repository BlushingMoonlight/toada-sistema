-- testes/sql/evolucao_treino.sql — O teste da constância, da força e da corrida na Evolução (sql/051, DEC-273).
--
-- O que é: pessoas inventadas, numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com ROLLBACK).
-- Nenhum dado de pessoa real: e-mails @exemplo.test, a Ana e o Lucas de jornadas.md e outros nomes inventados.
-- As tabelas da musculação (sql/037) e da corrida (sql/039) entram com as entregas 2 e 3: sem elas, o teste só confere
-- que a Evolução continua abrindo, com as partes vazias. As contas usam um dia fixo (quarta, 09/12/2026; a semana
-- começa na segunda, 07/12), pelas funções que recebem o dia.

ALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;

-- Ajudantes do teste (somem no ROLLBACK). Em plpgsql: a tabela só é procurada quando o comando roda.
CREATE FUNCTION pg_temp.sessao(p uuid, d date, hora time, como_foi int, minutos int, titulo text DEFAULT 'Treino A', estado text DEFAULT 'feita')
RETURNS bigint LANGUAGE plpgsql AS $f$
DECLARE v bigint;
BEGIN
  INSERT INTO toada.sessoes_treino (pessoa_id, id_local, titulo, dia, inicio, fim, estado, como_foi, duracao_min)
  VALUES (p, 'sessao-' || substr(md5(random()::text), 1, 12), titulo, d, (d + hora) AT TIME ZONE 'America/Sao_Paulo',
          CASE WHEN estado = 'feita' THEN (d + hora) AT TIME ZONE 'America/Sao_Paulo' + make_interval(mins => minutos) END,
          estado, como_foi, CASE WHEN estado = 'feita' THEN minutos END)
  RETURNING id INTO v;
  RETURN v;
END $f$;

CREATE FUNCTION pg_temp.serie(s bigint, ex text, nome text, ordem int, numero int, kg numeric, reps int, pulada boolean DEFAULT false)
RETURNS void LANGUAGE plpgsql AS $f$
BEGIN
  INSERT INTO toada.series_treino (sessao_id, pessoa_id, id_local, exercicio_id, exercicio_nome, ordem, numero, carga_kg, repeticoes, pulada, feita_em)
  SELECT s, x.pessoa_id, 'serie-' || substr(md5(random()::text), 1, 12), ex, nome, ordem, numero, kg, reps, pulada,
         x.inicio + make_interval(mins => ordem * 10 + numero)
    FROM toada.sessoes_treino x WHERE x.id = s;
END $f$;

CREATE FUNCTION pg_temp.ativ(p uuid, d date, hora time, modalidade text, km numeric, minutos numeric, esforco int, fonte text DEFAULT 'pessoa')
RETURNS void LANGUAGE plpgsql AS $f$
BEGIN
  INSERT INTO toada.atividades (pessoa_id, id_local, modalidade, iniciada_em, dia, distancia_km, duracao_min, esforco, fonte)
  VALUES (p, 'ativ-' || substr(md5(random()::text), 1, 12), modalidade, (d + hora) AT TIME ZONE 'America/Sao_Paulo', d, km, minutos, esforco, fonte);
END $f$;

DO $$
DECLARE
  h     date := '2026-12-09';   -- uma quarta
  ana   uuid := gen_random_uuid();
  lucas uuid := gen_random_uuid();
  davi  uuid := gen_random_uuid();
  bia   uuid := gen_random_uuid();
  caio  uuid := gen_random_uuid();
  edu   uuid := gen_random_uuid();
  gil   uuid := gen_random_uuid();
  pl    bigint;
  s     bigint;
  n     int := 0;
  r     jsonb;
  w     jsonb;
BEGIN
  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado, rotina_trabalho)
  VALUES (ana, 'ana@exemplo.test', 'Ana', (h - interval '32 years')::date, 'ativa', 'sentado'),
         (lucas, 'lucas@exemplo.test', 'Lucas', (current_date - interval '15 years')::date, 'ativa', 'sentado'),
         (davi, 'davi@exemplo.test', 'Davi', (h - interval '40 years')::date, 'ativa', 'sentado'),
         (bia, 'bia@exemplo.test', 'Bia', (h - interval '29 years')::date, 'ativa', 'sentado'),
         (caio, 'caio@exemplo.test', 'Caio', (h - interval '35 years')::date, 'ativa', 'sentado'),
         (edu, 'edu@exemplo.test', 'Edu', (h - interval '27 years')::date, 'ativa', 'sentado'),
         (gil, 'gil@exemplo.test', 'Gil', (h - interval '45 years')::date, 'ativa', 'sentado');
  INSERT INTO toada.corpo (pessoa_id, sexo_calculo, altura_cm)
  SELECT x, 'feminino', 168 FROM unnest(ARRAY[ana, lucas, davi, bia, caio, edu, gil]) x;
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto)
  SELECT x, 'saude', true, 't1' FROM unnest(ARRAY[ana, lucas, davi, bia, caio, edu]) x;

  -- Sem o consentimento de saúde, nada se lê (DEC-135).
  n := n + 1; ASSERT toada.evolucao(gil) ->> 'motivo' = 'sem_consentimento', 'sem consentimento: E não lê';
  n := n + 1; ASSERT toada.evolucao_forca(gil) ->> 'ok' = 'false' AND toada.evolucao_forca(gil) ->> 'motivo' = 'sem_consentimento', 'sem consentimento: E3 não lê';
  n := n + 1; ASSERT toada.evolucao_corrida(gil) ->> 'ok' = 'false' AND toada.evolucao_corrida(gil) ->> 'motivo' = 'sem_consentimento', 'sem consentimento: E4 não lê';

  -- Sem as tabelas das entregas 2 e 3: a Evolução abre, com as partes vazias.
  IF to_regclass('toada.sessoes_treino') IS NULL OR to_regclass('toada.atividades') IS NULL THEN
    r := toada.evolucao(ana);
    n := n + 1; ASSERT r ->> 'ok' = 'true' AND r ? 'peso' AND r ? 'medidas', 'sem as tabelas: E abre, com o peso e as medidas; veio ' || r::text;
    n := n + 1; ASSERT r -> 'constancia' = '{"semana": {"feitos": 0, "planejados": null}, "mes": {"feitos": 0, "planejados": null}}'::jsonb,
                   'sem as tabelas: a constância zerada, sem plano; veio ' || (r -> 'constancia')::text;
    n := n + 1; ASSERT r -> 'forca' = '{"recorde": null, "subiu": null}'::jsonb, 'sem as tabelas: a força vazia';
    n := n + 1; ASSERT r -> 'corrida' = '{"corrida_km": 0, "bike_km": 0, "caminhada_km": 0, "longao_km": null,
                                          "carga": {"semana": 0, "media_4": null, "comparacao": null}}'::jsonb,
                   'sem as tabelas: a corrida zerada; veio ' || (r -> 'corrida')::text;
    r := toada.evolucao(lucas);
    n := n + 1; ASSERT r ->> 'faixa_etaria' = '14-17' AND r -> 'corrida' -> 'carga' = 'null'::jsonb AND r -> 'forca' -> 'recorde' = 'null'::jsonb,
                   '14 a 17, sem as tabelas: sem carga nem recorde; veio ' || r::text;
    n := n + 1; ASSERT toada.evolucao_forca(ana) = '{"ok": true, "faixa_etaria": "18+", "exercicios": []}'::jsonb, 'sem as tabelas: E3 vazia';
    n := n + 1; ASSERT toada.evolucao_corrida(ana) = '{"ok": true, "faixa_etaria": "18+", "semanas": [], "maior_30d": null, "polar": false,
                                                       "carga": {"semana": 0, "media_4": null, "comparacao": null, "sessoes": []}}'::jsonb,
                   'sem as tabelas: E4 vazia; veio ' || toada.evolucao_corrida(ana)::text;
    RAISE NOTICE 'ok: % conferências da evolução do treino (sem as tabelas: o resto pulado até entrar o sql 037 a 040)', n;
    RETURN;
  END IF;

  -- -------------------------------------------------------------------------------------------------------------
  -- A constância (Ana): plano de segunda, quarta e sexta; o plano encerrado não conta.
  -- -------------------------------------------------------------------------------------------------------------
  INSERT INTO toada.planos_treino (pessoa_id, base, divisao, ciclo_inicio, ciclo_semanas, encerrado_em)
  VALUES (ana, '{}', 'corpo_inteiro', '2026-11-02', 6, now()) RETURNING id INTO pl;
  INSERT INTO toada.dias_plano (plano_id, ordem, dia_semana, tipo, treino, titulo)
  SELECT pl, d, d, 'musculacao', 'ci_a', 'Treino A' FROM generate_series(1, 7) d;
  INSERT INTO toada.planos_treino (pessoa_id, base, divisao, ciclo_inicio, ciclo_semanas, criado_em)
  VALUES (ana, '{}', 'corpo_inteiro', '2026-12-07', 6, '2026-11-28 12:00-03') RETURNING id INTO pl;
  INSERT INTO toada.dias_plano (plano_id, ordem, dia_semana, tipo, treino, titulo) VALUES
    (pl, 1, 1, 'musculacao', 'ci_a', 'Treino A'), (pl, 2, 3, 'corrida', NULL, 'Corrida leve'), (pl, 3, 5, 'musculacao', 'ci_b', 'Treino B');
  PERFORM pg_temp.sessao(ana, '2026-11-30', '18:00', 3, 50);             -- a semana e o mês anteriores: fora
  PERFORM pg_temp.ativ(ana, '2026-12-02', '07:00', 'corrida', 5, 30, 5);  -- o mês
  PERFORM pg_temp.sessao(ana, '2026-12-07', '18:00', 3, 50);             -- segunda
  PERFORM pg_temp.sessao(ana, '2026-12-08', '18:00', 3, 50);             -- terça, logo depois: conta como qualquer dia
  PERFORM pg_temp.ativ(ana, '2026-12-08', '07:00', 'caminhada', 3, 40, 2); -- o mesmo dia: conta uma vez
  PERFORM pg_temp.sessao(ana, '2026-12-09', '18:00', NULL, NULL, 'Treino B', 'andamento'); -- em andamento: não conta
  PERFORM pg_temp.ativ(ana, '2026-12-12', '08:00', 'bike', 20, 60, 4);   -- sábado: a semana é a inteira
  r := toada.evolucao_constancia(ana, h);
  n := n + 1; ASSERT r -> 'semana' = '{"feitos": 3, "planejados": 3}'::jsonb, 'a semana: 3 dias (seguidos contam), 3 do plano; veio ' || r::text;
  -- O mês, de 01/12 a 09/12: feitos 02, 07 e 08; planejados as segundas (07), quartas (02 e 09) e sextas (04).
  n := n + 1; ASSERT r -> 'mes' = '{"feitos": 3, "planejados": 4}'::jsonb, 'o mês até hoje: 3 feitos, 4 do plano; veio ' || r::text;
  -- O plano que nasceu no meio do mês (05/12): os planejados do mês contam a partir dele (07 e 09).
  UPDATE toada.planos_treino SET criado_em = '2026-12-05 12:00-03' WHERE id = pl;
  n := n + 1; ASSERT toada.evolucao_constancia(ana, h) -> 'mes' = '{"feitos": 3, "planejados": 2}'::jsonb,
                 'o plano novo no meio do mês: planejados desde o dia dele; veio ' || (toada.evolucao_constancia(ana, h) -> 'mes')::text;
  r := toada.evolucao_constancia(edu, h);
  n := n + 1; ASSERT r -> 'semana' ->> 'planejados' IS NULL AND r -> 'mes' ->> 'planejados' IS NULL, 'sem plano: planejados vazio';

  -- -------------------------------------------------------------------------------------------------------------
  -- A força (Davi): o recorde, a primeira vez, o "subiu", o Epley.
  -- -------------------------------------------------------------------------------------------------------------
  s := pg_temp.sessao(davi, '2026-11-01', '18:00', 3, 50);   -- fora da janela de 28 dias
  PERFORM pg_temp.serie(s, 'supino-reto', 'Supino reto', 1, 1, 40, 8);
  s := pg_temp.sessao(davi, '2026-11-20', '18:00', 3, 50);
  PERFORM pg_temp.serie(s, 'supino-reto', 'Supino reto', 1, 1, 40, 10);
  PERFORM pg_temp.serie(s, 'supino-reto', 'Supino reto', 1, 2, 42.5, 8);
  s := pg_temp.sessao(davi, '2026-11-25', '18:00', 3, 50);
  PERFORM pg_temp.serie(s, 'remada-curvada', 'Remada curvada', 1, 1, 30, 10);
  s := pg_temp.sessao(davi, '2026-12-03', '18:00', 3, 50);
  PERFORM pg_temp.serie(s, 'remada-curvada', 'Remada curvada', 1, 1, 35, 15);   -- 15 repetições: fora do Epley
  s := pg_temp.sessao(davi, '2026-12-07', '18:00', 4, 55);
  PERFORM pg_temp.serie(s, 'supino-reto', 'Supino reto', 1, 1, 45, 6);
  PERFORM pg_temp.serie(s, 'supino-reto', 'Supino reto', 1, 2, 45, 5);
  PERFORM pg_temp.serie(s, 'supino-reto', 'Supino reto', 1, 3, 50, NULL, true);  -- pulada: não conta
  s := pg_temp.sessao(davi, '2026-12-08', '18:00', 3, 40);
  PERFORM pg_temp.serie(s, 'agachamento-livre', 'Agachamento livre', 1, 1, 60, 5); -- a primeira vez: não é recorde
  s := pg_temp.sessao(davi, '2026-12-09', '18:00', NULL, NULL, 'Treino B', 'andamento');
  PERFORM pg_temp.serie(s, 'supino-reto', 'Supino reto', 1, 1, 80, 3);            -- em andamento: não conta
  r := toada.evolucao_treino(davi, true, h) -> 'forca';
  n := n + 1; ASSERT r -> 'recorde' ->> 'nome' = 'Supino reto' AND (r -> 'recorde' ->> 'carga_kg')::numeric = 45
                 AND (r -> 'recorde' ->> 'repeticoes')::int = 6 AND r -> 'recorde' ->> 'dia' = '2026-12-07',
                 'o recorde: o supino de 45 kg × 6 (o agachamento da primeira vez não conta); veio ' || r::text;
  n := n + 1; ASSERT r -> 'subiu' = '{"nome": "Supino reto", "de_kg": 42.5, "para_kg": 45.0}'::jsonb,
                 'subiu: o supino, de 42,5 para 45 (o agachamento só tem uma sessão); veio ' || (r -> 'subiu')::text;
  -- Uma série de 0 repetições com mais carga não é recorde.
  PERFORM pg_temp.serie(s - 1, 'remada-curvada', 'Remada curvada', 2, 1, 90, 0);
  n := n + 1; ASSERT toada.evolucao_treino(davi, true, h) -> 'forca' -> 'recorde' ->> 'nome' = 'Supino reto', '0 repetições: não é recorde';
  DELETE FROM toada.series_treino WHERE pessoa_id = davi AND repeticoes = 0;
  r := toada.evolucao_forca(davi, h);
  n := n + 1; ASSERT r ->> 'ok' = 'true' AND jsonb_array_length(r -> 'exercicios') = 3, 'E3: 3 exercícios na janela; veio ' || r::text;
  w := r -> 'exercicios' -> 0;
  n := n + 1; ASSERT w ->> 'exercicio_id' = 'agachamento-livre' AND (w ->> 'semanas')::int = 1 AND (w ->> 'maxima_estimada')::int = 70
                 AND w ->> 'ultima_vez' = '2026-12-08', 'E3: o agachamento primeiro, 1 semana, Epley 60 × (1 + 5/30) = 70; veio ' || w::text;
  w := r -> 'exercicios' -> 1;
  -- Supino: de 42,5 (20/11) para 45 (07/12), 17 dias = 3 semanas; Epley: 45 × 1,2 = 54 (maior que 42,5 × 1,27 = 53,8).
  n := n + 1; ASSERT w ->> 'exercicio_id' = 'supino-reto' AND (w ->> 'de_kg')::numeric = 42.5 AND (w ->> 'para_kg')::numeric = 45
                 AND (w ->> 'semanas')::int = 3 AND (w ->> 'maxima_estimada')::int = 54, 'E3: o supino; veio ' || w::text;
  w := r -> 'exercicios' -> 2;
  n := n + 1; ASSERT w ->> 'exercicio_id' = 'remada-curvada' AND (w ->> 'maxima_estimada')::int = 40,
                 'E3: a remada, Epley só da série de 10 (30 × 1,33 = 40); veio ' || w::text;

  -- De 14 a 17 (Lucas): o "subiu" fica; sem o recorde nem a máxima estimada.
  s := pg_temp.sessao(lucas, '2026-11-20', '17:00', 3, 45);
  PERFORM pg_temp.serie(s, 'supino-reto', 'Supino reto', 1, 1, 20, 10);
  s := pg_temp.sessao(lucas, '2026-12-07', '17:00', 3, 45);
  PERFORM pg_temp.serie(s, 'supino-reto', 'Supino reto', 1, 1, 25, 10);
  r := toada.evolucao_treino(lucas, false, h);
  n := n + 1; ASSERT r -> 'forca' -> 'recorde' = 'null'::jsonb AND r -> 'forca' -> 'subiu' ->> 'nome' = 'Supino reto',
                 '14 a 17: sem recorde, com o subiu; veio ' || (r -> 'forca')::text;
  r := toada.evolucao_forca(lucas, h);
  n := n + 1; ASSERT r ->> 'faixa_etaria' = '14-17' AND r -> 'exercicios' -> 0 -> 'maxima_estimada' = 'null'::jsonb
                 AND (r -> 'exercicios' -> 0 ->> 'para_kg')::numeric = 25, '14 a 17: E3 sem a máxima estimada; veio ' || r::text;

  -- -------------------------------------------------------------------------------------------------------------
  -- A carga e a corrida (Bia): a média das 4 semanas, "mais pesada", o ritmo, o longão, o maior dos 30 dias, a Polar.
  -- -------------------------------------------------------------------------------------------------------------
  PERFORM pg_temp.ativ(bia, '2026-11-02', '07:00', 'corrida', 5, 30, 5);      -- 150, antes da janela (o primeiro registro)
  PERFORM pg_temp.ativ(bia, '2026-11-10', '07:00', 'corrida', 5, 30, 5);      -- 150
  PERFORM pg_temp.sessao(bia, '2026-11-17', '18:00', 3, 50);                  -- 6 × 50 = 300
  PERFORM pg_temp.ativ(bia, '2026-11-24', '07:00', 'corrida', 10, 60, 5);     -- 300
  PERFORM pg_temp.ativ(bia, '2026-12-01', '07:00', 'bike', 20, 50, 5);        -- 250
  PERFORM pg_temp.ativ(bia, '2026-12-01', '18:00', 'caminhada', 3, 40, NULL, 'polar'); -- sem esforço: sem carga
  -- Esta semana: 240 + 240 + 100 + 80 = 660, acima de 1,2 × 250.
  PERFORM pg_temp.ativ(bia, '2026-12-07', '07:00', 'corrida', 8, 40, 6);      -- 240
  PERFORM pg_temp.sessao(bia, '2026-12-08', '18:00', 4, 30, 'Treino A');      -- 8 × 30 = 240
  PERFORM pg_temp.ativ(bia, '2026-12-09', '07:00', 'caminhada', 4, 50, 2);    -- 100
  PERFORM pg_temp.ativ(bia, '2026-12-09', '19:00', 'corrida', 4, 20, 4);      -- 80
  r := toada.evolucao_treino(bia, true, h) -> 'corrida';
  n := n + 1; ASSERT (r ->> 'corrida_km')::numeric = 12 AND (r ->> 'bike_km')::numeric = 0 AND (r ->> 'caminhada_km')::numeric = 4
                 AND (r ->> 'longao_km')::numeric = 8, 'E: os km da semana e o longão; veio ' || r::text;
  n := n + 1; ASSERT r -> 'carga' = '{"semana": 660, "media_4": 250, "comparacao": "mais_pesada"}'::jsonb,
                 'a carga: 660 contra a média de 250, mais pesada; veio ' || (r -> 'carga')::text;
  r := toada.evolucao_corrida(bia, h);
  n := n + 1; ASSERT jsonb_array_length(r -> 'semanas') = 4 AND r -> 'semanas' -> 0 ->> 'inicio' = '2026-12-07'
                 AND r -> 'semanas' -> 3 ->> 'inicio' = '2026-11-16', 'E4: 4 semanas, da mais nova; veio ' || (r -> 'semanas')::text;
  w := r -> 'semanas' -> 0;
  n := n + 1; ASSERT (w ->> 'ritmo_seg_km')::int = 300 AND (w ->> 'carga')::int = 420 AND (w ->> 'longao_km')::numeric = 8,
                 'E4: o ritmo (60 min em 12 km = 300 s/km) e a carga das atividades (420); veio ' || w::text;
  w := r -> 'semanas' -> 1;
  n := n + 1; ASSERT w -> 'ritmo_seg_km' = 'null'::jsonb AND (w ->> 'bike_km')::numeric = 20 AND (w ->> 'carga')::int = 250,
                 'E4: a semana sem corrida, sem ritmo; veio ' || w::text;
  n := n + 1; ASSERT (r -> 'semanas' -> 2 ->> 'ritmo_seg_km')::int = 360 AND (r -> 'semanas' -> 3 ->> 'carga')::int = 0,
                 'E4: 60 min em 10 km = 360 s/km; a semana só de musculação, carga das atividades 0';
  n := n + 1; ASSERT r -> 'carga' ->> 'comparacao' = 'mais_pesada' AND jsonb_array_length(r -> 'carga' -> 'sessoes') = 4,
                 'E4: a carga com as 4 sessões; veio ' || (r -> 'carga')::text;
  n := n + 1; ASSERT r -> 'carga' -> 'sessoes' -> 1 = '{"tipo": "musculacao", "titulo": "Treino A", "esforco": 8, "minutos": 30, "carga": 240}'::jsonb
                 AND r -> 'carga' -> 'sessoes' -> 0 = '{"tipo": "corrida", "titulo": null, "esforco": 6, "minutos": 40, "carga": 240}'::jsonb,
                 'E4: as sessões na ordem, a musculação com o como foi × 2; veio ' || (r -> 'carga' -> 'sessoes')::text;
  n := n + 1; ASSERT r -> 'maior_30d' = '{"modalidade": "corrida", "distancia_km": 10.00, "dia": "2026-11-24"}'::jsonb,
                 'o maior dos 30 dias: só a corrida (a bike de 20 km não entra na regra dos 30 dias); veio ' || (r -> 'maior_30d')::text;
  -- Uma atividade sem esforço desta semana: fora da carga e da lista do PQ.
  PERFORM pg_temp.ativ(bia, '2026-12-09', '20:00', 'outra', NULL, 30, NULL);
  n := n + 1; ASSERT jsonb_array_length(toada.evolucao_corrida(bia, h) -> 'carga' -> 'sessoes') = 4, 'sem esforço: fora da lista do PQ';
  n := n + 1; ASSERT (r ->> 'polar')::boolean, 'a Polar mandou uma atividade nos 30 dias';

  -- "Mais leve" e "parecida" (Caio): a média de 100.
  PERFORM pg_temp.ativ(caio, '2026-11-02', '07:00', 'corrida', 5, 30, 5);
  PERFORM pg_temp.ativ(caio, '2026-11-16', '07:00', 'corrida', 10, 60, 5);    -- 300
  PERFORM pg_temp.ativ(caio, '2026-11-23', '07:00', 'corrida', 3, 20, 5);     -- 100
  PERFORM pg_temp.ativ(caio, '2026-12-08', '07:00', 'corrida', 2, 10, 5);     -- 50, abaixo de 0,8 × 100
  r := toada.carga_da_semana(caio, h);
  n := n + 1; ASSERT r = '{"semana": 50, "media_4": 100, "comparacao": "mais_leve"}'::jsonb, 'mais leve; veio ' || r::text;
  UPDATE toada.atividades SET duracao_min = 20 WHERE pessoa_id = caio AND dia = '2026-12-08';
  n := n + 1; ASSERT toada.carga_da_semana(caio, h) ->> 'comparacao' = 'parecida', '100 contra 100: parecida';
  n := n + 1; ASSERT NOT (toada.evolucao_corrida(caio, h)::text ~* 'risco'), 'a carga nunca vira risco (DEC-063)';
  -- As 4 semanas anteriores sem esforço: a média 0 não compara.
  UPDATE toada.atividades SET esforco = NULL WHERE pessoa_id = caio AND dia < '2026-12-07';
  n := n + 1; ASSERT toada.carga_da_semana(caio, h) = '{"semana": 100, "media_4": 0, "comparacao": null}'::jsonb,
                 'a média 0: sem comparação; veio ' || toada.carga_da_semana(caio, h)::text;

  -- Sem 4 semanas (Edu, o primeiro registro em 25/11): sem média; a corrida sem distância fica sem ritmo.
  PERFORM pg_temp.ativ(edu, '2026-11-25', '07:00', 'corrida', 5, 30, 5);
  PERFORM pg_temp.ativ(edu, '2026-12-08', '07:00', 'corrida', NULL, 30, 4);
  r := toada.evolucao_corrida(edu, h);
  n := n + 1; ASSERT r -> 'carga' ->> 'semana' = '120' AND r -> 'carga' -> 'media_4' = 'null'::jsonb AND r -> 'carga' -> 'comparacao' = 'null'::jsonb,
                 'menos de 4 semanas desde o primeiro registro: sem média nem comparação; veio ' || (r -> 'carga')::text;
  n := n + 1; ASSERT jsonb_array_length(r -> 'semanas') = 3, 'E4: só as semanas desde o primeiro registro (3); veio ' || (r -> 'semanas')::text;
  w := r -> 'semanas' -> 0;
  n := n + 1; ASSERT w -> 'ritmo_seg_km' = 'null'::jsonb AND (w ->> 'corrida_km')::numeric = 0 AND w -> 'longao_km' = 'null'::jsonb,
                 'a corrida sem distância: sem ritmo nem longão; veio ' || w::text;
  n := n + 1; ASSERT NOT (r ->> 'polar')::boolean, 'sem a Polar';

  -- De 14 a 17 (Lucas): os km e o longão, sem nenhuma carga.
  PERFORM pg_temp.ativ(lucas, '2026-12-08', '07:00', 'corrida', 6, 36, 5);
  r := toada.evolucao_treino(lucas, false, h) -> 'corrida';
  n := n + 1; ASSERT (r ->> 'longao_km')::numeric = 6 AND r -> 'carga' = 'null'::jsonb, '14 a 17: o longão, sem carga; veio ' || r::text;
  r := toada.evolucao_corrida(lucas, h);
  n := n + 1; ASSERT r -> 'carga' = 'null'::jsonb AND r -> 'semanas' -> 0 -> 'carga' = 'null'::jsonb AND (r -> 'semanas' -> 0 ->> 'corrida_km')::numeric = 6
                 AND r -> 'maior_30d' = 'null'::jsonb,
                 '14 a 17: E4 sem carga, com os km; veio ' || r::text;

  -- As funções do workflow (o dia de hoje): as chaves novas, sem mudar as que existem.
  r := toada.evolucao(ana);
  n := n + 1; ASSERT r ->> 'ok' = 'true' AND r ? 'peso' AND r ? 'medidas' AND r ? 'constancia' AND r ? 'forca' AND r ? 'corrida',
                 'E: o peso, as medidas e as chaves novas; veio ' || r::text;
  r := toada.evolucao(lucas);
  n := n + 1; ASSERT r ->> 'faixa_etaria' = '14-17' AND NOT r ? 'medidas' AND r -> 'corrida' -> 'carga' = 'null'::jsonb
                 AND r -> 'forca' -> 'recorde' = 'null'::jsonb, '14 a 17: E sem carga nem recorde; veio ' || r::text;
  n := n + 1; ASSERT toada.evolucao_forca(davi) ->> 'ok' = 'true' AND toada.evolucao_corrida(bia) ->> 'ok' = 'true', 'as rotas do dia de hoje abrem';

  -- A conta à espera do responsável: nada.
  UPDATE toada.pessoas SET estado = 'aguardando_responsavel' WHERE id = lucas;
  n := n + 1; ASSERT toada.evolucao_corrida(lucas) ->> 'ok' = 'false' AND toada.evolucao_forca(lucas) ->> 'ok' = 'false',
                 'à espera do responsável: E3 e E4 não leem';

  RAISE NOTICE 'ok: % conferências da constância, da força e da corrida', n;
END
$$;

ALTER TABLE toada.pessoas ENABLE TRIGGER pessoa_aceita;
