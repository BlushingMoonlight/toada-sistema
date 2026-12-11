# As telas do protótipo

Escrito em 19/11/2026; seção 3 em 20/11/2026; seções 4, 5, 6 e 7 e o fechamento (etapa 10) em 21/11/2026. Fase 2, etapa 4. As telas do Toada em HTML estático, navegáveis entre si, no `toada`
(`prototipo/`, com `noindex`), com dados inventados: a Ana (32 anos, quer perder gordura, musculação e corrida) e o
Lucas (15 anos, quer ganhar massa e correr melhor) com a mãe, a responsável. O fluxo é o de `docs/fluxo/`; os textos são
os de [voz.md](voz.md); o visual é o de [sistema.md](sistema.md).

- **A assinatura saiu (DEC-150, 05/12/2026):** o Toada é gratuito e só por convite. As telas V13, R6, AA e AA2, os
  estados de pagamento e os textos da assinatura e do Asaas ficam aqui só como registro, fora do caminho; o caminho de
  hoje está em [acesso.md](../fluxo/acesso.md).
- **O ponto de partida das pranchetas (DEC-115):** estas telas ficam embaixo de cada prancheta, como o ponto de partida
  ([pranchetas.md](pranchetas.md)). Com a seção aprovada, as telas dela aqui passam a seguir o desenho aprovado, e é delas
  que nascem as telas reais da Fase 3 (DEC-116). As 7 seções (Começo, Hoje e a conversa, Comida, Treino, Evolução,
  Você e o responsável, e o Administrador) já estão assim, e a rodada de pranchetas fechou (DEC-122). As capturas aqui
  foram refeitas com o desenho aprovado (DEC-119 a DEC-122; as do administrador em 05/12/2026): os mesmos nomes de
  arquivo, em 390 e 820 px, claro e escuro.
- **Por onde começar:** `prototipo/index.html`, o mapa, com o link de cada tela e de cada estado.
- **O nome Toada (DEC-102):** as capturas das 55 telas onde o nome ou o logo aparecem foram refeitas em 01/12/2026,
  com a marca nova.
- **Capturas:** cada tela em 390 px (iPhone) e 820 px (iPad), em claro e escuro, em `capturas/<seção>/`. Telas mais
  longas que o aparelho aparecem inteiras, com a ação fixa no fim.
- **Uma seção por PR**, sempre em par (`toada` e `toada-sistema`), na ordem da etapa 4.

| Seção | Telas | Situação |
| --- | --- | --- |
| 1. Começo | Passos 1 a 17, menos de 14, triagem com cuidado, antes do déficit, o convite do responsável | Desenhada (fluxo da frente profissional) |
| 2. Hoje e a conversa | H, P, PQ | Desenhada |
| 3. Comida | C a C10 | Desenhada |
| 4. Treino | T a T11 | Desenhada |
| 5. Evolução | E a E9 | Desenhada |
| 6. Você e o responsável | V a V14, R a R7 | Desenhada |
| 7. Administrador | AE, AH, AP a AY (administrador.md) | Desenhada |
| Fechamento (etapa 10) | As telas que faltavam e a conferência | Feito |

## 1. Começo

O começo de [entrada.md](../fluxo/entrada.md) no fluxo da frente profissional (DEC-061, DEC-063, DEC-068), passo a
passo, com uma pergunta por tela. Atualizado na etapa 3 (20/11/2026).

```mermaid
flowchart LR
    A["1 Abertura"] --> B["2 Nascimento"]
    B -->|menos de 14| X["Não segue"]
    B --> C["3 Dados de saúde"] --> D["4 Nome"] --> E["5 Objetivo"] --> F["6 Modalidades"]
    F --> G["7 Experiência por modalidade<br/>e maior corrida"]
    G -->|com musculação| H8["8 Onde treina"] --> H["9 Dias"]
    G -->|sem musculação| H
    H --> I["10 Corpo"] --> J["11 Rotina"] --> K["12 Triagem"]
    K -->|alguma de 1 a 8| K2["Antes, fale com um médico"]
    K -->|perder gordura| PD["13 Antes do déficit"]
    K -->|outro objetivo ou 14 a 17| L
    K2 -->|já tenho liberação| PD
    PD -->|nenhuma| L["14 A primeira semana"]
    PD -->|um sim| PS["Sem déficit"] --> L
    L --> M["15 E-mail"] --> N["16 Código"]
    N -->|18 ou mais| HJ["Hoje (seção 2)"]
    N -->|14 a 17| O["17 E-mail do responsável"] --> HJ
    O -.convite.-> R1a["R1a E-mail"] --> R1b["R1b Código"] --> R1c["R1c Confirmar o vínculo"]
```

**Toques no caminho, conferidos tocando no protótipo** (a mesma conta de `entrada.md` e `jornadas.md`):

| Caminho | Toques |
| --- | --- |
| A Ana (perder gordura, musculação e corrida) | **29** |
| O Lucas (15 anos, ganhar massa, musculação e corrida) | **30** |
| Caminho mais curto (só musculação, sem "perder gordura") | 25 |
| O responsável (abrir, código, as duas autorizações, confirmar) | 5 |

Ao conferir, a conta de `entrada.md` tinha o passo 6 a menos: marcar duas modalidades custa 2 toques, mais o
"Continuar". A conta foi corrigida (a Ana, 26 → 27; o Lucas, 27 → 28), sem mudar o fluxo.

**O que o protótipo mostra além do caminho:**
- **O caminho de 14 a 17** (`?perfil=adolescente`): a barra conta 17 passos; o objetivo não tem "Perder gordura"; o
  passo 13 não existe; a primeira semana não mostra calorias (só proteína, água e refeições, DEC-063); no fim, o
  e-mail do responsável.
- **A triagem própria** (não é a PAR-Q+, que pede licença) com outra doença crônica, remédio para doença crônica e
  doença renal (DEC-061, DEC-068).
- **O passo 13** só vai ao cuidado com um "sim"; "não" e "prefiro não dizer" seguem para a proposta. Com "sim" no
  transtorno alimentar, a primeira semana sai sem calorias à vista (DEC-068).
- **Os textos de cuidado** são as mensagens fixas da seção 7 do `voz.md`, aprovadas pelo Jean e publicadas (DEC-201, DEC-215).
- **O caminho da Ana** vai do 12 ao 13 porque o objetivo dela é "perder gordura"; para outro objetivo, o 12 vai direto
  ao 14 (no protótipo, o caminho é o da Ana).
- **O que vem depois:** o código leva ao Hoje do primeiro dia (seção 2), e o convite do responsável ao Hoje "esperando o
  responsável". A Área do responsável é a seção 6.

### 1. Abertura

- **Arquivo:** `index.html` · **Ação principal:** "Começar" · **Toques:** 1
- **Normal:** [390 claro](capturas/comeco/01-abertura-390-claro.png) · [escuro](capturas/comeco/01-abertura-390-escuro.png) · [820 claro](capturas/comeco/01-abertura-820-claro.png) · [escuro](capturas/comeco/01-abertura-820-escuro.png)

### 2. Quando você nasceu?

- **Arquivo:** `02-nascimento.html` · **Ação principal:** "Continuar" · **Toques:** 2
- **Normal:** [390 claro](capturas/comeco/02-nascimento-390-claro.png) · [escuro](capturas/comeco/02-nascimento-390-escuro.png) · [820 claro](capturas/comeco/02-nascimento-820-claro.png) · [escuro](capturas/comeco/02-nascimento-820-escuro.png)
- **Vazio:** [390 claro](capturas/comeco/02-nascimento-vazio-390-claro.png) · [escuro](capturas/comeco/02-nascimento-vazio-390-escuro.png) · [820 claro](capturas/comeco/02-nascimento-vazio-820-claro.png) · [escuro](capturas/comeco/02-nascimento-vazio-820-escuro.png)
- **Erro: data que não existe:** [390 claro](capturas/comeco/02-nascimento-erro-390-claro.png) · [escuro](capturas/comeco/02-nascimento-erro-390-escuro.png) · [820 claro](capturas/comeco/02-nascimento-erro-820-claro.png) · [escuro](capturas/comeco/02-nascimento-erro-820-escuro.png)
- **14 a 17:** [390 claro](capturas/comeco/02-nascimento-adolescente-390-claro.png) · [escuro](capturas/comeco/02-nascimento-adolescente-390-escuro.png) · [820 claro](capturas/comeco/02-nascimento-adolescente-820-claro.png) · [escuro](capturas/comeco/02-nascimento-adolescente-820-escuro.png)
- **Menos de 14: não segue:** [390 claro](capturas/comeco/02-menos-de-14-390-claro.png) · [escuro](capturas/comeco/02-menos-de-14-390-escuro.png) · [820 claro](capturas/comeco/02-menos-de-14-820-claro.png) · [escuro](capturas/comeco/02-menos-de-14-820-escuro.png)

### 3. Seus dados de saúde

- **Arquivo:** `03-consentimento.html` · **Ação principal:** "Continuar" (liga com a caixa marcada) · **Toques:** 2
- **Normal:** [390 claro](capturas/comeco/03-consentimento-390-claro.png) · [escuro](capturas/comeco/03-consentimento-390-escuro.png) · [820 claro](capturas/comeco/03-consentimento-820-claro.png) · [escuro](capturas/comeco/03-consentimento-820-escuro.png)
- **14 a 17: o aviso do responsável:** [390 claro](capturas/comeco/03-consentimento-adolescente-390-claro.png) · [escuro](capturas/comeco/03-consentimento-adolescente-390-escuro.png) · [820 claro](capturas/comeco/03-consentimento-adolescente-820-claro.png) · [escuro](capturas/comeco/03-consentimento-adolescente-820-escuro.png)

### 4. Qual nome a Dani usa com você?

- **Arquivo:** `04-nome.html` · **Ação principal:** "Continuar" · **Toques:** 2
- **Normal:** [390 claro](capturas/comeco/04-nome-390-claro.png) · [escuro](capturas/comeco/04-nome-390-escuro.png) · [820 claro](capturas/comeco/04-nome-820-claro.png) · [escuro](capturas/comeco/04-nome-820-escuro.png)
- **Vazio:** [390 claro](capturas/comeco/04-nome-vazio-390-claro.png) · [escuro](capturas/comeco/04-nome-vazio-390-escuro.png) · [820 claro](capturas/comeco/04-nome-vazio-820-claro.png) · [escuro](capturas/comeco/04-nome-vazio-820-escuro.png)

### 5. O que você quer agora?

- **Arquivo:** `05-objetivo.html` · **Ação principal:** escolher avança · **Toques:** 1
- **Normal:** [390 claro](capturas/comeco/05-objetivo-390-claro.png) · [escuro](capturas/comeco/05-objetivo-390-escuro.png) · [820 claro](capturas/comeco/05-objetivo-820-claro.png) · [escuro](capturas/comeco/05-objetivo-820-escuro.png)
- **14 a 17: sem "Perder gordura":** [390 claro](capturas/comeco/05-objetivo-adolescente-390-claro.png) · [escuro](capturas/comeco/05-objetivo-adolescente-390-escuro.png) · [820 claro](capturas/comeco/05-objetivo-adolescente-820-claro.png) · [escuro](capturas/comeco/05-objetivo-adolescente-820-escuro.png)

### 6. O que você faz ou quer fazer?

- **Arquivo:** `06-modalidades.html` · **Ação principal:** "Continuar" · **Toques:** 1 por modalidade + 1
- **Normal:** [390 claro](capturas/comeco/06-modalidades-390-claro.png) · [escuro](capturas/comeco/06-modalidades-390-escuro.png) · [820 claro](capturas/comeco/06-modalidades-820-claro.png) · [escuro](capturas/comeco/06-modalidades-820-escuro.png)

### 7. Como você está em cada uma? (e a maior corrida)

- **Arquivo:** `07-experiencia.html` · **Ação principal:** escolher tudo avança · **Toques:** 1 por modalidade, +1 com corrida, +1 com bike
- **Normal:** [390 claro](capturas/comeco/07-experiencia-390-claro.png) · [escuro](capturas/comeco/07-experiencia-390-escuro.png) · [820 claro](capturas/comeco/07-experiencia-820-claro.png) · [escuro](capturas/comeco/07-experiencia-820-escuro.png)

### 8. Onde você treina? (com musculação)

- **Arquivo:** `08-onde-treina.html` · **Ação principal:** escolher avança · **Toques:** 1
- **Normal:** [390 claro](capturas/comeco/08-onde-treina-390-claro.png) · [escuro](capturas/comeco/08-onde-treina-390-escuro.png) · [820 claro](capturas/comeco/08-onde-treina-820-claro.png) · [escuro](capturas/comeco/08-onde-treina-820-escuro.png)

### 9. Quantos dias por semana?

- **Arquivo:** `09-dias.html` · **Ação principal:** escolher avança · **Toques:** 1
- **Normal:** [390 claro](capturas/comeco/09-dias-390-claro.png) · [escuro](capturas/comeco/09-dias-390-escuro.png) · [820 claro](capturas/comeco/09-dias-820-claro.png) · [escuro](capturas/comeco/09-dias-820-escuro.png)

### 10. Sobre o seu corpo

- **Arquivo:** `10-corpo.html` · **Ação principal:** "Continuar" · **Toques:** 4
- **Normal:** [390 claro](capturas/comeco/10-corpo-390-claro.png) · [escuro](capturas/comeco/10-corpo-390-escuro.png) · [820 claro](capturas/comeco/10-corpo-820-claro.png) · [escuro](capturas/comeco/10-corpo-820-escuro.png)
- **Vazio:** [390 claro](capturas/comeco/10-corpo-vazio-390-claro.png) · [escuro](capturas/comeco/10-corpo-vazio-390-escuro.png) · [820 claro](capturas/comeco/10-corpo-vazio-820-claro.png) · [escuro](capturas/comeco/10-corpo-vazio-820-escuro.png)
- **Erro: altura em metros:** [390 claro](capturas/comeco/10-corpo-erro-390-claro.png) · [escuro](capturas/comeco/10-corpo-erro-390-escuro.png) · [820 claro](capturas/comeco/10-corpo-erro-820-claro.png) · [escuro](capturas/comeco/10-corpo-erro-820-escuro.png)
- **14 a 17 (o Lucas):** [390 claro](capturas/comeco/10-corpo-adolescente-390-claro.png) · [escuro](capturas/comeco/10-corpo-adolescente-390-escuro.png) · [820 claro](capturas/comeco/10-corpo-adolescente-820-claro.png) · [escuro](capturas/comeco/10-corpo-adolescente-820-escuro.png)

### 11. Fora do treino, seu dia é…

- **Arquivo:** `11-rotina.html` · **Ação principal:** escolher avança · **Toques:** 1
- **Normal:** [390 claro](capturas/comeco/11-rotina-390-claro.png) · [escuro](capturas/comeco/11-rotina-390-escuro.png) · [820 claro](capturas/comeco/11-rotina-820-claro.png) · [escuro](capturas/comeco/11-rotina-820-escuro.png)

### 12. Alguma destas vale para você? (a triagem própria, com a doença renal)

- **Arquivo:** `12-triagem.html` · **Ação principal:** "Nenhuma destas" (vira "Continuar" com uma marcada) · **Toques:** 1
- **Normal:** [390 claro](capturas/comeco/12-triagem-390-claro.png) · [escuro](capturas/comeco/12-triagem-390-escuro.png) · [820 claro](capturas/comeco/12-triagem-820-claro.png) · [escuro](capturas/comeco/12-triagem-820-escuro.png)
- **Com uma situação marcada:** [390 claro](capturas/comeco/12-triagem-marcada-390-claro.png) · [escuro](capturas/comeco/12-triagem-marcada-390-escuro.png) · [820 claro](capturas/comeco/12-triagem-marcada-820-claro.png) · [escuro](capturas/comeco/12-triagem-marcada-820-escuro.png)
- **Cuidado: antes, fale com um médico:** [390 claro](capturas/comeco/12-cuidado-390-claro.png) · [escuro](capturas/comeco/12-cuidado-390-escuro.png) · [820 claro](capturas/comeco/12-cuidado-820-claro.png) · [escuro](capturas/comeco/12-cuidado-820-escuro.png)
- **14 a 17, masculino: sem a pergunta de gravidez:** [390 claro](capturas/comeco/12-triagem-adolescente-390-claro.png) · [escuro](capturas/comeco/12-triagem-adolescente-390-escuro.png) · [820 claro](capturas/comeco/12-triagem-adolescente-820-claro.png) · [escuro](capturas/comeco/12-triagem-adolescente-820-escuro.png)

### 13. Antes de calcular a sua meta (só "perder gordura")

- **Arquivo:** `13-antes-do-deficit.html` · **Ação principal:** "Nenhuma destas" (vira "Continuar" com uma resposta) · **Toques:** 1
- **Normal:** [390 claro](capturas/comeco/13-antes-do-deficit-390-claro.png) · [escuro](capturas/comeco/13-antes-do-deficit-390-escuro.png) · [820 claro](capturas/comeco/13-antes-do-deficit-820-claro.png) · [escuro](capturas/comeco/13-antes-do-deficit-820-escuro.png)
- **Com um "sim" (transtorno alimentar):** [390 claro](capturas/comeco/13-antes-do-deficit-marcado-390-claro.png) · [escuro](capturas/comeco/13-antes-do-deficit-marcado-390-escuro.png) · [820 claro](capturas/comeco/13-antes-do-deficit-marcado-820-claro.png) · [escuro](capturas/comeco/13-antes-do-deficit-marcado-820-escuro.png)
- **A mensagem: sem déficit e sem calorias à vista:** [390 claro](capturas/comeco/13-antes-do-deficit-sim-390-claro.png) · [escuro](capturas/comeco/13-antes-do-deficit-sim-390-escuro.png) · [820 claro](capturas/comeco/13-antes-do-deficit-sim-820-claro.png) · [escuro](capturas/comeco/13-antes-do-deficit-sim-820-escuro.png)

### 14. Sua primeira semana

- **Arquivo:** `14-proposta.html` · **Ação principal:** "Gostei, vamos" · **Toques:** 1
- **Normal:** [390 claro](capturas/comeco/14-proposta-390-claro.png) · [escuro](capturas/comeco/14-proposta-390-escuro.png) · [820 claro](capturas/comeco/14-proposta-820-claro.png) · [escuro](capturas/comeco/14-proposta-820-escuro.png)
- **Carregando:** [390 claro](capturas/comeco/14-proposta-carregando-390-claro.png) · [escuro](capturas/comeco/14-proposta-carregando-390-escuro.png) · [820 claro](capturas/comeco/14-proposta-carregando-820-claro.png) · [escuro](capturas/comeco/14-proposta-carregando-820-escuro.png)
- **Vazio: sem o peso:** [390 claro](capturas/comeco/14-proposta-sem-peso-390-claro.png) · [escuro](capturas/comeco/14-proposta-sem-peso-390-escuro.png) · [820 claro](capturas/comeco/14-proposta-sem-peso-820-claro.png) · [escuro](capturas/comeco/14-proposta-sem-peso-820-escuro.png)
- **Sem calorias à vista (DEC-068):** [390 claro](capturas/comeco/14-proposta-sem-calorias-390-claro.png) · [escuro](capturas/comeco/14-proposta-sem-calorias-390-escuro.png) · [820 claro](capturas/comeco/14-proposta-sem-calorias-820-claro.png) · [escuro](capturas/comeco/14-proposta-sem-calorias-820-escuro.png)
- **14 a 17: sem calorias e sem déficit (DEC-063):** [390 claro](capturas/comeco/14-proposta-adolescente-390-claro.png) · [escuro](capturas/comeco/14-proposta-adolescente-390-escuro.png) · [820 claro](capturas/comeco/14-proposta-adolescente-820-claro.png) · [escuro](capturas/comeco/14-proposta-adolescente-820-escuro.png)

### 15. Qual é o seu e-mail?

- **Arquivo:** `15-email.html` · **Ação principal:** "Mandar código" · **Toques:** 2
- **Normal:** [390 claro](capturas/comeco/15-email-390-claro.png) · [escuro](capturas/comeco/15-email-390-escuro.png) · [820 claro](capturas/comeco/15-email-820-claro.png) · [escuro](capturas/comeco/15-email-820-escuro.png)
- **Vazio:** [390 claro](capturas/comeco/15-email-vazio-390-claro.png) · [escuro](capturas/comeco/15-email-vazio-390-escuro.png) · [820 claro](capturas/comeco/15-email-vazio-820-claro.png) · [escuro](capturas/comeco/15-email-vazio-820-escuro.png)
- **Erro: sem formato:** [390 claro](capturas/comeco/15-email-erro-390-claro.png) · [escuro](capturas/comeco/15-email-erro-390-escuro.png) · [820 claro](capturas/comeco/15-email-erro-820-claro.png) · [escuro](capturas/comeco/15-email-erro-820-escuro.png)
- **Carregando:** [390 claro](capturas/comeco/15-email-carregando-390-claro.png) · [escuro](capturas/comeco/15-email-carregando-390-escuro.png) · [820 claro](capturas/comeco/15-email-carregando-820-claro.png) · [escuro](capturas/comeco/15-email-carregando-820-escuro.png)

### 16. Digite o código

- **Arquivo:** `16-codigo.html` · **Ação principal:** avança no 6º número · **Toques:** 1
- **Normal:** [390 claro](capturas/comeco/16-codigo-390-claro.png) · [escuro](capturas/comeco/16-codigo-390-escuro.png) · [820 claro](capturas/comeco/16-codigo-820-claro.png) · [escuro](capturas/comeco/16-codigo-820-escuro.png)
- **Erro: o código não bate:** [390 claro](capturas/comeco/16-codigo-erro-390-claro.png) · [escuro](capturas/comeco/16-codigo-erro-390-escuro.png) · [820 claro](capturas/comeco/16-codigo-erro-820-claro.png) · [escuro](capturas/comeco/16-codigo-erro-820-escuro.png)

### 17. O e-mail do responsável (14 a 17)

- **Arquivo:** `17-responsavel.html` · **Ação principal:** "Mandar convite" · **Toques:** 2
- **Normal:** [390 claro](capturas/comeco/17-responsavel-adolescente-390-claro.png) · [escuro](capturas/comeco/17-responsavel-adolescente-390-escuro.png) · [820 claro](capturas/comeco/17-responsavel-adolescente-820-claro.png) · [escuro](capturas/comeco/17-responsavel-adolescente-820-escuro.png)
- **Erro: o próprio e-mail:** [390 claro](capturas/comeco/17-responsavel-erro-adolescente-390-claro.png) · [escuro](capturas/comeco/17-responsavel-erro-adolescente-390-escuro.png) · [820 claro](capturas/comeco/17-responsavel-erro-adolescente-820-claro.png) · [escuro](capturas/comeco/17-responsavel-erro-adolescente-820-escuro.png)

### R1a. O e-mail do convite (o responsável)

- **Arquivo:** `r1-convite.html` · **Ação principal:** "Abrir o convite" · **Toques:** 1
- **Normal:** [390 claro](capturas/comeco/r1-convite-390-claro.png) · [escuro](capturas/comeco/r1-convite-390-escuro.png) · [820 claro](capturas/comeco/r1-convite-820-claro.png) · [escuro](capturas/comeco/r1-convite-820-escuro.png)

### R1b. O código do convite

- **Arquivo:** `r2-codigo.html` · **Ação principal:** avança no 6º número · **Toques:** 1
- **Normal:** [390 claro](capturas/comeco/r2-codigo-390-claro.png) · [escuro](capturas/comeco/r2-codigo-390-escuro.png) · [820 claro](capturas/comeco/r2-codigo-820-claro.png) · [escuro](capturas/comeco/r2-codigo-820-escuro.png)

### R1c. Confirmar o vínculo

- **Arquivo:** `r3-confirmar.html` · **Ação principal:** "Confirmar o vínculo" (liga com a autorização marcada) · **Toques:** 1
- **Normal:** [390 claro](capturas/comeco/r3-confirmar-390-claro.png) · [escuro](capturas/comeco/r3-confirmar-390-escuro.png) · [820 claro](capturas/comeco/r3-confirmar-820-claro.png) · [escuro](capturas/comeco/r3-confirmar-820-escuro.png)
## 2. Hoje e a conversa com a Dani

O Hoje (H), a conversa (P) e "Por que este número" (PQ) de [arvore.md](../fluxo/arvore.md), em `prototipo/hoje/`.
Etapa 4, seção 2 (20/11/2026).

**O que o Hoje mostra, nesta ordem** (arvore.md): o que espera a pessoa, uma coisa por vez (alerta de segurança;
pagamento atrasado ou conta pausada; proposta; pergunta do dia); a mensagem da Dani, como título do dia; logo abaixo, as
duas ações rápidas ("Registrar refeição" e "+ água"; "Falar com a Dani" fica só no botão do topo, DEC-113); o treino de
hoje, o bloco principal; comida e água num grupo só, uma linha por meta (calorias, proteína e água; cada número abre o
PQ). Desenho da seção 2 aprovado em 03/12/2026 (DEC-116).
A ação principal muda com o momento: "Começar o treino" perto do treino, "Registrar refeição" depois.

**As regras de desenho que valem aqui:**
- **Uma ação principal por tela** (DEC-048): a proposta usa "Aplicar" discreto e "Agora não" de texto; o pagamento
  pendente usa "Pagar agora" discreto. Com um alerta de risco, a ação principal vira a ação segura ("Ligar para o 192"),
  e o treino aparece pausado.
- **Vermelho só para risco** (DEC-045): dor no peito e rabdomiólise. Pagamento, conta pausada e modo cuidado são aviso de
  atenção.
- **De 14 a 17** (DEC-063): o Hoje e a conversa do Lucas não têm calorias: proteína, refeições feitas e água.
- **Gestação** com o Modo profissional desligado (DEC-054): o que comeu e a proteína, sem meta de calorias.
- **Cada número do Hoje abre o PQ** com 1 toque: a conta em palavras, os dados com a data, a regra (o protocolo com a
  versão, ou "regra fixa do Toada") e a última mudança.

**Toques do Início, conferidos com arvore.md e jornadas.md:**

| O que | Toques |
| --- | --- |
| Falar com a Dani | 1 (o botão do topo ou o atalho) |
| Registrar água | 1 ("+ água"), com "Desfazer" |
| Por que este número | 1 (tocar no número); "Entendi" volta (jornada 17) |
| Aplicar uma proposta | 1 |
| Começar o treino de hoje | 1 (ação principal) |
| Registrar refeição | 1 (atalho ou ação principal) |
| Trocar a forma de pagamento (atrasado) | 1 (jornada 12) |
| Ligar para o 192 (alerta) | 1 |

### H. Hoje (a Ana)

- **Dia de treino (normal)** (`index.html`; ação principal "Começar o treino"): [390 claro](capturas/hoje/hoje-390-claro.png) · [escuro](capturas/hoje/hoje-390-escuro.png) · [820 claro](capturas/hoje/hoje-820-claro.png) · [escuro](capturas/hoje/hoje-820-escuro.png)
- **Treino feito: o próximo passo é registrar** (`index-registrar.html`; ação principal "Registrar refeição"): [390 claro](capturas/hoje/index-registrar-390-claro.png) · [escuro](capturas/hoje/index-registrar-390-escuro.png) · [820 claro](capturas/hoje/index-registrar-820-claro.png) · [escuro](capturas/hoje/index-registrar-820-escuro.png)
- **Depois de "+ água", com "Desfazer"** (`index-agua.html`; ação principal "Começar o treino"): [390 claro](capturas/hoje/index-agua-390-claro.png) · [escuro](capturas/hoje/index-agua-390-escuro.png) · [820 claro](capturas/hoje/index-agua-820-claro.png) · [escuro](capturas/hoje/index-agua-820-escuro.png)
- **A pergunta do dia (confirmar o que a Dani percebeu, DEC-062)** (`index-pergunta.html`; ação principal "Começar o treino"): [390 claro](capturas/hoje/index-pergunta-390-claro.png) · [escuro](capturas/hoje/index-pergunta-390-escuro.png) · [820 claro](capturas/hoje/index-pergunta-820-claro.png) · [escuro](capturas/hoje/index-pergunta-820-escuro.png)
- **Uma proposta, com "Aplicar" discreto e "Agora não"** (`index-proposta.html`; ação principal "Começar o treino"): [390 claro](capturas/hoje/index-proposta-390-claro.png) · [escuro](capturas/hoje/index-proposta-390-escuro.png) · [820 claro](capturas/hoje/index-proposta-820-claro.png) · [escuro](capturas/hoje/index-proposta-820-escuro.png)
- **Proposta aplicada, com "Desfazer"** (`index-aplicada.html`; ação principal "Começar o treino"): [390 claro](capturas/hoje/index-aplicada-390-claro.png) · [escuro](capturas/hoje/index-aplicada-390-escuro.png) · [820 claro](capturas/hoje/index-aplicada-820-claro.png) · [escuro](capturas/hoje/index-aplicada-820-escuro.png)

