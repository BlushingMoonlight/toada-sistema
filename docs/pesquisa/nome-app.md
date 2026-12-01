# Nome do app: rever "Boora" antes do servidor

Consultado em 01/12/2026. Fase 3, passo 1 (decisão do Jean de 01/12/2026: o nome se decide antes da infraestrutura).

> **Aviso:** isto é pesquisa, não é parecer jurídico. A busca no INPI não deu para fazer daqui; antes de pedir a marca,
> ela é obrigatória (Q-011).

## Resumo

- **Por que rever:** o `boora.com.br` está registrado até 17/01/2028, o `boora.app` foi registrado em 10/09/2026, e o
  Google Play tem dois apps chamados "Boora": o "Boora: amizades pra rolês" ([marca.md](marca.md), seção 4.1) e um
  segundo, "Boora" (`com.boora.app`). O nome vai parar no domínio, no projeto do Supabase (DEC-095), no esquema do
  banco (`boora`, DEC-098 e DEC-101), na marca do protótipo (DEC-047) e nos repositórios. Mudar depois custa mais.
- **O que achei:** palavras comuns do português ligadas a treino (Ritmo, Prumo, Rumo, Brio, Fôlego, Pulso, Eixo,
  Vigor, Passo, Avante, Constância e outras) estão **todas** com o `.com.br` e o `.app` registrados. Os nomes com um
  domínio livre são palavras menos óbvias (Toada, Passada, Gingado, Ritmada) ou compostos (Treino Calmo, Ritmo Dia).
- **Opinião:** os 3 melhores são **Toada**, **Embalo** e **Passada** (seção 3). A recomendação é **Toada**, com o
  `toada.app` livre e o `.com.br` num composto (`toadaapp.com.br`, livre).
- **Manter "Boora"** também é possível, com o `useboora.com.br` (livre) e o `useboora.app` (livre). Mas os dois apps
  "Boora" no Google Play continuam.

## 1. Como conferi

| O que | Como | Resultado |
| --- | --- | --- |
| `.com.br` | `https://registro.br/v2/ajax/avail/raw/NOME.com.br` (status 0 = livre, 2 = registrado) | **Conferido** em todos |
| `.app` | RDAP do registro do `.app`: `https://pubapi.registry.google/rdap/domain/NOME.app` (404 = sem registro) | **Conferido** em todos |
| Google Play | A busca pública da loja (`play.google.com/store/search`, Brasil, português), os primeiros resultados | **Conferido** |
| App Store | A busca da Apple foi recusada pela rede desta sessão (403/404). Busca web restrita a `apps.apple.com` | **Em parte**: só nos 4 primeiros da lista |
| INPI | `busca.inpi.gov.br` não abriu daqui (sem resposta) | **Não conferido: conferir** |
| Instagram | O acesso ao Instagram foi barrado nesta sessão | **Não conferido** |

- No `.com.br`, o status **5** apareceu em `ritmada`, `treine` e `bomtreino`. O registro.br não diz o dono: está
  **indisponível agora** (não dá para registrar hoje), sem saber até quando.
- Domínio "registrado" com a validade já vencida (ex.: `embalo.com.br`, vencido em 23/10/2026, em "on_hold") pode
  ser liberado depois do prazo do registro.br, mas **não dá para contar com isso**.
- "Livre" no RDAP do `.app` quer dizer sem registro hoje; o preço e a compra dependem do registrador.

## 2. Os nomes avaliados

Os 15 nomes, mais o "Boora" como comparação. "Reg." = registrado; a data entre parênteses é a validade do `.com.br`.

