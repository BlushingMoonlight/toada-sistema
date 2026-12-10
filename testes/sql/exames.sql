-- testes/sql/exames.sql — O teste dos exames de sangue (sql/053, workflow 65, E7, E7a, E7b e R7): os números do laudo
-- ("250.000", "< 0,5", a vírgula), a unidade desconhecida, o valor impossível, a data no futuro, o crítico pelo corte, pela
-- conversão (glicose em mmol/L), pela marca do laudo e a CK 5 vezes, o hormônio (de adulto sem faixa; de 14 a 17
-- recusado), as linhas do PDF sem o cabeçalho da pessoa, o pedido (o fixo sem nada da pessoa; a foto só como
-- "__FOTO__"), o consentimento dos exames gravado antes da IA, o salvar sem confirmação e o crítico sem a segunda
-- confirmação (nada gravado), o alerta que abre e o exame normal que fecha, a TFG abaixo de 30 (sem déficit), o
-- adolescente que não envia e o responsável que envia e vê, o E7b, o corrigir, o apagar, os meus dados e o apagar a saúde.
--
-- O que é: pessoas inventadas, numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com ROLLBACK).
-- Nenhum dado de pessoa real: e-mails @exemplo.test, a Ana (32) e o Lucas (15) de jornadas.md, a mãe dele e a Carla,
-- inventadas. Nenhuma chamada à IA: as respostas do Claude são inventadas aqui.

ALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;

DO $$
DECLARE
  hoje   date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  ana    uuid := gen_random_uuid();
  lucas  uuid := gen_random_uuid();
  carla  uuid := gen_random_uuid();
  mae    uuid := gen_random_uuid();
  vin    uuid;
  qa     jsonb;
  ql     jsonb;
  qm     jsonb;
  qc     jsonb;
  n      int := 0;
  r      jsonb;
  v      jsonb;
  t      text;
  ex1    bigint;
  rid    bigint;
  uso    constant jsonb := '{"modelo": "claude-sonnet-5-5", "entrada": 2100, "cache_leitura": 0, "cache_escrita": 1600, "saida": 400}';
  pdf    constant text := E'Laboratório Exemplo de Análises\nPaciente: Ana Exemplo\nCPF: 123.456.789-09\nData de nascimento: 01/02/1994\n'
                          || E'Médico solicitante: Dr. Fulano CRM 00000\nData da coleta: 05/12/2026 07:30 Posto Centro\n'
                          || E'Exame Resultado Unidade Valores de referência\nGlicose 92 mg/dL 70 a 99\nHemoglobina 13,4 g/dL 12,0 a 16,0\n'
                          || E'Plaquetas 250.000 /mm³ 150.000 a 450.000\nPotássio 6,4 mmol/L 3,5 a 5,1 Valor crítico comunicado ao médico Fulano às 10h\n'
                          || E'Endereço: Rua Exemplo, 100\nTelefone (48) 99999-0000\n';
