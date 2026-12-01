# O Toada no Figma

Escrito em 01/12/2026. A trilha de design do ADR 0004 do `saas-standards` (atualizado em 01/12/2026): fluxo, pesquisa,
Figma e só então código (DEC-109). O protótipo em HTML (`toada/prototipo/`) é o ponto de partida; as telas reais da
Fase 3 nascem do Figma **aprovado pelo Jean**, não do HTML.

- **O arquivo:** "Toada — App", https://www.figma.com/design/BmLfHWvoBSwXnsY9tQfVwa (no time do Jean no Figma).
- **A pesquisa que manda no redesenho:** [`docs/pesquisa/design.md`](../pesquisa/design.md), seção 9 (a tabela "O que
  muda nas telas do protótipo").

## Como o arquivo está montado

- **Capa:** o que é o arquivo, como se aprova e a situação de cada seção.
- **Tokens:** as cores do `toada/assets/design/tokens.css`, em claro e escuro. Os valores ficam nas variáveis locais
  "Cor (tokens.css)" (`claro/cor-...` e `escuro/cor-...`) e "Medidas (tokens.css)" (espaços, alvos, raios, bordas).
  **Valor novo nasce no `tokens.css`** (num PR no `toada`) e só depois vira variável; o Figma nunca inventa um valor.
- **Uma página por seção da árvore** ([`arvore.md`](../fluxo/arvore.md)), na ordem de [`telas.md`](telas.md). Em cada
  uma:
  - **Antes:** as telas do protótipo, importadas como camadas editáveis (não como imagem), com o nome do arquivo de
    onde vieram;
  - **Depois:** o redesenho, com as variáveis e os componentes do arquivo; cada tela tem, em cima, o trecho do fluxo de
    onde veio (o código da tela e o título dela na `arvore.md`);
  - **O que mudou e por quê:** a lista, com a seção da pesquisa.
- **Componentes:** "Botão principal", "Ação rápida", "Linha de meta" (com o progresso como variante), "Barra de
  seções" e os ícones do `toada/assets/icones/phosphor.svg`.

## Como o Jean aprova

1. Abre a seção no Figma (iPad: o app do Figma ou o navegador).
2. Compara o antes e o depois e lê "O que mudou e por quê".
3. Comenta na seção: **"Aprovado"** ou o que mudar. O que mudar volta como um "Depois" novo, ao lado.
4. Com a seção aprovada, um PR registra a aprovação aqui (a tabela abaixo) e, se o redesenho pediu, as mudanças de
   fluxo na `arvore.md`, com DEC nova. Só então as telas reais dessa seção podem ser escritas.

O design decide **como** mostrar, nunca **o quê** (DEC-039): se o Figma pedir uma tela, uma ação ou um toque diferente,
a mudança entra antes em `docs/fluxo/`, com DEC, e vira questão para o Jean enquanto não for decidida (como a Q-187).

## As seções

| Seção | Telas | Situação |
| --- | --- | --- |
| 1. Começo | Passos 1 a 17, R1 | A fazer |
| 2. Hoje e a conversa | H (adulto e 14 a 17), P, PQ | Antes e depois prontos, esperando o Jean |
| 3. Comida | C a C10 | A fazer |
| 4. Treino | T a T11 | A fazer |
| 5. Evolução | E a E9 | A fazer |
| 6. Você e o responsável | V a V14, R a R7 | A fazer |
| 7. Administrador | AE, AH, AP a AY | A fazer |

A seção 2 veio antes da 1 porque fixa os padrões que as outras usam: a barra das seções, a ação fixa, a linha de meta e
a ação rápida.

## Os limites do plano Starter (Q-186)

O arquivo está no plano Starter do Figma, que:

- aceita **3 páginas** por arquivo (hoje: Capa, Tokens e a seção 2). A seção seguinte entra no lugar da anterior
  depois de aprovada, ou num arquivo próprio;
- aceita **1 modo** de variável: o escuro está nas variáveis `escuro/...`, e as telas do escuro ainda não foram
  desenhadas;
- limita o uso do conector do Figma pelo Claude: o limite acabou no fim da seção 2, em 01/12/2026 (a seção "Depois"
  ficou um pouco mais baixa que a lista do que mudou; o ajuste fica para a próxima sessão).

Com o plano Professional, cada seção ganha a sua página, o escuro vira um modo das mesmas variáveis e o conector deixa
de parar no meio de uma seção.

## Questões abertas para o Jean

- **Q-186** Qual plano do Figma (Starter ou Professional)? Ver acima e [`questoes-abertas.md`](../questoes-abertas.md).
- **Q-187** No Hoje, "Falar com a Dani" só no botão do topo, e duas ações rápidas? Ver a seção 9.8 da pesquisa, linha
  "2. Hoje".
- **Q-188** A tela acesa no treino em andamento (T3)? Comportamento novo, antes do desenho da seção 4.