| # | Nome | `.com.br` | `.app` | Google Play (Brasil) | App Store | Leitura (opinião) |
| --- | --- | --- | --- | --- | --- | --- |
| 0 | **Boora** (hoje) | reg. (17/01/2028) | reg. em 10/09/2026 | **2 apps "Boora"** (social e `com.boora.app`) | o social (marca.md) | Conflito já conhecido; `useboora.com.br` e `useboora.app` livres |
| 1 | **Toada** | reg. (06/05/2027); `toadaapp.com.br` **livre**; `usetoada.com.br` reg. | **livre** | nenhum app com o nome | nada achado (só um ritmo dentro do app eBatuque) | "Na mesma toada": o ritmo constante. Calmo, brasileiro, combina com o Treinador silencioso |
| 2 | **Embalo** | reg., **vencido** em 23/10/2026 (on_hold); `useembalo.com.br` e `embaloapp.com.br` **livres** | reg. | rádios "Embalo FM" | nada achado | "Pegar embalo": o impulso que a Dani dá. Forte, mas lembra rádio e festa |
| 3 | **Passada** | reg. (18/03/2027); `usepassada.com.br` e `passadaapp.com.br` **livres** | **livre** | nenhum app com o nome | "Ochy – Análise da passada" usa a palavra | A passada da corrida. Tem duplo sentido ("fiquei passada") |
| 4 | Ritmada | indisponível (status 5); `useritmada.com.br` **livre** | **livre** | nenhum com o nome; "Ritmo: Namoro & Esporte" perto | nada achado; "Ritmove" (treino com música) perto | Soa como nome próprio, como a Dani. Perto de "Ritmo" e "Ritmove" |
| 5 | Gingado | reg., vencido em 21/09/2026 | **livre** | nenhum com o nome | não conferido | Leve e brasileiro, mas lembra dança e capoeira mais que treino |
| 6 | Ritmo Dia | **livre** (`ritmodia`) | **livre** | "Ritmo: Namoro & Esporte" perto | não conferido | Descritivo; fraco como marca |
| 7 | Treino Calmo | **livre** (`treinocalmo`) | **livre** | muitos "Treino ..." | não conferido | É o tom do produto, mas é descritivo: difícil de registrar como marca |
| 8 | Dia de Força | **livre** (`diadeforca`) | **livre** | sem o "ç", a busca cai em "Jogo da Forca" | não conferido | O domínio sem cedilha vira "forca". Descartado na prática |
| 9 | Com a Dani | **livre** (`comdani`) | **livre** | "Dani Data" | não conferido | Prende o app ao nome da IA, que ainda depende do INPI (Q-011) |
| 10 | Batida | reg. (21/11/2027) | **livre** | "Batida: Beat Maker" e "Batida: Ponto e Banco de Horas" | não conferido | Ocupado e com duplo sentido (acidente, bebida) |
| 11 | Pegada | reg. (15/09/2027) | reg. | app "Pegada" | não conferido | Ocupado |
| 12 | Levada | reg. (19/06/2027) | reg. | app "Levada" | não conferido | Ocupado |
| 13 | Ritmo | reg. (19/11/2026) | reg. em 2022 | "Ritmo: Namoro & Esporte" | não conferido | Ocupado e muito disputado |
| 14 | Prumo | reg. (18/01/2027) | reg. em 2024 | vários "Prumo" (finanças, gestão) | não conferido | Ocupado |
| 15 | Fôlego | reg. (20/02/2027) | reg. em 08/06/2026 | não conferido | não conferido | Ocupado; o acento também atrapalha no domínio |

Também registrados nos dois (`.com.br` e `.app`), sem ir para a tabela: Rumo, Brio, Pulso, Eixo, Lastro, Cadência,
Trilho, Vigor, Passo, Tenaz, Avante, Constância, Mova, Lumo, Nuvo, Kora, Ravo, Ondo, Dalu, Tiva, Rumi, Fiel, Firmo,
Pace, Sigo e Compasso.

**INPI e Instagram:** não conferidos em nenhum nome. Para os 3 melhores, a busca no INPI (classes 9, 41, 42 e 44, como
em [marca.md](marca.md), seção 2) vem **antes** de registrar o domínio.

## 3. Os 3 melhores (opinião)

1. **Toada.** "Na mesma toada" é seguir no mesmo ritmo, sem pressa e sem parar: é o Treinador silencioso e o Painel
   calmo em uma palavra. Duas sílabas, fácil de falar e de escrever, sem acento. O `toada.app` está livre e nenhum app
   com o nome apareceu no Google Play nem na App Store. Contra: o `toada.com.br` é de outra pessoa (até 06/05/2027), e o
   `.com.br` do app seria um composto (`toadaapp.com.br`, livre). "Toada" também é um gênero musical do Norte e do
   Nordeste, o que pode pesar no INPI.
2. **Embalo.** "Pegar embalo" é o que a Dani faz: dá o impulso e deixa a pessoa seguir. É o mais forte para falar em
   voz alta. Contra: o `embalo.com.br` venceu e está parado ("on_hold"), mas pode nunca voltar ao mercado; o `.app` está
   registrado; há rádios "Embalo FM" nas lojas. Os compostos `useembalo.com.br` e `embaloapp.com.br` estão livres.
3. **Passada.** A passada é a unidade da corrida e da caminhada, que o Boora cobre. O `passada.app` está livre, e
   nenhum app tem o nome. Contra: "passada" tem outros sentidos (roupa passada, "fiquei passada") e lembra mais a
   corrida que a musculação.

**Recomendação:** **Toada**, com o `toada.app` como domínio principal e o `toadaapp.com.br` registrado junto, se o INPI
estiver limpo nas classes 9, 41, 42 e 44. Se o INPI barrar, a segunda é **Embalo**.

**Manter "Boora"** fica como a quarta opção da Q-182: o `useboora.com.br` e o `useboora.app` estão livres, nada muda
nos repositórios, mas os dois apps "Boora" no Google Play e o risco de [marca.md](marca.md) continuam.

## 4. O que muda se o nome mudar

Nada disto é feito agora. Fica para o PR depois da escolha (a DEC do nome, o domínio e o plano da renomeação).

