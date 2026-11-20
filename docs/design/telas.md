# As telas do protótipo

Escrito em 19/11/2026. Fase 2, etapa 4. As telas do Boora em HTML estático, navegáveis entre si, no `boora`
(`prototipo/`, com `noindex`), com dados inventados: a Ana (32 anos, quer perder gordura, musculação e corrida) e o
Lucas (15 anos, quer ganhar massa e correr melhor) com a mãe, a responsável. O fluxo é o de `docs/fluxo/`; os textos são
os de [voz.md](voz.md); o visual é o de [sistema.md](sistema.md).

- **Por onde começar:** `prototipo/index.html`, o mapa, com o link de cada tela e de cada estado.
- **Capturas:** cada tela em 390 px (iPhone) e 820 px (iPad), em claro e escuro, em `capturas/<seção>/`. Telas mais
  longas que o aparelho aparecem inteiras, com a ação fixa no fim.
- **Uma seção por PR**, sempre em par (`boora` e `boora-sistema`), na ordem da etapa 4.

| Seção | Telas | Situação |
| --- | --- | --- |
| 1. Começo | Passos 1 a 17, menos de 14, triagem com cuidado, antes do déficit, o convite do responsável | Desenhada (fluxo da frente profissional) |
| 2. Hoje e a conversa | H, P, PQ | Desenhada |
| 3. Comida | C a C8 | A desenhar |
| 4. Treino | T a T9 | A desenhar |
| 5. Evolução | E a E5 | A desenhar |
| 6. Você e o responsável | V a V14, R a R6 | A desenhar |
| 7. Administrador | administrador.md | A desenhar |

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
    O -.convite.-> R1["R1 E-mail"] --> R2["R2 Código"] --> R3["R3 Confirmar o vínculo"]
