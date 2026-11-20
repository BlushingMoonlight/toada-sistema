---
id: exames.exame-e-ingestao
versao: 0.1.0
titulo: O exame ao lado dos grupos de alimentos da semana
area: exames
assina: CRN
vale_para:
  objetivos: todos
  niveis: todos
  faixa_etaria: 18+
  condicoes: nenhuma
modo_profissional: nao
estado: rascunho
aprovado_por:
aprovado_em:
decisoes: DEC-065, DEC-064, DEC-054, DEC-052, DEC-051
fontes:
  - docs/pesquisa/micronutrientes.md (seções 5, 7, 8 e 9, e a tabela "Cada micronutriente")
  - docs/pesquisa/exames-laboratoriais.md (seção 6, nível 3)
  - docs/fluxo/motor.md (peça 8)
  - docs/fluxo/arvore.md (C10 e E7b)
  - docs/fluxo/cenarios.md (14, Fernanda)
  - Guia Alimentar para a População Brasileira, 2ª ed., 2014 (Ministério da Saúde)
parametros:
  janela_grupos_semanas: 4
  sugestao_comida_por_exame: nao
  sugestao_suplemento_por_exame: nao
  miligramas_fora_modo_profissional: nao
  grupos_com_alerta_alimentacao: nao
exercicios:
---

# O exame ao lado dos grupos de alimentos da semana

**Rascunho para revisão do CRN.** Não vale para o motor até `estado: aprovado` (DEC-051).

## Para quem vale

Pessoas de 18 anos ou mais, com o Modo profissional **desligado** (ou ligado sem o protocolo
[exame-e-ingestao-profissional.md](exame-e-ingestao-profissional.md) aprovado), que têm um exame confirmado de um
marcador com grupo ligado.

## As regras

### 1. Lado a lado não é sugestão (DEC-065, Q-125; DEC-064, Q-147)

O app **mostra** o marcador e os grupos da semana juntos, para a pessoa entender e levar ao profissional. Ele **não**
diz o que comer nem o que tomar por causa do exame. Sugerir comida ou suplemento por causa de um exame é ato do
nutricionista: só no Modo profissional, com protocolo do CRN (pesquisa de exames, seção 6, nível 3).

### 2. Qual grupo fica ao lado de qual marcador

Os grupos são os de `grupos_semana` (motor, peça 8; `micronutrientes.md`, seção 8), contados dos registros, **sem
miligramas**.

| Marcador | O que aparece ao lado | Por quê |
| --- | --- | --- |
| Ferritina, ferro sérico, saturação de transferrina, hemoglobina | Dias com fonte de ferro; dias com feijão | Ferro (ligação fraca e inconsistente com a ferritina [secundário]) |
| Folato | Porções de frutas e verduras por dia; dias com feijão | Folato |
| Vitamina B12 | Se a pessoa é vegetariana ou vegana (`escolhas_alimentares`) e se registra suplemento com B12 (`suplementos`) | A base não cobre a B12 (sem grupo, DEC-064, Q-143) |
| Vitamina D (25-OH) | Nenhum grupo; o texto fixo sobre sol e exame | A comida explica pouco (9% num estudo) [secundário] |
| Cálcio, potássio, sódio, magnésio do sangue | Nada | O sangue não mostra a ingestão (`micronutrientes.md`, tabela) |
| Glicemia, HbA1c, lipídios, rim, fígado, tireoide, CK, PCR, hormônios | Nada | Sem grupo definido (ver "Para o revisor") |

### 3. Como aparece (E7b e C10)

- **A janela:** as **últimas 4 semanas** antes de abrir o marcador (DEC-064, Q-147).
- **A frase** é de contagem, sem julgamento: "Nas últimas 4 semanas, você teve fonte de ferro em [n] de [dias com
  registro] dias." Conta só os dias com registro; o dia sem registro não vira "zero".
- **Sempre junto**, uma frase fixa: "A comida explica só uma parte deste exame. Quem interpreta é o médico; para a
  comida, um nutricionista."
- **Nunca:** "está baixo por causa da comida"; "coma mais feijão por causa da ferritina"; "tome ferro"; meta em
  miligramas; "falta" por nutriente (cenário 14; `micronutrientes.md`, seção 7).
