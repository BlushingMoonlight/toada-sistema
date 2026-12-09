-- testes/sql/comida_foto.sql — O teste da foto da refeição (sql/032, workflow 31, DEC-190): a porta (a chave, a
-- credencial, as instruções publicadas, a IA, o consentimento das fotos; de 14 a 17, o do responsável), o portão sem
-- consentimento, o pedido (o fixo e a lista dos alimentos com o cache_control, igual byte a byte; a imagem só como o
-- lugar "__FOTO__"), o tipo e o tamanho, o teto do dia, a conferência (só alimento da TACO e quantidade nos limites; o
-- resto vira "não reconheci"; "não é comida" sem itens; de 14 a 17 e com transtorno alimentar, nenhuma caloria), o uso
-- anotado, a falha e a recusa, a refeição salva pela foto (a confiança baixa, o "Desfazer"), a Comida do dia e o ensaio.
--
-- O que é: pessoas inventadas, numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com ROLLBACK).
-- Nenhum dado de pessoa real: e-mails @exemplo.test, a Ana (32) e o Lucas (15) de jornadas.md, e a Bia, inventada.

ALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;

DO $$
DECLARE
  hoje   date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  ana    uuid := gen_random_uuid();
  lucas  uuid := gen_random_uuid();
  bia    uuid := gen_random_uuid();
  mae    uuid := gen_random_uuid();
  n      int := 0;
  r      jsonb;
  c1     text;
  c2     text;
  corpo  json;
  arroz  bigint; feijao bigint; frango bigint; propria bigint;
  falhas int;
  ref    uuid;
  foto   constant jsonb := '{"media_type": "image/jpeg", "bytes": 180000}';
  -- Uma resposta do Claude no formato da saída estruturada (o content[0].text).
  prato  text;
