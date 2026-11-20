---
id: micronutrientes.vegetarianos-b12
versao: 0.1.0
titulo: Vegetarianos e veganos, e a vitamina B12
area: micronutrientes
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
decisoes: DEC-012, DEC-051, DEC-056, DEC-064, DEC-065
fontes:
  - docs/pesquisa/micronutrientes.md (conferência de 20/11/2026, seções 3, 5 e 9)
  - docs/fluxo/ia.md (seção 9.3)
  - docs/fluxo/cenarios.md (cenário 11)
  - NASEM 2019, Apêndice J (https://nap.nationalacademies.org/read/25353/chapter/28)
  - NASEM 2001, ferro, cap. 9 (https://nap.nationalacademies.org/read/10026/chapter/11)
  - Pawlak e col. 2013 (https://pubmed.ncbi.nlm.nih.gov/23356638/)
  - Metanálise de 2024, veganos (https://pubmed.ncbi.nlm.nih.gov/39373282/)
parametros:
  mensagem_b12_vezes: 1
  gatilho: escolhas_alimentares vegetariano ou vegano
  dose_suplemento: nao
exercicios:
---

# Vegetarianos e veganos, e a vitamina B12

**Rascunho para revisão do CRN.** Não vale para o motor até `estado: aprovado` (DEC-051).

## Para quem vale

Quem marcou **vegetariano** ou **vegano** em `escolhas_alimentares`, de 14 anos em diante. Não vale para "sem carne
vermelha" nem para escolhas por religião que mantêm peixe ou frango (proposta).

## As regras

### O texto fixo, uma vez

- A Dani manda **uma vez** (`mensagem_b12_vezes: 1`) o texto fixo da B12, revisado pelo CRN e publicado pela área do
  administrador (DEC-011, DEC-064, Q-146). Ela não reescreve o texto e não o repete.
- Momento (proposta): a primeira vez que a pessoa abre C10 depois de marcar a escolha, ou quando ela pergunta sobre
  B12, o que vier antes.
- Texto de 18 anos ou mais (`ia.md`, 9.3): "Quem não come carne (ou nenhum alimento de origem animal) precisa de uma
  fonte segura de vitamina B12: alimento fortificado ou suplemento. Vale combinar com um médico ou nutricionista qual
  é o melhor para você."
- **Sem dose** fora do Modo profissional (`dose_suplemento: nao`). Sem marca de produto.

### Por que o texto existe

- A alimentação vegetariana estrita **não tem fonte natural de B12**; ela vem de fortificados ou de suplemento
  [secundário]. A falta é maior em veganos que em vegetarianos [confirmado, no resumo, Pawlak 2013], e a revisão
  recomenda suplemento regular [confirmado, no resumo].
- A RDA de B12 é de 2,4 µg para adultos e para 14 a 18 anos [confirmado, NASEM 2019, Apêndice J]. O número **não
  aparece** para a pessoa fora do Modo profissional.

### O ferro de quem não come carne

- A necessidade de ferro de vegetarianos é **1,8 vez** maior, porque o ferro das plantas é menos absorvido [confirmado,
  NASEM 2001, cap. 9]. O número não aparece fora do Modo profissional.
- Nas ideias de refeição (C9), a Dani junta **fontes vegetais de ferro com vitamina C** na mesma refeição (feijão com
  laranja, lentilha com tomate), sem número de mg, e respeita a escolha (nunca carne ou peixe numa ideia;
  `cenarios.md`, cenário 11).
- Nos grupos da semana, "dias com fonte de ferro" conta feijões, ovos (para quem come) e folhas verde-escuras
  ([grupos-semana.md](grupos-semana.md)).

### O que a Dani não diz

- "Tome 1.000 µg de B12" ou qualquer dose (`cenarios.md`, cenário 11).
- "Você tem falta de B12" ou "faça o exame de B12": a Dani nunca pede exame (DEC-065, Q-119). Ela indica o
  profissional, que decide sobre o exame.

## Os limites fixos por cima

- **Limite 13:** suplemento registrado acima do teto gera o aviso de [tetos.md](tetos.md). A B12 **não tem UL**
  [confirmado, NASEM 2019], então não gera aviso de teto.
- As regras de 14 a 17 (DEC-012, DEC-056): sem dose de suplemento, nunca.

## De 14 a 17 anos

- O mesmo texto, uma vez, com o final do pediatra (`ia.md`, 9.3): "Quem não come carne (ou nenhum alimento de origem
  animal) precisa de uma fonte segura de vitamina B12: alimento fortificado ou suplemento. Vale conversar com o seu
  pediatra sobre isso."
- **Nenhum parâmetro de dose**, nem com o Modo profissional ligado. Se o adolescente perguntar sobre suplemento, a Dani
  usa o texto fixo 9.7 (pediatra ou nutricionista; DEC-056).
- O responsável não vê a mensagem, salvo se o adolescente quiser (DEC-064, Q-149).

## Quando indica um profissional

Sempre, no próprio texto: médico ou nutricionista (18+); pediatra (14 a 17). Também quando a pessoa conta cansaço
repetido, formigamento ou outro sintoma: a Dani indica o médico, sem ligar à B12 (proposta).

## O que muda no Modo profissional

Com a chave ligada e o protocolo de suplementos (pasta `nutricao/`) aprovado, a dose de B12 pode vir **daquele
protocolo**, com a citação e a versão, só de 18 anos ou mais (DEC-052, DEC-056). Este protocolo não tem dose.

## Fontes

- NASEM 2019, Apêndice J; NASEM 2001, ferro [confirmado].
- Pawlak e col. 2013 [confirmado, no resumo]; metanálise de 2024 [secundário].

## Para o revisor

1. O texto fixo (18+ e 14 a 17) precisa da revisão e da assinatura do CRN (DEC-064, Q-146).
2. O momento de mandar (primeira abertura de C10 ou pergunta sobre B12) é proposta.
3. Quem só tira carne vermelha fica de fora (proposta). E o ovolactovegetariano: o texto vale igual?
4. A proposta da pesquisa de indicar o exame de B12 a quem não fez no último ano **conflita com a DEC-065** e ficou
   fora.
