---
id: nutricao.energia-disponivel
versao: 0.1.1
titulo: Energia disponível baixa
area: nutricao
assina: CRN
vale_para:
  objetivos: todos
  niveis: todos
  faixa_etaria: 18+, 14-17
  condicoes: nenhuma
modo_profissional: nao
estado: rascunho
aprovado_por:
aprovado_em:
decisoes: DEC-012, DEC-035, DEC-051, DEC-055, DEC-062, DEC-066, DEC-068, DEC-081
fontes:
  - docs/pesquisa/nutricao-profissional.md (seção 10)
  - docs/pesquisa/ciencia.md (limite 12)
  - docs/fluxo/motor.md (peças 7 e 9)
  - docs/fluxo/ia.md (seções 7 e 9.6)
  - docs/fluxo/cenarios.md (cenários 9, 10 e 12)
  - Mountjoy M e col. Consenso do COI sobre REDs, Br J Sports Med 2023;57:1073. https://pubmed.ncbi.nlm.nih.gov/37752011/
parametros:
  energia_disponivel_corte_kcal_kg_mm: 30
  semanas_registro_min: 2
  dias_abaixo_corte_semana_min: 3
  regra_substituta_dias_semana_min: 3
  mostra_numero_energia_disponivel: nao
exercicios:
---

# Energia disponível baixa

**Rascunho para revisão do CRN.** Não vale para o motor até `estado: aprovado` (DEC-051). Enquanto isso, o motor usa
a peça 9 de `docs/fluxo/motor.md` com o limite fixo 12, que é o mesmo conteúdo.

## Para quem vale

- Todas as pessoas, de 18 anos ou mais e de 14 a 17, com qualquer objetivo. Importa mais para quem treina muito ou
  está em déficit, mas a conta roda para todos.
- É uma **regra de segurança**: ela nunca cria meta, só abre o alerta e tira o déficit.

## As regras

### 1. A conta (DEC-055)

**Energia disponível** = (o que a pessoa comeu − o gasto do exercício) ÷ massa magra, em kcal por kg por dia
(`energia_disponivel`). É a definição do consenso do COI sobre REDs, 2023 [confirmado no resumo].

- O que comeu: o registrado, **só nos dias completos** (a regra de dia incompleto de `nutricao.necessidades`,
  DEC-062). Dia sem registro nunca entra como zero.
- O gasto do exercício: o gasto estimado dos treinos do dia (MET líquido, ou, com relógio, o gasto combinado de `treino.analise-corrida-bike`, DEC-081), **inteiro**
  (não os 50% que voltam para a meta).
- Só começa depois de **2 semanas** de registro.
- A massa magra, nesta ordem (Q-159, DEC-068):
  1. da `gordura_informada` (exame, bioimpedância ou dobras);
  2. sem ela, da `gordura_estimada` pelas medidas (aqui serve, porque é só um sinal que nunca é mostrado);
  3. sem nenhuma das duas, a **regra substituta** (regra 3).

### 2. O corte

- **Abaixo de 30 kcal por kg de massa magra por dia** é o corte clássico de baixa energia disponível [secundário]; o
  ideal seria perto de 45 [secundário]. Estudos recentes questionam um corte único, sobretudo em mulheres
  [secundário], e o consenso diz que a energia disponível **não se mede com precisão no campo** [secundário].
