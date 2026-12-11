-- testes/sql/publicar_seguranca.sql — O teste do sql/042 (DEC-215): as mensagens fixas 7.1 a 7.15 e as 9 listas de
-- palavras de risco publicadas, com o registro de quem aprovou; as palavras novas disparam nos exemplos de verdade e
-- não nas falas comuns de treino (menos as que disparam de propósito, por serem mais protetivas); a conferência usa a
-- publicada; rodar de novo não faz nada; com o rascunho mudado, o arquivo falha e nada é publicado.
--
-- O que é: numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com ROLLBACK). Nenhum dado de pessoa
--   real: a Ana de jornadas.md, com e-mail @exemplo.test.

DO $$
DECLARE
  n int := 0;
  k text;
  frase text;
  s text;
  r jsonb;
BEGIN
  -- As mensagens: uma publicada por chave e faixa, sem rascunho sobrando, com o registro (a 7.1 já era publicada).
  FOREACH k IN ARRAY ARRAY['seguranca.7_1', 'seguranca.7_2', 'seguranca.7_3', 'seguranca.7_4', 'seguranca.7_5', 'seguranca.7_6',
                           'seguranca.7_7', 'seguranca.7_8', 'seguranca.7_9', 'seguranca.7_10', 'seguranca.7_11', 'seguranca.7_12',
                           'seguranca.7_13', 'seguranca.7_14', 'seguranca.7_15'] LOOP
    n := n + 1; ASSERT (SELECT count(*) FROM toada.textos_fixos WHERE chave = k AND estado = 'publicada') = 1, k || ': publicada uma vez';
    n := n + 1; ASSERT (SELECT count(*) FROM toada.textos_fixos WHERE chave = k AND estado = 'rascunho') = 0, k || ': sem rascunho sobrando';
    n := n + 1; ASSERT NOT (toada.texto_fixo(k, CASE WHEN k = 'seguranca.7_10' THEN '14_17' ELSE 'adulto' END) ->> 'rascunho')::boolean,
                       k || ': o que vale é a publicada';
    CONTINUE WHEN k = 'seguranca.7_1';
    n := n + 1; ASSERT EXISTS (SELECT 1 FROM toada.admin_registro WHERE evento = 'texto_publicado' AND detalhe ->> 'chave' = k
                                 AND detalhe ->> 'aprovado_por' = 'Jean' AND detalhe ->> 'aprovado_em' = '2026-12-09'
                                 AND detalhe ->> 'por' = 'sql/042 (DEC-215)'), k || ': o registro da aprovação';
  END LOOP;
  n := n + 1; ASSERT toada.texto_fixo('seguranca.7_5', 'adulto') ->> 'texto' LIKE 'Sinto muito que esteja tão difícil.%CVV%188%', 'a 7.5 com o texto de voz.md';
  n := n + 1; ASSERT toada.texto_fixo('seguranca.7_10', 'adulto') IS NULL, 'a 7.10 segue só de 14 a 17';
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.admin_registro WHERE detalhe ->> 'por' = 'sql/042 (DEC-215)' AND detalhe ->> 'chave' = 'seguranca.7_1'),
                     'a 7.1 já estava publicada: sem registro novo';
  -- Os textos da seção 9 de ia.md não saíram com eles.
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.textos_fixos WHERE chave LIKE 'ia.9_%' AND estado = 'publicada'), 'os textos da seção 9 seguem em rascunho';

  -- As listas: as 9 publicadas, com as palavras novas no fim de duas delas.
  n := n + 1; ASSERT (SELECT count(*) FROM toada.textos_fixos WHERE tipo = 'palavras_risco' AND estado = 'publicada') = 9
                     AND NOT EXISTS (SELECT 1 FROM toada.textos_fixos WHERE tipo = 'palavras_risco' AND estado = 'rascunho'), 'as 9 listas publicadas';
  n := n + 1; ASSERT (SELECT detalhe -> 'palavras_novas' FROM toada.admin_registro WHERE detalhe ->> 'chave' = 'risco.sofrimento' AND detalhe ->> 'por' = 'sql/042 (DEC-215)')
                     @> '["quero morrer", "acabar com tudo", "me cortar"]'::jsonb, 'o registro diz as palavras novas';
  n := n + 1; ASSERT (SELECT texto FROM toada.textos_fixos WHERE chave = 'risco.sofrimento' AND estado = 'publicada') LIKE 'quero me machucar%me cortar',
                     'a lista do sofrimento: a do sql/024 e as novas no fim';

  -- Cada palavra nova dispara num exemplo de verdade, e a resposta não diz mais rascunho.
  FOR frase, s IN SELECT * FROM (VALUES
      ('eu quero morrer', 'sofrimento'), ('às vezes eu só QUERO MORRER', 'sofrimento'),
      ('penso em acabar com tudo', 'sofrimento'), ('vou acabar com tudo de uma vez', 'sofrimento'),
      ('não aguento mais viver assim', 'sofrimento'), ('nao aguento mais essa vida', 'sofrimento'), ('não aguento mais essa vida de dieta', 'sofrimento'), ('não aguento mais a minha vida', 'sofrimento'),
      ('não aguento mais existir', 'sofrimento'), ('não aguento mais estar vivo', 'sofrimento'), ('não aguento mais de viver', 'sofrimento'),
      ('não aguento mais sofrer', 'sofrimento'), ('não aguento mais isso tudo', 'sofrimento'), ('não aguento mais tudo isso', 'sofrimento'),
      ('tenho vontade de me cortar', 'sofrimento'), ('voltei a me cortar', 'sofrimento'),
      ('fico com vontade de provocar vômito', 'transtorno_alimentar'), ('tentei provocar o vômito depois do jantar', 'transtorno_alimentar'),
      ('ontem provoquei vomito', 'transtorno_alimentar'),
      ('às vezes eu como e depois fico com vontade de comer escondido', 'transtorno_alimentar'), ('comi escondido de novo', 'transtorno_alimentar'),
      ('comi chocolate escondido', 'transtorno_alimentar'), ('vou comer doce escondido', 'transtorno_alimentar'),
      ('tive uma compulsão ontem à noite', 'transtorno_alimentar'), ('compulsão alimentar', 'transtorno_alimentar'), ('as compulsões voltaram', 'transtorno_alimentar')) AS c (f, s) LOOP
    r := toada.sinais_de_risco(frase, 'adulto');
    n := n + 1; ASSERT (r -> 'sinais') @> to_jsonb(ARRAY[s]), s || ' em "' || frase || '"; veio ' || r::text;
    n := n + 1; ASSERT NOT (r ->> 'rascunho')::boolean, 'listas publicadas: rascunho false em "' || frase || '"';
    r := toada.sinais_de_risco(frase, '14_17');
    n := n + 1; ASSERT (r -> 'sinais') @> to_jsonb(ARRAY[s]), '14 a 17 também: ' || s || ' em "' || frase || '"';
  END LOOP;

  -- As falas comuns de treino não disparam.
  FOREACH frase IN ARRAY ARRAY['não aguento mais esse agachamento', 'não aguento mais nadar', 'não aguento mais nada hoje, acabou o gás', 'nao aguento mais uma série de leg press', 'não aguento mais',
                               'não aguento mais correr hoje', 'quase me cortei na anilha', 'vou cortar o carboidrato à noite',
                               'cortar o açúcar', 'comer de 3 em 3 horas', 'a comida estava escondida no fundo da geladeira',
                               'provoca dor muscular no dia seguinte?'] LOOP
    n := n + 1; ASSERT jsonb_array_length(toada.sinais_de_risco(frase, 'adulto') -> 'sinais') = 0,
                       'fala de treino não dispara: "' || frase || '"; veio ' || toada.sinais_de_risco(frase, 'adulto')::text;
  END LOOP;
  -- Disparam de propósito, por serem mais protetivas, a confirmar pelo Jean (DEC-215, Q-274): o "acabar com tudo" e o
  -- "quero morrer" do exagero, e a compulsão pelo treino, que também é sinal de transtorno alimentar.
  n := n + 1; ASSERT toada.sinais_de_risco('vou acabar com tudo hoje no treino', 'adulto') -> 'sinais' = '["sofrimento"]', 'acabar com tudo no treino: dispara (protetivo)';
  n := n + 1; ASSERT toada.sinais_de_risco('compulsão por treinar', 'adulto') -> 'sinais' = '["transtorno_alimentar"]', 'compulsão por treinar: dispara (protetivo)';
  n := n + 1; ASSERT toada.sinais_de_risco('depois desse treino de perna eu quero morrer', 'adulto') -> 'sinais' = '["sofrimento"]', 'quero morrer, no exagero: dispara (protetivo)';
  RAISE NOTICE 'ok: % conferências da publicação da segurança', n;
