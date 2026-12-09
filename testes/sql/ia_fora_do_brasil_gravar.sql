-- testes/sql/ia_fora_do_brasil_gravar.sql — O teste da gravação da IA fora do Brasil (sql/023, DEC-167, DEC-173, DEC-179).
--
-- O que é: pessoas inventadas, numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com ROLLBACK).
--   Cada ASSERT confere o que as funções dos workflows 11, 12 e 15 gravam e o que a toada.pode_ir_a_ia devolve depois:
--   o passo 3b, o "Agora não", a V10, a confirmação do vínculo (R1) e Permissões e limites (R3). Se um falhar, o teste
--   para com a mensagem.
-- Nenhum dado de pessoa real: e-mails @exemplo.test, nomes da Ana e do Lucas (jornadas.md) e outros inventados.

-- Sem o gatilho do pedido aceito (as pessoas inventadas não têm pedido); o resto, as chaves e os CHECK, valem.
-- Dentro da transação que o testar_sql.mjs volta atrás no fim.
ALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;
-- Este teste confere as autorizações; a chave da segurança infantil de 14 a 17 (sql/030, Q-250) fica ligada aqui e é
-- conferida no testes/sql/ia_claude.sql.
UPDATE toada.admin_chaves SET ligada = true WHERE chave = 'ia_14_a_17';

DO $$
DECLARE
  ana   uuid := gen_random_uuid();   -- 32 anos, dá no 3b
  caio  uuid := gen_random_uuid();   -- 40 anos, "Agora não"
  lucas uuid := gen_random_uuid();   -- 15 anos
  bia   uuid := gen_random_uuid();   -- 16 anos
  davi  uuid := gen_random_uuid();   -- 13 anos
  mae   uuid := gen_random_uuid();
  pai   uuid := gen_random_uuid();
  tia   uuid := gen_random_uuid();
  v_lucas uuid;
  v_bia   uuid;
  v_bia2  uuid;
  n     int := 0;
  r     jsonb;
  m     text;
  q     int;
  ia    jsonb;
  saude jsonb := '{"versao": "saude-v1-rascunho"}';
  tres  jsonb := '{"versao": "ia-fora-v1-rascunho"}';
  hoje  date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
