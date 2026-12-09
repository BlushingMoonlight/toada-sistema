# Sistema de design

Escrito em 19/11/2026. Fase 2, etapa 2. As regras do visual do Toada, na direção **A · Painel calmo** (DEC-040). O
fluxo continua mandando (DEC-039): as telas, as ações principais, a ordem e os toques são os de `docs/fluxo/`; este
documento diz **como** mostrar.

- **No `toada` (público):** `assets/design/tokens.css` (os valores), `assets/design/componentes.css` (os
  componentes), `assets/design/toada.js` (a data, o tema e a faixa das calorias), `assets/icones/phosphor.svg`, as
  fontes em `assets/fontes/`, a marca em `assets/marca/` e a página `prototipo/componentes/`, com cada componente em
  todos os estados.
- **Aqui:** estas regras, a voz e os textos ([voz.md](voz.md)), a marca ([marca.md](marca.md)), as capturas e a cópia do verificador
  (`scripts/verificar_design.mjs`; a fonte da regra fica no `toada`).

## 1. Os tokens são a única fonte

Nenhum arquivo escreve cor, tamanho de fonte, espaço, raio, sombra ou tempo de animação: só `var(--...)` do
`tokens.css`. O `verificar_design.mjs` bloqueia o que escapar, inclusive no atributo `style` do HTML.

| Grupo | Tokens |
| --- | --- |
| Cor | `--cor-fundo`, `--cor-superficie`, `--cor-superficie-2`, `--cor-texto`, `--cor-texto-2`, `--cor-linha`, `--cor-linha-forte`, `--cor-destaque`, `--cor-sobre-destaque`, `--cor-destaque-suave`, `--cor-sobre-destaque-suave`, `--cor-bom` e `-suave`, `--cor-atencao` e `-suave`, `--cor-erro` e `-suave`, `--cor-sobre-erro`, `--cor-foco`, `--cor-veu` |
| Fonte | `--fonte-titulo` (Plus Jakarta Sans), `--fonte-texto` (Inter) |
| Tamanho de texto | `--texto-legenda` (12 px no mínimo), `--texto-pequeno`, `--texto-corpo`, `--texto-grande`, `--titulo-3`, `--titulo-2`, `--titulo-1`, `--numero-grande` |
| Espaço | `--esp-1` a `--esp-8` (4, 8, 12, 16, 20, 24, 32 e 40 px), `--margem-tela`, `--largura-conteudo` |
| Tamanhos | `--alvo-min` (44 px), `--alvo-principal` (52 px), `--icone`, `--icone-pequeno`, `--borda`, `--borda-foco` |
| Raio | `--raio-pequeno` (8), `--raio` (12), `--raio-grande` (20), `--raio-pilula`, `--raio-circulo` |
| Sombra | `--sombra-flutuante` (só no que flutua: a folha e o recado), `--sombra-nenhuma` |
| Movimento | `--tempo-rapido` (120 ms), `--tempo` (200 ms), `--tempo-lento` (280 ms), `--curva` |
| Área segura | `--seguro-topo`, `--seguro-baixo`, `--seguro-esquerda`, `--seguro-direita` |

**As cores da direção A**, com dois ajustes de contraste feitos agora: o verde "no plano" passou para `#1A7553` e a borda
forte para `#7C8594`.

| Papel | Claro | Escuro |
| --- | --- | --- |
| Fundo | `#F6F7F9` | `#111318` |
| Superfície | `#FFFFFF` | `#1A1D24` |
| Texto | `#14181F` | `#ECEEF2` |
| Texto 2 | `#5B6472` | `#9AA3B2` |
| Destaque (marca e ação principal) | `#2F5BD3` | `#8AA8FF` |
| No plano | `#1A7553` | `#5CC9A0` |
| Atenção | `#A15C00` | `#E8B04A` |
| Erro e risco | `#B42318` | `#FF8A80` |

## 2. Cor e estado

- **O azul é a marca e a ação principal**; não é cor de estado, então nunca vira "nota" (DEC-040).
- **Vermelho só para erro e sinal de risco** (DEC-045): campo com erro, falha de tela, alerta de segurança, o botão
  de perigo. **Nunca** em comida, peso ou treino: meta não cumprida não é erro.
- **Atenção (âmbar):** conta pausada (o pagamento atrasado e o teste acabando saíram com a assinatura, DEC-150).
- **No plano (verde):** uma confirmação (a "assinatura ativa" saiu com a DEC-150). Não é usado para "acertou a meta".
- **Estado nunca só pela cor:** sempre cor, ícone e palavra (o aviso tem ícone e título; a barra de progresso tem o
  número ao lado; a seção atual tem o ícone cheio e o nome em destaque).

## 3. Uma ação principal por tela (DEC-048)

- Só a ação principal da tela (a da `arvore.md`) usa `.botao--principal`, cheio, na cor de destaque. Ela fica fixa
  embaixo, acima das seções (`.acao-fixa`).
