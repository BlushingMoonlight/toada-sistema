-- 028_codigo_barras.sql — O código de barras pelo Open Food Facts (PR 21b, DEC-184).
--
-- O que é: as funções do workflow 32 (Produto do código, C4): conferir o código (EAN-8, EAN-13, UPC-A e GTIN-14, com
--   o dígito verificador), procurar o produto na base própria, decidir se precisa perguntar ao Open Food Facts, gravar
--   a resposta dele como alimento (fonte off) ou o código sem produto, e mostrar o produto com a porção sugerida (a
--   última que a pessoa usou, senão a do rótulo). E a tabela consultas_off, o teto das perguntas ao Open Food Facts
--   (sem pessoa). As colunas do código na toada.alimentos e a toada.codigos_sem_produto já saíram no sql/026.
-- Quem usa: o workflow 32 (POST /produto { codigo }). O registro do produto é o do workflow 30 (POST /refeicao com a
--   origem codigo, sql/026). O teste é o testes/sql/codigo_barras.sql.
-- Pode rodar de novo: sim (IF NOT EXISTS, CREATE OR REPLACE).
-- Esquema: toada. Dono: toada_n8n. Nenhum dado de pessoa novo: o produto e o código sem produto não dizem quem leu; a
--   porção sugerida sai do que a pessoa já registrou (sql/026), e nada se lê sem o consentimento de saúde nem com a
--   conta à espera do responsável (toada.pode_gravar_saude).
-- Os dados do Open Food Facts são da Open Food Foundation e dos colaboradores, sob a licença ODbL 1.0 (o banco) e a
--   DbCL 1.0 (cada dado): a tela que mostra um produto dele mostra o crédito ("© Open Food Facts contributors", ODbL).
--   A base do Toada não é publicada; se um dia for, o que veio do Open Food Facts sai sob a ODbL (DEC-184).
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. O teto das perguntas ao Open Food Facts (sem pessoa)
-- ---------------------------------------------------------------------------------------------------------------
-- O Open Food Facts aceita 100 leituras de produto por minuto (tecnico.md, seção 5). O Toada pergunta no máximo 60 por
-- minuto, somando todas as pessoas; o resto espera ("ocupado"). Só a hora de cada pergunta, sem pessoa nem código.
CREATE TABLE IF NOT EXISTS toada.consultas_off (
  id  bigint       GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  em  timestamptz  NOT NULL DEFAULT now()
);
COMMENT ON TABLE  toada.consultas_off IS 'Quando o workflow 32 perguntou ao Open Food Facts, para o teto de 60 perguntas por minuto (o limite deles é 100, tecnico.md). Sem pessoa nem código. Sai depois de 1 hora (a própria toada.produto_do_codigo apaga).';
COMMENT ON COLUMN toada.consultas_off.id IS 'A pergunta.';
COMMENT ON COLUMN toada.consultas_off.em IS 'Quando foi feita.';
CREATE INDEX IF NOT EXISTS consultas_off_em ON toada.consultas_off (em);

-- ---------------------------------------------------------------------------------------------------------------
-- 2. As peças
-- ---------------------------------------------------------------------------------------------------------------
-- O código lido ou digitado: só dígitos (os espaços e os traços saem), 8, 12, 13 ou 14, com o dígito verificador certo
-- (GS1). O UPC-A de 12 vira o EAN-13 com o 0 na frente, e o GTIN-14 que começa por 0 vira o EAN-13, como o Open Food
-- Facts guarda. Inválido: vazio.
CREATE OR REPLACE FUNCTION toada.codigo_valido(p_texto text)
RETURNS text
LANGUAGE plpgsql IMMUTABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_c    text := regexp_replace(coalesce(left(p_texto, 40), ''), '[\s-]', '', 'g');
  v_n    integer;
  v_soma integer := 0;
  i      integer;
