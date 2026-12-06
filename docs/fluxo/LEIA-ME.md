# Fluxo: o esqueleto do Toada

Esta pasta descreve **o que** o Toada tem e **como** a pessoa usa, sem nenhum visual. É o passo 1 do método: primeiro
o fluxo, depois o design.

## A regra desta pasta

Aqui se escreve só o que a pessoa vê, o que ela faz, em que ordem e com quantos toques, e de onde cada dado vem e para
onde vai. **Não** se escreve:

- cor, fonte, tamanho, espaçamento ou ícone;
- nome de componente visual (cartão, modal, carrossel, aba, gaveta, botão flutuante);
- posição na tela ("no canto", "embaixo") além da ordem em que as coisas aparecem.

Em vez de "um cartão com o resumo do dia", escreva "o resumo do dia: calorias, água e o treino de hoje, nesta ordem".
O jeito de mostrar é a Fase 2.

## Os documentos, na ordem de leitura

| Documento | O que responde |
| --- | --- |
| [dados.md](dados.md) | Que informações existem, de onde vêm, quando são pedidas, quem usa e o que é sensível |
| [entrada.md](entrada.md) | O começo do app: o mínimo para começar e o que a Dani pergunta depois |
| [arvore.md](arvore.md) | As seções, telas e ações, e a quantos toques cada uma fica do início |
| [jornadas.md](jornadas.md) | As situações do dia a dia, passo a passo, com a conta dos toques |
| [ia.md](ia.md) | A Dani: o que sabe, o que faz sozinho, quando fala, o tom e o que nunca faz |
| [motor.md](motor.md) | Como os dados viram metas, planos e ajustes (fórmula fixa ou IA) |
| [arquitetura.md](arquitetura.md) | Rascunho dos workflows do n8n, tabelas, webhooks e avisos |
| [acesso.md](acesso.md) | Gratuito e só por convite: o pedido de acesso pelo site, a aceitação pelo Jean e a entrada de quem foi aceito (DEC-150) |
| [site.md](site.md) | O site de apresentação (DEC-151): quem usa, a árvore SI1 a SI8, a página inicial em ordem, os toques e os estados |
| [assinatura.md](assinatura.md) | Saiu pela DEC-150 (o Toada é gratuito); fica só como registro do desenho antigo |
| [administrador.md](administrador.md) | A área só do Jean: pessoas, pedidos de acesso, custo de IA, falhas, segurança em número e textos fixos |
| [funcionalidades.md](funcionalidades.md) | A lista única de tudo o que o Toada faz, com a entrega de cada item (DEC-026) |
| [cenarios.md](cenarios.md) | 15 personas com o resultado esperado; rodam antes do Merge de toda mudança de protocolo (DEC-067) |

## Como contar os toques

- O ponto de partida é o **início** do app (a primeira tela depois de abrir), com a pessoa já dentro da conta.
- Conta cada toque que a pessoa faz até chegar ao que queria, incluindo o de confirmar. Digitar um texto conta como um
  toque (o de abrir o teclado e escrever); tirar a foto conta como um toque.
- Meta: o que é de **todo dia** fica a **1 ou 2 toques**; o resto, a **até 3**.

## Termos usados

- **Dani**: a IA do Toada (DEC-041), no feminino (DEC-042). Nunca "personal trainer" nem "treinador" no que a pessoa
  lê. "Personal" ainda aparece em nomes internos (a área dos workflows 20 a 29 e a coluna "Usa" de `dados.md`).
- **Início**: a primeira tela do app.
- **Registro**: qualquer coisa que a pessoa anota (refeição, água, treino, peso, sono).
- **Meta**: um número-alvo (calorias, proteína, água, passos, carga).
- **Plano**: o conjunto de treinos e metas de uma semana.
