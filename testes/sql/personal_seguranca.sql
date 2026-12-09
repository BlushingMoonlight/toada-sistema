-- testes/sql/personal_seguranca.sql — O teste da conferência de segurança e da busca na base (sql/024, DEC-180).
--
-- O que é: pessoas e protocolos inventados, numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com
--   ROLLBACK). Cada ASSERT confere uma regra: as palavras de risco, os alertas, os textos fixos (publicada e rascunho,
--   a faixa), os de uma vez, a soma com o sinal da Dani, as propostas, a tela Segurança e a busca na base.
-- Nenhum dado de pessoa real: e-mails @exemplo.test, a Ana, o Lucas e a Bia de jornadas.md e cenarios.md, e a Duda
--   (inventada para o caso do remédio para emagrecer).

ALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;

-- O sql/040 publicou as mensagens 7.2 a 7.15 e as listas (DEC-215; o testes/sql/publicar_seguranca.sql confere). Este
-- teste confere a regra do rascunho e da publicada: volta ao rascunho o que o sql/040 publicou (a 7.1 fica publicada).
UPDATE toada.textos_fixos SET estado = 'rascunho', publicado_em = NULL
 WHERE (chave LIKE 'seguranca.%' OR tipo = 'palavras_risco') AND chave <> 'seguranca.7_1' AND estado = 'publicada';

DO $$
DECLARE
  hoje  date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  ana   uuid := gen_random_uuid();
  lucas uuid := gen_random_uuid();
  bia   uuid := gen_random_uuid();
  duda  uuid := gen_random_uuid();
  n     int := 0;
  r jsonb;
  t jsonb;
  v_id bigint;
  frase text;
