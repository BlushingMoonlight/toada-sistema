---
id: medidas.testes
versao: 0.1.0
titulo: Os testes repetidos e o teste de campo
area: medidas
assina: CREF
vale_para:
  objetivos: todos
  niveis: todos
  faixa_etaria: 18+
  condicoes: nenhuma
modo_profissional: nao
estado: rascunho
aprovado_por:
aprovado_em:
decisoes: DEC-051, DEC-060, DEC-063, DEC-066, DEC-012
fontes:
  - docs/pesquisa/informacoes-uteis.md (seção 2 e tabela "Recuperação, hábito e relatórios")
  - docs/pesquisa/treino-profissional.md (seção 1, testes de campo)
  - docs/fluxo/arvore.md (Testes, E9)
  - docs/fluxo/motor.md (peça 5, teste de campo)
  - docs/fluxo/dados.md (teste_fisico)
parametros:
  testes_intervalo_semanas: 4
  testes_opcionais: sim
  teste_campo_depois_semanas: 2
  teste_campo_oferta_unica: sim
  teste_campo_minutos: 12
  teste_carga_maxima: nao
  teste_ate_falha: nao
  prancha_teto_segundos: 120
  flexoes_teto_repeticoes: 50
  caminhada_distancia_km: 1
exercicios:
  - flexao
  - flexao-inclinada
  - prancha
---

# Os testes repetidos e o teste de campo

**Rascunho para revisão do CREF.** Não vale para o motor até `estado: aprovado` (DEC-051).

## Para quem vale

Pessoas de 18 anos ou mais, de qualquer objetivo e nível, **sem triagem positiva** no começo (proposta da pesquisa).
Os testes são **opcionais** (DEC-063). De 14 a 17, não existem (DEC-063; `arvore.md`, E9).

## As regras

### Dois tipos

| | Teste de campo (DEC-060) | Testes repetidos (DEC-063) |
| --- | --- | --- |
| Quando | Uma oferta única, depois de **2 semanas** | A cada **4 semanas**, opcionais |
| Para quê | Ajustar o nível do protocolo de volume | Responder "melhorei desde o começo?" |
| Muda o plano? | Sim: o resultado ajusta o nível | Não: só compara (`motor.md`, peça 5) |
| Onde fica | O resultado vai para Testes (E9) | Testes (E9) |
| Entrega | 2 | 4 |

Os dois ficam em `teste_fisico` (tipo, resultado e data). **Nunca é teste máximo**: sem teste de carga máxima e sem
série até a falha.

### O teste de campo (DEC-060)

- Proposta da pesquisa: **caminhar ou correr 12 minutos em ritmo confortável** (não máximo), e anotar a distância e o
  esforço (1 a 10).
- Antes, a pessoa confirma que nada mudou na saúde desde a triagem.
- O resultado ajusta o nível (comecando, voltando, ja_treina) dentro do protocolo de volume; a regra de ajuste é do
  protocolo de treino (ver "Para o revisor").
- O Cooper (o máximo em 12 minutos) **não** é usado: é teste de esforço máximo [secundário: VO2máx ≈ 22,351 × km −
  11,288, correlação de cerca de 0,90 no estudo original].

### Os testes repetidos (DEC-063, Q-113)

A cada 4 semanas, a Dani lembra uma vez, e a pessoa escolhe quais faz. Cada teste mostra o último resultado e a
comparação com o anterior.

**1. Flexões**

- Variante escolhida no primeiro teste e mantida: no chão (`ex:flexao`), com os joelhos apoiados ou com as mãos num
  banco (`ex:flexao-inclinada`) (proposta).
- Contar as repetições **com boa forma** (corpo reto, peito perto do chão, braços estendidos em cima). Parar quando a
  forma piorar, antes de travar. Teto de **50** (proposta).
- Trocar de variante começa uma série nova.

**2. Prancha**

- `ex:prancha`: antebraços no chão, corpo reto da cabeça aos calcanhares (ou dos joelhos, na variante mais fácil, mantida).
- Contar os segundos até a forma piorar (quadril caindo ou subindo). Teto de **2 minutos** (proposta): passar disso
  vira "2 min ou mais".

