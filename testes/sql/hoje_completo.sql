-- testes/sql/hoje_completo.sql — O teste do Hoje completo (sql/045, DEC-216): o primeiro nome, o consumo e a água do
-- dia no Hoje (sem as calorias de 14 a 17 e com transtorno alimentar; vazios sem o consentimento de saúde), o
-- "Entendi" da energia baixa (o aviso sai do Hoje, o alerta continua em V6; só na energia baixa; um alerta novo volta)
-- e a falha da IA que não entra depois de outra mensagem (registrar_falha_ia com reenvio_antigo e a resposta já
-- gravada), mais os meus dados com o entendido_em.
--
-- O que é: pessoas inventadas, numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com ROLLBACK).
-- Nenhum dado de pessoa real: e-mails @exemplo.test, a Ana (32) e o Lucas (15) de jornadas.md, e a Bia, inventada.

-- O arquivo roda de novo sem estragar nada.
\i sql/045_hoje_completo.sql

ALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;

DO $$
DECLARE
  hoje   date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  ana    uuid := gen_random_uuid();
  lucas  uuid := gen_random_uuid();
  bia    uuid := gen_random_uuid();
  arroz  bigint;
  frango bigint;
  n      int := 0;
  r      jsonb;
  a1     uuid;
  a2     uuid;
  ma     bigint;
  mb     bigint;
  qtd    int;
  com_calorias constant text := '"(kcal|carboidrato|gordura|faixa)"\s*:';
