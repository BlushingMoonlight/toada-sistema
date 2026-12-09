-- testes/sql/codigo_barras.sql — O teste do código de barras (sql/028, DEC-184): o código conferido pelo dígito
-- verificador, a base própria antes do Open Food Facts, a resposta dele gravada (achou, não achou, sem tabela, fora do
-- ar), os 90 dias do produto e os 7 do código sem produto, o teto de 60 perguntas por minuto, a porção sugerida (a do
-- rótulo, depois a última da pessoa), o registro pela origem codigo, o crédito do Open Food Facts, os 14 a 17 anos sem
-- calorias e a conta sem consentimento.
--
-- O que é: pessoas e produtos inventados, numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com
--   ROLLBACK). Cada ASSERT confere uma regra. Nenhum dado de pessoa real: e-mails @exemplo.test, a Ana e o Lucas de
--   jornadas.md. As respostas do Open Food Facts são escritas aqui, no formato da API v2, com números inventados.

ALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;

DO $$
DECLARE
  hoje  date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  ana   uuid := gen_random_uuid();
  lucas uuid := gen_random_uuid();
  rui   uuid := gen_random_uuid();
  n     int := 0;
  r     jsonb;
  barra jsonb := '{"status": 1, "product": {"product_name_pt": "Barra de proteína cacau", "brands": "Marca Inventada, Outra",
                   "nutrition_data_per": "100g", "serving_size": "1 unidade (45 g)", "serving_quantity": 45,
                   "nutriments": {"energy-kcal_100g": 420, "proteins_100g": "33.3", "carbohydrates_100g": 40, "fat_100g": 15.5,
                                  "fiber_100g": 5, "sodium_100g": 0.21, "calcium_100g": 0.1, "iron_100g": "x"}}}';
  suco  jsonb := '{"status": 1, "product": {"product_name": "Suco de uva integral", "product_quantity_unit": "ml",
                   "nutriments": {"energy-kj_100g": 280, "proteins_100g": 0, "carbohydrates_100g": 16, "sodium_100g": 0.4}}}';
  id1   bigint;
  q     integer;