BEGIN
  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado)
  VALUES (ana, 'ana@exemplo.test', 'Ana', (hoje - interval '32 years')::date, 'ativa'),
         (caio, 'caio@exemplo.test', 'Caio', (hoje - interval '40 years')::date, 'ativa'),
         (lucas, 'lucas@exemplo.test', NULL, (hoje - interval '15 years')::date, 'aguardando_responsavel'),
         (bia, 'bia@exemplo.test', NULL, (hoje - interval '16 years')::date, 'aguardando_responsavel'),
         (davi, 'davi@exemplo.test', 'Davi', (hoje - interval '13 years')::date, 'ativa');
  INSERT INTO toada.responsaveis (id, email) VALUES (mae, 'mae@exemplo.test'), (pai, 'pai@exemplo.test'), (tia, 'tia@exemplo.test');

  -- ---------------- 18 ou mais ----------------
  -- O passo 3b marcado: grava com a versão do texto, por pessoa, e a porta abre.
  r := toada.salvar_perfil(ana, jsonb_build_object('consentimento_saude', saude, 'consentimento_ia_fora_do_brasil', tres, 'nome', 'Ana'), 'comeco');
  n := n + 1; ASSERT (r ->> 'ok')::boolean, 'adulto com o 3b: o começo devia gravar (veio ' || r::text || ')';
  SELECT count(*) INTO q FROM toada.consentimentos WHERE pessoa_id = ana AND tipo = 'ia_fora_do_brasil' AND por = 'pessoa' AND dado AND versao_texto = 'ia-fora-v1-rascunho';
  n := n + 1; ASSERT q = 1, 'adulto com o 3b: um registro, por pessoa, com a versão do texto lido (veio ' || q || ')';
  n := n + 1; ASSERT (toada.pode_ir_a_ia(ana) ->> 'ok')::boolean, 'adulto com a saúde e o 3b: a Dani abre';
  ia := (SELECT x FROM jsonb_array_elements(toada.meus_consentimentos(ana)) x WHERE x ->> 'tipo' = 'ia_fora_do_brasil');
  n := n + 1; ASSERT (ia ->> 'dado')::boolean AND NOT ia ? 'responsavel', 'V10 do adulto: a IA fora do Brasil dada, sem a linha do responsável (veio ' || coalesce(ia::text, 'nada') || ')';
  -- O mesmo começo de novo não grava outro registro.
  r := toada.salvar_perfil(ana, jsonb_build_object('consentimento_ia_fora_do_brasil', tres), 'comeco');
  SELECT count(*) INTO q FROM toada.consentimentos WHERE pessoa_id = ana AND tipo = 'ia_fora_do_brasil';
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND q = 1, 'o começo de novo não grava outro registro (veio ' || q || ')';

  -- "Agora não": a chave não vai, nada é gravado, a porta fica fechada e o resto do começo grava.
  r := toada.salvar_perfil(caio, jsonb_build_object('consentimento_saude', saude, 'nome', 'Caio'), 'comeco');
  n := n + 1; ASSERT (r ->> 'ok')::boolean, '"Agora não": o começo grava o resto (veio ' || r::text || ')';
  SELECT count(*) INTO q FROM toada.consentimentos WHERE pessoa_id = caio AND tipo = 'ia_fora_do_brasil';
  n := n + 1; ASSERT q = 0, '"Agora não" não grava nada da IA fora do Brasil (veio ' || q || ')';
  m := toada.pode_ir_a_ia(caio) ->> 'motivo';
  n := n + 1; ASSERT m = 'sem_ia_fora_do_brasil', '"Agora não": a Dani fica fechada (veio ' || coalesce(m, 'ok') || ')';
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM jsonb_array_elements(toada.meus_consentimentos(caio)) x WHERE x ->> 'tipo' = 'ia_fora_do_brasil'),
    '"Agora não": a V10 não recebe linha (a tela mostra a permissão ainda não dada)';
  -- A versão errada recusa o começo inteiro: nem a saúde fica.
  r := toada.salvar_perfil(caio, jsonb_build_object('consentimento_saude', '{"versao": "saude-v2"}'::jsonb, 'consentimento_ia_fora_do_brasil', '{"versao": "Versão Errada!"}'::jsonb), 'comeco');
  SELECT count(*) INTO q FROM toada.consentimentos WHERE pessoa_id = caio;
  n := n + 1; ASSERT r ->> 'motivo' = 'dado_invalido' AND q = 1, 'o 3b com a versão errada: dado_invalido, nada gravado (veio ' || r::text || ', ' || q || ' registros)';
  r := toada.salvar_perfil(caio, jsonb_build_object('consentimento_ia_fora_do_brasil', 'true'::jsonb), 'comeco');
  n := n + 1; ASSERT r ->> 'motivo' = 'dado_invalido', 'o 3b que não é objeto: dado_invalido';
  -- Depois, em V10: dar sem a versão recusa; com a versão, abre.
  r := toada.mudar_consentimento(caio, 'ia_fora_do_brasil', true, NULL);
  n := n + 1; ASSERT r ->> 'motivo' = 'versao_invalida', 'V10, dar sem a versão do texto: versao_invalida';
  r := toada.mudar_consentimento(caio, 'ia_fora_do_brasil', true, 'ia-fora-v1-rascunho');
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND (toada.pode_ir_a_ia(caio) ->> 'ok')::boolean, 'V10, deu depois do "Agora não": a Dani abre';

  -- Retirar em V10: um registro novo (nada se apaga), com a versão que valia, e a porta fecha.
  r := toada.mudar_consentimento(ana, 'ia_fora_do_brasil', false, NULL);
  SELECT count(*) INTO q FROM toada.consentimentos WHERE pessoa_id = ana AND tipo = 'ia_fora_do_brasil';
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND q = 2, 'V10, retirar: um registro novo, o de antes fica (veio ' || q || ')';
  n := n + 1; ASSERT (SELECT versao_texto FROM toada.ia_da_pessoa(ana)) = 'ia-fora-v1-rascunho' AND NOT (SELECT dado FROM toada.ia_da_pessoa(ana)),
    'V10, retirar: o registro leva a versão do texto que valia';
  m := toada.pode_ir_a_ia(ana) ->> 'motivo';
  n := n + 1; ASSERT m = 'sem_ia_fora_do_brasil', 'V10, retirou: a Dani fecha (veio ' || coalesce(m, 'ok') || ')';
  -- Retirar de novo não grava.
  PERFORM toada.mudar_consentimento(ana, 'ia_fora_do_brasil', false, NULL);
  SELECT count(*) INTO q FROM toada.consentimentos WHERE pessoa_id = ana AND tipo = 'ia_fora_do_brasil';
  n := n + 1; ASSERT q = 2, 'retirar o que já não vale não grava (veio ' || q || ')';
  -- O começo que chega depois (outro aparelho) nunca desfaz a retirada.
  PERFORM toada.salvar_perfil(ana, jsonb_build_object('consentimento_ia_fora_do_brasil', tres), 'comeco');
  n := n + 1; ASSERT toada.pode_ir_a_ia(ana) ->> 'motivo' = 'sem_ia_fora_do_brasil', 'o começo que sobe depois não liga de novo o que a pessoa retirou';
  -- Dar de novo em V10, com o texto lido.
  PERFORM toada.mudar_consentimento(ana, 'ia_fora_do_brasil', true, 'ia-fora-v1-rascunho');
  n := n + 1; ASSERT (toada.pode_ir_a_ia(ana) ->> 'ok')::boolean, 'V10, deu de novo: a Dani abre';
  -- Os meus dados levam todos os registros.
  SELECT count(*) INTO q FROM jsonb_array_elements(toada.meus_dados(ana) -> 'consentimentos') x WHERE x ->> 'tipo' = 'ia_fora_do_brasil';
  n := n + 1; ASSERT q = 3, '"Baixar meus dados" leva os 3 registros da IA fora do Brasil (veio ' || q || ')';

  -- ---------------- 14 a 17: o Lucas ----------------
  -- Esperando o responsável: o começo não sobe; a V10 já deixa o adolescente dar a dele, e a porta segue fechada.
  r := toada.salvar_perfil(lucas, jsonb_build_object('consentimento_saude', saude, 'consentimento_ia_fora_do_brasil', '{"versao": "ia-fora-14-v1-rascunho"}'::jsonb), 'comeco');
  n := n + 1; ASSERT r ->> 'motivo' = 'aguardando_responsavel', '14 a 17 esperando o responsável: o começo fica no aparelho';
  INSERT INTO toada.vinculos (adolescente_id, email_convidado, responsavel_id, estado) VALUES (lucas, 'mae@exemplo.test', mae, 'convidado') RETURNING id INTO v_lucas;
  -- R1 sem a caixa da IA: confirma, e a Dani fica fechada.
  r := toada.confirmar_vinculo(mae, v_lucas, true, false, 'responsavel-v3-rascunho', false, NULL);
  n := n + 1; ASSERT (r ->> 'ok')::boolean, 'R1 sem a caixa da IA: o vínculo é confirmado (veio ' || r::text || ')';
  SELECT count(*) INTO q FROM toada.consentimentos WHERE pessoa_id = lucas AND tipo = 'ia_fora_do_brasil';
  n := n + 1; ASSERT q = 0, 'R1 sem a caixa: nada da IA gravado (veio ' || q || ')';
  -- O começo sobe com o 3b: só a do adolescente, fechada (DEC-167).
  r := toada.salvar_perfil(lucas, jsonb_build_object('consentimento_saude', saude, 'consentimento_ia_fora_do_brasil', '{"versao": "ia-fora-14-v1-rascunho"}'::jsonb, 'nome', 'Lucas'), 'comeco');
  n := n + 1; ASSERT (r ->> 'ok')::boolean, '14 a 17, o começo sobe depois da confirmação (veio ' || r::text || ')';
  m := toada.pode_ir_a_ia(lucas) ->> 'motivo';
  n := n + 1; ASSERT m = 'sem_ia_fora_do_brasil_responsavel', '14 a 17 só com a do adolescente: fechada (veio ' || coalesce(m, 'ok') || ')';
  ia := (SELECT x FROM jsonb_array_elements(toada.meus_consentimentos(lucas)) x WHERE x ->> 'tipo' = 'ia_fora_do_brasil');
  n := n + 1; ASSERT (ia ->> 'dado')::boolean AND NOT (ia -> 'responsavel' ->> 'dado')::boolean,
    'V10 de 14 a 17: a do adolescente dada e a do responsável não, separadas (veio ' || coalesce(ia::text, 'nada') || ')';
  -- R3: o responsável pode dar a dele, e dá.
  r := toada.area_responsavel(mae);
  n := n + 1; ASSERT (r -> 'adolescentes' -> 0 -> 'pode_dar') ? 'ia_fora_do_brasil', 'R3: o responsável pode dar a IA fora do Brasil em aberto';
  r := toada.mudar_consentimento_responsavel(mae, v_lucas, 'ia_fora_do_brasil', true, NULL);
  n := n + 1; ASSERT r ->> 'motivo' = 'versao_invalida', 'R3, dar sem a versão: versao_invalida';
  r := toada.mudar_consentimento_responsavel(mae, v_lucas, 'ia_fora_do_brasil', true, 'ia-fora-resp-v1-rascunho');
  n := n + 1; ASSERT (r ->> 'ok')::boolean, 'R3, o responsável deu (veio ' || r::text || ')';
  n := n + 1; ASSERT (toada.pode_ir_a_ia(lucas) ->> 'ok')::boolean, '14 a 17 com as duas: a Dani abre (DEC-173)';
  n := n + 1; ASSERT NOT ((r -> 'adolescentes' -> 0 -> 'pode_dar') ? 'ia_fora_do_brasil'), 'R3: com a dele valendo, nada a dar';
  ia := (SELECT x FROM jsonb_array_elements(r -> 'adolescentes' -> 0 -> 'consentimentos') x WHERE x ->> 'tipo' = 'ia_fora_do_brasil');
  n := n + 1; ASSERT (ia -> 'responsavel' ->> 'dado')::boolean AND ia -> 'responsavel' ->> 'versao_texto' = 'ia-fora-resp-v1-rascunho',
    'R3 mostra a autorização do responsável com a versão (veio ' || coalesce(ia::text, 'nada') || ')';
  -- O responsável retira a dele: fecha, e a do adolescente continua dada.
  r := toada.mudar_consentimento_responsavel(mae, v_lucas, 'ia_fora_do_brasil', false, NULL);
  m := toada.pode_ir_a_ia(lucas) ->> 'motivo';
  n := n + 1; ASSERT m = 'sem_ia_fora_do_brasil_responsavel', 'o responsável retirou: a Dani fecha (veio ' || coalesce(m, 'ok') || ')';
  n := n + 1; ASSERT (SELECT dado FROM toada.ia_da_pessoa(lucas)), 'o responsável retirar a dele não mexe na do adolescente';
  n := n + 1; ASSERT (SELECT versao_texto FROM toada.consentimentos WHERE pessoa_id = lucas AND tipo = 'ia_fora_do_brasil' AND NOT dado AND por = 'responsavel') = 'ia-fora-resp-v1-rascunho',
    'a retirada do responsável leva a versão que valia, por responsável';
  -- O adolescente mexe na dele mesmo com a do responsável retirada (não é "o responsável retirou": são duas trilhas).
  r := toada.mudar_consentimento(lucas, 'ia_fora_do_brasil', false, NULL);
  n := n + 1; ASSERT (r ->> 'ok')::boolean, 'o adolescente retira a dele';
  r := toada.mudar_consentimento(lucas, 'ia_fora_do_brasil', true, 'ia-fora-14-v1-rascunho');
  n := n + 1; ASSERT (r ->> 'ok')::boolean, 'o adolescente dá a dele de novo, mesmo com a do responsável retirada (veio ' || r::text || ')';
  n := n + 1; ASSERT toada.pode_ir_a_ia(lucas) ->> 'motivo' = 'sem_ia_fora_do_brasil_responsavel', 'só a do adolescente: segue fechada';
  -- O responsável dá de novo a dele.
  r := toada.mudar_consentimento_responsavel(mae, v_lucas, 'ia_fora_do_brasil', true, 'ia-fora-resp-v1-rascunho');
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND (toada.pode_ir_a_ia(lucas) ->> 'ok')::boolean, 'o responsável deu de novo: a Dani abre';
  -- O adolescente retira a dele: fecha, mesmo com a do responsável; o responsável não liga a do adolescente.
  PERFORM toada.mudar_consentimento(lucas, 'ia_fora_do_brasil', false, NULL);
  m := toada.pode_ir_a_ia(lucas) ->> 'motivo';
  n := n + 1; ASSERT m = 'sem_ia_fora_do_brasil', 'o adolescente retirou a dele: fecha (veio ' || coalesce(m, 'ok') || ')';
  r := toada.mudar_consentimento_responsavel(mae, v_lucas, 'ia_fora_do_brasil', true, 'ia-fora-resp-v1-rascunho');
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND toada.pode_ir_a_ia(lucas) ->> 'motivo' = 'sem_ia_fora_do_brasil', 'o responsável dar a dele não liga a do adolescente';
  -- Tipo que o responsável não muda.
  r := toada.mudar_consentimento_responsavel(mae, v_lucas, 'exames', false, NULL);
  n := n + 1; ASSERT r ->> 'motivo' = 'tipo_invalido', 'R3: tipo de fora da lista, tipo_invalido';

  -- ---------------- 14 a 17: a Bia, com a caixa marcada em R1 e um responsável novo ----------------
  INSERT INTO toada.vinculos (adolescente_id, email_convidado, responsavel_id, estado) VALUES (bia, 'pai@exemplo.test', pai, 'convidado') RETURNING id INTO v_bia;
  -- A caixa da IA marcada sem a versão: recusa e nada muda.
  r := toada.confirmar_vinculo(pai, v_bia, true, false, 'responsavel-v3-rascunho', true, NULL);
  n := n + 1; ASSERT r ->> 'motivo' = 'versao_invalida' AND (SELECT estado FROM toada.vinculos WHERE id = v_bia) = 'convidado',
    'R1 com a caixa da IA sem a versão: versao_invalida, o vínculo segue convidado';
  r := toada.confirmar_vinculo(pai, v_bia, false, false, 'responsavel-v3-rascunho', true, 'ia-fora-resp-v1-rascunho');
  n := n + 1; ASSERT r ->> 'motivo' = 'sem_autorizacao', 'R1 com só a caixa da IA: a de saúde continua obrigatória';
  r := toada.confirmar_vinculo(pai, v_bia, true, false, 'responsavel-v3-rascunho', true, 'ia-fora-resp-v1-rascunho');
  n := n + 1; ASSERT (r ->> 'ok')::boolean, 'R1 com as duas caixas: confirmado (veio ' || r::text || ')';
  SELECT count(*) INTO q FROM toada.consentimentos WHERE pessoa_id = bia AND tipo = 'ia_fora_do_brasil' AND por = 'responsavel' AND responsavel_id = pai AND dado;
  n := n + 1; ASSERT q = 1, 'R1 com a caixa: a autorização do responsável gravada, por responsável (veio ' || q || ')';
  m := toada.pode_ir_a_ia(bia) ->> 'motivo';
  n := n + 1; ASSERT m = 'sem_ia_fora_do_brasil', '14 a 17 só com a do responsável: fechada (veio ' || coalesce(m, 'ok') || ')';
  PERFORM toada.salvar_perfil(bia, jsonb_build_object('consentimento_saude', saude, 'consentimento_ia_fora_do_brasil', '{"versao": "ia-fora-14-v1-rascunho"}'::jsonb, 'nome', 'Bia'), 'comeco');
  n := n + 1; ASSERT (toada.pode_ir_a_ia(bia) ->> 'ok')::boolean, '14 a 17, R1 com a caixa e o 3b: a Dani abre';
  -- O responsável encerra; um responsável novo confirma sem a caixa: fechada até ele dar em R3.
  r := toada.encerrar_vinculo(pai, v_bia);
  n := n + 1; ASSERT (r ->> 'ok')::boolean, 'o responsável encerra o vínculo (veio ' || r::text || ')';
  n := n + 1; ASSERT toada.pode_ir_a_ia(bia) ->> 'ok' = 'false', 'vínculo encerrado: fechada';
  INSERT INTO toada.vinculos (adolescente_id, email_convidado, responsavel_id, estado) VALUES (bia, 'tia@exemplo.test', tia, 'convidado') RETURNING id INTO v_bia2;
  r := toada.confirmar_vinculo(tia, v_bia2, true, false, 'responsavel-v3-rascunho', false, NULL);
  n := n + 1; ASSERT (r ->> 'ok')::boolean, 'o responsável novo confirma sem a caixa (veio ' || r::text || ')';
  m := toada.pode_ir_a_ia(bia) ->> 'motivo';
  n := n + 1; ASSERT m = 'sem_ia_fora_do_brasil_responsavel', 'responsável novo sem a caixa: a autorização de antes não vale (veio ' || coalesce(m, 'ok') || ')';
  n := n + 1; ASSERT (r -> 'adolescentes' -> 0 -> 'pode_dar') ? 'ia_fora_do_brasil', 'o responsável novo pode dar a dele em R3';
  PERFORM toada.mudar_consentimento_responsavel(tia, v_bia2, 'ia_fora_do_brasil', true, 'ia-fora-resp-v1-rascunho');
  n := n + 1; ASSERT (toada.pode_ir_a_ia(bia) ->> 'ok')::boolean, 'o responsável novo autoriza de novo em R3: a Dani abre';
  -- Quem não é o responsável do vínculo não muda nada.
  r := toada.mudar_consentimento_responsavel(pai, v_bia2, 'ia_fora_do_brasil', false, NULL);
  n := n + 1; ASSERT r ->> 'motivo' = 'sem_vinculo' AND (toada.pode_ir_a_ia(bia) ->> 'ok')::boolean, 'o responsável de antes não muda o vínculo novo';

  -- ---------------- Menos de 14: nunca ----------------
  r := toada.salvar_perfil(davi, jsonb_build_object('consentimento_saude', saude, 'consentimento_ia_fora_do_brasil', tres), 'comeco');
  n := n + 1; ASSERT r ->> 'motivo' = 'sem_conta', 'menos de 14: o começo não grava';
  r := toada.mudar_consentimento(davi, 'ia_fora_do_brasil', true, 'ia-fora-v1-rascunho');
  n := n + 1; ASSERT r ->> 'motivo' = 'sem_conta', 'menos de 14: a V10 não grava a IA fora do Brasil (veio ' || r::text || ')';
  SELECT count(*) INTO q FROM toada.consentimentos WHERE pessoa_id = davi AND tipo = 'ia_fora_do_brasil';
  n := n + 1; ASSERT q = 0 AND toada.pode_ir_a_ia(davi) ->> 'motivo' = 'menos_de_14', 'menos de 14: nada gravado e a Dani nunca abre';

  RAISE NOTICE 'ok: a gravação da IA fora do Brasil passou nos % casos', n;
END $$;
