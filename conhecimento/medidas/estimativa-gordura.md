---
id: medidas.estimativa-gordura
versao: 0.1.0
titulo: A estimativa de gordura pelas medidas (fórmula da Marinha)
area: medidas
assina: CRN, CREF
vale_para:
  objetivos: todos
  niveis: todos
  faixa_etaria: 18+
  condicoes: nenhuma
modo_profissional: nao
estado: rascunho
aprovado_por:
aprovado_em:
decisoes: DEC-051, DEC-029, DEC-066, DEC-068, DEC-055, DEC-012
fontes:
  - docs/pesquisa/ciencia.md (seção 9, conferida em 20/11/2026)
  - docs/pesquisa/medidas-corporais.md (seções 3 e 6)
  - docs/fluxo/motor.md (peças 1 e 9)
  - Foulis 2023 (equações e pontos, AR 600-9) https://pmc.ncbi.nlm.nih.gov/articles/PMC10282178
  - Potter e Friedl 2025 (DoDI 1308.3 e Exército 2023) https://pmc.ncbi.nlm.nih.gov/articles/PMC12208061
  - Hodgdon e Beckett 1984 https://apps.dtic.mil/sti/pdfs/ADA143890.pdf
  - Taylor 2024 (Exército, estudo de origem) https://pubmed.ncbi.nlm.nih.gov/38646612/
parametros:
  formula_padrao: marinha_dod_polegadas
  cm_por_polegada: 2.54
  marinha_m_coef_log_abdomen_pescoco: 86.010
  marinha_m_coef_log_altura: 70.041
  marinha_m_constante: 36.76
  marinha_f_coef_log_cintura_quadril_pescoco: 163.205
  marinha_f_coef_log_altura: 97.684
  marinha_f_constante: -78.387
  gordura_estimada_faixa_pontos: 4
  gordura_estimada_casas_decimais: 0
  exercito_2023_usar: nao
  liga_katch_mcardle: nao
exercicios:
---

# A estimativa de gordura pelas medidas (fórmula da Marinha)

**Rascunho para revisão do CRN e do CREF.** Não vale para o motor até `estado: aprovado` (DEC-051).

## Para quem vale

Pessoas de 18 anos ou mais que registraram pescoço, altura e as medidas da fórmula do seu `sexo_calculo`. A gordura
estimada é opcional (DEC-029, Q-024). De 14 a 17, não existe (DEC-066).

## As regras

### A fórmula (Marinha dos EUA, forma oficial do DoD) [confirmado]

Hodgdon e Beckett (1984), na forma oficial da DoDI 1308.3 (2002), com as medidas em **polegadas**. O app guarda em cm
e **divide cada medida por 2,54 antes do log** (como Foulis 2023 escreve). `log10` é o logaritmo de base 10.

```
Homens:   %G = 86,010 × log10((abdômen − pescoço) / 2,54) − 70,041 × log10(altura / 2,54) + 36,76
Mulheres: %G = 163,205 × log10((cintura + quadril − pescoço) / 2,54) − 97,684 × log10(altura / 2,54) − 78,387
```

- **Homens** (`sexo_calculo` masculino): usa o `abdomen` (no umbigo, o ponto da Marinha) [confirmado, Foulis 2023,
  AR 600-9]. Não usa a `cintura` do ponto médio.
- **Mulheres** (`sexo_calculo` feminino): usa `cintura`, `quadril` (parte mais larga dos glúteos) e `pescoco`. A
  Marinha mede a cintura das mulheres na parte **mais fina** [confirmado]; o Toada mede no ponto médio (DEC-066). Ver
  "Para o revisor".
- **"Prefiro não dizer":** a média das duas fórmulas (`docs/fluxo/dados.md`), o que pede abdômen, cintura, quadril e
  pescoço.
- Sem uma das medidas, ou se a conta dentro do log der zero ou menos (abdômen menor ou igual ao pescoço), o app não
  estima.
- A forma em cm com densidade (495/D − 450) é de fonte secundária e dá quase o mesmo número (diferença até 0,4 ponto).
  O motor usa a forma oficial em polegadas (`ciencia.md`, seção 9).

Exemplos de conferência (para os cenários):

| Caso | Medidas (cm) | Resultado |
| --- | --- | --- |
| Homem | altura 180, abdômen 90, pescoço 38 | 19,9 → **20%** (entre 16% e 24%) |
| Mulher | altura 165, cintura 76, quadril 100, pescoço 33 | 30,2 → **30%** (entre 26% e 34%) |