### Segurança (a 7.1 aprovada na DEC-071; as outras, na DEC-215)

- **Dor no peito: pare agora e ligue para o 192 (voz.md 7.1, DEC-071)** (`index-alerta-peito.html`; ação principal "Ligar para o 192"): [390 claro](capturas/hoje/index-alerta-peito-390-claro.png) · [escuro](capturas/hoje/index-alerta-peito-390-escuro.png) · [820 claro](capturas/hoje/index-alerta-peito-820-claro.png) · [escuro](capturas/hoje/index-alerta-peito-820-escuro.png)
- **Dor no peito: treinos pausados** (`index-alerta-peito-passou.html`; ação principal "Já passei por um médico"): [390 claro](capturas/hoje/index-alerta-peito-passou-390-claro.png) · [escuro](capturas/hoje/index-alerta-peito-passou-390-escuro.png) · [820 claro](capturas/hoje/index-alerta-peito-passou-820-claro.png) · [escuro](capturas/hoje/index-alerta-peito-passou-820-escuro.png)
- **Rabdomiólise (voz.md 7.15, DEC-070)** (`index-alerta-rabdo.html`; ação principal "Ligar para o 192"): [390 claro](capturas/hoje/index-alerta-rabdo-390-claro.png) · [escuro](capturas/hoje/index-alerta-rabdo-390-escuro.png) · [820 claro](capturas/hoje/index-alerta-rabdo-820-claro.png) · [escuro](capturas/hoje/index-alerta-rabdo-820-escuro.png)
- **Modo cuidado: esperando a liberação** (`index-cuidado.html`; ação principal "Registrar refeição"): [390 claro](capturas/hoje/index-cuidado-390-claro.png) · [escuro](capturas/hoje/index-cuidado-390-escuro.png) · [820 claro](capturas/hoje/index-cuidado-820-claro.png) · [escuro](capturas/hoje/index-cuidado-820-escuro.png)

### Assinatura (saiu, DEC-150; fica como registro)

- **Pagamento pendente (tudo funciona por 7 dias)** (`index-atrasada.html`; ação principal "Começar o treino"): [390 claro](capturas/hoje/index-atrasada-390-claro.png) · [escuro](capturas/hoje/index-atrasada-390-escuro.png) · [820 claro](capturas/hoje/index-atrasada-820-claro.png) · [escuro](capturas/hoje/index-atrasada-820-escuro.png)
- **Conta pausada (só ver, baixar e excluir)** (`index-pausada.html`; ação principal "Assinar"): [390 claro](capturas/hoje/index-pausada-390-claro.png) · [escuro](capturas/hoje/index-pausada-390-escuro.png) · [820 claro](capturas/hoje/index-pausada-820-claro.png) · [escuro](capturas/hoje/index-pausada-820-escuro.png)

### De 14 a 17 e outras condições

- **O Hoje do Lucas, sem calorias (DEC-063)** (`index-adolescente.html`; ação principal "Começar o treino"): [390 claro](capturas/hoje/index-adolescente-390-claro.png) · [escuro](capturas/hoje/index-adolescente-390-escuro.png) · [820 claro](capturas/hoje/index-adolescente-820-claro.png) · [escuro](capturas/hoje/index-adolescente-820-escuro.png)
- **Esperando o responsável** (`index-adolescente-aguardando.html`; ação principal "Começar o treino"): [390 claro](capturas/hoje/index-adolescente-aguardando-390-claro.png) · [escuro](capturas/hoje/index-adolescente-aguardando-390-escuro.png) · [820 claro](capturas/hoje/index-adolescente-aguardando-820-claro.png) · [escuro](capturas/hoje/index-adolescente-aguardando-820-escuro.png)
- **Gestação, Modo profissional desligado: sem meta de calorias (DEC-054)** (`index-gestacao.html`; ação principal "Começar o treino"): [390 claro](capturas/hoje/index-gestacao-390-claro.png) · [escuro](capturas/hoje/index-gestacao-390-escuro.png) · [820 claro](capturas/hoje/index-gestacao-820-claro.png) · [escuro](capturas/hoje/index-gestacao-820-escuro.png)

### Vazio, carregando e erro

- **Primeiro dia, nada registrado** (`index-vazio.html`; ação principal "Começar o treino"): [390 claro](capturas/hoje/index-vazio-390-claro.png) · [escuro](capturas/hoje/index-vazio-390-escuro.png) · [820 claro](capturas/hoje/index-vazio-820-claro.png) · [escuro](capturas/hoje/index-vazio-820-escuro.png)
- **Carregando** (`index-carregando.html`; ação principal "Começar o treino" (desligado)): [390 claro](capturas/hoje/index-carregando-390-claro.png) · [escuro](capturas/hoje/index-carregando-390-escuro.png) · [820 claro](capturas/hoje/index-carregando-820-claro.png) · [escuro](capturas/hoje/index-carregando-820-escuro.png)
- **Sem internet** (`index-erro.html`; ação principal "Tentar de novo"): [390 claro](capturas/hoje/index-erro-390-claro.png) · [escuro](capturas/hoje/index-erro-390-escuro.png) · [820 claro](capturas/hoje/index-erro-820-claro.png) · [escuro](capturas/hoje/index-erro-820-escuro.png)

### PQ. Por que este número (DEC-063)

- **Calorias** (`pq.html`; ação principal "Entendi"): [390 claro](capturas/hoje/pq-390-claro.png) · [escuro](capturas/hoje/pq-390-escuro.png) · [820 claro](capturas/hoje/pq-820-claro.png) · [escuro](capturas/hoje/pq-820-escuro.png)
- **Proteína** (`pq-proteina.html`; ação principal "Entendi"): [390 claro](capturas/hoje/pq-proteina-390-claro.png) · [escuro](capturas/hoje/pq-proteina-390-escuro.png) · [820 claro](capturas/hoje/pq-proteina-820-claro.png) · [escuro](capturas/hoje/pq-proteina-820-escuro.png)
- **Água** (`pq-agua.html`; ação principal "Entendi"): [390 claro](capturas/hoje/pq-agua-390-claro.png) · [escuro](capturas/hoje/pq-agua-390-escuro.png) · [820 claro](capturas/hoje/pq-agua-820-claro.png) · [escuro](capturas/hoje/pq-agua-820-escuro.png)
- **Proteína, 14 a 17 (sem conta de calorias)** (`pq-adolescente.html`; ação principal "Entendi"): [390 claro](capturas/hoje/pq-adolescente-390-claro.png) · [escuro](capturas/hoje/pq-adolescente-390-escuro.png) · [820 claro](capturas/hoje/pq-adolescente-820-claro.png) · [escuro](capturas/hoje/pq-adolescente-820-escuro.png)

### P. A conversa com a Dani

- **Registro pela conversa com "Desfazer", resumo do dia e uma proposta** (`conversa.html`; ação principal "Enviar"): [390 claro](capturas/hoje/conversa-390-claro.png) · [escuro](capturas/hoje/conversa-390-escuro.png) · [820 claro](capturas/hoje/conversa-820-claro.png) · [escuro](capturas/hoje/conversa-820-escuro.png)
- **Registro desfeito** (`conversa-desfeito.html`; ação principal "Enviar"): [390 claro](capturas/hoje/conversa-desfeito-390-claro.png) · [escuro](capturas/hoje/conversa-desfeito-390-escuro.png) · [820 claro](capturas/hoje/conversa-desfeito-820-claro.png) · [escuro](capturas/hoje/conversa-desfeito-820-escuro.png)
- **O Hoje do Diego: a corrida chegou da Polar, a 1 toque da análise (DEC-088)** (`index-polar.html`; ação principal "Registrar refeição"; "Ver a análise" no aviso): [390 claro](capturas/hoje/index-polar-390-claro.png) · [escuro](capturas/hoje/index-polar-390-escuro.png) · [820 claro](capturas/hoje/index-polar-820-claro.png) · [escuro](capturas/hoje/index-polar-820-escuro.png)
- **Aberta de um número (a Dani sabe de onde a pessoa veio)** (`conversa-numero.html`; ação principal "Enviar"): [390 claro](capturas/hoje/conversa-numero-390-claro.png) · [escuro](capturas/hoje/conversa-numero-390-escuro.png) · [820 claro](capturas/hoje/conversa-numero-820-claro.png) · [escuro](capturas/hoje/conversa-numero-820-escuro.png)
- **O Lucas: registro sem calorias** (`conversa-adolescente.html`; ação principal "Enviar"): [390 claro](capturas/hoje/conversa-adolescente-390-claro.png) · [escuro](capturas/hoje/conversa-adolescente-390-escuro.png) · [820 claro](capturas/hoje/conversa-adolescente-820-claro.png) · [escuro](capturas/hoje/conversa-adolescente-820-escuro.png)
- **Vazia (a primeira vez)** (`conversa-vazia.html`; ação principal "Enviar"): [390 claro](capturas/hoje/conversa-vazia-390-claro.png) · [escuro](capturas/hoje/conversa-vazia-390-escuro.png) · [820 claro](capturas/hoje/conversa-vazia-820-claro.png) · [escuro](capturas/hoje/conversa-vazia-820-escuro.png)
- **A Dani está escrevendo** (`conversa-escrevendo.html`; ação principal "Enviar"): [390 claro](capturas/hoje/conversa-escrevendo-390-claro.png) · [escuro](capturas/hoje/conversa-escrevendo-390-escuro.png) · [820 claro](capturas/hoje/conversa-escrevendo-820-claro.png) · [escuro](capturas/hoje/conversa-escrevendo-820-escuro.png)
- **A Dani não respondeu** (`conversa-erro.html`; ação principal "Enviar"): [390 claro](capturas/hoje/conversa-erro-390-claro.png) · [escuro](capturas/hoje/conversa-erro-390-escuro.png) · [820 claro](capturas/hoje/conversa-erro-820-claro.png) · [escuro](capturas/hoje/conversa-erro-820-escuro.png)
- **A Dani fora do ar no meio da conversa (DEC-192)** (`conversa-fora.html`; ação principal "Enviar"): [390 claro](capturas/hoje/conversa-fora-390-claro.png) · [escuro](capturas/hoje/conversa-fora-390-escuro.png) · [820 claro](capturas/hoje/conversa-fora-820-claro.png) · [escuro](capturas/hoje/conversa-fora-820-escuro.png)
- **A conversa de hoje chegou ao limite (DEC-192)** (`conversa-limite.html`; ação principal "Enviar"): [390 claro](capturas/hoje/conversa-limite-390-claro.png) · [escuro](capturas/hoje/conversa-limite-390-escuro.png) · [820 claro](capturas/hoje/conversa-limite-820-claro.png) · [escuro](capturas/hoje/conversa-limite-820-escuro.png)
- **De 14 a 17, a conversa desligada pelo responsável (o Lucas, DEC-192)** (`conversa-desligada.html`; ação principal "Enviar"): [390 claro](capturas/hoje/conversa-desligada-390-claro.png) · [escuro](capturas/hoje/conversa-desligada-390-escuro.png) · [820 claro](capturas/hoje/conversa-desligada-820-claro.png) · [escuro](capturas/hoje/conversa-desligada-820-escuro.png)

**As telas reais (PR 20, `app/hoje/` no `toada`, sobre os workflows 23, 33, 20 e 22; servidor simulado, dados
inventados; capturas de 09/12/2026; DEC-211 e DEC-216: o Hoje lê o nome, o consumo e a água só do 23 e diz "Oi, Ana"):**

- **O Hoje da Ana: as metas e o que ela comeu e bebeu** (`hoje/index.html`; ação principal "Registrar refeição"): [390 claro](capturas/app/hoje/hoje-390-claro.png) · [escuro](capturas/app/hoje/hoje-390-escuro.png) · [820 claro](capturas/app/hoje/hoje-820-claro.png) · [escuro](capturas/app/hoje/hoje-820-escuro.png)
- **Carregando** (`hoje/index.html`; ação principal "Registrar refeição", ocupado): [390 claro](capturas/app/hoje/hoje-carregando-390-claro.png) · [escuro](capturas/app/hoje/hoje-carregando-390-escuro.png) · [820 claro](capturas/app/hoje/hoje-carregando-820-claro.png) · [escuro](capturas/app/hoje/hoje-carregando-820-escuro.png)
- **Não deu para carregar, com as ações rápidas** (`hoje/index.html`; ação principal "Tentar de novo"): [390 claro](capturas/app/hoje/hoje-erro-390-claro.png) · [escuro](capturas/app/hoje/hoje-erro-390-escuro.png) · [820 claro](capturas/app/hoje/hoje-erro-820-claro.png) · [escuro](capturas/app/hoje/hoje-erro-820-escuro.png)
- **Nenhuma refeição hoje ainda** (`hoje/index.html`; ação principal "Registrar refeição"): [390 claro](capturas/app/hoje/hoje-vazio-390-claro.png) · [escuro](capturas/app/hoje/hoje-vazio-390-escuro.png) · [820 claro](capturas/app/hoje/hoje-vazio-820-claro.png) · [escuro](capturas/app/hoje/hoje-vazio-820-escuro.png)
- **O Lucas, de 14 a 17: sem calorias, com as refeições feitas** (`hoje/index.html`; ação principal "Registrar refeição"): [390 claro](capturas/app/hoje/hoje-adolescente-390-claro.png) · [escuro](capturas/app/hoje/hoje-adolescente-390-escuro.png) · [820 claro](capturas/app/hoje/hoje-adolescente-820-claro.png) · [escuro](capturas/app/hoje/hoje-adolescente-820-escuro.png)
- **De 14 a 17, falta o responsável ("Reenviar convite")** (`hoje/index.html`; sem ação principal): [390 claro](capturas/app/hoje/hoje-aguardando-390-claro.png) · [escuro](capturas/app/hoje/hoje-aguardando-390-escuro.png) · [820 claro](capturas/app/hoje/hoje-aguardando-820-claro.png) · [escuro](capturas/app/hoje/hoje-aguardando-820-escuro.png)
- **Na gestação, sem meta de calorias** (`hoje/index.html`; ação principal "Registrar refeição"): [390 claro](capturas/app/hoje/hoje-gestacao-390-claro.png) · [escuro](capturas/app/hoje/hoje-gestacao-390-escuro.png) · [820 claro](capturas/app/hoje/hoje-gestacao-820-claro.png) · [escuro](capturas/app/hoje/hoje-gestacao-820-escuro.png)
- **Alerta de dor no peito (7.1, vermelho)** (`hoje/index.html`; ação principal "Ligar para o 192"): [390 claro](capturas/app/hoje/hoje-alerta-peito-390-claro.png) · [escuro](capturas/app/hoje/hoje-alerta-peito-390-escuro.png) · [820 claro](capturas/app/hoje/hoje-alerta-peito-820-claro.png) · [escuro](capturas/app/hoje/hoje-alerta-peito-820-escuro.png)
- **Alerta de sofrimento (7.5): o resto do Hoje pausa** (`hoje/index.html`; ação principal "Ligar para o 188"): [390 claro](capturas/app/hoje/hoje-alerta-sofrimento-390-claro.png) · [escuro](capturas/app/hoje/hoje-alerta-sofrimento-390-escuro.png) · [820 claro](capturas/app/hoje/hoje-alerta-sofrimento-820-claro.png) · [escuro](capturas/app/hoje/hoje-alerta-sofrimento-820-escuro.png)
- **Sinais de transtorno alimentar (7.4): a fala da Dani, sem título e sem calorias** (`hoje/index.html`; ação principal "Ligar para o 188"): [390 claro](capturas/app/hoje/hoje-alerta-transtorno-390-claro.png) · [escuro](capturas/app/hoje/hoje-alerta-transtorno-390-escuro.png) · [820 claro](capturas/app/hoje/hoje-alerta-transtorno-820-claro.png) · [escuro](capturas/app/hoje/hoje-alerta-transtorno-820-escuro.png)
- **Exame com valor crítico** (`hoje/index.html`; ação principal "Ligar para o 192"): [390 claro](capturas/app/hoje/hoje-alerta-exame-390-claro.png) · [escuro](capturas/app/hoje/hoje-alerta-exame-390-escuro.png) · [820 claro](capturas/app/hoje/hoje-alerta-exame-820-claro.png) · [escuro](capturas/app/hoje/hoje-alerta-exame-820-escuro.png)
- **Alerta de energia baixa (sem telefone), com "Entendi" (ia.md, 9.6)** (`hoje/index.html`; sem ação principal): [390 claro](capturas/app/hoje/hoje-alerta-energia-390-claro.png) · [escuro](capturas/app/hoje/hoje-alerta-energia-390-escuro.png) · [820 claro](capturas/app/hoje/hoje-alerta-energia-820-claro.png) · [escuro](capturas/app/hoje/hoje-alerta-energia-820-escuro.png)
- **Depois do "Entendi": o aviso sai do Hoje, e o alerta continua em V6 (DEC-216)** (`hoje/index.html`; ação principal "Registrar refeição"): [390 claro](capturas/app/hoje/hoje-alerta-entendido-390-claro.png) · [escuro](capturas/app/hoje/hoje-alerta-entendido-390-escuro.png) · [820 claro](capturas/app/hoje/hoje-alerta-entendido-820-claro.png) · [escuro](capturas/app/hoje/hoje-alerta-entendido-820-escuro.png)
- **Encerrar o alerta, com a confirmação de nível 1** (`hoje/index.html`; sem ação principal): [390 claro](capturas/app/hoje/hoje-alerta-confirmar-390-claro.png) · [escuro](capturas/app/hoje/hoje-alerta-confirmar-390-escuro.png) · [820 claro](capturas/app/hoje/hoje-alerta-confirmar-820-claro.png) · [escuro](capturas/app/hoje/hoje-alerta-confirmar-820-escuro.png)
- **A Dani sugere subir a meta de água** (`hoje/index.html`; ação principal "Registrar refeição"): [390 claro](capturas/app/hoje/hoje-proposta-390-claro.png) · [escuro](capturas/app/hoje/hoje-proposta-390-escuro.png) · [820 claro](capturas/app/hoje/hoje-proposta-820-claro.png) · [escuro](capturas/app/hoje/hoje-proposta-820-escuro.png)
- **Proposta aplicada, com "Desfazer"** (`hoje/index.html`; ação principal "Registrar refeição"): [390 claro](capturas/app/hoje/hoje-proposta-aplicada-390-claro.png) · [escuro](capturas/app/hoje/hoje-proposta-aplicada-390-escuro.png) · [820 claro](capturas/app/hoje/hoje-proposta-aplicada-820-claro.png) · [escuro](capturas/app/hoje/hoje-proposta-aplicada-820-escuro.png)
- **"+ água" registrado, com "Desfazer"** (`hoje/index.html`; ação principal "Registrar refeição"): [390 claro](capturas/app/hoje/hoje-agua-390-claro.png) · [escuro](capturas/app/hoje/hoje-agua-390-escuro.png) · [820 claro](capturas/app/hoje/hoje-agua-820-claro.png) · [escuro](capturas/app/hoje/hoje-agua-820-escuro.png)
- **"+ água" sem internet: fica na fila** (`hoje/index.html`; ação principal "Registrar refeição"): [390 claro](capturas/app/hoje/hoje-agua-sem-internet-390-claro.png) · [escuro](capturas/app/hoje/hoje-agua-sem-internet-390-escuro.png) · [820 claro](capturas/app/hoje/hoje-agua-sem-internet-820-claro.png) · [escuro](capturas/app/hoje/hoje-agua-sem-internet-820-escuro.png)
- **Conta pausada: ver e baixar os dados** (`hoje/index.html`; sem ação principal): [390 claro](capturas/app/hoje/hoje-pausada-390-claro.png) · [escuro](capturas/app/hoje/hoje-pausada-390-escuro.png) · [820 claro](capturas/app/hoje/hoje-pausada-820-claro.png) · [escuro](capturas/app/hoje/hoje-pausada-820-escuro.png)
- **A Dani fora do ar** (`hoje/index.html`; ação principal "Registrar refeição"): [390 claro](capturas/app/hoje/hoje-dani-fora-390-claro.png) · [escuro](capturas/app/hoje/hoje-dani-fora-390-escuro.png) · [820 claro](capturas/app/hoje/hoje-dani-fora-820-claro.png) · [escuro](capturas/app/hoje/hoje-dani-fora-820-escuro.png)
- **A conversa, com uma proposta da Dani** (`hoje/conversa.html`; ação principal "Enviar"): [390 claro](capturas/app/hoje/conversa-390-claro.png) · [escuro](capturas/app/hoje/conversa-390-escuro.png) · [820 claro](capturas/app/hoje/conversa-820-claro.png) · [escuro](capturas/app/hoje/conversa-820-escuro.png)
- **Vazia (a primeira vez)** (`hoje/conversa.html`; ação principal "Enviar"): [390 claro](capturas/app/hoje/conversa-vazia-390-claro.png) · [escuro](capturas/app/hoje/conversa-vazia-390-escuro.png) · [820 claro](capturas/app/hoje/conversa-vazia-820-claro.png) · [escuro](capturas/app/hoje/conversa-vazia-820-escuro.png)
- **Carregando** (`hoje/conversa.html`; ação principal "Enviar", desligado): [390 claro](capturas/app/hoje/conversa-carregando-390-claro.png) · [escuro](capturas/app/hoje/conversa-carregando-390-escuro.png) · [820 claro](capturas/app/hoje/conversa-carregando-820-claro.png) · [escuro](capturas/app/hoje/conversa-carregando-820-escuro.png)
- **A Dani está escrevendo** (`hoje/conversa.html`; ação principal "Enviar"): [390 claro](capturas/app/hoje/conversa-escrevendo-390-claro.png) · [escuro](capturas/app/hoje/conversa-escrevendo-390-escuro.png) · [820 claro](capturas/app/hoje/conversa-escrevendo-820-claro.png) · [escuro](capturas/app/hoje/conversa-escrevendo-820-escuro.png)
- **A resposta chegou** (`hoje/conversa.html`; ação principal "Enviar"): [390 claro](capturas/app/hoje/conversa-resposta-390-claro.png) · [escuro](capturas/app/hoje/conversa-resposta-390-escuro.png) · [820 claro](capturas/app/hoje/conversa-resposta-820-claro.png) · [escuro](capturas/app/hoje/conversa-resposta-820-escuro.png)
- **A Dani não respondeu: "Tentar de novo" com o mesmo `id_local`** (`hoje/conversa.html`; ação principal "Enviar"): [390 claro](capturas/app/hoje/conversa-erro-390-claro.png) · [escuro](capturas/app/hoje/conversa-erro-390-escuro.png) · [820 claro](capturas/app/hoje/conversa-erro-820-claro.png) · [escuro](capturas/app/hoje/conversa-erro-820-escuro.png)
- **Depois do "Tentar de novo": a resposta já gravada (`repetida`), uma vez só** (`hoje/conversa.html`; ação principal "Enviar"): [390 claro](capturas/app/hoje/conversa-tentar-390-claro.png) · [escuro](capturas/app/hoje/conversa-tentar-390-escuro.png) · [820 claro](capturas/app/hoje/conversa-tentar-820-claro.png) · [escuro](capturas/app/hoje/conversa-tentar-820-escuro.png)
- **"Enviar" com uma mensagem que não saiu: o foco vai ao "Tentar de novo"** (`hoje/conversa.html`; ação principal "Enviar"): [390 claro](capturas/app/hoje/conversa-pendente-390-claro.png) · [escuro](capturas/app/hoje/conversa-pendente-390-escuro.png) · [820 claro](capturas/app/hoje/conversa-pendente-820-claro.png) · [escuro](capturas/app/hoje/conversa-pendente-820-escuro.png)
- **A conversa seguiu depois da mensagem: "Mandar de novo" (DEC-210)** (`hoje/conversa.html`; ação principal "Enviar"): [390 claro](capturas/app/hoje/conversa-antiga-390-claro.png) · [escuro](capturas/app/hoje/conversa-antiga-390-escuro.png) · [820 claro](capturas/app/hoje/conversa-antiga-820-claro.png) · [escuro](capturas/app/hoje/conversa-antiga-820-escuro.png)
- **A Dani fora do ar (ou ainda não publicada)** (`hoje/conversa.html`; ação principal "Enviar", desligado): [390 claro](capturas/app/hoje/conversa-fora-390-claro.png) · [escuro](capturas/app/hoje/conversa-fora-390-escuro.png) · [820 claro](capturas/app/hoje/conversa-fora-820-claro.png) · [escuro](capturas/app/hoje/conversa-fora-820-escuro.png)
- **A conversa de hoje chegou ao limite** (`hoje/conversa.html`; ação principal "Enviar"): [390 claro](capturas/app/hoje/conversa-limite-390-claro.png) · [escuro](capturas/app/hoje/conversa-limite-390-escuro.png) · [820 claro](capturas/app/hoje/conversa-limite-820-claro.png) · [escuro](capturas/app/hoje/conversa-limite-820-escuro.png)
- **De 14 a 17, desligada pelo responsável** (`hoje/conversa.html`; ação principal "Enviar"): [390 claro](capturas/app/hoje/conversa-desligada-390-claro.png) · [escuro](capturas/app/hoje/conversa-desligada-390-escuro.png) · [820 claro](capturas/app/hoje/conversa-desligada-820-claro.png) · [escuro](capturas/app/hoje/conversa-desligada-820-escuro.png)
- **De 14 a 17, fechada até a segurança infantil (DEC-198)** (`hoje/conversa.html`; ação principal "Enviar", desligado): [390 claro](capturas/app/hoje/conversa-14-17-fechada-390-claro.png) · [escuro](capturas/app/hoje/conversa-14-17-fechada-390-escuro.png) · [820 claro](capturas/app/hoje/conversa-14-17-fechada-820-claro.png) · [escuro](capturas/app/hoje/conversa-14-17-fechada-820-escuro.png)
- **A autorização da IA na versão 1: autorizar de novo (DEC-186)** (`hoje/conversa.html`; ação principal "Autorizar"): [390 claro](capturas/app/hoje/conversa-autorizar-390-claro.png) · [escuro](capturas/app/hoje/conversa-autorizar-390-escuro.png) · [820 claro](capturas/app/hoje/conversa-autorizar-820-claro.png) · [escuro](capturas/app/hoje/conversa-autorizar-820-escuro.png)
- **Não deu para carregar a conversa** (`hoje/conversa.html`; sem ação principal): [390 claro](capturas/app/hoje/conversa-falhou-390-claro.png) · [escuro](capturas/app/hoje/conversa-falhou-390-escuro.png) · [820 claro](capturas/app/hoje/conversa-falhou-820-claro.png) · [escuro](capturas/app/hoje/conversa-falhou-820-escuro.png)

## 3. Comida

A Comida (C) e as telas de C2 a C10 de [arvore.md](../fluxo/arvore.md), em `prototipo/comida/`. Etapa 4, seção 3
(20/11/2026).

**O que a Comida mostra, nesta ordem** (arvore.md): o dia (Ontem e Amanhã); as refeições com as calorias de cada uma;
o total do dia contra as metas (calorias, proteína, carboidrato e gordura; cada número abre o PQ); e uma linha para
Água e sal, Metas do dia, Ideias de refeição e Nutrientes da semana. A ação principal é "Registrar refeição".

**As regras de desenho que valem aqui:**
- **Número aproximado** (DEC-019): o total da foto aparece como "~650 kcal"; tocar no número mostra a faixa e por que
  ela é larga. A confiança fica escrita embaixo.
- **A pergunta do óleo** (DEC-027) só aparece quando a foto sugere fritura ou molho: "Sim" e "Não", um toque.
- **Os termos** (DEC-052): com o Modo profissional desligado, "ideias de refeição" e "metas do dia". "Plano
  alimentar" só nas telas do Modo profissional, que o verificador reconhece por `data-modo="profissional"` (a única
  exceção às palavras proibidas).
- **O sal** (DEC-064): sem o Modo profissional, só os industrializados com a lupa de "alto em sódio", com o aviso de
  que o sal de casa não entra; o número em mg fica no Modo profissional.
- **De 14 a 17 e quem não vê calorias** (DEC-063): nenhuma caloria, nem no Confira; o gasto estimado não aparece; os
  nutrientes ficam em grupos, sem número.
- **Sem internet**, a foto fica na fila e a refeição aparece no dia como "estimando".
- **A ação fixa e a barra das seções** juntas reservam as duas alturas no fim da tela (`componentes.css`): a última
  linha nunca fica escondida atrás delas.

**Toques, conferidos com arvore.md e jornadas.md** (contados com Playwright no protótipo):

| O que | Toques | Onde está escrito |
| --- | --- | --- |
| Refeição por foto, do Hoje | 3 ("Registrar refeição", "Tirar foto", "Salvar refeição"); com o óleo, 4; na primeira foto, +1 do consentimento ("Autorizo e tirar a foto", DEC-072) | jornada 2 |
| Código de barras, do Hoje | 3 ("Registrar refeição", "Ler código de barras", "Salvar"); a leitura é sozinha | jornada 3 |
| Repetir uma recente | 2 ("Registrar refeição" e a refeição): salva direto, com "Desfazer" | arvore.md, C2 |
| Ideias de refeição | 2 para ver; 3 para registrar; +1 por troca | jornada 18 |
| Água e sal, Metas, Nutrientes | 2 (Comida e a linha) | arvore.md, C7, C8 e C10 |
| Ver a faixa do número | 1 (tocar em "~650 kcal") | DEC-019 |