BEGIN
  -- O código: o dígito verificador (GS1), o UPC-A com o 0 na frente, os traços e os espaços fora.
  n := n + 1; ASSERT toada.codigo_valido('7891000100103') = '7891000100103', 'EAN-13 certo';
  n := n + 1; ASSERT toada.codigo_valido('7891000100104') IS NULL, 'EAN-13 com o verificador errado é recusado';
  n := n + 1; ASSERT toada.codigo_valido('96385074') = '96385074', 'EAN-8 certo';
  n := n + 1; ASSERT toada.codigo_valido('036000291452') = '0036000291452', 'o UPC-A vira o EAN-13 com o 0 na frente';
  n := n + 1; ASSERT toada.codigo_valido('00036000291452') = '0036000291452', 'o GTIN-14 com 0 na frente vira o EAN-13';
  n := n + 1; ASSERT toada.codigo_valido('789 1000-100103') = '7891000100103', 'os espaços e os traços saem';
  n := n + 1; ASSERT toada.codigo_valido('12345') IS NULL AND toada.codigo_valido('abc') IS NULL AND toada.codigo_valido(NULL) IS NULL
                     AND toada.codigo_valido('00000000') IS NULL, 'curto, letra, vazio e só zeros são recusados';

  -- As pessoas: a Ana (32), o Lucas (15, sem calorias à vista) e o Rui, sem o consentimento de saúde.
  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado, rotina_trabalho)
  VALUES (ana, 'ana-cb@exemplo.test', 'Ana', (hoje - interval '32 years')::date, 'ativa', 'sentado'),
         (lucas, 'lucas-cb@exemplo.test', 'Lucas', (hoje - interval '15 years')::date, 'ativa', 'sentado'),
         (rui, 'rui-cb@exemplo.test', 'Rui', (hoje - interval '40 years')::date, 'ativa', 'sentado');
  INSERT INTO toada.corpo (pessoa_id, sexo_calculo, altura_cm) VALUES (ana, 'feminino', 168), (lucas, 'masculino', 172);
  INSERT INTO toada.pesagens (pessoa_id, peso_kg, medido_em) VALUES (ana, 70, now() - interval '1 day'), (lucas, 58, now() - interval '1 day');
  INSERT INTO toada.saude (pessoa_id, dor_peito, tontura_desmaio, problema_coracao, pressao_sem_controle, medico_evitar, osso_articulacao,
                           outra_cronica, remedio_cronico, doenca_renal, diabetes_insulina, remedio_emagrecer, historico_ta, liberacao_medica)
  VALUES (ana, false, false, false, false, false, false, false, false, false, 'nao', 'nao', 'nao', NULL),
         (lucas, false, false, false, false, false, false, false, false, false, NULL, NULL, NULL, NULL);
  INSERT INTO toada.objetivos (pessoa_id, objetivo, modalidades, local_treino, dias_treino)
  VALUES (ana, 'perder_gordura', ARRAY['musculacao'], 'academia_completa', 4), (lucas, 'ganhar_massa', ARRAY['musculacao'], 'academia_completa', 3);
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto) VALUES (ana, 'saude', true, 't1'), (lucas, 'saude', true, 't1');

  -- Sem o consentimento de saúde, nada (nem pergunta ao Open Food Facts).
  n := n + 1; ASSERT toada.produto_do_codigo(rui, '7891000100103') ->> 'motivo' = 'sem_consentimento', 'sem consentimento: não procura';
  n := n + 1; ASSERT toada.gravar_produto_off(rui, '7891000100103', 200, barra) ->> 'motivo' = 'sem_consentimento', 'sem consentimento: não grava';
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.consultas_off), 'sem consentimento: nenhuma pergunta contada';
  n := n + 1; ASSERT toada.produto_do_codigo(ana, '7891000100104') ->> 'motivo' = 'codigo_invalido', 'código errado: recusa';

  -- O produto novo: o 32 pergunta ao Open Food Facts, e a pergunta conta para o teto.
  r := toada.produto_do_codigo(ana, '7891000100103');
  n := n + 1; ASSERT (r ->> 'buscar')::boolean AND r ->> 'codigo' = '7891000100103', 'produto novo: pergunta ao Open Food Facts, veio ' || r::text;
  n := n + 1; ASSERT (SELECT count(*) FROM toada.consultas_off) = 1, 'a pergunta conta para o teto';
  -- Achou com a tabela: grava como alimento (fonte off), com a porção do rótulo e os minerais em mg.
  r := toada.gravar_produto_off(ana, '7891000100103', 200, barra);
  n := n + 1; ASSERT (r ->> 'achado')::boolean, 'achou, veio ' || r::text;
  SELECT id INTO id1 FROM toada.alimentos WHERE codigo_barras = '7891000100103';
  n := n + 1; ASSERT (SELECT fonte = 'off' AND nome = 'Barra de proteína cacau' AND marca = 'Marca Inventada' AND kcal = 420 AND proteina = 33.3
                             AND sodio = 210 AND calcio = 100 AND ferro IS NULL AND NOT liquido AND porcao_g = 45 AND porcao_nome = '1 unidade (45 g)'
                        FROM toada.alimentos WHERE id = id1), 'o produto gravado: os números por 100 g, o sódio em mg, o que não é número fica vazio';
  n := n + 1; ASSERT (SELECT gramas = 45 AND fonte = 'rotulo' FROM toada.medidas_caseiras WHERE alimento_id = id1 AND nome = 'porção'), 'a porção do rótulo vira a medida "porção"';
  n := n + 1; ASSERT r -> 'produto' -> 'sugestao' ->> 'medida' = 'porção' AND (r -> 'produto' -> 'sugestao' ->> 'quantidade')::numeric = 1
                     AND NOT (r -> 'produto' -> 'sugestao' ->> 'ultima')::boolean, 'a porção sugerida é a do rótulo';
  n := n + 1; ASSERT (r -> 'produto' -> 'numeros' ->> 'kcal')::int = 189 AND (r -> 'produto' -> 'numeros' ->> 'proteina')::numeric = 15.0,
                     'os números da porção (45 g), veio ' || (r -> 'produto' -> 'numeros')::text;
  n := n + 1; ASSERT r -> 'produto' ->> 'credito' LIKE '%Open Food Facts contributors%ODbL%', 'o crédito do Open Food Facts vai junto';
  n := n + 1; ASSERT NOT (r -> 'produto' ? 'sodio') AND NOT (r -> 'produto' -> 'numeros' ? 'sodio') AND (r -> 'produto' ->> 'lupa_sodio')::boolean IS FALSE,
                     'o sódio em mg não sai; a lupa sai (210 mg: sem lupa)';
  -- A segunda leitura não pergunta de novo.
  r := toada.produto_do_codigo(ana, '7891000100103');
  n := n + 1; ASSERT (r ->> 'achado')::boolean AND NOT r ? 'buscar' AND (SELECT count(*) FROM toada.consultas_off) = 1, 'o produto da base não pergunta de novo';
  -- O nome vazio e o líquido pela unidade; a energia em kJ vira kcal; a busca já acha o produto.
  PERFORM toada.gravar_produto_off(ana, '96385074', 200, suco);
  n := n + 1; ASSERT (SELECT liquido AND kcal = 66.9 AND nome = 'Suco de uva integral' AND lupa_sodio AND porcao_g IS NULL FROM toada.alimentos WHERE codigo_barras = '96385074'),
                     'líquido pela unidade, kJ em kcal, a lupa de 300 mg por 100 ml';
  r := toada.produto_do_codigo(ana, '96385074');
  n := n + 1; ASSERT r -> 'produto' -> 'sugestao' ->> 'medida' = 'ml' AND (r -> 'produto' -> 'sugestao' ->> 'quantidade')::numeric = 100, 'sem porção no rótulo: 100 ml';
  n := n + 1; ASSERT EXISTS (SELECT 1 FROM jsonb_array_elements(toada.buscar_alimentos(ana, 'barra proteina') -> 'alimentos') e
                              WHERE (e ->> 'alimento_id')::bigint = id1 AND e ->> 'fonte' = 'Open Food Facts'), 'a busca acha o produto que já entrou pelo código';

  -- Registrar pelo código (o workflow 30, origem codigo): confiança alta, e a próxima sugestão é a última porção.
  r := toada.registrar_refeicao(ana, jsonb_build_object('id_local', 'ana-cb-0001', 'tipo', 'lanche', 'origem', 'codigo',
         'itens', jsonb_build_array(jsonb_build_object('alimento_id', id1, 'medida', 'porção', 'quantidade', 0.5))));
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND r -> 'refeicao' ->> 'origem' = 'codigo' AND r -> 'refeicao' -> 'itens' -> 0 ->> 'confianca' = 'alta'
                     AND r -> 'refeicao' -> 'itens' -> 0 ->> 'fonte' = 'Open Food Facts', 'registrar pelo código, veio ' || r::text;
  r := toada.produto_do_codigo(ana, '7891000100103');
  n := n + 1; ASSERT (r -> 'produto' -> 'sugestao' ->> 'quantidade')::numeric = 0.5 AND (r -> 'produto' -> 'sugestao' ->> 'ultima')::boolean,
                     'a porção sugerida passa a ser a última que a pessoa usou';
  n := n + 1; ASSERT (toada.produto_do_codigo(lucas, '7891000100103') -> 'produto' -> 'sugestao' ->> 'ultima')::boolean IS FALSE, 'a última porção é de cada pessoa';

  -- De 14 a 17: nenhuma caloria, carboidrato nem gordura, nem por 100 g, nem a marca de incompleto.
  r := toada.produto_do_codigo(lucas, '7891000100103');
  n := n + 1; ASSERT NOT (r -> 'produto' -> 'numeros' ?| ARRAY['kcal', 'carboidrato', 'gordura', 'faixa'])
                     AND NOT (r -> 'produto' -> 'por_100' ?| ARRAY['kcal', 'carboidrato', 'gordura'])
                     AND (r -> 'produto' -> 'numeros' ->> 'proteina') IS NOT NULL, 'de 14 a 17: só a proteína, veio ' || r::text;

  -- 90 dias depois, pergunta de novo e atualiza; o que já foi comido não muda.
  UPDATE toada.alimentos SET atualizado_em = now() - interval '91 days' WHERE id = id1;
  n := n + 1; ASSERT (toada.produto_do_codigo(ana, '7891000100103') ->> 'buscar')::boolean, 'depois de 90 dias, pergunta de novo';
  PERFORM toada.gravar_produto_off(ana, '7891000100103', 200, jsonb_set(barra, '{product,nutriments,energy-kcal_100g}', '400'));
  n := n + 1; ASSERT (SELECT kcal = 400 AND atualizado_em > now() - interval '1 minute' FROM toada.alimentos WHERE id = id1), 'o produto se atualiza';
  n := n + 1; ASSERT (SELECT kcal FROM toada.itens_refeicao WHERE alimento_id = id1 AND pessoa_id = ana) = 94.5, 'o item já registrado guarda o número da hora';
  -- Fora do ar com o produto velho: serve o velho e nada muda.
  UPDATE toada.alimentos SET atualizado_em = now() - interval '91 days' WHERE id = id1;
  r := toada.gravar_produto_off(ana, '7891000100103', 0, NULL);
  n := n + 1; ASSERT (r ->> 'achado')::boolean AND (SELECT kcal FROM toada.alimentos WHERE id = id1) = 400, 'fora do ar: o produto velho serve';

  -- Não achou (404): o código sem produto, e por 7 dias a leitura não pergunta de novo.
  r := toada.gravar_produto_off(ana, '7890000000017', 404, '{"status": 0, "status_verbose": "product not found"}');
  n := n + 1; ASSERT r ->> 'achado' = 'false' AND EXISTS (SELECT 1 FROM toada.codigos_sem_produto WHERE codigo_barras = '7890000000017'), 'não achou: o código sem produto';
  q := (SELECT count(*) FROM toada.consultas_off);
  r := toada.produto_do_codigo(ana, '7890000000017');
  n := n + 1; ASSERT r ->> 'achado' = 'false' AND NOT r ? 'buscar' AND (SELECT count(*) FROM toada.consultas_off) = q
                     AND (SELECT vezes FROM toada.codigos_sem_produto WHERE codigo_barras = '7890000000017') = 2, 'o código sem produto não pergunta de novo em 7 dias';
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.codigos_sem_produto c WHERE to_jsonb(c) ?| ARRAY['pessoa_id', 'pessoa']), 'o código sem produto não diz quem leu';
  -- Os 7 dias contam da última pergunta ao OFF (primeiro_em), não da última leitura: ler toda semana não trava o código.
  UPDATE toada.codigos_sem_produto SET primeiro_em = now() - interval '8 days', ultimo_em = now() - interval '1 day' WHERE codigo_barras = '7890000000017';
  n := n + 1; ASSERT (toada.produto_do_codigo(ana, '7890000000017') ->> 'buscar')::boolean, 'depois de 7 dias da pergunta, pergunta de novo, mesmo lido ontem';
  PERFORM toada.gravar_produto_off(ana, '7890000000017', 404, '{"status": 0}');
  n := n + 1; ASSERT (SELECT primeiro_em > now() - interval '1 minute' FROM toada.codigos_sem_produto WHERE codigo_barras = '7890000000017'), 'a nova pergunta recomeça os 7 dias';
  -- O produto velho que agora volta 404: serve o velho e ganha mais 90 dias (não pergunta a cada leitura).
  UPDATE toada.alimentos SET atualizado_em = now() - interval '91 days' WHERE id = id1;
  r := toada.gravar_produto_off(ana, '7891000100103', 404, '{"status": 0}');
  n := n + 1; ASSERT (r ->> 'achado')::boolean AND (SELECT atualizado_em > now() - interval '1 minute' FROM toada.alimentos WHERE id = id1)
                     AND NOT (toada.produto_do_codigo(ana, '7891000100103') ? 'buscar'), 'o produto velho com 404 vale mais 90 dias';
  -- Achou sem a tabela: como não achou.
  r := toada.gravar_produto_off(ana, '7890000000024', 200, '{"status": 1, "product": {"product_name": "Sem tabela", "nutriments": {}}}');
  n := n + 1; ASSERT r ->> 'achado' = 'false' AND NOT EXISTS (SELECT 1 FROM toada.alimentos WHERE codigo_barras = '7890000000024'), 'sem a tabela: como não achou';
  -- Fora do ar sem produto: nada se grava.
  r := toada.gravar_produto_off(ana, '7890000000031', 503, NULL);
  n := n + 1; ASSERT r ->> 'motivo' = 'fora_do_ar' AND NOT EXISTS (SELECT 1 FROM toada.codigos_sem_produto WHERE codigo_barras = '7890000000031'), 'fora do ar: nada se grava';
  -- Achou um código que já é de outra fonte: o produto da outra fonte fica como está.
  INSERT INTO toada.alimentos (fonte, codigo_barras, nome, kcal) VALUES ('propria', '7890000000048', 'Rótulo conferido', 100);
  PERFORM toada.gravar_produto_off(ana, '7890000000048', 200, barra);
  n := n + 1; ASSERT (SELECT fonte = 'propria' AND kcal = 100 FROM toada.alimentos WHERE codigo_barras = '7890000000048'), 'nunca troca o produto de outra fonte';

  -- O teto: 60 perguntas por minuto, somando todos; cheio, "ocupado" (ou o produto velho).
  DELETE FROM toada.consultas_off;
  INSERT INTO toada.consultas_off (em) SELECT now() FROM generate_series(1, 60);
  INSERT INTO toada.consultas_off (em) VALUES (now() - interval '2 hours');
  n := n + 1; ASSERT toada.produto_do_codigo(ana, '7890000000055') ->> 'motivo' = 'ocupado', 'o teto cheio: ocupado';
  n := n + 1; ASSERT (toada.produto_do_codigo(ana, '7891000100103') ->> 'achado')::boolean, 'o teto cheio: o produto velho serve';
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.consultas_off WHERE em < now() - interval '1 hour'), 'a pergunta de mais de 1 hora sai';

  RAISE NOTICE 'ok: % conferências do código de barras', n;
END $$;

ALTER TABLE toada.pessoas ENABLE TRIGGER pessoa_aceita;