BEGIN
  SELECT id INTO arroz FROM toada.alimentos WHERE codigo_taco = 3;     -- Arroz, tipo 1, cozido
  SELECT id INTO frango FROM toada.alimentos WHERE codigo_taco = 410;  -- Frango, peito, sem pele, grelhado
  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado, rotina_trabalho)
  VALUES (ana, 'ana@exemplo.test', '  Ana Souza ', (hoje - interval '32 years')::date, 'ativa', 'sentado'),
         (lucas, 'lucas@exemplo.test', 'Lucas', (hoje - interval '15 years')::date, 'ativa', 'sentado'),
         (bia, 'bia@exemplo.test', NULL, (hoje - interval '30 years')::date, 'ativa', 'sentado');
  INSERT INTO toada.corpo (pessoa_id, sexo_calculo, altura_cm) VALUES (ana, 'feminino', 168), (lucas, 'masculino', 172), (bia, 'feminino', 165);
  INSERT INTO toada.pesagens (pessoa_id, peso_kg, medido_em) VALUES (ana, 70, now() - interval '1 day'), (lucas, 58, now() - interval '1 day'), (bia, 68, now() - interval '1 day');
  INSERT INTO toada.saude (pessoa_id, dor_peito, tontura_desmaio, problema_coracao, pressao_sem_controle, medico_evitar, osso_articulacao,
                           outra_cronica, remedio_cronico, doenca_renal, diabetes_insulina, remedio_emagrecer, historico_ta, gestacao, liberacao_medica)
  VALUES (ana, false, false, false, false, false, false, false, false, false, 'nao', 'nao', 'nao', 'nao', NULL),
         (lucas, false, false, false, false, false, false, false, false, false, NULL, NULL, NULL, 'nao', NULL),
         (bia, false, false, false, false, false, false, false, false, false, 'nao', 'nao', 'sim', 'nao', NULL);
  INSERT INTO toada.objetivos (pessoa_id, objetivo, modalidades, local_treino, dias_treino)
  VALUES (ana, 'perder_gordura', ARRAY['musculacao'], 'academia_completa', 4), (lucas, 'ganhar_massa', ARRAY['musculacao'], 'academia_completa', 3),
         (bia, 'saude', ARRAY['caminhada'], NULL, 3);

  -- 1. O nome: o primeiro, sem os espaços; sem nome, vazio.
  r := toada.hoje(ana);
  n := n + 1; ASSERT r ->> 'nome' = 'Ana', 'Ana: o primeiro nome; veio ' || coalesce(r ->> 'nome', 'nulo');
  n := n + 1; ASSERT toada.hoje(bia) -> 'nome' = 'null'::jsonb, 'sem nome: vazio';
  -- Sem o consentimento de saúde, nada se guarda: o consumo e a água vêm vazios, e a foto fechada.
  n := n + 1; ASSERT r -> 'consumo' = 'null'::jsonb AND r -> 'agua' = 'null'::jsonb AND NOT (r ->> 'pode_foto')::boolean,
                     'sem a saúde: consumo e água vazios; veio ' || r::text;

  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, registrado_em)
  SELECT p, 'saude', true, 't1', now() - interval '1 hour' FROM unnest(ARRAY[ana, lucas, bia]) p;

  -- 2. O dia sem nada: o consumo zerado (sem refeição) e a água 0.
  r := toada.hoje(ana);
  n := n + 1; ASSERT (r -> 'consumo' ->> 'refeicoes')::int = 0 AND (r -> 'agua' ->> 'ml')::int = 0, 'sem nada hoje: 0 refeições e 0 ml; veio ' || r::text;

  -- 3. Com o que a Ana comeu e bebeu: o mesmo total da Comida (o 30), com as calorias.
  PERFORM toada.registrar_refeicao(ana, jsonb_build_object('id_local', 'hc-ana-ref-01', 'tipo', 'almoco', 'itens', jsonb_build_array(
            jsonb_build_object('alimento_id', arroz, 'medida', 'colher de sopa', 'quantidade', 4),
            jsonb_build_object('alimento_id', frango, 'medida', 'filé', 'quantidade', 1))));
  PERFORM toada.registrar_agua(ana, '{"id_local": "hc-ana-agua-01", "ml": 300}');
  PERFORM toada.registrar_agua(ana, '{"id_local": "hc-ana-agua-02", "ml": 250}');
  r := toada.hoje(ana);
  n := n + 1; ASSERT (r -> 'consumo' ->> 'refeicoes')::int = 1 AND (r -> 'agua' ->> 'ml')::int = 550, 'Ana: 1 refeição e 550 ml; veio ' || r::text;
  n := n + 1; ASSERT (r -> 'consumo' ->> 'kcal')::int = (toada.comida_do_dia(ana) -> 'total' ->> 'kcal')::int
                     AND (r -> 'consumo' ->> 'proteina')::int = (toada.comida_do_dia(ana) -> 'total' ->> 'proteina')::int
                     AND (r -> 'consumo' ->> 'kcal')::int > 0,
                     'Ana: o mesmo total da Comida; veio ' || (r -> 'consumo')::text || ' e ' || (toada.comida_do_dia(ana) -> 'total')::text;
  n := n + 1; ASSERT (r -> 'agua' ->> 'ml')::int = (toada.comida_do_dia(ana) -> 'agua' ->> 'ml')::int, 'Ana: a mesma água da Comida';
  -- A água de ontem não conta hoje.
  INSERT INTO toada.registros_agua (pessoa_id, ml, bebido_em, dia, id_local)
  VALUES (ana, 500, now() - interval '1 day', hoje - 1, 'hc-ana-agua-ontem');
  n := n + 1; ASSERT (toada.hoje(ana) -> 'agua' ->> 'ml')::int = 550, 'a água de ontem fica fora';

  -- 4. De 14 a 17 (Lucas) e com histórico de transtorno alimentar (Bia): sem as calorias, nem a chave.
  PERFORM toada.registrar_refeicao(lucas, jsonb_build_object('id_local', 'hc-lucas-ref-01', 'itens', jsonb_build_array(jsonb_build_object('alimento_id', arroz, 'medida', 'colher de sopa', 'quantidade', 4))));
  PERFORM toada.registrar_refeicao(bia, jsonb_build_object('id_local', 'hc-bia-ref-01', 'itens', jsonb_build_array(jsonb_build_object('alimento_id', frango, 'medida', 'filé', 'quantidade', 1))));
  r := toada.hoje(lucas);
  n := n + 1; ASSERT r ->> 'faixa' = '14_17' AND (r -> 'consumo' ->> 'refeicoes')::int = 1 AND (r -> 'consumo' ->> 'proteina') IS NOT NULL
                     AND NOT ((r -> 'consumo')::text ~ com_calorias), 'Lucas: sem calorias no consumo; veio ' || (r -> 'consumo')::text;
  r := toada.hoje(bia);
  n := n + 1; ASSERT (r -> 'consumo' ->> 'refeicoes')::int = 1 AND NOT ((r -> 'consumo')::text ~ com_calorias),
                     'Bia (transtorno alimentar): sem calorias no consumo; veio ' || (r -> 'consumo')::text;
  -- O alerta de transtorno alimentar também tira as calorias de quem não tinha o histórico.
  PERFORM toada.abrir_alerta(ana, 'transtorno_alimentar', 'dani');
  n := n + 1; ASSERT NOT ((toada.hoje(ana) -> 'consumo')::text ~ com_calorias), 'Ana com o alerta de transtorno alimentar: sem calorias';
  UPDATE toada.alertas_seguranca SET encerrado_em = now(), encerrado_como = 'atendido' WHERE pessoa_id = ana AND motivo = 'transtorno_alimentar';
  n := n + 1; ASSERT (toada.hoje(ana) -> 'consumo')::text ~ '"kcal"\s*:', 'Ana sem o alerta: as calorias voltam';

  -- 5. O "Entendi" da energia baixa: o aviso sai do Hoje, o alerta continua valendo (V6 e o déficit).
  a1 := (toada.abrir_alerta(ana, 'energia_baixa', 'regra', 7) ->> 'id')::uuid;
  a2 := (toada.abrir_alerta(ana, 'dor_peito', 'pessoa') ->> 'id')::uuid;
  r := toada.hoje(ana);
  n := n + 1; ASSERT jsonb_array_length(r -> 'espera') = 2 AND r -> 'espera' -> 1 ->> 'motivo' = 'energia_baixa', 'antes: os dois alertas; veio ' || (r -> 'espera')::text;
  n := n + 1; ASSERT toada.entender_alerta(ana, a2) ->> 'motivo' = 'so_atendido', 'a dor no peito não tem "Entendi"';
  n := n + 1; ASSERT toada.entender_alerta(ana, gen_random_uuid()) ->> 'motivo' = 'sem_alerta', 'alerta que não existe: sem_alerta';
  n := n + 1; ASSERT toada.entender_alerta(lucas, a1) ->> 'motivo' = 'sem_alerta', 'o alerta de outra pessoa: sem_alerta';
  n := n + 1; ASSERT toada.entender_alerta(gen_random_uuid(), a1) ->> 'motivo' = 'sem_conta', 'sem conta: sem_conta';
  n := n + 1; ASSERT (toada.entender_alerta(ana, a1) ->> 'ok')::boolean, 'a energia baixa: entendido';
  n := n + 1; ASSERT (SELECT entendido_em IS NOT NULL AND encerrado_em IS NULL FROM toada.alertas_seguranca WHERE id = a1), 'entendido, e o alerta continua aberto';
  r := toada.hoje(ana);
  n := n + 1; ASSERT jsonb_array_length(r -> 'espera') = 1 AND r -> 'espera' -> 0 ->> 'motivo' = 'dor_peito', 'depois: só a dor no peito no Hoje; veio ' || (r -> 'espera')::text;
  n := n + 1; ASSERT toada.alertas_da_pessoa(ana) @> jsonb_build_array(jsonb_build_object('id', a1)), 'em V6, a energia baixa continua, com "Já fui atendido"';
  n := n + 1; ASSERT 'energia_baixa' = ANY (toada.alertas_ativos(ana)), 'o alerta continua valendo (o déficit segue fora)';
  -- Tocar de novo não muda a data.
  UPDATE toada.alertas_seguranca SET entendido_em = now() - interval '1 hour' WHERE id = a1;
  n := n + 1; ASSERT (toada.entender_alerta(ana, a1) ->> 'ok')::boolean
                     AND (SELECT entendido_em < now() - interval '30 minutes' FROM toada.alertas_seguranca WHERE id = a1), 'de novo: a data fica';
  -- A coluna só vale na energia baixa.
  BEGIN
    UPDATE toada.alertas_seguranca SET entendido_em = now() WHERE id = a2;
    RAISE EXCEPTION 'entendido_em gravado na dor no peito';
  EXCEPTION WHEN check_violation THEN
    n := n + 1;
  END;
  -- Nos meus dados, o entendido_em da energia baixa.
  r := toada.meus_dados(ana);
  n := n + 1; ASSERT (SELECT bool_and(a ? 'entendido_em') FROM jsonb_array_elements(r -> 'seguranca' -> 'alertas') a WHERE a ->> 'motivo' = 'energia_baixa')
                     AND NOT EXISTS (SELECT 1 FROM jsonb_array_elements(r -> 'seguranca' -> 'alertas') a WHERE a ->> 'motivo' <> 'energia_baixa' AND a ? 'entendido_em')
                     AND r ? 'avisos' AND r -> 'conta' ->> 'email' = 'ana@exemplo.test',
                     'meus dados: o entendido_em na energia baixa, e o resto igual; veio ' || (r -> 'seguranca' -> 'alertas')::text;
  -- Um alerta novo de energia baixa (depois de o de antes sair) aparece de novo no Hoje.
  UPDATE toada.alertas_seguranca SET encerrado_em = now(), encerrado_como = 'regra' WHERE id = a1;
  PERFORM toada.abrir_alerta(ana, 'energia_baixa', 'regra', 7);
  n := n + 1; ASSERT (toada.hoje(ana) -> 'espera') @> '[{"motivo": "energia_baixa"}]', 'o alerta novo volta ao Hoje';

  -- 6. A falha da IA só na última mensagem da pessoa (sql/045; DEC-210).
  UPDATE toada.textos_fixos SET estado = 'publicada', publicado_em = now() WHERE chave = 'dani.instrucoes' AND estado <> 'publicada';
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, registrado_em) VALUES (bia, 'ia_fora_do_brasil', true, 't1', now() - interval '1 hour');
  ma := (toada.pedido_dani(bia, jsonb_build_object('texto', 'Mensagem A', 'id_local', gen_random_uuid()), '{}') ->> 'mensagem_id')::bigint;
  mb := (toada.pedido_dani(bia, jsonb_build_object('texto', 'Mensagem B', 'id_local', gen_random_uuid()), '{}') ->> 'mensagem_id')::bigint;
  n := n + 1; ASSERT ma IS NOT NULL AND mb > ma, 'as duas mensagens gravadas';
  PERFORM toada.gravar_conversa(bia, jsonb_build_object('origem', 'ia', 'mensagem_id', mb, 'resposta', '{"texto": "Resposta de B."}'::jsonb, 'conferencia', '{}'::jsonb));
  qtd := (SELECT count(*) FROM toada.mensagens WHERE pessoa_id = bia);
  -- A falha de A chega depois de B respondida: nada se grava, e volta reenvio_antigo.
  r := toada.registrar_falha_ia(bia, jsonb_build_object('onde', 'conversa', 'tipo', 'sem_credito', 'mensagem_id', ma));
  n := n + 1; ASSERT NOT (r ->> 'ok')::boolean AND r ->> 'motivo' = 'reenvio_antigo' AND r ? 'fora_do_ar' AND NOT r ? 'respostas',
                     'a falha de A depois de B: reenvio_antigo; veio ' || r::text;
  n := n + 1; ASSERT (SELECT count(*) FROM toada.mensagens WHERE pessoa_id = bia) = qtd, 'nada gravado depois da resposta de B';
  n := n + 1; ASSERT (SELECT texto FROM toada.mensagens WHERE pessoa_id = bia ORDER BY id DESC LIMIT 1) = 'Resposta de B.', 'a última continua a resposta de B';
  -- A falha de B, que já tem resposta (dois pedidos ao mesmo tempo): volta a resposta gravada, sem gravar outra.
  r := toada.registrar_falha_ia(bia, jsonb_build_object('onde', 'conversa', 'tipo', 'cortada', 'mensagem_id', mb));
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND (r ->> 'repetida')::boolean AND r -> 'respostas' -> 0 ->> 'texto' = 'Resposta de B.'
                     AND (SELECT count(*) FROM toada.mensagens WHERE pessoa_id = bia) = qtd, 'B já respondida: a resposta gravada; veio ' || r::text;
  -- A última mensagem sem resposta: a falha entra, como antes.
  ma := (toada.pedido_dani(bia, jsonb_build_object('texto', 'Mensagem C', 'id_local', gen_random_uuid()), '{}') ->> 'mensagem_id')::bigint;
  r := toada.registrar_falha_ia(bia, jsonb_build_object('onde', 'conversa', 'tipo', 'sem_credito', 'mensagem_id', ma));
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND r -> 'respostas' -> 0 ->> 'origem' = 'falha'
                     AND (SELECT origem FROM toada.mensagens WHERE pessoa_id = bia ORDER BY id DESC LIMIT 1) = 'falha', 'C sem resposta: "a Dani volta logo" gravada; veio ' || r::text;
  -- Sem mensagem (o número não é dela, ou não veio): a resposta fixa volta e nada se grava.
  qtd := (SELECT count(*) FROM toada.mensagens WHERE pessoa_id = bia);
  r := toada.registrar_falha_ia(bia, jsonb_build_object('onde', 'conversa', 'tipo', 'servidor', 'mensagem_id', 'abc'));
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND jsonb_array_length(r -> 'respostas') = 1 AND (SELECT count(*) FROM toada.mensagens WHERE pessoa_id = bia) = qtd,
                     'mensagem_id que não serve: a resposta fixa, sem gravar';
  n := n + 1; ASSERT toada.registrar_falha_ia(bia, '{"onde": "resumo", "tipo": "servidor"}') ? 'fora_do_ar', 'o resumo continua igual';

  RAISE NOTICE 'ok: hoje_completo (% conferências)', n;
END
$$;
