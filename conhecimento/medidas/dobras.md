---
id: medidas.dobras
versao: 0.1.0
titulo: As dobras cutâneas uma a uma, com a equação e o avaliador
area: medidas
assina: CREF, CRN
vale_para:
  objetivos: todos
  niveis: todos
  faixa_etaria: 18+
  condicoes: nenhuma
modo_profissional: sim
estado: rascunho
aprovado_por:
aprovado_em:
decisoes: DEC-051, DEC-052, DEC-066, DEC-068, DEC-012
fontes:
  - docs/pesquisa/medidas-corporais.md (seção 5)
  - docs/pesquisa/ciencia.md (seção 9, dobras)
  - Jackson e Pollock 1978 https://pubmed.ncbi.nlm.nih.gov/14748950/
  - Jackson, Pollock e Ward 1980 https://pubmed.ncbi.nlm.nih.gov/7402053/
  - Petroski, validação em mulheres militares https://periodicos.ufsc.br/index.php/rbcdh/article/view/3759
  - Coeficientes (secundário) https://jeffallan.github.io/Fitness-Tools/skills/body-composition-equations/ ; https://www.topendsports.com/testing/density-jackson-pollock.htm
  - ISAK, protocolo descrito https://pmc.ncbi.nlm.nih.gov/articles/PMC9144069
parametros:
  dobras_leituras_por_ponto: 2
  dobras_diferenca_terceira_pct: 5
  dobras_lado_padrao: direito
  dobras_equacoes: jackson_pollock_3, jackson_pollock_7, petroski
  dobras_conversao_densidade: siri
  dobras_avaliador_registro: sim
  dobras_mudou_min_pontos: 2
exercicios:
---

# As dobras cutâneas uma a uma, com a equação e o avaliador

**Rascunho para revisão do CREF e do CRN.** Item do **Modo profissional** (DEC-052): só aparece com a chave ligada
pelo Jean **e** este protocolo aprovado. Não vale para o motor até `estado: aprovado` (DEC-051).

## Para quem vale

Pessoas de 18 anos ou mais avaliadas por um profissional (CRN ou CREF) com adipômetro. De 14 a 17, não existe (DEC-012,
DEC-066).

### Fora do Modo profissional

Com a chave desligada, as dobras entram **só como resultado**: a pessoa digita o % de gordura que o avaliador deu, em
`gordura_informada`, com a data, o tipo "dobras" e, se quiser, o protocolo (DEC-066, Q-136). O app não pede as dobras
uma a uma, não escolhe equação e não ensina a pessoa a se pinçar (não dá para fazer sozinho com padrão).

## As regras

### O registro (Modo profissional)

1. O avaliador é identificado: nome e registro (CRN ou CREF), guardados com cada avaliação (DEC-066).
2. Cada dobra é digitada em milímetros, do **lado direito** (ISAK) [secundário].
3. Duas leituras por ponto; se diferirem **mais de 5%**, a terceira; vale a média de duas ou a mediana de três
   [secundário, protocolo ISAK descrito em PMC9144069].
4. O avaliador escolhe a equação. O app calcula a densidade e o % de gordura pela equação de Siri:
   **%G = 495 ÷ D − 450**.
5. O app guarda as dobras, a soma, a equação, o resultado e o avaliador. O % entra em `gordura_informada` (tipo
   "dobras").
6. **A soma das dobras**, sem converter em %, também é mostrada: ela acompanha a mesma pessoa com o mesmo avaliador sem
   o erro da equação (opinião da pesquisa).

### As equações

Os coeficientes abaixo vêm de fontes secundárias e precisam ser conferidos no artigo original pelo revisor
[secundário]. Idade em anos; S = soma das dobras em mm.

**Jackson e Pollock (1978), homens** [estudo confirmado no resumo: correlação acima de 0,90; erro padrão de cerca de
0,0073 a 0,0078 g/mL]:

| Equação | Dobras | Densidade (D) |
| --- | --- | --- |
| 7 dobras | peitoral, axilar média, tríceps, subescapular, abdominal, suprailíaca, coxa | 1,112 − 0,00043499 × S + 0,00000055 × S² − 0,00028826 × idade |
| 3 dobras | peitoral, abdominal, coxa | 1,10938 − 0,0008267 × S + 0,0000016 × S² − 0,0002574 × idade |