- A ação de um bloco ou de uma proposta ("Aplicar", "Pagar agora") usa `.botao--suave`. "Agora não", "Desfazer" e
  "Voltar" usam `.botao--texto`. O que apaga usa `.botao--perigo`, no fim e separado.
- O verificador bloqueia mais de um botão principal visível na mesma tela. Só a página de componentes fica de fora,
  porque mostra os estados lado a lado.

## 4. Datas (DEC-048)

- O dia da semana **nunca** é escrito à mão: o HTML tem `<span data-data="2026-11-19"></span>`, e o `toada.js`
  escreve "Quinta, 19 de novembro" (com o `Intl` do navegador, em português).
- O verificador bloqueia um dia da semana escrito no HTML e confere se o texto bate com a data.

## 5. Texto, números e o tamanho do sistema

- Títulos em Plus Jakarta Sans (peso 700); texto e números em Inter. As duas são de código aberto (OFL) e servidas pelo
  próprio site.
- **Tamanho de texto do sistema:** no iPhone e no iPad, o texto acompanha o ajuste do aparelho (`-apple-system-body`
  na raiz, e todos os tamanhos em `rem`). Em outro aparelho, a base é 16 px.
- **Nada abaixo de 12 px**: `--texto-legenda` é `max(12px, 0.75rem)`. O verificador mede todo texto visível nas
  páginas.
- **Números com largura fixa** (`.num`, `tabular-nums`), para não pularem quando mudam.
- Campos com 16 px ou mais, para o iPhone não dar zoom ao tocar.

## 6. Toque e acessibilidade (de `docs/pesquisa/design.md`, seção 7)

- **Alvo de toque de 44 × 44 px no mínimo** (`--alvo-min`); a ação principal tem 52 px. O verificador mede todo
  botão, link, campo, interruptor e opção, em 390, 820 e 1024 px.
- **Contraste de 4,5:1** no texto e de 3:1 nas bordas de campo e de controle, em claro e escuro. Os pares ficam
  declarados no `tokens.css` (`@contraste`) e o verificador calcula todos.
- **Foco visível:** contorno de 3 px na cor de foco em todo elemento tocável pelo teclado.
- **"Reduzir movimento":** com a opção ligada no aparelho, todos os tempos viram 0, e o brilho do "carregando" e o giro
  do botão param.
- **Leitor de tela:** botões só com ícone têm `aria-label` ("Falar com a Dani"); avisos de risco têm `role="alert"`;
  o "recado" tem `role="status"`; o progresso tem um texto ("44% da meta").
- **O tema segue o aparelho** (DEC-044); "Claro" ou "Escuro" fixados em Você › Aparência ficam guardados no aparelho.

## 7. Tamanhos de tela

- **iPhone 390, iPad 820 e 1024 sem rolar para o lado.** O verificador confere as três larguras, em claro e escuro.
- O conteúdo tem no máximo `--largura-conteudo` (640 px), centralizado no iPad.
- **iPad deitado (1024 px ou mais, na horizontal):** as seções vão para um trilho na lateral. No celular e no iPad em
  pé, ficam embaixo.

## 8. O app instalado na Tela de Início

- **Área segura do notch e da barra de gestos:** a tela usa `--seguro-*` (`env(safe-area-inset-*)`, com
  `viewport-fit=cover`), no topo, embaixo e dos lados (iPhone deitado).
- **Teclado:** campo de 16 px ou mais (sem zoom); o campo em foco precisa ficar visível acima do teclado. Nas telas da
  etapa 4, a ação fixa embaixo acompanha o `visualViewport` ou se esconde enquanto o teclado estiver aberto, e isso é
  conferido num iPhone de verdade (tarefa Q-060). A raiz rola o campo em foco para cima da ação fixa e da barra das
  seções (`scroll-padding-bottom`, WCAG 2.2, 2.4.11) e usa a fonte do sistema (`-apple-system-body`, com a família
  trocada para a Inter), para o texto acompanhar o tamanho escolhido nos Ajustes do iPhone (DEC-117).
- Sem a barra do Safari, todo nível abaixo do primeiro tem "‹ Voltar" (`.voltar`).

## 9. Ícones

- **Phosphor** (MIT, DEC-046), peso regular. O peso cheio é só para a seção atual. Ficam num único arquivo,
  `assets/icones/phosphor.svg`, usados com `<svg><use href="...#i-nome"/></svg>`.
- Ícone sozinho só quando o significado é óbvio e há `aria-label`; no resto, ícone e palavra.

## 10. Componentes e estados

A página `prototipo/componentes/` mostra cada um em todos os estados:
- **normal**;
- **tocado** (`:active` ou `.tocado`);
- **desligado** (`disabled` ou `aria-disabled`);
- **erro**;
- **carregando** (`aria-busy` e o esqueleto);
- **vazio**.