**3. Caminhada de 1 km**

- Num percurso plano medido (pista, esteira ou o celular), caminhar **1 km** no ritmo mais rápido em que ainda dá para
  falar frases curtas, sem correr (proposta).
- Anotar o tempo e o esforço (1 a 10). Comparar só no mesmo tipo de percurso (rua com rua, esteira com esteira).
- O teste de 1 milha de Rockport usa tempo, frequência cardíaca, idade e peso para estimar o VO2; aqui o Boora usa só
  o tempo, sem estimar VO2 [secundário: validade mista do Rockport].

**4. Cintura**

- Medida pelo guia de [pontos-e-guia.md](pontos-e-guia.md), com a cintura pela altura de
  [cintura-altura.md](cintura-altura.md) e "mudou" de [mudou.md](mudou.md).

### A evidência

Flexões, prancha e testes parecidos são muito usados, mas a pesquisa **não achou validação** [não confirmado]. Uma
revisão de 2021 achou evidência moderada só para o vaivém de 20 m; os outros testes de campo, limitada [secundário].
Por isso os testes servem para **comparar a pessoa com ela mesma**, nunca com tabelas de normas nem com outras
pessoas.

### Como a Dani fala

- "Na primeira vez foram 8 flexões; hoje, 14." · "A caminhada de 1 km ficou igual: 11 minutos."
- Sem "nota", sem ranking, sem "ruim" ou "fraco". Se piorou, pergunta pelo sono, pela semana e por dor, sem cobrança.

## Os limites fixos por cima

- **Limite 10** (carga): nenhum teste é de carga máxima; o resultado não sobe carga sozinho.
- **Limite 9** (corrida): o teste de campo não conta como treino para subir o longão além de 10% do maior dos últimos
  30 dias (proposta: entra no histórico como um treino comum).
- Triagem positiva, dor no peito, tontura ou falta de ar fora do normal: o teste para e valem as mensagens fixas de
  `docs/fluxo/ia.md`, seção 9.
- De 14 a 17 (DEC-012): sem teste de carga máxima, sem série até a falha, sem teste de campo e sem testes repetidos.

## De 14 a 17 anos

Não vale. A tela Testes (E9) não aparece. Ver [adolescentes.md](adolescentes.md).

## Quando indica um profissional

- Triagem positiva: o teste não é oferecido; indica o médico e o profissional de educação física.
- Dor ou sintoma durante o teste: para e indica o profissional.
- Quem quer uma avaliação física completa (normas, VO2, flexibilidade): profissional de educação física (CREF).

## O que muda no Modo profissional

Nada neste rascunho.

## Fontes

- `informacoes-uteis.md`, seção 2: avaliação e reavaliação são parte da profissão (CONFEF, ACSM); reavaliação a cada 8
  a 12 semanas na prática comum.
- `treino-profissional.md`, seção 1: Cooper, Rockport, revisão de 2021, flexões e prancha sem validação achada.
- DEC-060, DEC-063.

## Para o revisor

1. Os tetos (50 flexões, 2 minutos de prancha) e o critério de parada ("antes de a forma piorar") são propostas.
   Confirme, já que parar na forma ruim chega perto da falha.
2. O ritmo da caminhada ("o mais rápido em que ainda dá para falar frases curtas") é proposta. Confirme ou troque por
   "o mais rápido que conseguir sem correr".
3. **O teste de campo:** confirme os 12 minutos em ritmo confortável e escreva a regra que liga o resultado ao nível do
   protocolo de volume (por exemplo, distância e esforço por faixa).
4. A pesquisa cita reavaliação a cada 8 a 12 semanas na prática; o Boora usa 4 (DEC-063). Diga se 4 semanas é cedo
   demais para flexões e caminhada.
5. Confira se a flexão com joelhos apoiados precisa de um id próprio no catálogo (hoje só há `flexao` e
   `flexao-inclinada`).
6. A ligação entre a avaliação física e o CONFEF (tarefa jurídica do Jean, Q-113).