BEGIN
  IF v_c !~ '^[0-9]+$' THEN RETURN NULL; END IF;
  v_n := length(v_c);
  IF v_n NOT IN (8, 12, 13, 14) THEN RETURN NULL; END IF;
  -- Da direita para a esquerda, sem o verificador: pesos 3, 1, 3, 1...
  FOR i IN 1 .. v_n - 1 LOOP
    v_soma := v_soma + substr(v_c, v_n - i, 1)::integer * CASE WHEN i % 2 = 1 THEN 3 ELSE 1 END;
  END LOOP;
  IF (10 - v_soma % 10) % 10 <> substr(v_c, v_n, 1)::integer THEN RETURN NULL; END IF;
  IF v_c ~ '^0+$' THEN RETURN NULL; END IF;
  IF v_n = 12 THEN v_c := '0' || v_c; END IF;
  IF v_n = 14 AND left(v_c, 1) = '0' THEN v_c := substr(v_c, 2); END IF;
  RETURN v_c;
END
$fn$;
COMMENT ON FUNCTION toada.codigo_valido(text) IS 'Confere o código de barras (EAN-8, UPC-A, EAN-13, GTIN-14) pelo dígito verificador e devolve como o Open Food Facts guarda (o UPC-A com o 0 na frente); inválido devolve vazio.';

-- Um número dos nutrientes do Open Food Facts (por 100 g ou 100 ml), vezes o fator (1000 para os minerais, que lá vêm
-- em gramas). Texto que não é número, negativo ou acima do teto da coluna: vazio, nunca zero.
CREATE OR REPLACE FUNCTION toada.numero_off(p_nutrientes jsonb, p_chave text, p_fator numeric, p_teto numeric)
RETURNS numeric
LANGUAGE plpgsql IMMUTABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_t text := p_nutrientes ->> p_chave;
  v   numeric;
BEGIN
  IF jsonb_typeof(p_nutrientes -> p_chave) NOT IN ('number', 'string') OR v_t !~ '^\s*[0-9]+([.,][0-9]+)?\s*$' THEN RETURN NULL; END IF;
  v := replace(btrim(v_t), ',', '.')::numeric * p_fator;
  IF v < 0 OR v > p_teto THEN RETURN NULL; END IF;
  RETURN round(v, 2);
EXCEPTION WHEN OTHERS THEN RETURN NULL;
END
$fn$;
COMMENT ON FUNCTION toada.numero_off(jsonb, text, numeric, numeric) IS 'Lê um nutriente da resposta do Open Food Facts: o número vezes o fator, ou vazio quando falta, não é número ou passa do teto (nunca zero no lugar do vazio).';

-- O produto como a pessoa vê em C4: o nome, a marca, a tabela por porção, a porção sugerida (a última que a pessoa
-- registrou deste produto; senão a do rótulo; senão 100 g ou 100 ml), as medidas e o crédito do Open Food Facts. Sem
-- calorias à vista, só a proteína (toada.numeros_visiveis); o sódio em mg nunca sai, a lupa sai.
CREATE OR REPLACE FUNCTION toada.produto_vista(p_alimento bigint, p_pessoa uuid, p_sem_calorias boolean)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  a        toada.alimentos;
  v_med    text;
  v_q      numeric;
  v_ultima boolean := false;
  v_item   jsonb;
  v_porcao numeric;