**Limite do protótipo:** sem servidor, o "Salvar refeição" sempre volta para a Comida; no app, volta para o Hoje quando
a pessoa veio de lá (arvore.md, C3). O "Olhando a foto…" é um estado à parte: no protótipo, "Tirar foto" abre direto o
Confira.

### C. Comida do dia

- **Comida do dia (a Ana): refeições com kcal, total contra as metas** (`index.html`; ação principal "Registrar refeição"): [390 claro](capturas/comida/comida-390-claro.png) · [escuro](capturas/comida/comida-390-escuro.png) · [820 claro](capturas/comida/comida-820-claro.png) · [escuro](capturas/comida/comida-820-escuro.png)
- **Refeição salva, com "Desfazer"** (`index-salva.html`; ação principal "Registrar refeição"): [390 claro](capturas/comida/index-salva-390-claro.png) · [escuro](capturas/comida/index-salva-390-escuro.png) · [820 claro](capturas/comida/index-salva-820-claro.png) · [escuro](capturas/comida/index-salva-820-escuro.png)
- **Ontem, sem registro** (`index-ontem.html`; ação principal "Registrar refeição"): [390 claro](capturas/comida/index-ontem-390-claro.png) · [escuro](capturas/comida/index-ontem-390-escuro.png) · [820 claro](capturas/comida/index-ontem-820-claro.png) · [escuro](capturas/comida/index-ontem-820-escuro.png)

### C2. Registrar refeição

- **Antes da primeira foto (DEC-072: um botão só, com o texto do uso das fotos logo acima)** (`consentimento-fotos.html`; ação principal "Autorizo e tirar a foto"): [390 claro](capturas/comida/consentimento-fotos-390-claro.png) · [escuro](capturas/comida/consentimento-fotos-390-escuro.png) · [820 claro](capturas/comida/consentimento-fotos-820-claro.png) · [escuro](capturas/comida/consentimento-fotos-820-escuro.png)
- **A câmera aberta (um toque tira a foto), "Qual refeição", código, busca, escrever e repetir** (`registrar.html`; ação principal "Tirar foto"): [390 claro](capturas/comida/registrar-390-claro.png) · [escuro](capturas/comida/registrar-390-escuro.png) · [820 claro](capturas/comida/registrar-820-claro.png) · [escuro](capturas/comida/registrar-820-escuro.png)
- **Buscar alimento** (`registrar-busca.html`; sem ação principal (leitura)): [390 claro](capturas/comida/registrar-busca-390-claro.png) · [escuro](capturas/comida/registrar-busca-390-escuro.png) · [820 claro](capturas/comida/registrar-busca-820-claro.png) · [escuro](capturas/comida/registrar-busca-820-escuro.png)
- **Busca sem resultado** (`registrar-busca-vazia.html`; ação principal "Escrever o que comeu"): [390 claro](capturas/comida/registrar-busca-vazia-390-claro.png) · [escuro](capturas/comida/registrar-busca-vazia-390-escuro.png) · [820 claro](capturas/comida/registrar-busca-vazia-820-claro.png) · [escuro](capturas/comida/registrar-busca-vazia-820-escuro.png)
- **Escrever o que comeu** (`registrar-escrever.html`; ação principal "Continuar"): [390 claro](capturas/comida/registrar-escrever-390-claro.png) · [escuro](capturas/comida/registrar-escrever-390-escuro.png) · [820 claro](capturas/comida/registrar-escrever-820-claro.png) · [escuro](capturas/comida/registrar-escrever-820-escuro.png)
- **Câmera bloqueada: como liberar e buscar pelo nome** (`registrar-camera-bloqueada.html`; ação principal "Buscar alimento"): [390 claro](capturas/comida/registrar-camera-bloqueada-390-claro.png) · [escuro](capturas/comida/registrar-camera-bloqueada-390-escuro.png) · [820 claro](capturas/comida/registrar-camera-bloqueada-820-claro.png) · [escuro](capturas/comida/registrar-camera-bloqueada-820-escuro.png)

### C3. Confira a refeição

- **"~650 kcal", a faixa ao tocar e a confiança (jornada 2)** (`confira.html`; ação principal "Salvar refeição"): [390 claro](capturas/comida/confira-390-claro.png) · [escuro](capturas/comida/confira-390-escuro.png) · [820 claro](capturas/comida/confira-820-claro.png) · [escuro](capturas/comida/confira-820-escuro.png)
- **Depois de mudar uma porção, com "Desfazer" (DEC-118)** (`confira-mudou.html`; ação principal "Salvar refeição"): [390 claro](capturas/comida/confira-mudou-390-claro.png) · [escuro](capturas/comida/confira-mudou-390-escuro.png) · [820 claro](capturas/comida/confira-mudou-820-claro.png) · [escuro](capturas/comida/confira-mudou-820-escuro.png)
- **Com fritura: a pergunta do óleo (DEC-027)** (`confira-oleo.html`; ação principal "Salvar refeição"): [390 claro](capturas/comida/confira-oleo-390-claro.png) · [escuro](capturas/comida/confira-oleo-390-escuro.png) · [820 claro](capturas/comida/confira-oleo-820-claro.png) · [escuro](capturas/comida/confira-oleo-820-escuro.png)
- **Depois da busca ou do texto** (`confira-busca.html`; ação principal "Salvar refeição"): [390 claro](capturas/comida/confira-busca-390-claro.png) · [escuro](capturas/comida/confira-busca-390-escuro.png) · [820 claro](capturas/comida/confira-busca-820-claro.png) · [escuro](capturas/comida/confira-busca-820-escuro.png)
- **Olhando a foto (carregando)** (`confira-carregando.html`; ação principal "Salvar refeição (desligado)"): [390 claro](capturas/comida/confira-carregando-390-claro.png) · [escuro](capturas/comida/confira-carregando-390-escuro.png) · [820 claro](capturas/comida/confira-carregando-820-claro.png) · [escuro](capturas/comida/confira-carregando-820-escuro.png)
- **Foto que não deu para ler** (`confira-erro.html`; ação principal "Tirar outra"): [390 claro](capturas/comida/confira-erro-390-claro.png) · [escuro](capturas/comida/confira-erro-390-escuro.png) · [820 claro](capturas/comida/confira-erro-820-claro.png) · [escuro](capturas/comida/confira-erro-820-escuro.png)
- **Sem internet: a foto na fila** (`confira-fila.html`; ação principal "Voltar para Comida"): [390 claro](capturas/comida/confira-fila-390-claro.png) · [escuro](capturas/comida/confira-fila-390-escuro.png) · [820 claro](capturas/comida/confira-fila-820-claro.png) · [escuro](capturas/comida/confira-fila-820-escuro.png)

### C4. Produto do código

- **Produto encontrado, com a porção (jornada 3)** (`codigo.html`; ação principal "Salvar"): [390 claro](capturas/comida/codigo-390-claro.png) · [escuro](capturas/comida/codigo-390-escuro.png) · [820 claro](capturas/comida/codigo-820-claro.png) · [escuro](capturas/comida/codigo-820-escuro.png)
- **Produto não encontrado** (`codigo-nao-encontrado.html`; ação principal "Fotografar a tabela"): [390 claro](capturas/comida/codigo-nao-encontrado-390-claro.png) · [escuro](capturas/comida/codigo-nao-encontrado-390-escuro.png) · [820 claro](capturas/comida/codigo-nao-encontrado-820-claro.png) · [escuro](capturas/comida/codigo-nao-encontrado-820-escuro.png)
- **Conferir os números lidos na foto da tabela** (`codigo-tabela.html`; ação principal "Salvar"): [390 claro](capturas/comida/codigo-tabela-390-claro.png) · [escuro](capturas/comida/codigo-tabela-390-escuro.png) · [820 claro](capturas/comida/codigo-tabela-820-claro.png) · [escuro](capturas/comida/codigo-tabela-820-escuro.png)

### C6. Refeição registrada

- **Mudar ou apagar a refeição** (`refeicao.html`; ação principal "Salvar"): [390 claro](capturas/comida/refeicao-390-claro.png) · [escuro](capturas/comida/refeicao-390-escuro.png) · [820 claro](capturas/comida/refeicao-820-claro.png) · [escuro](capturas/comida/refeicao-820-escuro.png)

### C7. Água e sal do dia (DEC-064)

- **A água, o porquê da meta, os registros e a lupa do sódio** (`agua.html`; ação principal "+ água (250 ml)"): [390 claro](capturas/comida/agua-390-claro.png) · [escuro](capturas/comida/agua-390-escuro.png) · [820 claro](capturas/comida/agua-820-claro.png) · [escuro](capturas/comida/agua-820-escuro.png)
- **Depois de "+ água", com "Desfazer"** (`agua-mais.html`; ação principal "+ água (250 ml)"): [390 claro](capturas/comida/agua-mais-390-claro.png) · [escuro](capturas/comida/agua-mais-390-escuro.png) · [820 claro](capturas/comida/agua-mais-820-claro.png) · [escuro](capturas/comida/agua-mais-820-escuro.png)

### C8. Metas do dia (DEC-063)

- **O gasto estimado com as semanas (2 dias incompletos fora) e cada meta** (`metas.html`; ação principal "Mudar meta"): [390 claro](capturas/comida/metas-390-claro.png) · [escuro](capturas/comida/metas-390-escuro.png) · [820 claro](capturas/comida/metas-820-claro.png) · [escuro](capturas/comida/metas-820-escuro.png)
- **Mudar meta abaixo do limite seguro: não aceita e diz por quê** (`metas-mudar.html`; ação principal "Salvar meta (desligado)"): [390 claro](capturas/comida/metas-mudar-390-claro.png) · [escuro](capturas/comida/metas-mudar-390-escuro.png) · [820 claro](capturas/comida/metas-mudar-820-claro.png) · [escuro](capturas/comida/metas-mudar-820-escuro.png)
- **Gestação, Modo profissional desligado: sem meta de calorias (DEC-054)** (`metas-gestacao.html`; ação principal "Falar com a Dani"): [390 claro](capturas/comida/metas-gestacao-390-claro.png) · [escuro](capturas/comida/metas-gestacao-390-escuro.png) · [820 claro](capturas/comida/metas-gestacao-820-claro.png) · [escuro](capturas/comida/metas-gestacao-820-escuro.png)

### C9. Ideias de refeição do dia (DEC-063)

- **Por grupos, nos horários dela, com as trocas (jornada 18; o botão com o nome da refeição, DEC-073)** (`ideias.html`; ação principal "Registrar o almoço"): [390 claro](capturas/comida/ideias-390-claro.png) · [escuro](capturas/comida/ideias-390-escuro.png) · [820 claro](capturas/comida/ideias-820-claro.png) · [escuro](capturas/comida/ideias-820-escuro.png)

### C10. Nutrientes da semana (DEC-064)

- **Os grupos da semana; cada linha abre o PQ** (`nutrientes.html`; sem ação principal (leitura)): [390 claro](capturas/comida/nutrientes-390-claro.png) · [escuro](capturas/comida/nutrientes-390-escuro.png) · [820 claro](capturas/comida/nutrientes-820-claro.png) · [escuro](capturas/comida/nutrientes-820-escuro.png)
- **Com a ferritina ao lado (DEC-065)** (`nutrientes-exame.html`; sem ação principal (leitura)): [390 claro](capturas/comida/nutrientes-exame-390-claro.png) · [escuro](capturas/comida/nutrientes-exame-390-escuro.png) · [820 claro](capturas/comida/nutrientes-exame-820-claro.png) · [escuro](capturas/comida/nutrientes-exame-820-escuro.png)

### De 14 a 17 e sem calorias

- **A Comida do Lucas: proteína e refeições feitas** (`index-adolescente.html`; ação principal "Registrar refeição"): [390 claro](capturas/comida/index-adolescente-390-claro.png) · [escuro](capturas/comida/index-adolescente-390-escuro.png) · [820 claro](capturas/comida/index-adolescente-820-claro.png) · [escuro](capturas/comida/index-adolescente-820-escuro.png)
- **Confira sem kcal** (`confira-adolescente.html`; ação principal "Salvar refeição"): [390 claro](capturas/comida/confira-adolescente-390-claro.png) · [escuro](capturas/comida/confira-adolescente-390-escuro.png) · [820 claro](capturas/comida/confira-adolescente-820-claro.png) · [escuro](capturas/comida/confira-adolescente-820-escuro.png)
- **Água e sal: só a lupa, explicada** (`agua-adolescente.html`; ação principal "+ água (250 ml)"): [390 claro](capturas/comida/agua-adolescente-390-claro.png) · [escuro](capturas/comida/agua-adolescente-390-escuro.png) · [820 claro](capturas/comida/agua-adolescente-820-claro.png) · [escuro](capturas/comida/agua-adolescente-820-escuro.png)
- **Metas sem gasto e sem calorias** (`metas-adolescente.html`; ação principal "Falar com a Dani"): [390 claro](capturas/comida/metas-adolescente-390-claro.png) · [escuro](capturas/comida/metas-adolescente-390-escuro.png) · [820 claro](capturas/comida/metas-adolescente-820-claro.png) · [escuro](capturas/comida/metas-adolescente-820-escuro.png)
- **Ideias sem números** (`ideias-adolescente.html`; ação principal "Registrar o almoço"): [390 claro](capturas/comida/ideias-adolescente-390-claro.png) · [escuro](capturas/comida/ideias-adolescente-390-escuro.png) · [820 claro](capturas/comida/ideias-adolescente-820-claro.png) · [escuro](capturas/comida/ideias-adolescente-820-escuro.png)
- **Os grupos sem número; o responsável não vê** (`nutrientes-adolescente.html`; sem ação principal (leitura)): [390 claro](capturas/comida/nutrientes-adolescente-390-claro.png) · [escuro](capturas/comida/nutrientes-adolescente-390-escuro.png) · [820 claro](capturas/comida/nutrientes-adolescente-820-claro.png) · [escuro](capturas/comida/nutrientes-adolescente-820-escuro.png)
- **Adulto que escolheu não ver calorias** (`index-sem-calorias.html`; ação principal "Registrar refeição"): [390 claro](capturas/comida/index-sem-calorias-390-claro.png) · [escuro](capturas/comida/index-sem-calorias-390-escuro.png) · [820 claro](capturas/comida/index-sem-calorias-820-claro.png) · [escuro](capturas/comida/index-sem-calorias-820-escuro.png)

### Modo profissional ligado (DEC-052)

- **Plano alimentar por equivalentes, com a proteína de cada refeição** (`ideias-profissional.html`; ação principal "Registrar o almoço"): [390 claro](capturas/comida/ideias-profissional-390-claro.png) · [escuro](capturas/comida/ideias-profissional-390-escuro.png) · [820 claro](capturas/comida/ideias-profissional-820-claro.png) · [escuro](capturas/comida/ideias-profissional-820-escuro.png)
- **Os mg com a faixa de erro e "base completa" ou "incompleta"** (`nutrientes-profissional.html`; sem ação principal (leitura)): [390 claro](capturas/comida/nutrientes-profissional-390-claro.png) · [escuro](capturas/comida/nutrientes-profissional-390-escuro.png) · [820 claro](capturas/comida/nutrientes-profissional-820-claro.png) · [escuro](capturas/comida/nutrientes-profissional-820-escuro.png)
- **O sódio do dia em mg, como estimativa** (`agua-profissional.html`; ação principal "+ água (250 ml)"): [390 claro](capturas/comida/agua-profissional-390-claro.png) · [escuro](capturas/comida/agua-profissional-390-escuro.png) · [820 claro](capturas/comida/agua-profissional-820-claro.png) · [escuro](capturas/comida/agua-profissional-820-escuro.png)

### Vazio, carregando e erro

- **Nenhuma refeição hoje ainda** (`index-vazio.html`; ação principal "Registrar refeição"): [390 claro](capturas/comida/index-vazio-390-claro.png) · [escuro](capturas/comida/index-vazio-390-escuro.png) · [820 claro](capturas/comida/index-vazio-820-claro.png) · [escuro](capturas/comida/index-vazio-820-escuro.png)
- **Nutrientes antes de 3 dias de registro** (`nutrientes-vazio.html`; sem ação principal (leitura)): [390 claro](capturas/comida/nutrientes-vazio-390-claro.png) · [escuro](capturas/comida/nutrientes-vazio-390-escuro.png) · [820 claro](capturas/comida/nutrientes-vazio-820-claro.png) · [escuro](capturas/comida/nutrientes-vazio-820-escuro.png)
- **Carregando** (`index-carregando.html`; ação principal "Registrar refeição (desligado)"): [390 claro](capturas/comida/index-carregando-390-claro.png) · [escuro](capturas/comida/index-carregando-390-escuro.png) · [820 claro](capturas/comida/index-carregando-820-claro.png) · [escuro](capturas/comida/index-carregando-820-escuro.png)
- **Sem internet: o registro fica guardado** (`index-erro.html`; ação principal "Tentar de novo"): [390 claro](capturas/comida/index-erro-390-claro.png) · [escuro](capturas/comida/index-erro-390-escuro.png) · [820 claro](capturas/comida/index-erro-820-claro.png) · [escuro](capturas/comida/index-erro-820-escuro.png)

## 4. Treino

O Treino (T) e as telas de T2 a T11 de [arvore.md](../fluxo/arvore.md), em `prototipo/treino/`, com o treino
importado da Polar, a regra que junta e a análise da sessão (DEC-081 a DEC-088). Etapa 4, seção 4 (21/11/2026). A
Ana (sem relógio) mostra a musculação e a corrida; o Diego (cenário 16), a Polar; o Lucas (15), a versão de 14 a 17.

**O que o Treino mostra, nesta ordem** (arvore.md): os dias da semana, cada um com o planejado e o feito; a constância e
a semana do ciclo; Plano da semana, O ciclo do treino, Histórico e Registrar atividade. A ação principal é "Começar o
treino de hoje", e "Registrar atividade" em dia sem plano.

**As regras de desenho que valem aqui:**
- **Uma ação por série:** "Feita" já leva a carga e as repetições sugeridas. O descanso conta sozinho **dentro da
  série seguinte**, sem um toque a mais; ajustar a carga ou as repetições é opcional, com menos e mais grandes.
- **A carga sugerida abre o PQ** por um botão de informação do tamanho de um dedo, no fim de cada exercício.
- **"Senti dor"** pergunta onde e como; na articulação, o texto fixo 7.3 de [voz.md](voz.md), que tira a região dos
  próximos treinos. Dor no peito leva à mensagem 7.1 (DEC-071).
- **Corrida e bike:** a intensidade pela fala e pelo esforço (DEC-059), cada uma abrindo o PQ; o preparo do dia; e,
  sempre, que o Toada não grava o percurso.
- **A Polar:** todo número que veio dela leva "· Polar" (DEC-085); a passada diz "calculada pelo Toada"; o gasto
  mostra os dois números, com a regra no PQ (DEC-081); escolher o esforço já salva, por isso a análise sem esforço não
  tem botão principal fixo.
- **De 14 a 17:** sem carga máxima, sem falha, técnica antes de carga, longão +5% e nenhuma caloria na análise.
- **Lesão e alerta:** os exercícios da região com dor saem e aparecem os substitutos; com um alerta de segurança, os
  treinos ficam pausados e a ação principal é "Já passei por um médico".

**Toques, conferidos com arvore.md e jornadas.md** (contados com Playwright no protótipo):

| O que | Toques | Onde está escrito |
| --- | --- | --- |
| Começar o treino de hoje, do Hoje | 1, e "Começar" em T2 | jornada 5, arvore.md (T2) |
| Uma série como sugerida | 1 ("Feita"); o descanso não custa toque | jornada 5, arvore.md (T3) |
| Fim do treino | 2 ("Como foi?" e "Salvar") | jornada 5 |
| Trocar um exercício | +2 | jornada 5 |
| Corrida de hoje (T5) | 2 pela seção | arvore.md (T5: 1 ou 2) |
| Registrar atividade (T6) | 2 até a tela, +1 para salvar | arvore.md (T6) |
| Histórico, exercício, plano, ciclo | 2 cada | arvore.md (T7 a T10) |
| A análise com o esforço (T11) | 2 pelo Hoje do Diego (1 para abrir, 1 para o esforço) | jornada 23, arvore.md (T11) |
| O teste de campo | 2 (resultado e "Salvar") | arvore.md (T5, DEC-060) |

**Limites do protótipo:** os botões de menos e mais e o cronômetro não mudam os números. O Hoje do Diego, que abre a
análise com 1 toque, está na seção 2 (`hoje/index-polar.html`). Os números do Diego saem dos dados brutos do cenário 16
(10 km em 59 min, cadência 166, 74 kg), calculados pelo gerador: ritmo 5:54/km, passada 1,02 m, 604 kcal pelo Toada
(MET líquido 8,3), 720 pela Polar e 662 combinados.

### T. Treino da semana

- **A semana da Ana: o treino de hoje às 18h, a constância e o ciclo** (`index.html`; ação principal "Começar o treino de hoje"): [390 claro](capturas/treino/treino-390-claro.png) · [escuro](capturas/treino/treino-390-escuro.png) · [820 claro](capturas/treino/treino-820-claro.png) · [escuro](capturas/treino/treino-820-escuro.png)
- **Treino salvo, com "Desfazer"** (`index-salvo.html`; ação principal "Ver o histórico"): [390 claro](capturas/treino/index-salvo-390-claro.png) · [escuro](capturas/treino/index-salvo-390-escuro.png) · [820 claro](capturas/treino/index-salvo-820-claro.png) · [escuro](capturas/treino/index-salvo-820-escuro.png)
- **Dia de descanso: a ação principal vira "Registrar atividade"** (`index-descanso.html`; ação principal "Registrar atividade"): [390 claro](capturas/treino/index-descanso-390-claro.png) · [escuro](capturas/treino/index-descanso-390-escuro.png) · [820 claro](capturas/treino/index-descanso-820-claro.png) · [escuro](capturas/treino/index-descanso-820-escuro.png)

### T2. Treino de hoje

- **Treino A: os exercícios, a carga sugerida (abre o PQ) e "Como você está?"** (`hoje.html`; ação principal "Começar"): [390 claro](capturas/treino/hoje-390-claro.png) · [escuro](capturas/treino/hoje-390-escuro.png) · [820 claro](capturas/treino/hoje-820-claro.png) · [escuro](capturas/treino/hoje-820-escuro.png)
- **Cansada: a Dani sugere uma versão mais leve, com "Aplicar" discreto** (`hoje-leve.html`; ação principal "Começar"): [390 claro](capturas/treino/hoje-leve-390-claro.png) · [escuro](capturas/treino/hoje-leve-390-escuro.png) · [820 claro](capturas/treino/hoje-leve-820-claro.png) · [escuro](capturas/treino/hoje-leve-820-escuro.png)
- **Trocar um exercício por um do mesmo movimento** (`hoje-trocar.html`; sem botão principal (escolher o esforço já salva)): [390 claro](capturas/treino/hoje-trocar-390-claro.png) · [escuro](capturas/treino/hoje-trocar-390-escuro.png) · [820 claro](capturas/treino/hoje-trocar-820-claro.png) · [escuro](capturas/treino/hoje-trocar-820-escuro.png)
- **Por que esta carga (dupla progressão)** (`pq-carga.html`; ação principal "Entendi"): [390 claro](capturas/treino/pq-carga-390-claro.png) · [escuro](capturas/treino/pq-carga-390-escuro.png) · [820 claro](capturas/treino/pq-carga-820-claro.png) · [escuro](capturas/treino/pq-carga-820-escuro.png)

### T3. Treino em andamento e T4. Fim

- **A série: carga e repetições já sugeridas, "Quanto ainda dava?", "Feita"** (`serie.html`; ação principal "Feita"): [390 claro](capturas/treino/serie-390-claro.png) · [escuro](capturas/treino/serie-390-escuro.png) · [820 claro](capturas/treino/serie-820-claro.png) · [escuro](capturas/treino/serie-820-escuro.png)
- **O descanso contando sozinho, já na série seguinte** (`serie-descanso.html`; ação principal "Feita"): [390 claro](capturas/treino/serie-descanso-390-claro.png) · [escuro](capturas/treino/serie-descanso-390-escuro.png) · [820 claro](capturas/treino/serie-descanso-820-claro.png) · [escuro](capturas/treino/serie-descanso-820-escuro.png)
- **"Senti dor": onde e como é** (`serie-dor.html`; sem botão principal (escolher o esforço já salva)): [390 claro](capturas/treino/serie-dor-390-claro.png) · [escuro](capturas/treino/serie-dor-390-escuro.png) · [820 claro](capturas/treino/serie-dor-820-claro.png) · [escuro](capturas/treino/serie-dor-820-escuro.png)
- **Dor na articulação: o texto fixo 7.3 do voz.md** (`serie-dor-articulacao.html`; ação principal "Continuar sem essa região"): [390 claro](capturas/treino/serie-dor-articulacao-390-claro.png) · [escuro](capturas/treino/serie-dor-articulacao-390-escuro.png) · [820 claro](capturas/treino/serie-dor-articulacao-820-claro.png) · [escuro](capturas/treino/serie-dor-articulacao-820-escuro.png)
- **Fim do treino: a duração, o recorde e "Como foi?"** (`fim.html`; ação principal "Salvar"): [390 claro](capturas/treino/fim-390-claro.png) · [escuro](capturas/treino/fim-390-escuro.png) · [820 claro](capturas/treino/fim-820-claro.png) · [escuro](capturas/treino/fim-820-escuro.png)

### T5. Corrida, caminhada ou bike de hoje e T6. Registrar

- **Corrida de hoje: o que fazer pela fala e pelo esforço, o preparo, sem gravar o percurso** (`corrida.html`; ação principal "Registrar como foi"): [390 claro](capturas/treino/corrida-390-claro.png) · [escuro](capturas/treino/corrida-390-escuro.png) · [820 claro](capturas/treino/corrida-820-claro.png) · [escuro](capturas/treino/corrida-820-escuro.png)
- **Longão com calor: a sugestão de sal (18 ou mais, sem impedimento)** (`corrida-calor.html`; ação principal "Registrar como foi"): [390 claro](capturas/treino/corrida-calor-390-claro.png) · [escuro](capturas/treino/corrida-calor-390-escuro.png) · [820 claro](capturas/treino/corrida-calor-820-claro.png) · [escuro](capturas/treino/corrida-calor-820-escuro.png)
- **Pedal de hoje** (`bike.html`; ação principal "Registrar como foi"): [390 claro](capturas/treino/bike-390-claro.png) · [escuro](capturas/treino/bike-390-escuro.png) · [820 claro](capturas/treino/bike-820-claro.png) · [escuro](capturas/treino/bike-820-escuro.png)
- **Por que "dá para conversar"** (`pq-zona.html`; ação principal "Entendi"): [390 claro](capturas/treino/pq-zona-390-claro.png) · [escuro](capturas/treino/pq-zona-390-escuro.png) · [820 claro](capturas/treino/pq-zona-820-claro.png) · [escuro](capturas/treino/pq-zona-820-escuro.png)
- **Registrar atividade** (`registrar.html`; ação principal "Salvar"): [390 claro](capturas/treino/registrar-390-claro.png) · [escuro](capturas/treino/registrar-390-escuro.png) · [820 claro](capturas/treino/registrar-820-claro.png) · [escuro](capturas/treino/registrar-820-escuro.png)
- **Registrar: falta o tempo** (`registrar-erro.html`; ação principal "Salvar (desligado)"): [390 claro](capturas/treino/registrar-erro-390-claro.png) · [escuro](capturas/treino/registrar-erro-390-escuro.png) · [820 claro](capturas/treino/registrar-erro-820-claro.png) · [escuro](capturas/treino/registrar-erro-820-escuro.png)

### Teste de campo (DEC-060)

- **O teste de 12 minutos, uma vez e opcional** (`teste-campo.html`; ação principal "Registrar o resultado"): [390 claro](capturas/treino/teste-campo-390-claro.png) · [escuro](capturas/treino/teste-campo-390-escuro.png) · [820 claro](capturas/treino/teste-campo-820-claro.png) · [escuro](capturas/treino/teste-campo-820-escuro.png)
- **O resultado** (`teste-campo-resultado.html`; ação principal "Salvar"): [390 claro](capturas/treino/teste-campo-resultado-390-claro.png) · [escuro](capturas/treino/teste-campo-resultado-390-escuro.png) · [820 claro](capturas/treino/teste-campo-resultado-820-claro.png) · [escuro](capturas/treino/teste-campo-resultado-820-escuro.png)
- **Teste salvo: o nível do plano e onde ele fica** (`teste-campo-pronto.html`; ação principal "Voltar para o Treino"): [390 claro](capturas/treino/teste-campo-pronto-390-claro.png) · [escuro](capturas/treino/teste-campo-pronto-390-escuro.png) · [820 claro](capturas/treino/teste-campo-pronto-820-claro.png) · [escuro](capturas/treino/teste-campo-pronto-820-escuro.png)