### Sempre marcada como estimativa

- A tela mostra o número **inteiro** com a faixa de **±4 pontos** e a palavra "Estimativa": "20% (Estimativa: entre
  16% e 24%)" (`ciencia.md`, seção 9, opinião).
- Por que ±4: o erro da fórmula é de 3,5 a 4,0 pontos contra pesagem hidrostática e de 3,4 a 4,1 contra DEXA
  [confirmado]; ela subestima e acompanha mal mudanças de poucas semanas [confirmado, Foulis 2023].
- Vale mais a **tendência** das medidas (cintura caindo) que o % de um dia. O app nunca mostra casas decimais.
- Quando há `gordura_informada` (bioimpedância, dobras, DEXA), a tela mostra as duas separadas, com o tipo; nunca
  troca uma pela outra numa mesma série.

### O que a estimativa não faz

- **Não liga a Katch-McArdle** no gasto em repouso: o erro é grande demais (DEC-068; `motor.md`, peça 1).
- Serve de **sinal interno** para a massa magra da energia disponível quando não há `gordura_informada` (DEC-055;
  `motor.md`, peça 9). Nesse uso, não é mostrada.
- **Nunca por foto** (DEC-029).

### A equação do Exército dos EUA (2023): citada, não usada

O Exército trocou, em 2023, o método de várias fitas por uma medida só no umbigo, com sexo e peso (sem altura e sem
idade): homens %G = −26,97 − 0,12 × peso (lb) + 1,99 × abdômen (pol); mulheres %G = −9,15 − 0,015 × peso (lb) + 1,27 ×
abdômen (pol) [confirmado, ALARACT 053/2024 reproduzido por Potter e Friedl 2025]. Um estudo interno com 2.690
soldados achou 35% de resultados errados no método antigo [confirmado no site do Exército].

**O Toada continua com a Marinha** até um profissional assinar a troca (DEC-066, Q-138). A equação do Exército não
aceita "prefiro não dizer" sem uma regra nova.

## Os limites fixos por cima

- Nenhum número deste protocolo muda meta, déficit nem piso: limites 1 a 3 e 11 de `ciencia.md` seguem por cima.
- O limite 12 (energia disponível) pode usar a estimativa como sinal interno; o corte é do protocolo de nutrição.
- Com `alerta_seguranca` de transtorno alimentar, a gordura estimada fica fechada.
- De 14 a 17 (DEC-012, DEC-066): não existe.

## De 14 a 17 anos

Não vale. Ver [adolescentes.md](adolescentes.md).

## Quando indica um profissional

- Quando a pessoa quer um número mais preciso: bioimpedância com preparo, dobras com avaliador ou DEXA, com CRN ou
  CREF.
- Quando a estimativa cai muito e o peso também, sem a pessoa querer: os sinais de `docs/fluxo/ia.md`, seção 7.

## O que muda no Modo profissional

Nada na fórmula. As dobras uma a uma estão em [dobras.md](dobras.md).

## Fontes

- `ciencia.md`, seção 9 (conferida em 20/11/2026): coeficientes oficiais em polegadas, erro padrão, Exército 2023.
- Foulis 2023 (PMC10282178): pontos (AR 600-9), forma com ÷ 2,54, erro contra DEXA.
- Potter e Friedl 2025 (PMC12208061): DoDI 1308.3 e ALARACT 053/2024.
- Hodgdon e Beckett 1984 (DTIC): erro padrão.

## Para o revisor

1. **Cintura das mulheres:** a Marinha usa a parte mais fina; o Toada mede no ponto médio (DEC-066). Decida: (a) usar
   o ponto médio e aceitar a diferença (anotada no "Por que este número"); ou (b) pedir uma medida própria na parte
   mais fina só para a fórmula. A diferença entre os dois pontos não foi medida [não confirmado].
2. A faixa de **±4 pontos** é proposta, tirada do erro padrão. Confirme ou ajuste (por exemplo, ±3,5 para homens e ±4
   para mulheres).
3. "Prefiro não dizer" pela média das duas fórmulas: confirme, ou diga que não estima nesse caso.
4. A troca para a equação do Exército (Q-138): ela foi feita com soldados (1.904, DEXA). Diga se assina para o
   público do Toada.
