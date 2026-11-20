---
id: medidas.pontos-e-guia
versao: 0.1.0
titulo: Os pontos de medida e o guia de medir sozinho
area: medidas
assina: CREF, CRN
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
  - docs/pesquisa/medidas-corporais.md (conferência de 20/11/2026, seções 1, 2 e "Cada medida")
  - OMS 2008, cintura e cintura pelo quadril (PDF, p. 14) https://iris.who.int/bitstreams/ca408ade-05c9-4b7c-8967-6ee5b5e0ccd8/download
  - NICE NG246 https://www.nice.org.uk/guidance/NG246/chapter/Identifying-and-assessing-overweight-obesity-and-central-adiposity
  - ABESO, Diretrizes 2016 (p. 17) https://abeso.org.br/wp-content/uploads/2019/12/Diretrizes-Download-Diretrizes-Brasileiras-de-Obesidade-2016.pdf
  - ISAK, metas de erro (Ryan-Stewart 2022) https://eprints.soton.ac.uk/497486/1/applsci-12-03056.pdf ; protocolo descrito https://pmc.ncbi.nlm.nih.gov/articles/PMC9144069
  - Barrios 2016, automedição https://www.pubmed.gov/27145829/
parametros:
  leituras_por_medida: 2
  diferenca_terceira_leitura_cm: 1
  lado_padrao: direito
  intervalo_sugerido_semanas: 4
  arredondamento_cm: 0.5
  medidas_sugeridas_pela_dani: cintura
exercicios:
---

# Os pontos de medida e o guia de medir sozinho

**Rascunho para revisão do CREF e do CRN.** Não vale para o motor até `estado: aprovado` (DEC-051).

## Para quem vale

Pessoas de 18 anos ou mais que registram medidas de fita em Medidas do corpo (E6). De 14 a 17, só a altura
([adolescentes.md](adolescentes.md), DEC-066). Vale para todos os objetivos e níveis.

## As regras

### Quais medidas existem e quem pede

- A **cintura** é a única medida que a Dani sugere, a todos de 18 ou mais (DEC-066, Q-131).
- Ficam disponíveis, sem a Dani pedir: abdômen, quadril, pescoço, tórax, braço relaxado, braço contraído, antebraço,
  coxa proximal, coxa medial e panturrilha (DEC-066, Q-131).
- A altura de adulto é medida uma vez (no começo) e pode ser corrigida em Você.

### Os pontos

Cada medida tem um ponto fixo. O app guarda o ponto com a medida e **nunca compara pontos diferentes**.

| Medida (`dados.md`) | Onde fica a fita | Postura | Marca |
| --- | --- | --- | --- |
| Altura (`altura`) | Descalço, de costas na parede, olhar reto; marcar o topo da cabeça | Calcanhares encostados | proposta |
| Cintura (`cintura`) | **Ponto médio** entre a borda de baixo da última costela e o topo do osso do quadril (crista ilíaca); o NICE diz que fica "logo acima do umbigo" | Em pé, barriga solta, fim de uma expiração normal | [confirmado] OMS 2008, NICE NG246 |
| Abdômen (`abdomen`) | Na altura do umbigo | Igual à cintura | [secundário] |
| Quadril (`quadril`) | Parte mais larga dos glúteos, fita paralela ao chão | Pés juntos, glúteos soltos | [confirmado] OMS 2008 |
| Pescoço (`pescoco`) | Logo abaixo do pomo de Adão (laringe) | Olhar para a frente, ombros soltos | [não confirmado] |
| Tórax (`torax`) | Altura do meio do osso do peito (mesoesternal) | Fim de uma expiração normal | [secundário] |
| Braço relaxado (`braco_relaxado`) | Meio do braço, entre a ponta do ombro e o cotovelo | Braço solto ao lado do corpo | [não confirmado] |
| Braço contraído (`braco_contraido`) | Maior volta do bíceps, braço erguido à frente, cotovelo dobrado, força máxima | Mesmo ângulo do cotovelo toda vez | [não confirmado] |
| Antebraço (`antebraco`) | Maior volta, logo abaixo do cotovelo | Braço estendido, palma para cima, mão solta | [não confirmado] |
| Coxa proximal (`coxa_proximal`) | 1 cm abaixo da prega do glúteo | Em pé, peso nas duas pernas | [secundário] |
| Coxa medial (`coxa_medial`) | Meio entre o quadril (trocantério) e o joelho (tibial lateral) | Em pé, peso nas duas pernas | [secundário] |
| Panturrilha (`panturrilha`) | Maior volta da perna | Em pé, peso nas duas pernas, sem apertar a pele | [secundário] |

- **A cintura é o ponto médio** (DEC-066, Q-130), porque é o ponto em que a faixa do NICE foi feita
  ([cintura-altura.md](cintura-altura.md)). O umbigo é o `abdomen`. Quem mediu a cintura no umbigo antes da DEC-066
  começa uma série nova.
- A ABESO 2016 aceita dois pontos para a cintura (o maior perímetro ou o ponto médio) [confirmado, p. 17]. O Boora usa
  só o ponto médio.

