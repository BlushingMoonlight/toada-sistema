-- testes/sql/instrucoes_sem_calorias.sql — O teste do sql/035 (DEC-197): as instruções da Dani em rascunho, de adulto
-- e de 14 a 17, com a regra das calorias na segurança e sem a linha antiga; a de adulto, publicada depois (sql/036).
--
-- O que é: numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com ROLLBACK). Sem pessoa nenhuma.

DO $$
DECLARE
  n int := 0;
  a text := toada.instrucoes_dani('dani.instrucoes', 'adulto', true) ->> 'texto';
  j text := toada.instrucoes_dani('dani.instrucoes', '14_17', true) ->> 'texto';
BEGIN
  n := n + 1; ASSERT a LIKE '%campo ve_calorias do bloco <pessoa> é false (na gestação%', 'adulto: a regra das calorias, pelo nome do campo';
  n := n + 1; ASSERT a LIKE '%nem para recusar. Se a pessoa perguntar quanto comer, diga que quem acompanha isso é o pré-natal%', 'adulto: o que dizer no lugar';
  n := n + 1; ASSERT a LIKE '%nem palavra derivada (como "calórico")%' AND j LIKE '%nem palavra derivada (como "calórico")%', 'as palavras derivadas, nas duas faixas';
  n := n + 1; ASSERT a NOT LIKE '%metas de proteína e de água%' AND a LIKE '%as metas que o bloco <pessoa> traz%', 'adulto: só as metas que o bloco traz';
  n := n + 1; ASSERT position('SEGURANÇA' IN a) < position('ve_calorias do bloco <pessoa> é false (na gestação' IN a)
                 AND position('ve_calorias do bloco <pessoa> é false (na gestação' IN a) < position('PROPOSTAS' IN a), 'adulto: a regra está na segurança';
  n := n + 1; ASSERT a NOT LIKE '%diz que a pessoa não vê calorias%', 'adulto: a linha antiga saiu';
  n := n + 1; ASSERT a LIKE '%Quando o campo ve_calorias do bloco <pessoa> é false, nunca proponha meta de calorias.%', 'adulto: a proposta sem calorias continua';
  n := n + 1; ASSERT (SELECT count(*) FROM regexp_matches(a, 've_calorias', 'g')) = 2, 'adulto: a regra entrou uma vez só';
  n := n + 1; ASSERT j LIKE '%- Nada de calorias: não diga nenhum número de calorias, nem quanto a mais por dia, nem uma faixa%', '14 a 17: a regra nova';
  n := n + 1; ASSERT j LIKE '%indique o pediatra ou um nutricionista.%', '14 a 17: o que dizer no lugar';
  n := n + 1; ASSERT j NOT LIKE '%nunca diga um número de calorias e nunca proponha%', '14 a 17: a linha antiga saiu';
  -- O sql/035 só trocou o rascunho; a de adulto saiu publicada depois, pelo sql/036 (o passo 4), e a de 14 a 17 segue em rascunho.
  n := n + 1; ASSERT (SELECT count(*) FROM toada.textos_fixos WHERE chave = 'dani.instrucoes' AND faixa = '14_17' AND estado = 'rascunho') = 1
                 AND (SELECT count(*) FROM toada.textos_fixos WHERE chave = 'dani.instrucoes' AND faixa = 'adulto') = 1, 'uma versão por faixa';
  n := n + 1; ASSERT toada.instrucoes_dani('dani.instrucoes', 'adulto') ->> 'texto' = a, 'adulto: o texto trocado é o publicado';
  n := n + 1; ASSERT (SELECT count(*) FROM toada.admin_registro WHERE evento = 'texto_rascunho' AND detalhe ->> 'por' = 'sql/035 (DEC-197)') = 2, 'o registro das duas trocas';
  RAISE NOTICE 'ok: % conferências das instruções sem calorias', n;
END $$;
