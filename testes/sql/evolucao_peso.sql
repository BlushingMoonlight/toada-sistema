-- testes/sql/evolucao_peso.sql — O teste do peso pela tendência, da cintura pela altura e da gordura estimada (sql/048,
-- DEC-270).
--
-- O que é: pessoas inventadas, numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com ROLLBACK).
-- Nenhum dado de pessoa real: e-mails @exemplo.test, a Ana e o Lucas de jornadas.md.

ALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;

DO $$
DECLARE
  hoje  date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  ana   uuid := gen_random_uuid();
  lucas uuid := gen_random_uuid();
  davi  uuid := gen_random_uuid();
  n     int := 0;
  r     jsonb;
  g     numeric;
BEGIN
  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado, rotina_trabalho)
  VALUES (ana, 'ana@exemplo.test', 'Ana', (hoje - interval '32 years')::date, 'ativa', 'sentado'),
         (lucas, 'lucas@exemplo.test', 'Lucas', (hoje - interval '15 years')::date, 'ativa', 'sentado'),
         (davi, 'davi@exemplo.test', 'Davi', (hoje - interval '40 years')::date, 'ativa', 'sentado');
  INSERT INTO toada.corpo (pessoa_id, sexo_calculo, altura_cm) VALUES (ana, 'feminino', 168), (lucas, 'masculino', 172), (davi, 'masculino', 180);

  -- Sem o consentimento de saúde, nada se grava nem se lê (DEC-135).
  r := toada.registrar_peso(ana, '{"id_local": "peso-0001", "peso_kg": 70}');
  n := n + 1; ASSERT r ->> 'motivo' = 'sem_consentimento', 'sem consentimento: não grava; veio ' || r::text;
  n := n + 1; ASSERT toada.evolucao_peso(ana) ->> 'motivo' = 'sem_consentimento', 'sem consentimento: E2 não lê';
  n := n + 1; ASSERT toada.evolucao(ana) ->> 'motivo' = 'sem_consentimento', 'sem consentimento: E não lê';
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto) VALUES (ana, 'saude', true, 't1'), (lucas, 'saude', true, 't1'), (davi, 'saude', true, 't1');

  -- O pedido conferido no banco.
  n := n + 1; ASSERT toada.registrar_peso(ana, '{"peso_kg": 70}') ->> 'motivo' = 'pedido_invalido', 'sem id_local: recusa';
  n := n + 1; ASSERT toada.registrar_peso(ana, '{"id_local": "peso-0001", "peso_kg": 20}') ->> 'motivo' = 'peso_invalido', 'abaixo de 25 kg: recusa';
  n := n + 1; ASSERT toada.registrar_peso(ana, '{"id_local": "peso-0001", "peso_kg": "70"}') ->> 'motivo' = 'peso_invalido', 'peso em texto: recusa';
  n := n + 1; ASSERT toada.registrar_peso(ana, '{"id_local": "peso-0001", "peso_kg": 70, "medido_em": "2000-01-01T08:00:00"}') ->> 'motivo' = 'hora_invalida', 'mais de 30 dias para trás: recusa';

  -- Uma pesagem: grava com uma casa, sem tendência ainda (com 3 dias de pesagem ou mais, ela aparece).
  r := toada.registrar_peso(ana, '{"id_local": "peso-0001", "peso_kg": 70.04}');
  n := n + 1; ASSERT r ->> 'ok' = 'true' AND (r ->> 'pesagens_no_total')::int = 1, 'uma pesagem: grava; veio ' || r::text;
  n := n + 1; ASSERT (r -> 'pesagens' -> 0 ->> 'kg')::numeric = 70.0, 'uma casa: 70,0';
  n := n + 1; ASSERT r -> 'tendencia' = 'null'::jsonb AND r -> 'serie' = '[]'::jsonb, 'uma pesagem: sem tendência nem gráfico';
  r := toada.registrar_peso(ana, '{"id_local": "peso-0001", "peso_kg": 70.04}');
  n := n + 1; ASSERT (r ->> 'pesagens_no_total')::int = 1, 'o mesmo id_local (a fila sem internet) não duplica';

  -- A tendência: 70 há 14 dias, 69 há 7, 68 hoje. Uma por semana anda 1 − 0,9^7 ≈ 0,52 da distância:
  -- 70 → 69,478 → 68,707 (68,7). A variação de 4 semanas, sem pesagem até 28 dias atrás, parte do primeiro dia (−1,3).
  DELETE FROM toada.pesagens WHERE pessoa_id = ana;
  INSERT INTO toada.pesagens (pessoa_id, peso_kg, medido_em) VALUES
    (ana, 70, (hoje - 14 + time '08:00') AT TIME ZONE 'America/Sao_Paulo'),
    (ana, 69, (hoje - 7 + time '08:00') AT TIME ZONE 'America/Sao_Paulo');
  r := toada.registrar_peso(ana, '{"id_local": "peso-0002", "peso_kg": 68}');
  n := n + 1; ASSERT (r -> 'tendencia' ->> 'kg')::numeric = 68.7, 'a tendência de 3 semanas: 68,7; veio ' || (r -> 'tendencia')::text;
  n := n + 1; ASSERT (r -> 'tendencia' ->> 'variacao_4_semanas')::numeric = -1.3 AND (r -> 'tendencia' ->> 'variacao_dias')::int = 14,
                 'a variação: −1,3 em 14 dias (sem pesagem até 28 dias atrás)';
  n := n + 1; ASSERT jsonb_array_length(r -> 'serie') = 3 AND (r -> 'serie' -> 2 ->> 'peso')::numeric = 68, 'o gráfico: 3 pontos, o peso do dia junto';
  n := n + 1; ASSERT (r -> 'tendencia' ->> 'ultima_kg')::numeric = 68 AND (r -> 'tendencia' ->> 'pesagens_4_semanas')::int = 3, 'o PQ: a última e as 3 das 4 semanas';
  n := n + 1; ASSERT r -> 'pesagens' -> 0 ->> 'kg' = '68.0', 'as pesagens, da mais nova para a mais antiga';

  -- Duas no mesmo dia viram a média do dia; a tendência de todo dia anda 0,1.
  DELETE FROM toada.pesagens WHERE pessoa_id = davi;
  INSERT INTO toada.pesagens (pessoa_id, peso_kg, medido_em) VALUES
    (davi, 80, (hoje - 2 + time '08:00') AT TIME ZONE 'America/Sao_Paulo'),
    (davi, 81, (hoje - 1 + time '08:00') AT TIME ZONE 'America/Sao_Paulo'),
    (davi, 82, (hoje + time '07:00') AT TIME ZONE 'America/Sao_Paulo'),
    (davi, 84, (hoje + time '07:30') AT TIME ZONE 'America/Sao_Paulo');
  -- 80 → 80,1 → 80,1 + 0,1 × (83 − 80,1) = 80,39
  n := n + 1; ASSERT (SELECT tendencia FROM toada.tendencia_peso(davi) ORDER BY dia DESC LIMIT 1) = 80.39, 'todo dia: anda 0,1; duas no dia: a média';
  n := n + 1; ASSERT (SELECT count(*) FROM toada.tendencia_peso(davi)) = 3, 'um ponto por dia';

  -- Até 10 pesagens por dia.
  FOR i IN 1..8 LOOP PERFORM toada.registrar_peso(davi, jsonb_build_object('id_local', 'davi-' || lpad(i::text, 4, '0'), 'peso_kg', 82)); END LOOP;
  n := n + 1; ASSERT toada.registrar_peso(davi, '{"id_local": "davi-0099", "peso_kg": 82}') ->> 'motivo' = 'limite_dia', 'a 11ª do dia: recusa';

  -- A cintura pela altura (o NICE): duas casas, a faixa pelo número arredondado.
  n := n + 1; ASSERT toada.cintura_altura(96.5, 170, 75) ->> 'valor' = '0.57' AND toada.cintura_altura(96.5, 170, 75) ->> 'faixa' = 'aumentada', 'o exemplo do NICE: 0,57, aumentada';
  n := n + 1; ASSERT toada.cintura_altura(79.5, 168, 70) ->> 'faixa' = 'saudavel' AND NOT (toada.cintura_altura(79.5, 168, 70) ->> 'indica_medico')::boolean, '0,47: saudável, sem o médico';
  n := n + 1; ASSERT toada.cintura_altura(66, 170, 55) -> 'faixa' = 'null'::jsonb, 'abaixo de 0,4: sem rótulo';
  n := n + 1; ASSERT toada.cintura_altura(102, 170, 70) ->> 'faixa' = 'alta', '0,6: alta';
  n := n + 1; ASSERT toada.cintura_altura(84.1, 168, 70) ->> 'valor' = '0.50' AND toada.cintura_altura(84.1, 168, 70) ->> 'faixa' = 'aumentada', '0,4995 arredonda para 0,50: aumentada';
  r := toada.cintura_altura(110, 170, 105);
  n := n + 1; ASSERT r -> 'faixa' = 'null'::jsonb AND (r ->> 'imc_35_ou_mais')::boolean AND (r ->> 'indica_medico')::boolean, 'IMC de 35 ou mais: sem faixa, indica o médico';

  -- A Marinha (os exemplos do protocolo): homem 180, abdômen 90, pescoço 38 → 19,9; mulher 165, 76, 100, 33 → 30,2.
  g := toada.gordura_marinha('masculino', 180, 90, NULL, NULL, 38);
  n := n + 1; ASSERT round(g, 1) = 19.9, 'Marinha, homem: 19,9; veio ' || g;
  g := toada.gordura_marinha('feminino', 165, NULL, 76, 100, 33);
  n := n + 1; ASSERT round(g, 1) = 30.2, 'Marinha, mulher: 30,2; veio ' || g;
  n := n + 1; ASSERT toada.gordura_marinha('masculino', 180, 38, NULL, NULL, 38) IS NULL, 'abdômen igual ao pescoço: não estima';
  n := n + 1; ASSERT toada.gordura_marinha('nao_dizer', 180, 90, NULL, NULL, 38) IS NULL, 'prefiro não dizer sem as quatro: não estima';
  n := n + 1; ASSERT toada.gordura_marinha('nao_dizer', 170, 90, 80, 100, 36) IS NOT NULL, 'prefiro não dizer com as quatro: a média';

  -- E2 da Ana: a cintura, a cintura pela altura (79,5 ÷ 168 = 0,47) e a gordura, inteira e com ±4.
  INSERT INTO toada.medidas (pessoa_id, tipo, valor_cm, medido_em) VALUES
    (ana, 'cintura', 81, now() - interval '20 days'), (ana, 'cintura', 79.5, now() - interval '1 day'),
    (ana, 'quadril', 100, now() - interval '1 day');
  r := toada.evolucao_peso(ana);
  n := n + 1; ASSERT (r -> 'cintura' ->> 'cm')::numeric = 79.5, 'a última cintura';
  n := n + 1; ASSERT r -> 'cintura_altura' ->> 'valor' = '0.47' AND r -> 'cintura_altura' ->> 'faixa' = 'saudavel', 'a cintura pela altura: 0,47';
  n := n + 1; ASSERT r -> 'gordura_estimada' = 'null'::jsonb, 'sem o pescoço: não estima';
  INSERT INTO toada.medidas (pessoa_id, tipo, valor_cm, medido_em) VALUES (ana, 'pescoco', 32, now() - interval '1 day');
  r := toada.evolucao_peso(ana);
  -- 163,205 × log10((79,5 + 100 − 32) / 2,54) − 97,684 × log10(168 / 2,54) − 78,387 ≈ 32,3 → 32 (entre 28 e 36)
  n := n + 1; ASSERT (r -> 'gordura_estimada' ->> 'pct')::int = 32 AND (r -> 'gordura_estimada' ->> 'de')::int = 28
                 AND (r -> 'gordura_estimada' ->> 'ate')::int = 36 AND (r -> 'gordura_estimada' ->> 'estimativa')::boolean,
                 'a gordura da Ana: 32, entre 28 e 36, estimativa; veio ' || (r -> 'gordura_estimada')::text;

  -- E: o peso pela tendência e o resumo das medidas.
  r := toada.evolucao(ana);
  n := n + 1; ASSERT (r -> 'peso' -> 'tendencia' ->> 'kg')::numeric = 68.7 AND (r -> 'medidas' ->> 'tipos')::int = 3, 'E: a tendência e 3 tipos de medida';

  -- Com o alerta de transtorno alimentar: a cintura pela altura e a gordura fechadas.
  PERFORM toada.abrir_alerta(ana, 'transtorno_alimentar', 'pessoa');
  r := toada.evolucao_peso(ana);
  n := n + 1; ASSERT r -> 'cintura_altura' = 'null'::jsonb AND r -> 'gordura_estimada' = 'null'::jsonb AND (r ->> 'fechado_por_alerta')::boolean,
                 'transtorno alimentar: cintura pela altura e gordura fechadas';

  -- O histórico de transtorno alimentar declarado na triagem fecha do mesmo jeito (DEC-198).
  INSERT INTO toada.saude (pessoa_id, dor_peito, tontura_desmaio, problema_coracao, pressao_sem_controle, medico_evitar, osso_articulacao,
                           outra_cronica, remedio_cronico, doenca_renal, diabetes_insulina, remedio_emagrecer, historico_ta)
  VALUES (davi, false, false, false, false, false, false, false, false, false, 'nao', 'nao', 'sim');
  r := toada.evolucao_peso(davi);
  n := n + 1; ASSERT r -> 'gordura_estimada' = 'null'::jsonb AND r -> 'cintura_altura' = 'null'::jsonb AND r -> 'cintura' = 'null'::jsonb AND (r ->> 'fechado_por_alerta')::boolean,
                 'histórico de transtorno alimentar: fechadas também; veio ' || r::text;

  -- De 14 a 17: o peso aparece (decisão do Jean, DEC-270), sem cintura, cintura pela altura nem gordura (DEC-066).
  r := toada.registrar_peso(lucas, '{"id_local": "lucas-0001", "peso_kg": 58}');
  n := n + 1; ASSERT r ->> 'ok' = 'true' AND r ->> 'faixa_etaria' = '14-17' AND (r ->> 'pesagens_no_total')::int = 1, '14 a 17: grava e devolve E2; veio ' || r::text;
  n := n + 1; ASSERT r -> 'cintura' = 'null'::jsonb AND r -> 'cintura_altura' = 'null'::jsonb AND r -> 'gordura_estimada' = 'null'::jsonb,
                 '14 a 17: sem cintura, cintura pela altura nem gordura';
  n := n + 1; ASSERT toada.evolucao_peso(lucas) ->> 'ok' = 'true', '14 a 17: E2 abre';
  r := toada.evolucao(lucas);
  n := n + 1; ASSERT r ->> 'faixa_etaria' = '14-17' AND r ? 'peso' AND NOT r ? 'medidas', '14 a 17: E com o peso e sem as medidas; veio ' || r::text;

  -- A conta à espera do responsável: nada.
  UPDATE toada.pessoas SET estado = 'aguardando_responsavel' WHERE id = lucas;
  n := n + 1; ASSERT toada.registrar_peso(lucas, '{"id_local": "lucas-0002", "peso_kg": 58}') ->> 'motivo' = 'sem_conta', 'à espera do responsável: não grava';

  -- Apagar as pesagens em Você (o sql/007) leva as do app junto.
  PERFORM toada.apagar_perfil(ana, 'pesagens');
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.pesagens WHERE pessoa_id = ana), 'o apagar de Você leva as pesagens do app';

  RAISE NOTICE 'ok: % conferências do peso, da cintura pela altura e da gordura estimada', n;
END
$$;

ALTER TABLE toada.pessoas ENABLE TRIGGER pessoa_aceita;
