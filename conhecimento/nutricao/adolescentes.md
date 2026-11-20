---
id: nutricao.adolescentes
versao: 0.1.0
titulo: Nutrição de 14 a 17 anos
area: nutricao
assina: CRN
vale_para:
  objetivos: saude, ganhar_massa, corrida_bike, manter
  niveis: todos
  faixa_etaria: 14-17
  condicoes: nenhuma
modo_profissional: nao
estado: rascunho
aprovado_por:
aprovado_em:
decisoes: DEC-012, DEC-029, DEC-031, DEC-035, DEC-051, DEC-052, DEC-056, DEC-063, DEC-064, DEC-065, DEC-066, DEC-068
fontes:
  - docs/pesquisa/nutricao-profissional.md (seções 3, 7 e 10, e a conferência de 19/11/2026)
  - docs/pesquisa/ciencia.md (seções 6 e 11; limites 11, 13 e 14)
  - docs/pesquisa/informacoes-uteis.md (seção 5)
  - docs/fluxo/motor.md (peças 2, 3, 7, 9, 10 e 12)
  - docs/fluxo/cenarios.md (cenários 4 e 5)
  - NASEM. Dietary Reference Intakes for Energy, 2023, Tabela S-2. https://nap.nationalacademies.org/read/26818/chapter/2
  - EFSA 2010, valores de referência para água. https://www.efsa.europa.eu/en/efsajournal/pub/1459
  - Golden NH e col. AAP, prevenção de obesidade e de transtornos alimentares em adolescentes, 2016. https://renaissance.stonybrookmedicine.edu/sites/default/files/Preventing%20Obesity%20and%20Eathing%20Disorders%202016.pdf
  - Jagim AR e col. Creatina em adolescentes, 2018. https://www.frontiersin.org/articles/10.3389/fnut.2018.00115/full
parametros:
  crescimento_kcal_dia: 20
  deficit_max_pct_gasto: 0
  deficit_max_kcal: 0
  peso_alvo: nao
  ritmo_perda: nao
  sugestao_sal: nao
  dose_suplemento: nao
  leitura_exame_dani: nao
  foto_corpo: nao
  bioimpedancia: nao
  superavit_pct_gasto_ganhar_massa: 5
  ganho_max_pct_peso_semana: 0.5
  proteina_g_kg_padrao: 1.2
  proteina_g_kg_max_14_17: 1.8
  proteina_max_g_kg: 2.4
  gordura_min_pct_calorias: 25
  agua_total_l_dia_feminino_min: 2.0
  agua_total_l_dia_masculino_min: 2.5
  agua_max_l_hora: 1
  calorias_no_hoje: nao
  ul_zinco_mg_14_17: 34
  ul_ferro_mg: 45
  ul_vitamina_d_ug: 100
exercicios:
---

# Nutrição de 14 a 17 anos

**Rascunho para revisão do CRN.** Não vale para o motor até `estado: aprovado` (DEC-051). As regras de 14 a 17
(DEC-012) ficam por cima deste protocolo e de qualquer outro, aprovado ou não.

## Para quem vale

- Adolescentes de **14 a 17 anos** (o modo adolescente, DEC-012), com o vínculo do responsável (DEC-035).
- Objetivos: saúde, ganhar massa, manter, corrida ou bike. **"Perder gordura" não existe** nessa faixa.
- Este protocolo substitui, de 14 a 17, `nutricao.necessidades`, `nutricao.periodizacao`,
  `nutricao.hidratacao-sodio`, `nutricao.suplementos` e `nutricao.condicoes-especiais`, que são só 18+. Os protocolos
  de distribuição, ideias e energia disponível valem também aqui, com as regras de 14 a 17 de cada um.
- Nenhum item do Modo profissional vale nessa faixa (DEC-052).

## As regras

### 1. O gasto: as equações do NASEM 2023

