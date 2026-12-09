# Nome do app: a escolha de Toada

Consultado em 01/12/2026. Fase 3, passo 1 (decisão do Jean de 01/12/2026: o nome se decide antes da infraestrutura).
**Resultado:** o Jean escolheu **Toada** (Q-182, DEC-102). Este documento fica como o registro da escolha: é o único
lugar, fora de uma linha da DEC-102, que cita o nome antigo, e só onde ele é o próprio assunto.

> **Aviso:** isto é pesquisa, não é parecer jurídico. A busca no INPI não deu para fazer daqui. O Toada não registra
> marca nem domínio (DEC-203, que respondeu a Q-011 e a Q-183): o que segue sobre o INPI e os domínios fica só como
> registro da escolha do nome.

## Resumo

- **Por que rever:** o app se chamava Boora. O `boora.com.br` está registrado até 17/01/2028, o `boora.app` foi
  registrado em 10/09/2026, e o Google Play tem dois apps chamados "Boora": o "Boora: amizades pra rolês" (anexo) e um
  segundo, "Boora" (`com.boora.app`). O nome vai parar no domínio, no banco (na época, o projeto do Supabase, DEC-095; hoje o Postgres do Dokploy, DEC-110), no esquema do
  banco (DEC-098 e DEC-101), na marca do protótipo (DEC-047) e nos repositórios. Mudar depois custaria mais.
- **O que achei:** palavras comuns do português ligadas a treino (Ritmo, Prumo, Rumo, Brio, Fôlego, Pulso, Eixo,
  Vigor, Passo, Avante, Constância e outras) estão **todas** com o `.com.br` e o `.app` registrados. Os nomes com um
  domínio livre são palavras menos óbvias (Toada, Passada, Gingado, Ritmada) ou compostos (Treino Calmo, Ritmo Dia).
- **Opinião:** os 3 melhores eram **Toada**, **Embalo** e **Passada** (seção 3), com a recomendação de **Toada**.
- **A escolha:** **Toada** (DEC-102). Sem domínio (DEC-103 e, de vez, DEC-203): o app fica no GitHub Pages, sem
  marca no INPI, sem @ e sem domínio, porque o Toada é só para os amigos do Jean.
- A quarta opção era manter o nome antigo com o `useboora.com.br` (livre em 01/12/2026), com os dois apps de mesmo
  nome no Google Play.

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
| 0 | **Boora** (o nome antigo) | reg. (17/01/2028) | reg. em 10/09/2026 | **2 apps "Boora"** (social e `com.boora.app`) | o social (anexo) | Conflito já conhecido; `useboora.com.br` e `useboora.app` livres |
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
em [marca.md](marca.md), seção 2) vinha **antes** de registrar o domínio (a Q-183, que saiu com a DEC-203).

## 3. Os 3 melhores (opinião)

1. **Toada.** "Na mesma toada" é seguir no mesmo ritmo, sem pressa e sem parar: é o Treinador silencioso e o Painel
   calmo em uma palavra. Duas sílabas, fácil de falar e de escrever, sem acento. O `toada.app` está livre e nenhum app
   com o nome apareceu no Google Play nem na App Store. Contra: o `toada.com.br` é de outra pessoa (até 06/05/2027), e o
   `.com.br` do app seria um composto (`toadaapp.com.br`, livre). "Toada" também é um gênero musical do Norte e do
   Nordeste, o que pode pesar no INPI.
2. **Embalo.** "Pegar embalo" é o que a Dani faz: dá o impulso e deixa a pessoa seguir. É o mais forte para falar em
   voz alta. Contra: o `embalo.com.br` venceu e está parado ("on_hold"), mas pode nunca voltar ao mercado; o `.app` está
   registrado; há rádios "Embalo FM" nas lojas. Os compostos `useembalo.com.br` e `embaloapp.com.br` estão livres.
3. **Passada.** A passada é a unidade da corrida e da caminhada, que o app cobre. O `passada.app` está livre, e
   nenhum app tem o nome. Contra: "passada" tem outros sentidos (roupa passada, "fiquei passada") e lembra mais a
   corrida que a musculação.

**Recomendação (e a escolha do Jean, DEC-102):** **Toada**, com o `toada.app` como domínio principal e o `toadaapp.com.br` registrado junto, se o INPI
estiver limpo nas classes 9, 41, 42 e 44. Se o INPI barrar, a segunda é **Embalo**.

A quarta opção da Q-182, manter o nome antigo com o `useboora.com.br` e o `useboora.app` (livres), deixaria os dois
apps de mesmo nome no Google Play e o risco do anexo.