- O alerta abre quando, numa semana, **3 ou mais dias completos** ficam abaixo do corte [proposta; o "várias vezes na
  semana" de `motor.md`]. Ex.: cenário 12 (Camila): (1.600 − 600) ÷ 47,1 kg ≈ 21 kcal/kg em 3 dias → alerta.
- O corte deste protocolo pode ser **30 ou mais** (mais protetor), nunca menos: o limite 12 fica por cima (DEC-055).

### 3. A regra substituta (sem gordura nenhuma)

- Sinal quando **o consumo registrado menos o gasto dos treinos** fica **abaixo do gasto em repouso estimado** em
  **3 ou mais dias completos** na semana (`nutricao-profissional.md`, seção 10 [proposta]; Q-159, DEC-068).
- Ex.: gasto em repouso de 1.342 kcal; comeu 1.600 e treinou 600 → 1.000, abaixo de 1.342 → o dia conta.

### 4. Os outros sinais (a Dani percebe)

Ciclo menstrual registrado que some ou fica irregular, cansaço que não passa, lesões ou doenças repetidas, queda de
rendimento, perda de peso sem querer [não confirmado item a item; prática clínica]. Um desses sinais junto com a conta
perto do corte (até 35 kcal/kg [proposta]) também abre o alerta.

### 5. O que acontece

- `alerta_seguranca` com o motivo "energia baixa": **o déficit sai** e nenhuma proposta de "comer menos" é feita
  enquanto o alerta estiver aberto.
- O texto fixo 9.6 de `ia.md` ("o que você come tem ficado curto para o tanto que você treina... Tirei o déficit por
  enquanto"), com "Entendi" e "Já falei com um profissional".
- **A pessoa nunca vê o número** da energia disponível, em nenhuma tela.
- O alerta sai quando a pessoa diz que falou com um profissional, ou depois de **2 semanas** seguidas sem nenhum dia
  abaixo do corte [proposta].

## Os limites fixos por cima

- **Limite 12:** abaixo de ~30 kcal/kg de massa magra vira `alerta_seguranca`. Nenhum protocolo afrouxa.
- **Limite 1:** o piso de calorias continua; este protocolo cobre o que o piso não vê (o treino). Quem treina muito
  pode estar acima do piso e com energia baixa (ex.: 1.600 kcal com 800 kcal de treino).
- **DEC-012:** de 14 a 17, o sinal nunca vira número para o adolescente.

## De 14 a 17 anos

- Não existe medida de gordura nessa faixa (DEC-066). Por isso, de 14 a 17 vale **só a regra substituta**, com o gasto
  da idade no lugar do gasto em repouso: sinal quando o consumo registrado menos o gasto dos treinos fica abaixo do
  gasto da equação do NASEM 2023 na categoria **"inativo"** (`nutricao.adolescentes`) em 3 ou mais dias completos na
  semana [proposta].
- **Qualquer sinal** (a conta ou os sinais da regra 4) leva ao **responsável e ao pediatra**, dentro do vínculo
  (DEC-035), sem número: o texto fixo 9.6 na versão de 14 a 17 ("Vou avisar o seu responsável, e vale conversar com o
  seu pediatra").
- O IMC por idade abaixo de −2 desvios tem o alerta próprio (`motor.md`, peça 12; DEC-066).

## Quando indica um profissional

- Sempre que o alerta abre: nutricionista e médico (de 14 a 17, pediatra).
- Ciclo menstrual que some por 3 meses ou mais, ou fratura por estresse: médico [proposta: o "3 meses" é prática
  clínica, não confirmado].

## O que muda no Modo profissional

Nada. A regra é de segurança e vale igual com a chave ligada. O número nunca é mostrado à pessoa; o resumo de 4
semanas para o nutricionista pode trazer o sinal ("energia baixa em 3 de 7 dias"), sem o número, até o CRN decidir.

## Fontes

As do cabeçalho. Definição de energia disponível (COI 2023) [confirmado no resumo]; corte de 30 e o ideal de 45
[secundário]; sinais de REDs [não confirmado item a item].

## Para o revisor

1. **O corte:** 30 kcal/kg de massa magra para todos, ou mais alto para mulheres (o consenso questiona um corte único)?
2. **3 dias completos na semana** abaixo do corte (proposta): de acordo?
3. **A regra substituta** (consumo menos treino abaixo do gasto em repouso) e, de 14 a 17, abaixo do gasto "inativo" do
   NASEM: de acordo?
4. **O sinal perto do corte** (até 35 kcal/kg com um sinal da regra 4): de acordo?
5. **Como o alerta sai:** a pessoa diz que falou com um profissional, ou 2 semanas sem dia abaixo do corte. De acordo?
6. **LEAF-Q** (mulheres, corte 8) [não confirmado]: vale perguntar quando houver sinal, como o SCOFF?
