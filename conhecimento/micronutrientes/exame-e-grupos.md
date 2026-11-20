---
id: micronutrientes.exame-e-grupos
versao: 0.1.0
titulo: Exame fora da faixa e os grupos das últimas 4 semanas
area: micronutrientes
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
decisoes: DEC-051, DEC-053, DEC-064, DEC-065
fontes:
  - docs/pesquisa/micronutrientes.md (conferência de 20/11/2026, seções 5 e 7)
  - docs/pesquisa/exames-laboratoriais.md (ferritina, B12, vitamina D)
  - docs/fluxo/ia.md (seção 9.1, texto fixo por marcador)
  - docs/fluxo/arvore.md (C10 e E7)
  - docs/fluxo/cenarios.md (cenário 14)
  - Ross e col. JCEM 2011 (https://pmc.ncbi.nlm.nih.gov/articles/PMC3046611)
  - Pawlak e col. 2013 (https://pubmed.ncbi.nlm.nih.gov/23356638/)
parametros:
  janela_exame_semanas: 4
  marcadores: ferritina, vitamina_d_25oh, b12
  faixa_usada: faixa_do_laudo
  sugestao_comida_por_exame: nao
  sugestao_suplemento_por_exame: nao
exercicios:
---

# Exame fora da faixa e os grupos das últimas 4 semanas

**Rascunho para revisão do CRN.** Não vale para o motor até `estado: aprovado` (DEC-051).

## Para quem vale

- 18 anos ou mais, que enviou um exame por iniciativa própria (a Dani **nunca pede** exame; DEC-065, Q-119).
- Marcadores: **ferritina**, **25-OH vitamina D** e **B12**, quando o valor confirmado pela pessoa está **fora da
  faixa do laudo**, mas **não é valor crítico**.
- Valor crítico (por exemplo, 25-OH vitamina D acima de 100 ng/mL, `exames-laboratoriais.md`) não é deste protocolo:
  vai para a mensagem fixa 9.2 e o `alerta_seguranca` (DEC-065), pela lista de críticos da pasta `exames/`, que o
  médico revisa (Q-153).

## As regras

### O que aparece, nesta ordem (E7b e C10)

1. O texto fixo do marcador (`ia.md`, 9.1): o que mede, o que mexe nele, a faixa do laudo, quem procurar, e "Este
   valor ficou fora da faixa do laboratório. Vale levar ao médico." Os valores da pessoa entram nos lugares marcados.
2. **Ao lado**, os grupos das **últimas 4 semanas** ligados ao marcador (`janela_exame_semanas`):

| Marcador | Grupo ao lado | O que mais | Nunca |
| --- | --- | --- | --- |
| Ferritina | Dias com fonte de ferro (ex.: "9 de 28 dias") e dias com feijão | — | "coma mais feijão por causa da ferritina"; "tome ferro" |
| 25-OH vitamina D | Nenhum grupo de comida: a comida explica pouco | Um texto fixo sobre sol e exame (rascunho abaixo) | "tome vitamina D"; dose |
| B12 | Se a pessoa marcou vegetariano ou vegano (`escolhas_alimentares`) e se registra suplemento de B12 | O texto fixo 9.3, se ainda não foi mostrado | "tome B12"; dose |

3. A indicação: **médico ou nutricionista**.

### O que a Dani diz e o que não diz

- Diz que a comida **explica só uma parte** do exame. Fora do Modo profissional, usa **só textos fixos** por
  marcador, sem texto gerado com os valores (DEC-065, Q-124).
- **Não** sugere comida nem suplemento por causa do exame (`sugestao_comida_por_exame: nao`,
  `sugestao_suplemento_por_exame: nao`; DEC-064, Q-147; DEC-065, Q-125).
- **Não** diz "você tem", "anemia", "deficiência", nem "o exame está baixo por causa da comida".
- **Não** pausa metas: fora da faixa, não crítico, o app mostra e indica (DEC-065, Q-126).
- **Usa a faixa do laudo** da pessoa (`faixa_usada: faixa_do_laudo`), nunca um corte próprio.

### Por que a comida explica pouco (base para os textos)

- **Ferritina:** a ligação entre o ferro ingerido e a ferritina é **fraca e inconsistente** entre estudos (Austrália,
  Dinamarca, França, Japão) [secundário]. Perda de sangue, menopausa, doação e absorção pesam mais. A ferritina sobe
  com inflamação e depois de treino forte **[não confirmado; conhecimento prévio]**.
- **Vitamina D:** num estudo, o total ingerido explicou **9%** da variação da 25-OH vitamina D [secundário]. O sol é o
  principal fator. A RDA de 15 µg (600 UI) corresponde a manter pelo menos 20 ng/mL com pouco sol [confirmado, Ross e
  col. 2011].
- **B12:** a falta se confirma com outros exames (ácido metilmalônico, holotranscobalamina) [confirmado, no resumo,
  Pawlak 2013] e pode aparecer cerca de 2 anos depois de começar uma alimentação vegetal [secundário].

### Rascunho do texto fixo de vitamina D (para o CRN)

"A vitamina D depende mais do sol do que da comida. Por isso, os seus registros de comida dizem pouco sobre este
exame. Quem interpreta o resultado com você é o médico."

## Os limites fixos por cima

- **Limite 13:** se a pessoa registra suplemento acima do teto, vale o aviso de [tetos.md](tetos.md), também aqui.
- A lista de valores críticos (pasta `exames/`, revisada pelo médico) vem antes deste protocolo.
- As mensagens fixas (DEC-011) não são geradas pela IA.

## De 14 a 17 anos

Este protocolo **não vale** de 14 a 17. Nessa faixa, **a Dani não lê exame** (DEC-064, Q-149): só o responsável envia,
com indicação ao pediatra ou hebiatra (DEC-065, Q-123). Veja [adolescentes.md](adolescentes.md).

## Quando indica um profissional

Sempre que este protocolo é usado: médico para o exame, nutricionista para a comida.

## O que muda no Modo profissional

Com a chave ligada e um protocolo de exames do CRN aprovado (pasta `exames/`), a sugestão de comida por causa do
exame pode aparecer (DEC-065, Q-125). Os miligramas da semana aparecem ao lado, pelo
[nutrientes-profissional.md](nutrientes-profissional.md). **Suplemento e dose** continuam fora deste protocolo: são do
protocolo de suplementos, assinado.

## Fontes

- `micronutrientes.md`, seção 7; `exames-laboratoriais.md`.
- Ross e col. 2011 [confirmado]; Pawlak e col. 2013 [confirmado, no resumo].
- Estudos de ferro e ferritina (Cambridge, Nutrients 2018) [secundário].

## Para o revisor

1. Para a 25-OH vitamina D, a proposta não mostra grupo de comida ao lado. O CRN concorda?
2. O rascunho do texto fixo de vitamina D precisa de revisão e publicação (DEC-011).
3. Ferritina e inflamação **[não confirmado]**: o texto 9.1 já cita inflamação e treino forte. O CRN confere.
4. A pesquisa propunha indicar o exame de B12 a vegetarianos sem exame no último ano. Isso **conflita com a DEC-065**
   (a Dani nunca pede exame). O protocolo segue a DEC-065: indica o profissional, não o exame.