BEGIN
  SELECT * INTO a FROM toada.alimentos WHERE id = p_alimento;
  IF NOT FOUND THEN RETURN NULL; END IF;
  SELECT m.gramas INTO v_porcao FROM toada.medidas_caseiras m WHERE m.alimento_id = a.id AND m.nome = 'porção';
  -- A última porção que a pessoa usou, se a medida ainda existe.
  SELECT i.medida, i.quantidade INTO v_med, v_q
    FROM toada.itens_refeicao i JOIN toada.refeicoes r ON r.id = i.refeicao_id
   WHERE i.pessoa_id = p_pessoa AND i.alimento_id = a.id
     AND (i.medida IN ('g', 'ml') OR EXISTS (SELECT 1 FROM toada.medidas_caseiras m WHERE m.alimento_id = a.id AND m.nome = i.medida))
   ORDER BY r.comida_em DESC, i.id DESC LIMIT 1;
  IF FOUND THEN v_ultima := true;
  ELSIF v_porcao IS NOT NULL THEN v_med := 'porção'; v_q := 1;
  ELSE v_med := CASE WHEN a.liquido THEN 'ml' ELSE 'g' END; v_q := 100;
  END IF;
  v_item := toada.item_calculado(a.id, v_med, v_q);
  RETURN jsonb_strip_nulls(jsonb_build_object(
    'alimento_id', a.id, 'codigo', a.codigo_barras, 'nome', a.nome, 'marca', a.marca, 'liquido', a.liquido,
    'fonte', CASE a.fonte WHEN 'off' THEN 'Open Food Facts' WHEN 'propria' THEN 'Rótulo' ELSE 'TACO' END,
    'porcao', CASE WHEN v_porcao IS NOT NULL THEN jsonb_build_object('nome', 'porção', 'gramas', v_porcao, 'rotulo', a.porcao_nome) END,
    'medidas', coalesce((SELECT jsonb_agg(jsonb_build_object('nome', m.nome, 'gramas', m.gramas) ORDER BY m.ordem)
                           FROM toada.medidas_caseiras m WHERE m.alimento_id = a.id), '[]'::jsonb),
    'sugestao', jsonb_build_object('medida', v_item ->> 'medida', 'quantidade', (v_item ->> 'quantidade')::numeric,
                                   'gramas', (v_item ->> 'gramas')::numeric, 'ultima', v_ultima),
    'numeros', toada.numeros_visiveis(jsonb_strip_nulls(jsonb_build_object(
                 'kcal', round((v_item ->> 'kcal')::numeric), 'proteina', (v_item ->> 'proteina')::numeric,
                 'carboidrato', (v_item ->> 'carboidrato')::numeric, 'gordura', (v_item ->> 'gordura')::numeric,
                 'incompleto', nullif(jsonb_strip_nulls(jsonb_build_object(
                   'kcal', CASE WHEN a.kcal IS NULL THEN true END, 'proteina', CASE WHEN a.proteina IS NULL THEN true END,
                   'carboidrato', CASE WHEN a.carboidrato IS NULL THEN true END, 'gordura', CASE WHEN a.gordura IS NULL THEN true END)), '{}'::jsonb))),
               p_sem_calorias),
    'por_100', toada.numeros_visiveis(jsonb_strip_nulls(jsonb_build_object('kcal', a.kcal, 'proteina', a.proteina,
                 'carboidrato', a.carboidrato, 'gordura', a.gordura)), p_sem_calorias),
    'lupa_sodio', a.lupa_sodio,
    'credito', CASE WHEN a.fonte = 'off' THEN 'Dados do produto: © Open Food Facts contributors, sob a licença ODbL.' END));
END
$fn$;
COMMENT ON FUNCTION toada.produto_vista(bigint, uuid, boolean) IS 'Um produto como a pessoa vê em C4: a tabela da porção sugerida (a última que ela usou, senão a do rótulo, senão 100 g ou 100 ml), por 100 g, as medidas, a lupa e o crédito do Open Food Facts. Sem calorias à vista, só a proteína; o sódio em mg nunca sai.';