## 4. O que mudou com o nome (DEC-102 a DEC-104)

| Onde | O que mudou |
| --- | --- |
| **Repositórios** | Renomeados pelo Jean para `toada` e `toada-sistema` (o GitHub redireciona os endereços antigos); a Action "Conferir a Fase 2" usa o `toada` |
| **Esquema do banco e projeto do Supabase** (o Supabase saiu, DEC-110) | `toada` (DEC-104). Ainda não existiam: nenhuma migração |
| **Domínio** | Nenhum por enquanto (DEC-103): `https://blushingmoonlight.github.io/toada/` e a API no endereço automático do Dokploy |
| **Marca** (DEC-047, `docs/design/marca.md`) | Logo "toada" no mesmo desenho de traços redondos, o símbolo "a", o favicon e os ícones do app (`toada/assets/marca/`) |
| **Textos** (`docs/design/voz.md`) e o protótipo | O nome novo em toda frase, título e meta tag; o `toada.js` (o tema, com a chave `toada-tema`) |
| **Verificadores, Actions, modelos e documentos** | O nome novo em tudo, inclusive nas DECs antigas |
| **Capturas** | Refeitas as telas onde o logo aparece |
| **Issues** | O nome novo nos títulos e nos textos das Issues abertas |

**O que ficou igual:** a **Dani** (DEC-041 a DEC-043), a direção visual (DEC-040), os tokens, os componentes, o fluxo
(`docs/fluxo/`), os workflows (os nomes `NN - Área - Nome` não levam o nome do app), os preços e a assinatura, e as
decisões de infraestrutura (DEC-093 a DEC-101), exceto o nome do esquema e do projeto.

## Questões abertas para o Jean

1. ~~**Q-182 O nome do app**~~ → **Toada** (DEC-102), sem domínio por enquanto (DEC-103).
2. ~~**Q-183** A marca no INPI, o @ e o domínio~~ → saíram: o Toada é só para os amigos do Jean, sem marca, sem @ e
   sem domínio (DEC-203).

## Anexo: o que a pesquisa de 19/11/2026 achou sobre o nome antigo

Resumo da pesquisa de marca feita para o nome antigo (antes desta escolha), com as fontes. Fica aqui porque é o assunto
deste documento; o [marca.md](marca.md) agora trata da marca Toada.

- **"Boora: amizades pra rolês"**: app brasileiro ativo na App Store e no Google Play, mapa social para encontros em
  grupo, que cita "treino" e "caminhada" entre as atividades; site `boora.space`; lançado em 08/01/2026 (agregador, não
  oficial). Era o conflito mais sério: mesmo nome, mesmo país, mesmas lojas.
- O `boora.com` era indicado (só em diretórios) como site da BOORA Architects, escritório de arquitetura dos EUA.
- Apps "Bora" com nome parecido: BoraFit (calorias com IA, ramo vizinho), BORA – Políticas Públicas, BORA (Core),
  BoraUm, BoraCar, Bora Pro Play e Bora Studio.
- O INPI, o whois e o Instagram não deram para conferir naquela sessão.
- Fontes (19/11/2026): [App Store](https://apps.apple.com/br/app/boora-amizades-pra-rol%C3%AAs/id6755944656),
  [Google Play](https://play.google.com/store/apps/details?id=com.maikelgalvao.partiu&hl=en_US),
  [boora.space](https://www.boora.space/pt), [ZoomInfo](https://www.zoominfo.com/c/boora-architects/5226760) e
  [BoraFit](https://chrome-stats.com/d/me.borafit.app).

## Fontes

Todas consultadas em 01/12/2026.

- registro.br, disponibilidade de cada `.com.br`: `https://registro.br/v2/ajax/avail/raw/NOME.com.br`
- RDAP do `.app` (Google Registry): `https://pubapi.registry.google/rdap/domain/NOME.app`
- Google Play, busca no Brasil: `https://play.google.com/store/search?q=NOME&c=apps&hl=pt_BR&gl=BR`
- App Store, por busca web:
  - [Ochy – Análise da passada](https://apps.apple.com/br/app/ochy-an%C3%A1lise-da-passada/id1531481638)
  - [eBatuque](https://apps.apple.com/us/app/ebatuque/id1554007194)
  - [Ritmove](https://apps.apple.com/ca/app/ritmove/id6743711012)
- [marca.md](marca.md): o passo a passo do INPI e as regras das lojas
- Não conferidos (rede bloqueada nesta sessão): `busca.inpi.gov.br`, a busca da App Store e o Instagram
