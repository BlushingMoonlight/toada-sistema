-- testes/sql/comida.sql — O teste da comida e da água (sql/026 e sql/027, DEC-182): a base de alimentos, a busca, o
-- registrar, ver, mudar, repetir e apagar uma refeição, a Comida do dia, o carboidrato e a gordura, a água, as
-- preferências, os 14 a 17 anos, o transtorno alimentar, a doença renal, a conta à espera do responsável, os meus dados,
-- o apagar e a limpeza. O código de barras fica com o PR 21b.
--
-- O que é: pessoas inventadas, numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com ROLLBACK).
--   Cada ASSERT confere uma regra. Nenhum dado de pessoa real: e-mails @exemplo.test, a Ana, o Lucas e a Bia de
--   jornadas.md, e o Caio e o Rui inventados aqui.

ALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;

-- O sql/027 pode rodar de novo: nada entra em dobro (ON CONFLICT DO NOTHING).
\i sql/027_alimentos.sql

DO $$
DECLARE
  hoje  date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  ana   uuid := gen_random_uuid();
  lucas uuid := gen_random_uuid();
  bia   uuid := gen_random_uuid();
  caio  uuid := gen_random_uuid();
  rui   uuid := gen_random_uuid();
  n     int := 0;
  r     jsonb;
  x     jsonb;
  arroz bigint; feijao bigint; frango bigint; leite bigint; shoyu bigint; suco bigint;
  ref1  uuid;
  ref2  uuid;
  it    bigint;
  ag    bigint;
  q     timestamptz;
  fuso  text := current_setting('timezone');