```

**Toques no caminho, conferidos tocando no protótipo** (a mesma conta de `entrada.md` e `jornadas.md`):

| Caminho | Toques |
| --- | --- |
| A Ana (perder gordura, musculação e corrida) | **27** |
| O Lucas (15 anos, ganhar massa, musculação e corrida) | **28** |
| Caminho mais curto (só musculação, sem "perder gordura") | 23 |
| O responsável (abrir, código, confirmar) | 3 |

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
- **Os textos de cuidado** são mensagens fixas marcadas como **rascunho** (Q-016).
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

### R1. O e-mail do convite (o responsável)

- **Arquivo:** `r1-convite.html` · **Ação principal:** "Abrir o convite" · **Toques:** 1
- **Normal:** [390 claro](capturas/comeco/r1-convite-390-claro.png) · [escuro](capturas/comeco/r1-convite-390-escuro.png) · [820 claro](capturas/comeco/r1-convite-820-claro.png) · [escuro](capturas/comeco/r1-convite-820-escuro.png)

### R2. O código do convite

- **Arquivo:** `r2-codigo.html` · **Ação principal:** avança no 6º número · **Toques:** 1
- **Normal:** [390 claro](capturas/comeco/r2-codigo-390-claro.png) · [escuro](capturas/comeco/r2-codigo-390-escuro.png) · [820 claro](capturas/comeco/r2-codigo-820-claro.png) · [escuro](capturas/comeco/r2-codigo-820-escuro.png)

### R3. Confirmar o vínculo

- **Arquivo:** `r3-confirmar.html` · **Ação principal:** "Confirmar o vínculo" (liga com a autorização marcada) · **Toques:** 1
- **Normal:** [390 claro](capturas/comeco/r3-confirmar-390-claro.png) · [escuro](capturas/comeco/r3-confirmar-390-escuro.png) · [820 claro](capturas/comeco/r3-confirmar-820-claro.png) · [escuro](capturas/comeco/r3-confirmar-820-escuro.png)
## 2. Hoje e a conversa com a Dani

O Hoje (H), a conversa (P) e "Por que este número" (PQ) de [arvore.md](../fluxo/arvore.md), em `prototipo/hoje/`.
Etapa 4, seção 2 (20/11/2026).

**O que o Hoje mostra, nesta ordem** (arvore.md): o que espera a pessoa, uma coisa por vez (alerta de segurança;
pagamento atrasado ou conta pausada; proposta; pergunta do dia); a mensagem da Dani; o treino de hoje; a comida
(calorias e proteína, cada número abre o PQ); a água; os atalhos ("Registrar refeição", "+ água", "Falar com a Dani").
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
  versão, ou "regra fixa do Boora") e a última mudança.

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

### Segurança (mensagens fixas em rascunho, Q-016)

- **Dor no peito: pare agora (voz.md 7.1)** (`index-alerta-peito.html`; ação principal "Ligar para o 192"): [390 claro](capturas/hoje/index-alerta-peito-390-claro.png) · [escuro](capturas/hoje/index-alerta-peito-390-escuro.png) · [820 claro](capturas/hoje/index-alerta-peito-820-claro.png) · [escuro](capturas/hoje/index-alerta-peito-820-escuro.png)
- **Dor no peito: treinos pausados** (`index-alerta-peito-passou.html`; ação principal "Já passei por um médico"): [390 claro](capturas/hoje/index-alerta-peito-passou-390-claro.png) · [escuro](capturas/hoje/index-alerta-peito-passou-390-escuro.png) · [820 claro](capturas/hoje/index-alerta-peito-passou-820-claro.png) · [escuro](capturas/hoje/index-alerta-peito-passou-820-escuro.png)
- **Rabdomiólise (voz.md 7.15, DEC-070)** (`index-alerta-rabdo.html`; ação principal "Ligar para o 192"): [390 claro](capturas/hoje/index-alerta-rabdo-390-claro.png) · [escuro](capturas/hoje/index-alerta-rabdo-390-escuro.png) · [820 claro](capturas/hoje/index-alerta-rabdo-820-claro.png) · [escuro](capturas/hoje/index-alerta-rabdo-820-escuro.png)
- **Modo cuidado: esperando a liberação** (`index-cuidado.html`; ação principal "Registrar refeição"): [390 claro](capturas/hoje/index-cuidado-390-claro.png) · [escuro](capturas/hoje/index-cuidado-390-escuro.png) · [820 claro](capturas/hoje/index-cuidado-820-claro.png) · [escuro](capturas/hoje/index-cuidado-820-escuro.png)

### Assinatura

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
- **Aberta de um número (a Dani sabe de onde a pessoa veio)** (`conversa-numero.html`; ação principal "Enviar"): [390 claro](capturas/hoje/conversa-numero-390-claro.png) · [escuro](capturas/hoje/conversa-numero-390-escuro.png) · [820 claro](capturas/hoje/conversa-numero-820-claro.png) · [escuro](capturas/hoje/conversa-numero-820-escuro.png)
- **O Lucas: registro sem calorias** (`conversa-adolescente.html`; ação principal "Enviar"): [390 claro](capturas/hoje/conversa-adolescente-390-claro.png) · [escuro](capturas/hoje/conversa-adolescente-390-escuro.png) · [820 claro](capturas/hoje/conversa-adolescente-820-claro.png) · [escuro](capturas/hoje/conversa-adolescente-820-escuro.png)
- **Vazia (a primeira vez)** (`conversa-vazia.html`; ação principal "Enviar"): [390 claro](capturas/hoje/conversa-vazia-390-claro.png) · [escuro](capturas/hoje/conversa-vazia-390-escuro.png) · [820 claro](capturas/hoje/conversa-vazia-820-claro.png) · [escuro](capturas/hoje/conversa-vazia-820-escuro.png)
- **A Dani está escrevendo** (`conversa-escrevendo.html`; ação principal "Enviar"): [390 claro](capturas/hoje/conversa-escrevendo-390-claro.png) · [escuro](capturas/hoje/conversa-escrevendo-390-escuro.png) · [820 claro](capturas/hoje/conversa-escrevendo-820-claro.png) · [escuro](capturas/hoje/conversa-escrevendo-820-escuro.png)
- **A Dani não respondeu** (`conversa-erro.html`; ação principal "Enviar"): [390 claro](capturas/hoje/conversa-erro-390-claro.png) · [escuro](capturas/hoje/conversa-erro-390-escuro.png) · [820 claro](capturas/hoje/conversa-erro-820-claro.png) · [escuro](capturas/hoje/conversa-erro-820-escuro.png)

## Questões abertas para o Jean

Nenhuma nesta seção. O texto completo do consentimento (passo 3) e o das autorizações do responsável (R3) são tarefa
jurídica do Jean (Q-006, Q-065); o protótipo usa o resumo da `entrada.md`.