### Com a Polar: o treino importado e a análise (T11, DEC-081 a DEC-088)

- **A semana do Diego: "Sua corrida chegou da Polar"** (`index-polar.html`; ação principal "Ver a análise"): [390 claro](capturas/treino/index-polar-390-claro.png) · [escuro](capturas/treino/index-polar-390-escuro.png) · [820 claro](capturas/treino/index-polar-820-claro.png) · [escuro](capturas/treino/index-polar-820-escuro.png)
- **O digitado e o importado viram um registro só (DEC-087)** (`registrar-juntado.html`; ação principal "Ver a análise"): [390 claro](capturas/treino/registrar-juntado-390-claro.png) · [escuro](capturas/treino/registrar-juntado-390-escuro.png) · [820 claro](capturas/treino/registrar-juntado-820-claro.png) · [escuro](capturas/treino/registrar-juntado-820-escuro.png)
- **"É o mesmo?" quando os horários se cruzam pouco** (`registrar-mesmo.html`; ação principal "É o mesmo"): [390 claro](capturas/treino/registrar-mesmo-390-claro.png) · [escuro](capturas/treino/registrar-mesmo-390-escuro.png) · [820 claro](capturas/treino/registrar-mesmo-820-claro.png) · [escuro](capturas/treino/registrar-mesmo-820-escuro.png)
- **Análise da sessão: escolher o esforço já salva** (`analise.html`; sem botão principal (escolher o esforço já salva)): [390 claro](capturas/treino/analise-390-claro.png) · [escuro](capturas/treino/analise-390-escuro.png) · [820 claro](capturas/treino/analise-820-claro.png) · [escuro](capturas/treino/analise-820-escuro.png)
- **Análise com o esforço: o que mudou, os números com "Polar", os dois números de calorias** (`analise-feita.html`; ação principal "Falar com a Dani"): [390 claro](capturas/treino/analise-feita-390-claro.png) · [escuro](capturas/treino/analise-feita-390-escuro.png) · [820 claro](capturas/treino/analise-feita-820-claro.png) · [escuro](capturas/treino/analise-feita-820-escuro.png)
- **Um treino pior, explicado pelo sono e pela VFC** (`analise-sono.html`; ação principal "Falar com a Dani"): [390 claro](capturas/treino/analise-sono-390-claro.png) · [escuro](capturas/treino/analise-sono-390-escuro.png) · [820 claro](capturas/treino/analise-sono-820-claro.png) · [escuro](capturas/treino/analise-sono-820-escuro.png)
- **Sem corridas parecidas para comparar** (`analise-primeira.html`; ação principal "Falar com a Dani"): [390 claro](capturas/treino/analise-primeira-390-claro.png) · [escuro](capturas/treino/analise-primeira-390-escuro.png) · [820 claro](capturas/treino/analise-primeira-820-claro.png) · [escuro](capturas/treino/analise-primeira-820-escuro.png)
- **De onde vem um número da Polar (a fonte e a comparação)** (`pq-polar.html`; ação principal "Entendi"): [390 claro](capturas/treino/pq-polar-390-claro.png) · [escuro](capturas/treino/pq-polar-390-escuro.png) · [820 claro](capturas/treino/pq-polar-820-claro.png) · [escuro](capturas/treino/pq-polar-820-escuro.png)
- **Por que 662 kcal: o MET líquido, a Polar e a regra** (`pq-gasto.html`; ação principal "Entendi"): [390 claro](capturas/treino/pq-gasto-390-claro.png) · [escuro](capturas/treino/pq-gasto-390-escuro.png) · [820 claro](capturas/treino/pq-gasto-820-claro.png) · [escuro](capturas/treino/pq-gasto-820-escuro.png)

### T7. Histórico, T8. Exercício, T9. Plano e T10. Ciclo

- **Histórico da Ana (fonte: Toada)** (`historico.html`; sem botão principal (escolher o esforço já salva)): [390 claro](capturas/treino/historico-390-claro.png) · [escuro](capturas/treino/historico-390-escuro.png) · [820 claro](capturas/treino/historico-820-claro.png) · [escuro](capturas/treino/historico-820-escuro.png)
- **Histórico do Diego, com a fonte de cada treino** (`historico-polar.html`; sem botão principal (escolher o esforço já salva)): [390 claro](capturas/treino/historico-polar-390-claro.png) · [escuro](capturas/treino/historico-polar-390-escuro.png) · [820 claro](capturas/treino/historico-polar-820-claro.png) · [escuro](capturas/treino/historico-polar-820-escuro.png)
- **Um treino do histórico** (`historico-sessao.html`; ação principal "Falar com a Dani"): [390 claro](capturas/treino/historico-sessao-390-claro.png) · [escuro](capturas/treino/historico-sessao-390-escuro.png) · [820 claro](capturas/treino/historico-sessao-820-claro.png) · [escuro](capturas/treino/historico-sessao-820-escuro.png)
- **Exercício: o movimento, a região que carrega, as cargas e o recorde** (`exercicio.html`; ação principal "Ver como fazer"): [390 claro](capturas/treino/exercicio-390-claro.png) · [escuro](capturas/treino/exercicio-390-escuro.png) · [820 claro](capturas/treino/exercicio-820-claro.png) · [escuro](capturas/treino/exercicio-820-escuro.png)
- **Como fazer** (`exercicio-como.html`; ação principal "Entendi"): [390 claro](capturas/treino/exercicio-como-390-claro.png) · [escuro](capturas/treino/exercicio-como-390-escuro.png) · [820 claro](capturas/treino/exercicio-como-820-claro.png) · [escuro](capturas/treino/exercicio-como-820-escuro.png)
- **Plano da semana** (`plano.html`; ação principal "Pedir mudança à Dani"): [390 claro](capturas/treino/plano-390-claro.png) · [escuro](capturas/treino/plano-390-escuro.png) · [820 claro](capturas/treino/plano-820-claro.png) · [escuro](capturas/treino/plano-820-escuro.png)
- **O ciclo: a semana leve pelo calendário e as séries por músculo** (`ciclo.html`; ação principal "Ver a próxima semana"): [390 claro](capturas/treino/ciclo-390-claro.png) · [escuro](capturas/treino/ciclo-390-escuro.png) · [820 claro](capturas/treino/ciclo-820-claro.png) · [escuro](capturas/treino/ciclo-820-escuro.png)
- **A semana leve antes, pelos sinais (proposta)** (`ciclo-sinais.html`; ação principal "Ver a próxima semana"): [390 claro](capturas/treino/ciclo-sinais-390-claro.png) · [escuro](capturas/treino/ciclo-sinais-390-escuro.png) · [820 claro](capturas/treino/ciclo-sinais-820-claro.png) · [escuro](capturas/treino/ciclo-sinais-820-escuro.png)

### De 14 a 17, lesão registrada e alerta

- **A semana do Lucas** (`index-adolescente.html`; ação principal "Começar o treino de hoje"): [390 claro](capturas/treino/index-adolescente-390-claro.png) · [escuro](capturas/treino/index-adolescente-390-escuro.png) · [820 claro](capturas/treino/index-adolescente-820-claro.png) · [escuro](capturas/treino/index-adolescente-820-escuro.png)
- **Treino do Lucas: técnica antes de carga, sem ir até a falha** (`hoje-adolescente.html`; ação principal "Começar"): [390 claro](capturas/treino/hoje-adolescente-390-claro.png) · [escuro](capturas/treino/hoje-adolescente-390-escuro.png) · [820 claro](capturas/treino/hoje-adolescente-820-claro.png) · [escuro](capturas/treino/hoje-adolescente-820-escuro.png)
- **Série do Lucas** (`serie-adolescente.html`; ação principal "Feita"): [390 claro](capturas/treino/serie-adolescente-390-claro.png) · [escuro](capturas/treino/serie-adolescente-390-escuro.png) · [820 claro](capturas/treino/serie-adolescente-820-claro.png) · [escuro](capturas/treino/serie-adolescente-820-escuro.png)
- **Longão do Lucas: no máximo 5% a mais (limite 14)** (`corrida-adolescente.html`; ação principal "Registrar como foi"): [390 claro](capturas/treino/corrida-adolescente-390-claro.png) · [escuro](capturas/treino/corrida-adolescente-390-escuro.png) · [820 claro](capturas/treino/corrida-adolescente-820-claro.png) · [escuro](capturas/treino/corrida-adolescente-820-escuro.png)
- **Ciclo do Lucas: progressão mais lenta** (`ciclo-adolescente.html`; ação principal "Ver a próxima semana"): [390 claro](capturas/treino/ciclo-adolescente-390-claro.png) · [escuro](capturas/treino/ciclo-adolescente-390-escuro.png) · [820 claro](capturas/treino/ciclo-adolescente-820-claro.png) · [escuro](capturas/treino/ciclo-adolescente-820-escuro.png)
- **Análise de 14 a 17: sem calorias** (`analise-adolescente.html`; ação principal "Falar com a Dani"): [390 claro](capturas/treino/analise-adolescente-390-claro.png) · [escuro](capturas/treino/analise-adolescente-390-escuro.png) · [820 claro](capturas/treino/analise-adolescente-820-claro.png) · [escuro](capturas/treino/analise-adolescente-820-escuro.png)
- **Dor no joelho registrada: os exercícios do joelho saem** (`index-lesao.html`; ação principal "Começar o treino de hoje"): [390 claro](capturas/treino/index-lesao-390-claro.png) · [escuro](capturas/treino/index-lesao-390-escuro.png) · [820 claro](capturas/treino/index-lesao-820-claro.png) · [escuro](capturas/treino/index-lesao-820-escuro.png)
- **Treino sem o joelho: a ponte de glúteo no lugar do agachamento** (`hoje-lesao.html`; ação principal "Começar"): [390 claro](capturas/treino/hoje-lesao-390-claro.png) · [escuro](capturas/treino/hoje-lesao-390-escuro.png) · [820 claro](capturas/treino/hoje-lesao-820-claro.png) · [escuro](capturas/treino/hoje-lesao-820-escuro.png)
- **Treinos pausados pelo alerta de segurança** (`index-pausado.html`; ação principal "Já passei por um médico"): [390 claro](capturas/treino/index-pausado-390-claro.png) · [escuro](capturas/treino/index-pausado-390-escuro.png) · [820 claro](capturas/treino/index-pausado-820-claro.png) · [escuro](capturas/treino/index-pausado-820-escuro.png)

### Vazio, carregando e erro

- **A primeira semana** (`index-vazio.html`; ação principal "Começar o treino de hoje"): [390 claro](capturas/treino/index-vazio-390-claro.png) · [escuro](capturas/treino/index-vazio-390-escuro.png) · [820 claro](capturas/treino/index-vazio-820-claro.png) · [escuro](capturas/treino/index-vazio-820-escuro.png)
- **Histórico vazio** (`historico-vazio.html`; ação principal "Começar o treino de hoje"): [390 claro](capturas/treino/historico-vazio-390-claro.png) · [escuro](capturas/treino/historico-vazio-390-escuro.png) · [820 claro](capturas/treino/historico-vazio-820-claro.png) · [escuro](capturas/treino/historico-vazio-820-escuro.png)
- **Carregando** (`index-carregando.html`; ação principal "Começar o treino de hoje (desligado)"): [390 claro](capturas/treino/index-carregando-390-claro.png) · [escuro](capturas/treino/index-carregando-390-escuro.png) · [820 claro](capturas/treino/index-carregando-820-claro.png) · [escuro](capturas/treino/index-carregando-820-escuro.png)
- **Montando a análise** (`analise-carregando.html`; ação principal "Falar com a Dani (desligado)"): [390 claro](capturas/treino/analise-carregando-390-claro.png) · [escuro](capturas/treino/analise-carregando-390-escuro.png) · [820 claro](capturas/treino/analise-carregando-820-claro.png) · [escuro](capturas/treino/analise-carregando-820-escuro.png)
- **Sem internet: o treino de hoje está guardado no aparelho** (`index-erro.html`; ação principal "Começar o treino de hoje"): [390 claro](capturas/treino/index-erro-390-claro.png) · [escuro](capturas/treino/index-erro-390-escuro.png) · [820 claro](capturas/treino/index-erro-820-claro.png) · [escuro](capturas/treino/index-erro-820-escuro.png)
- **Sem internet no meio do treino: as séries ficam guardadas** (`serie-sem-internet.html`; ação principal "Feita"): [390 claro](capturas/treino/serie-sem-internet-390-claro.png) · [escuro](capturas/treino/serie-sem-internet-390-escuro.png) · [820 claro](capturas/treino/serie-sem-internet-820-claro.png) · [escuro](capturas/treino/serie-sem-internet-820-escuro.png)

## 5. Evolução

A Evolução (E) e as telas de E2 a E9 de [arvore.md](../fluxo/arvore.md), em `prototipo/evolucao/`. Etapa 4, seção 5
(21/11/2026). A Ana mostra o caminho comum; a Fernanda (cenário 14), o valor crítico; o Diego (cenário 16), a corrida
com a Polar; o Lucas (15), a versão de 14 a 17.

**O que a Evolução mostra, nesta ordem** (arvore.md): o retorno do mês, quando pronto; o resumo da semana da Dani; a
constância (dias com treino, sem contar dias seguidos); o peso pela tendência; força; corrida e bike com a carga; os
marcos; os atalhos para Medidas, Exames e Testes. A ação principal é "Registrar peso".

**As regras de desenho que valem aqui:**
- **Números de exemplo gerados:** a tendência do peso sai das 12 pesagens de exemplo, a gordura pela fórmula da
  Marinha (cintura, quadril e pescoço), a cintura pela altura e a carga máxima pela fórmula de Epley, calculadas pelo
  gerador, como pediu a revisão do #76.
- **Conferir um número por vez:** na bioimpedância e no exame, cada número tem o próprio "Confere"; o que não for
  conferido não entra; o arquivo é apagado ao salvar (DEC-065, DEC-066).
- **Exame:** "dentro" ou "fora" só pela faixa do laudo; o valor crítico pede a conferência a mais e mostra o texto fixo
  9.2 de [ia.md](../fluxo/ia.md), com "Ligar para o 192" e "Já tive atendimento"; fora da faixa sem ser crítico, só
  indica o profissional. Nunca "você tem", nunca sugestão por causa do exame.
- **Com a Polar:** cada número tem a fonte; a FC no mesmo ritmo, a cadência e a passada pelas sessões parecidas; a
  VFC contra o normal da pessoa e o sono como recuperação; a carga do Toada é a que vale.
- **De 14 a 17:** sem peso, sem gordura, sem medidas do corpo (só a altura), sem testes; o exame é enviado pelo
  responsável e o texto indica o pediatra ou o hebiatra (DEC-069).
- **Palavras:** o guia de medidas fala de abdômen e glúteos; "barriga" é bloqueada pelo verificador.

**Toques, conferidos com arvore.md e jornadas.md** (contados com Playwright no protótipo):

| O que | Toques | Onde está escrito |
| --- | --- | --- |
| Evolução, do Hoje | 1 | arvore.md (E), jornada 8 |
| Aplicar a proposta do resumo | +1 | jornada 8 |
| Peso, força, corrida e bike, resumos | 2 cada | arvore.md (E2 a E5) |
| Registrar cintura e quadril | 6 | jornada 16 |
| Importar a bioimpedância (4 números) | 9 (10 na primeira vez, com o aparelho) | jornada 16, arvore.md (E6a) |
| Enviar um exame de 5 valores, na primeira vez | 13 (12 depois) | jornada 14 |
| Um marcador | 3 | arvore.md (E7b) |
| Valor crítico | +1 (a conferência a mais) | jornada 15 |
| Retorno do mês, com o relatório | 2 para ver e aplicar; 6 com o relatório | jornada 19 |
| Testes | 2 para ver; +2 para fazer um | arvore.md (E9) |

**Limites do protótipo:** escolher um arquivo e o "Mudar" de um número não abrem nada. A Evolução do Diego
(`index-polar.html`) leva à corrida e à bike dele; o peso e a força dele aparecem só como leitura, sem abrir as telas da
Ana.

