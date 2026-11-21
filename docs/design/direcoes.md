# Três direções visuais

Escrito em 19/11/2026. Fase 2, etapa 1. As três direções vêm de [design-visual.md](../pesquisa/design-visual.md)
(seção 10), aplicadas à **mesma tela**: o **Hoje da Ana às 12h**. O conteúdo, a ordem e a ação principal são os de
[arvore.md](../fluxo/arvore.md), na ordem dela:

1. a proposta da IA;
2. a mensagem do dia;
3. o treino de hoje;
4. a comida;
5. a água;
6. "Registrar almoço" como ação principal, com as 5 seções embaixo.

Só muda o jeito de mostrar. Os dados são inventados, e o nome da IA ainda não foi escolhido (Q-073).

- **A página:** `boora/prototipo/direcoes/` (com `noindex`). No iPad, as três ficam lado a lado; no iPhone, uma embaixo
  da outra. Os botões "Claro", "Escuro" e "Como o aparelho" trocam o modo. Depois do Merge do `boora`, se o GitHub Pages
  estiver ligado, ela fica em `https://blushingmoonlight.github.io/boora/prototipo/direcoes/`.
- **Os contrastes** de todos os pares de cor que aparecem na tela (texto, texto secundário, destaque, texto sobre o
  destaque, a proposta), em claro e escuro, foram conferidos com a fórmula da WCAG: **os 60 pares passam de 4,5:1**.
  Só um ajuste foi preciso: o fundo suave da proposta na direção B ficou um pouco mais claro do que o da pesquisa
  (`#F1F6E8` em vez de `#EAF2DC`).

## A · Painel calmo (recomendada pela pesquisa)

Um painel neutro e claro, onde só o que pede ação tem cor.

- **Fontes:** Plus Jakarta Sans (títulos) e Inter (texto e números).
- **Cores (claro):** fundo `#F6F7F9`, superfície `#FFFFFF`, texto `#14181F`, destaque azul `#2F5BD3`, "no plano"
  `#1E7F5C`, atenção `#A15C00`.
- **Escuro:** cinza muito escuro (`#111318`), não preto puro; o azul clareia (`#8AA8FF`).
- **Jeito:** cantos de 12 px e botões em pílula; arejado no Hoje, compacto nas listas.

| Claro | Escuro |
| --- | --- |
| ![A, claro](capturas/direcoes/direcao-a-390-claro.png) | ![A, escuro](capturas/direcoes/direcao-a-390-escuro.png) |

## B · Noite de treino

Energia de academia, com verde-limão de destaque; feita para o escuro.

- **Fontes:** Space Grotesk (títulos e números) e Inter (texto).
- **Cores (escuro):** fundo `#0B0C0B`, superfície `#17191A`, texto `#F2F4F1`, destaque limão `#C8F03C`.
- **Claro:** fundo `#F4F5F2`; o limão vira um verde-oliva (`#4A7A00`) para ter contraste.
- **Jeito:** cantos de 8 px, linhas finas, mais informação por tela.
- **Risco (pesquisa):** o verde do destaque se confunde com "bom" (cor de estado), e o tom puxa para competição, o que
  vai contra o Treinador silencioso (DEC-006).

| Claro | Escuro |
| --- | --- |
| ![B, claro](capturas/direcoes/direcao-b-390-claro.png) | ![B, escuro](capturas/direcoes/direcao-b-390-escuro.png) |

## C · Papel quente

Areia e terracota, acolhedor, quase um caderno de treino.

- **Fontes:** Manrope (títulos e números) e Figtree (texto).
- **Cores (claro):** fundo `#F7F3EC`, superfície `#FFFDF9`, texto `#1F1C18`, destaque terracota `#A84B29`, "no plano"
  `#3F7A5A`, atenção `#82600F`.
- **Escuro:** marrom muito escuro (`#1A1714`); a terracota vira salmão (`#F0936B`).
- **Jeito:** cantos de 16 px, pouca densidade, muito respiro.
- **Risco (pesquisa):** a terracota fica perto do vermelho e pode soar como alerta; listas longas cansam.

| Claro | Escuro |
| --- | --- |
| ![C, claro](capturas/direcoes/direcao-c-390-claro.png) | ![C, escuro](capturas/direcoes/direcao-c-390-escuro.png) |

## As três juntas

- iPad (820 px): [claro](capturas/direcoes/direcoes-820-claro.png) · [escuro](capturas/direcoes/direcoes-820-escuro.png)
- iPhone (390 px), uma embaixo da outra: [claro](capturas/direcoes/direcoes-390-claro.png) ·
  [escuro](capturas/direcoes/direcoes-390-escuro.png)

No iPad, as três aparecem encolhidas, para caber lado a lado. O tamanho real de cada tela está nas capturas de 390 px
acima.

## O que é igual nas três

- A ordem e a ação principal (a `arvore.md` manda, DEC-039).
- Alvos de toque de pelo menos 44 px, nada abaixo de 12 px no tamanho real, números com largura fixa.
- O estado nunca só pela cor: a proposta tem o rótulo "Proposta"; as barras têm o número ao lado.
- Os ícones são provisórios, desenhados à mão; a biblioteca é a Q-078.

## Questões abertas para o Jean

> **Fechamento da Fase 2 (21/11/2026):** todas as questões abaixo já foram respondidas (a decisão de cada uma está na
> tabela "Respondidas" de [questoes-abertas.md](../questoes-abertas.md)) ou viraram tarefas do Jean. Ficam aqui como
> registro da pesquisa.

1. **Q-072** Qual direção: A, B, C ou uma mistura (por exemplo, A com o calor de C)?
2. **Q-073** Qual nome para a IA ([nome-ia.md](../pesquisa/nome-ia.md))?
3. As outras questões visuais da pesquisa (Q-074 a Q-079) estão em `docs/questoes-abertas.md`.

**A etapa 2 (o sistema de design) só começa com a Q-072 e a Q-073 respondidas.**
