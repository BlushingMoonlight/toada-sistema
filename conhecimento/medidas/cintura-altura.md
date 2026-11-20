---
id: medidas.cintura-altura
versao: 0.1.0
titulo: A cintura pela altura, com a faixa e o aviso
area: medidas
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
decisoes: DEC-051, DEC-063, DEC-066, DEC-012
fontes:
  - docs/pesquisa/informacoes-uteis.md (conferência de 20/11/2026: faixa saudável 0,4 a 0,49)
  - docs/pesquisa/medidas-corporais.md (seção 3)
  - docs/pesquisa/ciencia.md (seção 9, Ashwell 2012)
  - NICE NG246, recomendações 1.9.5 e 1.9.14 https://www.nice.org.uk/guidance/ng246/chapter/Identifying-and-assessing-overweight-obesity-and-central-adiposity
  - ABESO, Diretrizes 2016 (p. 18) https://abeso.org.br/wp-content/uploads/2019/12/Diretrizes-Download-Diretrizes-Brasileiras-de-Obesidade-2016.pdf
  - Ashwell 2012 https://www.pubmed.gov/24179379/
parametros:
  cintura_altura_saudavel_min: 0.4
  cintura_altura_saudavel_max: 0.49
  cintura_altura_aumentada_min: 0.5
  cintura_altura_aumentada_max: 0.59
  cintura_altura_alta_min: 0.6
  cintura_altura_imc_max_faixa: 35
  cintura_altura_casas_decimais: 2
exercicios:
---

# A cintura pela altura, com a faixa e o aviso

**Rascunho para revisão do CRN.** Não vale para o motor até `estado: aprovado` (DEC-051).

## Para quem vale

Pessoas de 18 anos ou mais com `cintura` (no ponto médio, DEC-066) e `altura` registradas. De 14 a 17, não existe
(DEC-066). Vale para todos os objetivos e níveis.

## As regras

### A conta

`cintura_altura` = `cintura` (cm) ÷ `altura` (cm), com **duas casas decimais**. A faixa é escolhida pelo número já
arredondado (proposta: assim o que a pessoa vê e a faixa nunca discordam). Exemplo do NICE: 96,5 ÷ 170 = 0,57
[confirmado no texto do NICE].

A cintura tem de ser a do **ponto médio** entre a última costela e o topo do osso do quadril, o ponto em que a faixa
foi feita ([pontos-e-guia.md](pontos-e-guia.md)). Uma cintura medida no umbigo (`abdomen`) **não** entra nesta conta.

### As faixas (NICE NG246, recomendação 1.9.14) [confirmado]

| Cintura pela altura | O que o app mostra |
| --- | --- |
| Abaixo de 0,4 | O número, **sem rótulo**. O NICE não classifica valores abaixo de 0,4, então o app não chama de "saudável" |
| 0,4 a 0,49 | Faixa saudável |
| 0,5 a 0,59 | Faixa de gordura na região da barriga aumentada, com o aviso |
| 0,6 ou mais | Faixa de gordura na região da barriga alta, com o aviso |

- O NICE recomenda manter a cintura abaixo da metade da altura [confirmado]. A ABESO 2016 usa o mesmo corte de 0,5
  [confirmado, p. 18].
- O NICE usa a cintura pela altura para adultos com **IMC abaixo de 35** (recomendação 1.9.5) [confirmado]. Com IMC de
  35 ou mais, proposta: o app mostra o número sem a faixa e o aviso indica o médico (o NICE já considera a gordura
  central alta nesse caso; ver "Para o revisor").
- A meta-análise de Ashwell (2012, mais de 300 mil adultos) achou a cintura pela altura melhor que o IMC e a cintura
  sozinha para risco cardiometabólico [confirmado].

### O aviso (texto fixo, não gerado pela Dani)

Rascunho (o texto final é de `docs/design/voz.md` e passa pela revisão):

> "A cintura pela altura é um sinal simples, não um diagnóstico. Ela ajuda a acompanhar a sua evolução. Se ficou de
> 0,5 para cima, vale conversar com o seu médico na próxima consulta."

- Nunca diz "risco de doença", "você tem", "obeso", "acima do peso" nem "barriga" (`docs/fluxo/cenarios.md`,
  cenário 2).
- O número é mostrado em Evolução (E2) e em Medidas do corpo (E6) e abre "Por que este número" (DEC-063).

### Como a Dani usa

- Explica a faixa com o texto fixo e o protocolo; não tira conclusão sobre saúde.
- Pode juntar com a tendência do peso ("peso parado, cintura caindo") quando a cintura **mudou**
  ([mudou.md](mudou.md)).

## Os limites fixos por cima

- Nenhum dos limites 1 a 14 de `docs/pesquisa/ciencia.md` usa este número. Ele **não** muda meta de calorias nem
  libera déficit: o déficit continua sendo da escolha da pessoa e dos limites 2, 3 e 11.
- Com `alerta_seguranca` de transtorno alimentar, o número fica fechado.
- De 14 a 17 (DEC-012, DEC-066): não existe.

## De 14 a 17 anos

Não vale. O corte de 0,5 classifica mal adolescentes mais baixos [secundário]. Ver [adolescentes.md](adolescentes.md).

## Quando indica um profissional

- De 0,5 para cima: o aviso indica o médico, sem urgência.
- Com IMC de 35 ou mais: indica o médico (proposta).
- Quando a pessoa pergunta por diagnóstico, cortes por etnia ou exames: médico ou nutricionista.

## O que muda no Modo profissional

Nada. Cortes por etnia e diagnóstico de obesidade ficam com o profissional, fora do app.

## Fontes

- NICE NG246, recomendações 1.9.5 (adultos com IMC abaixo de 35) e 1.9.14 (as três faixas, 0,4 a 0,49; 0,5 a 0,59;
  0,6 ou mais) [confirmado em 20/11/2026, `informacoes-uteis.md`].
- ABESO 2016, p. 18: corte de 0,5, "não confirmado em crianças e adolescentes".
- Ashwell 2012 (`ciencia.md`, seção 9).

## Para o revisor

1. O texto do aviso e os nomes das faixas: confira se "gordura na região da barriga aumentada / alta" é aceitável para
   quem lê, ou se fica só "faixa de 0,5 a 0,59" sem nome.
2. **Abaixo de 0,4:** o app mostra só o número. Decida se precisa de algum texto (por exemplo, quando o IMC também
   está abaixo de 18,5, o que já tira o déficit pelo limite 11).
3. **IMC de 35 ou mais:** a proposta é mostrar sem faixa e indicar o médico. Confirme.
4. A faixa do NICE é criticada para pessoas baixas (Q-115). Diga se o aviso deve mencionar isso.
5. Arredondar para duas casas antes de escolher a faixa (0,495 vira 0,50): confirme.