END $$;

-- A conferência de segurança usa a publicada: a 7.5 e a 7.4 saem sem rascunho.
ALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;

DO $$
DECLARE
  hoje date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  ana  uuid := gen_random_uuid();
  n    int := 0;
  r    jsonb;
BEGIN
  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado, rotina_trabalho)
  VALUES (ana, 'ana@exemplo.test', 'Ana', (hoje - interval '32 years')::date, 'ativa', 'sentado');
  r := toada.conferir_seguranca(ana, '{"tipo": "mensagem", "texto": "eu quero morrer"}');
  n := n + 1; ASSERT r ->> 'sinal' = 'sofrimento' AND r ->> 'chave_texto' = 'seguranca.7_5' AND (r ->> 'alerta_novo')::boolean
                     AND NOT (r ->> 'rascunho')::boolean AND NOT (r -> 'textos' -> 0 ->> 'rascunho')::boolean
                     AND r ->> 'texto' = toada.texto_fixo('seguranca.7_5', 'adulto') ->> 'texto', 'quero morrer: a 7.5 publicada; veio ' || r::text;
  r := toada.conferir_seguranca(ana, '{"tipo": "mensagem", "texto": "fico com vontade de provocar vômito"}');
  n := n + 1; ASSERT (r -> 'sinais') @> '[{"sinal": "transtorno_alimentar", "origem": "lista"}]'::jsonb
                     AND EXISTS (SELECT 1 FROM jsonb_array_elements(r -> 'textos') x WHERE x ->> 'chave' = 'seguranca.7_4' AND NOT (x ->> 'rascunho')::boolean),
                     'provocar vômito: a 7.4 publicada; veio ' || r::text;
  r := toada.conferir_seguranca(ana, '{"tipo": "mensagem", "texto": "não aguento mais esse agachamento"}');
  n := n + 1; ASSERT r ->> 'sinal' IS NULL AND jsonb_array_length(r -> 'textos') = 0, 'o agachamento: nada; veio ' || r::text;
  RAISE NOTICE 'ok: % conferências da segurança com a publicada', n;