**Jackson, Pollock e Ward (1980), mulheres** [estudo confirmado no resumo: 249 mulheres de 18 a 55 anos; erro padrão
de 3,6 a 3,8 pontos; na validação, 3,7 a 4,0; cuidado acima de 40 anos]:

| Equação | Dobras | Densidade (D) |
| --- | --- | --- |
| 7 dobras | as mesmas 7 | 1,097 − 0,00046971 × S + 0,00000056 × S² − 0,00012828 × idade |
| 3 dobras | tríceps, suprailíaca, coxa | 1,0994921 − 0,0009929 × S + 0,0000023 × S² − 0,0001392 × idade |

Exemplo de conferência: homem de 30 anos, 3 dobras somando 60 mm → D ≈ 1,0578 → **18%**; mulher de 30 anos, 3 dobras
somando 60 mm → **24%**.

**Petroski (1995), brasileiros** [não confirmado: o artigo original não foi aberto]. A versão de 5 dobras foi a única
sem diferença da pesagem embaixo da água em mulheres militares (r = 0,74) e foi adequada em idosos [secundário]. Uma
versão de 4 dobras (tríceps, subescapular, suprailíaca e panturrilha medial) aparece citada como
D = 1,10726863 − 0,00081201 × S + 0,00000212 × S² − 0,00041761 × idade [secundário; não está claro para qual sexo].
**Petroski só entra quando o revisor trouxer os coeficientes do original**, por sexo.

Durnin e Womersley (1974, 4 dobras, 12 equações por sexo e idade) [confirmado] subestimaram a gordura num estudo com
modelo de 4 compartimentos [secundário]; ficam fora do rascunho (ver "Para o revisor").

### Os cuidados

- Toda equação vale melhor na população em que foi feita [secundário]. O app mostra a equação usada no "Por que este
  número".
- As dobras dependem muito do avaliador e do adipômetro [secundário]: a série junta só a **mesma equação e o mesmo
  avaliador**. "Mudou" segue [mudou.md](mudou.md) (proposta: 2 pontos).
- **Não liga a Katch-McArdle** no rascunho (DEC-068; `motor.md`, peça 1).

## Os limites fixos por cima

- Nenhum número deste protocolo muda os limites 1 a 14 de `ciencia.md`.
- Com `alerta_seguranca` de transtorno alimentar, os números ficam fechados, mesmo no Modo profissional.
- De 14 a 17 (DEC-012, DEC-052, DEC-066): não existe.

## De 14 a 17 anos

Não vale. Ver [adolescentes.md](adolescentes.md).

## Quando indica um profissional

O protocolo já pressupõe o avaliador. A Dani indica o mesmo avaliador para a reavaliação e não interpreta o resultado
além da equação.

## O que muda no Modo profissional

Este protocolo inteiro é do Modo profissional. Com a chave desligada, vale só o resultado digitado (acima).

## Fontes

- `medidas-corporais.md`, seção 5; `ciencia.md`, seção 9.
- Jackson e Pollock 1978 (PubMed 14748950); Jackson, Pollock e Ward 1980 (PubMed 7402053).
- Coeficientes: Fitness Tools (Jeff Allan) e Top End Sports [secundário].
- Petroski: RBCDH, mulheres militares [secundário].

## Para o revisor

1. **Confira os coeficientes** de Jackson-Pollock no artigo original (as fontes secundárias divergem na versão de 3
   dobras dos homens: há uma variante com peitoral, tríceps e subescapular, com outros coeficientes).
2. **Traga os coeficientes de Petroski (1995)** por sexo, e diga quais versões (4 ou 5 dobras) o app oferece.
3. Diga se entra Durnin e Womersley, e se a conversão de Siri vale para todos (ou Brozek em algum caso).
4. O corte de 5% para a terceira leitura é o da ISAK para os níveis 2 e 3 [secundário]; confirme.
5. A regra de quem pode fazer a avaliação (resoluções do CFN e do CONFEF) está [não confirmado].
