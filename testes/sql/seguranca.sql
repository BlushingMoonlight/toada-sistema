-- testes/sql/seguranca.sql — O teste da cintura, das lesões, do histórico de peso e do alerta de segurança (sql/022,
-- DEC-175).
--
-- O que é: pessoas inventadas, numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com ROLLBACK).
-- Nenhum dado de pessoa real: e-mails @exemplo.test, a Ana e o Lucas de jornadas.md.

ALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;

DO $$
DECLARE
  hoje  date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  ana   uuid := gen_random_uuid();
  lucas uuid := gen_random_uuid();
  bia   uuid := gen_random_uuid();
  n     int := 0;
  r jsonb;
  v_id uuid;
  v_al uuid;
BEGIN
  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado, rotina_trabalho)
  VALUES (ana, 'ana@exemplo.test', 'Ana', (hoje - interval '32 years')::date, 'ativa', 'sentado'),
         (lucas, 'lucas@exemplo.test', 'Lucas', (hoje - interval '15 years')::date, 'ativa', 'sentado'),
         (bia, 'bia@exemplo.test', 'Bia', (hoje - interval '29 years')::date, 'ativa', 'sentado');
  INSERT INTO toada.corpo (pessoa_id, sexo_calculo, altura_cm) VALUES (ana, 'feminino', 168), (lucas, 'masculino', 172);
  INSERT INTO toada.pesagens (pessoa_id, peso_kg, medido_em) VALUES (ana, 70, now() - interval '1 day'), (lucas, 58, now() - interval '1 day');
  INSERT INTO toada.saude (pessoa_id, dor_peito, tontura_desmaio, problema_coracao, pressao_sem_controle, medico_evitar, osso_articulacao,
                           outra_cronica, remedio_cronico, doenca_renal, diabetes_insulina, remedio_emagrecer, historico_ta)
  VALUES (ana, false, false, false, false, false, false, false, false, false, 'nao', 'nao', 'nao'),
         (lucas, false, false, false, false, false, false, false, false, false, NULL, NULL, NULL);
  INSERT INTO toada.objetivos (pessoa_id, objetivo, modalidades, local_treino, dias_treino)
  VALUES (ana, 'perder_gordura', ARRAY['musculacao'], 'academia_completa', 4), (lucas, 'ganhar_massa', ARRAY['musculacao'], 'academia_completa', 3);

  -- Sem o consentimento de saúde, nada se grava (DEC-135).
  r := toada.registrar_medidas(ana, '{"medidas": [{"tipo": "cintura", "valor_cm": 78}]}');
  n := n + 1; ASSERT r ->> 'motivo' = 'sem_consentimento', 'sem consentimento: não grava medida; veio ' || r::text;
  n := n + 1; ASSERT toada.mudar_lesao(ana, '{"acao": "registrar", "regiao": "joelho"}') ->> 'motivo' = 'sem_consentimento', 'sem consentimento: não grava lesão';
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto) VALUES (ana, 'saude', true, 't1'), (lucas, 'saude', true, 't1');

  -- A cintura (V2 e o "Aos poucos"), com o lado escolhido para as medidas de um lado só (que abrem na entrega 4).
  r := toada.registrar_medidas(ana, '{"medidas": [{"tipo": "cintura", "valor_cm": 78.24}, {"tipo": "cintura", "valor_cm": 78.5}], "lado": "esquerdo"}');
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND (r ->> 'gravadas')::int = 2 AND r ->> 'lado' = 'esquerdo', 'duas cinturas e o lado; veio ' || r::text;
  n := n + 1; ASSERT (SELECT min(valor_cm) FROM toada.medidas WHERE pessoa_id = ana AND tipo = 'cintura') = 78.2, 'a cintura com uma casa';
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.medidas WHERE pessoa_id = ana AND lado IS NOT NULL), 'a cintura sem lado';
  -- As 11 medidas da fita abriram na entrega 4 (sql/062, DEC-271); um tipo fora do dicionário continua recusado.
  n := n + 1; ASSERT toada.registrar_medidas(ana, '{"medidas": [{"tipo": "coxa", "valor_cm": 36}]}') ->> 'motivo' = 'dado_invalido', 'tipo fora do dicionário: recusa';
  -- Uma inválida: nenhuma entra, e o lado não muda (todas ou nenhuma).
  r := toada.registrar_medidas(ana, '{"medidas": [{"tipo": "cintura", "valor_cm": 80}, {"tipo": "cintura", "valor_cm": 5}], "lado": "direito"}');
  n := n + 1; ASSERT r ->> 'motivo' = 'dado_invalido' AND (SELECT count(*) FROM toada.medidas WHERE pessoa_id = ana) = 2
                     AND (SELECT lado_medida FROM toada.corpo WHERE pessoa_id = ana) = 'esquerdo', 'uma inválida: nenhuma entra e o lado fica; veio ' || r::text;
  -- De 14 a 17, nenhuma medida da fita (DEC-066).
  n := n + 1; ASSERT toada.registrar_medidas(lucas, '{"medidas": [{"tipo": "cintura", "valor_cm": 70}]}') ->> 'motivo' = 'so_18_ou_mais', '14 a 17: sem medidas';
  n := n + 1; ASSERT toada.ver_perfil(ana) -> 'medidas' -> 0 ->> 'tipo' IS NOT NULL AND toada.ver_perfil(ana) -> 'corpo' ->> 'lado_medida' = 'esquerdo', 'o perfil mostra as medidas e o lado';

  -- As lesões: região do catálogo, sem lado na lombar; "melhorou" tira da lista.
  r := toada.mudar_lesao(ana, '{"acao": "registrar", "regiao": "joelho", "lado": "direito", "desde": "2026-11-20", "piora_com_movimento": "sim"}');
  v_id := (r ->> 'id')::uuid;
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND jsonb_array_length(r -> 'lesoes') = 1, 'lesão no joelho; veio ' || r::text;
  r := toada.mudar_lesao(ana, '{"acao": "registrar", "regiao": "lombar", "lado": "direito"}');
  n := n + 1; ASSERT (SELECT lado FROM toada.lesoes WHERE id = (r ->> 'id')::uuid) IS NULL
                     AND (SELECT piora_com_movimento FROM toada.lesoes WHERE id = (r ->> 'id')::uuid) = 'nao_sei', 'lombar sem lado; piora "não sei" por padrão';
  n := n + 1; ASSERT toada.mudar_lesao(ana, '{"acao": "registrar", "regiao": "cabeca"}') ->> 'motivo' = 'dado_invalido', 'região fora do catálogo: recusa';
  n := n + 1; ASSERT toada.mudar_lesao(ana, jsonb_build_object('acao', 'registrar', 'regiao', 'ombro', 'desde', hoje + 3)) ->> 'motivo' = 'dado_invalido', 'desde no futuro: recusa';
  n := n + 1; ASSERT toada.mudar_lesao(ana, '{"acao": "registrar", "regiao": "ombro", "desde": "ontem"}') ->> 'motivo' = 'dado_invalido', 'data inválida: recusa';
  r := toada.mudar_lesao(ana, jsonb_build_object('acao', 'melhorou', 'id', v_id));
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND jsonb_array_length(r -> 'lesoes') = 1, 'melhorou: sai da lista; veio ' || r::text;
  n := n + 1; ASSERT toada.mudar_lesao(ana, jsonb_build_object('acao', 'melhorou', 'id', v_id)) ->> 'motivo' = 'sem_lesao', 'melhorou de novo: não existe';
  n := n + 1; ASSERT toada.mudar_lesao(lucas, jsonb_build_object('acao', 'melhorou', 'id', v_id)) ->> 'motivo' = 'sem_lesao', 'a lesão de outra pessoa: não existe';
  n := n + 1; ASSERT (toada.mudar_lesao(lucas, '{"acao": "registrar", "regiao": "punho", "lado": "esquerdo"}') ->> 'ok')::boolean, '14 a 17: lesão vale (protege o treino)';

  -- O histórico de peso: só 18 ou mais; o menor não passa do maior; tudo vazio apaga.
  r := toada.salvar_historico_peso(ana, '{"peso_maior_kg": 82, "peso_menor_kg": 58, "tentativas": "uma_ou_duas"}');
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND (r -> 'historico_peso' ->> 'peso_maior_kg')::numeric = 82, 'histórico de peso; veio ' || r::text;
  n := n + 1; ASSERT toada.salvar_historico_peso(ana, '{"peso_maior_kg": 60, "peso_menor_kg": 70}') ->> 'motivo' = 'dado_invalido', 'menor acima do maior: recusa';
  n := n + 1; ASSERT toada.salvar_historico_peso(ana, '{"tentativas": "mil"}') ->> 'motivo' = 'dado_invalido', 'opção que não existe: recusa';
  n := n + 1; ASSERT toada.salvar_historico_peso(lucas, '{"tentativas": "nenhuma"}') ->> 'motivo' = 'so_18_ou_mais', '14 a 17: sem histórico de peso';

  -- O alerta de segurança: um por motivo, o que ele pausa e como sai.
  n := n + 1; ASSERT NOT (toada.restricoes(ana) ->> 'sem_deficit')::boolean, 'Ana sem alerta: pode ter déficit';
  r := toada.abrir_alerta(ana, 'transtorno_alimentar', 'dani');
  v_al := (r ->> 'id')::uuid;
  n := n + 1; ASSERT (r ->> 'novo')::boolean AND NOT (toada.abrir_alerta(ana, 'transtorno_alimentar', 'dani') ->> 'novo')::boolean, 'um aberto por motivo';
  r := toada.restricoes(ana);
  n := n + 1; ASSERT (r ->> 'sem_deficit')::boolean AND (r ->> 'sem_calorias_a_vista')::boolean AND r -> 'motivos' ? 'alerta_transtorno_alimentar',
                     'transtorno alimentar: sem déficit e sem calorias à vista; veio ' || r::text;
  r := toada.metas_do_dia(ana);
  n := n + 1; ASSERT NOT (r -> 'metas' ? 'calorias') AND NOT (r -> 'metas' ? 'gasto'), 'com o alerta, as metas não mostram calorias; veio ' || r::text;
  n := n + 1; ASSERT NOT (toada.por_que(ana, 'proteina') -> 'conta' ? 'deficit'), 'com o alerta, o PQ não fala de déficit';
  n := n + 1; ASSERT toada.abrir_alerta(ana, 'dor_peito', 'pessoa', 3) ->> 'motivo' = 'dado_invalido', 'dor no peito não tem prazo';
  PERFORM toada.abrir_alerta(ana, 'dor_peito', 'pessoa');
  r := toada.restricoes(ana);
  n := n + 1; ASSERT (r ->> 'treino_bloqueado')::boolean AND (r ->> 'sem_progressao')::boolean, 'dor no peito: treino parado';
  n := n + 1; ASSERT jsonb_array_length(toada.ver_perfil(ana) -> 'alertas') = 2, 'V6 mostra os dois alertas';
  -- A regra não tira transtorno alimentar nem dor no peito.
  n := n + 1; ASSERT NOT toada.encerrar_alerta_pela_regra(ana, 'transtorno_alimentar'), 'transtorno alimentar não sai pela regra';
  -- "Já fui atendido".
  n := n + 1; ASSERT toada.encerrar_alerta(lucas, v_al) ->> 'motivo' = 'sem_alerta', 'o alerta de outra pessoa: não existe';
  r := toada.encerrar_alerta(ana, v_al);
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND jsonb_array_length(r -> 'alertas') = 1, 'atendido: sai; veio ' || r::text;
  n := n + 1; ASSERT NOT (toada.restricoes(ana) ->> 'sem_calorias_a_vista')::boolean, 'sem o alerta: as calorias voltam';
  n := n + 1; ASSERT (SELECT encerrado_como FROM toada.alertas_seguranca WHERE id = v_al) = 'atendido', 'fica registrado como atendido';
  -- Energia baixa com prazo: vale até o prazo; vencido, não vale e sai ao abrir outro.
  PERFORM toada.abrir_alerta(ana, 'energia_baixa', 'regra', 7);
  n := n + 1; ASSERT 'energia_baixa' = ANY (toada.alertas_ativos(ana)), 'energia baixa vale no prazo';
  UPDATE toada.alertas_seguranca SET sai_em = now() - interval '1 minute' WHERE pessoa_id = ana AND motivo = 'energia_baixa';
  n := n + 1; ASSERT NOT ('energia_baixa' = ANY (toada.alertas_ativos(ana))), 'vencido: não vale';
  PERFORM toada.abrir_alerta(ana, 'energia_baixa', 'regra', 7);
  n := n + 1; ASSERT (SELECT count(*) FROM toada.alertas_seguranca WHERE pessoa_id = ana AND motivo = 'energia_baixa' AND encerrado_como = 'tempo') = 1
                     AND (SELECT count(*) FROM toada.alertas_seguranca WHERE pessoa_id = ana AND motivo = 'energia_baixa' AND encerrado_em IS NULL) = 1,
                     'o vencido sai pelo tempo e o novo abre';
  n := n + 1; ASSERT toada.encerrar_alerta_pela_regra(ana, 'energia_baixa'), 'a energia voltou: a regra encerra';
  n := n + 1; ASSERT NOT ('energia_baixa' = ANY (toada.alertas_ativos(ana))), 'a energia voltou: não vale mais';

  -- De 14 a 17: o IMC por idade pausa as propostas, nunca aparece ao adolescente e só sai pela regra.
  r := toada.abrir_alerta(lucas, 'imc_idade', 'regra');
  v_al := (r ->> 'id')::uuid;
  n := n + 1; ASSERT (toada.restricoes(lucas) ->> 'pausa_propostas')::boolean, 'IMC por idade: propostas paradas';
  n := n + 1; ASSERT jsonb_array_length(toada.ver_perfil(lucas) -> 'alertas') = 0, 'IMC por idade: nunca aparece ao adolescente';
  n := n + 1; ASSERT jsonb_array_length(toada.meus_dados(lucas) -> 'seguranca' -> 'alertas') = 0, 'IMC por idade: nem nos meus dados (Q-223)';
  n := n + 1; ASSERT toada.encerrar_alerta(lucas, v_al) ->> 'motivo' = 'so_pela_regra', 'IMC por idade: não sai pelo "Já fui atendido"';
  r := toada.restricoes(lucas);
  n := n + 1; ASSERT jsonb_array_length(r -> 'alertas') = 0 AND NOT (r -> 'motivos') ? 'alerta_imc_idade', 'IMC por idade: fora das restrições que a pessoa vê; veio ' || r::text;
  n := n + 1; ASSERT NOT (toada.meus_dados(lucas) -> 'perfil' -> 'restricoes' -> 'motivos') ? 'alerta_imc_idade', 'IMC por idade: nem nas restrições dos meus dados';
  n := n + 1; ASSERT toada.abrir_alerta(ana, 'imc_idade', 'regra') ->> 'motivo' = 'so_14_a_17', 'IMC por idade: só abre de 14 a 17';
  -- Quem faz 18 sai do IMC por idade sozinho.
  UPDATE toada.pessoas SET data_nascimento = (hoje - interval '18 years')::date WHERE id = lucas;
  n := n + 1; ASSERT NOT (toada.restricoes(lucas) ->> 'pausa_propostas')::boolean, '18 anos: o IMC por idade não pausa mais';
  PERFORM toada.encerrar_alertas_vencidos(lucas);
  n := n + 1; ASSERT (SELECT encerrado_como FROM toada.alertas_seguranca WHERE id = v_al) = 'regra', '18 anos: o IMC por idade sai pela regra';
  UPDATE toada.pessoas SET data_nascimento = (hoje - interval '15 years')::date WHERE id = lucas;
  -- O alerta abre mesmo sem o consentimento de saúde (trava de proteção, DEC-175).
  n := n + 1; ASSERT (toada.abrir_alerta(bia, 'transtorno_alimentar', 'dani') ->> 'ok')::boolean, 'alerta sem consentimento: abre';
  n := n + 1; ASSERT toada.abrir_alerta(ana, NULL, 'dani') ->> 'motivo' = 'dado_invalido', 'motivo vazio: recusa';

  -- Os meus dados e o apagar.
  r := toada.meus_dados(ana) -> 'seguranca';
  n := n + 1; ASSERT jsonb_array_length(r -> 'medidas') = 2 AND jsonb_array_length(r -> 'lesoes') = 2 AND r -> 'historico_peso' IS NOT NULL
                     AND jsonb_array_length(r -> 'alertas') >= 3, 'meus dados: medidas, lesões (com a que melhorou), histórico de peso e alertas; veio ' || r::text;
  r := toada.apagar_perfil(ana, 'saude');
  n := n + 1; ASSERT (r ->> 'alertas_mantidos')::int = 1, 'apagar a saúde: diz quantos alertas ficaram; veio ' || r::text;
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.lesoes WHERE pessoa_id = ana) AND NOT EXISTS (SELECT 1 FROM toada.historico_peso WHERE pessoa_id = ana),
                     'apagar a saúde: as lesões e o histórico de peso saem';
  n := n + 1; ASSERT (SELECT count(*) FROM toada.alertas_seguranca WHERE pessoa_id = ana) = 1 AND 'dor_peito' = ANY (toada.alertas_ativos(ana)),
                     'apagar a saúde: o alerta que vale fica; os que saíram, apaga';
  PERFORM toada.apagar_perfil(ana, 'corpo');
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.medidas WHERE pessoa_id = ana), 'apagar o corpo: as medidas saem';
  -- A data corrigida para menos de 18 apaga o que só existe para adultos.
  INSERT INTO toada.corpo (pessoa_id, sexo_calculo, altura_cm) VALUES (ana, 'feminino', 168);
  INSERT INTO toada.saude (pessoa_id, dor_peito, tontura_desmaio, problema_coracao, pressao_sem_controle, medico_evitar, osso_articulacao,
                           outra_cronica, remedio_cronico, doenca_renal) VALUES (ana, false, false, false, false, false, false, false, false, false);
  PERFORM toada.registrar_medidas(ana, '{"medidas": [{"tipo": "cintura", "valor_cm": 77}]}');
  PERFORM toada.salvar_historico_peso(ana, '{"tentativas": "nenhuma"}');
  UPDATE toada.pessoas SET data_nascimento = (hoje - interval '16 years')::date WHERE id = ana;
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.medidas WHERE pessoa_id = ana) AND NOT EXISTS (SELECT 1 FROM toada.historico_peso WHERE pessoa_id = ana),
                     'data corrigida para 16: medidas e histórico de peso saem';

  RAISE NOTICE 'ok: % conferências da segurança', n;
END $$;