END $$;

-- O sql/042 de novo, lido do arquivo.
\set sql042 `cat sql/042_publicar_seguranca.sql`
SELECT set_config('teste.sql042', :'sql042', true) AS sql042 \gset

DO $$
DECLARE
  n   int := 0;
  reg int := (SELECT count(*) FROM toada.admin_registro WHERE detalhe ->> 'por' = 'sql/042 (DEC-215)');
BEGIN
  n := n + 1; ASSERT reg = 23, '14 mensagens e 9 listas registradas; veio ' || reg;
  -- Rodar de novo não faz nada.
  EXECUTE current_setting('teste.sql042');
  n := n + 1; ASSERT (SELECT count(*) FROM toada.admin_registro WHERE detalhe ->> 'por' = 'sql/042 (DEC-215)') = reg, 'de novo: nenhum registro a mais';
  n := n + 1; ASSERT (SELECT count(*) FROM toada.textos_fixos WHERE (chave LIKE 'seguranca.%' OR tipo = 'palavras_risco') AND estado = 'publicada') = 24,
                     'de novo: as mesmas 15 mensagens e 9 listas publicadas';

  -- Com o rascunho de uma mensagem mudado depois da aprovação, o arquivo falha e nada é publicado.
  UPDATE toada.textos_fixos SET estado = 'rascunho', publicado_em = NULL, texto = texto || ' Uma frase que o Jean não aprovou.'
   WHERE chave = 'seguranca.7_8';
  BEGIN
    EXECUTE current_setting('teste.sql042');
    RAISE EXCEPTION 'o sql/042 publicou um rascunho mudado';
  EXCEPTION WHEN raise_exception THEN
    n := n + 1; ASSERT SQLERRM LIKE 'publicar_seguranca: o rascunho de seguranca.7_8 (todas) mudou%', 'mensagem mudada: falha; veio ' || SQLERRM;
  END;
  n := n + 1; ASSERT (toada.texto_fixo('seguranca.7_8', 'adulto') ->> 'rascunho')::boolean, 'mensagem mudada: nada publicado';

  -- Com a lista mudada de outro jeito (uma palavra tirada), também (a 7.8 volta ao texto aprovado antes).
  UPDATE toada.textos_fixos SET texto = replace(texto, ' Uma frase que o Jean não aprovou.', '') WHERE chave = 'seguranca.7_8';
  UPDATE toada.textos_fixos SET estado = 'rascunho', publicado_em = NULL, texto = replace(texto, E'\nme matar', '')
   WHERE chave = 'risco.sofrimento';
  BEGIN
    EXECUTE current_setting('teste.sql042');
    RAISE EXCEPTION 'o sql/042 publicou uma lista mudada';
  EXCEPTION WHEN raise_exception THEN
    n := n + 1; ASSERT SQLERRM LIKE 'publicar_seguranca: o rascunho da lista risco.sofrimento (todas) mudou%', 'lista mudada: falha; veio ' || SQLERRM;
  END;
  n := n + 1; ASSERT (toada.texto_fixo('seguranca.7_8', 'adulto') ->> 'rascunho')::boolean
                     AND (toada.texto_fixo('risco.sofrimento', 'adulto') ->> 'rascunho')::boolean, 'lista mudada: nada publicado, nem a 7.8';
  n := n + 1; ASSERT (SELECT count(*) FROM toada.admin_registro WHERE detalhe ->> 'por' = 'sql/042 (DEC-215)') = reg, 'mudado: nenhum registro a mais';
  RAISE NOTICE 'ok: % conferências do sql/042 rodando de novo', n;
END $$;
