-- testes/sql/bioimpedancia.sql — O teste da bioimpedância pela foto (sql/050, workflow 64, E6a): a porta (só 18 ou mais,
-- a saúde, os números abertos, a chave, a credencial, as instruções publicadas, a IA, o consentimento bioimpedancia_ia e
-- o teto do dia), o portão sem consentimento, o pedido (o fixo com o cache_control, igual byte a byte, sem nada da
-- pessoa; a imagem só como o lugar "__FOTO__"), o tipo e o tamanho, a conferência (as faixas, a data, "não li", "não é
-- relatório", recusa, corte e formato; nada além dos sete campos), o uso anotado, a falha e a recusa, o salvar (o pedido
-- conferido, o id_local que não duplica), o "mudou" do mesmo aparelho, E6, o transtorno alimentar fechando, de 14 a 17
-- recusado, a conta à espera do responsável, os meus dados, o apagar, a data corrigida e a tela Chaves.
--
-- O que é: pessoas inventadas, numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com ROLLBACK).
-- Nenhum dado de pessoa real: e-mails @exemplo.test, a Ana (32) e o Lucas (15) de jornadas.md, e a Bia e a Carla,
-- inventadas. Nenhuma chamada à IA: as respostas do Claude são inventadas aqui.

ALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;

DO $$
DECLARE
  hoje   date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  ana    uuid := gen_random_uuid();
  lucas  uuid := gen_random_uuid();
  bia    uuid := gen_random_uuid();
  carla  uuid := gen_random_uuid();
  n      int := 0;
  r      jsonb;
  c1     text;
  c2     text;
  corpo  json;
  falhas int;
  foto   constant jsonb := '{"media_type": "image/jpeg", "bytes": 900000}';
  uso    constant jsonb := '{"modelo": "claude-sonnet-5-5", "entrada": 1800, "cache_leitura": 0, "cache_escrita": 1500, "saida": 220}';
  -- Uma resposta do Claude no formato da saída estruturada (o content[0].text), com um campo a mais que nunca sai.
  boa    text;