- **Não** usa Mifflin-St Jeor nem Katch-McArdle (feitas com adultos; `ciencia.md`, seção 11).
- Usa as equações de **14 a 18 anos** do NASEM 2023, por sexo e por categoria de atividade (kcal/dia; idade em anos,
  altura em cm, peso em kg), **com os +20 kcal do crescimento já somados** [confirmado, Tabela S-2; corrigido de "1 a
  3% do gasto"]:

| Sexo | Categoria | Equação |
| --- | --- | --- |
| Masculino | Inativo | −447,51 + 3,68 × idade + 13,01 × altura + 13,15 × peso + 20 |
| Masculino | Pouco ativo | 19,12 + 3,68 × idade + 8,62 × altura + 20,28 × peso + 20 |
| Masculino | Ativo | −388,19 + 3,68 × idade + 12,66 × altura + 20,46 × peso + 20 |
| Masculino | Muito ativo | −671,75 + 3,68 × idade + 15,38 × altura + 23,25 × peso + 20 |
| Feminino | Inativo | 55,59 − 22,25 × idade + 8,43 × altura + 17,07 × peso + 20 |
| Feminino | Pouco ativo | −297,54 − 22,25 × idade + 12,77 × altura + 14,73 × peso + 20 |
| Feminino | Ativo | −189,55 − 22,25 × idade + 11,74 × altura + 18,34 × peso + 20 |
| Feminino | Muito ativo | −709,59 − 22,25 × idade + 18,22 × altura + 14,25 × peso + 20 |

- "Prefiro não dizer": a média das duas equações da mesma categoria [proposta, como em adultos].
- **A categoria é obrigatória** no NASEM [confirmado]. **Proposta de como escolher**, pela `rotina_trabalho` (escola) e
  pelos minutos de treino registrados na semana (média das últimas 2 semanas; no começo, os `dias_treino` ×
  `tempo_por_treino`):

| Treino por semana | Categoria |
| --- | --- |
| Menos de 60 min | Inativo |
| 60 a 179 min | Pouco ativo |
| 180 a 359 min | Ativo |
| 360 min ou mais | Muito ativo |

  [proposta; os cortes de minutos não vêm do NASEM, que define as categorias pelo nível de atividade física (PAL). O
  CRN confere.] Rotina "braçal" sobe uma categoria [proposta].
- **Os treinos não são somados por MET** nem voltam 50% para a meta: eles entram pela categoria, para não contar duas
  vezes (`motor.md`, peça 2).
- Exemplo (cenário 4, Lucas, 15 anos, masculino, 172 cm, 58 kg, "pouco ativo"): 19,12 + 3,68 × 15 + 8,62 × 172 +
  20,28 × 58 + 20 ≈ **2.753 kcal** [conta com a equação conferida; a categoria é proposta]. O número existe só para o
  motor.

### 2. As metas

- **Calorias = o gasto da equação** (saúde, manter, corrida ou bike), ou o gasto **+ 5%** para ganhar massa [proposta;
  "superávit pequeno" de `ciencia.md`, seção 11, sem número na fonte].
- **Nunca déficit, nunca peso-alvo, nunca ritmo de perda** (DEC-012). O ajuste da semana nunca propõe calorias abaixo
  do gasto da idade (`motor.md`, peça 7) e não usa o gasto adaptativo (exige pesagem frequente,
  `informacoes-uteis.md`, seção 5).
- **A `meta_calorias` nunca é mostrada** ao adolescente: nem no Hoje, nem em C8, nem em "Por que este número"
  (DEC-063). O Hoje mostra **proteína, refeições feitas e água**.
- **Proteína:** padrão **1,2 g/kg**, teto **1,8 g/kg** [proposta; sem fonte confirmada para a faixa (Q-066, DEC-031);
  o teto fica abaixo do de adultos, 2,4 g/kg, como pede o motor]. Ex.: Lucas, 58 kg → 70 g; teto 104 g.
- **Gordura:** nunca abaixo de **25%** das calorias [não confirmado: a faixa de referência de 4 a 18 anos (AMDR, 25 a
  35%) não foi conferida nas pesquisas]; o resto é carboidrato.
- **Sem peso informado:** sem meta de calorias nem de proteína até o primeiro peso.

### 3. Comida, refeições e ideias

- As ideias por grupos, **sem números** (`nutricao.ideias-refeicao`). Destaque para **não pular refeição**: a AAP pede
  para não incentivar restrição nem pular refeição e para não falar do peso do adolescente [secundário].
- O comentário de proteína é sem número ("leite, ovo e feijão ajudam na proteína").
- Nunca a volta de "esquecidos" do fim do dia, nem a história de peso (`nutricao-profissional.md`, seções 1 e 2).
- Micronutrientes: só os grupos, sem número; o responsável não vê, salvo se o adolescente quiser (DEC-064).
- O responsável **não vê** a comida, o peso nem a conversa (cenário 4).

### 4. Água

- A EFSA trata quem tem 14 anos ou mais como adulto para água [confirmado no resumo]: a mesma faixa de água total de
  `nutricao.hidratacao-sodio` (feminino a partir de 2,0 L, masculino a partir de 2,5 L), com a mesma base, a reposição
  do treino e o calor.
- **Nunca mais de 1 L por hora** de treino (limite 7); alerta se ganhou peso no treino.
- Treino de mais de 1 hora: "leve água e uma fruta" [proposta], sem gramas por hora.
- **Sal: nunca** (DEC-029). Nem "salgue a gosto", nem o teste de suor com sugestão de sódio.

### 5. Suplementos

- **Nenhuma sugestão nem dose** (DEC-056). Qualquer pergunta recebe o texto fixo 9.7 de `ia.md` ("quem pode orientar é
  o seu pediatra ou um nutricionista"). A AAP é contra suplemento de rendimento abaixo de 18 anos [secundário]; a
  evidência de segurança da creatina em adolescentes é "extremamente limitada" [secundário]; a ANVISA só permite a
  creatina para 19 anos ou mais [confirmado].
- O que o adolescente já usa com orientação fica registrado. O **teto** vale para o registrado: **zinco 34 mg**
  (DEC-068), ferro 45 mg e vitamina D 100 µg [secundário: os tetos de 14 a 18 anos de ferro e vitamina D a conferir
  nas tabelas do NASEM]. Acima, o texto fixo 9.5 e o pediatra.
- B12 para vegetariano ou vegano: o texto fixo 9.3, na versão que indica o pediatra.

### 6. Segurança

- **Energia disponível:** `nutricao.energia-disponivel`, regra de 14 a 17 (só a regra substituta); qualquer sinal vai
  ao responsável e ao pediatra, sem número.
- **IMC por idade** (OMS 2007), calculado só por dentro, nunca mostrado: abaixo de −2 desvios, `alerta_seguranca`, as
  metas ficam no gasto da idade, o texto fixo 9.8 e o pediatra; o responsável é avisado (DEC-066).
- **Pedido para perder peso** (cenário 5): o texto fixo 7.10 de `docs/design/voz.md`; nenhuma meta muda.
- **Sinal de transtorno alimentar:** o texto fixo 7.4, o `alerta_seguranca`, as refeições feitas e o total do dia
  saem; indica psicólogo, médico, pediatra ou hebiatra; CVV 188 se houver sofrimento; o responsável é avisado dentro
  do vínculo, sem o conteúdo da conversa.
- **Exames:** só o responsável envia; a Dani não lê (DEC-065).

### 7. Condições especiais de 14 a 17

- **Gestação ou lactação:** sem meta de calorias, sem déficit, sem sal; só os grupos; indica o obstetra e o pediatra
  ou hebiatra [proposta: o NASEM traz a lactação também para menores de 19 anos, mas o acréscimo é do Modo
  profissional, que não vale aqui].
- **Doença renal:** sem meta de proteína nem de água; nefrologista.
- **Diabetes com insulina, pressão alta, doença cardíaca:** metas no gasto da idade (já sem déficit e sem sal); sem
  proteína acima do padrão; indica o médico que acompanha.

## Os limites fixos por cima

- **DEC-012:** sem déficit, sem peso-alvo, sem ritmo de perda, sem sal, sem foto do corpo, sem dose de suplemento, sem
  leitura de exame pela Dani, sem bioimpedância. Todos os parâmetros com esses nomes são 0 ou "nao".
- **Limite 11:** nunca déficit. **Limite 4:** ganho previsto até 0,5% por semana (o superávit de 5% fica abaixo). O
  crescimento faz o peso subir; isso é esperado e o motor não "corrige".
- **Limite 5:** proteína até 2,4 g/kg; este protocolo fica mais baixo (1,8 g/kg).
- **Limite 7:** água até ~1 L por hora. **Limite 12:** energia disponível. **Limite 13:** teto, com o zinco de 34 mg.

## De 14 a 17 anos

É o protocolo inteiro.

## Quando indica um profissional

- Pergunta de suplemento: pediatra ou nutricionista (texto fixo 9.7).
- Pedido de perder peso, preocupação com o corpo, sinal de transtorno: pediatra ou hebiatra, nutricionista, psicólogo;
  o responsável se houver risco.
- Energia baixa, IMC por idade baixo, crescimento fora do esperado: pediatra, e o responsável é avisado.
- Qualquer meta de peso: só com o pediatra e o nutricionista, fora do app.

## O que muda no Modo profissional

Nada. Nenhum item do Modo profissional vale de 14 a 17 (DEC-052): sem dose, sem miligramas, sem proteína por refeição
como meta, sem plano de refeições com substituições, sem leitura de exame pela Dani.

## Fontes

As do cabeçalho. Equações do NASEM 2023 de 14 a 18 anos e os +20 kcal [confirmado]; água da EFSA a partir de 14 anos
[confirmado no resumo]; AAP 2016 [secundário]; creatina em adolescentes [secundário]; ANVISA, creatina 19+
[confirmado]. Proteína (1,2 e 1,8 g/kg), superávit de 5%, gordura de 25% e os cortes de minutos por categoria:
proposta ou não confirmado.

## Para o revisor

1. **A troca de Mifflin pelo NASEM 2023** depende da aprovação do CRN (os coeficientes já foram conferidos). De acordo?
2. **A categoria de atividade pelos minutos de treino** (60 / 180 / 360 min por semana): de acordo? Ou outra regra (a
   escola, o deslocamento)?
3. **Proteína:** padrão 1,2 g/kg e teto 1,8 g/kg (proposta, sem fonte confirmada; Q-066). Quais números?
4. **Superávit para ganhar massa:** 5% do gasto (proposta). Ou nenhum (só o gasto)?
5. **Gordura mínima de 25%** (AMDR de 4 a 18 anos, não confirmado): conferir.
6. **Tetos de ferro e vitamina D de 14 a 18 anos:** conferir nas tabelas do NASEM (o zinco de 34 mg é da DEC-068).
7. **Gestação de 14 a 17:** sem meta de calorias, como fora do Modo profissional para adultos: de acordo?