| Componente | Classe | Onde se usa |
| --- | --- | --- |
| Botões | `.botao` + `--principal`, `--suave`, `--contorno`, `--texto`, `--perigo` | Em toda tela |
| Cabeçalho, voltar, Dani | `.cabecalho`, `.voltar`, `.botao-dani`, `.dia`, `.saudacao` | Topo de toda tela |
| Bloco e proposta | `.bloco`, `.proposta`, `.rotulo`, `.acoes` | Hoje, Comida, Treino |
| Mensagem da Dani e conversa | `.dani` (e `.dani--titulo`, a mensagem como título do dia), `.balao`, `.balao--pessoa`, `.compositor` | Hoje, conversa |
| Avisos | `.aviso--risco`, `--atencao`, `--bom`; `.recado` (Desfazer) | Hoje, todo registro |
| Medidas e progresso | `.medidas`, `.medida`, `.progresso`; `.aprox` (~650 kcal, DEC-019) | Comida, Evolução |
| Metas do dia | `.metas`, `.meta` (uma linha por meta, com a barra embaixo; DEC-116) | Hoje, conversa, Comida, Começo |
| "Por que este número" | `.numero-tela`, `.partes`, `.parte` (DEC-116) | PQ |
| Ações rápidas | `.atalhos` (duas lado a lado no Hoje; três, uma por linha, no registro da Comida, DEC-118) | Hoje, Comida |
| Câmera e itens da refeição | `a.camera` (o quadro inteiro tira a foto), `.itens`, `.item`, `.porcao` (a porção com "−" e "+" de 52 px; DEC-118) | Comida |
| Treino em uso | `.ajuste` (a série anterior no rótulo), `.tela--uso` com `.ajustes`, `.descanso`, `.opcoes--escala` (DEC-119) | Treino |
| Gráficos | `.grafico` (a tendência em destaque, os pontos do dia atrás, a tabela por trás para o leitor de tela), `.grafico--barras` (DEC-120) | Evolução |
| Listas | `.lista`, `.linha` (e `.linha--destaque`, o bloco principal da tela) | Você, Treino, Comida, Hoje |
| Formulário | `.campo` (com erro), `.opcoes` e `.opcao` (e `.opcoes--lista`, as chaves numa lista só, DEC-121), `.interruptor` | Começo, Você, responsável |
| Grupo com título | `.grupo`, `.grupo__titulo` (o índice de Você; o que vale sempre de 14 a 17, com o cadeado; DEC-121) | Você, responsável |
| Vazio, carregando, erro | `.vazio`, `.esqueleto`, `.falhou` | Toda lista e tela de dados |
| Confirmação de nível 2 | `.veu` e `.folha` | Cancelar, mudar meta, excluir |
| Seções | `.secoes` (barra ou trilho) | Toda tela de primeiro nível |
| Telas de passo | `.tela--passo`, `.acao-fixa--sozinha`, `.passo` (o passo escrito em cima e a barra fina embaixo, DEC-117), `.opcao--texto`, `.opcoes--grade`, `.campo__entrada--codigo`, `.detalhe`, `.rascunho` | O começo e outras sequências, sem a barra das seções |
| Administrador no iPad | `.tela--admin` (os blocos em duas colunas a partir de 760 px, na mesma ordem; só nas 7 telas aprovadas, DEC-122) | Hoje do administrador (também com o servidor sem resposta), ficha da pessoa, Assinaturas, Custo de IA, Polar, Segurança das pessoas |

## 11. O verificador

`node scripts/verificar_design.mjs`, no `toada`. A Action "Verificar design" roda em todo PR. Ele bloqueia:
1. valor fora dos tokens;
2. contraste abaixo do mínimo;
3. alvo menor que 44 px;
4. texto abaixo de 12 px;
5. rolagem para o lado;
6. mais de um botão principal por tela;
7. dia da semana escrito à mão ou errado;
8. palavra proibida (`regulacao.md`, seção 8): "personal trainer", "treinador", "dieta", "prescrição", "plano alimentar", "cardápio", "nutricionista virtual", "garantido", "antes e depois", promessa de resultado e fala do corpo como defeito; e, da
   voz ([voz.md](voz.md)), "personal", culpa ("você falhou", "perdeu a sequência") e gênero para a pessoa ("bem-vindo",
   "cansado(a)");
9. emoji no texto das telas (DEC-050).

Fica de fora `prototipo/direcoes/`, o registro da etapa 1 com as direções não escolhidas.

## Capturas

A página de componentes:
- 390 px: [claro](capturas/componentes/componentes-390-claro.png) · [escuro](capturas/componentes/componentes-390-escuro.png)
- 820 px: [claro](capturas/componentes/componentes-820-claro.png) · [escuro](capturas/componentes/componentes-820-escuro.png)

## Questões abertas para o Jean

Nenhuma decisão em aberto. O comportamento da ação fixa com o teclado aberto vai ser conferido nas telas da etapa 4,
num iPhone de verdade (tarefa Q-060).