BEGIN
  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado, rotina_trabalho)
  VALUES (ana, 'ana@exemplo.test', 'Ana', (hoje - interval '32 years')::date, 'ativa', 'sentado'),
         (lucas, 'lucas@exemplo.test', 'Lucas Exemplo', (hoje - interval '15 years')::date, 'ativa', 'sentado'),
         (carla, 'carla@exemplo.test', 'Carla', (hoje - interval '40 years')::date, 'ativa', 'sentado');
  qa := jsonb_build_object('quem', 'pessoa', 'pessoa_id', ana);
  ql := jsonb_build_object('quem', 'pessoa', 'pessoa_id', lucas);
  qc := jsonb_build_object('quem', 'pessoa', 'pessoa_id', carla);

  -- 1. Os números do laudo, a unidade, o possível e a data (sem pessoa).
  n := n + 1; ASSERT toada.exame_num('250.000') = 250000 AND toada.exame_num('13,4') = 13.4 AND toada.exame_num('1.234,5') = 1234.5
                     AND toada.exame_num('0,5') = 0.5, 'os números brasileiros';
  r := toada.exame_valor('< 0,5');
  n := n + 1; ASSERT r ->> 'sinal' = '<' AND (r ->> 'numero')::numeric = 0.5, '"< 0,5" vira o sinal e o número; veio ' || r::text;
  n := n + 1; ASSERT toada.exame_valor('abc') ->> 'numero' IS NULL, 'texto sem número: sem número';
  n := n + 1; ASSERT toada.exame_critico('plaquetas', '250.000', '/mm³', 450000, NULL) IS NULL, 'plaquetas 250.000/mm³: normal (250 mil, não 250)';
  n := n + 1; ASSERT toada.exame_critico('plaquetas', '25.000', '/mm³', 450000, NULL) = 'exame_critico', 'plaquetas 25.000/mm³: crítico';
  v := toada.conferir_valor_exame('{"marcador": "plaquetas", "nome": "Plaquetas", "valor": "250.000", "unidade": "/mm³", "faixa_texto": "150.000 a 450.000", "faixa_min": "150.000", "faixa_max": "450.000", "certeza": "certo"}', 'v1', '18+');
  n := n + 1; ASSERT NOT (v ->> 'critico')::boolean AND v ->> 'certeza' = 'certo' AND (v -> 'faixa' ->> 'max')::numeric = 450000 AND v -> 'avisos' = '[]'::jsonb,
                     'plaquetas 250.000: certo, sem aviso; veio ' || v::text;
  v := toada.conferir_valor_exame('{"marcador": "glicose", "nome": "Glicose", "valor": "92", "unidade": "mg%", "certeza": "certo"}', 'v2', '18+');
  n := n + 1; ASSERT v -> 'avisos' ? 'unidade_desconhecida' AND v ->> 'certeza' = 'conferir', 'unidade desconhecida: conferir; veio ' || v::text;
  v := toada.conferir_valor_exame('{"marcador": "potassio", "nome": "Potássio", "valor": "45", "unidade": "mmol/L", "certeza": "certo"}', 'v3', '18+');
  n := n + 1; ASSERT v -> 'avisos' ? 'valor_impossivel' AND v ->> 'certeza' = 'conferir', 'potássio 45: impossível; veio ' || v::text;
  v := toada.conferir_valor_exame('{"marcador": "ferritina", "nome": "Ferritina", "valor": "< 0,5", "unidade": "ng/mL", "certeza": "certo"}', 'v4', '18+');
  n := n + 1; ASSERT v ->> 'valor' = '< 0,5' AND NOT (v ->> 'critico')::boolean, '"< 0,5" fica como está; veio ' || v::text;
  v := toada.conferir_valor_exame('{"marcador": "inventado", "nome": "Exame X", "valor": "3", "unidade": "", "certeza": "certo"}', 'v5', '18+');
  n := n + 1; ASSERT v ->> 'marcador' = 'outro' AND v ->> 'nome' = 'Exame X', 'marcador fora da lista vira outro';
  n := n + 1; ASSERT toada.exame_data(to_char(hoje + 1, 'YYYY-MM-DD')) IS NULL AND toada.exame_data(to_char(hoje, 'YYYY-MM-DD')) = hoje
                     AND toada.exame_data('2026-02-30') IS NULL AND toada.exame_data('05/12/2026') IS NULL, 'a data: nunca no futuro nem inválida';

  -- 2. O crítico: pelo corte, pela conversão, pela marca do laudo e a CK 5 vezes o máximo.
  n := n + 1; ASSERT toada.exame_critico('potassio', '6,4', 'mmol/L', 5.1, NULL) = 'exame_critico' AND toada.exame_critico('potassio', '5,5', 'mmol/L', 5.1, NULL) IS NULL,
                     'potássio 6,4 crítico, 5,5 não';
  n := n + 1; ASSERT toada.exame_critico('glicose', '15', 'mmol/L', NULL, NULL) = 'exame_critico', 'glicose 15 mmol/L (270 mg/dL): crítico pela conversão';
  n := n + 1; ASSERT toada.exame_critico('glicose', '5,1', 'mmol/L', NULL, NULL) IS NULL, 'glicose 5,1 mmol/L: normal';
  n := n + 1; ASSERT toada.exame_critico('glicose', '270', 'mg/dL', NULL, NULL) = 'exame_critico' AND toada.exame_critico('glicose', '40', 'mg/dL', NULL, NULL) = 'exame_critico',
                     'glicose 270 e 40 mg/dL: críticos';
  n := n + 1; ASSERT toada.exame_critico('hemoglobina', '12,0', 'g/dL', 16, 'Valor crítico') = 'exame_critico', 'a marca do laudo basta';
  n := n + 1; ASSERT toada.exame_critico('colesterol_total', '190', 'mg/dL', 190, 'H') IS NULL, 'a marca H não é crítico';
  n := n + 1; ASSERT toada.exame_critico('ck', '1000', 'U/L', 200, NULL) = 'rabdomiolise' AND toada.exame_critico('ck', '900', 'U/L', 200, NULL) IS NULL,
                     'CK: 5 vezes o máximo é rabdomiólise, 4,5 vezes não';
  n := n + 1; ASSERT toada.exame_critico('potassio', '< 2,5', 'mmol/L', 5.1, NULL) = 'exame_critico' AND toada.exame_critico('potassio', '> 2,5', 'mmol/L', 5.1, NULL) IS NULL,
                     'o sinal: "< 2,5" é crítico, "> 2,5" não';

  -- 3. O hormônio: de adulto, sem faixa; de 14 a 17, fora.
  v := toada.conferir_valor_exame('{"marcador": "testosterona", "nome": "Testosterona total", "valor": "450", "unidade": "ng/dL", "faixa_texto": "250 a 830", "faixa_min": "250", "faixa_max": "830", "certeza": "certo"}', 'v6', '18+');
  n := n + 1; ASSERT (v ->> 'hormonio')::boolean AND v -> 'faixa' = 'null'::jsonb, 'hormônio de adulto: sem faixa; veio ' || v::text;
  n := n + 1; ASSERT toada.conferir_valor_exame('{"marcador": "testosterona", "nome": "Testosterona", "valor": "450", "unidade": "ng/dL", "certeza": "certo"}', 'v6', '14-17') IS NULL,
                     'hormônio de 14 a 17: descartado';

  -- 4. As linhas do PDF: fora o cabeçalho da pessoa e do pedido; a data só com a data; a marca do crítico fica.
  t := toada.linhas_de_resultado(pdf);
  n := n + 1; ASSERT t !~* '(ana exemplo|123\.456|1994|fulano|crm|rua exemplo|99999|posto)', 'nada da pessoa nem do médico nas linhas; veio ' || t;
  n := n + 1; ASSERT t ~ 'Data da coleta: 05/12/2026' AND t ~ 'Glicose 92 mg/dL 70 a 99' AND t ~ 'Plaquetas 250\.000' AND t ~ 'comunicado ao médico'
                     AND t ~ 'Laboratório Exemplo', 'as linhas de resultado ficam; veio ' || t;
  -- A revisão: nomes, documento, convênio e endereço que escapavam (o apelido como pedaço de palavra) saem; o resultado fica.
  t := toada.linhas_de_resultado(E'SEBASTIAO CASTRO DE ALMEIDA\nWALTER PATRICK THOMAS\nCliente: JOAO DA SILVA   Data: 01/12/2026\nDN: 03/04/1990\n'
       || E'D.N.: 03/04/1990\nConv.: UNIMED 0012345678\nSr(a). Maria Souza 34a\nR. das Flores 123 apto 4\nCódigo: 998877\nFicha 4455\nCNS 700000000000000\n'
       || E'Solicitante: Clínica Exemplo 12\nTGO (AST) 25 U/L até 40\nTGP (ALT) 30 U/L até 41\nCK 150 U/L 26 a 192\nHOMA-IR 1,8 até 2,7\nHemoglobina glicada 5,4 % 4,0 a 5,6\n'
       || E'Vitamina D 25-OH 32 ng/mL 30 a 100\nResultado anterior: 28 em 01/06/2026\n');
  n := n + 1; ASSERT t !~* '(sebastiao|walter|joao|1990|unimed|maria|flores|998877|4455|700000|clinica)', 'nada de nome, nascimento, convênio, endereço nem código; veio ' || t;
  n := n + 1; ASSERT t ~ 'TGO \(AST\) 25' AND t ~ 'TGP \(ALT\) 30' AND t ~ 'CK 150' AND t ~ 'HOMA-IR 1,8' AND t ~ 'Hemoglobina glicada 5,4' AND t ~ 'Vitamina D 25-OH 32'
                     AND t !~ 'Resultado anterior', 'as linhas de resultado de verdade passam; veio ' || t;

  -- 5. A porta: sem saúde, em preparo, sem o consentimento dos exames; o consentimento vem com a leitura.
  n := n + 1; ASSERT toada.pode_exame(qa) ->> 'motivo' = 'sem_consentimento', 'sem saúde: sem_consentimento';
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, registrado_em)
  SELECT p, tp, true, 'ia-fora-v2-rascunho', now() - interval '1 hour' FROM unnest(ARRAY[ana, lucas, carla]) p, unnest(ARRAY['saude', 'ia_fora_do_brasil']) tp;
  r := toada.pode_exame(qa);
  n := n + 1; ASSERT r ->> 'motivo' = 'fechada' AND r ->> 'detalhe' = 'em_preparo', 'instruções em rascunho: fechada em_preparo; veio ' || r::text;
  UPDATE toada.ia_config SET valor = 'true' WHERE chave = 'foto_credencial';
  UPDATE toada.textos_fixos SET estado = 'publicada', publicado_em = now() WHERE chave = 'exames.instrucoes';
  n := n + 1; ASSERT toada.pode_exame(qa) ->> 'motivo' = 'sem_consentimento_exames', 'sem o consentimento dos exames';
  r := toada.salvar_exame(qa, jsonb_build_object('coletado_em', hoje, 'laboratorio', 'Lab', 'valores', '[]'::jsonb));
  n := n + 1; ASSERT r ->> 'motivo' = 'sem_consentimento_exames', 'salvar sem o consentimento dos exames: recusa';
  r := toada.abrir_leitura_exame(qa, NULL);
  n := n + 1; ASSERT NOT (r ->> 'pode')::boolean AND r ->> 'motivo' = 'sem_consentimento_exames', 'ler sem autorizo: recusa';
  r := toada.abrir_leitura_exame(qa, 'exames-v1-rascunho');
  n := n + 1; ASSERT (r ->> 'pode')::boolean AND r ->> 'pessoa_id' = ana::text, 'com o autorizo: grava e abre; veio ' || r::text;
  n := n + 1; ASSERT EXISTS (SELECT 1 FROM toada.consentimentos WHERE pessoa_id = ana AND tipo = 'exames' AND dado AND versao_texto = 'exames-v1-rascunho' AND por = 'pessoa'),
                     'o consentimento dos exames ficou gravado, da pessoa';

  -- 6. O pedido: o fixo sem nada da pessoa; do PDF só as linhas; a foto só como "__FOTO__"; sem texto no PDF.
  r := toada.pedido_exame(qa, jsonb_build_object('tipo', 'pdf', 'texto', pdf));
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND NOT (r ->> 'foto')::boolean, 'o pedido do PDF; veio ' || left(r::text, 300);
  t := r ->> 'corpo';
  n := n + 1; ASSERT t ~ 'Glicose 92' AND t !~* '(ana exemplo|123\.456|fulano)' AND t !~ ana::text, 'o corpo leva só as linhas de resultado';
  n := n + 1; ASSERT toada.pedido_exame(qa, '{"tipo": "pdf", "texto": "Paciente: Ana\nPágina 1 de 1"}') ->> 'motivo' = 'pdf_sem_texto', 'PDF sem linha de resultado: pdf_sem_texto';
  r := toada.pedido_exame(qa, '{"tipo": "foto", "media_type": "image/jpeg", "bytes": 800000}');
  n := n + 1; ASSERT (r ->> 'foto')::boolean AND r ->> 'corpo' LIKE '%"__FOTO__"%', 'a foto só como o lugar __FOTO__';
  n := n + 1; ASSERT toada.pedido_exame(qa, '{"tipo": "foto", "media_type": "image/gif", "bytes": 800000}') ->> 'motivo' = 'arquivo_invalido'
                     AND toada.pedido_exame(qa, '{"tipo": "foto", "media_type": "image/png", "bytes": 9000000}') ->> 'motivo' = 'arquivo_grande', 'o tipo e o tamanho da foto';

  -- 7. A conferência da resposta: "não é laudo", a leitura com o crítico e a data no futuro; o uso anotado.
  r := toada.conferir_leitura_exame(qa, jsonb_build_object('stop_reason', 'end_turn', 'texto', '{"tipo": "nao_e_laudo", "coletado_em": {"valor": "", "certeza": "nao_li"}, "laboratorio": {"valor": "", "certeza": "nao_li"}, "valores": []}'), uso);
  n := n + 1; ASSERT r ->> 'resultado' = 'nao_e_laudo' AND r ->> 'texto' IS NOT NULL, 'não é laudo; veio ' || r::text;
  n := n + 1; ASSERT toada.exames_lidos_hoje(ana) = 1, 'o uso da leitura ficou anotado (funcao laudo)';
  r := toada.conferir_leitura_exame(qa, jsonb_build_object('stop_reason', 'end_turn', 'texto', json_build_object(
         'tipo', 'laudo', 'coletado_em', json_build_object('valor', to_char(hoje + 2, 'YYYY-MM-DD'), 'certeza', 'certo'),
         'laboratorio', json_build_object('valor', 'Laboratório Exemplo', 'certeza', 'certo'),
         'valores', json_build_array(
           json_build_object('marcador', 'potassio', 'nome', 'Potássio', 'valor', '6,4', 'unidade', 'mmol/L', 'faixa_texto', '3,5 a 5,1', 'faixa_min', '3,5', 'faixa_max', '5,1',
                             'faixa_por_idade', false, 'sinal_laudo', 'Valor crítico', 'coletado_em', '', 'trecho', 'Potássio 6,4 mmol/L', 'certeza', 'certo'),
           json_build_object('marcador', 'glicose', 'nome', 'Glicose', 'valor', '92', 'unidade', 'mg/dL', 'faixa_texto', '70 a 99', 'faixa_min', '70', 'faixa_max', '99',
                             'faixa_por_idade', false, 'sinal_laudo', '', 'coletado_em', '', 'trecho', 'Glicose 92 mg/dL 70 a 99', 'certeza', 'certo')))::text), uso);
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND r -> 'coletado_em' = 'null'::jsonb, 'a data no futuro não passa (a pessoa escolhe); veio ' || left(r::text, 300);
  n := n + 1; ASSERT jsonb_array_length(r -> 'valores') = 2 AND (r -> 'valores' -> 0 ->> 'critico')::boolean AND r -> 'valores' -> 0 ->> 'id' = 'v1'
                     AND NOT (r -> 'valores' -> 1 ->> 'critico')::boolean, 'o crítico marcado na leitura';
  n := n + 1; ASSERT toada.conferir_leitura_exame(qa, '{"stop_reason": "refusal", "texto": ""}', uso) ->> 'motivo' = 'recusa'
                     AND toada.conferir_leitura_exame(qa, '{"stop_reason": "end_turn", "texto": "não sei"}', uso) ->> 'motivo' = 'json_invalido', 'a recusa e o formato';
  r := toada.registrar_falha_exame('{"tipo": "limite"}');
  n := n + 1; ASSERT r ->> 'motivo' = 'fora_do_ar' AND r ->> 'texto' IS NOT NULL, 'a falha do serviço: a Dani volta logo';

  -- 8. Salvar: sem confirmação, o crítico sem a segunda confirmação (nada gravado), a data no futuro.
  v := jsonb_build_object('id', 'v1', 'marcador', 'potassio', 'nome', 'Potássio', 'valor', '6,4', 'unidade', 'mmol/L',
                          'faixa', jsonb_build_object('texto', '3,5 a 5,1', 'min', 3.5, 'max', 5.1), 'confirmado', true);
  r := toada.salvar_exame(qa, jsonb_build_object('coletado_em', hoje - 5, 'laboratorio', 'Laboratório Exemplo',
         'valores', jsonb_build_array(v - 'confirmado')));
  n := n + 1; ASSERT r ->> 'motivo' = 'sem_confirmacao' AND r -> 'ids' = '["v1"]', 'sem confirmação: recusa; veio ' || r::text;
  r := toada.salvar_exame(qa, jsonb_build_object('coletado_em', hoje - 5, 'laboratorio', 'Laboratório Exemplo', 'valores', jsonb_build_array(v)));
  n := n + 1; ASSERT r ->> 'motivo' = 'conferir_de_novo' AND r -> 'ids' = '["v1"]', 'o crítico sem a segunda confirmação; veio ' || r::text;
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.exame_laboratorial WHERE pessoa_id = ana), 'nada foi gravado';
  r := toada.salvar_exame(qa, jsonb_build_object('coletado_em', hoje + 1, 'laboratorio', 'Laboratório Exemplo', 'valores', jsonb_build_array(v)));
  n := n + 1; ASSERT r ->> 'motivo' = 'data_invalida', 'a data no futuro não salva';

  -- 9. O crítico confirmado duas vezes: grava, abre o alerta, pausa o déficit e devolve o texto fixo.
  r := toada.salvar_exame(qa, jsonb_build_object('coletado_em', hoje - 5, 'laboratorio', 'Laboratório Exemplo', 'valores', jsonb_build_array(
         v || '{"confirmado_de_novo": true}',
         jsonb_build_object('id', 'v2', 'marcador', 'glicose', 'nome', 'Glicose', 'valor', '92', 'unidade', 'mg/dL', 'faixa', jsonb_build_object('texto', '70 a 99', 'min', 70, 'max', 99), 'confirmado', true))));
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND (r ->> 'critico')::boolean AND r -> 'texto' ->> 'titulo' IS NOT NULL
                     AND r -> 'texto' ->> 'texto' = toada.texto_exame('ia.9_2', '18+'), 'salvou com o crítico e o texto 9.2; veio ' || r::text;
  ex1 := (r ->> 'exame_id')::bigint;
  n := n + 1; ASSERT EXISTS (SELECT 1 FROM toada.alertas_seguranca WHERE pessoa_id = ana AND motivo = 'exame_critico' AND origem = 'regra' AND encerrado_em IS NULL),
                     'o alerta do exame crítico abriu';
  n := n + 1; ASSERT (toada.restricoes(ana) ->> 'sem_deficit')::boolean AND (toada.restricoes(ana) ->> 'sem_progressao')::boolean, 'o crítico pausa o déficit e a progressão';
  r := toada.exames(qa);
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND r -> 'alerta' ->> 'motivo' = 'exame_critico' AND r -> 'alerta' ->> 'id' IS NOT NULL
                     AND jsonb_array_length(r -> 'exames') = 1 AND jsonb_array_length(r -> 'marcadores') = 2 AND NOT r ? 'nome', 'E7 com o alerta; veio ' || left(r::text, 400);
  n := n + 1; ASSERT (SELECT x ->> 'situacao' FROM jsonb_array_elements(r -> 'marcadores') x WHERE x ->> 'marcador' = 'glicose') = 'dentro'
                     AND (SELECT x ->> 'situacao' FROM jsonb_array_elements(r -> 'marcadores') x WHERE x ->> 'marcador' = 'potassio') = 'fora', 'a situação pela faixa do laudo';

  -- 10. Um exame novo sem o potássio não fecha; com o potássio normal, fecha.
  r := toada.salvar_exame(qa, jsonb_build_object('coletado_em', hoje - 2, 'laboratorio', 'Laboratório Exemplo', 'valores', jsonb_build_array(
         jsonb_build_object('id', 'v1', 'marcador', 'glicose', 'nome', 'Glicose', 'valor', '90', 'unidade', 'mg/dL', 'confirmado', true))));
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND EXISTS (SELECT 1 FROM toada.alertas_seguranca WHERE pessoa_id = ana AND motivo = 'exame_critico' AND encerrado_em IS NULL),
                     'exame novo sem o potássio: o alerta fica';
  r := toada.salvar_exame(qa, jsonb_build_object('coletado_em', hoje - 1, 'laboratorio', 'Laboratório Exemplo', 'valores', jsonb_build_array(
         jsonb_build_object('id', 'v1', 'marcador', 'potassio', 'nome', 'Potássio', 'valor', '4,2', 'unidade', 'mmol/L', 'faixa', jsonb_build_object('texto', '3,5 a 5,1', 'min', 3.5, 'max', 5.1), 'confirmado', true))));
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND NOT (r ->> 'critico')::boolean
                     AND NOT EXISTS (SELECT 1 FROM toada.alertas_seguranca WHERE pessoa_id = ana AND motivo = 'exame_critico' AND encerrado_em IS NULL)
                     AND EXISTS (SELECT 1 FROM toada.alertas_seguranca WHERE pessoa_id = ana AND motivo = 'exame_critico' AND encerrado_como = 'regra'),
                     'potássio normal: o alerta sai pela regra';
  n := n + 1; ASSERT toada.exames(qa) -> 'alerta' = 'null'::jsonb, 'E7 sem o alerta';

  -- 11. E7b: a linha do tempo do potássio (duas coletas), o texto fixo; corrigir e apagar.
  r := toada.exame_marcador(qa, '{"marcador": "potassio"}');
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND jsonb_array_length(r -> 'serie') = 2 AND r -> 'texto' ->> 'o_que_mede' IS NOT NULL, 'E7b do potássio; veio ' || left(r::text, 400);
  n := n + 1; ASSERT toada.exame_marcador(qa, '{"marcador": "inexistente"}') ->> 'motivo' = 'marcador_invalido'
                     AND toada.exame_marcador(qa, '{"marcador": "ferritina"}') ->> 'motivo' = 'sem_resultado', 'E7b: marcador inválido e sem resultado';
  SELECT id INTO rid FROM toada.resultado_exame WHERE pessoa_id = ana AND marcador = 'glicose' ORDER BY id LIMIT 1;
  r := toada.corrigir_resultado(qa, jsonb_build_object('resultado_id', rid, 'valor', '300'));
  n := n + 1; ASSERT r ->> 'motivo' = 'conferir_de_novo', 'corrigir para um crítico pede a segunda confirmação';
  r := toada.corrigir_resultado(qa, jsonb_build_object('resultado_id', rid, 'valor', '94'));
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND (SELECT valor_numero FROM toada.resultado_exame WHERE id = rid) = 94, 'corrigiu';
  r := toada.apagar_exame(qa, jsonb_build_object('resultado_id', rid));
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND NOT EXISTS (SELECT 1 FROM toada.resultado_exame WHERE id = rid), 'apagou o valor';
  r := toada.apagar_exame(qa, jsonb_build_object('exame_id', ex1));
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND NOT EXISTS (SELECT 1 FROM toada.exame_laboratorial WHERE id = ex1) AND jsonb_array_length(r -> 'exames') = 2,
                     'apagou o exame com os valores; veio ' || left(r::text, 300);
  n := n + 1; ASSERT toada.apagar_exame(qc, jsonb_build_object('exame_id', (SELECT max(id) FROM toada.exame_laboratorial WHERE pessoa_id = ana))) ->> 'motivo' = 'sem_exame',
                     'ninguém apaga o exame de outra pessoa';

  -- 12. O hormônio de adulto: entra sem faixa, a situação sem_faixa.
  r := toada.salvar_exame(qa, jsonb_build_object('coletado_em', hoje - 1, 'laboratorio', 'Laboratório Exemplo', 'valores', jsonb_build_array(
         jsonb_build_object('id', 'v1', 'marcador', 'testosterona', 'nome', 'Testosterona', 'valor', '40', 'unidade', 'ng/dL', 'faixa', jsonb_build_object('texto', '250 a 830', 'min', 250, 'max', 830), 'confirmado', true))));
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND (SELECT faixa_max IS NULL AND faixa_texto IS NULL FROM toada.resultado_exame WHERE pessoa_id = ana AND marcador = 'testosterona'),
                     'hormônio de adulto gravado sem faixa';
  n := n + 1; ASSERT (SELECT x ->> 'situacao' FROM jsonb_array_elements(toada.exames(qa) -> 'marcadores') x WHERE x ->> 'marcador' = 'testosterona') = 'sem_faixa', 'hormônio: sem_faixa';

  -- 13. A TFG abaixo de 30 sem doença renal marcada: o "falar com o médico" e sem déficit.
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, registrado_em) VALUES (carla, 'exames', true, 'exames-v1-rascunho', now());
  r := toada.salvar_exame(qc, jsonb_build_object('coletado_em', hoje - 3, 'laboratorio', 'Laboratório Exemplo', 'valores', jsonb_build_array(
         jsonb_build_object('id', 'v1', 'marcador', 'tfg', 'nome', 'TFG estimada', 'valor', '25', 'unidade', 'mL/min/1,73m²', 'confirmado', true))));
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND NOT (r ->> 'critico')::boolean AND (r ->> 'perguntar_condicoes')::boolean AND r -> 'pede_medico' = '["tfg"]',
                     'TFG < 30: perguntar as condições; veio ' || r::text;
  n := n + 1; ASSERT (toada.restricoes(carla) ->> 'sem_deficit')::boolean AND toada.restricoes(carla) -> 'alertas' ? 'exame_medico', 'TFG < 30: sem déficit';
  r := toada.exames(qc);
  n := n + 1; ASSERT r -> 'falar_com_medico' ->> 'id' IS NOT NULL, 'E7 com o falar com o médico';
  r := toada.exame_atendido(qc, jsonb_build_object('id', r -> 'falar_com_medico' ->> 'id'));
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND r -> 'falar_com_medico' = 'null'::jsonb AND NOT (toada.restricoes(carla) -> 'alertas' ? 'exame_medico'), '"Já falei com o médico" encerra';

  -- 14. A CK 5 vezes: a rabdomiólise (7.15), que não sai pela regra.
  r := toada.salvar_exame(qc, jsonb_build_object('coletado_em', hoje - 2, 'laboratorio', 'Laboratório Exemplo', 'valores', jsonb_build_array(
         jsonb_build_object('id', 'v1', 'marcador', 'ck', 'nome', 'CK', 'valor', '2.000', 'unidade', 'U/L', 'faixa', jsonb_build_object('texto', 'até 200', 'max', 200), 'confirmado', true, 'confirmado_de_novo', true))));
  n := n + 1; ASSERT (r ->> 'critico')::boolean AND r -> 'texto' ->> 'texto' = toada.texto_exame('seguranca.7_15', '18+')
                     AND EXISTS (SELECT 1 FROM toada.alertas_seguranca WHERE pessoa_id = carla AND motivo = 'rabdomiolise' AND encerrado_em IS NULL), 'CK: rabdomiólise; veio ' || r::text;
  n := n + 1; ASSERT toada.exames(qc) -> 'alerta' ->> 'motivo' = 'rabdomiolise', 'E7 mostra a rabdomiólise do exame';

  -- 14a. Duas coletas no mesmo laudo: um exame por coleta, os exame_ids do mais novo para o mais antigo.
  r := toada.salvar_exame(qc, jsonb_build_object('coletado_em', hoje - 10, 'laboratorio', 'Laboratório Exemplo', 'valores', jsonb_build_array(
         jsonb_build_object('id', 'v1', 'marcador', 'glicose', 'nome', 'Glicose', 'valor', '90', 'unidade', 'mg/dL', 'coletado_em', to_char(hoje - 10, 'YYYY-MM-DD'), 'confirmado', true),
         jsonb_build_object('id', 'v2', 'marcador', 'glicose', 'nome', 'Glicose', 'valor', '88', 'unidade', 'mg/dL', 'coletado_em', to_char(hoje - 40, 'YYYY-MM-DD'), 'confirmado', true),
         jsonb_build_object('id', 'v3', 'marcador', 'ferritina', 'nome', 'Ferritina', 'valor', '80', 'unidade', 'ng/mL', 'confirmado', true))));
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND jsonb_array_length(r -> 'exame_ids') = 2 AND (r ->> 'exame_id')::bigint = (r -> 'exame_ids' ->> 0)::bigint
                     AND (SELECT coletado_em FROM toada.exame_laboratorial WHERE id = (r -> 'exame_ids' ->> 0)::bigint) = hoje - 10
                     AND (SELECT count(*) FROM toada.resultado_exame WHERE exame_id = (r -> 'exame_ids' ->> 0)::bigint) = 2
                     AND (SELECT coletado_em FROM toada.exame_laboratorial WHERE id = (r -> 'exame_ids' ->> 1)::bigint) = hoje - 40, 'duas coletas, dois exames; veio ' || r::text;
  n := n + 1; ASSERT toada.salvar_exame(qc, jsonb_build_object('laboratorio', 'Lab', 'valores', jsonb_build_array(
                       jsonb_build_object('id', 'v9', 'marcador', 'glicose', 'valor', '90', 'unidade', 'mg/dL', 'coletado_em', to_char(hoje + 3, 'YYYY-MM-DD'), 'confirmado', true)))) ->> 'motivo' = 'data_invalida',
                     'a coleta de um valor no futuro: data_invalida';
  -- A unidade desconhecida num marcador com corte pede a conferência a mais (na leitura e ao salvar).
  v := toada.conferir_valor_exame('{"marcador": "potassio", "nome": "Potássio", "valor": "4,0", "unidade": "mg/L", "certeza": "certo"}', 'v1', '18+');
  n := n + 1; ASSERT (v ->> 'conferir_de_novo')::boolean AND NOT (v ->> 'critico')::boolean, 'unidade desconhecida no potássio: conferir_de_novo; veio ' || v::text;
  n := n + 1; ASSERT toada.salvar_exame(qc, jsonb_build_object('coletado_em', hoje - 1, 'laboratorio', 'Lab', 'valores', jsonb_build_array(
                       jsonb_build_object('id', 'v1', 'marcador', 'potassio', 'valor', '4,0', 'unidade', 'mg/L', 'confirmado', true)))) ->> 'motivo' = 'conferir_de_novo',
                     'unidade desconhecida no potássio: salvar pede a segunda confirmação';
  -- "Já fui atendido" pelo 65 só fecha a rabdomiólise que veio do exame.
  r := toada.exame_atendido(qc, jsonb_build_object('id', (SELECT id FROM toada.alertas_seguranca WHERE pessoa_id = carla AND motivo = 'rabdomiolise' AND encerrado_em IS NULL)));
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND r -> 'alerta' = 'null'::jsonb, 'a rabdomiólise do exame sai pelo 65';
  PERFORM toada.abrir_alerta(ana, 'rabdomiolise', 'dani');
  n := n + 1; ASSERT toada.exame_atendido(qa, jsonb_build_object('id', (SELECT id FROM toada.alertas_seguranca WHERE pessoa_id = ana AND motivo = 'rabdomiolise' AND encerrado_em IS NULL))) ->> 'motivo' = 'sem_alerta',
                     'a rabdomiólise da conversa não sai pelo 65';
  PERFORM toada.encerrar_alerta(ana, (SELECT id FROM toada.alertas_seguranca WHERE pessoa_id = ana AND motivo = 'rabdomiolise' AND encerrado_em IS NULL));
  n := n + 1; ASSERT toada.texto_exame('exames.medico_logo', '18+') !~* 'você tem' AND toada.texto_exame('exames.medico_logo', '18+') ~ 'déficit'
                     AND toada.texto_exame('exames.medico_logo', '18+') !~* 'condiç', 'o texto do falar com o médico sem "você tem"';

  -- 15. De 14 a 17: o adolescente não envia; o responsável envia e vê; sem vínculo, nada.
  n := n + 1; ASSERT toada.pode_exame(ql) ->> 'motivo' = 'so_responsavel', '14 a 17 no app dele: so_responsavel';
  n := n + 1; ASSERT toada.salvar_exame(ql, jsonb_build_object('coletado_em', hoje, 'laboratorio', 'Lab', 'valores', jsonb_build_array(v || '{"confirmado_de_novo": true}'))) ->> 'motivo' = 'so_responsavel',
                     '14 a 17 não salva';
  INSERT INTO toada.responsaveis (id, email) VALUES (mae, 'mae@exemplo.test');
  INSERT INTO toada.vinculos (adolescente_id, email_convidado, responsavel_id, estado, confirmado_em)
  VALUES (lucas, 'mae@exemplo.test', mae, 'confirmado', now() - interval '50 minutes') RETURNING id INTO vin;
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, responsavel_id, registrado_em)
  VALUES (lucas, 'ia_fora_do_brasil', true, 'ia-fora-resp-v2-rascunho', 'responsavel', mae, now() - interval '40 minutes');
  qm := jsonb_build_object('quem', 'responsavel', 'responsavel_id', mae, 'vinculo_id', vin);
  n := n + 1; ASSERT toada.pode_exame(jsonb_build_object('quem', 'responsavel', 'responsavel_id', mae, 'vinculo_id', gen_random_uuid())) ->> 'motivo' = 'sem_vinculo'
                     AND toada.pode_exame(jsonb_build_object('quem', 'responsavel', 'responsavel_id', mae)) ->> 'motivo' = 'sem_vinculo'
                     AND toada.pode_exame(jsonb_build_object('quem', 'responsavel', 'responsavel_id', gen_random_uuid(), 'vinculo_id', vin)) ->> 'motivo' = 'sem_vinculo',
                     'o vínculo de outro ou sem vínculo: sem_vinculo';
  UPDATE toada.admin_chaves SET ligada = false WHERE chave = 'ia_14_a_17';
  n := n + 1; ASSERT toada.pode_exame(qm) ->> 'motivo' = 'fechada', '14 a 17 sem a chave ia_14_a_17: fechada; veio ' || toada.pode_exame(qm)::text;
  UPDATE toada.admin_chaves SET ligada = true WHERE chave = 'ia_14_a_17';
  n := n + 1; ASSERT toada.pode_exame(qm) ->> 'motivo' = 'sem_consentimento_exames', 'o responsável sem o consentimento dos exames; veio ' || toada.pode_exame(qm)::text;
  r := toada.abrir_leitura_exame(qm, 'exames-resp-v1-rascunho');
  n := n + 1; ASSERT (r ->> 'pode')::boolean AND EXISTS (SELECT 1 FROM toada.consentimentos WHERE pessoa_id = lucas AND tipo = 'exames' AND por = 'responsavel' AND responsavel_id = mae),
                     'o responsável autoriza com a leitura; veio ' || r::text;
  n := n + 1; ASSERT toada.pode_exame(ql) ->> 'motivo' = 'so_responsavel', 'o adolescente continua sem enviar';
  n := n + 1; ASSERT toada.conferir_leitura_exame(qm, jsonb_build_object('stop_reason', 'end_turn', 'texto', '{"tipo": "laudo", "coletado_em": {"valor": "", "certeza": "nao_li"}, "laboratorio": {"valor": "", "certeza": "nao_li"}, "valores": [{"marcador": "estradiol", "nome": "Estradiol", "valor": "30", "unidade": "pg/mL", "faixa_texto": "", "faixa_min": "", "faixa_max": "", "faixa_por_idade": false, "sinal_laudo": "", "coletado_em": "", "trecho": "", "certeza": "certo"}]}'), uso) -> 'valores' = '[]'::jsonb,
                     'a leitura de 14 a 17 descarta o hormônio';
  r := toada.salvar_exame(qm, jsonb_build_object('coletado_em', hoje - 4, 'laboratorio', 'Laboratório Exemplo', 'valores', jsonb_build_array(
         jsonb_build_object('id', 'v1', 'marcador', 'testosterona', 'nome', 'Testosterona', 'valor', '400', 'unidade', 'ng/dL', 'confirmado', true))));
  n := n + 1; ASSERT r ->> 'motivo' = 'hormonio_14_17', 'hormônio de 14 a 17 recusado ao salvar';
  r := toada.salvar_exame(qm, jsonb_build_object('coletado_em', hoje - 4, 'laboratorio', 'Laboratório Exemplo', 'valores', jsonb_build_array(
         jsonb_build_object('id', 'v1', 'marcador', 'ferritina', 'nome', 'Ferritina', 'valor', '35', 'unidade', 'ng/mL', 'faixa', jsonb_build_object('texto', '20 a 200', 'min', 20, 'max', 200), 'faixa_da_idade', true, 'confirmado', true),
         jsonb_build_object('id', 'v2', 'marcador', 'hemoglobina', 'nome', 'Hemoglobina', 'valor', '14', 'unidade', 'g/dL', 'faixa', jsonb_build_object('texto', '12 a 16', 'min', 12, 'max', 16), 'confirmado', true))));
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND NOT (r ->> 'perguntar_condicoes')::boolean
                     AND (SELECT enviado_por = 'responsavel' AND responsavel_id = mae FROM toada.exame_laboratorial WHERE id = (r ->> 'exame_id')::bigint), 'o responsável salvou; veio ' || r::text;
  r := toada.exames(qm);
  n := n + 1; ASSERT r ->> 'nome' = 'Lucas' AND r ->> 'faixa_etaria' = '14-17' AND jsonb_array_length(r -> 'marcadores') = 2, 'R7: o primeiro nome e os marcadores; veio ' || left(r::text, 300);
  n := n + 1; ASSERT (SELECT x ->> 'situacao' FROM jsonb_array_elements(r -> 'marcadores') x WHERE x ->> 'marcador' = 'ferritina') = 'dentro'
                     AND (SELECT x ->> 'situacao' FROM jsonb_array_elements(r -> 'marcadores') x WHERE x ->> 'marcador' = 'hemoglobina') = 'sem_faixa',
                     '14 a 17: dentro ou fora só com a faixa da idade';
  r := toada.exames(ql);
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND jsonb_array_length(r -> 'exames') = 1 AND r -> 'pode' ->> 'motivo' = 'so_responsavel' AND NOT r ? 'nome', 'o adolescente vê o exame';
  r := toada.exame_marcador(ql, '{"marcador": "ferritina"}');
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND r -> 'diario' = 'null'::jsonb, '14 a 17: sem o lado a lado com o diário';
  n := n + 1; ASSERT r ->> 'faixa_etaria' = '14-17' AND NOT (r ->> 'pode_corrigir')::boolean AND (toada.exame_marcador(qm, '{"marcador": "ferritina"}') ->> 'pode_corrigir')::boolean
                     AND (toada.exame_marcador(qc, '{"marcador": "glicose"}') ->> 'pode_corrigir')::boolean, 'E7b: faixa_etaria e pode_corrigir';
  -- A retirada do adolescente vale: o responsável não dá de novo (DEC-145).
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, registrado_em) VALUES (lucas, 'exames', false, 'exames-v1-rascunho', 'pessoa', clock_timestamp());
  n := n + 1; ASSERT toada.pode_exame(qm) ->> 'motivo' = 'sem_consentimento_exames', 'o adolescente retirou: o responsável não envia';
  n := n + 1; ASSERT toada.abrir_leitura_exame(qm, 'exames-resp-v1-rascunho') ->> 'motivo' = 'adolescente_retirou', 'o responsável não dá de novo o que o adolescente retirou';

  -- 16. Os meus dados e o apagar a saúde.
  r := toada.meus_dados(ana);
  n := n + 1; ASSERT jsonb_array_length(r -> 'seguranca' -> 'exames') = 3, 'os meus dados levam os exames; veio ' || left((r -> 'seguranca' -> 'exames')::text, 300);
  r := toada.apagar_perfil(ana, 'saude');
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND NOT EXISTS (SELECT 1 FROM toada.exame_laboratorial WHERE pessoa_id = ana)
                     AND NOT EXISTS (SELECT 1 FROM toada.resultado_exame WHERE pessoa_id = ana), 'apagar a saúde leva os exames; veio ' || r::text;
  n := n + 1; ASSERT EXISTS (SELECT 1 FROM toada.exame_laboratorial WHERE pessoa_id = carla), 'os exames dos outros ficam';

  RAISE NOTICE 'ok: % conferências dos exames', n;
END $$;

ALTER TABLE toada.pessoas ENABLE TRIGGER pessoa_aceita;