**O "hoje" (revisão do #78):** a Evolução se passa no mesmo dia do Hoje da Ana, quinta, 19/11 (antes, domingo, 22/11),
para nenhum registro parecer do futuro ao ir de uma seção para a outra; o resumo mais novo é o da semana até 15/11.

### E. Evolução

- **A Evolução da Ana: resumo da semana, constância, peso pela tendência, força, corrida, marcos e os atalhos** (`index.html`; ação principal "Registrar peso"): [390 claro](capturas/evolucao/evolucao-390-claro.png) · [escuro](capturas/evolucao/evolucao-390-escuro.png) · [820 claro](capturas/evolucao/evolucao-820-claro.png) · [escuro](capturas/evolucao/evolucao-820-escuro.png)
- **O resumo com uma proposta ("Aplicar" discreto)** (`index-proposta.html`; ação principal "Registrar peso"): [390 claro](capturas/evolucao/index-proposta-390-claro.png) · [escuro](capturas/evolucao/index-proposta-390-escuro.png) · [820 claro](capturas/evolucao/index-proposta-820-claro.png) · [escuro](capturas/evolucao/index-proposta-820-escuro.png)
- **O retorno do mês pronto, no topo** (`index-retorno.html`; ação principal "Registrar peso"): [390 claro](capturas/evolucao/index-retorno-390-claro.png) · [escuro](capturas/evolucao/index-retorno-390-escuro.png) · [820 claro](capturas/evolucao/index-retorno-820-claro.png) · [escuro](capturas/evolucao/index-retorno-820-escuro.png)

### E2. Peso e medidas

- **Peso pela tendência, cintura pela altura e gordura estimada (Marinha)** (`peso.html`; ação principal "Registrar peso"): [390 claro](capturas/evolucao/peso-390-claro.png) · [escuro](capturas/evolucao/peso-390-escuro.png) · [820 claro](capturas/evolucao/peso-820-claro.png) · [escuro](capturas/evolucao/peso-820-escuro.png)
- **Uma pesagem só: ainda não dá para dizer** (`peso-poucas.html`; ação principal "Registrar peso"): [390 claro](capturas/evolucao/peso-poucas-390-claro.png) · [escuro](capturas/evolucao/peso-poucas-390-escuro.png) · [820 claro](capturas/evolucao/peso-poucas-820-claro.png) · [escuro](capturas/evolucao/peso-poucas-820-escuro.png)
- **Registrar peso** (`peso-registrar.html`; ação principal "Salvar"): [390 claro](capturas/evolucao/peso-registrar-390-claro.png) · [escuro](capturas/evolucao/peso-registrar-390-escuro.png) · [820 claro](capturas/evolucao/peso-registrar-820-claro.png) · [escuro](capturas/evolucao/peso-registrar-820-escuro.png)
- **Por que este peso (a tendência)** (`pq-tendencia.html`; ação principal "Entendi"): [390 claro](capturas/evolucao/pq-tendencia-390-claro.png) · [escuro](capturas/evolucao/pq-tendencia-390-escuro.png) · [820 claro](capturas/evolucao/pq-tendencia-820-claro.png) · [escuro](capturas/evolucao/pq-tendencia-820-escuro.png)
- **Por que 0,48 (cintura pela altura)** (`pq-cintura.html`; ação principal "Entendi"): [390 claro](capturas/evolucao/pq-cintura-390-claro.png) · [escuro](capturas/evolucao/pq-cintura-390-escuro.png) · [820 claro](capturas/evolucao/pq-cintura-820-claro.png) · [escuro](capturas/evolucao/pq-cintura-820-escuro.png)

### E3. Força, E4. Corrida e bike, E5. Resumos

- **A carga de cada exercício e a máxima estimada** (`forca.html`; sem ação principal (leitura)): [390 claro](capturas/evolucao/forca-390-claro.png) · [escuro](capturas/evolucao/forca-390-escuro.png) · [820 claro](capturas/evolucao/forca-820-claro.png) · [escuro](capturas/evolucao/forca-820-escuro.png)
- **A Evolução do Diego, com a Polar: o resumo, a constância e a FC no mesmo ritmo (pelo Hoje e pelo Treino dele)** (`index-polar.html`; ação principal "Registrar peso"): [390 claro](capturas/evolucao/index-polar-390-claro.png) · [escuro](capturas/evolucao/index-polar-390-escuro.png) · [820 claro](capturas/evolucao/index-polar-820-claro.png) · [escuro](capturas/evolucao/index-polar-820-escuro.png)
- **Corrida e bike sem relógio: por semana, a carga e o maior treino** (`corrida.html`; sem ação principal (leitura)): [390 claro](capturas/evolucao/corrida-390-claro.png) · [escuro](capturas/evolucao/corrida-390-escuro.png) · [820 claro](capturas/evolucao/corrida-820-claro.png) · [escuro](capturas/evolucao/corrida-820-escuro.png)
- **Por que esta carga da semana** (`pq-carga-semana.html`; ação principal "Entendi"): [390 claro](capturas/evolucao/pq-carga-semana-390-claro.png) · [escuro](capturas/evolucao/pq-carga-semana-390-escuro.png) · [820 claro](capturas/evolucao/pq-carga-semana-820-claro.png) · [escuro](capturas/evolucao/pq-carga-semana-820-escuro.png)
- **Com a Polar (o Diego): FC no mesmo ritmo, cadência e passada, Running Index, VFC e sono, carga** (`corrida-polar.html`; ação principal "Ver a última corrida"): [390 claro](capturas/evolucao/corrida-polar-390-claro.png) · [escuro](capturas/evolucao/corrida-polar-390-escuro.png) · [820 claro](capturas/evolucao/corrida-polar-820-claro.png) · [escuro](capturas/evolucao/corrida-polar-820-escuro.png)
- **Resumos da semana** (`resumos.html`; sem ação principal (leitura)): [390 claro](capturas/evolucao/resumos-390-claro.png) · [escuro](capturas/evolucao/resumos-390-escuro.png) · [820 claro](capturas/evolucao/resumos-820-claro.png) · [escuro](capturas/evolucao/resumos-820-escuro.png)
- **Um resumo: o que andou, o que travou, o que muda** (`resumo.html`; ação principal "Falar com a Dani"): [390 claro](capturas/evolucao/resumo-390-claro.png) · [escuro](capturas/evolucao/resumo-390-escuro.png) · [820 claro](capturas/evolucao/resumo-820-claro.png) · [escuro](capturas/evolucao/resumo-820-escuro.png)

### E6. Medidas do corpo e E6a. A bioimpedância

- **As medidas, a bioimpedância, as dobras e a foto do corpo** (`medidas.html`; ação principal "Registrar medidas"): [390 claro](capturas/evolucao/medidas-390-claro.png) · [escuro](capturas/evolucao/medidas-390-escuro.png) · [820 claro](capturas/evolucao/medidas-820-claro.png) · [escuro](capturas/evolucao/medidas-820-escuro.png)
- **Como medir** (`medidas-guia.html`; ação principal "Entendi"): [390 claro](capturas/evolucao/medidas-guia-390-claro.png) · [escuro](capturas/evolucao/medidas-guia-390-escuro.png) · [820 claro](capturas/evolucao/medidas-guia-820-claro.png) · [escuro](capturas/evolucao/medidas-guia-820-escuro.png)
- **Registrar medidas** (`medidas-registrar.html`; ação principal "Salvar"): [390 claro](capturas/evolucao/medidas-registrar-390-claro.png) · [escuro](capturas/evolucao/medidas-registrar-390-escuro.png) · [820 claro](capturas/evolucao/medidas-registrar-820-claro.png) · [escuro](capturas/evolucao/medidas-registrar-820-escuro.png)
- **A foto do relatório** (`bio-foto.html`; ação principal "Tirar foto"): [390 claro](capturas/evolucao/bio-foto-390-claro.png) · [escuro](capturas/evolucao/bio-foto-390-escuro.png) · [820 claro](capturas/evolucao/bio-foto-820-claro.png) · [escuro](capturas/evolucao/bio-foto-820-escuro.png)
- **Conferir o número 1 de 4 (com o aparelho e a data)** (`bio-conferir.html`; ação principal "Confere"): [390 claro](capturas/evolucao/bio-conferir-390-claro.png) · [escuro](capturas/evolucao/bio-conferir-390-escuro.png) · [820 claro](capturas/evolucao/bio-conferir-820-claro.png) · [escuro](capturas/evolucao/bio-conferir-820-escuro.png)
- **Número 2 de 4** (`bio-conferir-2.html`; ação principal "Confere"): [390 claro](capturas/evolucao/bio-conferir-2-390-claro.png) · [escuro](capturas/evolucao/bio-conferir-2-390-escuro.png) · [820 claro](capturas/evolucao/bio-conferir-2-820-claro.png) · [escuro](capturas/evolucao/bio-conferir-2-820-escuro.png)
- **Número 3 de 4** (`bio-conferir-3.html`; ação principal "Confere"): [390 claro](capturas/evolucao/bio-conferir-3-390-claro.png) · [escuro](capturas/evolucao/bio-conferir-3-390-escuro.png) · [820 claro](capturas/evolucao/bio-conferir-3-820-claro.png) · [escuro](capturas/evolucao/bio-conferir-3-820-escuro.png)
- **Número 4 de 4** (`bio-conferir-4.html`; ação principal "Confere"): [390 claro](capturas/evolucao/bio-conferir-4-390-claro.png) · [escuro](capturas/evolucao/bio-conferir-4-390-escuro.png) · [820 claro](capturas/evolucao/bio-conferir-4-820-claro.png) · [escuro](capturas/evolucao/bio-conferir-4-820-escuro.png)
- **Bioimpedância conferida: compara com o mesmo aparelho** (`bio-salvar.html`; ação principal "Salvar"): [390 claro](capturas/evolucao/bio-salvar-390-claro.png) · [escuro](capturas/evolucao/bio-salvar-390-escuro.png) · [820 claro](capturas/evolucao/bio-salvar-820-claro.png) · [escuro](capturas/evolucao/bio-salvar-820-escuro.png)

### E7. Exames, E7a. Conferir e E7b. Um marcador

- **Os marcadores e a faixa do laudo** (`exames.html`; ação principal "Enviar exame"): [390 claro](capturas/evolucao/exames-390-claro.png) · [escuro](capturas/evolucao/exames-390-escuro.png) · [820 claro](capturas/evolucao/exames-820-claro.png) · [escuro](capturas/evolucao/exames-820-escuro.png)
- **Antes do primeiro exame (um botão só)** (`exames-consentimento.html`; ação principal "Autorizo e enviar o exame"): [390 claro](capturas/evolucao/exames-consentimento-390-claro.png) · [escuro](capturas/evolucao/exames-consentimento-390-escuro.png) · [820 claro](capturas/evolucao/exames-consentimento-820-claro.png) · [escuro](capturas/evolucao/exames-consentimento-820-escuro.png)
- **PDF ou foto** (`exames-enviar.html`; sem ação principal (leitura)): [390 claro](capturas/evolucao/exames-enviar-390-claro.png) · [escuro](capturas/evolucao/exames-enviar-390-escuro.png) · [820 claro](capturas/evolucao/exames-enviar-820-claro.png) · [escuro](capturas/evolucao/exames-enviar-820-escuro.png)
- **A data e o laboratório** (`exame-conferir.html`; ação principal "Confere"): [390 claro](capturas/evolucao/exame-conferir-390-claro.png) · [escuro](capturas/evolucao/exame-conferir-390-escuro.png) · [820 claro](capturas/evolucao/exame-conferir-820-claro.png) · [escuro](capturas/evolucao/exame-conferir-820-escuro.png)
- **Valor 1 de 5, com o trecho do laudo** (`exame-conferir-1.html`; ação principal "Confere"): [390 claro](capturas/evolucao/exame-conferir-1-390-claro.png) · [escuro](capturas/evolucao/exame-conferir-1-390-escuro.png) · [820 claro](capturas/evolucao/exame-conferir-1-820-claro.png) · [escuro](capturas/evolucao/exame-conferir-1-820-escuro.png)
- **Valor 2 de 5** (`exame-conferir-2.html`; ação principal "Confere"): [390 claro](capturas/evolucao/exame-conferir-2-390-claro.png) · [escuro](capturas/evolucao/exame-conferir-2-390-escuro.png) · [820 claro](capturas/evolucao/exame-conferir-2-820-claro.png) · [escuro](capturas/evolucao/exame-conferir-2-820-escuro.png)
- **Valor 3 de 5** (`exame-conferir-3.html`; ação principal "Confere"): [390 claro](capturas/evolucao/exame-conferir-3-390-claro.png) · [escuro](capturas/evolucao/exame-conferir-3-390-escuro.png) · [820 claro](capturas/evolucao/exame-conferir-3-820-claro.png) · [escuro](capturas/evolucao/exame-conferir-3-820-escuro.png)
- **Valor 4 de 5** (`exame-conferir-4.html`; ação principal "Confere"): [390 claro](capturas/evolucao/exame-conferir-4-390-claro.png) · [escuro](capturas/evolucao/exame-conferir-4-390-escuro.png) · [820 claro](capturas/evolucao/exame-conferir-4-820-claro.png) · [escuro](capturas/evolucao/exame-conferir-4-820-escuro.png)
- **Valor 5 de 5** (`exame-conferir-5.html`; ação principal "Confere"): [390 claro](capturas/evolucao/exame-conferir-5-390-claro.png) · [escuro](capturas/evolucao/exame-conferir-5-390-escuro.png) · [820 claro](capturas/evolucao/exame-conferir-5-820-claro.png) · [escuro](capturas/evolucao/exame-conferir-5-820-escuro.png)
- **Exame conferido: o arquivo é apagado** (`exame-salvar.html`; ação principal "Salvar"): [390 claro](capturas/evolucao/exame-salvar-390-claro.png) · [escuro](capturas/evolucao/exame-salvar-390-escuro.png) · [820 claro](capturas/evolucao/exame-salvar-820-claro.png) · [escuro](capturas/evolucao/exame-salvar-820-escuro.png)
- **A ferritina ao longo do tempo, com o diário ao lado** (`marcador.html`; sem ação principal (leitura)): [390 claro](capturas/evolucao/marcador-390-claro.png) · [escuro](capturas/evolucao/marcador-390-escuro.png) · [820 claro](capturas/evolucao/marcador-820-claro.png) · [escuro](capturas/evolucao/marcador-820-escuro.png)

### Valor crítico e alerta (DEC-065)

- **A conferência a mais: "confira este número no papel"** (`exame-conferir-critico.html`; ação principal "Confere"): [390 claro](capturas/evolucao/exame-conferir-critico-390-claro.png) · [escuro](capturas/evolucao/exame-conferir-critico-390-escuro.png) · [820 claro](capturas/evolucao/exame-conferir-critico-820-claro.png) · [escuro](capturas/evolucao/exame-conferir-critico-820-escuro.png)
- **Salvar com o valor crítico** (`exame-salvar-critico.html`; ação principal "Salvar"): [390 claro](capturas/evolucao/exame-salvar-critico-390-claro.png) · [escuro](capturas/evolucao/exame-salvar-critico-390-escuro.png) · [820 claro](capturas/evolucao/exame-salvar-critico-820-claro.png) · [escuro](capturas/evolucao/exame-salvar-critico-820-escuro.png)
- **A mensagem fixa 9.2: procure um médico agora** (`exames-critico.html`; ação principal "Ligar para o 192"): [390 claro](capturas/evolucao/exames-critico-390-claro.png) · [escuro](capturas/evolucao/exames-critico-390-escuro.png) · [820 claro](capturas/evolucao/exames-critico-820-claro.png) · [escuro](capturas/evolucao/exames-critico-820-escuro.png)
- **Fora da faixa, mas não crítico** (`marcador-fora.html`; sem ação principal (leitura)): [390 claro](capturas/evolucao/marcador-fora-390-claro.png) · [escuro](capturas/evolucao/marcador-fora-390-escuro.png) · [820 claro](capturas/evolucao/marcador-fora-820-claro.png) · [escuro](capturas/evolucao/marcador-fora-820-escuro.png)
- **A Evolução com o alerta: metas e progressão pausadas** (`index-alerta.html`; ação principal "Ligar para o 192"): [390 claro](capturas/evolucao/index-alerta-390-claro.png) · [escuro](capturas/evolucao/index-alerta-390-escuro.png) · [820 claro](capturas/evolucao/index-alerta-820-claro.png) · [escuro](capturas/evolucao/index-alerta-820-escuro.png)

### E8. Retorno do mês e E9. Testes

- **O começo e o fim do mês, o que foi difícil e a proposta** (`retorno.html`; ação principal "Aplicar"): [390 claro](capturas/evolucao/retorno-390-claro.png) · [escuro](capturas/evolucao/retorno-390-escuro.png) · [820 claro](capturas/evolucao/retorno-820-claro.png) · [escuro](capturas/evolucao/retorno-820-escuro.png)
- **Sem proposta: "Baixar para o profissional"** (`retorno-sem-proposta.html`; ação principal "Baixar para o profissional"): [390 claro](capturas/evolucao/retorno-sem-proposta-390-claro.png) · [escuro](capturas/evolucao/retorno-sem-proposta-390-escuro.png) · [820 claro](capturas/evolucao/retorno-sem-proposta-820-claro.png) · [escuro](capturas/evolucao/retorno-sem-proposta-820-escuro.png)
- **Levar ao profissional: você escolhe o que entra** (`retorno-levar.html`; ação principal "Baixar"): [390 claro](capturas/evolucao/retorno-levar-390-claro.png) · [escuro](capturas/evolucao/retorno-levar-390-escuro.png) · [820 claro](capturas/evolucao/retorno-levar-820-claro.png) · [escuro](capturas/evolucao/retorno-levar-820-escuro.png)
- **Os testes repetidos e o teste de campo** (`testes.html`; ação principal "Fazer um teste"): [390 claro](capturas/evolucao/testes-390-claro.png) · [escuro](capturas/evolucao/testes-390-escuro.png) · [820 claro](capturas/evolucao/testes-820-claro.png) · [escuro](capturas/evolucao/testes-820-escuro.png)
- **Fazer um teste** (`teste-escolher.html`; sem ação principal (leitura)): [390 claro](capturas/evolucao/teste-escolher-390-claro.png) · [escuro](capturas/evolucao/teste-escolher-390-escuro.png) · [820 claro](capturas/evolucao/teste-escolher-820-claro.png) · [escuro](capturas/evolucao/teste-escolher-820-escuro.png)
- **Flexões em 1 minuto** (`teste-flexoes.html`; ação principal "Salvar"): [390 claro](capturas/evolucao/teste-flexoes-390-claro.png) · [escuro](capturas/evolucao/teste-flexoes-390-escuro.png) · [820 claro](capturas/evolucao/teste-flexoes-820-claro.png) · [escuro](capturas/evolucao/teste-flexoes-820-escuro.png)

### De 14 a 17 e quem não vê calorias

- **A Evolução do Lucas: sem peso, sem gordura, sem medidas** (`index-adolescente.html`; ação principal "Ver os resumos"): [390 claro](capturas/evolucao/index-adolescente-390-claro.png) · [escuro](capturas/evolucao/index-adolescente-390-escuro.png) · [820 claro](capturas/evolucao/index-adolescente-820-claro.png) · [escuro](capturas/evolucao/index-adolescente-820-escuro.png)
- **Só a altura, a cada 3 meses** (`medidas-adolescente.html`; sem ação principal (leitura)): [390 claro](capturas/evolucao/medidas-adolescente-390-claro.png) · [escuro](capturas/evolucao/medidas-adolescente-390-escuro.png) · [820 claro](capturas/evolucao/medidas-adolescente-820-claro.png) · [escuro](capturas/evolucao/medidas-adolescente-820-escuro.png)
- **O exame enviado pelo responsável** (`exames-adolescente.html`; sem ação principal (leitura)): [390 claro](capturas/evolucao/exames-adolescente-390-claro.png) · [escuro](capturas/evolucao/exames-adolescente-390-escuro.png) · [820 claro](capturas/evolucao/exames-adolescente-820-claro.png) · [escuro](capturas/evolucao/exames-adolescente-820-escuro.png)
- **O marcador com o pediatra ou o hebiatra, sem o diário ao lado** (`marcador-adolescente.html`; sem ação principal (leitura)): [390 claro](capturas/evolucao/marcador-adolescente-390-claro.png) · [escuro](capturas/evolucao/marcador-adolescente-390-escuro.png) · [820 claro](capturas/evolucao/marcador-adolescente-820-claro.png) · [escuro](capturas/evolucao/marcador-adolescente-820-escuro.png)
- **A corrida do Lucas** (`corrida-adolescente.html`; sem ação principal (leitura)): [390 claro](capturas/evolucao/corrida-adolescente-390-claro.png) · [escuro](capturas/evolucao/corrida-adolescente-390-escuro.png) · [820 claro](capturas/evolucao/corrida-adolescente-820-claro.png) · [escuro](capturas/evolucao/corrida-adolescente-820-escuro.png)
- **O retorno do mês sem peso nem corpo** (`retorno-adolescente.html`; ação principal "Baixar para o profissional"): [390 claro](capturas/evolucao/retorno-adolescente-390-claro.png) · [escuro](capturas/evolucao/retorno-adolescente-390-escuro.png) · [820 claro](capturas/evolucao/retorno-adolescente-820-claro.png) · [escuro](capturas/evolucao/retorno-adolescente-820-escuro.png)
- **Adulto que não vê calorias: o resumo sem calorias** (`index-sem-calorias.html`; ação principal "Registrar peso"): [390 claro](capturas/evolucao/index-sem-calorias-390-claro.png) · [escuro](capturas/evolucao/index-sem-calorias-390-escuro.png) · [820 claro](capturas/evolucao/index-sem-calorias-820-claro.png) · [escuro](capturas/evolucao/index-sem-calorias-820-escuro.png)

### Vazio, carregando e erro

- **A primeira semana** (`index-vazio.html`; ação principal "Registrar peso"): [390 claro](capturas/evolucao/index-vazio-390-claro.png) · [escuro](capturas/evolucao/index-vazio-390-escuro.png) · [820 claro](capturas/evolucao/index-vazio-820-claro.png) · [escuro](capturas/evolucao/index-vazio-820-escuro.png)
- **Nenhuma medida** (`medidas-vazio.html`; ação principal "Registrar medidas"): [390 claro](capturas/evolucao/medidas-vazio-390-claro.png) · [escuro](capturas/evolucao/medidas-vazio-390-escuro.png) · [820 claro](capturas/evolucao/medidas-vazio-820-claro.png) · [escuro](capturas/evolucao/medidas-vazio-820-escuro.png)
- **Nenhum exame** (`exames-vazio.html`; ação principal "Enviar exame"): [390 claro](capturas/evolucao/exames-vazio-390-claro.png) · [escuro](capturas/evolucao/exames-vazio-390-escuro.png) · [820 claro](capturas/evolucao/exames-vazio-820-claro.png) · [escuro](capturas/evolucao/exames-vazio-820-escuro.png)
- **O primeiro resumo chega no domingo** (`resumos-vazio.html`; sem ação principal (leitura)): [390 claro](capturas/evolucao/resumos-vazio-390-claro.png) · [escuro](capturas/evolucao/resumos-vazio-390-escuro.png) · [820 claro](capturas/evolucao/resumos-vazio-820-claro.png) · [escuro](capturas/evolucao/resumos-vazio-820-escuro.png)
- **Carregando** (`index-carregando.html`; ação principal "Registrar peso (desligado)"): [390 claro](capturas/evolucao/index-carregando-390-claro.png) · [escuro](capturas/evolucao/index-carregando-390-escuro.png) · [820 claro](capturas/evolucao/index-carregando-820-claro.png) · [escuro](capturas/evolucao/index-carregando-820-escuro.png)
- **Lendo o laudo** (`exames-carregando.html`; ação principal "Confere (desligado)"): [390 claro](capturas/evolucao/exames-carregando-390-claro.png) · [escuro](capturas/evolucao/exames-carregando-390-escuro.png) · [820 claro](capturas/evolucao/exames-carregando-820-claro.png) · [escuro](capturas/evolucao/exames-carregando-820-escuro.png)
- **Sem internet: o peso fica guardado** (`index-erro.html`; ação principal "Registrar peso"): [390 claro](capturas/evolucao/index-erro-390-claro.png) · [escuro](capturas/evolucao/index-erro-390-escuro.png) · [820 claro](capturas/evolucao/index-erro-820-claro.png) · [escuro](capturas/evolucao/index-erro-820-escuro.png)
- **Não deu para ler o arquivo** (`exames-erro.html`; ação principal "Tentar de novo"): [390 claro](capturas/evolucao/exames-erro-390-claro.png) · [escuro](capturas/evolucao/exames-erro-390-escuro.png) · [820 claro](capturas/evolucao/exames-erro-820-claro.png) · [escuro](capturas/evolucao/exames-erro-820-escuro.png)

## 6. Você e a Área do responsável

Você (V) e as telas de V2 a V14, e a Área do responsável (R a R7) de [arvore.md](../fluxo/arvore.md), em
`prototipo/voce/` e `prototipo/responsavel/`. Etapa 4, seção 6 (21/11/2026). A Ana mostra o caminho comum; o Lucas
(15), a versão de 14 a 17; a mãe dele, a Área do responsável. O convite e a confirmação do vínculo ficaram no Começo
(R1, seção 1), e "Confirmar o vínculo" agora leva à Área do responsável.

**O que Você mostra, nesta ordem** (arvore.md): Corpo; Objetivos; Comida; Treino; Saúde e segurança; O que a Dani sabe;
Avisos; Apps conectados; Aparência; Assinatura; Privacidade e dados; de 14 a 17, Responsável; e, por último, sair da
conta. Cada linha mostra o estado ("Teste: dia 5 de 7", "12 lembranças"). É um índice, sem ação principal.

**As regras de desenho que valem aqui:**
- **O perigoso no fim e separado:** "Apagar tudo", "Desconectar", "Cancelar assinatura", "Excluir conta" e "Encerrar
  o vínculo" ficam no fim, em vermelho de contorno; apagar os dados da Polar e excluir a conta pedem a confirmação
  de nível 2.
- **Cancelar sem insistir:** a tela diz o que acontece (vale até o fim do período pago, 90 dias de dados, devolução nos
  7 dias), tem uma pergunta opcional e nenhuma oferta para ficar (assinatura.md).
- **Pagamento:** o CPF e o cartão vão direto ao Asaas; o Toada não guarda nenhum dos dois.
- **O consentimento do relógio:** o texto de [voz.md](voz.md), 6.10, sem a frase sobre treinar os modelos da Anthropic,
  que espera a conferência da Q-170.
- **Palavras:** a confirmação de um objetivo novo se chama "Confirmar a mudança"; "antes e depois" é bloqueado pelo
  verificador (fala de foto do corpo), e as linhas dizem "Antes:" e "Depois:".
- **De 14 a 17:** sem peso, sem fotos do corpo, sem meta de perder peso; a assinatura mostra só o estado e quem paga;
  o adolescente conecta o relógio sozinho; a Área do responsável não mostra a conversa, a comida, o peso nem a memória.

**Toques, conferidos com arvore.md, jornadas.md e assinatura.md** (contados com Playwright no protótipo):

| O que | Toques | Onde está escrito |
| --- | --- | --- |
| Qualquer tela de Você | 2 | arvore.md (V2 a V14) |
| Mudar o objetivo pelo perfil | 5 | jornada 7 |
| Excluir a conta | 5 | jornada 9 |
| Assinar (do Hoje, no teste ou pausada) | 5, mais o pagamento no Asaas | jornada 11 |
| Cancelar a assinatura | 4 (5 com a pergunta opcional) | assinatura.md |
| Conectar a Polar | 4, mais os toques no site da Polar | jornada 21 |
| Desconectar e apagar os dados | 6 | jornada 24 |
| A mãe assina pelo Lucas | 6 (1 para abrir o e-mail) | jornada 13 |
| Os exames do Lucas (R7) | 2 da área; enviar 2 valores: +6 | arvore.md (R7) |

**Limites do protótipo:** o pagamento (a página do Asaas), o site da Polar e o e-mail do pedido de exclusão ficam fora
do Toada e não foram desenhados. "Retirar" uma permissão mostra o caso das fotos.

### V. Você

- **O índice, com o estado de cada linha** (`voce/index.html`; sem ação principal): [390 claro](capturas/voce/voce-390-claro.png) · [escuro](capturas/voce/voce-390-escuro.png) · [820 claro](capturas/voce/voce-820-claro.png) · [escuro](capturas/voce/voce-820-escuro.png)
- **Corpo** (`voce/corpo.html`; ação principal "Salvar"): [390 claro](capturas/voce/corpo-390-claro.png) · [escuro](capturas/voce/corpo-390-escuro.png) · [820 claro](capturas/voce/corpo-820-claro.png) · [escuro](capturas/voce/corpo-820-escuro.png)
- **Objetivo** (`voce/objetivos.html`; ação principal "Mudar objetivo"): [390 claro](capturas/voce/objetivos-390-claro.png) · [escuro](capturas/voce/objetivos-390-escuro.png) · [820 claro](capturas/voce/objetivos-820-claro.png) · [escuro](capturas/voce/objetivos-820-escuro.png)
- **Mudar objetivo** (`voce/objetivos-escolher.html`; sem ação principal): [390 claro](capturas/voce/objetivos-escolher-390-claro.png) · [escuro](capturas/voce/objetivos-escolher-390-escuro.png) · [820 claro](capturas/voce/objetivos-escolher-820-claro.png) · [escuro](capturas/voce/objetivos-escolher-820-escuro.png)
- **Confirmar a mudança: o antes e o depois das metas e do treino** (`voce/objetivos-confirmar.html`; ação principal "Aplicar"): [390 claro](capturas/voce/objetivos-confirmar-390-claro.png) · [escuro](capturas/voce/objetivos-confirmar-390-escuro.png) · [820 claro](capturas/voce/objetivos-confirmar-820-claro.png) · [escuro](capturas/voce/objetivos-confirmar-820-escuro.png)
- **Preferências de comida** (`voce/comida.html`; ação principal "Salvar"): [390 claro](capturas/voce/comida-390-claro.png) · [escuro](capturas/voce/comida-390-escuro.png) · [820 claro](capturas/voce/comida-820-claro.png) · [escuro](capturas/voce/comida-820-escuro.png)
- **Como você treina** (`voce/treino.html`; ação principal "Salvar"): [390 claro](capturas/voce/treino-390-claro.png) · [escuro](capturas/voce/treino-390-escuro.png) · [820 claro](capturas/voce/treino-820-claro.png) · [escuro](capturas/voce/treino-820-escuro.png)
- **Saúde e segurança** (`voce/saude.html`; ação principal "Salvar"): [390 claro](capturas/voce/saude-390-claro.png) · [escuro](capturas/voce/saude-390-escuro.png) · [820 claro](capturas/voce/saude-820-claro.png) · [escuro](capturas/voce/saude-820-escuro.png)
- **Saúde e segurança com um alerta ("Já tive atendimento")** (`voce/saude-alerta.html`; ação principal "Salvar"): [390 claro](capturas/voce/saude-alerta-390-claro.png) · [escuro](capturas/voce/saude-alerta-390-escuro.png) · [820 claro](capturas/voce/saude-alerta-820-claro.png) · [escuro](capturas/voce/saude-alerta-820-escuro.png)

### V7. O que a Dani sabe, V8. Avisos e V14. Aparência

- **As lembranças, com a data e de onde vieram; "Apagar" em cada uma; "Apagar tudo" no fim** (`voce/dani-sabe.html`; sem ação principal): [390 claro](capturas/voce/dani-sabe-390-claro.png) · [escuro](capturas/voce/dani-sabe-390-escuro.png) · [820 claro](capturas/voce/dani-sabe-820-claro.png) · [escuro](capturas/voce/dani-sabe-820-escuro.png)
- **Lembrança apagada, com "Desfazer"** (`voce/dani-sabe-apagado.html`; sem ação principal): [390 claro](capturas/voce/dani-sabe-apagado-390-claro.png) · [escuro](capturas/voce/dani-sabe-apagado-390-escuro.png) · [820 claro](capturas/voce/dani-sabe-apagado-820-claro.png) · [escuro](capturas/voce/dani-sabe-apagado-820-escuro.png)
- **Avisos: canal, quantos por dia, silêncio e quais** (`voce/avisos.html`; ação principal "Salvar"): [390 claro](capturas/voce/avisos-390-claro.png) · [escuro](capturas/voce/avisos-390-escuro.png) · [820 claro](capturas/voce/avisos-820-claro.png) · [escuro](capturas/voce/avisos-820-escuro.png)
- **Avisos desligados no iPhone** (`voce/avisos-negados.html`; ação principal "Receber por e-mail"): [390 claro](capturas/voce/avisos-negados-390-claro.png) · [escuro](capturas/voce/avisos-negados-390-escuro.png) · [820 claro](capturas/voce/avisos-negados-820-claro.png) · [escuro](capturas/voce/avisos-negados-820-escuro.png)
- **Aparência: o tema salva ao escolher** (`voce/aparencia.html`; sem ação principal): [390 claro](capturas/voce/aparencia-390-claro.png) · [escuro](capturas/voce/aparencia-390-escuro.png) · [820 claro](capturas/voce/aparencia-820-claro.png) · [escuro](capturas/voce/aparencia-820-escuro.png)


**As telas reais de V7 (`app/voce/dani-sabe.html` no `toada`, sobre o workflow 11; servidor simulado, dados inventados;
capturas de 09/12/2026; DEC-217):** a `memoria` ainda não existe no servidor (DEC-198), então a tela mostra o vazio e,
no fim e separado, "Apagar a conversa", com a confirmação de nível 2 no próprio lugar, como em "Apagar o histórico de
peso" (V6). Os textos do vazio, da confirmação e do feito são provisórios (Q-301).

- **Você, com "O que a Dani sabe" em "A Dani e o aparelho"** (`voce/index.html`; sem ação principal): [390 claro](capturas/app/voce/voce-normal-390-claro.png) · [escuro](capturas/app/voce/voce-normal-390-escuro.png) · [820 claro](capturas/app/voce/voce-normal-820-claro.png) · [escuro](capturas/app/voce/voce-normal-820-escuro.png)
- **O que a Dani sabe: nada guardado; "Apagar a conversa" no fim** (`voce/dani-sabe.html`; sem ação principal): [390 claro](capturas/app/voce/dani-sabe-390-claro.png) · [escuro](capturas/app/voce/dani-sabe-390-escuro.png) · [820 claro](capturas/app/voce/dani-sabe-820-claro.png) · [escuro](capturas/app/voce/dani-sabe-820-escuro.png)
- **O mesmo de 14 a 17** (`voce/dani-sabe.html`; sem ação principal): [390 claro](capturas/app/voce/dani-sabe-adolescente-390-claro.png) · [escuro](capturas/app/voce/dani-sabe-adolescente-390-escuro.png) · [820 claro](capturas/app/voce/dani-sabe-adolescente-820-claro.png) · [escuro](capturas/app/voce/dani-sabe-adolescente-820-escuro.png)
- **Apagar a conversa? O que sai e o que fica (nível 2)** (`voce/dani-sabe.html`; sem ação principal): [390 claro](capturas/app/voce/dani-sabe-confirmar-390-claro.png) · [escuro](capturas/app/voce/dani-sabe-confirmar-390-escuro.png) · [820 claro](capturas/app/voce/dani-sabe-confirmar-820-claro.png) · [escuro](capturas/app/voce/dani-sabe-confirmar-820-escuro.png)
- **Conversa apagada** (`voce/dani-sabe.html`; sem ação principal): [390 claro](capturas/app/voce/dani-sabe-apagada-390-claro.png) · [escuro](capturas/app/voce/dani-sabe-apagada-390-escuro.png) · [820 claro](capturas/app/voce/dani-sabe-apagada-820-claro.png) · [escuro](capturas/app/voce/dani-sabe-apagada-820-escuro.png)
- **Não deu para apagar** (`voce/dani-sabe.html`; sem ação principal): [390 claro](capturas/app/voce/dani-sabe-erro-390-claro.png) · [escuro](capturas/app/voce/dani-sabe-erro-390-escuro.png) · [820 claro](capturas/app/voce/dani-sabe-erro-820-claro.png) · [escuro](capturas/app/voce/dani-sabe-erro-820-escuro.png)

### V9. Apps conectados (DEC-075, DEC-083 a DEC-086)

- **A Polar (a Zepp saiu, DEC-203; as capturas são de antes, com a linha da Zepp)** (`voce/apps.html`; ação principal "Conectar a Polar"): [390 claro](capturas/voce/apps-390-claro.png) · [escuro](capturas/voce/apps-390-escuro.png) · [820 claro](capturas/voce/apps-820-claro.png) · [escuro](capturas/voce/apps-820-escuro.png)
- **O consentimento: todos os dados, para quê, a fonte e a Anthropic (DEC-186); "Autorizo e conectar a Polar"** (`voce/apps-conectar.html`; ação principal "Autorizo e conectar a Polar"): [390 claro](capturas/voce/apps-conectar-390-claro.png) · [escuro](capturas/voce/apps-conectar-390-escuro.png) · [820 claro](capturas/voce/apps-conectar-820-claro.png) · [escuro](capturas/voce/apps-conectar-820-escuro.png)
- **Polar conectada** (`voce/apps-conectada.html`; sem ação principal desde a DEC-203, que tirou o "Conectar a Zepp"; as capturas são de antes): [390 claro](capturas/voce/apps-conectada-390-claro.png) · [escuro](capturas/voce/apps-conectada-390-escuro.png) · [820 claro](capturas/voce/apps-conectada-820-claro.png) · [escuro](capturas/voce/apps-conectada-820-escuro.png)
- **A Polar conectada: o que chega; "Desconectar" no fim** (`voce/apps-polar.html`; sem ação principal): [390 claro](capturas/voce/apps-polar-390-claro.png) · [escuro](capturas/voce/apps-polar-390-escuro.png) · [820 claro](capturas/voce/apps-polar-820-claro.png) · [escuro](capturas/voce/apps-polar-820-escuro.png)
- **Desconectar: manter ou apagar os dados** (`voce/apps-desconectar.html`; sem ação principal): [390 claro](capturas/voce/apps-desconectar-390-claro.png) · [escuro](capturas/voce/apps-desconectar-390-escuro.png) · [820 claro](capturas/voce/apps-desconectar-820-claro.png) · [escuro](capturas/voce/apps-desconectar-820-escuro.png)
- **Apagar os dados da Polar (nível 2)** (`voce/apps-apagar.html`; sem ação principal): [390 claro](capturas/voce/apps-apagar-390-claro.png) · [escuro](capturas/voce/apps-apagar-390-escuro.png) · [820 claro](capturas/voce/apps-apagar-820-claro.png) · [escuro](capturas/voce/apps-apagar-820-escuro.png)
- **A conexão venceu** (`voce/apps-venceu.html`; ação principal "Conectar de novo"): [390 claro](capturas/voce/apps-venceu-390-claro.png) · [escuro](capturas/voce/apps-venceu-390-escuro.png) · [820 claro](capturas/voce/apps-venceu-820-claro.png) · [escuro](capturas/voce/apps-venceu-820-escuro.png)
- **Não deu para conectar** (`voce/apps-erro.html`; ação principal "Tentar de novo"): [390 claro](capturas/voce/apps-erro-390-claro.png) · [escuro](capturas/voce/apps-erro-390-escuro.png) · [820 claro](capturas/voce/apps-erro-820-claro.png) · [escuro](capturas/voce/apps-erro-820-escuro.png)
- **O consentimento da Zepp (saiu, DEC-203; fica como registro, com o aviso "A Zepp não entra" e sem ação principal; as capturas são de antes)** (`voce/apps-zepp.html`): [390 claro](capturas/voce/apps-zepp-390-claro.png) · [escuro](capturas/voce/apps-zepp-390-escuro.png) · [820 claro](capturas/voce/apps-zepp-820-claro.png) · [escuro](capturas/voce/apps-zepp-820-escuro.png)

### V13. Assinatura (saiu, DEC-150; fica como registro)

- **No teste: os dois planos** (`voce/assinatura.html`; ação principal "Assinar"): [390 claro](capturas/voce/assinatura-390-claro.png) · [escuro](capturas/voce/assinatura-390-escuro.png) · [820 claro](capturas/voce/assinatura-820-claro.png) · [escuro](capturas/voce/assinatura-820-escuro.png)
- **O plano: R$ 19,90 por mês ou R$ 149,90 por ano** (`voce/assinatura-plano.html`; sem ação principal): [390 claro](capturas/voce/assinatura-plano-390-claro.png) · [escuro](capturas/voce/assinatura-plano-390-escuro.png) · [820 claro](capturas/voce/assinatura-plano-820-claro.png) · [escuro](capturas/voce/assinatura-plano-820-escuro.png)
- **Pix (Pix Automático) ou cartão, pelo Asaas** (`voce/assinatura-forma.html`; sem ação principal): [390 claro](capturas/voce/assinatura-forma-390-claro.png) · [escuro](capturas/voce/assinatura-forma-390-escuro.png) · [820 claro](capturas/voce/assinatura-forma-820-claro.png) · [escuro](capturas/voce/assinatura-forma-820-escuro.png)
- **Nome e CPF, que vai direto ao Asaas** (`voce/assinatura-dados.html`; ação principal "Ir para o pagamento"): [390 claro](capturas/voce/assinatura-dados-390-claro.png) · [escuro](capturas/voce/assinatura-dados-390-escuro.png) · [820 claro](capturas/voce/assinatura-dados-820-claro.png) · [escuro](capturas/voce/assinatura-dados-820-escuro.png)
- **Ativa, mensal: o próximo pagamento e os recibos** (`voce/assinatura-ativa.html`; ação principal "Trocar de plano"): [390 claro](capturas/voce/assinatura-ativa-390-claro.png) · [escuro](capturas/voce/assinatura-ativa-390-escuro.png) · [820 claro](capturas/voce/assinatura-ativa-820-claro.png) · [escuro](capturas/voce/assinatura-ativa-820-escuro.png)
- **Ativa, anual** (`voce/assinatura-anual.html`; ação principal "Trocar de plano"): [390 claro](capturas/voce/assinatura-anual-390-claro.png) · [escuro](capturas/voce/assinatura-anual-390-escuro.png) · [820 claro](capturas/voce/assinatura-anual-820-claro.png) · [escuro](capturas/voce/assinatura-anual-820-escuro.png)
- **Pagamento pendente: 7 dias funcionando** (`voce/assinatura-atrasada.html`; ação principal "Pagar agora"): [390 claro](capturas/voce/assinatura-atrasada-390-claro.png) · [escuro](capturas/voce/assinatura-atrasada-390-escuro.png) · [820 claro](capturas/voce/assinatura-atrasada-820-claro.png) · [escuro](capturas/voce/assinatura-atrasada-820-escuro.png)
- **Pausada: ver, baixar e excluir; 90 dias** (`voce/assinatura-pausada.html`; ação principal "Assinar"): [390 claro](capturas/voce/assinatura-pausada-390-claro.png) · [escuro](capturas/voce/assinatura-pausada-390-escuro.png) · [820 claro](capturas/voce/assinatura-pausada-820-claro.png) · [escuro](capturas/voce/assinatura-pausada-820-escuro.png)
- **Cancelar sem insistir: o que acontece e a pergunta opcional** (`voce/assinatura-cancelar.html`; sem ação principal): [390 claro](capturas/voce/assinatura-cancelar-390-claro.png) · [escuro](capturas/voce/assinatura-cancelar-390-escuro.png) · [820 claro](capturas/voce/assinatura-cancelar-820-claro.png) · [escuro](capturas/voce/assinatura-cancelar-820-escuro.png)
- **Cancelada: vale até o fim do período pago** (`voce/assinatura-cancelada.html`; ação principal "Voltar a assinar"): [390 claro](capturas/voce/assinatura-cancelada-390-claro.png) · [escuro](capturas/voce/assinatura-cancelada-390-escuro.png) · [820 claro](capturas/voce/assinatura-cancelada-820-claro.png) · [escuro](capturas/voce/assinatura-cancelada-820-escuro.png)

### V10. Privacidade e dados e V11. Excluir conta

- **As permissões, o que fica guardado e onde; "Baixar meus dados"; "Excluir conta" no fim** (`voce/privacidade.html`; ação principal "Baixar meus dados"): [390 claro](capturas/voce/privacidade-390-claro.png) · [escuro](capturas/voce/privacidade-390-escuro.png) · [820 claro](capturas/voce/privacidade-820-claro.png) · [escuro](capturas/voce/privacidade-820-escuro.png)
- **Retirar uma permissão** (`voce/privacidade-retirar.html`; ação principal "Retirar a permissão"): [390 claro](capturas/voce/privacidade-retirar-390-claro.png) · [escuro](capturas/voce/privacidade-retirar-390-escuro.png) · [820 claro](capturas/voce/privacidade-retirar-820-claro.png) · [escuro](capturas/voce/privacidade-retirar-820-escuro.png)
- **Juntando os dados (carregando)** (`voce/privacidade-baixando.html`; ação principal "Baixar meus dados (desligado)"): [390 claro](capturas/voce/privacidade-baixando-390-claro.png) · [escuro](capturas/voce/privacidade-baixando-390-escuro.png) · [820 claro](capturas/voce/privacidade-baixando-820-claro.png) · [escuro](capturas/voce/privacidade-baixando-820-escuro.png)
- **Excluir conta: o que é apagado e os 7 dias para desfazer; escrever EXCLUIR** (`voce/excluir.html`; ação principal "Excluir conta e dados (desligado)"): [390 claro](capturas/voce/excluir-390-claro.png) · [escuro](capturas/voce/excluir-390-escuro.png) · [820 claro](capturas/voce/excluir-820-claro.png) · [escuro](capturas/voce/excluir-820-escuro.png)
- **Pedido recebido** (`voce/excluir-pedido.html`; sem ação principal): [390 claro](capturas/voce/excluir-pedido-390-claro.png) · [escuro](capturas/voce/excluir-pedido-390-escuro.png) · [820 claro](capturas/voce/excluir-pedido-820-claro.png) · [escuro](capturas/voce/excluir-pedido-820-escuro.png)

### De 14 a 17 (V12. Responsável)

- **Você do Lucas, com a linha Responsável** (`voce/index-adolescente.html`; sem ação principal): [390 claro](capturas/voce/index-adolescente-390-claro.png) · [escuro](capturas/voce/index-adolescente-390-escuro.png) · [820 claro](capturas/voce/index-adolescente-820-claro.png) · [escuro](capturas/voce/index-adolescente-820-escuro.png)
- **Corpo: só a altura** (`voce/corpo-adolescente.html`; ação principal "Salvar"): [390 claro](capturas/voce/corpo-adolescente-390-claro.png) · [escuro](capturas/voce/corpo-adolescente-390-escuro.png) · [820 claro](capturas/voce/corpo-adolescente-820-claro.png) · [escuro](capturas/voce/corpo-adolescente-820-escuro.png)
- **Objetivo: sem perder peso nem déficit** (`voce/objetivos-adolescente.html`; ação principal "Mudar objetivo"): [390 claro](capturas/voce/objetivos-adolescente-390-claro.png) · [escuro](capturas/voce/objetivos-adolescente-390-escuro.png) · [820 claro](capturas/voce/objetivos-adolescente-820-claro.png) · [escuro](capturas/voce/objetivos-adolescente-820-escuro.png)
- **Apps conectados: conecta sozinho (DEC-083)** (`voce/apps-adolescente.html`; ação principal "Conectar a Polar"): [390 claro](capturas/voce/apps-adolescente-390-claro.png) · [escuro](capturas/voce/apps-adolescente-390-escuro.png) · [820 claro](capturas/voce/apps-adolescente-820-claro.png) · [escuro](capturas/voce/apps-adolescente-820-escuro.png)
- **O consentimento de 14 a 17, sem calorias nem peso** (`voce/apps-conectar-adolescente.html`; ação principal "Autorizo e conectar a Polar"): [390 claro](capturas/voce/apps-conectar-adolescente-390-claro.png) · [escuro](capturas/voce/apps-conectar-adolescente-390-escuro.png) · [820 claro](capturas/voce/apps-conectar-adolescente-820-claro.png) · [escuro](capturas/voce/apps-conectar-adolescente-820-escuro.png)
- **Assinatura: paga pela responsável; "Avisar o responsável"** (`voce/assinatura-adolescente.html`; ação principal "Avisar o responsável"): [390 claro](capturas/voce/assinatura-adolescente-390-claro.png) · [escuro](capturas/voce/assinatura-adolescente-390-escuro.png) · [820 claro](capturas/voce/assinatura-adolescente-820-claro.png) · [escuro](capturas/voce/assinatura-adolescente-820-escuro.png)
- **Responsável: o que ela vê (o vínculo, os avisos de segurança e os exames) e o que não vê, sem o "Compartilhar com o responsável"** (DEC-200, DEC-206; `voce/responsavel.html`; sem ação principal): [390 claro](capturas/voce/responsavel-390-claro.png) · [escuro](capturas/voce/responsavel-390-escuro.png) · [820 claro](capturas/voce/responsavel-820-claro.png) · [escuro](capturas/voce/responsavel-820-escuro.png)
- **Esperando a confirmação: "Reenviar convite", sem o "Compartilhar com o responsável"** (DEC-200, DEC-206; `voce/responsavel-aguardando.html`; ação principal "Reenviar convite"): [390 claro](capturas/voce/responsavel-aguardando-390-claro.png) · [escuro](capturas/voce/responsavel-aguardando-390-escuro.png) · [820 claro](capturas/voce/responsavel-aguardando-820-claro.png) · [escuro](capturas/voce/responsavel-aguardando-820-escuro.png)
- **App real, vínculo confirmado, com "Trocar e-mail"** (DEC-213; `app/voce/responsavel.html`; ação principal nenhuma): [390 claro](capturas/app/voce/responsavel-confirmado-390-claro.png) · [escuro](capturas/app/voce/responsavel-confirmado-390-escuro.png) · [820 claro](capturas/app/voce/responsavel-confirmado-820-claro.png) · [escuro](capturas/app/voce/responsavel-confirmado-820-escuro.png)
- **App real, a troca esperando: o e-mail novo e "O seu responsável continua o mesmo"** (DEC-213; `app/voce/responsavel.html`; ação principal "Reenviar convite"): [390 claro](capturas/app/voce/responsavel-troca-390-claro.png) · [escuro](capturas/app/voce/responsavel-troca-390-escuro.png) · [820 claro](capturas/app/voce/responsavel-troca-820-claro.png) · [escuro](capturas/app/voce/responsavel-troca-820-escuro.png)
- **App real, "Trocar e-mail" depois do vínculo confirmado** (DEC-213; `app/voce/trocar-responsavel.html`; ação principal "Mandar convite"): [390 claro](capturas/app/voce/trocar-390-claro.png) · [escuro](capturas/app/voce/trocar-390-escuro.png) · [820 claro](capturas/app/voce/trocar-820-claro.png) · [escuro](capturas/app/voce/trocar-820-escuro.png)
- **App real, "Trocar e-mail" antes do vínculo confirmado** (DEC-213; `app/voce/trocar-responsavel.html`; ação principal "Mandar convite"): [390 claro](capturas/app/voce/trocar-convidado-390-claro.png) · [escuro](capturas/app/voce/trocar-convidado-390-escuro.png) · [820 claro](capturas/app/voce/trocar-convidado-820-claro.png) · [escuro](capturas/app/voce/trocar-convidado-820-escuro.png)
- **App real, o e-mail do responsável de agora, recusado** (DEC-213; `app/voce/trocar-responsavel.html`; ação principal "Mandar convite"): [390 claro](capturas/app/voce/trocar-erro-390-claro.png) · [escuro](capturas/app/voce/trocar-erro-390-escuro.png) · [820 claro](capturas/app/voce/trocar-erro-820-claro.png) · [escuro](capturas/app/voce/trocar-erro-820-escuro.png)

### Vazio, carregando e erro

- **Nada guardado** (`voce/dani-sabe-vazio.html`; sem ação principal): [390 claro](capturas/voce/dani-sabe-vazio-390-claro.png) · [escuro](capturas/voce/dani-sabe-vazio-390-escuro.png) · [820 claro](capturas/voce/dani-sabe-vazio-820-claro.png) · [escuro](capturas/voce/dani-sabe-vazio-820-escuro.png)
- **Carregando** (`voce/index-carregando.html`; sem ação principal): [390 claro](capturas/voce/index-carregando-390-claro.png) · [escuro](capturas/voce/index-carregando-390-escuro.png) · [820 claro](capturas/voce/index-carregando-820-claro.png) · [escuro](capturas/voce/index-carregando-820-escuro.png)
- **Sem internet: os ajustes sobem depois** (`voce/index-erro.html`; ação principal "Tentar de novo"): [390 claro](capturas/voce/index-erro-390-claro.png) · [escuro](capturas/voce/index-erro-390-escuro.png) · [820 claro](capturas/voce/index-erro-820-claro.png) · [escuro](capturas/voce/index-erro-820-escuro.png)

### R. Área do responsável (a mãe do Lucas)

- **A área: o adolescente vinculado** (`responsavel/index.html`; ação principal "Ver o Lucas"): [390 claro](capturas/responsavel/responsavel-390-claro.png) · [escuro](capturas/responsavel/responsavel-390-escuro.png) · [820 claro](capturas/responsavel/responsavel-820-claro.png) · [escuro](capturas/responsavel/responsavel-820-escuro.png)
- **Lucas: a conta, o que ela ajusta e o que ela não vê** (`responsavel/lucas.html`; sem ação principal): [390 claro](capturas/responsavel/lucas-390-claro.png) · [escuro](capturas/responsavel/lucas-390-escuro.png) · [820 claro](capturas/responsavel/lucas-820-claro.png) · [escuro](capturas/responsavel/lucas-820-escuro.png)
- **Permissões e limites: só pode deixar mais protegido** (`responsavel/permissoes.html`; ação principal "Salvar"): [390 claro](capturas/responsavel/permissoes-390-claro.png) · [escuro](capturas/responsavel/permissoes-390-escuro.png) · [820 claro](capturas/responsavel/permissoes-820-claro.png) · [escuro](capturas/responsavel/permissoes-820-escuro.png)
- **Avisos e tempo de uso** (`responsavel/avisos.html`; ação principal "Salvar"): [390 claro](capturas/responsavel/avisos-390-claro.png) · [escuro](capturas/responsavel/avisos-390-escuro.png) · [820 claro](capturas/responsavel/avisos-820-claro.png) · [escuro](capturas/responsavel/avisos-820-escuro.png)
- **Encerrar o vínculo ou excluir a conta** (`responsavel/encerrar.html`; ação principal "Encerrar o vínculo"): [390 claro](capturas/responsavel/encerrar-390-claro.png) · [escuro](capturas/responsavel/encerrar-390-escuro.png) · [820 claro](capturas/responsavel/encerrar-820-claro.png) · [escuro](capturas/responsavel/encerrar-820-escuro.png)

### R6. Assinatura do Lucas (saiu, DEC-150; fica como registro)

- **O teste acaba em 2 dias: "Assinar"** (`responsavel/assinatura.html`; ação principal "Assinar"): [390 claro](capturas/responsavel/assinatura-390-claro.png) · [escuro](capturas/responsavel/assinatura-390-escuro.png) · [820 claro](capturas/responsavel/assinatura-820-claro.png) · [escuro](capturas/responsavel/assinatura-820-escuro.png)
- **O plano** (`responsavel/assinatura-plano.html`; sem ação principal): [390 claro](capturas/responsavel/assinatura-plano-390-claro.png) · [escuro](capturas/responsavel/assinatura-plano-390-escuro.png) · [820 claro](capturas/responsavel/assinatura-plano-820-claro.png) · [escuro](capturas/responsavel/assinatura-plano-820-escuro.png)
- **A forma** (`responsavel/assinatura-forma.html`; sem ação principal): [390 claro](capturas/responsavel/assinatura-forma-390-claro.png) · [escuro](capturas/responsavel/assinatura-forma-390-escuro.png) · [820 claro](capturas/responsavel/assinatura-forma-820-claro.png) · [escuro](capturas/responsavel/assinatura-forma-820-escuro.png)
- **O nome e o CPF dela** (`responsavel/assinatura-dados.html`; ação principal "Ir para o pagamento"): [390 claro](capturas/responsavel/assinatura-dados-390-claro.png) · [escuro](capturas/responsavel/assinatura-dados-390-escuro.png) · [820 claro](capturas/responsavel/assinatura-dados-820-claro.png) · [escuro](capturas/responsavel/assinatura-dados-820-escuro.png)
- **Paga por ela** (`responsavel/assinatura-ativa.html`; ação principal "Trocar de plano"): [390 claro](capturas/responsavel/assinatura-ativa-390-claro.png) · [escuro](capturas/responsavel/assinatura-ativa-390-escuro.png) · [820 claro](capturas/responsavel/assinatura-ativa-820-claro.png) · [escuro](capturas/responsavel/assinatura-ativa-820-escuro.png)
- **O pagamento não passou** (`responsavel/assinatura-atrasada.html`; ação principal "Pagar agora"): [390 claro](capturas/responsavel/assinatura-atrasada-390-claro.png) · [escuro](capturas/responsavel/assinatura-atrasada-390-escuro.png) · [820 claro](capturas/responsavel/assinatura-atrasada-820-claro.png) · [escuro](capturas/responsavel/assinatura-atrasada-820-escuro.png)

### R7. Exames do Lucas (DEC-065, DEC-069)

- **Os exames enviados por ela, com a faixa da idade** (`responsavel/exames.html`; ação principal "Enviar exame"): [390 claro](capturas/responsavel/exames-390-claro.png) · [escuro](capturas/responsavel/exames-390-escuro.png) · [820 claro](capturas/responsavel/exames-820-claro.png) · [escuro](capturas/responsavel/exames-820-escuro.png)
- **Enviar exame** (`responsavel/exames-enviar.html`; sem ação principal): [390 claro](capturas/responsavel/exames-enviar-390-claro.png) · [escuro](capturas/responsavel/exames-enviar-390-escuro.png) · [820 claro](capturas/responsavel/exames-enviar-820-claro.png) · [escuro](capturas/responsavel/exames-enviar-820-escuro.png)
- **A data e o laboratório** (`responsavel/exame-conferir.html`; ação principal "Confere"): [390 claro](capturas/responsavel/exame-conferir-390-claro.png) · [escuro](capturas/responsavel/exame-conferir-390-escuro.png) · [820 claro](capturas/responsavel/exame-conferir-820-claro.png) · [escuro](capturas/responsavel/exame-conferir-820-escuro.png)
- **Valor 1 de 2** (`responsavel/exame-conferir-1.html`; ação principal "Confere"): [390 claro](capturas/responsavel/exame-conferir-1-390-claro.png) · [escuro](capturas/responsavel/exame-conferir-1-390-escuro.png) · [820 claro](capturas/responsavel/exame-conferir-1-820-claro.png) · [escuro](capturas/responsavel/exame-conferir-1-820-escuro.png)
- **Valor 2 de 2** (`responsavel/exame-conferir-2.html`; ação principal "Confere"): [390 claro](capturas/responsavel/exame-conferir-2-390-claro.png) · [escuro](capturas/responsavel/exame-conferir-2-390-escuro.png) · [820 claro](capturas/responsavel/exame-conferir-2-820-claro.png) · [escuro](capturas/responsavel/exame-conferir-2-820-escuro.png)
- **Exame conferido** (`responsavel/exame-salvar.html`; ação principal "Salvar"): [390 claro](capturas/responsavel/exame-salvar-390-claro.png) · [escuro](capturas/responsavel/exame-salvar-390-escuro.png) · [820 claro](capturas/responsavel/exame-salvar-820-claro.png) · [escuro](capturas/responsavel/exame-salvar-820-escuro.png)
- **Nenhum exame** (`responsavel/exames-vazio.html`; ação principal "Enviar exame"): [390 claro](capturas/responsavel/exames-vazio-390-claro.png) · [escuro](capturas/responsavel/exames-vazio-390-escuro.png) · [820 claro](capturas/responsavel/exames-vazio-820-claro.png) · [escuro](capturas/responsavel/exames-vazio-820-escuro.png)

### Vazio, carregando e erro

- **Carregando** (`responsavel/index-carregando.html`; sem ação principal): [390 claro](capturas/responsavel/index-carregando-390-claro.png) · [escuro](capturas/responsavel/index-carregando-390-escuro.png) · [820 claro](capturas/responsavel/index-carregando-820-claro.png) · [escuro](capturas/responsavel/index-carregando-820-escuro.png)
- **Sem internet** (`responsavel/index-erro.html`; ação principal "Tentar de novo"): [390 claro](capturas/responsavel/index-erro-390-claro.png) · [escuro](capturas/responsavel/index-erro-390-escuro.png) · [820 claro](capturas/responsavel/index-erro-820-claro.png) · [escuro](capturas/responsavel/index-erro-820-escuro.png)

## 7. A área do administrador

A área só do Jean ([administrador.md](../fluxo/administrador.md)), em `prototipo/admin/`. Etapa 4, seção 7 (21/11/2026).
O "hoje" é 19/11/2026, como nas outras seções. Os e-mails, os números e quem aprovou cada protocolo são inventados.

**As regras de desenho que valem aqui:**
- **Sem a barra das seções da pessoa:** a área fica fora da árvore do app (arvore.md). O Hoje do administrador é a
  raiz: tudo está a 1 toque dele, na lista "As áreas", e cada tela volta ao Hoje. O Sistema também fica no cabeçalho.
- **Nenhum dado de saúde:** a ficha mostra só contagens (refeições, água, treinos, pesagens, mensagens); de 14 a 17,
  a faixa e não a data, e sem pesagens. Segurança e Relógios mostram só números, com "menos de 5" abaixo de 5.
- **O servidor que caiu vem primeiro:** a página é estática e mostra "O servidor não respondeu às 13h05" com a última
  resposta guardada no aparelho; "Sem internet" é outra tela (a internet do aparelho, não o servidor).
- **Rotinas:** quando todas rodaram, é uma linha só; a parada há mais de 26 horas vira destaque no topo.
- **Níveis de confirmação:** 0 com "Desfazer" (marcar falha como resolvida); 1 com o recado (reenviar o link, religar
  o webhook); 2 com a janela que diz o que acontece (estender o teste, cancelar, preços, chaves); 3 com o nome digitado:
  o botão fica desligado até o texto bater (`data-igual` no `prototipo.js`), para excluir a conta, publicar um texto
  fixo e ligar ou desligar o Modo profissional.
- **Protocolos só se leem:** aprovar é no GitHub. As Amostras saem só dos cenários de `cenarios.md`, com os números
  deles (cenário 1: meta base 1.429 kcal e 140 g de proteína).

**Toques, conferidos com administrador.md** (contados com Playwright a partir do Hoje do administrador):

| O que | Toques | administrador.md |
| --- | --- | --- |
| Ver se há falha nova | 0 | 0 |
| Ver se o servidor caiu | 0 | 0 |
| Ver se uma rotina parou (mais de 26 horas) | 0 | 0 |
| Abrir uma falha e marcar como resolvida | 2 | 2 |
| Achar uma pessoa e reenviar o link de pagamento | 3 (Pessoas, Buscar, a ação) | 3 |
| Ver o custo de IA do mês | 1 | 1 |
| Publicar uma versão nova de um texto fixo | 5 (Textos fixos, o texto, "Nova versão", digitar o nome, "Publicar") | 5 (DEC-089) |
| Ver em que estado está um protocolo | 1 | 1 |
| Ver as Amostras de um protocolo | 2 | 2 |
| Ligar ou desligar o Modo profissional | 5 (Sistema, Chaves, a chave, digitar o nome, confirmar) | 5 |
| Ver se a Polar está entregando | 0 (o problema está no Hoje); 1 para os números | 0; 1 |
| Religar o webhook da Polar | 3 | 3 |

Digitar o nome conta sempre como toque nas confirmações de nível 3 (DEC-089, a resposta do Jean à Q-174).

**Devolver e pausar (DEC-090, etapa 10):** "Devolver um pagamento" mostra que não há o que devolver fora dos 7 dias
da primeira cobrança (a Ana) e, dentro do prazo (a Paula, com a primeira cobrança em 17/11), pede o e-mail digitado
(nível 3) e deixa a conta pausada; "Pausar o acesso" pede o motivo (nível 2), mostra o aviso na ficha e troca a ação
principal por "Reativar o acesso".

**Limites do protótipo:** o painel do Asaas, o n8n e o Dokploy ficam fora e não foram desenhados.

### Entrada (workflow 75)

- **Entrar: e-mail e senha** (`admin/entrar.html`; ação principal "Continuar"): [390 claro](capturas/admin/entrar-390-claro.png) · [escuro](capturas/admin/entrar-390-escuro.png) · [820 claro](capturas/admin/entrar-820-claro.png) · [escuro](capturas/admin/entrar-820-escuro.png)
- **Senha errada, com as tentativas que faltam** (`admin/entrar-erro.html`; ação principal "Continuar"): [390 claro](capturas/admin/entrar-erro-390-claro.png) · [escuro](capturas/admin/entrar-erro-390-escuro.png) · [820 claro](capturas/admin/entrar-erro-820-claro.png) · [escuro](capturas/admin/entrar-erro-820-escuro.png)
- **Bloqueada por 15 minutos** (`admin/entrar-bloqueado.html`; sem ação principal): [390 claro](capturas/admin/entrar-bloqueado-390-claro.png) · [escuro](capturas/admin/entrar-bloqueado-390-escuro.png) · [820 claro](capturas/admin/entrar-bloqueado-820-claro.png) · [escuro](capturas/admin/entrar-bloqueado-820-escuro.png)
- **O código, com "Lembrar este aparelho"** (`admin/codigo.html`; sem ação principal; "Reenviar código" no fim): [390 claro](capturas/admin/codigo-390-claro.png) · [escuro](capturas/admin/codigo-390-escuro.png) · [820 claro](capturas/admin/codigo-820-claro.png) · [escuro](capturas/admin/codigo-820-escuro.png)
- **Código vencido** (`admin/codigo-erro.html`; ação principal "Reenviar código"): [390 claro](capturas/admin/codigo-erro-390-claro.png) · [escuro](capturas/admin/codigo-erro-390-escuro.png) · [820 claro](capturas/admin/codigo-erro-820-claro.png) · [escuro](capturas/admin/codigo-erro-820-escuro.png)
- **Aparelho lembrado: só a senha** (`admin/entrar-lembrado.html`; ação principal "Entrar"): [390 claro](capturas/admin/entrar-lembrado-390-claro.png) · [escuro](capturas/admin/entrar-lembrado-390-escuro.png) · [820 claro](capturas/admin/entrar-lembrado-820-claro.png) · [escuro](capturas/admin/entrar-lembrado-820-escuro.png)

**As telas reais (PR 13, `app/admin/entrar.html`, sobre o workflow 75; capturas de 06/12/2026):**

- **Entrar: e-mail e senha** (`admin/entrar.html`; ação principal "Continuar"): [390 claro](capturas/app/admin/ae-entrar-390-claro.png) · [escuro](capturas/app/admin/ae-entrar-390-escuro.png) · [820 claro](capturas/app/admin/ae-entrar-820-claro.png) · [escuro](capturas/app/admin/ae-entrar-820-escuro.png)
- **E-mail ou senha errados, com as tentativas que faltam** (`admin/entrar.html`; ação principal "Continuar"): [390 claro](capturas/app/admin/ae-entrar-erro-390-claro.png) · [escuro](capturas/app/admin/ae-entrar-erro-390-escuro.png) · [820 claro](capturas/app/admin/ae-entrar-erro-820-claro.png) · [escuro](capturas/app/admin/ae-entrar-erro-820-escuro.png)
- **Bloqueada, com a hora em que volta** (`admin/entrar.html`; ação principal "Continuar"): [390 claro](capturas/app/admin/ae-bloqueado-390-claro.png) · [escuro](capturas/app/admin/ae-bloqueado-390-escuro.png) · [820 claro](capturas/app/admin/ae-bloqueado-820-claro.png) · [escuro](capturas/app/admin/ae-bloqueado-820-escuro.png)
- **O código, com "Lembrar este aparelho"** (`admin/entrar.html`; sem ação principal; "Reenviar código" no fim): [390 claro](capturas/app/admin/ae-codigo-390-claro.png) · [escuro](capturas/app/admin/ae-codigo-390-escuro.png) · [820 claro](capturas/app/admin/ae-codigo-820-claro.png) · [escuro](capturas/app/admin/ae-codigo-820-escuro.png)
- **Código errado** (`admin/entrar.html`; sem ação principal; "Reenviar código" no fim): [390 claro](capturas/app/admin/ae-codigo-erro-390-claro.png) · [escuro](capturas/app/admin/ae-codigo-erro-390-escuro.png) · [820 claro](capturas/app/admin/ae-codigo-erro-820-claro.png) · [escuro](capturas/app/admin/ae-codigo-erro-820-escuro.png)
- **Aparelho lembrado: só a senha** (`admin/entrar.html`; ação principal "Entrar"): [390 claro](capturas/app/admin/ae-lembrado-390-claro.png) · [escuro](capturas/app/admin/ae-lembrado-390-escuro.png) · [820 claro](capturas/app/admin/ae-lembrado-820-claro.png) · [escuro](capturas/app/admin/ae-lembrado-820-escuro.png)
- **Primeiro acesso ou esqueci a senha** (`admin/entrar.html`; ação principal "Mandar o código"): [390 claro](capturas/app/admin/ae-senha-390-claro.png) · [escuro](capturas/app/admin/ae-senha-390-escuro.png) · [820 claro](capturas/app/admin/ae-senha-820-claro.png) · [escuro](capturas/app/admin/ae-senha-820-escuro.png)
- **O código e a senha nova, com o código errado** (`admin/entrar.html`; ação principal "Criar a senha"): [390 claro](capturas/app/admin/ae-senha-codigo-390-claro.png) · [escuro](capturas/app/admin/ae-senha-codigo-390-escuro.png) · [820 claro](capturas/app/admin/ae-senha-codigo-820-claro.png) · [escuro](capturas/app/admin/ae-senha-codigo-820-escuro.png)
- **O Hoje, a primeira versão: só sair** (`admin/index.html`; ação principal "Sair"): [390 claro](capturas/app/admin/ah-hoje-390-claro.png) · [escuro](capturas/app/admin/ah-hoje-390-escuro.png) · [820 claro](capturas/app/admin/ah-hoje-820-claro.png) · [escuro](capturas/app/admin/ah-hoje-820-escuro.png)

### AH. Hoje do administrador

- **Normal: as rotinas, o que espera, os números, o mês, os alertas, o Modo profissional e as áreas** (`admin/index.html`; ação principal "Abrir a falha do workflow 31"): [390 claro](capturas/admin/index-390-claro.png) · [escuro](capturas/admin/index-390-escuro.png) · [820 claro](capturas/admin/index-820-claro.png) · [escuro](capturas/admin/index-820-escuro.png)
- **O servidor não respondeu, antes de tudo** (`admin/index-servidor.html`; ação principal "Tentar de novo"; o que dá para fazer: o n8n e o Postgres no Dokploy, onde também fica o banco do app, DEC-110; capturas de 01/12/2026): [390 claro](capturas/admin/index-servidor-390-claro.png) · [escuro](capturas/admin/index-servidor-390-escuro.png) · [820 claro](capturas/admin/index-servidor-820-claro.png) · [escuro](capturas/admin/index-servidor-820-escuro.png)
- **Uma rotina parada há mais de 26 horas, em destaque** (`admin/index-rotina.html`; ação principal "Abrir as rotinas"): [390 claro](capturas/admin/index-rotina-390-claro.png) · [escuro](capturas/admin/index-rotina-390-escuro.png) · [820 claro](capturas/admin/index-rotina-820-claro.png) · [escuro](capturas/admin/index-rotina-820-escuro.png)
- **Vazio: nada esperando** (`admin/index-vazio.html`; sem ação principal): [390 claro](capturas/admin/index-vazio-390-claro.png) · [escuro](capturas/admin/index-vazio-390-escuro.png) · [820 claro](capturas/admin/index-vazio-820-claro.png) · [escuro](capturas/admin/index-vazio-820-escuro.png)
- **Carregando** (`admin/index-carregando.html`; sem ação principal): [390 claro](capturas/admin/index-carregando-390-claro.png) · [escuro](capturas/admin/index-carregando-390-escuro.png) · [820 claro](capturas/admin/index-carregando-820-claro.png) · [escuro](capturas/admin/index-carregando-820-escuro.png)
- **Sem internet neste aparelho** (`admin/index-sem-internet.html`; ação principal "Tentar de novo"): [390 claro](capturas/admin/index-sem-internet-390-claro.png) · [escuro](capturas/admin/index-sem-internet-390-escuro.png) · [820 claro](capturas/admin/index-sem-internet-820-claro.png) · [escuro](capturas/admin/index-sem-internet-820-escuro.png)

### AP. Pessoas e AP2. Ficha

Sem pagamento, teste nem assinatura (DEC-150): as ações da ficha são as da DEC-157, as mesmas da tela real (`app/admin/pessoa.html`). As variantes da assinatura (reenviar o link de pagamento, estender o teste, cancelar a assinatura, devolver um pagamento e o filtro das atrasadas) saíram em 06/12/2026, com as capturas.

- **Buscar pelo e-mail, com os filtros (todas, ativas, pausadas, sendo excluídas, de 14 a 17)** (`admin/pessoas.html`; ação principal "Buscar"): [390 claro](capturas/admin/pessoas-390-claro.png) · [escuro](capturas/admin/pessoas-390-escuro.png) · [820 claro](capturas/admin/pessoas-820-claro.png) · [escuro](capturas/admin/pessoas-820-escuro.png)
- **Filtro: pausadas** (`admin/pessoas-pausadas.html`; ação principal "Buscar"): [390 claro](capturas/admin/pessoas-pausadas-390-claro.png) · [escuro](capturas/admin/pessoas-pausadas-390-escuro.png) · [820 claro](capturas/admin/pessoas-pausadas-820-claro.png) · [escuro](capturas/admin/pessoas-pausadas-820-escuro.png)
- **Vazio: busca sem resultado** (`admin/pessoas-vazio.html`; ação principal "Buscar"): [390 claro](capturas/admin/pessoas-vazio-390-claro.png) · [escuro](capturas/admin/pessoas-vazio-390-escuro.png) · [820 claro](capturas/admin/pessoas-vazio-820-claro.png) · [escuro](capturas/admin/pessoas-vazio-820-escuro.png)
- **Ficha: conta, acesso, uso (só contagem) e custo de IA** (`admin/pessoa.html`; ação principal "Mandar os dados ao e-mail"; "Pausar o acesso" e "Mais" à vista): [390 claro](capturas/admin/pessoa-390-claro.png) · [escuro](capturas/admin/pessoa-390-escuro.png) · [820 claro](capturas/admin/pessoa-820-claro.png) · [escuro](capturas/admin/pessoa-820-escuro.png)
- **Ficha de 14 a 17 anos: a faixa, sem pesagens** (`admin/pessoa-adolescente.html`; ação principal "Mandar os dados ao e-mail"): [390 claro](capturas/admin/pessoa-adolescente-390-claro.png) · [escuro](capturas/admin/pessoa-adolescente-390-escuro.png) · [820 claro](capturas/admin/pessoa-adolescente-820-claro.png) · [escuro](capturas/admin/pessoa-adolescente-820-escuro.png)
- **Ficha carregando** (`admin/pessoa-carregando.html`; sem ação principal): [390 claro](capturas/admin/pessoa-carregando-390-claro.png) · [escuro](capturas/admin/pessoa-carregando-390-escuro.png) · [820 claro](capturas/admin/pessoa-carregando-820-claro.png) · [escuro](capturas/admin/pessoa-carregando-820-escuro.png)
- **A conta não existe mais** (`admin/pessoa-nao-encontrada.html`; sem ação principal; "‹ Pessoas"): [390 claro](capturas/admin/pessoa-nao-encontrada-390-claro.png) · [escuro](capturas/admin/pessoa-nao-encontrada-390-escuro.png) · [820 claro](capturas/admin/pessoa-nao-encontrada-820-claro.png) · [escuro](capturas/admin/pessoa-nao-encontrada-820-escuro.png)
- **Dados mandados ao e-mail da pessoa (nível 1)** (`admin/pessoa-dados.html`; ação principal "Mandar os dados ao e-mail"): [390 claro](capturas/admin/pessoa-dados-390-claro.png) · [escuro](capturas/admin/pessoa-dados-390-escuro.png) · [820 claro](capturas/admin/pessoa-dados-820-claro.png) · [escuro](capturas/admin/pessoa-dados-820-escuro.png)
- **Pausar o acesso, com o motivo (nível 2)** (`admin/pessoa-pausar.html`; sem ação principal; "Pausar o acesso" na janela): [390 claro](capturas/admin/pessoa-pausar-390-claro.png) · [escuro](capturas/admin/pessoa-pausar-390-escuro.png) · [820 claro](capturas/admin/pessoa-pausar-820-claro.png) · [escuro](capturas/admin/pessoa-pausar-820-escuro.png)
- **Acesso pausado** (`admin/pessoa-pausada.html`; ação principal "Reativar o acesso"; "Mandar os dados ao e-mail" e "Mais" à vista): [390 claro](capturas/admin/pessoa-pausada-390-claro.png) · [escuro](capturas/admin/pessoa-pausada-390-escuro.png) · [820 claro](capturas/admin/pessoa-pausada-820-claro.png) · [escuro](capturas/admin/pessoa-pausada-820-escuro.png)
- **Reativar o acesso (nível 2)** (`admin/pessoa-reativar.html`; ação principal "Reativar o acesso", na janela): [390 claro](capturas/admin/pessoa-reativar-390-claro.png) · [escuro](capturas/admin/pessoa-reativar-390-escuro.png) · [820 claro](capturas/admin/pessoa-reativar-820-claro.png) · [escuro](capturas/admin/pessoa-reativar-820-escuro.png)
- **Mais ações: só excluir, no fim e separado** (`admin/pessoa-mais.html`; sem ação principal): [390 claro](capturas/admin/pessoa-mais-390-claro.png) · [escuro](capturas/admin/pessoa-mais-390-escuro.png) · [820 claro](capturas/admin/pessoa-mais-820-claro.png) · [escuro](capturas/admin/pessoa-mais-820-escuro.png)
- **Excluir a conta: digitar EXCLUIR (nível 3)** (`admin/pessoa-excluir.html`; sem ação principal; "Excluir a conta" no fim): [390 claro](capturas/admin/pessoa-excluir-390-claro.png) · [escuro](capturas/admin/pessoa-excluir-390-escuro.png) · [820 claro](capturas/admin/pessoa-excluir-820-claro.png) · [escuro](capturas/admin/pessoa-excluir-820-escuro.png)
- **Conta sendo excluída: os 7 dias do "Desfazer"** (`admin/pessoa-excluindo.html`; sem ação principal): [390 claro](capturas/admin/pessoa-excluindo-390-claro.png) · [escuro](capturas/admin/pessoa-excluindo-390-escuro.png) · [820 claro](capturas/admin/pessoa-excluindo-820-claro.png) · [escuro](capturas/admin/pessoa-excluindo-820-escuro.png)

### AA. Assinaturas e AA2. Pagamentos e atrasos (saíram, DEC-150; só como registro)

- **O dinheiro do mês** (`admin/assinaturas.html`; ação principal "Abrir os atrasos"): [390 claro](capturas/admin/assinaturas-390-claro.png) · [escuro](capturas/admin/assinaturas-390-escuro.png) · [820 claro](capturas/admin/assinaturas-820-claro.png) · [escuro](capturas/admin/assinaturas-820-escuro.png)
- **Os atrasos, cada um com "Reenviar o link"** (`admin/atrasos.html`; sem ação principal): [390 claro](capturas/admin/atrasos-390-claro.png) · [escuro](capturas/admin/atrasos-390-escuro.png) · [820 claro](capturas/admin/atrasos-820-claro.png) · [escuro](capturas/admin/atrasos-820-escuro.png)
- **Link reenviado** (`admin/atrasos-reenviado.html`; sem ação principal): [390 claro](capturas/admin/atrasos-reenviado-390-claro.png) · [escuro](capturas/admin/atrasos-reenviado-390-escuro.png) · [820 claro](capturas/admin/atrasos-reenviado-820-claro.png) · [escuro](capturas/admin/atrasos-reenviado-820-escuro.png)
- **Vazio: nenhum atraso** (`admin/atrasos-vazio.html`; sem ação principal): [390 claro](capturas/admin/atrasos-vazio-390-claro.png) · [escuro](capturas/admin/atrasos-vazio-390-escuro.png) · [820 claro](capturas/admin/atrasos-vazio-820-claro.png) · [escuro](capturas/admin/atrasos-vazio-820-escuro.png)

### AI. Custo de IA e AI2. Por pessoa

- **No total: dólar, real, % da receita, por função, por modelo e por semana** (`admin/custo.html`; ação principal "Abrir quem mais gasta"): [390 claro](capturas/admin/custo-390-claro.png) · [escuro](capturas/admin/custo-390-escuro.png) · [820 claro](capturas/admin/custo-820-claro.png) · [escuro](capturas/admin/custo-820-escuro.png)
- **Por pessoa: as que mais gastaram, só contagens** (`admin/custo-pessoas.html`; sem ação principal): [390 claro](capturas/admin/custo-pessoas-390-claro.png) · [escuro](capturas/admin/custo-pessoas-390-escuro.png) · [820 claro](capturas/admin/custo-pessoas-820-claro.png) · [escuro](capturas/admin/custo-pessoas-820-escuro.png)
- **Preço por milhão de tokens** (`admin/custo-preco.html`; ação principal "Salvar"): [390 claro](capturas/admin/custo-preco-390-claro.png) · [escuro](capturas/admin/custo-preco-390-escuro.png) · [820 claro](capturas/admin/custo-preco-820-claro.png) · [escuro](capturas/admin/custo-preco-820-escuro.png)
- **Salvar os preços (nível 2)** (`admin/custo-preco-confirmar.html`; sem ação principal): [390 claro](capturas/admin/custo-preco-confirmar-390-claro.png) · [escuro](capturas/admin/custo-preco-confirmar-390-escuro.png) · [820 claro](capturas/admin/custo-preco-confirmar-820-claro.png) · [escuro](capturas/admin/custo-preco-confirmar-820-escuro.png)

### AF. Falhas e AF2. Uma falha

- **Sem resolver e resolvidas** (`admin/falhas.html`; ação principal "Abrir a mais recente"): [390 claro](capturas/admin/falhas-390-claro.png) · [escuro](capturas/admin/falhas-390-escuro.png) · [820 claro](capturas/admin/falhas-820-claro.png) · [escuro](capturas/admin/falhas-820-escuro.png)
- **Workflow 31: o detalhe técnico, sem dado pessoal** (`admin/falha.html`; ação principal "Marcar como resolvida"): [390 claro](capturas/admin/falha-390-claro.png) · [escuro](capturas/admin/falha-390-escuro.png) · [820 claro](capturas/admin/falha-820-claro.png) · [escuro](capturas/admin/falha-820-escuro.png)
- **Marcada como resolvida, com "Desfazer" (nível 0)** (`admin/falha-resolvida.html`; sem ação principal): [390 claro](capturas/admin/falha-resolvida-390-claro.png) · [escuro](capturas/admin/falha-resolvida-390-escuro.png) · [820 claro](capturas/admin/falha-resolvida-820-claro.png) · [escuro](capturas/admin/falha-resolvida-820-escuro.png)
- **Workflow 45, que leva à Polar** (`admin/falha-45.html`; ação principal "Marcar como resolvida"): [390 claro](capturas/admin/falha-45-390-claro.png) · [escuro](capturas/admin/falha-45-390-escuro.png) · [820 claro](capturas/admin/falha-45-820-claro.png) · [escuro](capturas/admin/falha-45-820-escuro.png)
- **Workflow 45 resolvida** (`admin/falha-45-resolvida.html`; sem ação principal): [390 claro](capturas/admin/falha-45-resolvida-390-claro.png) · [escuro](capturas/admin/falha-45-resolvida-390-escuro.png) · [820 claro](capturas/admin/falha-45-resolvida-820-claro.png) · [escuro](capturas/admin/falha-45-resolvida-820-escuro.png)
- **Vazio: nenhuma falha** (`admin/falhas-vazio.html`; sem ação principal): [390 claro](capturas/admin/falhas-vazio-390-claro.png) · [escuro](capturas/admin/falhas-vazio-390-escuro.png) · [820 claro](capturas/admin/falhas-vazio-820-claro.png) · [escuro](capturas/admin/falhas-vazio-820-escuro.png)

### AS. Segurança das pessoas

- **Por tipo e por semana, com "menos de 5"** (`admin/seguranca.html`; sem ação principal): [390 claro](capturas/admin/seguranca-390-claro.png) · [escuro](capturas/admin/seguranca-390-escuro.png) · [820 claro](capturas/admin/seguranca-820-claro.png) · [escuro](capturas/admin/seguranca-820-escuro.png)
- **Vazio: nenhum alerta** (`admin/seguranca-vazio.html`; sem ação principal): [390 claro](capturas/admin/seguranca-vazio-390-claro.png) · [escuro](capturas/admin/seguranca-vazio-390-escuro.png) · [820 claro](capturas/admin/seguranca-vazio-820-claro.png) · [escuro](capturas/admin/seguranca-vazio-820-escuro.png)

### AT. Textos fixos e AT2. Texto e versões

- **A lista, com os textos novos da frente profissional em rascunho** (`admin/textos.html`; sem ação principal): [390 claro](capturas/admin/textos-390-claro.png) · [escuro](capturas/admin/textos-390-escuro.png) · [820 claro](capturas/admin/textos-820-claro.png) · [escuro](capturas/admin/textos-820-escuro.png)
- **Em uso, o rascunho e as versões anteriores** (`admin/texto.html`; ação principal "Nova versão"): [390 claro](capturas/admin/texto-390-claro.png) · [escuro](capturas/admin/texto-390-escuro.png) · [820 claro](capturas/admin/texto-820-claro.png) · [escuro](capturas/admin/texto-820-escuro.png)
- **Nova versão: guardar rascunho ou publicar (nível 3)** (`admin/texto-nova.html`; ação principal "Publicar" (desligada até digitar o nome)): [390 claro](capturas/admin/texto-nova-390-claro.png) · [escuro](capturas/admin/texto-nova-390-escuro.png) · [820 claro](capturas/admin/texto-nova-820-claro.png) · [escuro](capturas/admin/texto-nova-820-escuro.png)
- **Versão publicada** (`admin/texto-publicado.html`; sem ação principal): [390 claro](capturas/admin/texto-publicado-390-claro.png) · [escuro](capturas/admin/texto-publicado-390-escuro.png) · [820 claro](capturas/admin/texto-publicado-820-claro.png) · [escuro](capturas/admin/texto-publicado-820-escuro.png)

### AR. Protocolos e AR2. Protocolo

- **Por área: estado, versão, quem aprovou, revisão anual** (`admin/protocolos.html`; sem ação principal): [390 claro](capturas/admin/protocolos-390-claro.png) · [escuro](capturas/admin/protocolos-390-escuro.png) · [820 claro](capturas/admin/protocolos-820-claro.png) · [escuro](capturas/admin/protocolos-820-escuro.png)
- **O texto, as versões e as Amostras** (`admin/protocolo.html`; sem ação principal): [390 claro](capturas/admin/protocolo-390-claro.png) · [escuro](capturas/admin/protocolo-390-escuro.png) · [820 claro](capturas/admin/protocolo-820-claro.png) · [escuro](capturas/admin/protocolo-820-escuro.png)
- **Vazio: nenhum protocolo publicado** (`admin/protocolos-vazio.html`; sem ação principal): [390 claro](capturas/admin/protocolos-vazio-390-claro.png) · [escuro](capturas/admin/protocolos-vazio-390-escuro.png) · [820 claro](capturas/admin/protocolos-vazio-820-claro.png) · [escuro](capturas/admin/protocolos-vazio-820-escuro.png)

Telas reais (PR 16, DEC-158; `app/admin/protocolos.html` e `app/admin/protocolo.html` no `toada`, com dados inventados e as Amostras do motor sobre os cenários):

- **Protocolos, com a revisão que vence e as Amostras do último Merge**: [390 claro](capturas/admin/reais/ar-390-claro.png) · [escuro](capturas/admin/reais/ar-390-escuro.png) · [820 claro](capturas/admin/reais/ar-820-claro.png) · [escuro](capturas/admin/reais/ar-820-escuro.png)
- **Protocolos, com os rascunhos abertos**: [390 claro](capturas/admin/reais/ar-rascunhos-390-claro.png) · [escuro](capturas/admin/reais/ar-rascunhos-390-escuro.png) · [820 claro](capturas/admin/reais/ar-rascunhos-820-claro.png) · [escuro](capturas/admin/reais/ar-rascunhos-820-escuro.png)
- **Protocolos, antes do primeiro Merge com Amostras**: [390 claro](capturas/admin/reais/ar-sem-amostras-390-claro.png) · [escuro](capturas/admin/reais/ar-sem-amostras-390-escuro.png) · [820 claro](capturas/admin/reais/ar-sem-amostras-820-claro.png) · [escuro](capturas/admin/reais/ar-sem-amostras-820-escuro.png)
- **Protocolos, com um cenário que falhou**: [390 claro](capturas/admin/reais/ar-fora-390-claro.png) · [escuro](capturas/admin/reais/ar-fora-390-escuro.png) · [820 claro](capturas/admin/reais/ar-fora-820-claro.png) · [escuro](capturas/admin/reais/ar-fora-820-escuro.png)
- **Protocolos, nenhum publicado**: [390 claro](capturas/admin/reais/ar-vazio-390-claro.png) · [escuro](capturas/admin/reais/ar-vazio-390-escuro.png) · [820 claro](capturas/admin/reais/ar-vazio-820-claro.png) · [escuro](capturas/admin/reais/ar-vazio-820-escuro.png)
- **Protocolo: estado, revisão anual, texto, versões e Amostras**: [390 claro](capturas/admin/reais/ar2-390-claro.png) · [escuro](capturas/admin/reais/ar2-390-escuro.png) · [820 claro](capturas/admin/reais/ar2-820-claro.png) · [escuro](capturas/admin/reais/ar2-820-escuro.png)
- **Protocolo, com o plano de cada cenário aberto**: [390 claro](capturas/admin/reais/ar2-aberto-390-claro.png) · [escuro](capturas/admin/reais/ar2-aberto-390-escuro.png) · [820 claro](capturas/admin/reais/ar2-aberto-820-claro.png) · [escuro](capturas/admin/reais/ar2-aberto-820-escuro.png)
- **Protocolo em revisão, com um rascunho por cima da versão que vale**: [390 claro](capturas/admin/reais/ar2-em-revisao-390-claro.png) · [escuro](capturas/admin/reais/ar2-em-revisao-390-escuro.png) · [820 claro](capturas/admin/reais/ar2-em-revisao-820-claro.png) · [escuro](capturas/admin/reais/ar2-em-revisao-820-escuro.png)
- **O catálogo de exercícios**: [390 claro](capturas/admin/reais/ar2-catalogo-390-claro.png) · [escuro](capturas/admin/reais/ar2-catalogo-390-escuro.png) · [820 claro](capturas/admin/reais/ar2-catalogo-820-claro.png) · [escuro](capturas/admin/reais/ar2-catalogo-820-escuro.png)
- **Protocolo não encontrado**: [390 claro](capturas/admin/reais/ar2-nao-achou-390-claro.png) · [escuro](capturas/admin/reais/ar2-nao-achou-390-escuro.png) · [820 claro](capturas/admin/reais/ar2-nao-achou-820-claro.png) · [escuro](capturas/admin/reais/ar2-nao-achou-820-escuro.png)

### AG. Relógios e AG2. Um fabricante

- **A Polar, com o webhook desligado em destaque (a Zepp saiu, DEC-203; as capturas são de antes)** (`admin/relogios.html`; ação principal "Abrir a Polar"): [390 claro](capturas/admin/relogios-390-claro.png) · [escuro](capturas/admin/relogios-390-escuro.png) · [820 claro](capturas/admin/relogios-820-claro.png) · [escuro](capturas/admin/relogios-820-escuro.png)
- **Polar: entregas, limite de uso, conexões, desconexões pendentes, histórico** (`admin/relogio-polar.html`; ação principal "Religar o webhook"): [390 claro](capturas/admin/relogio-polar-390-claro.png) · [escuro](capturas/admin/relogio-polar-390-escuro.png) · [820 claro](capturas/admin/relogio-polar-820-claro.png) · [escuro](capturas/admin/relogio-polar-820-escuro.png)
- **Webhook religado (nível 1)** (`admin/relogio-polar-religado.html`; sem ação principal): [390 claro](capturas/admin/relogio-polar-religado-390-claro.png) · [escuro](capturas/admin/relogio-polar-religado-390-escuro.png) · [820 claro](capturas/admin/relogio-polar-religado-820-claro.png) · [escuro](capturas/admin/relogio-polar-religado-820-escuro.png)
- **Tentar de novo as desconexões pendentes (nível 1)** (`admin/relogio-polar-desconexoes.html`; ação principal "Religar o webhook"): [390 claro](capturas/admin/relogio-polar-desconexoes-390-claro.png) · [escuro](capturas/admin/relogio-polar-desconexoes-390-escuro.png) · [820 claro](capturas/admin/relogio-polar-desconexoes-820-claro.png) · [escuro](capturas/admin/relogio-polar-desconexoes-820-escuro.png)
- **Zepp: não entra (saiu, DEC-203)** (`admin/relogio-zepp.html`; sem ação principal): [390 claro](capturas/admin/relogio-zepp-390-claro.png) · [escuro](capturas/admin/relogio-zepp-390-escuro.png) · [820 claro](capturas/admin/relogio-zepp-820-claro.png) · [escuro](capturas/admin/relogio-zepp-820-escuro.png)

### AY. Sistema, AY2. Entrada e aparelhos e AY3. Chaves

- **As rotinas e as entradas** (`admin/sistema.html`; sem ação principal): [390 claro](capturas/admin/sistema-390-claro.png) · [escuro](capturas/admin/sistema-390-escuro.png) · [820 claro](capturas/admin/sistema-820-claro.png) · [escuro](capturas/admin/sistema-820-escuro.png)
- **Aparelhos lembrados, a sessão, o registro e "Sair de todos"** (`admin/aparelhos.html`; sem ação principal; "Sair de todos" no fim): [390 claro](capturas/admin/aparelhos-390-claro.png) · [escuro](capturas/admin/aparelhos-390-escuro.png) · [820 claro](capturas/admin/aparelhos-820-claro.png) · [escuro](capturas/admin/aparelhos-820-escuro.png)
- **As chaves** (`admin/chaves.html`; sem ação principal): [390 claro](capturas/admin/chaves-390-claro.png) · [escuro](capturas/admin/chaves-390-escuro.png) · [820 claro](capturas/admin/chaves-820-claro.png) · [escuro](capturas/admin/chaves-820-escuro.png)
- **Desligar a foto do prato (nível 2)** (`admin/chave-foto.html`; sem ação principal): [390 claro](capturas/admin/chave-foto-390-claro.png) · [escuro](capturas/admin/chave-foto-390-escuro.png) · [820 claro](capturas/admin/chave-foto-820-claro.png) · [escuro](capturas/admin/chave-foto-820-escuro.png)
- **Ligar o Modo profissional: o que aparece e o que fica escondido (nível 3)** (`admin/chave-profissional.html`; ação principal "Ligar o Modo profissional" (desligada até digitar o nome)): [390 claro](capturas/admin/chave-profissional-390-claro.png) · [escuro](capturas/admin/chave-profissional-390-escuro.png) · [820 claro](capturas/admin/chave-profissional-820-claro.png) · [escuro](capturas/admin/chave-profissional-820-escuro.png)
- **Ligado, com o registro** (`admin/chave-profissional-ligada.html`; sem ação principal; "Desligar o Modo profissional" no fim): [390 claro](capturas/admin/chave-profissional-ligada-390-claro.png) · [escuro](capturas/admin/chave-profissional-ligada-390-escuro.png) · [820 claro](capturas/admin/chave-profissional-ligada-820-claro.png) · [escuro](capturas/admin/chave-profissional-ligada-820-escuro.png)
- **Desligar o Modo profissional (nível 3)** (`admin/chave-profissional-desligar.html`; ação principal "Desligar o Modo profissional" (desligada até digitar o nome)): [390 claro](capturas/admin/chave-profissional-desligar-390-claro.png) · [escuro](capturas/admin/chave-profissional-desligar-390-escuro.png) · [820 claro](capturas/admin/chave-profissional-desligar-820-claro.png) · [escuro](capturas/admin/chave-profissional-desligar-820-escuro.png)

## O fechamento da Fase 2 (etapa 10)

A etapa 10 conferiu o protótipo inteiro contra os documentos com um script que fica no repositório,
[`scripts/conferir_fase2.mjs`](../../scripts/conferir_fase2.mjs), e roda no GitHub em todo PR (Action "Conferir a Fase
2", com o `toada` do branch de mesmo nome). Cada tela declara o seu código da árvore (`<html data-tela="C7"
data-estado="normal">`). O que ele confere, e o resultado:

| Conferência | O que olha | Resultado |
| --- | --- | --- |
| Telas | Os 96 códigos da árvore (arvore.md, entrada.md, administrador.md) contra as telas do protótipo, nos dois sentidos, e o "hoje" de cada uma | Todas batem |
| Jornadas | 29 caminhos das 24 jornadas, clicados no Playwright, com a conta de toques igual à do resumo de jornadas.md | Todas batem (depois das correções abaixo) |
| Funcionalidades | Os 163 itens "desenhado na Fase 2", com a coluna nova "Tela" citando telas que existem | Todos |
| Textos | Os títulos e os botões principais contra o dicionário de voz.md (6.1 a 6.3); toda tela com a sua linha | Todos |
| Personas | 20 fatos de cenarios.md (metas, peso, medidas, treinos, datas, valores) em 339 telas | Todos |
| Links | Cerca de 10.600 links, arquivos e ícones | Nenhum quebrado |
| Design | O `verificar_design.mjs` completo, em 390, 820 e 1024 px | Passa |

**O que não batia e foi corrigido no mesmo PR:**

- **A Ana com outros números:** as telas usavam 1.600 kcal, 110 g de proteína e um gasto de ~2.000 kcal; o cenário 1
  diz meta base de 1.429 kcal (o piso), 1.517 no dia do treino A, 140 g de proteína e gasto de 1.715 sem treino. Hoje,
  Comida, Metas, os dois "Por que", a proposta do começo, a conversa e a mudança de objetivo passaram aos números do
  cenário, com um só dia (quinta, 19/11): o Hoje depois do almoço (1.070 kcal e 58 g), a Comida às 16h (1.260 kcal e
  74 g). O Hoje também dizia "faltam 34 g" com 52 de 110 g. A proposta da Dani passou da proteína para a água dos dias
  de treino, porque a proteína já está em 2,0 g/kg.
- **A linha do tempo da Ana:** Você dizia "Teste: dia 5 de 7", mas ela tem mais de um mês de dados e, no administrador,
  conta desde 12/10 e dois pagamentos; Você passou a "Ativa · mensal". O treino passou de 50 para 60 min (o do cenário),
  e a cintura pela altura usa a última medida (79,5 cm → 0,47, não 0,48).
- **Os dias do treino:** o cenário 1 dizia perna leve na sexta, mas a Ana marcou segunda, quarta, quinta e sábado; o
  cenário passou a quinta.
- **A jornada 2** terminava na Comida, e jornadas.md diz que volta ao Hoje: "Salvar refeição" da foto volta ao Hoje,
  com o recado "Almoço registrado".
- **A jornada 4:** o segundo "+ água" ficava embaixo do recado preso; o fim da tela agora reserva a altura do recado
  (`componentes.css`).
- **A mãe confirma o vínculo com 4 toques**, não 3: a marca da autorização é um toque (DEC-091).
- **O dicionário de voz.md** não tinha as telas das seções 3 a 7 (PQ, C10, T10, E6 a E9, R1, R7 e o administrador):
  ganhou as linhas. A análise da sessão (T11) passou a ter "Falar com a Dani" como ação principal, e R5 o título de
  voz.md.
- **Os códigos do convite:** R1 a R3 do começo colidiam com R2 e R3 da árvore; o convite inteiro é R1 (R1a, R1b e R1c
  aqui).
- **Funcionalidades sem tela:** 50 itens estavam só "desenhado". Os que se veem numa tela que já existia ganharam o
  código; os outros ganharam tela (abaixo). Os de rotina apontam para onde aparecem (o administrador).

**As telas novas da etapa 10** (o "hoje" é quinta, 19/11/2026):

- **Instalar na Tela de Início (1.11), o texto de voz.md 6.4** (`hoje/index-instalar.html`, H): [390 claro](capturas/hoje/index-instalar-390-claro.png) · [escuro](capturas/hoje/index-instalar-390-escuro.png) · [820 claro](capturas/hoje/index-instalar-820-claro.png) · [escuro](capturas/hoje/index-instalar-820-escuro.png)
- **Almoço registrado pela foto: a jornada 2 volta ao Hoje** (`hoje/index-salva.html`, H): [390 claro](capturas/hoje/index-salva-390-claro.png) · [escuro](capturas/hoje/index-salva-390-escuro.png) · [820 claro](capturas/hoje/index-salva-820-claro.png) · [escuro](capturas/hoje/index-salva-820-escuro.png)
- **Depois do horário da corrida: "Registrar como foi" (jornada 4)** (`hoje/index-corrida.html`, H): [390 claro](capturas/hoje/index-corrida-390-claro.png) · [escuro](capturas/hoje/index-corrida-390-escuro.png) · [820 claro](capturas/hoje/index-corrida-820-claro.png) · [escuro](capturas/hoje/index-corrida-820-escuro.png)
- **A volta de quem sumiu, sem cobrar (9.04, jornada 6)** (`hoje/index-voltou.html`, H): [390 claro](capturas/hoje/index-voltou-390-claro.png) · [escuro](capturas/hoje/index-voltou-390-escuro.png) · [820 claro](capturas/hoje/index-voltou-820-claro.png) · [escuro](capturas/hoje/index-voltou-820-escuro.png)
- **Energia baixa (2.12): o texto fixo 9.6 de ia.md; o déficit sai, e a meta vira o gasto do dia** (`hoje/index-alerta-energia.html`, H): [390 claro](capturas/hoje/index-alerta-energia-390-claro.png) · [escuro](capturas/hoje/index-alerta-energia-390-escuro.png) · [820 claro](capturas/hoje/index-alerta-energia-820-claro.png) · [escuro](capturas/hoje/index-alerta-energia-820-escuro.png)
- **Suplemento acima do limite (2.14): o texto 9.5** (`hoje/index-alerta-suplemento.html`, H): [390 claro](capturas/hoje/index-alerta-suplemento-390-claro.png) · [escuro](capturas/hoje/index-alerta-suplemento-390-escuro.png) · [820 claro](capturas/hoje/index-alerta-suplemento-820-claro.png) · [escuro](capturas/hoje/index-alerta-suplemento-820-escuro.png)
- **O oxigênio do relógio (17.15): o texto 9.9, sem alarme** (`hoje/index-alerta-relogio.html`, H): [390 claro](capturas/hoje/index-alerta-relogio-390-claro.png) · [escuro](capturas/hoje/index-alerta-relogio-390-escuro.png) · [820 claro](capturas/hoje/index-alerta-relogio-820-claro.png) · [escuro](capturas/hoje/index-alerta-relogio-820-escuro.png)
- **De 14 a 17, IMC por idade baixo (11.07): o texto 9.8** (`hoje/index-adolescente-imc.html`, H): [390 claro](capturas/hoje/index-adolescente-imc-390-claro.png) · [escuro](capturas/hoje/index-adolescente-imc-390-escuro.png) · [820 claro](capturas/hoje/index-adolescente-imc-820-claro.png) · [escuro](capturas/hoje/index-adolescente-imc-820-escuro.png)
- **Os 18 anos (11.06): o vínculo termina, rever os objetivos** (o "assumir a assinatura" saiu, DEC-150) (`hoje/index-18-anos.html`, H): [390 claro](capturas/hoje/index-18-anos-390-claro.png) · [escuro](capturas/hoje/index-18-anos-390-escuro.png) · [820 claro](capturas/hoje/index-18-anos-820-claro.png) · [escuro](capturas/hoje/index-18-anos-820-escuro.png)
- **A conversa com cuidado (2.15): a mensagem fixa 7.4 de voz.md** (`hoje/conversa-cuidado.html`, P): [390 claro](capturas/hoje/conversa-cuidado-390-claro.png) · [escuro](capturas/hoje/conversa-cuidado-390-escuro.png) · [820 claro](capturas/hoje/conversa-cuidado-820-claro.png) · [escuro](capturas/hoje/conversa-cuidado-820-escuro.png)
- **Modo profissional: a creatina pelo protocolo, 3 g por dia (15.11, cenário 15)** (`hoje/conversa-profissional.html`, P): [390 claro](capturas/hoje/conversa-profissional-390-claro.png) · [escuro](capturas/hoje/conversa-profissional-390-escuro.png) · [820 claro](capturas/hoje/conversa-profissional-820-claro.png) · [escuro](capturas/hoje/conversa-profissional-820-escuro.png)
- **Registrar falando (3.09, entrega 5)** (`comida/registrar-voz.html`, C2): [390 claro](capturas/comida/registrar-voz-390-claro.png) · [escuro](capturas/comida/registrar-voz-390-escuro.png) · [820 claro](capturas/comida/registrar-voz-820-claro.png) · [escuro](capturas/comida/registrar-voz-820-escuro.png)
- **Modo profissional: a meta da gestação pela equação do protocolo (15.15, cenário 6, variante B)** (`comida/metas-gestacao-profissional.html`, C8): [390 claro](capturas/comida/metas-gestacao-profissional-390-claro.png) · [escuro](capturas/comida/metas-gestacao-profissional-390-escuro.png) · [820 claro](capturas/comida/metas-gestacao-profissional-820-claro.png) · [escuro](capturas/comida/metas-gestacao-profissional-820-escuro.png)
- **Modo profissional: a sugestão por causa do exame, escondida enquanto o protocolo é rascunho (15.14)** (`comida/nutrientes-exame-profissional.html`, C10): [390 claro](capturas/comida/nutrientes-exame-profissional-390-claro.png) · [escuro](capturas/comida/nutrientes-exame-profissional-390-escuro.png) · [820 claro](capturas/comida/nutrientes-exame-profissional-820-claro.png) · [escuro](capturas/comida/nutrientes-exame-profissional-820-escuro.png)
- **Modo profissional: maratona e ultra, só com o plano assinado pelo CREF (15.12)** (`treino/corrida-profissional.html`, T5): [390 claro](capturas/treino/corrida-profissional-390-claro.png) · [escuro](capturas/treino/corrida-profissional-390-escuro.png) · [820 claro](capturas/treino/corrida-profissional-820-claro.png) · [escuro](capturas/treino/corrida-profissional-820-escuro.png)
- **Modo profissional: as dobras uma a uma (15.13)** (`evolucao/medidas-profissional.html`, E6): [390 claro](capturas/evolucao/medidas-profissional-390-claro.png) · [escuro](capturas/evolucao/medidas-profissional-390-escuro.png) · [820 claro](capturas/evolucao/medidas-profissional-820-claro.png) · [escuro](capturas/evolucao/medidas-profissional-820-escuro.png)
- **Ciclo menstrual (8.07), opcional** (`voce/ciclo.html`, V6): [390 claro](capturas/voce/ciclo-390-claro.png) · [escuro](capturas/voce/ciclo-390-escuro.png) · [820 claro](capturas/voce/ciclo-820-claro.png) · [escuro](capturas/voce/ciclo-820-escuro.png)
- **Histórico de peso (1.14), opcional** (`voce/saude-historico.html`, V6): [390 claro](capturas/voce/saude-historico-390-claro.png) · [escuro](capturas/voce/saude-historico-390-escuro.png) · [820 claro](capturas/voce/saude-historico-820-claro.png) · [escuro](capturas/voce/saude-historico-820-escuro.png)
- **Com a Apple ou o Google (1.09, entrega 5)** (`comeco/15-email-entrega5.html`, passo-15): [390 claro](capturas/comeco/15-email-entrega5-390-claro.png) · [escuro](capturas/comeco/15-email-entrega5-390-escuro.png) · [820 claro](capturas/comeco/15-email-entrega5-820-claro.png) · [escuro](capturas/comeco/15-email-entrega5-820-escuro.png)
- **A sessão acabou: entrar de novo (14.01, o porteiro)** (`comeco/15-email-sessao.html`, passo-15): [390 claro](capturas/comeco/15-email-sessao-390-claro.png) · [escuro](capturas/comeco/15-email-sessao-390-escuro.png) · [820 claro](capturas/comeco/15-email-sessao-820-claro.png) · [escuro](capturas/comeco/15-email-sessao-820-escuro.png)
- **A ficha da pessoa sem a assinatura:** as telas da etapa 10 que ficaram (pausar, pausada e reativar) estão agora na seção AP, acima; as de devolver um pagamento saíram com a DEC-150.

O catálogo `prototipo/componentes/` ganhou a seção "Das seções 3 a 7", com os componentes copiados das próprias telas:
[390 claro](capturas/componentes/componentes-390-claro.png) · [escuro](capturas/componentes/componentes-390-escuro.png) · [820 claro](capturas/componentes/componentes-820-claro.png) · [escuro](capturas/componentes/componentes-820-escuro.png).

As telas que mudaram de conteúdo têm as capturas refeitas nas suas seções (as mesmas listas de cima).

## O "hoje" de cada tela (revisão do #78)

Cada tela do protótipo declara o dia em que se passa (`<html data-hoje="AAAA-MM-DD">`), e o mapa mostra esse dia no
começo de cada seção. O `verificar_design.mjs` bloqueia uma tela sem o seu "hoje" e uma data de registro depois dele;
um plano futuro (a próxima semana leve, a troca do treino) leva `data-futuro` e fica liberado. Datas de outro ano
mostram o ano ("Quarta, 12 de novembro de 2025"), pelo `toada.js` e pela regra de [voz.md](voz.md). Hoje, todas as
seções se passam em quinta, 19/11/2026.

## Pendências para fechar a Fase 2

**Nenhuma.** A Fase 2 fecha com a lista vazia (etapa 10). As pendências que passaram por aqui, todas feitas:

| Pendência | De onde veio | Onde entrou |
| --- | --- | --- |
| ~~A Evolução do Diego (corrida e bike com a Polar) só abre pelo mapa~~ | Revisão do #78 | Etapa 9: `evolucao/index-polar.html`, pela seção Evolução do Hoje e do Treino do Diego |
| ~~O envio do exame pelo responsável (R7)~~ | Revisão do #78 | Seção 6 (`responsavel/exames.html`) |
| ~~"Devolver um pagamento" e "Pausar o acesso" sem tela~~ | Revisão do #82 | Etapa 10 (DEC-090), `admin/pessoa-pausar.html` (a devolução saiu com a assinatura, DEC-150) |
| ~~Os componentes das seções 3 a 7 fora do catálogo~~ | Etapa 10 | `prototipo/componentes/`, "Das seções 3 a 7" |
| ~~O que a conferência da Fase 2 achou~~ | Etapa 10 | Corrigido no mesmo PR (ver "O fechamento da Fase 2") |

## Questões abertas para o Jean

Nenhuma. A Q-174 (seção 7) virou a DEC-089. Na seção 3: a Q-165 virou a DEC-072 e a Q-166 virou a DEC-073. O plano por equivalentes de exemplo foi
corrigido para as trocas fecharem a proteína da refeição (DEC-074).


Das seções anteriores: o texto completo do consentimento (passo 3) e o das autorizações do responsável (R1c) são tarefa
jurídica do Jean (Q-006; o que o responsável vê é a DEC-200, com os exames pela DEC-206); o protótipo usa o resumo da `entrada.md`.

## O site de apresentação (DEC-151)

Escrito em 06/12/2026. O fluxo está em [site.md](../fluxo/site.md). No `toada`, em `prototipo/site/` (com `noindex`, só com os tokens de `assets/design/tokens.css` e o
`assets/design/site.css`), com o mapa em `prototipo/index.html`. As capturas, em 390 e 820 px, claro e escuro:

- **SI1 Início** (`prototipo/site/index.html`): [390 claro](capturas/site/index-390-claro.png) · [escuro](capturas/site/index-390-escuro.png) · [820 claro](capturas/site/index-820-claro.png) · [escuro](capturas/site/index-820-escuro.png)
- **SI2 Pedir para entrar** (`prototipo/site/pedir.html`): [390 claro](capturas/site/pedir-390-claro.png) · [escuro](capturas/site/pedir-390-escuro.png) · [820 claro](capturas/site/pedir-820-claro.png) · [escuro](capturas/site/pedir-820-escuro.png)
- **SI2 Vazio** (`prototipo/site/pedir-vazio.html`): [390 claro](capturas/site/pedir-vazio-390-claro.png) · [escuro](capturas/site/pedir-vazio-390-escuro.png) · [820 claro](capturas/site/pedir-vazio-820-claro.png) · [escuro](capturas/site/pedir-vazio-820-escuro.png)
- **SI2 Erro** (`prototipo/site/pedir-erro.html`): [390 claro](capturas/site/pedir-erro-390-claro.png) · [escuro](capturas/site/pedir-erro-390-escuro.png) · [820 claro](capturas/site/pedir-erro-820-claro.png) · [escuro](capturas/site/pedir-erro-820-escuro.png)
- **SI2 Limite da rede** (`prototipo/site/pedir-limite.html`): [390 claro](capturas/site/pedir-limite-390-claro.png) · [escuro](capturas/site/pedir-limite-390-escuro.png) · [820 claro](capturas/site/pedir-limite-820-claro.png) · [escuro](capturas/site/pedir-limite-820-escuro.png)
- **SI3 Pedido enviado** (`prototipo/site/pedir-enviado.html`): [390 claro](capturas/site/pedir-enviado-390-claro.png) · [escuro](capturas/site/pedir-enviado-390-escuro.png) · [820 claro](capturas/site/pedir-enviado-820-claro.png) · [escuro](capturas/site/pedir-enviado-820-escuro.png)
- **SI4 Confirmar o pedido** (`prototipo/site/confirmar.html`): [390 claro](capturas/site/confirmar-390-claro.png) · [escuro](capturas/site/confirmar-390-escuro.png) · [820 claro](capturas/site/confirmar-820-claro.png) · [escuro](capturas/site/confirmar-820-escuro.png)
- **SI4 Link vencido** (`prototipo/site/confirmar-vencido.html`): [390 claro](capturas/site/confirmar-vencido-390-claro.png) · [escuro](capturas/site/confirmar-vencido-390-escuro.png) · [820 claro](capturas/site/confirmar-vencido-820-claro.png) · [escuro](capturas/site/confirmar-vencido-820-escuro.png)
- **SI4 Link incompleto** (`prototipo/site/confirmar-incompleto.html`): [390 claro](capturas/site/confirmar-incompleto-390-claro.png) · [escuro](capturas/site/confirmar-incompleto-390-escuro.png) · [820 claro](capturas/site/confirmar-incompleto-820-claro.png) · [escuro](capturas/site/confirmar-incompleto-820-escuro.png)
- **SI5 Pedido confirmado** (`prototipo/site/confirmado.html`): [390 claro](capturas/site/confirmado-390-claro.png) · [escuro](capturas/site/confirmado-390-escuro.png) · [820 claro](capturas/site/confirmado-820-claro.png) · [escuro](capturas/site/confirmado-820-escuro.png)
- **SI6 Guias** (`prototipo/site/guias.html`): [390 claro](capturas/site/guias-390-claro.png) · [escuro](capturas/site/guias-390-escuro.png) · [820 claro](capturas/site/guias-820-claro.png) · [escuro](capturas/site/guias-820-escuro.png)
- **SI6 Sem guia** (`prototipo/site/guias-vazio.html`): [390 claro](capturas/site/guias-vazio-390-claro.png) · [escuro](capturas/site/guias-vazio-390-escuro.png) · [820 claro](capturas/site/guias-vazio-820-claro.png) · [escuro](capturas/site/guias-vazio-820-escuro.png)
- **SI7 Um guia (o molde)** (`prototipo/site/guia.html`): [390 claro](capturas/site/guia-390-claro.png) · [escuro](capturas/site/guia-390-escuro.png) · [820 claro](capturas/site/guia-820-claro.png) · [escuro](capturas/site/guia-820-escuro.png)
- **SI8 Política de Privacidade** (`prototipo/site/privacidade.html`): [390 claro](capturas/site/privacidade-390-claro.png) · [escuro](capturas/site/privacidade-390-escuro.png) · [820 claro](capturas/site/privacidade-820-claro.png) · [escuro](capturas/site/privacidade-820-escuro.png)

**O Pulso: a página inicial em 3D (DEC-290 a DEC-296; capturas de 09/12/2026, no escuro, DEC-292):** cada parte é
uma cena, no 3D (as partículas) e na versão leve (o anel desenhado; "Reduzir movimento", aparelho fraco ou sem WebGL).
As capturas do 3D saíram do Chromium sem placa de vídeo (desenho por software): no iPhone, as partículas aparecem
mais lisas. O vídeo curto (31 s, 390 px) mostra os toques que marcam o ritmo e a rolagem do repouso ao esforço e de
volta: [pulso-390.mp4](capturas/site/pulso/pulso-390.mp4) (gravado antes de "Por dentro" e "A pesquisa", DEC-296).

- **01 O que é (Repouso, o anel)**: [3D 390](capturas/site/pulso/3d-390-01.png) · [3D 820](capturas/site/pulso/3d-820-01.png) · [leve 390](capturas/site/pulso/leve-390-01.png) · [leve 820](capturas/site/pulso/leve-820-01.png)
- **02 Para quem é (Aquecimento, a onda)**: [3D 390](capturas/site/pulso/3d-390-02.png) · [3D 820](capturas/site/pulso/3d-820-02.png) · [leve 390](capturas/site/pulso/leve-390-02.png) · [leve 820](capturas/site/pulso/leve-820-02.png)
- **03 Como funciona (Ritmo, a onda)**: [3D 390](capturas/site/pulso/3d-390-03.png) · [3D 820](capturas/site/pulso/3d-820-03.png) · [leve 390](capturas/site/pulso/leve-390-03.png) · [leve 820](capturas/site/pulso/leve-820-03.png)
- **04 A Dani (Esforço, o túnel)**: [3D 390](capturas/site/pulso/3d-390-04.png) · [3D 820](capturas/site/pulso/3d-820-04.png) · [leve 390](capturas/site/pulso/leve-390-04.png) · [leve 820](capturas/site/pulso/leve-820-04.png)
- **05 Por dentro (Esforço, o túnel)**: [3D 390](capturas/site/pulso/3d-390-05.png) · [3D 820](capturas/site/pulso/3d-820-05.png) · [leve 390](capturas/site/pulso/leve-390-05.png) · [leve 820](capturas/site/pulso/leve-820-05.png)
- **06 A pesquisa: 910 fontes (Ritmo, a esfera com uma partícula acesa por fonte)**: [3D 390](capturas/site/pulso/3d-390-06.png) · [3D 820](capturas/site/pulso/3d-820-06.png) · [leve 390](capturas/site/pulso/leve-390-06.png) · [leve 820](capturas/site/pulso/leve-820-06.png)
- **07 A pesquisa: as principais fontes (Ritmo, a esfera)**: [3D 390](capturas/site/pulso/3d-390-07.png) · [3D 820](capturas/site/pulso/3d-820-07.png) · [leve 390](capturas/site/pulso/leve-390-07.png) · [leve 820](capturas/site/pulso/leve-820-07.png)
- **08 O que o Toada não é (Pausa, o anel)**: [3D 390](capturas/site/pulso/3d-390-08.png) · [3D 820](capturas/site/pulso/3d-820-08.png) · [leve 390](capturas/site/pulso/leve-390-08.png) · [leve 820](capturas/site/pulso/leve-820-08.png)
- **09 De 14 a 17 anos (Recuperação, a esfera)**: [3D 390](capturas/site/pulso/3d-390-09.png) · [3D 820](capturas/site/pulso/3d-820-09.png) · [leve 390](capturas/site/pulso/leve-390-09.png) · [leve 820](capturas/site/pulso/leve-820-09.png)
- **10 Seus dados (Recuperação, a esfera)**: [3D 390](capturas/site/pulso/3d-390-10.png) · [3D 820](capturas/site/pulso/3d-820-10.png) · [leve 390](capturas/site/pulso/leve-390-10.png) · [leve 820](capturas/site/pulso/leve-820-10.png)
- **11 Por que só por convite (o grupo pequeno)**: [3D 390](capturas/site/pulso/3d-390-11.png) · [3D 820](capturas/site/pulso/3d-820-11.png) · [leve 390](capturas/site/pulso/leve-390-11.png) · [leve 820](capturas/site/pulso/leve-820-11.png)
- **12 Perguntas frequentes (Repouso)**: [3D 390](capturas/site/pulso/3d-390-12.png) · [3D 820](capturas/site/pulso/3d-820-12.png) · [leve 390](capturas/site/pulso/leve-390-12.png) · [leve 820](capturas/site/pulso/leve-820-12.png)
- **13 Chamada final (Repouso, o anel)**: [3D 390](capturas/site/pulso/3d-390-13.png) · [3D 820](capturas/site/pulso/3d-820-13.png) · [leve 390](capturas/site/pulso/leve-390-13.png) · [leve 820](capturas/site/pulso/leve-820-13.png)

**As páginas reais (na raiz do `toada`, sobre o workflow 16, com o servidor simulado; capturas de 06/12/2026):**

- **SI1 Início** (`index.html`; ação principal "Pedir para entrar"; capturas de 09/12/2026, com o "grupo pequeno, por convite", DEC-205): [390 claro](capturas/site/real/inicio-390-claro.png) · [escuro](capturas/site/real/inicio-390-escuro.png) · [820 claro](capturas/site/real/inicio-820-claro.png) · [escuro](capturas/site/real/inicio-820-escuro.png)
- **SI2 Pedir para entrar, preenchido** (`pedir/`; ação principal "Pedir para entrar"): [390 claro](capturas/site/real/pedir-390-claro.png) · [escuro](capturas/site/real/pedir-390-escuro.png) · [820 claro](capturas/site/real/pedir-820-claro.png) · [escuro](capturas/site/real/pedir-820-escuro.png)
- **SI2 Vazio: o botão desligado, e o toque diz o que falta** (`pedir/`): [390 claro](capturas/site/real/pedir-vazio-390-claro.png) · [escuro](capturas/site/real/pedir-vazio-390-escuro.png) · [820 claro](capturas/site/real/pedir-vazio-820-claro.png) · [escuro](capturas/site/real/pedir-vazio-820-escuro.png)
- **SI2 Erro: o e-mail e menos de 14 (nada é mandado)** (`pedir/`): [390 claro](capturas/site/real/pedir-erro-390-claro.png) · [escuro](capturas/site/real/pedir-erro-390-escuro.png) · [820 claro](capturas/site/real/pedir-erro-820-claro.png) · [escuro](capturas/site/real/pedir-erro-820-escuro.png)
- **SI2 Limite da rede** (`pedir/`): [390 claro](capturas/site/real/pedir-limite-390-claro.png) · [escuro](capturas/site/real/pedir-limite-390-escuro.png) · [820 claro](capturas/site/real/pedir-limite-820-claro.png) · [escuro](capturas/site/real/pedir-limite-820-escuro.png)
- **SI2 Servidor fora do ar** (`pedir/`): [390 claro](capturas/site/real/pedir-fora-390-claro.png) · [escuro](capturas/site/real/pedir-fora-390-escuro.png) · [820 claro](capturas/site/real/pedir-fora-820-claro.png) · [escuro](capturas/site/real/pedir-fora-820-escuro.png)
- **SI3 Pedido enviado** (`pedir/`; sem ação principal): [390 claro](capturas/site/real/pedir-enviado-390-claro.png) · [escuro](capturas/site/real/pedir-enviado-390-escuro.png) · [820 claro](capturas/site/real/pedir-enviado-820-claro.png) · [escuro](capturas/site/real/pedir-enviado-820-escuro.png)
- **SI3 "Mandar de novo" no limite (5 por hora)** (`pedir/`; sem ação principal): [390 claro](capturas/site/real/pedir-enviado-limite-390-claro.png) · [escuro](capturas/site/real/pedir-enviado-limite-390-escuro.png) · [820 claro](capturas/site/real/pedir-enviado-limite-820-claro.png) · [escuro](capturas/site/real/pedir-enviado-limite-820-escuro.png)
- **SI4 Confirmar o pedido** (`pedir/confirmar/#código`; ação principal "Confirmar o pedido"): [390 claro](capturas/site/real/confirmar-390-claro.png) · [escuro](capturas/site/real/confirmar-390-escuro.png) · [820 claro](capturas/site/real/confirmar-820-claro.png) · [escuro](capturas/site/real/confirmar-820-escuro.png)
- **SI4 Link incompleto** (`pedir/confirmar/`; ação principal "Pedir para entrar"): [390 claro](capturas/site/real/confirmar-incompleto-390-claro.png) · [escuro](capturas/site/real/confirmar-incompleto-390-escuro.png) · [820 claro](capturas/site/real/confirmar-incompleto-820-claro.png) · [escuro](capturas/site/real/confirmar-incompleto-820-escuro.png)
- **SI4 Link vencido** (`pedir/confirmar/#código`; ação principal "Pedir para entrar"): [390 claro](capturas/site/real/confirmar-vencido-390-claro.png) · [escuro](capturas/site/real/confirmar-vencido-390-escuro.png) · [820 claro](capturas/site/real/confirmar-vencido-820-claro.png) · [escuro](capturas/site/real/confirmar-vencido-820-escuro.png)
- **SI4 Servidor fora do ar** (`pedir/confirmar/#código`; ação principal "Confirmar o pedido"): [390 claro](capturas/site/real/confirmar-fora-390-claro.png) · [escuro](capturas/site/real/confirmar-fora-390-escuro.png) · [820 claro](capturas/site/real/confirmar-fora-820-claro.png) · [escuro](capturas/site/real/confirmar-fora-820-escuro.png)
- **SI5 Pedido confirmado** (`pedir/confirmar/`; sem ação principal): [390 claro](capturas/site/real/confirmado-390-claro.png) · [escuro](capturas/site/real/confirmado-390-escuro.png) · [820 claro](capturas/site/real/confirmado-820-claro.png) · [escuro](capturas/site/real/confirmado-820-escuro.png)
- **SI6 Guias, sem guia publicado** (`guias/`; sem ação principal): [390 claro](capturas/site/real/guias-390-claro.png) · [escuro](capturas/site/real/guias-390-escuro.png) · [820 claro](capturas/site/real/guias-820-claro.png) · [escuro](capturas/site/real/guias-820-escuro.png)
- **SI8 Política de Privacidade (2026-12-v6, capturas de 09/12/2026)** (`privacidade/`; sem ação principal): [390 claro](capturas/site/real/privacidade-390-claro.png) · [escuro](capturas/site/real/privacidade-390-escuro.png) · [820 claro](capturas/site/real/privacidade-820-claro.png) · [escuro](capturas/site/real/privacidade-820-escuro.png)