- **Vitamina D**, texto fixo: "A vitamina D depende mais do sol do que da comida. Quem interpreta o exame é o médico."
- **B12**, para quem é vegetariano ou vegano, o texto fixo 9.3 de `ia.md` (uma vez, DEC-064, Q-146), sem dose. Para
  quem não é, nada ao lado.

### 4. Quem não recebe o lado a lado

- Quem tem `alerta_seguranca` de alimentação ou sinal de controle excessivo: não recebe os grupos
  (`micronutrientes.md`, seção 8; `regulacao.md`, seção 6). O exame aparece só com o texto fixo do marcador.
- Quem não vê calorias por padrão (transtorno alimentar no passo 13, DEC-068, Q-157): recebe os grupos, que não são
  calorias (proposta; ver "Para o revisor").
- **Gestação:** só os grupos, sem número, e o texto fixo 9.4 de `ia.md` (o pré-natal cuida de ferro, ácido fólico e
  cálcio) (DEC-054, DEC-064).

### 5. Os grupos não viram cobrança

Os grupos não entram na `aderencia` nem no ajuste da semana (`micronutrientes.md`, seção 8). Um exame fora da faixa
não muda nenhuma meta por causa da comida.

## Os limites fixos por cima

- **Limite 13** (teto de suplemento): o aviso de teto vale para o que a pessoa já registra (motor, peça 10), mas este
  protocolo nunca sugere dose.
- Valor crítico: [valores-criticos.md](valores-criticos.md) vem antes e pausa as metas.
- As regras de 14 a 17 (DEC-012): este protocolo é 18+.

## De 14 a 17 anos

Não vale. De 14 a 17, o adolescente vê os grupos sem número (DEC-064, Q-149), mas **sem ligar ao exame**: a Dani não
lê exame e não há sugestão por exame ([adolescentes.md](adolescentes.md)).

## Quando indica um profissional

Sempre que o lado a lado aparece: médico para interpretar o exame; nutricionista para a comida.

## O que muda no Modo profissional

Com a chave ligada **e** [exame-e-ingestao-profissional.md](exame-e-ingestao-profissional.md) aprovado, o nutricionista
vê os miligramas com a faixa de erro ao lado do exame, e a Dani pode dar a sugestão de comida por exame daquele
protocolo. Sem os dois, vale este.

## Fontes

- `docs/pesquisa/micronutrientes.md`, seções 5, 7, 8 e 9, e a tabela "Cada micronutriente".
- `docs/pesquisa/exames-laboratoriais.md`, seção 6.
- Ferritina e ingestão: [Cambridge, mulheres japonesas](https://www.cambridge.org/core/journals/public-health-nutrition/article/iron-intake-does-not-significantly-correlate-with-iron-deficiency-among-young-japanese-women-a-crosssectional-study/EF5AF6991C08962D3A1D42C231EE41FC);
  [Nutrients 2018](https://doaj.org/article/a14272d790cd4c67b8196c419a1e54ad) [secundário].
- Vitamina D e ingestão: [PMC10282386](https://pmc.ncbi.nlm.nih.gov/articles/PMC10282386) [secundário].
- DEC-064 (Q-143, Q-146, Q-147, Q-149), DEC-065 (Q-125).

## Para o revisor

1. **Lipídios e glicemia sem lado a lado.** A pesquisa liga lipídios ao "tipo de gordura da comida", mas não há grupo
   definido para isso em `grupos_semana`. Um grupo como "comida de verdade no dia" ou "ultraprocessados" poderia ficar
   ao lado. Decidir; seria grupo novo, com DEC.
2. **Hemoglobina ao lado dos dias com fonte de ferro:** a anemia tem várias causas além do ferro. Confirmar se o lado a
   lado fica.
3. **A frase de contagem** ("fonte de ferro em [n] de [dias com registro] dias") é proposta deste rascunho.
4. **Quem não vê calorias** (DEC-068, Q-157) recebe os grupos? Proposta: sim, porque grupos não são calorias; com sinal
   de controle excessivo, não.
5. **A regra "vegetariano ou vegano sem exame de B12 no último ano"** da pesquisa (`micronutrientes.md`, seção 7) ficou
   fora: lembraria a pessoa de fazer exame, e a Dani nunca pede exame (DEC-065).