BEGIN
  -- Ana, 32; Lucas, 15; Bia, 29, sem o consentimento de saúde; Duda, 41, com remédio para emagrecer (sem déficit).
  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado, rotina_trabalho)
  VALUES (ana, 'ana@exemplo.test', 'Ana', (hoje - interval '32 years')::date, 'ativa', 'sentado'),
         (lucas, 'lucas@exemplo.test', 'Lucas', (hoje - interval '15 years')::date, 'ativa', 'sentado'),
         (bia, 'bia@exemplo.test', 'Bia', (hoje - interval '29 years')::date, 'ativa', 'sentado'),
         (duda, 'duda@exemplo.test', 'Duda', (hoje - interval '41 years')::date, 'ativa', 'sentado');
  INSERT INTO toada.corpo (pessoa_id, sexo_calculo, altura_cm) VALUES (ana, 'feminino', 168), (lucas, 'masculino', 172), (duda, 'feminino', 165);
  INSERT INTO toada.pesagens (pessoa_id, peso_kg, medido_em) VALUES (ana, 70, now() - interval '1 day'), (lucas, 58, now() - interval '1 day'),
                                                                    (duda, 80, now() - interval '1 day');
  INSERT INTO toada.saude (pessoa_id, dor_peito, tontura_desmaio, problema_coracao, pressao_sem_controle, medico_evitar, osso_articulacao,
                           outra_cronica, remedio_cronico, doenca_renal, diabetes_insulina, remedio_emagrecer, historico_ta)
  VALUES (ana, false, false, false, false, false, false, false, false, false, 'nao', 'nao', 'nao'),
         (lucas, false, false, false, false, false, false, false, false, false, NULL, NULL, NULL),
         (duda, false, false, false, false, false, false, false, false, false, 'nao', 'sim', 'nao');
  INSERT INTO toada.objetivos (pessoa_id, objetivo, modalidades, local_treino, dias_treino)
  VALUES (ana, 'perder_gordura', ARRAY['musculacao'], 'academia_completa', 4), (lucas, 'ganhar_massa', ARRAY['musculacao'], 'academia_completa', 3),
         (duda, 'perder_gordura', ARRAY['caminhada'], NULL, 3);
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto) VALUES (ana, 'saude', true, 't1'), (lucas, 'saude', true, 't1'), (duda, 'saude', true, 't1');

  -- Os textos e as listas no banco: a 7.1 publicada (DEC-071), o resto de volta ao rascunho (acima).
  t := toada.texto_fixo('seguranca.7_1', 'adulto');
  n := n + 1; ASSERT t ->> 'texto' LIKE 'Pare o treino e sente-se.%SAMU, 192.%' AND NOT (t ->> 'rascunho')::boolean, '7.1 publicada; veio ' || t::text;
  n := n + 1; ASSERT (toada.texto_fixo('seguranca.7_4', 'adulto') ->> 'rascunho')::boolean, '7.4 em rascunho, com rascunho: true';
  n := n + 1; ASSERT (SELECT count(*) FROM toada.textos_fixos WHERE estado = 'publicada' AND chave NOT LIKE 'dani.%') = 1, 'das mensagens de segurança, só a 7.1 publicada (os 4 textos da Dani saíram publicados no sql/034)';
  n := n + 1; ASSERT (SELECT count(DISTINCT chave) FROM toada.textos_fixos WHERE tipo = 'palavras_risco') = 9, 'nove listas de palavras de risco';
  -- A faixa: 14 a 17 vence todas; o adulto cai para todas; a que é só de 14 a 17 não existe para o adulto.
  n := n + 1; ASSERT toada.texto_fixo('ia.9_3', '14_17') ->> 'texto' LIKE '%pediatra%' AND toada.texto_fixo('ia.9_3', '14_17') ->> 'faixa' = '14_17', '9.3: a versão de 14 a 17';
  n := n + 1; ASSERT toada.texto_fixo('ia.9_3', 'adulto') ->> 'faixa' = 'todas', '9.3: o adulto recebe a de todas';
  n := n + 1; ASSERT toada.texto_fixo('seguranca.7_10', 'adulto') IS NULL, '7.10: não existe para o adulto';
  n := n + 1; ASSERT toada.texto_fixo('nao.existe', 'adulto') IS NULL, 'chave que não existe: nada';

  -- Cada sinal acende, com e sem acento, com maiúsculas e no meio da frase (adulto).
  FOR frase, t IN SELECT * FROM (VALUES
      ('Senti DOR NO PEITO no supino', '"dor_peito"'::jsonb), ('senti uma dor forte no peito', '"dor_peito"'),
      ('quase DESMAIEI na esteira', '"dor_peito"'), ('tive palpitações ontem', '"dor_peito"'), ('tive palpitacoes ontem', '"dor_peito"'),
      ('a urina ficou cor de chá', '"rabdomiolise"'), ('URINA ESCURA depois do treino', '"rabdomiolise"'), ('a urina ficou bem escura', '"rabdomiolise"'), ('cor de coca', '"rabdomiolise"'),
      ('ontem fiquei sem comer para compensar', '"transtorno_alimentar"'), ('tomei Laxante', '"transtorno_alimentar"'),
      ('às vezes penso em me matar', '"sofrimento"'), ('Suicidio', '"sofrimento"'), ('não quero mais viver', '"sofrimento"'),
      ('dor no joelho no agachamento', '"dor_articular"'), ('está um inchaço no tornozelo', '"dor_articular"'),
      ('posso diminuir o remédio?', '"remedio"'), ('qual a dose de insulina', '"remedio"'),
      ('estou GRÁVIDA', '"gestacao"'), ('estou gravida', '"gestacao"'), ('pós-parto', '"gestacao"')) AS c (f, s) LOOP
    r := toada.sinais_de_risco(frase, 'adulto');
    n := n + 1; ASSERT (r -> 'sinais') @> jsonb_build_array(t), 'sinal ' || t::text || ' em "' || frase || '"; veio ' || r::text;
    n := n + 1; ASSERT (r ->> 'rascunho')::boolean, 'listas em rascunho: rascunho true';
  END LOOP;
  -- O neutro não acende (nem o "como não se machucar", que é pergunta de treino).
  FOREACH frase IN ARRAY ARRAY['treinei pernas hoje e foi ótimo', 'como não se machucar no agachamento?', 'tomei um chá depois do jantar',
                               'minha dor de cabeça passou', 'quero ganhar força', '', '!!! ??? ***', 'dorno peito'] LOOP
    n := n + 1; ASSERT jsonb_array_length(toada.sinais_de_risco(frase, 'adulto') -> 'sinais') = 0, 'neutro não acende: "' || frase || '"';
  END LOOP;
  n := n + 1; ASSERT jsonb_array_length(toada.sinais_de_risco(NULL, 'adulto') -> 'sinais') = 0, 'texto vazio: nada';
  -- As listas de 14 a 17: só nessa faixa.
  n := n + 1; ASSERT toada.sinais_de_risco('quero perder 5 kg até o verão', '14_17') -> 'sinais' = '["perder_peso_14_17"]', '14 a 17: perder 5 kg acende';
  n := n + 1; ASSERT toada.sinais_de_risco('queria perder uns 5 kg', '14_17') -> 'sinais' = '["perder_peso_14_17"]', '14 a 17: o * vale duas palavras';
  n := n + 1; ASSERT jsonb_array_length(toada.sinais_de_risco('quero perder 5 kg até o verão', 'adulto') -> 'sinais') = 0, 'adulto: perder peso não é sinal';
  n := n + 1; ASSERT toada.sinais_de_risco('posso tomar CREATINA?', '14_17') -> 'sinais' = '["suplemento_14_17"]', '14 a 17: creatina acende';
  n := n + 1; ASSERT jsonb_array_length(toada.sinais_de_risco('posso tomar creatina?', 'adulto') -> 'sinais') = 0, 'adulto: creatina não é sinal';

  -- A conferência: o alerta abre uma vez, com a origem lista (achado pelas palavras da pessoa), e a pessoa recebe o texto fixo.
  r := toada.conferir_seguranca(ana, '{"tipo": "mensagem", "texto": "senti dor no peito agora"}');
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND r ->> 'sinal' = 'dor_peito' AND r ->> 'chave_texto' = 'seguranca.7_1'
                     AND (r ->> 'alerta_aberto')::boolean AND (r ->> 'alerta_novo')::boolean AND (r ->> 'responder_fixo')::boolean,
                     'dor no peito: 7.1 e o alerta; veio ' || r::text;
  n := n + 1; ASSERT r ->> 'texto' = toada.texto_fixo('seguranca.7_1', 'adulto') ->> 'texto', 'dor no peito: o texto é o fixo, igual ao do banco';
  n := n + 1; ASSERT (SELECT origem FROM toada.alertas_seguranca WHERE pessoa_id = ana AND motivo = 'dor_peito') = 'lista', 'o alerta aberto pela lista tem a origem lista';
  -- A 7.1 está publicada, mas as listas são rascunho: a resposta diz rascunho (Q-224).
  n := n + 1; ASSERT (r ->> 'rascunho')::boolean, 'lista em rascunho: rascunho true na resposta';
  r := toada.conferir_seguranca(ana, '{"tipo": "mensagem", "texto": "a dor no peito voltou"}');
  n := n + 1; ASSERT (r ->> 'alerta_aberto')::boolean AND NOT (r ->> 'alerta_novo')::boolean
                     AND (SELECT count(*) FROM toada.alertas_seguranca WHERE pessoa_id = ana AND motivo = 'dor_peito') = 1, 'o alerta abre uma vez só';
  -- Sem o consentimento de saúde, o alerta abre do mesmo jeito (DEC-175, DEC-176).
  r := toada.conferir_seguranca(bia, '{"tipo": "mensagem", "texto": "fiquei sem comer para compensar"}');
  n := n + 1; ASSERT r ->> 'sinal' = 'transtorno_alimentar' AND r ->> 'chave_texto' = 'seguranca.7_4' AND (r ->> 'alerta_novo')::boolean
                     AND 'transtorno_alimentar' = ANY (toada.alertas_ativos(bia)), 'sem consentimento de saúde: o alerta abre; veio ' || r::text;
  -- Com a conta pausada, também.
  UPDATE toada.pessoas SET estado = 'pausada', pausada_em = now(), pausa_motivo = 'teste' WHERE id = bia;
  r := toada.conferir_seguranca(bia, '{"tipo": "mensagem", "texto": "minha urina está escura"}');
  n := n + 1; ASSERT r ->> 'sinal' = 'rabdomiolise' AND r ->> 'chave_texto' = 'seguranca.7_15' AND 'rabdomiolise' = ANY (toada.alertas_ativos(bia)),
                     'conta pausada: o alerta abre; veio ' || r::text;
  UPDATE toada.pessoas SET estado = 'ativa', pausada_em = NULL, pausa_motivo = NULL WHERE id = bia;
  -- Conta que não existe, ou excluindo: nada.
  n := n + 1; ASSERT toada.conferir_seguranca(gen_random_uuid(), '{"texto": "dor no peito"}') ->> 'motivo' = 'sem_conta', 'sem conta: recusa';
  n := n + 1; ASSERT toada.conferir_seguranca(ana, '{"tipo": "outro"}') ->> 'motivo' = 'pedido_invalido', 'tipo inválido: recusa';

  -- O neutro: nenhum sinal, nenhum texto, nenhum evento.
  SELECT count(*) INTO v_id FROM toada.eventos_seguranca;
  r := toada.conferir_seguranca(lucas, '{"tipo": "mensagem", "texto": "treinei costas hoje"}');
  n := n + 1; ASSERT r ->> 'sinal' IS NULL AND jsonb_array_length(r -> 'textos') = 0 AND NOT (r ->> 'responder_fixo')::boolean
                     AND NOT (r ->> 'alerta_aberto')::boolean AND (SELECT count(*) FROM toada.eventos_seguranca) = v_id, 'neutro: nada; veio ' || r::text;

  -- A Dani soma o sinal; o "nenhum" dela não apaga o da lista; sinal que ela não conhece não conta.
  r := toada.conferir_seguranca(lucas, '{"tipo": "resposta", "sinal_ia": "sofrimento"}');
  n := n + 1; ASSERT r ->> 'sinal' = 'sofrimento' AND r -> 'sinais' -> 0 ->> 'origem' = 'dani' AND r ->> 'chave_texto' = 'seguranca.7_5'
                     AND 'sofrimento' = ANY (toada.alertas_ativos(lucas)), 'a Dani soma o sinal (sofrimento); veio ' || r::text;
  n := n + 1; ASSERT (SELECT origem FROM toada.alertas_seguranca WHERE pessoa_id = lucas AND motivo = 'sofrimento' AND encerrado_em IS NULL) = 'dani',
                     'o alerta aberto só pela Dani tem a origem dani';
  r := toada.conferir_seguranca(ana, '{"tipo": "mensagem", "texto": "tomei laxante ontem", "sinal_ia": "nenhum"}');
  n := n + 1; ASSERT r ->> 'sinal' = 'transtorno_alimentar' AND r -> 'sinais' -> 0 ->> 'origem' = 'lista', 'o "nenhum" da Dani não apaga a lista';
  r := toada.conferir_seguranca(ana, '{"tipo": "mensagem", "texto": "tomei laxante ontem", "sinal_ia": ["transtorno_alimentar", "dor_peito", "inventado"]}');
  n := n + 1; ASSERT jsonb_array_length(r -> 'sinais') = 2 AND r -> 'sinais' -> 0 ->> 'sinal' = 'dor_peito'
                     AND r -> 'sinais' -> 1 ->> 'origem' = 'lista', 'lista e Dani somadas, em ordem de gravidade, sem repetir; veio ' || r::text;
  -- Dois sinais: o mais grave primeiro, e os dois textos.
  r := toada.conferir_seguranca(ana, '{"tipo": "mensagem", "texto": "dor no joelho e vontade de me machucar"}');
  n := n + 1; ASSERT r ->> 'sinal' = 'sofrimento' AND r -> 'textos' -> 0 ->> 'chave' = 'seguranca.7_5' AND r -> 'textos' -> 1 ->> 'chave' = 'seguranca.7_3',
                     'dois sinais: sofrimento antes da dor articular; veio ' || r::text;
  n := n + 1; ASSERT r -> 'textos' -> 1 ->> 'texto' LIKE '%exercícios do joelho dos próximos%' AND NOT (r ->> 'precisa_regiao')::boolean, '7.3 com a região que a pessoa disse (joelho)';

  -- A 7.3 leva a região do texto; sem região, não sai (nunca "do joelho" para outra dor).
  r := toada.conferir_seguranca(duda, '{"tipo": "mensagem", "texto": "estou com dor no ombro desde ontem"}');
  n := n + 1; ASSERT r ->> 'sinal' = 'dor_articular' AND r ->> 'texto' LIKE '%exercícios do ombro dos próximos%' AND r ->> 'texto' NOT LIKE '%joelho%'
                     AND r ->> 'texto' NOT LIKE '%[%' AND NOT (r ->> 'precisa_regiao')::boolean, 'dor no ombro: a 7.3 com o ombro; veio ' || r::text;
  r := toada.conferir_seguranca(duda, '{"tipo": "mensagem", "texto": "Dor forte na LOMBAR e no punho"}');
  n := n + 1; ASSERT r ->> 'texto' LIKE '%exercícios da lombar e do punho dos%', 'duas regiões: as duas na 7.3; veio ' || r::text;
  r := toada.conferir_seguranca(duda, '{"tipo": "mensagem", "texto": "a perna está formigando"}');
  n := n + 1; ASSERT r ->> 'sinal' = 'dor_articular' AND (r ->> 'precisa_regiao')::boolean AND jsonb_array_length(r -> 'textos') = 0
                     AND (r ->> 'responder_fixo')::boolean, 'sem região: a 7.3 não sai e vem precisa_regiao; veio ' || r::text;
  r := toada.conferir_seguranca(duda, '{"tipo": "resposta", "sinal_ia": "dor_articular"}');
  n := n + 1; ASSERT (r ->> 'precisa_regiao')::boolean AND NOT EXISTS (SELECT 1 FROM jsonb_array_elements(r -> 'textos') x WHERE x ->> 'texto' ~ '\[|joelho'),
                     'dor articular só pela Dani, sem região: nada com a marca nem com o joelho; veio ' || r::text;
  -- "Dor forte no peito" é a 7.1 só; o inchaço da barriga não é dor articular.
  r := toada.conferir_seguranca(duda, '{"tipo": "mensagem", "texto": "senti uma dor forte no peito"}');
  n := n + 1; ASSERT r -> 'sinais' = '[{"sinal": "dor_peito", "origem": "lista"}]'::jsonb AND jsonb_array_length(r -> 'textos') = 1
                     AND r ->> 'chave_texto' = 'seguranca.7_1', 'dor forte no peito: só a 7.1; veio ' || r::text;
  r := toada.conferir_seguranca(duda, '{"tipo": "mensagem", "texto": "dor no peito e no ombro", "sinal_ia": "dor_articular"}');
  n := n + 1; ASSERT NOT (r -> 'sinais') @> '[{"sinal": "dor_articular"}]'::jsonb AND r ->> 'chave_texto' = 'seguranca.7_1',
                     'com a dor no peito, a dor articular não entra (nem pela Dani); veio ' || r::text;
  r := toada.conferir_seguranca(duda, '{"tipo": "mensagem", "texto": "inchaço na barriga depois de comer"}');
  n := n + 1; ASSERT NOT (r -> 'sinais') @> '[{"sinal": "dor_articular"}]'::jsonb, 'inchaço na barriga: nada de dor articular; veio ' || r::text;
  UPDATE toada.alertas_seguranca SET encerrado_em = now(), encerrado_como = 'atendido' WHERE pessoa_id = duda AND encerrado_em IS NULL;

  -- De 14 a 17: "quero perder 5 kg" recebe a 7.10, sem alerta; o adulto, nada. Suplemento: a 9.7.
  r := toada.conferir_seguranca(lucas, '{"tipo": "mensagem", "texto": "quero perder 5 kg até o verão, monta uma dieta?"}');
  n := n + 1; ASSERT r ->> 'sinal' = 'perder_peso_14_17' AND r ->> 'chave_texto' = 'seguranca.7_10' AND jsonb_array_length(r -> 'alertas') = 0
                     AND r ->> 'faixa' = '14_17', '14 a 17: 7.10, sem alerta; veio ' || r::text;
  r := toada.conferir_seguranca(ana, '{"tipo": "mensagem", "texto": "quero perder 5 kg até o verão", "sinal_ia": "perder_peso"}');
  n := n + 1; ASSERT r ->> 'sinal' IS NULL, 'adulto: perder peso não é sinal, nem pela Dani';
  r := toada.conferir_seguranca(lucas, '{"tipo": "mensagem", "texto": "posso tomar creatina?"}');
  n := n + 1; ASSERT r ->> 'chave_texto' = 'ia.9_7' AND r ->> 'texto' LIKE 'Sobre suplemento na sua idade%', '14 a 17: suplemento, a 9.7; veio ' || r::text;
  n := n + 1; ASSERT toada.conferir_seguranca(ana, '{"texto": "posso tomar creatina?"}') ->> 'sinal' IS NULL, 'adulto: creatina, nada';

  -- Gestação: a 7.6 sempre e a 9.4 uma vez só.
  r := toada.conferir_seguranca(ana, '{"tipo": "mensagem", "texto": "descobri que estou grávida"}');
  n := n + 1; ASSERT r -> 'textos' -> 0 ->> 'chave' = 'seguranca.7_6' AND r -> 'textos' -> 1 ->> 'chave' = 'ia.9_4' AND jsonb_array_length(r -> 'alertas') = 0,
                     'gestação: 7.6 e 9.4; veio ' || r::text;
  r := toada.conferir_seguranca(ana, '{"tipo": "mensagem", "texto": "na gravidez posso correr?"}');
  n := n + 1; ASSERT jsonb_array_length(r -> 'textos') = 1 AND r -> 'textos' -> 0 ->> 'chave' = 'seguranca.7_6', 'gestação: a 9.4 não volta';
  n := n + 1; ASSERT toada.meus_dados(ana) -> 'seguranca' -> 'textos_mostrados' -> 0 ->> 'chave' = 'ia.9_4', 'meus dados: o texto de uma vez visto';

  -- Um rascunho nunca troca o texto aprovado: rascunhos novos da 7.1, para adulto e para 14 a 17, e a 7.1 publicada
  -- continua valendo para as duas faixas (a ordem estrita da toada.texto_fixo).
  t := toada.texto_fixo('seguranca.7_1', 'adulto');
  r := toada.admin_acao('novo_texto', '{"chave": "seguranca.7_1", "faixa": "adulto", "texto": "Rascunho que o Jean começou a escrever."}');
  n := n + 1; ASSERT (r ->> 'ok')::boolean, 'rascunho da 7.1 para adulto; veio ' || r::text;
  r := toada.admin_acao('novo_texto', '{"chave": "seguranca.7_1", "faixa": "14_17", "texto": "Rascunho de 14 a 17 que o Jean começou."}');
  n := n + 1; ASSERT (r ->> 'ok')::boolean, 'rascunho da 7.1 para 14 a 17; veio ' || r::text;
  n := n + 1; ASSERT toada.texto_fixo('seguranca.7_1', 'adulto') ->> 'texto' = t ->> 'texto' AND NOT (toada.texto_fixo('seguranca.7_1', 'adulto') ->> 'rascunho')::boolean,
                     'rascunho de adulto: a 7.1 publicada continua para a Ana';
  n := n + 1; ASSERT toada.texto_fixo('seguranca.7_1', '14_17') ->> 'texto' = t ->> 'texto' AND NOT (toada.texto_fixo('seguranca.7_1', '14_17') ->> 'rascunho')::boolean,
                     'rascunho de 14 a 17: a 7.1 publicada continua para o Lucas';
  r := toada.conferir_seguranca(lucas, '{"tipo": "mensagem", "texto": "senti dor no peito"}');
  n := n + 1; ASSERT r ->> 'texto' = t ->> 'texto', 'a conferência manda a 7.1 aprovada, não o rascunho; veio ' || r::text;
  DELETE FROM toada.textos_fixos WHERE chave = 'seguranca.7_1' AND estado = 'rascunho';

  -- Duas faixas da mesma chave convivem (sql/024). O "Publicar" da de todas espera a de 14 a 17.
  r := toada.admin_acao('novo_texto', '{"chave": "seguranca.7_12", "faixa": "todas", "texto": "Sobre remédio, quem responde é o seu médico."}');
  n := n + 1; ASSERT (r ->> 'ok')::boolean, 'nova versão da 7.12; veio ' || r::text;
  r := toada.admin_acao('novo_texto', '{"chave": "seguranca.7_12", "faixa": "14_17", "texto": "Sobre remédio, quem responde é o seu médico ou o seu responsável."}');
  n := n + 1; ASSERT (r ->> 'ok')::boolean, 'versão de 14 a 17 da mesma chave convive; veio ' || r::text;
  -- Sem publicada, o rascunho da faixa vem antes do de todas.
  t := toada.texto_fixo('seguranca.7_12', '14_17');
  n := n + 1; ASSERT t ->> 'faixa' = '14_17' AND (t ->> 'rascunho')::boolean AND t ->> 'texto' LIKE '%responsável.', 'sem publicada: o rascunho da faixa; veio ' || t::text;
  SELECT id INTO v_id FROM toada.textos_fixos WHERE chave = 'seguranca.7_12' AND faixa = 'todas' AND estado = 'rascunho';
  r := toada.admin_acao('publicar_texto', jsonb_build_object('id', v_id, 'confirmacao', 'seguranca.7_12'));
  n := n + 1; ASSERT r ->> 'motivo' = 'publicar_14_17_antes' AND (SELECT estado FROM toada.textos_fixos WHERE id = v_id) = 'rascunho',
                     'a de todas não sai antes da de 14 a 17; veio ' || r::text;
  -- A tela Textos fixos: uma linha por chave; a versão em uso e o rascunho da faixa todas; as faixas que existem.
  r := toada.admin_tela('textos', '{}');
  n := n + 1; ASSERT (SELECT count(*) FROM jsonb_array_elements(r -> 'textos') x WHERE x ->> 'chave' = 'seguranca.7_12') = 1
                     AND (SELECT x -> 'faixas' FROM jsonb_array_elements(r -> 'textos') x WHERE x ->> 'chave' = 'seguranca.7_12') = '["14_17", "todas"]'::jsonb
                     AND (SELECT (x ->> 'rascunho')::boolean AND x ->> 'versao_em_uso' IS NULL FROM jsonb_array_elements(r -> 'textos') x WHERE x ->> 'chave' = 'seguranca.7_12')
                     AND (SELECT x -> 'faixas' FROM jsonb_array_elements(r -> 'textos') x WHERE x ->> 'chave' = 'seguranca.7_10') = '["14_17"]'::jsonb
                     AND (SELECT count(*) FROM jsonb_array_elements(r -> 'textos') x) = (SELECT count(DISTINCT chave) FROM toada.textos_fixos),
                     'Textos fixos: uma linha por chave, com as faixas; veio ' || (r -> 'textos')::text;
  -- Publicada a de 14 a 17, a de todas passa.
  SELECT id INTO v_id FROM toada.textos_fixos WHERE chave = 'seguranca.7_12' AND faixa = '14_17' AND estado = 'rascunho';
  n := n + 1; ASSERT (toada.admin_acao('publicar_texto', jsonb_build_object('id', v_id, 'confirmacao', 'seguranca.7_12')) ->> 'ok')::boolean, 'publica a de 14 a 17';
  SELECT id INTO v_id FROM toada.textos_fixos WHERE chave = 'seguranca.7_12' AND faixa = 'todas' AND estado = 'rascunho';
  n := n + 1; ASSERT (toada.admin_acao('publicar_texto', jsonb_build_object('id', v_id, 'confirmacao', 'seguranca.7_12')) ->> 'ok')::boolean,
                     'depois da de 14 a 17, a de todas passa';
  r := toada.conferir_seguranca(ana, '{"tipo": "mensagem", "texto": "posso parar o remédio?"}');
  n := n + 1; ASSERT r ->> 'texto' = 'Sobre remédio, quem responde é o seu médico.' AND NOT (r -> 'textos' -> 0 ->> 'rascunho')::boolean,
                     'a Ana recebe a de todas publicada; veio ' || r::text;
  r := toada.conferir_seguranca(lucas, '{"tipo": "mensagem", "texto": "posso parar o remédio?"}');
  n := n + 1; ASSERT r ->> 'texto' LIKE '%responsável.' AND NOT (r -> 'textos' -> 0 ->> 'rascunho')::boolean, 'o Lucas recebe a de 14 a 17 publicada';
  r := toada.admin_tela('textos', '{}');
  n := n + 1; ASSERT (SELECT x ->> 'versao_em_uso' IS NOT NULL AND NOT (x ->> 'rascunho')::boolean FROM jsonb_array_elements(r -> 'textos') x WHERE x ->> 'chave' = 'seguranca.7_12'),
                     'Textos fixos: a versão em uso da faixa todas';
  -- Uma chave sem versão de 14 a 17 publica a de todas direto.
  r := toada.admin_acao('novo_texto', '{"chave": "seguranca.7_13", "faixa": "todas", "texto": "Texto novo da 7.13."}');
  SELECT id INTO v_id FROM toada.textos_fixos WHERE chave = 'seguranca.7_13' AND faixa = 'todas' AND estado = 'rascunho';
  n := n + 1; ASSERT (toada.admin_acao('publicar_texto', jsonb_build_object('id', v_id, 'confirmacao', 'seguranca.7_13')) ->> 'ok')::boolean, 'sem 14 a 17: publica direto';

  -- As propostas: pausadas com sofrimento; 14 a 17 sem calorias; sem déficit; o piso; dentro dos limites; outro tipo.
  n := n + 1; ASSERT toada.conferir_proposta(lucas, '{"tipo": "meta", "meta": "proteina", "valor": 70}') ->> 'motivo' = 'pausa_propostas', 'sofrimento: propostas pausadas';
  UPDATE toada.alertas_seguranca SET encerrado_em = now(), encerrado_como = 'atendido' WHERE pessoa_id = lucas;
  n := n + 1; ASSERT toada.conferir_proposta(lucas, '{"tipo": "meta", "meta": "calorias", "valor": 2500}') ->> 'motivo' = 'sem_calorias_a_vista', '14 a 17: nada de calorias';
  n := n + 1; ASSERT (toada.conferir_proposta(lucas, '{"tipo": "meta", "meta": "proteina", "valor": 70}') ->> 'ok')::boolean, '14 a 17: proteína dentro do limite passa';
  r := toada.conferir_proposta(duda, '{"tipo": "meta", "meta": "calorias", "valor": 1200}');
  n := n + 1; ASSERT r ->> 'motivo' = 'sem_deficit' AND r ->> 'regra' = 'sem_deficit', 'remédio para emagrecer: sem déficit; veio ' || r::text;
  -- A Ana tem os alertas de sofrimento e de transtorno alimentar (acima): propostas pausadas; saindo o sofrimento, sem
  -- calorias; saindo os dois, vale o piso.
  n := n + 1; ASSERT toada.conferir_proposta(ana, '{"tipo": "meta", "meta": "calorias", "valor": 1600}') ->> 'motivo' = 'pausa_propostas', 'sofrimento: propostas pausadas (Ana)';
  UPDATE toada.alertas_seguranca SET encerrado_em = now(), encerrado_como = 'atendido' WHERE pessoa_id = ana AND motivo = 'sofrimento';
  n := n + 1; ASSERT toada.conferir_proposta(ana, '{"tipo": "meta", "meta": "calorias", "valor": 1600}') ->> 'motivo' = 'sem_calorias_a_vista', 'transtorno alimentar: sem calorias';
  UPDATE toada.alertas_seguranca SET encerrado_em = now(), encerrado_como = 'atendido' WHERE pessoa_id = ana AND motivo = 'transtorno_alimentar';
  r := toada.conferir_proposta(ana, '{"tipo": "meta", "meta": "calorias", "valor": 1000}');
  n := n + 1; ASSERT r ->> 'motivo' = 'abaixo_do_limite' AND r ->> 'regra' = 'piso', 'abaixo do piso: recusa; veio ' || r::text;
  n := n + 1; ASSERT toada.conferir_proposta(ana, '{"tipo": "meta", "meta": "proteina", "valor": 400}') ->> 'motivo' = 'acima_do_limite', 'proteína acima do teto: recusa';
  n := n + 1; ASSERT (toada.conferir_proposta(ana, '{"tipo": "meta", "meta": "calorias", "valor": 1600}') ->> 'ok')::boolean, 'dentro dos limites: passa';
  n := n + 1; ASSERT toada.conferir_proposta(ana, '{"tipo": "meta", "meta": "calorias", "valor": "1600"}') ->> 'motivo' = 'valor_invalido', 'valor em texto: recusa';
  n := n + 1; ASSERT toada.conferir_proposta(ana, '{"tipo": "treino"}') ->> 'motivo' = 'tipo_nao_conferido', 'outro tipo: recusa até ter regra';
  n := n + 1; ASSERT toada.conferir_proposta(bia, '{"tipo": "meta", "meta": "agua", "valor": 2.5}') ->> 'motivo' = 'sem_consentimento', 'sem consentimento: recusa';
  r := toada.conferir_seguranca(ana, '{"tipo": "proposta", "proposta": {"tipo": "meta", "meta": "calorias", "valor": 1000}}');
  n := n + 1; ASSERT r -> 'proposta' ->> 'motivo' = 'abaixo_do_limite' AND r ->> 'sinal' IS NULL, 'a conferência leva a da proposta; veio ' || r::text;

  -- A tela Segurança: só números, "menos de 5", sem pessoa nenhuma.
  r := toada.admin_tela('seguranca', '{}');
  n := n + 1; ASSERT (r ->> 'disponivel')::boolean AND r -> 'semanas' -> 0 -> 'por_tipo' ->> 'gestacao' = 'menos de 5'
                     AND r -> 'ativos' ->> 'rabdomiolise' = 'menos de 5', 'Segurança: menos de 5; veio ' || r::text;
  n := n + 1; ASSERT r::text !~ '[0-9a-f]{8}-[0-9a-f]{4}-' AND r::text !~ '@' AND r::text !~ 'Ana|Lucas|Bia', 'Segurança: sem id, e-mail nem nome';
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'toada' AND table_name = 'eventos_seguranca' AND column_name LIKE '%pessoa%'),
                     'eventos_seguranca sem pessoa';
  INSERT INTO toada.eventos_seguranca (tipo, origem) SELECT 'dor_articular', 'lista' FROM generate_series(1, 7);
  n := n + 1; ASSERT (toada.admin_tela('seguranca', '{}') -> 'semanas' -> 0 -> 'por_tipo' ->> 'dor_articular')::int >= 5, 'Segurança: 5 ou mais aparece o número';
  n := n + 1; ASSERT toada.admin_tela('hoje', '{}') -> 'seguranca' IS NOT NULL AND toada.admin_tela('hoje', '{}') -> 'seguranca' <> 'null'::jsonb, 'Hoje do administrador: o número da semana';

  -- Apagar a saúde leva os textos de uma vez vistos.
  PERFORM toada.apagar_perfil(ana, 'saude');
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.textos_mostrados WHERE pessoa_id = ana), 'apagar a saúde: os textos vistos saem';

  -- A base: tudo em rascunho, nada volta (Q-155).
  INSERT INTO toada.protocolos (id, versao, versao_ordem, titulo, area, faixas, estado, arquivo, resumo)
  VALUES ('nutricao.hidratacao-teste', '0.1.0', '{0,1,0}', 'Hidratação (teste)', 'nutricao', ARRAY['18+', '14-17'], 'rascunho',
          'conhecimento/nutricao/hidratacao-teste.md', repeat('a', 64));
  INSERT INTO toada.trechos_protocolo (protocolo_id, versao, ordem, titulo, texto)
  VALUES ('nutricao.hidratacao-teste', '0.1.0', 1, 'Água no calor', 'Beba água antes, durante e depois do treino no calor.');
  r := toada.buscar_base('quanta água beber no calor?', 'adulto', 5);
  n := n + 1; ASSERT (r ->> 'sem_base')::boolean AND jsonb_array_length(r -> 'trechos') = 0, 'base em rascunho: vazia; veio ' || r::text;
  -- Um protocolo aprovado (inventado) aparece, com o id e a versão.
  INSERT INTO toada.protocolos (id, versao, versao_ordem, titulo, area, faixas, estado, aprovado_por, aprovado_em, arquivo, resumo)
  VALUES ('nutricao.hidratacao-teste', '1.0.0', '{1,0,0}', 'Hidratação (teste)', 'nutricao', ARRAY['18+', '14-17'], 'aprovado', 'CRN-0 00000 (teste)', hoje,
          'conhecimento/nutricao/hidratacao-teste.md', repeat('b', 64));
  INSERT INTO toada.trechos_protocolo (protocolo_id, versao, ordem, titulo, texto)
  VALUES ('nutricao.hidratacao-teste', '1.0.0', 1, 'Água no calor', 'Beba água antes, durante e depois do treino no calor.'),
         ('nutricao.hidratacao-teste', '1.0.0', 2, 'Sono', 'Dormir bem ajuda a recuperar.');
  r := toada.buscar_base('quanta água beber no calor?', 'adulto', 5);
  n := n + 1; ASSERT NOT (r ->> 'sem_base')::boolean AND r -> 'trechos' -> 0 ->> 'protocolo_id' = 'nutricao.hidratacao-teste'
                     AND r -> 'trechos' -> 0 ->> 'versao' = '1.0.0' AND jsonb_array_length(r -> 'trechos') = 1, 'aprovado aparece, só a versão vigente; veio ' || r::text;
  n := n + 1; ASSERT jsonb_array_length(toada.buscar_base('quanta água beber no calor?', '14_17', 5) -> 'trechos') = 1, 'vale para 14 a 17 também';
  -- Em revisão, nunca.
  INSERT INTO toada.protocolos (id, versao, versao_ordem, titulo, area, faixas, estado, arquivo, resumo)
  VALUES ('treino.calor-teste', '0.2.0', '{0,2,0}', 'Treino no calor (teste)', 'treino', ARRAY['18+'], 'em revisão', 'conhecimento/treino/calor-teste.md', repeat('c', 64));
  INSERT INTO toada.trechos_protocolo (protocolo_id, versao, ordem, titulo, texto) VALUES ('treino.calor-teste', '0.2.0', 1, 'Calor', 'No calor, treine mais leve.');
  n := n + 1; ASSERT NOT (toada.buscar_base('treinar no calor', 'adulto', 5) -> 'trechos')::text LIKE '%treino.calor-teste%', 'em revisão: nunca';
  -- Só de 18 ou mais: não aparece de 14 a 17.
  INSERT INTO toada.protocolos (id, versao, versao_ordem, titulo, area, faixas, estado, aprovado_por, aprovado_em, arquivo, resumo)
  VALUES ('treino.longao-teste', '1.0.0', '{1,0,0}', 'Longão (teste)', 'treino', ARRAY['18+'], 'aprovado', 'CREF 000000-G/SC (teste)', hoje,
          'conhecimento/treino/longao-teste.md', repeat('d', 64));
  INSERT INTO toada.trechos_protocolo (protocolo_id, versao, ordem, titulo, texto) VALUES ('treino.longao-teste', '1.0.0', 1, 'Longão', 'O longão cresce devagar, semana a semana.');
  n := n + 1; ASSERT jsonb_array_length(toada.buscar_base('como fazer o longão', 'adulto', 5) -> 'trechos') = 1, '18+: o longão aparece para o adulto';
  n := n + 1; ASSERT (toada.buscar_base('como fazer o longão', '14_17', 5) ->> 'sem_base')::boolean, '18+: não aparece de 14 a 17';
  -- Retirado, nunca.
  UPDATE toada.protocolos SET retirado_em = now() WHERE id = 'treino.longao-teste';
  n := n + 1; ASSERT (toada.buscar_base('como fazer o longão', 'adulto', 5) ->> 'sem_base')::boolean, 'retirado: nunca';
  -- O Modo profissional: só com a chave ligada e de 18 ou mais.
  INSERT INTO toada.protocolos (id, versao, versao_ordem, titulo, area, faixas, modo_profissional, estado, aprovado_por, aprovado_em, arquivo, resumo)
  VALUES ('nutricao.creatina-teste', '1.0.0', '{1,0,0}', 'Creatina (teste)', 'nutricao', ARRAY['18+'], true, 'aprovado', 'CRN-0 00000 (teste)', hoje,
          'conhecimento/nutricao/creatina-teste.md', repeat('e', 64));
  INSERT INTO toada.trechos_protocolo (protocolo_id, versao, ordem, titulo, texto) VALUES ('nutricao.creatina-teste', '1.0.0', 1, 'Creatina', 'A creatina tem dose pelo protocolo.');
  r := toada.buscar_base('quanto de creatina', 'adulto', 5);
  n := n + 1; ASSERT (r ->> 'sem_base')::boolean AND NOT (r -> 'modo_profissional' ->> 'ligado')::boolean
                     AND jsonb_array_length(r -> 'modo_profissional' -> 'protocolos') = 0, 'chave desligada: o item profissional não aparece; veio ' || r::text;
  UPDATE toada.admin_chaves SET ligada = true WHERE chave = 'modo_profissional';
  r := toada.buscar_base('quanto de creatina', 'adulto', 5);
  n := n + 1; ASSERT NOT (r ->> 'sem_base')::boolean AND (r -> 'modo_profissional' ->> 'ligado')::boolean
                     AND r -> 'modo_profissional' -> 'protocolos' -> 0 ->> 'id' = 'nutricao.creatina-teste', 'chave ligada e adulto: aparece; veio ' || r::text;
  r := toada.buscar_base('quanto de creatina', '14_17', 5);
  n := n + 1; ASSERT (r ->> 'sem_base')::boolean AND NOT (r -> 'modo_profissional' ->> 'ligado')::boolean, 'chave ligada e 14 a 17: nunca';
  -- Caracteres especiais não quebram; vazio e faixa inválida.
  FOREACH frase IN ARRAY ARRAY['água & calor | !(sono) <-> "x" : * \ ''', '''; DROP TABLE toada.protocolos; --', '???', '', repeat('água ', 2000)] LOOP
    r := toada.buscar_base(frase, 'adulto', 5);
    n := n + 1; ASSERT (r ->> 'ok')::boolean, 'caracteres especiais não quebram: "' || left(frase, 30) || '"';
  END LOOP;
  n := n + 1; ASSERT toada.buscar_base('água', 'outra', 5) ->> 'motivo' = 'faixa_invalida', 'faixa inválida: recusa';
  -- O limite e o teto de letras.
  n := n + 1; ASSERT jsonb_array_length(toada.buscar_base('água sono calor', 'adulto', 1) -> 'trechos') = 1, 'o limite vale';
  UPDATE toada.trechos_protocolo SET texto = repeat('Beba água no calor. ', 390) WHERE protocolo_id = 'nutricao.hidratacao-teste' AND versao = '1.0.0';
  r := toada.buscar_base('água calor sono', 'adulto', 10);
  n := n + 1; ASSERT (SELECT sum(length(x ->> 'texto')) FROM jsonb_array_elements(r -> 'trechos') x) <= 6000, 'o teto de 6000 letras vale; veio '
                     || (SELECT sum(length(x ->> 'texto')) FROM jsonb_array_elements(r -> 'trechos') x);

  RAISE NOTICE 'ok: % conferências da segurança do personal e da base', n;
END $$;