-- ---------------------------------------------------------------------------------------------------------------
-- 3. Procurar e gravar (workflow 32)
-- ---------------------------------------------------------------------------------------------------------------
-- O primeiro passo do POST /produto: a base própria primeiro. O produto do Open Food Facts vale 90 dias; depois, o 32
-- pergunta de novo (o que já foi comido não muda: os números ficam copiados no item, sql/026). O código que o Open Food
-- Facts não conhece fica 7 dias sem nova pergunta (toada.codigos_sem_produto). Com o teto de 60 perguntas por minuto
-- cheio, o produto velho serve; sem ele, "ocupado".
CREATE OR REPLACE FUNCTION toada.produto_do_codigo(p_pessoa uuid, p_codigo text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_m    text := toada.pode_gravar_saude(p_pessoa);
  v_c    text := toada.codigo_valido(p_codigo);
  v_sem  boolean;
  a      toada.alimentos;
  v_tem  boolean;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  IF v_c IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'codigo_invalido'); END IF;
  v_sem := coalesce((toada.restricoes(p_pessoa) ->> 'sem_calorias_a_vista')::boolean, true);
  SELECT * INTO a FROM toada.alimentos WHERE codigo_barras = v_c;
  v_tem := FOUND;
  IF v_tem AND (a.fonte <> 'off' OR a.atualizado_em > now() - interval '90 days') THEN
    RETURN jsonb_build_object('ok', true, 'achado', true, 'produto', toada.produto_vista(a.id, p_pessoa, v_sem));
  END IF;
  IF NOT v_tem THEN
    UPDATE toada.codigos_sem_produto SET ultimo_em = now(), vezes = vezes + 1
     WHERE codigo_barras = v_c AND primeiro_em > now() - interval '7 days';   -- os 7 dias contam da última pergunta ao OFF
    IF FOUND THEN RETURN jsonb_build_object('ok', true, 'achado', false, 'codigo', v_c); END IF;
  END IF;
  -- O teto: uma pergunta de cada vez na conta (a trava da tabela), 60 por minuto no total.
  LOCK TABLE toada.consultas_off IN SHARE ROW EXCLUSIVE MODE;
  DELETE FROM toada.consultas_off WHERE em < now() - interval '1 hour';
  IF (SELECT count(*) FROM toada.consultas_off WHERE em > now() - interval '1 minute') >= 60 THEN
    IF v_tem THEN RETURN jsonb_build_object('ok', true, 'achado', true, 'produto', toada.produto_vista(a.id, p_pessoa, v_sem)); END IF;
    RETURN jsonb_build_object('ok', false, 'motivo', 'ocupado');
  END IF;
  INSERT INTO toada.consultas_off DEFAULT VALUES;
  RETURN jsonb_build_object('ok', true, 'buscar', true, 'codigo', v_c);
END
$fn$;
COMMENT ON FUNCTION toada.produto_do_codigo(uuid, text) IS 'Workflow 32 (POST /produto, C4), o primeiro passo: confere o código e procura na base própria; o produto do Open Food Facts vale 90 dias, o código sem produto, 7. Quando precisa perguntar ao Open Food Facts, devolve buscar (até 60 perguntas por minuto; cheio, o produto velho ou "ocupado"). Recusa sem o consentimento de saúde e com a conta à espera do responsável.';

