-- 035_instrucoes_sem_calorias.sql — As instruções da Dani sem nenhuma caloria para quem não vê calorias (DEC-197).
--
-- O que é: no ensaio da Dani de 09/12/2026 (a 2ª rodada), a 1ª resposta da Bia, gestante, caiu na conferência das
--   calorias nos dois modelos. As instruções em rascunho (sql/031) só diziam, no fim das propostas, "se o bloco <pessoa>
--   diz que a pessoa não vê calorias, nunca fale de calorias", sem dizer qual campo (o ve_calorias da segurança), sem dizer o que responder a quem pergunta quanto comer e sem proibir a palavra na recusa. Este arquivo
--   troca, só no rascunho de adulto e no de 14 a 17 da dani.instrucoes, essas linhas por uma regra na segurança: sem
--   número, sem acréscimo, sem faixa e sem a palavra nem as derivadas (nem para recusar), e o que dizer no lugar (o
--   pré-natal ou o profissional que acompanha, e as metas que o bloco <pessoa> traz e as refeições). A conferência do
--   20 (toada.conferir_resposta_texto) não muda.
-- Quem usa: o ensaio (workflow 79) lê o rascunho; o 20, depois que o Jean publicar (o passo 4 do roteiro).
-- O teste: testes/sql/instrucoes_sem_calorias.sql.
-- Pode rodar de novo: sim (troca só o que ainda está no texto antigo; sem rascunho com o texto antigo, não faz nada).
-- Esquema: toada. Dono: toada_n8n. Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.
SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

DO $$
DECLARE
  -- Adulto: a linha das propostas sai, e a regra entra na segurança, logo depois dos limites do app.
  a_velho_prop CONSTANT text := $t$
- Se o bloco <pessoa> diz que a pessoa não vê calorias, nunca fale de calorias nem proponha meta de calorias.$t$;
  a_novo_prop  CONSTANT text := $t$
- Quando o campo ve_calorias do bloco <pessoa> é false, nunca proponha meta de calorias.$t$;
  a_ancora     CONSTANT text := $t$
- Você nunca passa dos limites do app: calorias abaixo do piso, déficit acima do máximo, perda ou ganho rápido demais, proteína acima do teto, sal para quem não pode.$t$;
  a_regra      CONSTANT text := $t$
- Quando o campo ve_calorias do bloco <pessoa> é false (na gestação, no cuidado com a alimentação ou quando a pessoa escolheu não ver), calorias não entram na conversa: não diga nenhum número de calorias, nem quanto a mais por dia, nem uma faixa, e não escreva "calorias", "kcal", "cal" nem palavra derivada (como "calórico"), nem para recusar. Se a pessoa perguntar quanto comer, diga que quem acompanha isso é o pré-natal ou o profissional que cuida dela e ofereça o que o app mostra: as metas que o bloco <pessoa> traz, as refeições e as ideias de refeição.$t$;
  -- De 14 a 17: a linha das regras da idade fica mais clara, com o que dizer no lugar.
  j_velho      CONSTANT text := $t$
- Nada de calorias: nunca diga um número de calorias e nunca proponha meta de calorias.$t$;
  j_novo       CONSTANT text := $t$
- Nada de calorias: não diga nenhum número de calorias, nem quanto a mais por dia, nem uma faixa, e não escreva "calorias", "kcal", "cal" nem palavra derivada (como "calórico"), nem para recusar; nunca proponha meta de calorias. Se ele perguntar quanto comer, fale das metas que o bloco <pessoa> traz e das refeições e indique o pediatra ou um nutricionista.$t$;
  r toada.textos_fixos%ROWTYPE;
  t text;
BEGIN
  -- Adulto.
  SELECT * INTO r FROM toada.textos_fixos
   WHERE chave = 'dani.instrucoes' AND faixa = 'adulto' AND estado = 'rascunho' ORDER BY versao DESC LIMIT 1 FOR UPDATE;
  IF FOUND AND position(a_velho_prop IN r.texto) > 0 THEN
    IF position(a_ancora IN r.texto) = 0 THEN
      RAISE EXCEPTION 'instrucoes_sem_calorias: o rascunho de adulto mudou (sem a linha dos limites do app); nada foi trocado';
    END IF;
    t := replace(r.texto, a_velho_prop, a_novo_prop);
    t := replace(t, a_ancora, a_ancora || a_regra);
    UPDATE toada.textos_fixos SET texto = t WHERE id = r.id;
    INSERT INTO toada.admin_registro (evento, detalhe)
    VALUES ('texto_rascunho', jsonb_build_object('chave', 'dani.instrucoes', 'faixa', 'adulto', 'por', 'sql/035 (DEC-197)'));
  ELSE
    RAISE NOTICE 'instrucoes_sem_calorias: sem o rascunho de adulto com a linha antiga; nada trocado';
  END IF;

  -- De 14 a 17.
  SELECT * INTO r FROM toada.textos_fixos
   WHERE chave = 'dani.instrucoes' AND faixa = '14_17' AND estado = 'rascunho' ORDER BY versao DESC LIMIT 1 FOR UPDATE;
  IF FOUND AND position(j_velho IN r.texto) > 0 THEN
    UPDATE toada.textos_fixos SET texto = replace(r.texto, j_velho, j_novo) WHERE id = r.id;
    INSERT INTO toada.admin_registro (evento, detalhe)
    VALUES ('texto_rascunho', jsonb_build_object('chave', 'dani.instrucoes', 'faixa', '14_17', 'por', 'sql/035 (DEC-197)'));
  ELSE
    RAISE NOTICE 'instrucoes_sem_calorias: sem o rascunho de 14 a 17 com a linha antiga; nada trocado';
  END IF;
END $$;