| Onde | O que muda | Observação |
| --- | --- | --- |
| **Repositórios** `boora` e `boora-sistema` | Renomear vale a pena só se o nome novo for definitivo | O GitHub redireciona o endereço antigo, mas a Action "Conferir a Fase 2" cita `BlushingMoonlight/boora` e o `saas-standards` cita os dois nomes. Sugestão: renomear junto, num PR só, depois da DEC |
| **Esquema do banco** (`boora`, DEC-098 e DEC-101) | Nome do esquema | Ainda não existe banco: muda só no documento, sem migração |
| **Projeto do Supabase** (DEC-095) | Nome do projeto | Ainda não foi criado: nasce com o nome novo |
| **Projeto no Dokploy** e o domínio `api.` | Nome do projeto e o endereço | Ainda não foram criados |
| **Domínio** (DEC-038, Q-009) | `app.` e `api.` no domínio novo | A DEC-038 é substituída pela DEC do nome |
| **Marca do protótipo** (DEC-047, `docs/design/marca.md`) | Logo, símbolo, favicon e ícones (`boora/assets/marca/`: 5 SVG e 4 PNG) | As cores, a fonte e a direção A ficam. Só o desenho do nome muda |
| **Textos** (`docs/design/voz.md`) | Toda frase com "o Boora" (o começo, os erros, os e-mails, a Polar) | A regra das duas vozes fica igual: "o [nome]" é a interface, "a Dani" é a IA |
| **Protótipo** (`boora/prototipo/`) | Títulos das páginas e os textos com o nome | Hoje o nome aparece cerca de 890 vezes em 400 arquivos do `boora` e cerca de 760 vezes em 74 arquivos daqui (contagem com `grep -i boora` em 01/12/2026, que inclui os nomes de arquivo e de repositório) |
| **Verificador** (`verificar_design.mjs`, nos dois repositórios) | Os comentários do cabeçalho; e o nome, se ele entrar nas palavras conferidas | A lista de palavras proibidas não cita "Boora" hoje. As regras da DEC-048 (um botão principal, o dia da semana pela data) não mudam |
| **Capturas** (`docs/design/capturas/`) | Refazer as telas onde o nome aparece | Pelo mesmo script de Playwright das capturas |
| **Issues** (#85 e as próximas) | O título e o texto do índice | O histórico (PRs e DECs antigas) não se reescreve |
| **Documentos** (`docs/`) | O nome no texto corrido | As DECs antigas ficam como estão, com a nota de que a DEC do nome as substitui |

**O que fica igual:** a **Dani** (DEC-041 a DEC-043), a direção visual (DEC-040), os tokens, os componentes, o fluxo
(`docs/fluxo/`), os workflows (os nomes `NN - Área - Nome` não levam o nome do app), os preços e a assinatura, e as
decisões de infraestrutura (DEC-093 a DEC-101), exceto o nome do esquema e do projeto.

## Questões abertas para o Jean

1. **Q-182 O nome do app.** Escolher um:
   - **Toada** (recomendado): `toada.app` livre e `toadaapp.com.br` livre;
   - **Embalo**: `useembalo.com.br` ou `embaloapp.com.br` livres (o `embalo.com.br` está vencido e parado, sem garantia
     de liberar);
   - **Passada**: `passada.app` livre e `usepassada.com.br` livre;
   - **Manter "Boora"**, com o `useboora.com.br` (livre em 01/12/2026) e o `useboora.app` (livre).

   Antes de decidir, a busca no INPI do nome escolhido (classes 9, 41, 42 e 44), como em [marca.md](marca.md), seção 2,
   e o @ no Instagram e no TikTok: nada disso deu para conferir daqui. Depois da resposta, num PR seguinte: a DEC do
   nome, o domínio e o plano da renomeação. O passo 2 do [plano da Fase 3](../fase3/plano.md) só começa depois disso.

## Fontes

Todas consultadas em 01/12/2026.

- registro.br, disponibilidade de cada `.com.br`: `https://registro.br/v2/ajax/avail/raw/NOME.com.br`
- RDAP do `.app` (Google Registry): `https://pubapi.registry.google/rdap/domain/NOME.app`
- Google Play, busca no Brasil: `https://play.google.com/store/search?q=NOME&c=apps&hl=pt_BR&gl=BR`
- App Store, por busca web:
  - [Ochy – Análise da passada](https://apps.apple.com/br/app/ochy-an%C3%A1lise-da-passada/id1531481638)
  - [eBatuque](https://apps.apple.com/us/app/ebatuque/id1554007194)
  - [Ritmove](https://apps.apple.com/ca/app/ritmove/id6743711012)
- [marca.md](marca.md), de 19/11/2026: o app "Boora: amizades pra rolês" e o passo a passo do INPI
- Não conferidos (rede bloqueada nesta sessão): `busca.inpi.gov.br`, a busca da App Store e o Instagram