### O guia de medir sozinho

Mostrado uma vez antes da primeira medida; depois, o ponto de cada medida em uma frase quando ela é feita.

1. **Mesma hora:** de manhã, depois de ir ao banheiro, antes de comer e de treinar. De preferência no mesmo dia da
   semana (proposta).
2. **Mesma fita:** de costura, que não estica, de preferência sempre a mesma. A fita com mola ajuda, mas não é
   preciso (sem estudo que compare; [secundário]). A OMS pede fita que não estica e tensão constante [confirmado].
3. **A fita:** direto na pele, paralela ao chão (conferir no espelho), encostada em toda a volta sem afundar a pele.
4. **Postura e respiração:** em pé, pés juntos, barriga solta; ler no fim de uma expiração normal [confirmado, OMS
   2008 e NICE, para a cintura].
5. **Lado:** braço, antebraço, coxa e panturrilha no **lado direito** por padrão, como na ISAK [secundário]. A
   pessoa pode escolher o outro; a escolha fica guardada (`lado_medida`) e mantida (DEC-066, Q-132).
6. **Duas leituras:** medir duas vezes. Se diferirem **mais de 1 cm**, medir a terceira (proposta da pesquisa,
   aceita na DEC-066). Com duas leituras, vale a **média**; com três, a **mediana**, como no protocolo ISAK
   [secundário].
7. **Anotar o ponto:** o app guarda data e hora, o ponto ("ponto médio", "umbigo"; "relaxado", "contraído"), o
   lado, as leituras e a média.

### Frequência e números

- Sugestão: **a cada 4 semanas**, junto dos testes ([testes.md](testes.md), DEC-063). Medir a fita toda semana dá
  mais ansiedade que sinal (opinião da pesquisa).
- O número mostrado sai arredondado a **meio centímetro**.
- O erro esperado de quem mede sozinho com o guia é de cerca de 1 a 2 cm na cintura (opinião montada com Barrios
  2016, concordância de 0,97 na cintura, 0,96 no quadril e 0,84 no pescoço [confirmado no resumo]). O pescoço é o
  mais difícil de medir sozinho.
- A meta de erro da ISAK para avaliadores credenciados é de 1% (níveis 2 e 3) a 1,5% (nível 1) nas medidas que não
  são dobras [secundário, Ryan-Stewart 2022 citando a ISAK].
- Quando uma medida "mudou": [mudou.md](mudou.md).

## Os limites fixos por cima

Nenhum dos limites 1 a 14 de `docs/pesquisa/ciencia.md` usa as medidas de fita. Por cima deste protocolo ficam:

- as regras de 14 a 17 (DEC-012, DEC-066): nenhuma medida de fita, só a altura;
- com `alerta_seguranca` de transtorno alimentar, os números de cintura e das medidas ficam fechados
  (`docs/pesquisa/informacoes-uteis.md`, seção 5); a Dani não lembra de medir.

## De 14 a 17 anos

Não vale. Ver [adolescentes.md](adolescentes.md).

## Quando indica um profissional

- Quando a pessoa quer uma avaliação com pontos ósseos marcados, dobras ou perfil completo: profissional de educação
  física (CREF) ou nutricionista (CRN).
- Quando a medida vem junto de um sinal de risco (transtorno alimentar, perda rápida sem querer): as mensagens fixas
  de `docs/fluxo/ia.md`, seção 9.

## O que muda no Modo profissional

Nada neste protocolo. As dobras uma a uma estão em [dobras.md](dobras.md).

## Fontes

- `docs/pesquisa/medidas-corporais.md`, versão conferida em 20/11/2026 (seções 1 e 2, "Cada medida").
- OMS 2008 (p. 14 do PDF): fita que não estica, tensão constante, fim da expiração; quadril na parte mais larga.
- NICE NG246: cintura no ponto médio, "logo acima do umbigo", soltar o ar antes de ler.
- ABESO 2016 (p. 17): os dois pontos aceitos para a cintura; quadril no maior diâmetro.
- ISAK: metas de erro (Ryan-Stewart 2022) e duas medidas com a terceira (PMC9144069), ambos [secundário].
- Barrios e col., 2016: automedição com vídeo.

## Para o revisor

1. Os pontos de pescoço, braço relaxado e contraído e antebraço estão [não confirmado] (o manual ISAK é pago). Confira
   e corrija a frase de cada um.
2. A terceira leitura acima de **1 cm** é proposta, para gente leiga. A ISAK usa 1% da medida (cerca de 1 cm numa
   cintura de 90 cm, mas 0,3 cm num braço de 30 cm). Decida se fica 1 cm para todas ou um corte menor para braço,
   antebraço e panturrilha.
3. Média de duas e **mediana** de três (ISAK) [secundário]: confirme. A pesquisa falava em "média" nos dois casos.
4. Diga se o tórax e a coxa medial (pontos de avaliador) devem continuar disponíveis para quem mede sozinho.
5. A pesagem do mesmo dia (peso de manhã) não é deste protocolo.