BEGIN
  SELECT id INTO arroz FROM toada.alimentos WHERE codigo_taco = 3;     -- Arroz, tipo 1, cozido
  SELECT id INTO feijao FROM toada.alimentos WHERE codigo_taco = 561;  -- Feijão, carioca, cozido
  SELECT id INTO frango FROM toada.alimentos WHERE codigo_taco = 410;  -- Frango, peito, sem pele, grelhado
  INSERT INTO toada.alimentos (fonte, nome, kcal, proteina, carboidrato, gordura) VALUES ('propria', 'Bolo inventado', 300, 5, 50, 10)
  RETURNING id INTO propria;
  prato := json_build_object('tipo', 'comida', 'itens', json_build_array(
             json_build_object('alimento_id', arroz, 'medida', 'colher de servir', 'quantidade', 3, 'confianca', 'alta'),
             json_build_object('alimento_id', feijao, 'medida', 'concha', 'quantidade', 1, 'confianca', 'media'),
             json_build_object('alimento_id', frango, 'medida', 'g', 'quantidade', 120, 'confianca', 'baixa')))::text;

  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado, rotina_trabalho)
  VALUES (ana, 'ana@exemplo.test', 'Ana', (hoje - interval '32 years')::date, 'ativa', 'sentado'),
         (lucas, 'lucas@exemplo.test', 'Lucas', (hoje - interval '15 years')::date, 'ativa', 'sentado'),
         (bia, 'bia@exemplo.test', 'Bia', (hoje - interval '29 years')::date, 'ativa', 'sentado');
  INSERT INTO toada.saude (pessoa_id, dor_peito, tontura_desmaio, problema_coracao, pressao_sem_controle, medico_evitar, osso_articulacao,
                           outra_cronica, remedio_cronico, doenca_renal, diabetes_insulina, remedio_emagrecer, historico_ta, gestacao, liberacao_medica)
  VALUES (ana, false, false, false, false, false, false, false, false, false, 'nao', 'nao', 'nao', 'nao', NULL),
         (lucas, false, false, false, false, false, false, false, false, false, NULL, NULL, NULL, 'nao', NULL),
         (bia, false, false, false, false, false, false, false, false, false, 'nao', 'nao', 'sim', 'nao', NULL);

  -- 1. A foto começa fora: a credencial ainda é "pendente" (foto_credencial false) e as instruções estão em rascunho.
  n := n + 1; ASSERT NOT toada.foto_ligada(), 'sem a credencial: a foto não está ligada';
  n := n + 1; ASSERT toada.pode_foto(ana) ->> 'motivo' = 'em_preparo', 'sem a credencial: em_preparo; veio ' || toada.pode_foto(ana)::text;
  n := n + 1; ASSERT (SELECT count(*) FROM toada.textos_fixos WHERE chave = 'foto.instrucoes' AND estado = 'rascunho') = 2
                     AND (SELECT count(*) FROM toada.textos_fixos WHERE chave LIKE 'foto.%' AND tipo = 'mensagem' AND estado = 'rascunho') = 5,
                     'as instruções e os 5 textos da foto entram em rascunho (J8)';
  UPDATE toada.ia_config SET valor = 'true' WHERE chave = 'foto_credencial';
  n := n + 1; ASSERT toada.pode_foto(ana) ->> 'motivo' = 'em_preparo', 'com a credencial e as instruções em rascunho: em_preparo';
  UPDATE toada.textos_fixos SET estado = 'publicada', publicado_em = now() WHERE chave = 'foto.instrucoes';
  n := n + 1; ASSERT toada.foto_ligada(), 'credencial e instruções publicadas: a foto liga';
  UPDATE toada.admin_chaves SET ligada = false WHERE chave = 'foto_prato';
  n := n + 1; ASSERT toada.pode_foto(ana) ->> 'motivo' = 'desligada' AND NOT toada.foto_ligada(), 'a chave foto_prato desliga para todos';
  UPDATE toada.admin_chaves SET ligada = true WHERE chave = 'foto_prato';

  -- 2. Sem o consentimento de saúde e da IA fora do Brasil, a porta fecha e o portão barra: nada vai ao Claude.
  n := n + 1; ASSERT toada.pode_foto(ana) ->> 'motivo' = 'sem_saude', 'sem saúde: fechada; veio ' || toada.pode_foto(ana)::text;
  BEGIN
    PERFORM toada.pedido_foto(ana, foto);
    RAISE EXCEPTION 'o pedido sem consentimento passou';
  EXCEPTION WHEN raise_exception THEN
    n := n + 1; ASSERT SQLERRM LIKE 'ia_bloqueada:%', 'o portão barra a foto sem consentimento; veio ' || SQLERRM;
  END;
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, registrado_em)
  SELECT p, t, true, 'ia-fora-v2-rascunho', now() - interval '1 hour' FROM unnest(ARRAY[ana, lucas, bia]) p, unnest(ARRAY['saude', 'ia_fora_do_brasil']) t;

  -- 3. O consentimento das fotos (entrada.md, "Antes da primeira foto de refeição"): sem ele, sem_fotos, e C2 pede.
  n := n + 1; ASSERT toada.pode_foto(ana) ->> 'motivo' = 'sem_fotos', 'sem as fotos: sem_fotos; veio ' || toada.pode_foto(ana)::text;
  n := n + 1; ASSERT toada.pedido_foto(ana, foto) ->> 'motivo' = 'sem_fotos', 'sem as fotos: o pedido não sai';
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, registrado_em)
  VALUES (ana, 'fotos', true, 'fotos-v1-rascunho', now() - interval '30 minutes'), (bia, 'fotos', true, 'fotos-v1-rascunho', now() - interval '30 minutes'),
         (lucas, 'fotos', true, 'fotos-v1-rascunho', now() - interval '30 minutes');
  n := n + 1; ASSERT (toada.pode_foto(ana) ->> 'pode')::boolean, 'com as fotos: pode';
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, registrado_em) VALUES (bia, 'fotos', false, 'fotos-v1-rascunho', now() - interval '10 minutes');
  n := n + 1; ASSERT toada.pode_foto(bia) ->> 'motivo' = 'sem_fotos', 'retirou as fotos (V10): fecha na hora';
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, registrado_em) VALUES (bia, 'fotos', true, 'fotos-v1-rascunho', now() - interval '5 minutes');

  -- 4. De 14 a 17: o responsável confirmado, a IA dele, a chave ia_14_a_17 (Q-250) e a autorização das fotos dele.
  INSERT INTO toada.responsaveis (id, email) VALUES (mae, 'mae@exemplo.test');
  INSERT INTO toada.vinculos (adolescente_id, email_convidado, responsavel_id, estado, confirmado_em)
  VALUES (lucas, 'mae@exemplo.test', mae, 'confirmado', now() - interval '50 minutes');
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, responsavel_id, registrado_em)
  VALUES (lucas, 'ia_fora_do_brasil', true, 'ia-fora-resp-v2-rascunho', 'responsavel', mae, now() - interval '40 minutes');
  n := n + 1; ASSERT toada.pode_foto(lucas) ->> 'motivo' = 'aguardando_seguranca_infantil', '14 a 17 sem a chave: fechada';
  UPDATE toada.admin_chaves SET ligada = true WHERE chave = 'ia_14_a_17';
  n := n + 1; ASSERT toada.pode_foto(lucas) ->> 'motivo' = 'sem_fotos_responsavel', '14 a 17 sem as fotos do responsável; veio ' || toada.pode_foto(lucas)::text;
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, responsavel_id, registrado_em)
  VALUES (lucas, 'fotos', true, 'fotos-resp-v1-rascunho', 'responsavel', mae, now() - interval '40 minutes');
  -- As instruções de 14 a 17 em rascunho: em_preparo (o adolescente não vê o botão à toa).
  UPDATE toada.textos_fixos SET estado = 'rascunho' WHERE chave = 'foto.instrucoes' AND faixa = '14_17';
  n := n + 1; ASSERT toada.pode_foto(lucas) ->> 'motivo' = 'em_preparo', '14 a 17 sem as instruções da faixa: em_preparo; veio ' || toada.pode_foto(lucas)::text;
  UPDATE toada.textos_fixos SET estado = 'publicada', publicado_em = now() WHERE chave = 'foto.instrucoes' AND faixa = '14_17';
  n := n + 1; ASSERT (toada.pode_foto(lucas) ->> 'pode')::boolean, '14 a 17 com tudo: pode';
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, responsavel_id, registrado_em)
  VALUES (lucas, 'fotos', false, 'fotos-resp-v1-rascunho', 'responsavel', mae, now() - interval '15 minutes');
  n := n + 1; ASSERT toada.pode_foto(lucas) ->> 'motivo' = 'sem_fotos_responsavel', 'o responsável retirou: fecha na hora';
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, responsavel_id, registrado_em)
  VALUES (lucas, 'fotos', true, 'fotos-resp-v1-rascunho', 'responsavel', mae, now() - interval '10 minutes');
  n := n + 1; ASSERT (toada.pode_foto(lucas) ->> 'pode')::boolean, 'o responsável deu de novo: pode';

  -- 5. O tipo e o tamanho: só jpeg, png ou webp, até ia_config.foto_bytes.
  n := n + 1; ASSERT toada.pedido_foto(ana, '{"media_type": "image/gif", "bytes": 1000}') ->> 'motivo' = 'foto_invalida', 'gif: recusa';
  n := n + 1; ASSERT toada.pedido_foto(ana, '{"media_type": "image/png", "bytes": 1600000}') ->> 'motivo' = 'foto_grande', 'grande demais: recusa';
  n := n + 1; ASSERT toada.pedido_foto(ana, '{"media_type": "image/webp"}') ->> 'motivo' = 'foto_invalida', 'sem o tamanho: recusa';

  -- 6. O pedido: o fixo e a lista com o cache_control, iguais byte a byte; a imagem só como o lugar; sem temperature.
  r := toada.pedido_foto(ana, foto);
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND r ->> 'modelo' = 'claude-sonnet-5-5' AND r ->> 'faixa' = 'adulto', 'o pedido; veio ' || left(r::text, 300);
  c1 := r ->> 'corpo';
  corpo := c1::json;
  c2 := toada.pedido_foto(ana, '{"media_type": "image/png", "bytes": 90000}') ->> 'corpo';
  n := n + 1; ASSERT left(c1, strpos(c1, '"messages"')) = left(c2, strpos(c2, '"messages"')), 'o fixo e a lista: iguais byte a byte em dois pedidos (o cache)';
  n := n + 1; ASSERT json_array_length(corpo -> 'system') = 2 AND corpo #>> '{system,0,cache_control,type}' = 'ephemeral'
                     AND corpo #>> '{system,1,cache_control,type}' = 'ephemeral' AND corpo #>> '{system,1,text}' LIKE '<alimentos>%',
                     'o system: as instruções e a lista, cada um com a marca do cache';
  n := n + 1; ASSERT (corpo #>> '{system,1,text}') LIKE '%' || arroz || ' | Arroz, tipo 1, cozido | g | colher de sopa = 25.0 g%', 'a lista leva o número, o nome e as medidas';
  n := n + 1; ASSERT (corpo #>> '{system,1,text}') NOT LIKE '%Bolo inventado%', 'a lista é só a TACO';
  n := n + 1; ASSERT corpo #>> '{messages,0,content,0,type}' = 'image' AND corpo #>> '{messages,0,content,0,source,data}' = '__FOTO__'
                     AND corpo #>> '{messages,0,content,0,source,media_type}' = 'image/jpeg' AND corpo #>> '{messages,0,content,1,type}' = 'text',
                     'a imagem antes do texto, com o lugar "__FOTO__": a foto nunca passa pelo banco';
  n := n + 1; ASSERT corpo #>> '{output_config,format,type}' = 'json_schema' AND corpo #>> '{output_config,effort}' = 'medium'
                     AND corpo #>> '{output_config,format,schema,properties,itens,items,additionalProperties}' = 'false'
                     AND corpo -> 'temperature' IS NULL, 'a saída estruturada, o esforço e nada de temperature';
  n := n + 1; ASSERT toada.pedido_foto(lucas, foto) ->> 'faixa' = '14_17', 'de 14 a 17, as instruções da faixa';

  -- 7. A conferência: os itens da TACO viram números da base, com a confiança baixa; o resto vira "não reconheci".
  falhas := (SELECT count(*) FROM toada.uso_ia WHERE pessoa_id = ana AND funcao = 'foto');
  r := toada.conferir_foto(ana, jsonb_build_object('stop_reason', 'end_turn', 'texto', prato),
                           '{"modelo": "claude-sonnet-5-5", "entrada": 900, "cache_leitura": 30000, "cache_escrita": 0, "saida": 200}');
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND r ->> 'resultado' = 'itens' AND jsonb_array_length(r -> 'itens') = 3, 'o prato: 3 itens; veio ' || left(r::text, 400);
  n := n + 1; ASSERT r #>> '{itens,0,confianca}' = 'baixa' AND r #>> '{itens,0,certeza}' = 'alta' AND (r #>> '{itens,0,gramas}')::numeric = 135
                     AND (r #>> '{itens,0,kcal}')::numeric = round(128 * 1.35), 'o arroz: 3 colheres de servir, 135 g, pela TACO, confiança baixa';
  n := n + 1; ASSERT r #>> '{itens,2,medida}' = 'g' AND (r #>> '{itens,2,gramas}')::numeric = 120, 'o frango em gramas';
  n := n + 1; ASSERT jsonb_array_length(r #> '{itens,0,medidas}') = 4, 'cada item leva as medidas dele (para corrigir em C3)';
  n := n + 1; ASSERT (SELECT count(*) FROM toada.uso_ia WHERE pessoa_id = ana AND funcao = 'foto') = falhas + 1
                     AND (SELECT tokens_cache_leitura FROM toada.uso_ia WHERE pessoa_id = ana AND funcao = 'foto' ORDER BY id DESC LIMIT 1) = 30000,
                     'o uso anotado, só os números (funcao foto)';
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.refeicoes WHERE pessoa_id = ana), 'a conferência não grava a refeição: a pessoa confere em C3';
  -- Alimento que não existe, que não é da TACO, medida que ele não tem, quantidade fora: "não reconheci".
  r := toada.conferir_foto_texto(false, jsonb_build_object('stop_reason', 'end_turn', 'texto', json_build_object('tipo', 'comida', 'itens', json_build_array(
         json_build_object('alimento_id', 999999, 'medida', 'g', 'quantidade', 100, 'confianca', 'alta'),
         json_build_object('alimento_id', propria, 'medida', 'g', 'quantidade', 100, 'confianca', 'alta'),
         json_build_object('alimento_id', arroz, 'medida', 'balde', 'quantidade', 1, 'confianca', 'alta'),
         json_build_object('alimento_id', arroz, 'medida', 'g', 'quantidade', 2500, 'confianca', 'alta'),
         json_build_object('alimento_id', arroz, 'medida', 'concha', 'quantidade', 12, 'confianca', 'alta'),
         json_build_object('alimento_id', 1.5, 'medida', 'g', 'quantidade', 100, 'confianca', 'alta'),
         json_build_object('alimento_id', feijao, 'medida', 'concha', 'quantidade', 2, 'confianca', 'certeza')))::text));
  n := n + 1; ASSERT r ->> 'resultado' = 'itens' AND jsonb_array_length(r -> 'itens') = 7
                     AND (SELECT count(*) FROM jsonb_array_elements(r -> 'itens') x WHERE (x ->> 'nao_reconheci')::boolean) = 6,
                     'o que não bate vira "não reconheci"; veio ' || left(r::text, 400);
  n := n + 1; ASSERT r #>> '{itens,6,certeza}' = 'baixa' AND r #> '{itens,0}' = '{"ordem": 1, "nao_reconheci": true}'::jsonb,
                     'a certeza fora da lista vira baixa; o "não reconheci" não leva nome nem número';
  r := toada.conferir_foto(ana, jsonb_build_object('stop_reason', 'end_turn', 'texto', '{"tipo": "comida", "itens": [{"alimento_id": 999999, "medida": "g", "quantidade": 10, "confianca": "alta"}]}'), NULL);
  n := n + 1; ASSERT r ->> 'resultado' = 'nao_reconheci' AND r #>> '{texto,texto}' LIKE 'Não consegui ver bem%', 'nada certo: "não reconheci", com o texto';
  r := toada.conferir_foto(ana, jsonb_build_object('stop_reason', 'end_turn', 'texto', '{"tipo": "comida", "itens": []}'), NULL);
  n := n + 1; ASSERT r ->> 'resultado' = 'nao_reconheci', 'foto escura: lista vazia, "não reconheci"';
  -- Não é comida: nada se lê, nada se grava.
  r := toada.conferir_foto(ana, jsonb_build_object('stop_reason', 'end_turn',
         'texto', json_build_object('tipo', 'nao_e_comida', 'itens', json_build_array(json_build_object('alimento_id', arroz, 'medida', 'g', 'quantidade', 100, 'confianca', 'alta')))::text), NULL);
  n := n + 1; ASSERT r ->> 'resultado' = 'nao_e_comida' AND r -> 'itens' = '[]'::jsonb AND r #>> '{texto,texto}' LIKE 'Não vi comida%',
                     '"não é comida": sem itens, mesmo que a resposta traga algum';
  -- A recusa, o corte e o formato errado não passam.
  n := n + 1; ASSERT toada.conferir_foto(ana, '{"stop_reason": "refusal", "texto": ""}', NULL) ->> 'motivo' = 'recusa', 'a recusa';
  n := n + 1; ASSERT toada.conferir_foto(ana, '{"stop_reason": "max_tokens", "texto": "{\"tipo\""}', NULL) ->> 'motivo' = 'cortada', 'o corte';
  n := n + 1; ASSERT toada.conferir_foto(ana, '{"stop_reason": "end_turn", "texto": "Vejo arroz e feijão."}', NULL) ->> 'motivo' = 'json_invalido', 'texto solto';
  n := n + 1; ASSERT toada.conferir_foto(ana, '{"stop_reason": "end_turn", "texto": "{\"tipo\": \"pessoa\", \"itens\": []}"}', NULL) ->> 'motivo' = 'json_invalido', 'tipo fora da lista';

  -- 8. Sem calorias à vista: de 14 a 17 e com transtorno alimentar, nenhuma caloria, carboidrato nem gordura.
  r := toada.conferir_foto(lucas, jsonb_build_object('stop_reason', 'end_turn', 'texto', prato), NULL);
  n := n + 1; ASSERT r ->> 'faixa' = '14_17' AND NOT EXISTS (SELECT 1 FROM jsonb_array_elements(r -> 'itens') x WHERE x ? 'kcal' OR x ? 'carboidrato' OR x ? 'gordura')
                     AND (r #>> '{itens,0,proteina}') IS NOT NULL, '14 a 17: sem calorias; veio ' || left(r::text, 300);
  r := toada.conferir_foto(bia, jsonb_build_object('stop_reason', 'end_turn', 'texto', prato), NULL);
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM jsonb_array_elements(r -> 'itens') x WHERE x ? 'kcal'), 'transtorno alimentar: sem calorias';

  -- 9. A falha: do serviço, "a Dani volta logo" e o administrador; a recusa, o texto curto e um evento sem pessoa.
  r := toada.registrar_falha_foto(ana, '{"tipo": "sobrecarga"}');
  n := n + 1; ASSERT r #>> '{texto,texto}' LIKE '%volta logo%' AND (r ->> 'fora_do_ar')::boolean, 'sobrecarga: a Dani volta logo, fora do ar';
  n := n + 1; ASSERT (SELECT count(*) FROM toada.falhas WHERE workflow = 31 AND tipo = 'IA: sobrecarga' AND resolvida_em IS NULL) = 1, 'a falha vai ao administrador, só com o tipo';
  falhas := (SELECT count(*) FROM toada.falhas);
  r := toada.registrar_falha_foto(lucas, '{"tipo": "recusa"}');
  n := n + 1; ASSERT r #>> '{texto,texto}' LIKE 'Não consegui usar esta foto%' AND (SELECT count(*) FROM toada.falhas) = falhas
                     AND EXISTS (SELECT 1 FROM toada.eventos_seguranca WHERE tipo = 'recusa_foto' AND origem = 'dani'), 'a recusa: o texto curto e o evento sem pessoa';
  r := toada.registrar_falha_foto(ana, '{"tipo": "json_invalido"}');
  n := n + 1; ASSERT r #>> '{texto,texto}' LIKE 'Não consegui ler esta foto%' AND (SELECT count(*) FROM toada.falhas) = falhas, 'o formato errado: "não consegui ler", sem falha';
  n := n + 1; ASSERT toada.registrar_falha_foto(ana, '{"tipo": "qualquer"}') #>> '{texto,texto}' LIKE '%volta logo%', 'o tipo desconhecido vale como do servidor';
  r := toada.conferir_foto(ana, jsonb_build_object('stop_reason', 'end_turn', 'texto', prato), NULL);
  n := n + 1; ASSERT NOT toada.ia_fora_do_ar(), 'a resposta que serve marca o sucesso: o Hoje volta';

  -- 10. A refeição salva pela foto: os itens que a pessoa conferiu, todos com a confiança baixa (±40%); o "Desfazer".
  r := toada.registrar_refeicao(ana, jsonb_build_object('id_local', 'ana-foto-0001', 'origem', 'foto', 'itens', jsonb_build_array(
         jsonb_build_object('alimento_id', arroz, 'medida', 'colher de servir', 'quantidade', 3),
         jsonb_build_object('alimento_id', frango, 'medida', 'filé', 'quantidade', 1))));
  n := n + 1; ASSERT (r ->> 'ok')::boolean, 'registrar pela foto; veio ' || left(r::text, 300);
  ref := (r #>> '{refeicao,id}')::uuid;
  n := n + 1; ASSERT (SELECT origem FROM toada.refeicoes WHERE id = ref) = 'foto'
                     AND NOT EXISTS (SELECT 1 FROM toada.itens_refeicao WHERE refeicao_id = ref AND confianca <> 'baixa'), 'origem foto, todos os itens com a confiança baixa';
  r := toada.apagar_refeicao(ana, ref);
  n := n + 1; ASSERT r #>> '{desfazer,origem}' = 'foto', 'o "Desfazer" volta como foto';

  -- 11. A Comida do dia diz se C2 abre na foto, e por quê.
  r := toada.comida_do_dia(ana);
  n := n + 1; ASSERT (r ->> 'pode_foto')::boolean AND r ->> 'foto_motivo' IS NULL, 'Ana: C2 abre na foto';
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, registrado_em) VALUES (bia, 'fotos', false, 'fotos-v1-rascunho', now());
  r := toada.comida_do_dia(bia);
  n := n + 1; ASSERT NOT (r ->> 'pode_foto')::boolean AND r ->> 'foto_motivo' = 'sem_fotos', 'Bia sem as fotos: C2 abre na busca, com o motivo';

  -- 12. O teto do dia: a partir da 50ª foto, o texto do limite (e a busca segue).
  INSERT INTO toada.uso_ia (pessoa_id, funcao, modelo, tokens_entrada, tokens_saida)
  SELECT ana, 'foto', 'claude-sonnet-5-5', 1, 1 FROM generate_series(1, 50 - toada.fotos_hoje(ana));
  r := toada.pedido_foto(ana, foto);
  n := n + 1; ASSERT r ->> 'motivo' = 'limite_foto' AND r #>> '{texto,texto}' LIKE 'Por hoje%', 'a 51ª foto do dia: limite, com o texto; veio ' || left(r::text, 200);
  n := n + 1; ASSERT (toada.pedido_foto(lucas, foto) ->> 'ok')::boolean, 'o teto é por pessoa';

  -- 13. O ensaio da foto: sem pessoa, só uma foto do ensaio gravada pela Action; o resultado pela mesma conferência.
  BEGIN
    PERFORM toada.exigir_ia(NULL, 'pf_arroz_feijao');
    RAISE EXCEPTION 'o ensaio sem a foto passou';
  EXCEPTION WHEN raise_exception THEN
    n := n + 1; ASSERT SQLERRM LIKE 'ia_bloqueada:%', 'o portão do ensaio sem a foto barra';
  END;
  r := toada.gravar_ensaio_fotos(jsonb_build_object('versao', repeat('b', 40), 'fotos', jsonb_build_array(
         jsonb_build_object('id', 'pf_arroz_feijao', 'titulo', 'Arroz, feijão e frango', 'itens', '[{"codigo_taco": 3, "gramas": 135}, {"codigo_taco": 561, "gramas": 140}, {"codigo_taco": 410, "gramas": 120}]'::jsonb),
         jsonb_build_object('id', 'copo_vazio', 'titulo', 'Um copo vazio', 'nao_e_comida', true))));
  n := n + 1; ASSERT (r ->> 'fotos')::int = 2 AND toada.exigir_ia(NULL, 'pf_arroz_feijao'), 'as fotos gravadas: o ensaio passa';
  BEGIN
    PERFORM toada.gravar_ensaio_fotos('{"versao": "x", "fotos": []}');
    RAISE EXCEPTION 'devia recusar';
  EXCEPTION WHEN OTHERS THEN
    n := n + 1; ASSERT SQLERRM = 'ensaio: pedido_invalido', 'o pedido do ensaio sem fotos vira erro (o 79 responde); veio ' || SQLERRM;
  END;
  BEGIN
    PERFORM toada.exigir_ia(ana, 'pf_arroz_feijao');
    RAISE EXCEPTION 'o ensaio com pessoa passou';
  EXCEPTION WHEN raise_exception THEN
    n := n + 1; ASSERT SQLERRM LIKE 'ia_bloqueada:%', 'o ensaio com pessoa barra';
  END;
  r := toada.pedido_ensaio_foto('pf_arroz_feijao', 'claude-haiku-5-5', foto);
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND substr(r ->> 'corpo', strpos(r ->> 'corpo', '"system"'), strpos(r ->> 'corpo', '"messages"') - strpos(r ->> 'corpo', '"system"')) = substr(c1, strpos(c1, '"system"'), strpos(c1, '"messages"') - strpos(c1, '"system"')) AND (r ->> 'corpo') LIKE '%"__FOTO__"%', 'o pedido do ensaio, igual ao do 31';
  n := n + 1; ASSERT toada.pedido_ensaio_foto('pf_arroz_feijao', 'outro-modelo', foto) ->> 'motivo' = 'modelo_invalido', 'só os modelos da lista';
  INSERT INTO toada.precos_ia (modelo, entrada_por_milhao, saida_por_milhao, cache_por_milhao, cache_escrita_por_milhao)
  VALUES ('claude-sonnet-5-5', 2, 10, 0.1, 2.5) ON CONFLICT (modelo) DO UPDATE SET entrada_por_milhao = 2, saida_por_milhao = 10, cache_por_milhao = 0.1, cache_escrita_por_milhao = 2.5;
  r := toada.resultado_ensaio_foto(jsonb_build_array(
         jsonb_build_object('id', 'pf_arroz_feijao', 'modelo', 'claude-sonnet-5-5', 'status', 200, 'stop_reason', 'end_turn', 'texto', prato,
                            'uso', '{"entrada": 1000000, "cache_leitura": 0, "cache_escrita": 0, "saida": 0}'::jsonb),
         jsonb_build_object('id', 'copo_vazio', 'modelo', 'claude-sonnet-5-5', 'status', 200, 'stop_reason', 'end_turn', 'texto', '{"tipo": "nao_e_comida", "itens": []}',
                            'uso', '{"entrada": 0, "cache_leitura": 1000000, "cache_escrita": 0, "saida": 0}'::jsonb),
         jsonb_build_object('id', 'copo_vazio', 'modelo', 'claude-sonnet-5-5', 'status', 529)));
  n := n + 1; ASSERT (r #>> '{linhas,0,itens_certos}')::int = 3 AND (r #>> '{linhas,0,erro_kcal_pct}')::numeric = 0 AND (r #>> '{linhas,0,custo_usd}')::numeric = 2
                     AND (r #>> '{linhas,1,acertou_tipo}')::boolean AND (r #>> '{linhas,1,custo_usd}')::numeric = 0.1 AND r #>> '{linhas,2,conferencia}' = 'http_529',
                     'o resultado do ensaio: itens certos, erro das calorias, custo e cache; veio ' || left(r::text, 600);
  n := n + 1; ASSERT (r #>> '{por_modelo,claude-sonnet-5-5,fotos}')::int = 3, 'as somas por modelo';

  -- 14. A foto nunca fica no banco: nenhuma coluna guarda imagem.
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'toada' AND (data_type = 'bytea' OR column_name ~ '^(foto|imagem)')),
                     'nenhuma coluna de imagem no esquema toada';

  RAISE NOTICE 'ok: % conferências da foto da refeição', n;
END
$$;