BEGIN
  -- A base (sql/027): a TACO inteira, as medidas do IBGE, o vazio que nunca vira zero e a lupa.
  n := n + 1; ASSERT (SELECT count(*) FROM toada.alimentos WHERE fonte = 'taco') = 597, 'a TACO tem 597 alimentos (e o 027 de novo não duplica)';
  n := n + 1; ASSERT (SELECT count(*) FROM toada.medidas_caseiras) BETWEEN 150 AND 400, 'as medidas caseiras do IBGE entraram';
  SELECT id INTO arroz FROM toada.alimentos WHERE codigo_taco = 3;     -- Arroz, tipo 1, cozido
  SELECT id INTO feijao FROM toada.alimentos WHERE codigo_taco = 561;  -- Feijão, carioca, cozido
  SELECT id INTO frango FROM toada.alimentos WHERE codigo_taco = 410;  -- Frango, peito, sem pele, grelhado
  SELECT id INTO leite FROM toada.alimentos WHERE codigo_taco = 458;   -- Leite, de vaca, integral (a TACO marca * na energia)
  SELECT id INTO shoyu FROM toada.alimentos WHERE codigo_taco = 518;   -- Shoyu
  SELECT id INTO suco FROM toada.alimentos WHERE codigo_taco = 215;    -- Laranja, pêra, suco
  n := n + 1; ASSERT (SELECT kcal FROM toada.alimentos WHERE id = arroz) = 128, 'arroz cozido: 128 kcal por 100 g';
  n := n + 1; ASSERT (SELECT kcal IS NULL AND calcio = 123 FROM toada.alimentos WHERE id = leite), 'o "*" da TACO fica vazio, nunca zero';
  n := n + 1; ASSERT (SELECT lupa_sodio FROM toada.alimentos WHERE id = shoyu) AND NOT (SELECT lupa_sodio FROM toada.alimentos WHERE id = arroz), 'a lupa de sódio pelo corte de 600 mg';
  n := n + 1; ASSERT (SELECT lupa_sodio IS NULL FROM toada.alimentos WHERE codigo_taco = 260), 'sem o dado de sódio, a lupa fica vazia (nunca "sem lupa")';
  n := n + 1; ASSERT (SELECT liquido FROM toada.alimentos WHERE id = suco) AND (SELECT liquido FROM toada.alimentos WHERE id = leite), 'o suco e o leite são líquidos';
  n := n + 1; ASSERT (SELECT familia = 'feijoes_leguminosas' AND leguminosa AND fonte_ferro AND origem_animal IS NULL FROM toada.alimentos WHERE id = feijao), 'feijão: leguminosa e fonte de ferro';
  n := n + 1; ASSERT (SELECT tempero AND NOT fruta_verdura FROM toada.alimentos WHERE codigo_taco = 153), 'salsa: tempero, não conta como verdura';
  n := n + 1; ASSERT (SELECT fonte_calcio AND origem_animal FROM toada.alimentos WHERE id = leite), 'leite: fonte de cálcio, de origem animal';
  n := n + 1; ASSERT (SELECT familia = 'frutas' AND NOT fruta_verdura FROM toada.alimentos WHERE id = suco), 'o suco é da família das frutas, mas não conta porção';
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.alimentos WHERE contem IS NOT NULL), 'os alergênicos ficam vazios (nenhuma regra escrita)';
  n := n + 1; ASSERT NOT toada.foto_ligada(), 'a foto fica desligada até a credencial da Anthropic existir (sql/032)';

  -- As pessoas. Ana (32, perder gordura), Lucas (15), Bia (transtorno alimentar), Caio (15, à espera do responsável),
  -- Rui (doença renal).
  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado, rotina_trabalho)
  VALUES (ana, 'ana@exemplo.test', 'Ana', (hoje - interval '32 years')::date, 'ativa', 'sentado'),
         (lucas, 'lucas@exemplo.test', 'Lucas', (hoje - interval '15 years')::date, 'ativa', 'sentado'),
         (bia, 'bia@exemplo.test', 'Bia', (hoje - interval '30 years')::date, 'ativa', 'sentado'),
         (caio, 'caio@exemplo.test', NULL, (hoje - interval '15 years')::date, 'aguardando_responsavel', NULL),
         (rui, 'rui@exemplo.test', 'Rui', (hoje - interval '40 years')::date, 'ativa', 'em_pe');
  INSERT INTO toada.corpo (pessoa_id, sexo_calculo, altura_cm) VALUES (ana, 'feminino', 168), (lucas, 'masculino', 172), (bia, 'feminino', 165), (rui, 'masculino', 180);
  INSERT INTO toada.pesagens (pessoa_id, peso_kg, medido_em) VALUES (ana, 70, now() - interval '1 day'), (lucas, 58, now() - interval '1 day'),
         (bia, 68, now() - interval '1 day'), (rui, 82, now() - interval '1 day');
  INSERT INTO toada.saude (pessoa_id, dor_peito, tontura_desmaio, problema_coracao, pressao_sem_controle, medico_evitar, osso_articulacao,
                           outra_cronica, remedio_cronico, doenca_renal, diabetes_insulina, remedio_emagrecer, historico_ta, liberacao_medica)
  VALUES (ana, false, false, false, false, false, false, false, false, false, 'nao', 'nao', 'nao', NULL),
         (lucas, false, false, false, false, false, false, false, false, false, NULL, NULL, NULL, NULL),
         (bia, false, false, false, false, false, false, false, false, false, 'nao', 'nao', 'sim', NULL),
         (rui, false, false, false, false, false, false, false, false, true, 'nao', 'nao', 'nao', NULL);
  INSERT INTO toada.objetivos (pessoa_id, objetivo, modalidades, local_treino, dias_treino)
  VALUES (ana, 'perder_gordura', ARRAY['musculacao'], 'academia_completa', 4), (lucas, 'ganhar_massa', ARRAY['musculacao'], 'academia_completa', 3),
         (bia, 'perder_gordura', ARRAY['caminhada'], NULL, 3), (rui, 'manter', ARRAY['musculacao'], 'academia_completa', 3);

  -- Sem o consentimento de saúde, nada se lê nem se grava (DEC-135).
  n := n + 1; ASSERT toada.buscar_alimentos(ana, 'arroz') ->> 'motivo' = 'sem_consentimento', 'sem consentimento: não busca';
  n := n + 1; ASSERT toada.registrar_agua(ana, '{"id_local": "agua-0001"}') ->> 'motivo' = 'sem_consentimento', 'sem consentimento: não grava água';
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto)
  VALUES (ana, 'saude', true, 't1'), (lucas, 'saude', true, 't1'), (bia, 'saude', true, 't1'), (caio, 'saude', true, 't1'), (rui, 'saude', true, 't1');
  -- 14 a 17 à espera do responsável: nem comida nem água (como a toada.pode_gravar_saude, DEC-182).
  n := n + 1; ASSERT toada.registrar_refeicao(caio, jsonb_build_object('id_local', 'caio-0001', 'itens', jsonb_build_array(jsonb_build_object('alimento_id', arroz)))) ->> 'motivo' = 'sem_conta',
                     'à espera do responsável: não registra comida';
  n := n + 1; ASSERT toada.registrar_agua(caio, '{"id_local": "caio-agua-01"}') ->> 'motivo' = 'sem_conta', 'à espera do responsável: não registra água';
  n := n + 1; ASSERT toada.comida_do_dia(caio) ->> 'motivo' = 'sem_conta', 'à espera do responsável: não vê a comida';

  -- A busca (nunca no Open Food Facts): cada palavra começa uma palavra do nome; as ligações ("de") saem.
  r := toada.buscar_alimentos(ana, 'feijao carioca');
  n := n + 1; ASSERT (r -> 'alimentos' -> 0 ->> 'alimento_id')::bigint = feijao OR (r -> 'alimentos' -> 1 ->> 'alimento_id')::bigint = feijao, 'busca: acha o feijão carioca, veio ' || r::text;
  n := n + 1; ASSERT (SELECT bool_and(e ->> 'nome' ILIKE 'feij%') FROM jsonb_array_elements(r -> 'alimentos') e), 'busca: só o que tem as palavras';
  r := toada.buscar_alimentos(ana, 'suco de laranja');
  n := n + 1; ASSERT EXISTS (SELECT 1 FROM jsonb_array_elements(r -> 'alimentos') e WHERE (e ->> 'alimento_id')::bigint = suco), '"suco de laranja" acha a laranja, suco';
  r := toada.buscar_alimentos(ana, 'arroz tipo 1 cozido');
  n := n + 1; ASSERT r -> 'alimentos' -> 0 -> 'medida' ->> 'nome' = 'colher de sopa' AND (r -> 'alimentos' -> 0 ->> 'kcal')::int = 32,
                     'a medida sugerida (a primeira do IBGE) e o número dela, veio ' || (r -> 'alimentos' -> 0)::text;
  n := n + 1; ASSERT jsonb_array_length(toada.buscar_alimentos(ana, '') -> 'alimentos') = 0, 'sem nada registrado, os frequentes estão vazios';

  -- Registrar (C2, busca): 4 colheres de arroz, 1 concha de feijão e 1 filé de frango.
  r := toada.registrar_refeicao(ana, jsonb_build_object('id_local', 'ana-ref-0001', 'tipo', 'almoco', 'itens', jsonb_build_array(
         jsonb_build_object('alimento_id', arroz, 'medida', 'colher de sopa', 'quantidade', 4),
         jsonb_build_object('alimento_id', feijao, 'medida', 'concha', 'quantidade', 1),
         jsonb_build_object('alimento_id', frango, 'medida', 'filé', 'quantidade', 1))));
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND NOT (r ->> 'repetido')::boolean, 'registra, veio ' || r::text;
  ref1 := (r -> 'refeicao' ->> 'id')::uuid;
  -- 100 g de arroz (128) + 140 g de feijão (106,4) + 100 g de frango (159) = 393,4; base de alimentos: média, ±20%.
  n := n + 1; ASSERT (r -> 'refeicao' -> 'total' ->> 'kcal')::int = 393, 'o total: 393 kcal, veio ' || (r -> 'refeicao' -> 'total')::text;
  n := n + 1; ASSERT r -> 'refeicao' -> 'total' -> 'faixa' = '{"min": 310, "max": 470}'::jsonb AND r -> 'refeicao' -> 'total' ->> 'confianca' = 'media',
                     'a faixa ao tocar (DEC-019) e a confiança da base, veio ' || (r -> 'refeicao' -> 'total')::text;
  n := n + 1; ASSERT (r -> 'refeicao' -> 'itens' -> 0 ->> 'gramas')::numeric = 100 AND r -> 'refeicao' -> 'itens' -> 0 ->> 'fonte' = 'TACO', 'o item em gramas, com a fonte';
  n := n + 1; ASSERT jsonb_array_length(r -> 'refeicao' -> 'itens' -> 0 -> 'medidas') = 4, 'o item traz as medidas para mudar';
  n := n + 1; ASSERT position('"sodio"' in r::text) = 0, 'o sódio em mg nunca vai à tela (DEC-064)';
  -- O mesmo pedido de novo (a fila do aparelho): não duplica.
  r := toada.registrar_refeicao(ana, jsonb_build_object('id_local', 'ana-ref-0001', 'itens', jsonb_build_array(jsonb_build_object('alimento_id', arroz))));
  n := n + 1; ASSERT (r ->> 'repetido')::boolean AND (SELECT count(*) FROM toada.refeicoes WHERE pessoa_id = ana) = 1, 'o mesmo id_local não duplica';
  -- Pedidos errados.
  n := n + 1; ASSERT toada.registrar_refeicao(ana, jsonb_build_object('id_local', 'ana-ref-0002', 'itens', jsonb_build_array(
                       jsonb_build_object('alimento_id', arroz, 'medida', 'balde')))) ->> 'motivo' = 'medida_invalida', 'medida que o alimento não tem: recusa';
  n := n + 1; ASSERT toada.registrar_refeicao(ana, jsonb_build_object('id_local', 'ana-ref-0002', 'itens', jsonb_build_array(
                       jsonb_build_object('alimento_id', arroz, 'medida', 'g', 'quantidade', 5000)))) ->> 'motivo' = 'quantidade_invalida', 'mais de 3 kg: recusa';
  n := n + 1; ASSERT toada.registrar_refeicao(ana, jsonb_build_object('id_local', 'ana-ref-0002', 'itens', '[]'::jsonb)) ->> 'motivo' = 'sem_itens', 'sem itens: recusa';
  n := n + 1; ASSERT toada.registrar_refeicao(ana, jsonb_build_object('id_local', 'ana-ref-0002', 'origem', 'texto', 'itens', jsonb_build_array(
                       jsonb_build_object('alimento_id', arroz)))) ->> 'motivo' = 'origem_invalida', 'o texto não entra (a foto entra pelo workflow 31, testes/sql/comida_foto.sql)';
  n := n + 1; ASSERT toada.registrar_refeicao(ana, jsonb_build_object('id_local', 'ana-ref-0002', 'comida_em', (now() - interval '40 days')::text, 'itens', jsonb_build_array(
                       jsonb_build_object('alimento_id', arroz)))) ->> 'motivo' = 'hora_invalida', 'mais de 30 dias para trás: recusa';
  n := n + 1; ASSERT toada.registrar_refeicao(ana, jsonb_build_object('id_local', 'curto', 'itens', jsonb_build_array(
                       jsonb_build_object('alimento_id', arroz)))) ->> 'motivo' = 'pedido_invalido', 'id_local fora do padrão: recusa';
  n := n + 1; ASSERT toada.registrar_refeicao(ana, jsonb_build_object('id_local', 'ana-ref-0002', 'itens', jsonb_build_array(
                       jsonb_build_object('alimento_id', 99999999)))) ->> 'motivo' = 'alimento_invalido', 'alimento que não existe: recusa';
  n := n + 1; ASSERT (SELECT count(*) FROM toada.refeicoes WHERE pessoa_id = ana) = 1, 'recusa não grava nada';

  -- O carboidrato e a gordura do dia (necessidades.md, seção 6): calorias 1.429, proteína 140, peso 70 kg.
  -- Gordura: o maior entre 25% de 1.429 ÷ 9 (39,7) e 0,5 × 70 (35) = 40. Carboidrato: (1.429 − 560 − 360) ÷ 4 = 127.
  r := toada.comida_do_dia(ana);
  n := n + 1; ASSERT (r -> 'metas' ->> 'gordura')::int = 40 AND (r -> 'metas' ->> 'carboidrato')::int = 127, 'gordura 40 e carboidrato 127, veio ' || (r -> 'metas')::text;
  n := n + 1; ASSERT (SELECT gordura = 40 AND carboidrato = 127 FROM toada.metas_dia WHERE pessoa_id = ana AND dia = hoje), 'as duas gravadas no dia';
  n := n + 1; ASSERT (r -> 'total' ->> 'kcal')::int = 393 AND (r -> 'total' ->> 'refeicoes')::int = 1 AND jsonb_array_length(r -> 'refeicoes') = 1, 'a Comida do dia: o total e a refeição';
  n := n + 1; ASSERT NOT (r ->> 'pode_foto')::boolean, 'C2 abre na busca: a foto ainda não está ligada';
  n := n + 1; ASSERT toada.por_que(ana, 'gordura') ->> 'valor' = '40' AND (toada.por_que(ana, 'carboidrato') ->> 'proteina')::int = 140, 'PQ da gordura e do carboidrato';
  n := n + 1; ASSERT toada.mudar_meta(ana, 'gordura', 50) ->> 'motivo' = 'meta_invalida', 'carboidrato e gordura não têm "Mudar meta"';
  -- A meta escolhida de calorias muda as duas.
  PERFORM toada.mudar_meta(ana, 'calorias', 1600);
  n := n + 1; ASSERT (SELECT gordura = 44 AND carboidrato = 161 FROM toada.metas_dia WHERE pessoa_id = ana AND dia = hoje), 'a escolhida (1.600) muda a gordura (44) e o carboidrato (161)';
  PERFORM toada.mudar_meta(ana, 'calorias', NULL);

  -- Ver e mudar (C6): o arroz de 4 para 2 colheres; o feijão e o frango ficam como estavam.
  SELECT id INTO it FROM toada.itens_refeicao WHERE refeicao_id = ref1 AND ordem = 2;
  r := toada.mudar_refeicao(ana, jsonb_build_object('id', ref1, 'itens', jsonb_build_array(
         jsonb_build_object('alimento_id', arroz, 'medida', 'colher de sopa', 'quantidade', 2),
         jsonb_build_object('item_id', it),
         jsonb_build_object('alimento_id', frango, 'medida', 'filé', 'quantidade', 1))));
  n := n + 1; ASSERT (r -> 'refeicao' -> 'total' ->> 'kcal')::int = 329, 'mudar a quantidade: 329 kcal, veio ' || (r -> 'refeicao' -> 'total')::text;
  n := n + 1; ASSERT toada.mudar_refeicao(ana, jsonb_build_object('id', ref1, 'itens', '[]'::jsonb)) ->> 'motivo' = 'sem_itens', 'tirar tudo é "Apagar refeição"';
  SELECT id INTO it FROM toada.itens_refeicao WHERE refeicao_id = ref1 AND ordem = 2;   -- o mudar grava os itens de novo
  n := n + 1; ASSERT toada.mudar_refeicao(ana, jsonb_build_object('id', ref1, 'itens', jsonb_build_array(jsonb_build_object('item_id', it), jsonb_build_object('item_id', it))))
                     ->> 'motivo' = 'item_repetido', 'o mesmo item_id duas vezes: recusa';
  n := n + 1; ASSERT (SELECT count(*) FROM toada.itens_refeicao WHERE refeicao_id = ref1) = 3, 'a recusa não muda os itens';
  n := n + 1; ASSERT toada.ver_refeicao(lucas, ref1) ->> 'motivo' = 'refeicao_invalida', 'a refeição de outra pessoa não aparece';
  n := n + 1; ASSERT toada.mudar_refeicao(lucas, jsonb_build_object('id', ref1, 'tipo', 'jantar')) ->> 'motivo' = 'refeicao_invalida', 'nem muda';
  n := n + 1; ASSERT toada.ver_refeicao(ana, ref1) -> 'refeicao' ->> 'tipo' = 'almoco', 'ver a refeição';

  -- O leite integral sem energia na TACO: o total diz "incompleto", sem inventar.
  r := toada.registrar_refeicao(ana, jsonb_build_object('id_local', 'ana-ref-0003', 'tipo', 'cafe', 'itens', jsonb_build_array(
         jsonb_build_object('alimento_id', leite, 'medida', 'copo americano', 'quantidade', 1),
         jsonb_build_object('alimento_id', shoyu, 'medida', 'g', 'quantidade', 15))));
  ref2 := (r -> 'refeicao' ->> 'id')::uuid;
  n := n + 1; ASSERT (r -> 'refeicao' -> 'total' -> 'incompleto' ->> 'kcal')::boolean, 'leite sem energia na TACO: o total fica incompleto, veio ' || (r -> 'refeicao' -> 'total')::text;
  n := n + 1; ASSERT r -> 'refeicao' -> 'itens' -> 0 ->> 'medida' = 'copo americano' AND (r -> 'refeicao' -> 'itens' -> 1 ->> 'medida') = 'g',
                     'a medida caseira do leite e o shoyu em gramas';
  -- O sal do dia: só a lupa, pelo nome; nunca mg.
  x := toada.agua_do_dia(ana);
  n := n + 1; ASSERT x -> 'sal' -> 'lupa' -> 0 ->> 'nome' = 'Shoyu' AND (x -> 'sal' ->> 'sal_de_casa_fora')::boolean, 'o sal pela lupa, com o aviso do sal de casa, veio ' || (x -> 'sal')::text;

  -- Repetir (C2): grava direto, com a origem repetir; a lista de recentes não repete o mesmo prato.
  r := toada.registrar_refeicao(ana, jsonb_build_object('id_local', 'ana-ref-0004', 'repetir_de', ref1));
  n := n + 1; ASSERT r -> 'refeicao' ->> 'origem' = 'repetir' AND (r -> 'refeicao' -> 'total' ->> 'kcal')::int = 329, 'repetir copia os itens';
  n := n + 1; ASSERT jsonb_array_length(toada.refeicoes_recentes(ana) -> 'refeicoes') = 2, 'recentes: o prato repetido aparece uma vez';
  n := n + 1; ASSERT toada.registrar_refeicao(lucas, jsonb_build_object('id_local', 'lucas-ref-01', 'repetir_de', ref1)) ->> 'motivo' = 'refeicao_invalida', 'repetir a de outra pessoa: recusa';
  n := n + 1; ASSERT (toada.buscar_alimentos(ana, '') -> 'alimentos' -> 0 ->> 'vezes')::int >= 2, 'os frequentes: o que a pessoa mais registra';

  -- Apagar (C6) com "Desfazer": a cópia volta pela /refeicao.
  r := toada.apagar_refeicao(ana, (r -> 'refeicao' ->> 'id')::uuid);
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND jsonb_array_length(r -> 'desfazer' -> 'itens') = 3, 'apagar devolve a cópia';
  x := toada.registrar_refeicao(ana, (r -> 'desfazer') || jsonb_build_object('id_local', 'ana-ref-0005'));
  n := n + 1; ASSERT (x -> 'refeicao' -> 'total' ->> 'kcal')::int = 329, 'desfazer grava de novo, veio ' || x::text;
  n := n + 1; ASSERT r -> 'desfazer' -> 'descartados' = '[]'::jsonb, 'nada descartado quando os alimentos estão na base';
  -- O alimento que saiu da base (alimento_id vazio): o "Desfazer" diz qual item ficou de fora, pelo nome.
  UPDATE toada.itens_refeicao SET alimento_id = NULL WHERE refeicao_id = (x -> 'refeicao' ->> 'id')::uuid AND ordem = 3;
  r := toada.apagar_refeicao(ana, (x -> 'refeicao' ->> 'id')::uuid);
  n := n + 1; ASSERT jsonb_array_length(r -> 'desfazer' -> 'itens') = 2 AND jsonb_array_length(r -> 'desfazer' -> 'descartados') = 1
                     AND r -> 'desfazer' -> 'descartados' -> 0 ->> 'nome' LIKE 'Frango%', 'desfazer: o item sem alimento vem em descartados, veio ' || (r -> 'desfazer')::text;
  x := toada.registrar_refeicao(ana, (r -> 'desfazer') - 'descartados' || jsonb_build_object('id_local', 'ana-ref-0006'));
  n := n + 1; ASSERT (x ->> 'ok')::boolean AND jsonb_array_length(x -> 'refeicao' -> 'itens') = 2, 'desfazer grava os outros itens';
  PERFORM toada.apagar_refeicao(ana, (x -> 'refeicao' ->> 'id')::uuid);
  PERFORM toada.registrar_refeicao(ana, jsonb_build_object('id_local', 'ana-ref-0007', 'repetir_de', ref1));

  -- A hora sem fuso é a de Brasília, qualquer que seja o fuso da sessão.
  PERFORM set_config('timezone', 'UTC', true);
  q := toada.quando_valido(to_char((now() AT TIME ZONE 'America/Sao_Paulo') - interval '1 hour', 'YYYY-MM-DD"T"HH24:MI:SS'));
  n := n + 1; ASSERT abs(extract(epoch FROM (now() - interval '1 hour') - q)) < 2, 'sem fuso: a hora de Brasília, veio ' || coalesce(q::text, 'vazio');
  q := toada.quando_valido(to_char(now() AT TIME ZONE 'UTC' - interval '1 hour', 'YYYY-MM-DD"T"HH24:MI:SS') || 'Z');
  n := n + 1; ASSERT abs(extract(epoch FROM (now() - interval '1 hour') - q)) < 2, 'com fuso: vale o fuso do texto';
  PERFORM set_config('timezone', fuso, true);

  -- 14 a 17 (Lucas) e transtorno alimentar (Bia): nenhuma caloria, carboidrato nem gordura; a proteína aparece.
  r := toada.registrar_refeicao(lucas, jsonb_build_object('id_local', 'lucas-ref-02', 'itens', jsonb_build_array(
         jsonb_build_object('alimento_id', arroz, 'medida', 'colher de sopa', 'quantidade', 4))));
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND NOT (r -> 'refeicao' -> 'total' ? 'kcal') AND NOT (r -> 'refeicao' -> 'itens' -> 0 ? 'kcal')
                     AND NOT (r -> 'refeicao' -> 'total' ? 'faixa') AND (r -> 'refeicao' -> 'total' ? 'proteina'), '14 a 17: sem calorias, com a proteína, veio ' || r::text;
  r := toada.comida_do_dia(lucas);
  n := n + 1; ASSERT NOT (r -> 'metas' ? 'calorias') AND NOT (r -> 'metas' ? 'gordura') AND NOT (r -> 'metas' ? 'carboidrato') AND (r -> 'metas' ? 'refeicoes'),
                     '14 a 17: as metas sem calorias, gordura e carboidrato, veio ' || (r -> 'metas')::text;
  n := n + 1; ASSERT (SELECT carboidrato IS NULL AND gordura IS NULL FROM toada.metas_dia WHERE pessoa_id = lucas), '14 a 17: o carboidrato e a gordura nem são calculados';
  n := n + 1; ASSERT position('kcal' in toada.buscar_alimentos(lucas, 'arroz')::text) = 0, '14 a 17: a busca sem calorias';
  n := n + 1; ASSERT toada.por_que(lucas, 'carboidrato') ->> 'motivo' = 'sem_calorias_a_vista', '14 a 17: PQ recusa o carboidrato';
  -- O leite integral (a TACO marca * na energia e nos macros): de 14 a 17, nem o "incompleto" diz que as calorias existem.
  r := toada.registrar_refeicao(lucas, jsonb_build_object('id_local', 'lucas-ref-03', 'tipo', 'cafe', 'itens', jsonb_build_array(
         jsonb_build_object('alimento_id', leite, 'medida', 'copo americano', 'quantidade', 1))));
  n := n + 1; ASSERT (r -> 'refeicao' -> 'total' -> 'incompleto' ->> 'proteina')::boolean
                     AND NOT (r -> 'refeicao' -> 'total' -> 'incompleto' ?| ARRAY['kcal', 'carboidrato', 'gordura']),
                     '14 a 17: o incompleto da /refeicao sem kcal, carboidrato e gordura, veio ' || (r -> 'refeicao' -> 'total')::text;
  x := toada.ver_refeicao(lucas, (r -> 'refeicao' ->> 'id')::uuid);
  n := n + 1; ASSERT NOT (x -> 'refeicao' -> 'total' -> 'incompleto' ?| ARRAY['kcal', 'carboidrato', 'gordura']), '14 a 17: nem na /refeicao/ver';
  x := toada.comida_do_dia(lucas);
  n := n + 1; ASSERT (x -> 'total' -> 'incompleto' ? 'proteina') AND NOT (x -> 'total' -> 'incompleto' ?| ARRAY['kcal', 'carboidrato', 'gordura'])
                     AND position('"kcal"' in x::text) = 0, '14 a 17: nem na /comida, veio ' || (x -> 'total')::text;
  -- O /metas de 14 a 17 e com transtorno alimentar: o carboidrato e a gordura nem como chave; a conta sem macros.
  x := toada.metas_do_dia(lucas);
  n := n + 1; ASSERT (x ->> 'ok')::boolean AND NOT (x -> 'metas' ?| ARRAY['carboidrato', 'gordura']), '14 a 17: /metas sem as chaves, veio ' || (x -> 'metas')::text;
  n := n + 1; ASSERT NOT (SELECT conta ? 'macros' FROM toada.metas_dia WHERE pessoa_id = lucas AND dia = hoje), '14 a 17: a conta sem macros';
  x := toada.metas_do_dia(bia);
  n := n + 1; ASSERT NOT (x -> 'metas' ?| ARRAY['carboidrato', 'gordura']), 'transtorno alimentar: /metas sem as chaves';
  n := n + 1; ASSERT (toada.metas_do_dia(ana) -> 'metas' ?& ARRAY['carboidrato', 'gordura']), 'a Ana vê as duas';
  -- Os meus dados de 14 a 17: os itens sem kcal, carboidrato, gordura e sódio em mg; a proteína fica (Q-238).
  x := toada.meus_dados(lucas);
  n := n + 1; ASSERT NOT (x -> 'comida' -> 'refeicoes' -> 0 -> 'itens' -> 0 ?| ARRAY['kcal', 'carboidrato', 'gordura', 'sodio'])
                     AND (x -> 'comida' -> 'refeicoes' -> 0 -> 'itens' -> 0 ? 'proteina'), '14 a 17: meus dados sem calorias nos itens, veio ' || (x -> 'comida' -> 'refeicoes' -> 0 -> 'itens' -> 0)::text;
  n := n + 1; ASSERT NOT (x -> 'metas' -> 'dias' -> 0 ?| ARRAY['carboidrato', 'gordura']), '14 a 17: meus dados sem o carboidrato e a gordura nas metas';
  x := toada.meus_dados(ana);
  n := n + 1; ASSERT (x -> 'comida' -> 'refeicoes' -> 0 -> 'itens' -> 0 ? 'kcal') AND NOT (x -> 'comida' -> 'refeicoes' -> 0 -> 'itens' -> 0 ? 'sodio'),
                     'meus dados da Ana: com as calorias, nunca o sódio em mg';
  r := toada.comida_do_dia(bia);
  n := n + 1; ASSERT (r ->> 'sem_calorias_a_vista')::boolean AND NOT (r -> 'metas' ? 'calorias'), 'transtorno alimentar: sem calorias à vista';
  n := n + 1; ASSERT position('kcal' in toada.refeicoes_recentes(bia)::text) = 0, 'transtorno alimentar: os recentes sem calorias';

  -- Doença renal (Rui): sem meta de proteína nem de água; sem carboidrato (o resto não se conta sem a proteína); a gordura fica.
  r := toada.comida_do_dia(rui);
  n := n + 1; ASSERT NOT (r -> 'metas' ? 'proteina') AND NOT (r -> 'metas' ? 'carboidrato') AND (r -> 'metas' ? 'gordura'), 'doença renal: sem proteína e sem carboidrato, veio ' || (r -> 'metas')::text;
  x := toada.agua_do_dia(rui);
  n := n + 1; ASSERT x ->> 'sem_meta' = 'doenca_renal' AND x -> 'meta_l' = 'null'::jsonb, 'doença renal: a água sem meta, com o motivo';
  n := n + 1; ASSERT (toada.registrar_agua(rui, '{"id_local": "rui-agua-001", "ml": 200}') ->> 'ml')::int = 200, 'doença renal: a água se registra';

  -- A água (C7): o recipiente padrão (250 ml), o da pessoa, sem duplicar, mudar, apagar e desfazer.
  x := toada.registrar_agua(ana, '{"id_local": "ana-agua-001"}');
  n := n + 1; ASSERT (x ->> 'ml')::int = 250 AND (x ->> 'recipiente_ml')::int = 250 AND (x ->> 'meta_l')::numeric = 2.4, 'água: 250 ml padrão, meta 2,4 L, veio ' || x::text;
  x := toada.registrar_agua(ana, '{"id_local": "ana-agua-001"}');
  n := n + 1; ASSERT (x ->> 'ml')::int = 250, 'água: o mesmo id_local não duplica';
  n := n + 1; ASSERT toada.registrar_agua(ana, '{"id_local": "ana-agua-002", "ml": 5}') ->> 'motivo' = 'quantidade_invalida', 'água: menos de 10 ml, recusa';
  n := n + 1; ASSERT toada.registrar_agua(ana, '{"id_local": "ana-agua-002", "bebido_em": "ontem"}') ->> 'motivo' = 'hora_invalida', 'água: hora que não é hora, recusa';
  SELECT id INTO ag FROM toada.registros_agua WHERE pessoa_id = ana;
  x := toada.mudar_agua(ana, jsonb_build_object('id', ag, 'ml', 300));
  n := n + 1; ASSERT (x ->> 'ml')::int = 300, 'água: mudar o registro';
  n := n + 1; ASSERT toada.mudar_agua(lucas, jsonb_build_object('id', ag, 'ml', 300)) ->> 'motivo' = 'registro_invalido', 'água de outra pessoa: recusa';
  x := toada.apagar_agua(ana, ag);
  n := n + 1; ASSERT (x ->> 'ml')::int = 0 AND (x -> 'desfazer' ->> 'ml')::int = 300, 'água: apagar com a cópia do desfazer';
  n := n + 1; ASSERT (toada.comida_do_dia(ana) -> 'agua' ->> 'ml')::int = 0, 'a Comida mostra a água do dia';

  -- As preferências (V4): o recipiente vale no "+ água"; o que mudou vai para o histórico (parte comida).
  x := toada.salvar_preferencias_comida(ana, '{"restricoes": ["amendoim", " lactose ", "amendoim"], "escolhas_alimentares": ["vegetariano"], "recipiente_ml": 500}');
  n := n + 1; ASSERT x -> 'restricoes' = '["amendoim", "lactose"]'::jsonb AND (x ->> 'recipiente_ml')::int = 500, 'preferências: sem repetir, sem espaço; veio ' || x::text;
  n := n + 1; ASSERT toada.salvar_preferencias_comida(ana, '{"escolhas_alimentares": ["carnivoro"]}') ->> 'motivo' = 'escolhas_invalidas', 'escolha fora da lista: recusa';
  n := n + 1; ASSERT toada.salvar_preferencias_comida(ana, '{"recipiente_ml": 20}') ->> 'motivo' = 'recipiente_invalido', 'recipiente pequeno demais: recusa';
  PERFORM toada.salvar_preferencias_comida(ana, '{"nao_gosta": ["jiló"]}');
  n := n + 1; ASSERT (SELECT count(*) FROM toada.historico_perfil WHERE pessoa_id = ana AND parte = 'comida' AND origem = 'correcao') = 1, 'a mudança no histórico (parte comida)';
  n := n + 1; ASSERT (SELECT restricoes = ARRAY['amendoim', 'lactose'] FROM toada.preferencias_comida WHERE pessoa_id = ana), 'a parte que não veio fica';
  x := toada.registrar_agua(ana, '{"id_local": "ana-agua-003"}');
  n := n + 1; ASSERT (x ->> 'ml')::int = 500, 'o "+ água" usa o recipiente da pessoa';
  n := n + 1; ASSERT toada.salvar_preferencias_comida(caio, '{"restricoes": ["amendoim"]}') ->> 'motivo' = 'sem_conta', 'à espera do responsável: não grava preferências';

  -- Os meus dados levam a comida; o apagar da comida leva tudo dela e o histórico da parte.
  x := toada.meus_dados(ana) -> 'comida';
  n := n + 1; ASSERT jsonb_array_length(x -> 'refeicoes') = 3 AND jsonb_array_length(x -> 'agua') = 1 AND x -> 'preferencias' ->> 'recipiente_ml' = '500',
                     'meus dados: as refeições, a água e as preferências, veio ' || x::text;
  n := n + 1; ASSERT (toada.meus_dados(ana) -> 'metas' -> 'dias' -> 0 ? 'carboidrato'), 'meus dados: o carboidrato e a gordura nas metas';
  PERFORM toada.apagar_perfil(ana, 'comida');
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.refeicoes WHERE pessoa_id = ana) AND NOT EXISTS (SELECT 1 FROM toada.itens_refeicao WHERE pessoa_id = ana)
                     AND NOT EXISTS (SELECT 1 FROM toada.registros_agua WHERE pessoa_id = ana) AND NOT EXISTS (SELECT 1 FROM toada.preferencias_comida WHERE pessoa_id = ana),
                     'apagar a comida: refeições, itens, água e preferências';
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.historico_perfil WHERE pessoa_id = ana AND parte = 'comida'), 'apagar a comida: o histórico da parte sai';
  n := n + 1; ASSERT EXISTS (SELECT 1 FROM toada.corpo WHERE pessoa_id = ana), 'apagar a comida: o corpo fica';
  -- A conta excluída leva a comida em cascata.
  DELETE FROM toada.pessoas WHERE id = lucas;
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.refeicoes WHERE pessoa_id = lucas), 'a conta sai com a comida';

  -- O teto do dia: 50 refeições e 100 registros de água (Rui).
  INSERT INTO toada.refeicoes (pessoa_id, id_local, dia, comida_em, tipo, origem)
  SELECT rui, 'rui-teto-' || lpad(g::text, 3, '0'), hoje, now() - interval '1 minute', 'outra', 'busca' FROM generate_series(1, 50) g;
  n := n + 1; ASSERT toada.registrar_refeicao(rui, jsonb_build_object('id_local', 'rui-ref-0051', 'itens', jsonb_build_array(
                       jsonb_build_object('alimento_id', arroz, 'medida', 'g', 'quantidade', 100)))) ->> 'motivo' = 'limite_dia', 'a 51ª refeição do dia: limite_dia';
  n := n + 1; ASSERT (toada.registrar_refeicao(rui, jsonb_build_object('id_local', 'rui-teto-001', 'itens', jsonb_build_array(
                       jsonb_build_object('alimento_id', arroz, 'medida', 'g', 'quantidade', 100)))) ->> 'repetido')::boolean, 'o id_local já gravado passa (a fila não trava)';
  INSERT INTO toada.registros_agua (pessoa_id, id_local, dia, bebido_em, ml)
  SELECT rui, 'rui-agua-t' || lpad(g::text, 3, '0'), hoje, now() - interval '1 minute', 100 FROM generate_series(1, 99) g;
  n := n + 1; ASSERT toada.registrar_agua(rui, '{"id_local": "rui-agua-101"}') ->> 'motivo' = 'limite_dia', 'o 101º registro de água do dia: limite_dia';
  n := n + 1; ASSERT (toada.registrar_agua(rui, '{"id_local": "rui-agua-001", "ml": 200}') ->> 'motivo') IS NULL, 'o mesmo id_local passa';

  -- A limpeza: o código sem produto sai 7 dias depois da última leitura.
  INSERT INTO toada.codigos_sem_produto (codigo_barras, primeiro_em, ultimo_em) VALUES ('7890000000001', now() - interval '20 days', now() - interval '8 days'),
                                                                                    ('7890000000002', now() - interval '2 days', now() - interval '1 day');
  x := toada.limpeza_diaria();
  n := n + 1; ASSERT (x -> 'apagados' ->> 'codigos_sem_produto')::int = 1 AND EXISTS (SELECT 1 FROM toada.codigos_sem_produto WHERE codigo_barras = '7890000000002'),
                     'limpeza: só o código velho sai, veio ' || x::text;

  RAISE NOTICE 'ok: % conferências da comida e da água', n;
END $$;

ALTER TABLE toada.pessoas ENABLE TRIGGER pessoa_aceita;
