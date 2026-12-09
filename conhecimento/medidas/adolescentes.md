---
id: medidas.adolescentes
versao: 0.1.0
titulo: Medidas de 14 a 17 anos
area: medidas
assina: CRN, CREF
vale_para:
  objetivos: todos
  niveis: todos
  faixa_etaria: 14-17
  condicoes: nenhuma
modo_profissional: nao
estado: rascunho
aprovado_por:
aprovado_em:
decisoes: DEC-012, DEC-035, DEC-051, DEC-063, DEC-066
fontes:
  - docs/pesquisa/medidas-corporais.md (seção 8)
  - docs/fluxo/motor.md (peça 12, IMC por idade)
  - docs/fluxo/ia.md (seção 9.8)
  - OMS, IMC por idade de 5 a 19 anos (2007) https://www.who.int/tools/growth-Reference-Data-for-5to19-years/indicators/bmi-for-Age
  - SISVAN, RESS 2024 https://scielosp.org/article/ress/2024.v33/e20231479
  - Chan 2018, automedição em crianças e adolescentes https://pmc.ncbi.nlm.nih.gov/articles/PMC5863965
parametros:
  altura_intervalo_meses: 3
  imc_idade_referencia: oms_2007_5_19
  imc_idade_alerta_dp: -2
  imc_idade_mostrado: nao
  medidas_fita: nao
  cintura_altura: nao
  gordura_estimada: nao
  bioimpedancia: nao
  dobras: nao
  foto_corpo: nao
  deficit_max_pct_gasto: 0
  peso_alvo: nao
  teste_carga_maxima: nao
  testes_repetidos: nao
exercicios:
---

# Medidas de 14 a 17 anos

**Rascunho para revisão do CRN e do CREF.** Não vale para o motor até `estado: aprovado` (DEC-051).

## Para quem vale

Adolescentes de 14 a 17 anos, no modo adolescente (DEC-012), com o vínculo do responsável (DEC-035). Todos os
objetivos e níveis.

## As regras

### O que se mede: só a altura (DEC-066, Q-139)

- **A altura**, a cada **3 meses**, para acompanhar o crescimento. O app diz o motivo: "para acompanhar o seu
  crescimento".
- O guia: descalço, de costas na parede, olhar reto, marcar o topo da cabeça (proposta). Em adolescentes a automedição
  erra mais [secundário, Chan 2018]; a Dani sugere pedir ajuda a alguém de casa.
- O peso aparece em Evolução (decisão do Jean, DEC-270): só em "Peso e cintura", sem foco, sem peso-alvo, nunca no resumo (`arvore.md`). A faixa de 14 a 17 segue fechada até o trabalho de segurança, quando isso pode ser revisto.

### O que não existe de 14 a 17

- Cintura, abdômen, quadril, pescoço, tórax e as medidas de músculo (braço, coxa, panturrilha): o foco vira o corpo.
- Cintura pela altura: o corte de 0,5 classifica mal adolescentes mais baixos [secundário].
- Gordura estimada, bioimpedância, dobras e foto do corpo (DEC-012, DEC-066).
- Testes repetidos e teste de campo (DEC-060, DEC-063); teste de carga máxima (DEC-012).
- Déficit e peso-alvo (DEC-012).
- No lugar do corpo, o **desempenho**: cargas, repetições, ritmo de corrida e constância, sempre "você contra você
  mesmo".

### O IMC por idade: só sinal interno (DEC-066, Q-140)

- Calculado pela referência da **OMS de 5 a 19 anos (2007)**, com o peso, a altura (a cada 3 meses), a idade e o sexo
  (`imc_idade`, em desvios-padrão) [confirmado no site da OMS].
- **Nunca é mostrado** ao adolescente, nem como número, nem como faixa, nem como rótulo.
- As faixas da OMS (só para o revisor; o app não usa as de cima): acima de +1 desvio, sobrepeso (equivale a IMC 25 aos
  19 anos); acima de +2, obesidade (IMC 30 aos 19); **abaixo de −2, magreza**; abaixo de −3, magreza acentuada
  [confirmado no site da OMS]. O SISVAN usa a mesma referência no Brasil [secundário].
- **Abaixo de −2 desvios** (`motor.md`, peça 12):
  - vira `alerta_seguranca`, que pausa as propostas de treino e de metas (o treino segue sem aumentar; as metas ficam
    no gasto da idade);
  - a Dani manda o texto fixo de IMC por idade baixo (`ia.md`, seção 9.8), sem falar do número nem do corpo;
  - indica o **pediatra** ou hebiatra;
  - o responsável é avisado dentro do vínculo (DEC-035).
- O alerta sai quando a pessoa (ou o responsável) diz que foi atendida, ou quando uma nova medida sai da faixa
  (proposta, como nos exames).

## Os limites fixos por cima

- **Limite 11** de `ciencia.md`: de 14 a 17, nenhuma meta de déficit.
- Todas as regras de 14 a 17 (DEC-012): sem perda de peso nem déficit, sem peso-alvo, sem foto do corpo, sem teste de
  carga máxima, nada sobre corpo ou peso nas mensagens.
- Com `alerta_seguranca` de transtorno alimentar, o peso também fica fechado.

## De 14 a 17 anos

Este protocolo inteiro é de 14 a 17. Aos 18, o app explica o que se abre (as medidas, a cintura pela altura, os
testes, a foto do corpo), sem empurrar nenhuma.

## Quando indica um profissional

- IMC por idade abaixo de −2 desvios: pediatra ou hebiatra (texto fixo, `ia.md`, seção 9.8).
- Quando o adolescente fala do corpo com sofrimento ou mostra sinais de transtorno alimentar: as mensagens fixas de
  `ia.md`, seção 9, o pediatra, e o responsável avisado dentro do vínculo.
- Perguntas sobre crescimento, puberdade ou "estou acima do peso?": pediatra.

## O que muda no Modo profissional

Nada. O Modo profissional não vale de 14 a 17 (DEC-052).

## Fontes

- `medidas-corporais.md`, seção 8; OMS, IMC por idade de 5 a 19 anos; SISVAN (RESS 2024).
- `motor.md`, peça 12; `ia.md`, seção 9.8.
- DEC-012, DEC-035, DEC-066.

## Para o revisor

1. O IMC por idade é assunto do pediatra. Sugestão: levar este protocolo também a um médico (pediatra ou hebiatra),
   como a lista de valores críticos dos exames (DEC-058).
2. A puberdade muda a leitura do IMC por idade (uma menina que amadureceu cedo) [secundário]. Diga se o corte de −2
   desvios precisa de outra condição antes de pausar.
3. Diga se o app deve olhar a **altura parada** (crescimento que para antes do esperado) como sinal para o pediatra,
   ou se isso fica fora.
4. A regra de saída do alerta é proposta.