-- O segundo passo: a resposta do Open Food Facts (o código HTTP e o corpo; 0 quando nem respondeu). Achou com a tabela:
-- grava ou atualiza o alimento (fonte off; o produto de outra fonte com o mesmo código nunca é trocado) e a porção do
-- rótulo como a medida "porção". Não achou, ou achou sem tabela: o código sem produto. Fora do ar: o produto velho,
-- se houver, ou "fora_do_ar" (nada se grava).
CREATE OR REPLACE FUNCTION toada.gravar_produto_off(p_pessoa uuid, p_codigo text, p_status integer, p_resposta jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_m     text := toada.pode_gravar_saude(p_pessoa);
  v_c     text := toada.codigo_valido(p_codigo);
  v_sem   boolean;
  v_p     jsonb;
  v_n     jsonb;
  v_id    bigint;
  v_nome  text;
  v_marca text;
  v_liq   boolean;
  v_kcal  numeric;
  v_prot  numeric;
  v_carb  numeric;
  v_gord  numeric;
  v_porc  numeric;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  IF v_c IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'codigo_invalido'); END IF;
  v_sem := coalesce((toada.restricoes(p_pessoa) ->> 'sem_calorias_a_vista')::boolean, true);
  v_p := CASE WHEN jsonb_typeof(p_resposta) = 'object' AND jsonb_typeof(p_resposta -> 'product') = 'object' THEN p_resposta -> 'product' END;

  IF p_status = 200 AND p_resposta ->> 'status' = '1' AND v_p IS NOT NULL THEN
    v_n := CASE WHEN jsonb_typeof(v_p -> 'nutriments') = 'object' THEN v_p -> 'nutriments' ELSE '{}'::jsonb END;
    v_kcal := coalesce(toada.numero_off(v_n, 'energy-kcal_100g', 1, 1000), round(toada.numero_off(v_n, 'energy-kj_100g', 1, 4184) / 4.184, 1));
    v_prot := toada.numero_off(v_n, 'proteins_100g', 1, 100);
    v_carb := toada.numero_off(v_n, 'carbohydrates_100g', 1, 100);
    v_gord := toada.numero_off(v_n, 'fat_100g', 1, 100);
    IF v_kcal IS NOT NULL OR v_prot IS NOT NULL THEN
      v_nome := left(btrim(regexp_replace(coalesce(nullif(btrim(v_p ->> 'product_name_pt'), ''), nullif(btrim(v_p ->> 'product_name'), ''),
                                                   'Produto ' || v_c), '\s+', ' ', 'g')), 200);
      v_marca := nullif(left(btrim(split_part(coalesce(v_p ->> 'brands', ''), ',', 1)), 120), '');
      v_liq := coalesce(v_p ->> 'nutrition_data_per', '') = '100ml'
               OR lower(coalesce(v_p ->> 'product_quantity_unit', '')) = 'ml' OR lower(coalesce(v_p ->> 'serving_quantity_unit', '')) = 'ml';
      v_porc := toada.numero_off(v_p, 'serving_quantity', 1, 3000);
      IF v_porc IS NOT NULL AND v_porc < 1 THEN v_porc := NULL; END IF;
      INSERT INTO toada.alimentos (fonte, codigo_barras, nome, marca, kcal, proteina, carboidrato, gordura, fibra, sodio, calcio,
                                   ferro, potassio, magnesio, zinco, liquido, porcao_g, porcao_nome)
      VALUES ('off', v_c, v_nome, v_marca, round(v_kcal, 1), round(v_prot, 1), round(v_carb, 1), round(v_gord, 1),
              round(toada.numero_off(v_n, 'fiber_100g', 1, 100), 1), round(toada.numero_off(v_n, 'sodium_100g', 1000, 50000), 1),
              round(toada.numero_off(v_n, 'calcium_100g', 1000, 50000), 1), round(toada.numero_off(v_n, 'iron_100g', 1000, 500), 2),
              round(toada.numero_off(v_n, 'potassium_100g', 1000, 50000), 1), round(toada.numero_off(v_n, 'magnesium_100g', 1000, 50000), 1),
              round(toada.numero_off(v_n, 'zinc_100g', 1000, 500), 2), v_liq, round(v_porc, 1),
              nullif(left(btrim(coalesce(v_p ->> 'serving_size', '')), 60), ''))
      ON CONFLICT (codigo_barras) DO UPDATE
        SET nome = EXCLUDED.nome, marca = EXCLUDED.marca, kcal = EXCLUDED.kcal, proteina = EXCLUDED.proteina,
            carboidrato = EXCLUDED.carboidrato, gordura = EXCLUDED.gordura, fibra = EXCLUDED.fibra, sodio = EXCLUDED.sodio,
            calcio = EXCLUDED.calcio, ferro = EXCLUDED.ferro, potassio = EXCLUDED.potassio, magnesio = EXCLUDED.magnesio,
            zinco = EXCLUDED.zinco, liquido = EXCLUDED.liquido, porcao_g = EXCLUDED.porcao_g, porcao_nome = EXCLUDED.porcao_nome,
            atualizado_em = now()
        WHERE toada.alimentos.fonte = 'off'
      RETURNING id INTO v_id;
      IF v_id IS NULL THEN
        -- O código já é de um produto de outra fonte (o rótulo conferido): ele fica como está.
        SELECT id INTO v_id FROM toada.alimentos WHERE codigo_barras = v_c;
      ELSE
        DELETE FROM toada.medidas_caseiras WHERE alimento_id = v_id AND fonte = 'rotulo';
        IF v_porc IS NOT NULL THEN
          INSERT INTO toada.medidas_caseiras (alimento_id, nome, gramas, ordem, fonte) VALUES (v_id, 'porção', round(v_porc, 1), 1, 'rotulo');
        END IF;
        DELETE FROM toada.codigos_sem_produto WHERE codigo_barras = v_c;
      END IF;
      RETURN jsonb_build_object('ok', true, 'achado', true, 'produto', toada.produto_vista(v_id, p_pessoa, v_sem));
    END IF;
  END IF;

  IF p_status = 404 OR (p_status = 200 AND jsonb_typeof(p_resposta) = 'object' AND p_resposta ? 'status') THEN
    -- Não achou, ou achou sem a tabela: a próxima leitura não pergunta de novo por 7 dias (contados desta pergunta,
    -- no primeiro_em). O produto velho, se houver, continua valendo e ganha mais 90 dias, para não gastar o teto a
    -- cada leitura.
    SELECT id INTO v_id FROM toada.alimentos WHERE codigo_barras = v_c;
    IF v_id IS NOT NULL THEN
      UPDATE toada.alimentos SET atualizado_em = now() WHERE id = v_id AND fonte = 'off';
      RETURN jsonb_build_object('ok', true, 'achado', true, 'produto', toada.produto_vista(v_id, p_pessoa, v_sem));
    END IF;
    INSERT INTO toada.codigos_sem_produto (codigo_barras) VALUES (v_c)
    ON CONFLICT (codigo_barras) DO UPDATE SET primeiro_em = now(), ultimo_em = now(), vezes = toada.codigos_sem_produto.vezes + 1;
    RETURN jsonb_build_object('ok', true, 'achado', false, 'codigo', v_c);
  END IF;

  -- Fora do ar (sem resposta, 429, 5xx, resposta estranha): nada se grava.
  SELECT id INTO v_id FROM toada.alimentos WHERE codigo_barras = v_c;
  IF v_id IS NOT NULL THEN RETURN jsonb_build_object('ok', true, 'achado', true, 'produto', toada.produto_vista(v_id, p_pessoa, v_sem)); END IF;
  RETURN jsonb_build_object('ok', false, 'motivo', 'fora_do_ar');
END
$fn$;
COMMENT ON FUNCTION toada.gravar_produto_off(uuid, text, integer, jsonb) IS 'Workflow 32 (POST /produto, C4), o segundo passo: grava a resposta do Open Food Facts. Com a tabela, o alimento (fonte off, por 100 g ou 100 ml; o sódio e os minerais de g para mg; o que falta fica vazio) e a porção do rótulo; sem produto ou sem tabela, o código sem produto (7 dias); fora do ar, o produto velho ou "fora_do_ar". Nunca troca um produto de outra fonte.';

-- ---------------------------------------------------------------------------------------------------------------
-- 4. Ninguém de fora: o app só chega ao banco pelo n8n (DEC-098)
-- ---------------------------------------------------------------------------------------------------------------
REVOKE ALL ON TABLE toada.consultas_off FROM PUBLIC;
REVOKE ALL ON FUNCTION toada.codigo_valido(text), toada.numero_off(jsonb, text, numeric, numeric),
  toada.produto_vista(bigint, uuid, boolean), toada.produto_do_codigo(uuid, text),
  toada.gravar_produto_off(uuid, text, integer, jsonb) FROM PUBLIC;
