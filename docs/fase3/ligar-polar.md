# Ligar a Polar: o que o Jean faz, em ordem

Para o Jean (e para o orquestrador, que passa um passo de cada vez). É o detalhe do que falta para a Polar funcionar na
entrega 3 (DEC-084, DEC-300). A lista oficial das tarefas do Jean continua sendo a
[saas-standards#2](https://github.com/BlushingMoonlight/saas-standards/issues/2); este documento é o detalhe dela.

Estado em 09/12/2026: o resto da entrega 3 (os planos até 21 km, o preparo do dia, registrar a atividade à mão e o
clima) não depende de nada daqui. A Polar entra por último e **desligada**: o workflow que usa a credencial fica parado
até o id da credencial entrar no repositório (`scripts/credenciais.json`, DEC-188). Se a Polar não fechar até quinta,
10/12, à noite (os amigos começam na sexta, 11/12), a entrega sai sem ela, e ela entra depois, sem travar o resto (DEC-254).

```mermaid
flowchart TD
  A[1. A conta Polar Flow] --> B[2. O cliente na AccessLink]
  B --> C[3. A credencial no n8n]
  B --> D[4. O Client ID no GitHub do toada-sistema]
  C --> E[5. Avisar o orquestrador]
  D --> E
  E --> F[O PR da Polar liga a conexão]
  G[Q-170 e Q-173: as tarefas jurídicas] --> F
```

## 1. A conta Polar Flow

- **Quem e onde:** o Jean, no iPad, em `flow.polar.com` ("Sign up", ou "Entrar" se já tem).
- **Qual conta:** uma conta só para o Toada (com um e-mail do Jean que não seja o do relógio dele) deixa o cliente
  separado da conta pessoal. Serve a dele também, se preferir; o acordo da API fica em nome de quem cria o cliente.
- **Deu certo quando:** entra no Polar Flow com essa conta.

## 2. O cliente na AccessLink

- **Onde:** `admin.polaraccesslink.com`, entrando com a conta do passo 1.
- **O que faz:**
  1. Aceita o acordo da API (AccessLink API Agreement). Ele vale pela lei da Finlândia e deixa a Polar cortar o acesso
     a qualquer momento (o detalhe jurídico é a Q-170).
  2. Cria um cliente novo ("Create client" ou "New client"), com:
     - **Nome do aplicativo:** `Toada`
     - **Site:** `https://blushingmoonlight.github.io/toada/`
     - **Endereço de retorno** (o campo "Authorization callback domain", ou "Redirect URL"), como o padrão, a tela
       Apps conectados do app, exatamente:
       `https://blushingmoonlight.github.io/toada/app/voce/apps.html`
       (a tela recebe a volta e a manda ao workflow 43 com a sessão da pessoa; nenhum webhook recebe a volta sem
       sessão, DEC-300)
     - **Contato:** `privacidade@duartecavalheiro.com` (o contato de privacidade do Toada, o mesmo da Política).
  3. A tela mostra o **Client ID** e o **Client secret**. Deixe a tela aberta para os passos 3 e 4.
- **Cuidado:** o Client secret nunca vai ao chat, ao GitHub nem a um arquivo; só ao n8n, no passo 3. Se ele vazar, o
  Jean gera outro na mesma tela e repete o passo 3.

## 3. A credencial no n8n

- **Onde:** o n8n do Toada, Credentials › "Add credential".
- **O que faz:**
  1. Escolhe o tipo **Basic Auth**.
  2. Dá o nome exato **`Polar AccessLink (Toada)`** (com o espaço e os parênteses).
  3. Em **User**, cola o Client ID; em **Password**, cola o Client secret. Salva.
- **Para que serve:** o workflow 43 troca o código da autorização pelo token da pessoa, e o 49 cria e religa o webhook
  da Polar, os dois com essa credencial (é o jeito que a Polar pede: o Client ID e o secret pelo Basic Auth).
- **Deu certo quando:** a credencial aparece na lista com esse nome.

## 4. O Client ID no GitHub do `toada-sistema`

- **Onde:** o repositório `toada-sistema` no GitHub, Settings › Secrets and variables › Actions › "New repository
  secret".
- **O que faz:** nome **`POLAR_CLIENT_ID`**, valor = o Client ID (só ele, sem o secret).
- **Para que serve:** o botão "Autorizo e conectar a Polar" (V9a) leva a pessoa à página de autorização da Polar, e
  essa página precisa do Client ID. A cada Merge, a Action "Publicar no banco e no n8n" grava o Client ID no banco pelo
  workflow 43 (`scripts/polar_cliente.mjs`), e o 43 monta o endereço de autorização (DEC-300). Ele não é segredo
  (aparece no endereço), mas não fica escrito no repositório.
- **Deu certo quando:** o segredo aparece na lista, ao lado do `N8N_URL`.

## 5. Avisar o orquestrador

- **O que faz:** escreve ao orquestrador "credencial da Polar criada".
- **O que acontece depois:** o orquestrador lê o id da credencial pelo conector "n8n Toada" (o id não é segredo), e o
  PR da Polar troca o `pendente` do `scripts/credenciais.json` por ele. No Merge, os workflows 43, 45 e 49 ligam
  (o 45 primeiro: ele responde ao *ping* da Polar); o 49 cria o webhook da Polar na primeira rodada e guarda a chave de assinatura no banco (DEC-300). Nada disso pede outro
  passo do Jean.

## Antes de abrir para os amigos

- **As tarefas jurídicas da Polar** (já na lista do Jean): a **Q-170** (o consentimento da conexão, que cita a
  Anthropic como destino, cumpre o acordo da Polar?) e a **Q-173** (a licença do n8n para guardar os tokens). Enquanto
  elas estão abertas, a conexão pode ser testada só na conta de teste do Jean.
- **O teste:** conectar a Polar na conta de teste (Você › Apps conectados › "Conectar a Polar"), fazer uma corrida
  curta com o relógio e ver se ela chega ao Histórico, com "Polar".
