# As pranchetas do Toada

Para o Jean e as sessões que desenham. Escrito em 02/12/2026 (DEC-115), pelo ADR 0004 do `saas-standards` ("Design:
fluxo → pesquisa → HTML → código"), e depois pelas DEC-116 a DEC-122 (o que acontece na aprovação). **A rodada fechou em 05/12/2026 (DEC-122):** as 7
seções foram aprovadas e aplicadas no protótipo, e não sobra prancheta no `toada`. O desenho mora no código: as
telas reais da Fase 3 nascem da prancheta **aprovada pelo Jean**, já aplicada nas telas do protótipo daquela seção.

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
    E --> G["Variantes viram o padrão<br/>e a seção vai para o protótipo"]
    G --> F["Telas reais"]
```

- **Uma prancheta por seção da árvore** ([`arvore.md`](../fluxo/arvore.md)), na ordem de [`telas.md`](telas.md): a
  página `toada/prototipo/pranchetas/secao-N/index.html` (com `noindex`, fora do sitemap) mostra lado a lado:
  - **o redesenho:** cada tela e estado da seção, uma página HTML de verdade (dá para tocar), com o trecho do fluxo de
    onde veio em cima (o código e o título da tela na `arvore.md`);
  - **"O que mudou e por quê":** a lista numerada, com a seção da pesquisa, logo abaixo das telas, na mesma área;
  - **o ponto de partida:** as telas do protótipo da Fase 2 (`toada/prototipo/<seção>/`), como estão.
- **As peças novas** entram no `componentes.css` como variantes dos componentes de sempre (por exemplo,
  `.passo--escrito`), para o ponto de partida continuar igual. Com a seção aprovada, cada variante vira o padrão do seu
  componente, uma vez, e não tela por tela.
- **O design decide como mostrar, nunca o quê** (DEC-039): se a prancheta pedir uma tela, uma ação ou um toque
  diferente, a mudança entra antes em `docs/fluxo/`, com DEC, e vira questão para o Jean enquanto não for decidida (como
  a Q-187, que virou a DEC-113).

## Como o Jean aprova

1. Abre a prancheta no iPad (o link do GitHub Pages, depois do Merge do `toada`) ou as capturas linkadas no PR.
2. Lê "O que mudou e por quê" e compara com o ponto de partida, embaixo.
3. Responde **"Aprovado"** ou a **lista numerada do que mudar** ("1. o título menor; 2. o botão embaixo"), tudo de uma
   vez.
4. Com a seção aprovada, um PR (DEC-116):
   - registra a aprovação aqui (a tabela abaixo) e, se o redesenho pediu, as mudanças de fluxo, com DEC nova;
   - faz as variantes virarem o padrão no `componentes.css`, uma vez (o que só aquela tela usa fica como modificador de
     papel, como `.dani--titulo`);
   - aplica o desenho aprovado nas telas da seção no protótipo (`toada/prototipo/<seção>/`), em todos os estados;
   - tira a prancheta da seção do `toada`, para não haver duas cópias da mesma tela; as capturas dela ficam aqui como
     registro.
   Só então as telas reais da seção são escritas, a partir das telas do protótipo.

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
| 1. Começo | Passos 1 a 17, R1 | Aplicada em `toada/prototipo/comeco/` | Aprovada em 03/12/2026 (DEC-117) |
| 2. Hoje e a conversa | H (adulto e 14 a 17), P, PQ | Aplicada em `toada/prototipo/hoje/` | Aprovada em 03/12/2026 (DEC-116) |
| 3. Comida | C a C10 | Aplicada em `toada/prototipo/comida/` | Aprovada em 03/12/2026 (DEC-118) |
| 4. Treino | T a T11 | Aplicada em `toada/prototipo/treino/` | Aprovada em 03/12/2026 (DEC-119) |
| 5. Evolução | E a E9 | Aplicada em `toada/prototipo/evolucao/` | Aprovada em 04/12/2026 (DEC-120) |
| 6. Você e o responsável | V a V14, R a R7 | Aplicada em `toada/prototipo/voce/` e `toada/prototipo/responsavel/` | Aprovada em 04/12/2026 (DEC-121) |
| 7. Administrador | AE, AH, AP a AY | Aplicada em `toada/prototipo/admin/` (só as 7 telas da prancheta) | Aprovada em 04/12/2026 (DEC-122) |

A seção 2 veio antes da 1 (e foi aprovada primeiro) porque fixa os padrões que as outras usam: a barra das seções, a ação fixa, a linha de meta e
a ação rápida.

### A seção 2: Hoje e a conversa

- **Aprovada pelo Jean em 03/12/2026** ("Aprovado"), sem ajuste (DEC-116). O desenho está aplicado nas 41 telas de
  `toada/prototipo/hoje/`, e a prancheta saiu do `toada`.
- **As telas aplicadas** (03/12/2026, 390 px, claro): [Hoje](capturas/pranchetas/secao-2/aplicada-index-390-claro.png) ·
  [Hoje de 14 a 17](capturas/pranchetas/secao-2/aplicada-index-adolescente-390-claro.png) ·
  [Conversa](capturas/pranchetas/secao-2/aplicada-conversa-390-claro.png) ·
  [Por que este número](capturas/pranchetas/secao-2/aplicada-pq-390-claro.png).
- **As capturas da prancheta aprovada** (02/12/2026, o registro): [Hoje 390 claro](capturas/pranchetas/secao-2/h-390-claro.png) ·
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
- **O que virou padrão** no `componentes.css` (DEC-116): a barra das seções em pílula, as ações rápidas com ícone e
  palavra na mesma linha, o campo e o "Enviar" inteiros; as metas (`.metas`, `.meta`), as partes (`.partes`, `.parte`) e
  o número da tela (`.numero-tela`) como componentes; `.dani--titulo` e `.linha--destaque` como modificadores de papel.

### A seção 1: o Começo

- **Aprovada pelo Jean em 03/12/2026** ("Aprovado"), sem ajuste (DEC-117). O desenho está aplicado nas 39 telas de passo de
  `toada/prototipo/comeco/`, e a prancheta saiu do `toada`.
- **As telas aplicadas** (03/12/2026, 390 px, claro): [nome](capturas/pranchetas/secao-1/aplicada-04-nome-390-claro.png) ·
  [primeira semana](capturas/pranchetas/secao-1/aplicada-14-proposta-390-claro.png).
- **As capturas da prancheta aprovada** (03/12/2026, o registro), em 390 e 820 px, claro e escuro:
  [boas-vindas](capturas/pranchetas/secao-1/01-boas-vindas-390-claro.png) ·
  [nascimento com erro](capturas/pranchetas/secao-1/02-nascimento-erro-390-claro.png) ·
  [nome](capturas/pranchetas/secao-1/04-nome-390-claro.png) · [corpo](capturas/pranchetas/secao-1/10-corpo-390-claro.png) ·
  [triagem](capturas/pranchetas/secao-1/12-triagem-390-claro.png) ·
  [carregando](capturas/pranchetas/secao-1/14-proposta-carregando-390-claro.png) ·
  [primeira semana](capturas/pranchetas/secao-1/14-proposta-390-claro.png) ·
  [responsável](capturas/pranchetas/secao-1/17-responsavel-390-claro.png) (o escuro e o 820 com o mesmo nome, trocando
  `390-claro` por `390-escuro`, `820-claro` ou `820-escuro`); a prancheta inteira em
  [820](capturas/pranchetas/secao-1/prancheta-820-claro.png).
- **O que entrou** (pesquisa, seção 9.8, linhas "Todas" e "1. Começo"): o passo escrito em cima ("Passo 4 de 16") e a
  barra fina embaixo, lido uma vez só pelo leitor de tela; o campo em foco nunca atrás da ação fixa (WCAG 2.2, 2.4.11);
  o texto que acompanha o tamanho escolhido no iPhone; o brilho do carregamento que para em uns 4 segundos; e, no passo
  14, as metas numa linha cada, como no Hoje aprovado.
- **O que virou padrão** no `componentes.css` (DEC-117): o `.passo` com o passo escrito em cima; o esqueleto que para em
  uns 4 segundos; na raiz (`html`), a fonte do sistema e o `scroll-padding-bottom` que tira o campo em foco de trás da
  ação fixa e da barra, em todas as seções.

### A seção 3: a Comida

- **Aprovada pelo Jean em 03/12/2026** ("Aprovado"), sem ajuste, inclusive as três ações rápidas uma por linha
  (DEC-118). O desenho está aplicado nas telas de `toada/prototipo/comida/` (as 18 que tinham as peças antigas, em todos
  os estados, e o estado novo `confira-mudou.html`, depois de mudar uma porção), e a prancheta saiu do `toada`.
- **As telas aplicadas** (03/12/2026, 390 px, claro): [Comida](capturas/pranchetas/secao-3/aplicada-index-390-claro.png) ·
  [Registrar](capturas/pranchetas/secao-3/aplicada-registrar-390-claro.png) ·
  [O que foi entendido](capturas/pranchetas/secao-3/aplicada-confira-390-claro.png) ·
  [Refeição](capturas/pranchetas/secao-3/aplicada-refeicao-390-claro.png) ·
  [Água e sal](capturas/pranchetas/secao-3/aplicada-agua-390-claro.png).
- **As capturas da prancheta aprovada** (03/12/2026, o registro), em 390 e 820 px, claro e escuro:
  [Comida](capturas/pranchetas/secao-3/c-390-claro.png) ·
  [Comida de 14 a 17](capturas/pranchetas/secao-3/c-adolescente-390-claro.png) ·
  [Registrar](capturas/pranchetas/secao-3/registrar-390-claro.png) ·
  [O que foi entendido](capturas/pranchetas/secao-3/confira-390-claro.png) ·
  [depois de mudar a porção](capturas/pranchetas/secao-3/confira-mudou-390-claro.png) ·
  [Produto do código](capturas/pranchetas/secao-3/codigo-390-claro.png) ·
  [Refeição](capturas/pranchetas/secao-3/refeicao-390-claro.png) · [Água e sal](capturas/pranchetas/secao-3/agua-390-claro.png)
  (o escuro e o 820 com o mesmo nome, trocando `390-claro` por `390-escuro`, `820-claro` ou `820-escuro`); a prancheta
  inteira em [820](capturas/pranchetas/secao-3/prancheta-820-claro.png).
- **O que entrou** (pesquisa, seção 9.8, linha "3. Comida", e os padrões das seções 1 e 2):
  - o total do dia (C) e a água (C7) em linhas de meta;
  - no C2, a câmera primeiro, com o quadro inteiro tocável, e as três ações rápidas com o ícone e a palavra na mesma
    linha, uma por linha;
  - no C3 e no C6, a porção de cada item com "−" e "+" de 52 px e o "Desfazer" no recado;
  - no C4, a tabela por porção em linhas.
- **O que virou padrão** no `componentes.css` (DEC-118): as ações rápidas, quando são três, uma por linha; a câmera
  (`a.camera`) que tira a foto com um toque; os itens de uma refeição (`.itens`, `.item`) e a porção (`.porcao`) como
  componentes.

### A seção 4: o Treino

- **Aprovada pelo Jean em 03/12/2026** ("Aprovado"), sem ajuste (DEC-119). O desenho está aplicado nas telas de
  `toada/prototipo/treino/` (as 18 que tinham as peças antigas, em todos os estados), e a prancheta saiu do `toada`.
- **As telas aplicadas** (03/12/2026, 390 px, claro): [Treino](capturas/pranchetas/secao-4/aplicada-index-390-claro.png) ·
  [Treino em andamento](capturas/pranchetas/secao-4/aplicada-serie-390-claro.png) ·
  [Fim do treino](capturas/pranchetas/secao-4/aplicada-fim-390-claro.png) ·
  [O ciclo do treino](capturas/pranchetas/secao-4/aplicada-ciclo-390-claro.png).
- **As capturas da prancheta aprovada** (03/12/2026, o registro), em 390 e 820 px, claro e escuro:
  [Treino](capturas/pranchetas/secao-4/t-390-claro.png) ·
  [Treino de 14 a 17](capturas/pranchetas/secao-4/t-adolescente-390-claro.png) ·
  [Treino em andamento](capturas/pranchetas/secao-4/serie-390-claro.png) ·
  [descanso](capturas/pranchetas/secao-4/serie-descanso-390-claro.png) ·
  [Fim do treino](capturas/pranchetas/secao-4/fim-390-claro.png) ·
  [Registrar atividade](capturas/pranchetas/secao-4/registrar-390-claro.png) ·
  [O ciclo do treino](capturas/pranchetas/secao-4/ciclo-390-claro.png) ·
  [Análise da sessão](capturas/pranchetas/secao-4/analise-390-claro.png)
  (o escuro e o 820 com o mesmo nome, trocando `390-claro` por `390-escuro`, `820-claro` ou `820-escuro`); a prancheta
  inteira em [820](capturas/pranchetas/secao-4/prancheta-820-claro.png).
- **O que entrou** (pesquisa, seção 9.8, linha "4. Treino", e os padrões das seções 1 a 3):
  - no T, o resumo da semana em linhas de meta (os treinos feitos e a semana do ciclo);
  - no T3, a tela de uso: no celular, a carga, as repetições e "Quanto ainda dava?" embaixo, perto do polegar e do
    "Feita"; a série anterior ao lado de cada número ("Carga · na última: 12 kg cada"); o passo escrito com a barra dos
    exercícios em cima; o que se usa de vez em quando junto, em cima; o descanso numa faixa. A tela não fica acesa
    sozinha (DEC-114);
  - no T4, no T6 e no T11, as escalas de 1 a 5 e de 1 a 10 com cinco números por linha;
  - no T10, as séries por músculo em linhas de meta.
- **O que virou padrão** no `componentes.css` (DEC-119): a série anterior dentro do rótulo do ajuste
  (`.ajuste__rotulo .num`); `.opcoes--escala`, `.tela--uso` com `.ajustes` e `.descanso` como modificadores de papel.

### A seção 5: a Evolução

- **Aprovada pelo Jean em 04/12/2026** ("Aprovado"), sem ajuste (DEC-120). O desenho está aplicado nas telas de
  `toada/prototipo/evolucao/` (as 23 que tinham as peças antigas, em todos os estados, inclusive o "Por que este número"
  da cintura e da carga da semana), e a prancheta saiu do `toada`.
- **As telas aplicadas** (04/12/2026, 390 px, claro): [Evolução](capturas/pranchetas/secao-5/aplicada-index-390-claro.png) ·
  [Peso e cintura](capturas/pranchetas/secao-5/aplicada-peso-390-claro.png) ·
  [Corrida e bike](capturas/pranchetas/secao-5/aplicada-corrida-390-claro.png) ·
  [Conferir o exame](capturas/pranchetas/secao-5/aplicada-exame-conferir-1-390-claro.png).
- **As capturas da prancheta aprovada** (o registro), em 390 e 820 px, claro e escuro:
  [Evolução](capturas/pranchetas/secao-5/e-390-claro.png) ·
  [Evolução de 14 a 17](capturas/pranchetas/secao-5/e-adolescente-390-claro.png) ·
  [Peso e cintura](capturas/pranchetas/secao-5/peso-390-claro.png) ·
  [Por que este número](capturas/pranchetas/secao-5/pq-tendencia-390-claro.png) ·
  [Corrida e bike](capturas/pranchetas/secao-5/corrida-390-claro.png) ·
  [Conferir a bioimpedância](capturas/pranchetas/secao-5/bio-conferir-390-claro.png) ·
  [Conferir o exame](capturas/pranchetas/secao-5/exame-conferir-1-390-claro.png)
  (o escuro e o 820 com o mesmo nome, trocando `390-claro` por `390-escuro`, `820-claro` ou `820-escuro`); a prancheta
  inteira em [820](capturas/pranchetas/secao-5/prancheta-820-claro.png).
- **O que entrou** (pesquisa, seção 9.8, linha "5. Evolução", e os padrões das seções 1 a 4):
  - no E, a constância em linhas de meta;
  - no E2, o peso pela tendência numa linha de meta e o gráfico das 4 semanas: a tendência em destaque, os pesos do dia
    apagados atrás, a legenda e a tabela por trás para o leitor de tela;
  - o "Por que este número" da tendência no desenho aprovado na seção 2 (a média do Toada não reescreve os dias
    passados, então o aviso da tendência que se revisa não entra);
  - no E4, os quilômetros por semana em barras, a desta semana em destaque, com a lista embaixo;
  - no E6a e no E7a, o passo escrito em cima com a barra fina, e o número lido em destaque.
- **O que virou padrão** no `componentes.css` (DEC-120): o gráfico (`.grafico`, com `.grafico__tendencia`,
  `.grafico__dia` e `.grafico__eixo`) e as barras por semana (`.grafico--barras`) como componentes, numa parte própria,
  "Gráficos".

### A seção 6: Você e o responsável

- **Aprovada pelo Jean em 04/12/2026** ("Aprovado"), sem ajuste (DEC-121), e aplicada em 05/12/2026. O desenho está aplicado nas telas de
  `toada/prototipo/voce/` e `toada/prototipo/responsavel/` (as 7 que tinham as peças antigas, inclusive o V12 esperando a
  confirmação), e a prancheta saiu do `toada`.
- **As telas aplicadas** (05/12/2026, 390 px, claro): [Você](capturas/pranchetas/secao-6/aplicada-index-390-claro.png) ·
  [Avisos](capturas/pranchetas/secao-6/aplicada-avisos-390-claro.png) ·
  [Responsável](capturas/pranchetas/secao-6/aplicada-responsavel-390-claro.png) ·
  [Permissões e limites](capturas/pranchetas/secao-6/aplicada-r-permissoes-390-claro.png).
- **As capturas da prancheta aprovada** (o registro), em 390 e 820 px, claro e escuro:
  [Você](capturas/pranchetas/secao-6/v-390-claro.png) ·
  [Você de 14 a 17](capturas/pranchetas/secao-6/v-adolescente-390-claro.png) ·
  [Avisos](capturas/pranchetas/secao-6/avisos-390-claro.png) ·
  [Responsável](capturas/pranchetas/secao-6/responsavel-390-claro.png) ·
  [Permissões e limites](capturas/pranchetas/secao-6/r-permissoes-390-claro.png) ·
  [Avisos e tempo de uso](capturas/pranchetas/secao-6/r-avisos-390-claro.png)
  (o escuro e o 820 com o mesmo nome, trocando `390-claro` por `390-escuro`, `820-claro` ou `820-escuro`); a prancheta
  inteira em [820](capturas/pranchetas/secao-6/prancheta-820-claro.png).
- **O que entrou** (pesquisa, seção 9.8, linha "6. Você e o responsável", a seção 9.7 e os padrões das seções 1 a 5):
  - no V, as mesmas linhas, na mesma ordem, em três grupos com um título curto ("Sobre você", "A Dani e o aparelho",
    "A conta");
  - no V8, "Quais avisos" numa lista só de chaves, com o estado na caixa marcada;
  - no V12 e no R3, o aviso "Começa no mais protegido": de 14 a 17, a conta começa no mais protegido, e o responsável
    só pode deixar mais restrito, nunca mais aberto (DEC-012);
  - no R3, as permissões numa lista só de chaves, com "Desligar deixa mais restrito.", e o que vale sempre na idade
    dele em linhas com o cadeado;
  - no R4, "Até 1 por dia é o máximo de 14 a 17." embaixo da escolha.
- **O que virou padrão** no `componentes.css` (DEC-121): o grupo com título (`.grupo`, `.grupo__titulo`), junto das
  listas, e a lista de chaves (`.opcoes--lista`), junto das escolhas. O aviso "Começa no mais protegido", as linhas com o
  cadeado e o limite de 14 a 17 embaixo da escolha são os componentes de sempre (`.aviso`, `.linha`, `.campo__ajuda`), e
  a página de componentes mostra cada um.

### A seção 7: o Administrador

- **Aprovada pelo Jean em 04/12/2026** ("Aprovado"), sem ajuste (DEC-122), e aplicada em 05/12/2026. O desenho está
  aplicado em `toada/prototipo/admin/`, só nas 7 telas da prancheta e em todos os estados delas (23 páginas), e a
  prancheta saiu do `toada`. As outras telas do administrador (a entrada, Pessoas, Falhas, Textos fixos, Protocolos,
  Relógios e Sistema) ficam como estão, no celular e no iPad.
- **As telas aplicadas** (05/12/2026, 820 px, claro):
  [Hoje do administrador](capturas/pranchetas/secao-7/aplicada-index-820-claro.png) ·
  [Ficha da pessoa](capturas/pranchetas/secao-7/aplicada-pessoa-820-claro.png) ·
  [Custo de IA](capturas/pranchetas/secao-7/aplicada-custo-820-claro.png) ·
  [Polar](capturas/pranchetas/secao-7/aplicada-relogio-polar-820-claro.png).
- **As capturas da prancheta aprovada** (o registro), em 390 e 820 px, claro e escuro:
  [Hoje do administrador](capturas/pranchetas/secao-7/ah-820-claro.png) ·
  [servidor sem resposta](capturas/pranchetas/secao-7/ah-servidor-820-claro.png) ·
  [Ficha da pessoa](capturas/pranchetas/secao-7/pessoa-820-claro.png) ·
  [Assinaturas](capturas/pranchetas/secao-7/assinaturas-820-claro.png) ·
  [Custo de IA](capturas/pranchetas/secao-7/custo-820-claro.png) ·
  [Polar](capturas/pranchetas/secao-7/relogio-polar-820-claro.png) ·
  [Segurança das pessoas](capturas/pranchetas/secao-7/seguranca-820-claro.png)
  (o celular e o escuro com o mesmo nome, trocando `820-claro` por `820-escuro`, `390-claro` ou `390-escuro`); a
  prancheta inteira em [820](capturas/pranchetas/secao-7/prancheta-820-claro.png).
- **O que entrou** (pesquisa, seção 9.8, linha "7. Administrador": denso, para o iPad, e os padrões das seções 1 a 6):
  - no iPad (760 px ou mais), os blocos em duas colunas, lidos na mesma ordem; o cabeçalho, os avisos e o que não é
    bloco na largura toda; no celular, uma coluna;
  - os números (os do dia no AH, o Custo de IA, as Assinaturas, o limite de uso da Polar) em linhas de meta, como no
    Hoje aprovado: o primeiro número em destaque, o resto no texto, a barra embaixo quando há uma.
- **O que virou padrão** no `componentes.css` (DEC-122): as duas colunas do administrador no iPad (`.tela--admin`),
  numa parte própria, com o botão de texto longo centrado quando quebra na coluna estreita. As linhas de meta são o
  `.metas` de sempre. A moldura de iPad em pé (`.prancheta__tela--ipad`, com dois tokens) fica com as peças da
  prancheta.

## Depois da rodada

- **Todas as seções aprovadas e aplicadas** (DEC-116 a DEC-122): o protótipo inteiro segue o desenho aprovado, e é dele
  que nascem as telas reais da Fase 3 ([`fase3/plano.md`](../fase3/plano.md), "As telas reais").
- **A conferência de 05/12/2026:** nenhuma prancheta sobrou no `toada`; nenhuma tela usa classe que o `componentes.css`
  não tenha, e nenhuma ficou com uma peça que uma seção aprovada trocou. Duas sobras sem efeito na tela: o
  `.botao--largo`, sem uso, e o `ajuste__numero` da série (T3), que só junta o número e a unidade numa linha.
- **Mudança de layout depois daqui** passa de novo por uma prancheta da seção, no mesmo método; as peças da prancheta
  continuam no `componentes.css` para isso.

## Questões abertas para o Jean

Nenhuma.
