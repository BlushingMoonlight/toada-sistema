# O Toada no Figma

Escrito em 01/12/2026; no mesmo dia, o plano Starter, a leitura pelo script e um arquivo por seção
(DEC-112). A trilha de design do ADR 0004 do `saas-standards` (atualizado em 01/12/2026): fluxo, pesquisa,
Figma e só então código (DEC-109). O protótipo em HTML (`toada/prototipo/`) é o ponto de partida; as telas reais da
Fase 3 nascem do Figma **aprovado pelo Jean**, não do HTML.

- **O arquivo:** "Toada — App", https://www.figma.com/design/BmLfHWvoBSwXnsY9tQfVwa (no time do Jean no Figma), com a
  Capa, os Tokens e a seção 2. Cada seção seguinte ganha um arquivo próprio (DEC-112), listado na tabela "As seções".
- **A pesquisa que manda no redesenho:** [`docs/pesquisa/design.md`](../pesquisa/design.md), seção 9 (a tabela "O que
  muda nas telas do protótipo").

## Como o arquivo está montado

- **Capa:** o que é o arquivo, como se aprova e a situação de cada seção.
- **Tokens:** as cores do `toada/assets/design/tokens.css`, em claro e escuro. Os valores ficam nas variáveis locais
  "Cor (tokens.css)" (`claro/cor-...` e `escuro/cor-...`) e "Medidas (tokens.css)" (espaços, alvos, raios, bordas).
  **Valor novo nasce no `tokens.css`** (num PR no `toada`) e só depois vira variável; o Figma nunca inventa um valor.
- **Uma seção da árvore por arquivo** ([`arvore.md`](../fluxo/arvore.md)), na ordem de [`telas.md`](telas.md), cada
  arquivo com a Capa, os Tokens e a página da seção (DEC-112). Em cada seção:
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
a mudança entra antes em `docs/fluxo/`, com DEC, e vira questão para o Jean enquanto não for decidida (como a Q-187,
que virou a DEC-113).

## As seções

| Seção | Telas | Situação |
| --- | --- | --- |
| 1. Começo | Passos 1 a 17, R1 | A fazer |
| 2. Hoje e a conversa | H (adulto e 14 a 17), P, PQ | Antes e depois prontos, esperando o Jean (com o ajuste abaixo) |
| 3. Comida | C a C10 | A fazer |
| 4. Treino | T a T11 | A fazer |
| 5. Evolução | E a E9 | A fazer |
| 6. Você e o responsável | V a V14, R a R7 | A fazer |
| 7. Administrador | AE, AH, AP a AY | A fazer |

A seção 2 veio antes da 1 porque fixa os padrões que as outras usam: a barra das seções, a ação fixa, a linha de meta e
a ação rápida.

## Como o Claude lê e escreve no Figma (DEC-112)

O Jean fica no plano **Starter** do Figma (DEC-112, responde a Q-186), como no ADR 0004 do `saas-standards` (seção
"Como ler e escrever no Figma").

- **Ler, sempre pelo script:** `node scripts/figma_ler.mjs <link ou fileKey> [nodeId ...] [--pasta saida]`. Sem
  `nodeId`, lista as páginas e as telas do arquivo, com o id de cada uma; com `nodeId`, grava a captura (`.png`) e a
  estrutura (`.json`: textos, tamanhos, cores, posições). Usa a API REST do Figma com o `FIGMA_TOKEN` (token pessoal,
  só leitura de arquivo, nas variáveis do ambiente do Claude Code; nunca no repositório). As capturas vão para a pasta
  de rascunho da sessão (a pasta padrão, `figma/`, fica fora do git). Em 01/12/2026, a lista das páginas do "Toada —
  App" e a captura da área "Depois" da seção 2 vieram por ele.
- **Escrever, pelo MCP do Figma** (`use_figma`). O ADR 0004 diz que a escrita não entra no limite do Starter, mas em
  01/12/2026 a primeira chamada desta sessão (ainda antes de mudar qualquer coisa) foi recusada com o aviso "You've
  reached the Figma MCP tool call limit on the Starter plan". Enquanto o conector estiver no limite, o Claude não
  escreve no Figma; o que for pequeno o Jean faz à mão, com o passo a passo abaixo.
- **Conferir o código** das telas reais pelas capturas do Playwright do próprio HTML, que não gastam o Figma.
- **Um arquivo por seção:** o Starter aceita **3 páginas** por arquivo. O "Toada — App" fica com a Capa, os Tokens e a
  seção 2; a seção 1 (e cada uma das seguintes) nasce num arquivo próprio, com a mesma Capa e os mesmos Tokens.
- **O escuro em variáveis à parte:** o Starter tem **1 modo** de variável. As cores do escuro ficam nas variáveis
  `escuro/cor-...`, ao lado das `claro/cor-...`, na mesma coleção "Cor (tokens.css)"; as telas do escuro ainda não
  foram desenhadas.

## O ajuste pendente da seção 2

A área "Depois" (a seção do Figma em volta das quatro telas) termina antes da lista "O que mudou e por quê": a área
termina em y=2600 (1.100 de altura), e a lista vai até y≈2817, uns 217 para fora da área. Lido pelo script em 01/12/2026. O ajuste não
saiu pelo conector (o limite, acima). Como o Jean faz no iPad, antes de aprovar:

1. No Figma, abrir a página "2 · Hoje e a conversa (H, P, PQ)".
2. Tocar no nome da área "Depois — redesenho pela pesquisa" (o rótulo no canto de cima) para selecioná-la.
3. Puxar a borda de baixo da área para baixo até passar a lista "O que mudou e por quê", com uma folga.
4. Na lista, a segunda linha ainda diz "— a confirmar pelo Jean" sobre "Falar com a Dani": já está decidido (DEC-113);
   pode trocar por "(DEC-113)" ou deixar, porque a aprovação fica registrada aqui.

Se o Jean preferir, o Claude faz o ajuste quando o conector voltar a aceitar chamadas.

## Questões abertas para o Jean

Nenhuma. A Q-186 virou a DEC-112 (o Starter), a Q-187, a DEC-113 ("Falar com a Dani" só no botão do topo do Hoje) e a
Q-188, a DEC-114 (a tela não fica acesa sozinha no treino).
