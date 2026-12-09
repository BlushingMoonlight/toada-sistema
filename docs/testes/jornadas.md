# As rodadas das jornadas do app

O registro de cada rodada de `testes/jornadas/jornadas.mjs` (DEC-310) contra a página publicada, da mais nova para a
mais antiga, até a entrega de sexta, 11/12/2026. O que quebrou fica com a sessão que conserta (A base, B musculação,
C corrida, D evolução, E site, F Polar). O roteiro do Jean é o [roteiro-sexta.md](roteiro-sexta.md).

## 09/12/2026, 18h45 · Chromium, 390 e 820 px · o toada#65 (D, a Evolução E e E2) antes do Merge

Rodado numa cópia local do branch do PR, com as telas de dentro de cada seção abertas uma a uma (39 telas).

| Jornada | 390 px | 820 px |
| --- | --- | --- |
| As cinco jornadas da rodada de 18h15 | passou | passou |
| A Evolução (o início, o peso e registrar o peso) | passou | passou |

**O que quebrou:** nada. A barra das seções passa a ter Comida, Você e Evolução.

## 09/12/2026, 18h15 · Chromium, 390 e 820 px · a main do `toada` no #64

O WebKit roda pela Action "Jornadas do app" (aqui não há o navegador instalado); os tamanhos de tela são os mesmos.

| Jornada | 390 px | 820 px |
| --- | --- | --- |
| Abertura sem o aceite ("Pedir para entrar" leva ao pedido) | passou | passou |
| Site de apresentação (início, pedido, guias, Política) | passou | passou |
| Primeiro acesso da Ana, 32 anos (os 14 passos do Começo, o e-mail, o código, o Início) | passou | passou |
| Primeiro acesso do Lucas, 15 anos (o Começo de 14 a 17, o código, o convite ao responsável) | passou | passou |
| Cada seção com a sessão da Ana (as telas e os links de um nível) | passou | passou |

**O que quebrou:** nada.

**O que ainda não está publicado** (esperado nesta hora; cada sessão entrega o seu):

- **A:** o Hoje (`app/hoje/`); depois do código, o app ainda abre em "Sua conta foi criada".
- **B e C:** o Treino (`app/treino/`).
- **D:** a Evolução (`app/evolucao/`).
- A barra das seções tem só Comida e Você.