BEGIN
  boa := json_build_object('tipo', 'relatorio',
           'data', json_build_object('valor', to_char(hoje - 3, 'YYYY-MM-DD'), 'confianca', 'alta'),
           'marca', json_build_object('valor', '  Balança Exemplo ', 'confianca', 'alta'),
           'modelo', json_build_object('valor', 'BX-100', 'confianca', 'media'),
           'gordura_pct', json_build_object('valor', 28.44, 'confianca', 'alta'),
           'massa_gordura_kg', json_build_object('valor', 18.2, 'confianca', 'media'),
           'massa_muscular_kg', json_build_object('valor', 24.9, 'confianca', 'baixa'),
           'agua_l', json_build_object('valor', 33.1, 'confianca', 'alta'),
           'idade_metabolica', json_build_object('valor', 41, 'confianca', 'alta'))::text;

  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado, rotina_trabalho)
  VALUES (ana, 'ana@exemplo.test', 'Ana', (hoje - interval '32 years')::date, 'ativa', 'sentado'),
         (lucas, 'lucas@exemplo.test', 'Lucas', (hoje - interval '15 years')::date, 'ativa', 'sentado'),
         (bia, 'bia@exemplo.test', 'Bia', (hoje - interval '29 years')::date, 'ativa', 'sentado'),
         (carla, 'carla@exemplo.test', 'Carla', (hoje - interval '40 years')::date, 'ativa', 'sentado');
  INSERT INTO toada.corpo (pessoa_id, sexo_calculo, altura_cm, altura_em)
  VALUES (ana, 'feminino', 168, now()), (lucas, 'masculino', 172, now()), (bia, 'feminino', 160, now()), (carla, 'feminino', 165, now());

  -- 1. Sem o consentimento de saúde: nada se lê, nada se grava, e o portão barra.
  n := n + 1; ASSERT toada.pode_bio_foto(ana) ->> 'motivo' = 'sem_consentimento', 'sem saúde: sem_consentimento; veio ' || toada.pode_bio_foto(ana)::text;
  n := n + 1; ASSERT toada.salvar_bio(ana, '{"id_local": "bio-ana-0001", "medido_em": "2026-12-01", "marca": "X", "modelo": "Y", "gordura_pct": 28}') ->> 'motivo' = 'sem_consentimento',
                     'sem saúde: não grava';
  BEGIN
    PERFORM toada.pedido_bio_foto(ana, foto);
    RAISE EXCEPTION 'o pedido sem consentimento passou';
  EXCEPTION WHEN raise_exception THEN
    n := n + 1; ASSERT SQLERRM LIKE 'ia_bloqueada:%', 'o portão barra a leitura sem consentimento; veio ' || SQLERRM;
  END;
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, registrado_em)
  SELECT p, t, true, 'ia-fora-v2-rascunho', now() - interval '1 hour' FROM unnest(ARRAY[ana, lucas, bia, carla]) p, unnest(ARRAY['saude', 'ia_fora_do_brasil']) t;

  -- 2. De 14 a 17: não existe (DEC-066); E6 só com a altura, sem a chave bioimpedancia; o gatilho recusa.
  n := n + 1; ASSERT toada.pode_bio_foto(lucas) ->> 'motivo' = 'so_18_ou_mais', '14 a 17: so_18_ou_mais';
  n := n + 1; ASSERT toada.salvar_bio(lucas, '{"id_local": "bio-lucas-001", "medido_em": "2026-12-01", "marca": "X", "modelo": "Y", "gordura_pct": 18}') ->> 'motivo' = 'so_18_ou_mais',
                     '14 a 17: não grava';
  n := n + 1; ASSERT NOT toada.medidas_do_corpo(lucas) ? 'bioimpedancia' AND toada.medidas_do_corpo(lucas) ? 'altura', '14 a 17: E6 só com a altura';
  BEGIN
    INSERT INTO toada.bioimpedancia (pessoa_id, id_local, medido_em, marca, modelo, gordura_pct) VALUES (lucas, 'bio-lucas-002', hoje, 'X', 'Y', 18);
    RAISE EXCEPTION 'a bioimpedância de 14 a 17 entrou';
  EXCEPTION WHEN check_violation THEN
    n := n + 1; ASSERT SQLERRM LIKE 'só_18_ou_mais:%', 'o gatilho recusa de 14 a 17; veio ' || SQLERRM;
  END;

  -- 3. A porta: começa em preparo (a credencial pendente e as instruções em rascunho), a chave desliga.
  n := n + 1; ASSERT (SELECT ligada FROM toada.admin_chaves WHERE chave = 'foto_bioimpedancia'), 'a chave foto_bioimpedancia começa ligada';
  n := n + 1; ASSERT (SELECT count(*) FROM toada.textos_fixos WHERE chave = 'bio.instrucoes' AND faixa = 'adulto' AND estado = 'rascunho') = 1
                     AND NOT EXISTS (SELECT 1 FROM toada.textos_fixos WHERE chave = 'bio.instrucoes' AND faixa = '14_17')
                     AND (SELECT count(*) FROM toada.textos_fixos WHERE chave LIKE 'bio.%' AND tipo = 'mensagem' AND estado = 'rascunho') = 5,
                     'as instruções (só de adulto) e os 5 textos entram em rascunho (J8)';
  n := n + 1; ASSERT toada.pode_bio_foto(ana) ->> 'motivo' = 'em_preparo', 'sem a credencial: em_preparo';
  UPDATE toada.ia_config SET valor = 'true' WHERE chave = 'foto_credencial';
  n := n + 1; ASSERT toada.pode_bio_foto(ana) ->> 'motivo' = 'em_preparo', 'com a credencial e as instruções em rascunho: em_preparo';
  UPDATE toada.textos_fixos SET estado = 'publicada', publicado_em = now() WHERE chave = 'bio.instrucoes';
  n := n + 1; ASSERT toada.pode_bio_foto(ana) ->> 'motivo' = 'sem_consentimento_bio', 'sem o bioimpedancia_ia: sem_consentimento_bio; veio ' || toada.pode_bio_foto(ana)::text;
  r := toada.admin_acao('mudar_chave', '{"chave": "foto_bioimpedancia", "ligar": false}'::jsonb);
  n := n + 1; ASSERT r ->> 'ok' = 'true' AND toada.pode_bio_foto(ana) ->> 'motivo' = 'desligada', 'a tela Chaves desliga a foto_bioimpedancia: desligada';
  n := n + 1; ASSERT toada.admin_acao('mudar_chave', '{"chave": "ia_14_a_17", "ligar": true}'::jsonb) ->> 'motivo' = 'chave_invalida', 'a ia_14_a_17 continua fora da tela Chaves';
  PERFORM toada.admin_acao('mudar_chave', '{"chave": "foto_bioimpedancia", "ligar": true}'::jsonb);
  n := n + 1; ASSERT toada.pedido_bio_foto(ana, foto) ->> 'motivo' = 'sem_consentimento_bio', 'sem o bioimpedancia_ia: o pedido não sai';

  -- 4. O consentimento pela rota que já existe (workflow 12, POST /consentimentos/mudar).
  r := toada.mudar_consentimento(ana, 'bioimpedancia_ia', true, 'bio-ia-v1');
  n := n + 1; ASSERT r ->> 'ok' = 'true', 'a /consentimentos/mudar aceita o bioimpedancia_ia; veio ' || r::text;
  n := n + 1; ASSERT (toada.pode_bio_foto(ana) ->> 'pode')::boolean, 'com tudo dado: pode';
  n := n + 1; ASSERT toada.medidas_do_corpo(ana) -> 'bioimpedancia' -> 'pode_importar' ->> 'pode' = 'true'
                     AND toada.medidas_do_corpo(ana) -> 'bioimpedancia' -> 'ultima' = 'null'::jsonb
                     AND toada.medidas_do_corpo(ana) -> 'bioimpedancia' -> 'mudou' = 'null'::jsonb, 'E6 vazio: sem última, sem "mudou", pode importar';

  -- 5. O pedido: o fixo com o cache_control, igual byte a byte; nada da pessoa; a imagem só como o lugar.
  r := toada.pedido_bio_foto(ana, foto);
  n := n + 1; ASSERT r ->> 'ok' = 'true' AND r ->> 'modelo' = 'claude-sonnet-5-5', 'o pedido sai com o Sonnet; veio ' || left(r::text, 300);
  c1 := r ->> 'corpo';
  c2 := toada.pedido_bio_foto(ana, foto) ->> 'corpo';
  n := n + 1; ASSERT c1 = c2, 'o pedido é igual byte a byte (o cache)';
  corpo := c1::json;
  n := n + 1; ASSERT json_array_length(corpo -> 'system') = 1 AND corpo -> 'system' -> 0 -> 'cache_control' ->> 'type' = 'ephemeral'
                     AND corpo -> 'system' -> 0 ->> 'text' LIKE 'Você lê fotos de relatórios de balança de bioimpedância%', 'só o fixo no system, com o cache_control';
  n := n + 1; ASSERT position('Ana' IN c1) = 0 AND position('exemplo.test' IN c1) = 0 AND position(ana::text IN c1) = 0, 'nada da pessoa no pedido';
  n := n + 1; ASSERT array_length(string_to_array(c1, '"__FOTO__"'), 1) = 2 AND corpo -> 'messages' -> 0 -> 'content' -> 0 -> 'source' ->> 'media_type' = 'image/jpeg',
                     'a imagem só como o lugar "__FOTO__", uma vez';
  n := n + 1; ASSERT (corpo -> 'output_config' -> 'format' -> 'schema' -> 'properties')::jsonb ? 'gordura_pct'
                     AND NOT (corpo -> 'output_config' -> 'format' -> 'schema' -> 'properties')::jsonb ? 'idade_metabolica', 'o formato sem idade metabólica';
  n := n + 1; ASSERT toada.pedido_bio_foto(ana, '{"media_type": "image/jpeg", "bytes": 4000000}') ->> 'motivo' = 'foto_grande', 'acima de 3,75 MB: foto_grande';
  n := n + 1; ASSERT toada.pedido_bio_foto(ana, '{"media_type": "image/gif", "bytes": 9000}') ->> 'motivo' = 'foto_invalida', 'gif: foto_invalida';

  -- 6. A conferência sem pessoa: as faixas, a data, "não li" e nada além dos sete campos.
  r := toada.conferir_bio_texto(jsonb_build_object('stop_reason', 'end_turn', 'texto', boa));
  n := n + 1; ASSERT r ->> 'resultado' = 'leitura' AND r -> 'leitura' ->> 'medido_em' = to_char(hoje - 3, 'YYYY-MM-DD')
                     AND r -> 'leitura' ->> 'marca' = 'Balança Exemplo' AND (r -> 'leitura' ->> 'gordura_pct')::numeric = 28.4
                     AND (r -> 'leitura' ->> 'agua_l')::numeric = 33.1, 'a leitura boa, com uma casa e a marca sem espaço; veio ' || r::text;
  n := n + 1; ASSERT (SELECT count(*) FROM jsonb_object_keys(r -> 'leitura')) = 7 AND NOT r::text LIKE '%metab%', 'só os sete campos (sem idade metabólica)';
  n := n + 1; ASSERT r -> 'confianca' ->> 'massa_muscular_kg' = 'baixa' AND r -> 'confianca' ->> 'medido_em' = 'alta', 'a confiança de cada campo';
  r := toada.conferir_bio_texto(jsonb_build_object('stop_reason', 'end_turn', 'texto', json_build_object('tipo', 'relatorio',
         'data', json_build_object('valor', to_char(hoje + 1, 'YYYY-MM-DD'), 'confianca', 'alta'),
         'marca', json_build_object('valor', repeat('m', 41), 'confianca', 'alta'),
         'modelo', json_build_object('valor', '', 'confianca', 'nao_li'),
         'gordura_pct', json_build_object('valor', 71, 'confianca', 'alta'),
         'massa_gordura_kg', json_build_object('valor', 0.5, 'confianca', 'alta'),
         'massa_muscular_kg', json_build_object('valor', 30, 'confianca', 'nao_li'),
         'agua_l', json_build_object('valor', 9.9, 'confianca', 'alta'))::text));
  n := n + 1; ASSERT r ->> 'resultado' = 'leitura' AND (SELECT bool_and(v = 'null'::jsonb) FROM jsonb_each(r -> 'leitura') x (k, v))
                     AND (SELECT bool_and(v = 'null'::jsonb) FROM jsonb_each(r -> 'confianca') x (k, v)),
                     'fora das faixas, data no futuro, marca longa e "nao_li": tudo vazio; veio ' || r::text;
  n := n + 1; ASSERT toada.bio_data(to_char(hoje - 400, 'YYYY-MM-DD')) IS NULL AND toada.bio_data('2026-02-30') IS NULL
                     AND toada.bio_data('01/12/2026') IS NULL AND toada.bio_data(to_char(hoje - 300, 'YYYY-MM-DD')) IS NOT NULL,
                     'a data: até 1 ano atrás, só AAAA-MM-DD, só data que existe';
  n := n + 1; ASSERT toada.conferir_bio_texto(jsonb_build_object('stop_reason', 'end_turn', 'texto', '{"tipo": "nao_e_relatorio", "data": {"valor": "", "confianca": "nao_li"}}'))
                     = '{"ok": true, "resultado": "nao_e_relatorio"}'::jsonb, 'não é relatório: nada dos campos';
  n := n + 1; ASSERT toada.conferir_bio_texto('{"stop_reason": "refusal", "texto": ""}') ->> 'motivo' = 'recusa', 'a recusa';
  n := n + 1; ASSERT toada.conferir_bio_texto('{"stop_reason": "max_tokens", "texto": "{"}') ->> 'motivo' = 'cortada', 'a cortada';
  n := n + 1; ASSERT toada.conferir_bio_texto('{"stop_reason": "end_turn", "texto": "não é json"}') ->> 'motivo' = 'json_invalido', 'fora do formato';
  n := n + 1; ASSERT toada.conferir_bio_texto('{"stop_reason": "end_turn", "texto": "{\"tipo\": \"prato\"}"}') ->> 'motivo' = 'json_invalido', 'tipo desconhecido';

  -- 7. A conferência no 64: o uso anotado (funcao bioimpedancia), o texto sem a % de gordura e o "não é relatório".
  falhas := (SELECT count(*) FROM toada.uso_ia WHERE pessoa_id = ana AND funcao = 'bioimpedancia');
  r := toada.conferir_bio_foto(ana, jsonb_build_object('stop_reason', 'end_turn', 'texto', boa), uso);
  n := n + 1; ASSERT r ->> 'resultado' = 'leitura' AND r -> 'sugerido' = 'null'::jsonb AND r -> 'texto' = 'null'::jsonb
                     AND (SELECT count(*) FROM toada.uso_ia WHERE pessoa_id = ana AND funcao = 'bioimpedancia') = falhas + 1,
                     'a leitura no 64: o uso anotado, sem aparelho salvo ainda; veio ' || r::text;
  r := toada.conferir_bio_foto(ana, jsonb_build_object('stop_reason', 'end_turn', 'texto',
         replace(boa, '"valor" : 28.44, "confianca" : "alta"', '"valor" : 0, "confianca" : "nao_li"')), NULL);
  n := n + 1; ASSERT r -> 'leitura' -> 'gordura_pct' = 'null'::jsonb AND r #>> '{texto,texto}' LIKE 'Não consegui ler a % de gordura%',
                     'sem a % de gordura: o texto pede para digitar; veio ' || r::text;
  r := toada.conferir_bio_foto(ana, '{"stop_reason": "end_turn", "texto": "{\"tipo\": \"nao_e_relatorio\"}"}', NULL);
  n := n + 1; ASSERT r ->> 'resultado' = 'nao_e_relatorio' AND r #>> '{texto,texto}' LIKE 'Não vi um relatório%', 'não é relatório: o texto fixo';
  n := n + 1; ASSERT toada.conferir_bio_foto(ana, '{"stop_reason": "refusal", "texto": ""}', NULL) ->> 'motivo' = 'recusa', 'a recusa volta para a falha';

  -- 8. A falha e a recusa: só o tipo vai ao administrador.
  r := toada.registrar_falha_bio(ana, '{"tipo": "sobrecarga"}');
  n := n + 1; ASSERT r ->> 'resultado' = 'falha' AND (SELECT count(*) FROM toada.falhas WHERE workflow = 64 AND tipo = 'IA: sobrecarga' AND resolvida_em IS NULL) = 1,
                     'a falha do serviço vai ao administrador, só com o tipo';
  falhas := (SELECT count(*) FROM toada.falhas);
  r := toada.registrar_falha_bio(ana, '{"tipo": "recusa"}');
  n := n + 1; ASSERT r #>> '{texto,texto}' LIKE 'Não consegui usar esta foto%' AND (SELECT count(*) FROM toada.falhas) = falhas
                     AND EXISTS (SELECT 1 FROM toada.eventos_seguranca WHERE tipo = 'recusa_bio'), 'a recusa não é falha: o texto e um evento sem pessoa';
  n := n + 1; ASSERT toada.registrar_falha_bio(ana, '{"tipo": "cortada"}') #>> '{texto,texto}' LIKE 'Não consegui ler esta foto%', 'a cortada: não consegui ler';

  -- 9. Salvar: o pedido conferido.
  n := n + 1; ASSERT toada.salvar_bio(ana, '{"id_local": "curto", "medido_em": "2026-12-01", "marca": "X", "modelo": "Y", "gordura_pct": 28}') ->> 'motivo' = 'pedido_invalido', 'id_local curto';
  n := n + 1; ASSERT toada.salvar_bio(ana, jsonb_build_object('id_local', 'bio-ana-0001', 'medido_em', hoje - 3, 'modelo', 'BX-100', 'gordura_pct', 28)) ->> 'motivo' = 'aparelho_invalido', 'sem a marca';
  n := n + 1; ASSERT toada.salvar_bio(ana, jsonb_build_object('id_local', 'bio-ana-0001', 'medido_em', hoje - 3, 'marca', repeat('m', 41), 'modelo', 'BX-100', 'gordura_pct', 28)) ->> 'motivo' = 'aparelho_invalido', 'marca com 41 letras';
  n := n + 1; ASSERT toada.salvar_bio(ana, jsonb_build_object('id_local', 'bio-ana-0001', 'medido_em', hoje + 1, 'marca', 'Balança Exemplo', 'modelo', 'BX-100', 'gordura_pct', 28)) ->> 'motivo' = 'data_invalida', 'data no futuro';
  n := n + 1; ASSERT toada.salvar_bio(ana, jsonb_build_object('id_local', 'bio-ana-0001', 'medido_em', hoje - 3, 'marca', 'Balança Exemplo', 'modelo', 'BX-100', 'agua_l', 33)) ->> 'motivo' = 'sem_gordura', 'sem a % de gordura';
  r := toada.salvar_bio(ana, jsonb_build_object('id_local', 'bio-ana-0001', 'medido_em', hoje - 3, 'marca', 'Balança Exemplo', 'modelo', 'BX-100', 'gordura_pct', 71));
  n := n + 1; ASSERT r ->> 'motivo' = 'fora_da_faixa' AND r ->> 'campo' = 'gordura_pct', 'gordura de 71%: fora da faixa';
  n := n + 1; ASSERT toada.salvar_bio(ana, jsonb_build_object('id_local', 'bio-ana-0001', 'medido_em', hoje - 3, 'marca', 'Balança Exemplo', 'modelo', 'BX-100', 'gordura_pct', 28, 'agua_l', '33')) ->> 'motivo' = 'fora_da_faixa', 'água em texto';
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.bioimpedancia WHERE pessoa_id = ana), 'nada gravado nas recusas';

  -- 10. Salvar e E6; o mesmo id_local não duplica.
  r := toada.salvar_bio(ana, jsonb_build_object('id_local', 'bio-ana-0001', 'medido_em', hoje - 60, 'marca', 'Balança Exemplo', 'modelo', 'BX-100',
                                                'gordura_pct', 30.04, 'massa_gordura_kg', 19.5, 'massa_muscular_kg', 24.1, 'agua_l', 32.5));
  n := n + 1; ASSERT r ->> 'ok' = 'true' AND r ->> 'repetido' = 'false' AND (r -> 'bioimpedancia' -> 'ultima' ->> 'gordura_pct')::numeric = 30.0
                     AND r -> 'bioimpedancia' -> 'ultima' ->> 'marca' = 'Balança Exemplo' AND r -> 'bioimpedancia' -> 'mudou' = 'null'::jsonb,
                     'salvo: E6 com a última, sem "mudou" (uma só); veio ' || (r -> 'bioimpedancia')::text;
  r := toada.salvar_bio(ana, jsonb_build_object('id_local', 'bio-ana-0001', 'medido_em', hoje - 60, 'marca', 'Balança Exemplo', 'modelo', 'BX-100', 'gordura_pct', 30));
  n := n + 1; ASSERT r ->> 'repetido' = 'true' AND (SELECT count(*) FROM toada.bioimpedancia WHERE pessoa_id = ana) = 1, 'o mesmo id_local não duplica';
  n := n + 1; ASSERT toada.conferir_bio_foto(ana, jsonb_build_object('stop_reason', 'end_turn', 'texto', boa), NULL) -> 'sugerido'
                     = '{"marca": "Balança Exemplo", "modelo": "BX-100"}'::jsonb, 'a leitura sugere o último aparelho salvo';

  -- 11. O "mudou": só o mesmo aparelho (sem diferença de maiúscula nem de espaço), só acima de 2 pontos.
  r := toada.salvar_bio(ana, jsonb_build_object('id_local', 'bio-ana-0002', 'medido_em', hoje - 30, 'marca', 'balança exemplo', 'modelo', ' bx-100 ', 'gordura_pct', 28.5));
  n := n + 1; ASSERT r -> 'bioimpedancia' -> 'mudou' = '{"mudou": false, "pontos": -1.5, "sentido": "igual"}'::jsonb, 'o mesmo aparelho, 1,5 ponto: igual; veio ' || (r -> 'bioimpedancia' -> 'mudou')::text;
  r := toada.salvar_bio(ana, jsonb_build_object('id_local', 'bio-ana-0003', 'medido_em', hoje - 2, 'marca', 'Balança Exemplo', 'modelo', 'BX-100', 'gordura_pct', 26.0));
  n := n + 1; ASSERT r -> 'bioimpedancia' -> 'mudou' = '{"mudou": true, "pontos": -2.5, "sentido": "caiu"}'::jsonb, 'o mesmo aparelho, 2,5 pontos: caiu';
  r := toada.salvar_bio(ana, jsonb_build_object('id_local', 'bio-ana-0004', 'medido_em', hoje - 1, 'marca', 'Outra Marca', 'modelo', 'OM-7', 'gordura_pct', 31.0));
  n := n + 1; ASSERT r -> 'bioimpedancia' -> 'mudou' = 'null'::jsonb AND r -> 'bioimpedancia' -> 'ultima' ->> 'marca' = 'Outra Marca',
                     'outro aparelho: sem "mudou" (não compara aparelhos diferentes)';
  -- A ordem é pela data do exame: um relatório antigo salvo depois não vira a última.
  r := toada.salvar_bio(ana, jsonb_build_object('id_local', 'bio-ana-0005', 'medido_em', hoje - 200, 'marca', 'Outra Marca', 'modelo', 'OM-7', 'gordura_pct', 35.0));
  n := n + 1; ASSERT r -> 'bioimpedancia' -> 'ultima' ->> 'medido_em' = to_char(hoje - 1, 'YYYY-MM-DD')
                     AND r -> 'bioimpedancia' -> 'mudou' = '{"mudou": true, "pontos": -4.0, "sentido": "caiu"}'::jsonb,
                     'o exame antigo entra como anterior do mesmo aparelho; veio ' || (r -> 'bioimpedancia')::text;

  -- 12. Baixar meus dados.
  n := n + 1; ASSERT jsonb_array_length(toada.meus_dados(ana) -> 'seguranca' -> 'bioimpedancia') = 5, 'os meus dados trazem a bioimpedância';

  -- 13. O teto do dia: 3 leituras (as anotadas hoje contam).
  DELETE FROM toada.uso_ia WHERE pessoa_id = ana AND funcao = 'bioimpedancia';
  PERFORM toada.anotar_uso_ia(ana, 'bioimpedancia', 'claude-sonnet-5-5', 10, 0, 0, 5) FROM generate_series(1, 2);
  n := n + 1; ASSERT (toada.pode_bio_foto(ana) ->> 'pode')::boolean, 'duas hoje: ainda pode';
  PERFORM toada.anotar_uso_ia(ana, 'bioimpedancia', 'claude-sonnet-5-5', 10, 0, 0, 5);
  n := n + 1; ASSERT toada.pode_bio_foto(ana) ->> 'motivo' = 'limite_foto', 'três hoje: limite_foto';
  r := toada.pedido_bio_foto(ana, foto);
  n := n + 1; ASSERT r ->> 'motivo' = 'limite_foto' AND r #>> '{texto,texto}' LIKE 'Por hoje%', 'no teto, o pedido não sai e vem o texto';
  n := n + 1; ASSERT toada.medidas_do_corpo(ana) -> 'bioimpedancia' -> 'pode_importar' ->> 'motivo' = 'limite_foto', 'E6 diz o motivo da porta';
  DELETE FROM toada.uso_ia WHERE pessoa_id = ana AND funcao = 'bioimpedancia';

  -- 14. O transtorno alimentar: os números fechados (o alerta e o histórico da triagem).
  PERFORM toada.abrir_alerta(ana, 'transtorno_alimentar', 'pessoa');
  r := toada.medidas_do_corpo(ana);
  n := n + 1; ASSERT r -> 'bioimpedancia' = '{"fechado": true}'::jsonb, 'transtorno alimentar: só fechado; veio ' || (r -> 'bioimpedancia')::text;
  n := n + 1; ASSERT toada.pode_bio_foto(ana) ->> 'motivo' = 'fechado_por_alerta', 'transtorno alimentar: a leitura fechada';
  n := n + 1; ASSERT toada.salvar_bio(ana, jsonb_build_object('id_local', 'bio-ana-0009', 'medido_em', hoje, 'marca', 'X', 'modelo', 'Y', 'gordura_pct', 25)) ->> 'motivo' = 'fechado_por_alerta',
                     'transtorno alimentar: não grava';
  INSERT INTO toada.saude (pessoa_id, dor_peito, tontura_desmaio, problema_coracao, pressao_sem_controle, medico_evitar, osso_articulacao,
                           outra_cronica, remedio_cronico, doenca_renal, diabetes_insulina, remedio_emagrecer, historico_ta)
  VALUES (bia, false, false, false, false, false, false, false, false, false, 'nao', 'nao', 'sim');
  n := n + 1; ASSERT toada.pode_bio_foto(bia) ->> 'motivo' = 'fechado_por_alerta' AND toada.medidas_do_corpo(bia) -> 'bioimpedancia' = '{"fechado": true}'::jsonb,
                     'histórico de transtorno alimentar: fechada também';

  -- 15. Apagar o corpo leva a bioimpedância.
  r := toada.apagar_perfil(ana, 'corpo');
  n := n + 1; ASSERT r ->> 'ok' = 'true' AND NOT EXISTS (SELECT 1 FROM toada.bioimpedancia WHERE pessoa_id = ana), 'apagar o corpo leva a bioimpedância';

  -- 16. A data corrigida para menos de 18 apaga.
  INSERT INTO toada.bioimpedancia (pessoa_id, id_local, medido_em, marca, modelo, gordura_pct) VALUES (carla, 'bio-carla-01', hoje, 'X', 'Y', 25);
  UPDATE toada.pessoas SET data_nascimento = (hoje - interval '16 years')::date WHERE id = carla;
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.bioimpedancia WHERE pessoa_id = carla), 'a data corrigida para 16 anos apaga a bioimpedância';

  -- 17. A conta à espera do responsável: nada se lê nem se grava.
  UPDATE toada.pessoas SET estado = 'aguardando_responsavel' WHERE id = lucas;
  n := n + 1; ASSERT toada.pode_bio_foto(lucas) ->> 'motivo' = 'sem_conta'
                     AND toada.salvar_bio(lucas, '{"id_local": "bio-lucas-003", "medido_em": "2026-12-01", "marca": "X", "modelo": "Y", "gordura_pct": 18}') ->> 'motivo' = 'sem_conta',
                     'à espera do responsável: sem_conta';

  RAISE NOTICE 'ok: % conferências da bioimpedância', n;
END
$$;

ALTER TABLE toada.pessoas ENABLE TRIGGER pessoa_aceita;
