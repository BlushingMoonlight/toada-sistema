# As pranchetas do Toada

Para o Jean e as sessões que desenham. Escrito em 02/12/2026 (DEC-115), pelo ADR 0004 do `saas-standards` ("Design:
fluxo → pesquisa → HTML → código"). O desenho mora no código: as telas reais da Fase 3 nascem da prancheta **aprovada
pelo Jean**, não do protótipo da Fase 2, que fica como o ponto de partida.

- **A pesquisa que manda no redesenho:** [`docs/pesquisa/design.md`](../pesquisa/design.md), seção 9 (a tabela "O que
  muda nas telas do protótipo").
- **O sistema:** os valores só no `toada/assets/design/tokens.css`; as peças só no `toada/assets/design/componentes.css`.
  As telas só montam componentes. Valor novo nasce no `tokens.css`; peça nova, no `componentes.css`.

## Como uma prancheta é feita

```mermaid
flowchart LR
    A["Fluxo<br/>docs/fluxo/"] --> B["Pesquisa<br/>pesquisa/design.md"]
    B --> C["Prancheta da seção<br/>toada/prototipo/pranchetas/secao-N/"]
    C --> D["Rodadas de ajuste<br/>lista numerada do Jean"]
    D --> C
    C --> E["Aprovada<br/>PR registra aqui"]
    E --> F["Telas reais"]
```

- **Uma prancheta por seção da árvore** ([`arvore.md`](../fluxo/arvore.md)), na ordem de [`telas.md`](telas.md): a
  página `toada/prototipo/pranchetas/secao-N/index.html` (com `noindex`, fora do sitemap) mostra lado a lado:
  - **o redesenho:** cada tela e estado da seção, uma página HTML de verdade (dá para tocar), com o trecho do fluxo de
    onde veio em cima (o código e o título da tela na `arvore.md`);
  - **"O que mudou e por quê":** a lista numerada, com a seção da pesquisa, logo abaixo das telas, na mesma área;
  - **o ponto de partida:** as telas do protótipo da Fase 2 (`toada/prototipo/<seção>/`), como estão.
- **As peças novas** entram no `componentes.css` como variantes dos componentes de sempre (por exemplo,
  `.secoes--pilula`), para o ponto de partida continuar igual. Com a seção aprovada, cada variante vira o padrão do seu
  componente, uma vez, e não tela por tela.
- **O design decide como mostrar, nunca o quê** (DEC-039): se a prancheta pedir uma tela, uma ação ou um toque
  diferente, a mudança entra antes em `docs/fluxo/`, com DEC, e vira questão para o Jean enquanto não for decidida (como
  a Q-187, que virou a DEC-113).

## Como o Jean aprova

1. Abre a prancheta no iPad (o link do GitHub Pages, depois do Merge do `toada`) ou as capturas linkadas no PR.
2. Lê "O que mudou e por quê" e compara com o ponto de partida, embaixo.
3. Responde **"Aprovado"** ou a **lista numerada do que mudar** ("1. o título menor; 2. o botão embaixo"), tudo de uma
   vez.
4. Com a seção aprovada, um PR registra a aprovação aqui (a tabela abaixo) e, se o redesenho pediu, as mudanças de fluxo,
   com DEC nova. Só então as telas reais da seção são escritas.

## Como gastar pouco a cada ajuste

- **Em lote:** a sessão faz todos os itens da lista numerada numa rodada só.
- **Só o trecho:** a sessão muda as linhas certas da tela, do componente ou do token; nunca reescreve a página inteira,
  nem relê o arquivo todo a cada rodada.
- **Capturas na medida:** durante as rodadas, só as telas que mudaram, em 390 px e claro. O **jogo completo** (390 e 820
  px, claro e escuro, os estados e a prancheta inteira) só na rodada final, antes do PR, em
  `docs/design/capturas/pranchetas/secao-N/`.
- **Conserto pequeno sem mudança de layout** vai direto ao código, sem prancheta.

## As seções

| Seção | Telas | Prancheta | Situação |
| --- | --- | --- | --- |
| 1. Começo | Passos 1 a 17, R1 | — | A fazer |
| 2. Hoje e a conversa | H (adulto e 14 a 17), P, PQ | `toada/prototipo/pranchetas/secao-2/` | Pronta, esperando o Jean |
| 3. Comida | C a C10 | — | A fazer |
| 4. Treino | T a T11 | — | A fazer |
| 5. Evolução | E a E9 | — | A fazer |
| 6. Você e o responsável | V a V14, R a R7 | — | A fazer |
| 7. Administrador | AE, AH, AP a AY | — | A fazer |

A seção 2 veio antes da 1 porque fixa os padrões que as outras usam: a barra das seções, a ação fixa, a linha de meta e
a ação rápida.

### A seção 2: Hoje e a conversa

- **O endereço**, depois do Merge do `toada`:
  `https://blushingmoonlight.github.io/toada/prototipo/pranchetas/secao-2/` (as telas: `h.html`, `h-adolescente.html`,
  `p.html` e `pq.html`).
- **As capturas** (02/12/2026): [Hoje 390 claro](capturas/pranchetas/secao-2/h-390-claro.png) ·
  [escuro](capturas/pranchetas/secao-2/h-390-escuro.png) · [820 claro](capturas/pranchetas/secao-2/h-820-claro.png) ·
  [escuro](capturas/pranchetas/secao-2/h-820-escuro.png); [Hoje de 14 a 17 390 claro](capturas/pranchetas/secao-2/h-adolescente-390-claro.png) ·
  [escuro](capturas/pranchetas/secao-2/h-adolescente-390-escuro.png) ·
  [820 claro](capturas/pranchetas/secao-2/h-adolescente-820-claro.png) ·
  [escuro](capturas/pranchetas/secao-2/h-adolescente-820-escuro.png); [Conversa 390 claro](capturas/pranchetas/secao-2/p-390-claro.png) ·
  [escuro](capturas/pranchetas/secao-2/p-390-escuro.png) · [820 claro](capturas/pranchetas/secao-2/p-820-claro.png) ·
  [escuro](capturas/pranchetas/secao-2/p-820-escuro.png); [Por que este número 390 claro](capturas/pranchetas/secao-2/pq-390-claro.png) ·
  [escuro](capturas/pranchetas/secao-2/pq-390-escuro.png) · [820 claro](capturas/pranchetas/secao-2/pq-820-claro.png) ·
  [escuro](capturas/pranchetas/secao-2/pq-820-escuro.png); a prancheta inteira em
  [390](capturas/pranchetas/secao-2/prancheta-390-claro.png) e [820](capturas/pranchetas/secao-2/prancheta-820-claro.png).
- **O que entrou:** o redesenho da pesquisa (seção 9.8, linha "2. Hoje"), com a DEC-113 (no Hoje, "Falar com a Dani" só
  no botão do topo; as ações rápidas "Registrar refeição" e "+ água"), e a lista "O que mudou e por quê" dentro da área
  do redesenho.
- **As variantes novas** do `componentes.css`: `.dani--titulo`, `.atalhos--dois`, `.linha--destaque`, `.metas` e
  `.meta`, `.partes` e `.parte`, `.numero-tela`, `.secoes--pilula` e `.compositor--inteiro`.

## Questões abertas para o Jean

Nenhuma.
